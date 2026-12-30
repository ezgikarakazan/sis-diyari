import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/castles.dart';
import '../data/progress_store.dart';
import '../domain/battle.dart';
import '../domain/progress.dart';
import '../domain/question.dart';
import 'duel_view.dart';
import 'theme.dart';

/// One question on a topic, usually from a foggy page. Pops with true when the
/// topic is learned, false when it was answered, and null when it was missed.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({required this.store, required this.page, super.key})
    : castleId = null,
      topic = null;

  /// A topic that is not foggy, just to get better at it.
  const PracticeScreen.topic({
    required this.store,
    required String this.castleId,
    required String this.topic,
    super.key,
  }) : page = null;

  final ProgressStore store;
  final FoggyPage? page;
  final String? castleId;
  final String? topic;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late final Battle battle = switch (widget.page) {
    final page? => widget.store.value.startPractice(
      castleById(page.castleId)!,
      page,
    )..choose(Difficulty.easy),
    null => widget.store.value.startExamQuestion(
      castleById(widget.castleId!)!,
      widget.topic!,
    )..choose(Difficulty.medium),
  };

  @override
  void initState() {
    super.initState();
    GameAudio.instance.music(Music.question);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: DuelView(
      battle: battle,
      practice: true,
      onAnswered: (result) => widget.store.update(
        (now) => now.afterAnswer(
          battle,
          result,
          widget.store.today(),
          practice: true,
        ),
      ),
      onWon: () => Navigator.of(context).pop(battle.learnedTopic != null),
      onContinue: () => Navigator.of(context).pop(),
    ),
  );
}
