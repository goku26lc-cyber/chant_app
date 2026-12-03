import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:volume_controller/volume_controller.dart';

/// One "press" event per click of the selfie / counter button, on both OSes.
/// Selfie remotes pair as Bluetooth keyboards and send a VOLUME-UP key, so
/// listening to the volume keys covers them.
abstract class ShutterInput {
  Stream<void> get presses;
  Future<void> start();
  Future<void> stop();

  factory ShutterInput.forPlatform() =>
      Platform.isIOS ? IosVolumeShutter() : AndroidKeyShutter();
}

/// Android: MainActivity.java forwards KEYCODE_VOLUME_* through this channel.
class AndroidKeyShutter implements ShutterInput {
  static const MethodChannel _channel = MethodChannel('volume_key_channel');
  final StreamController<void> _out = StreamController<void>.broadcast();

  @override
  Stream<void> get presses => _out.stream;

  @override
  Future<void> start() async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onVolumeKeyPressed') _out.add(null);
    });
    await _channel.invokeMethod('startListening');
  }

  @override
  Future<void> stop() async {
    await _channel.invokeMethod('stopListening');
    _channel.setMethodCallHandler(null);
  }
}

/// iOS has no key-down hook for volume buttons, so we watch the system volume.
/// Problem: at 100% (or 0%) another press changes nothing and would be missed.
/// Fix: park the volume at 50% and put it back to 50% after every press.
class IosVolumeShutter implements ShutterInput {
  static const double _center = 0.5;
  final StreamController<void> _out = StreamController<void>.broadcast();
  final VolumeController _vc = VolumeController();
  double? _original;
  bool _active = false;

  @override
  Stream<void> get presses => _out.stream;

  @override
  Future<void> start() async {
    _original = await _vc.getVolume();
    _active = true;
    await _vc.setVolume(_center, showSystemUI: false);
    _vc.listener((double v) async {
      if (!_active) return;
      if ((v - _center).abs() < 0.001) return; // our own reset, ignore
      _out.add(null);
      await _vc.setVolume(_center, showSystemUI: false);
    });
  }

  @override
  Future<void> stop() async {
    _active = false;
    _vc.removeListener();
    final original = _original;
    if (original != null) await _vc.setVolume(original, showSystemUI: false);
  }
}
