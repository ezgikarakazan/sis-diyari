import 'package:material_ui/material_ui.dart';

import '../data/progress_store.dart';
import '../domain/medal.dart';
import 'side_screen.dart';
import 'theme.dart';

/// The badge book: every badge, and how far the player has come with it.
class MedalScreen extends StatefulWidget {
  const MedalScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  State<MedalScreen> createState() => _MedalScreenState();
}

class _MedalScreenState extends State<MedalScreen> {
  /// Badges earned since the book was last open.
  late final Set<Medal> _new;

  static const _icons = {
    Medal.spark: Icons.local_fire_department_rounded,
    Medal.lantern: Icons.lightbulb_rounded,
    Medal.sage: Icons.school_rounded,
    Medal.poet: Icons.menu_book_rounded,
    Medal.reader: Icons.auto_stories_rounded,
    Medal.archer: Icons.gps_fixed_rounded,
    Medal.region: Icons.flag_rounded,
    Medal.castle: Icons.castle_rounded,
    Medal.land: Icons.public_rounded,
    Medal.horizon: Icons.sailing_rounded,
    Medal.friend: Icons.favorite_rounded,
    Medal.harvest: Icons.eco_rounded,
    Medal.farmer: Icons.agriculture_rounded,
    Medal.sale: Icons.storefront_rounded,
    Medal.merchant: Icons.paid_rounded,
    Medal.feast: Icons.restaurant_rounded,
    Medal.baker: Icons.bakery_dining_rounded,
    Medal.herd: Icons.pets_rounded,
    Medal.teacher: Icons.cast_for_education_rounded,
    Medal.scientist: Icons.science_rounded,
    Medal.loyal: Icons.event_available_rounded,
    Medal.hunter: Icons.key_rounded,
    Medal.builder: Icons.cottage_rounded,
    Medal.architect: Icons.architecture_rounded,
    Medal.siege: Icons.shield_rounded,
  };

  @override
  void initState() {
    super.initState();
    _new = widget.store.value.newMedals.toSet();
    if (_new.isEmpty) return;
    // After this frame, because others listen to the store.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.store.update(
        (now) => now.copyWith(medalsSeen: {...now.medalsSeen, ..._new}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.store.value;
    final earned = Medal.values.where((m) => m.isEarned(progress)).length;
    return SideScreen(
      title: 'Rozet defteri: $earned / ${Medal.values.length}',
      child: GridView(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 206,
          mainAxisExtent: MediaQuery.textScalerOf(context).scale(1) > 1.2
              ? 128
              : 92,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        children: [for (final medal in Medal.values) _card(medal)],
      ),
    );
  }

  Widget _card(Medal medal) {
    final progress = widget.store.value;
    final earned = medal.isEarned(progress);
    final reached = medal.reached(progress);
    return Semantics(
      label:
          '${medal.label}. ${medal.task}. '
          '${earned ? 'Kazanıldı' : '$reached / ${medal.goal}'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xD90D242B),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _new.contains(medal)
                ? Colors.white
                : earned
                ? Palette.lamp
                : const Color(0x33FFFFFF),
            width: earned ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-.35, -.45),
                  colors: earned
                      ? const [
                          Color(0xFFFFF1B8),
                          Color(0xFFFFC94D),
                          Color(0xFFC77C10),
                        ]
                      : const [Color(0xFF5B7378), Color(0xFF33494E)],
                ),
                border: Border.all(
                  color: earned
                      ? const Color(0xFF9A5E08)
                      : const Color(0xFF22363B),
                  width: 3,
                ),
              ),
              child: Icon(
                _icons[medal],
                size: 28,
                color: earned
                    ? const Color(0xFF5A3300)
                    : const Color(0xFF93A9AD),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      medal.label,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: earned ? Palette.lamp : Palette.paper,
                      ),
                    ),
                  ),
                  Text(
                    medal.task,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, height: 1.2),
                  ),
                  if (!earned && medal.goal > 1) ...[
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: reached / medal.goal,
                        minHeight: 6,
                        color: Palette.lamp,
                        backgroundColor: const Color(0x33FFFFFF),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
