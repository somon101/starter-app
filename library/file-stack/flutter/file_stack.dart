// Файлы таблиц: стопка файлов для загрузки. Нужен tokens.dart.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

class FileStack extends StatefulWidget {
  /// label — подпись на значке («XLS», «CSV»). empty — пустое состояние с подсказкой.
  const FileStack({super.key, this.label = 'XLS', this.empty = false, this.hint = 'перетащите таблицу сюда', this.onTap});
  final String label;
  final bool empty;
  final String hint;
  final VoidCallback? onTap;

  @override
  State<FileStack> createState() => _FileStackState();
}

class _FileStackState extends State<FileStack> {
  bool _hover = false, _tap = false;
  bool get _go => _hover || _tap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final sheet = light ? p.card : Color.lerp(p.card2, p.ink, .2)!;
    final sheet2 = light ? Color.lerp(p.card2, p.card, .3)! : Color.lerp(p.card2, p.ink, .12)!;
    final edge = p.ink.withValues(alpha: .10);
    final rule = p.ink.withValues(alpha: .16);
    final sd = light ? p.ink.withValues(alpha: .14) : p.bg.withValues(alpha: .7);
    const dur = Duration(milliseconds: 350);

    Widget lines({double r1 = 26}) => Stack(children: [
          Positioned(left: 12, right: r1 + 10, top: 17, child: Container(height: 3, decoration: BoxDecoration(color: rule, borderRadius: BorderRadius.circular(2)))),
          Positioned(left: 12, right: 26, top: 26, child: Container(height: 3, decoration: BoxDecoration(color: rule, borderRadius: BorderRadius.circular(2)))),
        ]);

    Widget sheetBox(Color c, {bool dashed = false, Widget? child}) => SizedBox(
          width: 92,
          height: 110,
          child: dashed
              ? CustomPaint(painter: _DashedRect(color: p.ink.withValues(alpha: .25), radius: 12))
              : Container(
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: edge),
                    boxShadow: [BoxShadow(color: sd, blurRadius: 28, offset: const Offset(0, 14))],
                  ),
                  child: child,
                ),
        );

    Widget side(double deg, double dx, double dy) => AnimatedContainer(
          duration: dur,
          curve: Motion.curve,
          transform: Matrix4.identity()
            ..translate(dx, dy)
            ..rotateZ(deg * math.pi / 180),
          transformAlignment: Alignment.center,
          child: sheetBox(sheet2, child: lines()),
        );

    final art = SizedBox(
      width: 144,
      height: 132,
      child: Stack(clipBehavior: Clip.none, children: [
        if (!widget.empty) ...[
          Positioned(left: 26, top: 10, child: side(_go ? -24 : -16, _go ? -31 : -14, _go ? 0 : 5)),
          Positioned(left: 26, top: 10, child: side(_go ? 22 : 14, _go ? 31 : 14, _go ? 0 : 5)),
        ],
        Positioned(
          left: 26,
          top: 10,
          child: AnimatedContainer(
            duration: dur,
            curve: Motion.curve,
            transform: Matrix4.translationValues(0, _go && !widget.empty ? -7 : 0, 0),
            child: widget.empty ? sheetBox(sheet, dashed: true) : sheetBox(sheet, child: lines(r1: 36)),
          ),
        ),
        if (!widget.empty) ...[
          Positioned(
            left: 67,
            top: 50,
            child: SizedBox(
              width: 36,
              height: 38,
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
                childAspectRatio: 17 / 7.5,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [for (var i = 0; i < 8; i++) DecoratedBox(decoration: BoxDecoration(color: rule, borderRadius: BorderRadius.circular(1)))],
              ),
            ),
          ),
          Positioned(
            left: 36,
            top: 46,
            child: Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color.lerp(p.card, p.ink, .78),
                borderRadius: BorderRadius.circular(11),
                boxShadow: [BoxShadow(color: sd, blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Text(widget.label, style: TextStyle(color: p.card, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -.3)),
            ),
          ),
        ],
      ]),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () {
          setState(() => _tap = !_tap);
          widget.onTap?.call();
        },
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          art,
          if (widget.empty) ...[
            const SizedBox(height: 18),
            Text.rich(
              TextSpan(children: [
                TextSpan(text: '0 файлов', style: TextStyle(color: p.ink, fontWeight: FontWeight.w700)),
                TextSpan(text: ' · ${widget.hint}'),
              ]),
              textAlign: TextAlign.center,
              style: TextStyle(color: p.mut, fontSize: FontSize.small),
            ),
          ],
        ]),
      ),
    );
  }
}

class _DashedRect extends CustomPainter {
  _DashedRect({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, math.min(d + 5, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRect old) => old.color != color;
}
