// Перенос таблиц: два окна таблиц и знак переноса; готово — галочка. Нужен tokens.dart.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum SyncState { idle, running, done }

class TableSync extends StatefulWidget {
  const TableSync({super.key, this.state = SyncState.idle, this.onTap});
  final SyncState state;
  final VoidCallback? onTap;

  @override
  State<TableSync> createState() => _TableSyncState();
}

class _TableSyncState extends State<TableSync> with TickerProviderStateMixin {
  bool _hover = false, _tap = false;
  late final AnimationController _run = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  late final AnimationController _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));

  @override
  void initState() {
    super.initState();
    _sync(null);
  }

  @override
  void didUpdateWidget(TableSync old) {
    super.didUpdateWidget(old);
    _sync(old.state);
  }

  void _sync(SyncState? was) {
    if (widget.state == SyncState.running) {
      if (!_run.isAnimating) _run.repeat(reverse: true);
    } else {
      _run.stop();
      _run.value = 0;
    }
    if (widget.state == SyncState.done && was != SyncState.done) {
      Future.delayed(const Duration(milliseconds: 150), () { if (mounted) _draw.forward(from: 0); });
    }
    if (widget.state != SyncState.done) _draw.value = 0;
  }

  @override
  void dispose() {
    _run.dispose();
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final win = light ? Color.lerp(p.card2, p.card, .3)! : Color.lerp(p.card2, p.ink, .12)!;
    final edge = p.ink.withValues(alpha: .10);
    final rule = p.ink.withValues(alpha: .16);
    final sd = light ? p.ink.withValues(alpha: .14) : p.bg.withValues(alpha: .7);
    final go = _hover || _tap;
    final done = widget.state == SyncState.done;
    final running = widget.state == SyncState.running;
    final c = done ? p.ok : running ? p.run : p.ink;
    const dur = Duration(milliseconds: 400);

    Widget window(Offset shift) => AnimatedContainer(
          duration: dur,
          curve: Motion.curve,
          width: 110,
          height: 86,
          transform: Matrix4.translationValues(go ? shift.dx : 0, go ? shift.dy : 0, 0),
          decoration: BoxDecoration(
            color: win,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: edge),
            boxShadow: [BoxShadow(color: sd, blurRadius: 28, offset: const Offset(0, 14))],
          ),
          child: CustomPaint(painter: _WinPainter(rule)),
        );

    final arrows = AnimatedBuilder(
      animation: _run,
      builder: (_, child) => Transform.translate(offset: Offset(3 * Curves.easeInOut.transform(_run.value), 0), child: child),
      child: AnimatedRotation(
        duration: dur,
        turns: done ? .25 : (_hover ? .5 : 0),
        child: AnimatedScale(
          duration: dur,
          scale: done ? .4 : 1,
          child: AnimatedOpacity(duration: const Duration(milliseconds: 200), opacity: done ? 0 : 1, child: CustomPaint(size: const Size(24, 24), painter: _ArrowsPainter(c))),
        ),
      ),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() => _hover = true);
        if (done) _draw.forward(from: 0);
      },
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () {
          setState(() => _tap = !_tap);
          widget.onTap?.call();
        },
        child: SizedBox(
          width: 180,
          height: 132,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(right: 0, top: 0, child: window(const Offset(10, -5))),
            Positioned(left: 0, top: 36, child: window(const Offset(-10, 5))),
            Positioned(
              left: 67,
              top: 41,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: done ? Color.alphaBlend(p.ok.withValues(alpha: .14), p.card2) : p.card2.withValues(alpha: .7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: CustomPaint(
                  painter: _DashedBox(color: done ? p.ok : running ? p.run : p.ink.withValues(alpha: .7), solid: done),
                  child: Stack(alignment: Alignment.center, children: [
                    arrows,
                    AnimatedBuilder(animation: _draw, builder: (_, __) => CustomPaint(size: const Size(24, 24), painter: _CheckPainter(p.ok, done ? _draw.value : 0))),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Окно: точки, заголовок и таблица 3×3.
class _WinPainter extends CustomPainter {
  _WinPainter(this.c);
  final Color c;

  @override
  void paint(Canvas canvas, Size s) {
    final f = Paint()..color = c;
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(10 + i * 6.6, 8.5), 2, f);
    }
    canvas.drawRRect(RRect.fromLTRBR(10, 18, 46, 22, const Radius.circular(2)), f);
    final l = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = Rect.fromLTRB(10, 29, s.width - 10, s.height - 10);
    canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(2)), l);
    for (var i = 1; i < 3; i++) {
      canvas.drawLine(Offset(r.left, r.top + r.height * i / 3), Offset(r.right, r.top + r.height * i / 3), l);
      canvas.drawLine(Offset(r.left + r.width * i / 3, r.top), Offset(r.left + r.width * i / 3, r.bottom), l);
    }
  }

  @override
  bool shouldRepaint(_WinPainter o) => o.c != c;
}

class _ArrowsPainter extends CustomPainter {
  _ArrowsPainter(this.c);
  final Color c;

  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 24;
    final p = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(Path()..moveTo(5 * k, 9 * k)..lineTo(18 * k, 9 * k)..lineTo(14.5 * k, 5.5 * k), p);
    canvas.drawPath(Path()..moveTo(19 * k, 15 * k)..lineTo(6 * k, 15 * k)..lineTo(9.5 * k, 18.5 * k), p);
  }

  @override
  bool shouldRepaint(_ArrowsPainter o) => o.c != c;
}

/// Галочка, которая рисуется линией: t от 0 до 1.
class _CheckPainter extends CustomPainter {
  _CheckPainter(this.c, this.t);
  final Color c;
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    if (t <= 0) return;
    final k = s.width / 24;
    final path = Path()..moveTo(5 * k, 12.5 * k)..lineTo(9.5 * k, 17 * k)..lineTo(19 * k, 7.5 * k);
    final p = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * Curves.easeOut.transform(t)), p);
    }
  }

  @override
  bool shouldRepaint(_CheckPainter o) => o.t != t || o.c != c;
}

class _DashedBox extends CustomPainter {
  _DashedBox({required this.color, required this.solid});
  final Color color;
  final bool solid;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(.75), const Radius.circular(10)));
    if (solid) {
      canvas.drawPath(path, p);
      return;
    }
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, math.min(d + 4, m.length)), p);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBox o) => o.color != color || o.solid != solid;
}
