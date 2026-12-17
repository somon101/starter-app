// Экран пополнения: сумма с клавиатуры, счёт меняется нажатием (щелчок), кнопку внизу провести вправо,
// ожидание со свечением, затем карта: сумма докручивается (счёт суммы), успех, «Готово». Звуки из «Звуков».
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

enum TopUpStart { input, wait, done }

const _acc = [('Основной', '4821', 47800), ('Поездки', '9910', 8640), ('Накопления', '1164', 120000)];
String _fmt(int v) => v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key, this.start = TopUpStart.input, this.onBack});
  final TopUpStart start;
  final VoidCallback? onBack;
  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> with TickerProviderStateMixin {
  late String v = widget.start == TopUpStart.input ? '0' : '100';
  int acc = 0;
  late TopUpStart phase = widget.start;
  double drag = 0; // 0..1
  bool dragging = false, flash = false, fin = false;
  double got = 0;
  Offset? tilt; // 0..1 по карте
  final timers = <Timer>[];
  late final AnimationController breath = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);
  late final AnimationController card = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  AnimationController? count;
  int pop = 0;

  @override
  void initState() {
    super.initState();
    if (phase == TopUpStart.wait) {
      drag = 1;
    } else if (phase == TopUpStart.done) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    }
  }

  @override
  void dispose() {
    for (final t in timers) {
      t.cancel();
    }
    breath.dispose();
    card.dispose();
    count?.dispose();
    super.dispose();
  }

  void _later(int ms, VoidCallback f) => timers.add(Timer(Duration(milliseconds: ms), () {
        if (mounted) f();
      }));

  void _key(String k) {
    if (phase != TopUpStart.input) return;
    setState(() {
      if (k == 'del') {
        v = v.length > 1 ? v.substring(0, v.length - 1) : '0';
      } else {
        final n = (v == '0' ? '' : v) + k;
        if (n.replaceFirst(RegExp(r'^0+'), '').length <= 7) v = n.replaceFirst(RegExp(r'^0+(?=\d)'), '');
        if (v.isEmpty) v = '0';
      }
      pop++;
    });
  }

  void _go() {
    setState(() => phase = TopUpStart.wait);
    _later(2300, () => setState(() => flash = true));
    _later(2700, _finish);
  }

  void _finish() {
    setState(() {
      phase = TopUpStart.done;
      flash = false;
    });
    SSound.play('done');
    card.forward(from: 0);
    final amt = int.parse(v);
    count?.dispose();
    count = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..addListener(() => setState(() => got = amt * Curves.easeOutCubic.transform(count!.value)))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) setState(() => fin = true);
      });
    _later(300, () => count!.forward());
    _later(350, () => SSound.play('count'));
  }

  void _reset() {
    for (final t in timers) {
      t.cancel();
    }
    timers.clear();
    setState(() {
      v = '0';
      phase = TopUpStart.input;
      drag = 0;
      fin = false;
      got = 0;
      tilt = null;
    });
  }

  String get _sum => '${_fmt(int.parse(v))} ₽';

  Widget _circ(Pal p, String icon, String tip, VoidCallback? f) => Tooltip(
        message: tip,
        child: GestureDetector(
          onTap: f,
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.line)),
            child: SIcon(icon, size: 20, color: p.ink),
          ),
        ),
      );

  Widget _keys(Pal p) {
    Widget key(String k, Widget child, {bool plain = false}) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _key(k),
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: plain ? null : BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.line)),
            child: child,
          ),
        );
    Widget d(String n, {bool plain = false}) => key(n, Text(n, style: TextStyle(color: plain ? p.mut : p.ink, fontSize: 24, fontWeight: FontWeight.w600)), plain: plain);
    Widget row(List<Widget> c) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (var i = 0; i < c.length; i++) Padding(padding: EdgeInsets.only(left: i == 0 ? 0 : 30), child: c[i])]),
        );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      row([d('1'), d('2'), d('3')]),
      row([d('4'), d('5'), d('6')]),
      row([d('7'), d('8'), d('9')]),
      row([d('00', plain: true), d('0'), key('del', SIcon(SIcons.backspace, size: 24, color: p.mut), plain: true)]),
    ]);
  }

  Widget _swipe(Pal p) => LayoutBuilder(builder: (c, box) {
        final maxX = box.maxWidth - 50 - 4;
        final x = drag * maxX;
        final off = v == '0';
        return Opacity(
          opacity: off ? .5 : 1,
          child: Container(
            height: 56,
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.pill), border: Border.all(color: p.line)),
            clipBehavior: Clip.antiAlias,
            child: Stack(children: [
              AnimatedPositioned(
                duration: dragging ? Duration.zero : const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                left: 0,
                top: 0,
                bottom: 0,
                width: x + 50,
                child: ColoredBox(color: p.brandSoft),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: (1 - drag * 1.2).clamp(0.0, 1.0),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 60, right: 16),
                    child: Center(
                      child: Text(off ? 'Введите сумму' : 'Пополнить на $_sum',
                          maxLines: 1, softWrap: false, style: TextStyle(color: p.mut, fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: dragging ? Duration.zero : const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                left: 4 + x,
                top: 4,
                child: GestureDetector(
                  onHorizontalDragStart: (_) {
                    if (phase == TopUpStart.input && !off) setState(() => dragging = true);
                  },
                  onHorizontalDragUpdate: (e) {
                    if (dragging) setState(() => drag = (drag + e.delta.dx / maxX).clamp(0.0, 1.0));
                  },
                  onHorizontalDragEnd: (_) {
                    if (!dragging) return;
                    setState(() {
                      dragging = false;
                      if (drag >= 1 - 6 / maxX) {
                        drag = 1;
                      } else {
                        drag = 0;
                      }
                    });
                    if (drag == 1) _later(260, _go);
                  },
                  child: Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: drag == 1 ? p.brand : p.accent),
                    child: SIcon(SIcons.arrowRight, size: 20, color: p.onAccent),
                  ),
                ),
              ),
            ]),
          ),
        );
      });

  Widget _input(Pal p) {
    final a = _acc[acc];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        _circ(p, SIcons.chevronLeft, 'Назад', widget.onBack),
        Expanded(child: Text('Пополнение', textAlign: TextAlign.center, style: TextStyle(color: p.ink, fontSize: 16, fontWeight: FontWeight.w700))),
        const SizedBox(width: 40),
      ]),
      const SizedBox(height: 14),
      TweenAnimationBuilder<double>(
        key: ValueKey(pop),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 180),
        builder: (c, t, child) => Transform.scale(scale: 1 + .04 * math.sin(t * math.pi), child: child),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(_sum,
              style: TextStyle(color: v == '0' ? p.off : p.ink, fontSize: v.length > 5 ? 42 : 52, fontWeight: FontWeight.w800, height: 1.05, letterSpacing: -1.5, fontFeatures: const [ui.FontFeature.tabularFigures()]),
              textAlign: TextAlign.center),
        ),
      ),
      const SizedBox(height: 2),
      Text('рубли · без комиссии', textAlign: TextAlign.center, style: TextStyle(color: p.mut, fontSize: 12)),
      const SizedBox(height: 12),
      Center(
        child: Tooltip(
          message: 'Сменить счёт',
          child: GestureDetector(
            onTap: () {
              if (phase != TopUpStart.input) return;
              SSound.play('tick');
              setState(() => acc = (acc + 1) % _acc.length);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (w, an) => SlideTransition(position: Tween(begin: const Offset(0, .6), end: Offset.zero).animate(an), child: FadeTransition(opacity: an, child: w)),
                child: Row(key: ValueKey(acc), mainAxisSize: MainAxisSize.min, children: [
                  Text('${a.$1} •• ${a.$2}', style: TextStyle(color: p.ink, fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  Text('${_fmt(a.$3)} ₽', style: TextStyle(color: p.mut, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(width: 8),
                  SIcon(SIcons.sort, size: 16, color: p.mut),
                ]),
              ),
            ),
          ),
        ),
      ),
      const Spacer(),
      _keys(p),
      const SizedBox(height: 4),
      _swipe(p),
    ]);
  }

  Widget _done(Pal p) {
    final a = _acc[acc], amt = int.parse(v);
    final t = tilt;
    final cardBox = AspectRatio(
      aspectRatio: .68,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: p.line)),
        clipBehavior: Clip.antiAlias,
        child: Stack(clipBehavior: Clip.none, children: [
          if (t != null)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (c, b) => Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: t.dx * b.maxWidth - 80,
                    top: t.dy * b.maxHeight - 80,
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                      child: Container(width: 160, height: 160, decoration: BoxDecoration(shape: BoxShape.circle, color: p.ink.withValues(alpha: .1))),
                    ),
                  ),
                ]),
              ),
            ),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(width: 34, height: 26, decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(6), border: Border.all(color: p.line))),
              const SizedBox(width: 8),
              SIcon(SIcons.wallet, size: 18, color: p.mut),
              const Spacer(),
              Text(a.$1.toUpperCase(), style: TextStyle(color: p.mut, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
            ]),
            const Spacer(),
            Row(children: [
              SIcon(SIcons.card, size: 20, color: p.ink),
              const SizedBox(width: 8),
              Text('Кошелёк', style: TextStyle(color: p.ink, fontSize: 17, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('•• ${a.$2}', style: TextStyle(color: p.mut, fontSize: 13, fontWeight: FontWeight.w600)),
            ]),
          ]),
        ]),
      ),
    );
    final cents = ((got % 1) * 100).round().clamp(0, 99);
    return Column(children: [
      AnimatedBuilder(
        animation: card,
        builder: (c, child) => Opacity(opacity: Curves.easeOut.transform(card.value.clamp(0, .55) / .55), child: Transform.translate(offset: Offset(0, 8 * (1 - card.value)), child: child)),
        child: Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: p.ok.withValues(alpha: .16), borderRadius: BorderRadius.circular(Radii.pill)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SIcon(SIcons.checkCircle, size: 16, color: p.ok),
            const SizedBox(width: 6),
            Text('Пополнено', style: TextStyle(color: p.ok, fontSize: FontSize.small, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      AnimatedBuilder(
        animation: card,
        builder: (c, child) {
          final k = Curves.easeOutCubic.transform(card.value);
          return Opacity(
            opacity: k,
            child: Transform.translate(
              offset: Offset(0, 30 * (1 - k)),
              child: Transform.scale(
                scale: .9 + .1 * k,
                child: ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: 12 * (1 - k), sigmaY: 12 * (1 - k)), child: child),
              ),
            ),
          );
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 330),
          child: MouseRegion(
            onHover: (e) => _tilt(e.localPosition),
            onExit: (_) => setState(() => tilt = null),
            child: GestureDetector(
              onPanUpdate: (e) => _tilt(e.localPosition),
              onPanEnd: (_) => setState(() => tilt = null),
              child: LayoutBuilder(builder: (c, b) {
                _cardSize = Size(b.maxHeight * .68, b.maxHeight);
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  transformAlignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 1 / 900)
                    ..rotateY(t == null ? 0 : (t.dx - .5) * 14 * math.pi / 180)
                    ..rotateX(t == null ? 0 : (.5 - t.dy) * -14 * math.pi / 180),
                  child: cardBox,
                );
              }),
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Text('${_fmt(got.floor())},${cents.toString().padLeft(2, '0')} ₽',
          style: TextStyle(color: p.ink, fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -.7, height: 1.1, fontFeatures: const [ui.FontFeature.tabularFigures()])),
      const SizedBox(height: 14),
      AnimatedOpacity(
        opacity: fin ? 1 : 0,
        duration: const Duration(milliseconds: 400),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.pill), border: Border.all(color: p.line)),
          child: Text.rich(TextSpan(style: TextStyle(color: p.mut, fontSize: 12), children: [
            const TextSpan(text: 'Баланс '),
            TextSpan(text: '${_fmt(a.$3 + amt)},00 ₽', style: TextStyle(color: p.ink)),
          ])),
        ),
      ),
      const Spacer(),
      Opacity(opacity: fin ? 1 : .4, child: Btn('Готово', wide: true, onTap: fin ? _reset : null)),
    ]);
  }

  Size _cardSize = Size.zero;
  void _tilt(Offset o) {
    if (_cardSize.width == 0) return;
    final dx = (o.dx - (context.size!.width - 32 - _cardSize.width) / 2) / _cardSize.width;
    setState(() => tilt = Offset(dx.clamp(0.0, 1.0), (o.dy / _cardSize.height).clamp(0.0, 1.0)));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final wait = phase == TopUpStart.wait;
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(color: p.bg),
      child: LayoutBuilder(builder: (c, box) {
        return Stack(children: [
          // свечение: фиолетовый Студии, как прогресс
          AnimatedBuilder(
            animation: breath,
            builder: (c, _) {
              final h = flash ? 900.0 : 260.0;
              final o = phase == TopUpStart.done ? 0.0 : flash ? .45 : wait ? .35 + .15 * breath.value : 0.0;
              return AnimatedPositioned(
                duration: Duration(milliseconds: flash ? 600 : 1800),
                curve: Curves.easeOutCubic,
                left: box.maxWidth / 2 - 210 * (wait ? 1 + .12 * breath.value : 1),
                width: 420 * (wait ? 1 + .12 * breath.value : 1),
                bottom: flash ? -40 : wait ? -60 : -120,
                height: h,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: o,
                    duration: Duration(milliseconds: phase == TopUpStart.done ? 1200 : 600),
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 60, sigmaY: 60, tileMode: TileMode.decal),
                      child: Container(decoration: BoxDecoration(color: p.brand, borderRadius: BorderRadius.all(Radius.elliptical(210, h / 2)))),
                    ),
                  ),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, 38, Space.lg, 14),
            child: phase == TopUpStart.done
                ? _done(p)
                : TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: wait ? 1 : 0),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (c, k, child) => Opacity(
                      opacity: 1 - .55 * k,
                      child: Transform.scale(scale: 1 - .02 * k, child: ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: 10 * k, sigmaY: 10 * k), child: child)),
                    ),
                    child: _input(p),
                  ),
          ),
          if (wait)
            Positioned(
              left: 0,
              right: 0,
              top: box.maxHeight * .46,
              child: IgnorePointer(
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  FadeTransition(opacity: Tween(begin: 1.0, end: .25).animate(breath), child: Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: p.brand))),
                  const SizedBox(width: 8),
                  Text('ПОПОЛНЯЕМ СЧЁТ', style: TextStyle(color: p.ink, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
                ]),
              ),
            ),
        ]);
      }),
    );
  }
}
