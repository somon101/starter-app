// Доставка: сколько осталось до прибытия, курьер и кнопка чата, грузовик едет по полосе. Нужен tokens.dart.
// Рядом — 8 минут, задержка — жёлтым, доставлено — галочка и время. До 420 px заголовок меньше, курьер на всю строку.
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum DeliveryState { go, near, late, done }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

const _chat = '<path d="M4 5h16v11H9l-5 4z"/><path d="M8 9.5h8M8 12.5h5"/>';
const _ok = '<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.8 2.8L16 10"/>';

class _D {
  const _D(this.h, this.t, this.el, this.p, this.ms, {this.late = false, this.ok = false});
  final String h, el, ms;
  final (String, String)? t;
  final double p;
  final bool late, ok;
}

const _data = {
  DeliveryState.go: _D('Заказ в пути', ('2ч', '24м'), 'Примерное время прибытия', .22, 'Выехал со склада в 11:40'),
  DeliveryState.near: _D('Курьер рядом', ('8', 'мин'), 'Примерное время прибытия', .86, 'Осталось 1,2 км'),
  DeliveryState.late: _D('Опаздывает', ('3ч', '10м'), 'Новое время прибытия', .4, 'Задержка 45 мин: пробка на дороге', late: true),
  DeliveryState.done: _D('Доставлено', null, 'Доставлено сегодня в 14:32', 1, 'Оцените доставку в чате с курьером', ok: true),
};

class DeliveryTrack extends StatefulWidget {
  const DeliveryTrack({super.key, this.state = DeliveryState.go, this.courier = 'Борис Алиев', this.onChat});
  final DeliveryState state;
  final String courier;
  final VoidCallback? onChat;
  @override
  State<DeliveryTrack> createState() => _DeliveryTrackState();
}

class _DeliveryTrackState extends State<DeliveryTrack> with TickerProviderStateMixin {
  // поездка к точке: 1.2 с, cubic-bezier(.3,.7,.3,1)
  late final _move = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  // качание кузова и колёса: 1.3 с, пока едет
  late final _go = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  late Animation<double> _p = const AlwaysStoppedAnimation(0);
  double _from = 0;
  String? _msg;
  Timer? _t;

  _D get _d => _data[widget.state]!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  @override
  void didUpdateWidget(DeliveryTrack old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      _t?.cancel();
      _msg = null;
      _from = _p.value;
      _run();
    }
  }

  void _run() {
    if (!mounted) return;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _p = Tween(begin: _from, end: _d.p).animate(CurvedAnimation(parent: _move, curve: const Cubic(.3, .7, .3, 1)));
    if (still) {
      _move.value = 1;
      _go.value = 0;
    } else {
      _move.forward(from: 0);
      if (!_d.ok) {
        _go.forward(from: 0).whenComplete(() {
          if (mounted) _go.value = 0;
        });
      } else {
        _go.value = 0;
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _t?.cancel();
    _move.dispose();
    _go.dispose();
    super.dispose();
  }

  void _chatTap() {
    widget.onChat?.call();
    _t?.cancel();
    setState(() => _msg = 'Открывается чат с курьером');
    _t = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _msg = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final d = _d;
    final s = d.late ? p.run : p.ok;
    final light = Theme.of(context).brightness == Brightness.light;
    final ini = widget.courier.split(' ').where((w) => w.isNotEmpty).map((w) => w[0]).join().characters.take(2).toString();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: LayoutBuilder(builder: (context, c) {
          final narrow = c.maxWidth <= 420;
          final base = DefaultTextStyle.of(context).style.merge(TextStyle(fontSize: 15, height: 1.5, color: p.ink, leadingDistribution: TextLeadingDistribution.even));
          final elStyle = TextStyle(fontSize: narrow ? 15 : 17, height: 1.25, color: p.mut);
          // max-width: 16ch — шестнадцать ширин цифры 0
          final ch = (TextPainter(text: TextSpan(text: '0', style: base.merge(elStyle)), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout()).width;

          final time = d.ok
              ? _Ico(_ok, size: 34, stroke: 2, color: s)
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(d.t!.$1, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w500, height: 1, color: s, fontFeatures: const [FontFeature.tabularFigures()])),
                  const SizedBox(height: 2),
                  Text(d.t!.$2, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1, color: s, fontFeatures: const [FontFeature.tabularFigures()])),
                ]);
          final eta = Row(mainAxisSize: MainAxisSize.min, children: [
            time,
            const SizedBox(width: 12),
            Flexible(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: ch * 16), child: Text(d.el, style: elStyle))),
          ]);
          final chat = Tooltip(
            message: 'Написать курьеру',
            child: _Hover(
              onTap: _chatTap,
              builder: (h) => AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: _mix(p.ok, p.card, h ? .26 : .16)),
                child: _Ico(_chat, size: 22, color: p.ok),
              ),
            ),
          );
          final who = Row(mainAxisSize: narrow ? MainAxisSize.max : MainAxisSize.min, children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(begin: const Alignment(-.64, -.77), end: const Alignment(.64, .77), colors: [p.bad, p.orange]),
              ),
              child: Text(ini, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.21, color: Colors.white)),
            ),
            const SizedBox(width: 12),
            Flexible(
              fit: narrow ? FlexFit.tight : FlexFit.loose,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.courier, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
                Text('Курьер', strutStyle: const StrutStyle(fontSize: 15, height: 1.5), style: TextStyle(fontSize: 13, color: p.mut)),
              ]),
            ),
            const SizedBox(width: 12),
            chat,
          ]);

          return DefaultTextStyle(
            style: base,
            child: Container(
              // как в веб-версии: правило @container для самой карточки не срабатывает, отступы всегда 30
              padding: const EdgeInsets.fromLTRB(30, 30, 30, 28),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: p.line),
                boxShadow: [BoxShadow(color: light ? p.ink.withValues(alpha: .12) : p.bg.withValues(alpha: .7), blurRadius: 44, offset: const Offset(0, 20))],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(d.h, style: TextStyle(fontSize: narrow ? 27 : 34, height: 1.1, fontWeight: FontWeight.w700, letterSpacing: (narrow ? 27 : 34) * -.02)),
                const SizedBox(height: 16),
                narrow
                    ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [eta, const SizedBox(height: 14), who])
                    : Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 18, runSpacing: 14, children: [eta, who]),
                const SizedBox(height: 30),
                LayoutBuilder(builder: (context, rc) {
                  final w = rc.maxWidth;
                  return AnimatedBuilder(
                    animation: Listenable.merge([_move, _go]),
                    builder: (context, _) {
                      final pv = _p.value;
                      return SizedBox(
                        height: 74 + 16,
                        child: Stack(clipBehavior: Clip.none, children: [
                          Positioned(
                            left: (w - 124) * pv,
                            top: 0,
                            width: 124,
                            height: 72,
                            child: CustomPaint(painter: _Truck(p, _go.isAnimating ? _go.value * 1.3 : -1)),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 74,
                            height: 16,
                            child: Container(
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: p.ink.withValues(alpha: .08)),
                              child: Stack(children: [
                                Positioned(
                                  left: 0,
                                  top: 0,
                                  bottom: 0,
                                  width: math.min(w, 124 * .9 + (w - 124) * pv),
                                  child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: s)),
                                ),
                                Positioned(right: 4, top: 4, width: 8, height: 8, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: p.bg))),
                              ]),
                            ),
                          ),
                        ]),
                      );
                    },
                  );
                }),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 20),
                  child: Text(_msg ?? d.ms, style: TextStyle(fontSize: 13, color: p.mut)),
                ),
              ]),
            ),
          );
        }),
      ),
    );
  }
}

// Грузовик 124×72, как SVG в веб-версии. t — время поездки в секундах (кузов качается, колёса крутятся), −1 — стоит.
class _Truck extends CustomPainter {
  _Truck(this.p, this.t);
  final Pal p;
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final bx = Paint()..color = _mix(p.ink, p.card, .92);
    final sh = Paint()..color = _mix(p.ink, p.card, .78);
    final gl = Paint()..color = _mix(p.mut, p.card, .7);
    final wh = Paint()..color = p.bg;
    final hb = Paint()..color = _mix(p.ink, p.card, .7);
    final lt = Paint()..color = p.run;
    RRect rr(double x, double y, double w, double h, double r) => RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

    var dy = 0.0, ang = 0.0;
    if (t >= 0) {
      // кузов: .5 с туда-обратно, ease-in-out; колёса: оборот за .6 с
      final n = (t / .5).floor(), f = t / .5 - n;
      final u = Curves.easeInOut.transform(f);
      dy = -1.2 * (n.isEven ? u : 1 - u);
      ang = 2 * math.pi * (t / .6);
    }
    canvas.save();
    canvas.translate(0, dy);
    canvas.drawRRect(rr(0, 2, 78, 50, 4), bx);
    canvas.drawRRect(rr(0, 46, 78, 6, 2), sh);
    canvas.drawPath(
      Path()
        ..moveTo(81, 18)
        ..lineTo(101, 18)
        ..quadraticBezierTo(106, 18, 109, 23)
        ..lineTo(118, 38)
        ..quadraticBezierTo(120, 41, 120, 45)
        ..lineTo(120, 56)
        ..lineTo(81, 56)
        ..close(),
      bx,
    );
    canvas.drawPath(Path()..moveTo(87, 23)..lineTo(100, 23)..lineTo(108, 36)..lineTo(87, 36)..close(), gl);
    canvas.drawRRect(rr(81, 50, 39, 6, 2), sh);
    canvas.drawRRect(rr(116, 44, 4, 4, 1), lt);
    canvas.restore();
    for (final cx in [22.0, 102.0]) {
      canvas.save();
      canvas.translate(cx, 60);
      canvas.rotate(ang);
      canvas.drawCircle(Offset.zero, 10, wh);
      canvas.drawCircle(Offset.zero, 4, hb);
      canvas.drawRect(const Rect.fromLTWH(-1, -8, 2, 4), hb);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Truck o) => o.t != t || o.p != p;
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
