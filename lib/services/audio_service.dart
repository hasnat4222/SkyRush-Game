import 'package:flutter/services.dart';
import 'storage_service.dart';

class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();
  static const MethodChannel _channel = MethodChannel(
    'com.example.skyrush/sound',
  );

  bool _enabled = true;
  final Map<String, int> _lastPlayedMicros = {};

  bool get enabled => _enabled;

  Future<void> initialize() async {
    _enabled = StorageService.instance.soundEnabled;
    try {
      await _channel.invokeMethod<void>('setEnabled', {'enabled': _enabled});
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    if (!enabled) _lastPlayedMicros.clear();
    await StorageService.instance.setSoundEnabled(enabled);
    try {
      await _channel.invokeMethod<void>('setEnabled', {'enabled': enabled});
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  Future<void> play(String name) async {
    if (!_enabled) return;
    final now = DateTime.now().microsecondsSinceEpoch;
    final cooldown = switch (name) {
      'coin' => 110000,
      'power_up' => 180000,
      'collision' => 260000,
      _ => 65000,
    };
    final previous = _lastPlayedMicros[name];
    if (previous != null && now - previous < cooldown) return;
    _lastPlayedMicros[name] = now;
    try {
      await _channel.invokeMethod<void>('play', {'name': name});
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }
}
