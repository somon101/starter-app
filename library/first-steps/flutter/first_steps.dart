// Первые шаги: список первых дел и кольцо, сколько сделано. Нужен tokens.dart.
// Сделанное — зелёная галочка и бледный текст, начатое — оранжевый пунктирный кружок, остальное — серый пунктир и стрелка.
// Нажатие отмечает дело. Шапка сворачивает список.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum FirstStepsState { start, prog, all, shut }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

const firstStepsDemo = ['Профиль заполнен', 'Создайте первый макет', 'Подключите проект', 'Возьмите первый компонент', 'Посмотрите идеи дня'];

class FirstSteps extends StatefulWidget {
  const FirstSteps({super.key, this.state = FirstStepsState.start, this.steps = firstStepsDemo, this.onStep});
  final FirstStepsState state;
  final List<String> steps;
  final ValueChanged<int>? onStep;
  @override
  State<FirstSteps> createState() => _FirstStepsState();
}

class _FirstStepsState extends State<FirstSteps> {
  late Set<int> _done;
  int? _work;
  late bool _open;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final (d, w, o) = switch (widget.state) {
      FirstStepsState.start => (<int>[0], null, true),
      FirstStepsState.prog => (<int>[0, 3], 2, true),
      FirstStepsState.all => (<int>[0, 1, 2, 3, 4], null, true),
      FirstStepsState.shut => (<int>[0, 3], null, false),
    };
    _done = {...d};
    _work = w;
    _open = o;
  }

  @override
  void didUpdateWidget(FirstSteps o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) _load();
  }

  static const _dn = '<path d="M6 9l6 6 6-6"/>';
  static const _rt = '<path d="M9 6l6 6-6 6"/>';
  static const _ok = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final st = widget.steps;
    final n = _done.where((i) => i < st.length).length;
    final all = n == st.length;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: p.card2,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: p.line),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 40, offset: const Offset(0, 18))],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Semantics(
                button: true,
                expanded: _open,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _open = !_open),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                      child: Row(children: [
                        Expanded(child: Text(all ? 'Всё готово' : 'Первые шаги', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, height: 1.21, color: p.ink))),
                        const SizedBox(width: 10),
                        AnimatedRotation(turns: _open ? 0 : -.25, duration: const Duration(milliseconds: 200), child: _Ico(_dn, size: 18, color: p.mut)),
                      ]),
                    ),
                  ),
                ),
              ),
              if (_open)
                Container(
                  decoration: BoxDecoration(color: p.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(20)), border: Border(top: BorderSide(color: p.line))),
                  child: Column(children: [
                    for (var i = 0; i < st.length; i++)
                      _Row(
                        key: ValueKey(i),
                        text: st[i],
                        done: _done.contains(i),
                        work: _work == i,
                        first: i == 0,
                        onTap: () {
                          if (_done.contains(i)) return;
                          setState(() {
                            _done.add(i);
                            if (_work == i) _work = null;
                          });
                          widget.onStep?.call(i);
                        },
                      ),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 18),
          Center(
            child: Semantics(
              label: 'Готово $n из ${st.length}',
              child: Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.card,
                  border: Border.all(color: p.line),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: Stack(alignment: Alignment.center, children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: st.isEmpty ? 0 : n / st.length),
                    duration: const Duration(milliseconds: 500),
                    curve: const Cubic(.3, .7, .3, 1),
                    builder: (_, v, __) => SizedBox(width: 38, height: 38, child: CustomPaint(painter: _RingPaint(v, p.mut.withValues(alpha: p.mut.a * .22), all ? p.ok : p.blue))),
                  ),
                  all
                      ? _Ico(_ok, size: 18, stroke: 2.6, color: p.ok)
                      : Text('$n/${st.length}', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()], color: p.ink)),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Row extends StatefulWidget {
  const _Row({super.key, required this.text, required this.done, required this.work, required this.first, required this.onTap});
  final String text;
  final bool done, work, first;
  final VoidCallback onTap;
  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final dn = widget.done;
    return Semantics(
      button: !dn,
      checked: dn,
      child: MouseRegion(
        cursor: dn ? SystemMouseCursors.basic : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.fromLTRB(18, 8, 16, 8),
            decoration: BoxDecoration(
              color: _h && !dn ? _mix(p.ink, p.card, .04) : p.card.withValues(alpha: 0),
              border: widget.first ? null : Border(top: BorderSide(color: p.line)),
            ),
            child: Row(children: [
              dn
                  ? _Pop(
                      child: Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: _mix(p.ok, p.card, .22)),
                        child: _Ico(_FirstStepsState._ok, size: 13, stroke: 2.6, color: p.ok),
                      ),
                    )
                  : _Dashed(color: widget.work ? p.orange : p.mut.withValues(alpha: p.mut.a * .7), spin: widget.work),
              const SizedBox(width: 12),
              Expanded(child: Text(widget.text, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, height: 1.3, color: dn ? p.mut : p.ink))),
              const SizedBox(width: 12),
              Opacity(opacity: dn ? 0 : 1, child: _Ico(_FirstStepsState._rt, size: 16, color: p.mut)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Пунктирный кружок 20 px; у начатого дела медленно вращается.
class _Dashed extends StatefulWidget {
  const _Dashed({required this.color, required this.spin});
  final Color color;
  final bool spin;
  @override
  State<_Dashed> createState() => _DashedState();
}

class _DashedState extends State<_Dashed> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 6));
  @override
  void initState() {
    super.initState();
    if (widget.spin) _c.repeat();
  }

  @override
  void didUpdateWidget(_Dashed o) {
    super.didUpdateWidget(o);
    if (widget.spin && !_c.isAnimating) _c.repeat();
    if (!widget.spin) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(turns: _c, child: SizedBox(width: 20, height: 20, child: CustomPaint(painter: _DashPaint(widget.color))));
}

class _DashPaint extends CustomPainter {
  const _DashPaint(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(.8, .8, size.width - 1.6, size.height - 1.6);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    const n = 12;
    const step = 2 * math.pi / n;
    for (var i = 0; i < n; i++) {
      canvas.drawArc(r, i * step, step * .55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashPaint o) => o.color != color;
}

class _RingPaint extends CustomPainter {
  const _RingPaint(this.v, this.bg, this.fg);
  final double v;
  final Color bg, fg;
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 38;
    final r = Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: 16 * s);
    canvas.drawCircle(r.center, 16 * s, Paint()..color = bg..style = PaintingStyle.stroke..strokeWidth = 5 * s);
    if (v > 0) {
      canvas.drawArc(r, -math.pi / 2, 2 * math.pi * v, false, Paint()..color = fg..style = PaintingStyle.stroke..strokeWidth = 5 * s..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_RingPaint o) => o.v != v || o.fg != fg || o.bg != bg;
}

class _Pop extends StatefulWidget {
  const _Pop({required this.child});
  final Widget child;
  @override
  State<_Pop> createState() => _PopState();
}

class _PopState extends State<_Pop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 300))..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: Tween(begin: .6, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut)), child: widget.child);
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
