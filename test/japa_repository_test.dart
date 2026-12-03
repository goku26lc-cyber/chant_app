import 'package:flutter_test/flutter_test.dart';
import 'package:japa_counter/core/api_client.dart';
import 'package:japa_counter/core/japa_repository.dart';

class MemoryStore implements KeyValueStore {
  final Map<String, String> data = {};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

class FakeApi implements JapaApi {
  final List<ApiResponse> replies;
  final List<Map<String, dynamic>> sent = [];
  FakeApi(this.replies);

  @override
  Future<ApiResponse> postJson(String path, Map<String, dynamic> body) async {
    sent.add(body);
    return replies.removeAt(0);
  }

  @override
  Future<ApiResponse> getJson(String path, {Map<String, String>? query}) async =>
      throw UnimplementedError();
}

ApiResponse okReply(int mantraId, String date, int requested, int accepted, int dailyCount,
        [String? reason]) =>
    ApiResponse(200, {
      'status': 'ok',
      'results': [
        {
          'mantra_id': mantraId,
          'date': date,
          'requested': requested,
          'accepted': accepted,
          'daily_count': dailyCount,
          'reason': reason,
        }
      ]
    });

void main() {
  final fixed = DateTime(2026, 10, 28, 5, 30);
  late MemoryStore store;
  late JapaRepository repo;

  setUp(() {
    store = MemoryStore();
    repo = JapaRepository(store, clock: () => fixed);
  });

  test('presses count instantly and stop at the daily limit', () {
    for (var i = 0; i < 3; i++) {
      expect(repo.press(1, 3), isTrue);
    }
    expect(repo.press(1, 3), isFalse);
    expect(repo.localCount(1), 3);
  });

  test('50 presses are uploaded as ONE request', () async {
    for (var i = 0; i < 50; i++) {
      repo.press(1, 108);
    }
    final api = FakeApi([okReply(1, '2026-10-28', 50, 50, 50)]);
    final out = await repo.sync(api);
    expect(out.status, SyncStatus.synced);
    expect(api.sent.length, 1);
    expect(api.sent.first['entries'][0]['count'], 50);
    expect(repo.localCount(1), 50);
    expect(repo.unsyncedPresses, 0);
  });

  test('offline failure keeps the count and retries with the SAME batch id', () async {
    for (var i = 0; i < 10; i++) {
      repo.press(1, 108);
    }
    final api = FakeApi([
      const ApiResponse(0, null),
      okReply(1, '2026-10-28', 10, 10, 10),
    ]);
    expect((await repo.sync(api)).status, SyncStatus.offline);
    expect(repo.localCount(1), 10);
    repo.press(1, 108); // pressed while offline
    expect((await repo.sync(api)).status, SyncStatus.synced);
    expect(api.sent[0]['batch_id'], api.sent[1]['batch_id']);
    expect(api.sent[1]['entries'][0]['count'], 10); // retry payload unchanged
    expect(repo.unsyncedPresses, 1); // the offline press is still waiting
  });

  test('server limit wins: phone count is corrected and user is told', () async {
    for (var i = 0; i < 20; i++) {
      repo.press(1, 108);
    }
    final api = FakeApi([okReply(1, '2026-10-28', 20, 8, 108, 'daily_limit_reached')]);
    final out = await repo.sync(api);
    expect(repo.localCount(1), 108);
    expect(out.notices, isNotEmpty);
  });

  test('queue survives an app restart', () async {
    for (var i = 0; i < 7; i++) {
      repo.press(2, 108);
    }
    await Future<void>.delayed(Duration.zero);
    final restarted = JapaRepository(store, clock: () => fixed);
    await restarted.load();
    expect(restarted.localCount(2), 7);
  });

  test('401 keeps the data, 400 drops the unsendable batch', () async {
    repo.press(1, 108);
    final api = FakeApi([const ApiResponse(401, null), const ApiResponse(400, null)]);
    expect((await repo.sync(api)).status, SyncStatus.unauthorized);
    expect(repo.unsyncedPresses, 1);
    expect((await repo.sync(api)).status, SyncStatus.rejected);
    expect(repo.unsyncedPresses, 0);
  });
}
