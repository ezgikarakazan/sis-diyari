import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/exam_plan.dart';
import '../data/progress_store.dart';
import '../domain/progress.dart';
import '../domain/week_quest.dart';
import 'class_screen.dart';
import 'exam_screen.dart';
import 'game_widgets.dart';
import 'side_screen.dart';
import 'theme.dart';
import 'versus_screen.dart';

/// Everything that never runs out: the quest of the week, the Büyük Kuşatma,
/// training, class tests and the race for two.
class QuestScreen extends StatefulWidget {
  const QuestScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  State<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends State<QuestScreen> {
  Progress get _progress => widget.store.value;

  @override
  void initState() {
    super.initState();
    widget.store.update((now) => now.startWeek(widget.store.today()));
  }

  Future<void> _open(Widget screen) async {
    GameAudio.instance.play(Sfx.tap);
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => screen));
    if (!mounted) return;
    GameAudio.instance.music(Music.camp);
    widget.store.update((now) => now.startWeek(widget.store.today()));
    setState(() {});
  }

  void _claim() {
    GameAudio.instance
      ..play(Sfx.victory)
      ..play(Sfx.coins);
    setState(() => widget.store.update((now) => now.claimWeek()));
  }

  @override
  Widget build(BuildContext context) => SideScreen(
    title: 'Görevler',
    gold: _progress.gold,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: SingleChildScrollView(child: _week())),
        const SizedBox(width: 14),
        Expanded(
          flex: 6,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _entry(
                  Icons.shield_rounded,
                  'Büyük Kuşatma',
                  '$examLength soruluk deneme. Bütün dersler karışık gelir.'
                      '${_best()}',
                  () => _open(ExamScreen(store: widget.store)),
                ),
                _entry(
                  Icons.fitness_center_rounded,
                  'Antrenman',
                  'Hiç bitmeyen sorular. En çok zorlandığın konular önce '
                      'gelir.',
                  () => _open(ExamScreen.training(store: widget.store)),
                ),
                _entry(
                  Icons.groups_rounded,
                  'İki kişilik yarış',
                  'Aynı ekranda bir arkadaşınla yarış.',
                  () => _open(VersusScreen(grade: _progress.grade!)),
                ),
                _entry(
                  Icons.school_rounded,
                  'Sınıf testi',
                  'Öğretmeninin verdiği kodu yaz.',
                  () => _open(ClassScreen(store: widget.store)),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  /// The best exam of this school year, as a share, because exams used to be
  /// shorter.
  String _best() {
    final exams = _progress.exams.where((e) => e.grade == _progress.grade);
    if (exams.isEmpty) return '';
    final best = exams.reduce(
      (a, b) => b.right / b.total > a.right / a.total ? b : a,
    );
    return ' En iyin: ${best.right}/${best.total}.';
  }

  Widget _week() {
    final week = _progress.week!;
    final done = week.isDone(_progress);
    final left = WeekQuest.daysLeft(widget.store.today());
    return GamePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Haftalık görev',
            style: TextStyle(
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: Palette.lamp,
            ),
          ),
          Text(
            week.claimed
                ? 'Bu haftanın görevi tamam! Pazartesi yenisi gelir.'
                : left == 1
                ? 'Bugün son gün. Yarın yeni görev gelir.'
                : 'Bitmesine $left gün var. Yetişmezse bir şey kaybetmezsin.',
            style: const TextStyle(fontSize: 14.5, height: 1.25),
          ),
          for (final goal in week.starts.keys)
            _goal(
              goal,
              week.claimed ? goal.target : week.reached(goal, _progress),
            ),
          const SizedBox(height: 10),
          if (done && !week.claimed)
            GameButton.text('Ödülü al', onTap: _claim)
          else if (!week.claimed)
            const Text(
              'Ödül: ${WeekQuest.gold} altın ve 1 tohum sandığı',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Palette.lamp,
              ),
            ),
        ],
      ),
    );
  }

  Widget _goal(Goal goal, int reached) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                reached == goal.target
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 21,
                color: Palette.lamp,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  goal.label,
                  style: const TextStyle(
                    fontSize: 16.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$reached/${goal.target}',
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: reached / goal.target,
              minHeight: 9,
              borderRadius: BorderRadius.circular(5),
              color: Palette.lamp,
              backgroundColor: const Color(0x44FFFFFF),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _entry(
    IconData icon,
    String title,
    String about,
    VoidCallback onTap,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: GameButton(
      onTap: onTap,
      color: const Color(0xFF2F7F86),
      ink: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 34, color: Palette.lamp),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  about,
                  style: const TextStyle(fontSize: 14.5, height: 1.2),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
