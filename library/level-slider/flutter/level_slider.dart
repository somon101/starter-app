// Ползунок уровня: LevelSlider(value: 2, onChanged: (v) {}, icon: LevelIcon.fill).
// Значок: LevelIcon.fill (мозг с заливкой) | line (контур) | spark (искра).
// Последний уровень — «Галактика»: мерцающие пиксели и искры вокруг значка. Нужен tokens.dart.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum LevelIcon { fill, line, spark }

const kLevels = ['Низкий', 'Средний', 'Высокий', 'Очень высокий', 'Максимум', 'Галактика'];

class LevelSlider extends StatefulWidget {
  const LevelSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.icon = LevelIcon.fill,
    this.recommended = 1,
    this.levels = kLevels,
    this.onHelp,
  });
  final int value;
  final ValueChanged<int> onChanged;
  final LevelIcon icon;
  final int recommended;
  final List<String> levels;
  final VoidCallback? onHelp;

  @override
  State<LevelSlider> createState() => _LevelSliderState();
}

class _LevelSliderState extends State<LevelSlider> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(seconds: 60));
  bool _drag = false;
  bool _burst = false;

  int get _n => widget.levels.length;
  bool get _top => widget.value == _n - 1;
  double _pos(int i) => .06 + i * (.88 / (_n - 1));

  @override
  void initState() {
    super.initState();
    if (_top) _clock.repeat();
  }

  @override
  void didUpdateWidget(LevelSlider old) {
    super.didUpdateWidget(old);
    if (_top && !_clock.isAnimating) _clock.repeat();
    if (!_top && _clock.isAnimating) _clock.stop();
    if (_top && old.value != widget.value) {
      setState(() => _burst = true);
      Future.delayed(const Duration(milliseconds: 140), () {
        if (mounted) setState(() => _burst = false);
      });
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _at(double x, double w) {
    final v = (((x / w) - .06) / .88 * (_n - 1)).round().clamp(0, _n - 1);
    if (v != widget.value) widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final tone = _top ? p.info : p.plan;
    final dur = _drag ? Duration.zero : Motion.normal;
    return Container(
      width: 300,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: p.card,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('Уровень', style: TextStyle(color: p.mut, fontSize: 15)),
          const SizedBox(width: 8),
          AnimatedDefaultTextStyle(
            duration: Motion.normal,
            style: TextStyle(color: _top ? p.info : p.ink, fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Inter'),
            child: Text(widget.levels[widget.value]),
          ),
          const Spacer(),
          GestureDetector(
            onTap: widget.onHelp,
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: p.mut, width: 1.5)),
              child: Text('?', style: TextStyle(color: p.mut, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Text('Быстрее', style: TextStyle(color: p.mut, fontSize: 13)),
          const Spacer(),
          Text('Умнее', style: TextStyle(color: p.mut, fontSize: 13)),
        ]),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          final x = _pos(widget.value) * w;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _at(d.localPosition.dx, w),
            onHorizontalDragStart: (d) {
              setState(() => _drag = true);
              _at(d.localPosition.dx, w);
            },
            onHorizontalDragUpdate: (d) => _at(d.localPosition.dx, w),
            onHorizontalDragEnd: (_) => setState(() => _drag = false),
            child: SizedBox(
              height: 30,
              child: Stack(clipBehavior: Clip.none, children: [
                // дорожка
                Positioned.fill(
                  top: 3,
                  bottom: 3,
                  child: DecoratedBox(decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(Radii.pill))),
                ),
                // заливка
                AnimatedPositioned(
                  duration: dur,
                  curve: Motion.curve,
                  left: 0,
                  top: 3,
                  bottom: 3,
                  width: x + 15,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _top
                          ? AnimatedBuilder(
                              key: const ValueKey('g'),
                              animation: _clock,
                              builder: (_, __) => CustomPaint(
                                size: Size.infinite,
                                painter: _Galaxy(_clock.value * 60, [p.plan, p.info, p.bad], w),
                              ),
                            )
                          : SizedBox.expand(
                              key: const ValueKey('f'),
                              child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [p.plan.withValues(alpha: .08), p.plan.withValues(alpha: .55)]),
                              ),
                            )),
                    ),
                  ),
                ),
                // точки и отметка «Рекомендуем»
                for (var i = 0; i < _n; i++)
                  Positioned(
                    left: _pos(i) * w - (i == widget.recommended ? 1 : 2),
                    top: i == widget.recommended ? 10 : 13,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _top ? 0 : (i == widget.recommended ? 1 : .6),
                      child: Container(
                        width: i == widget.recommended ? 2 : 4,
                        height: i == widget.recommended ? 10 : 4,
                        decoration: BoxDecoration(color: p.mut, borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                  ),
                // значок
                AnimatedPositioned(
                  duration: dur,
                  curve: Motion.curve,
                  left: x - 15,
                  top: 0,
                  width: 30,
                  height: 30,
                  child: AnimatedScale(
                    scale: _burst ? 1.35 : 1,
                    duration: const Duration(milliseconds: 160),
                    curve: Motion.curve,
                    child: Stack(clipBehavior: Clip.none, children: [
                      if (_top)
                        Positioned(
                          left: -18,
                          top: -18,
                          right: -18,
                          bottom: -18,
                          child: AnimatedBuilder(
                            animation: _clock,
                            builder: (_, __) => CustomPaint(painter: _Rays(_clock.value * 60, p.info)),
                          ),
                        ),
                      Center(
                        child: TweenAnimationBuilder<Color?>(
                          tween: ColorTween(end: tone),
                          duration: const Duration(milliseconds: 200),
                          builder: (_, col, __) => CustomPaint(size: const Size(24, 24), painter: _Icon(widget.icon, col ?? tone, p.card)),
                        ),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
          );
        }),
        const SizedBox(height: 4),
        LayoutBuilder(builder: (context, c) {
          return SizedBox(
            height: 20,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: _pos(widget.recommended) * c.maxWidth - 50,
                width: 100,
                child: Text('Рекомендуем', textAlign: TextAlign.center, style: TextStyle(color: p.mut, fontSize: 13)),
              ),
            ]),
          );
        }),
      ]),
    );
  }
}

/// Мерцающие пиксели «Галактики».
class _Galaxy extends CustomPainter {
  _Galaxy(this.t, this.colors, this.full);
  final double t;
  final List<Color> colors;
  final double full;

  static final _cells = <List<double>>[];
  static void _ensure() {
    if (_cells.isNotEmpty) return;
    final r = math.Random(7);
    for (var x = 4.0; x < 600; x += 5.5) {
      for (var y = 3.0; y < 15; y += 5.5) {
        _cells.add([x, y, r.nextDouble() * 6.3, .6 + r.nextDouble() * 2.2, r.nextDouble()]);
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    _ensure();
    final paint = Paint();
    for (final c in _cells) {
      if (c[0] > size.width) break;
      final k = c[0] / full;
      final tw = (math.sin(t * c[3] + c[2]) + 1) / 2;
      final a = math.min(1.0, math.pow(k, 1.1) * 1.3) * (.35 + .65 * tw);
      if (a < .04) continue;
      final col = c[4] < .45 ? colors[0] : (c[4] < .8 ? colors[1] : colors[2]);
      paint.color = col.withValues(alpha: a.toDouble());
      canvas.drawRect(Rect.fromLTWH(c[0], c[1], 4, 4), paint);
    }
  }

  @override
  bool shouldRepaint(_Galaxy o) => true;
}

/// Искры вокруг значка.
class _Rays extends CustomPainter {
  _Rays(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final rot = t / 9 * 2 * math.pi;
    final glow = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    final dot = Paint();
    for (var k = 0; k < 22; k++) {
      final a = k / 22 * 2 * math.pi + rot;
      final r = 20.0 + (k % 3) * 5;
      final o = c + Offset(math.cos(a) * r, math.sin(a) * r);
      final op = .35 + (k % 4) * .2;
      glow.color = color.withValues(alpha: op * .6);
      dot.color = color.withValues(alpha: op);
      canvas.drawCircle(o, 2, glow);
      canvas.drawCircle(o, 1, dot);
    }
  }

  @override
  bool shouldRepaint(_Rays o) => true;
}

/// Значки в сетке 24×24.
class _Icon extends CustomPainter {
  _Icon(this.icon, this.color, this.cut);
  final LevelIcon icon;
  final Color color;
  final Color cut;

  static const _brain = [
    'M12 18V5',
    'M15 13a4.17 4.17 0 0 1-3-4 4.17 4.17 0 0 1-3 4',
    'M17.598 6.5A3 3 0 1 0 12 5a3 3 0 1 0-5.598 1.5',
    'M17.997 5.125a4 4 0 0 1 2.526 5.77',
    'M18 18a4 4 0 0 0 2-7.464',
    'M19.967 17.483A4 4 0 1 1 12 18a4 4 0 1 1-7.967-.517',
    'M6 18a4 4 0 0 1-2-7.464',
    'M6.003 5.125a4 4 0 0 0-2.526 5.77',
  ];
  static const _silhouette =
      'M12 4.2a3.2 3.2 0 0 0-5.6-.9A4 4 0 0 0 3.3 9a4.1 4.1 0 0 0 .6 6.6A4 4 0 0 0 8 20.6 3.9 3.9 0 0 0 12 19a3.9 3.9 0 0 0 4 1.6 4 4 0 0 0 4.1-5A4.1 4.1 0 0 0 20.7 9a4 4 0 0 0-3.1-5.7A3.2 3.2 0 0 0 12 4.2Z';
  static const _spark = [
    'M12 2.5c.5 4.6 2.4 7 7.5 8-5.1 1-7 3.4-7.5 8-.5-4.6-2.4-7-7.5-8 5.1-1 7-3.4 7.5-8Z',
    'M19 15.5c.2 1.8 1 2.6 2.5 3-1.5.4-2.3 1.2-2.5 3-.2-1.8-1-2.6-2.5-3 1.5-.4 2.3-1.2 2.5-3Z',
  ];

  Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = c;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final glow = Paint()
      ..color = color.withValues(alpha: .7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    switch (icon) {
      case LevelIcon.line:
        final all = Path();
        for (final d in _brain) {
          all.addPath(svgPath(d), Offset.zero);
        }
        canvas.drawPath(all, _stroke(color.withValues(alpha: .7), 1.8)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
        canvas.drawPath(all, _stroke(color, 1.8));
      case LevelIcon.fill:
        final s = svgPath(_silhouette);
        canvas.drawPath(s, glow);
        canvas.drawPath(s, Paint()..color = color);
        canvas.drawPath(s, _stroke(color, 1.4));
        for (final d in _brain) {
          canvas.drawPath(svgPath(d), _stroke(cut.withValues(alpha: .85), 1.6));
        }
      case LevelIcon.spark:
        final a = svgPath(_spark[0]), b = svgPath(_spark[1]);
        canvas.drawPath(a, glow);
        canvas.drawPath(a, Paint()..color = color);
        canvas.drawPath(b, Paint()..color = color.withValues(alpha: .7));
    }
  }

  @override
  bool shouldRepaint(_Icon o) => o.icon != icon || o.color != color || o.cut != cut;
}

/// Простой разбор SVG-пути: M L H V C A Z (и строчные).
Path svgPath(String d) {
  final tok = RegExp(r'[MmLlHhVvCcAaZz]|-?(?:\d+\.?\d*|\.\d+)(?:[eE]-?\d+)?').allMatches(d).map((m) => m.group(0)!).toList();
  final path = Path();
  var i = 0;
  var cmd = 'M';
  var cur = Offset.zero, start = Offset.zero;
  bool isCmd(String s) => RegExp(r'^[A-Za-z]$').hasMatch(s);
  double n() => double.parse(tok[i++]);
  while (i < tok.length) {
    if (isCmd(tok[i])) cmd = tok[i++];
    final rel = cmd == cmd.toLowerCase();
    final base = rel ? cur : Offset.zero;
    switch (cmd.toUpperCase()) {
      case 'M':
        cur = base + Offset(n(), n());
        start = cur;
        path.moveTo(cur.dx, cur.dy);
        cmd = rel ? 'l' : 'L';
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
        cur = e;
      case 'A':
        final rx = n(), ry = n(), rot = n(), large = n() != 0, sweep = n() != 0;
        final e = base + Offset(n(), n());
        path.arcToPoint(e, radius: Radius.elliptical(rx, ry), rotation: rot, largeArc: large, clockwise: sweep);
        cur = e;
      case 'Z':
        path.close();
        cur = start;
      default:
        i++;
    }
  }
  return path;
}
