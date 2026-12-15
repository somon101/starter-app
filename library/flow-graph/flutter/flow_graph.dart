// Схема сценария: блоки-шаги, пунктирные связи с условиями, путь платежа зелёным. Нужен tokens.dart.
// Нажатие на блок выделяет его, внизу — что это за шаг. «Прогон» проходит путь по шагам.
// Не влезает по ширине — схема уменьшается до 62 %, дальше листается: край затемняется, появляются стрелки.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'tokens.dart';

enum FlowGraphState { ok, fail, run, empty }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

const _cart = '<path d="M3 4h2l2.2 10.2a1.5 1.5 0 0 0 1.5 1.2h8.6a1.5 1.5 0 0 0 1.5-1.1L20.5 8H6.2"/><circle cx="9.5" cy="19.5" r="1.3"/><circle cx="16.5" cy="19.5" r="1.3"/>';
const _card = '<rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M3 10h18M7 15h3"/>';
const _split = '<path d="M6 4v5a4 4 0 0 0 4 4h4a4 4 0 0 1 4 4v3M18 4v5a4 4 0 0 1-4 4"/><path d="M4 6l2-2 2 2M16 6l2-2 2 2"/>';
const _check = '<rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M8.5 12.3l2.3 2.3 4.7-4.8"/>';
const _wallet = '<path d="M4 7.5A2.5 2.5 0 0 1 6.5 5H18v3"/><rect x="4" y="8" width="16" height="11" rx="2.5"/><path d="M16 13.5h.01"/>';
const _left = '<path d="M15 6l-6 6 6 6"/>';
const _right = '<path d="M9 6l6 6-6 6"/>';

const double _nw = 168, _nh = 62, _col = 200, _row = 92, _pad = 28;
const double _w = _pad * 2 + 5 * _col + _nw, _h = _pad * 2 + 3 * _row + _nh;

class _N {
  const _N(this.c, this.r, this.t, this.n, this.i, this.k, this.d, {this.letter = false});
  final int c, r;
  final String t, n, i, k, d;
  final bool letter;
  double get x => _pad + c * _col;
  double get y => _pad + r * _row;
}

const _nodes = <String, _N>{
  'start': _N(0, 1, 'Запуск', 'Новый заказ', _cart, 'blue', 'Покупатель нажал «Оплатить»'),
  'card': _N(1, 1, 'Условие', '2 условия', _card, 'cyan', 'Проверяет валюту и страну карты'),
  'ab': _N(2, 2, 'A/B тест', '50 / 50', _split, 'plan', 'Делит платежи поровну между шлюзами'),
  'ga': _N(3, 0, 'Шлюз А', 'Авторизация', 'А', 'indigo', 'Платежи в долларах', letter: true),
  'gb': _N(3, 1, 'Шлюз Б', 'Авторизация', 'Б', 'ok', 'Половина платежей из Великобритании', letter: true),
  'gc': _N(3, 3, 'Шлюз В', 'Авторизация', 'В', 'ink', 'Вторая половина платежей', letter: true),
  'pay': _N(4, 2, 'Проверка', '2 условия', _check, 'teal', 'Смотрит, одобрен ли платёж'),
  'gd': _N(5, 1, 'Шлюз Г', 'Повтор', 'Г', 'pink', 'Запасной: повтор, если шлюз отказал', letter: true),
  'cap': _N(5, 3, 'Действие', 'Списание', _wallet, 'orange', 'Деньги списываются с карты'),
};

// связи: откуда, куда, подпись, доля пути до поворота, вертикальная
const _edges = <(String, String, String?, double, bool)>[
  ('start', 'card', null, .5, false),
  ('card', 'ga', 'Валюта = USD', .5, false),
  ('card', 'ab', 'Страна = GBR', .5, false),
  ('ab', 'gb', '50%', .5, false),
  ('ab', 'gc', '50%', .5, false),
  ('ga', 'pay', null, .5, false),
  ('gb', 'pay', null, .5, false),
  ('gc', 'pay', null, .5, false),
  ('pay', 'gd', 'Статус = Отказ', .5, false),
  ('pay', 'cap', 'Статус = Одобрено', .5, false),
  ('gd', 'cap', null, 0, true),
];

const _okPath = ['start', 'card', 'ab', 'gc', 'pay', 'cap'];
const _failPath = ['start', 'card', 'ab', 'gc', 'pay', 'gd', 'cap'];

class _Geo {
  _Geo(this.path, this.a, this.b, this.label);
  final Path path;
  final Offset a, b, label;
}

_Geo _geo((String, String, String?, double, bool) e) {
  final a = _nodes[e.$1]!, b = _nodes[e.$2]!;
  if (e.$5) {
    final x = a.x + _nw / 2, y1 = a.y + _nh, y2 = b.y;
    return _Geo(Path()..moveTo(x, y1)..lineTo(x, y2), Offset(x, y1), Offset(x, y2), Offset(x, (y1 + y2) / 2));
  }
  final x1 = a.x + _nw, y1 = a.y + _nh / 2, x2 = b.x, y2 = b.y + _nh / 2, mx = x1 + (x2 - x1) * e.$4;
  if ((y1 - y2).abs() < 1) {
    return _Geo(Path()..moveTo(x1, y1)..lineTo(x2, y1), Offset(x1, y1), Offset(x2, y2), Offset((x1 + x2) / 2, y1));
  }
  final s = y2 > y1 ? 1.0 : -1.0;
  final r = [10.0, (y2 - y1).abs() / 2, mx - x1, x2 - mx].reduce(math.min);
  final p = Path()
    ..moveTo(x1, y1)
    ..lineTo(mx - r, y1)
    ..quadraticBezierTo(mx, y1, mx, y1 + s * r)
    ..lineTo(mx, y2 - s * r)
    ..quadraticBezierTo(mx, y2, mx + r, y2)
    ..lineTo(x2, y2);
  return _Geo(p, Offset(x1, y1), Offset(x2, y2), Offset(mx, (y1 + y2) / 2));
}

final _geos = _edges.map(_geo).toList();

class FlowGraph extends StatefulWidget {
  const FlowGraph({super.key, this.state = FlowGraphState.ok, this.onAdd});
  final FlowGraphState state;
  final VoidCallback? onAdd;
  @override
  State<FlowGraph> createState() => _FlowGraphState();
}

class _FlowGraphState extends State<FlowGraph> with TickerProviderStateMixin {
  late final _flow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 1));
  final _sc = ScrollController();
  Timer? _timer;
  String? _sel;
  int _k = 0;
  bool _l = false, _r = false;

  @override
  void initState() {
    super.initState();
    _sc.addListener(_edgesVis);
    _start();
  }

  @override
  void didUpdateWidget(FlowGraph old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      _sel = null;
      _start();
    }
  }

  void _start() {
    _timer?.cancel();
    _k = 0;
    if (widget.state == FlowGraphState.run) {
      _timer = Timer.periodic(const Duration(milliseconds: 700), (_) => setState(() => _k = _k >= _okPath.length + 1 ? 0 : _k + 1));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _flow.stop();
      _pulse.stop();
    } else {
      if (!_flow.isAnimating) _flow.repeat();
      if (!_pulse.isAnimating) _pulse.repeat();
    }
  }

  void _edgesVis() {
    if (!_sc.hasClients) return;
    final m = _sc.position;
    final l = m.pixels > 2, r = m.pixels < m.maxScrollExtent - 2;
    if (l != _l || r != _r) {
      setState(() {
        _l = l;
        _r = r;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flow.dispose();
    _pulse.dispose();
    _sc.dispose();
    super.dispose();
  }

  Color _c(Pal p, String k) => switch (k) {
        'blue' => p.blue,
        'cyan' => p.cyan,
        'plan' => p.plan,
        'indigo' => p.indigo,
        'ok' => p.ok,
        'teal' => p.teal,
        'pink' => p.pink,
        'orange' => p.orange,
        'mut' => p.mut,
        _ => p.ink,
      };

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final off = p.mut.withValues(alpha: .55);
    final st = widget.state;
    return DefaultTextStyle.merge(
      style: TextStyle(fontSize: 15, height: 1.5, color: p.ink),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        st == FlowGraphState.empty ? _empty(p) : _viewport(p, off),
        const SizedBox(height: 10),
        _bottom(p),
      ]),
    );
  }

  // какие блоки и связи сейчас на пути
  (List<String>, String?) _path() {
    if (widget.state == FlowGraphState.run) {
      final c = math.min(_k, _okPath.length - 1);
      return (_okPath.sublist(0, c + 1), _k < _okPath.length ? _okPath[c] : null);
    }
    return (widget.state == FlowGraphState.fail ? _failPath : _okPath, null);
  }

  Widget _viewport(Pal p, Color off) {
    final (nodes, cur) = _path();
    final on = <int>{};
    for (var i = 0; i + 1 < nodes.length; i++) {
      final j = _edges.indexWhere((e) => e.$1 == nodes[i] && e.$2 == nodes[i + 1]);
      if (j >= 0) on.add(j);
    }
    final canvas = SizedBox(
      width: _w,
      height: _h,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: CustomPaint(painter: _EdgePaint(on, off, p.ok, _flow))),
        for (var i = 0; i < _edges.length; i++)
          if (_edges[i].$3 != null)
            Positioned(
              left: _geos[i].label.dx,
              top: _geos[i].label.dy,
              child: FractionalTranslation(translation: const Offset(-.5, -.5), child: _Label(_edges[i].$3!, on.contains(i))),
            ),
        for (final e in _nodes.entries)
          Positioned(
            left: e.value.x,
            top: e.value.y,
            width: _nw,
            height: _nh,
            child: _Node(
              node: e.value,
              color: _c(p, e.value.k),
              on: nodes.contains(e.key),
              sel: _sel == e.key,
              run: cur == e.key,
              off: off,
              pulse: _pulse,
              fail: widget.state == FlowGraphState.fail && e.key == 'gc',
              onTap: () => setState(() => _sel = _sel == e.key ? null : e.key),
            ),
          ),
      ]),
    );
    return LayoutBuilder(builder: (context, c) {
      final aw = c.maxWidth - 2;
      final s = math.max(.62, math.min(1.0, aw / _w));
      final scaled = SizedBox(width: _w * s, height: _h * s, child: FittedBox(fit: BoxFit.fill, alignment: Alignment.topLeft, child: canvas));
      final fits = _w * s <= aw + .5;
      if (fits && (_l || _r)) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? setState(() => _l = _r = false) : null);
      if (!fits) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _edgesVis() : null);
      Widget arrow(bool left) => Positioned(
            left: left ? 8 : null,
            right: left ? null : 8,
            top: (_h * s) / 2 - 16,
            child: _Hover(
              onTap: () => _sc.animateTo((_sc.offset + (left ? -1 : 1) * aw * .7).clamp(0, _sc.position.maxScrollExtent), duration: const Duration(milliseconds: 350), curve: Curves.easeInOut),
              builder: (_) => Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.line)),
                alignment: Alignment.center,
                child: _Ico(left ? _left : _right, size: 16, stroke: 2, color: p.ink),
              ),
            ),
          );
      Widget fade(bool left, bool v) => Positioned(
            left: left ? 0 : null,
            right: left ? null : 0,
            top: 0,
            bottom: 0,
            width: 56,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: v ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: left ? Alignment.centerLeft : Alignment.centerRight,
                      end: left ? Alignment.centerRight : Alignment.centerLeft,
                      colors: [p.card2, p.card2.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
          );
      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: p.card2, border: Border.all(color: p.line)),
        child: CustomPaint(
          painter: _Dots(_mix(p.ink, p.card2, .09)),
          child: fits
              ? Center(child: scaled)
              : Stack(children: [
                  ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      scrollbars: false,
                      dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad, PointerDeviceKind.stylus},
                    ),
                    child: SingleChildScrollView(controller: _sc, scrollDirection: Axis.horizontal, child: scaled),
                  ),
                  fade(true, _l),
                  fade(false, _r),
                  if (_l) arrow(true),
                  if (_r) arrow(false),
                ]),
        ),
      );
    });
  }

  Widget _empty(Pal p) => Container(
        height: math.min(_h * .75, 340),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: p.card2, border: Border.all(color: p.line)),
        child: CustomPaint(
          painter: _Dots(_mix(p.ink, p.card2, .09)),
          child: Stack(children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('0 блоков', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.ink)),
                    const SizedBox(height: 4),
                    Text('Добавьте первый блок — с него начнётся сценарий', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: p.mut)),
                  ]),
                ),
              ),
            ),
            Positioned(
              right: 12,
              top: 12,
              child: _Hover(
                onTap: () => widget.onAdd?.call(),
                builder: (_) => Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), color: p.card, border: Border.all(color: p.line)),
                  child: Text('+ Блок', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, height: 1.21, color: p.ink)),
                ),
              ),
            ),
          ]),
        ),
      );

  Widget _bottom(Pal p) {
    final st = widget.state;
    Color dot;
    String? bold;
    String rest;
    if (st == FlowGraphState.empty) {
      (dot, bold, rest) = (p.mut, null, 'Сценарий пустой');
    } else if (_sel != null) {
      final n = _nodes[_sel]!;
      (dot, bold, rest) = (_c(p, n.k == 'ink' ? 'mut' : n.k), n.t, ' · ${n.d}');
    } else if (st == FlowGraphState.run) {
      final c = math.min(_k, _okPath.length - 1);
      (dot, bold, rest) = _k < _okPath.length
          ? (p.run, 'Идёт · шаг ${c + 1} из ${_okPath.length}', ' · ${_nodes[_okPath[c]]!.t}')
          : (p.ok, 'Готово', ' · все шаги пройдены');
    } else if (st == FlowGraphState.fail) {
      (dot, bold, rest) = (p.bad, 'Шлюз В отказал', ' · платёж прошёл через запасной шлюз · 2,8 с');
    } else {
      (dot, bold, rest) = (p.ok, 'Оплата прошла', ' · Шлюз В одобрил, деньги списаны · 1,2 с');
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: dot)),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                if (bold != null) TextSpan(text: bold, style: TextStyle(color: p.ink, fontWeight: FontWeight.w500)),
                TextSpan(text: rest),
              ]),
              style: TextStyle(fontSize: 13, color: p.mut),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, this.on);
  final String text;
  final bool on;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: on ? p.ok : p.card,
        border: Border.all(color: on ? p.ok.withValues(alpha: 0) : p.line),
      ),
      child: Text(text, softWrap: false, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, height: 16 / 11.5, color: on ? p.bg : p.mut)),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.node, required this.color, required this.on, required this.sel, required this.run, required this.off, required this.pulse, required this.fail, required this.onTap});
  final _N node;
  final Color color, off;
  final bool on, sel, run, fail;
  final Animation<double> pulse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final ic = Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: _mix(color, p.card, .22)),
      child: node.letter
          ? Text(node.i, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, height: 1.21, color: color))
          : _Ico(node.i, size: 17, color: color),
    );
    final tx = Expanded(
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(node.t.toUpperCase(), softWrap: false, overflow: TextOverflow.clip, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: .57, color: p.mut)),
        const SizedBox(height: 1),
        Text(node.n, softWrap: false, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ]),
    );
    return Tooltip(
      message: '${node.t}: ${node.d}',
      child: _Hover(
        onTap: onTap,
        builder: (h) => _Tween(
          color: h ? _mix(p.card, p.ink, .88) : p.card,
          ms: 150,
          builder: (bg) {
          Widget box(Color border) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: bg,
                  border: Border.all(color: border, width: 2),
                ),
                child: Stack(children: [
                  Positioned.fill(
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [ic, const SizedBox(width: 10), tx])),
                  ),
                  if (fail)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Tooltip(
                        message: 'Отказ: недостаточно средств',
                        child: Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: p.bad)),
                      ),
                    ),
                ]),
              );
          if (run) {
            final mid = _mix(p.run, off, .4);
            return AnimatedBuilder(
              animation: pulse,
              builder: (_, __) {
                final t = pulse.value;
                final u = Curves.easeInOut.transform(t < .5 ? t * 2 : (t - .5) * 2);
                return box(t < .5 ? Color.lerp(p.run, mid, u)! : Color.lerp(mid, p.run, u)!);
              },
            );
          }
          return _Tween(color: sel ? p.ink : (on ? p.ok : off), ms: 250, builder: box);
        }),
      ),
    );
  }
}

// Плавная смена цвета (как transition в CSS).
class _Tween extends StatelessWidget {
  const _Tween({required this.color, required this.ms, required this.builder});
  final Color color;
  final int ms;
  final Widget Function(Color) builder;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: color),
        duration: Duration(milliseconds: ms),
        builder: (_, c, __) => builder(c ?? color),
      );
}

class _EdgePaint extends CustomPainter {
  _EdgePaint(this.on, this.off, this.onColor, this.flow) : super(repaint: flow);
  final Set<int> on;
  final Color off, onColor;
  final Animation<double> flow;

  static final _metrics = _geos.map((g) => g.path.computeMetrics().toList()).toList();

  void _dots(Canvas canvas, List<PathMetric> ms, double shift, Paint paint) {
    // пунктир .1 / 6 с круглыми концами — это точки каждые 6.1
    for (final m in ms) {
      for (var d = shift % 6.1; d <= m.length; d += 6.1) {
        final t = m.getTangentForOffset(math.min(d + .05, m.length));
        if (t != null) canvas.drawCircle(t.position, 1.2, paint);
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final offP = Paint()..color = off;
    final onP = Paint()..color = onColor;
    final shift = 12.2 * flow.value;
    for (var i = 0; i < _geos.length; i++) {
      if (!on.contains(i)) _dots(canvas, _metrics[i], 0, offP);
    }
    for (var i = 0; i < _geos.length; i++) {
      if (on.contains(i)) _dots(canvas, _metrics[i], shift, onP);
    }
    for (var i = 0; i < _geos.length; i++) {
      final pt = on.contains(i) ? onP : offP;
      canvas.drawCircle(_geos[i].a, 3.6, pt);
      canvas.drawCircle(_geos[i].b, 3.6, pt);
    }
  }

  @override
  bool shouldRepaint(_EdgePaint o) => o.off != off || o.onColor != onColor || !(o.on.length == on.length && o.on.containsAll(on));
}

// Сетка точек фона, как radial-gradient 22 px.
class _Dots extends CustomPainter {
  _Dots(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final pt = Paint()..color = color;
    for (var x = 11.0; x < size.width; x += 22) {
      for (var y = 11.0; y < size.height; y += 22) {
        canvas.drawCircle(Offset(x, y), 1.1, pt);
      }
    }
  }

  @override
  bool shouldRepaint(_Dots o) => o.color != color;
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

// ---- Линейные значки: тот же SVG, что и в веб-версии (viewBox 24) ----
class _Ico extends StatelessWidget {
  const _Ico(this.svg, {this.size = 18, this.color, this.stroke = 1.8, this.box = 24, this.fill = .22, this.solid = false});
  final String svg;
  final double size, stroke, box, fill;
  final Color? color;
  final bool solid;
  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.square(size),
      painter: _IcoPaint(svg, color ?? DefaultTextStyle.of(context).style.color ?? context.pal.ink, stroke, box, fill, solid));
}

class _IcoPaint extends CustomPainter {
  _IcoPaint(this.svg, this.color, this.stroke, this.box, this.fill, this.solid);
  final String svg;
  final Color color;
  final double stroke, box, fill;
  final bool solid;
  static final _cache = <String, List<(Path, String, double?)>>{};
  @override
  void paint(Canvas canvas, Size size) {
    final els = _cache.putIfAbsent(svg, () => _parseSvg(svg));
    canvas.save();
    canvas.scale(size.width / box, size.height / box);
    for (final (p, kind0, w) in els) {
      final kind = solid && kind0 == 'stroke' ? 'both' : kind0;
      final paint = Paint()..color = color..isAntiAlias = true;
      if (kind == 'fill' || kind == 'both') {
        canvas.drawPath(p, Paint()..color = color..style = PaintingStyle.fill);
      }
      if (kind == 'fill') {
      } else if (kind == 'soft') {
        canvas.drawPath(p, paint..style = PaintingStyle.fill..color = color.withValues(alpha: fill));
      } else if ((w ?? stroke) > 0) {
        canvas.drawPath(p, paint..style = PaintingStyle.stroke..strokeWidth = w ?? stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
      }
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(_IcoPaint o) => o.svg != svg || o.color != color || o.stroke != stroke || o.solid != solid;
}

List<(Path, String, double?)> _parseSvg(String s) {
  final out = <(Path, String, double?)>[];
  for (final m in RegExp(r'<(path|circle|rect|line|polyline|polygon|ellipse)\b([^>]*?)/?>').allMatches(s)) {
    final a = <String, String>{for (final x in RegExp(r'([\w-]+)="([^"]*)"').allMatches(m.group(2)!)) x.group(1)!: x.group(2)!};
    double n(String k, [double d = 0]) => double.tryParse(a[k] ?? '') ?? d;
    Path p;
    switch (m.group(1)) {
      case 'path':
        p = _svgPath(a['d'] ?? '');
      case 'circle':
        p = Path()..addOval(Rect.fromCircle(center: Offset(n('cx'), n('cy')), radius: n('r')));
      case 'ellipse':
        p = Path()..addOval(Rect.fromCenter(center: Offset(n('cx'), n('cy')), width: n('rx') * 2, height: n('ry') * 2));
      case 'rect':
        final r = n('rx', n('ry'));
        p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(n('x'), n('y'), n('width'), n('height')), Radius.circular(r)));
      case 'line':
        p = Path()..moveTo(n('x1'), n('y1'))..lineTo(n('x2'), n('y2'));
      default:
        final pts = RegExp(r'-?\d*\.?\d+').allMatches(a['points'] ?? '').map((x) => double.parse(x.group(0)!)).toList();
        p = Path();
        for (var i = 0; i + 1 < pts.length; i += 2) {
          i == 0 ? p.moveTo(pts[i], pts[i + 1]) : p.lineTo(pts[i], pts[i + 1]);
        }
        if (m.group(1) == 'polygon') p.close();
    }
    final cls = a['class'] ?? '', fillA = a['fill'] ?? '';
    final cl = cls.split(' ');
    final sw = double.tryParse(a['stroke-width'] ?? '');
    if (fillA == 'currentColor' || cl.contains('fi')) {
      out.add((p, 'both', sw));
    } else if (cl.contains('f')) {
      out.add((p, 'soft', null));
      out.add((p, 'stroke', sw));
    } else {
      out.add((p, 'stroke', sw));
    }
  }
  return out;
}

Path _svgPath(String d) {
  final path = Path();
  var i = 0;
  String cmd = 'M';
  var cur = Offset.zero, start = Offset.zero, ctrl = Offset.zero;
  bool isCmd() => i < d.length && RegExp(r'[A-Za-z]').hasMatch(d[i]);
  void skip() {
    while (i < d.length && (d[i] == ' ' || d[i] == ',' || d[i] == '\n' || d[i] == '\t')) {
      i++;
    }
  }
  double n() {
    skip();
    final m = RegExp(r'[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?').matchAsPrefix(d, i);
    if (m == null) {
      i = d.length;
      return 0;
    }
    i = m.end;
    return double.parse(m.group(0)!);
  }
  bool flag() {
    skip();
    final c = d[i++];
    return c == '1';
  }
  while (true) {
    skip();
    if (i >= d.length) break;
    if (isCmd()) cmd = d[i++];
    final rel = cmd == cmd.toLowerCase();
    final base = rel ? cur : Offset.zero;
    final u = cmd.toUpperCase();
    var nc = cur;
    switch (u) {
      case 'M':
        cur = base + Offset(n(), n());
        start = cur;
        path.moveTo(cur.dx, cur.dy);
        cmd = rel ? 'l' : 'L';
        ctrl = cur;
        continue;
      case 'L':
        cur = base + Offset(n(), n());
        path.lineTo(cur.dx, cur.dy);
      case 'H':
        cur = Offset((rel ? cur.dx : 0) + n(), cur.dy);
        path.lineTo(cur.dx, cur.dy);
      case 'V':
        cur = Offset(cur.dx, (rel ? cur.dy : 0) + n());
        path.lineTo(cur.dx, cur.dy);
      case 'C':
        final a = base + Offset(n(), n()), b = base + Offset(n(), n()), e = base + Offset(n(), n());
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, e.dx, e.dy);
        ctrl = b;
        cur = e;
        continue;
      case 'S':
        final a = cur * 2 - ctrl, b = base + Offset(n(), n()), e = base + Offset(n(), n());
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, e.dx, e.dy);
        ctrl = b;
        cur = e;
        continue;
      case 'Q':
        final a = base + Offset(n(), n()), e = base + Offset(n(), n());
        path.quadraticBezierTo(a.dx, a.dy, e.dx, e.dy);
        ctrl = a;
        cur = e;
        continue;
      case 'T':
        final a = cur * 2 - ctrl, e = base + Offset(n(), n());
        path.quadraticBezierTo(a.dx, a.dy, e.dx, e.dy);
        ctrl = a;
        cur = e;
        continue;
      case 'A':
        final rx = n(), ry = n(), rot = n(), large = flag(), sweep = flag();
        final e = base + Offset(n(), n());
        path.arcToPoint(e, radius: Radius.elliptical(rx, ry), rotation: rot, largeArc: large, clockwise: sweep);
        cur = e;
      case 'Z':
        path.close();
        cur = start;
      default:
        i++;
    }
    nc = cur;
    ctrl = nc;
  }
  return path;
}
