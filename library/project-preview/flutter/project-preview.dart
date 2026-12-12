// Карточка проекта: превью. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum ProjectKind { phone, web, server }

class ProjectPreview extends StatelessWidget {
  const ProjectPreview({super.key, required this.name, required this.meta, this.kind = ProjectKind.phone, this.color, this.isPrivate = true, this.updates = 0, this.onTap, this.onMore});
  final String name;
  final String meta;
  final ProjectKind kind;
  final Color? color;
  final bool isPrivate;
  final int updates;
  final VoidCallback? onTap;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = color ?? p.plan;
    return Material(
      color: p.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card), side: BorderSide(color: p.line)),
      child: InkWell(
        onTap: onTap,
        child: Stack(children: [
          Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: 150,
              decoration: BoxDecoration(color: p.bg, border: Border(bottom: BorderSide(color: p.line))),
              child: Stack(clipBehavior: Clip.hardEdge, children: [
                Positioned(left: 0, right: 0, bottom: -30, child: Center(child: _stage(p, c))),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, 6, Space.md),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: TextStyle(color: p.ink, fontSize: FontSize.body, fontWeight: FontWeight.w700, height: 1.25)),
                    const SizedBox(height: 2),
                    Text(meta, style: TextStyle(color: p.mut, fontSize: FontSize.small)),
                  ]),
                ),
                const SizedBox(width: Space.sm),
                Icon(isPrivate ? Icons.lock_outline : Icons.public, size: 16, color: isPrivate ? p.mut : p.info),
                IconButton(onPressed: onMore, tooltip: 'Ещё', color: p.mut, icon: const Icon(Icons.more_horiz)),
              ]),
            ),
          ]),
          if (updates > 0)
            Positioned(
              top: 10,
              right: 10,
              child: Tooltip(
                message: 'Есть обновления: $updates',
                child: Container(width: 9, height: 9, decoration: BoxDecoration(color: p.run, shape: BoxShape.circle, boxShadow: [BoxShadow(color: p.bg, spreadRadius: 3)])),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _bar(Color c, {double h = 8, double? w, double r = 4}) => Container(height: h, width: w, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(r)));

  Widget _stage(Pal p, Color c) {
    final frame = p.ink.withValues(alpha: .2);
    final shape = p.ink.withValues(alpha: .12);
    switch (kind) {
      case ProjectKind.phone:
        return Container(
          width: 96,
          height: 162,
          padding: const EdgeInsets.fromLTRB(5, 7, 5, 0),
          decoration: BoxDecoration(color: p.card, border: Border.all(color: frame, width: 3), borderRadius: BorderRadius.circular(16)),
          child: Stack(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _bar(p.ink.withValues(alpha: .3), h: 9, w: 50),
              const SizedBox(height: 6),
              _bar(c, h: 22, r: 7),
              const SizedBox(height: 6),
              _bar(shape),
              const SizedBox(height: 6),
              _bar(shape, w: 64),
            ]),
            Positioned(
              left: 0,
              right: 0,
              bottom: 38,
              child: Container(
                height: 14,
                decoration: BoxDecoration(color: shape, borderRadius: BorderRadius.circular(7)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  for (final k in [c, p.mut, p.mut]) Container(width: 5, height: 5, decoration: BoxDecoration(color: k, shape: BoxShape.circle)),
                ]),
              ),
            ),
          ]),
        );
      case ProjectKind.web:
        return Container(
          width: 200,
          height: 158,
          decoration: BoxDecoration(color: p.card, border: Border.all(color: frame), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: frame))),
              child: Row(children: [for (var i = 0; i < 3; i++) Container(width: 7, height: 7, margin: const EdgeInsets.only(right: 4), decoration: BoxDecoration(color: p.mut, shape: BoxShape.circle))]),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _bar(p.ink.withValues(alpha: .3), h: 10, w: 80),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(child: _bar(c, h: 36, r: 7)),
                  const SizedBox(width: 6),
                  Expanded(child: _bar(shape, h: 36, r: 7)),
                  const SizedBox(width: 6),
                  Expanded(child: _bar(shape, h: 36, r: 7)),
                ]),
                const SizedBox(height: 6),
                _bar(shape),
              ]),
            ),
          ]),
        );
      case ProjectKind.server:
        final mono = TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.7, color: p.mut);
        return Container(
          width: 210,
          height: 154,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: p.card, border: Border.all(color: frame), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(TextSpan(style: mono, children: [TextSpan(text: r'$ ', style: TextStyle(color: c)), const TextSpan(text: 'python app.py')])),
            Text('Сервер запущен :8000', style: mono),
            Text.rich(TextSpan(style: mono, children: [TextSpan(text: 'GET ', style: TextStyle(color: c)), const TextSpan(text: '/api/list 200')])),
            Text.rich(TextSpan(style: mono, children: [TextSpan(text: 'POST ', style: TextStyle(color: c)), const TextSpan(text: '/api/add 201')])),
          ]),
        );
    }
  }
}
