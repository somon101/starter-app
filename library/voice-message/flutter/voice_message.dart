// Голосовое сообщение: имя и тема сверху, волна, оставшееся время, закладка и кнопка «Слушать». Нужен tokens.dart.
// Волна перематывается пальцем или стрелками. Не загрузилось — волна блёклая, время красным, кнопка «Загрузить снова».
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';

enum VoiceState { pause, play, mark, err }

class VoiceMessage extends StatefulWidget {
  const VoiceMessage({super.key, this.state = VoiceState.pause, this.name = 'Нина Смирнова', this.title = 'Блок ABCD-1234 не заряжается', this.seconds = 42});
  final VoiceState state;
  final String name, title;
  final double seconds;
  @override
  State<VoiceMessage> createState() => _VoiceMessageState();
}

class _VoiceMessageState extends State<VoiceMessage> with SingleTickerProviderStateMixin {
  static const _play = '<path class="fi" d="M8 5.8v12.4c0 .9 1 1.4 1.7.9l8.9-6.2a1.1 1.1 0 0 0 0-1.8L9.7 4.9C9 4.4 8 4.9 8 5.8z"/>';
  static const _pause = '<path d="M8.5 5v14M15.5 5v14" stroke-width="2.6"/>';
  static const _bm = '<path d="M6.5 4h11v16.5L12 16.8l-5.5 3.7z"/>';
  static const _retry = '<path d="M4.5 12a7.5 7.5 0 1 0 2.2-5.3M4.5 4v4h4"/>';
  late double _p;
  late bool _playing, _mark, _err;
  late final Ticker _t = createTicker(_tick);
  Duration _last = Duration.zero;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    final k = widget.state;
    _p = k == VoiceState.play ? .35 : k == VoiceState.mark ? .6 : 0;
    _playing = k == VoiceState.play;
    _mark = k == VoiceState.mark;
    _err = k == VoiceState.err;
    if (_playing) _start();
  }

  @override
  void didUpdateWidget(VoiceMessage o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) {
      _t.stop();
      setState(_reset);
    }
  }

  @override
  void dispose() {
    _t.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _start() {
    _playing = true;
    _last = Duration.zero;
    if (!_t.isActive) _t.start();
  }

  void _tick(Duration e) {
    final dt = (e - _last).inMicroseconds / 1e6;
    _last = e;
    setState(() {
      _p += dt / widget.seconds;
      if (_p >= 1) {
        _p = 0;
        _playing = false;
        _t.stop();
      }
    });
  }

  void _tapPlay() {
    setState(() {
      if (_err) {
        _err = false;
        return;
      }
      if (_playing) {
        _playing = false;
        _t.stop();
      } else {
        _start();
      }
    });
  }

  String _fmt(double t) => '${t ~/ 60}:${(t % 60).floor().toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 14, 12),
          decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(24), border: Border.all(color: p.line)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Wrap(spacing: 8, children: [
                Text(widget.name, style: TextStyle(fontSize: 14.5, height: 1.35, color: p.mut)),
                Text(widget.title, style: TextStyle(fontSize: 14.5, height: 1.35, fontWeight: FontWeight.w500, color: p.ink)),
              ]),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 40,
              child: Row(children: [
                Expanded(child: _wave(p)),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 0, 4, 0),
                  child: Text(_err ? 'Не загрузилось' : _fmt(widget.seconds * (1 - _p)),
                      style: TextStyle(fontSize: 12, color: _err ? p.bad : p.mut, fontFeatures: const [FontFeature.tabularFigures()])),
                ),
                const SizedBox(width: 6),
                _Round(icon: _bm, solid: _mark, label: _mark ? 'Убрать из закладок' : 'В закладки', onTap: () => setState(() => _mark = !_mark)),
                const SizedBox(width: 6),
                _Round(icon: _err ? _retry : _playing ? _pause : _play, label: _err ? 'Загрузить снова' : _playing ? 'Пауза' : 'Слушать', onTap: _tapPlay),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _wave(Pal p) => LayoutBuilder(builder: (context, b) {
        final w = b.maxWidth;
        final n = math.max(12, ((w + 2) / 4).floor());
        void seek(double x) => setState(() => _p = (x / w).clamp(0, .999));
        return Semantics(
          slider: true,
          label: 'Перемотка',
          value: '${(_p * 100).round()}',
          child: Focus(
            focusNode: _focus,
            onKeyEvent: (_, e) {
              if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
              if (_err) return KeyEventResult.ignored;
              if (e.logicalKey == LogicalKeyboardKey.arrowRight || e.logicalKey == LogicalKeyboardKey.arrowLeft) {
                setState(() => _p = (_p + (e.logicalKey == LogicalKeyboardKey.arrowRight ? .05 : -.05)).clamp(0, .999));
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: _err ? null : (d) => seek(d.localPosition.dx),
                onHorizontalDragUpdate: _err ? null : (d) => seek(d.localPosition.dx),
                child: SizedBox(height: 30, child: CustomPaint(size: Size(w, 30), painter: _Wave(n, _err ? -1 : (_p * n).round(), _err, p.mut, p.ink))),
              ),
            ),
          ),
        );
      });
}

class _Wave extends CustomPainter {
  _Wave(this.n, this.on, this.err, this.mut, this.ink);
  final int n, on;
  final bool err;
  final Color mut, ink;
  @override
  void paint(Canvas canvas, Size s) {
    for (var i = 0; i < n; i++) {
      final x = i / n;
      final r = (math.sin(i * 12.9898 + 4.1) * 43758.5453).abs() % 1;
      final env = .3 + .7 * math.sin(x * math.pi * 2.6 + .5).abs();
      final h = err ? .16 : ((.3 + r * .7) * env).clamp(.14, 1.0);
      final bh = (h * 100).round() / 100 * s.height;
      final c = err ? mut.withValues(alpha: mut.a * .3) : i < on ? ink : mut.withValues(alpha: mut.a * .65);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(i * 4.0, (s.height - bh) / 2, 2, bh), const Radius.circular(2)), Paint()..color = c);
    }
  }
  @override
  bool shouldRepaint(_Wave o) => o.n != n || o.on != on || o.err != err || o.mut != mut || o.ink != ink;
}

class _Round extends StatefulWidget {
  const _Round({required this.icon, required this.onTap, required this.label, this.solid = false});
  final String icon, label;
  final VoidCallback onTap;
  final bool solid;
  @override
  State<_Round> createState() => _RoundState();
}

class _RoundState extends State<_Round> {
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
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: _h ? p.ink.withValues(alpha: .08) : null),
            child: _Ico(widget.icon, size: 22, color: p.ink, solid: widget.solid),
          ),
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
