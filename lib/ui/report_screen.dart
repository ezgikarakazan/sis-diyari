import 'package:material_ui/material_ui.dart';

import '../content/castles.dart';
import '../data/progress_store.dart';
import '../domain/progress.dart';
import 'game_widgets.dart';
import 'side_screen.dart';
import 'theme.dart';

/// Holding a button for a while keeps the parents' page out of the game's way.
/// There is nothing secret behind it.
class ParentGate extends StatefulWidget {
  const ParentGate({super.key});

  /// True when the button was held long enough.
  static Future<bool> pass(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => const Dialog(
          backgroundColor: Colors.transparent,
          child: SizedBox(width: 440, child: ParentGate()),
        ),
      ) ??
      false;

  @override
  State<ParentGate> createState() => _ParentGateState();
}

class _ParentGateState extends State<ParentGate>
    with SingleTickerProviderStateMixin {
  late final _hold =
      AnimationController(
        vsync: this,
        duration: const Duration(seconds: 3),
        // The wait is the point, so it stays when motion is turned off.
        animationBehavior: AnimationBehavior.preserve,
      )..addStatusListener((status) {
        if (status.isCompleted) Navigator.of(context).pop(true);
      });

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GamePanel(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Veliler için',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Palette.lamp,
            ),
          ),
          const Text(
            'Bu sayfa çocuğunuzun hangi konularda iyi olduğunu gösterir. '
            'Açmak için düğmeyi üç saniye basılı tutun.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16.5, height: 1.3),
          ),
          const SizedBox(height: 12),
          Semantics(
            button: true,
            label: 'Üç saniye basılı tutun',
            onLongPress: () => Navigator.of(context).pop(true),
            excludeSemantics: true,
            child: Listener(
              onPointerDown: (_) => _hold.forward(),
              onPointerUp: (_) => _hold.reverse(),
              onPointerCancel: (_) => _hold.reverse(),
              child: AnimatedBuilder(
                animation: _hold,
                builder: (_, _) => Container(
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      colors: const [
                        Palette.lamp,
                        Palette.lamp,
                        Color(0xFF2F7F86),
                        Color(0xFF2F7F86),
                      ],
                      stops: [0, _hold.value, _hold.value, 1],
                    ),
                  ),
                  child: const Text(
                    'Basılı tutun',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: TextButton.styleFrom(minimumSize: const Size(120, 48)),
            child: const Text('Vazgeç', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    ),
  );
}

/// How well a topic is known, from first tries only.
enum Mastery {
  untried('Henüz az soru', Color(0xFF9DB2B6)),
  weak('Destek ister', Color(0xFFF08A5D)),
  growing('Gelişiyor', Color(0xFFFFC145)),
  strong('İyi', Color(0xFF7ED957));

  const Mastery(this.label, this.color);

  final String label;
  final Color color;

  /// Fewer answers than this say nothing yet.
  static const enough = 4;

  static Mastery of(TopicRecord record) => record.asked < enough
      ? untried
      : record.share < .5
      ? weak
      : record.share < .8
      ? growing
      : strong;
}

/// The parents' page. Everything on it stays on this device.
class ReportScreen extends StatelessWidget {
  const ReportScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  Widget build(BuildContext context) {
    final progress = store.value;
    final grade = progress.grade!;
    final rows = [
      for (final castle in openSubjects(progress))
        for (final topic in {for (final t in castle.templates) t.topic})
          (subjectOf(castle), topic, progress.topic(castle.id, topic)),
    ];
    final weak = [
      for (final row in rows)
        if (Mastery.of(row.$3) == Mastery.weak) row,
    ]..sort((a, b) => a.$3.share.compareTo(b.$3.share));
    final asked = rows.fold(0, (sum, row) => sum + row.$3.asked);
    final right = rows.fold(0, (sum, row) => sum + row.$3.right);
    final exams = progress.exams.where((exam) => exam.grade == grade);
    return SideScreen(
      title: 'Veli raporu, $grade. sınıf',
      child: ListView(
        children: [
          _note(
            asked == 0
                ? 'Henüz soru çözülmedi. Birkaç savaştan sonra konular burada '
                      'görünür.'
                : '$asked sorunun $right tanesi ilk denemede doğru '
                      '(%${(100 * right / asked).round()}). '
                      '${rows.every((row) => Mastery.of(row.$3) == Mastery.untried)
                          ? 'Konular için henüz az soru çözüldü.'
                          : weak.isEmpty
                          ? 'Şu an destek isteyen bir konu görünmüyor.'
                          : 'En çok destek isteyen: ${weak.take(3).map((row) => row.$2).join(', ')}.'}',
          ),
          if (exams.isNotEmpty)
            _note(
              'Büyük Kuşatma sonuçları: '
              '${exams.map((e) => '${e.right}/${e.total}').join(', ')}',
            ),
          for (final subject in {for (final row in rows) row.$1}) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 0, 4),
              child: Text(
                subject,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: Palette.lamp,
                ),
              ),
            ),
            for (final (_, topic, record) in rows.where((r) => r.$1 == subject))
              _topic(topic, record),
          ],
          _note(
            'Yalnızca ilk denemeler sayılır, ipucuyla bulunan cevap sayılmaz. '
            'Bilgiler bu cihazda kalır, hiçbir yere gönderilmez.',
          ),
          _note(
            'Gizlilik politikası: Sis Diyarı hiçbir kişisel bilgi toplamaz. '
            'Hesap, reklam, satın alma ve takip aracı yoktur. Cihazda yalnızca '
            'oyunun ilerlemesi saklanır. “Baştan başla” ilerlemeyi, oyunu '
            'kaldırmak ise bütün kayıtları siler. Cihazda Android yedeklemesi '
            'açıksa kayıt, kendi Google hesabınıza yedeklenebilir. Metnin '
            'tamamı oyunun Google Play sayfasındadır.',
          ),
        ],
      ),
    );
  }

  Widget _note(String text) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    decoration: BoxDecoration(
      color: Palette.paper,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: Palette.ink,
      ),
    ),
  );

  Widget _topic(String topic, TopicRecord record) {
    final mastery = Mastery.of(record);
    return Semantics(
      label:
          '$topic: ${mastery.label}, ${record.asked} soruda '
          '${record.right} doğru',
      excludeSemantics: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xD90D242B),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Text(
                topic,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: record.share,
                  minHeight: 12,
                  color: mastery.color,
                  backgroundColor: const Color(0x33FFFFFF),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 44,
              child: Text(
                '${record.right}/${record.asked}',
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 15),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 110,
              child: Text(
                mastery.label,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: mastery.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
