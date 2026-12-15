// Карточка специалиста: состояние с цветной точкой и местное время, фото и имя, две кнопки. Нужен tokens.dart.
// «Нанять» отправляет запрос, «Скопировать почту» кладёт адрес в буфер. До 330 px кнопки встают в столбик.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';

enum SpecialistState { free, busy, off, copied }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

const _clk = '<circle cx="12" cy="13" r="7.5"/><path d="M12 9.5V13l2.5 1.5M5 4.5L3 6.5M19 4.5l2 2"/>';
const _hire = '<circle cx="12" cy="12" r="9"/><path d="M12 8v8M8 12h8"/>';
const _ok = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';
const _cp = '<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>';

class SpecialistCard extends StatefulWidget {
  const SpecialistCard({
    super.key,
    this.state = SpecialistState.free,
    this.name = 'Тимур Алиев',
    this.role = 'Дизайнер продукта',
    this.email = 'timur@example.com',
    this.onHire,
  });
  final SpecialistState state;
  final String name, role, email;
  final VoidCallback? onHire;
  @override
  State<SpecialistCard> createState() => _SpecialistCardState();
}

class _SpecialistCardState extends State<SpecialistCard> {
  bool _hired = false, _copied = false;
  Timer? _clock, _back;
  String _time = '';

  @override
  void initState() {
    super.initState();
    _reset();
    _tick();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) => _tick());
  }

  @override
  void didUpdateWidget(SpecialistCard old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _reset();
  }

  void _reset() {
    _back?.cancel();
    _hired = false;
    _copied = widget.state == SpecialistState.copied;
    if (_copied) Clipboard.setData(ClipboardData(text: widget.email)).catchError((_) {});
  }

  void _tick() {
    final n = DateTime.now();
    final t = '${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')}';
    if (t != _time) setState(() => _time = t);
  }

  @override
  void dispose() {
    _clock?.cancel();
    _back?.cancel();
    super.dispose();
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: widget.email)).catchError((_) {});
    _back?.cancel();
    setState(() => _copied = true);
    _back = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final busy = widget.state == SpecialistState.busy;
    final (Color s, String st) = switch (widget.state) {
      SpecialistState.busy => (p.orange, 'Занят до марта'),
      SpecialistState.off => (p.mut, 'Не в сети'),
      _ => (p.ok, 'Открыт для работы'),
    };
    final ini = widget.name.split(' ').where((w) => w.isNotEmpty).map((w) => w[0]).join().characters.take(2).toString();

    final top = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, color: s, boxShadow: [BoxShadow(color: s, blurRadius: 8)])),
          const SizedBox(width: 8),
          Flexible(child: Text(st)),
        ]),
        Tooltip(
          message: 'Время у специалиста',
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _Ico(_clk, size: 16, color: p.mut),
            const SizedBox(width: 5),
            Text(_time, softWrap: false, style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()])),
          ]),
        ),
      ],
    );

    final me = Row(children: [
      Container(
        width: 58,
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(begin: const Alignment(-.5, -.87), end: const Alignment(.5, .87), colors: [_mix(p.orange, Colors.white, .7), p.orange]),
        ),
        child: Text(ini, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white, height: 1.21)),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500)),
          Text(widget.role, style: TextStyle(fontSize: 14, color: p.mut)),
        ]),
      ),
    ]);

    final hire = _Btn(
      icon: _hired ? _ok : _hire,
      label: _hired ? (busy ? 'Вы в очереди' : 'Запрос отправлен') : (busy ? 'Записаться' : 'Нанять'),
      done: _hired,
      onTap: () {
        if (!_hired) widget.onHire?.call();
        setState(() => _hired = true);
      },
    );
    final mail = _Btn(icon: _copied ? _ok : _cp, label: _copied ? 'Почта скопирована' : 'Скопировать почту', done: _copied, onTap: _copy);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: LayoutBuilder(builder: (context, c) {
          final one = c.maxWidth <= 330;
          return DefaultTextStyle.merge(
            style: TextStyle(fontSize: 15, height: 1.5, color: p.ink),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_mix(p.ink, p.card, .04), p.card]),
                border: Border.all(color: p.line),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .26), blurRadius: 30, offset: const Offset(0, 14))],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                DefaultTextStyle.merge(style: TextStyle(fontSize: 13.5, color: p.mut), child: top),
                const SizedBox(height: 16),
                me,
                const SizedBox(height: 16),
                if (one) ...[hire, const SizedBox(height: 12), mail]
                else
                  IntrinsicHeight(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Expanded(child: hire),
                      const SizedBox(width: 12),
                      Expanded(child: mail),
                    ]),
                  ),
              ]),
            ),
          );
        }),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({required this.icon, required this.label, required this.done, required this.onTap});
  final String icon, label;
  final bool done;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final fg = done ? p.ok : p.ink;
    return _Hover(
      onTap: onTap,
      builder: (h) => CustomPaint(
        foregroundPainter: _TopHi(Colors.white.withValues(alpha: .08), 14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.line),
            color: _mix(p.ink, p.card, h ? .13 : .09),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _Ico(icon, size: 18, color: fg),
            const SizedBox(width: 8),
            Flexible(child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.21, color: fg))),
          ]),
        ),
      ),
    );
  }
}

// Светлая полоска сверху внутри рамки (как inset 0 1px 0).
class _TopHi extends CustomPainter {
  _TopHi(this.color, this.radius);
  final Color color;
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius((Offset.zero & size).deflate(1), Radius.circular(radius - 1));
    final band = Path.combine(PathOperation.difference, Path()..addRRect(r), Path()..addRRect(r.shift(const Offset(0, 1))));
    canvas.drawPath(band, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TopHi o) => o.color != color;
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
