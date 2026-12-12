// Карточка рейса: коды и города, время с часовым поясом, полоса с самолётом. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum FlightState { air, late, landed }

class FlightCard extends StatelessWidget {
  const FlightCard({
    super.key,
    required this.from,
    required this.fromCity,
    required this.to,
    required this.toCity,
    required this.dep,
    required this.arr,
    this.tz = '',
    this.progress = 0,
    this.status = '',
    this.state = FlightState.air,
  });
  final String from, fromCity, to, toCity, dep, arr, tz, status;
  final double progress; // 0..1
  final FlightState state;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: light ? p.card2 : p.bg,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: p.line),
          boxShadow: [BoxShadow(color: light ? p.ink.withValues(alpha: .12) : p.bg.withValues(alpha: .7), blurRadius: 40, offset: const Offset(0, 20))],
        ),
        child: Container(
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(24), border: Border.all(color: p.line)),
          child: LayoutBuilder(builder: (context, c) {
            final narrow = c.maxWidth < 460;
            final a = _Point(code: from, city: fromCity, label: 'Вылет', time: dep, tz: tz, late: state == FlightState.late, narrow: narrow);
            final b = _Point(code: to, city: toCity, label: 'Прилёт', time: arr, tz: tz, late: state == FlightState.late, narrow: narrow);
            final track = _Track(progress: progress.clamp(0, 1).toDouble(), status: status, landed: state == FlightState.landed);
            if (narrow) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)]),
                  const SizedBox(height: 18),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: track),
                ]),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 26),
              child: Row(children: [a, const SizedBox(width: 18), Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: track)), const SizedBox(width: 18), b]),
            );
          }),
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.code, required this.city, required this.label, required this.time, required this.tz, required this.late, required this.narrow});
  final String code, city, label, time, tz;
  final bool late, narrow;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final timeW = Text(time, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: late ? p.run : p.ink, fontFeatures: const [FontFeature.tabularFigures()]));
    final tzW = tz.isEmpty
        ? const SizedBox.shrink()
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(6)),
            child: Text(tz, style: TextStyle(fontSize: 10.5, color: p.mut)),
          );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(code, style: TextStyle(fontSize: narrow ? 28 : 32, height: 1, fontWeight: FontWeight.w500, color: p.ink)),
      const SizedBox(height: 6),
      Text(city, textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: p.mut)),
      const SizedBox(height: 10),
      Container(
        padding: EdgeInsets.fromLTRB(narrow ? 8 : 8, narrow ? 7 : 5, narrow ? 8 : 5, narrow ? 7 : 5),
        decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(10), border: Border.all(color: p.line)),
        child: narrow
            ? Column(mainAxisSize: MainAxisSize.min, children: [
                Text(label, style: TextStyle(fontSize: 11.5, height: 1, color: p.mut)),
                const SizedBox(height: 4),
                Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, runSpacing: 4, children: [timeW, tzW]),
              ])
            : Row(mainAxisSize: MainAxisSize.min, children: [
                Text(label, style: TextStyle(fontSize: 13, color: p.mut)),
                const SizedBox(width: 6),
                timeW,
                const SizedBox(width: 6),
                tzW,
              ]),
      ),
    ]);
  }
}

class _Track extends StatefulWidget {
  const _Track({required this.progress, required this.status, required this.landed});
  final double progress;
  final String status;
  final bool landed;

  @override
  State<_Track> createState() => _TrackState();
}

class _TrackState extends State<_Track> with TickerProviderStateMixin {
  late final AnimationController _hatch = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  late final AnimationController _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still || widget.landed) {
      _hatch.stop();
      _blink.stop();
      _blink.value = 0;
    } else {
      if (!_hatch.isAnimating) _hatch.repeat();
      if (!_blink.isAnimating) _blink.repeat();
    }
  }

  @override
  void didUpdateWidget(_Track old) {
    super.didUpdateWidget(old);
    didChangeDependencies();
  }

  @override
  void dispose() {
    _hatch.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final body = light ? Color.lerp(p.ink, p.card, .3)! : Color.lerp(p.card2, p.ink, .45)!;
    return SizedBox(
      height: 62,
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return TweenAnimationBuilder<double>(
          tween: Tween(end: widget.progress),
          duration: const Duration(milliseconds: 900),
          curve: const Cubic(.2, .9, .3, 1),
          builder: (context, v, _) => Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 0,
              right: 0,
              top: 17,
              height: 6,
              child: AnimatedOpacity(
                opacity: widget.landed ? 0 : 1,
                duration: const Duration(milliseconds: 300),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: AnimatedBuilder(animation: _hatch, builder: (_, __) => CustomPaint(painter: _Hatch(p.ink.withValues(alpha: .14), _hatch.value))),
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 17,
              height: 6,
              width: w * v,
              child: Container(
                decoration: BoxDecoration(color: p.ink, borderRadius: BorderRadius.circular(99), boxShadow: [BoxShadow(color: p.ink.withValues(alpha: .35), blurRadius: 10)]),
              ),
            ),
            Positioned(
              left: w * v - 20,
              top: 0,
              width: 40,
              height: 40,
              child: AnimatedBuilder(
                animation: _blink,
                builder: (_, __) => CustomPaint(painter: _Plane(body, p.bad, p.ok, _blink.value, light ? p.ink.withValues(alpha: .4) : p.bg)),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 34,
              child: Text(widget.status,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(fontSize: 11.5, color: widget.landed ? p.ok : p.mut)),
            ),
          ]),
        );
      }),
    );
  }
}

class _Hatch extends CustomPainter {
  _Hatch(this.color, this.t);
  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 5 / 1.414;
    for (double x = -s.height * 2 + t * 14; x < s.width + 14; x += 14) {
      canvas.drawLine(Offset(x, s.height), Offset(x + s.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_Hatch o) => o.t != t || o.color != color;
}

class _Plane extends CustomPainter {
  _Plane(this.body, this.red, this.green, this.t, this.shadow);
  final Color body, red, green, shadow;
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 40;
    canvas.scale(k);
    final path = Path()
      ..moveTo(35.5, 20)
      ..cubicTo(35.5, 18.9, 34.3, 18.1, 32.9, 18.1)
      ..lineTo(24.4, 18.1)
      ..lineTo(15.6, 5)
      ..lineTo(12.2, 5)
      ..lineTo(16.6, 18.1)
      ..lineTo(8.4, 18.1)
      ..lineTo(5.6, 13.2)
      ..lineTo(3.4, 13.2)
      ..lineTo(5, 20)
      ..lineTo(3.4, 26.8)
      ..lineTo(5.6, 26.8)
      ..lineTo(8.4, 21.9)
      ..lineTo(16.6, 21.9)
      ..lineTo(12.2, 35)
      ..lineTo(15.6, 35)
      ..lineTo(24.4, 21.9)
      ..lineTo(32.9, 21.9)
      ..cubicTo(34.3, 21.9, 35.5, 21.1, 35.5, 20)
      ..close();
    canvas.drawShadow(path, shadow, 3, false);
    canvas.drawPath(path, Paint()..color = body);
    final redOn = t < .5, greenOn = t >= .5;
    canvas.drawCircle(const Offset(13.6, 6.2), 1.9, Paint()..color = red.withValues(alpha: redOn ? 1 : .25));
    canvas.drawCircle(const Offset(13.6, 33.8), 1.9, Paint()..color = green.withValues(alpha: greenOn ? 1 : .25));
  }

  @override
  bool shouldRepaint(_Plane o) => o.t != t || o.body != body;
}
