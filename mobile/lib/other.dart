import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'desk/kit.dart' show deskSettings;
// Проекты, Правила, аккаунт и настройки.
import 'package:flutter/material.dart';
import 'data.dart';
import 'ui.dart';
import 'main.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = pal(context);
    return Column(children: [
      const TopBar(title: 'Проекты'),
      Expanded(
        child: ListView(padding: const EdgeInsets.only(top: 4, bottom: 16), children: [
          if (s.cat.projects.isEmpty) Padding(padding: const EdgeInsets.all(40), child: Center(child: Text('Проектов пока нет', style: TextStyle(color: p.mut)))),
          if (s.cat.projects.isNotEmpty)
            Group([
              for (final pr in s.cat.projects)
                RowItem(
                  icon: Icons.folder_outlined,
                  title: '${pr['name'] ?? pr['id']}',
                  sub: [
                    if ('${pr['platform'] ?? ''}'.isNotEmpty) pr['platform'],
                    if ((pr['uses'] as List? ?? []).isNotEmpty) 'использует: ${(pr['uses'] as List).join(', ')}',
                  ].join(' · '),
                  onTap: () => toast(context, 'projects/${pr['id']}'),
                ),
            ]),
        ]),
      ),
    ]);
  }
}

class RulesPage extends StatelessWidget {
  const RulesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = pal(context);
    return Column(children: [
      const TopBar(title: 'Правила'),
      Expanded(
        child: ListView(padding: const EdgeInsets.only(top: 4, bottom: 16), children: [
          for (final sec in s.cat.rules) ...[
            Label(sec.name),
            Group([
              for (final (i, r) in sec.rules.indexed)
                Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                    childrenPadding: const EdgeInsets.fromLTRB(50, 0, 14, 12),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    iconColor: p.mut,
                    collapsedIconColor: p.mut,
                    leading: Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(8)),
                      child: Text('${i + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.mut)),
                    ),
                    title: Text(r.title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                    children: [
                      if (r.text.isNotEmpty) Text(r.text.replaceAll('`', ''), style: TextStyle(color: p.mut, fontSize: 13.5, height: 1.45)),
                      for (final x in r.sub)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text('• ${x.replaceAll('`', '')}', style: TextStyle(color: p.mut, fontSize: 13.5, height: 1.4)),
                        ),
                    ],
                  ),
                ),
            ]),
          ],
        ]),
      ),
    ]);
  }
}

/// Аккаунт: переключить, добавить, настройки, выйти.
void accountSheet(BuildContext context) {
  sheet(context, (ctx) {
    final s = StoreScope.of(ctx);
    final p = pal(ctx);
    return ListView(shrinkWrap: true, padding: const EdgeInsets.only(bottom: 16), children: [
      const SheetTitle('Аккаунт'),
      for (final a in s.accounts)
        RowItem(
          lead: Avatar(a, size: 36),
          title: a,
          sub: a == s.account ? 'сейчас' : 'переключиться',
          trail: a == s.account ? Container(width: 8, height: 8, decoration: BoxDecoration(color: p.ok, shape: BoxShape.circle)) : null,
          onTap: () {
            s.setAccount(a);
            Navigator.pop(ctx);
            toast(context, 'Аккаунт: $a');
          },
          onLong: s.accounts.length < 2
              ? null
              : () {
                  s.removeAccount(a);
                  toast(context, 'Убран: $a');
                },
        ),
      RowItem(icon: Icons.add_rounded, title: 'Добавить аккаунт', onTap: () => _addAccount(ctx)),
      if (isWide(context) && !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux))
        RowItem(icon: Icons.folder_outlined, title: 'Папка Студии', onTap: () {
          Navigator.pop(ctx);
          deskSettings(context);
        }),
      RowItem(icon: Icons.settings_outlined, title: 'Настройки', onTap: () {
        Navigator.pop(ctx);
        _settings(context);
      }),
      RowItem(icon: Icons.logout_rounded, title: 'Выйти', color: p.bad, onTap: () => toast(ctx, 'Выход — скоро')),
    ]);
  });
}

void _addAccount(BuildContext ctx) {
  final t = TextEditingController();
  showDialog(
    context: ctx,
    builder: (d) => AlertDialog(
      title: const Text('Добавить аккаунт', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      content: TextField(controller: t, autofocus: true, decoration: const InputDecoration(hintText: 'логин GitHub')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: Text('Отмена', style: TextStyle(color: pal(d).mut))),
        TextButton(
          onPressed: () {
            final v = t.text.trim();
            if (v.isNotEmpty) StoreScope.read(ctx).addAccount(v);
            Navigator.pop(d);
          },
          child: Text('Добавить', style: TextStyle(color: pal(d).ink, fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
}

void _settings(BuildContext context) {
  sheet(context, (ctx) {
    final s = StoreScope.of(ctx);
    final p = pal(ctx);
    return ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(0, 0, 0, 16), children: [
      const SheetTitle('Настройки'),
      RowItem(
        icon: Icons.contrast_rounded,
        title: 'Тема приложения',
        trail: Seg<bool>(items: const {false: Text('Тёмная'), true: Text('Светлая')}, value: s.light, onChanged: s.setLight),
      ),
      RowItem(
        icon: Icons.grid_view_outlined,
        title: 'Тема превью',
        trail: Seg<bool>(items: const {false: Text('Тёмная'), true: Text('Светлая')}, value: s.previewLight, onChanged: s.setPreviewLight),
      ),
      RowItem(icon: Icons.info_outline_rounded, title: 'Версия', sub: '${s.cat.comps.length} компонентов · ${s.cat.mockups.length} макетов'),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Text('Чаты, аккаунты и заметки хранятся на телефоне.', style: TextStyle(color: p.mut, fontSize: 12.5)),
      ),
    ]);
  });
}
