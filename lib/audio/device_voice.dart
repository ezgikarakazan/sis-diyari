import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'voice.dart';

/// The Turkish voice that comes with the device. Nothing leaves the device
/// through the game.
class DeviceVoice extends Voice {
  DeviceVoice() {
    unawaited(_prepare());
  }

  final _tts = FlutterTts();

  /// A little slower than usual, for listeners who read along. Browsers count
  /// the pace in another way.
  static const _pace = kIsWeb ? 1.0 : .45;

  /// Browsers on Android write the language with an underscore.
  static const _names = ['tr-TR', if (kIsWeb) 'tr_TR'];

  String _turkish = _names.first;
  static const _english = 'en-US';
  var _inEnglish = false;

  /// Falls back to Turkish on a device without an English voice.
  Future<void> _use({required bool english}) async {
    if (english == _inEnglish) return;
    if (english && await _tts.isLanguageAvailable(_english) != true) return;
    await _tts.setLanguage(english ? _english : _turkish);
    _inEnglish = english;
  }

  Future<void> _prepare() async {
    try {
      _tts
        ..setCompletionHandler(_ended)
        ..setCancelHandler(_ended)
        ..setErrorHandler((_) => _ended());
      // Browsers list their voices a little later.
      for (var i = 0; i < 6; i++) {
        for (final name in _names) {
          if (await _tts.isLanguageAvailable(name) != true) continue;
          await _tts.setLanguage(name);
          _turkish = name;
          available.value = true;
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 700));
      }
    } on Object catch (error) {
      debugPrint('No voice: $error');
    }
  }

  void _ended() => speaking.value = null;

  @override
  void speak(String text, {bool english = false, Role role = Role.narrator}) {
    final busy = speaking.value != null;
    speaking.value = text;
    unawaited(
      _quietly(() async {
        await _tts.stop();
        // Stopping reports an end a moment later. It belongs to the text
        // before, and a browser stays silent until then.
        if (busy) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
        }
        speaking.value = text;
        await _use(english: english);
        await _tts.setPitch(role.pitch);
        await _tts.setSpeechRate(_pace * role.pace);
        await _tts.speak(
          english ? text.replaceAll('___', ', ,') : Voice.spoken(text),
        );
      }),
    );
  }

  @override
  void stop() {
    if (speaking.value == null) return;
    speaking.value = null;
    unawaited(_quietly(_tts.stop));
  }

  Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error) {
      debugPrint('Could not speak: $error');
      _ended();
    }
  }
}
