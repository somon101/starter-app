// Календарь задач: месяц со стрелками, процент выполненного, в дни задач — значок и точка статуса. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum TaskTone { pink, blue, plan, orange, ok, ink }

class CalTask {
  const CalTask(this.icon, this.name, [this.tone = TaskTone.blue]);
  final IconData icon;
  final String name;
  final TaskTone tone;
}

const _demo = {
  2: CalTask(Icons.edit_outlined, 'Иконки для меню', TaskTone.pink),
  7: CalTask(Icons.code, 'Вёрстка формы', TaskTone.blue),
  13: CalTask(Icons.edit_outlined, 'Макет профиля', TaskTone.plan),
  16: CalTask(Icons.bar_chart, 'Отчёт за неделю', TaskTone.blue),
  22: CalTask(Icons.description_outlined, 'Текст для рассылки', TaskTone.orange),
  26: CalTask(Icons.edit_outlined, 'Баннер', TaskTone.pink),
  29: CalTask(Icons.chat_bubble_outline, 'Созвон с клиентом', TaskTone.orange),
};

/// Пример: те же задачи, сдвинутые по месяцам. m — 1..12.
Map<int, CalTask> demoCalTasks(int y, int m) {
  final days = DateUtils.getDaysInMonth(y, m);
  final shift = ((m - 1) * 3) % 4;
  return {for (final e in _demo.entries) if (e.key - shift > 0 && e.key - shift <= days) e.key - shift: e.value};
}

const _mn = ['Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'];
const _mg = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];

class TaskCalendar extends StatefulWidget {
  TaskCalendar({super.key, DateTime? today, this.tasks = demoCalTasks, this.selected, this.onPick}) : today = today ?? DateTime(2026, 12, 12);
  final DateTime today;
  final Map<int, CalTask> Function(int year, int month) tasks;
  final int? selected;
  final ValueChanged<DateTime?>? onPick;

  @override
  State<TaskCalendar> createState() => _TaskCalendarState();
}

class _TaskCalendarState extends State<TaskCalendar> {
  late int _y = widget.today.year, _m = widget.today.month;
  late int? _sel = widget.selected;
  int _dx = 0;

  void _go(int d) => setState(() {
        _dx = d;
        _m += d;
        if (_m < 1) {
          _m = 12;
          _y--;
        }
        if (_m > 12) {
          _m = 1;
          _y++;
        }
        _sel = null;
      });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    Color tone(TaskTone t) => switch (t) { TaskTone.pink => p.pink, TaskTone.blue => p.blue, TaskTone.plan => p.plan, TaskTone.orange => p.orange, TaskTone.ok => p.ok, TaskTone.ink => p.ink };
    final tk = widget.tasks(_y, _m);
    final days = DateUtils.getDaysInMonth(_y, _m);
    final st = (DateTime(_y, _m, 1).weekday + 6) % 7;
    final prev = DateUtils.getDaysInMonth(_m == 1 ? _y - 1 : _y, _m == 1 ? 12 : _m - 1);
    final t0 = DateUtils.dateOnly(widget.today);
    bool isDone(int d) => !DateTime(_y, _m, d).isAfter(t0);
    final ks = tk.keys.toList();
    final done = ks.where(isDone).length;
    final pc = ks.isEmpty ? 0 : (done / ks.length * 100).round();

    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(-.34, -1),
          end: const Alignment(.34, 1),
          colors: [Color.lerp(p.card2, p.ink, .08)!, p.card],
          stops: const [0, .6],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: p.line),
        boxShadow: [BoxShadow(color: light ? p.ink.withValues(alpha: .12) : p.bg.withValues(alpha: .7), blurRadius: 44, offset: const Offset(0, 20))],
      ),
      child: LayoutBuilder(builder: (context, c) {
        final narrow = c.maxWidth <= 330;
        final gap = narrow ? 3.0 : 4.0;
        final cw = (c.maxWidth - gap * 6) / 7;
        final cells = <Widget>[
          for (var i = 0; i < st; i++) _Cell(day: prev - st + 1 + i, w: cw, narrow: narrow),
          for (var d = 1; d <= days; d++)
            _Cell(
              day: d,
              w: cw,
              narrow: narrow,
              inMonth: true,
              task: tk[d],
              tone: tk[d] == null ? null : tone(tk[d]!.tone),
              dot: isDone(d) ? p.teal : p.run,
              now: DateUtils.isSameDay(DateTime(_y, _m, d), t0),
              on: d == _sel,
              onTap: () {
                setState(() {
                  _dx = 0;
                  _sel = _sel == d ? null : d;
                });
                widget.onPick?.call(_sel == null ? null : DateTime(_y, _m, _sel!));
              },
            ),
        ];
        var k = 1;
        while (cells.length % 7 != 0) {
          cells.add(_Cell(day: k++, w: cw, narrow: narrow));
        }
        final grid = Column(children: [
          Row(children: [
            for (var i = 0; i < 7; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Container(
                width: cw,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.ink.withValues(alpha: .09), borderRadius: BorderRadius.circular(999)),
                child: Text(const ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'][i], style: TextStyle(fontSize: narrow ? 9.5 : 11, fontWeight: FontWeight.w500, color: Color.lerp(p.bg, p.ink, .8))),
              ),
            ],
          ]),
          for (var r = 0; r < cells.length; r += 7) ...[
            SizedBox(height: gap),
            Row(children: [
              for (var j = 0; j < 7; j++) ...[if (j > 0) SizedBox(width: gap), cells[r + j]],
            ]),
          ],
        ]);

        final Widget info;
        TextStyle mut = TextStyle(fontSize: 13, color: p.mut);
        TextStyle ink = TextStyle(fontSize: 13, color: p.ink, fontWeight: FontWeight.w500);
        if (ks.isEmpty) {
          info = Expanded(child: Text.rich(TextSpan(children: [TextSpan(text: '0 задач', style: ink), const TextSpan(text: ' в этом месяце. Добавьте задачу на нужный день')]), textAlign: TextAlign.center, style: mut));
        } else if (_sel != null && tk[_sel] != null) {
          final dn = isDone(_sel!);
          info = Expanded(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tk[_sel]!.name, style: ink.copyWith(fontSize: 14)),
                  const SizedBox(height: 2),
                  Text('$_sel ${_mg[_m - 1]}', style: mut),
                ]),
              ),
              const SizedBox(width: 10),
              Container(width: 6, height: 6, decoration: BoxDecoration(color: dn ? p.teal : p.run, shape: BoxShape.circle)),
              const SizedBox(width: 5),
              Text(dn ? 'выполнено' : 'запланировано', style: mut),
            ]),
          );
        } else if (_sel != null) {
          info = Expanded(child: Text.rich(TextSpan(children: [TextSpan(text: '$_sel ${_mg[_m - 1]}', style: ink), const TextSpan(text: ': задач нет')]), textAlign: TextAlign.center, style: mut));
        } else {
          info = Expanded(child: Text('Выполнено $done из ${ks.length}. Нажмите на день', textAlign: TextAlign.center, style: mut));
        }

        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Text.rich(TextSpan(children: [TextSpan(text: '${_mn[_m - 1]} '), TextSpan(text: '$_y', style: TextStyle(color: p.mut))]), style: TextStyle(fontSize: narrow ? 15 : 19, fontWeight: FontWeight.w500, color: p.ink)),
            SizedBox(width: narrow ? 6 : 8),
            _Nav(icon: Icons.chevron_left, label: 'Назад', size: narrow ? 28 : 32, onTap: () => _go(-1)),
            SizedBox(width: narrow ? 6 : 8),
            _Nav(icon: Icons.chevron_right, label: 'Вперёд', size: narrow ? 28 : 32, onTap: () => _go(1)),
            SizedBox(width: narrow ? 6 : 8),
            // узко подпись «Задачи за месяц» уходит в подсказку, остаётся процент
            Expanded(
              child: Tooltip(
                message: 'Задачи за месяц: выполнено $pc%',
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  if (!narrow) Text('Задачи за месяц', maxLines: 1, softWrap: false, overflow: TextOverflow.fade, style: TextStyle(fontSize: 10.5, color: p.mut, height: 1.1)),
                  Text('$pc%', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: p.ink, height: 1.1, fontFeatures: const [FontFeature.tabularFigures()])),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            key: ValueKey('$_y-$_m'),
            tween: Tween(begin: _dx == 0 ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            builder: (_, v, ch) => Opacity(opacity: v, child: Transform.translate(offset: Offset(_dx * 12 * (1 - v), 0), child: ch)),
            child: grid,
          ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: p.ink.withValues(alpha: .06), borderRadius: BorderRadius.circular(14)),
            child: Row(children: [info]),
          ),
        ]);
      }),
    );
  }
}

class _Nav extends StatelessWidget {
  const _Nav({required this.icon, required this.label, required this.onTap, this.size = 32});
  final IconData icon;
  final String label;
  final double size;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: p.ink.withValues(alpha: .10),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          hoverColor: p.ink.withValues(alpha: .08),
          onTap: onTap,
          child: SizedBox.square(dimension: size, child: Icon(icon, size: size * .56, color: p.ink)),
        ),
      ),
    );
  }
}

class _Cell extends StatefulWidget {
  const _Cell({required this.day, required this.w, required this.narrow, this.inMonth = false, this.task, this.tone, this.dot, this.now = false, this.on = false, this.onTap});
  final int day;
  final double w;
  final bool narrow, inMonth, now, on;
  final CalTask? task;
  final Color? tone, dot;
  final VoidCallback? onTap;
  @override
  State<_Cell> createState() => _CellState();
}

class _CellState extends State<_Cell> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final w = widget.w, h = w / .8;
    final t = widget.task;
    final bg = !widget.inMonth
        ? Colors.transparent
        : p.ink.withValues(alpha: widget.on ? .20 : _hover ? .13 : .07);
    final border = widget.on
        ? Border.all(color: p.ink, width: 1.5)
        : widget.now
            ? Border.all(color: p.ink.withValues(alpha: .45), width: 1.5)
            : null;
    final cell = AnimatedContainer(
      duration: Motion.normal,
      width: w,
      height: h,
      padding: EdgeInsets.only(bottom: h * .14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(widget.narrow ? 8 : 10), border: border),
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            if (t != null) ...[Icon(t.icon, size: h * .3, color: widget.tone), SizedBox(height: h * .08)],
            Text('${widget.day}',
                style: TextStyle(fontSize: widget.narrow ? 12 : 13, height: 1, fontWeight: FontWeight.w500, color: widget.inMonth ? p.ink : Color.lerp(p.bg, p.ink, .25))),
          ]),
        ),
        if (t != null) Positioned(right: w * .1 - (border != null ? 1.5 : 0), top: h * .08 - (border != null ? 1.5 : 0), child: Container(width: 5, height: 5, decoration: BoxDecoration(color: widget.dot, shape: BoxShape.circle))),
      ]),
    );
    if (!widget.inMonth) return cell;
    final tap = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(onTap: widget.onTap, child: cell),
    );
    return Semantics(button: true, label: '${widget.day}${t == null ? '' : ': ${t.name}'}', child: t == null ? tap : Tooltip(message: t.name, child: tap));
  }
}
