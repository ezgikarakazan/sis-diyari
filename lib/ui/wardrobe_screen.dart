import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../data/progress_store.dart';
import '../domain/progress.dart';
import '../domain/ware.dart';
import 'commander_picture.dart';
import 'game_widgets.dart';
import 'side_screen.dart';
import 'theme.dart';
import 'village_widgets.dart';

/// Cloaks and banners. A tap tries something on, the button buys or keeps it.
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  /// The colour of each choice; the first ones are the commander's own.
  static const _colors = {
    'cloak': Color(0xFF2F5F52),
    'banner': Color(0xFFD08A2B),
    'cloak_red': Color(0xFF9C2F47),
    'cloak_blue': Color(0xFF3553A6),
    'cloak_purple': Color(0xFF75479C),
    'banner_red': Color(0xFFC8324B),
    'banner_teal': Color(0xFF2FA9B0),
    'banner_purple': Color(0xFF8D4FC4),
  };

  /// Tried on, by kind. A null value is the commander's own.
  late final Map<WareKind, Ware?> _tried = {
    for (final kind in [WareKind.cloak, WareKind.banner]) kind: _worn(kind),
  };
  var _last = WareKind.cloak;

  Progress get _progress => widget.store.value;
  Ware? _worn(WareKind kind) =>
      _progress.worn.where((ware) => ware.kind == kind).firstOrNull;

  void _try(WareKind kind, Ware? ware) {
    GameAudio.instance.play(Sfx.tap);
    setState(() {
      _last = kind;
      _tried[kind] = ware;
    });
    // What is owned is simply put on.
    if (ware == null) {
      widget.store.update((now) => now.takeOff(kind));
    } else if (_progress.wares.contains(ware)) {
      widget.store.update((now) => now.wear(ware));
    }
  }

  void _buy(Ware ware) {
    widget.store.update((now) => now.get(ware));
    GameAudio.instance
      ..play(Sfx.coins)
      ..play(Sfx.freed);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final wanted = _tried[_last];
    final owned = wanted == null || _progress.wares.contains(wanted);
    return SideScreen(
      title: 'Komutanı giydir',
      gold: _progress.gold,
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Center(
              child: AspectRatio(
                aspectRatio: 556 / 929,
                child: CommanderPicture(
                  preview: _tried.values.nonNulls.toSet(),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _row('Pelerin', WareKind.cloak),
                    const SizedBox(height: 12),
                    _row('Sancak', WareKind.banner),
                    const SizedBox(height: 14),
                    if (owned)
                      const CrowSays('Çok yakıştı Komutanım!')
                    else ...[
                      GameButton.text(
                        '${wanted.price} altına al',
                        sound: null,
                        onTap: _progress.canGet(wanted)
                            ? () => _buy(wanted)
                            : null,
                      ),
                      if (_progress.gold < wanted.price)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '${wanted.price - _progress.gold} altın daha '
                            'gerek.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String title, WareKind kind) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      Row(
        children: [
          for (final ware in [null, ...Ware.of(kind)])
            Expanded(child: _choice(title, kind, ware)),
        ],
      ),
    ],
  );

  Widget _choice(String title, WareKind kind, Ware? ware) {
    final chosen = _tried[kind] == ware;
    final owned = ware == null || _progress.wares.contains(ware);
    final name = ware?.label ?? 'İlk günkü';
    return Tappable(
      label: owned ? '$title: $name' : '$title: $name, ${ware.price} altın',
      onTap: () => _try(kind, ware),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _colors[ware?.picture ?? kind.name],
              border: Border.all(
                color: chosen ? Palette.lamp : const Color(0x99FFFFFF),
                width: chosen ? 5 : 2,
              ),
              boxShadow: const [
                BoxShadow(color: Color(0x66000000), blurRadius: 6),
              ],
            ),
            child: chosen
                ? const Icon(Icons.check_rounded, size: 28)
                : owned
                ? null
                : const Icon(Icons.lock_rounded, size: 20),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: SignTag(owned ? name : '${ware.price} altın'),
          ),
        ],
      ),
    );
  }
}
