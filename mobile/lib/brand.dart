// Разделы «Иконки» и «Логотипы» (макет mockups/icons-logos, одобрен): одни и те же экраны на ПК и телефоне.
// Сетка иконок с поиском и группами, окно иконки (размер, цвет, «Где стоит», код SVG/Dart),
// карточки логотипов «Полный · Знак · Иконка», страница логотипа, окна «+ Иконка» и «+ Логотип».
import 'dart:math' as math;
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'gen/tokens.dart';
import 'gen/icons.dart';
import 'brand_data.dart';
import 'ui.dart' show toast;
import 'desk/kit.dart' show DPill, DIcb, monoFont;
import 'desk/mockups_page.dart' show DSeg;

/// Выбор в разделах: живёт, пока открыта программа.
class BrandSel extends ChangeNotifier {
  BrandSel._();
  static final i = BrandSel._();
  String sel = 'plus', col = 'ink', q = '';
  double size = 24;

  /// Стиль иконок: линейные или цветные (вид «Мягкие», mockups/icons-2).
  bool colored = false;
  final kind = <String, String>{};
  final fresh = <String>{};
  void set(VoidCallback f) {
    f();
    notifyListeners();
  }
}

const brandCols = ['ink', 'mut', 'brand', 'ok', 'bad', 'run', 'info'];
const logoKinds = [('full', 'Полный'), ('mark', 'Знак'), ('app', 'Иконка')];

Pal _pv(bool light) => light ? Pal.light : Pal.dark;

/// Заголовок группы: «ИКОНКИ 43»
Widget brandGh(BuildContext c, String t, {String? n, Widget? end}) {
  final p = c.pal;
  return Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 14),
    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Text(t.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: .72, color: p.mut)),
      if (n != null) ...[const SizedBox(width: 8), Text(n, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: p.mut))],
      const Spacer(),
      if (end != null) end,
    ]),
  );
}

class BrandLink extends StatefulWidget {
  const BrandLink(this.t, this.onTap, {super.key});
  final String t;
  final VoidCallback onTap;
  @override
  State<BrandLink> createState() => _BrandLinkState();
}

class _BrandLinkState extends State<BrandLink> {
  bool h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => h = true),
      onExit: (_) => setState(() => h = false),
      child: GestureDetector(onTap: widget.onTap, child: Text(widget.t, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: h ? p.ink : p.mut))),
    );
  }
}

/// Рамка пунктиром: место для файла, пустой список.
class DashBox extends StatelessWidget {
  const DashBox({super.key, required this.child, this.color, this.radius = 18, this.fill});
  final Widget child;
  final Color? color, fill;
  final double radius;
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _Dash(color ?? context.pal.mut.withValues(alpha: .35), radius, fill), child: child);
}

class _Dash extends CustomPainter {
  _Dash(this.c, this.r, this.fill);
  final Color c;
  final double r;
  final Color? fill;
  @override
  void paint(Canvas canvas, Size s) {
    final rr = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(r)).deflate(.75);
    if (fill != null) canvas.drawRRect(rr, Paint()..color = fill!);
    final path = Path()..addRRect(rr);
    final paint = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, math.min(d + 5, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dash o) => o.c != c || o.fill != fill;
}

/// Плитки в сетке auto-fill minmax(104px, 1fr), отступ 10.
Widget brandWrap(double w, List<Widget> tiles, {double min = 104, double gap = 10}) {
  final cols = math.max(1, ((w + gap) / (min + gap)).floor());
  final tw = (w - gap * (cols - 1)) / cols;
  return Wrap(spacing: gap, runSpacing: gap, children: [for (final t in tiles) SizedBox(width: tw.floorToDouble(), child: t)]);
}

/// Иконка в превью: линейная цветом c или цветная своими токенами (по теме превью v).
Widget brandIcon(BIcon i, double size, Pal v, {Color? c, bool? colored}) => (colored ?? BrandSel.i.colored)
    ? SvgLiteView(SIcon.svg(i.soft), width: size, height: size, color: v.ink, tok: (n) => palColor(v, n))
    : SIcon(i.svg, size: size, color: c ?? v.ink);

int brandCols2(double w, {double min = 104, double gap = 10}) => math.max(1, ((w + gap) / (min + gap)).floor());

// ---------------- иконки ----------------
class IconTile extends StatefulWidget {
  const IconTile(this.icon, {super.key, required this.light, this.size = 24, this.on = false, this.fresh = false, required this.onTap});
  final BIcon icon;
  final bool light, on, fresh;
  final double size;
  final VoidCallback onTap;
  @override
  State<IconTile> createState() => _IconTileState();
}

class _IconTileState extends State<IconTile> {
  bool h = false, down = false;
  @override
  Widget build(BuildContext context) {
    final v = _pv(widget.light), i = widget.icon;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => h = true),
      onExit: (_) => setState(() => h = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => down = true),
        onTapUp: (_) => setState(() => down = false),
        onTapCancel: () => setState(() => down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: down ? .96 : 1,
          duration: const Duration(milliseconds: 120),
          child: Container(
            height: 112,
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 9),
            decoration: BoxDecoration(
              color: v.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: widget.on ? Colors.transparent : h ? v.ink.withValues(alpha: .2) : v.line),
            ),
            foregroundDecoration: widget.on ? BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: v.ink, width: 1.5)) : null,
            child: Stack(children: [
              Column(children: [
                Expanded(child: Center(child: brandIcon(i, widget.size, v))),
                // длинное название переносится на вторую строку, а не обрезается (правило 9, как в макете icons-2)
                SizedBox(
                  height: 32,
                  child: Center(child: Text(i.ru, maxLines: 2, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.25, color: v.ink))),
                ),
                Text(i.name, maxLines: 1, softWrap: false, overflow: TextOverflow.fade, style: monoFont.copyWith(fontSize: 11, height: 1.3, color: v.mut)),
              ]),
              if (widget.fresh)
                Positioned(
                  top: -2,
                  right: 2,
                  child: Tooltip(message: 'Новая', child: Container(width: 7, height: 7, decoration: BoxDecoration(color: v.ok, shape: BoxShape.circle))),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// В «Все»: две строки иконок и «Все N ›».
class IconsPeek extends StatelessWidget {
  const IconsPeek({super.key, required this.brand, required this.light, required this.w, required this.onPick, required this.onAll});
  final Brand brand;
  final bool light;
  final double w;
  final ValueChanged<String> onPick;
  final VoidCallback onAll;
  @override
  Widget build(BuildContext context) {
    final n = brand.icons.length;
    final take = brandCols2(w) * 2;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      brandGh(context, 'Иконки', n: '$n', end: BrandLink('Все $n ›', onAll)),
      if (n == 0)
        _empty(context, '0 иконок. Добавьте первую: «+ Иконка» в разделе «Иконки».')
      else
        brandWrap(w, [for (final i in brand.icons.take(take)) IconTile(i, light: light, fresh: BrandSel.i.fresh.contains(i.name), onTap: () => onPick(i.name))]),
      const SizedBox(height: 26),
    ]);
  }
}

Widget _empty(BuildContext c, String t, {String big = '0'}) {
  final p = c.pal;
  return DashBox(
    radius: 20,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      child: Column(children: [
        Text(big, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: p.ink)),
        const SizedBox(height: 4),
        Text(t, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: p.mut, height: 1.5)),
      ]),
    ),
  );
}

/// Раздел «Иконки»: поиск, размер, «+ Иконка», сетка по группам и окно иконки (справа или шторкой).
class IconsView extends StatefulWidget {
  const IconsView({super.key, required this.brand, required this.light, required this.plat, required this.onPlat, this.header, this.onAdd, this.onDownload, this.pad = const EdgeInsets.fromLTRB(32, 20, 32, 60)});
  final Brand brand;
  final bool light;
  final String plat;
  final ValueChanged<String> onPlat;
  final Widget? header;
  final VoidCallback? onAdd;
  final void Function(BIcon icon)? onDownload;
  final EdgeInsets pad;
  @override
  State<IconsView> createState() => _IconsViewState();
}

class _IconsViewState extends State<IconsView> {
  late final q = TextEditingController(text: BrandSel.i.q);
  final sc = ScrollController();

  @override
  void dispose() {
    q.dispose();
    sc.dispose();
    super.dispose();
  }

  void _pick(BIcon i, bool wide) {
    BrandSel.i.set(() => BrandSel.i.sel = i.name);
    if (!wide) iconSheet(context, widget.brand, i.name, light: widget.light, plat: widget.plat, onPlat: widget.onPlat, onDownload: widget.onDownload);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: BrandSel.i,
      builder: (context, _) => LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth >= 1100;
        final phone = box.maxWidth < 640;
        final s = BrandSel.i, b = widget.brand;
        final qq = s.q.trim().toLowerCase();
        final list = b.icons.where((i) => qq.isEmpty || i.name.contains(qq) || i.ru.toLowerCase().contains(qq) || i.group.toLowerCase().contains(qq)).toList();
        final sel = b.icon(s.sel) ?? (b.icons.isEmpty ? null : b.icons.first);
        final tool = _toolbar(context, phone);
        Widget grid(double w) {
          Widget tile(BIcon i) => IconTile(i, light: widget.light, size: s.size, on: wide && sel?.name == i.name, fresh: s.fresh.contains(i.name), onTap: () => _pick(i, wide));
          if (b.icons.isEmpty) return _empty(context, '0 иконок. Добавьте первую: «+ Иконка» вверху справа.');
          if (list.isEmpty) return _empty(context, 'иконок по слову «${s.q}». Попробуйте другое слово или добавьте свою: «+ Иконка» вверху справа.');
          if (qq.isNotEmpty) return brandWrap(w, [for (final i in list) tile(i)]);
          final p = context.pal;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final g in b.groups) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(2, g == b.groups.first ? 0 : 8, 2, 8),
                child: Text('$g · ${list.where((i) => i.group == g).length}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.mut)),
              ),
              brandWrap(w, [for (final i in list.where((i) => i.group == g)) tile(i)]),
              const SizedBox(height: 2),
            ],
          ]);
        }

        final pad = phone ? widget.pad.copyWith(left: 16, right: 16) : widget.pad;
        if (!wide) {
          return ListView(controller: sc, padding: pad, children: [
            if (widget.header != null) widget.header!,
            tool,
            LayoutBuilder(builder: (c, bx) => grid(bx.maxWidth)),
          ]);
        }
        return Padding(
          padding: EdgeInsets.fromLTRB(pad.left, pad.top, pad.right, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.header != null) widget.header!,
            tool,
            Expanded(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: ListView(controller: sc, padding: EdgeInsets.only(bottom: pad.bottom), children: [LayoutBuilder(builder: (c, bx) => grid(bx.maxWidth))]),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 340,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: pad.bottom),
                    child: sel == null ? const SizedBox() : IconPanel(brand: b, icon: sel, light: widget.light, plat: widget.plat, onPlat: widget.onPlat, onDownload: widget.onDownload),
                  ),
                ),
              ]),
            ),
          ]),
        );
      }),
    );
  }

  Widget _toolbar(BuildContext context, bool phone) {
    final p = context.pal, s = BrandSel.i;
    final style = DSeg<bool>(value: s.colored, items: const [(false, 'Линейные', null, null), (true, 'Цветные', null, null)], onChanged: (v) => s.set(() => s.colored = v));
    final row = Row(children: [
        Expanded(
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(15), border: Border.all(color: p.line)),
            child: Row(children: [
              Icon(Icons.search_rounded, size: 18, color: p.mut),
              const SizedBox(width: 9),
              Expanded(
                child: TextField(
                  controller: q,
                  onChanged: (v) => s.set(() => s.q = v),
                  style: TextStyle(fontSize: 15, color: p.ink),
                  decoration: InputDecoration(isCollapsed: true, border: InputBorder.none, hintText: 'Найти: плюс, arrow, файл', hintStyle: TextStyle(color: p.mut, fontSize: 15)),
                ),
              ),
              if (s.q.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    q.clear();
                    s.set(() => s.q = '');
                  },
                  child: Tooltip(message: 'Очистить', child: Icon(Icons.close_rounded, size: 16, color: p.mut)),
                ),
            ]),
          ),
        ),
        if (!phone) ...[
          const SizedBox(width: 10),
          style,
          const SizedBox(width: 10),
          DSeg<double>(value: s.size, items: const [(20.0, '20', null, null), (24.0, '24', null, null), (32.0, '32', null, null)], onChanged: (v) => s.set(() => s.size = v)),
        ],
        if (widget.onAdd != null) ...[const SizedBox(width: 10), DPill('Иконка', icon: Icons.add_rounded, sm: true, onTap: widget.onAdd)],
      ]);
    // на телефоне стиль — отдельной строкой под поиском: в одну строку не помещается
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: phone ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [row, const SizedBox(height: 10), style]) : row,
    );
  }
}

/// Окно иконки шторкой (узкий экран).
void iconSheet(BuildContext context, Brand b, String name, {required bool light, required String plat, required ValueChanged<String> onPlat, void Function(BIcon)? onDownload}) {
  final p = context.pal;
  var pl = plat;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: p.card,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    builder: (c) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * .88),
      child: StatefulBuilder(
        builder: (c, set) => ListenableBuilder(
          listenable: BrandSel.i,
          builder: (c, _) {
            final i = b.icon(BrandSel.i.sel) ?? b.icon(name);
            if (i == null) return const SizedBox();
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Stack(children: [
                  Center(child: Container(width: 42, height: 5, margin: const EdgeInsets.only(bottom: 6), decoration: BoxDecoration(color: p.mut.withValues(alpha: .3), borderRadius: BorderRadius.circular(9)))),
                  Positioned(right: 0, top: 0, child: DIcb(Icons.close_rounded, tip: 'Закрыть', onTap: () => Navigator.pop(c))),
                ]),
                const SizedBox(height: 6),
                IconPanel(
                    brand: b,
                    icon: i,
                    light: light,
                    plat: pl,
                    bare: true,
                    onPlat: (v) {
                      set(() => pl = v);
                      onPlat(v);
                    },
                    onDownload: onDownload),
              ]),
            );
          },
        ),
      ),
    ),
  );
}

/// Окно иконки: превью и размер, цвет, «Где стоит», код и «Копировать».
class IconPanel extends StatelessWidget {
  const IconPanel({super.key, required this.brand, required this.icon, required this.light, required this.plat, required this.onPlat, this.onDownload, this.bare = false});
  final Brand brand;
  final BIcon icon;
  final bool light, bare;
  final String plat;
  final ValueChanged<String> onPlat;
  final void Function(BIcon)? onDownload;

  String code(String col, double size, bool colored) {
    final sz = size == size.roundToDouble() ? '${size.toInt()}' : '$size';
    if (colored) {
      if (plat == 'dart') return 'SIcon(SIconsColor.${icon.camel}, size: $sz)';
      return '<svg width="$sz" height="$sz"\n  viewBox="0 0 24 24" fill="none"\n  stroke-width="1.8"\n  stroke-linecap="round"\n  stroke-linejoin="round">\n  ${icon.soft.replaceAll('><', '>\n  <')}\n</svg>';
    }
    if (plat == 'dart') return 'SIcon(SIcons.${icon.camel}, size: $sz, color: context.pal.$col)';
    return '<svg width="$sz" height="$sz"\n  viewBox="0 0 24 24" fill="none"\n  stroke="currentColor"\n  stroke-width="1.8"\n  stroke-linecap="round"\n  stroke-linejoin="round"\n  style="color:var(--$col)">\n  ${icon.svg.replaceAll('><', '>\n  <')}\n</svg>';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal, v = _pv(light), s = BrandSel.i;
    final c = brand.tok(s.col, light) ?? v.ink;
    final txt = code(s.col, s.size, s.colored);
    Widget lab(String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.mut)));
    final body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(10, 18, 10, 10),
        decoration: BoxDecoration(color: v.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: v.line)),
        child: Column(children: [
          SizedBox(height: 84, child: Center(child: brandIcon(icon, 72, v, c: c))),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: v.card, borderRadius: BorderRadius.circular(14)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final z in const [16.0, 20.0, 24.0, 32.0])
                Padding(
                  padding: EdgeInsets.only(right: z == 32 ? 0 : 4),
                  child: Material(
                    color: s.size == z ? v.card2 : Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11), side: BorderSide(color: s.size == z ? v.ink.withValues(alpha: .2) : Colors.transparent)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () => s.set(() => s.size = z),
                      child: SizedBox(
                        width: 58,
                        height: 58,
                        child: Column(children: [
                          Expanded(child: Center(child: brandIcon(icon, z, v, c: c))),
                          Text('${z.toInt()}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: v.mut)),
                          const SizedBox(height: 5),
                        ]),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(icon.ru, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.25, color: p.ink)),
            Text('${icon.name} · ${icon.group}', style: monoFont.copyWith(fontSize: 12.5, color: p.mut)),
          ]),
        ),
        if (onDownload != null) DIcb(Icons.download_rounded, tip: 'Скачать ${icon.name}.svg', onTap: () => onDownload!(icon)),
      ]),
      const SizedBox(height: 14),
      if (s.colored) ...[
        lab('Цвет · ${icon.color}'),
        Text.rich(TextSpan(children: [
          TextSpan(text: 'Свой у иконки. ', style: TextStyle(fontWeight: FontWeight.w600, color: p.ink)),
          const TextSpan(text: 'Цветная берёт цвета из токенов и сама меняется в светлой теме. Цвет задаётся в icons.json.'),
        ]), style: TextStyle(fontSize: 13, color: p.mut, height: 1.5)),
      ] else ...[
        lab('Цвет · ${s.col}'),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final n in brandCols)
            if (brand.tok(n, light) != null) _ColChip(n, brand.tok(n, light)!, on: s.col == n, onTap: () => s.set(() => s.col = n)),
        ]),
      ],
      const SizedBox(height: 14),
      lab('Где стоит · ${icon.uses.length}'),
      icon.uses.isEmpty
          ? Text.rich(TextSpan(children: [
              TextSpan(text: '0 компонентов. ', style: TextStyle(fontWeight: FontWeight.w600, color: p.ink)),
              const TextSpan(text: 'Иконка уже в общем наборе: возьмите её в новый компонент.'),
            ]), style: TextStyle(fontSize: 13, color: p.mut, height: 1.5))
          : Wrap(spacing: 6, runSpacing: 6, children: [
              for (final u in icon.uses)
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(999)),
                  child: Text(u, style: TextStyle(fontSize: 12.5, color: p.ink)),
                ),
            ]),
      const SizedBox(height: 14),
      CodeBlock(code: txt, tabs: const [('html', 'SVG'), ('dart', 'Dart')], tab: plat, onTab: onPlat, maxH: 190),
      const SizedBox(height: 14),
      AccButton('Копировать ${plat == 'dart' ? 'Dart' : 'SVG'}', Icons.content_copy_rounded, () {
        Clipboard.setData(ClipboardData(text: txt)).catchError((_) {});
        toast(context, 'Скопирован ${plat == 'dart' ? 'Dart' : 'SVG'}: ${icon.name}');
      }),
    ]);
    if (bare) return body;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: p.line)),
      child: body,
    );
  }
}

class _ColChip extends StatelessWidget {
  const _ColChip(this.n, this.c, {required this.on, required this.onTap});
  final String n;
  final Color c;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Material(
      color: p.bg,
      shape: StadiumBorder(side: BorderSide(color: on ? p.ink : p.line, width: on ? 1.5 : 1)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.fromLTRB(7, 0, 11, 0),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 16, height: 16, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: const Color(0x22FFFFFF)))),
            const SizedBox(width: 7),
            Text(n, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: on ? p.ink : p.mut)),
          ]),
        ),
      ),
    );
  }
}

/// Главная кнопка на всю ширину.
class AccButton extends StatelessWidget {
  const AccButton(this.t, this.icon, this.onTap, {super.key});
  final String t;
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Opacity(
      opacity: onTap == null ? .4 : 1,
      child: Material(
        color: p.accent,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 17, color: p.onAccent),
              const SizedBox(width: 8),
              Text(t, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.onAccent)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Код с подсветкой и вкладками SVG / Dart (или HTML / Dart).
class CodeBlock extends StatelessWidget {
  const CodeBlock({super.key, required this.code, required this.tabs, required this.tab, required this.onTab, this.maxH, this.onCopy});
  final String code, tab;
  final List<(String, String)> tabs;
  final ValueChanged<String> onTab;
  final double? maxH;
  final VoidCallback? onCopy;

  List<TextSpan> _spans(Pal p) {
    final out = <TextSpan>[];
    final re = RegExp(r'(<!--[\s\S]*?-->)|(</?[\w-]+|/?>)|([\w-]+)(=)("[^"]*")|(\b(?:SIcon|SIcons|SIconsColor|SLogo|SLogos|LogoKind)\b)|(\b\d+(?:\.\d+)?\b)');
    var last = 0;
    for (final m in re.allMatches(code)) {
      if (m.start > last) out.add(TextSpan(text: code.substring(last, m.start)));
      if (m.group(1) != null) {
        out.add(TextSpan(text: m.group(1), style: TextStyle(color: p.mut)));
      } else if (m.group(2) != null) {
        out.add(TextSpan(text: m.group(2), style: TextStyle(color: p.info)));
      } else if (m.group(3) != null) {
        out.addAll([TextSpan(text: m.group(3), style: TextStyle(color: p.plan)), TextSpan(text: m.group(4)), TextSpan(text: m.group(5), style: TextStyle(color: p.run))]);
      } else if (m.group(6) != null) {
        out.add(TextSpan(text: m.group(6), style: TextStyle(color: p.info)));
      } else {
        out.add(TextSpan(text: m.group(7), style: TextStyle(color: p.run)));
      }
      last = m.end;
    }
    if (last < code.length) out.add(TextSpan(text: code.substring(last)));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final text = SelectableText.rich(TextSpan(children: _spans(p)), style: monoFont.copyWith(fontSize: 12.5, height: 1.65, color: p.ink));
    return Container(
      decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
          child: Row(children: [
            SmallSeg(value: tab, items: tabs, onChanged: onTab, bg: p.card),
            const Spacer(),
            if (onCopy != null) DIcb(Icons.content_copy_rounded, tip: 'Копировать', onTap: onCopy),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          child: maxH == null ? text : ConstrainedBox(constraints: BoxConstraints(maxHeight: maxH!), child: SingleChildScrollView(child: text)),
        ),
      ]),
    );
  }
}

/// Маленький переключатель в шапке карточки (.vs): высота 28.
class SmallSeg extends StatelessWidget {
  const SmallSeg({super.key, required this.value, required this.items, required this.onChanged, this.bg});
  final String value;
  final List<(String, String)> items;
  final ValueChanged<String> onChanged;
  final Color? bg;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: bg ?? p.bg, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final (k, t) in items)
          Material(
            color: k == value ? p.accent : Colors.transparent,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onChanged(k),
              child: Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                alignment: Alignment.center,
                child: Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: k == value ? p.onAccent : p.mut)),
              ),
            ),
          ),
      ]),
    );
  }
}

// ---------------- логотипы ----------------
/// Логотип в нужном виде, в цветах темы превью.
class LogoArt extends StatelessWidget {
  const LogoArt(this.brand, this.logo, this.kind, {super.key, required this.light, this.big = false, this.h});
  final Brand brand;
  final BLogo logo;
  final String kind;
  final bool light, big;
  final double? h;
  @override
  Widget build(BuildContext context) {
    final v = _pv(light);
    final k = logo.has(kind) ? kind : (logo.has('mark') ? 'mark' : logo.has('full') ? 'full' : 'app');
    final height = h ?? (k == 'mark' ? (big ? 72.0 : 64.0) : k == 'app' ? (big ? 88.0 : 96.0) : (big ? 36.0 : 40.0));
    final art = SvgLiteView(logo.of(k), height: height, color: v.ink, tok: (n) => brand.tok(n, light));
    if (k != 'app') return art;
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(height * .23), boxShadow: [BoxShadow(color: light ? const Color(0x260D0F12) : const Color(0x66000000), blurRadius: 22, offset: const Offset(0, 10))]),
      child: art,
    );
  }
}

/// Карточка логотипа: «Полный · Знак · Иконка», код, подпись «Открыть ›».
class LogoCard extends StatelessWidget {
  const LogoCard({super.key, required this.brand, required this.logo, required this.light, required this.onOpen});
  final Brand brand;
  final BLogo logo;
  final bool light;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final p = context.pal, v = _pv(light);
    return ListenableBuilder(
      listenable: BrandSel.i,
      builder: (context, _) {
        final k = BrandSel.i.kind[logo.id] ?? 'full';
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
            child: Column(children: [
              SizedBox(
                height: 48,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: SmallSeg(value: k, items: logoKinds, onChanged: (x) => BrandSel.i.set(() => BrandSel.i.kind[logo.id] = x))),
                      ),
                    ),
                    const SizedBox(width: 8),
                    DIcb(Icons.code_rounded, tip: 'Код', onTap: onOpen),
                  ]),
                ),
              ),
              Container(height: 252, width: double.infinity, color: v.bg, padding: const EdgeInsets.all(20), alignment: Alignment.center, child: LogoArt(brand, logo, k, light: light)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Flexible(child: Text(logo.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: p.ink))),
                  const SizedBox(width: 8),
                  Text('Логотипы', style: TextStyle(fontSize: 12.5, color: p.mut)),
                ]),
              ),
              const SizedBox(width: 8),
              BrandLink('Открыть ›', onOpen),
            ]),
          ),
        ]);
      },
    );
  }
}

/// Сетка карточек логотипов: auto-fill minmax(300px, 1fr), отступ 14.
Widget logoGrid(BuildContext context, Brand b, double w, bool light, void Function(String id) open) {
  if (b.logos.isEmpty) return _empty(context, '0 логотипов. Добавьте первый: «+ Логотип» вверху справа.');
  final cols = math.max(1, ((w + 14) / (300 + 14)).floor());
  final tw = ((w - 14 * (cols - 1)) / cols).floorToDouble();
  return Wrap(spacing: 14, runSpacing: 22, children: [for (final l in b.logos) SizedBox(width: tw, child: LogoCard(brand: b, logo: l, light: light, onOpen: () => open(l.id)))]);
}

/// Строка над логотипами: подсказка и «+ Логотип».
Widget logoTool(BuildContext context, double w, VoidCallback? onAdd) {
  final p = context.pal;
  return Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(children: [
      Expanded(
          child: w < 420
              ? const SizedBox()
              : Text('У каждого логотипа три вида: полный, знак и иконка приложения. Каждый — для тёмной и светлой темы.', style: TextStyle(fontSize: 14, color: p.mut, height: 1.45))),
      if (onAdd != null) ...[const SizedBox(width: 10), DPill('Логотип', icon: Icons.add_rounded, sm: true, onTap: onAdd)],
    ]),
  );
}

/// Страница логотипа: виды в обеих темах, размеры иконки приложения, цвета, правила, код.
class LogoPageBody extends StatelessWidget {
  const LogoPageBody({super.key, required this.brand, required this.logo, required this.plat, required this.onPlat, this.onDownloadKind, this.pad = const EdgeInsets.fromLTRB(32, 20, 32, 60)});
  final Brand brand;
  final BLogo logo;
  final String plat;
  final ValueChanged<String> onPlat;
  final void Function(String kind)? onDownloadKind;
  final EdgeInsets pad;

  String code() => plat == 'dart'
      ? 'SLogo(SLogos.${logo.camel}, kind: LogoKind.full, height: 32)'
      : '<i class="logo" data-logo="${logo.id}" data-kind="full" style="height:32px"></i>\n<!-- logos.js рисует логотип в цветах темы -->';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return LayoutBuilder(builder: (context, box) {
      final phone = box.maxWidth < 640;
      final pd = phone ? const EdgeInsets.fromLTRB(16, 16, 16, 60) : pad;
      final w = box.maxWidth - pd.horizontal;
      final cols = box.maxWidth >= 1100 ? 3 : phone ? 1 : 2;
      final cw = ((w - 14 * (cols - 1)) / cols).floorToDouble();
      Widget half(String k, bool light) => Container(
            height: 150,
            width: double.infinity,
            color: _pv(light).bg,
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            child: LogoArt(brand, logo, k, light: light, big: true),
          );
      final kinds = [
        for (final (k, t) in logoKinds)
          if (logo.has(k)) (k, t),
      ];
      final views = Wrap(spacing: 14, runSpacing: 14, children: [
        for (final (k, t) in kinds)
          SizedBox(
            width: cw,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
              child: Column(children: [
                half(k, false),
                Container(height: 1, color: p.line),
                half(k, true),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink)),
                        Text('${logo.id}/$k.svg', style: monoFont.copyWith(fontSize: 12, color: p.mut)),
                      ]),
                    ),
                    if (onDownloadKind != null) DIcb(Icons.download_rounded, tip: 'Скачать $k.svg', onTap: () => onDownloadKind!(k)),
                  ]),
                ),
              ]),
            ),
          ),
      ]);
      final dv = _pv(false);
      final sizes = Container(
        width: double.infinity,
        padding: EdgeInsets.all(phone ? 18 : 24),
        decoration: BoxDecoration(color: dv.bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
        child: Wrap(spacing: phone ? 18 : 26, runSpacing: phone ? 18 : 22, crossAxisAlignment: WrapCrossAlignment.end, children: [
          for (final (n, s) in const [(1024, 96.0), (512, 72.0), (192, 56.0), (48, 48.0), (32, 32.0), (16, 16.0)])
            Column(mainAxisSize: MainAxisSize.min, children: [
              SvgLiteView(logo.of('app'), height: s, color: dv.ink, tok: (x) => brand.tok(x, false)),
              const SizedBox(height: 8),
              Text('$n', style: monoFont.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: dv.mut)),
            ]),
        ]),
      );
      Widget box2(Widget child) => Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
            child: child,
          );
      final colors = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        brandGh(context, 'Цвета'),
        box2(logo.colors.isEmpty
            ? Text('Свои цвета из файла: токены не заданы.', style: TextStyle(fontSize: 14, color: p.mut))
            : Wrap(spacing: 8, runSpacing: 8, children: [
                for (final n in logo.colors)
                  Container(
                    height: 36,
                    padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
                    decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(12)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), border: Border.all(color: const Color(0x22FFFFFF))),
                        child: Row(children: [
                          Container(width: 12, height: 20, color: brand.tok(n, false) ?? p.off),
                          Container(width: 12, height: 20, color: brand.tok(n, true) ?? p.off),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      Text(n, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.ink)),
                      if (n == 'ink') ...[const SizedBox(width: 6), Text('текст', style: TextStyle(fontSize: 11, color: p.mut))],
                    ]),
                  ),
              ])),
      ]);
      Widget li(String b, String t) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('•  ', style: TextStyle(fontSize: 14, color: p.mut, height: 1.5)),
              Expanded(
                child: Text.rich(TextSpan(children: [TextSpan(text: b, style: TextStyle(fontWeight: FontWeight.w600, color: p.ink)), TextSpan(text: t)]), style: TextStyle(fontSize: 14, color: p.mut, height: 1.5)),
              ),
            ]),
          );
      final rules = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        brandGh(context, 'Правила'),
        box2(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          li('Поле вокруг', ' — не меньше четверти знака.'),
          li('Знак', ' — не меньше 16 px, полный вид — не меньше 24 px в высоту.'),
          li('Не перекрашивать', ' и не растягивать: цвета берутся из темы сами.'),
        ])),
      ]);
      final txt = code();
      return ListView(padding: pd, children: [
        if (logo.about.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 16), child: Text(logo.about, style: TextStyle(fontSize: 14, color: p.mut))),
        brandGh(context, 'Виды · тёмная и светлая'),
        views,
        const SizedBox(height: 26),
        if (logo.app.isNotEmpty || logo.mark.isNotEmpty) ...[brandGh(context, 'Иконка приложения · размеры'), sizes, const SizedBox(height: 26)],
        box.maxWidth >= 900
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: colors), const SizedBox(width: 14), Expanded(child: rules)])
            : Column(children: [colors, const SizedBox(height: 26), rules]),
        const SizedBox(height: 26),
        brandGh(context, 'Код'),
        CodeBlock(
          code: txt,
          tabs: const [('html', 'HTML'), ('dart', 'Dart')],
          tab: plat,
          onTab: onPlat,
          onCopy: () {
            Clipboard.setData(ClipboardData(text: txt)).catchError((_) {});
            toast(context, 'Скопировано');
          },
        ),
      ]);
    });
  }
}

// ---------------- окно «+ Иконка» ----------------
/// pickFile: выбрать .svg (имя файла, текст). onSave: (ошибка или null).
Future<void> addIconDialog(BuildContext context, Brand b,
    {Future<(String, String)?> Function()? pickFile, required Future<String?> Function(String name, String ru, String group, String inner) onSave}) {
  final code = TextEditingController(), name = TextEditingController(), ru = TextEditingController();
  var group = b.groups.isEmpty ? 'Действия' : b.groups.first;
  var over = false, busy = false;
  var err = '';
  void fromFile(String file, String text, StateSetter set) {
    code.text = text;
    if (name.text.isEmpty) name.text = file.replaceAll(RegExp(r'\.svg$', caseSensitive: false), '').toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
    set(() {});
  }

  return showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (c) {
      final p = c.pal;
      final narrow = MediaQuery.sizeOf(c).width < 640;
      return Dialog(
        backgroundColor: p.card,
        insetPadding: narrow ? const EdgeInsets.fromLTRB(0, 40, 0, 0) : const EdgeInsets.all(24),
        alignment: narrow ? Alignment.bottomCenter : Alignment.center,
        shape: RoundedRectangleBorder(borderRadius: narrow ? const BorderRadius.vertical(top: Radius.circular(22)) : BorderRadius.circular(22), side: BorderSide(color: p.line)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: StatefulBuilder(builder: (c, set) {
            final ck = checkIcon(code.text);
            final n = name.text.trim();
            final okName = RegExp(r'^[a-z][a-z0-9-]*$').hasMatch(n);
            final taken = b.icon(n) != null;
            final notes = [
              if (code.text.trim().isNotEmpty) ...ck.notes,
              if (n.isNotEmpty)
                !okName
                    ? ('x', 'Имя: латиница, цифры и дефис, например arrow-up')
                    : taken
                        ? ('x', 'Имя $n уже есть: выберите другое')
                        : ('y', 'Имя свободно: SIcons.${brandCamel(n)}'),
            ];
            final can = ck.inner != null && okName && !taken && ru.text.trim().isNotEmpty && !busy;
            InputDecoration dec(String? hint) => InputDecoration(
                  isDense: true,
                  hintText: hint,
                  hintStyle: TextStyle(color: p.mut),
                  filled: true,
                  fillColor: p.bg,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.mut.withValues(alpha: .5))),
                );
            Widget fld(String l, Widget f) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.mut)),
                  const SizedBox(height: 6),
                  f,
                ]);
            final nameF = fld(
                'Имя латиницей',
                TextField(
                  controller: name,
                  onChanged: (_) => set(() {}),
                  style: TextStyle(fontSize: 14.5, color: p.ink),
                  decoration: dec('bookmark').copyWith(
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: n.isNotEmpty && (!okName || taken) ? p.bad : p.line))),
                ));
            final ruF = fld('Подпись', TextField(controller: ru, onChanged: (_) => set(() {}), style: TextStyle(fontSize: 14.5, color: p.ink), decoration: dec('Закладка')));
            final grF = fld(
                'Группа',
                DropdownButtonFormField<String>(
                  initialValue: group,
                  isExpanded: true,
                  dropdownColor: p.card2,
                  decoration: dec(null),
                  style: TextStyle(fontSize: 14.5, color: p.ink),
                  items: [for (final g in {...b.groups, 'Другое'}) DropdownMenuItem(value: g, child: Text(g))],
                  onChanged: (v) => set(() => group = v ?? group),
                ));
            Widget prev(bool light) {
              final v = _pv(light);
              return Container(
                height: 92,
                decoration: BoxDecoration(color: v.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: v.line)),
                child: ck.inner == null
                    ? Center(child: Text('нет иконки', style: TextStyle(fontSize: 13, color: v.mut)))
                    : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        for (final s in const [16.0, 24.0, 32.0]) ...[SIcon(ck.inner!, size: s, color: v.ink), if (s != 32) SizedBox(width: narrow ? 14 : 22)],
                      ]),
              );
            }

            final drop = DropTarget(
              onDragEntered: (_) => set(() => over = true),
              onDragExited: (_) => set(() => over = false),
              onDragDone: (d) async {
                set(() => over = false);
                if (d.files.isEmpty) return;
                final f = d.files.first;
                fromFile(f.name, await f.readAsString(), set);
              },
              child: DashBox(
                color: over ? p.ok : null,
                fill: over ? p.ok.withValues(alpha: .07) : null,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Container(width: 44, height: 44, decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(14)), child: Icon(Icons.upload_rounded, size: 20, color: p.ink)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text.rich(
                        TextSpan(children: [
                          TextSpan(text: 'Перетащите SVG сюда\n', style: TextStyle(fontWeight: FontWeight.w600, color: p.ink)),
                          const TextSpan(text: 'или вставьте код ниже'),
                          if (pickFile != null) ...[
                            const TextSpan(text: ' · '),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: GestureDetector(
                                onTap: () async {
                                  final r = await pickFile();
                                  if (r != null) fromFile(r.$1, r.$2, set);
                                },
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: Text('выбрать файл', style: TextStyle(fontSize: 14, color: p.ink, decoration: TextDecoration.underline, decorationColor: p.ink)),
                                ),
                              ),
                            ),
                          ],
                        ]),
                        style: TextStyle(fontSize: 14, color: p.mut, height: 1.45),
                      ),
                    ),
                  ]),
                ),
              ),
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Expanded(child: Text('Новая иконка', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: p.ink))),
                  DIcb(Icons.close_rounded, tip: 'Закрыть', onTap: () => Navigator.pop(c)),
                ]),
                const SizedBox(height: 14),
                drop,
                const SizedBox(height: 14),
                TextField(
                  controller: code,
                  minLines: 4,
                  maxLines: 8,
                  onChanged: (_) => set(() {}),
                  style: monoFont.copyWith(fontSize: 12.5, height: 1.6, color: p.ink),
                  decoration: dec('<svg viewBox="0 0 24 24">…</svg>').copyWith(fillColor: p.bg),
                ),
                const SizedBox(height: 14),
                narrow
                    ? Column(children: [nameF, const SizedBox(height: 10), ruF, const SizedBox(height: 10), grF])
                    : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: nameF), const SizedBox(width: 10), Expanded(child: ruF), const SizedBox(width: 10), Expanded(child: grF)]),
                const SizedBox(height: 14),
                Row(children: [Expanded(child: prev(false)), const SizedBox(width: 10), Expanded(child: prev(true))]),
                if (notes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  for (final (k, t) in notes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(k == 'y' ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded, size: 17, color: k == 'y' ? p.ok : k == 'w' ? p.run : p.bad),
                        ),
                        const SizedBox(width: 9),
                        Expanded(child: Text(t, style: TextStyle(fontSize: 13.5, height: 1.4, color: k == 'y' ? p.ok : k == 'w' ? p.run : p.bad))),
                      ]),
                    ),
                ],
                if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(err, style: TextStyle(fontSize: 13.5, color: p.bad))),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  DPill('Отмена', onTap: () => Navigator.pop(c)),
                  const SizedBox(width: 8),
                  DPill(busy ? 'Сохраняю…' : 'Сохранить',
                      acc: true,
                      onTap: can
                          ? () async {
                              set(() => busy = true);
                              final e = await onSave(n, ru.text.trim(), group, ck.inner!);
                              if (!c.mounted) return;
                              if (e == null) {
                                Navigator.pop(c);
                              } else {
                                set(() {
                                  busy = false;
                                  err = e;
                                });
                              }
                            }
                          : null),
                ]),
              ]),
            );
          }),
        ),
      );
    },
  );
}

// ---------------- окно «+ Логотип» ----------------
const _tr = {
  'а': 'a', 'б': 'b', 'в': 'v', 'г': 'g', 'д': 'd', 'е': 'e', 'ё': 'e', 'ж': 'zh', 'з': 'z', 'и': 'i', 'й': 'y', 'к': 'k', 'л': 'l', 'м': 'm', 'н': 'n', 'о': 'o', 'п': 'p', 'р': 'r',
  'с': 's', 'т': 't', 'у': 'u', 'ф': 'f', 'х': 'h', 'ц': 'c', 'ч': 'ch', 'ш': 'sh', 'щ': 'sch', 'ъ': '', 'ы': 'y', 'ь': '', 'э': 'e', 'ю': 'yu', 'я': 'ya',
};

/// «Мой проект» → my-proekt: имя папки и Dart.
String logoId(String t) {
  final s = t.toLowerCase().split('').map((c) => _tr[c] ?? c).join().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  return s.isEmpty ? '' : (RegExp(r'^[a-z]').hasMatch(s) ? s : 'l-$s');
}

/// pick: выбрать .svg (имя, текст). onSave(id, название, вид → svg): ошибка или null.
Future<void> addLogoDialog(BuildContext context, Brand b,
    {required Future<(String, String)?> Function() pick, required Future<String?> Function(String id, String title, Map<String, String> files) onSave}) {
  final title = TextEditingController();
  final files = <String, (String, String)>{};
  var busy = false;
  var err = '';
  return showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (c) {
      final p = c.pal;
      final narrow = MediaQuery.sizeOf(c).width < 640;
      return Dialog(
        backgroundColor: p.card,
        insetPadding: narrow ? const EdgeInsets.fromLTRB(0, 40, 0, 0) : const EdgeInsets.all(24),
        alignment: narrow ? Alignment.bottomCenter : Alignment.center,
        shape: RoundedRectangleBorder(borderRadius: narrow ? const BorderRadius.vertical(top: Radius.circular(22)) : BorderRadius.circular(22), side: BorderSide(color: p.line)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: StatefulBuilder(builder: (c, set) {
            final id = logoId(title.text);
            final taken = b.logo(id) != null;
            final can = id.isNotEmpty && !taken && files.isNotEmpty && !busy;
            Widget slot(String k, String t, String sub) {
              final f = files[k];
              Future<void> take(String name, String text) async {
                if (SvgLite.parse(text) == null) {
                  set(() => err = '$name: не похоже на SVG');
                  return;
                }
                set(() {
                  err = '';
                  files[k] = (name, text);
                });
              }

              return DropTarget(
                onDragDone: (d) async {
                  if (d.files.isNotEmpty) take(d.files.first.name, await d.files.first.readAsString());
                },
                child: GestureDetector(
                  onTap: () async {
                    final r = await pick();
                    if (r != null) take(r.$1, r.$2);
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: DashBox(
                      radius: 16,
                      color: f != null ? p.ok.withValues(alpha: .6) : null,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                        child: Column(children: [
                          f == null
                              ? Container(width: 40, height: 40, decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(12)), child: Icon(Icons.upload_rounded, size: 18, color: p.ink))
                              : SizedBox(height: 40, child: SvgLiteView(f.$2, height: 40, color: p.ink, tok: (n) => b.tok(n, false))),
                          const SizedBox(height: 6),
                          Text(t, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink)),
                          Text(f == null ? sub : f.$1, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: p.mut)),
                          Text.rich(
                              TextSpan(children: [
                                const TextSpan(text: 'SVG · '),
                                TextSpan(text: f == null ? 'выбрать файл' : 'заменить', style: const TextStyle(decoration: TextDecoration.underline)),
                              ]),
                              style: TextStyle(fontSize: 13, color: p.mut)),
                        ]),
                      ),
                    ),
                  ),
                ),
              );
            }

            final slots = [slot('full', 'Полный', 'знак и название'), slot('mark', 'Знак', 'без названия'), slot('app', 'Иконка приложения', 'квадрат 1024')];
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Expanded(child: Text('Новый логотип', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: p.ink))),
                  DIcb(Icons.close_rounded, tip: 'Закрыть', onTap: () => Navigator.pop(c)),
                ]),
                const SizedBox(height: 14),
                Text('Название', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.mut)),
                const SizedBox(height: 6),
                TextField(
                  controller: title,
                  onChanged: (_) => set(() {}),
                  style: TextStyle(fontSize: 14.5, color: p.ink),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Например, мой проект',
                    hintStyle: TextStyle(color: p.mut),
                    filled: true,
                    fillColor: p.bg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: taken ? p.bad : p.line)),
                  ),
                ),
                if (id.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(taken ? 'Логотип $id уже есть: выберите другое название' : 'Папка library/_logos/$id · SLogos.${brandCamel(id)}',
                        style: monoFont.copyWith(fontSize: 12, color: taken ? p.bad : p.mut)),
                  ),
                const SizedBox(height: 14),
                narrow
                    ? Column(children: [for (final s in slots) Padding(padding: const EdgeInsets.only(bottom: 10), child: s)])
                    : IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: slots[0]), const SizedBox(width: 10), Expanded(child: slots[1]), const SizedBox(width: 10), Expanded(child: slots[2])])),
                const SizedBox(height: 14),
                Text('Нужен хотя бы один вид. Нет иконки приложения — Студия соберёт её из знака. Цвета var(--имя) в SVG берутся из темы.', style: TextStyle(fontSize: 13, color: p.mut, height: 1.5)),
                if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err, style: TextStyle(fontSize: 13.5, color: p.bad))),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  DPill('Отмена', onTap: () => Navigator.pop(c)),
                  const SizedBox(width: 8),
                  DPill(busy ? 'Сохраняю…' : 'Сохранить',
                      acc: true,
                      onTap: can
                          ? () async {
                              set(() => busy = true);
                              final e = await onSave(id, title.text.trim(), {for (final e in files.entries) e.key: e.value.$2});
                              if (!c.mounted) return;
                              if (e == null) {
                                Navigator.pop(c);
                              } else {
                                set(() {
                                  busy = false;
                                  err = e;
                                });
                              }
                            }
                          : null),
                ]),
              ]),
            );
          }),
        ),
      );
    },
  );
}

/// Иконка приложения из знака: знак на квадрате с полем, как app.svg образцов.
String appFromMark(String mark) {
  final d = SvgLite.parse(mark);
  if (d == null) return '';
  final inner = svgInner(mark);
  final k = 40 / math.max(d.vw, d.vh);
  String n(double v) => v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
  return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" rx="15" style="fill:var(--card)"/>'
      '<g transform="translate(${n(32 - d.vw * k / 2)} ${n(32 - d.vh * k / 2)}) scale(${n(k)}) translate(${n(-d.vx)} ${n(-d.vy)})">$inner</g></svg>';
}
