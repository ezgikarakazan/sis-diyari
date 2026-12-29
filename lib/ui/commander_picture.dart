import 'package:material_ui/material_ui.dart';

import '../domain/ware.dart';

/// The commander in the clothes the player chose. The colours are laid over the
/// picture, so there is one overlay for each cloak and banner.
class CommanderPicture extends StatelessWidget {
  const CommanderPicture({
    this.tint = Colors.white,
    this.opacity = 1,
    this.preview,
    super.key,
  });

  /// What is worn in every scene. The app keeps it up to date.
  static final worn = ValueNotifier<Set<Ware>>(const {});

  final Color tint;
  final double opacity;

  /// Clothes to show instead, for trying them on.
  final Set<Ware>? preview;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: worn,
    builder: (_, worn, _) => Stack(
      fit: StackFit.expand,
      children: [
        _layer('commander'),
        for (final ware in preview ?? worn) _layer(ware.picture),
      ],
    ),
  );

  Widget _layer(String name) => Image.asset(
    'assets/images/$name.webp',
    fit: BoxFit.fill,
    color: tint,
    colorBlendMode: BlendMode.modulate,
    opacity: AlwaysStoppedAnimation(opacity),
    gaplessPlayback: true,
    excludeFromSemantics: true,
  );
}
