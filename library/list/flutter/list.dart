// Заголовок экрана, подпись группы, группа строк, строка. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class Top extends StatelessWidget {
  const Top(this.title, {super.key, this.big = false, this.right});
  final String title;
  final bool big;
  final Widget? right;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 0, 8),
      child: Row(children: [
        Expanded(
          child: Text(title,
              style: TextStyle(color: p.ink, fontSize: big ? FontSize.title : 20, fontWeight: FontWeight.w800, letterSpacing: -.5)),
        ),
        if (right != null) right!,
      ]),
    );
  }
}

class Label extends StatelessWidget {
  const Label(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
        child: Text(text, style: TextStyle(color: context.pal.mut, fontSize: FontSize.small)),
      );
}

class Group extends StatelessWidget {
  const Group(this.children, {super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: p.line),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: p.line),
          children[i],
        ],
      ]),
    );
  }
}

class Row2 extends StatelessWidget {
  const Row2(this.title, {super.key, this.right, this.onTap, this.card = false});
  final String title;
  final Widget? right;
  final VoidCallback? onTap;
  final bool card; // true = отдельная карточка (для списков)

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: card
            ? BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line))
            : null,
        child: Row(children: [
          Expanded(child: Text(title, style: TextStyle(color: p.ink, fontSize: FontSize.body))),
          if (right != null) right!,
        ]),
      ),
    );
  }
}
