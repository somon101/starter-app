// Меню действий: круглая кнопка «…», под ней меню — изменить, заблокировать и красное «Удалить». Нужен tokens.dart.
// «Удалить» сначала спрашивает подтверждение прямо в меню.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum ActionsMenuState { open, shut, del }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

class ActionsMenu extends StatefulWidget {
  const ActionsMenu({super.key, this.state = ActionsMenuState.open, this.onAction});
  final ActionsMenuState state;
  final ValueChanged<String>? onAction;
  @override
  State<ActionsMenu> createState() => _ActionsMenuState();
}

class _ActionsMenuState extends State<ActionsMenu> {
  late bool _open, _ask;
  String? _pick;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _open = widget.state != ActionsMenuState.shut;
    _ask = widget.state == ActionsMenuState.del;
    _pick = null;
  }

  @override
  void didUpdateWidget(ActionsMenu o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) _load();
  }

  void _choose(String v) {
    setState(() {
      _pick = v;
      _open = false;
      _ask = false;
    });
    widget.onAction?.call(v);
  }

  static const _more = '<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>';
  static const _ed = '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>';
  static const _blk = '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>';
  static const _tr = '<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final trigger = Semantics(
      button: true,
      label: 'Действия',
      expanded: _open,
      child: _Hover(
        onTap: () => setState(() {
          _open = !_open;
          _ask = false;
        }),
        builder: (h) => Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: _mix(p.ink, p.card2, h ? .12 : .08)),
          child: _Ico(_more, size: 20, color: p.ink),
        ),
      ),
    );
    Widget menu(double w) {
      final box = Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.line),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 32, offset: const Offset(0, 14))],
        ),
        child: _ask
            ? Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Удалить запись?', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.5, color: p.ink)),
                  const SizedBox(height: 4),
                  Text('Это действие нельзя отменить.', style: TextStyle(fontSize: 13, height: 1.4, color: p.mut)),
                  const SizedBox(height: 12),
                  Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
                    _Pill(label: 'Отмена', onTap: () => setState(() => _ask = false)),
                    _Pill(label: 'Удалить', bad: true, onTap: () => _choose('Запись удалена')),
                  ]),
                ]),
              )
            : IntrinsicWidth(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _Item(icon: _ed, label: 'Изменить', onTap: () => _choose('Изменить')),
                  const SizedBox(height: 3),
                  _Item(icon: _blk, label: 'Заблокировать', onTap: () => _choose('Заблокировать')),
                  const SizedBox(height: 3),
                  _Item(icon: _tr, label: 'Удалить', bad: true, onTap: () => setState(() => _ask = true)),
                ]),
              ),
      );
      if (_ask) return Center(child: SizedBox(width: w < 270 ? w : 270, child: box));
      return Align(
        alignment: Alignment.centerRight,
        child: Padding(padding: EdgeInsets.only(right: w * .08), child: ConstrainedBox(constraints: BoxConstraints(minWidth: 170, maxWidth: w * .92), child: box)),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 330),
        child: SizedBox(
          height: 300,
          child: LayoutBuilder(builder: (_, c) {
            final w = c.maxWidth;
            return Stack(children: [
              Positioned.fill(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Align(alignment: Alignment.centerRight, child: Padding(padding: EdgeInsets.only(right: w * .24), child: trigger)),
                  if (_open) ...[const SizedBox(height: 8), _PopIn(child: menu(w))],
                ]),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 18),
                  child: Text(_pick == null ? '' : 'Выбрано: $_pick', textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, height: 1.5, color: p.mut)),
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.label, required this.onTap, this.bad = false});
  final String icon, label;
  final bool bad;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final c = bad ? p.bad : p.ink;
    return _Hover(
      onTap: onTap,
      builder: (h) => Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: _mix(p.ink, p.card, h ? .08 : .03)),
        child: Row(children: [
          _Ico(icon, size: 18, color: c),
          const SizedBox(width: 10),
          Flexible(child: Text(label, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, height: 1.3, color: c))),
        ]),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.onTap, this.bad = false});
  final String label;
  final bool bad;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return _Hover(
      onTap: onTap,
      builder: (h) => Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: bad ? p.bad : p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: bad ? Colors.transparent : p.line)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: bad ? Colors.white : p.ink))]),
      ),
    );
  }
}
class _PopIn extends StatefulWidget {
  const _PopIn({super.key, required this.child});
  final Widget child;
  @override
  State<_PopIn> createState() => _PopInState();
}

class _PopInState extends State<_PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 160))..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, ch) {
          final v = Curves.easeOut.transform(_c.value);
          return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, -4 * (1 - v)), child: ch));
        },
        child: widget.child,
      );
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
