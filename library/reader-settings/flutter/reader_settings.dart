// Настройки чтения: панель снизу над текстом книги. Нужен tokens.dart.
// Яркость, размер букв, четыре темы страницы, шрифт, жирный текст, интервал и выравнивание. Текст за панелью меняется сразу.
// «Готово» прячет панель, круглая кнопка «Аа» возвращает её.
import 'package:flutter/material.dart';
import 'tokens.dart';

enum ReaderState { dark, sepia, big, shut }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

class ReaderSettings extends StatefulWidget {
  const ReaderSettings({super.key, this.state = ReaderState.dark});
  final ReaderState state;
  @override
  State<ReaderSettings> createState() => _ReaderSettingsState();
}

class _ReaderSettingsState extends State<ReaderSettings> {
  static const _fs = [14.0, 16.0, 18.0, 21.0];
  static const _lh = [1.35, 1.55, 1.8];
  static const _ta = [TextAlign.left, TextAlign.center, TextAlign.justify];
  static const _ff = [('Системный', 'Inter', <String>[]), ('С засечками', 'serif', ['Georgia', 'Times New Roman']), ('Моноширинный', 'monospace', ['Menlo', 'Consolas'])];
  static const _themes = [('light', 'Светлая'), ('sepia', 'Сепия'), ('gray', 'Серая'), ('dark', 'Тёмная')];
  static const _presets = {
    ReaderState.dark: ('dark', 1, 0, false, 1, 2, 80.0, true),
    ReaderState.sepia: ('sepia', 2, 1, false, 2, 0, 90.0, true),
    ReaderState.big: ('light', 3, 0, true, 2, 0, 100.0, true),
    ReaderState.shut: ('dark', 1, 0, false, 1, 2, 80.0, false),
  };
  late String _th;
  late int _z, _f, _sp, _al;
  late bool _b, _open;
  late double _br;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final (th, z, f, b, sp, al, br, open) = _presets[widget.state]!;
    _th = th;
    _z = z;
    _f = f;
    _b = b;
    _sp = sp;
    _al = al;
    _br = br;
    _open = open;
  }

  @override
  void didUpdateWidget(ReaderSettings o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) _load();
  }

  (Color, Color) _page(Pal p, String t) => switch (t) {
        'light' => (Colors.white, _mix(Colors.black, Colors.white, .88)),
        'sepia' => (_mix(p.orange, Colors.white, .14), _mix(p.orange, Colors.black, .32)),
        'gray' => (_mix(Colors.white, Colors.black, .2), _mix(Colors.white, Colors.black, .86)),
        _ => (Colors.black, _mix(Colors.white, Colors.black, .66)),
      };

  static const _txt = [
    'Утро выдалось тихим. Над рекой ещё висел туман, и лодки у причала казались серыми тенями. Анна открыла окно, вдохнула холодный воздух и решила, что сегодня наконец допишет письмо, которое откладывала всю осень.',
    'Она поставила чайник, достала из ящика старую ручку и села к столу. За стеной соседский мальчик разучивал гаммы, сбивался и начинал заново. В этом было что-то успокаивающее: всё идёт своим чередом, даже если пока не получается.',
    'Первые строки дались легко. Потом Анна долго смотрела в окно, где туман понемногу поднимался над водой.',
  ];

  static String _sun(double r) => '<circle cx="12" cy="12" r="$r"/><path d="M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M5.3 18.7l1.4-1.4M17.3 6.7l1.4-1.4"/>';
  static final _spI = [
    [9, 12, 15],
    [7, 12, 17],
    [5, 12, 19]
  ].map((y) => y.map((v) => '<path d="M5 ${v}h14"/>').join()).toList();
  static const _alI = ['M4 6h16M4 10h10M4 14h16M4 18h10', 'M4 6h16M7 10h10M4 14h16M7 18h10', 'M4 6h16M4 10h16M4 14h16M4 18h16'];
  static const _rt = '<path d="M9 6l6 6-6 6"/>';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final (pb, pf) = _page(p, _th);
    final grp = _mix(p.ink, p.card2, .06);
    const dur = Duration(milliseconds: 250);
    final b = _br / 100;
    final page = ColorFiltered(
      colorFilter: ColorFilter.matrix([b, 0, 0, 0, 0, 0, b, 0, 0, 0, 0, 0, b, 0, 0, 0, 0, 0, 1, 0]),
      child: AnimatedContainer(
        duration: dur,
        color: pb,
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            maxHeight: double.infinity,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Opacity(opacity: .6, child: Text('ГЛАВА 3', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, letterSpacing: .92, height: 1.5, color: pf))),
              const SizedBox(height: 12),
              for (final t in _txt)
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: _fs[_z],
                    height: _lh[_sp],
                    color: pf,
                    fontWeight: _b ? FontWeight.w600 : FontWeight.w400,
                    fontFamily: _ff[_f].$2,
                    fontFamilyFallback: _ff[_f].$3,
                  ),
                  child: Padding(padding: EdgeInsets.only(bottom: _fs[_z] * .7), child: Text(t, textAlign: _ta[_al])),
                ),
            ]),
          ),
        ),
      ),
    );

    final sheet = Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
      decoration: BoxDecoration(
        color: p.card2,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: p.line)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .28), blurRadius: 30, offset: const Offset(0, -12))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: 44,
          child: Row(children: [
            const Expanded(child: SizedBox()),
            Text('Настройки', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: p.ink)),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: _Press(
                  onTap: () => setState(() => _open = false),
                  builder: (h) => Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: h ? p.ink.withValues(alpha: .07) : null),
                    child: Text('Готово', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: p.ink)),
                  ),
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(children: [
            _Ico(_sun(3), size: 16, color: p.mut),
            const SizedBox(width: 12),
            Expanded(child: _Range(value: _br, min: 40, max: 100, onChanged: (v) => setState(() => _br = v))),
            const SizedBox(width: 12),
            _Ico(_sun(4), size: 22, color: p.mut),
          ]),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (_, c) {
          const thW = 4 * 44.0 + 3 * 6;
          final one = 110 + 10 + thW <= c.maxWidth;
          final extra = one ? (c.maxWidth - 110 - 10 - thW) / 2 : 0.0;
          final size = Container(
            width: one ? 110 + extra : c.maxWidth,
            height: 40,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: grp, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Expanded(child: _SizeBtn(label: 'A', font: 13, enabled: _z > 0, onTap: () => setState(() => _z--), semantics: 'Мельче')),
              Container(width: 1, color: p.line),
              Expanded(child: _SizeBtn(label: 'A', font: 20, enabled: _z < _fs.length - 1, onTap: () => setState(() => _z++), semantics: 'Крупнее')),
            ]),
          );
          final th = SizedBox(
            width: one ? thW + extra : c.maxWidth,
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Tooltip(
                  message: _themes[i].$2,
                  waitDuration: const Duration(milliseconds: 500),
                  child: _Press(
                    onTap: () => setState(() => _th = _themes[i].$1),
                    builder: (h) {
                      final (b, f) = _page(p, _themes[i].$1);
                      final on = _th == _themes[i].$1;
                      return Container(
                        width: 44,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: b, borderRadius: BorderRadius.circular(12), border: Border.all(color: on ? p.blue : p.line, width: on ? 2 : 1)),
                        child: Text('Аа', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: f)),
                      );
                    },
                  ),
                ),
              ],
            ]),
          );
          return Wrap(spacing: 10, runSpacing: 10, children: [size, th]);
        }),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(color: grp, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            _Press(
              onTap: () => setState(() => _f = (_f + 1) % _ff.length),
              builder: (h) => Container(
                height: 46,
                padding: const EdgeInsets.fromLTRB(14, 0, 12, 0),
                decoration: BoxDecoration(borderRadius: const BorderRadius.vertical(top: Radius.circular(14)), color: h ? p.ink.withValues(alpha: .05) : null),
                child: Row(children: [
                  _rowLabel(p, 'Аа', 'Шрифт'),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      Flexible(child: Text(_ff[_f].$1, maxLines: 1, softWrap: false, overflow: TextOverflow.fade, style: TextStyle(fontSize: 13.5, color: p.mut))),
                      const SizedBox(width: 2),
                      _Ico(_rt, size: 16, color: p.mut),
                    ]),
                  ),
                ]),
              ),
            ),
            Container(
              height: 46,
              padding: const EdgeInsets.fromLTRB(14, 0, 12, 0),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
              child: Row(children: [
                _rowLabel(p, 'Ж', 'Жирный текст'),
                const Spacer(),
                _Toggle(on: _b, onTap: () => setState(() => _b = !_b)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (_, c) {
          final one = 120 * 2 + 10 <= c.maxWidth;
          final w = one ? (c.maxWidth - 10) / 2 : c.maxWidth;
          Widget seg(List<String> icons, List<String> tips, int v, ValueChanged<int> f) => Container(
                width: w,
                height: 38,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: grp, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  for (var i = 0; i < icons.length; i++)
                    Expanded(
                      child: Tooltip(
                        message: tips[i],
                        waitDuration: const Duration(milliseconds: 500),
                        child: _Press(
                          onTap: () => f(i),
                          builder: (h) => Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), color: v == i ? _mix(p.ink, p.card2, .15) : null),
                            child: _Ico(icons[i], size: 20, color: v == i || h ? p.ink : p.mut),
                          ),
                        ),
                      ),
                    ),
                ]),
              );
          return Wrap(spacing: 10, runSpacing: 10, children: [
            seg(_spI, const ['Плотно', 'Обычно', 'Свободно'], _sp, (i) => setState(() => _sp = i)),
            seg(_alI.map((d) => '<path d="$d"/>').toList(), const ['По левому краю', 'По центру', 'По ширине'], _al, (i) => setState(() => _al = i)),
          ]);
        }),
      ]),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: AnimatedContainer(
          duration: dur,
          height: 600,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: pb, borderRadius: BorderRadius.circular(30), border: Border.all(color: p.line)),
          child: Stack(children: [
            Positioned.fill(child: page),
            Positioned(
              right: 16,
              bottom: 16,
              child: IgnorePointer(
                ignoring: _open,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _open ? 0 : 1,
                  child: Semantics(
                    label: 'Настройки чтения',
                    child: _Press(
                      onTap: () => setState(() => _open = true),
                      builder: (h) => Container(
                        width: 50,
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.card2,
                          border: Border.all(color: p.line),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .3), blurRadius: 20, offset: const Offset(0, 8))],
                        ),
                        child: Text('Аа', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.ink)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 350),
                curve: const Cubic(.3, .8, .3, 1),
                offset: Offset(0, _open ? 0 : 1.05),
                child: sheet,
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _rowLabel(Pal p, String i, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: 26, child: Text(i, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.mut))),
        const SizedBox(width: 12),
        Text(t, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: p.ink)),
      ]);
}

class _SizeBtn extends StatelessWidget {
  const _SizeBtn({required this.label, required this.font, required this.enabled, required this.onTap, required this.semantics});
  final String label, semantics;
  final double font;
  final bool enabled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      label: semantics,
      child: _Press(
        enabled: enabled,
        onTap: onTap,
        builder: (h) => Opacity(
          opacity: enabled ? 1 : .3,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), color: h ? p.ink.withValues(alpha: .08) : null),
            child: Text(label, style: TextStyle(fontSize: font, height: 1, color: p.ink)),
          ),
        ),
      ),
    );
  }
}

class _Range extends StatelessWidget {
  const _Range({required this.value, required this.min, required this.max, required this.onChanged});
  final double value, min, max;
  final ValueChanged<double> onChanged;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      slider: true,
      label: 'Яркость',
      value: '${value.round()}',
      child: LayoutBuilder(builder: (_, c) {
        final w = c.maxWidth;
        void at(double x) => onChanged((min + (x - 11).clamp(0, w - 22) / (w - 22) * (max - min)).roundToDouble());
        final t = (value - min) / (max - min);
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => at(d.localPosition.dx),
            onHorizontalDragUpdate: (d) => at(d.localPosition.dx),
            child: SizedBox(
              height: 22,
              child: Stack(alignment: Alignment.centerLeft, children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: LinearGradient(colors: [p.ink, p.ink, p.ink.withValues(alpha: .18), p.ink.withValues(alpha: .18)], stops: [0, t, t, 1]),
                  ),
                ),
                Positioned(
                  left: t * (w - 22),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .4), blurRadius: 5, offset: const Offset(0, 1))]),
                  ),
                ),
              ]),
            ),
          ),
        );
      }),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.on, required this.onTap});
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
      toggled: on,
      label: 'Жирный текст',
      child: _Press(
        onTap: onTap,
        builder: (h) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 50,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: on ? p.ok : p.ink.withValues(alpha: .16)),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: const Cubic(.2, .9, .3, 1.2),
            alignment: on ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .3), blurRadius: 4, offset: const Offset(0, 1))]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Press extends StatefulWidget {
  const _Press({required this.builder, required this.onTap, this.enabled = true});
  final Widget Function(bool hover) builder;
  final VoidCallback onTap;
  final bool enabled;
  @override
  State<_Press> createState() => _PressState();
}

class _PressState extends State<_Press> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: widget.enabled,
        child: MouseRegion(
          cursor: widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _h = true),
          onExit: (_) => setState(() => _h = false),
          child: GestureDetector(onTap: widget.enabled ? widget.onTap : null, child: widget.builder(_h && widget.enabled)),
        ),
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
