// Календарь платежей: месяц сеткой, в дни списаний — значок сервиса и точка статуса; нажатие — подробности снизу. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum PayTone { ink, pink, orange, ok, plan, blue }

enum PayStatus { paid, failed, soon }

class Pay {
  const Pay(this.icon, this.name, this.sum, [this.tone = PayTone.ink]);
  final IconData icon;
  final String name, sum;
  final PayTone tone;
}

const demoPays = {
  3: Pay(Icons.auto_awesome_outlined, 'ИИ-помощник', '20 \$'),
  12: Pay(Icons.sports_basketball_outlined, 'Сервис для дизайна', '12 \$', PayTone.pink),
  15: Pay(Icons.movie_outlined, 'Кино онлайн', '15,49 \$', PayTone.orange),
  16: Pay(Icons.sailing_outlined, 'Генерация картинок', '10 \$'),
  20: Pay(Icons.tv_outlined, 'Телевидение', '9,99 \$'),
  25: Pay(Icons.graphic_eq, 'Музыка', '10,99 \$', PayTone.ok),
  28: Pay(Icons.cloud_outlined, 'Облачное хранилище', '2,99 \$', PayTone.plan),
};

String _word(int n) {
  final a = n % 10, b = n % 100;
  if (a == 1 && b != 11) return 'платёж';
  if (a >= 2 && a <= 4 && (b < 12 || b > 14)) return 'платежа';
  return 'платежей';
}

class PayCalendar extends StatefulWidget {
  /// По умолчанию — декабрь 2026: сегодня 12-е, 1-е число — вторник (start: 1, считая с понедельника = 0).
  const PayCalendar({super.key, this.title = 'Декабрь 2026', this.month = 'декабря', this.today = 12, this.start = 1, this.days = 31, this.total = '81,45 \$', this.pays = demoPays, this.selected, this.onPick});
  final String title, month, total;
  final int today, start, days;
  final Map<int, Pay> pays;
  final int? selected;
  final ValueChanged<int?>? onPick;

  @override
  State<PayCalendar> createState() => _PayCalendarState();
}

class _PayCalendarState extends State<PayCalendar> {
  late int? _sel = widget.selected;

  PayStatus _st(int d) => d < widget.today ? PayStatus.paid : d == widget.today ? PayStatus.failed : PayStatus.soon;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Color tone(PayTone t) => switch (t) { PayTone.ink => p.ink, PayTone.pink => p.pink, PayTone.orange => p.orange, PayTone.ok => p.ok, PayTone.plan => p.plan, PayTone.blue => p.blue };
    Color stc(PayStatus s) => switch (s) { PayStatus.paid => p.ok, PayStatus.failed => p.bad, PayStatus.soon => p.run };
    String stt(PayStatus s) => switch (s) { PayStatus.paid => 'оплачено', PayStatus.failed => 'оплата не прошла', PayStatus.soon => 'скоро списание' };
    Widget status(PayStatus s, {double size = 12.5}) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: stc(s), shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(stt(s), style: TextStyle(fontSize: size, color: p.mut)),
        ]);
    final pays = widget.pays;
    final n = pays.length;
    final next = (pays.keys.where((d) => d > widget.today).toList()..sort()).firstOrNull;
    final wnow = (widget.start + widget.today - 1) % 7;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: LayoutBuilder(builder: (context, c) {
        final narrow = c.maxWidth <= 340;
        final gap = narrow ? 3.0 : 4.0;
        final cell = (c.maxWidth - gap * 6) / 7;
        final cells = <Widget>[
          for (var i = 0; i < 7; i++)
            Container(
              height: narrow ? 24 : 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: i == wnow ? Color.lerp(p.card2, p.ink, .25) : p.card2, borderRadius: BorderRadius.circular(999)),
              child: Text(const ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'][i], style: TextStyle(fontSize: narrow ? 10.5 : 12, fontWeight: FontWeight.w600, letterSpacing: .25, color: i == wnow ? p.ink : p.mut)),
            ),
          for (var i = 0; i < widget.start; i++) const SizedBox(),
          for (var d = 1; d <= widget.days; d++) _Day(
            day: d,
            pay: pays[d],
            today: d == widget.today,
            on: d == _sel,
            narrow: narrow,
            size: cell,
            tone: pays[d] == null ? p.mut : tone(pays[d]!.tone),
            dot: stc(_st(d)),
            onTap: pays[d] == null
                ? null
                : () {
                    setState(() => _sel = _sel == d ? null : d);
                    widget.onPick?.call(_sel);
                  },
          ),
        ];
        final rows = <Widget>[];
        for (var i = 0; i < cells.length; i += 7) {
          final row = cells.sublist(i, (i + 7).clamp(0, cells.length));
          rows.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var j = 0; j < 7; j++) ...[
              if (j > 0) SizedBox(width: gap),
              SizedBox(width: cell, child: j < row.length ? row[j] : null),
            ],
          ]));
          if (i + 7 < cells.length) rows.add(SizedBox(height: gap));
        }

        final Widget info;
        if (n == 0 || _sel == null || pays[_sel] == null) {
          final (String b, String s) = n == 0
              ? ('0 платежей', 'Добавьте подписку, и день списания появится в календаре')
              : (next != null ? 'Ближайшее списание — $next ${widget.month}' : 'В этом месяце списаний больше нет', 'Нажмите на день со значком, чтобы увидеть подробности');
          info = Expanded(
            child: Column(children: [
              Text(b, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.ink)),
              Text(s, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: p.mut)),
            ]),
          );
        } else {
          final pay = pays[_sel]!;
          info = Expanded(
            child: Row(children: [
              Container(width: 38, height: 38, decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(11)), child: Icon(pay.icon, size: 20, color: tone(pay.tone))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(pay.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink)),
                  Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text('$_sel ${widget.month} · ', style: TextStyle(fontSize: 13, color: p.mut)),
                    status(_st(_sel!), size: 13),
                  ]),
                ]),
              ),
              const SizedBox(width: 12),
              Text(pay.sum, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.ink, fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          );
        }

        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(widget.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.ink)),
              const SizedBox(width: 8),
              Expanded(child: Text(n > 0 ? '$n ${_word(n)} · ${widget.total}' : '0 платежей', textAlign: TextAlign.right, style: TextStyle(fontSize: 13, color: p.mut))),
            ]),
          ),
          const SizedBox(height: 14),
          ...rows,
          const SizedBox(height: 14),
          Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
            child: Row(children: [info]),
          ),
          const SizedBox(height: 14),
          if (n > 0)
            Wrap(alignment: WrapAlignment.center, spacing: 14, runSpacing: 4, children: [for (final s in PayStatus.values) status(s)])
          else
            const SizedBox(height: 15),
        ]);
      }),
    );
  }
}

class _Day extends StatefulWidget {
  const _Day({required this.day, required this.pay, required this.today, required this.on, required this.narrow, required this.size, required this.tone, required this.dot, this.onTap});
  final int day;
  final Pay? pay;
  final bool today, on, narrow;
  final double size;
  final Color tone, dot;
  final VoidCallback? onTap;
  @override
  State<_Day> createState() => _DayState();
}

class _DayState extends State<_Day> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = widget.size;
    final pay = widget.pay;
    final day = Container(
      width: s,
      height: s,
      padding: EdgeInsets.only(bottom: s * .12),
      decoration: BoxDecoration(
        color: _hover && pay != null ? Color.lerp(p.card2, p.ink, .15) : p.card2,
        borderRadius: BorderRadius.circular(widget.narrow ? 10 : 14),
        border: widget.on ? Border.all(color: p.ink, width: 2) : null,
      ),
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            if (pay != null) ...[Icon(pay.icon, size: s * .42, color: widget.tone), SizedBox(height: s * .06)],
            Text('${widget.day}', style: TextStyle(fontSize: widget.narrow ? 12 : 14, height: 1, fontWeight: widget.today ? FontWeight.w700 : FontWeight.w500, color: widget.today ? p.ink : p.mut)),
          ]),
        ),
        if (pay != null)
          Positioned(
            right: s * .12 - (widget.on ? 2 : 0),
            top: s * .12 - (widget.on ? 2 : 0),
            child: Container(width: (s * .08).clamp(5, 99), height: (s * .08).clamp(5, 99), decoration: BoxDecoration(color: widget.dot, shape: BoxShape.circle)),
          ),
      ]),
    );
    if (pay == null) return day;
    return Semantics(
      button: true,
      label: '${widget.day}: ${pay.name}',
      child: Tooltip(
        message: pay.name,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: GestureDetector(onTap: widget.onTap, child: day),
        ),
      ),
    );
  }
}
