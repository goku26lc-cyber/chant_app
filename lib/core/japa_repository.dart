import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

/// Tiny storage interface (SharedPreferences in the app, in-memory in tests).
abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class PrefsStore implements KeyValueStore {
  @override
  Future<String?> read(String key) async =>
      (await SharedPreferences.getInstance()).getString(key);

  @override
  Future<void> write(String key, String value) async =>
      (await SharedPreferences.getInstance()).setString(key, value);
}

enum SyncStatus { nothingToSend, synced, offline, unauthorized, rejected }

class SyncOutcome {
  final SyncStatus status;
  final List<String> notices; // messages worth showing to the user
  const SyncOutcome(this.status, [this.notices = const []]);
}

/// Offline-first japa counting.
///
///  * press()  -> counts instantly on the phone, never waits for the network.
///  * sync()   -> uploads ALL pending presses as ONE request with a batch id.
///               If the reply is lost, the same batch id is retried and the
///               server will not count it twice.
///
/// Displayed count = server count + still-pending presses + in-flight presses.
class JapaRepository {
  JapaRepository(this._store, {DateTime Function()? clock, Random? random})
      : _now = clock ?? DateTime.now,
        _rng = random ?? Random.secure();

  static const String _storeKey = 'japa_queue_v1';

  final KeyValueStore _store;
  final DateTime Function() _now;
  final Random _rng;

  final Map<String, int> _pending = {}; // "mantraId|yyyy-MM-dd" -> presses
  final Map<String, int> _inFlight = {}; // presses inside the current batch
  final Map<String, int> _server = {}; // last daily count the server told us
  String? _batchId;
  bool _syncing = false;
  Future<void> _writeChain = Future.value();

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _key(int mantraId, [String? date]) => '$mantraId|${date ?? _ymd(_now())}';

  // ---------- reading state ----------

  int localCount(int mantraId) {
    final k = _key(mantraId);
    return (_server[k] ?? 0) + (_pending[k] ?? 0) + (_inFlight[k] ?? 0);
  }

  int get unsyncedPresses =>
      _pending.values.fold(0, (a, b) => a + b) +
      _inFlight.values.fold(0, (a, b) => a + b);

  // ---------- counting ----------

  /// Returns false when today's limit for this mantra is already reached.
  bool press(int mantraId, int dailyLimit) {
    if (localCount(mantraId) >= dailyLimit) return false;
    final k = _key(mantraId);
    _pending[k] = (_pending[k] ?? 0) + 1;
    unawaited(_persist());
    return true;
  }

  /// Call after japa-today. Only call when nothing is in flight
  /// (sync() first), otherwise in-flight presses would be shown twice.
  void applyToday(List<dynamic> mantras, String serverDate) {
    for (final m in mantras) {
      if (m is Map && m['mantra_id'] is int) {
        _server[_key(m['mantra_id'] as int, serverDate)] =
            (m['daily_count'] as num?)?.toInt() ?? 0;
      }
    }
    unawaited(_persist());
  }

  bool get hasInFlight => _batchId != null;

  // ---------- syncing ----------

  Future<SyncOutcome> sync(JapaApi api) async {
    if (_syncing) return const SyncOutcome(SyncStatus.nothingToSend);
    _syncing = true;
    try {
      if (_batchId == null) {
        if (_pending.isEmpty) return const SyncOutcome(SyncStatus.nothingToSend);
        _batchId = _newUuid();
        _inFlight
          ..clear()
          ..addAll(_pending);
        _pending.clear();
        await _persist();
      }

      final entries = <Map<String, dynamic>>[];
      _inFlight.forEach((k, count) {
        final parts = k.split('|');
        entries.add({
          'mantra_id': int.parse(parts[0]),
          'date': parts[1],
          'count': count,
        });
      });

      final res = await api.postJson('api/sync-japa/', {
        'batch_id': _batchId,
        'entries': entries,
      });

      if (res.isOk && res.json?['status'] == 'ok') {
        final notices = <String>[];
        for (final r in (res.json!['results'] as List? ?? const [])) {
          if (r is! Map) continue;
          final id = (r['mantra_id'] as num?)?.toInt();
          final date = r['date'] as String?;
          if (id != null && date != null && r['daily_count'] != null) {
            _server[_key(id, date)] = (r['daily_count'] as num).toInt();
          }
          final accepted = (r['accepted'] as num?)?.toInt() ?? 0;
          final requested = (r['requested'] as num?)?.toInt() ?? 0;
          if (accepted < requested) {
            notices.add(_noticeFor(r['reason'] as String?));
          }
        }
        _clearBatch();
        await _persist();
        return SyncOutcome(SyncStatus.synced, notices.toSet().toList());
      }

      if (res.isNetworkError || res.isServerError) {
        return const SyncOutcome(SyncStatus.offline); // keep batch, retry later
      }
      if (res.isUnauthorized) {
        return const SyncOutcome(SyncStatus.unauthorized); // keep batch, re-login
      }
      // 400 / 403 / 404: retrying the same payload can never succeed.
      _clearBatch();
      await _persist();
      return const SyncOutcome(
          SyncStatus.rejected, ['Some counts could not be saved.']);
    } finally {
      _syncing = false;
    }
  }

  String _noticeFor(String? reason) {
    switch (reason) {
      case 'daily_limit_reached':
        return 'Daily limit reached. Extra counts were not saved.';
      case 'mantra_completed':
        return 'This mantra is already completed.';
      case 'date_out_of_range':
        return 'Some old offline counts were too old to save.';
      default:
        return 'Some counts were not saved.';
    }
  }

  void _clearBatch() {
    _batchId = null;
    _inFlight.clear();
  }

  // ---------- storage ----------

  Future<void> load() async {
    try {
      final raw = await _store.read(_storeKey);
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      Map<String, int> m(String name) => {
            for (final e in ((j[name] as Map?) ?? const {}).entries)
              e.key as String: (e.value as num).toInt()
          };
      _pending
        ..clear()
        ..addAll(m('pending'));
      _inFlight
        ..clear()
        ..addAll(m('inFlight'));
      _server
        ..clear()
        ..addAll(m('server'));
      _batchId = j['batchId'] as String?;
      if (_batchId == null && _inFlight.isNotEmpty) {
        // Should not happen; fold back so nothing is lost.
        _inFlight.forEach((k, v) => _pending[k] = (_pending[k] ?? 0) + v);
        _inFlight.clear();
      }
      _pruneOldServerDays();
    } catch (_) {
      // Corrupt file: start clean rather than crash the counter screen.
    }
  }

  void _pruneOldServerDays() {
    final cutoff = _ymd(_now().subtract(const Duration(days: 3)));
    _server.removeWhere((k, _) => k.split('|')[1].compareTo(cutoff) < 0);
  }

  Future<void> _persist() {
    final snapshot = jsonEncode({
      'pending': _pending,
      'inFlight': _inFlight,
      'server': _server,
      'batchId': _batchId,
    });
    _writeChain = _writeChain
        .then((_) => _store.write(_storeKey, snapshot))
        .catchError((_) {});
    return _writeChain;
  }

  String _newUuid() {
    final b = List<int>.generate(16, (_) => _rng.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40; // version 4
    b[8] = (b[8] & 0x3f) | 0x80; // variant
    String h(int i) => b[i].toRadixString(16).padLeft(2, '0');
    return '${h(0)}${h(1)}${h(2)}${h(3)}-${h(4)}${h(5)}-${h(6)}${h(7)}-'
        '${h(8)}${h(9)}-${h(10)}${h(11)}${h(12)}${h(13)}${h(14)}${h(15)}';
  }
}
