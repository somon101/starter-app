// Выбор карточкой (из GuYo). Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class ChoiceCard extends StatelessWidget {
  const ChoiceCard(this.label, {super.key, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Material(
      color: selected ? p.brandSoft : p.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.normal,
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? p.brand : p.line, width: selected ? 1.5 : 1),
          ),
          child: Row(children: [
            Expanded(child: Text(label, style: TextStyle(fontSize: FontSize.body, fontWeight: FontWeight.w700, color: p.ink))),
            const SizedBox(width: Space.md),
            AnimatedContainer(
              duration: Motion.normal,
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? p.brand : Colors.transparent,
                border: Border.all(color: selected ? p.brand : p.off, width: 1.6),
              ),
              child: selected ? Icon(Icons.check_rounded, size: 14, color: p.card) : null,
            ),
          ]),
        ),
      ),
    );
  }
}

class ChoiceCards extends StatelessWidget {
  const ChoiceCards({super.key, required this.options, required this.value, required this.onChanged});
  final List<String> options;
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < options.length; i++) ...[
        if (i > 0) const SizedBox(height: Space.sm),
        ChoiceCard(options[i], selected: i == value, onTap: () => onChanged(i)),
      ],
    ]);
  }
}
