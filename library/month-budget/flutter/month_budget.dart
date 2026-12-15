// Бюджет на месяц: сколько потрачено из бюджета, полоса по категориям, 4 категории, плашка и «Лимит трат». Нужен tokens.dart.
// Нажатие на категорию выделяет её часть полосы. Превышение — красный хвост полосы и красная плашка.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum MonthBudgetState { ok, near, over, empty }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

// заливка class="f" без обводки, как в веб-версии
const _f = 'class="f" stroke-width="0"';
const _food = '<path $_f d="M4 10h16l-1.6 8.3a2 2 0 0 1-2 1.7H7.6a2 2 0 0 1-2-1.7z"/><path d="M4 10h16l-1.6 8.3a2 2 0 0 1-2 1.7H7.6a2 2 0 0 1-2-1.7zM3 10h18M8 10l3-6M16 10l-3-6M9 13.5v3M12 13.5v3M15 13.5v3"/>';
const _cafe = '<path $_f d="M5 10h11v3.5a5 5 0 0 1-5 5h-1a5 5 0 0 1-5-5z"/><path d="M5 10h11v3.5a5 5 0 0 1-5 5h-1a5 5 0 0 1-5-5zM16 11.5h1.2a2.3 2.3 0 0 1 0 4.6H15.6M4 21h13M8.5 3.5c-.8 1 .8 2 0 3.5M12 3.5c-.8 1 .8 2 0 3.5"/>';
const _car = '<path $_f d="M6 4h12a2 2 0 0 1 2 2v5H4V6a2 2 0 0 1 2-2z"/><path d="M6 4h12a2 2 0 0 1 2 2v11a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V6a2 2 0 0 1 2-2zM4 11h16M7 18v2.5M17 18v2.5M9 7h6M7.5 14.5h.01M16.5 14.5h.01"/>';
const _bag = '<path $_f d="M6 8h12l1 12H5z"/><path d="M6 8h12l1 12a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1zM9 11V7a3 3 0 0 1 6 0v4"/>';
const _fire = '<path $_f d="M12 3c1 3 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3.5 2-4.5.3 1.5 1 2.5 2 3 0-3-1-5.5 1-8.5z"/><path d="M12 3c1 3 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3.5 2-4.5.3 1.5 1 2.5 2 3 0-3-1-5.5 1-8.5z"/>';
const _star = '<path $_f d="M12 3.5l2.6 5.3 5.9.8-4.3 4.1 1 5.8-5.2-2.7-5.2 2.7 1-5.8L3.5 9.6l5.9-.8z"/><path d="M12 3.5l2.6 5.3 5.9.8-4.3 4.1 1 5.8-5.2-2.7-5.2 2.7 1-5.8L3.5 9.6l5.9-.8z"/>';
const _warn = '<path $_f d="M10.3 5a2 2 0 0 1 3.4 0l7 12a2 2 0 0 1-1.7 3H5a2 2 0 0 1-1.7-3z"/><path d="M10.3 5a2 2 0 0 1 3.4 0l7 12a2 2 0 0 1-1.7 3H5a2 2 0 0 1-1.7-3zM12 10v3.5M12 16.5h.01"/>';
const _plus = '<path d="M12 5v14M5 12h14"/>';
const _siren = '<path $_f d="M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15z"/><path d="M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15zM10 20.5a2 2 0 0 0 4 0M12 3v2"/>';

const _cats = [(_food, 'Продукты'), (_cafe, 'Кафе'), (_car, 'Транспорт'), (_bag, 'Покупки')];
const _cap = 1200;

// 1 310 → «1 310» с неразрывным пробелом
String _fmt(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
    b.write(s[i]);
  }
  return b.toString();
}

class MonthBudget extends StatefulWidget {
  const MonthBudget({super.key, this.state = MonthBudgetState.ok, this.onLimit});
  final MonthBudgetState state;
  final ValueChanged<bool>? onLimit;
  @override
  State<MonthBudget> createState() => _MonthBudgetState();
}

class _MonthBudgetState extends State<MonthBudget> with SingleTickerProviderStateMixin {
  late final _grow = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  int? _pick;
  late bool _on;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void didUpdateWidget(MonthBudget old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) setState(_reset);
  }

  void _reset() {
    _pick = null;
    _on = widget.state != MonthBudgetState.empty;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        _grow.value = 1;
      } else {
        _grow.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final st = widget.state;
    final (List<int> v, int sk) = switch (st) {
      MonthBudgetState.ok => (const [300, 150, 120, 80], 7),
      MonthBudgetState.near => (const [520, 310, 180, 70], 12),
      MonthBudgetState.over => (const [610, 390, 190, 120], 0),
      MonthBudgetState.empty => (const [0, 0, 0, 0], 0),
    };
    final (Color m, String mi, String mt, String ms) = switch (st) {
      MonthBudgetState.ok => (p.orange, _star, 'Экономия', 'Траты на 15% ниже среднего'),
      MonthBudgetState.near => (p.run, _warn, 'Осталось 120 \$', 'До конца месяца 9 дней'),
      MonthBudgetState.over => (p.bad, _warn, 'Превышен на 110 \$', 'Лимит предупредил 3 дня назад'),
      MonthBudgetState.empty => (p.mut, _plus, '0 трат в этом месяце', 'Добавьте первую трату, и полоса начнёт заполняться'),
    };
    final colors = [p.ink, p.ok, p.plan, p.orange];
    final sum = v.reduce((a, b) => a + b);
    final light = Theme.of(context).brightness == Brightness.light;
    final over = st == MonthBudgetState.over;
    final base = DefaultTextStyle.of(context).style.merge(TextStyle(fontSize: 15, height: 1.5, color: p.ink, leadingDistribution: TextLeadingDistribution.even));
    const strut = StrutStyle(fontSize: 15, height: 1.5);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: LayoutBuilder(builder: (context, c) {
          final cw = c.maxWidth;
          final head = Row(children: [
            const Expanded(child: Text('Бюджет на месяц', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
            if (sk > 0) ...[
              const SizedBox(width: 10),
              Tooltip(
                message: '$sk дней подряд в рамках бюджета',
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: _mix(p.orange, p.card, .16),
                    border: Border.all(color: p.orange.withValues(alpha: .3)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    _Ico(_fire, size: 14, stroke: 2, color: p.orange),
                    const SizedBox(width: 5),
                    Text(cw <= 360 ? '$sk' : '$sk дней подряд',
                        softWrap: false, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: .345, height: 1.5, color: p.orange)),
                  ]),
                ),
              ),
            ],
          ]);

          final big = TextStyle(fontSize: 44, height: 1, fontWeight: FontWeight.w700, letterSpacing: -.88, fontFeatures: const [FontFeature.tabularFigures()]);
          final small = TextStyle(fontSize: 21, color: p.mut, fontFeatures: const [FontFeature.tabularFigures()]);
          final sumW = LayoutBuilder(builder: (context, sc) {
            final a = '${_fmt(sum)} \$', b = '/ ${_fmt(_cap)} \$';
            double w(String t, TextStyle s) =>
                (TextPainter(text: TextSpan(text: t, style: base.merge(s)), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout()).width;
            final fits = w(a, big) + 8 + w(b, small) <= sc.maxWidth;
            final ta = Text(a, style: big), tb = Text(b, style: small);
            return fits
                ? Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [ta, const SizedBox(width: 8), tb])
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ta, const SizedBox(height: 4), tb]);
          });

          // полоса: доли от бюджета; при превышении красный хвост — то, что сверх лимита
          final sc = math.max(_cap, sum);
          final parts = <(double, Color, bool)>[];
          var used = 0;
          for (var i = 0; i < 4; i++) {
            var x = v[i];
            if (over) {
              x = math.max(0, math.min(x, _cap - used));
              used += x;
            }
            parts.add((x / sc, colors[i], _pick == i));
          }
          if (over) parts.add(((sum - _cap) / sc, p.bad, false));
          final bar = Container(
            height: 22,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: p.ink.withValues(alpha: .06), border: Border.all(color: p.line)),
            child: LayoutBuilder(builder: (context, bc) {
              final room = bc.maxWidth - (parts.length - 1) * 3;
              return AnimatedBuilder(
                animation: _grow,
                builder: (context, _) {
                  final g = const Cubic(.3, .7, .3, 1).transform(_grow.value);
                  return Row(children: [
                    for (var i = 0; i < parts.length; i++) ...[
                      if (i > 0) const SizedBox(width: 3),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: _pick != null && !parts[i].$3 ? .25 : 1,
                        child: Container(
                          width: math.max(0, room * parts[i].$1 * g),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: parts[i].$2),
                        ),
                      ),
                    ],
                  ]);
                },
              );
            }),
          );

          // категории: auto-fill, minmax(170px, 1fr), промежуток 8
          final inner = cw - 2 - 44;
          final cols = math.max(1, ((inner + 8) / 178).floor());
          final chips = [
            for (var i = 0; i < 4; i++)
              _Cat(
                icon: _cats[i].$1,
                name: _cats[i].$2,
                sum: '${_fmt(v[i])} \$',
                color: colors[i],
                on: _pick == i,
                onTap: () => setState(() => _pick = _pick == i ? null : i),
              ),
          ];
          final grid = Column(children: [
            for (var r = 0; r < (4 / cols).ceil(); r++) ...[
              if (r > 0) const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var k = 0; k < cols; k++) ...[
                    if (k > 0) const SizedBox(width: 8),
                    Expanded(child: r * cols + k < 4 ? chips[r * cols + k] : const SizedBox()),
                  ],
                ]),
              ),
            ],
          ]);

          final note = TweenAnimationBuilder<double>(
            key: ValueKey(st),
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            builder: (context, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 4 * (1 - t)), child: child)),
            child: Container(
              constraints: const BoxConstraints(minHeight: 66),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: _mix(m, p.card, .14), border: Border.all(color: m.withValues(alpha: .45))),
              child: Row(children: [
                _Orb(icon: mi, color: m, size: 38, iconSize: 19),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(mt, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: m)),
                    Text(ms, strutStyle: strut, style: TextStyle(fontSize: 12.5, color: _mix(m, p.mut, .7))),
                  ]),
                ),
              ]),
            ),
          );

          final foot = Container(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
            decoration: BoxDecoration(color: _mix(p.card, p.bg, .7), border: Border(top: BorderSide(color: p.line))),
            child: Row(children: [
              _Orb(icon: _siren, color: p.ok, size: 40, iconSize: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  const Text('Лимит трат', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  Text('Предупредить до превышения', strutStyle: strut, style: TextStyle(fontSize: 13, color: p.mut)),
                ]),
              ),
              const SizedBox(width: 12),
              Semantics(
                toggled: _on,
                label: 'Лимит трат',
                child: _Hover(
                  onTap: () {
                    setState(() => _on = !_on);
                    widget.onLimit?.call(_on);
                  },
                  builder: (_) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 58,
                    height: 32,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: _on ? p.ok : p.ink.withValues(alpha: .12)),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      curve: const Cubic(.2, .9, .3, 1.2),
                      alignment: _on ? Alignment.centerRight : Alignment.centerLeft,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: _on ? p.card : p.ink),
                      ),
                    ),
                  ),
                ),
              ),
            ]),
          );

          return DefaultTextStyle(
            style: base,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: p.line),
                boxShadow: [BoxShadow(color: light ? p.ink.withValues(alpha: .12) : p.bg.withValues(alpha: .7), blurRadius: 44, offset: const Offset(0, 20))],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    head,
                    const SizedBox(height: 16),
                    sumW,
                    const SizedBox(height: 16),
                    bar,
                    const SizedBox(height: 16),
                    grid,
                    const SizedBox(height: 16),
                    note,
                  ]),
                ),
                foot,
              ]),
            ),
          );
        }),
      ),
    );
  }
}

class _Cat extends StatelessWidget {
  const _Cat({required this.icon, required this.name, required this.sum, required this.color, required this.on, required this.onTap});
  final String icon, name, sum;
  final Color color;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return _Hover(
      onTap: onTap,
      builder: (h) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: h ? _mix(p.card2, p.ink, .85) : p.card2,
          border: Border.all(color: on ? color : p.line),
        ),
        child: Row(children: [
          _Orb(icon: icon, color: color, size: 32, iconSize: 17),
          const SizedBox(width: 8),
          Expanded(child: Text(name, style: const TextStyle(fontSize: 14, height: 1.2))),
          const SizedBox(width: 8),
          Text(sum, softWrap: false, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()])),
        ]),
      ),
    );
  }
}

// Кружок со значком: градиент цвета, светлая кромка сверху и тонкое кольцо внутри.
class _Orb extends StatelessWidget {
  const _Orb({required this.icon, required this.color, required this.size, required this.iconSize});
  final String icon;
  final Color color;
  final double size, iconSize;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return CustomPaint(
      foregroundPainter: _OrbEdge(Colors.white.withValues(alpha: .12), color.withValues(alpha: .34)),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(begin: const Alignment(-.5, -.87), end: const Alignment(.5, .87), colors: [_mix(color, p.card, .34), _mix(color, p.card, .10)]),
        ),
        child: _Ico(icon, size: iconSize, stroke: 1.6, color: color),
      ),
    );
  }
}

// inset 0 1px 0 (светлая кромка) и inset 0 0 0 1px (кольцо)
class _OrbEdge extends CustomPainter {
  _OrbEdge(this.hi, this.ring);
  final Color hi, ring;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.save();
    canvas.clipPath(Path()..addOval(r));
    canvas.drawPath(Path()..fillType = PathFillType.evenOdd..addRect(r)..addOval(r.shift(const Offset(0, 1))), Paint()..color = hi);
    canvas.restore();
    canvas.drawOval(r.deflate(.5), Paint()..color = ring..style = PaintingStyle.stroke..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_OrbEdge o) => o.hi != hi || o.ring != ring;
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
