// Ключи API: карточки ключей с названием, ключом (показать или скрыть), «Скопировать», правами и датой. Нужен tokens.dart.
// Корзина спрашивает подтверждение. «+ Ключ» вверху справа. На узком экране (до 340 px) ключ сокращается.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';

enum ApiKeysState { ok, hide, del, empty }

enum ApiRight { dep, wd, view }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

class ApiKey {
  ApiKey(this.name, this.key, this.rights, this.date, {this.shown = true, this.fresh = false}) : id = _n++;
  static int _n = 0;
  final int id;
  final String name, key, date;
  final List<ApiRight> rights;
  bool shown, fresh;
}

class ApiKeys extends StatefulWidget {
  const ApiKeys({super.key, this.state = ApiKeysState.ok, this.onCreate, this.onDelete});
  final ApiKeysState state;
  final VoidCallback? onCreate;
  final ValueChanged<String>? onDelete;
  @override
  State<ApiKeys> createState() => _ApiKeysState();
}

class _ApiKeysState extends State<ApiKeys> {
  var _keys = <ApiKey>[];
  int _del = -1, _n = 0;
  final _list = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final k = widget.state;
    _keys = k == ApiKeysState.empty
        ? []
        : [
            ApiKey('Основной ключ', 'key_demo_51Hx_0000_a8b9c0d1', [ApiRight.dep, ApiRight.wd, ApiRight.view], '16 января 2026', shown: k != ApiKeysState.hide),
            ApiKey('Только просмотр', 'key_demo_77Ab_0000_p6q7', [ApiRight.view], '15 января 2026', shown: false),
          ];
    _del = k == ApiKeysState.del ? 0 : -1;
    _n = 0;
  }

  @override
  void didUpdateWidget(ApiKeys o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) _load();
  }

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  void _add() {
    final r = math.Random();
    String part() => List.generate(10, (_) => '0123456789abcdefghijklmnopqrstuvwxyz'[r.nextInt(36)]).join();
    setState(() {
      _n++;
      for (final x in _keys) {
        x.fresh = false;
      }
      _keys.insert(0, ApiKey(_n > 1 ? 'Новый ключ $_n' : 'Новый ключ', 'key_demo_${part()}Q${part()}', [ApiRight.view], '14 декабря 2026', fresh: true));
      _del = -1;
    });
    if (_list.hasClients) _list.jumpTo(0);
    widget.onCreate?.call();
  }

  static const _pl = '<path d="M12 5v14M5 12h14"/>';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: LayoutBuilder(builder: (context, c) {
          final narrow = c.maxWidth <= 340;
          return Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(24), border: Border.all(color: p.line)),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 10, 12),
                child: Row(children: [
                  Expanded(child: Text('Ключи API', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, height: 1.5, color: p.ink))),
                  const SizedBox(width: 10),
                  _Hover(
                    onTap: _add,
                    builder: (h) => Container(
                      height: 30,
                      padding: const EdgeInsets.fromLTRB(9, 0, 12, 0),
                      decoration: BoxDecoration(color: h ? _mix(p.ink, p.card, .05) : p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        _Ico(_pl, size: 14, stroke: 2.2, color: p.ink),
                        const SizedBox(width: 4),
                        Text('Ключ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.ink)),
                      ]),
                    ),
                  ),
                ]),
              ),
              SizedBox(
                height: 330,
                child: _keys.isEmpty
                    ? Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
                        child: Padding(
                          padding: EdgeInsets.zero,
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Text('0 ключей', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.5, color: p.ink)),
                            const SizedBox(height: 4),
                            Text('Создайте ключ, чтобы подключить своё приложение', textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, height: 1.5, color: p.mut)),
                          ]),
                        ),
                      ),
                      )
                    : ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                        child: ListView.separated(
                          controller: _list,
                          padding: EdgeInsets.zero,
                          itemCount: _keys.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 6),
                          itemBuilder: (_, i) {
                            final x = _keys[i];
                            return _KeyCard(
                              key: ValueKey(x.id),
                              k: x,
                              narrow: narrow,
                              asking: _del == i,
                              onEye: () => setState(() {
                                x.fresh = false;
                                x.shown = !x.shown;
                              }),
                              onAsk: () => setState(() {
                                x.fresh = false;
                                _del = i;
                              }),
                              onNo: () => setState(() => _del = -1),
                              onYes: () {
                                setState(() {
                                  _keys.removeAt(i);
                                  _del = -1;
                                });
                                widget.onDelete?.call(x.name);
                              },
                            );
                          },
                        ),
                      ),
              ),
            ]),
          );
        }),
      ),
    );
  }
}

class _KeyCard extends StatefulWidget {
  const _KeyCard({super.key, required this.k, required this.narrow, required this.asking, required this.onEye, required this.onAsk, required this.onNo, required this.onYes});
  final ApiKey k;
  final bool narrow, asking;
  final VoidCallback onEye, onAsk, onNo, onYes;
  @override
  State<_KeyCard> createState() => _KeyCardState();
}

class _KeyCardState extends State<_KeyCard> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 300), value: widget.k.fresh ? 0 : 1)..forward();
  bool _copied = false;

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  static const _tr = '<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>';
  static const _eye = '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/>';
  static const _eyeX = '<path d="M3 3l18 18M10.6 6a9.5 9.5 0 0 1 1.4-.1c6 0 9.5 6.6 9.5 6.6a16 16 0 0 1-2.3 3M6.6 6.7C4 8.4 2.5 12 2.5 12S6 18.5 12 18.5c1.6 0 3-.4 4.2-1.1M9.9 9.9a3 3 0 0 0 4.2 4.2"/>';
  static const _cp = '<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>';
  static const _ok = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';

  String _fmt(bool long) {
    final x = widget.k;
    if (!x.shown) return '•' * (long ? 16 : 10);
    final s = x.key;
    return long ? '${s.substring(0, 12)}…${s.substring(s.length - 8)}' : '${s.substring(0, 8)}…${s.substring(s.length - 4)}';
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: widget.k.key)).catchError((_) {});
    setState(() => _copied = true);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final x = widget.k;
    final n = widget.narrow;
    final tags = {ApiRight.dep: (p.ok, 'Пополнение'), ApiRight.wd: (p.bad, 'Вывод'), ApiRight.view: (p.blue, 'Просмотр')};
    final mono = TextStyle(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Menlo', 'Consolas'],
      fontSize: n ? 12.5 : 14,
      fontWeight: FontWeight.w500,
      letterSpacing: x.shown ? (n ? 0 : .14) : (n ? .5 : 1.68),
      color: p.ink,
    );
    final field = Container(
      height: 40,
      padding: EdgeInsets.symmetric(horizontal: n ? 9 : 12),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.line)),
      child: Center(
        widthFactor: 1,
        child: x.shown
            ? Text(_fmt(!n), maxLines: 1, softWrap: false, overflow: TextOverflow.fade, style: mono)
            : _Dots(count: n ? 10 : 16, style: mono, color: p.ink),
      ),
    );
    final eye = _XBtn(icon: x.shown ? _eyeX : _eye, label: x.shown ? 'Скрыть ключ' : 'Показать ключ', tip: x.shown ? 'Скрыть' : 'Показать', color: p.ink, onTap: widget.onEye);
    final cp = _XBtn(icon: _copied ? _ok : _cp, label: 'Скопировать ключ', tip: _copied ? 'Скопировано' : 'Скопировать', color: _copied ? p.ok : p.ink, onTap: _copy);
    final keyRow = n
        ? Wrap(spacing: 4, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [field, eye, cp])
        : Row(children: [Flexible(child: field), const SizedBox(width: 6), eye, const SizedBox(width: 6), cp]);
    final foot = widget.asking
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Удалить ключ? Приложения, которые им пользуются, перестанут работать.', style: TextStyle(fontSize: 13, height: 1.5, color: p.mut)),
            const SizedBox(height: 10),
            Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
              _Pill(label: 'Отмена', onTap: widget.onNo),
              _Pill(label: 'Удалить', bad: true, onTap: widget.onYes),
            ]),
          ])
        : Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 6, children: [
            Wrap(spacing: 4, runSpacing: 4, children: [
              for (final t in x.rights)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), color: _mix(tags[t]!.$1, p.card, .14)),
                  child: Text(tags[t]!.$2, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, height: 1.5, color: tags[t]!.$1)),
                ),
            ]),
            Text('Создан ${x.date}', softWrap: false, style: TextStyle(fontSize: 12.5, height: 1.5, color: p.mut)),
          ]);
    return AnimatedBuilder(
      animation: _in,
      builder: (_, ch) {
        final v = Curves.easeOut.transform(_in.value);
        return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, -4 * (1 - v)), child: ch));
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(x.name, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500, height: 1.5, color: p.ink))),
            const SizedBox(width: 10),
            _XBtn(icon: _tr, label: 'Удалить ключ', onTap: widget.onAsk),
          ]),
          const SizedBox(height: 12),
          keyRow,
          const SizedBox(height: 12),
          foot,
        ]),
      ),
    );
  }
}

/// Скрытый ключ: точки в ширину знаков моноширинного шрифта (как «•••» в HTML, но одного размера на всех устройствах).
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.style, required this.color});
  final int count;
  final TextStyle style;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final st = DefaultTextStyle.of(context).style.merge(style);
    final tp = TextPainter(text: TextSpan(text: '0', style: st.copyWith(letterSpacing: 0)), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout();
    final slot = tp.width + (st.letterSpacing ?? 0);
    final d = (st.fontSize ?? 14) * .3;
    return Semantics(
      label: 'Ключ скрыт',
      child: SizedBox(
        width: slot * count,
        height: tp.height,
        child: Row(children: [
          for (var i = 0; i < count; i++)
            SizedBox(width: slot, child: Align(alignment: Alignment(-1 + 2 * (tp.width / 2) / slot, 0), child: Container(width: d, height: d, decoration: BoxDecoration(shape: BoxShape.circle, color: color)))),
        ]),
      ),
    );
  }
}

class _XBtn extends StatefulWidget {
  const _XBtn({required this.icon, required this.label, required this.onTap, this.tip, this.color});
  final String icon, label;
  final String? tip;
  final Color? color;
  final VoidCallback onTap;
  @override
  State<_XBtn> createState() => _XBtnState();
}

class _XBtnState extends State<_XBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final b = Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), color: _h ? p.ink.withValues(alpha: .07) : null),
            child: _Ico(widget.icon, size: 18, color: widget.color ?? (_h ? p.ink : p.mut)),
          ),
        ),
      ),
    );
    return widget.tip == null ? b : Tooltip(message: widget.tip!, waitDuration: const Duration(milliseconds: 500), child: b);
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
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: bad ? p.bad : p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: bad ? Colors.transparent : p.line)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: bad ? Colors.white : p.ink))]),
      ),
    );
  }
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
