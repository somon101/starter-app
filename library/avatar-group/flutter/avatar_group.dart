// Группа аватаров: капсула с перекрывающимися кружками-инициалами, значок голосовой комнаты и «+N» со стрелкой. Нужен tokens.dart.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum AvaTone { brand, pink, orange, run, teal, blue, indigo, plan, ok, cyan }

class AvaPerson {
  const AvaPerson(this.name, this.from, this.to);
  final String name;
  final AvaTone from, to;
  String get initials => name.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0]).join();
}

const demoPeople = [
  AvaPerson('Амир Саидов', AvaTone.brand, AvaTone.pink),
  AvaPerson('Дилшод Каримов', AvaTone.orange, AvaTone.run),
  AvaPerson('Мадина Рахимова', AvaTone.teal, AvaTone.blue),
  AvaPerson('Фарход Назаров', AvaTone.indigo, AvaTone.plan),
  AvaPerson('Сардор Юсупов', AvaTone.pink, AvaTone.orange),
  AvaPerson('Зарина Алиева', AvaTone.ok, AvaTone.teal),
  AvaPerson('Рустам Шарипов', AvaTone.blue, AvaTone.cyan),
];

String _word(int n) {
  final a = n % 10, b = n % 100;
  if (a == 1 && b != 11) return 'участник';
  if (a >= 2 && a <= 4 && (b < 12 || b > 14)) return 'участника';
  return 'участников';
}

class AvatarGroup extends StatefulWidget {
  const AvatarGroup({super.key, this.people = demoPeople, this.visible = 4, this.open = false, this.onTap});
  final List<AvaPerson> people;
  final int visible;
  final bool open;
  final ValueChanged<AvaPerson>? onTap;

  @override
  State<AvatarGroup> createState() => _AvatarGroupState();
}

class _AvatarGroupState extends State<AvatarGroup> with SingleTickerProviderStateMixin {
  late bool _open = widget.open;
  late final AnimationController _in;

  @override
  void initState() {
    super.initState();
    _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 450), value: 1);
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _open = !_open);
    if (_open) _in.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    Color tone(AvaTone t) => switch (t) {
          AvaTone.brand => p.brand,
          AvaTone.pink => p.pink,
          AvaTone.orange => p.orange,
          AvaTone.run => p.run,
          AvaTone.teal => p.teal,
          AvaTone.blue => p.blue,
          AvaTone.indigo => p.indigo,
          AvaTone.plan => p.plan,
          AvaTone.ok => p.ok,
          AvaTone.cyan => p.cyan,
        };
    final narrow = MediaQuery.sizeOf(context).width <= 420;
    final d = narrow ? 40.0 : 48.0, lap = narrow ? 10.0 : 12.0, step = d - lap;
    final list = widget.people;
    final vis = widget.visible;
    final shown = _open ? list : list.take(vis).toList();
    final rest = list.length - vis;

    return Column(mainAxisSize: MainAxisSize.min, children: [
      LayoutBuilder(builder: (context, c) {
        final moreW = rest > 0 ? 10 + 8 + (_open ? 0 : (narrow ? 26 : 30)) + 4 + 16 : 0.0;
        final maxW = (c.maxWidth.isFinite ? c.maxWidth : 600) - 5 - 14 - 2 - moreW;
        final perRow = math.max(1, ((maxW - d) / step).floor() + 1);
        final rows = <List<int>>[];
        for (var i = 0; i < shown.length; i += perRow) {
          rows.add([for (var j = i; j < math.min(i + perRow, shown.length); j++) j]);
        }
        Widget ava(int i) {
          final a = shown[i];
          final w = _Ava(person: a, size: d, ring: p.card, c1: tone(a.from), c2: tone(a.to), font: narrow ? 13 : 15, onTap: widget.onTap == null ? null : () => widget.onTap!(a));
          if (i < vis) return w;
          return AnimatedBuilder(
            animation: _in,
            builder: (_, ch) {
              final s = ((_in.value * .45 - (i - vis) * .06) / .25).clamp(0.0, 1.0);
              final k = Curves.easeOutBack.transform(s);
              return Opacity(opacity: s, child: Transform.scale(scale: .4 + .6 * k, child: ch));
            },
            child: w,
          );
        }

        return Stack(clipBehavior: Clip.none, children: [
          Container(
            padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: p.line),
              boxShadow: [BoxShadow(color: light ? p.ink.withValues(alpha: .10) : p.bg.withValues(alpha: .7), blurRadius: 26, offset: const Offset(0, 10))],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (var r = 0; r < rows.length; r++) ...[
                  if (r > 0) const SizedBox(height: 6),
                  SizedBox(
                    width: d + (rows[r].length - 1) * step,
                    height: d,
                    // первые кружки лежат сверху: рисуем с конца
                    child: Stack(clipBehavior: Clip.none, children: [
                      for (final i in rows[r].reversed) Positioned(left: (i - rows[r].first) * step, top: 0, child: ava(i)),
                    ]),
                  ),
                ],
              ]),
              if (rest > 0) ...[
                const SizedBox(width: 10),
                Tooltip(
                  message: _open ? 'Свернуть' : 'Показать всех',
                  child: Semantics(
                    button: true,
                    expanded: _open,
                    child: InkWell(
                      onTap: _toggle,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          if (!_open) Text('+$rest', style: TextStyle(fontSize: narrow ? 17 : 20, fontWeight: FontWeight.w500, height: 1, color: p.mut)),
                          if (!_open) const SizedBox(width: 4),
                          AnimatedRotation(turns: _open ? .5 : 0, duration: const Duration(milliseconds: 200), child: Icon(Icons.keyboard_arrow_down, size: 18, color: p.mut)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ],
            ]),
          ),
          Positioned(
            left: -8,
            top: -10,
            child: Tooltip(
              message: 'Голосовая комната',
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: p.ink, shape: BoxShape.circle, border: Border.all(color: p.card, width: 3)),
                child: Icon(Icons.graphic_eq, size: 15, color: p.bg),
              ),
            ),
          ),
        ]);
      }),
      const SizedBox(height: 16),
      Text(list.isEmpty ? '0 участников. Пригласите кого-нибудь в комнату' : '${list.length} ${_word(list.length)} в комнате', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: p.mut)),
    ]);
  }
}

class _Ava extends StatefulWidget {
  const _Ava({required this.person, required this.size, required this.ring, required this.c1, required this.c2, required this.font, this.onTap});
  final AvaPerson person;
  final double size, font;
  final Color ring, c1, c2;
  final VoidCallback? onTap;
  @override
  State<_Ava> createState() => _AvaState();
}

class _AvaState extends State<_Ava> {
  bool _up = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Tooltip(
      message: widget.person.name,
      preferBelow: false,
      verticalOffset: widget.size / 2 + 12,
      waitDuration: Duration.zero,
      decoration: BoxDecoration(color: p.ink, borderRadius: BorderRadius.circular(8)),
      textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: p.bg),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _up = true),
        onExit: (_) => setState(() => _up = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedSlide(
            offset: Offset(0, _up ? -4 / widget.size : 0),
            duration: const Duration(milliseconds: 150),
            child: Container(
              width: widget.size,
              height: widget.size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: widget.ring, width: 3),
                gradient: LinearGradient(begin: const Alignment(-.64, -.77), end: const Alignment(.64, .77), colors: [widget.c1, widget.c2]),
              ),
              child: Text(widget.person.initials, style: TextStyle(fontSize: widget.font, fontWeight: FontWeight.w600, height: 1, color: Colors.white)),
            ),
          ),
        ),
      ),
    );
  }
}
