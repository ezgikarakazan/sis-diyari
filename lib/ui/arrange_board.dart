import 'package:material_ui/material_ui.dart';

import '../audio/game_audio.dart';
import '../domain/question.dart';
import 'game_widgets.dart';
import 'theme.dart';

/// Pieces that go into slots. They can be dragged, or tapped: a tapped piece
/// goes to the first empty slot, and a tapped slot gives its piece back.
class ArrangeBoard extends StatefulWidget {
  const ArrangeBoard({
    required this.question,
    required this.tried,
    required this.solved,
    required this.onAnswer,
    super.key,
  });

  final Question question;

  /// Arrangements that were already wrong.
  final Set<String> tried;
  final bool solved;

  /// Null while an answer is being checked.
  final ValueChanged<String>? onAnswer;

  @override
  State<ArrangeBoard> createState() => _ArrangeBoardState();
}

class _ArrangeBoardState extends State<ArrangeBoard> {
  late final List<String?> _placed = List.filled(
    widget.question.slots.length,
    null,
  );

  bool get _open => widget.onAnswer != null;
  bool get _full => !_placed.contains(null);
  String get _value => _placed.join(Question.separator);

  void _put(String piece, int slot) => setState(() {
    final from = _placed.indexOf(piece);
    // Swap when the piece comes from another slot.
    if (from != -1) _placed[from] = _placed[slot];
    _placed[slot] = piece;
    GameAudio.instance.play(Sfx.wheel);
  });

  void _putFirst(String piece) => _put(piece, _placed.indexOf(null));

  void _giveBack(int slot) => setState(() {
    _placed[slot] = null;
    GameAudio.instance.play(Sfx.wheel);
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, label) in widget.question.slots.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: _slot(i, label)),
          ],
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final piece in widget.question.choices)
                  if (!_placed.contains(piece)) _loose(piece),
              ],
            ),
          ),
          if (_full)
            SizedBox(
              width: 170,
              child: GameButton.text(
                widget.solved
                    ? 'Oldu!'
                    : _open
                    ? 'Tamam'
                    : 'Bakılıyor…',
                sound: null,
                onTap: _open && !widget.tried.contains(_value)
                    ? () => widget.onAnswer!(_value)
                    : null,
              ),
            ),
        ],
      ),
    ],
  );

  Widget _slot(int i, String label) => DragTarget<String>(
    onWillAcceptWithDetails: (_) => _open,
    onAcceptWithDetails: (details) => _put(details.data, i),
    builder: (context, hovering, _) {
      final piece = _placed[i];
      return Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: hovering.isNotEmpty
              ? const Color(0xF0567F55)
              : const Color(0xE60D242B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.solved ? const Color(0xFF6BD08A) : Palette.lamp,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 1.15,
                fontWeight: FontWeight.w700,
                color: Palette.paper,
              ),
            ),
            const SizedBox(height: 4),
            if (piece == null)
              Semantics(
                label: '$label: boş yer',
                child: const SizedBox(height: 46, width: double.infinity),
              )
            else
              Semantics(
                button: true,
                label: '$label: $piece, geri al',
                excludeSemantics: true,
                onTap: _open ? () => _giveBack(i) : null,
                child: GestureDetector(
                  onTap: _open ? () => _giveBack(i) : null,
                  child: _drag(piece, placed: true),
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _loose(String piece) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: _open ? () => _putFirst(piece) : null,
      child: _drag(piece),
    ),
  );

  Widget _drag(String piece, {bool placed = false}) {
    final tile = _Tile(piece, placed: placed, solved: widget.solved);
    return Draggable<String>(
      data: piece,
      maxSimultaneousDrags: _open ? 1 : 0,
      feedback: Material(
        type: MaterialType.transparency,
        child: _Tile(piece, lifted: true),
      ),
      childWhenDragging: Opacity(opacity: .25, child: tile),
      child: tile,
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(
    this.text, {
    this.placed = false,
    this.lifted = false,
    this.solved = false,
  });

  final String text;

  /// In a slot, where a tap takes it out again.
  final bool placed;
  final bool lifted;
  final bool solved;

  @override
  Widget build(BuildContext context) => Container(
    width: placed ? double.infinity : null,
    constraints: const BoxConstraints(minHeight: 46, minWidth: 72),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: solved
            ? const [Color(0xFF6BD08A), Color(0xFF3FA35F)]
            : const [Color(0xFFFFF7E1), Color(0xFFE9CF97)],
      ),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF7A5228), width: 2),
      boxShadow: [
        BoxShadow(
          color: const Color(0x80000000),
          blurRadius: lifted ? 14 : 4,
          offset: Offset(0, lifted ? 8 : 3),
        ),
      ],
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: text.length > 9 ? 16 : 20,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: solved ? Colors.white : Palette.ink,
              ),
            ),
          ),
          if (placed && !solved) ...[
            const SizedBox(width: 6),
            const Icon(Icons.undo_rounded, size: 16, color: Color(0xFF7A5228)),
          ],
        ],
      ),
    ),
  );
}
