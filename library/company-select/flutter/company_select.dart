// Выбор компании: поле «Выберите компанию», в меню поиск по списку. Нужен tokens.dart.
// Длинные названия переносятся. Ничего не нашлось — «0 компаний» и подсказка.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum CompanySelectState { open, find, empty, pick }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

const demoCompanies = ['ООО «Пикселс Студио»', 'ООО «Северный ветер»', 'ООО «Тевавой»', 'ООО «Глобал Инновейтив Солюшнс»', 'ООО «Ромашка»', 'АО «Вектор»'];

class CompanySelect extends StatefulWidget {
  const CompanySelect({super.key, this.state = CompanySelectState.open, this.items = demoCompanies, this.onPick});
  final CompanySelectState state;
  final List<String> items;
  final ValueChanged<String>? onPick;
  @override
  State<CompanySelect> createState() => _CompanySelectState();
}

class _CompanySelectState extends State<CompanySelect> {
  late bool _open;
  bool _ask = false;
  String? _pick;
  String? get _result => null;
  final _q = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
    _q.addListener(() => setState(() {}));
  }

  void _load() {
    final k = widget.state;
    _open = k != CompanySelectState.pick;
    _pick = k == CompanySelectState.pick ? widget.items.first : null;
    _q.text = k == CompanySelectState.find ? 'вет' : k == CompanySelectState.empty ? 'Альфа' : '';
  }

  @override
  void didUpdateWidget(CompanySelect o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) _load();
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  static const _sr = '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>';
  static const _ud = '<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>';

  Widget _box(Pal p, Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.line),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 32, offset: const Offset(0, 14))],
        ),
        child: child,
      );

  Widget _trigger(Pal p, List<Widget> children) => Semantics(
        button: true,
        expanded: _open,
        child: _Hover(
          onTap: () => setState(() {
            _open = !_open;
            _ask = false;
          }),
          builder: (h) => Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: _mix(p.ink, p.card2, h ? .12 : .08)),
            child: Row(children: children),
          ),
        ),
      );

  Widget _frame(Pal p, Widget trigger, Widget? menu, {bool up = false}) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: SizedBox(
            height: 300,
            child: Stack(children: [
              Positioned.fill(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (up && menu != null) ...[_PopIn(child: menu), const SizedBox(height: 8)],
                  trigger,
                  if (!up && menu != null) ...[const SizedBox(height: 8), _PopIn(child: menu)],
                ]),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 18),
                  child: Text(_result ?? '', textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, height: 1.5, color: p.mut)),
                ),
              ),
            ]),
          ),
        ),
      );

  Widget _confirm(Pal p, String t, String d, String yes, VoidCallback onYes) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.5, color: p.ink)),
          const SizedBox(height: 4),
          Text(d, style: TextStyle(fontSize: 13, height: 1.4, color: p.mut)),
          const SizedBox(height: 12),
          Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
            _Pill(label: 'Отмена', onTap: () => setState(() => _ask = false)),
            _Pill(label: yes, bad: true, onTap: onYes),
          ]),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final trigger = _trigger(p, [
      Expanded(
        child: Text(_pick ?? 'Выберите компанию',
            style: TextStyle(fontSize: 15, fontWeight: _pick == null ? FontWeight.w500 : FontWeight.w600, height: 1.3, color: _pick == null ? p.mut : p.ink)),
      ),
      const SizedBox(width: 10),
      _Ico(_ud, size: 18, color: p.mut),
    ]);
    final q = _q.text.toLowerCase();
    final f = widget.items.where((c) => c.toLowerCase().contains(q)).toList();
    final menu = !_open
        ? null
        : _box(
            p,
            Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: _mix(p.orange, p.card2, .07)),
                child: Row(children: [
                  _Ico(_sr, size: 16, color: p.mut),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _q,
                      cursorColor: p.ink,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.ink),
                      decoration: InputDecoration.collapsed(hintText: 'Поиск', hintStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.mut)),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 170),
                child: f.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text('0 компаний', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.5, color: p.ink)),
                          Text('Проверьте название или очистите поиск', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, height: 1.5, color: p.mut)),
                        ]),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: f.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 3),
                        itemBuilder: (_, i) => _Opt(
                          label: f[i],
                          on: f[i] == _pick,
                          onTap: () {
                            setState(() {
                              _pick = f[i];
                              _open = false;
                            });
                            widget.onPick?.call(f[i]);
                          },
                        ),
                      ),
              ),
            ]),
          );
    return _frame(p, trigger, menu);
  }
}

class _Opt extends StatelessWidget {
  const _Opt({required this.label, required this.on, required this.onTap});
  final String label;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return _Hover(
      onTap: onTap,
      builder: (h) => Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: _mix(p.ink, p.card, h ? .08 : .03)),
        child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.3, color: on ? p.blue : p.ink)),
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
