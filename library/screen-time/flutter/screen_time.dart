// Экранное время: большие часы и минуты, под ними светящаяся полоска по видам приложений. Нужен tokens.dart.
// Нажатие на вид в списке показывает его время и выделяет его часть полоски, второе нажатие снимает выбор. Больше лимита — красным.
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum ScreenTimeState { day, week, lim, empty }

class ScreenTime extends StatefulWidget {
  const ScreenTime({super.key, this.state = ScreenTimeState.day});
  final ScreenTimeState state;
  @override
  State<ScreenTime> createState() => _ScreenTimeState();
}

class _ScreenTimeState extends State<ScreenTime> with TickerProviderStateMixin {
  static const _names = ['Видео', 'Мессенджеры', 'Соцсети', 'Игры', 'Музыка', 'Другое'];
  static const _data = {
    ScreenTimeState.day: ('Экранное время', [96, 74, 52, 21, 18, 15]),
    ScreenTimeState.week: ('В среднем за день', [110, 80, 60, 28, 20, 14]),
    ScreenTimeState.lim: ('Больше лимита на 1 ч 10 мин', [150, 90, 70, 25, 20, 15]),
    ScreenTimeState.empty: ('Сегодня пока 0 минут', [0, 0, 0, 0, 0, 0]),
  };
  int? _pick;
  double _from = 0, _to = 0;
  late final AnimationController _cnt = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  late final AnimationController _grow = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  List<int> get _v => _data[widget.state]!.$2;
  int get _tot => _v.fold(0, (a, b) => a + b);
  double get _shown => _from + (_to - _from) * Curves.easeOutCubic.transform(_cnt.value);

  @override
  void initState() {
    super.initState();
    _count();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _grow.forward();
    });
  }

  void _count() {
    _from = _shown.roundToDouble();
    _to = (_pick == null ? _tot : _v[_pick!]).toDouble();
    _cnt.forward(from: 0);
  }

  @override
  void didUpdateWidget(ScreenTime o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) {
      _pick = null;
      _from = 0;
      _to = 0;
      _cnt.value = 0;
      _count();
      _grow.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _cnt.dispose();
    _grow.dispose();
    super.dispose();
  }

  static String _fm(int m) => m >= 60 ? '${m ~/ 60} ч ${m % 60} мин' : '$m мин';
  static String _p2(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final cols = [p.bad, p.blue, p.cyan, p.plan, p.ok, p.mut];
    final over = widget.state == ScreenTimeState.lim && _pick == null;
    final title = _pick == null ? _data[widget.state]!.$1 : _names[_pick!];
    final v = _v;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: p.line),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .28), blurRadius: 50, offset: const Offset(0, 24))],
          ),
          child: Stack(children: [
            Positioned(
              left: -71,
              top: 9,
              child: IgnorePointer(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 21, sigmaY: 21, tileMode: TileMode.decal),
                  child: Container(width: 190, height: 170, decoration: BoxDecoration(shape: BoxShape.circle, color: p.bad.withValues(alpha: .2))),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                // верх: заголовок, часы и полоска
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: p.card2.withValues(alpha: p.card2.a * .8),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 24, offset: const Offset(0, 10))],
                  ),
                  child: Stack(children: [
                    Positioned(left: 0, right: 0, top: 0, child: Container(height: 1, color: Colors.white.withValues(alpha: .07))),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: AnimatedBuilder(
                        animation: _cnt,
                        builder: (_, __) {
                          final s = _shown.round();
                          final num = TextStyle(fontSize: 42, fontWeight: FontWeight.w600, height: 1, letterSpacing: -.42, fontFeatures: const [FontFeature.tabularFigures()], color: over ? p.bad : p.ink);
                          Widget part(String n, String l) => Column(children: [
                                Text(n, style: num),
                                const SizedBox(height: 5),
                                Text(l, style: TextStyle(fontSize: 13, height: 1.5, color: p.mut)),
                              ]);
                          return Column(children: [
                            SizedBox(
                              height: 20,
                              child: Text(title, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.visible, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 20 / 15, color: over ? p.bad : p.ink)),
                            ),
                            const SizedBox(height: 8),
                            Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                              part(_p2(s ~/ 60), 'часы'),
                              const SizedBox(width: 14),
                              Text(':', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600, height: 1.15, color: p.mut)),
                              const SizedBox(width: 14),
                              part(_p2(s % 60), 'минуты'),
                            ]),
                          ]);
                        },
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 5,
                      child: Container(
                        color: p.mut.withValues(alpha: .18),
                        child: AnimatedBuilder(
                          animation: _grow,
                          builder: (_, __) => LayoutBuilder(builder: (_, c) {
                            final g = const Cubic(.3, .7, .3, 1).transform(_grow.value);
                            final tot = _tot;
                            final free = math.max(0.0, c.maxWidth - 15);
                            return Row(children: [
                              for (var i = 0; i < 6; i++) ...[
                                if (i > 0) const SizedBox(width: 3),
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 200),
                                  opacity: _pick != null && _pick != i ? .2 : 1,
                                  child: Container(
                                    width: tot == 0 ? 0 : free * g * v[i] / tot,
                                    decoration: BoxDecoration(color: cols[i], boxShadow: [BoxShadow(color: cols[i].withValues(alpha: .6), blurRadius: 10, offset: const Offset(0, -2))]),
                                  ),
                                ),
                              ],
                            ]);
                          }),
                        ),
                      ),
                    ),
                  ]),
                ),
                if (_tot > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 14, 10, 0),
                    child: LayoutBuilder(builder: (_, c) {
                      final n = math.max(1, ((c.maxWidth + 8) / 138).floor());
                      final w = (c.maxWidth - 8 * (n - 1)) / n;
                      return Wrap(spacing: 8, runSpacing: 4, children: [
                        for (var i = 0; i < 6; i++)
                          SizedBox(
                            width: w,
                            child: _Legend(
                              name: _names[i],
                              color: cols[i],
                              on: _pick == i,
                              tip: '${_names[i]}: ${_fm(v[i])}',
                              onTap: () => setState(() {
                                _pick = _pick == i ? null : i;
                                _count();
                              }),
                            ),
                          ),
                      ]);
                    }),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 116),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 6),
                      child: Text('Время появится, когда вы откроете приложения', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, height: 1.5, color: p.mut)),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Legend extends StatefulWidget {
  const _Legend({required this.name, required this.color, required this.on, required this.tip, required this.onTap});
  final String name, tip;
  final Color color;
  final bool on;
  final VoidCallback onTap;
  @override
  State<_Legend> createState() => _LegendState();
}

class _LegendState extends State<_Legend> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Tooltip(
      message: widget.tip,
      waitDuration: const Duration(milliseconds: 500),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: _h || widget.on ? p.ink.withValues(alpha: .07) : null),
            child: Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: widget.color, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 10),
              Flexible(child: Text(widget.name, maxLines: 1, softWrap: false, overflow: TextOverflow.fade, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.ink))),
            ]),
          ),
        ),
      ),
    );
  }
}
