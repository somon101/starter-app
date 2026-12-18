// Экран «План дня»: день недели и дата (по нажатию — календарь месяцами), неделя полосой (страницы по 7 дней, с понедельника),
// дела со значками. Нажатие — готово (дело уезжает вниз, невыполненные сверху), удержание или «…» — правка, «+» — новое дело.
// Шторка дела: значок из 23, название, время тремя полосами (часы, десятки минут, единицы). Звуки из «Звуков»: щелчок.
// Нужны tokens.dart, icons.dart, button.dart, sounds.dart.
import 'dart:async';
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';
import 'button.dart';
import 'sounds.dart';

final DateTime _today = DateTime.utc(2024, 12, 9);
const _wdS = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
const _wdU = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];
const _mG = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
const _mS = ['янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'];
const _mC = ['Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн', 'Июл', 'Авг', 'Сен', 'Окт', 'Ноя', 'Дек'];
const _icons = ['box', 'asterisk', 'sun', 'moon', 'event', 'habit', 'cart', 'cup', 'home', 'gift', 'car', 'call', 'briefcase', 'graduation', 'wallet', 'bell', 'star', 'laptop', 'flame', 'leaf', 'target', 'video', 'ball'];
const _planNames = ['box', 'asterisk', 'sun', 'moon', 'event', 'habit'];
String _nm(String n) => _planNames.contains(n) ? 'plan-$n' : n;
int _wd(DateTime d) => (d.weekday % 7 + 10) % 7; // 0 = пн; 9 декабря 2024 — «пт», как на картинке
String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

class _Task {
  _Task(this.icon, this.title, this.time, {this.st = 0}) : id = _uid++;
  static int _uid = 1;
  final int id;
  String icon, title, time;
  int st; // 0 — не сделано, 1 — привычка (бледная), 2 — готово
}

Map<String, List<_Task>> _seed() {
  _Task t(String i, String n, [String tm = '', int st = 0]) => _Task(i, n, tm, st: st);
  final fri = [t('asterisk', '20-летие Дарьи'), t('sun', 'Подъём', '09:00'), t('event', 'Дизайн-ревью', '10:00'), t('event', 'Стрижка с Винсентом', '13:00'), t('box', 'Сварить пасту'), t('habit', 'Отжимания ×100', '', 1), t('moon', 'Отбой', '21:00')];
  final byOff = <int, List<_Task>>{
    4: fri,
    0: [t('sun', 'Подъём', '08:30'), t('event', 'Планёрка', '11:00'), t('box', 'Написать отчёт')],
    1: [t('box', 'Сходить в магазин')],
    2: [],
    3: [t('event', 'Звонок с мамой', '19:00'), t('moon', 'Отбой', '22:00')],
    5: [t('laptop', 'Разобрать почту'), t('sun', 'Подъём', '07:30'), t('cup', 'Кофе с Анной', '08:15'), t('cart', 'Купить продукты', '10:00'), t('car', 'Заехать на мойку', '11:30'), t('briefcase', 'Закончить отчёт', '13:00'), t('call', 'Позвонить маме', '15:00'), t('graduation', 'Урок английского', '16:30'), t('gift', 'Подарок для Дарьи', '17:45'), t('ball', 'Футбол', '19:00'), t('wallet', 'Оплатить счета', '20:00'), t('moon', 'Отбой', '22:30')],
    6: [t('box', 'Уборка')],
  };
  return {for (final e in byOff.entries) _iso(DateTime.utc(2024, 12, 5 + e.key)): e.value};
}

class DayPlanScreen extends StatefulWidget {
  const DayPlanScreen({super.key});
  @override
  State<DayPlanScreen> createState() => _DayPlanScreenState();
}

class _DayPlanScreenState extends State<DayPlanScreen> with SingleTickerProviderStateMixin {
  static const rowH = 51.0;
  DateTime date = _today;
  final list = _seed();
  final mv = <_Task>{};
  late final DateTime w0 = _today.subtract(Duration(days: _wd(_today) + 196));
  late final PageController weeks = PageController(initialPage: _weekPage(date));
  final scroll = ScrollController();
  final off = ValueNotifier<double>(0);
  late final AnimationController snap = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  Timer? settleT, snapT;
  double last = 0;
  int lastRow = 0;
  DateTime quiet = DateTime.now().add(const Duration(milliseconds: 300));
  double hdrH = 170;

  int _weekPage(DateTime d) => (d.difference(w0).inDays ~/ 7).clamp(0, 56);
  List<_Task> get cur => list.putIfAbsent(_iso(date), () => []);
  void _tick() {
    if (DateTime.now().isAfter(quiet)) SSound.play('tick');
  }

  @override
  void dispose() {
    settleT?.cancel();
    snapT?.cancel();
    weeks.dispose();
    scroll.dispose();
    snap.dispose();
    off.dispose();
    super.dispose();
  }

  void _setDate(DateTime d, {bool jump = true}) {
    SSound.play('tick');
    setState(() => date = d);
    if (jump && weeks.hasClients) weeks.animateToPage(_weekPage(d), duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    off.value = 0;
  }

  // ----- сортировка после отметки -----
  void _toggle(_Task x) {
    SSound.play('tick');
    setState(() {
      x.st = x.st == 2 ? 0 : 2;
      mv.add(x);
    });
    settleT?.cancel();
    settleT = Timer(const Duration(milliseconds: 300), () {
      if (mounted) _settle();
    });
  }

  void _put(List<_Task> l, _Task x) {
    if (x.time.isEmpty) {
      var k = -1;
      for (var j = 0; j < l.length; j++) {
        if (l[j].time.isEmpty) k = j;
      }
      l.insert(k + 1, x);
    } else {
      var k = l.indexWhere((y) => y.time.isNotEmpty && y.time.compareTo(x.time) > 0);
      if (k < 0) k = l.length;
      l.insert(k, x);
    }
  }

  void _settle() {
    final l = cur;
    final moved = {...mv};
    mv.clear();
    final un = l.where((y) => y.st != 2 && !moved.contains(y)).toList();
    final dn = l.where((y) => y.st == 2 && !moved.contains(y)).toList();
    for (final y in moved) {
      if (!l.contains(y)) continue;
      if (y.st == 2) {
        dn.add(y);
      } else {
        _put(un, y);
      }
    }
    setState(() => l
      ..clear()
      ..addAll([...un, ...dn]));
  }

  // ----- шапка едет за прокруткой -----
  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    final y = n.metrics.pixels;
    if (n is ScrollUpdateNotification) {
      snap.stop();
      final sp = (y / 51).floor();
      if (sp != lastRow) {
        lastRow = sp;
        _tick();
      }
      off.value = y <= 0 ? 0 : (off.value + y - last).clamp(0.0, hdrH);
      last = y;
      snapT?.cancel();
      snapT = Timer(const Duration(milliseconds: 120), _snapHdr);
    } else if (n is ScrollEndNotification) {
      last = y;
      snapT?.cancel();
      snapT = Timer(const Duration(milliseconds: 60), _snapHdr);
    }
    return false;
  }

  void _snapHdr() {
    if (!mounted) return;
    final y = scroll.hasClients ? scroll.position.pixels : 0;
    final g = y <= 0 || off.value < hdrH * .5 ? 0.0 : hdrH;
    final a = off.value;
    snap.removeListener(_snapTick);
    _from = a;
    _to = g;
    snap.addListener(_snapTick);
    snap.forward(from: 0);
  }

  double _from = 0, _to = 0;
  void _snapTick() => off.value = _from + (_to - _from) * Curves.easeOutCubic.transform(snap.value);

  // ----- шторка дела -----
  Future<void> _sheet(_Task? x) async {
    SSound.play('tick');
    final r = await showModalBottomSheet<_Result>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TaskSheet(x: x, date: date),
    );
    if (r == null || !mounted) return;
    final l = cur;
    setState(() {
      if (r.delete && x != null) {
        l.remove(x);
      } else if (x != null) {
        final same = r.time == x.time;
        x.icon = r.icon;
        x.title = r.title;
        if (!same) {
          l.remove(x);
          x.time = r.time;
          _put(l, x);
        }
      } else {
        _put(l, _Task(r.icon, r.title, r.time));
      }
    });
    SSound.play('tick');
  }

  // ----- календарь -----
  Future<void> _calendar() async {
    SSound.play('tick');
    final d = await Navigator.of(context).push<DateTime>(PageRouteBuilder(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => _Calendar(w0: w0, sel: date, list: list),
      transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
    ));
    if (d != null) _setDate(d);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final top = MediaQuery.of(context).padding.top.clamp(0.0, 60.0) + 20;
    hdrH = top + 40 + 14 + 56 + 13;
    final l = cur;
    return Scaffold(
      backgroundColor: p.card,
      body: Stack(children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: SingleChildScrollView(
            controller: scroll,
            padding: EdgeInsets.fromLTRB(28, hdrH, 28, 90),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: KeyedSubtree(key: ValueKey(_iso(date)), child: l.isEmpty ? _empty(p) : _rows(p, l)),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: ValueListenableBuilder<double>(
            valueListenable: off,
            builder: (c, v, child) => Opacity(opacity: (1 - v / hdrH * .85).clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, -v), child: child)),
            child: Container(color: p.card, padding: EdgeInsets.only(top: top), child: _header(p)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 16 + MediaQuery.of(context).padding.bottom,
          child: Center(
            child: GestureDetector(
              onTap: () => _sheet(null),
              child: Container(
                width: 100,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.planPill, borderRadius: BorderRadius.circular(Radii.pill)),
                child: SIcon(SIcons.all['plan-plus']!, size: 24, color: p.planMut),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _empty(Pal p) => Padding(
        padding: const EdgeInsets.only(top: 26),
        child: Column(children: [
          Text('0', style: TextStyle(color: p.planInk, fontSize: 56, fontWeight: FontWeight.w800, height: 1)),
          const SizedBox(height: 8),
          Text('Дел нет', style: TextStyle(color: p.planInk, fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Нажмите «+», чтобы добавить', style: TextStyle(color: p.planMut, fontSize: 14)),
        ]),
      );

  Widget _rows(Pal p, List<_Task> l) => SizedBox(
        height: l.length * rowH,
        child: Stack(children: [
          for (var i = 0; i < l.length; i++)
            AnimatedPositioned(
              key: ValueKey(l[i].id),
              duration: const Duration(milliseconds: 500),
              curve: const Cubic(.22, .8, .3, 1),
              left: 0,
              right: 0,
              top: i * rowH,
              height: rowH,
              child: _row(p, l[i]),
            ),
        ]),
      );

  Color _iconColor(Pal p, _Task x) => switch (x.icon) {
        'asterisk' => p.planRed,
        'sun' => p.planSun,
        'moon' => p.planMoon,
        _ => p.planMut,
      };

  Widget _row(Pal p, _Task x) {
    final done = x.st == 2;
    final lead = done
        ? Container(width: 22, height: 22, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: p.ok), child: SIcon(SIcons.check, size: 14, color: p.card))
        : SizedBox(
            width: 22,
            height: 22,
            child: Center(child: SIcon(SIcons.all[_nm(x.st == 1 ? 'habit' : x.icon)]!, size: x.icon == 'asterisk' || x.icon == 'sun' || x.icon == 'moon' ? 20 : 22, color: x.st == 1 ? p.planSoft : _iconColor(p, x))),
          );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _toggle(x),
      onLongPress: () => _sheet(x),
      child: CustomPaint(
        painter: _Dash(p.line),
        child: Row(children: [
          lead,
          const SizedBox(width: 12),
          Expanded(child: Text(x.title, style: TextStyle(color: x.st != 0 ? p.planSoft : p.planInk, fontSize: 15, height: 1.25, fontWeight: FontWeight.w600))),
          if (x.time.isNotEmpty) ...[
            const SizedBox(width: 12),
            Text(x.time, style: TextStyle(color: p.planSoft, fontSize: 13, fontWeight: FontWeight.w500, fontFeatures: const [FontFeature.tabularFigures()])),
          ],
          const SizedBox(width: 12),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _sheet(x),
            child: Tooltip(
              message: 'Изменить',
              child: Container(width: 30, height: 30, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: p.planPill), child: SIcon(SIcons.more, size: 18, color: p.planMut)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _header(Pal p) {
    final wd = _wd(date);
    final isToday = _iso(date) == _iso(_today);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: 40,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_wdS[wd], style: TextStyle(color: p.planInk, fontSize: 40, height: 1, fontWeight: FontWeight.w800, letterSpacing: -.8)),
            Container(width: 9, height: 9, margin: const EdgeInsets.only(left: 7, top: 15), decoration: BoxDecoration(shape: BoxShape.circle, color: p.planRed)),
            const Spacer(),
            if (!isToday)
              GestureDetector(
                onTap: () => _setDate(_today),
                child: Container(
                  margin: const EdgeInsets.only(right: 8, top: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(color: p.planPill, borderRadius: BorderRadius.circular(Radii.pill)),
                  child: Text('Сегодня', style: TextStyle(color: p.planRed, fontSize: 12, fontWeight: FontWeight.w700, height: 1)),
                ),
              ),
            Tooltip(
              message: 'Открыть календарь',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _calendar,
                child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${date.day} ${_mG[date.month - 1]}\n${date.year}', textAlign: TextAlign.right, softWrap: false, style: TextStyle(color: p.planMut, fontSize: 17, height: 1.08, fontWeight: FontWeight.w700)),
                  Padding(padding: const EdgeInsets.only(top: 1, left: 2), child: SIcon(SIcons.chevronDown, size: 16, color: p.planMut)),
                ]),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 56,
          child: PageView.builder(
            controller: weeks,
            itemCount: 57,
            onPageChanged: (_) => _tick(),
            itemBuilder: (c, pg) => Row(children: [
              for (var k = 0; k < 7; k++) Expanded(child: _day(p, w0.add(Duration(days: pg * 7 + k)), k)),
            ]),
          ),
        ),
        Container(height: 13, alignment: Alignment.bottomCenter, child: CustomPaint(painter: _Dash(p.line, bottom: false), size: const Size(double.infinity, 1))),
      ]),
    );
  }

  Widget _day(Pal p, DateTime d, int k) {
    final on = _iso(d) == _iso(date), td = _iso(d) == _iso(_today);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _setDate(d, jump: false),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: on ? p.line : Colors.transparent),
          boxShadow: on ? [BoxShadow(color: Colors.black.withValues(alpha: .07), blurRadius: 8, offset: const Offset(0, 2))] : null,
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('${d.day}', style: TextStyle(color: td ? p.planRed : on ? p.planInk : p.planSoft, fontSize: 17, height: 1.15, fontWeight: on ? FontWeight.w800 : FontWeight.w600)),
          Text(_wdU[k], style: TextStyle(color: on ? p.planRed : p.planSoft, fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: .2)),
        ]),
      ),
    );
  }
}

class _Dash extends CustomPainter {
  _Dash(this.c, {this.bottom = true});
  final Color c;
  final bool bottom;
  @override
  void paint(Canvas canvas, Size s) {
    final y = bottom ? s.height - .5 : .5;
    final pt = Paint()
      ..color = c
      ..strokeWidth = 1;
    for (double x = 0; x < s.width; x += 6) {
      canvas.drawLine(Offset(x, y), Offset(x + 3, y), pt);
    }
  }

  @override
  bool shouldRepaint(_Dash o) => o.c != c;
}

class _Result {
  _Result(this.icon, this.title, this.time, {this.delete = false});
  final String icon, title, time;
  final bool delete;
}

class _TaskSheet extends StatefulWidget {
  const _TaskSheet({required this.x, required this.date});
  final _Task? x;
  final DateTime date;
  @override
  State<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<_TaskSheet> {
  late String icon = widget.x?.icon ?? 'box';
  late final TextEditingController name = TextEditingController(text: widget.x?.title ?? '');
  static final hs = ['—', for (var i = 0; i < 24; i++) i.toString().padLeft(2, '0')];
  late int hi = widget.x != null && widget.x!.time.isNotEmpty ? int.parse(widget.x!.time.substring(0, 2)) + 1 : 0;
  late int ti = widget.x != null && widget.x!.time.isNotEmpty ? int.parse(widget.x!.time[3]) : 0;
  late int ui = widget.x != null && widget.x!.time.isNotEmpty ? int.parse(widget.x!.time[4]) : 0;
  final quiet = DateTime.now().add(const Duration(milliseconds: 400));
  bool err = false;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  String get time => hi <= 0 ? '' : '${hs[hi]}:$ti$ui';
  void _tick() {
    if (DateTime.now().isAfter(quiet)) SSound.play('tick');
  }

  Widget _label(Pal p, String t) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(t, style: TextStyle(color: p.mut, fontSize: 13)));

  Widget _wheel(Pal p, List<String> items, int sel, void Function(int) set, {bool dim = false, int flex = 1}) => Expanded(
        flex: flex * 10,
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
                    _tick();
                  },
                  itemBuilder: (c, i) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => ctrl.animateToPage(i, duration: const Duration(milliseconds: 250), curve: Curves.easeOutCubic),
                    child: Center(child: Text(items[i], style: TextStyle(color: i == sel ? p.planInk : p.mut, fontSize: 16, fontWeight: i == sel ? FontWeight.w800 : FontWeight.w500, fontFeatures: const [FontFeature.tabularFigures()]))),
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
    final d = widget.date, isToday = _iso(d) == _iso(_today);
    final edit = widget.x != null;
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
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(edit ? 'Дело' : 'Новое дело', style: TextStyle(color: p.planInk, fontSize: 20, fontWeight: FontWeight.w800)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(color: p.planPill, borderRadius: BorderRadius.circular(Radii.pill)),
                  child: Text('${isToday ? 'Сегодня · ' : '${_wdS[_wd(d)]}, '}${d.day} ${_mS[d.month - 1]}', style: TextStyle(color: p.planMut, fontSize: 13, fontWeight: FontWeight.w600, height: 1)),
                ),
              ]),
              const SizedBox(height: 14),
              _label(p, 'Значок'),
              SizedBox(
                height: 46,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _icons.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (c, i) {
                    final n = _icons[i], on = n == icon;
                    final col = n == 'asterisk' ? p.planRed : n == 'sun' ? p.planSun : n == 'moon' ? p.planMoon : p.planMut;
                    return GestureDetector(
                      onTap: () {
                        SSound.play('tick');
                        setState(() => icon = n);
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(14), border: Border.all(color: on ? p.planInk : p.line, width: on ? 2 : 1)),
                        child: SIcon(SIcons.all[_nm(n)]!, size: _planNames.contains(n) && n != 'box' && n != 'event' && n != 'habit' ? 20 : 22, color: col),
                      ),
                    );
                  },
                ),
              ),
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
                  decoration: InputDecoration(border: InputBorder.none, counterText: '', hintText: 'Например, купить хлеб', hintStyle: TextStyle(color: p.mut), isCollapsed: true, contentPadding: const EdgeInsets.symmetric(vertical: 15)),
                ),
              ),
              const SizedBox(height: 14),
              _label(p, 'Время (можно пустым)'),
              Row(children: [
                _wheel(p, hs, hi, (i) => setState(() => hi = i), flex: 1),
                const SizedBox(width: 6),
                _wheel(p, const ['0', '1', '2', '3', '4', '5'], ti, (i) => setState(() => ti = i), dim: hi <= 0),
                const SizedBox(width: 6),
                _wheel(p, const ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'], ui, (i) => setState(() => ui = i), dim: hi <= 0),
              ]),
              const SizedBox(height: 14),
              Btn(edit ? 'Сохранить' : 'Добавить', wide: true, onTap: () {
                final v = name.text.trim();
                if (v.isEmpty) {
                  setState(() => err = true);
                  return;
                }
                Navigator.pop(context, _Result(icon, v, time));
              }),
              if (edit) ...[
                const SizedBox(height: 8),
                Btn('Удалить', kind: BtnKind.danger, wide: true, onTap: () => Navigator.pop(context, _Result(icon, '', '', delete: true))),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

class _Calendar extends StatefulWidget {
  const _Calendar({required this.w0, required this.sel, required this.list});
  final DateTime w0, sel;
  final Map<String, List<_Task>> list;
  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  late final List<(int, int)> months = () {
    final e1 = widget.w0.add(const Duration(days: 398));
    final r = <(int, int)>[];
    for (var k = widget.w0.year * 12 + widget.w0.month - 1; k <= e1.year * 12 + e1.month - 1; k++) {
      r.add((k ~/ 12, k % 12));
    }
    return r;
  }();
  late final PageController pc = PageController(initialPage: months.indexWhere((m) => m.$1 * 12 + m.$2 == widget.sel.year * 12 + widget.sel.month - 1).clamp(0, months.length - 1));
  final quiet = DateTime.now().add(const Duration(milliseconds: 250));

  @override
  void dispose() {
    pc.dispose();
    super.dispose();
  }

  Color _dot(Pal p, String icon) {
    final m = RegExp(r'var\(--(\w+)\)').firstMatch(SIconsColor.all[_nm(icon)] ?? '');
    return palColor(p, m?.group(1) ?? 'ok') ?? p.ok;
  }

  Widget _page(Pal p, (int, int) ym) {
    final y = ym.$1, m = ym.$2;
    final n = DateTime.utc(y, m + 2, 0).day;
    final o = (_wd(DateTime.utc(y, m + 1, 1)) + 1) % 7;
    var cnt = 0;
    final cells = <Widget>[for (var i = 0; i < o; i++) Container(decoration: BoxDecoration(color: p.calVoid, borderRadius: BorderRadius.circular(11)))];
    for (var i = 1; i <= n; i++) {
      final d = DateTime.utc(y, m + 1, i), l = widget.list[_iso(d)] ?? const <_Task>[];
      cnt += l.length;
      final on = _iso(d) == _iso(widget.sel), td = _iso(d) == _iso(_today);
      cells.add(GestureDetector(
        onTap: () => Navigator.pop(context, d),
        child: Container(
          decoration: BoxDecoration(color: p.calCell, borderRadius: BorderRadius.circular(11), border: on ? Border.all(color: p.calDay, width: 1.5) : null),
          child: Stack(children: [
            if (l.isNotEmpty) ...[
              Positioned(top: 5, left: 0, right: 0, child: Center(child: SIcon(SIconsColor.all[_nm(l.first.icon)] ?? SIcons.all[_nm(l.first.icon)]!, size: 20))),
              Positioned(top: 5, right: 5, child: Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle, color: _dot(p, l.first.icon)))),
            ],
            Positioned(left: 0, right: 0, bottom: 5, child: Text(i.toString().padLeft(2, '0'), textAlign: TextAlign.center, style: TextStyle(color: td ? p.planRed : p.calDay, fontSize: 10, fontWeight: td ? FontWeight.w800 : FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]))),
          ]),
        ),
      ));
    }
    while (cells.length % 7 != 0) {
      cells.add(Container(decoration: BoxDecoration(color: p.calVoid, borderRadius: BorderRadius.circular(11))));
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 40, 14, 70),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 18),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(TextSpan(children: [
              TextSpan(text: _mC[m], style: TextStyle(color: p.calInk, fontWeight: FontWeight.w800)),
              TextSpan(text: '  $y', style: TextStyle(color: p.calYear, fontWeight: FontWeight.w700)),
            ]), style: const TextStyle(fontSize: 21, height: 1.1)),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.pop(context, _today),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8), decoration: BoxDecoration(color: p.planPill, borderRadius: BorderRadius.circular(Radii.pill)), child: Text('Сегодня', style: TextStyle(color: p.planRed, fontSize: 12, fontWeight: FontWeight.w700, height: 1))),
            ),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('Дел за месяц', style: TextStyle(color: p.calMut, fontSize: 10, fontWeight: FontWeight.w500)),
              const SizedBox(height: 3),
              Text('$cnt', style: TextStyle(color: p.calInk, fontSize: 14, fontWeight: FontWeight.w800)),
            ]),
          ]),
        ),
        Row(children: [
          for (var k = 0; k < 7; k++)
            Expanded(
              child: Container(
                height: 13,
                margin: EdgeInsets.only(left: k == 0 ? 0 : 5, bottom: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.calPill, borderRadius: BorderRadius.circular(Radii.pill)),
                child: Text(const ['ВС', 'ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ'][k], style: TextStyle(color: p.calDay, fontSize: 7.5, fontWeight: FontWeight.w700, letterSpacing: .2)),
              ),
            ),
        ]),
        GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 5, crossAxisSpacing: 5, children: cells),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Scaffold(
      backgroundColor: p.calBg,
      body: Stack(children: [
        PageView.builder(
          controller: pc,
          itemCount: months.length,
          onPageChanged: (_) {
            if (DateTime.now().isAfter(quiet)) SSound.play('tick');
          },
          itemBuilder: (c, i) => _page(p, months[i]),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 14,
          right: 20,
          child: GestureDetector(
            onTap: () {
              SSound.play('tick');
              Navigator.pop(context);
            },
            child: Tooltip(
              message: 'Закрыть',
              child: Container(width: 36, height: 36, alignment: Alignment.center, decoration: BoxDecoration(color: p.planPill, shape: BoxShape.circle), child: SIcon(SIcons.close, size: 16, color: p.planMut)),
            ),
          ),
        ),
      ]),
    );
  }
}
