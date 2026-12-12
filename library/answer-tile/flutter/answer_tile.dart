// Вариант ответа (из GuYo). Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

/// idle — обычный, selected — выбран, correct — верный, wrong — выбран и неверный, dim — остальные после ответа.
enum AnswerState { idle, selected, correct, wrong, dim }

class AnswerTile extends StatefulWidget {
  const AnswerTile(this.label, {super.key, this.state = AnswerState.idle, this.onTap});
  final String label;
  final AnswerState state;
  final VoidCallback? onTap;

  @override
  State<AnswerTile> createState() => _AnswerTileState();
}

class _AnswerTileState extends State<AnswerTile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = widget.state;
    final (Color bg, Color border, Color text, IconData? icon) = switch (s) {
      AnswerState.idle => (p.card, p.line, p.ink, null),
      AnswerState.selected => (p.brandSoft, p.brand, p.brand, null),
      AnswerState.correct => (Color.alphaBlend(p.ok.withValues(alpha: .12), p.card), p.ok, p.ok, Icons.check_circle_outline_rounded),
      AnswerState.wrong => (Color.alphaBlend(p.bad.withValues(alpha: .12), p.card), p.bad, p.bad, Icons.cancel_outlined),
      AnswerState.dim => (p.card, p.line, p.mut, null),
    };
    final tappable = widget.onTap != null && (s == AnswerState.idle || s == AnswerState.selected);
    return GestureDetector(
      onTapDown: tappable ? (_) => setState(() => _down = true) : null,
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: tappable ? widget.onTap : null,
      child: AnimatedScale(
        duration: Motion.fast,
        scale: _down ? .98 : 1,
        child: AnimatedContainer(
          duration: Motion.normal,
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border, width: 1.6)),
          child: Row(children: [
            Expanded(child: Text(widget.label, style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: text))),
            if (icon != null) ...[const SizedBox(width: 10), Icon(icon, color: text, size: 22)],
          ]),
        ),
      ),
    );
  }
}

/// Список ответов. answer = верный ответ (номер); revealed = ответ показан.
class AnswerList extends StatelessWidget {
  const AnswerList({super.key, required this.options, required this.selected, this.answer, this.revealed = false, this.onSelect});
  final List<String> options;
  final int? selected;
  final int? answer;
  final bool revealed;
  final ValueChanged<int>? onSelect;

  AnswerState _state(int i) {
    if (!revealed) return i == selected ? AnswerState.selected : AnswerState.idle;
    if (i == answer) return AnswerState.correct;
    if (i == selected) return AnswerState.wrong;
    return AnswerState.dim;
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < options.length; i++) ...[
        if (i > 0) const SizedBox(height: 10),
        AnswerTile(options[i], state: _state(i), onTap: onSelect == null ? null : () => onSelect!(i)),
      ],
    ]);
  }
}
