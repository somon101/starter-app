// Экран разрешений: значок в круге, разрешения галереи и уведомлений с галочкой,
// строка «Фото остаются на телефоне» (открывает пояснение), «Продолжить» спрашивает разрешения по очереди.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key, this.granted = 0, this.onDone});
  final int granted; // 0 ничего, 1 галерея, 2 всё
  final VoidCallback? onDone; // «Начать», когда всё разрешено
  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  late bool g = widget.granted >= 1, n = widget.granted >= 2;
  bool sheet = false;

  Widget _row(bool on, String icon, String title, String text, VoidCallback tap) {
    final p = context.pal;
    return GestureDetector(
      onTap: tap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 48, height: 48, alignment: Alignment.center, decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(14)), child: SIcon(icon, size: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(color: p.ink, fontSize: 15, fontWeight: FontWeight.w700, height: 1.3)),
              const SizedBox(height: 2),
              Text(text, style: TextStyle(color: p.mut, fontSize: 13, height: 1.4)),
            ]),
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Tooltip(message: on ? 'Разрешено' : 'Не разрешено', child: SIcon(on ? SIcons.checkCircle : SIcons.chevronRight, size: 20, color: on ? p.ok : p.mut)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final done = g && n;
    return Container(
      color: p.bg,
      child: Stack(children: [
        Positioned.fill(
          child: LayoutBuilder(
            builder: (c, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Space.lg, 40, Space.lg, Space.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 56)),
                child: IntrinsicHeight(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Center(
                      child: Container(
                        width: 104,
                        height: 104,
                        margin: const EdgeInsets.only(top: 6, bottom: 12),
                        decoration: BoxDecoration(shape: BoxShape.circle, color: p.card),
                        child: CustomPaint(
                          painter: _Dash(p.line),
                          child: Stack(alignment: Alignment.center, children: [
                            SIcon(SIcons.shield, size: 54, color: p.ink),
                            Padding(padding: const EdgeInsets.only(top: 4), child: SIcon(SIcons.lock, size: 20, color: p.ink)),
                          ]),
                        ),
                      ),
                    ),
                    Text('Разрешите доступ, чтобы навести порядок в фото',
                        textAlign: TextAlign.center, style: TextStyle(color: p.ink, fontSize: 20, fontWeight: FontWeight.w800, height: 1.25)),
                    const SizedBox(height: 16),
                    _row(g, SIconsColor.photos, 'Доступ к галерее', 'Чтобы разбирать и чистить фото', () => setState(() => g = !g)),
                    const SizedBox(height: 10),
                    _row(n, SIconsColor.bell, 'Уведомления', 'Напомним разобрать галерею', () => setState(() => n = !n)),
                    const Spacer(),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => setState(() => sheet = true),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
                        child: Row(children: [
                          Container(width: 40, height: 40, alignment: Alignment.center, decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(12)), child: SIcon(SIcons.lock, size: 20, color: p.ink)),
                          const SizedBox(width: 12),
                          Expanded(child: Text('Фото и видео остаются на телефоне и никуда не загружаются', style: TextStyle(color: p.mut, fontSize: 13, height: 1.4))),
                          const SizedBox(width: 12),
                          SIcon(SIcons.chevronRight, size: 18, color: p.mut),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Btn(done ? 'Начать' : 'Продолжить', wide: true, onTap: () {
                      if (done) {
                        widget.onDone?.call();
                      } else {
                        setState(() => g ? n = true : g = true);
                      }
                    }),
                  ]),
                ),
              ),
            ),
          ),
        ),
        if (sheet) ...[
          Positioned.fill(child: GestureDetector(onTap: () => setState(() => sheet = false), child: const ColoredBox(color: Color(0x88000000)))),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(Space.lg, 10, Space.lg, Space.xl),
              decoration: BoxDecoration(color: p.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: p.off, borderRadius: BorderRadius.circular(9)))),
                const SizedBox(height: Space.md),
                Text('Фото остаются у вас', style: TextStyle(color: p.ink, fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: Space.md),
                Text('Приложение работает только на телефоне. Фото и видео никуда не отправляются, без интернета всё работает так же.', style: TextStyle(color: p.mut, fontSize: 14, height: 1.5)),
                const SizedBox(height: Space.md),
                Btn('Понятно', wide: true, kind: BtnKind.secondary, onTap: () => setState(() => sheet = false)),
              ]),
            ),
          ),
        ],
      ]),
    );
  }
}

/// Пунктирное кольцо внутри круга.
class _Dash extends CustomPainter {
  _Dash(this.c);
  final Color c;
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2 - 8, o = size.center(Offset.zero);
    final paint = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const n = 36;
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n;
      canvas.drawArc(Rect.fromCircle(center: o, radius: r), a, math.pi / n, false, paint);
    }
  }

  @override
  bool shouldRepaint(_Dash o) => o.c != c;
}
