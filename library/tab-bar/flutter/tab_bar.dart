// Панель вкладок: плавающее меню снизу. «Подписи» — значок и подпись, «Точка» — только значки и точка под выбранным. Нужен tokens.dart.
// Подписи не влезают: шрифт меньше, потом подпись остаётся только у выбранного, метка «Новое» становится точкой.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum TabBarStyle { labels, dot }

class TabItem {
  const TabItem(this.fill, this.icon, this.label, {this.isNew = false});
  final String fill, icon, label;
  final bool isNew;
}

const _home = TabItem('M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-4v-6h-6v6H5a1 1 0 0 1-1-1z', '<path d="M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-4v-6h-6v6H5a1 1 0 0 1-1-1z"/>', 'Главная');
const tabsLabels = [
  _home,
  TabItem('M7 3h10a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2z', '<path d="M7 3h10a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM9 8h6M9 12h6M9 16h3"/>', 'Файлы'),
  TabItem('', '<path d="M4 8h15l-3.5-3.5M20 16H5l3.5 3.5"/>', 'Обмен'),
  TabItem('M7 4h10l4 5-9 11L3 9z', '<path d="M7 4h10l4 5-9 11L3 9zM3 9h18M9.5 4L12 9l2.5-5M12 9v11"/>', 'Доход', isNew: true),
  TabItem('M12 2.8l1.7 2.4 2.9-.6.6 2.9 2.4 1.7-1.3 2.8 1.3 2.8-2.4 1.7-.6 2.9-2.9-.6L12 21.2l-1.7-2.4-2.9.6-.6-2.9L4.4 14.8 5.7 12 4.4 9.2l2.4-1.7.6-2.9 2.9.6z',
      '<path d="M12 2.8l1.7 2.4 2.9-.6.6 2.9 2.4 1.7-1.3 2.8 1.3 2.8-2.4 1.7-.6 2.9-2.9-.6L12 21.2l-1.7-2.4-2.9.6-.6-2.9L4.4 14.8 5.7 12 4.4 9.2l2.4-1.7.6-2.9 2.9.6z"/><circle cx="12" cy="12" r="3"/>', 'Настройки'),
];
const tabsDot = [
  _home,
  TabItem('M12 20s-7.5-4.6-7.5-10.2A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 7.5 2.8C19.5 15.4 12 20 12 20z', '<path d="M12 20s-7.5-4.6-7.5-10.2A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 7.5 2.8C19.5 15.4 12 20 12 20z"/>', 'Избранное'),
  TabItem('M11 4.5a6.5 6.5 0 1 1 0 13 6.5 6.5 0 0 1 0-13z', '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>', 'Поиск'),
  TabItem('M12 3a9 9 0 1 1 0 18 9 9 0 0 1 0-18z', '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="10" r="3"/><path d="M6.6 18.4a6.5 6.5 0 0 1 10.8 0"/>', 'Профиль'),
];

class StudioTabBar extends StatefulWidget {
  const StudioTabBar({super.key, this.style = TabBarStyle.labels, this.items, this.onChanged});
  final TabBarStyle style;
  final List<TabItem>? items;
  final ValueChanged<int>? onChanged;
  @override
  State<StudioTabBar> createState() => _StudioTabBarState();
}

class _StudioTabBarState extends State<StudioTabBar> {
  int _on = 0;
  final _seen = <int>{};

  List<TabItem> get _items => widget.items ?? (widget.style == TabBarStyle.labels ? tabsLabels : tabsDot);

  @override
  void didUpdateWidget(StudioTabBar o) {
    super.didUpdateWidget(o);
    if (o.style != widget.style) {
      _on = 0;
      _seen.clear();
    }
  }

  void _tap(int i) {
    setState(() {
      _on = i;
      _seen.add(i);
    });
    widget.onChanged?.call(i);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final a = widget.style == TabBarStyle.labels;
    final items = _items;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: a ? 440 : 420),
        child: Container(
          height: a ? 96 : 76,
          padding: EdgeInsets.symmetric(horizontal: a ? 10 : 14),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(a ? 30 : 99),
            border: Border.all(color: p.line),
            boxShadow: a
                ? [BoxShadow(color: Colors.black.withValues(alpha: .3), blurRadius: 40, offset: const Offset(0, 16))]
                : [BoxShadow(color: Colors.black.withValues(alpha: .28), blurRadius: 40, offset: const Offset(0, 18)), BoxShadow(color: Colors.black.withValues(alpha: .1), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: LayoutBuilder(builder: (context, b) {
            // не влезают подписи: шрифт меньше, потом подпись только у выбранного
            var font = 12.5;
            var onlyActive = false;
            if (a) {
              final base = DefaultTextStyle.of(context).style;
              final scale = MediaQuery.textScalerOf(context);
              double need(double f) => items
                  .map((t) => (TextPainter(text: TextSpan(text: t.label, style: base.merge(TextStyle(fontSize: f, fontWeight: FontWeight.w600, height: 1))), textDirection: TextDirection.ltr, textScaler: scale)..layout()).width)
                  .reduce((x, y) => x > y ? x : y);
              final cell = b.maxWidth / items.length;
              if (need(12.5) > cell) {
                font = 11.5;
                if (need(11.5) > cell) onlyActive = true;
              }
            }
            final flex = [for (var i = 0; i < items.length; i++) onlyActive && i == _on ? 22 : 10];
            final total = flex.reduce((x, y) => x + y);
            var left = 0.0;
            for (var i = 0; i < _on; i++) {
              left += b.maxWidth * flex[i] / total;
            }
            final dotX = left + b.maxWidth * flex[_on] / total / 2 - 3;
            return Stack(clipBehavior: Clip.none, children: [
              Row(children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    flex: flex[i],
                    child: _Tab(
                      item: items[i],
                      on: i == _on,
                      labels: a,
                      font: font,
                      showLabel: a && (!onlyActive || i == _on),
                      badge: items[i].isNew && !_seen.contains(i) ? (onlyActive ? _Badge.dot : _Badge.word) : _Badge.none,
                      onTap: () => _tap(i),
                    ),
                  ),
              ]),
              if (!a)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 350),
                  curve: const Cubic(.3, .8, .3, 1.1),
                  left: dotX,
                  bottom: 15,
                  child: Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: p.orange)),
                ),
            ]);
          }),
        ),
      ),
    );
  }
}

enum _Badge { none, word, dot }

class _Tab extends StatefulWidget {
  const _Tab({required this.item, required this.on, required this.labels, required this.font, required this.showLabel, required this.badge, required this.onTap});
  final TabItem item;
  final bool on, labels, showLabel;
  final double font;
  final _Badge badge;
  final VoidCallback onTap;
  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final on = widget.on;
    final c = on ? (widget.labels ? p.ink : p.orange) : _h ? p.ink : p.mut;
    final it = widget.item;
    final svg = '${it.fill.isEmpty ? '' : '<path class="f" d="${it.fill}"/>'}${it.icon}';
    return Semantics(
      button: true,
      selected: on,
      label: it.label,
      child: Tooltip(
        message: it.label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _h = true),
          onExit: (_) => setState(() => _h = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Stack(clipBehavior: Clip.none, children: [
                AnimatedSlide(
                  duration: const Duration(milliseconds: 300),
                  curve: const Cubic(.3, .8, .3, 1.1),
                  offset: Offset(0, !widget.labels && on ? -4 / 24 : 0),
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: c),
                    duration: const Duration(milliseconds: 200),
                    builder: (_, col, __) => _Ico(svg, size: 24, color: col, fill: on ? .28 : 0),
                  ),
                ),
                if (widget.badge == _Badge.word) const Positioned(left: 12, top: -13, child: _New(word: true)),
                if (widget.badge == _Badge.dot) const Positioned(right: -5, top: -4, child: _New(word: false)),
              ]),
              if (widget.showLabel) ...[
                const SizedBox(height: 7),
                Text(it.label, maxLines: 1, softWrap: false, style: TextStyle(fontSize: widget.font, fontWeight: FontWeight.w600, height: 1, color: c)),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

class _New extends StatefulWidget {
  const _New({required this.word});
  final bool word;
  @override
  State<_New> createState() => _NewState();
}

class _NewState extends State<_New> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Tooltip(
      message: 'Новый раздел',
      child: AnimatedBuilder(
        animation: _a,
        builder: (_, __) {
          final t = Curves.easeInOut.transform(_a.value);
          final glow = Color.lerp(p.plan.withValues(alpha: .7), p.pink.withValues(alpha: .8), t)!;
          return Container(
            width: widget.word ? null : 10,
            height: widget.word ? null : 10,
            padding: widget.word ? const EdgeInsets.symmetric(horizontal: 7, vertical: 3) : null,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              gradient: LinearGradient(colors: [p.pink, p.plan]),
              boxShadow: [BoxShadow(color: glow, blurRadius: 14 + 8 * t)],
            ),
            child: widget.word ? const Text('Новое', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, height: 1.1, letterSpacing: .21, color: Colors.white)) : null,
          );
        },
      ),
    );
  }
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
