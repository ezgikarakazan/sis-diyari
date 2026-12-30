import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../content/readings.dart';
import '../data/progress_store.dart';
import 'game_widgets.dart';
import 'read_aloud.dart';
import 'theme.dart';

/// An open book: the text on the left page stays there while the questions
/// about it are answered on the right one. Pops with the number of questions
/// that were right at the first try.
class ReadingScreen extends StatefulWidget {
  const ReadingScreen({required this.store, this.random, super.key});

  final ProgressStore store;
  final Random? random;

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  late final _random = widget.random ?? Random();
  late final _texts = readingsOf(widget.store.value.grade!);
  Reading? _reading;

  /// The question that is open; the text comes alone before the first.
  int _turn = -1;
  var _choices = <String>[];
  final _wrong = <String>{};
  var _solved = false;
  var _right = 0;

  ReadingQuestion get _question => _reading!.questions[_turn];
  bool get _over => _turn >= _reading!.questions.length;

  void _pick(Reading reading) => setState(() {
    _reading = reading;
    _turn = -1;
    _right = 0;
  });

  void _next() {
    setState(() {
      _turn++;
      _wrong.clear();
      _solved = false;
      if (_over) return;
      _choices = [_question.answer, ..._question.traps]..shuffle(_random);
    });
    if (!_over) return;
    widget.store.update((now) => now.finishReading(_reading!.id, _right));
    GameAudio.instance.play(Sfx.victory);
  }

  void _answer(String choice) {
    if (choice == _question.answer) {
      GameAudio.instance.play(Sfx.correct);
      setState(() {
        if (_wrong.isEmpty) _right++;
        _solved = true;
      });
      return;
    }
    GameAudio.instance.play(Sfx.wrong);
    setState(() {
      _wrong.add(choice);
      // After two tries the answer is explained.
      if (_wrong.length > 1) _solved = true;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF3B2414),
    body: Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 1.2,
              colors: [Color(0xFF8A5A2E), Color(0xFF3B2414)],
            ),
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(10, 8, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                tooltip: 'Kütüphaneye dön',
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xD90D242B),
                  foregroundColor: Palette.paper,
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Row(
                      children: [
                        Expanded(flex: 11, child: _page(true, _leftPage())),
                        Expanded(flex: 10, child: _page(false, _rightPage())),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// One page, with the shade of the fold on its inner side.
  Widget _page(bool left, Widget child) {
    const round = Radius.circular(16);
    const fold = Radius.circular(3);
    return Container(
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: left ? Alignment.centerRight : Alignment.centerLeft,
          end: left ? Alignment.centerLeft : Alignment.centerRight,
          colors: const [
            Color(0xFFD9BF8E),
            Color(0xFFF9EDCF),
            Color(0xFFFCF4DF),
          ],
          stops: const [0, .09, 1],
        ),
        borderRadius: BorderRadius.horizontal(
          left: left ? round : fold,
          right: left ? fold : round,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(left ? 16 : 20, 10, left ? 20 : 16, 10),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Palette.ink),
        child: child,
      ),
    );
  }

  static const _heading = TextStyle(
    fontSize: 21,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: Color(0xFF7A3E12),
  );

  Widget _leftPage() {
    final reading = _reading;
    if (reading == null) {
      return ListView(
        children: [
          const Text('Okuma kürsüsü', style: _heading),
          const SizedBox(height: 4),
          const Text(
            'Bir metin seç, sakin sakin oku. Sonra birkaç soruya bakarız. '
            'Metin hep açık kalır, istediğin zaman dönüp bakabilirsin.',
            style: TextStyle(fontSize: 16.5, height: 1.4),
          ),
        ],
      );
    }
    return Scrollbar(
      child: ListView(
        key: PageStorageKey(reading.id),
        children: [
          ReadAloud(
            '${reading.title}. ${reading.text}',
            child: Text(reading.title, style: _heading),
          ),
          const SizedBox(height: 4),
          Text(
            reading.text,
            style: const TextStyle(fontSize: 16.5, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _rightPage() {
    final reading = _reading;
    if (reading == null) {
      return ListView(
        children: [
          for (final text in _texts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GameButton(
                onTap: () => _pick(text),
                color: const Color(0xFFE9D8AE),
                child: Row(
                  children: [
                    Icon(
                      widget.store.value.read.contains(text.id)
                          ? Icons.task_alt_rounded
                          : Icons.menu_book_rounded,
                      color: const Color(0xFF9A4B12),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        text.title,
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    }
    if (_turn == -1) {
      return _centered([
        const Text(
          'Önce soldaki metni oku. Hazır olunca sorulara geçelim.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 17, height: 1.35),
        ),
        const SizedBox(height: 12),
        GameButton.text('Okudum', onTap: _next),
      ]);
    }
    if (_over) {
      return _centered([
        Text(
          '${reading.questions.length} soruda $_right doğru',
          textAlign: TextAlign.center,
          style: _heading,
        ),
        const SizedBox(height: 4),
        const Text(
          'Her ilk okuma altın kazandırır. Metni yine açabilirsin.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, height: 1.35),
        ),
        const SizedBox(height: 12),
        GameButton.text(
          'Kitabı kapat',
          onTap: () => Navigator.of(context).pop(_right),
        ),
      ]);
    }
    return ListView(
      key: ValueKey(_turn),
      children: [
        ReadAloud(
          '${_question.prompt} ${_choices.map((c) => '$c.').join(' ')}',
          child: Text(
            '${_turn + 1}. ${_question.prompt}',
            style: const TextStyle(
              fontSize: 18,
              height: 1.25,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (_solved || _wrong.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                _solved
                    ? _wrong.length > 1
                          ? 'Birlikte bakalım: ${_question.why}'
                          : 'Doğru! ${_question.why}'
                    : 'İpucu: ${_question.hint}',
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF7A3E12),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        // Once it is solved only the answer stays.
        for (final choice in _solved ? [_question.answer] : _choices)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: GameButton(
              onTap: _solved || _wrong.contains(choice)
                  ? null
                  : () => _answer(choice),
              color: _solved && choice == _question.answer
                  ? const Color(0xFF7ED957)
                  : const Color(0xFF2F7F86),
              ink: _solved && choice == _question.answer
                  ? Palette.ink
                  : Colors.white,
              sound: null,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Text(
                choice,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        if (_solved) GameButton.text('Devam', onTap: _next),
      ],
    );
  }

  Widget _centered(List<Widget> children) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}
