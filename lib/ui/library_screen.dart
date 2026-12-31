import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/lessons.dart';
import '../content/readings.dart';
import '../content/word_book.dart';
import '../data/progress_store.dart';
import '../domain/progress.dart';
import 'game_widgets.dart';
import 'practice_screen.dart';
import 'reading_screen.dart';
import 'report_screen.dart';
import 'room.dart';
import 'theme.dart';
import 'village_widgets.dart';
import 'word_book_screen.dart';

/// Inside the library. Every topic of the year is a book on the shelf: golden
/// when it is known well, and foggy when a question was missed. Texts wait on
/// the stand, and the word book lies on the desk.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late final _topics = openTopics(widget.store.value);
  int? _open;
  String? _news;

  Progress get _progress => widget.store.value;

  FoggyPage? _page(Topic topic) => _progress.pages
      .where((p) => p.castleId == topic.castle.id && p.topic == topic.name)
      .firstOrNull;

  Mastery _mastery(Topic topic) =>
      Mastery.of(_progress.topic(topic.castle.id, topic.name));

  Future<T?> _go<T>(Widget screen) async {
    final result = await Navigator.of(context)
        .push<T>(MaterialPageRoute(builder: (_) => screen));
    if (mounted) {
      GameAudio.instance.music(Music.camp);
      setState(() => _open = null);
    }
    return result;
  }

  Future<void> _study(Topic topic) async {
    final page = _page(topic);
    final learned = await _go<bool>(
      page == null
          ? PracticeScreen.topic(
              store: widget.store,
              castleId: topic.castle.id,
              topic: topic.name,
            )
          : PracticeScreen(store: widget.store, page: page),
    );
    if (!mounted) return;
    setState(() {
      _news = page != null && learned == true
          ? 'Sayfa aydınlandı! Bu konu artık sende.'
          : learned == null
          ? 'Olsun. Bu kitabı sis bastı, yarın yeniden bakarız.'
          : page != null
          ? 'Aferin! İki gün sonra bir kez daha bakarsak sis dağılacak.'
          : 'Aferin! Bir kitap daha açalım mı?';
    });
  }

  Future<void> _read() async {
    final right = await _go<int>(ReadingScreen(store: widget.store));
    if (!mounted || right == null) return;
    setState(
      () => _news = right == 0
          ? 'Okudukça kolaylaşır. Metne istediğin zaman dönebilirsin.'
          : 'Güzel okudun! $right soruyu ilk seferde bildin.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final (known, all) = wordCount(_progress, _progress.grade!);
    final texts = readingsOf(_progress.grade!);
    final read = texts.where((t) => _progress.read.contains(t.id)).length;
    final open = _open;
    return Room(
      building: Building.library,
      align: -.7,
      gold: _progress.gold,
      advice:
          _news ??
          (_progress.pages.any((p) => p.due <= widget.store.today())
              ? 'Bazı kitapları sis basmış. Birlikte aydınlatalım mı?'
              : 'Her kitap bir konu. Raftan bir kitap seç ya da kürsüde oku!'),
      bottom: open == null ? null : _panel(_topics[open]),
      children: (space) => [
        for (final (i, topic) in _topics.indexed) _book(i, topic, space),
        _spot(
          space.box(.178, .64, .34, .30),
          'Okuma kürsüsü: $read / ${texts.length}',
          _read,
        ),
        _spot(
          space.box(.845, .68, .46, .26),
          'Söz defteri: $known / $all',
          () => _go<void>(WordBookScreen(progress: _progress)),
        ),
      ],
    );
  }

  /// Two rows on the empty shelf.
  Widget _book(int i, Topic topic, RoomSpace space) {
    final half = (_topics.length / 2).ceil();
    final row = i ~/ half;
    final page = _page(topic);
    final mastery = _mastery(topic);
    final open = _open == i;
    final foot = space.at(
      .345 + (i % half + .5) * .315 / half,
      row == 0 ? .336 : .527,
    );
    // Many books stand a little smaller, so that they do not overlap.
    final height = min(
      space.size.height * .168,
      space.size.width * .315 / half / .41,
    );
    final width = space.size.width * .050;
    return Positioned(
      left: foot.dx - width / 2,
      top: foot.dy - height - (open ? height * .14 : 0),
      width: width,
      height: height,
      child: Tappable(
        label:
            '${topic.name}, '
            '${page != null ? 'sisli' : mastery.label.toLowerCase()}',
        onTap: () {
          GameAudio.instance.play(Sfx.select);
          setState(() {
            _open = open ? null : i;
            _news = null;
          });
        },
        child: Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: .40,
                child: SheetPicture(
                  'spines',
                  columns: 4,
                  column: mastery == Mastery.strong ? 3 : i % 3,
                  tint: page != null
                      ? const Color(0xFF9AA5C4)
                      : mastery == Mastery.untried
                      ? const Color(0xFFD0CCC4)
                      : Colors.white,
                ),
              ),
            ),
            if (page != null)
              const FittedBox(
                child: Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.cloud_rounded,
                    color: Color(0xF2DDE3F5),
                    shadows: [Shadow(blurRadius: 4, color: Palette.ink)],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _spot(Rect rect, String label, VoidCallback onTap) =>
      Positioned.fromRect(
        rect: rect,
        child: Tappable(
          label: label,
          onTap: () {
            GameAudio.instance.play(Sfx.tap);
            onTap();
          },
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SignTag(label, bright: true),
            ),
          ),
        ),
      );

  /// The book that was taken off the shelf.
  Widget _panel(Topic topic) {
    final record = _progress.topic(topic.castle.id, topic.name);
    final page = _page(topic);
    final wait = page == null ? 0 : max(0, page.due - widget.store.today());
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: GamePanel(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic.name,
                    style: const TextStyle(
                      fontSize: 19,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Palette.lamp,
                    ),
                  ),
                  Text(
                    wait > 0
                        ? 'Sis henüz kalın. '
                              '${wait == 1 ? 'Yarın' : '$wait gün sonra'} '
                              'aydınlatabiliriz.'
                        : page != null
                        ? 'Bu kitabı sis basmış. Doğru cevap onu dağıtır.'
                        : record.asked == 0
                        ? 'Bu kitabı daha hiç açmadık.'
                        : '${record.asked} sorudan ${record.right} tanesini '
                              'ilk seferde bildin.',
                    style: const TextStyle(fontSize: 15.5, height: 1.25),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 140,
              child: GameButton.text(
                page == null ? 'Soru çöz' : 'Aydınlat',
                onTap: wait > 0 ? null : () => _study(topic),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
