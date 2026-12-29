import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/castles.dart';
import '../data/progress_store.dart';
import '../domain/battle.dart';
import '../domain/progress.dart';
import '../domain/question.dart';
import 'duel_view.dart';
import 'theme.dart';

/// One question on a foggy page. Pops with true when the topic is learned,
/// false when it was answered, and null when it was missed.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({required this.store, required this.page, super.key});

  final ProgressStore store;
  final FoggyPage page;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late final Battle battle = widget.store.value.startPractice(
    castleById(widget.page.castleId)!,
    widget.page,
  )..choose(Difficulty.easy);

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
