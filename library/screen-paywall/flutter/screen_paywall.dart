// Экран подписки: шапка с логотипом и «Закрыть», карусель возможностей с точками (листается сама и пальцем),
// три тарифа (выбранный с рамкой и галочкой), «Оформить за …», внизу «Восстановить», «Промокод» (шторка с полем), «Условия».
import 'dart:async';
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

enum PaywallStart { year, lifetime, done }

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key, this.start = PaywallStart.year, this.onClose});
  final PaywallStart start;
  final VoidCallback? onClose;
  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

const _slides = [
  (SIconsColor.bell, 'Напомним о каждой цели', 'Напомним в нужный момент, чтобы вы не сбились с пути.'),
  (SIconsColor.target, 'Цели без ограничений', 'Ставьте сколько угодно целей и делите их на шаги.'),
  (SIconsColor.chart, 'Подробная статистика', 'Смотрите, как растёт прогресс по неделям и месяцам.'),
  (SIconsColor.sparkles, 'Умные подсказки', 'Подскажем, какой шаг сделать сегодня.'),
  (SIconsColor.star, 'Темы и значки', 'Оформите цели так, как нравится вам.'),
  (SIconsColor.gift, 'Новое — первыми', 'Новые возможности приходят к вам раньше всех.'),
];

// id, название, подпись, цена, чип, тон чипа, под ценой
const _plans = [
  ('w', 'Неделя', 'Чтобы попробовать', '249 ₽', '', Tone.ok, 'в неделю'),
  ('y', 'Год', '166 ₽ в месяц', '1 990 ₽', '−85%', Tone.ok, 'в год'),
  ('l', 'Навсегда', 'Без подписки', '5 990 ₽', 'Один раз', Tone.run, ''),
];

class _PaywallScreenState extends State<PaywallScreen> {
  late String plan = widget.start == PaywallStart.lifetime ? 'l' : 'y';
  late bool done = widget.start == PaywallStart.done;
  bool sheet = false;
  int slide = 0;
  final pages = PageController();
  final code = TextEditingController();
  Timer? auto;

  @override
  void initState() {
    super.initState();
    auto = Timer.periodic(const Duration(milliseconds: 3500), (_) {
      if (sheet || done || !pages.hasClients) return;
      pages.animateToPage((slide + 1) % _slides.length, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
    });
  }

  @override
  void dispose() {
    auto?.cancel();
    pages.dispose();
    code.dispose();
    super.dispose();
  }

  get _p => _plans.firstWhere((x) => x.$1 == plan);

  Widget _header(Pal p, String sub) => Row(children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: p.line)),
          child: SIcon(SIconsColor.target, size: 24),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text('Цели PRO', style: TextStyle(color: p.ink, fontSize: 16, fontWeight: FontWeight.w700, height: 1.25)),
            Text(sub, style: TextStyle(color: p.mut, fontSize: 13, height: 1.25)),
          ]),
        ),
        Tooltip(
          message: 'Закрыть',
          child: GestureDetector(
            onTap: () => widget.onClose != null ? widget.onClose!() : toast(context, done ? 'Закрыто' : 'Закрыто без покупки'),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.line)),
              child: SIcon(SIcons.close, size: 20, color: p.ink),
            ),
          ),
        ),
      ]);

  Widget _hero(Pal p, String icon, double box, double size) => Container(
        width: box,
        height: box,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: p.card),
        child: SIcon(icon, size: size),
      );

  Widget _plan(Pal p, (String, String, String, String, String, Tone, String) x) {
    final on = x.$1 == plan;
    return GestureDetector(
      onTap: () => setState(() => plan = x.$1),
      child: AnimatedContainer(
        duration: Motion.normal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: on ? p.brandSoft : p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: on ? p.brand : p.line, width: on ? 1.5 : 1),
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Wrap(spacing: 8, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(x.$2, style: TextStyle(color: p.ink, fontSize: 15, fontWeight: FontWeight.w700, height: 1.3)),
                if (x.$5.isNotEmpty) _chip(p, x.$5, x.$6),
              ]),
              const SizedBox(height: 2),
              Text(x.$3, style: TextStyle(color: p.mut, fontSize: 13, fontWeight: FontWeight.w500, height: 1.3)),
            ]),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
            Text(x.$4, style: TextStyle(color: p.ink, fontSize: 15, fontWeight: FontWeight.w700, height: 1.3, fontFeatures: const [FontFeature.tabularFigures()])),
            if (x.$7.isNotEmpty) Text(x.$7, style: TextStyle(color: p.mut, fontSize: 12, fontWeight: FontWeight.w500, height: 1.3)),
          ]),
          const SizedBox(width: 12),
          AnimatedContainer(
            duration: Motion.normal,
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? p.brand : Colors.transparent,
              border: Border.all(color: on ? p.brand : p.off, width: 1.6),
            ),
            child: on ? SIcon(SIcons.check, size: 14, color: p.card) : null,
          ),
        ]),
      ),
    );
  }

  // чип как «Чип состояния», только ниже: стоит в строке с названием
  Widget _chip(Pal p, String t, Tone tone) {
    final c = tone == Tone.run ? p.run : p.ok;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: c.withValues(alpha: .16), borderRadius: BorderRadius.circular(Radii.pill)),
      child: Text(t, style: TextStyle(color: c, fontSize: 11.5, fontWeight: FontWeight.w700)),
    );
  }

  Widget _link(Pal p, String t, VoidCallback f) => GestureDetector(
        onTap: f,
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4), child: Text(t, style: TextStyle(color: p.mut, fontSize: 13, fontWeight: FontWeight.w500))),
      );

  Widget _main(Pal p) {
    final pl = _p;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _header(p, 'Все возможности'),
      const SizedBox(height: 8),
      SizedBox(
        height: 154,
        child: PageView(
          controller: pages,
          onPageChanged: (i) => setState(() => slide = i),
          children: [
            for (final s in _slides)
              Column(children: [
                const SizedBox(height: 4),
                _hero(p, s.$1, 68, 36),
                const SizedBox(height: 8),
                Text(s.$2, textAlign: TextAlign.center, style: TextStyle(color: p.ink, fontSize: 20, fontWeight: FontWeight.w800, height: 1.25)),
                const SizedBox(height: 4),
                Text(s.$3, textAlign: TextAlign.center, maxLines: 2, style: TextStyle(color: p.mut, fontSize: 14, height: 1.4)),
              ]),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < _slides.length; i++)
            GestureDetector(
              onTap: () => pages.animateToPage(i, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic),
              child: AnimatedContainer(
                duration: Motion.normal,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == slide ? 20 : 7,
                height: 7,
                decoration: BoxDecoration(color: i == slide ? p.ink : p.off, borderRadius: BorderRadius.circular(99)),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 8),
      for (final x in _plans) ...[_plan(p, x), const SizedBox(height: 8)],
      const Spacer(),
      Btn('Оформить за ${pl.$4}', wide: true, onTap: () => setState(() => done = true)),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _link(p, 'Восстановить', () => toast(context, 'Покупок не найдено')),
        Text(' · ', style: TextStyle(color: p.mut, fontSize: 13)),
        _link(p, 'Промокод', () => setState(() => sheet = true)),
        Text(' · ', style: TextStyle(color: p.mut, fontSize: 13)),
        _link(p, 'Условия', () => toast(context, 'Откроются условия')),
      ]),
    ]);
  }

  Widget _done(Pal p) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _header(p, 'Подписка включена'),
        const SizedBox(height: 70),
        Center(child: _hero(p, SIconsColor.checkCircle, 96, 48)),
        const SizedBox(height: 8),
        Text('PRO включён', textAlign: TextAlign.center, style: TextStyle(color: p.ink, fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text('Тариф «${_p.$2}» оформлен. Все возможности уже доступны.', textAlign: TextAlign.center, style: TextStyle(color: p.mut, fontSize: 14, height: 1.5)),
        const Spacer(),
        Btn('Продолжить', wide: true, onTap: () => widget.onClose != null ? widget.onClose!() : toast(context, 'Закрыто')),
      ]);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    OutlineInputBorder border(Color c) => OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.item), borderSide: BorderSide(color: c));
    return Container(
      color: p.bg,
      child: Stack(children: [
        Positioned.fill(
          child: LayoutBuilder(
            builder: (c, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Space.lg, 38, Space.lg, Space.md),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: (box.maxHeight - 50).clamp(0, double.infinity)),
                child: IntrinsicHeight(child: done ? _done(p) : _main(p)),
              ),
            ),
          ),
        ),
        if (sheet && !done) ...[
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
                Text('Промокод', style: TextStyle(color: p.ink, fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: Space.md),
                Text('Введите код, скидка применится к выбранному тарифу.', style: TextStyle(color: p.mut, fontSize: 14, height: 1.5)),
                const SizedBox(height: Space.md),
                TextField(
                  controller: code,
                  autofocus: true,
                  style: TextStyle(color: p.ink, fontSize: 16),
                  cursorColor: p.ink,
                  decoration: InputDecoration(
                    hintText: 'Например, GOAL2027',
                    hintStyle: TextStyle(color: p.mut),
                    filled: true,
                    fillColor: p.card2,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                    enabledBorder: border(p.line),
                    focusedBorder: border(p.accent),
                  ),
                ),
                const SizedBox(height: Space.md),
                Btn('Применить', wide: true, onTap: () {
                  final ok = code.text.trim().isNotEmpty;
                  setState(() => sheet = false);
                  toast(context, ok ? 'Промокод применён' : 'Введите промокод');
                }),
              ]),
            ),
          ),
        ],
      ]),
    );
  }
}
