// Экран «Проверка заказа»: две монеты со стрелкой (меняет местами, щелчок из «Звуков»), строки «название — значение»,
// «Подтвердить» → отправка → «Заказ отправлен» (успех). Нужны tokens.dart, icons.dart, button.dart, sounds.dart.
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';
import 'button.dart';
import 'sounds.dart';

enum OrderReviewStart { normal, busy, done }

class OrderReviewScreen extends StatefulWidget {
  const OrderReviewScreen({super.key, this.start = OrderReviewStart.normal, this.onBack});
  final OrderReviewStart start;
  final VoidCallback? onBack;
  @override
  State<OrderReviewScreen> createState() => _OrderReviewScreenState();
}

class _OrderReviewScreenState extends State<OrderReviewScreen> with TickerProviderStateMixin {
  late OrderReviewStart st = widget.start;
  bool flip = false, anim = false;
  int swaps = 0;
  Timer? tm;
  late final AnimationController enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 760));
  late final AnimationController swap = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  late final AnimationController hero = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));

  @override
  void initState() {
    super.initState();
    if (st == OrderReviewStart.normal) enter.forward();
    if (st == OrderReviewStart.busy) _wait();
    if (st == OrderReviewStart.done) hero.forward();
  }

  @override
  void dispose() {
    tm?.cancel();
    enter.dispose();
    swap.dispose();
    hero.dispose();
    super.dispose();
  }

  void _wait() {
    tm = Timer(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      SSound.play('done');
      setState(() => st = OrderReviewStart.done);
      hero.forward(from: 0);
    });
  }

  // Появление блока: снизу вверх с задержкой (доли от общей длительности)
  Widget _up(double a, Widget child) => AnimatedBuilder(
        animation: enter,
        builder: (c, w) {
          final t = Curves.easeOut.transform(((enter.value - a) / .55).clamp(0.0, 1.0));
          return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 10 * (1 - t)), child: w));
        },
        child: child,
      );

  Widget _coin(Pal p, (String, String, bool) x, double dir) => AnimatedBuilder(
        animation: swap,
        builder: (c, w) {
          final t = anim ? Curves.easeOutCubic.transform(swap.value) : 1.0;
          return ClipRect(child: Transform.translate(offset: Offset(0, dir * (1 - t) * 64), child: w));
        },
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: x.$3 ? p.coinA : p.coinB),
              child: const SIcon(SIcons.hash, size: 18, color: Colors.black),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(x.$1, style: TextStyle(color: p.ink, fontSize: 11.5, fontWeight: FontWeight.w500, height: 1.3)),
                Text(x.$2, style: TextStyle(color: p.mut, fontSize: 11, height: 1.3, fontFeatures: const [FontFeature.tabularFigures()])),
              ]),
            ),
          ]),
        ),
      );

  Widget _row(Pal p, String a, String b) => Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Expanded(child: Text(a, style: TextStyle(color: p.mut, fontSize: 11, height: 1.35))),
        const SizedBox(width: 12),
        Flexible(child: Text(b, textAlign: TextAlign.right, style: TextStyle(color: p.ink, fontSize: 11, fontWeight: FontWeight.w500, height: 1.35, fontFeatures: const [FontFeature.tabularFigures()]))),
      ]);

  Widget _normal(Pal p) {
    const a = ('Atmos', '0,00025 ETH', true), b = ('Ethereum', '0,00025 ETH', false);
    final f = flip ? b : a, t = flip ? a : b;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        SizedBox(
          width: 32,
          height: 32,
          child: Transform.translate(
            offset: const Offset(-6, 0),
            child: IconButton(padding: EdgeInsets.zero, tooltip: 'Назад', onPressed: widget.onBack, icon: SIcon(SIcons.chevronLeft, size: 20, color: p.ink)),
          ),
        ),
        Expanded(child: Text('Проверка заказа', textAlign: TextAlign.center, style: TextStyle(color: p.mut, fontSize: 12))),
        const SizedBox(width: 32),
      ]),
      const SizedBox(height: 30),
      _up(.05, Stack(alignment: Alignment.center, children: [
        Column(children: [_coin(p, f, 1), const SizedBox(height: 2), _coin(p, t, -1)]),
        Positioned(
          left: 20,
          child: GestureDetector(
            onTap: () {
              SSound.play('tick');
              setState(() {
                flip = !flip;
                anim = true;
                swaps++;
              });
              swap.forward(from: 0);
            },
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(shape: BoxShape.circle, color: p.bg),
              child: AnimatedBuilder(
                animation: swap,
                builder: (c, w) => Transform.rotate(angle: math.pi / 2 + (anim ? math.pi * Curves.easeOutCubic.transform(swap.value) : 0), child: w),
                child: Center(child: SIcon(SIcons.arrowRight, size: 16, color: p.ink)),
              ),
            ),
          ),
        ),
      ])),
      const SizedBox(height: 34),
      _up(.18, Column(children: [
        _row(p, 'Получите минимум', '0,0017 USDC'),
        const SizedBox(height: 16),
        _row(p, 'Обмен через', 'Defiswap'),
        const SizedBox(height: 16),
        _row(p, 'Комиссия включена', '0,0017 USDC'),
      ])),
      _up(.22, Container(height: 1, margin: const EdgeInsets.only(top: 22, bottom: 20), color: p.line)),
      _up(.18, Column(children: [
        _row(p, 'Получите минимум', '0 BTC'),
        const SizedBox(height: 16),
        _row(p, 'Обмен через', '5,42 USDT'),
      ])),
      const Spacer(),
      Btn('Подтвердить', wide: true, loading: st == OrderReviewStart.busy, onTap: () {
        if (st == OrderReviewStart.busy) return;
        setState(() => st = OrderReviewStart.busy);
        _wait();
      }),
    ]);
  }

  Widget _done(Pal p) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 84),
        AnimatedBuilder(
          animation: hero,
          builder: (c, w) {
            final t = Curves.easeOutBack.transform((hero.value / .55).clamp(0.0, 1.0));
            return Opacity(opacity: (hero.value / .3).clamp(0.0, 1.0), child: Transform.scale(scale: .4 + .6 * t, child: w));
          },
          child: Center(child: SIcon(SIcons.checkCircle, size: 80, color: p.ok)),
        ),
        const SizedBox(height: 18),
        Text('Заказ отправлен', textAlign: TextAlign.center, style: TextStyle(color: p.ink, fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('Обмен займёт пару минут. Мы сообщим, когда он завершится.', textAlign: TextAlign.center, style: TextStyle(color: p.mut, fontSize: 14, height: 1.5)),
        ),
        const Spacer(),
        Btn('Готово', wide: true, onTap: () {
          setState(() {
            st = OrderReviewStart.normal;
            anim = false;
          });
          enter.forward(from: 0);
        }),
      ]);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ColoredBox(
      color: p.bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: st == OrderReviewStart.done ? _done(p) : _normal(p),
        ),
      ),
    );
  }
}
