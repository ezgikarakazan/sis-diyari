import 'package:material_ui/material_ui.dart';

import '../audio/voice.dart';
import '../content/word_book.dart';
import '../domain/progress.dart';
import '../domain/question.dart';
import 'read_aloud.dart';
import 'side_screen.dart';
import 'theme.dart';

/// The word book: idioms, proverbs and words from questions that were answered
/// correctly. The others are still under the fog.
class WordBookScreen extends StatelessWidget {
  const WordBookScreen({required this.progress, super.key});

  final Progress progress;

  @override
  Widget build(BuildContext context) {
    final (known, all) = wordCount(progress, progress.grade!);
    return SideScreen(
      title: 'Söz defteri: $known / $all',
      back: 'Köye dön',
      child: ListView(
        children: [
          if (known == 0)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Türkçe kalelerinde doğru bildiğin deyimler, atasözleri ve '
                'sözcükler bu deftere yazılır.',
                style: TextStyle(fontSize: 16, height: 1.3),
              ),
            ),
          for (final MapEntry(key: topic, value: notes) in wordBook(
            progress.grade!,
          ).entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 6),
              child: Text(
                topic,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Palette.lamp,
                ),
              ),
            ),
            _page(notes),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _page(List<WordNote> notes) {
    final known = [
      for (final note in notes)
        if (progress.words.contains(note.word)) note,
    ];
    final left = notes.length - known.length;
    return LayoutBuilder(
      builder: (_, box) {
        final columns = (box.maxWidth / 300).floor().clamp(1, 4);
        final width = (box.maxWidth - 8 * (columns - 1)) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final note in known)
              SizedBox(width: width, child: _card(note)),
            if (left > 0)
              Container(
                width: width,
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0x800D242B),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_rounded, color: Palette.fog),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '$left söz daha sisin altında',
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFFC3D3D5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _card(WordNote note) => Container(
    padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
    decoration: BoxDecoration(
      color: Palette.paper,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note.word,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: Palette.ink,
                ),
              ),
              Text(
                note.meaning,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.25,
                  color: Palette.ink,
                ),
              ),
            ],
          ),
        ),
        ValueListenableBuilder(
          valueListenable: Voice.instance.available,
          builder: (_, available, _) => available
              ? SpeakButton('${note.word}. ${note.meaning}')
              : const SizedBox(),
        ),
      ],
    ),
  );
}
