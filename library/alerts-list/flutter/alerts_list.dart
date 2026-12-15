// Уведомления: карточки-сообщения со значком, заголовком, пояснением и крестиком. Нужен tokens.dart.
// Новое появляется сверху и само закрывается через 5 секунд (полоска внизу тает). Закрыли все — «0 уведомлений» и подсказка.
import 'dart:async';
import 'package:flutter/material.dart';
import 'tokens.dart';

enum AlertsState { all, live, long, empty }

enum AlertKind { info, ok, warn, err }

class AlertMsg {
  const AlertMsg(this.kind, this.title, this.text, {this.action});
  final AlertKind kind;
  final String title, text;
  final String? action;
}

const demoAlerts = [
  AlertMsg(AlertKind.info, 'Доступно обновление', 'Новая версия Студии готова к установке.'),
  AlertMsg(AlertKind.ok, 'Изменения сохранены', 'Макет отправлен, Студия примет его сама.'),
  AlertMsg(AlertKind.warn, 'Мало места на диске', 'Осталось 2 ГБ, удалите старые сборки.'),
  AlertMsg(AlertKind.err, 'Не удалось отправить', 'Нет связи с GitHub, попробуем ещё раз.'),
];

class AlertsList extends StatefulWidget {
  const AlertsList({super.key, this.state = AlertsState.all});
  final AlertsState state;
  @override
  State<AlertsList> createState() => _AlertsListState();
}

class _Item {
  _Item(this.id, this.msg, {this.timed = false, this.fresh = false});
  final int id;
  final AlertMsg msg;
  final bool timed, fresh;
  bool out = false;
}

class _AlertsListState extends State<AlertsList> {
  late AlertsState _st = widget.state;
  final _items = <_Item>[];
  int _id = 0, _n = 0;
  Timer? _live;
  final _timers = <Timer>[];

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _live?.cancel();
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    _items.clear();
    switch (_st) {
      case AlertsState.all:
        _items.addAll(demoAlerts.map((m) => _Item(_id++, m)));
      case AlertsState.long:
        _items.add(_Item(_id++, const AlertMsg(AlertKind.err, 'Не удалось отправить изменения в репозиторий',
            'GitHub не ответил за 30 секунд. Изменения сохранены у вас в папке, ничего не потеряно. Проверьте интернет и нажмите «Повторить».', action: 'Повторить')));
        _items.add(_Item(_id++, demoAlerts[1]));
      case AlertsState.live:
        _add();
      case AlertsState.empty:
        break;
    }
  }

  void _add() {
    if (!mounted) return;
    final it = _Item(_id++, demoAlerts[_n++ % 4], timed: true, fresh: true);
    setState(() => _items.insert(0, it));
    _timers.add(Timer(const Duration(seconds: 5), () => _close(it)));
    final shown = _items.where((x) => !x.out).toList();
    if (shown.length > 3) _close(shown.last);
    _live = Timer(const Duration(milliseconds: 1700), _add);
  }

  void _close(_Item it) {
    if (!mounted || it.out || !_items.contains(it)) return;
    setState(() => it.out = true);
  }

  void _gone(_Item it) {
    if (!mounted) return;
    setState(() => _items.remove(it));
    if (_st != AlertsState.live && _items.isEmpty) setState(() {});
  }

  void _retry(_Item it) {
    final i = _items.indexOf(it);
    if (i < 0) return;
    setState(() => _items[i] = _Item(_id++, const AlertMsg(AlertKind.ok, 'Изменения отправлены', 'Студия примет обновление сама.'), fresh: true));
  }

  @override
  void didUpdateWidget(AlertsList o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) {
      _st = widget.state;
      _start();
    }
  }

  @override
  void dispose() {
    _live?.cancel();
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final empty = _items.isEmpty && _st != AlertsState.live;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SizedBox(
          height: 344,
          child: empty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('0 уведомлений', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink)),
                      const SizedBox(height: 6),
                      Text('Здесь появятся сообщения о сохранении, обновлениях и ошибках', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, height: 1.5, color: p.mut)),
                      const SizedBox(height: 14),
                      _Pill(label: 'Показать снова', h: 34, pad: 16, font: 13.5, bg: p.card, onTap: () {
                        _st = AlertsState.all;
                        setState(_start);
                      }),
                    ]),
                  ),
                )
              : OverflowBox(
                  alignment: Alignment.topCenter,
                  maxHeight: double.infinity,
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (final it in _items)
                      _Toast(
                        key: ValueKey(it.id),
                        msg: it.msg,
                        timed: it.timed,
                        fresh: it.fresh,
                        out: it.out,
                        onClose: () => _close(it),
                        onGone: () => _gone(it),
                        onAction: () => _retry(it),
                      ),
                  ]),
                ),
        ),
      ),
    );
  }
}

class _Toast extends StatefulWidget {
  const _Toast({super.key, required this.msg, required this.timed, required this.fresh, required this.out, required this.onClose, required this.onGone, required this.onAction});
  final AlertMsg msg;
  final bool timed, fresh, out;
  final VoidCallback onClose, onGone, onAction;
  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 350), value: widget.fresh ? 0 : 1)..forward();
  late final AnimationController _size = AnimationController(vsync: this, duration: const Duration(milliseconds: 250), value: 1);
  late final AnimationController _tm = AnimationController(vsync: this, duration: const Duration(seconds: 5));

  @override
  void initState() {
    super.initState();
    if (widget.timed) _tm.forward();
  }

  @override
  void didUpdateWidget(_Toast o) {
    super.didUpdateWidget(o);
    if (widget.out && !o.out) _size.reverse().then((_) => widget.onGone());
  }

  @override
  void dispose() {
    _in.dispose();
    _size.dispose();
    _tm.dispose();
    super.dispose();
  }

  static const _x = '<path d="M6 6l12 12M18 6L6 18"/>';
  static const _ic = {
    AlertKind.info: '<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>',
    AlertKind.ok: '<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.7 2.7L16 10"/>',
    AlertKind.warn: '<path d="M10.3 4.3a2 2 0 0 1 3.4 0l7.3 12.7a2 2 0 0 1-1.7 3H4.7a2 2 0 0 1-1.7-3z"/><path d="M12 10v4M12 17h.01"/>',
    AlertKind.err: '<circle cx="12" cy="12" r="9"/><path d="M9.5 9.5l5 5M14.5 9.5l-5 5"/>',
  };

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final m = widget.msg;
    final c = switch (m.kind) { AlertKind.info => p.blue, AlertKind.ok => p.ok, AlertKind.warn => p.run, AlertKind.err => p.bad };
    final card = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.line),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .1), blurRadius: 14, offset: const Offset(0, 4))],
      ),
      child: Stack(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Color.lerp(p.card, c, .18)),
              child: _Ico(_ic[m.kind]!, size: 18, color: c),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.3, color: p.ink)),
                  const SizedBox(height: 2),
                  Text(m.text, style: TextStyle(fontSize: 13, height: 1.4, color: p.mut)),
                  if (m.action != null) ...[
                    const SizedBox(height: 10),
                    _Pill(label: m.action!, h: 30, pad: 14, font: 13, bg: p.card2, onTap: widget.onAction),
                  ],
                ]),
              ),
            ),
            const SizedBox(width: 12),
            _CloseBtn(icon: _x, onTap: widget.onClose),
          ]),
        ),
        if (widget.timed)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedBuilder(
              animation: _tm,
              builder: (_, __) => Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(widthFactor: 1 - _tm.value, child: Container(height: 2, color: c))),
            ),
          ),
      ]),
    );
    return SizeTransition(
      sizeFactor: CurvedAnimation(parent: _size, curve: Curves.easeInOut),
      axisAlignment: -1,
      child: FadeTransition(
        opacity: _size,
        child: AnimatedBuilder(
          animation: _in,
          builder: (_, ch) {
            final t = const Cubic(.2, .9, .3, 1.1).transform(_in.value);
            return Opacity(opacity: _in.value, child: Transform.translate(offset: Offset(0, -10 * (1 - t)), child: Transform.scale(scale: .97 + .03 * t, child: ch)));
          },
          child: Padding(padding: const EdgeInsets.only(bottom: 10), child: Semantics(liveRegion: true, child: card)),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.h, required this.pad, required this.font, required this.bg, required this.onTap});
  final String label;
  final double h, pad, font;
  final Color bg;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: h,
          padding: EdgeInsets.symmetric(horizontal: pad),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [Text(label, style: TextStyle(fontSize: font, fontWeight: FontWeight.w600, color: p.ink))]),
        ),
      ),
    );
  }
}

class _CloseBtn extends StatefulWidget {
  const _CloseBtn({required this.icon, required this.onTap});
  final String icon;
  final VoidCallback onTap;
  @override
  State<_CloseBtn> createState() => _CloseBtnState();
}

class _CloseBtnState extends State<_CloseBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      button: true,
      label: 'Закрыть',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: _h ? p.ink.withValues(alpha: .07) : null),
            child: _Ico(widget.icon, size: 18, color: _h ? p.ink : p.mut),
          ),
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
