// Экран «Задачи и заметки»: задачи с отметками, заметки с поиском, шторка «Списки», пусто.
// Собран из компонентов Студии: list, button, field, bottom-nav, screen-tasks, note-row, header-search, lists-sheet.
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

enum NotesStart { tasks, notes, lists, empty }

class _Task {
  _Task(this.title, {this.done = false, this.call = false});
  final String title;
  bool done;
  final bool call;
}

class _Note {
  const _Note(this.title, this.date, this.list, {this.text, this.locked = false, this.image});
  final String title, date, list;
  final String? text, image;
  final bool locked;
}

const _lists = [('me', 'Личное', SIconsColor.user), ('work', 'Работа', SIconsColor.briefcase), ('des', 'Дизайн', SIconsColor.palette), ('uni', 'Учёба', SIconsColor.graduation), ('tags', 'Теги', SIconsColor.hash), ('del', 'Удалённые', SIconsColor.trash)];

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, this.start = NotesStart.tasks});
  final NotesStart start;
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late int tab = widget.start == NotesStart.notes || widget.start == NotesStart.lists ? 1 : 0;
  late bool sheet = widget.start == NotesStart.lists;
  String list = '', q = '';
  late final tasks = widget.start == NotesStart.empty
      ? <_Task>[]
      : [_Task('Выпустить концепт', done: true), _Task('Перезвонить маме', call: true), _Task('Купить обратные билеты'), _Task('Нарисовать подвесную лампу'), _Task('Купить шпинат'), _Task('Купить хлеб'), _Task('Забрать машину')];
  final notes = <_Note>[
    const _Note('Концепт приложения', 'Сегодня 9:41', 'des', text: 'Спасибо, что посмотрели'),
    const _Note('Работа', 'Сегодня 9:01', 'work', text: 'Презентация для клиента'),
    const _Note('Поездка на выставку', 'Вчера 10:27', 'work', text: 'Билеты и отель'),
    const _Note('Пароли', 'Вторник 13:26', 'me', locked: true),
    const _Note('Мы', 'Понедельник 18:45', 'des', text: 'Проекты: сайт, приложение', image: 'us.'),
    const _Note('Курсовая', '12 декабря', 'uni', text: 'Глава 2, источники'),
  ];

  Future<void> _add(BuildContext context) async {
    final t = tab == 0 ? await askTask(context) : await _askNote(context);
    if (t == null || !mounted) return;
    setState(() => tab == 0 ? tasks.insert(0, _Task(t)) : notes.insert(0, _Note(t, 'Сейчас', list.isEmpty ? 'me' : list)));
  }

  Future<String?> _askNote(BuildContext context) {
    final c = TextEditingController();
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.pal.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(Space.lg, 10, Space.lg, Space.xl + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: ctx.pal.off, borderRadius: BorderRadius.circular(9)))),
          const SizedBox(height: Space.md),
          Text('Новая заметка', style: TextStyle(color: ctx.pal.ink, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: Space.md),
          Field('Название', controller: c, hint: 'Например, идеи'),
          const SizedBox(height: Space.md),
          Btn('Добавить', wide: true, onTap: () {
            final t = c.text.trim();
            if (t.isNotEmpty) Navigator.pop(ctx, t);
          }),
        ]),
      ),
    );
  }

  Widget _task(_Task t) {
    final p = context.pal;
    return GestureDetector(
      onTap: () => setState(() => t.done = !t.done),
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
        child: Row(children: [
          Tick(t.done),
          const SizedBox(width: 10),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: Motion.normal,
              style: TextStyle(color: t.done ? p.mut : p.ink, fontSize: FontSize.body, fontFamily: 'Inter', height: 1.3, decoration: t.done ? TextDecoration.lineThrough : null, decorationColor: p.mut),
              child: Text(t.title),
            ),
          ),
          if (t.call) ...[const SizedBox(width: 8), Tooltip(message: 'Звонок', child: SIcon(SIcons.call, size: 18, color: p.mut))],
        ]),
      ),
    );
  }

  List<Widget> _gap(List<Widget> w) => [for (var i = 0; i < w.length; i++) ...[if (i > 0) const SizedBox(height: Space.sm), w[i]]];

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final name = _lists.where((l) => l.$1 == list).map((l) => l.$2).firstOrNull ?? 'Заметки';
    final qq = q.trim().toLowerCase();
    final shown = notes.where((n) => (list.isEmpty || n.list == list) && (qq.isEmpty || (!n.locked && '${n.title} ${n.text ?? ''}'.toLowerCase().contains(qq)))).toList();
    final body = tab == 0
        ? [
            Top('Задачи', big: true, right: AddBtn('Задача', () => _add(context))),
            const SizedBox(height: Space.md),
            if (tasks.isEmpty) const EmptyState(title: 'Задач пока нет', hint: 'Нажмите «+ Задача» вверху справа, чтобы добавить первую.') else ..._gap([for (final t in tasks) _task(t)]),
          ]
        : [
            HeaderSearch(name, key: ValueKey(list), add: 'Заметка', hint: 'Найти в заметках', onAdd: () => _add(context), onQuery: (v) => setState(() => q = v)),
            const SizedBox(height: Space.md),
            if (shown.isEmpty)
              EmptyState(title: qq.isEmpty ? 'Заметок нет' : 'Ничего не нашлось', hint: qq.isEmpty ? 'Нажмите «+ Заметка» вверху справа.' : 'Попробуйте другое слово.')
            else
              ..._gap([for (final n in shown) NoteRow(n.title, text: n.text, date: n.date, locked: n.locked, image: n.image == null ? null : Text(n.image!), onTap: () {})]),
          ];
    return Container(
      color: p.bg,
      child: Stack(children: [
        Positioned.fill(child: ListView(padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 120), children: body)),
        Positioned(
          left: 0,
          right: 0,
          bottom: 22,
          child: Center(
            child: BottomDock(
              index: sheet ? 2 : tab,
              svgs: const [SIcons.checkCircle, SIcons.file, SIcons.menu],
              tips: const ['Задачи', 'Заметки', 'Списки'],
              onTap: (i) => setState(() {
                if (i == 2) {
                  sheet = true;
                } else {
                  tab = i;
                  sheet = false;
                  q = '';
                }
              }),
            ),
          ),
        ),
        // шторка «Списки» внутри экрана, затемнение под ней закрывает
        if (sheet) ...[
          Positioned.fill(child: GestureDetector(onTap: () => setState(() => sheet = false), child: const ColoredBox(color: Color(0x88000000)))),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ListsSheet(
              selected: list.isEmpty ? 'all' : list,
              items: [
                ListItem('all', 'Все заметки', SIconsColor.folders, notes.length),
                for (final l in _lists) ListItem(l.$1, l.$2, l.$3, notes.where((n) => n.list == l.$1).length),
              ],
              onPick: (id) => setState(() {
                list = id == 'all' ? '' : id;
                tab = 1;
                sheet = false;
                q = '';
              }),
            ),
          ),
        ],
      ]),
    );
  }
}
