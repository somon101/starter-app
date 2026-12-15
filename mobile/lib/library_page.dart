// Компоненты: каталог в 2 колонки, экран компонента, Цвета и Размеры.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data.dart';
import 'ui.dart';
import 'main.dart';
import 'gen/tokens.dart';
import 'brand.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String _f = 'Все';
  bool _search = false;
  String _q = '';
  String _plat = 'dart';

  void _open(Comp c) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CompPage(c)));

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = pal(context);
    final b = s.cat.brand;
    final secs = ['Все', 'Основа', 'Иконки', 'Логотипы', ...Catalog.sections.where((x) => s.cat.comps.any((c) => c.section == x))];
    int cnt(String x) => x == 'Все'
        ? s.cat.comps.length + 2 + b.icons.length + b.logos.length
        : x == 'Основа'
        ? 2
        : x == 'Иконки'
        ? b.icons.length
        : x == 'Логотипы'
        ? b.logos.length
        : s.cat.comps.where((c) => c.section == x).length;
    final list = s.cat.comps.where((c) => (_f == 'Все' || c.section == _f) && (_q.isEmpty || '${c.title} ${c.about}'.toLowerCase().contains(_q.toLowerCase()))).toList();
    final chips = SizedBox(
      height: 40,
      child: ShaderMask(
        shaderCallback: (r) => const LinearGradient(colors: [Colors.white, Colors.white, Colors.transparent], stops: [0, .88, 1]).createShader(r),
        blendMode: BlendMode.dstIn,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          children: [
            for (final x in secs)
              Padding(
                padding: const EdgeInsets.only(right: 6, bottom: 6),
                child: ChoiceChip(
                  label: Text('$x  ${cnt(x)}'),
                  selected: _f == x,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _f = x),
                  labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: _f == x ? p.onAccent : p.mut),
                  selectedColor: p.accent,
                  backgroundColor: p.bg,
                  side: BorderSide(color: _f == x ? Colors.transparent : p.line),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
      ),
    );
    final brandSec = _f == 'Иконки' || _f == 'Логотипы';
    return Column(
      children: [
        _search && !brandSec
            ? SafeArea(
                bottom: false,
                child: SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          autofocus: true,
                          onChanged: (v) => setState(() => _q = v),
                          decoration: InputDecoration(
                            hintText: 'Найти компонент…',
                            hintStyle: TextStyle(color: p.mut),
                            prefixIcon: Icon(Icons.search_rounded, color: p.mut),
                            filled: true,
                            fillColor: p.card,
                            isDense: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          _search = false;
                          _q = '';
                        }),
                        child: Text('Отмена', style: TextStyle(color: p.ink)),
                      ),
                    ],
                  ),
                ),
              )
            : TopBar(
                title: 'Компоненты',
                actions: [
                  if (!brandSec)
                    IconButton(
                      onPressed: () => setState(() => _search = true),
                      icon: Icon(Icons.search_rounded, color: p.mut),
                    ),
                ],
              ),
        if (_f == 'Иконки') ...[
          chips,
          Expanded(
            child: IconsView(brand: b, light: s.previewLight, plat: _plat, onPlat: (x) => setState(() => _plat = x), pad: const EdgeInsets.fromLTRB(16, 8, 16, 40)),
          ),
        ] else
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                chips,
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                  child: Row(
                    children: [
                      Text('Превью', style: TextStyle(color: p.mut, fontSize: 12.5)),
                      const Spacer(),
                      Seg<bool>(items: const {false: Icon(Icons.dark_mode_outlined), true: Icon(Icons.light_mode_outlined)}, value: s.previewLight, onChanged: s.setPreviewLight),
                    ],
                  ),
                ),
                if ((_f == 'Все' || _f == 'Основа') && _q.isEmpty) ...[
                  const Label('Основа'),
                  Padding(
                    padding: EdgeInsets.fromLTRB(14, 0, isWide(context) ? (MediaQuery.sizeOf(context).width - 680).clamp(14, 2000) : 14, 0),
                    child: Row(
                      children: [
                        Expanded(child: _baseTile('Цвета', '${(s.cat.tokens['color'] as Map).length} цветов', _dots(s, p), () => _push(const ColorsPage()))),
                        const SizedBox(width: 8),
                        Expanded(child: _baseTile('Размеры', 'углы, отступы, текст', _sizes(p), () => _push(const SizesPage()))),
                      ],
                    ),
                  ),
                ],
                if (_f == 'Все' && _q.isEmpty) ...[
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: LayoutBuilder(
                      builder: (c, bx) => IconsPeek(
                        brand: b,
                        light: s.previewLight,
                        w: bx.maxWidth,
                        onPick: (n) {
                          BrandSel.i.set(() => BrandSel.i.sel = n);
                          iconSheet(context, b, n, light: s.previewLight, plat: _plat, onPlat: (x) => setState(() => _plat = x));
                        },
                        onAll: () => setState(() => _f = 'Иконки'),
                      ),
                    ),
                  ),
                ],
                if ((_f == 'Все' && _q.isEmpty) || _f == 'Логотипы') ...[
                  if (_f == 'Все') const Label('Логотипы') else const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: LayoutBuilder(builder: (c, bx) => logoGrid(context, b, bx.maxWidth, s.previewLight, (id) => _push(LogoPage(id)))),
                  ),
                ],
                if (_f != 'Основа' && _f != 'Логотипы')
                  for (final sec in Catalog.sections)
                    if (list.any((c) => c.section == sec)) ...[Label(sec), CompGrid(list.where((c) => c.section == sec).toList(), open: _open)],
                if (list.isEmpty && _f != 'Основа' && _f != 'Логотипы' && !(_f == 'Все' && _q.isEmpty))
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Text('Ничего не нашлось', style: TextStyle(color: p.mut)),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  void _push(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

  Widget _baseTile(String t, String sub, Widget art, VoidCallback f) {
    final p = pal(context);
    return Material(
      color: p.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: f,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.mut, fontSize: 11.5),
              ),
              const SizedBox(height: 8),
              art,
            ],
          ),
        ),
      ),
    );
  }

  Widget _dots(Store s, Pal p) {
    final cols = (s.cat.tokens['color'] as Map).values.take(6).map((v) => _hex(v[s.light ? 'light' : 'dark'])).toList();
    return Row(
      children: [
        for (final c in cols)
          Container(
            margin: const EdgeInsets.only(right: 4),
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: p.line),
            ),
          ),
      ],
    );
  }

  Widget _sizes(Pal p) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (final w in [8.0, 11.0, 14.0, 17.0])
        Container(
          margin: const EdgeInsets.only(right: 4),
          width: w,
          height: w,
          decoration: BoxDecoration(color: p.mut.withValues(alpha: .6), borderRadius: BorderRadius.circular(4)),
        ),
      Container(
        width: 24,
        height: 12,
        decoration: BoxDecoration(color: p.mut.withValues(alpha: .6), borderRadius: BorderRadius.circular(6)),
      ),
    ],
  );
}

Color _hex(Object? v) {
  var h = '$v'.replaceAll('#', '');
  if (h.length == 6) h = 'FF$h';
  if (h.length == 8 && '$v'.length == 9) h = h.substring(6) + h.substring(0, 6); // #RRGGBBAA → AARRGGBB
  return Color(int.tryParse(h, radix: 16) ?? 0xFF888888);
}

/// Экран компонента: большое живое превью, варианты, код шторкой.
class CompPage extends StatefulWidget {
  const CompPage(this.comp, {super.key});
  final Comp comp;
  @override
  State<CompPage> createState() => _CompPageState();
}

class _CompPageState extends State<CompPage> {
  int _k = 0;

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = pal(context);
    final c = widget.comp;
    final v = c.variants.isEmpty ? null : c.variants[_k];
    final stage = c.phone
        ? 560.0
        : c.wide
        ? 280.0
        : 300.0;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  const SizedBox(width: 2),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20)),
                  Expanded(
                    child: Text(
                      c.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Код',
                    onPressed: () => codeSheet(context, c, _k),
                    icon: Icon(Icons.code_rounded, color: p.mut),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
            Expanded(
              child: Builder(
                builder: (context) {
                  final info = <Widget>[
                    Row(
                      children: [
                        Expanded(
                          child: Material(
                            color: p.card,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: p.line),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: _pick,
                              child: SizedBox(
                                height: 40,
                                child: Row(
                                  children: [
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        v?.name ?? '—',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Text('${_k + 1} из ${c.variants.length}', style: TextStyle(color: p.mut, fontSize: 12.5)),
                                    Icon(Icons.expand_more_rounded, color: p.mut),
                                    const SizedBox(width: 6),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Seg<bool>(items: const {false: Icon(Icons.dark_mode_outlined), true: Icon(Icons.light_mode_outlined)}, value: s.previewLight, onChanged: s.setPreviewLight),
                      ],
                    ),
                    if (c.variants.length > 1) ...[
                      const Label('Все варианты', pad: EdgeInsets.fromLTRB(2, 16, 2, 8)),
                      Group([
                        for (var i = 0; i < c.variants.length; i++)
                          RowItem(
                            lead: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(width: 40, height: 40, child: Preview(c, variant: i, interactive: false)),
                            ),
                            title: c.variants[i].name,
                            trail: i == _k
                                ? Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(color: p.ok, shape: BoxShape.circle),
                                  )
                                : null,
                            onTap: () => setState(() => _k = i),
                          ),
                      ], margin: EdgeInsets.zero),
                    ],
                    if (c.about.isNotEmpty) ...[const Label('Что это', pad: EdgeInsets.fromLTRB(2, 16, 2, 6)), Text(c.about, style: TextStyle(color: p.mut, fontSize: 14, height: 1.45))],
                    if (c.rules.isNotEmpty) ...[
                      const Label('Правила', pad: EdgeInsets.fromLTRB(2, 16, 2, 6)),
                      for (final r in c.rules)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 7),
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(color: p.mut, shape: BoxShape.circle),
                                ),
                              ),
                              const SizedBox(width: 9),
                              Expanded(child: Text(r, style: const TextStyle(fontSize: 14, height: 1.4))),
                            ],
                          ),
                        ),
                    ],
                    const Label('Файлы', pad: EdgeInsets.fromLTRB(2, 16, 2, 6)),
                    Group([RowItem(icon: Icons.folder_outlined, title: 'library/${c.id}', sub: c.files.map((f) => f.split('/').last).join(' · '))], margin: EdgeInsets.zero),
                  ];
                  if (isWide(context)) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: p.line),
                              ),
                              child: Preview(c, variant: _k, key: ValueKey('${c.id}$_k${s.previewLight}w')),
                            ),
                          ),
                          const SizedBox(width: 18),
                          SizedBox(
                            width: 380,
                            child: ListView(padding: EdgeInsets.zero, children: info),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                    children: [
                      Container(
                        height: stage,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: p.line),
                        ),
                        child: Preview(c, variant: _k, key: ValueKey('${c.id}$_k${s.previewLight}')),
                      ),
                      const SizedBox(height: 12),
                      ...info,
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _pick() {
    final c = widget.comp;
    sheet(context, (ctx) {
      final p = pal(ctx);
      return ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          const SheetTitle('Вариант'),
          for (var i = 0; i < c.variants.length; i++)
            RowItem(
              lead: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(width: 40, height: 40, child: Preview(c, variant: i, interactive: false)),
              ),
              title: c.variants[i].name,
              trail: i == _k ? Icon(Icons.check_rounded, color: p.ok) : null,
              onTap: () {
                setState(() => _k = i);
                Navigator.pop(ctx);
              },
            ),
        ],
      );
    });
  }
}

/// Код варианта и всего компонента; копирование.
void codeSheet(BuildContext context, Comp c, int k) {
  var lang = 'dart';
  sheet(
    context,
    full: true,
    (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final p = pal(ctx);
        final v = c.variants.isEmpty ? null : c.variants[k];
        final snippet = lang == 'dart'
            ? (v?.dart ?? '')
            : lang == 'html'
            ? (v?.html ?? '')
            : '';
        final full = lang == 'dart'
            ? c.dart
            : lang == 'css'
            ? c.css
            : '';
        Widget box(String title, String code) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(color: p.mut, fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: code));
                    haptic();
                    toast(ctx, 'Скопировано');
                  },
                  icon: Icon(Icons.copy_rounded, size: 16, color: p.ink),
                  label: Text('Копировать', style: TextStyle(color: p.ink, fontSize: 13)),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.bg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.line),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SelectableText(code, style: mono.copyWith(color: p.ink)),
              ),
            ),
            const SizedBox(height: 12),
          ],
        );
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(c.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
                Seg<String>(items: const {'dart': Text('Dart'), 'html': Text('HTML'), 'css': Text('CSS')}, value: lang, onChanged: (x) => set(() => lang = x)),
              ],
            ),
            const SizedBox(height: 8),
            if (snippet.isNotEmpty) box('Вариант «${v!.name}»', snippet),
            if (full.isNotEmpty) box(lang == 'dart' ? 'Файл компонента' : 'Стили', full),
            if (snippet.isEmpty && full.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text('Нет кода', style: TextStyle(color: p.mut)),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class ColorsPage extends StatelessWidget {
  const ColorsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = pal(context);
    final cols = (s.cat.tokens['color'] as Map).entries.toList();
    return _Sub(
      title: 'Цвета',
      children: [
        Group([
          for (final e in cols)
            RowItem(
              lead: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final m in ['dark', 'light'])
                    Container(
                      margin: const EdgeInsets.only(right: 4),
                      width: 22,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _hex(e.value[m]),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: p.line),
                      ),
                    ),
                ],
              ),
              title: '${e.key}',
              sub: '${e.value['use'] ?? ''} · ${e.value['dark']} / ${e.value['light']}',
              onTap: () {
                Clipboard.setData(ClipboardData(text: 'Pal.of(context).${e.key}'));
                toast(context, 'Скопировано: ${e.key}');
              },
            ),
        ], margin: EdgeInsets.zero),
      ],
    );
  }
}

class SizesPage extends StatelessWidget {
  const SizesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = pal(context);
    Widget grp(String title, String key, Widget Function(num) art) {
      final m = (s.cat.tokens[key] as Map? ?? {});
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Label(title, pad: const EdgeInsets.fromLTRB(2, 14, 2, 8)),
          Group([
            for (final e in m.entries)
              if (e.value is num)
                RowItem(
                  lead: SizedBox(width: 40, height: 36, child: Center(child: art(e.value))),
                  title: '${e.key}',
                  sub: '${e.value} px',
                ),
          ], margin: EdgeInsets.zero),
        ],
      );
    }

    return _Sub(
      title: 'Размеры',
      children: [
        grp(
          'Углы',
          'radius',
          (v) => Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: p.card2,
              border: Border.all(color: p.mut),
              borderRadius: BorderRadius.circular(v.toDouble().clamp(0, 15)),
            ),
          ),
        ),
        grp(
          'Отступы',
          'space',
          (v) => Container(
            width: v.toDouble().clamp(2, 36),
            height: 10,
            decoration: BoxDecoration(color: p.info, borderRadius: BorderRadius.circular(3)),
          ),
        ),
        grp(
          'Текст',
          'font',
          (v) => Text(
            'Аа',
            style: TextStyle(fontSize: v.toDouble().clamp(10, 26), fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// Страница логотипа: виды в обеих темах, размеры, цвета, правила, код.
class LogoPage extends StatefulWidget {
  const LogoPage(this.id, {super.key});
  final String id;
  @override
  State<LogoPage> createState() => _LogoPageState();
}

class _LogoPageState extends State<LogoPage> {
  String plat = 'dart';
  @override
  Widget build(BuildContext context) {
    final b = StoreScope.of(context).cat.brand;
    final l = b.logo(widget.id);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  const SizedBox(width: 2),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20)),
                  Expanded(
                    child: Text(
                      l?.title ?? widget.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: l == null ? const SizedBox() : LogoPageBody(brand: b, logo: l, plat: plat, onPlat: (x) => setState(() => plat = x)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sub extends StatelessWidget {
  const _Sub({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          SizedBox(
            height: 52,
            child: Row(
              children: [
                const SizedBox(width: 2),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20)),
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(14, 0, 14, 24), children: children),
          ),
        ],
      ),
    ),
  );
}
