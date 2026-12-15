// Приглашение попробовать новую функцию: заголовок, две строки с цветными значками, мелкий текст со ссылкой, главная кнопка и «Позже». Нужен tokens.dart.
// Нажатие — загрузка и «Голосовой режим включён». «Позже» прячет окно в маленькую плашку с кнопкой «Вернуть».
import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'tokens.dart';

enum InviteState { ok, load, done, hide }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

class InviteCard extends StatefulWidget {
  const InviteCard({super.key, this.state = InviteState.ok, this.onMore});
  final InviteState state;
  final VoidCallback? onMore;
  @override
  State<InviteCard> createState() => _InviteCardState();
}

class _InviteCardState extends State<InviteCard> {
  late InviteState _st = widget.state;
  Timer? _t;

  @override
  void didUpdateWidget(InviteCard o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) {
      _t?.cancel();
      _st = widget.state;
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _go() {
    if (_st != InviteState.ok) return;
    setState(() => _st = InviteState.load);
    _t = Timer(const Duration(milliseconds: 1300), () {
      if (mounted) setState(() => _st = InviteState.done);
    });
  }

  static const _chat = '<path d="M3.5 6.5a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2V12a2 2 0 0 1-2 2H9l-3.5 2.8V14a2 2 0 0 1-2-2z"/><path d="M15.5 8.5h3a2 2 0 0 1 2 2V16a2 2 0 0 1-2 2v2.5L15.5 18h-3a2 2 0 0 1-2-2"/>';
  static const _smile = '<circle cx="12" cy="12" r="8.5"/><path d="M9 10h.01M15 10h.01M8.8 14a4.3 4.3 0 0 0 6.4 0"/>';
  static const _okI = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    if (_st == InviteState.hide) {
      return Center(
        child: _FadeIn(
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(child: Text('Приглашение скрыто', style: TextStyle(fontSize: 14, color: p.mut))),
              const SizedBox(width: 12),
              _Press(
                onTap: () => setState(() => _st = InviteState.ok),
                builder: (h) => Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(99)),
                  child: Text('Вернуть', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.ink)),
                ),
              ),
            ]),
          ),
        ),
      );
    }
    final load = _st == InviteState.load;
    Widget feature(String ic, String t, String s) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: LinearGradient(begin: const Alignment(-.34, -.94), end: const Alignment(.34, .94), colors: [_mix(p.blue, p.cyan, .65), p.blue]),
              boxShadow: [BoxShadow(color: p.blue.withValues(alpha: .3), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border(top: BorderSide(color: Colors.white.withValues(alpha: .3))),
            ),
            child: _Ico(ic, size: 20, stroke: 1.7, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, height: 1.3, color: p.ink)),
              const SizedBox(height: 2),
              Text(s, style: TextStyle(fontSize: 13.5, height: 1.4, color: p.mut)),
            ]),
          ),
        ]);
    final later = _Press(
      onTap: () => setState(() => _st = InviteState.hide),
      builder: (h) => Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: h ? p.ink.withValues(alpha: .06) : null),
        child: Text('Позже', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink)),
      ),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: p.line),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .26), blurRadius: 50, offset: const Offset(0, 24))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              color: _mix(p.ink, p.card, .03),
              padding: const EdgeInsets.fromLTRB(26, 30, 26, 22),
              child: _Balanced('Попробуйте новый голосовой режим', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w600, height: 1.25, letterSpacing: -.21, color: p.ink)),
            ),
            Container(
              decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
              child: Stack(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 22, 26, 22),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    feature(_chat, 'Живой разговор', 'Отвечает сразу, его можно перебивать'),
                    const SizedBox(height: 14),
                    feature(_smile, 'Эмоции и тон', 'Понимает шутки, иронию и интонацию'),
                    const SizedBox(height: 16),
                    Divider(height: 1, thickness: 1, color: p.line),
                    const SizedBox(height: 16),
                    _Balanced.rich(
                      TextSpan(children: [
                        const TextSpan(text: 'Голосовой режим может ошибаться. Доступ и лимиты могут меняться. '),
                        TextSpan(
                          text: 'Подробнее',
                          style: TextStyle(color: p.ink, decoration: TextDecoration.underline, decorationColor: p.ink),
                          recognizer: TapGestureRecognizer()..onTap = widget.onMore ?? () {},
                          mouseCursor: SystemMouseCursors.click,
                        ),
                        const TextSpan(text: ' о голосовом режиме.'),
                      ]),
                      style: TextStyle(fontSize: 13, height: 1.5, color: p.mut),
                    ),
                    const SizedBox(height: 18),
                    _Press(
                      onTap: _go,
                      enabled: !load,
                      builder: (h) => Container(
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_mix(p.blue, Colors.white, .78), p.blue]),
                          boxShadow: [BoxShadow(color: p.blue.withValues(alpha: .38), blurRadius: 22, offset: const Offset(0, 8))],
                        ),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (load) ...[const _Spin(), const SizedBox(width: 10)],
                          Flexible(child: Text(load ? 'Подключаем…' : 'Начать разговор', maxLines: 1, overflow: TextOverflow.fade, softWrap: false, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white))),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 14),
                    later,
                  ]),
                ),
                if (_st == InviteState.done)
                  Positioned.fill(
                    child: _FadeIn(
                      child: Container(
                        color: p.card,
                        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Center(
                            child: Container(
                              width: 56,
                              height: 56,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                gradient: LinearGradient(begin: const Alignment(-.34, -.94), end: const Alignment(.34, .94), colors: [_mix(p.ok, p.teal, .7), p.ok]),
                              ),
                              child: _Ico(_okI, size: 28, stroke: 2.2, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text('Голосовой режим включён', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.5, color: p.ink)),
                          const SizedBox(height: 8),
                          Text('Скажите «Привет», чтобы начать', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, height: 1.5, color: p.mut)),
                          const SizedBox(height: 8),
                          _Press(
                            onTap: () => setState(() => _st = InviteState.hide),
                            builder: (h) => Container(
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: h ? p.ink.withValues(alpha: .06) : null),
                              child: Text('Закрыть', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink)),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Текст по центру, строки выровнены по длине (как text-wrap: balance).
class _Balanced extends StatelessWidget {
  const _Balanced(String this.text, {required this.style}) : span = null;
  const _Balanced.rich(InlineSpan this.span, {required this.style}) : text = null;
  final String? text;
  final InlineSpan? span;
  final TextStyle style;
  @override
  Widget build(BuildContext context) {
    final st = DefaultTextStyle.of(context).style.merge(style);
    final sp = TextSpan(style: st, children: [span ?? TextSpan(text: text)]);
    return LayoutBuilder(builder: (context, c) {
      final scale = MediaQuery.textScalerOf(context);
      TextPainter tp(double w) => TextPainter(text: sp, textDirection: TextDirection.ltr, textAlign: TextAlign.center, textScaler: scale)..layout(maxWidth: w);
      final full = tp(c.maxWidth);
      final lines = full.computeLineMetrics().length;
      var w = c.maxWidth;
      if (lines > 1) {
        var lo = c.maxWidth / lines, hi = c.maxWidth;
        for (var i = 0; i < 12; i++) {
          final mid = (lo + hi) / 2;
          if (tp(mid).computeLineMetrics().length > lines) {
            lo = mid;
          } else {
            hi = mid;
          }
        }
        w = hi.ceilToDouble() + 1;
      }
      return Center(child: SizedBox(width: w.clamp(0, c.maxWidth), child: Text.rich(span ?? TextSpan(text: text), style: st, textAlign: TextAlign.center)));
    });
  }
}

/// Кольцо загрузки 16 px: белое, с просветом справа.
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
  Widget build(BuildContext context) => RotationTransition(turns: _c, child: const SizedBox(width: 16, height: 16, child: CustomPaint(painter: _SpinPaint())));
}

class _SpinPaint extends CustomPainter {
  const _SpinPaint();
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);
    canvas.drawArc(r, 3.1416 * .25, 3.1416 * 1.5, false, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_SpinPaint o) => false;
}

class _FadeIn extends StatefulWidget {
  const _FadeIn({required this.child});
  final Widget child;
  @override
  State<_FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<_FadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 300))..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut), child: widget.child);
}

class _Press extends StatefulWidget {
  const _Press({required this.builder, required this.onTap, this.enabled = true});
  final Widget Function(bool hover) builder;
  final VoidCallback onTap;
  final bool enabled;
  @override
  State<_Press> createState() => _PressState();
}

class _PressState extends State<_Press> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: widget.enabled,
        child: MouseRegion(
          cursor: widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _h = true),
          onExit: (_) => setState(() => _h = false),
          child: GestureDetector(onTap: widget.enabled ? widget.onTap : null, child: widget.builder(_h && widget.enabled)),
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
