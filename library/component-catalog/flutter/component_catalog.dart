// Каталог компонентов: плитки с маленькой схемой, названием и числом вариантов. Нужен tokens.dart.
// Сверху поиск по названию и счётчик. Пока грузится — бегущие заглушки. Ничего не нашлось — «0 компонентов» и «Очистить поиск».
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum CatalogState { ok, search, load, empty }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

String _pl(int n, List<String> f) => f[(n % 10 == 1 && n % 100 != 11)
    ? 0
    : (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 10 || n % 100 >= 20))
        ? 1
        : 2];

class CatalogItem {
  const CatalogItem(this.id, this.name, this.variants);
  final String id, name;
  final int variants;
}

const demoCatalog = [
  CatalogItem('acc', 'Аккордеон', 6),
  CatalogItem('feed', 'Лента событий', 15),
  CatalogItem('alert', 'Уведомления', 60),
  CatalogItem('ava', 'Аватар', 674),
  CatalogItem('badge', 'Метки', 316),
  CatalogItem('ban', 'Баннер', 20),
  CatalogItem('path', 'Путь', 18),
  CatalogItem('btn', 'Кнопка', 540),
  CatalogItem('grp', 'Группа кнопок', 48),
];

class ComponentCatalog extends StatefulWidget {
  const ComponentCatalog({super.key, this.state = CatalogState.ok, this.items = demoCatalog, this.onPick});
  final CatalogState state;
  final List<CatalogItem> items;
  final ValueChanged<CatalogItem?>? onPick;
  @override
  State<ComponentCatalog> createState() => _ComponentCatalogState();
}

class _ComponentCatalogState extends State<ComponentCatalog> {
  final _q = TextEditingController();
  final _focus = FocusNode();
  late bool _load;
  String? _sel;

  @override
  void initState() {
    super.initState();
    _reset();
    var last = _q.text;
    _q.addListener(() {
      if (_q.text == last) return;
      last = _q.text;
      setState(() => _load = false);
    });
    _focus.addListener(() => setState(() {}));
  }

  void _reset() {
    _q.text = switch (widget.state) { CatalogState.search => 'кноп', CatalogState.empty => 'таблица', _ => '' };
    _load = widget.state == CatalogState.load;
  }

  @override
  void didUpdateWidget(ComponentCatalog o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) _reset();
  }

  @override
  void dispose() {
    _q.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _q.clear();
    _focus.requestFocus();
  }

  static const _sr = '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>';
  static const _x = '<path d="M6 6l12 12M18 6L6 18"/>';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final q = _q.text.trim().toLowerCase();
    final f = widget.items.where((c) => c.name.toLowerCase().contains(q)).toList();
    final count = _load ? 'Загружаем…' : '${f.length} ${_pl(f.length, const ['компонент', 'компонента', 'компонентов'])}';
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Expanded(child: Text('Компоненты', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.ink))),
            const SizedBox(width: 10),
            Text(count, style: TextStyle(fontSize: 13, color: p.mut)),
          ]),
          const SizedBox(height: 12),
          Container(
            height: 40,
            padding: const EdgeInsets.fromLTRB(12, 0, 6, 0),
            decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(12), border: Border.all(color: _focus.hasFocus ? p.blue : p.line)),
            child: Row(children: [
              _Ico(_sr, size: 17, color: p.mut),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _q,
                  focusNode: _focus,
                  cursorColor: p.ink,
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, color: p.ink),
                  decoration: InputDecoration.collapsed(hintText: 'Поиск компонентов', hintStyle: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, color: p.mut)),
                ),
              ),
              if (_q.text.isNotEmpty) ...[const SizedBox(width: 8), _XBtn(icon: _x, label: 'Очистить поиск', onTap: _clear)],
            ]),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 470,
            child: LayoutBuilder(builder: (_, c) {
              final n = math.max(1, ((c.maxWidth + 12) / 152).floor());
              final w = (c.maxWidth - 12 * (n - 1)) / n;
              if (!_load && f.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 120, 20, 0),
                  child: Column(children: [
                    Text('0 компонентов', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.5, color: p.ink)),
                    const SizedBox(height: 6),
                    Text('Проверьте написание или очистите поиск', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, height: 1.5, color: p.mut)),
                    const SizedBox(height: 6),
                    _Ghost(label: 'Очистить поиск', onTap: _clear),
                  ]),
                );
              }
              return _FadeScroll(
                fade: 40,
                child: Wrap(spacing: 12, runSpacing: 14, children: [
                  if (_load)
                    for (var i = 0; i < 6; i++) SizedBox(width: w, child: const _SkTile())
                  else
                    for (final it in f)
                      SizedBox(
                        width: w,
                        child: _Tile(
                          item: it,
                          sel: _sel == it.id,
                          onTap: () {
                            setState(() => _sel = _sel == it.id ? null : it.id);
                            widget.onPick?.call(_sel == null ? null : it);
                          },
                        ),
                      ),
                ]),
              );
            }),
          ),
        ]),
      ),
    );
  }
}

class _Tile extends StatefulWidget {
  const _Tile({required this.item, required this.sel, required this.onTap});
  final CatalogItem item;
  final bool sel;
  final VoidCallback onTap;
  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final it = widget.item;
    return Semantics(
      button: true,
      selected: widget.sel,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 96,
              decoration: BoxDecoration(
                color: _mix(p.ink, p.card2, .04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: widget.sel ? p.blue : _h ? p.ink.withValues(alpha: .22) : p.line),
              ),
              child: CustomPaint(painter: _PvPaint(it.id, p)),
            ),
            const SizedBox(height: 9),
            Text(it.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.25, color: p.ink)),
            const SizedBox(height: 3),
            Text('${it.variants} ${_pl(it.variants, const ['вариант', 'варианта', 'вариантов'])}', style: TextStyle(fontSize: 12.5, height: 1.5, color: p.mut)),
          ]),
        ),
      ),
    );
  }
}

/// Заглушка плитки: схема и две строки с бегущим бликом.
class _SkTile extends StatefulWidget {
  const _SkTile();
  @override
  State<_SkTile> createState() => _SkTileState();
}

class _SkTileState extends State<_SkTile> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final lo = p.card2, hi = _mix(p.ink, p.card2, .09);
    return AnimatedBuilder(
      animation: _a,
      builder: (_, __) {
        // фон в 2,5 раза шире полоски, сдвиг от 100% до -150% (как background-position в HTML)
        final pos = 1 - _a.value * 2.5;
        Widget bar(double h, double r, double wf) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: wf,
              child: Container(
                height: h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(r),
                  gradient: LinearGradient(
                    begin: Alignment(-1 - 3 * pos, 0),
                    end: Alignment(4 - 3 * pos, 0),
                    colors: [lo, lo, hi, lo, lo],
                    stops: const [0, .4, .5, .6, 1],
                  ),
                ),
              ),
            );
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          bar(96, 14, 1),
          const SizedBox(height: 9),
          bar(14, 8, .7),
          const SizedBox(height: 3),
          bar(11, 8, .45),
        ]);
      },
    );
  }
}

class _PvPaint extends CustomPainter {
  _PvPaint(this.id, this.p);
  final String id;
  final Pal p;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / 160, size.height / 96);
    canvas.save();
    canvas.translate((size.width - 160 * s) / 2, (size.height - 96 * s) / 2);
    canvas.scale(s);
    final kf = Paint()..color = p.card;
    final ks = Paint()
      ..color = p.ink.withValues(alpha: .1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final gf = Paint()..color = p.mut.withValues(alpha: .42);
    void k(double x, double y, double w, double h, [double r = 6]) {
      final rr = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
      canvas.drawRRect(rr, kf);
      canvas.drawRRect(rr, ks);
    }

    void g(double x, double y, double w, [double h = 4]) => canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(h / 2)), gf);
    void d(double x, double y, Color c, [double r = 4]) => canvas.drawCircle(Offset(x, y), r, Paint()..color = c);
    void cur(double x, double y, Color c) => canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..relativeLineTo(11, 4.5)
          ..relativeLineTo(-4.6, 1.6)
          ..relativeLineTo(-1.6, 4.6)
          ..close(),
        Paint()..color = c);
    void op(double o, void Function() f) {
      canvas.saveLayer(null, Paint()..color = Colors.black.withValues(alpha: o));
      f();
      canvas.restore();
    }

    switch (id) {
      case 'acc':
        k(44, 10, 72, 14, 5);
        g(52, 15, 34);
        k(32, 30, 96, 36);
        g(40, 37, 58);
        g(40, 46, 72);
        g(40, 55, 40);
        k(44, 72, 72, 14, 5);
        g(52, 77, 30);
        cur(98, 56, p.ok);
      case 'feed':
        op(.55, () => k(44, 4, 72, 88, 8));
        k(26, 16, 100, 16, 8);
        d(35, 24, p.orange);
        g(44, 22, 70);
        k(50, 40, 76, 16, 8);
        d(59, 48, p.cyan);
        g(68, 46, 50);
        k(64, 64, 46, 16, 8);
        d(73, 72, p.plan);
        g(82, 70, 20);
      case 'alert':
        for (final (y, c) in [(8.0, p.bad), (37.0, p.orange), (66.0, p.ok)]) {
          k(34, y, 92, 22);
          d(45, y + 11, c);
          g(55, y + 6, 60);
          g(55, y + 13, 38);
        }
      case 'ava':
        canvas.drawCircle(const Offset(80, 48), 33, kf);
        canvas.drawCircle(const Offset(80, 48), 33, ks);
        canvas.drawCircle(const Offset(80, 41), 11, gf);
        canvas.drawPath(_svgPath('M58 71c4-9 12-13 22-13s18 4 22 13a33 33 0 0 1-44 0z'), gf);
      case 'badge':
        k(46, 14, 70, 16, 8);
        d(56, 22, p.orange);
        g(64, 20, 42);
        k(38, 40, 86, 16, 8);
        d(48, 48, p.plan);
        g(56, 46, 58);
        k(46, 66, 70, 16, 8);
        d(56, 74, p.ok, 3);
        g(64, 72, 42);
      case 'ban':
        op(.6, () {
          k(46, 10, 70, 76, 7);
          g(54, 16, 4, 3);
          g(60, 16, 4, 3);
        });
        k(28, 26, 104, 18, 6);
        d(39, 35, p.orange);
        g(48, 33, 62);
        g(118, 33, 6);
        op(.5, () => g(54, 52, 54, 28));
      case 'path':
        k(22, 38, 116, 20, 7);
        d(33, 48, p.plan, 3.5);
        g(48, 46, 4, 4);
        g(58, 46, 26);
        g(90, 46, 4, 4);
        g(100, 46, 28);
      case 'btn':
        k(42, 36, 76, 22, 7);
        g(54, 45, 52);
        cur(86, 54, p.blue);
      case 'grp':
        k(22, 36, 116, 22, 7);
        g(30, 45, 22);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(64, 43, 32, 8), const Radius.circular(4)), Paint()..color = p.orange);
        g(108, 45, 22);
        canvas.drawRect(const Rect.fromLTWH(58, 40, 1, 14), gf);
        canvas.drawRect(const Rect.fromLTWH(101, 40, 1, 14), gf);
        cur(90, 54, p.mut);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PvPaint o) => o.id != id || o.p != p;
}

class _XBtn extends StatefulWidget {
  const _XBtn({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;
  @override
  State<_XBtn> createState() => _XBtnState();
}

class _XBtnState extends State<_XBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), color: _h ? p.ink.withValues(alpha: .07) : null),
            child: _Ico(widget.icon, size: 18, color: _h ? p.ink : p.mut),
          ),
        ),
      ),
    );
  }
}

class _Ghost extends StatefulWidget {
  const _Ghost({required this.label, required this.onTap, this.h = 34, this.font = 13.5});
  final String label;
  final VoidCallback onTap;
  final double h, font;
  @override
  State<_Ghost> createState() => _GhostState();
}

class _GhostState extends State<_Ghost> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          height: widget.h,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: _h ? _mix(p.card, p.ink, .9) : p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [Text(widget.label, maxLines: 1, softWrap: false, style: TextStyle(fontSize: widget.font, fontWeight: FontWeight.w600, color: p.ink))]),
        ),
      ),
    );
  }
}

// ---- Список длиннее окна: низ затемняется, пока не долистали ----
class _FadeScroll extends StatefulWidget {
  const _FadeScroll({required this.child, this.fade = 36, this.controller});
  final Widget child;
  final double fade;
  final ScrollController? controller;
  @override
  State<_FadeScroll> createState() => _FadeScrollState();
}

class _FadeScrollState extends State<_FadeScroll> {
  late final ScrollController _c = widget.controller ?? ScrollController();
  bool _show = false;
  void _upd() {
    if (!_c.hasClients) return;
    final p = _c.position;
    final s = p.maxScrollExtent > 1 && p.pixels < p.maxScrollExtent - 2;
    if (s != _show) setState(() => _show = s);
  }
  @override
  void initState() {
    super.initState();
    _c.addListener(_upd);
  }
  @override
  void dispose() {
    _c.removeListener(_upd);
    if (widget.controller == null) _c.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _upd() : null);
    final sc = NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        _upd();
        return false;
      },
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(controller: _c, child: widget.child),
      ),
    );
    if (!_show) return sc;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Colors.black, Colors.black, Colors.transparent],
        stops: [0, ((r.height - widget.fade) / r.height).clamp(0, 1), 1],
      ).createShader(r),
      child: sc,
    );
  }
}
// ---- Линейные значки: тот же SVG, что и в веб-версии (viewBox 24) ----
class _Ico extends StatelessWidget {
  const _Ico(this.svg, {this.size = 18, this.color, this.stroke = 1.8, this.box = 24, this.fill = .22, this.solid = false});
  final String svg;
  final double size, stroke, box, fill;
  final Color? color;
  final bool solid;
  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.square(size),
      painter: _IcoPaint(svg, color ?? DefaultTextStyle.of(context).style.color ?? context.pal.ink, stroke, box, fill, solid));
}

class _IcoPaint extends CustomPainter {
  _IcoPaint(this.svg, this.color, this.stroke, this.box, this.fill, this.solid);
  final String svg;
  final Color color;
  final double stroke, box, fill;
  final bool solid;
  static final _cache = <String, List<(Path, String, double?)>>{};
  @override
  void paint(Canvas canvas, Size size) {
    final els = _cache.putIfAbsent(svg, () => _parseSvg(svg));
    canvas.save();
    canvas.scale(size.width / box, size.height / box);
    for (final (p, kind0, w) in els) {
      final kind = solid && kind0 == 'stroke' ? 'both' : kind0;
      final paint = Paint()..color = color..isAntiAlias = true;
      if (kind == 'fill' || kind == 'both') {
        canvas.drawPath(p, Paint()..color = color..style = PaintingStyle.fill);
      }
      if (kind == 'fill') {
      } else if (kind == 'soft') {
        canvas.drawPath(p, paint..style = PaintingStyle.fill..color = color.withValues(alpha: fill));
      } else if ((w ?? stroke) > 0) {
        canvas.drawPath(p, paint..style = PaintingStyle.stroke..strokeWidth = w ?? stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
      }
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(_IcoPaint o) => o.svg != svg || o.color != color || o.stroke != stroke || o.solid != solid;
}

List<(Path, String, double?)> _parseSvg(String s) {
  final out = <(Path, String, double?)>[];
  for (final m in RegExp(r'<(path|circle|rect|line|polyline|polygon|ellipse)\b([^>]*?)/?>').allMatches(s)) {
    final a = <String, String>{for (final x in RegExp(r'([\w-]+)="([^"]*)"').allMatches(m.group(2)!)) x.group(1)!: x.group(2)!};
    double n(String k, [double d = 0]) => double.tryParse(a[k] ?? '') ?? d;
    Path p;
    switch (m.group(1)) {
      case 'path':
        p = _svgPath(a['d'] ?? '');
      case 'circle':
        p = Path()..addOval(Rect.fromCircle(center: Offset(n('cx'), n('cy')), radius: n('r')));
      case 'ellipse':
        p = Path()..addOval(Rect.fromCenter(center: Offset(n('cx'), n('cy')), width: n('rx') * 2, height: n('ry') * 2));
      case 'rect':
        final r = n('rx', n('ry'));
        p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(n('x'), n('y'), n('width'), n('height')), Radius.circular(r)));
      case 'line':
        p = Path()..moveTo(n('x1'), n('y1'))..lineTo(n('x2'), n('y2'));
      default:
        final pts = RegExp(r'-?\d*\.?\d+').allMatches(a['points'] ?? '').map((x) => double.parse(x.group(0)!)).toList();
        p = Path();
        for (var i = 0; i + 1 < pts.length; i += 2) {
          i == 0 ? p.moveTo(pts[i], pts[i + 1]) : p.lineTo(pts[i], pts[i + 1]);
        }
        if (m.group(1) == 'polygon') p.close();
    }
    final cls = a['class'] ?? '', fillA = a['fill'] ?? '';
    final cl = cls.split(' ');
    final sw = double.tryParse(a['stroke-width'] ?? '');
    if (fillA == 'currentColor' || cl.contains('fi')) {
      out.add((p, 'both', sw));
    } else if (cl.contains('f')) {
      out.add((p, 'soft', null));
      out.add((p, 'stroke', sw));
    } else {
      out.add((p, 'stroke', sw));
    }
  }
  return out;
}

Path _svgPath(String d) {
  final path = Path();
  var i = 0;
  String cmd = 'M';
  var cur = Offset.zero, start = Offset.zero, ctrl = Offset.zero;
  bool isCmd() => i < d.length && RegExp(r'[A-Za-z]').hasMatch(d[i]);
  void skip() {
    while (i < d.length && (d[i] == ' ' || d[i] == ',' || d[i] == '\n' || d[i] == '\t')) {
      i++;
    }
  }
  double n() {
    skip();
    final m = RegExp(r'[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?').matchAsPrefix(d, i);
    if (m == null) {
      i = d.length;
      return 0;
    }
    i = m.end;
    return double.parse(m.group(0)!);
  }
  bool flag() {
    skip();
    final c = d[i++];
    return c == '1';
  }
  while (true) {
    skip();
    if (i >= d.length) break;
    if (isCmd()) cmd = d[i++];
    final rel = cmd == cmd.toLowerCase();
    final base = rel ? cur : Offset.zero;
    final u = cmd.toUpperCase();
    var nc = cur;
    switch (u) {
      case 'M':
        cur = base + Offset(n(), n());
        start = cur;
        path.moveTo(cur.dx, cur.dy);
        cmd = rel ? 'l' : 'L';
        ctrl = cur;
        continue;
      case 'L':
        cur = base + Offset(n(), n());
        path.lineTo(cur.dx, cur.dy);
      case 'H':
        cur = Offset((rel ? cur.dx : 0) + n(), cur.dy);
        path.lineTo(cur.dx, cur.dy);
      case 'V':
        cur = Offset(cur.dx, (rel ? cur.dy : 0) + n());
        path.lineTo(cur.dx, cur.dy);
      case 'C':
        final a = base + Offset(n(), n()), b = base + Offset(n(), n()), e = base + Offset(n(), n());
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, e.dx, e.dy);
        ctrl = b;
        cur = e;
        continue;
      case 'S':
        final a = cur * 2 - ctrl, b = base + Offset(n(), n()), e = base + Offset(n(), n());
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, e.dx, e.dy);
        ctrl = b;
        cur = e;
        continue;
      case 'Q':
        final a = base + Offset(n(), n()), e = base + Offset(n(), n());
        path.quadraticBezierTo(a.dx, a.dy, e.dx, e.dy);
        ctrl = a;
        cur = e;
        continue;
      case 'T':
        final a = cur * 2 - ctrl, e = base + Offset(n(), n());
        path.quadraticBezierTo(a.dx, a.dy, e.dx, e.dy);
        ctrl = a;
        cur = e;
        continue;
      case 'A':
        final rx = n(), ry = n(), rot = n(), large = flag(), sweep = flag();
        final e = base + Offset(n(), n());
        path.arcToPoint(e, radius: Radius.elliptical(rx, ry), rotation: rot, largeArc: large, clockwise: sweep);
        cur = e;
      case 'Z':
        path.close();
        cur = start;
      default:
        i++;
    }
    nc = cur;
    ctrl = nc;
  }
  return path;
}
