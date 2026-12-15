// Почта заполнена: пустой экран с конвертом и меткой, заголовок, пояснение и две кнопки. Нужен tokens.dart.
// «Освободить место» показывает полоску, потом «Место освобождено» и кнопку «К письмам».
import 'dart:async';
import 'package:flutter/material.dart';
import 'tokens.dart';

enum MailFullState { full, near, clean, done }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

class MailFull extends StatefulWidget {
  const MailFull({super.key, this.state = MailFullState.full, this.onUpgrade, this.onBack});
  final MailFullState state;
  final VoidCallback? onUpgrade, onBack;
  @override
  State<MailFull> createState() => _MailFullState();
}

class _MailFullState extends State<MailFull> {
  late MailFullState _k = widget.state;
  double _v = 0;
  bool _upDone = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _enter();
  }

  void _enter() {
    _t?.cancel();
    _upDone = false;
    _v = _k == MailFullState.near ? 92 : 0;
    if (_k == MailFullState.clean) _t = Timer(const Duration(milliseconds: 200), _tick);
  }

  void _tick() {
    if (!mounted) return;
    setState(() => _v = (_v + 7).clamp(0, 100));
    if (_v < 100) {
      _t = Timer(const Duration(milliseconds: 180), _tick);
    } else {
      _t = Timer(const Duration(milliseconds: 400), () => _set(MailFullState.done));
    }
  }

  void _set(MailFullState k) {
    if (!mounted) return;
    setState(() {
      _k = k;
      _enter();
    });
  }

  @override
  void didUpdateWidget(MailFull o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) _set(widget.state);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  static const _upm = '<path d="M20 12V6a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v12a1 1 0 0 0 1 1h8"/><path d="M4 6.5l8 6 8-6M18 21v-6M15.5 17.5L18 15l2.5 2.5"/>';
  static const _brm = '<path d="M14.5 3.5l-4 7M7 11l6.5 3.5-1.5 6.5c-3-.5-6-2.6-7.6-5.4z"/><path d="M9 16.5l-1.5 2.5M12 17l-.5 2.5"/>';
  static const _inb = '<path d="M4 13h4l1.5 2.5h5L16 13h4M5 13l2-7h10l2 7v5H5z"/>';
  static const _ok = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final (c, mark, title, text) = switch (_k) {
      MailFullState.full => (p.mut, '!!!', 'Почта заполнена', 'Ящик переполнен, новые письма не приходят. Удалите лишнее или увеличьте место.'),
      MailFullState.near => (p.orange, '!', 'Почта почти заполнена', 'Занято 92 % места. Скоро новые письма перестанут приходить.'),
      MailFullState.clean => (p.blue, '', 'Освобождаем место…', 'Удаляем старые вложения и корзину. Письма не трогаем.'),
      MailFullState.done => (p.ok, 'ok', 'Место освобождено', 'Удалили 1,2 ГБ старых вложений. Свободно 38 % места.'),
    };
    final textStyle = DefaultTextStyle.of(context).style.merge(TextStyle(fontSize: 14.5, height: 1.5, color: p.mut));
    // max-width: 34ch, как в HTML
    final ch = (TextPainter(text: TextSpan(text: '0' * 34, style: textStyle), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout()).width;
    final bar = _k == MailFullState.near || _k == MailFullState.clean;
    final badge = Container(
      constraints: const BoxConstraints(minWidth: 42),
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(21), topRight: Radius.circular(21), bottomRight: Radius.circular(21), bottomLeft: Radius.circular(6)),
        boxShadow: [BoxShadow(color: p.bg, spreadRadius: 4)],
      ),
      child: mark == 'ok'
          ? _Ico(_ok, size: 20, stroke: 2.6, color: Colors.white)
          : mark.isEmpty
              ? const _Spin()
              : Text(mark, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -.6, height: 1, color: Colors.white)),
    );
    Widget btn(String icon, String label, {required bool up, bool enabled = true, VoidCallback? onTap}) => Opacity(
          opacity: enabled ? 1 : .7,
          child: _Hover(
            onTap: enabled && onTap != null ? onTap : () {},
            builder: (_) => Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: up ? _mix(p.blue, p.card, .14) : _mix(p.ink, p.card, .08)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                _Ico(icon, size: 19, color: up ? p.blue : p.ink),
                const SizedBox(width: 8),
                Text(label, softWrap: false, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: up ? p.blue : p.ink)),
              ]),
            ),
          ),
        );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 150,
              height: 118,
              child: Stack(clipBehavior: Clip.none, children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: _k == MailFullState.done ? 16 : 0),
                  duration: const Duration(milliseconds: 600),
                  curve: const Cubic(.3, .7, .3, 1),
                  builder: (_, dy, __) => CustomPaint(size: const Size(150, 118), painter: _EnvPaint(p, dy)),
                ),
                Positioned(right: 4, top: -4, child: badge),
              ]),
            ),
            const SizedBox(height: 18),
            Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.5, color: p.ink)),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: ch, minHeight: 44),
              child: Text(text, textAlign: TextAlign.center, style: textStyle),
            ),
            const SizedBox(height: 10),
            Visibility(
              visible: bar,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: LayoutBuilder(builder: (_, cc) {
                final w = cc.maxWidth * .9 < 240 ? cc.maxWidth * .9 : 240.0;
                return Container(
                  width: w,
                  height: 6,
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: p.mut.withValues(alpha: p.mut.a * .2)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: w * _v / 100,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: _k == MailFullState.near ? p.orange : p.blue),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 42),
              child: Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: [
                if (_k == MailFullState.done)
                  btn(_inb, 'К письмам', up: false, onTap: () {
                    _set(MailFullState.full);
                    widget.onBack?.call();
                  })
                else ...[
                  btn(_upDone ? _ok : _upm, _upDone ? 'Тариф выбран' : 'Увеличить место', up: true, enabled: !_upDone, onTap: () {
                    setState(() => _upDone = true);
                    widget.onUpgrade?.call();
                  }),
                  btn(_brm, 'Освободить место', up: false, enabled: _k != MailFullState.clean, onTap: () => _set(MailFullState.clean)),
                ],
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _EnvPaint extends CustomPainter {
  _EnvPaint(this.p, this.dy);
  final Pal p;
  final double dy;
  static final _back = _svgPath('M20 52L75 14l55 38v52a8 8 0 0 1-8 8H28a8 8 0 0 1-8-8z');
  static final _front = _svgPath('M20 56l55 34 55-34v48a8 8 0 0 1-8 8H28a8 8 0 0 1-8-8z');
  static final _folds = _svgPath('M22 108l40-30M128 108L88 78');
  @override
  void paint(Canvas canvas, Size size) {
    final e1 = Paint()..color = _mix(p.mut, p.card2, .22);
    final e2 = Paint()..color = _mix(p.mut, p.card, .12);
    final e3 = Paint()..color = p.card;
    final eo = Paint()
      ..color = p.mut.withValues(alpha: p.mut.a * .4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(_back, e1);
    canvas.save();
    canvas.translate(0, dy);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(36, 26, 78, 62), const Radius.circular(5)), e3);
    for (final (y, w) in [(38.0, 44.0), (49.0, 58.0), (60.0, 34.0)]) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(46, y, w, 5), const Radius.circular(2.5)), e1);
    }
    canvas.restore();
    canvas.drawPath(_front, e2);
    canvas.drawPath(_back, eo);
    canvas.drawPath(_folds, eo);
  }

  @override
  bool shouldRepaint(_EnvPaint o) => o.dy != dy || o.p != p;
}

class _Spin extends StatefulWidget {
  const _Spin();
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
  Widget build(BuildContext context) => RotationTransition(turns: _c, child: const SizedBox(width: 15, height: 15, child: CustomPaint(painter: _SpinPaint())));
}

class _SpinPaint extends CustomPainter {
  const _SpinPaint();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawArc(Rect.fromLTWH(1, 1, size.width - 2, size.height - 2), 3.1416 * .25, 3.1416 * 1.5, false, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_SpinPaint o) => false;
}

class _Hover extends StatefulWidget {
  const _Hover({required this.builder, required this.onTap});
  final Widget Function(bool hover) builder;
  final VoidCallback onTap;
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
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: widget.onTap, child: widget.builder(_h)),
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
