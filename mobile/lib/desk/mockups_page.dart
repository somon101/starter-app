// Студия для ПК: «Макеты» — как в старой версии (Electron): фильтр по статусу, сетка карточек
// с живыми миниатюрами; просмотр: ПК/Планшет/Телефон/Код, статус, заметка, версии, файлы.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../gen/tokens.dart';
import '../ui.dart';
import 'kit.dart';
import 'repo.dart';
import 'web_view.dart';

class DeskMockupsPage extends StatefulWidget {
  const DeskMockupsPage({super.key});
  @override
  State<DeskMockupsPage> createState() => _DeskMockupsPageState();
}

class _DeskMockupsPageState extends State<DeskMockupsPage> {
  String flt = 'all';
  final d = Desk.i;

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        final all = d.mockups;
        int n(String k) => all.where((m) => k == 'all' || m.status == k).length;
        final list = all.where((m) => flt == 'all' || m.status == flt).toList();
        return Column(children: [
          const DTop('Макеты', help: 'mockups'),
          Expanded(
            child: CustomScrollView(slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 16),
                sliver: SliverToBoxAdapter(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: DSeg<String>(
                      value: flt,
                      items: [
                        for (final (k, t) in const [('all', 'Все'), ('run', 'Обсуждаем'), ('ok', 'Одобрены'), ('bad', 'Отклонены')]) (k, t, null, n(k)),
                      ],
                      onChanged: (v) => setState(() => flt = v),
                    ),
                  ),
                ),
              ),
              if (list.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(border: Border.all(color: p.line), borderRadius: BorderRadius.circular(20)),
                      child: Text(
                        flt == 'all' ? '0 макетов. Попросите агента: каждый макет он сохраняет в mockups/имя/ и отправляет в GitHub.' : '0 макетов в этом фильтре.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: p.mut),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 60),
                  sliver: SliverLayoutBuilder(builder: (context, cons) {
                    final w = cons.crossAxisExtent.clamp(0, 1256).toDouble();
                    final cols = ((w + 14) / (340 + 14)).floor().clamp(1, 6);
                    final cw = (w - 14 * (cols - 1)) / cols;
                    return SliverToBoxAdapter(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: w,
                          child: Wrap(spacing: 14, runSpacing: 14, children: [
                            for (final m in list) SizedBox(width: cw, child: _MockCard(m: m, onOpen: () => openMockup(context, m.id))),
                          ]),
                        ),
                      ),
                    );
                  }),
                ),
            ]),
          ),
        ]);
      },
    );
  }
}

/// Переключатель .seg: (значение, текст, иконка, число)
class DSeg<T> extends StatelessWidget {
  const DSeg({super.key, required this.value, required this.items, required this.onChanged});
  final T value;
  final List<(T, String, IconData?, int?)> items;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final (v, t, ic, n) in items)
          Material(
            color: v == value ? p.accent : Colors.transparent,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onChanged(v),
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (ic != null) ...[Icon(ic, size: 16, color: v == value ? p.onAccent : p.mut), const SizedBox(width: 6)],
                  Text(t, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: v == value ? p.onAccent : p.mut)),
                  if (n != null) ...[
                    const SizedBox(width: 4),
                    Text('$n', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: (v == value ? p.onAccent : p.mut).withValues(alpha: .6))),
                  ],
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

class _MockCard extends StatefulWidget {
  const _MockCard({required this.m, required this.onOpen});
  final DMock m;
  final VoidCallback onOpen;
  @override
  State<_MockCard> createState() => _MockCardState();
}

class _MockCardState extends State<_MockCard> {
  bool hover = false, down = false;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final m = widget.m;
    final d = Desk.i;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => down = true),
        onTapCancel: () => setState(() => down = false),
        onTapUp: (_) => setState(() => down = false),
        onTap: widget.onOpen,
        child: AnimatedScale(
          scale: down ? .985 : 1,
          duration: const Duration(milliseconds: 180),
          curve: const Cubic(.2, .9, .3, 1.1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: hover ? const Color(0x30FFFFFF) : p.line)),
            clipBehavior: Clip.antiAlias,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Container(
                  decoration: BoxDecoration(color: p.bg, border: Border(bottom: BorderSide(color: p.line))),
                  child: Stack(children: [
                    Positioned.fill(
                      child: ClipRect(
                        child: FittedBox(
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.topLeft,
                          // картинка показывается сразу; живой макет — только если картинки ещё нет
                          child: m.thumb != null
                              ? Image.memory(m.thumb!, width: 1440, height: 900, fit: BoxFit.cover, alignment: Alignment.topCenter, gaplessPlayback: true, filterQuality: FilterQuality.medium)
                              : SizedBox(width: 1440, height: 900, child: MockWeb(root: d.root, rel: 'mockups/${m.id}/index.html', interactive: false)),
                        ),
                      ),
                    ),
                    if (d.marks.contains(m.id)) const Positioned(top: 10, left: 10, child: NewTag()),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(m.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: p.ink))),
                    const SizedBox(width: 8),
                    StTag(m.status),
                  ]),
                  const SizedBox(height: 4),
                  Text(m.about, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: p.mut, height: 1.5)),
                  const SizedBox(height: 4),
                  Wrap(spacing: 10, children: [
                    for (final t in [m.date, 'версий: ${m.versions.isEmpty ? 1 : m.versions.length}', 'mockups/${m.id}/']) Text(t, style: TextStyle(fontSize: 12, color: p.mut)),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

void openMockup(BuildContext context, String id) {
  Desk.i.marks.remove(id);
  Navigator.of(context).push(PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (_, __, ___) => MockupView(id: id),
    transitionsBuilder: (_, a, __, child) {
      final c = CurvedAnimation(parent: a, curve: const Cubic(.2, .9, .3, 1.1));
      return FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: .98, end: 1.0).animate(c), child: child));
    },
  ));
}

const _dev = {
  'pc': ('ПК', Icons.desktop_windows_outlined, 0.0, 0.0),
  'tablet': ('Планшет', Icons.crop_portrait_rounded, 820.0, 1100.0),
  'phone': ('Телефон', Icons.smartphone_rounded, 390.0, 800.0),
};

class MockupView extends StatefulWidget {
  const MockupView({super.key, required this.id});
  final String id;
  @override
  State<MockupView> createState() => _MockupViewState();
}

class _MockupViewState extends State<MockupView> {
  final d = Desk.i;
  int ver = 0;
  String dev = 'pc';
  bool code = false;
  final note = TextEditingController();
  final noteFocus = FocusNode();
  String noteSaved = '';

  @override
  void initState() {
    super.initState();
    final m = _m;
    if (m != null) {
      note.text = noteSaved = m.note;
      if (!m.devices.contains(dev)) dev = m.devices.first;
    }
    noteFocus.addListener(() async {
      if (!noteFocus.hasFocus && note.text != noteSaved) {
        final e = await d.mockMeta(widget.id, note: note.text);
        noteSaved = note.text;
        if (mounted) toast(context, e == null ? 'Заметка сохранена' : 'Не сохранилось: $e');
      }
    });
  }

  @override
  void dispose() {
    note.dispose();
    noteFocus.dispose();
    super.dispose();
  }

  DMock? get _m => d.mockups.where((x) => x.id == widget.id).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.maybePop(context)},
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: p.bg,
          body: ListenableBuilder(
            listenable: d,
            builder: (context, _) {
              final m = _m;
              if (m == null) return Center(child: Text('Макета нет', style: TextStyle(color: p.mut)));
              final vers = m.versions.isNotEmpty ? m.versions : const [DVersion('Текущая', 'index.html')];
              if (ver >= vers.length || vers[ver].file.isEmpty) ver = 0;
              final old = ver > 0;
              final rel = 'mockups/${m.id}/${vers[ver].file}';
              return Column(children: [
                _bar(p, m, vers, old, rel),
                Expanded(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: code ? _code(p, rel) : _stage(p, m, rel)),
                    _side(p, m),
                  ]),
                ),
              ]);
            },
          ),
        ),
      ),
    );
  }

  Widget _bar(Pal p, DMock m, List<DVersion> vers, bool old, String rel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
      child: Row(children: [
        DIcb(Icons.arrow_back_ios_new_rounded, big: true, tip: 'Назад', onTap: () => Navigator.pop(context)),
        const SizedBox(width: 10),
        Flexible(child: Text(m.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink))),
        const SizedBox(width: 10),
        StTag(m.status),
        if (old) ...[
          const SizedBox(width: 20),
          Flexible(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
              decoration: BoxDecoration(color: const Color(0x1FFFD25F), borderRadius: BorderRadius.circular(999)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(child: Text('Старая версия: ${vers[ver].name}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.run))),
                const SizedBox(width: 8),
                DPill('К текущей', sm: true, onTap: () => setState(() => ver = 0)),
              ]),
            ),
          ),
        ],
        const Spacer(),
        DSeg<String>(
          value: code ? 'code' : dev,
          items: [
            for (final k in m.devices.where(_dev.containsKey)) (k, _dev[k]!.$1, _dev[k]!.$2, null),
            ('code', 'Код', Icons.code_rounded, null),
          ],
          onChanged: (v) => setState(() {
            if (v == 'code') {
              code = !code;
            } else {
              dev = v;
              code = false;
            }
          }),
        ),
        if (code) ...[
          const SizedBox(width: 10),
          DPill('Копировать', sm: true, icon: Icons.copy_rounded, onTap: () {
            final f = File(d.mockFile(m.id, rel.split('/').skip(2).join('/')));
            Clipboard.setData(ClipboardData(text: f.existsSync() ? f.readAsStringSync() : ''));
            toast(context, 'Скопировано');
          }),
        ],
      ]),
    );
  }

  Widget _stage(Pal p, DMock m, String rel) {
    final dv = _dev[dev]!;
    return Container(
      color: const Color(0xFF060607),
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(builder: (context, c) {
        final w = dv.$3 == 0 ? c.maxWidth : dv.$3.clamp(0, c.maxWidth).toDouble();
        final h = dv.$4 == 0 ? c.maxHeight : dv.$4.clamp(0, c.maxHeight).toDouble();
        return Center(
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: p.line, spreadRadius: 1)]),
            clipBehavior: Clip.antiAlias,
            child: MockWeb(key: ValueKey(rel), root: d.root, rel: rel),
          ),
        );
      }),
    );
  }

  Widget _code(Pal p, String rel) {
    final f = File('${d.root}/$rel');
    final src = f.existsSync() ? f.readAsStringSync() : '<!-- Код не загрузился -->';
    return Container(
      color: p.card2,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SelectableText(src, style: monoFont.copyWith(fontSize: 12.5, height: 1.55, color: p.ink)),
        ),
      ),
    );
  }

  Widget _h4(Pal p, String t) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(t, style: TextStyle(fontSize: 13, color: p.mut, fontWeight: FontWeight.w600)));

  Widget _side(Pal p, DMock m) {
    final can = d.canEdit;
    return Container(
      width: 320,
      decoration: BoxDecoration(color: p.card, border: Border(left: BorderSide(color: p.line))),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        _h4(p, 'Что это'),
        Text(m.about.isEmpty ? 'Описания нет' : m.about, style: TextStyle(fontSize: 14, color: p.mut, height: 1.5)),
        const SizedBox(height: 16),
        _h4(p, 'Статус'),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final e in stName.entries) _StBtn(k: e.key, on: m.status == e.key, enabled: can, onTap: () async {
            final err = await d.mockMeta(m.id, status: e.key);
            if (mounted) toast(context, err == null ? 'Статус: ${e.value}' : 'Не сохранилось: $err');
          }),
        ]),
        const SizedBox(height: 16),
        _h4(p, 'Заметка для агента'),
        TextField(
          controller: note,
          focusNode: noteFocus,
          enabled: can,
          minLines: 4,
          maxLines: 8,
          style: const TextStyle(fontSize: 14),
          decoration: deskField(p, hint: 'Что поправить. Агент прочитает это вместе с макетом.').copyWith(contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
        ),
        if (m.versions.isNotEmpty) ...[
          const SizedBox(height: 16),
          _h4(p, 'Версии'),
          for (var i = 0; i < m.versions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _VerBtn(
                name: m.versions[i].name,
                tag: i == ver ? 'открыта' : m.versions[i].file.isEmpty ? 'нет копии' : i > 0 ? 'раньше' : 'сейчас',
                on: i == ver,
                onTap: m.versions[i].file.isEmpty ? null : () => setState(() => ver = i),
              ),
            ),
        ],
        const SizedBox(height: 16),
        _h4(p, 'Файлы'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('mockups/${m.id}/', style: monoFont.copyWith(fontSize: 12, color: p.ink, fontWeight: FontWeight.w500)),
            for (final f in ['index.html', 'info.json', if (m.versions.any((v) => v.file.startsWith('versions/'))) 'versions/'])
              Padding(padding: const EdgeInsets.only(top: 4), child: Text(f, style: monoFont.copyWith(fontSize: 12, color: p.mut))),
          ]),
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (d.repo) DPill('Открыть папку', sm: true, icon: Icons.folder_outlined, onTap: () => d.openPath('mockups/${m.id}')),
          if (m.chat.isNotEmpty) DPill('В чате', sm: true, icon: Icons.chat_bubble_outline_rounded, onTap: () => launchUrl(Uri.parse(m.chat), mode: LaunchMode.externalApplication)),
        ]),
      ]),
    );
  }
}

class _StBtn extends StatelessWidget {
  const _StBtn({required this.k, required this.on, required this.enabled, required this.onTap});
  final String k;
  final bool on, enabled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final c = stColor(p, k);
    return Material(
      color: on ? c.withValues(alpha: .14) : Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: on ? c.withValues(alpha: .5) : p.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: enabled ? onTap : null,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Align(widthFactor: 1, child: Text(stName[k]!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: on ? c : p.mut))),
        ),
      ),
    );
  }
}

class _VerBtn extends StatefulWidget {
  const _VerBtn({required this.name, required this.tag, required this.on, this.onTap});
  final String name, tag;
  final bool on;
  final VoidCallback? onTap;
  @override
  State<_VerBtn> createState() => _VerBtnState();
}

class _VerBtnState extends State<_VerBtn> {
  bool h = false;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final dis = widget.onTap == null;
    return Opacity(
      opacity: dis ? .55 : 1,
      child: MouseRegion(
        cursor: dis ? SystemMouseCursors.basic : SystemMouseCursors.click,
        onEnter: (_) => setState(() => h = true),
        onExit: (_) => setState(() => h = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: h && !widget.on && !dis ? const Color(0x0DFFFFFF) : p.card2,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: widget.on ? p.mut : Colors.transparent),
            ),
            child: Row(children: [
              Expanded(child: Text(widget.name, style: TextStyle(fontSize: 13, color: p.ink))),
              const SizedBox(width: 8),
              Text(widget.tag, style: TextStyle(fontSize: 12, color: widget.on ? p.ink : p.mut)),
            ]),
          ),
        ),
      ),
    );
  }
}
