// Карточка «Мой день»: фильтр «Все дела / Активные / Готовые», кружки справа (отмеченное уезжает вниз),
// «Добавить дело» со шторкой: название и время тремя лентами. Нужны tokens.dart, icons.dart, button.dart, sounds.dart.
import 'dart:async';
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';
import 'button.dart';
import 'sounds.dart';

class _D {
  _D(this.title, this.time, this.done) : id = _n++;
  static int _n = 1;
  final int id;
  String title, time;
  bool done;
}

class MyDayScreen extends StatefulWidget {
  const MyDayScreen({super.key});
  @override
  State<MyDayScreen> createState() => _MyDayScreenState();
}

class _MyDayScreenState extends State<MyDayScreen> {
  static const rowH = 48.0;
  static const filters = ['Все дела', 'Активные', 'Готовые'];
  int f = 0;
  final mv = <_D>{};
  Timer? rt;
  List<_D> list = [_D('Подготовить бриф по маркетингу', '20:00', false), _D('Домашнее задание', '17:00', false), _D('Вынести мусор', '07:00', true), _D('Постирать', '18:00', false), _D('Покормить собак', '19:00', false), _D('Занятие', '16:00', false)];

  @override
  void dispose() {
    rt?.cancel();
    super.dispose();
  }

  void _toggle(_D x) {
    SSound.play('tick');
    setState(() {
      x.done = !x.done;
      mv.add(x);
    });
    rt?.cancel();
    rt = Timer(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      final moved = {...mv};
      mv.clear();
      final un = list.where((x) => !x.done && !moved.contains(x)).toList();
      final dn = list.where((x) => x.done && !moved.contains(x)).toList();
      for (final x in moved) {
        if (x.done) {
          dn.add(x);
        } else {
          var k = un.indexWhere((y) => y.time.compareTo(x.time) > 0);
          if (k < 0) k = un.length;
          un.insert(k, x);
        }
      }
      setState(() => list = [...un, ...dn]);
    });
  }

  Future<void> _add() async {
    SSound.play('tick');
    final r = await showModalBottomSheet<(String, String)>(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => const _AddSheet());
    if (r == null || !mounted) return;
    final m = r.$2.isEmpty ? '12:00' : r.$2;
    final x = _D(r.$1, m, false);
    setState(() {
      var i = list.indexWhere((y) => !y.done && y.time.compareTo(m) > 0);
      if (i < 0) {
        i = list.indexWhere((y) => y.done);
        if (i < 0) i = list.length;
      }
      list.insert(i, x);
    });
    SSound.play('tick');
  }

  Widget _row(Pal p, _D x, bool last) => Container(
        decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: p.dayLine))),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(children: [
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(x.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: x.done ? p.dayFade : p.ink, fontSize: 13.5, height: 1.2, fontWeight: FontWeight.w500, decoration: x.done ? TextDecoration.lineThrough : null, decorationColor: p.dayFade)),
              const SizedBox(height: 2),
              Text(x.time, style: TextStyle(color: x.done ? p.dayFade : p.dayMut, fontSize: 11)),
            ]),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _toggle(x),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 29,
              height: 29,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: x.done ? p.dayDoneFill : p.codeBox, border: Border.all(color: x.done ? p.dayDone : p.dayRing, width: 1.5)),
              child: x.done ? SIcon(SIcons.check, size: 18, color: p.dayDone) : null,
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final L = list.where((x) => f == 0 || (f == 1 ? !x.done : x.done)).toList();
    return ColoredBox(
      color: p.dayPage,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
          decoration: BoxDecoration(color: p.dayCard, borderRadius: const BorderRadius.vertical(top: Radius.circular(28)), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .09), blurRadius: 36, offset: const Offset(0, 10))]),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Мой день', style: TextStyle(color: p.ink, fontSize: 25, fontWeight: FontWeight.w700, letterSpacing: -.25)),
              Tooltip(
                message: 'Меню',
                child: GestureDetector(
                  onTap: () => SSound.play('tick'),
                  child: Container(width: 30, height: 30, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: p.card, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 8, offset: const Offset(0, 2))]), child: RotatedBox(quarterTurns: 1, child: SIcon(SIcons.more, size: 18, color: p.ink))),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(children: [SIcon(SIcons.calendar, size: 16, color: p.dayMut), const SizedBox(width: 6), Text('Ср, 22 апреля 2026', style: TextStyle(color: p.dayMut, fontSize: 12))]),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  SSound.play('tick');
                  setState(() => f = (f + 1) % 3);
                },
                child: Row(children: [SIcon(SIcons.sort, size: 16, color: p.dayMut), const SizedBox(width: 6), Text(filters[f], style: TextStyle(color: p.dayMut, fontSize: 12))]),
              ),
            ]),
            const SizedBox(height: 18),
            Expanded(
              child: L.isEmpty
                  ? Padding(padding: const EdgeInsets.only(top: 30), child: Align(alignment: Alignment.topCenter, child: Column(mainAxisSize: MainAxisSize.min, children: [Text('0', style: TextStyle(color: p.ink, fontSize: 44)), const SizedBox(height: 4), Text('Дел нет', style: TextStyle(color: p.dayMut))])))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: SizedBox(
                        height: L.length * rowH,
                        child: Stack(children: [
                          for (var i = 0; i < L.length; i++)
                            AnimatedPositioned(key: ValueKey(L[i].id), duration: const Duration(milliseconds: 500), curve: const Cubic(.22, .8, .3, 1), left: 0, right: 0, top: i * rowH, height: rowH, child: _row(p, L[i], i == L.length - 1)),
                        ]),
                      ),
                    ),
            ),
            GestureDetector(
              onTap: _add,
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: Row(mainAxisSize: MainAxisSize.min, children: [SIcon(SIcons.plus, size: 20, color: p.ink), const SizedBox(width: 8), Text('Добавить дело', style: TextStyle(color: p.ink, fontSize: 15))])),
            ),
          ]),
        ),
      ),
    );
  }
}

class _AddSheet extends StatefulWidget {
  const _AddSheet();
  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  final name = TextEditingController();
  static final hs = ['—', for (var i = 0; i < 24; i++) i.toString().padLeft(2, '0')];
  int hi = 0, ti = 0, ui = 0;
  bool err = false;
  final quiet = DateTime.now().add(const Duration(milliseconds: 400));

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Widget _label(Pal p, String t) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(t, style: TextStyle(color: p.mut, fontSize: 13)));

  Widget _wheel(Pal p, List<String> items, int sel, void Function(int) set, {bool dim = false, int flex = 10}) => Expanded(
        flex: flex,
        child: LayoutBuilder(builder: (c, b) {
          final ctrl = PageController(initialPage: sel, viewportFraction: 40 / b.maxWidth);
          return Opacity(
            opacity: dim ? .4 : 1,
            child: Container(
              height: 48,
              decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(Radii.item), border: Border.all(color: p.line)),
              child: Stack(alignment: Alignment.center, children: [
                Container(width: 40, height: 34, decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: p.line), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .07), blurRadius: 8, offset: const Offset(0, 2))])),
                PageView.builder(
                  controller: ctrl,
                  itemCount: items.length,
                  onPageChanged: (i) {
                    set(i);
                    if (DateTime.now().isAfter(quiet)) SSound.play('tick');
                  },
                  itemBuilder: (c, i) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => ctrl.animateToPage(i, duration: const Duration(milliseconds: 250), curve: Curves.easeOutCubic),
                    child: Center(child: Text(items[i], style: TextStyle(color: i == sel ? p.ink : p.mut, fontSize: 16, fontWeight: i == sel ? FontWeight.w800 : FontWeight.w500))),
                  ),
                ),
              ]),
            ),
          );
        }),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(color: p.card, border: Border(top: BorderSide(color: p.line)), borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 12),
              Text('Новое дело', style: TextStyle(color: p.ink, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              _label(p, 'Название'),
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(Radii.item), border: Border.all(color: err ? p.bad : p.line)),
                child: TextField(
                  controller: name,
                  maxLength: 60,
                  style: TextStyle(color: p.ink, fontSize: 16),
                  cursorColor: p.ink,
                  decoration: InputDecoration(border: InputBorder.none, counterText: '', hintText: 'Например, позвонить врачу', hintStyle: TextStyle(color: p.mut), isCollapsed: true, contentPadding: const EdgeInsets.symmetric(vertical: 15)),
                ),
              ),
              const SizedBox(height: 14),
              _label(p, 'Время (можно пустым)'),
              Row(children: [
                _wheel(p, hs, hi, (i) => setState(() => hi = i), flex: 14),
                const SizedBox(width: 6),
                _wheel(p, const ['0', '1', '2', '3', '4', '5'], ti, (i) => setState(() => ti = i), dim: hi <= 0),
                const SizedBox(width: 6),
                _wheel(p, const ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'], ui, (i) => setState(() => ui = i), dim: hi <= 0),
              ]),
              const SizedBox(height: 14),
              Btn('Добавить', wide: true, onTap: () {
                final v = name.text.trim();
                if (v.isEmpty) {
                  setState(() => err = true);
                  return;
                }
                Navigator.pop(context, (v, hi <= 0 ? '' : '${hs[hi]}:$ti$ui'));
              }),
            ]),
          ),
        ),
      ),
    );
  }
}
