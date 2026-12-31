import 'package:flutter/foundation.dart';

/// Reads questions aloud. Silent as is; the device's own voice is plugged in by
/// [main], so tests do not need the plugin.
class Voice {
  static Voice instance = Voice();

  /// Whether this device can read Turkish. The buttons are hidden otherwise.
  final ValueNotifier<bool> available = ValueNotifier(false);

  /// What is being read now, if anything.
  final ValueNotifier<String?> speaking = ValueNotifier(null);

  void speak(String text, {bool english = false}) {}

  void stop() {}

  /// Reads [text], or stops when it is being read already.
  void toggle(String text, {bool english = false}) =>
      speaking.value == text ? stop() : speak(text, english: english);

  /// Signs as they are said.
  static String spoken(String text) => text
      .replaceAll(RegExp(r'\( *\)|…(?=\s)|▢|___'), ' boşluk ')
      .replaceAllMapped(
        RegExp(r'(\d+) tam (\d+)/(\d+)'),
        (m) => '${m[1]} tam ${m[2]} bölü ${m[3]}',
      )
      .replaceAllMapped(RegExp(r'(\d+)/(\d+)'), (m) => '${m[1]} bölü ${m[2]}')
      .replaceAllMapped(
        RegExp('[⁻⁰¹²³⁴⁵⁶⁷⁸⁹]+'),
        (m) =>
            ' üssü ${m[0]!.replaceAll('⁻', 'eksi ').split('').map((c) {
              final i = '⁰¹²³⁴⁵⁶⁷⁸⁹'.indexOf(c);
              return i == -1 ? c : '$i';
            }).join()} ',
      )
      // Thousands are written with a dot, which is not the end of a sentence.
      .replaceAllMapped(RegExp(r'(\d)\.(?=\d{3})'), (m) => m[1]!)
      .replaceAll('×', ' çarpı ')
      .replaceAll('·', ' çarpı ')
      .replaceAll('÷', ' bölü ')
      .replaceAll('−', ' eksi ')
      .replaceAll('+', ' artı ')
      .replaceAll('=', ' eşittir ')
      .replaceAll('→', ' ')
      .replaceAll(RegExp(' +'), ' ')
      .trim();
}
