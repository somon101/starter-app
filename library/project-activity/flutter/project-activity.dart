// Карточка проекта: активность. Нужен tokens.dart.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

class ProjectActivity extends StatelessWidget {
  const ProjectActivity({super.key, required this.name, required this.meta, required this.weeks, this.last, this.lastWhen, this.color, this.isPrivate = true, this.updates = 0, this.onTap, this.onMore});
  final String name;
  final String meta;
  /// Изменения за 8 недель, от старых к новым.
  final List<int> weeks;
  final String? last;
  final String? lastWhen;
  final Color? color;
  final bool isPrivate;
  final int updates;
  final VoidCallback? onTap;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = color ?? p.plan;
    final top = weeks.fold<int>(1, math.max);
    return Material(
      color: p.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card), side: BorderSide(color: p.line)),
      child: InkWell(
        onTap: onTap,
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(name, style: TextStyle(color: p.ink, fontSize: FontSize.body, fontWeight: FontWeight.w700, height: 1.25))),
                const SizedBox(width: Space.sm),
                Icon(isPrivate ? Icons.lock_outline : Icons.public, size: 16, color: isPrivate ? p.mut : p.info),
                SizedBox(
                  width: 32,
                  height: 32,
                  child: IconButton(padding: EdgeInsets.zero, onPressed: onMore, tooltip: 'Ещё', color: p.mut, icon: const Icon(Icons.more_horiz)),
                ),
              ]),
              Text(meta, style: TextStyle(color: p.mut, fontSize: FontSize.small)),
              const SizedBox(height: Space.md),
              SizedBox(
                height: 42,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (var i = 0; i < weeks.length; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    Expanded(
                      child: Container(
                        height: weeks[i] == 0 ? 4 : math.max(4.0, weeks[i] / top * 42),
                        decoration: BoxDecoration(color: weeks[i] == 0 ? p.line : c, borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ],
                ]),
              ),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${weeks.length} недель назад', style: TextStyle(color: p.mut, fontSize: 11.5)),
                Text('сейчас', style: TextStyle(color: p.mut, fontSize: 11.5)),
              ]),
              const SizedBox(height: Space.md),
              Container(
                padding: const EdgeInsets.only(top: Space.md),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
                child: Row(children: [
                  Icon(Icons.commit, size: 14, color: p.mut),
                  const SizedBox(width: 9),
                  Expanded(child: Text(last ?? 'Изменений пока 0. Сделай первый коммит.', style: TextStyle(color: last == null ? p.mut : p.ink, fontSize: FontSize.small))),
                  if (lastWhen != null) ...[const SizedBox(width: Space.sm), Text(lastWhen!, style: TextStyle(color: p.mut, fontSize: FontSize.small))],
                ]),
              ),
            ]),
          ),
          if (updates > 0)
            Positioned(
              top: 10,
              right: 10,
              child: Tooltip(
                message: 'Есть обновления: $updates',
                child: Container(width: 9, height: 9, decoration: BoxDecoration(color: p.run, shape: BoxShape.circle, boxShadow: [BoxShadow(color: p.card, spreadRadius: 3)])),
              ),
            ),
        ]),
      ),
    );
  }
}
