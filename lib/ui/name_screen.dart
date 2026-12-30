import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import 'game_widgets.dart';
import 'story_screen.dart';
import 'theme.dart';
import 'world.dart';

/// The end of the second chapter. The Unutturan has misread his own name on an
/// old stone, and the player puts one letter right: Unutturan becomes Umut
/// Turan.
class NameScreen extends StatefulWidget {
  const NameScreen({required this.army, required this.onDone, super.key});

  final int army;
  final VoidCallback onDone;

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  var _part = 0;

  void _next() => setState(() => _part++);

  @override
  Widget build(BuildContext context) => switch (_part) {
    0 => StoryScreen.harbour(
      key: const ValueKey(0),
      army: widget.army,
      onDone: _next,
    ),
    1 => _Stone(onDone: _next),
    _ => StoryScreen.farewell(
      key: const ValueKey(2),
      army: widget.army,
      onDone: widget.onDone,
    ),
  };
}

class _Stone extends StatefulWidget {
  const _Stone({required this.onDone});

  final VoidCallback onDone;

  @override
  State<_Stone> createState() => _StoneState();
}

class _StoneState extends State<_Stone> {
  static const _worn = 'UNUTTURAN';

  /// The letter that was misread, and where the name falls into two.
  static const _place = 1;
  static const _gap = 4;
  static const _letters = ['Ç', 'M', 'K', 'Y'];
  static const _right = 'M';

  final _tried = <String>{};
  String? _last;
  var _found = false;

  void _try(String letter) {
    final found = letter == _right;
    GameAudio.instance.play(found ? Sfx.freed : Sfx.wrong);
    setState(() {
      _last = letter;
      _found = found;
      if (!found) _tried.add(letter);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.deep,
    body: Stack(
      fit: StackFit.expand,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: _found ? 1 : 0),
          duration: pace(context, 1600),
          builder: (_, open, _) => LayoutBuilder(
            builder: (_, box) {
              const camera = .86;
              final view = WorldFrame(box.biggest, camera: camera);
              return World(
                light: .3 + .7 * open,
                fog: .6 * (1 - open),
                camera: camera,
                lantern: open,
                actors: [
                  Placed(
                    Actor.keeper,
                    foot: view.at(.88, .98),
                    height: .62 * view.scale,
                  ),
                ],
              );
            },
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.all(12),
          child: Center(
            child: SizedBox(
              width: 620,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _stone(),
                    const SizedBox(height: 12),
                    CrowSays(
                      _found
                          ? 'Umut Turan! Yıllardır tek bir harf yüzünden '
                                'kendini Unutturan sanmış.'
                          : _tried.isEmpty
                          ? 'Taştaki ikinci harf aşınmış, bizimki onu N '
                                'okumuş. Acaba aslında hangi harfti?'
                          : 'Bu olmadı. Şöyle düşün Komutanım: En karanlık '
                                'gecede bile içimizde yanan şeyin adı ne?',
                    ),
                    const SizedBox(height: 12),
                    _found
                        ? SizedBox(
                            width: 230,
                            child: GameButton.text(
                              'Adını ona söyle',
                              onTap: widget.onDone,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final letter in _letters)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                  ),
                                  child: SizedBox(
                                    width: 74,
                                    child: GameButton.text(
                                      letter,
                                      onTap: _tried.contains(letter)
                                          ? null
                                          : () => _try(letter),
                                    ),
                                  ),
                                ),
                            ],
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

  Widget _stone() {
    final shown = _last == null ? _worn : _worn.replaceRange(1, 2, _last!);
    return Semantics(
      label: _found ? 'Taşta yazan: Umut Turan' : 'Taşta yazan: $_worn',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFC9C0AE), Color(0xFF9A9284), Color(0xFF6F695F)],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF4A463F), width: 4),
          boxShadow: const [
            BoxShadow(
              color: Color(0xAA000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: FittedBox(
          child: Row(
            children: [
              for (final (i, letter) in shown.split('').indexed) ...[
                if (i == _gap)
                  AnimatedContainer(
                    duration: pace(context, 900),
                    curve: Curves.easeInOutCubic,
                    width: _found ? 34 : 0,
                    height: 1,
                  ),
                _letter(letter, i == _place),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _letter(String letter, bool worn) => Container(
    width: 58,
    height: 76,
    alignment: Alignment.center,
    margin: const EdgeInsets.symmetric(horizontal: 2),
    decoration: worn
        ? BoxDecoration(
            color: _found ? Palette.lamp : const Color(0x55332E26),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _found ? Colors.white : Palette.lamp,
              width: 3,
            ),
          )
        : null,
    child: Text(
      letter,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: 58,
        height: 1.1,
        fontWeight: FontWeight.w800,
        color: worn && !_found ? Palette.paper : const Color(0xFF3A352D),
        shadows: worn
            ? null
            : const [Shadow(color: Color(0x99FFFFFF), offset: Offset(0, 2))],
      ),
    ),
  );
}
