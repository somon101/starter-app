// Таймер: капсула с числом секунд в середине, красная полоса по краю тает вместе со временем. Нужен tokens.dart.
// Нажатие на капсулу ставит на паузу. Последние 5 секунд число мигает. Под капсулой «Пауза» и «Сначала».
import 'dart:async';
import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum CountdownState { run, pause, low, done }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

String _pl(int n, List<String> f) => f[(n % 10 == 1 && n % 100 != 11)
    ? 0
    : (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 10 || n % 100 >= 20))
        ? 1
        : 2];

class Countdown extends StatefulWidget {
  const Countdown({super.key, this.state = CountdownState.run, this.seconds = 20, this.onDone});
  final CountdownState state;
  final int seconds;
  final VoidCallback? onDone;
  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> with SingleTickerProviderStateMixin {
  late int _t;
  late bool _on;
  Timer? _tm;
  late final AnimationController _blink = AnimationController(vsync: this, duration: const Duration(seconds: 1));

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final (t, on) = switch (widget.state) {
      CountdownState.run => (widget.seconds, true),
      CountdownState.pause => (12, false),
      CountdownState.low => (5, true),
      CountdownState.done => (0, false),
    };
    _t = t;
    _on = on;
    _tick();
  }

  void _tick() {
    _tm?.cancel();
    _syncBlink();
    if (!_on) return;
    _tm = Timer(const Duration(seconds: 1), () {
      if (!mounted || !_on) return;
      setState(() {
        _t = (_t - 1).clamp(0, widget.seconds);
        if (_t == 0) {
          _on = false;
          widget.onDone?.call();
        }
      });
      _tick();
    });
  }

  void _syncBlink() {
    final low = _on && _t <= 5 && _t > 0;
    if (low && !_blink.isAnimating) _blink.repeat();
    if (!low) {
      _blink.stop();
      _blink.value = 0;
    }
  }

  void _toggle() {
    if (_t == 0) return _restart();
    setState(() => _on = !_on);
    _tick();
  }

  void _restart() {
    setState(() {
      _t = widget.seconds;
      _on = true;
    });
    _tick();
  }

  @override
  void didUpdateWidget(Countdown o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) setState(_load);
  }

  @override
  void dispose() {
    _tm?.cancel();
    _blink.dispose();
    super.dispose();
  }

  static const _pa = '<path d="M9 5v14M15 5v14"/>';
  static const _go = '<path d="M8 5.5v13l10-6.5z"/>';
  static const _re = '<path d="M4.5 12a7.5 7.5 0 1 0 2.2-5.3M4.5 4v4h4"/>';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final low = _on && _t <= 5 && _t > 0;
    final pause = !_on && _t > 0;
    final unit = _t > 0 ? _pl(_t, const ['секунда', 'секунды', 'секунд']) : 'время вышло';
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Semantics(
            button: true,
            label: 'Осталось $_t ${_pl(_t, const ['секунда', 'секунды', 'секунд'])}${_on ? '' : ', пауза'}',
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: _toggle,
                child: Container(
                  height: 132,
                  width: double.infinity,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: light ? _mix(p.ink, p.card, .92) : _mix(Colors.black, p.card, .4)),
                  child: Stack(alignment: Alignment.center, children: [
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: _t / widget.seconds),
                        duration: const Duration(milliseconds: 950),
                        builder: (_, f, __) => CustomPaint(painter: _TrackPaint(f, p.bad, _t > 0)),
                      ),
                    ),
                    Opacity(
                      opacity: pause ? .55 : 1,
                      child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                        AnimatedBuilder(
                          animation: _blink,
                          builder: (_, __) {
                            final o = low ? 1 - .45 * (1 - (2 * _blink.value - 1).abs()) : 1.0;
                            return Opacity(
                              opacity: o,
                              child: Text('$_t', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w600, height: 1, fontFeatures: const [FontFeature.tabularFigures()], color: low ? p.bad : Colors.white)),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        Text(unit, style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: .6))),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
              if (_t > 0) ...[
                _Ghost(icon: _on ? _pa : _go, label: _on ? 'Пауза' : 'Продолжить', onTap: _toggle),
                _Ghost(icon: _re, label: 'Сначала', onTap: _restart),
              ] else
                _Ghost(icon: _re, label: 'Ещё раз', onTap: _restart),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Дорожка-капсула с отступом 14 px от края и красная полоса поверх: от середины снизу по часовой стрелке.
class _TrackPaint extends CustomPainter {
  _TrackPaint(this.f, this.c, this.show);
  final double f;
  final Color c;
  final bool show;
  @override
  void paint(Canvas canvas, Size size) {
    const s = 14.0;
    final w = size.width, h = size.height, r = (h - 2 * s) / 2;
    final y1 = s, y2 = h - s, x1 = s + r, x2 = w - s - r;
    final path = Path()
      ..moveTo(w / 2, y2)
      ..lineTo(x1, y2)
      ..arcToPoint(Offset(x1, y1), radius: Radius.circular(r))
      ..lineTo(x2, y1)
      ..arcToPoint(Offset(x2, y2), radius: Radius.circular(r))
      ..close();
    Paint pen(Color col) => Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, pen(Colors.white.withValues(alpha: .2)));
    if (!show || f <= 0) return;
    final PathMetric m = path.computeMetrics().first;
    canvas.drawPath(m.extractPath(0, m.length * f.clamp(0, 1)), pen(c));
  }

  @override
  bool shouldRepaint(_TrackPaint o) => o.f != f || o.c != c || o.show != show;
}

class _Ghost extends StatefulWidget {
  const _Ghost({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;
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
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: _h ? _mix(p.card, p.ink, .9) : p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _Ico(widget.icon, size: 15, color: p.ink),
            const SizedBox(width: 6),
            Text(widget.label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.ink)),
          ]),
        ),
      ),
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
