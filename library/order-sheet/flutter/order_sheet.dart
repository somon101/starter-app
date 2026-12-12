// Заказ оформлен: значок-печать, заголовок, таблица деталей и одна главная кнопка. Нужен tokens.dart.
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum OrderKind { ok, wait, bad }

class OrderSheet extends StatefulWidget {
  const OrderSheet({super.key, this.kind = OrderKind.ok, required this.title, required this.rows, required this.action, this.note, this.onAction});
  final OrderKind kind;
  final String title;
  final List<(String, String)> rows;
  final String action;
  /// Короткий отклик на кнопке после нажатия (для примера).
  final String? note;
  final VoidCallback? onAction;

  factory OrderSheet.demo({Key? key, OrderKind kind = OrderKind.ok, bool long = false}) {
    if (long) {
      return OrderSheet(key: key, title: 'Заказ на оборудование для офиса успешно оформлен', rows: const [
        ('Номер заказа', '57625869-ДС-2024-0001'),
        ('Способ оплаты', 'Банковский перевод по счёту организации'),
        ('Дата и время', '01.02.2024 23:46'),
        ('Сумма', '1 294 500 \$'),
      ], action: 'Перейти в личный аккаунт', note: 'Открывается личный кабинет');
    }
    return switch (kind) {
      OrderKind.ok => OrderSheet(key: key, title: 'Заказ успешно оформлен', rows: const [
          ('Номер заказа', '57625869'),
          ('Способ оплаты', 'Apple Pay'),
          ('Дата и время', '01.02.2024 23:46'),
          ('Сумма', '129 \$'),
        ], action: 'Перейти в аккаунт', note: 'Открывается личный кабинет'),
      OrderKind.wait => OrderSheet(key: key, kind: kind, title: 'Заказ ожидает оплаты', rows: const [
          ('Номер заказа', '57625870'),
          ('Способ оплаты', 'Карта •• 4242'),
          ('Дата и время', '01.02.2024 23:48'),
          ('Сумма', '129 \$'),
        ], action: 'Оплатить', note: 'Открывается оплата'),
      OrderKind.bad => OrderSheet(key: key, kind: kind, title: 'Не удалось оформить заказ', rows: const [
          ('Номер заказа', '57625871'),
          ('Способ оплаты', 'Apple Pay'),
          ('Причина', 'Недостаточно средств'),
          ('Сумма', '129 \$'),
        ], action: 'Попробовать снова', note: 'Повторная попытка'),
    };
  }

  @override
  State<OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<OrderSheet> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 750))..forward();
  String? _msg;
  Timer? _t;

  @override
  void didUpdateWidget(OrderSheet old) {
    super.didUpdateWidget(old);
    if (old.kind != widget.kind) _in.forward(from: 0);
  }

  @override
  void dispose() {
    _t?.cancel();
    _in.dispose();
    super.dispose();
  }

  void _tap() {
    if (widget.onAction != null) return widget.onAction!();
    if (widget.note == null) return;
    setState(() => _msg = widget.note);
    _t?.cancel();
    _t = Timer(const Duration(milliseconds: 1400), () => mounted ? setState(() => _msg = null) : null);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final c = switch (widget.kind) { OrderKind.ok => p.ok, OrderKind.wait => p.run, OrderKind.bad => p.bad };
    return Container(
      constraints: const BoxConstraints(maxWidth: 380),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: p.line),
        boxShadow: [BoxShadow(color: light ? p.ink.withValues(alpha: .12) : p.bg.withValues(alpha: .7), blurRadius: 40, offset: const Offset(0, 18))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 44, height: 4, decoration: BoxDecoration(color: p.ink.withValues(alpha: .14), borderRadius: BorderRadius.circular(9))),
        const SizedBox(height: 24),
        AnimatedBuilder(
          animation: _in,
          builder: (_, __) {
            final pop = Curves.easeOutBack.transform((_in.value / .66).clamp(0, 1));
            final draw = Curves.easeOut.transform(((_in.value - .33) / .6).clamp(0, 1));
            return Opacity(
              opacity: (_in.value / .4).clamp(0, 1),
              child: Transform.rotate(
                angle: (1 - pop) * -20 * math.pi / 180,
                child: Transform.scale(
                  scale: .5 + .5 * pop,
                  child: CustomPaint(size: const Size.square(64), painter: _Badge(kind: widget.kind, color: c, fill: Color.lerp(c, p.card, .66)!, t: draw)),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(widget.title, textAlign: TextAlign.center, style: TextStyle(fontSize: 21, height: 1.25, fontWeight: FontWeight.w600, letterSpacing: -.2, color: p.ink)),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(20), border: Border.all(color: p.line)),
          child: Column(children: [
            for (var i = 0; i < widget.rows.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(border: i == widget.rows.length - 1 ? null : Border(bottom: BorderSide(color: p.line))),
                child: _Line(label: widget.rows[i].$1, value: widget.rows[i].$2),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: Material(
            color: p.accent,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: _tap,
              child: Center(child: Text(_msg ?? widget.action, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.onAccent))),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Badge extends CustomPainter {
  _Badge({required this.kind, required this.color, required this.fill, required this.t});
  final OrderKind kind;
  final Color color, fill;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    final sh = Path();
    for (var i = 0; i < 48; i++) {
      final a = i / 48 * math.pi * 2, r = 26 + 3.2 * math.cos(a * 8);
      final pt = Offset(32 + r * math.cos(a), 32 + r * math.sin(a));
      i == 0 ? sh.moveTo(pt.dx, pt.dy) : sh.lineTo(pt.dx, pt.dy);
    }
    sh.close();
    canvas.drawPath(sh, Paint()..color = fill);
    final mk = Path();
    switch (kind) {
      case OrderKind.ok:
        mk..moveTo(22, 33)..lineTo(29, 40)..lineTo(42, 25);
      case OrderKind.wait:
        mk..moveTo(32, 20)..lineTo(32, 33)..lineTo(40, 38);
      case OrderKind.bad:
        mk..moveTo(24, 24)..lineTo(40, 40)..moveTo(40, 24)..lineTo(24, 40);
    }
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // штрих рисуется, как в CSS (stroke-dasharray 40, у каждой линии свой)
    for (final m in mk.computeMetrics()) {
      if (t > 0) canvas.drawPath(m.extractPath(0, math.min(40 * t, m.length)), pen);
    }
  }

  @override
  bool shouldRepaint(_Badge o) => o.t != t || o.color != color || o.kind != kind || o.fill != fill;
}

/// Строка таблицы: подпись слева, значение справа; не влезает в строку — значение переносится вниз, вправо.
class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ls = TextStyle(fontSize: 13.5, color: p.mut);
    final vs = TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500, color: p.ink, fontFeatures: const [FontFeature.tabularFigures()]);
    return LayoutBuilder(builder: (context, c) {
      double w(String t, TextStyle st) {
        final tp = TextPainter(text: TextSpan(text: t, style: DefaultTextStyle.of(context).style.merge(st)), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout();
        return tp.width;
      }
      final fits = w(label, ls) + 16 + w(value, vs) <= c.maxWidth;
      if (fits) {
        return Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text(label, style: ls),
          const Spacer(),
          Text(value, style: vs),
        ]);
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(label, style: ls),
        const SizedBox(height: 6),
        Text(value, textAlign: TextAlign.right, style: vs),
      ]);
    });
  }
}
