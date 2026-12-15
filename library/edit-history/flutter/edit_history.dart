// История правок: версии сверху вниз по одной линии. Пунктирный кружок — несохранённые правки, большое кольцо — текущая версия.
// Ветка отходит дугой своего цвета и возвращается слиянием, рядом метка с её названием. Нужен tokens.dart.
// «Ещё 12 правок» по нажатию раскрываются. Нажатие на строку показывает внизу, что это за версия.
// Не влезает по ширине: у ветки остаётся метка, длинный текст мельче и в две строки.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum EditHistoryState { br, open, clean, empty }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

const double _rh = 46, _x = 28, _bx = 50;
const _msg = [
  'Поправил поиск по названию', 'Кнопка «Сохранить» в шапке', 'Новые цвета для тёмной темы', 'Ускорил открытие макетов', //
  'Список проектов: фильтр', 'Исправил отступы в меню', 'Значки в карточках', 'Тексты подсказок', 'Проверка ссылок', //
  'Обновил правила', 'Настройки: папка репозитория', 'Первая версия Студии',
];
const _when = [
  'только что', '12 минут назад', '1 час назад', '2 часа назад', '3 часа назад', 'вчера', 'вчера', //
  '2 дня назад', '3 дня назад', '4 дня назад', '5 дней назад', 'неделю назад',
];

// u — несохранённые, h — текущая, c — версия, b — правка в ветке, m — свёрнутые, e — ранняя история
class _R {
  _R(this.k, this.t, this.d, {this.br, this.brColor, this.n = 0});
  final String k, t, d;
  final String? br, brColor;
  final int n;
  String when = '', id = '';
}

String _hash(int i) => ((i * 2654435761) % 4294967296).toRadixString(16).padLeft(8, '0').substring(0, 7);

List<_R> _rows(EditHistoryState k) {
  if (k == EditHistoryState.empty) return [];
  final r = <_R>[
    if (k != EditHistoryState.clean) _R('u', 'Несохранённые правки', '3 файла изменены'),
    _R('h', 'Текущая версия', 'Слияние ветки streaming-responses'),
    _R('c', 'Слияние', 'Ветка streaming-responses влита'),
    _R('b', 'Правка в ветке', 'Ответы приходят по частям', br: 'streaming-responses', brColor: 'orange'),
    _R('c', 'Начало ветки', 'Отсюда начата streaming-responses'),
    _R('c', 'Слияние', 'Ветка hybrid-search влита'),
    _R('b', 'Правка в ветке', 'Поиск по словам и смыслу', br: 'hybrid-search', brColor: 'bad'),
    _R('c', 'Начало ветки', 'Отсюда начата hybrid-search'),
    if (k == EditHistoryState.open) for (final m in _msg) _R('c', m, m) else _R('m', 'Ещё 12 правок', 'Нажмите, чтобы раскрыть', n: 12),
    _R('e', 'Ранняя история', 'Начало репозитория'),
  ];
  for (var i = 0; i < r.length; i++) {
    r[i].when = _when[math.min(i, _when.length - 1)];
    r[i].id = _hash(i + 3);
  }
  return r;
}

class EditHistory extends StatefulWidget {
  const EditHistory({super.key, this.state = EditHistoryState.br});
  final EditHistoryState state;
  @override
  State<EditHistory> createState() => _EditHistoryState();
}

class _EditHistoryState extends State<EditHistory> with SingleTickerProviderStateMixin {
  late final _dash = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  final _sc = ScrollController();
  late EditHistoryState _mode;
  late List<_R> _rs;
  int _sel = 0;
  bool _top = true;

  @override
  void initState() {
    super.initState();
    _sc.addListener(() {
      final t = _sc.offset < 2;
      if (t != _top) setState(() => _top = t);
    });
    _set(widget.state);
  }

  @override
  void didUpdateWidget(EditHistory old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) setState(() => _set(widget.state));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _dash.stop();
    } else if (!_dash.isAnimating) {
      _dash.repeat();
    }
  }

  void _set(EditHistoryState k) {
    _mode = k;
    _rs = _rows(k);
    _sel = _rs.indexWhere((r) => r.k == 'h');
    if (_sc.hasClients) _sc.jumpTo(0);
    _top = true;
  }

  @override
  void dispose() {
    _dash.dispose();
    _sc.dispose();
    super.dispose();
  }

  Color _c(Pal p, String? k) => k == 'orange' ? p.orange : (k == 'bad' ? p.bad : p.blue);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final base = DefaultTextStyle.of(context).style.merge(TextStyle(fontSize: 15, height: 1.5, color: p.ink));
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: DefaultTextStyle(style: base, child: _mode == EditHistoryState.empty ? _empty(p) : _list(p, base)),
      ),
    );
  }

  Widget _empty(Pal p) => SizedBox(
        height: _rh * 10,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              CustomPaint(size: const Size.square(28), painter: _DashRing(p.blue)),
              const SizedBox(height: 12),
              Text('0 правок', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.ink)),
              const SizedBox(height: 6),
              Text('Сохраните первую версию, и здесь появится история', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: p.mut)),
            ]),
          ),
        ),
      );

  Widget _list(Pal p, TextStyle base) {
    final h = _rs.length * _rh;
    final scroll = h > _rh * 10 + 1;
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      final scale = MediaQuery.textScalerOf(context);
      double tw(String t, TextStyle s) => (TextPainter(text: TextSpan(text: t, style: base.merge(s)), textDirection: TextDirection.ltr, textScaler: scale)..layout()).width;
      const tStyle = TextStyle(fontSize: 16);
      const tagStyle = TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500);
      // как в веб-версии: текст может заходить в правый отступ строки, но не за её край
      final room = w - 68;

      Widget row(int i) {
        final r = _rs[i];
        final col = _c(p, r.brColor);
        final full = tw(r.t, tStyle) + (r.br != null ? 10 + tw(r.br!, tagStyle) + 18 : 0);
        final over = full > room + 1;
        final noTitle = over && r.br != null, small = over && r.br == null;
        final mu = r.k == 'u' || r.k == 'e';
        final title = Text(r.t,
            softWrap: small,
            style: small ? TextStyle(fontSize: 14, height: 1.2, color: mu ? p.mut : p.ink) : TextStyle(fontSize: 16, color: mu ? p.mut : p.ink));
        Widget w = _Hover(
          onTap: () => setState(() {
            if (r.k == 'm') {
              _set(EditHistoryState.open);
            } else {
              _sel = i;
            }
          }),
          builder: (hv) {
            final sel = i == _sel;
            return SizedBox(
              height: _rh,
              child: Stack(children: [
                Positioned(
                  left: 58,
                  right: 0,
                  top: 5,
                  bottom: 5,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: sel ? p.blue.withValues(alpha: .14) : (hv ? p.ink.withValues(alpha: .05) : p.ink.withValues(alpha: 0)),
                      border: Border.all(color: sel ? p.blue.withValues(alpha: .35) : p.blue.withValues(alpha: 0)),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(68, 0, 10, 0),
                    child: Row(children: [
                      if (!noTitle) small ? Expanded(child: title) : title,
                      if (r.br != null) ...[
                        if (!noTitle) const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), color: _mix(col, p.card, .18)),
                          child: Text(r.br!, softWrap: false, style: tagStyle.copyWith(color: col)),
                        ),
                      ],
                    ]),
                  ),
                ),
              ]),
            );
          },
        );
        if (r.br != null) w = Tooltip(message: '${r.t}: ${r.br}', child: w);
        return w;
      }

      Widget list = SizedBox(
        height: _rh * 10,
        child: SingleChildScrollView(
          controller: _sc,
          physics: scroll ? null : const NeverScrollableScrollPhysics(),
          child: SizedBox(
            height: h,
            child: Stack(children: [
              Positioned(left: 0, top: 0, width: 72, height: h, child: IgnorePointer(child: CustomPaint(painter: _Graph(_rs, p, _dash)))),
              Column(children: [for (var i = 0; i < _rs.length; i++) row(i)]),
            ]),
          ),
        ),
      );
      if (scroll) {
        list = ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) {
            final f = 28 / rect.height;
            return LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _top ? const [Colors.black, Colors.black, Colors.transparent] : const [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
              stops: _top ? [0, 1 - f, 1] : [0, f, 1 - f, 1],
            ).createShader(rect);
          },
          child: list,
        );
      }

      final r = _rs[_sel];
      final hideId = w <= 380;
      final small = base.merge(TextStyle(fontSize: 13, height: 19 / 13, color: p.mut, fontWeight: FontWeight.w400));
      final sp = tw('\u00a0', const TextStyle(fontSize: 13));
      final bottom = SizedBox(
        height: 38,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 4, 0),
          child: Text.rich(
            TextSpan(children: [
              // хвост «· когда» и номер склеены неразрывными пробелами, как nowrap в веб-версии; отступ 6 px — шире пробела
              TextSpan(text: r.d, style: TextStyle(color: p.ink, fontWeight: FontWeight.w500)),
              TextSpan(text: '\u00a0', style: TextStyle(letterSpacing: 6 - sp)),
              TextSpan(text: '· ${r.k == 'u' ? 'сейчас' : r.when}'.replaceAll(' ', '\u00a0')),
              if (!hideId && r.k != 'u' && r.k != 'm' && r.k != 'e') ...[
                TextSpan(text: '\u00a0', style: TextStyle(letterSpacing: 6 - sp)),
                TextSpan(text: r.id, style: TextStyle(fontSize: 12, fontFamily: 'monospace', fontFamilyFallback: const ['Menlo', 'Consolas'])),
              ],
            ]),
            style: small,
          ),
        ),
      );
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [list, const SizedBox(height: 10), bottom]);
    });
  }
}

// Линия версий, дуги веток и кружки, как SVG в веб-версии.
class _Graph extends CustomPainter {
  _Graph(this.rs, this.p, this.dash) : super(repaint: dash);
  final List<_R> rs;
  final Pal p;
  final Animation<double> dash;

  static double _y(int i) => i * _rh + _rh / 2;

  Color _bc(String? k) => k == 'orange' ? p.orange : (k == 'bad' ? p.bad : p.blue);

  // пунктир по пути: dash/gap, сдвиг shift (как stroke-dashoffset с минусом)
  void _dashed(Canvas canvas, Path path, double on, double off, double shift, Paint paint) {
    for (final m in path.computeMetrics()) {
      final per = on + off;
      for (var d = (shift % per) - per; d < m.length; d += per) {
        final a = math.max(0.0, d), b = math.min(m.length, d + on);
        if (b > a) canvas.drawPath(m.extractPath(a, b), paint);
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final hi = p.blue;
    final first = rs.indexWhere((r) => r.k == 'h'), last = rs.length - 1;
    final line = Paint()..color = hi..style = PaintingStyle.stroke..strokeWidth = 2;
    final shift = 10 * dash.value;
    if (rs.first.k == 'u') {
      _dashed(canvas, Path()..moveTo(_x, _y(0) + 9)..lineTo(_x, _y(1) - 11), 2, 3, shift, line);
    }
    canvas.drawLine(Offset(_x, _y(first)), Offset(_x, _y(last - 1)), line);
    for (var i = 0; i < rs.length; i++) {
      if (rs[i].k != 'b') continue;
      final ym = _y(i - 1), yb = _y(i), yp = _y(i + 1);
      canvas.drawPath(
        Path()
          ..moveTo(_x, ym + 8)
          ..cubicTo(_x, ym + 26, _bx, ym + 18, _bx, yb - 6)
          ..lineTo(_bx, yb + 6)
          ..cubicTo(_bx, yp - 18, _x, yp - 26, _x, yp - 8),
        Paint()..color = _bc(rs[i].brColor)..style = PaintingStyle.stroke..strokeWidth = 2,
      );
    }
    final soft = _mix(hi, p.bg, .26);
    for (var i = 0; i < rs.length; i++) {
      final r = rs[i], o = Offset(_x, _y(i));
      switch (r.k) {
        case 'u':
          canvas.drawCircle(o, 9, Paint()..color = p.bg);
          _dashed(canvas, Path()..addOval(Rect.fromCircle(center: o, radius: 9)), 2.4, 2.6, shift,
              Paint()..color = hi..style = PaintingStyle.stroke..strokeWidth = 1.6);
        case 'h':
          canvas.drawCircle(o, 10, Paint()..color = p.bg);
          canvas.drawCircle(o, 10, Paint()..color = hi..style = PaintingStyle.stroke..strokeWidth = 4);
        case 'c':
          canvas.drawCircle(o, 10, Paint()..color = soft);
          canvas.drawCircle(o, 5, Paint()..color = hi);
        case 'b':
          final c = _bc(r.brColor), ob = Offset(_bx, _y(i));
          canvas.drawCircle(ob, 8, Paint()..color = _mix(c, p.bg, .22));
          canvas.drawCircle(ob, 4.5, Paint()..color = c);
        case 'm':
          canvas.drawCircle(o, 11, Paint()..color = soft);
          final tp = TextPainter(
            text: TextSpan(text: '${r.n}', style: TextStyle(fontFamily: 'Inter', fontSize: 10.5, fontWeight: FontWeight.w600, color: p.ink)),
            textDirection: TextDirection.ltr,
          )..layout();
          // SVG: базовая линия на y + 3.8
          tp.paint(canvas, Offset(o.dx - tp.width / 2, o.dy + 3.8 - tp.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
      }
    }
  }

  @override
  bool shouldRepaint(_Graph o) => o.rs != rs || o.p != p;
}

// Пунктирное кольцо 28 px толщиной 2, как border: 2px dashed.
class _DashRing extends CustomPainter {
  _DashRing(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.width / 2 - 1);
    final pt = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2;
    const n = 9, part = 2 * math.pi / n;
    for (var i = 0; i < n; i++) {
      canvas.drawArc(rect, -math.pi / 2 + i * part + part * .1, part * .55, false, pt);
    }
  }

  @override
  bool shouldRepaint(_DashRing o) => o.color != color;
}

class _Hover extends StatefulWidget {
  const _Hover({required this.builder, required this.onTap});
  final Widget Function(bool hover) builder;
  final VoidCallback onTap;
  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: widget.onTap, child: widget.builder(_h)),
      );
}
