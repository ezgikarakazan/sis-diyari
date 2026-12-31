import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/castles.dart';
import '../content/class_plan.dart';
import '../content/lessons.dart';
import '../data/progress_store.dart';
import '../domain/progress.dart';
import 'exam_screen.dart';
import 'game_widgets.dart';
import 'side_screen.dart';
import 'theme.dart';

/// Where a player types the code of a class test. The keys are on the screen,
/// because a phone's own keyboard would cover a game that lies on its side.
class ClassScreen extends StatefulWidget {
  const ClassScreen({required this.store, super.key});

  final ProgressStore store;

  @override
  State<ClassScreen> createState() => _ClassScreenState();
}

class _ClassScreenState extends State<ClassScreen> {
  var _code = '';
  var _wrong = false;

  void _type(String letter) {
    if (_code.length == ClassPlan.length) return;
    GameAudio.instance.play(Sfx.tap);
    setState(() {
      _wrong = false;
      _code += letter;
    });
  }

  void _erase() {
    if (_code.isEmpty) return;
    setState(() {
      _wrong = false;
      _code = _code.substring(0, _code.length - 1);
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _erase();
      return KeyEventResult.handled;
    }
    final letter = event.character?.toUpperCase() ?? '';
    if (letter.length != 1 || !ClassPlan.letters.contains(letter)) {
      return KeyEventResult.ignored;
    }
    _type(letter);
    return KeyEventResult.handled;
  }

  Future<void> _start() async {
    final plan = ClassPlan.read(_code);
    if (plan == null) {
      GameAudio.instance.play(Sfx.wrong);
      setState(() => _wrong = true);
      return;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ExamScreen(store: widget.store, plan: plan),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SideScreen(
    title: 'Sınıf testi',
    child: Focus(
      autofocus: true,
      onKeyEvent: _key,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 250,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CrowSays(
                    _wrong
                        ? 'Bu kod bir kapıyı açmadı. Harflere bir daha '
                              'bakalım mı?'
                        : 'Öğretmenin bir kod verdiyse tuşlara basıp yaz.',
                  ),
                  const SizedBox(height: 12),
                  GameButton.text(
                    'Teste başla',
                    onTap: _code.length == ClassPlan.length ? _start : null,
                  ),
                  const SizedBox(height: 10),
                  GameButton(
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            TeacherScreen(grade: widget.store.value.grade!),
                      ),
                    ),
                    color: const Color(0xFF2F7F86),
                    ink: Colors.white,
                    padding: const EdgeInsets.all(10),
                    child: const Text(
                      'Öğretmenim, test hazırlayacağım',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              children: [
                Semantics(
                  label: _code.isEmpty
                      ? 'Kod henüz boş'
                      : 'Kod: ${_code.split('').join(' ')}',
                  liveRegion: true,
                  excludeSemantics: true,
                  child: FittedBox(
                    child: Row(
                      children: [
                        for (var i = 0; i < ClassPlan.length; i++)
                          _slot(i < _code.length ? _code[i] : ''),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(child: _keys()),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _slot(String letter) => Container(
    width: 46,
    height: 52,
    margin: const EdgeInsets.symmetric(horizontal: 3),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Palette.paper,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: _wrong ? Palette.brick : Palette.lamp,
        width: 3,
      ),
    ),
    child: Text(
      letter,
      textScaler: TextScaler.noScaling,
      style: const TextStyle(
        fontSize: 30,
        height: 1.1,
        fontWeight: FontWeight.w800,
        color: Palette.ink,
      ),
    ),
  );

  Widget _keys() {
    const perRow = 10;
    const all = ClassPlan.letters;
    return LayoutBuilder(
      builder: (_, box) {
        final height = min(62.0, box.maxHeight / 3 - 6);
        return Column(
          children: [
            for (var row = 0; row < 3; row++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    for (var i = row * perRow; i < (row + 1) * perRow; i++)
                      Expanded(
                        child: i < all.length
                            ? _button(
                                all[i],
                                height,
                                () => _type(all[i]),
                                Text(
                                  all[i],
                                  textScaler: TextScaler.noScaling,
                                  style: const TextStyle(
                                    fontSize: 23,
                                    height: 1.1,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              )
                            : _button(
                                'Sil',
                                height,
                                _erase,
                                const Icon(Icons.backspace_rounded, size: 22),
                              ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _button(
    String label,
    double height,
    VoidCallback onTap,
    Widget child,
  ) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: const Color(0xFF2F7F86),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          canRequestFocus: false,
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            height: height,
            child: Center(child: child),
          ),
        ),
      ),
    ),
  );
}

/// Where a teacher picks the topics of a class test and gets its code.
class TeacherScreen extends StatefulWidget {
  const TeacherScreen({required this.grade, this.random, super.key});

  final int grade;
  final Random? random;

  @override
  State<TeacherScreen> createState() => _TeacherScreenState();
}

class _TeacherScreenState extends State<TeacherScreen> {
  late final _random = widget.random ?? Random();
  late int _grade = widget.grade;
  late int _seed = _random.nextInt(ClassPlan.seeds);
  final _topics = <int>{};
  int _count = ClassPlan.counts.first;
  var _copied = false;

  String? get _code => _topics.isEmpty
      ? null
      : ClassPlan(
          grade: _grade,
          topics: _topics,
          count: _count,
          seed: _seed,
        ).code;

  void _change(VoidCallback change) {
    GameAudio.instance.play(Sfx.select);
    setState(() {
      change();
      _copied = false;
    });
  }

  Future<void> _copy(String code) async {
    try {
      await Clipboard.setData(ClipboardData(text: code));
      if (mounted) setState(() => _copied = true);
    } on PlatformException {
      // Some browsers do not allow it. The code is on the screen anyway.
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = allTopicsOf(_grade);
    final subjects = {for (final topic in all) subjectOf(topic.castle)};
    return SideScreen(
      title: 'Test hazırla',
      back: 'Geri dön',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              children: [
                _row('Sınıf', [
                  for (final grade in Progress.grades)
                    _chip(
                      '$grade',
                      grade == _grade,
                      () => _change(() {
                        if (grade != _grade) _topics.clear();
                        _grade = grade;
                      }),
                      label: '$grade. sınıf',
                    ),
                ]),
                _row('Soru sayısı', [
                  for (final count in ClassPlan.counts)
                    _chip(
                      '$count',
                      count == _count,
                      () => _change(() => _count = count),
                      label: '$count soru',
                    ),
                ]),
                for (final subject in subjects)
                  _row(subject, [
                    for (final (i, topic) in all.indexed)
                      if (subjectOf(topic.castle) == subject)
                        _chip(
                          topic.name,
                          _topics.contains(i),
                          () => _change(
                            () => _topics.contains(i)
                                ? _topics.remove(i)
                                : _topics.add(i),
                          ),
                        ),
                  ]),
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(width: 250, child: SingleChildScrollView(child: _result())),
        ],
      ),
    );
  }

  Widget _row(String title, List<Widget> chips) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Palette.lamp,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(spacing: 8, runSpacing: 8, children: chips),
      ],
    ),
  );

  Widget _chip(
    String text,
    bool selected,
    VoidCallback onTap, {
    String? label,
  }) => Semantics(
    button: true,
    selected: selected,
    label: label ?? text,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: selected ? Palette.lamp : const Color(0xD90D242B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? Colors.white : const Color(0x66FFC145),
          width: 2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (selected && label == null) ...[
                  const Icon(Icons.check_rounded, size: 18, color: Palette.ink),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: selected ? Palette.ink : Palette.paper,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _result() {
    final code = _code;
    return GamePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            code == null ? 'Konuları seçin' : 'Sınıfın kodu',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          if (code != null)
            Semantics(
              label: code.split('').join(' '),
              excludeSemantics: true,
              child: FittedBox(
                child: Text(
                  code,
                  style: const TextStyle(
                    fontSize: 44,
                    height: 1.2,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w800,
                    color: Palette.lamp,
                  ),
                ),
              ),
            ),
          Text(
            code == null
                ? 'En az bir konu seçince kod burada çıkar.'
                : 'Kodu tahtaya yazın. Öğrenciler Görevler sayfasında '
                      'Sınıf testi düğmesine dokunup kodu girer. Herkese aynı sorular '
                      'gelir, sonucu kendi ekranında görür.'
                      '${_topics.length > _count ? ' $_count soru için ${_topics.length} konu çok: ${_topics.length - _count} konudan soru gelmez.' : ''}',
            style: const TextStyle(fontSize: 14.5, height: 1.3),
          ),
          if (code != null) ...[
            const SizedBox(height: 10),
            GameButton.text(
              _copied ? 'Kopyalandı' : 'Kodu kopyala',
              onTap: () => unawaited(_copy(code)),
            ),
            TextButton(
              onPressed: () => _change(
                () => _seed =
                    (_seed + 1 + _random.nextInt(ClassPlan.seeds - 1)) %
                    ClassPlan.seeds,
              ),
              style: TextButton.styleFrom(minimumSize: const Size(100, 48)),
              child: const Text(
                'Başka sorular seç',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
