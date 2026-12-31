import 'package:material_ui/material_ui.dart';

import '../audio/voice.dart';
import 'theme.dart';

/// Puts a speaker button next to a question. It is only there when the device
/// has a Turkish voice.
class ReadAloud extends StatefulWidget {
  const ReadAloud(
    this.text, {
    required this.child,
    this.english = false,
    super.key,
  });

  final String text;
  final Widget child;
  final bool english;

  @override
  State<ReadAloud> createState() => _ReadAloudState();
}

class _ReadAloudState extends State<ReadAloud> {
  final _voice = Voice.instance;

  @override
  void didUpdateWidget(ReadAloud old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _hush(old.text);
  }

  @override
  void dispose() {
    _hush(widget.text);
    super.dispose();
  }

  /// Others listen to the voice, so it stops after this frame.
  void _hush(String text) {
    if (_voice.speaking.value != text) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_voice.speaking.value == text) _voice.stop();
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_voice.available, _voice.speaking]),
    child: widget.child,
    builder: (_, child) => !_voice.available.value
        ? child!
        : Row(
            children: [
              Expanded(child: child!),
              const SizedBox(width: 6),
              SpeakButton(widget.text, english: widget.english),
            ],
          ),
  );
}

/// Reads one text aloud, or stops.
class SpeakButton extends StatelessWidget {
  const SpeakButton(this.text, {this.english = false, super.key});

  final String text;
  final bool english;

  @override
  Widget build(BuildContext context) {
    final voice = Voice.instance;
    return ValueListenableBuilder(
      valueListenable: voice.speaking,
      builder: (_, speaking, _) => IconButton(
        tooltip: speaking == text ? 'Sesi durdur' : 'Sesli oku',
        onPressed: () => voice.toggle(text, english: english),
        style: IconButton.styleFrom(
          backgroundColor: speaking == text
              ? Palette.lamp
              : const Color(0xFF2F7F86),
          foregroundColor: speaking == text ? Palette.ink : Colors.white,
          minimumSize: const Size(48, 48),
        ),
        icon: Icon(
          speaking == text
              ? Icons.stop_rounded
              : Icons.record_voice_over_rounded,
        ),
      ),
    );
  }
}
