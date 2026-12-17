// Студия для ПК: раздел «Компоненты», как в старой версии (studio/ui/app.js: libPage, compPage, colorsPage, sizesPage).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../brand.dart';
import '../brand_data.dart';
import '../gen/icons.dart';
import '../ui.dart';
import 'kit.dart';
import 'lib_card.dart';
import 'lib_data.dart';
import 'mockups_page.dart' show DSeg;
import 'repo.dart';
import 'editor_page.dart';

/// Какая страница раздела открыта: lib, colors, sizes, new, logo:id, id компонента.
class LibNav {
  static final page = ValueNotifier<String>('lib');
  static final filter = ValueNotifier<String>('all');
  static void go(String p) {
    if (p == 'new') DeskEditor.reset();
    page.value = p;
  }
}

const _secIc = {'icons': Icons.interests_outlined, 'logos': Icons.token_outlined, 'Основа': Icons.palette_outlined, 'Компоненты': Icons.smart_button_outlined, 'Анимации': Icons.show_chart_rounded, 'Стилизация': Icons.show_chart_rounded, 'Шаблоны': Icons.smartphone_rounded};

class DeskLibraryPage extends StatefulWidget {
  const DeskLibraryPage({super.key});
  @override
  State<DeskLibraryPage> createState() => _DeskLibraryPageState();
}

class _DeskLibraryPageState extends State<DeskLibraryPage> {
  final sc = ScrollController();
  String cs = 'u'; // цвета: используются / доступные
  String? ask; // какой свободный цвет берём
  final askCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    LibView.i.load();
    LibNav.page.addListener(_top);
  }

  void _top() {
    if (sc.hasClients) sc.jumpTo(0);
    ask = null;
  }

  @override
  void dispose() {
    LibNav.page.removeListener(_top);
    sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([Desk.i, LibView.i, LibNav.page, LibNav.filter]),
      builder: (context, _) {
        final d = Desk.i, lib = d.lib, pg = LibNav.page.value;
        final c = lib.byId(pg);
        if (pg == 'new') return const DeskEditor();
        final lg = pg.startsWith('logo:') ? lib.brand.logo(pg.substring(5)) : null;
        if (c == null && lg == null && pg != 'colors' && pg != 'sizes' && pg != 'lib') WidgetsBinding.instance.addPostFrameCallback((_) => LibNav.page.value = 'lib');
        final lv = LibView.i;
        final plat = DSeg<String>(value: lv.plat, items: const [('html', 'HTML', null, null), ('dart', 'Dart', null, null)], onChanged: lv.setPlat);
        final pv = DSeg<String>(value: lv.pv, items: const [('dark', 'Тёмная', null, null), ('light', 'Светлая', null, null)], onChanged: lv.setPv);
        String title;
        var crumbs = <(String, VoidCallback)>[];
        var acts = <Widget>[];
        var after = <Widget>[plat];
        String help;
        Widget body;
        if (c != null) {
          title = c.title;
          crumbs = [('Компоненты', () => _toLib('all')), (c.section, () => _toLib(c.section))];
          if (d.repo) {
            acts = [
              DPill('Изменить', icon: Icons.code_rounded, onTap: () {
                DeskEditor.edit(c);
                LibNav.page.value = 'new';
              }),
              DPill('Открыть папку', icon: Icons.open_in_new_rounded, onTap: () => d.openPath('library/${c.id}')),
            ];
          }
          after = [plat, pv];
          help = c.phone ? 'phone' : 'comp';
          body = _compBody(c);
        } else if (pg == 'colors' || pg == 'sizes') {
          title = pg == 'colors' ? 'Цвета' : 'Размеры';
          crumbs = [('Компоненты', () => _toLib('all')), ('Основа', () => _toLib('Основа'))];
          acts = [DPill('Код', icon: Icons.code_rounded, onTap: () => tokCode(context, pg))];
          help = pg;
          body = pg == 'colors' ? _colors() : _sizes();
        } else if (lg != null) {
          title = lg.title;
          crumbs = [('Компоненты', () => _toLib('all')), ('Логотипы', () => _toLib('logos'))];
          acts = [DPill('Скачать', icon: Icons.download_rounded, acc: true, onTap: () => _downloadLogo(lg))];
          after = [plat];
          help = 'logo';
          body = LogoPageBody(brand: lib.brand, logo: lg, plat: lv.plat, onPlat: lv.setPlat, onDownloadKind: (k) => _saveLogoKind(lg, k));
        } else {
          title = 'Компоненты';
          after = [plat, pv];
          help = 'lib';
          body = LibNav.filter.value == 'icons'
              ? IconsView(
                  brand: lib.brand,
                  light: lv.pv == 'light',
                  plat: lv.plat,
                  onPlat: lv.setPlat,
                  header: Padding(padding: const EdgeInsets.only(bottom: 16), child: _chips()),
                  onAdd: d.repo ? _addIcon : null,
                  onDownload: _saveIcon,
                )
              : _libBody();
        }
        return Column(children: [
          DTop(title, crumbs: crumbs, actions: acts, help: help, after: after),
          Expanded(child: body),
        ]);
      },
    );
  }

  void _toLib(String f) {
    LibNav.filter.value = f;
    LibNav.page.value = 'lib';
  }

  // ---------- сетка: auto-fill minmax(300px, 1fr), gap 14 ----------
  static const _pad = EdgeInsets.fromLTRB(32, 20, 32, 60);

  Widget _scroll(List<Widget> Function(double w) items) => LayoutBuilder(builder: (context, box) {
        final w = (box.maxWidth - _pad.horizontal).clamp(280.0, 1320.0);
        final list = items(w);
        return Scrollbar(
          controller: sc,
          child: ListView.builder(
            controller: sc,
            padding: _pad,
            cacheExtent: 1200,
            itemCount: list.length,
            itemBuilder: (_, i) => Align(alignment: Alignment.topLeft, child: SizedBox(width: w, child: list[i])),
          ),
        );
      });

  List<Widget> _grid(double w, List<(Widget, String)> items, {double min = 300, double gap = 14, bool stretch = false}) => flowGrid(w, items, min: min, gap: gap, stretch: stretch);

  Widget _gh(String t) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 16),
        child: Text(t.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: .72, color: dp(context).mut)),
      );

  // ---------- главная раздела ----------
  Widget _libBody() {
    final lib = Desk.i.lib, f = LibNav.filter.value;
    final secs = lib.sections;
    return _scroll((w) {
      final b = lib.brand, light = LibView.i.pv == 'light';
      final out = <Widget>[Padding(padding: const EdgeInsets.only(bottom: 16), child: _chips())];
      if (f == 'all' || f == 'Основа') {
        out.add(_gh('Основа'));
        out.addAll(_grid(w, [(_baseTile('colors'), ''), (_baseTile('sizes'), '')]));
        out.add(const SizedBox(height: 2));
      }
      if (f == 'all') {
        out.add(IconsPeek(
            brand: b,
            light: light,
            w: w,
            onPick: (n) {
              BrandSel.i.set(() => BrandSel.i.sel = n);
              LibNav.filter.value = 'icons';
            },
            onAll: () => LibNav.filter.value = 'icons'));
        out.add(brandGh(context, 'Логотипы', n: '${b.logos.length}'));
      }
      if (f == 'logos') out.add(logoTool(context, w, Desk.i.repo ? _addLogo : null));
      if (f == 'all' || f == 'logos') {
        out.add(logoGrid(context, b, w, light, (id) => LibNav.page.value = 'logo:$id'));
        out.add(const SizedBox(height: 26));
      }
      if (f == 'logos') return out;
      for (final k in secs) {
        if (f != 'all' && f != k) continue;
        final list = lib.inSection(k).where((c) => c.variants.isNotEmpty).toList();
        if (list.isEmpty) continue;
        out.add(_gh(k));
        // как в старой версии: в общем списке широкая карточка стоит в обычной ячейке, на всю ширину — только на своей странице
        out.addAll(_grid(w, [for (final c in list) (CapCard(c), c.phone ? 'phone' : '')]));
        out.add(const SizedBox(height: 2));
      }
      return out;
    });
  }

  Widget _chips() {
    final lib = Desk.i.lib, b = lib.brand;
    return Wrap(spacing: 6, runSpacing: 6, children: [
      _chip('all', 'Все', lib.comps.length + 2 + b.icons.length + b.logos.length),
      _chip('Основа', 'Основа', 2),
      _chip('icons', 'Иконки', b.icons.length),
      _chip('logos', 'Логотипы', b.logos.length),
      for (final k in lib.sections) _chip(k, k, lib.comps.where((c) => c.section == k).length),
    ]);
  }

  // ---------- иконки и логотипы: добавить, скачать ----------
  Future<(String, String)?> _pickSvg() async {
    final f = await openFile(acceptedTypeGroups: const [XTypeGroup(label: 'SVG', extensions: ['svg'])]);
    if (f == null) return null;
    return (f.name, await f.readAsString());
  }

  void _addIcon() => addIconDialog(context, Desk.i.lib.brand, pickFile: _pickSvg, onSave: (n, ru, g, inner) async {
        final (e, msg) = await Desk.i.saveIcon(n, ru, g, inner);
        if (e != null) return e;
        BrandSel.i.set(() {
          BrandSel.i.fresh.add(n);
          BrandSel.i.sel = n;
          BrandSel.i.q = '';
        });
        if (mounted) toast(context, msg);
        return null;
      });

  void _addLogo() => addLogoDialog(context, Desk.i.lib.brand, pick: _pickSvg, onSave: (id, title, files) async {
        if (!files.containsKey('app') && files['mark'] != null) files['app'] = appFromMark(files['mark']!);
        final (e, msg) = await Desk.i.saveLogo(id, title, files);
        if (e != null) return e;
        if (mounted) toast(context, msg);
        return null;
      });

  /// var(--имя) → #код темы: файл для чужих программ, где нет tokens.css.
  String _resolved(String svg, bool light) {
    final b = Desk.i.lib.brand;
    return svg.replaceAllMapped(RegExp(r'var\(\s*--([\w-]+)\s*(?:,\s*([^)]+))?\)'), (m) {
      final h = b.hex(m.group(1)!, light);
      return h.isNotEmpty ? h : (m.group(2) ?? '#888888');
    });
  }

  Future<void> _write(String name, List<int> bytes) async {
    final loc = await getSaveLocation(suggestedName: name, acceptedTypeGroups: [XTypeGroup(label: name.split('.').last.toUpperCase(), extensions: [name.split('.').last])]);
    if (loc == null) return;
    try {
      File(loc.path).writeAsBytesSync(bytes);
      if (mounted) toast(context, 'Сохранено: ${loc.path}');
    } catch (e) {
      if (mounted) toast(context, 'Не удалось сохранить: $e');
    }
  }

  void _saveIcon(BIcon i) => BrandSel.i.colored
      ? _write('${i.name}-color.svg', const Utf8Codec().encode(iconFile(i.soft)))
      : _write('${i.name}.svg', const Utf8Codec().encode(iconFile(i.svg)));

  void _saveLogoKind(BLogo l, String k) => _write('${l.id}-$k.svg', const Utf8Codec().encode('${_resolved(l.of(k), false)}\n'));

  Future<List<int>> _png(String svg, int px) async {
    final d = SvgLite.parse(svg);
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final b = Desk.i.lib.brand;
    d?.paint(c, Size(px.toDouble(), px.toDouble()), color: b.tok('ink', false) ?? Colors.white, tok: (n) => b.tok(n, false));
    final img = await rec.endRecording().toImage(px, px);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    return bd!.buffer.asUint8List();
  }

  /// «Скачать»: все виды для тёмной и светлой темы и PNG иконки приложения в выбранную папку.
  Future<void> _downloadLogo(BLogo l) async {
    final dir = await getDirectoryPath(confirmButtonText: 'Сохранить сюда');
    if (dir == null) return;
    var n = 0;
    try {
      for (final (k, _) in logoKinds) {
        if (!l.has(k)) continue;
        File('$dir${Platform.pathSeparator}${l.id}-$k.svg').writeAsStringSync('${_resolved(l.of(k), false)}\n');
        File('$dir${Platform.pathSeparator}${l.id}-$k-light.svg').writeAsStringSync('${_resolved(l.of(k), true)}\n');
        n += 2;
      }
      for (final px in const [1024, 512, 192, 48, 32, 16]) {
        File('$dir${Platform.pathSeparator}${l.id}-app-$px.png').writeAsBytesSync(await _png(l.of('app'), px));
        n++;
      }
      if (mounted) toast(context, 'Скачано файлов: $n · $dir');
    } catch (e) {
      if (mounted) toast(context, 'Не удалось сохранить: $e');
    }
  }

  Widget _chip(String k, String t, int n) {
    final p = dp(context), on = LibNav.filter.value == k;
    final fg = on ? p.onAccent : p.mut;
    return Material(
      color: on ? p.accent : p.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11), side: BorderSide(color: on ? Colors.transparent : p.line)),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: () => LibNav.filter.value = k,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (k != 'all') ...[Icon(_secIc[k] ?? Icons.smart_button_outlined, size: 15, color: fg), const SizedBox(width: 7)],
            Text(t, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: fg)),
            const SizedBox(width: 7),
            Text('$n', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: fg.withValues(alpha: .6))),
          ]),
        ),
      ),
    );
  }

  Widget _baseTile(String id) {
    final p = dp(context), t = Desk.i.lib.tokens;
    final colors = id == 'colors';
    final sub = colors ? '${t.color.length} используются · ${t.free.length} доступны' : 'углы, отступы, текст, анимация';
    final files = colors ? 'colors.css · colors.dart' : 'sizes.css · sizes.dart';
    Widget art;
    if (colors) {
      final sw = t.color.values.take(12).map((v) => hexColor((v as Map)['dark'])).toList();
      art = SizedBox(
        width: 6 * 18 + 5 * 5,
        child: Wrap(spacing: 5, runSpacing: 5, children: [
          for (final c in sw) Container(width: 18, height: 18, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0x1AFFFFFF)))),
        ]),
      );
    } else {
      art = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (final (w, h, r) in const [(16.0, 16.0, 4.0), (24.0, 24.0, 8.0), (32.0, 32.0, 14.0), (40.0, 40.0, 20.0), (52.0, 28.0, 99.0)]) ...[
          Container(width: w, height: h, decoration: BoxDecoration(color: p.accent.withValues(alpha: .85), borderRadius: BorderRadius.circular(r))),
          if (w != 52) const SizedBox(width: 7),
        ],
      ]);
    }
    return _Hover(
      radius: 20,
      onTap: () => LibNav.page.value = id,
      builder: (h) => Container(
        constraints: const BoxConstraints(minHeight: 110),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: h ? const Color(0x30FFFFFF) : p.line),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [p.card, p.card, p.card2], stops: const [0, .4, 1]),
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(colors ? Icons.palette_outlined : Icons.smart_button_outlined, size: 18, color: p.mut),
                const SizedBox(width: 8),
                Text(colors ? 'Цвета' : 'Размеры', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink)),
              ]),
              const SizedBox(height: 3),
              Text(sub, style: TextStyle(fontSize: 13, color: p.mut)),
              const SizedBox(height: 3),
              Text(files, style: TextStyle(fontSize: 12, color: p.mut.withValues(alpha: .8))),
            ]),
          ),
          const SizedBox(width: 10),
          art,
        ]),
      ),
    );
  }

  // ---------- страница компонента ----------
  Widget _compBody(DComp c) {
    final p = dp(context);
    final note = LibView.i.plat == 'dart' && dartState(c) == 'stale';
    return _scroll((w) => [
          if (note)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text('Dart-код изменился, а Dart-превью в программе ещё старое: новое будет в следующей версии программы. Код во вкладках уже новый.', style: TextStyle(fontSize: 13, color: p.mut)),
            ),
          if (c.variants.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
              child: Center(child: Text('В info.json нет вариантов', style: TextStyle(color: p.mut))),
            )
          else
            ..._grid(w, [(DCompCard(c, key: ValueKey('page:${c.id}')), c.wide ? 'wide' : c.phone ? 'phone' : '')]),
        ]);
  }

  // ---------- цвета ----------
  String _cname(String k) => LibView.i.plat == 'html' ? 'var(--$k)' : 'context.pal.$k';

  void _copy(String text, [String? what]) {
    Clipboard.setData(ClipboardData(text: text));
    toast(context, 'Скопировано${what != null ? ' ($what)' : ''}: $text');
  }

  Widget _halves(Object? dark, Object? light) => SizedBox(
        height: 76,
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: _Hx('$dark', () => _copy('$dark', 'тёмная тема'))),
          Expanded(child: _Hx('$light', () => _copy('$light', 'светлая тема'))),
        ]),
      );

  Widget _colors() {
    final p = dp(context), t = Desk.i.lib.tokens;
    final color = t.color, free = t.free.entries.where((e) => !color.containsKey(e.key)).toList();
    final f = cs == 'f', can = Desk.i.repo;
    final hint = f ? (can ? 'Свободные цвета: «Взять» и написать, для чего' : 'Свободные цвета. Взять можно в программе с папкой репозитория') : 'У каждого цвета пример, где он стоит';
    return _scroll((w) {
      final out = <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Wrap(spacing: 14, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            DSeg<String>(value: cs, items: [('u', 'Используются', null, color.length), ('f', 'Доступные', null, free.length)], onChanged: (v) => setState(() {
                  cs = v;
                  ask = null;
                })),
            Text(hint, style: TextStyle(fontSize: 13, color: p.mut)),
          ]),
        ),
      ];
      if (!f) {
        out.addAll(_grid(w, [
          for (final e in color.entries)
            (
              _swc([
                _halves(e.value['dark'], e.value['light']),
                Container(
                  height: 46,
                  decoration: const BoxDecoration(color: Color(0xFF0B0B0D), border: Border.symmetric(horizontal: BorderSide(color: Color(0x10FFFFFF)))),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  child: _example(e.key, t),
                ),
                _Nmb(e.key, '${e.value['use'] ?? ''}', _cname(e.key), () => _copy(_cname(e.key), 'имя для кода')),
              ]),
              ''
            ),
        ], min: 210, gap: 12, stretch: true));
      } else if (free.isEmpty) {
        out.add(_empty('Все свободные цвета разобраны. Новые добавляются в tokens.json, раздел free.'));
      } else {
        out.addAll(_grid(w, [
          for (final e in free)
            (
              _swc([
                _halves(e.value['dark'], e.value['light']),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(e.key, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                        const SizedBox(height: 2),
                        Text('свободен', style: TextStyle(fontSize: 13, color: p.mut)),
                      ]),
                    ),
                    if (can && ask != e.key)
                      DPill('Взять', sm: true, onTap: () => setState(() {
                            ask = e.key;
                            askCtl.clear();
                          })),
                  ]),
                ),
                if (ask == e.key)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Row(children: [
                      Expanded(
                        child: SizedBox(
                          height: 34,
                          child: TextField(
                            controller: askCtl,
                            autofocus: true,
                            maxLength: 40,
                            onSubmitted: (_) => _take(e.key),
                            style: TextStyle(fontSize: 13, color: p.ink),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: 'Для чего? например: важное',
                              hintStyle: TextStyle(fontSize: 13, color: p.mut),
                              isDense: true,
                              filled: true,
                              fillColor: p.card2,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.line)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.mut)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      DPill('Добавить', sm: true, acc: true, onTap: () => _take(e.key)),
                    ]),
                  ),
              ]),
              ''
            ),
        ], min: 210, gap: 12, stretch: true));
      }
      return out;
    });
  }

  Future<void> _take(String key) async {
    final use = askCtl.text.trim();
    if (use.isEmpty) return;
    final r = await Desk.i.takeColor(key, use);
    if (!mounted) return;
    setState(() {
      ask = null;
      if (r.$1 == null) cs = 'u';
    });
    toast(context, r.$1 ?? r.$2);
  }

  Widget _swc(List<Widget> ch) {
    final p = dp(context);
    return Container(
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: ch),
    );
  }

  Widget _empty(String t) {
    final p = dp(context);
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
      child: Center(child: Text(t, textAlign: TextAlign.center, style: TextStyle(color: p.mut))),
    );
  }

  /// Живой пример, где стоит цвет (в тёмной теме), как colorExample.
  Widget _example(String k, DTokens t) {
    Color c(String n) => hexColor((t.color[n] as Map?)?['dark'] ?? '#888888');
    Widget chip(String txt, Color col) => Container(
          height: 24,
          padding: const EdgeInsets.fromLTRB(7, 0, 9, 0),
          decoration: BoxDecoration(color: col.withValues(alpha: .13), borderRadius: BorderRadius.circular(999)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 7, height: 7, decoration: BoxDecoration(color: col, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(txt, maxLines: 1, softWrap: false, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: col)),
          ]),
        );
    Widget box(Widget child, Color bg, {Color? border}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9), border: border == null ? null : Border.all(color: border)),
          child: DefaultTextStyle.merge(style: const TextStyle(fontSize: 12, color: Color(0xFFF4F5F7)), child: child),
        );
    Widget btn(String txt) => Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: c('accent'), borderRadius: BorderRadius.circular(9)),
          child: Center(widthFactor: 1, child: Text(txt, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c('onAccent')))),
        );
    // слова не рвутся: если тесно, пример целиком чуть уменьшается
    Widget row(List<Widget> ch) => FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < ch.length; i++) ...[if (i > 0) const SizedBox(width: 8), ch[i]]]));
    switch (k) {
      case 'bg':
        return box(const Text('весь экран'), c('bg'), border: c('line'));
      case 'card':
        return box(const Text('Карточка'), c('card'), border: c('line'));
      case 'card2':
        return box(
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Text('карточка '),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: c('card2'), borderRadius: BorderRadius.circular(7)), child: const Text('внутри')),
            ]),
            c('card'));
      case 'ink':
        return Text('Купить молоко', style: TextStyle(color: c('ink'), fontSize: 14, fontWeight: FontWeight.w700));
      case 'mut':
        return Text('Сегодня, 18:00', style: TextStyle(color: c('mut'), fontSize: 13));
      case 'line':
        return SizedBox(
          width: 130,
          child: DefaultTextStyle.merge(
            style: TextStyle(fontSize: 11, color: c('mut')),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Padding(padding: EdgeInsets.symmetric(vertical: 2), child: Text('Строка 1')),
              Container(padding: const EdgeInsets.symmetric(vertical: 2), decoration: BoxDecoration(border: Border(top: BorderSide(color: c('line')))), child: const Text('Строка 2')),
            ]),
          ),
        );
      case 'accent':
        return btn('Сохранить');
      case 'onAccent':
        return btn('текст на кнопке');
      case 'ok':
        return chip('готово', c('ok'));
      case 'bad':
        return row([chip('просрочено', c('bad')), Text('Удалить', style: TextStyle(color: c('bad'), fontWeight: FontWeight.w600, fontSize: 12))]);
      case 'run':
        return row([chip('идёт', c('run')), chip('ожидание', c('run'))]);
      case 'info':
        return SizedBox(
          height: 26,
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final (i, h) in const [(0, 10.0), (1, 18.0), (2, 14.0), (3, 24.0)]) ...[
              if (i > 0) const SizedBox(width: 4),
              Container(width: 8, height: h, decoration: BoxDecoration(color: c('info').withValues(alpha: i.isOdd ? 1 : .6), borderRadius: BorderRadius.circular(3))),
            ],
          ]),
        );
      case 'plan':
        return row([chip('работа', c('plan')), chip('дом', c('plan'))]);
      case 'off':
        return Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 34,
            height: 20,
            padding: const EdgeInsets.all(2),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(color: c('off'), borderRadius: BorderRadius.circular(999)),
            child: Container(width: 16, height: 16, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
          ),
          const SizedBox(width: 8),
          Text('выкл', style: TextStyle(color: c('mut'), fontSize: 13)),
        ]);
    }
    return FittedBox(fit: BoxFit.scaleDown, child: chip('${(t.color[k] as Map?)?['use'] ?? k}', c(k)));
  }

  // ---------- размеры ----------
  Widget _sizes() {
    final p = dp(context), t = Desk.i.lib.tokens, h = LibView.i.plat == 'html';
    final rad = t.sect('radius'), space = t.sect('space'), font = t.sect('font'), mot = t.sect('motion');
    num n(Object? v) => v is num ? v : num.tryParse('$v') ?? 0;
    Widget szh(String a, [String b = '']) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
          child: Text.rich(TextSpan(text: a, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.mut), children: [if (b.isNotEmpty) TextSpan(text: ' · $b', style: const TextStyle(fontWeight: FontWeight.w500))])),
        );
    Widget zbtn(String t, {double r = 15, Widget? lead}) => Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(r)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [if (lead != null) lead, Text(t, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.onAccent))]),
        );
    Widget emc(String b, [String s = '', double r = 20]) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(r), border: Border.all(color: p.line)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(b, style: TextStyle(fontSize: 13, fontWeight: s.isEmpty ? FontWeight.w400 : FontWeight.w700, color: s.isEmpty ? p.mut : p.ink)),
            if (s.isNotEmpty) ...[const SizedBox(height: 2), Text(s, style: TextStyle(fontSize: 13, color: p.mut))],
          ]),
        );
    Widget echip(String t, [double r = 999]) => Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(r), border: Border.all(color: p.line)),
          child: Center(widthFactor: 1, child: Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.ink))),
        );
    Widget emm(double r) => Container(
          width: 160,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(r), border: Border.all(color: p.line), boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 24, offset: Offset(0, 10))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: const Color(0x10FFFFFF), borderRadius: BorderRadius.circular(15)), child: Text('Изменить', style: TextStyle(fontSize: 13, color: p.ink))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), child: Text('Удалить', style: TextStyle(fontSize: 13, color: p.ink))),
          ]),
        );
    Widget gp(double v, {bool vert = false}) => vert ? SizedBox(height: v, width: double.infinity, child: const _Gap(vert: true)) : SizedBox(width: v, height: 38, child: const _Gap());
    Widget tile(String name, String k, String v, String u, Widget demo, {double hgt = 116}) => _Ezc(
          name: name,
          onTap: () => _copy(name, 'имя для кода'),
          demo: SizedBox(height: hgt, child: demo),
          title: '$k · $v',
          sub: u,
        );
    const ru = {'item': 'кнопки, поля, строки', 'card': 'карточки', 'menu': 'меню и нижние листы', 'pill': 'чипы, переключатели: круглые края'};
    Widget radDemo(String k, double v) => switch (k) {
          'item' => zbtn('Сохранить', r: v),
          'card' => emc('Купить молоко', 'Сегодня, 18:00', v),
          'menu' => emm(v),
          'pill' => echip('Готово', v),
          _ => zbtn(k, r: v),
        };
    const gu = {'xs': 'иконка и текст в кнопке', 'sm': 'между чипами', 'md': 'между карточками', 'lg': 'внутри карточки, от края до текста', 'xl': 'между разделами экрана'};
    Widget gapDemo(String k, double v) => switch (k) {
          'xs' => zbtn('Добавить', lead: Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 16, height: 16, decoration: BoxDecoration(color: p.onAccent.withValues(alpha: .7), borderRadius: BorderRadius.circular(5))), gp(v)])),
          'sm' => Row(mainAxisSize: MainAxisSize.min, children: [echip('Все'), gp(v), echip('Готово')]),
          'md' => Row(children: [Expanded(child: emc('Задача')), gp(v), Expanded(child: emc('Задача'))]),
          'lg' => Container(
              width: double.infinity,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
              clipBehavior: Clip.antiAlias,
              child: Stack(children: [
                const Positioned.fill(child: _Gap(plain: true)),
                Padding(
                  padding: EdgeInsets.all(v),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(8)),
                    child: Text('Заголовок', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.ink)),
                  ),
                ),
              ]),
            ),
          'xl' => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [emc('Раздел 1'), gp(v, vert: true), emc('Раздел 2')]),
          _ => Row(mainAxisSize: MainAxisSize.min, children: [echip('А'), gp(v), echip('Б')]),
        };
    final fu = {
      'title': ('заголовок экрана', TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -.56, color: p.ink), 'Задачи'),
      'body': ('обычный текст', TextStyle(fontSize: 15, color: p.ink), 'Купить молоко и хлеб'),
      'button': ('текст на кнопках', TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink), 'Сохранить'),
      'small': ('подписи, время', TextStyle(fontSize: 13, color: p.mut), 'Сегодня, 18:00'),
    };
    const mu = {'fast': 'нажатие на кнопку', 'normal': 'открытие меню, переключение'};
    final curve = (mot['curve'] as List?)?.map((x) => (x as num).toDouble()).toList() ?? const [.2, .9, .3, 1.1];
    return _scroll((w) => [
          szh('Скругления', 'насколько закруглены углы'),
          ..._grid(w, [for (final e in rad.entries) (tile(h ? 'var(--radius-${e.key})' : 'Radii.${e.key}', e.key, '${e.value}', ru[e.key] ?? '', Center(child: radDemo(e.key, n(e.value).toDouble().clamp(0, 999)))), '')], min: 230, gap: 12, stretch: true),
          szh('Отступы', 'зелёным показано расстояние'),
          ..._grid(w, [for (final e in space.entries) (tile(h ? 'var(--space-${e.key})' : 'Space.${e.key}', e.key, '${e.value}', gu[e.key] ?? 'отступ', Center(child: gapDemo(e.key, n(e.value).toDouble()))), '')], min: 230, gap: 12, stretch: true),
          szh('Текст'),
          ..._grid(w, [
            for (final e in font.entries)
              if (e.key != 'family')
                (
                  tile(h ? 'var(--font-${e.key})' : 'FontSize.${e.key}', e.key, '${e.value}', '${fu[e.key]?.$1 ?? 'текст'}, шрифт ${font['family']}',
                      Center(child: Text(fu[e.key]?.$3 ?? 'Текст', style: fu[e.key]?.$2 ?? TextStyle(fontSize: n(e.value).toDouble(), color: p.ink))),
                      hgt: 80),
                  ''
                ),
          ], min: 230, gap: 12, stretch: true),
          szh('Анимация', 'нажмите на кнопку'),
          ..._grid(w, [
            for (final k in const ['fast', 'normal'])
              if (mot[k] != null)
                (tile(h ? 'var(--motion-$k)' : 'Motion.$k', k, '${mot[k]} мс', mu[k]!, Center(child: _Press(ms: n(mot[k]).toInt(), curve: Cubic(curve[0], curve[1], curve[2], curve[3]), child: zbtn('Нажми'))), hgt: 80), ''),
          ], min: 230, gap: 12, stretch: true),
        ]);
  }
}

  /// Раскладка по строкам: обычная ячейка, широкая (на всю строку) или телефон 372.
List<Widget> flowGrid(double w, List<(Widget, String)> items, {double min = 300, double gap = 14, bool stretch = false}) {
  final cols = ((w + gap) / (min + gap)).floor().clamp(1, 99);
  final cw = (w - gap * (cols - 1)) / cols;
  final rows = <Widget>[];
  var cur = <Widget>[];
  var used = 0.0;
  void flush() {
    if (cur.isEmpty) return;
    final r = Row(crossAxisAlignment: stretch ? CrossAxisAlignment.stretch : CrossAxisAlignment.start, children: cur);
    // цвета и размеры: карточки строки одной высоты, как в старой версии
    rows.add(Padding(padding: EdgeInsets.only(bottom: gap), child: stretch ? IntrinsicHeight(child: r) : r));
    cur = [];
    used = 0;
  }

  for (final (wd, kind) in items) {
    final iw = kind == 'wide' ? w : kind == 'phone' ? (cw < 372 ? 372.0 : cw) : cw;
    if (used > 0 && used + gap + iw > w + .5) flush();
    if (used > 0) cur.add(SizedBox(width: gap));
    cur.add(SizedBox(width: iw, child: wd));
    used += (used > 0 ? gap : 0) + iw;
    if (kind == 'wide') flush();
  }
  flush();
  return rows;
}

/// Карточка с подписью: имя компонента и «Открыть ›».
class CapCard extends StatelessWidget {
  const CapCard(this.c, {super.key, this.onOpen});
  final DComp c;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final open = onOpen ?? () => LibNav.page.value = c.id;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      DCompCard(c, key: ValueKey('card:${c.id}')),
      const SizedBox(height: 6),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(children: [
          Expanded(
            child: Row(children: [
              Flexible(child: _Link(c.title, open, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink))),
              const SizedBox(width: 8),
              Flexible(child: Text(c.section, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: p.mut))),
            ]),
          ),
          const SizedBox(width: 8),
          _Link('Открыть ›', open, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: p.mut)),
        ]),
      ),
    ]);
  }
}

/// Цвет из '#RRGGBB' или '#RRGGBBAA'.
Color hexColor(Object? v) {
  var h = '$v'.replaceAll('#', '');
  if (h.length == 6) h = 'FF$h';
  if (h.length == 8 && '$v'.length == 9) h = h.substring(6) + h.substring(0, 6);
  return Color(int.tryParse(h, radix: 16) ?? 0xFF888888);
}

bool _isLight(Color c) => (c.r * 255 * 299 + c.g * 255 * 587 + c.b * 255 * 114) / 1000 > 140;

/// Окно кода токенов: colors / sizes, CSS или Dart.
void tokCode(BuildContext context, String page) {
  final html = LibView.i.plat == 'html', t = Desk.i.lib.tokens;
  final file = '${page == 'sizes' ? 'sizes' : 'colors'}${html ? '.css' : '.dart'}';
  final code = (page == 'sizes' ? (html ? t.sizesCss : t.sizesDart) : (html ? t.colorsCss : t.colorsDart)).replaceAll('\r', '').replaceFirst(RegExp(r'\n+$'), '');
  final lines = code.split('\n');
  showDialog(
    context: context,
    barrierColor: const Color(0xAA000000),
    builder: (c) {
      final p = dp(c);
      final mono = monoFont.copyWith(fontSize: 13, height: 1.7);
      return Dialog(
        backgroundColor: p.card,
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: p.line)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760, maxHeight: 680),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
              child: Row(children: [
                for (final col in const [Color(0xFFFF5F57), Color(0xFFFEBC2E), Color(0xFF28C840)]) ...[Container(width: 12, height: 12, decoration: BoxDecoration(color: col, shape: BoxShape.circle)), const SizedBox(width: 7)],
                const SizedBox(width: 6),
                Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line)),
                  child: Text(file, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink)),
                ),
                const Spacer(),
                DPill('Копировать всё', icon: Icons.copy_rounded, sm: true, onTap: () {
                  Clipboard.setData(ClipboardData(text: code));
                  toast(c, 'Скопировано: $file');
                }),
                const SizedBox(width: 8),
                DIcb(Icons.close_rounded, tip: 'Закрыть', onTap: () => Navigator.pop(c)),
              ]),
            ),
            Flexible(
              child: Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(15)),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
                      child: Text(List.generate(lines.length, (i) => '${i + 1}').join('\n'), textAlign: TextAlign.right, style: mono.copyWith(color: const Color(0x33FFFFFF))),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(right: 20),
                        child: SelectableText.rich(highlight(lines.join('\n'), html ? 'css' : 'dart', mono.copyWith(color: p.ink))),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      );
    },
  );
}

// ---------- мелкие детали ----------
class _Hover extends StatefulWidget {
  const _Hover({required this.builder, required this.onTap, this.radius = 20});
  final Widget Function(bool hover) builder;
  final VoidCallback onTap;
  final double radius;
  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => h = true),
        onExit: (_) => setState(() => h = false),
        child: GestureDetector(onTap: widget.onTap, child: widget.builder(h)),
      );
}

class _Link extends StatefulWidget {
  const _Link(this.t, this.f, {required this.style});
  final String t;
  final VoidCallback f;
  final TextStyle style;
  @override
  State<_Link> createState() => _LinkState();
}

class _LinkState extends State<_Link> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => h = true),
        onExit: (_) => setState(() => h = false),
        child: GestureDetector(
          onTap: widget.f,
          child: Text(widget.t, maxLines: 1, overflow: TextOverflow.ellipsis, style: widget.style.copyWith(decoration: h ? TextDecoration.underline : null, decorationColor: widget.style.color)),
        ),
      );
}

/// Половина образца цвета: #цвет и значок копирования при наведении.
class _Hx extends StatefulWidget {
  const _Hx(this.hex, this.onTap);
  final String hex;
  final VoidCallback onTap;
  @override
  State<_Hx> createState() => _HxState();
}

class _HxState extends State<_Hx> {
  bool h = false;
  @override
  Widget build(BuildContext context) {
    final c = hexColor(widget.hex);
    final fg = _isLight(c) ? Colors.black : Colors.white;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => h = true),
      onExit: (_) => setState(() => h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          color: c,
          foregroundDecoration: h ? const BoxDecoration(color: Color(0x0FFFFFFF)) : null,
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          alignment: Alignment.bottomLeft,
          child: Row(children: [
            Expanded(child: Text(widget.hex.toUpperCase(), maxLines: 1, overflow: TextOverflow.clip, style: monoFont.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: fg))),
            AnimatedOpacity(opacity: h ? .85 : 0, duration: const Duration(milliseconds: 150), child: Icon(Icons.copy_rounded, size: 14, color: fg)),
          ]),
        ),
      ),
    );
  }
}

/// Имя цвета: подпись и имя для кода при наведении.
class _Nmb extends StatefulWidget {
  const _Nmb(this.k, this.use, this.code, this.onTap);
  final String k, use, code;
  final VoidCallback onTap;
  @override
  State<_Nmb> createState() => _NmbState();
}

class _NmbState extends State<_Nmb> {
  bool h = false;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => h = true),
      onExit: (_) => setState(() => h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          color: h ? p.card2 : Colors.transparent,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.k, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                const SizedBox(height: 2),
                Text(widget.use, style: TextStyle(fontSize: 13, color: p.mut)),
              ]),
            ),
            AnimatedOpacity(
              opacity: h ? 1 : 0,
              duration: const Duration(milliseconds: 150),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(widget.code, style: monoFont.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: p.ink)),
                const SizedBox(width: 8),
                Icon(Icons.copy_rounded, size: 14, color: p.ink.withValues(alpha: .85)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Плитка размера: живой пример, «имя · значение», подпись, имя для кода при наведении.
class _Ezc extends StatefulWidget {
  const _Ezc({required this.name, required this.onTap, required this.demo, required this.title, required this.sub});
  final String name, title, sub;
  final VoidCallback onTap;
  final Widget demo;
  @override
  State<_Ezc> createState() => _EzcState();
}

class _EzcState extends State<_Ezc> {
  bool h = false;
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => h = true),
      onExit: (_) => setState(() => h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: h ? const Color(0x30FFFFFF) : p.line)),
          child: Stack(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(14)),
                clipBehavior: Clip.antiAlias,
                child: widget.demo,
              ),
              const SizedBox(height: 12),
              Text(widget.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink)),
              Text(widget.sub, style: TextStyle(fontSize: 13, color: p.mut, height: 1.5)),
            ]),
            Positioned(
              right: 0,
              top: 0,
              child: AnimatedOpacity(
                opacity: h ? 1 : 0,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(6)),
                  child: Text(widget.name, style: monoFont.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: p.mut)),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Зелёная штриховка: так показано расстояние.
class _Gap extends StatelessWidget {
  const _Gap({this.vert = false, this.plain = false});
  final bool vert, plain;
  @override
  Widget build(BuildContext context) {
    final ok = dp(context).ok;
    return CustomPaint(
      painter: _Stripes(),
      child: plain
          ? const SizedBox.expand()
          : Container(decoration: BoxDecoration(border: vert ? Border.symmetric(horizontal: BorderSide(color: ok)) : Border.symmetric(vertical: BorderSide(color: ok)))),
    );
  }
}

class _Stripes extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    canvas.clipRect(Offset.zero & s);
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0x223DDC7A));
    final pt = Paint()
      ..color = const Color(0x553DDC7A)
      ..strokeWidth = 3 / 1.4142;
    for (var x = -s.height; x < s.width + s.height; x += 6 / 1.4142 * 1.4142) {
      canvas.drawLine(Offset(x, s.height), Offset(x + s.height, 0), pt);
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => false;
}

/// Кнопка, которая сжимается при нажатии с длительностью токена анимации.
class _Press extends StatefulWidget {
  const _Press({required this.ms, required this.curve, required this.child});
  final int ms;
  final Curve curve;
  final Widget child;
  @override
  State<_Press> createState() => _PressState();
}

class _PressState extends State<_Press> {
  bool down = false;
  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => setState(() => down = true),
        onPointerUp: (_) => setState(() => down = false),
        onPointerCancel: (_) => setState(() => down = false),
        child: AnimatedScale(scale: down ? .94 : 1, duration: Duration(milliseconds: widget.ms), curve: widget.curve, child: widget.child),
      );
}
