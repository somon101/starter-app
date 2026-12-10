// Экран «Задачи»: пример сборки экрана из компонентов Студии.
import 'package:flutter/material.dart';
import 'tokens.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool dark = true;
  bool sound = false;
  int tab = 0;

  static const tasks = [
    ('Отчёт за неделю', 'идёт', Tone.run),
    ('Оплатить хостинг', 'готово', Tone.ok),
    ('Ответить клиенту', 'просрочено', Tone.bad),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        color: p.bg,
        child: Stack(children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 120),
            children: [
              Top('Задачи', big: true, right: AddBtn('Задача', () => toast(context, 'Открылась форма'))),
              for (final t in tasks) ...[
                const SizedBox(height: Space.sm),
                Row2(t.$1, card: true, right: Chip2(t.$2, tone: t.$3)),
              ],
              const Label('Оформление'),
              Group([
                Row2('Тёмная тема', right: Toggle(value: dark, onChanged: (v) => setState(() => dark = v))),
                Row2('Звук нажатий', right: Toggle(value: sound, onChanged: (v) => setState(() => sound = v))),
              ]),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: Center(
              child: BottomDock(
                index: tab,
                onTap: (i) => setState(() => tab = i),
                icons: const [Icons.home_rounded, Icons.bar_chart_rounded, Icons.person_rounded],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
