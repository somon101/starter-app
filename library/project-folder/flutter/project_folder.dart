// Папка проекта: карточка-папка с листами-превью. Нужен tokens.dart.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum ProjectKind { web, app, pc }

class ProjectFolder extends StatefulWidget {
  const ProjectFolder({super.key, required this.title, this.subtitle = '', this.kinds = const [], this.count = 0, this.onTap}) : isAdd = false;

  /// «Новый проект»: пунктирная папка с плюсом.
  const ProjectFolder.add({super.key, this.title = 'Новый проект', this.subtitle = 'Папка с правилами и компонентами', this.onTap})
      : isAdd = true,
        kinds = const [],
        count = 0;

  final String title, subtitle;
  final List<ProjectKind> kinds;
  final int count;
  final bool isAdd;
  final VoidCallback? onTap;

  @override
  State<ProjectFolder> createState() => _ProjectFolderState();
}

class _ProjectFolderState extends State<ProjectFolder> {
  bool _hover = false, _open = false, _down = false;

  static const _dur = Duration(milliseconds: 420);
  static const _curve = Cubic(.2, .9, .3, 1.1);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final empty = widget.isAdd || widget.count == 0;
    final on = _hover || _open;
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth.isFinite ? c.maxWidth : 240.0;
      final u = w / 100; // 1cqw
      final h = w * .8;
      final fb = Color.lerp(p.card2, p.ink, light ? .24 : .28)!;
      final bk = Color.lerp(p.card2, p.ink, .16)!;
      final paper = light ? p.card : Color.lerp(p.ink, p.card, .06)!;
      final small = w < 170;
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: () {
            setState(() => _open = !_open);
            widget.onTap?.call();
          },
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(height: w * .09),
            AnimatedScale(
              scale: _down ? .985 : 1,
              duration: Motion.normal,
              curve: Motion.curve,
              child: SizedBox(
                height: h,
                child: Stack(clipBehavior: Clip.none, children: [
                  // тень под папкой
                  if (!empty)
                    Positioned(
                      left: w * .08,
                      right: w * .08,
                      bottom: -w * .07,
                      height: w * .12,
                      child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(w), gradient: RadialGradient(colors: [p.ink.withValues(alpha: .14), Colors.transparent]))),
                    ),
                  // задняя стенка с язычком
                  Positioned.fill(child: _back(p, bk, u, empty)),
                  if (!empty) ...[
                    _sheet(u, h, paper, p, 1, on),
                    _sheet(u, h, paper, p, 2, on),
                    _sheet(u, h, paper, p, 3, on),
                  ],
                  // передняя створка
                  Positioned(left: 0, right: 0, bottom: 0, height: h * .66, child: _front(p, fb, u, empty, on)),
                  if (widget.isAdd)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: h * .6 - math.max(40, 14 * u) / 2,
                      child: Center(
                        child: Container(
                          width: math.max(40, 14 * u),
                          height: math.max(40, 14 * u),
                          decoration: BoxDecoration(color: p.card2, shape: BoxShape.circle, border: Border.all(color: p.line)),
                          child: Icon(Icons.add_rounded, size: math.max(40, 14 * u) * .46, color: p.ink),
                        ),
                      ),
                    )
                  else ...[
                    Positioned(left: 6 * u, bottom: 6 * u, child: _sources(p, u, fb)),
                    if (!empty)
                      Positioned(
                        right: 6 * u,
                        bottom: 6.5 * u,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(color: p.bg.withValues(alpha: .5), borderRadius: BorderRadius.circular(Radii.pill)),
                          child: Text('${widget.count}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.ink)),
                        ),
                      ),
                  ],
                ]),
              ),
            ),
            const SizedBox(height: 18),
            Text(widget.title, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(fontSize: small ? 15 : 17, height: 1.3, fontWeight: FontWeight.w600, color: widget.isAdd ? p.mut : p.ink)),
            if (widget.subtitle.isNotEmpty) Text(widget.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(fontSize: small ? 13 : 14, color: p.mut)),
          ]),
        ),
      );
    });
  }

  Widget _back(Pal p, Color bk, double u, bool empty) {
    final line = BorderSide(color: p.line, width: 1.5);
    final r = Radius.circular(7 * u), rt = Radius.circular(6 * u);
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: empty ? null : bk, borderRadius: BorderRadius.all(r), border: empty ? Border.fromBorderSide(line) : null))),
      Positioned(
        left: 0,
        top: -7.5 * u,
        width: 34 * u,
        height: 10 * u,
        child: DecoratedBox(decoration: BoxDecoration(color: empty ? null : bk, borderRadius: BorderRadius.only(topLeft: rt, topRight: rt), border: empty ? Border(top: line, left: line, right: line) : null)),
      ),
    ]);
  }

  Widget _front(Pal p, Color fb, double u, bool empty, bool on) {
    final r = Radius.circular(7 * u), rt = Radius.circular(6 * u);
    return AnimatedContainer(
      duration: _dur,
      curve: _curve,
      transformAlignment: Alignment.bottomCenter,
      transform: on ? (Matrix4.identity()..setEntry(3, 2, 1 / 600)..rotateX(-12 * math.pi / 180)) : Matrix4.identity(),
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          child: empty
              ? CustomPaint(painter: _Dashed(color: p.mut.withValues(alpha: .6), fill: p.card.withValues(alpha: .6), radius: 7 * u))
              : DecoratedBox(
                  decoration: BoxDecoration(color: fb, borderRadius: BorderRadius.all(r), border: Border.all(color: p.line), boxShadow: [BoxShadow(color: p.bg.withValues(alpha: .35), blurRadius: 24, offset: const Offset(0, -8))]),
                ),
        ),
        if (!empty)
          Positioned(
            right: 0,
            top: -6.5 * u,
            width: 46 * u,
            height: 9 * u,
            child: DecoratedBox(decoration: BoxDecoration(color: fb, borderRadius: BorderRadius.only(topLeft: rt, topRight: rt))),
          ),
      ]),
    );
  }

  /// Лист с превью компонента: цветная полоска, строки, кнопка.
  Widget _sheet(double u, double h, Color paper, Pal p, int n, bool on) {
    final sw = 40 * u, sh = 46 * u;
    final left = [8, 30, 52][n - 1] * u;
    final bar = [p.info, p.plan, p.run][n - 1];
    final btn = [p.accent, p.ok, p.info][n - 1];
    double rad(double d) => d * math.pi / 180;
    final rest = [(-4.0, 0.0, 0.0), (3.0, 0.0, -.04), (7.0, 0.0, .02)][n - 1];
    final act = [(-11.0, -.08, -.26), (0.0, 0.0, -.36), (12.0, .08, -.24)][n - 1];
    final t = on ? act : rest;
    return Positioned(
      left: left,
      bottom: h * .2,
      width: sw,
      height: sh,
      child: AnimatedContainer(
        duration: _dur,
        curve: _curve,
        transformAlignment: Alignment.bottomCenter,
        transform: Matrix4.identity()..rotateZ(rad(t.$1))..translate(t.$2 * sw, t.$3 * sh),
        padding: EdgeInsets.symmetric(horizontal: 4.5 * u, vertical: 5 * u),
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(4 * u),
          boxShadow: [BoxShadow(color: p.line, spreadRadius: 1), BoxShadow(color: p.bg.withValues(alpha: .55), blurRadius: 18, offset: const Offset(0, 6))],
        ),
        child: LayoutBuilder(builder: (context, c) {
          final iw = c.maxWidth;
          Widget line(double f) => Container(width: iw * f, height: 2.2 * u, margin: EdgeInsets.only(bottom: 2.6 * u), decoration: BoxDecoration(color: p.bg.withValues(alpha: .14), borderRadius: BorderRadius.circular(2 * u)));
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: iw * .55, height: 3.4 * u, margin: EdgeInsets.only(bottom: 2.6 * u), decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(2 * u))),
            line(1),
            line(.8),
            line(.5),
            Container(width: iw * .46, height: 7 * u, margin: EdgeInsets.only(top: 1.4 * u), decoration: BoxDecoration(color: btn, borderRadius: BorderRadius.circular(2.4 * u))),
          ]);
        }),
      ),
    );
  }

  Widget _sources(Pal p, double u, Color fb) {
    final s = math.max(26.0, 9.5 * u);
    const icons = {ProjectKind.web: Icons.public_rounded, ProjectKind.app: Icons.smartphone_rounded, ProjectKind.pc: Icons.desktop_windows_outlined};
    final ks = widget.kinds;
    return SizedBox(
      width: ks.isEmpty ? 0 : s + (ks.length - 1) * (s - 7),
      height: s,
      child: Stack(clipBehavior: Clip.none, children: [
        for (var i = 0; i < ks.length; i++)
          Positioned(
            left: i * (s - 7),
            child: Container(
              width: s,
              height: s,
              decoration: BoxDecoration(color: p.bg, shape: BoxShape.circle, border: Border.all(color: fb, width: 2)),
              child: Icon(icons[ks[i]], size: s * .55, color: p.ink),
            ),
          ),
      ]),
    );
  }
}

class _Dashed extends CustomPainter {
  _Dashed({required this.color, required this.fill, required this.radius});
  final Color color, fill;
  final double radius;
  @override
  void paint(Canvas canvas, Size s) {
    final rr = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(radius));
    canvas.drawRRect(rr, Paint()..color = fill);
    final path = Path()..addRRect(rr.deflate(.75));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, math.min(d + 5, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashed o) => o.color != color || o.fill != fill || o.radius != radius;
}
