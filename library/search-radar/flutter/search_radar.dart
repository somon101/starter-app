// Радар поиска: синие кольца, вращающийся луч, найденное — круглые значки, которые вспыхивают под лучом. Нужен tokens.dart.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum RadarMode { seek, found, empty }

class RadarItem {
  const RadarItem(this.icon, this.name, this.x, this.y);
  final IconData icon;
  final String name;
  final double x, y; // проценты от ширины радара, 50/50 — центр
}

const demoRadarItems = [
  RadarItem(Icons.image_outlined, 'Фото', 65, 28.5),
  RadarItem(Icons.videocam_outlined, 'Видео', 25.2, 47),
  RadarItem(Icons.lock_outline, 'Защищённое', 62.4, 71.4),
];

class SearchRadar extends StatefulWidget {
  const SearchRadar({super.key, this.mode = RadarMode.seek, this.items = demoRadarItems, this.onPick});
  final RadarMode mode;
  final List<RadarItem> items;
  final ValueChanged<RadarItem>? onPick;

  @override
  State<SearchRadar> createState() => _SearchRadarState();
}

class _SearchRadarState extends State<SearchRadar> with TickerProviderStateMixin {
  late final AnimationController _beam = AnimationController(vsync: this, duration: _period)..repeat();
  late final AnimationController _drift = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward();
  int? _on;

  Duration get _period => Duration(milliseconds: widget.mode == RadarMode.empty ? 9000 : 4500);

  @override
  void didUpdateWidget(SearchRadar old) {
    super.didUpdateWidget(old);
    if (old.mode != widget.mode) {
      _on = null;
      _beam
        ..duration = _period
        ..repeat();
      _in.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _beam.dispose();
    _drift.dispose();
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final found = widget.mode == RadarMode.found ? widget.items : const <RadarItem>[];
    final (String title, String sub) = _on != null
        ? (found[_on!].name, 'Выбрано')
        : switch (widget.mode) {
            RadarMode.seek => ('Ищем рядом…', 'Подождите несколько секунд'),
            RadarMode.found => ('Найдено: ${found.length}', 'Нажмите на значок, чтобы открыть'),
            RadarMode.empty => ('0 найдено', 'Рядом никого нет. Подвиньтесь ближе и повторите'),
          };
    final dots = widget.mode == RadarMode.empty
        ? const <(double, double, Color, double)>[]
        : [(40.5, 20.5, p.pink, 1.6), (70.0, 41.0, p.ink, 1.6), (40.5, 61.5, p.ok, 1.6), (77.5, 57.5, p.mut, 1.6), (25.0, 75.5, p.off, 2.2)];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth.isFinite ? c.maxWidth : 380.0;
          final ic = w * .13;
          return SizedBox.square(
            dimension: w,
            child: AnimatedBuilder(
              animation: Listenable.merge([_beam, _drift, _in]),
              builder: (_, __) {
                final T = _period.inMilliseconds / 1000;
                return Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: CustomPaint(painter: _Rings(color: p.blue, turn: _beam.value))),
                  for (var i = 0; i < dots.length; i++)
                    () {
                      // дрейф точек туда-обратно, 7 с в одну сторону
                      final ph = ((_drift.value * 14 + i * 1.3) % 14) / 7;
                      final k = Curves.easeInOut.transform(ph <= 1 ? ph : 2 - ph);
                      final s = w * dots[i].$4 / 100;
                      return Positioned(
                        left: w * dots[i].$1 / 100 + k * 1.6 * s,
                        top: w * dots[i].$2 / 100 - k * 1.2 * s,
                        child: Container(width: s, height: s, decoration: BoxDecoration(color: dots[i].$3, shape: BoxShape.circle)),
                      );
                    }(),
                  for (var i = 0; i < found.length; i++)
                    () {
                      final it = found[i];
                      final a = (math.atan2(it.y - 50, it.x - 50) * 180 / math.pi + 360) % 360;
                      final h = ((360 - a) % 360) / 360 * T;
                      final ph = (((_beam.value * T - h) % T) + T) % T / T;
                      final pulse = ph < .14 ? ph / .14 : -1.0;
                      final pop = Curves.easeOutBack.transform(((_in.value * .8 - i * .12) / .5).clamp(0, 1));
                      final on = _on == i;
                      return Positioned(
                        left: w * it.x / 100 - ic / 2,
                        top: w * it.y / 100 - ic / 2,
                        child: Opacity(
                          opacity: pop.clamp(0, 1),
                          child: Transform.scale(
                            scale: .3 + .7 * pop,
                            child: Tooltip(
                              message: it.name,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() => _on = on ? null : i);
                                  if (!on) widget.onPick?.call(it);
                                },
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: Container(
                                    width: ic,
                                    height: ic,
                                    decoration: BoxDecoration(
                                      color: p.accent,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        if (on) BoxShadow(color: p.blue.withValues(alpha: .45), spreadRadius: 4),
                                        if (pulse >= 0) BoxShadow(color: p.blue.withValues(alpha: .75 * (1 - pulse)), spreadRadius: 12 * pulse),
                                      ],
                                    ),
                                    child: Icon(it.icon, size: ic * .52, color: p.onAccent),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }(),
                  Center(child: Container(width: w * .055, height: w * .055, decoration: BoxDecoration(color: p.blue, shape: BoxShape.circle))),
                ]);
              },
            ),
          );
        }),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: p.ink)),
            const SizedBox(height: 2),
            Text(sub, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: p.mut)),
          ]),
        ),
      ]),
    );
  }
}

class _Rings extends CustomPainter {
  _Rings({required this.color, required this.turn});
  final Color color;
  final double turn; // 0..1, луч идёт против часовой стрелки

  static const _r = [4.5, 8, 12, 17, 23, 30, 38, 47, 57, 70, 100];

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), R = size.width / 2;
    // луч: конус 62° с затуханием к краю
    final rect = Rect.fromCircle(center: c, radius: R);
    canvas.saveLayer(rect, Paint());
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-turn * 2 * math.pi);
    canvas.drawCircle(
      Offset.zero,
      R,
      Paint()
        ..shader = SweepGradient(
          colors: [color.withValues(alpha: .42), color.withValues(alpha: .14), color.withValues(alpha: 0), color.withValues(alpha: 0)],
          stops: const [0, 30 / 360, 62 / 360, 1],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: R)),
    );
    canvas.restore();
    final far = R * math.sqrt2;
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = RadialGradient(
          radius: far / R * .5,
          colors: [color, color, color.withValues(alpha: 0)],
          stops: const [0, .35, .78],
        ).createShader(rect),
    );
    canvas.restore();
    // кольца
    for (var i = 0; i < _r.length; i++) {
      canvas.drawCircle(
        c,
        R * _r[i] / 100,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * .0022
          ..color = color.withValues(alpha: .95 - i * .075),
      );
    }
  }

  @override
  bool shouldRepaint(_Rings o) => o.turn != turn || o.color != color;
}
