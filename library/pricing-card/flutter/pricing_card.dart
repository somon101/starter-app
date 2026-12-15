// Тариф: название, способ оплаты, метка «Популярный», что входит и цена. Нужен tokens.dart.
// Пункт с пунктиром открывает подсказку при наведении или нажатии. Главная кнопка «Перейти на Бизнес» внутри карточки.
// Текущий тариф — неактивная кнопка «Ваш тариф».
import 'dart:async';
import 'package:flutter/material.dart';
import 'tokens.dart';

enum PricingState { year, month, tip, cur }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

class PricingCard extends StatefulWidget {
  const PricingCard({super.key, this.state = PricingState.year, this.onBuy});
  final PricingState state;
  final VoidCallback? onBuy;
  @override
  State<PricingCard> createState() => _PricingCardState();
}

class _PricingCardState extends State<PricingCard> {
  late bool _tip, _cur;
  bool _busy = false, _hover = false, _goHover = false;
  final _link = LayerLink();
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _tip = widget.state == PricingState.tip;
    _cur = widget.state == PricingState.cur;
    _busy = false;
  }

  @override
  void didUpdateWidget(PricingCard o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) {
      _t?.cancel();
      _load();
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _buy() {
    if (_cur || _busy) return;
    setState(() => _busy = true);
    _t = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _cur = true;
      });
      widget.onBuy?.call();
    });
  }

  static const _star = '<path d="M12 3.5l2.6 5.3 5.9.8-4.3 4.1 1 5.8-5.2-2.7-5.2 2.7 1-5.8L3.5 9.6l5.9-.8z" fill="currentColor"/>';
  static const _inf = '<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>';
  static const _ar = '<path d="M5 12h14M13 6l6 6-6 6"/>';
  static const _ok = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';
  static const _fe = ['Котировки в реальном времени', 'Продвинутые графики', 'Анализ сделок', 'Доступ по API'];

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final month = widget.state == PricingState.month;
    final open = _tip || _hover;
    final badge = Container(
      height: 26,
      padding: const EdgeInsets.fromLTRB(4, 0, 9, 0),
      decoration: BoxDecoration(color: _mix(p.ok, p.card, .1), borderRadius: BorderRadius.circular(99), border: Border.all(color: p.ok.withValues(alpha: .25))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 18, height: 18, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: p.ok), child: _Ico(_star, size: 11, stroke: 2.4, color: p.card)),
        const SizedBox(width: 5),
        Text('ПОПУЛЯРНЫЙ', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: .46, color: p.ok)),
      ]),
    );
    Widget check() => Container(width: 18, height: 18, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: _mix(p.ok, p.card, .16)), child: _Ico(_ok, size: 11, stroke: 2.6, color: p.ok));
    final feats = <Widget>[];
    for (var i = 0; i < _fe.length; i++) {
      feats.add(const SizedBox(height: 9));
      final text = Text(_fe[i], style: TextStyle(fontSize: 14, height: 1.5, color: i == 1 && open ? p.ink : p.mut));
      feats.add(Row(children: [
        check(),
        const SizedBox(width: 10),
        Flexible(
          child: i != 1
              ? text
              : CompositedTransformTarget(
                  link: _link,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.help,
                    onEnter: (_) => setState(() => _hover = true),
                    onExit: (_) => setState(() => _hover = false),
                    child: GestureDetector(
                      onTap: () => setState(() => _tip = !_tip),
                      child: CustomPaint(foregroundPainter: _DashLine(p.mut.withValues(alpha: p.mut.a * .7)), child: Padding(padding: const EdgeInsets.only(bottom: 1), child: text)),
                    ),
                  ),
                ),
        ),
      ]));
    }
    final go = MouseRegion(
      cursor: _cur || _busy ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _goHover = true),
      onExit: (_) => setState(() => _goHover = false),
      child: GestureDetector(
        onTap: _buy,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: _cur || _busy ? p.card2 : p.accent,
            border: _cur || _busy ? Border.all(color: p.line) : null,
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (_busy) ...[_Spin(color: p.mut), const SizedBox(width: 8)],
            if (_cur) ...[_Ico(_ok, size: 18, color: p.mut), const SizedBox(width: 8)],
            Flexible(
              child: Text(_busy ? 'Подключаем…' : _cur ? 'Ваш тариф' : 'Перейти на Бизнес',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: _cur || _busy ? p.mut : p.onAccent)),
            ),
            if (!_cur && !_busy) ...[
              const SizedBox(width: 8),
              AnimatedSlide(duration: const Duration(milliseconds: 200), offset: Offset(_goHover ? 3 / 18 : 0, 0), child: _Ico(_ar, size: 18, color: p.onAccent)),
            ],
          ]),
        ),
      ),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 330),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: p.line),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 30, offset: const Offset(0, 18))],
          ),
          // подсказка — верхним слоем карточки, поверх цены и кнопки
          child: LayoutBuilder(builder: (_, c) => Stack(clipBehavior: Clip.none, children: [
          Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              padding: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
              child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: 10, runSpacing: 10, children: [
                Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Бизнес', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.5, color: p.ink)),
                  const SizedBox(height: 2),
                  Text(month ? 'Оплата помесячно' : 'Оплата за год', style: TextStyle(fontSize: 13.5, height: 1.5, color: p.mut)),
                ]),
                badge,
              ]),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Padding(padding: const EdgeInsets.only(bottom: 2), child: Text('Входит', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.5, color: p.ink))),
                ...feats,
              ]),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(month ? '35 \$' : '29 \$', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.5, fontFeatures: const [FontFeature.tabularFigures()], color: p.ink)),
                Text('за пользователя в месяц', style: TextStyle(fontSize: 13.5, height: 1.5, color: p.mut)),
              ]),
            ),
            const SizedBox(height: 16),
            go,
          ]),
          if (open)
            Positioned(
              left: 24,
              top: 0,
              width: c.maxWidth - 24,
              child: CompositedTransformFollower(
                link: _link,
                showWhenUnlinked: false,
                targetAnchor: Alignment.bottomLeft,
                offset: const Offset(-4, 8),
                child: IgnorePointer(
                  child: _PopIn(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: p.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.line),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 30, offset: const Offset(0, 12))],
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                        _Ico(_inf, size: 16, color: p.mut),
                        const SizedBox(height: 6),
                        Text('Свои интервалы, технические индикаторы и история данных, чтобы принимать точные решения.', style: TextStyle(fontSize: 13, height: 1.45, color: p.mut)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ])),
        ),
      ),
    );
  }
}

/// Пунктир под пунктом с подсказкой (как border-bottom: 1px dashed).
class _DashLine extends CustomPainter {
  const _DashLine(this.c);
  final Color c;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = c
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, size.height - .5), Offset((x + 3).clamp(0, size.width), size.height - .5), paint);
    }
  }

  @override
  bool shouldRepaint(_DashLine o) => o.c != c;
}

class _Spin extends StatefulWidget {
  const _Spin({required this.color});
  final Color color;
  @override
  State<_Spin> createState() => _SpinState();
}

class _SpinState extends State<_Spin> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(turns: _c, child: SizedBox(width: 15, height: 15, child: CustomPaint(painter: _SpinPaint(widget.color))));
}

class _SpinPaint extends CustomPainter {
  const _SpinPaint(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawArc(Rect.fromLTWH(1, 1, size.width - 2, size.height - 2), 3.1416 * .25, 3.1416 * 1.5, false, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_SpinPaint o) => o.color != color;
}
class _PopIn extends StatefulWidget {
  const _PopIn({super.key, required this.child});
  final Widget child;
  @override
  State<_PopIn> createState() => _PopInState();
}

class _PopInState extends State<_PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 160))..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, ch) {
          final v = Curves.easeOut.transform(_c.value);
          return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, -4 * (1 - v)), child: ch));
        },
        child: widget.child,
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
