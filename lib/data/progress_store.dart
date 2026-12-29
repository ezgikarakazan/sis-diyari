import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/progress.dart';

/// Holds the current progress. On its own it only keeps it in memory, which is
/// what tests use.
class ProgressStore extends ValueNotifier<Progress> {
  ProgressStore([super.value = const Progress()]);

  /// The current day. Tests replace it.
  int Function() today = () => dayNumber(DateTime.now());

  /// Seconds since 1970, for the field. Tests replace it too.
  int Function() seconds = () => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  void update(Progress Function(Progress now) change) => value = change(value);
}

/// Keeps progress on the device, and never sends it anywhere.
class DeviceProgressStore extends ProgressStore {
  DeviceProgressStore._(this._preferences, super.value) {
    addListener(_save);
  }

  static const _key = 'progress';

  /// Unreadable data is set aside here instead of being overwritten.
  static const _brokenKey = 'progress_broken';

  final SharedPreferencesAsync _preferences;
  Future<void> _writing = Future.value();

  /// Resolves once everything so far is written.
  @visibleForTesting
  Future<void> get written => _writing;

  static Future<ProgressStore> open() async {
    try {
      final preferences = SharedPreferencesAsync();
      final text = await preferences.getString(_key);
      var progress = const Progress();
      if (text != null) {
        try {
          progress = Progress.fromJson(
            jsonDecode(text) as Map<String, Object?>,
          );
        } on Object catch (error) {
          debugPrint('Could not read progress: $error');
          await preferences.setString(_brokenKey, text);
        }
      }
      return DeviceProgressStore._(preferences, progress);
    } on Object catch (error) {
      // Without storage the game is still playable, just not remembered.
      debugPrint('Storage is unavailable: $error');
      return ProgressStore();
    }
  }

  void _save() {
    final text = jsonEncode(value.toJson());
    // One after another, so an older state never lands on top of a newer one.
    _writing = _writing.then((_) async {
      try {
        await _preferences.setString(_key, text);
      } on Object catch (error) {
        debugPrint('Could not save progress: $error');
      }
    });
  }
}
