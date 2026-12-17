// Экраны «Задачи»: пять экранов, собранных только из компонентов Студии.
// TasksScreen (список, пустой список), DayTasksScreen, TaskScreen, StatsScreen.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum TaskState { run, ok, bad }

const _stName = {TaskState.run: 'идёт', TaskState.ok: 'готово', TaskState.bad: 'просрочено'};
const _stTone = {TaskState.run: Tone.run, TaskState.ok: Tone.ok, TaskState.bad: Tone.bad};
const _navIcons = [Icons.home_rounded, Icons.bar_chart_rounded, Icons.person_rounded];

/// Основа экрана: прокрутка с отступами 16 и плавающее нижнее меню.
class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.children, this.tab, this.onTab, this.bottom});
  final List<Widget> children;
  final int? tab; // null = без нижнего меню
  final ValueChanged<int>? onTab;
  final Widget? bottom; // кнопка, прижатая к низу (вместо меню)

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      color: p.bg,
      child: Stack(children: [
        Positioned.fill(
          child: ListView(
            padding: EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, tab != null ? 120 : (bottom != null ? 96 : Space.xl)),
            children: children,
          ),
        ),
        if (tab != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 22,
            child: Center(child: BottomDock(index: tab!, onTap: onTab ?? (_) {}, icons: _navIcons)),
          ),
        if (bottom != null) Positioned(left: Space.lg, right: Space.lg, bottom: Space.lg, child: bottom!),
      ]),
    );
  }
}

/// Форма «Новая задача» снизу. Возвращает текст или null.
Future<String?> askTask(BuildContext context) {
  final c = TextEditingController();
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.pal.card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(Space.lg, 10, Space.lg, Space.xl + MediaQuery.of(ctx).viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(
          child: Container(width: 40, height: 5, decoration: BoxDecoration(color: ctx.pal.off, borderRadius: BorderRadius.circular(9))),
        ),
        const SizedBox(height: Space.md),
        Text('Новая задача', style: TextStyle(color: ctx.pal.ink, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: Space.md),
        Field('Что нужно сделать', controller: c, hint: 'Например, купить хлеб'),
        const SizedBox(height: Space.md),
        Btn('Добавить', wide: true, onTap: () {
          final t = c.text.trim();
          if (t.isNotEmpty) Navigator.pop(ctx, t);
        }),
      ]),
    ),
  );
}

/// Пусто: ноль и подсказка.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.hint});
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 90, horizontal: 20),
      child: Column(children: [
        Text('0', style: TextStyle(color: p.ink, fontSize: 56, fontWeight: FontWeight.w800, height: 1)),
        const SizedBox(height: Space.md),
        Text(title, style: TextStyle(color: p.ink, fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: Space.sm),
        Text(hint, textAlign: TextAlign.center, style: TextStyle(color: p.mut, fontSize: FontSize.body, height: 1.4)),
      ]),
    );
  }
}

/// Список задач с чипами. tasks: [] — пустое состояние.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, this.tasks, this.settings = true});
  final List<String>? tasks;
  final bool settings;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late final List<(String, TaskState)> tasks = widget.tasks != null
      ? [for (final t in widget.tasks!) (t, TaskState.run)]
      : [('Отчёт за неделю', TaskState.run), ('Оплатить хостинг', TaskState.ok), ('Ответить клиенту', TaskState.bad)];
  bool? dark;
  bool sound = false;
  int tab = 0;

  Future<void> _add(BuildContext context) async {
    final t = await askTask(context);
    if (t == null || !context.mounted) return;
    setState(() => tasks.add((t, TaskState.run)));
    toast(context, 'Задача добавлена');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = dark ?? Theme.of(context).brightness == Brightness.dark;
    return Theme(
      data: studioTheme(isDark ? Brightness.dark : Brightness.light),
      child: Builder(builder: (context) {
        if (tab == 1) return StatsScreen(tab: 1, onTab: (i) => setState(() => tab = i));
        if (tab == 2) return ProfileScreen(onTab: (i) => setState(() => tab = i));
        return ScreenBody(tab: 0, onTab: (i) => setState(() => tab = i), children: [
          Top('Задачи', big: true, right: AddBtn('Задача', () => _add(context))),
          if (tasks.isEmpty)
            const EmptyState(title: 'Задач пока нет', hint: 'Нажмите «+ Задача» вверху справа, чтобы добавить первую.')
          else
            for (var i = 0; i < tasks.length; i++) ...[
              if (i > 0) const SizedBox(height: Space.sm),
              Row2(tasks[i].$1,
                  card: true,
                  right: Chip2(_stName[tasks[i].$2]!, tone: _stTone[tasks[i].$2]!),
                  onTap: () => setState(() => tasks[i] = (tasks[i].$1, TaskState.values[(tasks[i].$2.index + 1) % 3]))),
            ],
          if (widget.settings) ...[
            const Label('Оформление'),
            Group([
              Row2('Тёмная тема', right: Toggle(value: isDark, onChanged: (v) => setState(() => dark = v))),
              Row2('Звук нажатий', right: Toggle(value: sound, onChanged: (v) => setState(() => sound = v))),
            ]),
          ],
        ]);
      }),
    );
  }
}

/// Круглая отметка «сделано».
class Tick extends StatelessWidget {
  const Tick(this.done, {super.key});
  final bool done;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedContainer(
      duration: Motion.normal,
      curve: Motion.curve,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? p.accent : Colors.transparent,
        border: Border.all(color: done ? p.accent : p.mut, width: 2),
      ),
      child: AnimatedScale(
        scale: done ? 1 : .5,
        duration: Motion.normal,
        curve: Motion.curve,
        child: AnimatedOpacity(
          opacity: done ? 1 : 0,
          duration: Motion.normal,
          child: Icon(Icons.check_rounded, size: 15, color: p.onAccent),
        ),
      ),
    );
  }
}

/// Строка с отметкой: зачёркивается, когда сделано.
class TickRow extends StatelessWidget {
  const TickRow(this.title, {super.key, required this.done, required this.onTap});
  final String title;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(children: [
          Tick(done),
          const SizedBox(width: 10),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: Motion.normal,
              style: TextStyle(
                color: done ? p.mut : p.ink,
                fontSize: FontSize.body,
                fontFamily: 'Inter',
                decoration: done ? TextDecoration.lineThrough : null,
                decorationColor: p.mut,
              ),
              child: Text(title),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Полоса прогресса.
class Progress extends StatelessWidget {
  const Progress(this.value, {super.key});
  final double value; // 0..1

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: Container(
        height: 10,
        color: p.off,
        alignment: Alignment.centerLeft,
        child: AnimatedFractionallySizedBox(
          duration: Motion.normal,
          curve: Motion.curve,
          widthFactor: value.clamp(0, 1),
          child: Container(decoration: BoxDecoration(color: p.ok, borderRadius: BorderRadius.circular(9))),
        ),
      ),
    );
  }
}

/// Задачи по дням с отметками и прогрессом.
class DayTasksScreen extends StatefulWidget {
  const DayTasksScreen({super.key});

  @override
  State<DayTasksScreen> createState() => _DayTasksScreenState();
}

class _DayTasksScreenState extends State<DayTasksScreen> {
  final days = <(String, List<(String, bool)>)>[
    ('Сегодня', [('Зарядка', true), ('Купить продукты', false), ('Позвонить маме', false)]),
    ('Завтра', [('Встреча в 10:00', false), ('Сдать отчёт', false)]),
  ];
  int tab = 0;

  Future<void> _add(BuildContext context) async {
    final t = await askTask(context);
    if (t == null || !context.mounted) return;
    setState(() => days[0].$2.add((t, false)));
    toast(context, 'Задача добавлена');
  }

  @override
  Widget build(BuildContext context) {
    if (tab == 1) return StatsScreen(tab: 1, onTab: (i) => setState(() => tab = i));
    if (tab == 2) return ProfileScreen(onTab: (i) => setState(() => tab = i));
    final p = context.pal;
    final all = days.expand((d) => d.$2).toList();
    final done = all.where((x) => x.$2).length;
    return ScreenBody(tab: 0, onTab: (i) => setState(() => tab = i), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 0, 12),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Мой день', style: TextStyle(color: p.ink, fontSize: FontSize.title, fontWeight: FontWeight.w800, letterSpacing: -.5)),
              Text('$done из ${all.length} выполнено', style: TextStyle(color: p.mut, fontSize: FontSize.small)),
            ]),
          ),
          AddBtn('Задача', () => _add(context)),
        ]),
      ),
      Progress(all.isEmpty ? 0 : done / all.length),
      for (var d = 0; d < days.length; d++) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
          child: Row(children: [
            Expanded(child: Text(days[d].$1, style: TextStyle(color: p.mut, fontSize: FontSize.small))),
            Text('${days[d].$2.where((x) => x.$2).length}/${days[d].$2.length}', style: TextStyle(color: p.mut, fontSize: FontSize.small)),
          ]),
        ),
        Group([
          for (var i = 0; i < days[d].$2.length; i++)
            TickRow(days[d].$2[i].$1,
                done: days[d].$2[i].$2,
                onTap: () => setState(() => days[d].$2[i] = (days[d].$2[i].$1, !days[d].$2[i].$2))),
        ]),
      ],
    ]);
  }
}

/// Круглая кнопка-значок (назад, ⋮).
class CircleBtn extends StatelessWidget {
  const CircleBtn(this.icon, this.onTap, {super.key});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.line)),
        child: Icon(icon, size: 20, color: p.ink),
      ),
    );
  }
}

/// Выбор одного из нескольких (пилюли).
class Options extends StatelessWidget {
  const Options({super.key, required this.items, required this.index, required this.onTap});
  final List<String> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [
      for (var i = 0; i < items.length; i++)
        GestureDetector(
          onTap: () => onTap(i),
          child: AnimatedContainer(
            duration: Motion.normal,
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: i == index ? p.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(Radii.pill),
              border: Border.all(color: i == index ? p.accent : p.line),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(items[i],
                  style: TextStyle(color: i == index ? p.onAccent : p.mut, fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
    ]);
  }
}

/// Экран одной задачи.
class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key, this.title = 'Отчёт за неделю'});
  final String title;

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  TaskState st = TaskState.run;
  bool remind = true;
  bool repeat = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ScreenBody(
      bottom: Btn(st == TaskState.ok ? 'Готово' : 'Отметить готовой', wide: true, onTap: () {
        setState(() => st = TaskState.ok);
        toast(context, 'Задача выполнена');
      }),
      children: [
        Row(children: [
          CircleBtn(Icons.chevron_left_rounded, () => toast(context, 'Назад к списку')),
          const Spacer(),
          MoreMenu(items: [
            MenuItem(Icons.edit_outlined, 'Изменить', () => toast(context, 'Изменить')),
            MenuItem(Icons.push_pin_outlined, 'Закрепить', () => toast(context, 'Закреплено')),
            MenuItem(Icons.delete_outline_rounded, 'Удалить', () => toast(context, 'Задача удалена'), danger: true),
          ]),
        ]),
        const SizedBox(height: Space.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(widget.title, style: TextStyle(color: p.ink, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -.5)),
        ),
        const SizedBox(height: Space.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(children: [
            Chip2(_stName[st]!, tone: _stTone[st]!),
            const SizedBox(width: Space.sm),
            Text('до пятницы, 18:00', style: TextStyle(color: p.mut, fontSize: 14)),
          ]),
        ),
        const SizedBox(height: Space.md),
        Options(
          items: const ['Идёт', 'Готово', 'Просрочено'],
          index: st.index,
          onTap: (i) => setState(() => st = TaskState.values[i]),
        ),
        const SizedBox(height: Space.md),
        Group([
          Row2('Напомнить за час', right: Toggle(value: remind, onChanged: (v) => setState(() => remind = v))),
          Row2('Повторять каждую неделю', right: Toggle(value: repeat, onChanged: (v) => setState(() => repeat = v))),
          Row2('Проект',
              right: Text('Работа ›', style: TextStyle(color: p.mut, fontSize: 14)), onTap: () => toast(context, 'Выбор проекта')),
        ]),
        const SizedBox(height: Space.md),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
          child: Text('Собрать цифры по продажам и отправить руководителю. Таблица в общей папке.',
              style: TextStyle(color: p.mut, fontSize: 14, height: 1.5)),
        ),
      ],
    );
  }
}

/// Плитка с числом.
class StatTile extends StatelessWidget {
  const StatTile(this.value, this.label, {super.key, this.onTap});
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(color: p.ink, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -.5)),
          Text(label, style: TextStyle(color: p.mut, fontSize: FontSize.small)),
        ]),
      ),
    );
  }
}

/// Статистика: числа и столбики по дням.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, this.tab = 1, this.onTab});
  final int tab;
  final ValueChanged<int>? onTab;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  static const days = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
  static const vals = [3, 5, 2, 6, 4, 1, 0];
  int day = 3;
  int tab = 1;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final onTab = widget.onTab ?? (i) => setState(() => tab = i);
    if (widget.onTab == null && tab == 0) return TasksScreen(settings: false);
    if (widget.onTab == null && tab == 2) return ProfileScreen(onTab: onTab);
    final max = vals.reduce((a, b) => a > b ? a : b);
    return ScreenBody(tab: 1, onTab: onTab, children: [
      const Top('Статистика', big: true),
      Row(children: [
        Expanded(child: StatTile('21', 'выполнено за неделю', onTap: () => toast(context, '21 задача за неделю'))),
        const SizedBox(width: Space.sm),
        Expanded(child: StatTile('4', 'дня подряд', onTap: () => toast(context, 'Подряд 4 дня'))),
      ]),
      const SizedBox(height: Space.sm),
      Row(children: [
        Expanded(child: StatTile('2', 'в работе', onTap: () => toast(context, '2 задачи в работе'))),
        const SizedBox(width: Space.sm),
        Expanded(child: StatTile('0', 'просрочено', onTap: () => toast(context, 'Просроченных нет'))),
      ]),
      Padding(
        padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
        child: Row(children: [
          Expanded(child: Text('По дням', style: TextStyle(color: p.mut, fontSize: FontSize.small))),
          Text('${days[day]}: ${vals[day]}', style: TextStyle(color: p.mut, fontSize: FontSize.small)),
        ]),
      ),
      Container(
        height: 170,
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => day = i),
                behavior: HitTestBehavior.opaque,
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  AnimatedContainer(
                    duration: Motion.normal,
                    curve: Motion.curve,
                    width: 26,
                    height: vals[i] / max * 104 + 6,
                    decoration: BoxDecoration(color: i == day ? p.accent : p.off, borderRadius: BorderRadius.circular(9)),
                  ),
                  const SizedBox(height: 6),
                  Text(days[i], style: TextStyle(color: p.mut, fontSize: 12)),
                ]),
              ),
            ),
        ]),
      ),
    ]);
  }
}

/// Профиль: третья вкладка нижнего меню.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onTab});
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ScreenBody(tab: 2, onTab: onTab, children: [
      const Top('Профиль', big: true),
      const SizedBox(height: Space.sm),
      Center(
        child: Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: p.card2, border: Border.all(color: p.line)),
          child: Text('А', style: TextStyle(color: p.ink, fontSize: 26, fontWeight: FontWeight.w800)),
        ),
      ),
      const SizedBox(height: Space.sm),
      Center(child: Text('Алия', style: TextStyle(color: p.ink, fontSize: 18, fontWeight: FontWeight.w700))),
      Center(child: Text('21 задача за неделю', style: TextStyle(color: p.mut, fontSize: 14))),
      const SizedBox(height: Space.lg),
      Group([
        Row2('Аккаунт', right: Text('›', style: TextStyle(color: p.mut)), onTap: () => toast(context, 'Аккаунт')),
        Row2('Уведомления', right: Text('›', style: TextStyle(color: p.mut)), onTap: () => toast(context, 'Уведомления')),
      ]),
      const SizedBox(height: Space.md),
      Group([
        GestureDetector(
          onTap: () => toast(context, 'Выход'),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.centerLeft,
            child: Text('Выйти', style: TextStyle(color: p.bad, fontSize: FontSize.body)),
          ),
        ),
      ]),
    ]);
  }
}
