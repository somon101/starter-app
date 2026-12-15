// Чеки на возврат: список покупок с номером чека и сроком возврата. Нужен tokens.dart.
// Цвет срока: больше 2 дней — зелёный, 1–2 — оранжевый, вышел — красный и строка блёклая. «+ Чек» вверху справа.
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum RefundState { ok, soon, load, empty }

class RefundItem {
  const RefundItem(this.name, this.no, this.until, this.days);
  final String name, no, until;
  final int days;
}

const demoRefunds = [
  RefundItem('Наушники', '4512', '24 дек', 14),
  RefundItem('Кроссовки', '3381', '20 дек', 10),
  RefundItem('Кофеварка', '2290', '18 дек', 8),
  RefundItem('Рюкзак', '1874', '16 дек', 6),
  RefundItem('Настольная лампа', '1502', '15 дек', 5),
];

class RefundReceipts extends StatefulWidget {
  const RefundReceipts({super.key, this.state = RefundState.ok, this.items = demoRefunds});
  final RefundState state;
  final List<RefundItem> items;
  @override
  State<RefundReceipts> createState() => _RefundReceiptsState();
}

class _RefundReceiptsState extends State<RefundReceipts> {
  static const _doc = '<path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5M9 13h6M9 17h4"/>';
  static const _tag = '<path d="M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L3 13V3h10l7.6 7.6a2 2 0 0 1 0 2.8z"/><circle cx="7.5" cy="7.5" r="1.3"/>';
  static const _plus = '<path d="M12 5v14M5 12h14"/>';
  static const _soon = [14, 2, 1, 6, 0];
  late RefundState _st = widget.state;
  late List<(RefundItem, bool)> _list = _make();
  int _sel = -1, _n = 0;
  final _sc = ScrollController();

  List<(RefundItem, bool)> _make() => [
        for (var i = 0; i < widget.items.length; i++)
          (_st == RefundState.soon && i < _soon.length ? RefundItem(widget.items[i].name, widget.items[i].no, widget.items[i].until, _soon[i]) : widget.items[i], false)
      ];

  @override
  void didUpdateWidget(RefundReceipts o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state || o.items != widget.items) {
      _st = widget.state;
      _list = _make();
      _sel = -1;
    }
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  void _add() {
    setState(() {
      if (_st == RefundState.empty || _st == RefundState.load) {
        _st = RefundState.ok;
        _list = _make();
        return;
      }
      _n++;
      _list = [(RefundItem('Новая покупка', '${5000 + _n}', '28 дек', 14), true), ..._list];
      if (_sel >= 0) _sel++;
    });
    if (_sc.hasClients) _sc.jumpTo(0);
  }

  Color _c(Pal p, int d) => d == 0 ? p.bad : d <= 2 ? p.orange : p.ok;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          decoration: BoxDecoration(
            color: Color.lerp(p.card, p.ok, .03),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: p.ok, width: 1.5),
            boxShadow: [BoxShadow(color: p.ok.withValues(alpha: .3), blurRadius: 28)],
          ),
          child: Stack(children: [
            Positioned.fill(child: _InsetGlow(color: p.ok.withValues(alpha: .08), radius: 20.5)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: LayoutBuilder(builder: (context, box) {
                final narrow = box.maxWidth <= 300;
                return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 2, 4, 12),
                    child: Row(children: [
                      Expanded(child: Text('Чеки на возврат', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.ink))),
                      const SizedBox(width: 10),
                      _AddBtn(onTap: _add, icon: _plus),
                    ]),
                  ),
                  SizedBox(height: 332, child: _body(p, narrow)),
                ]);
              }),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _body(Pal p, bool narrow) {
    if (_st == RefundState.empty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('0 чеков', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink)),
            const SizedBox(height: 4),
            Text('Добавьте чек, и мы напомним, когда заканчивается срок возврата', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, height: 1.5, color: p.mut)),
          ]),
        ),
      );
    }
    final rows = <Widget>[];
    if (_st == RefundState.load) {
      for (var i = 0; i < 5; i++) {
        rows.add(_skeleton(p));
      }
    } else {
      for (var i = 0; i < _list.length; i++) {
        rows.add(_row(p, i, narrow));
      }
    }
    return _FadeScroll(
      controller: _sc,
      child: Column(children: [
        for (var i = 0; i < rows.length; i++) ...[if (i > 0) const SizedBox(height: 8), rows[i]],
      ]),
    );
  }

  Widget _skeleton(Pal p) => Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          _Ico(_doc, size: 24, stroke: 1.6, color: p.mut),
          const SizedBox(width: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (_, b) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                _Shimmer(width: b.maxWidth * .72),
                const SizedBox(height: 8),
                _Shimmer(width: b.maxWidth * .34),
              ]),
            ),
          ),
          const SizedBox(width: 12),
          _Ico(_tag, size: 22, color: Color.lerp(p.mut, p.ok, .65)),
        ]),
      );

  Widget _row(Pal p, int i, bool narrow) {
    final (it, fresh) = _list[i];
    final c = _c(p, it.days), ex = it.days == 0;
    final row = _Hover(
      builder: (h) => GestureDetector(
        onTap: () => setState(() => _sel = _sel == i ? -1 : i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: h ? Color.lerp(p.card2, p.ink, .12) : p.card2,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _sel == i ? c : Colors.transparent),
          ),
          child: Row(children: [
            Opacity(opacity: ex ? .55 : 1, child: _Ico(_doc, size: 24, stroke: 1.6, color: p.mut)),
            const SizedBox(width: 12),
            Expanded(
              child: Opacity(
                opacity: ex ? .55 : 1,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(it.name, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.25, color: p.ink)),
                  const SizedBox(height: 2),
                  Text('Чек № ${it.no} · ${ex ? 'срок вышел' : 'до ${it.until}'}', style: TextStyle(fontSize: 12.5, height: 1.3, color: p.mut)),
                ]),
              ),
            ),
            if (!narrow) ...[
              const SizedBox(width: 12),
              Text(ex ? 'Истёк' : '${it.days} дн.', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c)),
            ],
            const SizedBox(width: 12),
            Tooltip(message: ex ? 'Срок возврата истёк' : 'На возврат осталось ${it.days} дн.', child: _Ico(_tag, size: 22, color: c)),
          ]),
        ),
      ),
    );
    if (!fresh) return row;
    return TweenAnimationBuilder<double>(
      key: ValueKey(it.no),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      builder: (_, v, ch) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, -6 * (1 - v)), child: ch)),
      child: row,
    );
  }
}

class _AddBtn extends StatelessWidget {
  const _AddBtn({required this.onTap, required this.icon});
  final VoidCallback onTap;
  final String icon;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 30,
          padding: const EdgeInsets.fromLTRB(9, 0, 12, 0),
          decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _Ico(icon, size: 14, stroke: 2.2, color: p.ink),
            const SizedBox(width: 4),
            Text('Чек', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.ink)),
          ]),
        ),
      ),
    );
  }
}

class _Hover extends StatefulWidget {
  const _Hover({required this.builder});
  final Widget Function(bool hover) builder;
  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: widget.builder(_h),
      );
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
// ---- Заготовка загрузки: полоска с бегущим бликом ----
class _Shimmer extends StatefulWidget {
  const _Shimmer({required this.width, this.height = 8, this.color, this.radius = 99, this.period = 1400});
  final double width, height, radius;
  final Color? color;
  final int period;
  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: Duration(milliseconds: widget.period))..repeat();
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final c = widget.color ?? context.pal.mut;
    final lo = c.withValues(alpha: c.a * .3), hi = c.withValues(alpha: c.a * .65);
    return AnimatedBuilder(
      animation: _a,
      builder: (_, __) {
        final x = -1.5 + _a.value * 4;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(begin: Alignment(x - 1, 0), end: Alignment(x + 1, 0), colors: [lo, lo, hi, lo, lo], stops: const [0, .4, .5, .6, 1]),
          ),
        );
      },
    );
  }
}
// ---- Свечение внутри рамки (как inset box-shadow) ----
class _InsetGlow extends StatelessWidget {
  const _InsetGlow({required this.color, required this.radius, this.blur = 22});
  final Color color;
  final double radius, blur;
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: blur / 2, sigmaY: blur / 2),
            child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), border: Border.all(color: color, width: blur / 2))),
          ),
        ),
      );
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
