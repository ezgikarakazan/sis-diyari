import 'package:material_ui/material_ui.dart';

import '../data/progress_store.dart';
import '../domain/progress.dart';
import 'game_widgets.dart';
import 'theme.dart';
import 'world.dart';

/// Asks for the school year, so the questions match it. Shown before the story
/// and whenever the player wants to change it.
class GradeScreen extends StatefulWidget {
  const GradeScreen({required this.store, required this.onDone, super.key});

  final ProgressStore store;
  final VoidCallback onDone;

  @override
  State<GradeScreen> createState() => _GradeScreenState();
}

class _GradeScreenState extends State<GradeScreen> {
  int? get _current => widget.store.value.grade;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheWorld(context);
  }

  void _pick(int grade) {
    widget.store.update((now) => now.inGrade(grade, widget.store.today()));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (_, box) {
            const camera = .3;
            final view = WorldFrame(box.biggest, camera: camera);
            return World(
              light: .3,
              fog: .5,
              camera: camera,
              actors: [
                Placed(
                  Actor.crow,
                  foot: view.at(.10, .98),
                  height: .42 * view.scale,
                ),
              ],
            );
          },
        ),
        SafeArea(
          minimum: const EdgeInsets.all(12),
          child: Center(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Parchment(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _current == null
                                ? 'Hoş geldin Komutanım!'
                                : 'Hangi diyara gidelim?',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Text(
                            'Kaçıncı sınıfsın?',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 27,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        for (final grade in Progress.grades) ...[
                          if (grade != Progress.grades.first)
                            const SizedBox(width: 12),
                          Expanded(child: _button(grade)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _current == null
                          ? 'Sorular sınıfına göre gelir. Sonra '
                                'değiştirebilirsin.'
                          : 'Kazandıkların silinmez. Her sınıfın kaleleri '
                                'ayrıdır.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        shadows: [Shadow(blurRadius: 8)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _button(int grade) => Semantics(
    selected: grade == _current,
    child: GameButton(
      onTap: () => _pick(grade),
      color: grade == _current ? Palette.lamp : const Color(0xFF2F7F86),
      ink: grade == _current ? Palette.ink : Colors.white,
      child: MergeSemantics(
        child: Column(
          children: [
            Text(
              '$grade.',
              textScaler: TextScaler.noScaling,
              style: const TextStyle(
                fontSize: 46,
                height: 1.05,
                fontWeight: FontWeight.w800,
              ),
            ),
            const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'sınıf',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
