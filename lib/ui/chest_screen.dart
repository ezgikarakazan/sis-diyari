import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/chests.dart';
import '../data/progress_store.dart';
import '../domain/battle.dart';
import '../domain/progress.dart';
import 'duel_view.dart';
import 'game_widgets.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// The riddle on a hidden chest. Pops with true once the chest is open, and
/// with false when it stays locked until the next day.
class ChestScreen extends StatefulWidget {
  const ChestScreen({required this.store, required this.chest, super.key});

  final ProgressStore store;
  final Chest chest;

  @override
  State<ChestScreen> createState() => _ChestScreenState();
}

class _ChestScreenState extends State<ChestScreen> {
  late final Battle _battle = widget.store.value.startRiddle(
    chestCastle(widget.chest),
  );
  var _open = false;

  @override
  void initState() {
    super.initState();
    GameAudio.instance.music(Music.question);
  }

  void _answered(AnswerResult result) {
    if (result == AnswerResult.hint) return;
    final right = result == AnswerResult.correct;
    widget.store.update(
      (now) => right
          ? now.openChest(widget.chest.id)
          : now.missChest(widget.chest.id, widget.store.today()),
    );
    if (right) setState(() => _open = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: Stack(
      fit: StackFit.expand,
      children: [
        DuelView(
          battle: _battle,
          practice: true,
          onAnswered: _answered,
          onWon: () => Navigator.of(context).pop(true),
          onContinue: () => Navigator.of(context).pop(false),
          scene: _scene(),
        ),
        SafeArea(
          minimum: const EdgeInsets.all(10),
          child: Align(
            alignment: Alignment.topLeft,
            child: IconButton(
              tooltip: 'Haritaya dön',
              onPressed: () => Navigator.of(context).pop(),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xD90D242B),
                foregroundColor: Palette.paper,
                minimumSize: const Size(48, 48),
              ),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _scene() => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        'assets/images/pasture.webp',
        fit: BoxFit.cover,
        alignment: const Alignment(0, .5),
        excludeFromSemantics: true,
      ),
      LayoutBuilder(
        builder: (_, box) {
          final size = box.maxHeight * .46;
          return Stack(
            children: [
              if (_open)
                Positioned(
                  left: box.maxWidth / 2 - size,
                  top: box.maxHeight * .52 - size,
                  width: size * 2,
                  height: size * 2,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [Color(0xCCFFE9A8), Color(0x00FFC145)],
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: box.maxWidth / 2 - size / 2,
                top: box.maxHeight * .54 - size / 2,
                width: size,
                height: size,
                child: AnimatedScale(
                  scale: _open ? 1.12 : 1,
                  duration: pace(context, 500),
                  curve: Curves.elasticOut,
                  child: SheetPicture(
                    'chest',
                    columns: 2,
                    column: _open ? 1 : 0,
                  ),
                ),
              ),
              if (_open)
                Align(
                  alignment: const Alignment(0, .72),
                  child: SignTag(
                    '+${Progress.chestGold} altın ve bir tohum sandığı',
                    bright: true,
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}
