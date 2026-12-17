// Шторка «Списки»: строки с цветной иконкой, названием и числом, у выбранной галочка.
// ListsSheet — сама шторка (в потоке), showListsSheet — открыть снизу экрана, вернёт id выбранного списка.
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

/// Список: id, название, цветная иконка (SIconsColor.*), число.
class ListItem {
  const ListItem(this.id, this.name, this.icon, this.count);
  final String id, name, icon;
  final int count;
}

class ListsSheet extends StatelessWidget {
  const ListsSheet({super.key, required this.items, required this.selected, required this.onPick, this.title = 'Списки'});
  final List<ListItem> items;
  final String selected;
  final ValueChanged<String> onPick;
  final String title;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.fromLTRB(Space.lg, 10, Space.lg, Space.xl),
      decoration: BoxDecoration(color: p.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: p.off, borderRadius: BorderRadius.circular(9)))),
        const SizedBox(height: Space.md),
        Text(title, style: TextStyle(color: p.ink, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: Space.md),
        Container(
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: p.line),
              Row2(items[i].name,
                  leading: SIcon(items[i].icon, size: 22),
                  onTap: () => onPick(items[i].id),
                  right: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('${items[i].count}', style: TextStyle(color: p.mut, fontSize: 14)),
                    const SizedBox(width: Space.sm),
                    SizedBox(width: 18, child: items[i].id == selected ? SIcon(SIcons.check, size: 18, color: p.ink) : null),
                  ])),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// Открыть шторку снизу. Вернёт id выбранного списка или null.
Future<String?> showListsSheet(BuildContext context, {required List<ListItem> items, required String selected}) => showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (c) => ListsSheet(items: items, selected: selected, onPick: (id) => Navigator.pop(c, id)),
    );
