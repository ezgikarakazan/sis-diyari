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

  /// Browsers on Android write the language with an underscore.
  static const _names = ['tr-TR', if (kIsWeb) 'tr_TR'];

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
          // A little slower than usual, for listeners who read along.
          if (!kIsWeb) await _tts.setSpeechRate(.45);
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
  void speak(String text) {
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
        await _tts.speak(Voice.spoken(text));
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
