// Меню контакта: карточка человека, под ней меню. Нужен tokens.dart.
// Три быстрые кнопки (написать, позвонить, профиль), статус, переместить, изменить, поделиться и красное «Удалить» с подтверждением.
// Статус выбирается во вложенном списке, точка на аватаре меняет цвет.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum ContactMenuState { open, sub, del, shut }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

class ContactMenu extends StatefulWidget {
  const ContactMenu({super.key, this.state = ContactMenuState.open, this.name = 'Кира Зуева', this.nick = '@kira98', this.onAction});
  final ContactMenuState state;
  final String name, nick;
  final ValueChanged<String>? onAction;
  @override
  State<ContactMenu> createState() => _ContactMenuState();
}

class _ContactMenuState extends State<ContactMenu> {
  int _st = 0;
  late String _view;
  late bool _open;
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _view = switch (widget.state) { ContactMenuState.sub => 'sub', ContactMenuState.del => 'del', _ => 'main' };
    _open = widget.state != ContactMenuState.shut;
    _gone = false;
    _st = 0;
  }

  @override
  void didUpdateWidget(ContactMenu o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) _load();
  }

  static const _msg = '<path d="M4 12a8 8 0 1 1 3.2 6.4L4 19.5l1.1-3.2A8 8 0 0 1 4 12z"/>';
  static const _call = '<path d="M5 4h3.5l1.5 4-2 1.5a11 11 0 0 0 6.5 6.5L16 14l4 1.5V19a1 1 0 0 1-1 1A15 15 0 0 1 4 5a1 1 0 0 1 1-1z"/>';
  static const _openI = '<path d="M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5"/>';
  static const _stI = '<rect x="4" y="4" width="16" height="16" rx="3"/><path d="M8.5 12.2l2.4 2.4 4.6-5"/>';
  static const _mv = '<path d="M4 4v13a2 2 0 0 0 2 2h3M4 9h5"/><rect x="12" y="5" width="8" height="6" rx="1.5"/><rect x="12" y="14" width="8" height="6" rx="1.5"/>';
  static const _sh = '<circle cx="6" cy="12" r="2.5"/><circle cx="17" cy="6" r="2.5"/><circle cx="17" cy="18" r="2.5"/><path d="M8.2 10.8l6.6-3.6M8.2 13.2l6.6 3.6"/>';
  static const _ed = '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>';
  static const _tr = '<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>';
  static const _rt = '<path d="M9 6l6 6-6 6"/>';
  static const _lf = '<path d="M15 6l-6 6 6 6"/>';
  static const _ok = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';

  List<(Color, String)> _sts(Pal p) => [(p.ok, 'В сети'), (p.bad, 'Не беспокоить'), (p.run, 'Нет на месте'), (p.mut, 'Невидимка')];

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    if (_gone) {
      return Center(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(child: Text('Контакт удалён', style: TextStyle(fontSize: 14, color: p.mut))),
            const SizedBox(width: 12),
            _Ghost(label: 'Вернуть', onTap: () => setState(_load)),
          ]),
        ),
      );
    }
    final sts = _sts(p);
    final s = sts[_st];
    final ini = widget.name.split(' ').where((w) => w.isNotEmpty).map((w) => w.characters.first).join().characters.take(2).toString();
    final chip = _Hover(
      onTap: () => setState(() {
        _open = !_open;
        _view = 'main';
      }),
      builder: (h) => Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.line),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 42,
            height: 42,
            child: Stack(clipBehavior: Clip.none, children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(begin: const Alignment(-.5, -.87), end: const Alignment(.5, .87), colors: [_mix(p.orange, Colors.white, .7), p.orange])),
                child: Text(ini, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
              Positioned(
                right: -1,
                bottom: -1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: s.$1, boxShadow: [BoxShadow(color: p.card, spreadRadius: 2)]),
                ),
              ),
            ]),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.2, color: p.ink)),
              Text(widget.nick, style: TextStyle(fontSize: 13, height: 1.5, color: p.mut)),
            ]),
          ),
        ]),
      ),
    );

    Widget item(String icon, String label, {Widget? end, bool bad = false, VoidCallback? onTap, Color? dot}) => _Hover(
          onTap: onTap ?? () => widget.onAction?.call(label),
          builder: (h) => Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: h ? (bad ? p.bad.withValues(alpha: .13) : p.ink.withValues(alpha: .06)) : null),
            child: Row(children: [
              dot != null
                  ? Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: dot)))
                  : _Ico(icon, size: 20, color: bad ? p.bad : p.mut),
              const SizedBox(width: 12),
              Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500, color: bad ? p.bad : p.ink))),
              if (end != null) ...[const SizedBox(width: 12), end],
            ]),
          ),
        );
    Widget hr() => Container(height: 1, margin: const EdgeInsets.symmetric(vertical: 6), color: p.line);

    List<Widget> body;
    if (_view == 'sub') {
      body = [
        item(_lf, 'Статус', onTap: () => setState(() => _view = 'main')),
        hr(),
        for (var i = 0; i < sts.length; i++)
          item('', sts[i].$2, dot: sts[i].$1, end: i == _st ? _Ico(_ok, size: 16, color: p.blue) : null, onTap: () => setState(() {
                _st = i;
                _view = 'main';
              })),
      ];
    } else {
      body = [
        Container(
          padding: const EdgeInsets.only(bottom: 6),
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
          child: Row(children: [
            for (final (i, (ic, t)) in [(_msg, 'Написать'), (_call, 'Позвонить'), (_openI, 'Открыть профиль')].indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Tooltip(
                  message: t,
                  child: Semantics(
                    label: t,
                    child: _Hover(
                      onTap: () => widget.onAction?.call(t),
                      builder: (h) => Container(
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), border: Border.all(color: p.line), color: h ? _mix(p.ink, p.card, .05) : p.card),
                        child: _Ico(ic, size: 20, color: p.ink),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ]),
        ),
        item(_stI, 'Статус',
            onTap: () => setState(() => _view = 'sub'),
            end: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: s.$1)),
              const SizedBox(width: 6),
              Text(s.$2, style: TextStyle(fontSize: 13, color: p.mut)),
              const SizedBox(width: 6),
              _Ico(_rt, size: 16, color: p.mut),
            ])),
        item(_mv, 'Переместить'),
        item(_ed, 'Изменить'),
        item(_sh, 'Поделиться'),
        hr(),
        if (_view == 'del')
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Удалить контакт?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.5, color: p.ink)),
              const SizedBox(height: 4),
              Text('Переписка останется, контакт пропадёт из списка.', style: TextStyle(fontSize: 13, height: 1.5, color: p.mut)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _Btn(label: 'Отмена', onTap: () => setState(() => _view = 'main'))),
                const SizedBox(width: 8),
                Expanded(
                  child: _Btn(
                    label: 'Удалить',
                    bad: true,
                    onTap: () {
                      setState(() => _gone = true);
                      widget.onAction?.call('Удалить');
                    },
                  ),
                ),
              ]),
            ]),
          )
        else
          item(_tr, 'Удалить', bad: true, onTap: () => setState(() => _view = 'del')),
      ];
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: SizedBox(
          width: double.infinity,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(button: true, expanded: _open, child: chip),
          if (_open) ...[
            const SizedBox(height: 8),
            _PopIn(
              key: ValueKey(_open),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.line),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 40, offset: const Offset(0, 18))],
                ),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: body),
              ),
            ),
          ],
        ]),
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({required this.label, required this.onTap, this.bad = false});
  final String label;
  final bool bad;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return _Hover(
      onTap: onTap,
      builder: (h) => Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bad ? p.bad : p.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: bad ? Colors.transparent : p.line)),
        child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: bad ? Colors.white : p.ink)),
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
class _Ghost extends StatefulWidget {
  const _Ghost({required this.label, required this.onTap, this.h = 34, this.font = 13.5});
  final String label;
  final VoidCallback onTap;
  final double h, font;
  @override
  State<_Ghost> createState() => _GhostState();
}

class _GhostState extends State<_Ghost> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          height: widget.h,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: _h ? _mix(p.card, p.ink, .9) : p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [Text(widget.label, maxLines: 1, softWrap: false, style: TextStyle(fontSize: widget.font, fontWeight: FontWeight.w600, color: p.ink))]),
        ),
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
