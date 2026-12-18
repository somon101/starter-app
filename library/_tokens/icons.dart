// Сгенерировано из library/_icons. Руками не менять: node tools/build.js
// Иконки Студии: SIcon(SIcons.plus, size: 24, color: context.pal.ink) — линейная;
// SIcon(SIconsColor.plus, size: 24) — цветная (вид «Мягкие»), цвета из темы, color не нужен.
// Внутри — SvgLite: маленький рисовальщик SVG без сторонних пакетов (им же рисуются логотипы).
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'colors.dart';

/// Цвет токена по имени из var(--имя) в SVG иконки или логотипа.
Color? palColor(Pal p, String name) => switch (name) {
      'bg' => p.bg,
      'card' => p.card,
      'card2' => p.card2,
      'ink' => p.ink,
      'mut' => p.mut,
      'line' => p.line,
      'accent' => p.accent,
      'onAccent' => p.onAccent,
      'ok' => p.ok,
      'bad' => p.bad,
      'run' => p.run,
      'info' => p.info,
      'plan' => p.plan,
      'off' => p.off,
      'brand' => p.brand,
      'brandSoft' => p.brandSoft,
      'onBrand' => p.onBrand,
      'track' => p.track,
      'blue' => p.blue,
      'pink' => p.pink,
      'orange' => p.orange,
      'teal' => p.teal,
      'cyan' => p.cyan,
      'indigo' => p.indigo,
      'edit' => p.edit,
      'coinA' => p.coinA,
      'coinB' => p.coinB,
      'planInk' => p.planInk,
      'planMut' => p.planMut,
      'planSoft' => p.planSoft,
      'planPill' => p.planPill,
      'planRed' => p.planRed,
      'planSun' => p.planSun,
      'planMoon' => p.planMoon,
      'calBg' => p.calBg,
      'calCell' => p.calCell,
      'calVoid' => p.calVoid,
      'calPill' => p.calPill,
      'calInk' => p.calInk,
      'calYear' => p.calYear,
      'calDay' => p.calDay,
      'calMut' => p.calMut,
      'codePage' => p.codePage,
      'codeBox' => p.codeBox,
      'codeBlue' => p.codeBlue,
      'codeSoft' => p.codeSoft,
      'codeSub' => p.codeSub,
      'codeLink' => p.codeLink,
      'dayPage' => p.dayPage,
      'dayCard' => p.dayCard,
      'dayMut' => p.dayMut,
      'dayLine' => p.dayLine,
      'dayRing' => p.dayRing,
      'dayDoneFill' => p.dayDoneFill,
      'dayDone' => p.dayDone,
      'dayFade' => p.dayFade,
      'dayPanel' => p.dayPanel,
      'nodePage' => p.nodePage,
      'nodeDot' => p.nodeDot,
      'nodeEdge' => p.nodeEdge,
      'nodeLine' => p.nodeLine,
      'nodeInk' => p.nodeInk,
      'nodePort' => p.nodePort,
      'nodeLink' => p.nodeLink,
      'livScreen' => p.livScreen,
      'livSkyA' => p.livSkyA,
      'livSkyB' => p.livSkyB,
      'livSkyC' => p.livSkyC,
      'livCloud' => p.livCloud,
      'livShade' => p.livShade,
      'livBtn' => p.livBtn,
      'livPill' => p.livPill,
      'livPillInk' => p.livPillInk,
      'livDot' => p.livDot,
      'updBg' => p.updBg,
      'updLine' => p.updLine,
      'updGroup' => p.updGroup,
      'updSep' => p.updSep,
      'updInk' => p.updInk,
      'updMut' => p.updMut,
      'updLink' => p.updLink,
      'updBtn' => p.updBtn,
      'updMenu' => p.updMenu,
      'updMenuLine' => p.updMenuLine,
      'updHl' => p.updHl,
      'updOnHl' => p.updOnHl,
      'updPrimary' => p.updPrimary,
      'hmHdA' => p.hmHdA,
      'hmHdB' => p.hmHdB,
      'hmHdC' => p.hmHdC,
      'hmPage' => p.hmPage,
      'hmCard' => p.hmCard,
      'hmTrack' => p.hmTrack,
      'hmNav' => p.hmNav,
      'hmGreen' => p.hmGreen,
      'hmLink' => p.hmLink,
      'hmYel' => p.hmYel,
      'hmOnYel' => p.hmOnYel,
      _ => null,
    };

/// Иконка из общего набора: поле 24×24, линия 1.8.
/// Линейная (SIcons) — цвет из темы, по умолчанию цвет текста. Цветная (SIconsColor) — свои цвета токенов.
class SIcon extends StatelessWidget {
  const SIcon(this.icon, {super.key, this.size = 24, this.color});
  final String icon;
  final double size;
  final Color? color;
  static String svg(String inner) =>
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">$inner</svg>';
  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? const Color(0xFF808080);
    if (icon.contains('var(--')) {
      final p = context.pal;
      return SvgLiteView(svg(icon), width: size, height: size, color: c, tok: (n) => palColor(p, n));
    }
    return SvgLiteView(svg(icon), width: size, height: size, color: c);
  }
}

/// SVG-картинка: путь, круг, прямоугольник, эллипс, линия, многоугольник, текст, группа, линейный и радиальный градиент.
/// Цвета: #код, rgb(), currentColor, var(--имя) (через tok), url(#градиент).
class SvgLiteView extends StatelessWidget {
  const SvgLiteView(this.svg, {super.key, this.width, this.height, this.color = const Color(0xFF808080), this.tok});
  final String svg;
  final double? width, height;
  final Color color;
  final Color? Function(String name)? tok;
  @override
  Widget build(BuildContext context) {
    final d = SvgLite.parse(svg);
    if (d == null) return SizedBox(width: width, height: height);
    var w = width, h = height;
    if (w == null && h != null) w = d.vw > 0 && d.vh > 0 ? h * d.vw / d.vh : h;
    if (h == null && w != null) h = d.vw > 0 && d.vh > 0 ? w * d.vh / d.vw : w;
    return SizedBox(width: w, height: h, child: CustomPaint(painter: _SvgPainter(d, color, tok)));
  }
}

class _SvgPainter extends CustomPainter {
  _SvgPainter(this.d, this.color, this.tok);
  final SvgLite d;
  final Color color;
  final Color? Function(String)? tok;
  @override
  void paint(Canvas canvas, Size size) => d.paint(canvas, size, color: color, tok: tok);
  @override
  bool shouldRepaint(_SvgPainter o) => o.d != d || o.color != color || o.tok != tok;
}

class SvgNode {
  SvgNode(this.tag, this.a);
  final String tag;
  final Map<String, String> a;
  final List<SvgNode> kids = [];
  String text = '';
}

class SvgLite {
  SvgLite._(this.root, this.vx, this.vy, this.vw, this.vh);
  final SvgNode root;
  final double vx, vy, vw, vh;
  final Map<String, SvgNode> ids = {};
  static final _cache = <String, SvgLite?>{};

  static SvgLite? parse(String src) => _cache.putIfAbsent(src, () => _parse(src));

  static SvgLite? _parse(String src) {
    try {
      final s = src.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '').replaceAll(RegExp(r'<\?[\s\S]*?\?>'), '').replaceAll(RegExp(r'<!DOCTYPE[^>]*>', caseSensitive: false), '');
      final re = RegExp(r'''<(/?)([\w:.-]+)((?:\s+[\w:.-]+\s*=\s*(?:"[^"]*"|'[^']*'))*)\s*(/?)>|([^<]+)''');
      final at = RegExp(r'''([\w:.-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''');
      SvgNode? root;
      final stack = <SvgNode>[];
      for (final m in re.allMatches(s)) {
        if (m.group(5) != null) {
          if (stack.isNotEmpty) stack.last.text += m.group(5)!;
          continue;
        }
        final close = m.group(1) == '/', tag = m.group(2)!.split(':').last;
        if (close) {
          if (stack.isNotEmpty) stack.removeLast();
          continue;
        }
        final a = <String, String>{};
        for (final x in at.allMatches(m.group(3) ?? '')) {
          a[x.group(1)!.split(':').last] = _unesc(x.group(2) ?? x.group(3) ?? '');
        }
        final st = a.remove('style');
        if (st != null) {
          for (final kv in st.split(';')) {
            final i = kv.indexOf(':');
            if (i > 0) a[kv.substring(0, i).trim()] = kv.substring(i + 1).trim();
          }
        }
        final n = SvgNode(tag, a);
        if (stack.isEmpty) {
          root ??= n;
        } else {
          stack.last.kids.add(n);
        }
        if (m.group(4) != '/') stack.add(n);
      }
      if (root == null || root.tag != 'svg') return null;
      var vb = (root.a['viewBox'] ?? '').split(RegExp(r'[\s,]+')).where((x) => x.isNotEmpty).map(double.tryParse).toList();
      if (vb.length != 4 || vb.contains(null)) {
        final w = _num(root.a['width']) ?? 24, h = _num(root.a['height']) ?? 24;
        vb = [0, 0, w, h];
      }
      final d = SvgLite._(root, vb[0]!, vb[1]!, vb[2]!, vb[3]!);
      void walk(SvgNode n) {
        final id = n.a['id'];
        if (id != null) d.ids[id] = n;
        n.kids.forEach(walk);
      }

      walk(root);
      return d;
    } catch (_) {
      return null;
    }
  }

  static String _unesc(String s) => s.replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"').replaceAll('&apos;', "'").replaceAll('&amp;', '&');
  static double? _num(String? s) => s == null ? null : double.tryParse(s.trim().replaceAll(RegExp(r'px$'), ''));

  void paint(Canvas canvas, Size size, {required Color color, Color? Function(String)? tok}) {
    if (vw <= 0 || vh <= 0) return;
    final k = math.min(size.width / vw, size.height / vh);
    canvas.save();
    canvas.translate((size.width - vw * k) / 2, (size.height - vh * k) / 2);
    canvas.scale(k);
    canvas.translate(-vx, -vy);
    _Ctx(this, color, tok).node(canvas, root, const _St());
    canvas.restore();
  }
}

class _St {
  const _St({this.fill = 'black', this.stroke = 'none', this.sw = 1, this.cap = 'butt', this.join = 'miter', this.fo = 1, this.so = 1, this.fs = 16, this.fw = '400', this.ls = 0, this.anchor = 'start', this.ff = '', this.rule = 'nonzero'});
  final String fill, stroke, cap, join, fw, anchor, ff, rule;
  final double sw, fo, so, fs, ls;
  _St of(Map<String, String> a) => _St(
        fill: a['fill'] ?? fill,
        stroke: a['stroke'] ?? stroke,
        sw: SvgLite._num(a['stroke-width']) ?? sw,
        cap: a['stroke-linecap'] ?? cap,
        join: a['stroke-linejoin'] ?? join,
        fo: SvgLite._num(a['fill-opacity']) ?? fo,
        so: SvgLite._num(a['stroke-opacity']) ?? so,
        fs: SvgLite._num(a['font-size']) ?? fs,
        fw: a['font-weight'] ?? fw,
        ls: SvgLite._num(a['letter-spacing']) ?? ls,
        anchor: a['text-anchor'] ?? anchor,
        ff: a['font-family'] ?? ff,
        rule: a['fill-rule'] ?? rule,
      );
}

class _Ctx {
  _Ctx(this.d, this.color, this.tok);
  final SvgLite d;
  final Color color;
  final Color? Function(String)? tok;

  Color? col(String v) {
    v = v.trim();
    if (v.isEmpty || v == 'none' || v == 'transparent') return null;
    if (v == 'currentColor') return color;
    final vm = RegExp(r'^var\(\s*--([\w-]+)\s*(?:,\s*(.+))?\)$').firstMatch(v);
    if (vm != null) return tok?.call(vm.group(1)!) ?? (vm.group(2) != null ? col(vm.group(2)!) : color);
    if (v.startsWith('#')) {
      var h = v.substring(1);
      if (h.length == 3 || h.length == 4) h = h.split('').map((c) => '$c$c').join();
      final n = int.tryParse(h, radix: 16);
      if (n == null) return null;
      if (h.length == 6) return Color(0xFF000000 | n);
      if (h.length == 8) return Color(((n & 0xFF) << 24) | (n >> 8));
      return null;
    }
    final rm = RegExp(r'^rgba?\(([^)]*)\)$').firstMatch(v);
    if (rm != null) {
      final p = rm.group(1)!.split(RegExp(r'[\s,/]+')).where((x) => x.isNotEmpty).toList();
      int ch(String x) => x.endsWith('%') ? (double.parse(x.substring(0, x.length - 1)) * 2.55).round() : double.parse(x).round();
      final al = p.length > 3 ? (p[3].endsWith('%') ? double.parse(p[3].substring(0, p[3].length - 1)) / 100 : double.parse(p[3])) : 1.0;
      return Color.fromARGB((al * 255).round().clamp(0, 255), ch(p[0]), ch(p[1]), ch(p[2]));
    }
    const named = {'black': 0xFF000000, 'white': 0xFFFFFFFF, 'red': 0xFFFF0000, 'green': 0xFF008000, 'blue': 0xFF0000FF, 'gray': 0xFF808080, 'grey': 0xFF808080};
    final n = named[v.toLowerCase()];
    return n == null ? null : Color(n);
  }

  Paint? paintFor(String v, double op, Rect box) {
    final um = RegExp(r'^url\(\s*#([^)\s]+)\s*\)').firstMatch(v.trim());
    if (um != null) {
      final g = d.ids[um.group(1)!];
      if (g == null) return null;
      return Paint()..shader = _shader(g, box, op);
    }
    final c = col(v);
    if (c == null) return null;
    return Paint()..color = c.withValues(alpha: c.a * op);
  }

  Shader? _shader(SvgNode g, Rect box, double op) {
    var stopsN = g.kids.where((k) => k.tag == 'stop').toList();
    final href = g.a['href'];
    if (stopsN.isEmpty && href != null && href.startsWith('#')) stopsN = d.ids[href.substring(1)]?.kids.where((k) => k.tag == 'stop').toList() ?? [];
    final cols = <Color>[], offs = <double>[];
    for (final s in stopsN) {
      final c = col(s.a['stop-color'] ?? 'black') ?? const Color(0x00000000);
      final so = SvgLite._num(s.a['stop-opacity']) ?? 1;
      cols.add(c.withValues(alpha: c.a * so * op));
      offs.add(_frac(s.a['offset'], 0).clamp(0, 1));
    }
    if (cols.isEmpty) return null;
    if (cols.length == 1) {
      cols.add(cols.first);
      offs.add(1);
    }
    final user = g.a['gradientUnits'] == 'userSpaceOnUse';
    Offset pt(String? xs, String? ys, double dx, double dy) {
      final x = _frac(xs, dx), y = _frac(ys, dy);
      return user ? Offset(x, y) : Offset(box.left + x * box.width, box.top + y * box.height);
    }

    if (g.tag == 'radialGradient') {
      final c = pt(g.a['cx'], g.a['cy'], .5, .5);
      final r = _frac(g.a['r'], .5) * (user ? 1 : (box.width + box.height) / 2);
      return ui.Gradient.radial(c, r, cols, offs);
    }
    return ui.Gradient.linear(pt(g.a['x1'], g.a['y1'], 0, 0), pt(g.a['x2'], g.a['y2'], 1, 0), cols, offs);
  }

  static double _frac(String? s, double def) {
    if (s == null) return def;
    s = s.trim();
    if (s.endsWith('%')) return (double.tryParse(s.substring(0, s.length - 1)) ?? def * 100) / 100;
    return double.tryParse(s) ?? def;
  }

  Matrix4? _tf(String? t) {
    if (t == null || t.trim().isEmpty) return null;
    final m = Matrix4.identity();
    for (final f in RegExp(r'(\w+)\s*\(([^)]*)\)').allMatches(t)) {
      final v = f.group(2)!.split(RegExp(r'[\s,]+')).where((x) => x.isNotEmpty).map((x) => double.tryParse(x) ?? 0).toList();
      switch (f.group(1)) {
        case 'translate':
          m.multiply(Matrix4.translationValues(v[0], v.length > 1 ? v[1] : 0, 0));
        case 'scale':
          m.multiply(Matrix4.diagonal3Values(v[0], v.length > 1 ? v[1] : v[0], 1));
        case 'rotate':
          final a = v[0] * math.pi / 180;
          if (v.length > 2) m.multiply(Matrix4.translationValues(v[1], v[2], 0));
          m.multiply(Matrix4.rotationZ(a));
          if (v.length > 2) m.multiply(Matrix4.translationValues(-v[1], -v[2], 0));
        case 'matrix':
          if (v.length == 6) m.multiply(Matrix4(v[0], v[1], 0, 0, v[2], v[3], 0, 0, 0, 0, 1, 0, v[4], v[5], 0, 1));
      }
    }
    return m;
  }

  void node(Canvas c, SvgNode n, _St st) {
    if (const {'defs', 'linearGradient', 'radialGradient', 'stop', 'title', 'desc', 'metadata', 'style', 'clipPath', 'mask', 'symbol'}.contains(n.tag)) return;
    if (n.a['display'] == 'none' || n.a['visibility'] == 'hidden') return;
    final s = st.of(n.a);
    final op = (SvgLite._num(n.a['opacity']) ?? 1).clamp(0.0, 1.0);
    final tf = _tf(n.a['transform']);
    final group = n.tag == 'g' || n.tag == 'svg';
    final layer = group && op < 1;
    c.save();
    if (tf != null) c.transform(tf.storage);
    if (layer) c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, op));
    if (group) {
      for (final k in n.kids) {
        node(c, k, s);
      }
    } else if (n.tag == 'text') {
      _text(c, n, s, op);
    } else {
      final p = shape(n);
      if (p != null) {
        p.fillType = s.rule == 'evenodd' ? PathFillType.evenOdd : PathFillType.nonZero;
        final box = p.getBounds();
        final f = paintFor(s.fill, s.fo * op, box);
        if (f != null && n.tag != 'line') c.drawPath(p, f..style = PaintingStyle.fill);
        final k = paintFor(s.stroke, s.so * op, box);
        if (k != null && s.sw > 0) {
          c.drawPath(
              p,
              k
                ..style = PaintingStyle.stroke
                ..strokeWidth = s.sw
                ..strokeCap = s.cap == 'round' ? StrokeCap.round : s.cap == 'square' ? StrokeCap.square : StrokeCap.butt
                ..strokeJoin = s.join == 'round' ? StrokeJoin.round : s.join == 'bevel' ? StrokeJoin.bevel : StrokeJoin.miter);
        }
      }
    }
    if (layer) c.restore();
    c.restore();
  }

  void _text(Canvas c, SvgNode n, _St s, double op) {
    final t = ([n.text, ...n.kids.map((k) => k.text)].join()).replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty) return;
    final fc = col(s.fill);
    if (fc == null) return;
    final fam = s.ff.split(',').map((x) => x.trim().replaceAll(RegExp('["\']'), '')).where((x) => x.isNotEmpty).toList();
    final w = int.tryParse(s.fw) ?? (s.fw == 'bold' ? 700 : 400);
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          color: fc.withValues(alpha: fc.a * s.fo * op),
          fontSize: s.fs,
          letterSpacing: s.ls,
          fontWeight: FontWeight.values[((w / 100).round() - 1).clamp(0, 8)],
          fontFamily: fam.isEmpty ? null : fam.first,
          fontFamilyFallback: fam.length > 1 ? fam.sublist(1) : null,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    var x = SvgLite._num(n.a['x']) ?? 0;
    final y = SvgLite._num(n.a['y']) ?? 0;
    if (s.anchor == 'middle') x -= tp.width / 2;
    if (s.anchor == 'end') x -= tp.width;
    tp.paint(c, Offset(x, y - tp.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
  }

  Path? shape(SvgNode n) {
    double v(String k, [double def = 0]) => SvgLite._num(n.a[k]) ?? def;
    switch (n.tag) {
      case 'path':
        return svgPath(n.a['d'] ?? '');
      case 'rect':
        final w = v('width'), h = v('height');
        if (w <= 0 || h <= 0) return null;
        var rx = SvgLite._num(n.a['rx']), ry = SvgLite._num(n.a['ry']);
        rx ??= ry ?? 0;
        ry ??= rx;
        return Path()..addRRect(RRect.fromRectXY(Rect.fromLTWH(v('x'), v('y'), w, h), math.min(rx, w / 2), math.min(ry, h / 2)));
      case 'circle':
        return Path()..addOval(Rect.fromCircle(center: Offset(v('cx'), v('cy')), radius: v('r')));
      case 'ellipse':
        return Path()..addOval(Rect.fromCenter(center: Offset(v('cx'), v('cy')), width: v('rx') * 2, height: v('ry') * 2));
      case 'line':
        return Path()
          ..moveTo(v('x1'), v('y1'))
          ..lineTo(v('x2'), v('y2'));
      case 'polyline':
      case 'polygon':
        final p = (n.a['points'] ?? '').split(RegExp(r'[\s,]+')).where((x) => x.isNotEmpty).map((x) => double.tryParse(x) ?? 0).toList();
        if (p.length < 4) return null;
        final path = Path()..moveTo(p[0], p[1]);
        for (var i = 2; i + 1 < p.length; i += 2) {
          path.lineTo(p[i], p[i + 1]);
        }
        if (n.tag == 'polygon') path.close();
        return path;
    }
    return null;
  }
}

/// Путь из атрибута d: M L H V C S Q T A Z, большие и маленькие буквы.
Path svgPath(String d) {
  final p = Path();
  var i = 0;
  double cx = 0, cy = 0, sx = 0, sy = 0, lcx = 0, lcy = 0, lqx = 0, lqy = 0;
  var cmd = '', prev = '';
  void ws() {
    while (i < d.length && (d[i] == ' ' || d[i] == ',' || d[i] == '\n' || d[i] == '\t' || d[i] == '\r')) {
      i++;
    }
  }

  bool isNum() {
    ws();
    if (i >= d.length) return false;
    final ch = d.codeUnitAt(i);
    return (ch >= 48 && ch <= 57) || ch == 45 || ch == 43 || ch == 46;
  }

  double num() {
    ws();
    final m = RegExp(r'[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?').matchAsPrefix(d, i);
    if (m == null) throw const FormatException('число');
    i = m.end;
    return double.parse(m.group(0)!);
  }

  bool flag() {
    ws();
    final f = d[i];
    i++;
    return f == '1';
  }

  while (true) {
    ws();
    if (i >= d.length) break;
    final ch = d[i];
    if (RegExp(r'[MmLlHhVvCcSsQqTtAaZz]').hasMatch(ch)) {
      cmd = ch;
      i++;
    } else if (!isNum() || cmd.isEmpty) {
      break;
    }
    final rel = cmd == cmd.toLowerCase();
    final up = cmd.toUpperCase();
    final ox = rel ? cx : 0.0, oy = rel ? cy : 0.0;
    try {
      switch (up) {
        case 'M':
          cx = ox + num();
          cy = oy + num();
          sx = cx;
          sy = cy;
          p.moveTo(cx, cy);
          cmd = rel ? 'l' : 'L';
        case 'L':
          cx = ox + num();
          cy = oy + num();
          p.lineTo(cx, cy);
        case 'H':
          cx = ox + num();
          p.lineTo(cx, cy);
        case 'V':
          cy = (rel ? cy : 0) + num();
          p.lineTo(cx, cy);
        case 'C':
          final x1 = ox + num(), y1 = oy + num(), x2 = ox + num(), y2 = oy + num();
          cx = ox + num();
          cy = oy + num();
          p.cubicTo(x1, y1, x2, y2, cx, cy);
          lcx = x2;
          lcy = y2;
        case 'S':
          final rx = 'CS'.contains(prev) ? 2 * cx - lcx : cx, ry = 'CS'.contains(prev) ? 2 * cy - lcy : cy;
          final x2 = ox + num(), y2 = oy + num();
          cx = ox + num();
          cy = oy + num();
          p.cubicTo(rx, ry, x2, y2, cx, cy);
          lcx = x2;
          lcy = y2;
        case 'Q':
          lqx = ox + num();
          lqy = oy + num();
          cx = ox + num();
          cy = oy + num();
          p.quadraticBezierTo(lqx, lqy, cx, cy);
        case 'T':
          lqx = 'QT'.contains(prev) ? 2 * cx - lqx : cx;
          lqy = 'QT'.contains(prev) ? 2 * cy - lqy : cy;
          cx = ox + num();
          cy = oy + num();
          p.quadraticBezierTo(lqx, lqy, cx, cy);
        case 'A':
          final rx = num().abs(), ry = num().abs(), rot = num();
          final large = flag(), sweep = flag();
          cx = ox + num();
          cy = oy + num();
          if (rx == 0 || ry == 0) {
            p.lineTo(cx, cy);
          } else {
            p.arcToPoint(Offset(cx, cy), radius: Radius.elliptical(rx, ry), rotation: rot, largeArc: large, clockwise: sweep);
          }
        case 'Z':
          p.close();
          cx = sx;
          cy = sy;
      }
    } catch (_) {
      break;
    }
    prev = up;
    if (up == 'Z') cmd = '';
  }
  return p;
}

/// Общий набор иконок: SIcons.имя (внутренность SVG поля 24×24). SIcons.all — все по имени.
class SIcons {
  static const plus = '<path d="M12 5v14M5 12h14"/>';
  static const close = '<path d="M6 6l12 12M18 6L6 18"/>';
  static const check = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';
  static const search = '<circle class="b" cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>';
  static const edit = '<path class="b" d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>';
  static const trash = '<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>';
  static const copy = '<rect class="b" x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>';
  static const download = '<path d="M12 4v10M8 10l4 4 4-4M5 19h14"/>';
  static const share = '<circle class="b" cx="6" cy="12" r="2.5"/><circle class="b" cx="17" cy="6" r="2.5"/><circle class="b" cx="17" cy="18" r="2.5"/><path d="M8.2 10.8l6.6-3.6M8.2 13.2l6.6 3.6"/>';
  static const link = '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>';
  static const more = '<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>';
  static const hash = '<path d="M5 9h14M5 15h14M10 4L8 20M16 4l-2 16"/>';
  static const menu = '<path d="M4 7h16M4 12h16M4 17h16"/>';
  static const refresh = '<path d="M4.5 12a7.5 7.5 0 1 0 2.2-5.3M4.5 4v4h4"/>';
  static const chevronLeft = '<path d="M15 6l-6 6 6 6"/>';
  static const chevronRight = '<path d="M9 6l6 6-6 6"/>';
  static const chevronDown = '<path d="M6 9l6 6 6-6"/>';
  static const arrowRight = '<path d="M5 12h14M13 6l6 6-6 6"/>';
  static const sort = '<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>';
  static const external = '<path d="M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5"/>';
  static const logout = '<path d="M14 4h5v16h-5M10 8l-4 4 4 4M6 12h10"/>';
  static const file = '<path class="b" d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5"/>';
  static const image = '<rect class="b" x="3" y="4" width="18" height="16" rx="3.5"/><circle cx="15.5" cy="9.5" r="1.6"/><path d="M4 17.5l4.6-4.8a1 1 0 0 1 1.5.1l2.4 3.1 1.8-2.3a1 1 0 0 1 1.5 0L20 16"/>';
  static const video = '<rect class="b" x="2.5" y="6" width="13" height="12" rx="3"/><path d="M15.5 10.5l4.3-2.6a.8.8 0 0 1 1.2.7v6.8a.8.8 0 0 1-1.2.7l-4.3-2.6"/><path class="b" d="M7.5 10v4l3.2-2z"/>';
  static const code = '<path d="M8 7l-5 5 5 5M16 7l5 5-5 5M13.5 5l-3 14"/>';
  static const chart = '<path d="M4 20V10M10 20V4M16 20v-7M21 20H3"/>';
  static const play = '<path class="b" d="M8 5.5v13l10-6.5z"/>';
  static const pause = '<path d="M9 5v14M15 5v14"/>';
  static const user = '<circle class="b" cx="12" cy="12" r="9"/><circle cx="12" cy="10" r="3"/><path d="M6.6 18.4a6.5 6.5 0 0 1 10.8 0"/>';
  static const chat = '<path class="b" d="M4 5h16v11H9l-5 4z"/><path d="M8 9.5h8M8 12.5h5"/>';
  static const call = '<path class="b" d="M5 4h3.5l1.5 4-2 1.5a11 11 0 0 0 6.5 6.5L16 14l4 1.5V19a1 1 0 0 1-1 1A15 15 0 0 1 4 5a1 1 0 0 1 1-1z"/>';
  static const message = '<path class="b" d="M4 12a8 8 0 1 1 3.2 6.4L4 19.5l1.1-3.2A8 8 0 0 1 4 12z"/>';
  static const smile = '<circle class="b" cx="12" cy="12" r="8.5"/><path d="M9 10h.01M15 10h.01M8.8 14a4.3 4.3 0 0 0 6.4 0"/>';
  static const info = '<circle class="b" cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>';
  static const error = '<circle class="b" cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/>';
  static const lock = '<rect class="b" x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>';
  static const eye = '<path class="b" d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/>';
  static const eyeOff = '<path d="M3 3l18 18M10.6 6a9.5 9.5 0 0 1 1.4-.1c6 0 9.5 6.6 9.5 6.6a16 16 0 0 1-2.3 3M6.6 6.7C4 8.4 2.5 12 2.5 12S6 18.5 12 18.5c1.6 0 3-.4 4.2-1.1M9.9 9.9a3 3 0 0 0 4.2 4.2"/>';
  static const shield = '<path class="b" d="M12 3l7 3v5c0 4.5-3 8-7 10-4-2-7-5.5-7-10V6z"/>';
  static const clock = '<circle class="b" cx="12" cy="13" r="7.5"/><path d="M12 9.5V13l2.5 1.5M5 4.5L3 6.5M19 4.5l2 2"/>';
  static const bolt = '<path class="b" d="M13 3L5 13.5h6L10.5 21 19 10.5h-6z"/>';
  static const wallet = '<path d="M4 7.5A2.5 2.5 0 0 1 6.5 5H18v3"/><rect class="b" x="4" y="8" width="16" height="11" rx="2.5"/><path d="M16 13.5h.01"/>';
  static const card = '<rect class="b" x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M3 10h18M7 15h3"/>';
  static const cart = '<path d="M3 4h2l2.2 10.2a1.5 1.5 0 0 0 1.5 1.2h8.6a1.5 1.5 0 0 0 1.5-1.1L20.5 8H6.2"/><circle cx="9.5" cy="19.5" r="1.3"/><circle cx="16.5" cy="19.5" r="1.3"/>';
  static const tag = '<path class="b" d="M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L3 13V3h10l7.6 7.6a2 2 0 0 1 0 2.8z"/><circle cx="7.5" cy="7.5" r="1.3"/>';
  static const mic = '<rect class="b" x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>';
  static const star = '<path class="b" d="M12 4l2.4 5 5.4.6-4 3.7 1.1 5.4L12 16l-4.9 2.7 1.1-5.4-4-3.7 5.4-.6z"/>';
  static const bell = '<path class="b" d="M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15z"/><path d="M10 20a2 2 0 0 0 4 0"/>';
  static const target = '<circle class="b" cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3.5"/>';
  static const chevronUp = '<path d="M6 15l6-6 6 6"/>';
  static const backspace = '<path class="b" d="M9 6h10v12H9l-5-6z"/><path d="M12 10l4 4M16 10l-4 4"/>';
  static const settings = '<path d="M5 7h9M18 7h1M5 17h1M10 17h9"/><circle class="b" cx="16" cy="7" r="2"/><circle class="b" cx="8" cy="17" r="2"/>';
  static const photoRound = '<path class="b" d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z"/><path d="M5.5 16.5l3.5-3.5 3 3 2-2 4 4"/><path d="M7.7 8.5a1.3 1.3 0 1 0 2.6 0a1.3 1.3 0 1 0 -2.6 0Z" fill="currentColor" stroke="none"/>';
  static const flower = '<path class="b" d="M12 3.5c-2.3 1.4-4.3 3-4.3 6a4.3 4.3 0 0 0 8.6 0c0-3-2-4.6-4.3-6Z"/><path d="M12 14v7 M12 18.5c-1.4-1.6-3.3-2.2-5-2 M12 18.5c1.4-1.6 3.3-2.2 5-2"/>';
  static const photoAi = '<path class="b" d="M6 6h8a3 3 0 0 1 3 3v8a3 3 0 0 1 -3 3h-8a3 3 0 0 1 -3 -3v-8a3 3 0 0 1 3 -3Z"/><path d="M4.5 18l3.5-3.5 2.5 2.5 2-2 3.5 3.5"/><path class="b" d="M19 2.5l.9 2.1 2.1.9-2.1.9-.9 2.1-.9-2.1-2.1-.9 2.1-.9Z"/>';
  static const panorama = '<path class="b" d="M3 6c6 2 12 2 18 0v12c-6-2-12-2-18 0Z"/><path d="M3.5 16c2-1.8 4-2.6 6-1.4s4 1.1 6-.4"/><path d="M14.8 9.8a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0Z" fill="currentColor" stroke="none"/>';
  static const camera = '<path class="b" d="M4.5 8H7l1.5-2.5h7L17 8h2.5A1.5 1.5 0 0 1 21 9.5v8a1.5 1.5 0 0 1-1.5 1.5h-15A1.5 1.5 0 0 1 3 17.5v-8A1.5 1.5 0 0 1 4.5 8Z"/><path d="M8.8 13.3a3.2 3.2 0 1 0 6.4 0a3.2 3.2 0 1 0 -6.4 0Z"/><path d="M5.6 10.8a0.9 0.9 0 1 0 1.8 0a0.9 0.9 0 1 0 -1.8 0Z" fill="currentColor" stroke="none"/>';
  static const photoScan = '<path d="M3 8V5a2 2 0 0 1 2-2h3 M16 3h3a2 2 0 0 1 2 2v3 M21 16v3a2 2 0 0 1-2 2h-3 M8 21H5a2 2 0 0 1-2-2v-3"/><path class="b" d="M9 7h6a2 2 0 0 1 2 2v6a2 2 0 0 1 -2 2h-6a2 2 0 0 1 -2 -2v-6a2 2 0 0 1 2 -2Z"/><path d="M8 15.5l2.5-2.5 2 2 1.5-1.5 2 2"/>';
  static const instant = '<path class="b" d="M8 3h8a3 3 0 0 1 3 3v12a3 3 0 0 1 -3 3h-8a3 3 0 0 1 -3 -3v-12a3 3 0 0 1 3 -3Z"/><path d="M8.7 13.2a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0 -6.6 0Z"/><path d="M7.300000000000001 6.6a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" fill="currentColor" stroke="none"/>';
  static const photoAdd = '<path class="b" d="M6 6h8a3 3 0 0 1 3 3v8a3 3 0 0 1 -3 3h-8a3 3 0 0 1 -3 -3v-8a3 3 0 0 1 3 -3Z"/><path d="M4.5 18l3.5-3.5 2.5 2.5 2-2 3.5 3.5"/><path d="M19.5 2.5v6 M16.5 5.5h6"/>';
  static const cameraFlip = '<path class="b" d="M7 6.5h1.5l1.2-2h4.6l1.2 2H17a1.5 1.5 0 0 1 1.5 1.5v5a1.5 1.5 0 0 1-1.5 1.5H7A1.5 1.5 0 0 1 5.5 13V8A1.5 1.5 0 0 1 7 6.5Z"/><path d="M9.8 10.4a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0 -4.4 0Z"/><path d="M3.5 15c.4 2.4 4 4.3 8.5 4.3s8.1-1.9 8.5-4.3 M10.4 17.6l1.8 1.7-1.8 1.7"/>';
  static const flashAuto = '<path class="b" d="M10.5 2L4 11.5h4.5L6.5 18 13 8.5H8.5Z"/><path d="M14 21.5l3.5-9 3.5 9 M15.3 18.3h4.4"/>';
  static const aperture = '<path class="b" d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z"/><path d="M14.3 8l5.7 9.9 M9.7 8h11.4 M7.4 12l5.7-9.9 M9.7 16L4 6.1 M14.3 16H2.9 M16.6 12l-5.7 9.9"/>';
  static const photos = '<path class="a" d="M11 3h7a3 3 0 0 1 3 3v7a3 3 0 0 1 -3 3h-7a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3Z"/><path class="b" d="M6 8h7a3 3 0 0 1 3 3v7a3 3 0 0 1 -3 3h-7a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3Z"/><path d="M4.5 19.3l3.2-3.2 2.3 2.3 1.6-1.6 2.9 2.9"/>';
  static const iso = '<path class="b" d="M2.5 12a9.5 9.5 0 1 0 19 0a9.5 9.5 0 1 0 -19 0Z"/><path d="M6.4 9.6v4.8 M11.6 10.2c-.3-.4-.8-.6-1.3-.6-.8 0-1.3.4-1.3 1 0 1.3 2.8.9 2.8 2.4 0 .6-.6 1.1-1.4 1.1-.6 0-1.1-.3-1.4-.7"/><path d="M13.6 12a2.4 2.4 0 1 0 4.8 0a2.4 2.4 0 1 0 -4.8 0Z"/>';
  static const sidebar = '<path class="b" d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z"/><path d="M10 3.5v17"/>';
  static const sidebarMenu = '<path class="b" d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z"/><path d="M11 3.5v17"/><path d="M5.9 8a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/><path d="M5.9 12a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/><path d="M5.9 16a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/>';
  static const sidebarWide = '<path class="b" d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z"/><path d="M11 6.5h5a1.5 1.5 0 0 1 1.5 1.5v8a1.5 1.5 0 0 1 -1.5 1.5h-5a1.5 1.5 0 0 1 -1.5 -1.5v-8a1.5 1.5 0 0 1 1.5 -1.5Z"/><path d="M5.3 9a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" fill="currentColor" stroke="none"/><path d="M5.3 12a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" fill="currentColor" stroke="none"/><path d="M5.3 15a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" fill="currentColor" stroke="none"/>';
  static const apps = '<path class="b" d="M3.7 7a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0 -6.6 0Z"/><path class="b" d="M13.7 7a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0 -6.6 0Z"/><path class="b" d="M3.7 17a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0 -6.6 0Z"/><path class="b" d="M13.7 17a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0 -6.6 0Z"/>';
  static const cursorClick = '<path class="b" d="M10 10l10 3.8-4.3 1.6-1.6 4.3Z"/><path d="M7.2 3.6l1 2 M3.6 7.2l2 1 M3 11.5h2.2 M11.5 3v2.2"/>';
  static const move = '<path d="M12 3v18 M3 12h18 M9 5.5L12 3l3 2.5 M9 18.5l3 2.5 3-2.5 M5.5 9L3 12l2.5 3 M18.5 9l2.5 3-2.5 3"/>';
  static const fastForward = '<path d="M2.5 12h6.5 M6.5 9l3 3-3 3 M12 6l6 6-6 6 M16 6l6 6-6 6"/>';
  static const help = '<path class="b" d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z"/><path d="M9.5 9.4a2.5 2.5 0 1 1 3.6 2.3c-.7.3-1.1.8-1.1 1.6v.4"/><path d="M10.9 16.9a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/>';
  static const warning = '<path class="b" d="M10.3 4.4a2 2 0 0 1 3.4 0l7.3 12.5a2 2 0 0 1-1.7 3H4.7a2 2 0 0 1-1.7-3Z"/><path d="M12 9.5v4"/><path d="M10.9 16.7a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/>';
  static const checkCircle = '<path class="b" d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z"/><path d="M8 12.3l2.7 2.7 5.3-5.5"/>';
  static const calendar = '<path class="b" d="M6 5h12a3 3 0 0 1 3 3v10a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-10a3 3 0 0 1 3 -3Z"/><path d="M3.5 10h17"/><path d="M8 3v4 M16 3v4"/><path d="M6.9 14a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/><path d="M10.9 14a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/><path d="M14.9 14a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/><path d="M6.9 17.5a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/><path d="M10.9 17.5a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/>';
  static const location = '<path class="b" d="M12 21.5s7-6 7-11.5a7 7 0 0 0-14 0c0 5.5 7 11.5 7 11.5Z"/><path d="M9.4 10a2.6 2.6 0 1 0 5.2 0a2.6 2.6 0 1 0 -5.2 0Z"/>';
  static const upload = '<path class="b" d="M7 10h10a3 3 0 0 1 3 3v5a3 3 0 0 1 -3 3h-10a3 3 0 0 1 -3 -3v-5a3 3 0 0 1 3 -3Z"/><path d="M12 8.5V3 M8.5 6.3L12 2.8l3.5 3.5"/><path d="M12 10.5V15"/>';
  static const mailOpen = '<path class="b" d="M3 10l9-6.5 9 6.5v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2Z"/><path d="M3.5 10.3l8.5 5.7 8.5-5.7"/>';
  static const home = '<path class="b" d="M4 10.5L12 4l8 6.5V19a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2Z"/><path d="M9.7 14a2.3 2.3 0 1 0 4.6 0a2.3 2.3 0 1 0 -4.6 0Z"/>';
  static const inbox = '<path class="b" d="M6 4h12a3 3 0 0 1 3 3v10a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-10a3 3 0 0 1 3 -3Z"/><path d="M3.5 13H8l1.5 2.5h5L16 13h4.5 M8 8.5h8"/>';
  static const sleep = '<path class="b" d="M18 15A7.5 7.5 0 1 1 9 5.5a6 6 0 0 0 9 9.5Z"/><path d="M15 2.5h4.5L15 7.5h4.5"/>';
  static const noSmoking = '<path class="b" d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z"/><path d="M5.8 5.8l12.4 12.4 M7 12.5h5 M15 12.5h2"/>';
  static const keyBox = '<path class="b" d="M6 3h8a3 3 0 0 1 3 3v6a3 3 0 0 1 -3 3h-8a3 3 0 0 1 -3 -3v-6a3 3 0 0 1 3 -3Z"/><path d="M14 17a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0Z M14 17h7 M19 17v2.5 M21 17v2"/>';
  static const cloud = '<path class="b" d="M7 19a4.5 4.5 0 0 1-.6-9 6 6 0 0 1 11.4 1.5A3.8 3.8 0 0 1 17.5 19Z"/>';
  static const cloudMoon = '<path class="a" d="M15 3.2a4.3 4.3 0 0 0 5.8 5.8A4.5 4.5 0 1 1 15 3.2Z"/><path class="b" d="M7 20.5a3.8 3.8 0 0 1-.5-7.6 5 5 0 0 1 9.6 1.3 3.2 3.2 0 0 1-.6 6.3Z"/>';
  static const hexagons = '<path class="b" d="M8 2.8l3.5 2v4l-3.5 2-3.5-2v-4Z"/><path class="b" d="M8 13.2l3.5 2v4l-3.5 2-3.5-2v-4Z"/><path class="a" d="M16 8l3.5 2v4l-3.5 2-3.5-2v-4Z"/>';
  static const candles = '<path class="b" d="M5.5 8h1a1 1 0 0 1 1 1v5a1 1 0 0 1 -1 1h-1a1 1 0 0 1 -1 -1v-5a1 1 0 0 1 1 -1Z"/><path class="b bad" d="M11.5 6h1a1 1 0 0 1 1 1v6a1 1 0 0 1 -1 1h-1a1 1 0 0 1 -1 -1v-6a1 1 0 0 1 1 -1Z"/><path class="b" d="M17.5 9h1a1 1 0 0 1 1 1v4a1 1 0 0 1 -1 1h-1a1 1 0 0 1 -1 -1v-4a1 1 0 0 1 1 -1Z"/><path d="M6 5v3 M6 15v4 M18 6v3 M18 15v3"/><path class="bad" d="M12 3v3 M12 14v5"/>';
  static const lockCoin = '<path class="b" d="M8 10h8a3 3 0 0 1 3 3v5a3 3 0 0 1 -3 3h-8a3 3 0 0 1 -3 -3v-5a3 3 0 0 1 3 -3Z"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/><path d="M9.7 15.5a2.3 2.3 0 1 0 4.6 0a2.3 2.3 0 1 0 -4.6 0Z"/>';
  static const sparkles = '<path class="b" d="M14 3l1.6 4.4L20 9l-4.4 1.6L14 15l-1.6-4.4L8 9l4.4-1.6Z"/><path class="a" d="M6.5 14l.9 2.1 2.1.9-2.1.9-.9 2.1-.9-2.1-2.1-.9 2.1-.9Z"/>';
  static const network = '<path d="M12 3l7.5 4.5v9L12 21l-7.5-4.5v-9Z M12 3v18 M4.5 7.5l15 9 M19.5 7.5l-15 9"/><path class="b" d="M10.3 3.2a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z"/><path class="b" d="M17.8 7.5a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z"/><path class="b" d="M17.8 16.5a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z"/><path class="b" d="M10.3 20.8a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z"/><path class="b" d="M2.8 16.5a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z"/><path class="b" d="M2.8 7.5a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z"/><path class="b" d="M10 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0Z"/>';
  static const laptop = '<path class="b" d="M5 4.5h14a1 1 0 0 1 1 1V16H4V5.5a1 1 0 0 1 1-1Z"/><path d="M2.5 19.5h19"/><path d="M10.5 7.5h3a1 1 0 0 1 1 1v3a1 1 0 0 1 -1 1h-3a1 1 0 0 1 -1 -1v-3a1 1 0 0 1 1 -1Z"/>';
  static const presenter = '<path class="b" d="M12 3.5h7a2 2 0 0 1 2 2v5a2 2 0 0 1 -2 2h-7a2 2 0 0 1 -2 -2v-5a2 2 0 0 1 2 -2Z"/><path d="M13 7h5 M13 9.5h3"/><path d="M3.3 6.5a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0 -4.4 0Z M2.5 21v-5.5a3 3 0 0 1 6 0V21 M8.5 13.5h3"/>';
  static const binary = '<path d="M4.2 3.5h0a1.7 1.7 0 0 1 1.7 1.7v2.6a1.7 1.7 0 0 1 -1.7 1.7h-0a1.7 1.7 0 0 1 -1.7 -1.7v-2.6a1.7 1.7 0 0 1 1.7 -1.7Z M9.5 3.5v6 M14.7 3.5h0a1.7 1.7 0 0 1 1.7 1.7v2.6a1.7 1.7 0 0 1 -1.7 1.7h-0a1.7 1.7 0 0 1 -1.7 -1.7v-2.6a1.7 1.7 0 0 1 1.7 -1.7Z M20 3.5v6 M4.2 14.5v6 M9.5 14.5h0a1.7 1.7 0 0 1 1.7 1.7v2.6a1.7 1.7 0 0 1 -1.7 1.7h-0a1.7 1.7 0 0 1 -1.7 -1.7v-2.6a1.7 1.7 0 0 1 1.7 -1.7Z M14.7 14.5h0a1.7 1.7 0 0 1 1.7 1.7v2.6a1.7 1.7 0 0 1 -1.7 1.7h-0a1.7 1.7 0 0 1 -1.7 -1.7v-2.6a1.7 1.7 0 0 1 1.7 -1.7Z M20 14.5v6"/>';
  static const batteryCharge = '<path class="b" d="M6 7h12a3 3 0 0 1 3 3v7a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3Z"/><path d="M7.5 7V4.5 M16.5 7V4.5"/><path d="M12.8 9.5l-2.5 4.5h3.4l-2.5 4.5"/>';
  static const banknote = '<path class="b" d="M5.5 5.5h13a3 3 0 0 1 3 3v7a3 3 0 0 1 -3 3h-13a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3Z"/><path d="M9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z"/><path d="M5 12a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" fill="currentColor" stroke="none"/><path d="M17 12a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" fill="currentColor" stroke="none"/>';
  static const cube = '<path class="b" d="M12 3l8 4.5v9L12 21l-8-4.5v-9Z"/><path d="M4.5 7.8L12 12l7.5-4.2 M12 12v8.5"/>';
  static const database = '<path class="b" d="M4 6c0-1.7 3.6-3 8-3s8 1.3 8 3v12c0 1.7-3.6 3-8 3s-8-1.3-8-3Z"/><path d="M4.5 6.5c.8 1.5 4 2.5 7.5 2.5s6.7-1 7.5-2.5 M4.5 12.5c.8 1.5 4 2.5 7.5 2.5s6.7-1 7.5-2.5"/>';
  static const searchCode = '<path class="b" d="M3.5 10.5a7 7 0 1 0 14 0a7 7 0 1 0 -14 0Z"/><path d="M15.8 15.8L21 21"/><path d="M9 8.3l-2.2 2.2L9 12.7 M12 8.3l2.2 2.2-2.2 2.2"/>';
  static const bug = '<path class="b" d="M8 10a4 4 0 0 1 8 0v4.5a4 4 0 0 1-8 0Z"/><path d="M9.6 6.6L8 4.5 M14.4 6.6L16 4.5 M7.5 11H4 M16.5 11H20 M7.5 15H4.5 M16.5 15h3 M8.7 18L6.5 20.2 M15.3 18l2.2 2.2"/><path d="M12 10v8"/>';
  static const ball = '<path class="b" d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z"/><path d="M12 8l3 2.2-1.2 3.6h-3.6L9 10.2Z M12 8V3.5 M15 10.2l4.3-1.4 M13.8 13.8l2.7 3.7 M10.2 13.8l-2.7 3.7 M9 10.2L4.7 8.8"/>';
  static const trendUp = '<path class="b" d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z"/><path d="M7 15.5l3.5-3.5 2.5 2.5 4-4.5 M14 10h3v3"/>';
  static const globe = '<path class="b" d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z"/><path d="M3.5 12h17 M12 3.2c2.4 2.6 3.7 5.6 3.7 8.8s-1.3 6.2-3.7 8.8 M12 3.2C9.6 5.8 8.3 8.8 8.3 12s1.3 6.2 3.7 8.8"/>';
  static const gift = '<path class="b" d="M5.5 10.5h13a2 2 0 0 1 2 2v6a2 2 0 0 1 -2 2h-13a2 2 0 0 1 -2 -2v-6a2 2 0 0 1 2 -2Z"/><path class="b" d="M4 7h16a1.5 1.5 0 0 1 1.5 1.5v0.5a1.5 1.5 0 0 1 -1.5 1.5h-16a1.5 1.5 0 0 1 -1.5 -1.5v-0.5a1.5 1.5 0 0 1 1.5 -1.5Z"/><path d="M12 7.5v13 M3.5 10.5h17"/><path d="M12 7C10.4 4 7 3.6 7 5.5S10 7 12 7Zm0 0c1.6-3 5-3.4 5-1.5S14 7 12 7Z"/>';
  static const atom = '<path d="M3 12a9 3.6 0 1 0 18 0a9 3.6 0 1 0-18 0Z"/><path d="M3 12a9 3.6 0 1 0 18 0a9 3.6 0 1 0-18 0Z" transform="rotate(60 12 12)"/><path d="M3 12a9 3.6 0 1 0 18 0a9 3.6 0 1 0-18 0Z" transform="rotate(120 12 12)"/><path class="b" d="M10 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0Z"/>';
  static const graduation = '<path class="a" d="M6 11.3V16c0 1.4 2.7 3 6 3s6-1.6 6-3v-4.7L12 14Z"/><path class="b" d="M12 4l10 5-10 5L2 9Z"/><path d="M21.5 9.5v5"/>';
  static const car = '<path class="b" d="M5.2 11l1.4-4.2A2 2 0 0 1 8.5 5.5h7a2 2 0 0 1 1.9 1.3L18.8 11A2 2 0 0 1 21 13v4a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1v-4a2 2 0 0 1 2.2-2Z"/><path d="M6.5 18.5v2 M17.5 18.5v2"/><path d="M5.5 11h13"/><path d="M5.9 14.3a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/><path d="M15.9 14.3a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/>';
  static const alarm = '<path class="b" d="M4.5 13a7.5 7.5 0 1 0 15 0a7.5 7.5 0 1 0 -15 0Z"/><path d="M4.5 4L2.5 6 M19.5 4l2 2 M7 19.8l-1.5 1.7 M17 19.8l1.5 1.7"/><path d="M12 9.5V13l2.5 1.6"/>';
  static const cup = '<path class="b" d="M4 7.5h12V14a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5Z"/><path d="M16 9.5h1.5a2.5 2.5 0 0 1 0 5H15.7 M3 21.5h14"/><path d="M8 2.5v2 M12 2.5v2"/>';
  static const key = '<path class="b" d="M3 9.5a5 5 0 1 0 10 0a5 5 0 1 0 -10 0Z"/><path d="M11.6 13L20 21.5 M17 18.5l2-2 M14.8 16.3l2-2"/><path d="M6.4 9.5a1.6 1.6 0 1 0 3.2 0a1.6 1.6 0 1 0 -3.2 0Z" fill="currentColor" stroke="none"/>';
  static const lockHeart = '<path class="b" d="M7 10h10a3 3 0 0 1 3 3v5a3 3 0 0 1 -3 3h-10a3 3 0 0 1 -3 -3v-5a3 3 0 0 1 3 -3Z"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/><path d="M12 18.4s-3-1.7-3-3.7a1.5 1.5 0 0 1 3-.4 1.5 1.5 0 0 1 3 .4c0 2-3 3.7-3 3.7Z" fill="currentColor" stroke="none"/>';
  static const gauge = '<path class="b" d="M4.2 13.5a7.8 7.8 0 1 0 15.6 0a7.8 7.8 0 1 0 -15.6 0Z"/><path d="M10 2.5h4 M12 2.5v3"/><path d="M12 13.5l3-3.5"/>';
  static const briefcase = '<path class="b" d="M6 7h12a3 3 0 0 1 3 3v7a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3Z"/><path d="M8.5 7V5.5a2 2 0 0 1 2-2h3a2 2 0 0 1 2 2V7"/><path d="M9 12v2.5 M15 12v2.5"/>';
  static const rocket = '<path class="b" d="M14.5 3.5c3 0 6 3 6 6 0 4-5 7.5-7.5 9L9.5 15 6 11.5C7.5 9 11 3.5 14.5 3.5Z"/><path d="M13.2 9a1.8 1.8 0 1 0 3.6 0a1.8 1.8 0 1 0 -3.6 0Z"/><path d="M6.5 13.5L3 14l2.5-3.5 M10.5 17.5L10 21l3.5-2.5 M6 17c-1.2.6-2 2.3-2.2 3.8 1.5-.2 3.2-1 3.8-2.2"/>';
  static const sticker = '<path class="b" d="M5 3h14a2 2 0 0 1 2 2v9l-7 7H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2Z"/><path d="M14 20.5V16a2 2 0 0 1 2-2h4.5"/>';
  static const hand = '<path class="b" d="M8 12.5V5.5a1.5 1.5 0 0 1 3 0V11V4a1.5 1.5 0 0 1 3 0v7V5.5a1.5 1.5 0 0 1 3 0V14c0 4.2-2.6 7.5-6.5 7.5-2.4 0-4-1.1-5.2-3L3.6 14a1.5 1.5 0 0 1 2.5-1.7L8 15Z"/><path d="M11 11V7 M14 11V7"/>';
  static const calc = '<path class="b" d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z"/><path d="M12 6.5v6 M9 9.5h6 M9 16.5h6"/>';
  static const brain = '<path class="b" d="M12 5.2a3 3 0 0 0-5.6-1.3A3.4 3.4 0 0 0 4.2 9a3.4 3.4 0 0 0 .2 6 3.4 3.4 0 0 0 3.3 4.8A3 3 0 0 0 12 20.5Zm0 0a3 3 0 0 1 5.6-1.3A3.4 3.4 0 0 1 19.8 9a3.4 3.4 0 0 1-.2 6 3.4 3.4 0 0 1-3.3 4.8A3 3 0 0 1 12 20.5Z"/><path d="M12 5.5v14.5 M8 9.5c1.2 0 2 .8 2 2 M16 14.5c-1.2 0-2-.8-2-2"/>';
  static const bookOpen = '<path class="b" d="M12 7C10.4 5.5 8 4.9 3.8 5.1v13.4c4.2-.2 6.6.4 8.2 1.9Z"/><path class="b" d="M12 7c1.6-1.5 4-2.1 8.2-1.9v13.4c-4.2-.2-6.6.4-8.2 1.9Z"/>';
  static const wrench = '<path class="b" d="M14.6 3.8a4.6 4.6 0 0 0-4.2 6.1l-6 6a2.1 2.1 0 0 0 3 3l6-6a4.6 4.6 0 0 0 6.1-4.2l-2.6 2.5-2.4-.5-.6-2.4Z"/>';
  static const expand = '<path d="M14 5h5v5 M10 19h-5v-5"/>';
  static const collapse = '<path d="M19 10h-5v-5 M5 14h5v5"/>';
  static const chevronsUpdown = '<path d="M8 9.5l4-4 4 4 M8 14.5l4 4 4-4"/>';
  static const terminal = '<path class="b" d="M6 4h12a3 3 0 0 1 3 3v10a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-10a3 3 0 0 1 3 -3Z"/><path d="M7 9.5l3 2.5-3 2.5 M12.5 15h4.5"/>';
  static const flame = '<path class="b" d="M12 21.5a7 7 0 0 0 7-7c0-3.5-2.5-5.6-3.5-8.6-1 1.8-2 2.6-3 3.1C12.4 6 10.8 4 9.2 2.5 8.6 6 5 8.6 5 14.5a7 7 0 0 0 7 7Z"/><path class="o" d="M12 21a3 3 0 0 1-3-3c0-2 1.5-3 3-5 1.5 2 3 3 3 5a3 3 0 0 1-3 3Z"/>';
  static const drop = '<path class="b" d="M12 3c3.5 4.2 6 7.6 6 11a6 6 0 0 1-12 0c0-3.4 2.5-6.8 6-11Z"/><path d="M9.3 14.3a2.8 2.8 0 0 0 2.7 2.9"/>';
  static const leaf = '<path class="b" d="M20 4c0 9-4.5 14-11 14-1.5 0-2.6-.3-3.6-1C5 10 10 4 20 4Z"/><path d="M4 21l1.9-3.4"/><path d="M6.4 16.8C8.4 13.6 11 11.6 14 10 M9.4 13.9h3.4 M11.5 12.1l-.2-2.8"/>';
  static const wind = '<path d="M3 9h11a3 3 0 1 0-3-3 M3 13h15a3 3 0 1 1-3 3 M3 17h7"/>';
  static const sun = '<path class="b" d="M7.5 12a4.5 4.5 0 1 0 9 0a4.5 4.5 0 1 0 -9 0Z"/><path d="M12 2v2 M12 20v2 M4.9 4.9l1.4 1.4 M17.7 17.7l1.4 1.4 M2 12h2 M20 12h2 M4.9 19.1l1.4-1.4 M17.7 6.3l1.4-1.4"/>';
  static const moon = '<path class="b" d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5Z"/>';
  static const cloudSun = '<path class="o" d="M5.4 10.2A3.7 3.7 0 0 1 12.4 7.6"/><path class="run" d="M9 2.5v1 M3 9H2 M4.6 4.6l.7.7 M13.4 4.6l-.7.7"/><path class="b" d="M9.5 20.5a4 4 0 0 1-.5-8 5.2 5.2 0 0 1 9.9 1.4 3.3 3.3 0 0 1-.6 6.6Z"/>';
  static const storm = '<path class="b" d="M7 16a4.5 4.5 0 0 1-.6-9 6 6 0 0 1 11.4 1.5A3.8 3.8 0 0 1 17.5 16Z"/><path class="run" d="M12.8 17.5l-1.8 2.3h2.6l-1.8 2.5"/>';
  static const rain = '<path class="b" d="M7 15a4.5 4.5 0 0 1-.6-9 6 6 0 0 1 11.4 1.5A3.8 3.8 0 0 1 17.5 15Z"/><path d="M8 18l-1 2.5 M12 18l-1 2.5 M16 18l-1 2.5"/>';
  static const snow = '<path class="b" d="M7 15a4.5 4.5 0 0 1-.6-9 6 6 0 0 1 11.4 1.5A3.8 3.8 0 0 1 17.5 15Z"/><path class="b" d="M6.9 19a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z"/><path class="b" d="M10.9 20.7a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z"/><path class="b" d="M14.9 19a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z"/>';
  static const snowflake = '<path d="M12 2.5v19 M3.8 7.2l16.4 9.6 M3.8 16.8l16.4-9.6 M9.6 3.8L12 5.3l2.4-1.5 M9.6 20.2l2.4-1.5 2.4 1.5 M4.2 10.3l2.4-.1 1.2-2.5 M19.8 13.7l-2.4.1-1.2 2.5"/>';
  static const fog = '<path d="M3 6h14 M3 10h18 M5 14h16 M3 18h13"/>';
  static const brush = '<path d="M12 2.5v5"/><path class="b" d="M7 9.5h10v3.5a2 2 0 0 1-2 2H9a2 2 0 0 1-2-2Z"/><path d="M8.5 15v6 M11 15v4.5 M13.5 15v6 M16 15v4.5"/>';
  static const bucket = '<path class="b" d="M6 8h11l-1.5 11a2 2 0 0 1-2 1.7h-4a2 2 0 0 1-2-1.7Z"/><path d="M6 8c0-2.2 2.5-4 5.5-4S17 5.8 17 8"/><path class="b info" d="M20 12.5c1 1.5 1.6 2.5 1.6 3.3a1.6 1.6 0 0 1-3.2 0c0-.8.6-1.8 1.6-3.3Z"/>';
  static const swatches = '<path class="b" d="M6.5 3h0a3.5 3.5 0 0 1 3.5 3.5v11a3.5 3.5 0 0 1 -3.5 3.5h-0a3.5 3.5 0 0 1 -3.5 -3.5v-11a3.5 3.5 0 0 1 3.5 -3.5Z"/><path class="b orange" d="M10 9l4.2-4a2 2 0 0 1 2.8.1l1.9 1.9a2 2 0 0 1 0 2.8L10 18.5Z"/><path class="b ok" d="M12 21h7a2 2 0 0 0 2-2v-3a2 2 0 0 0-2-2h-1.2Z"/><path d="M5.4 17a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" fill="currentColor" stroke="none"/>';
  static const contrast = '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z"/><path class="b" d="M12 3a9 9 0 0 1 0 18Z"/>';
  static const feather = '<path class="b" d="M20 4c-6 0-11.5 4-12.6 10.5L6.5 17l2.4-.9C15 15 19 10 20 4Z"/><path d="M3.5 20.5L6.8 17.2"/><path d="M7 17l7-7"/>';
  static const union = '<path class="b" d="M6 3h6a3 3 0 0 1 3 3v6a3 3 0 0 1 -3 3h-6a3 3 0 0 1 -3 -3v-6a3 3 0 0 1 3 -3Z"/><path d="M12 9h6a3 3 0 0 1 3 3v6a3 3 0 0 1 -3 3h-6a3 3 0 0 1 -3 -3v-6a3 3 0 0 1 3 -3Z"/>';
  static const selectBox = '<path d="M7.5 5h9 M7.5 19h9 M5 7.5v9 M19 7.5v9"/><path class="b" d="M4 3h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z"/><path class="b" d="M18 3h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z"/><path class="b" d="M4 17h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z"/><path class="b" d="M18 17h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z"/>';
  static const marker = '<path class="b" d="M14 3.5l6.5 6.5-7.5 7.5H9.5L6.5 14.5V11Z"/><path d="M3 21h9 M6.5 14.5l-2 4h3.5l1.5-1"/>';
  static const ruler = '<path class="b" d="M3.6 16.4L16.4 3.6a1.4 1.4 0 0 1 2 0l2 2a1.4 1.4 0 0 1 0 2L7.6 20.4a1.4 1.4 0 0 1-2 0l-2-2a1.4 1.4 0 0 1 0-2Z"/><path d="M7 13l2 2 M10 10l2 2 M13 7l2 2"/>';
  static const layers = '<path class="b" d="M12 3l9 5-9 5-9-5Z"/><path d="M3 12.5l9 5 9-5 M3 16.8l9 5 9-5"/>';
  static const split = '<path class="b" d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z"/><path d="M12 3.5v17 M7.8 10l-2 2 2 2 M16.2 10l2 2-2 2"/>';
  static const penNib = '<path class="b" d="M12 3l6 6.5-2.2 7.5H8.2L6 9.5Z"/><path d="M12 3.5V11"/><path d="M10.7 12.4a1.3 1.3 0 1 0 2.6 0a1.3 1.3 0 1 0 -2.6 0Z" fill="currentColor" stroke="none"/><path d="M7.5 20.5h9"/>';
  static const roller = '<path class="b" d="M6 3h10a2 2 0 0 1 2 2v2a2 2 0 0 1 -2 2h-10a2 2 0 0 1 -2 -2v-2a2 2 0 0 1 2 -2Z"/><path d="M18 6h2a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-8v3"/><path class="b" d="M11.5 14h1a1.5 1.5 0 0 1 1.5 1.5v4.5a1.5 1.5 0 0 1 -1.5 1.5h-1a1.5 1.5 0 0 1 -1.5 -1.5v-4.5a1.5 1.5 0 0 1 1.5 -1.5Z"/>';
  static const crop = '<path d="M6 2v14a2 2 0 0 0 2 2h14 M18 22V8a2 2 0 0 0-2-2H2"/>';
  static const palette = '<path class="b" d="M12 3a9 9 0 0 0 0 18c1.3 0 2-.8 2-1.8 0-1.4-1.5-1.8-1.5-3 0-1 .8-1.7 1.8-1.7H17a4 4 0 0 0 4-4C21 6.4 17 3 12 3Z"/><path d="M6.3 11a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0Z" fill="currentColor" stroke="none"/><path d="M8.8 7a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0Z" fill="currentColor" stroke="none"/><path d="M13.3 7a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0Z" fill="currentColor" stroke="none"/><path d="M16.3 10.5a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0Z" fill="currentColor" stroke="none"/>';
  static const bezier = '<path d="M5 15.5C6.5 9.5 17.5 9.5 19 15.5 M3 6h7 M14 6h7"/><path class="b" d="M4 15h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z"/><path class="b" d="M18 15h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z"/><path class="b" d="M11 4h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z"/>';
  static const folder = '<path class="b" d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2Z"/><path d="M3.5 10h17"/>';
  static const folderOpen = '<path class="a" d="M3 17V6a2 2 0 0 1 2-2h4l2 2h6a2 2 0 0 1 2 2v2H7.5a2 2 0 0 0-1.9 1.4Z"/><path class="b" d="M5.6 11.4A2 2 0 0 1 7.5 10H20a1.5 1.5 0 0 1 1.4 2l-2 6.6a2 2 0 0 1-1.9 1.4H4.5a1.5 1.5 0 0 1-1.4-2Z"/>';
  static const folders = '<path d="M7 6V5a1.5 1.5 0 0 1 1.5-1.5h3l1.5 1.5h6.5A1.5 1.5 0 0 1 21 6.5V14a1.5 1.5 0 0 1-1.5 1.5H19"/><path class="b" d="M3 10a2 2 0 0 1 2-2h3l2 2h5a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2Z"/>';
  static const archive = '<path class="b" d="M4.5 4h15a1.5 1.5 0 0 1 1.5 1.5v2a1.5 1.5 0 0 1 -1.5 1.5h-15a1.5 1.5 0 0 1 -1.5 -1.5v-2a1.5 1.5 0 0 1 1.5 -1.5Z"/><path class="b" d="M4.5 10h15v8a2 2 0 0 1-2 2h-11a2 2 0 0 1-2-2Z"/><path d="M10 13.5h4 M3.5 9.5h17"/>';
  static const planAsterisk = '<path d="M12 3.2v17.6 M4.4 7.6l15.2 8.8 M19.6 7.6l-15.2 8.8" stroke-width="3.4"/>';
  static const planSun = '<circle cx="12" cy="12" r="5.4" fill="currentColor" stroke="none"/><circle cx="21.30" cy="12.00" r="1.05" fill="currentColor" stroke="none"/><circle cx="18.58" cy="18.58" r="1.05" fill="currentColor" stroke="none"/><circle cx="12.00" cy="21.30" r="1.05" fill="currentColor" stroke="none"/><circle cx="5.42" cy="18.58" r="1.05" fill="currentColor" stroke="none"/><circle cx="2.70" cy="12.00" r="1.05" fill="currentColor" stroke="none"/><circle cx="5.42" cy="5.42" r="1.05" fill="currentColor" stroke="none"/><circle cx="12.00" cy="2.70" r="1.05" fill="currentColor" stroke="none"/><circle cx="18.58" cy="5.42" r="1.05" fill="currentColor" stroke="none"/>';
  static const planMoon = '<path d="M20.6 14.6A9 9 0 1 1 9.4 3.4a7.3 7.3 0 0 0 11.2 11.2Z" fill="currentColor" stroke="none"/>';
  static const planEvent = '<rect x="3.5" y="3.5" width="17" height="17" rx="5"/><path d="M3.9 8.4h16.2"/><circle cx="8.6" cy="16" r="1" fill="currentColor" stroke="none"/><circle cx="11.8" cy="16" r="1" fill="currentColor" stroke="none"/><circle cx="12.2" cy="12.4" r="1" fill="currentColor" stroke="none"/><circle cx="15.8" cy="12.4" r="1" fill="currentColor" stroke="none"/>';
  static const planBox = '<rect x="3.5" y="3.5" width="17" height="17" rx="6"/>';
  static const planHabit = '<circle cx="20.50" cy="12.00" r="0.9" fill="currentColor" stroke="none"/><circle cx="19.36" cy="16.25" r="0.9" fill="currentColor" stroke="none"/><circle cx="16.25" cy="19.36" r="0.9" fill="currentColor" stroke="none"/><circle cx="12.00" cy="20.50" r="0.9" fill="currentColor" stroke="none"/><circle cx="7.75" cy="19.36" r="0.9" fill="currentColor" stroke="none"/><circle cx="4.64" cy="16.25" r="0.9" fill="currentColor" stroke="none"/><circle cx="3.50" cy="12.00" r="0.9" fill="currentColor" stroke="none"/><circle cx="4.64" cy="7.75" r="0.9" fill="currentColor" stroke="none"/><circle cx="7.75" cy="4.64" r="0.9" fill="currentColor" stroke="none"/><circle cx="12.00" cy="3.50" r="0.9" fill="currentColor" stroke="none"/><circle cx="16.25" cy="4.64" r="0.9" fill="currentColor" stroke="none"/><circle cx="19.36" cy="7.75" r="0.9" fill="currentColor" stroke="none"/>';
  static const planGear = '<path d="M12 3.4l7.4 4.3v8.6L12 20.6l-7.4-4.3V7.7Z" stroke-width="4.2"/>';
  static const planPlus = '<path d="M12 4.5v15 M4.5 12h15" stroke-width="3.2"/>';
  static const pill = '<path class="b" d="M11.29 17.65L17.65 11.29A3.5 3.5 0 0 0 12.71 6.35L6.35 12.71A3.5 3.5 0 0 0 11.29 17.65z"/><path d="M9.53 9.53l4.94 4.94"/>';
  static const film = '<rect class="b" x="4" y="5" width="16" height="14" rx="2"/><path d="M8 5v14M16 5v14M4 9.5h4M4 14.5h4M16 9.5h4M16 14.5h4"/>';
  static const heart = '<path class="b" d="M12 20s-7.5-4.6-7.5-10.2A4.3 4.3 0 0 1 12 7.4a4.3 4.3 0 0 1 7.5 2.4C19.5 15.4 12 20 12 20z"/>';
  static const bag = '<path class="b" d="M6 8h12l1 12H5z"/><path d="M9 11V7a3 3 0 0 1 6 0v4"/>';
  static const food = '<path d="M7 4v6a2 2 0 0 0 4 0V4M9 4v16M16 20V4c-2 1.5-3 4-3 7h3"/>';
  static const shirt = '<path class="b" d="M8 4L3 7l2 4 3-1v10h8V10l3 1 2-4-5-3a4 4 0 0 1-8 0z"/>';
  static const book = '<path class="b" d="M5 5.5A1.5 1.5 0 0 1 6.5 4H19v13H6.5A1.5 1.5 0 0 0 5 18.5z"/><path d="M5 18.5A1.5 1.5 0 0 0 6.5 20H19v-3M9 8h6"/>';
  static const dumbbell = '<path d="M3 10v4M6 8v8M18 8v8M21 10v4M6 12h12"/>';
  static const phone = '<rect class="b" x="7" y="3" width="10" height="18" rx="2.5"/><path d="M11 18h2"/>';
  static const plane = '<path class="b" d="M21 3L3 10.5l6 2.5 2.5 6z"/><path d="M9 13l6-5"/>';
  static const paw = '<path class="b" d="M12 12.5c-3 0-5 2.5-5 4.5 0 1.7 1.5 2.5 3 2.5 1 0 1.5-.5 2-.5s1 .5 2 .5c1.5 0 3-.8 3-2.5 0-2-2-4.5-5-4.5z"/><circle cx="6.5" cy="9.5" r="1.6"/><circle cx="10" cy="6" r="1.6"/><circle cx="14" cy="6" r="1.6"/><circle cx="17.5" cy="9.5" r="1.6"/>';
  static const scissors = '<circle cx="6" cy="6.5" r="2.5"/><circle cx="6" cy="17.5" r="2.5"/><path d="M8 8l12 9M8 16l12-9"/>';
  static const music = '<path d="M9 18V6l10-2v12"/><circle class="b" cx="6.5" cy="18" r="2.5"/><circle class="b" cx="16.5" cy="16" r="2.5"/>';
  static const tools = '<path class="b" d="M15 4a4.5 4.5 0 0 0-4 6.3L4.5 16.8a2 2 0 0 0 2.7 2.7l6.5-6.5A4.5 4.5 0 0 0 20 9l-3 3-2.5-.5L14 9l3-3a4.5 4.5 0 0 0-2-2z"/>';

  static const all = <String, String>{
    'plus': plus,
    'close': close,
    'check': check,
    'search': search,
    'edit': edit,
    'trash': trash,
    'copy': copy,
    'download': download,
    'share': share,
    'link': link,
    'more': more,
    'hash': hash,
    'menu': menu,
    'refresh': refresh,
    'chevron-left': chevronLeft,
    'chevron-right': chevronRight,
    'chevron-down': chevronDown,
    'arrow-right': arrowRight,
    'sort': sort,
    'external': external,
    'logout': logout,
    'file': file,
    'image': image,
    'video': video,
    'code': code,
    'chart': chart,
    'play': play,
    'pause': pause,
    'user': user,
    'chat': chat,
    'call': call,
    'message': message,
    'smile': smile,
    'info': info,
    'error': error,
    'lock': lock,
    'eye': eye,
    'eye-off': eyeOff,
    'shield': shield,
    'clock': clock,
    'bolt': bolt,
    'wallet': wallet,
    'card': card,
    'cart': cart,
    'tag': tag,
    'mic': mic,
    'star': star,
    'bell': bell,
    'target': target,
    'chevron-up': chevronUp,
    'backspace': backspace,
    'settings': settings,
    'photo-round': photoRound,
    'flower': flower,
    'photo-ai': photoAi,
    'panorama': panorama,
    'camera': camera,
    'photo-scan': photoScan,
    'instant': instant,
    'photo-add': photoAdd,
    'camera-flip': cameraFlip,
    'flash-auto': flashAuto,
    'aperture': aperture,
    'photos': photos,
    'iso': iso,
    'sidebar': sidebar,
    'sidebar-menu': sidebarMenu,
    'sidebar-wide': sidebarWide,
    'apps': apps,
    'cursor-click': cursorClick,
    'move': move,
    'fast-forward': fastForward,
    'help': help,
    'warning': warning,
    'check-circle': checkCircle,
    'calendar': calendar,
    'location': location,
    'upload': upload,
    'mail-open': mailOpen,
    'home': home,
    'inbox': inbox,
    'sleep': sleep,
    'no-smoking': noSmoking,
    'key-box': keyBox,
    'cloud': cloud,
    'cloud-moon': cloudMoon,
    'hexagons': hexagons,
    'candles': candles,
    'lock-coin': lockCoin,
    'sparkles': sparkles,
    'network': network,
    'laptop': laptop,
    'presenter': presenter,
    'binary': binary,
    'battery-charge': batteryCharge,
    'banknote': banknote,
    'cube': cube,
    'database': database,
    'search-code': searchCode,
    'bug': bug,
    'ball': ball,
    'trend-up': trendUp,
    'globe': globe,
    'gift': gift,
    'atom': atom,
    'graduation': graduation,
    'car': car,
    'alarm': alarm,
    'cup': cup,
    'key': key,
    'lock-heart': lockHeart,
    'gauge': gauge,
    'briefcase': briefcase,
    'rocket': rocket,
    'sticker': sticker,
    'hand': hand,
    'calc': calc,
    'brain': brain,
    'book-open': bookOpen,
    'wrench': wrench,
    'expand': expand,
    'collapse': collapse,
    'chevrons-updown': chevronsUpdown,
    'terminal': terminal,
    'flame': flame,
    'drop': drop,
    'leaf': leaf,
    'wind': wind,
    'sun': sun,
    'moon': moon,
    'cloud-sun': cloudSun,
    'storm': storm,
    'rain': rain,
    'snow': snow,
    'snowflake': snowflake,
    'fog': fog,
    'brush': brush,
    'bucket': bucket,
    'swatches': swatches,
    'contrast': contrast,
    'feather': feather,
    'union': union,
    'select-box': selectBox,
    'marker': marker,
    'ruler': ruler,
    'layers': layers,
    'split': split,
    'pen-nib': penNib,
    'roller': roller,
    'crop': crop,
    'palette': palette,
    'bezier': bezier,
    'folder': folder,
    'folder-open': folderOpen,
    'folders': folders,
    'archive': archive,
    'plan-asterisk': planAsterisk,
    'plan-sun': planSun,
    'plan-moon': planMoon,
    'plan-event': planEvent,
    'plan-box': planBox,
    'plan-habit': planHabit,
    'plan-gear': planGear,
    'plan-plus': planPlus,
    'pill': pill,
    'film': film,
    'heart': heart,
    'bag': bag,
    'food': food,
    'shirt': shirt,
    'book': book,
    'dumbbell': dumbbell,
    'phone': phone,
    'plane': plane,
    'paw': paw,
    'scissors': scissors,
    'music': music,
    'tools': tools,
  };
}

/// Цветные иконки, вид «Мягкие»: те же имена, что в SIcons.
class SIconsColor {
  static const plus = '<path d="M12 5v14M5 12h14" style="stroke:var(--ok)"/>';
  static const close = '<path d="M6 6l12 12M18 6L6 18" style="stroke:var(--bad)"/>';
  static const check = '<path d="M5 12.5l4.5 4.5L19 7.5" style="stroke:var(--ok)"/>';
  static const search = '<circle cx="11" cy="11" r="6.5" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M16 16l4 4" style="stroke:var(--blue)"/>';
  static const edit = '<path d="M4 20h4L19 9l-4-4L4 16z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M13.5 6.5l4 4" style="stroke:var(--orange)"/>';
  static const trash = '<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5" style="stroke:var(--bad)"/>';
  static const copy = '<rect x="8" y="8" width="12" height="12" rx="2" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3" style="stroke:var(--info)"/>';
  static const download = '<path d="M12 4v10M8 10l4 4 4-4M5 19h14" style="stroke:var(--blue)"/>';
  static const share = '<circle cx="6" cy="12" r="2.5" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><circle cx="17" cy="6" r="2.5" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><circle cx="17" cy="18" r="2.5" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M8.2 10.8l6.6-3.6M8.2 13.2l6.6 3.6" style="stroke:var(--teal)"/>';
  static const link = '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1" style="stroke:var(--info)"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1" style="stroke:var(--info)"/>';
  static const more = '<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3" style="stroke:var(--mut)"/>';
  static const hash = '<path d="M5 9h14M5 15h14M10 4L8 20M16 4l-2 16" style="stroke:var(--plan)"/>';
  static const menu = '<path d="M4 7h16M4 12h16M4 17h16" style="stroke:var(--mut)"/>';
  static const refresh = '<path d="M4.5 12a7.5 7.5 0 1 0 2.2-5.3M4.5 4v4h4" style="stroke:var(--teal)"/>';
  static const chevronLeft = '<path d="M15 6l-6 6 6 6" style="stroke:var(--mut)"/>';
  static const chevronRight = '<path d="M9 6l6 6-6 6" style="stroke:var(--mut)"/>';
  static const chevronDown = '<path d="M6 9l6 6 6-6" style="stroke:var(--mut)"/>';
  static const arrowRight = '<path d="M5 12h14M13 6l6 6-6 6" style="stroke:var(--mut)"/>';
  static const sort = '<path d="M8 9l4-4 4 4M8 15l4 4 4-4" style="stroke:var(--mut)"/>';
  static const external = '<path d="M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5" style="stroke:var(--info)"/>';
  static const logout = '<path d="M14 4h5v16h-5M10 8l-4 4 4 4M6 12h10" style="stroke:var(--bad)"/>';
  static const file = '<path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M14 3v5h5" style="stroke:var(--info)"/>';
  static const image = '<rect x="3" y="4" width="18" height="16" rx="3.5" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><circle cx="15.5" cy="9.5" r="1.6" style="stroke:var(--blue)"/><path d="M4 17.5l4.6-4.8a1 1 0 0 1 1.5.1l2.4 3.1 1.8-2.3a1 1 0 0 1 1.5 0L20 16" style="stroke:var(--blue)"/>';
  static const video = '<rect x="2.5" y="6" width="13" height="12" rx="3" style="fill:var(--pink);stroke:var(--pink)" fill-opacity=".2"/><path d="M15.5 10.5l4.3-2.6a.8.8 0 0 1 1.2.7v6.8a.8.8 0 0 1-1.2.7l-4.3-2.6" style="stroke:var(--pink)"/><path d="M7.5 10v4l3.2-2z" style="fill:var(--pink);stroke:var(--pink)" fill-opacity=".2"/>';
  static const code = '<path d="M8 7l-5 5 5 5M16 7l5 5-5 5M13.5 5l-3 14" style="stroke:var(--plan)"/>';
  static const chart = '<path d="M4 20V10M10 20V4M16 20v-7M21 20H3" style="stroke:var(--ok)"/>';
  static const play = '<path d="M8 5.5v13l10-6.5z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/>';
  static const pause = '<path d="M9 5v14M15 5v14" style="stroke:var(--ok)"/>';
  static const user = '<circle cx="12" cy="12" r="9" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><circle cx="12" cy="10" r="3" style="stroke:var(--blue)"/><path d="M6.6 18.4a6.5 6.5 0 0 1 10.8 0" style="stroke:var(--blue)"/>';
  static const chat = '<path d="M4 5h16v11H9l-5 4z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M8 9.5h8M8 12.5h5" style="stroke:var(--info)"/>';
  static const call = '<path d="M5 4h3.5l1.5 4-2 1.5a11 11 0 0 0 6.5 6.5L16 14l4 1.5V19a1 1 0 0 1-1 1A15 15 0 0 1 4 5a1 1 0 0 1 1-1z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/>';
  static const message = '<path d="M4 12a8 8 0 1 1 3.2 6.4L4 19.5l1.1-3.2A8 8 0 0 1 4 12z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/>';
  static const smile = '<circle cx="12" cy="12" r="8.5" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M9 10h.01M15 10h.01M8.8 14a4.3 4.3 0 0 0 6.4 0" style="stroke:var(--run)"/>';
  static const info = '<circle cx="12" cy="12" r="9" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M12 11v5M12 8h.01" style="stroke:var(--info)"/>';
  static const error = '<circle cx="12" cy="12" r="9" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/><path d="M12 8v5M12 16h.01" style="stroke:var(--bad)"/>';
  static const lock = '<rect x="5" y="11" width="14" height="9" rx="2" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M8 11V8a4 4 0 0 1 8 0v3" style="stroke:var(--run)"/>';
  static const eye = '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><circle cx="12" cy="12" r="3" style="stroke:var(--plan)"/>';
  static const eyeOff = '<path d="M3 3l18 18M10.6 6a9.5 9.5 0 0 1 1.4-.1c6 0 9.5 6.6 9.5 6.6a16 16 0 0 1-2.3 3M6.6 6.7C4 8.4 2.5 12 2.5 12S6 18.5 12 18.5c1.6 0 3-.4 4.2-1.1M9.9 9.9a3 3 0 0 0 4.2 4.2" style="stroke:var(--mut)"/>';
  static const shield = '<path d="M12 3l7 3v5c0 4.5-3 8-7 10-4-2-7-5.5-7-10V6z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/>';
  static const clock = '<circle cx="12" cy="13" r="7.5" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M12 9.5V13l2.5 1.5M5 4.5L3 6.5M19 4.5l2 2" style="stroke:var(--orange)"/>';
  static const bolt = '<path d="M13 3L5 13.5h6L10.5 21 19 10.5h-6z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/>';
  static const wallet = '<path d="M4 7.5A2.5 2.5 0 0 1 6.5 5H18v3" style="stroke:var(--teal)"/><rect x="4" y="8" width="16" height="11" rx="2.5" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M16 13.5h.01" style="stroke:var(--teal)"/>';
  static const card = '<rect x="3" y="5.5" width="18" height="13" rx="2.5" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/><path d="M3 10h18M7 15h3" style="stroke:var(--indigo)"/>';
  static const cart = '<path d="M3 4h2l2.2 10.2a1.5 1.5 0 0 0 1.5 1.2h8.6a1.5 1.5 0 0 0 1.5-1.1L20.5 8H6.2" style="stroke:var(--orange)"/><circle cx="9.5" cy="19.5" r="1.3" style="stroke:var(--orange)"/><circle cx="16.5" cy="19.5" r="1.3" style="stroke:var(--orange)"/>';
  static const tag = '<path d="M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L3 13V3h10l7.6 7.6a2 2 0 0 1 0 2.8z" style="fill:var(--pink);stroke:var(--pink)" fill-opacity=".2"/><circle cx="7.5" cy="7.5" r="1.3" style="stroke:var(--pink)"/>';
  static const mic = '<rect x="9" y="3" width="6" height="11" rx="3" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3" style="stroke:var(--bad)"/>';
  static const star = '<path d="M12 4l2.4 5 5.4.6-4 3.7 1.1 5.4L12 16l-4.9 2.7 1.1-5.4-4-3.7 5.4-.6z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/>';
  static const bell = '<path d="M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M10 20a2 2 0 0 0 4 0" style="stroke:var(--run)"/>';
  static const target = '<circle cx="12" cy="12" r="8" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/><circle cx="12" cy="12" r="3.5" style="stroke:var(--bad)"/>';
  static const chevronUp = '<path d="M6 15l6-6 6 6" style="stroke:var(--mut)"/>';
  static const backspace = '<path d="M9 6h10v12H9l-5-6z" style="fill:var(--mut);stroke:var(--mut)" fill-opacity=".2"/><path d="M12 10l4 4M16 10l-4 4" style="stroke:var(--mut)"/>';
  static const settings = '<path d="M5 7h9M18 7h1M5 17h1M10 17h9" style="stroke:var(--mut)"/><circle cx="16" cy="7" r="2" style="fill:var(--mut);stroke:var(--mut)" fill-opacity=".2"/><circle cx="8" cy="17" r="2" style="fill:var(--mut);stroke:var(--mut)" fill-opacity=".2"/>';
  static const photoRound = '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M5.5 16.5l3.5-3.5 3 3 2-2 4 4" style="stroke:var(--blue)"/><path d="M7.7 8.5a1.3 1.3 0 1 0 2.6 0a1.3 1.3 0 1 0 -2.6 0Z" stroke="none" style="fill:var(--blue)"/>';
  static const flower = '<path d="M12 3.5c-2.3 1.4-4.3 3-4.3 6a4.3 4.3 0 0 0 8.6 0c0-3-2-4.6-4.3-6Z" style="fill:var(--pink);stroke:var(--pink)" fill-opacity=".2"/><path d="M12 14v7 M12 18.5c-1.4-1.6-3.3-2.2-5-2 M12 18.5c1.4-1.6 3.3-2.2 5-2" style="stroke:var(--pink)"/>';
  static const photoAi = '<path d="M6 6h8a3 3 0 0 1 3 3v8a3 3 0 0 1 -3 3h-8a3 3 0 0 1 -3 -3v-8a3 3 0 0 1 3 -3Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M4.5 18l3.5-3.5 2.5 2.5 2-2 3.5 3.5" style="stroke:var(--plan)"/><path d="M19 2.5l.9 2.1 2.1.9-2.1.9-.9 2.1-.9-2.1-2.1-.9 2.1-.9Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/>';
  static const panorama = '<path d="M3 6c6 2 12 2 18 0v12c-6-2-12-2-18 0Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M3.5 16c2-1.8 4-2.6 6-1.4s4 1.1 6-.4" style="stroke:var(--teal)"/><path d="M14.8 9.8a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0Z" stroke="none" style="fill:var(--teal)"/>';
  static const camera = '<path d="M4.5 8H7l1.5-2.5h7L17 8h2.5A1.5 1.5 0 0 1 21 9.5v8a1.5 1.5 0 0 1-1.5 1.5h-15A1.5 1.5 0 0 1 3 17.5v-8A1.5 1.5 0 0 1 4.5 8Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M8.8 13.3a3.2 3.2 0 1 0 6.4 0a3.2 3.2 0 1 0 -6.4 0Z" style="stroke:var(--blue)"/><path d="M5.6 10.8a0.9 0.9 0 1 0 1.8 0a0.9 0.9 0 1 0 -1.8 0Z" stroke="none" style="fill:var(--blue)"/>';
  static const photoScan = '<path d="M3 8V5a2 2 0 0 1 2-2h3 M16 3h3a2 2 0 0 1 2 2v3 M21 16v3a2 2 0 0 1-2 2h-3 M8 21H5a2 2 0 0 1-2-2v-3" style="stroke:var(--info)"/><path d="M9 7h6a2 2 0 0 1 2 2v6a2 2 0 0 1 -2 2h-6a2 2 0 0 1 -2 -2v-6a2 2 0 0 1 2 -2Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M8 15.5l2.5-2.5 2 2 1.5-1.5 2 2" style="stroke:var(--info)"/>';
  static const instant = '<path d="M8 3h8a3 3 0 0 1 3 3v12a3 3 0 0 1 -3 3h-8a3 3 0 0 1 -3 -3v-12a3 3 0 0 1 3 -3Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M8.7 13.2a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0 -6.6 0Z" style="stroke:var(--orange)"/><path d="M7.300000000000001 6.6a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" stroke="none" style="fill:var(--orange)"/>';
  static const photoAdd = '<path d="M6 6h8a3 3 0 0 1 3 3v8a3 3 0 0 1 -3 3h-8a3 3 0 0 1 -3 -3v-8a3 3 0 0 1 3 -3Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M4.5 18l3.5-3.5 2.5 2.5 2-2 3.5 3.5" style="stroke:var(--ok)"/><path d="M19.5 2.5v6 M16.5 5.5h6" style="stroke:var(--ok)"/>';
  static const cameraFlip = '<path d="M7 6.5h1.5l1.2-2h4.6l1.2 2H17a1.5 1.5 0 0 1 1.5 1.5v5a1.5 1.5 0 0 1-1.5 1.5H7A1.5 1.5 0 0 1 5.5 13V8A1.5 1.5 0 0 1 7 6.5Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M9.8 10.4a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0 -4.4 0Z" style="stroke:var(--blue)"/><path d="M3.5 15c.4 2.4 4 4.3 8.5 4.3s8.1-1.9 8.5-4.3 M10.4 17.6l1.8 1.7-1.8 1.7" style="stroke:var(--blue)"/>';
  static const flashAuto = '<path d="M10.5 2L4 11.5h4.5L6.5 18 13 8.5H8.5Z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M14 21.5l3.5-9 3.5 9 M15.3 18.3h4.4" style="stroke:var(--run)"/>';
  static const aperture = '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/><path d="M14.3 8l5.7 9.9 M9.7 8h11.4 M7.4 12l5.7-9.9 M9.7 16L4 6.1 M14.3 16H2.9 M16.6 12l-5.7 9.9" style="stroke:var(--indigo)"/>';
  static const photos = '<path d="M11 3h7a3 3 0 0 1 3 3v7a3 3 0 0 1 -3 3h-7a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".1" stroke-opacity=".5"/><path d="M6 8h7a3 3 0 0 1 3 3v7a3 3 0 0 1 -3 3h-7a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M4.5 19.3l3.2-3.2 2.3 2.3 1.6-1.6 2.9 2.9" style="stroke:var(--teal)"/>';
  static const iso = '<path d="M2.5 12a9.5 9.5 0 1 0 19 0a9.5 9.5 0 1 0 -19 0Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M6.4 9.6v4.8 M11.6 10.2c-.3-.4-.8-.6-1.3-.6-.8 0-1.3.4-1.3 1 0 1.3 2.8.9 2.8 2.4 0 .6-.6 1.1-1.4 1.1-.6 0-1.1-.3-1.4-.7" style="stroke:var(--orange)"/><path d="M13.6 12a2.4 2.4 0 1 0 4.8 0a2.4 2.4 0 1 0 -4.8 0Z" style="stroke:var(--orange)"/>';
  static const sidebar = '<path d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M10 3.5v17" style="stroke:var(--blue)"/>';
  static const sidebarMenu = '<path d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M11 3.5v17" style="stroke:var(--blue)"/><path d="M5.9 8a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--blue)"/><path d="M5.9 12a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--blue)"/><path d="M5.9 16a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--blue)"/>';
  static const sidebarWide = '<path d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M11 6.5h5a1.5 1.5 0 0 1 1.5 1.5v8a1.5 1.5 0 0 1 -1.5 1.5h-5a1.5 1.5 0 0 1 -1.5 -1.5v-8a1.5 1.5 0 0 1 1.5 -1.5Z" style="stroke:var(--blue)"/><path d="M5.3 9a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" stroke="none" style="fill:var(--blue)"/><path d="M5.3 12a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" stroke="none" style="fill:var(--blue)"/><path d="M5.3 15a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" stroke="none" style="fill:var(--blue)"/>';
  static const apps = '<path d="M3.7 7a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0 -6.6 0Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/><path d="M13.7 7a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0 -6.6 0Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/><path d="M3.7 17a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0 -6.6 0Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/><path d="M13.7 17a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0 -6.6 0Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/>';
  static const cursorClick = '<path d="M10 10l10 3.8-4.3 1.6-1.6 4.3Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M7.2 3.6l1 2 M3.6 7.2l2 1 M3 11.5h2.2 M11.5 3v2.2" style="stroke:var(--info)"/>';
  static const move = '<path d="M12 3v18 M3 12h18 M9 5.5L12 3l3 2.5 M9 18.5l3 2.5 3-2.5 M5.5 9L3 12l2.5 3 M18.5 9l2.5 3-2.5 3" style="stroke:var(--blue)"/>';
  static const fastForward = '<path d="M2.5 12h6.5 M6.5 9l3 3-3 3 M12 6l6 6-6 6 M16 6l6 6-6 6" style="stroke:var(--blue)"/>';
  static const help = '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M9.5 9.4a2.5 2.5 0 1 1 3.6 2.3c-.7.3-1.1.8-1.1 1.6v.4" style="stroke:var(--ok)"/><path d="M10.9 16.9a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--ok)"/>';
  static const warning = '<path d="M10.3 4.4a2 2 0 0 1 3.4 0l7.3 12.5a2 2 0 0 1-1.7 3H4.7a2 2 0 0 1-1.7-3Z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M12 9.5v4" style="stroke:var(--run)"/><path d="M10.9 16.7a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--run)"/>';
  static const checkCircle = '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M8 12.3l2.7 2.7 5.3-5.5" style="stroke:var(--ok)"/>';
  static const calendar = '<path d="M6 5h12a3 3 0 0 1 3 3v10a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-10a3 3 0 0 1 3 -3Z" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/><path d="M3.5 10h17" style="stroke:var(--bad)"/><path d="M8 3v4 M16 3v4" style="stroke:var(--bad)"/><path d="M6.9 14a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--bad)"/><path d="M10.9 14a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--bad)"/><path d="M14.9 14a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--bad)"/><path d="M6.9 17.5a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--bad)"/><path d="M10.9 17.5a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--bad)"/>';
  static const location = '<path d="M12 21.5s7-6 7-11.5a7 7 0 0 0-14 0c0 5.5 7 11.5 7 11.5Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M9.4 10a2.6 2.6 0 1 0 5.2 0a2.6 2.6 0 1 0 -5.2 0Z" style="stroke:var(--blue)"/>';
  static const upload = '<path d="M7 10h10a3 3 0 0 1 3 3v5a3 3 0 0 1 -3 3h-10a3 3 0 0 1 -3 -3v-5a3 3 0 0 1 3 -3Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M12 8.5V3 M8.5 6.3L12 2.8l3.5 3.5" style="stroke:var(--info)"/><path d="M12 10.5V15" style="stroke:var(--info)"/>';
  static const mailOpen = '<path d="M3 10l9-6.5 9 6.5v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M3.5 10.3l8.5 5.7 8.5-5.7" style="stroke:var(--plan)"/>';
  static const home = '<path d="M4 10.5L12 4l8 6.5V19a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M9.7 14a2.3 2.3 0 1 0 4.6 0a2.3 2.3 0 1 0 -4.6 0Z" style="stroke:var(--blue)"/>';
  static const inbox = '<path d="M6 4h12a3 3 0 0 1 3 3v10a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-10a3 3 0 0 1 3 -3Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M3.5 13H8l1.5 2.5h5L16 13h4.5 M8 8.5h8" style="stroke:var(--blue)"/>';
  static const sleep = '<path d="M18 15A7.5 7.5 0 1 1 9 5.5a6 6 0 0 0 9 9.5Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M15 2.5h4.5L15 7.5h4.5" style="stroke:var(--plan)"/>';
  static const noSmoking = '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/><path d="M5.8 5.8l12.4 12.4 M7 12.5h5 M15 12.5h2" style="stroke:var(--bad)"/>';
  static const keyBox = '<path d="M6 3h8a3 3 0 0 1 3 3v6a3 3 0 0 1 -3 3h-8a3 3 0 0 1 -3 -3v-6a3 3 0 0 1 3 -3Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M14 17a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0Z M14 17h7 M19 17v2.5 M21 17v2" style="stroke:var(--teal)"/>';
  static const cloud = '<path d="M7 19a4.5 4.5 0 0 1-.6-9 6 6 0 0 1 11.4 1.5A3.8 3.8 0 0 1 17.5 19Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/>';
  static const cloudMoon = '<path d="M15 3.2a4.3 4.3 0 0 0 5.8 5.8A4.5 4.5 0 1 1 15 3.2Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".1" stroke-opacity=".5"/><path d="M7 20.5a3.8 3.8 0 0 1-.5-7.6 5 5 0 0 1 9.6 1.3 3.2 3.2 0 0 1-.6 6.3Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/>';
  static const hexagons = '<path d="M8 2.8l3.5 2v4l-3.5 2-3.5-2v-4Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M8 13.2l3.5 2v4l-3.5 2-3.5-2v-4Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M16 8l3.5 2v4l-3.5 2-3.5-2v-4Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".1" stroke-opacity=".5"/>';
  static const candles = '<path d="M5.5 8h1a1 1 0 0 1 1 1v5a1 1 0 0 1 -1 1h-1a1 1 0 0 1 -1 -1v-5a1 1 0 0 1 1 -1Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M11.5 6h1a1 1 0 0 1 1 1v6a1 1 0 0 1 -1 1h-1a1 1 0 0 1 -1 -1v-6a1 1 0 0 1 1 -1Z" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/><path d="M17.5 9h1a1 1 0 0 1 1 1v4a1 1 0 0 1 -1 1h-1a1 1 0 0 1 -1 -1v-4a1 1 0 0 1 1 -1Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M6 5v3 M6 15v4 M18 6v3 M18 15v3" style="stroke:var(--ok)"/><path d="M12 3v3 M12 14v5" style="stroke:var(--bad)"/>';
  static const lockCoin = '<path d="M8 10h8a3 3 0 0 1 3 3v5a3 3 0 0 1 -3 3h-8a3 3 0 0 1 -3 -3v-5a3 3 0 0 1 3 -3Z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M8 10V7a4 4 0 0 1 8 0v3" style="stroke:var(--run)"/><path d="M9.7 15.5a2.3 2.3 0 1 0 4.6 0a2.3 2.3 0 1 0 -4.6 0Z" style="stroke:var(--run)"/>';
  static const sparkles = '<path d="M14 3l1.6 4.4L20 9l-4.4 1.6L14 15l-1.6-4.4L8 9l4.4-1.6Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M6.5 14l.9 2.1 2.1.9-2.1.9-.9 2.1-.9-2.1-2.1-.9 2.1-.9Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".1" stroke-opacity=".5"/>';
  static const network = '<path d="M12 3l7.5 4.5v9L12 21l-7.5-4.5v-9Z M12 3v18 M4.5 7.5l15 9 M19.5 7.5l-15 9" style="stroke:var(--teal)"/><path d="M10.3 3.2a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M17.8 7.5a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M17.8 16.5a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M10.3 20.8a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M2.8 16.5a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M2.8 7.5a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M10 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/>';
  static const laptop = '<path d="M5 4.5h14a1 1 0 0 1 1 1V16H4V5.5a1 1 0 0 1 1-1Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M2.5 19.5h19" style="stroke:var(--blue)"/><path d="M10.5 7.5h3a1 1 0 0 1 1 1v3a1 1 0 0 1 -1 1h-3a1 1 0 0 1 -1 -1v-3a1 1 0 0 1 1 -1Z" style="stroke:var(--blue)"/>';
  static const presenter = '<path d="M12 3.5h7a2 2 0 0 1 2 2v5a2 2 0 0 1 -2 2h-7a2 2 0 0 1 -2 -2v-5a2 2 0 0 1 2 -2Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M13 7h5 M13 9.5h3" style="stroke:var(--orange)"/><path d="M3.3 6.5a2.2 2.2 0 1 0 4.4 0a2.2 2.2 0 1 0 -4.4 0Z M2.5 21v-5.5a3 3 0 0 1 6 0V21 M8.5 13.5h3" style="stroke:var(--orange)"/>';
  static const binary = '<path d="M4.2 3.5h0a1.7 1.7 0 0 1 1.7 1.7v2.6a1.7 1.7 0 0 1 -1.7 1.7h-0a1.7 1.7 0 0 1 -1.7 -1.7v-2.6a1.7 1.7 0 0 1 1.7 -1.7Z M9.5 3.5v6 M14.7 3.5h0a1.7 1.7 0 0 1 1.7 1.7v2.6a1.7 1.7 0 0 1 -1.7 1.7h-0a1.7 1.7 0 0 1 -1.7 -1.7v-2.6a1.7 1.7 0 0 1 1.7 -1.7Z M20 3.5v6 M4.2 14.5v6 M9.5 14.5h0a1.7 1.7 0 0 1 1.7 1.7v2.6a1.7 1.7 0 0 1 -1.7 1.7h-0a1.7 1.7 0 0 1 -1.7 -1.7v-2.6a1.7 1.7 0 0 1 1.7 -1.7Z M14.7 14.5h0a1.7 1.7 0 0 1 1.7 1.7v2.6a1.7 1.7 0 0 1 -1.7 1.7h-0a1.7 1.7 0 0 1 -1.7 -1.7v-2.6a1.7 1.7 0 0 1 1.7 -1.7Z M20 14.5v6" style="stroke:var(--cyan)"/>';
  static const batteryCharge = '<path d="M6 7h12a3 3 0 0 1 3 3v7a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M7.5 7V4.5 M16.5 7V4.5" style="stroke:var(--ok)"/><path d="M12.8 9.5l-2.5 4.5h3.4l-2.5 4.5" style="stroke:var(--ok)"/>';
  static const banknote = '<path d="M5.5 5.5h13a3 3 0 0 1 3 3v7a3 3 0 0 1 -3 3h-13a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z" style="stroke:var(--ok)"/><path d="M5 12a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" stroke="none" style="fill:var(--ok)"/><path d="M17 12a1 1 0 1 0 2 0a1 1 0 1 0 -2 0Z" stroke="none" style="fill:var(--ok)"/>';
  static const cube = '<path d="M12 3l8 4.5v9L12 21l-8-4.5v-9Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/><path d="M4.5 7.8L12 12l7.5-4.2 M12 12v8.5" style="stroke:var(--indigo)"/>';
  static const database = '<path d="M4 6c0-1.7 3.6-3 8-3s8 1.3 8 3v12c0 1.7-3.6 3-8 3s-8-1.3-8-3Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M4.5 6.5c.8 1.5 4 2.5 7.5 2.5s6.7-1 7.5-2.5 M4.5 12.5c.8 1.5 4 2.5 7.5 2.5s6.7-1 7.5-2.5" style="stroke:var(--blue)"/>';
  static const searchCode = '<path d="M3.5 10.5a7 7 0 1 0 14 0a7 7 0 1 0 -14 0Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M15.8 15.8L21 21" style="stroke:var(--info)"/><path d="M9 8.3l-2.2 2.2L9 12.7 M12 8.3l2.2 2.2-2.2 2.2" style="stroke:var(--info)"/>';
  static const bug = '<path d="M8 10a4 4 0 0 1 8 0v4.5a4 4 0 0 1-8 0Z" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/><path d="M9.6 6.6L8 4.5 M14.4 6.6L16 4.5 M7.5 11H4 M16.5 11H20 M7.5 15H4.5 M16.5 15h3 M8.7 18L6.5 20.2 M15.3 18l2.2 2.2" style="stroke:var(--bad)"/><path d="M12 10v8" style="stroke:var(--bad)"/>';
  static const ball = '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M12 8l3 2.2-1.2 3.6h-3.6L9 10.2Z M12 8V3.5 M15 10.2l4.3-1.4 M13.8 13.8l2.7 3.7 M10.2 13.8l-2.7 3.7 M9 10.2L4.7 8.8" style="stroke:var(--ok)"/>';
  static const trendUp = '<path d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M7 15.5l3.5-3.5 2.5 2.5 4-4.5 M14 10h3v3" style="stroke:var(--info)"/>';
  static const globe = '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M3.5 12h17 M12 3.2c2.4 2.6 3.7 5.6 3.7 8.8s-1.3 6.2-3.7 8.8 M12 3.2C9.6 5.8 8.3 8.8 8.3 12s1.3 6.2 3.7 8.8" style="stroke:var(--teal)"/>';
  static const gift = '<path d="M5.5 10.5h13a2 2 0 0 1 2 2v6a2 2 0 0 1 -2 2h-13a2 2 0 0 1 -2 -2v-6a2 2 0 0 1 2 -2Z" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/><path d="M4 7h16a1.5 1.5 0 0 1 1.5 1.5v0.5a1.5 1.5 0 0 1 -1.5 1.5h-16a1.5 1.5 0 0 1 -1.5 -1.5v-0.5a1.5 1.5 0 0 1 1.5 -1.5Z" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/><path d="M12 7.5v13 M3.5 10.5h17" style="stroke:var(--bad)"/><path d="M12 7C10.4 4 7 3.6 7 5.5S10 7 12 7Zm0 0c1.6-3 5-3.4 5-1.5S14 7 12 7Z" style="stroke:var(--bad)"/>';
  static const atom = '<path d="M3 12a9 3.6 0 1 0 18 0a9 3.6 0 1 0-18 0Z" style="stroke:var(--blue)"/><path d="M3 12a9 3.6 0 1 0 18 0a9 3.6 0 1 0-18 0Z" transform="rotate(60 12 12)" style="stroke:var(--blue)"/><path d="M3 12a9 3.6 0 1 0 18 0a9 3.6 0 1 0-18 0Z" transform="rotate(120 12 12)" style="stroke:var(--blue)"/><path d="M10 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/>';
  static const graduation = '<path d="M6 11.3V16c0 1.4 2.7 3 6 3s6-1.6 6-3v-4.7L12 14Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".1" stroke-opacity=".5"/><path d="M12 4l10 5-10 5L2 9Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M21.5 9.5v5" style="stroke:var(--plan)"/>';
  static const car = '<path d="M5.2 11l1.4-4.2A2 2 0 0 1 8.5 5.5h7a2 2 0 0 1 1.9 1.3L18.8 11A2 2 0 0 1 21 13v4a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1v-4a2 2 0 0 1 2.2-2Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M6.5 18.5v2 M17.5 18.5v2" style="stroke:var(--blue)"/><path d="M5.5 11h13" style="stroke:var(--blue)"/><path d="M5.9 14.3a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--blue)"/><path d="M15.9 14.3a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--blue)"/>';
  static const alarm = '<path d="M4.5 13a7.5 7.5 0 1 0 15 0a7.5 7.5 0 1 0 -15 0Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M4.5 4L2.5 6 M19.5 4l2 2 M7 19.8l-1.5 1.7 M17 19.8l1.5 1.7" style="stroke:var(--plan)"/><path d="M12 9.5V13l2.5 1.6" style="stroke:var(--plan)"/>';
  static const cup = '<path d="M4 7.5h12V14a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M16 9.5h1.5a2.5 2.5 0 0 1 0 5H15.7 M3 21.5h14" style="stroke:var(--ok)"/><path d="M8 2.5v2 M12 2.5v2" style="stroke:var(--ok)"/>';
  static const key = '<path d="M3 9.5a5 5 0 1 0 10 0a5 5 0 1 0 -10 0Z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M11.6 13L20 21.5 M17 18.5l2-2 M14.8 16.3l2-2" style="stroke:var(--run)"/><path d="M6.4 9.5a1.6 1.6 0 1 0 3.2 0a1.6 1.6 0 1 0 -3.2 0Z" stroke="none" style="fill:var(--run)"/>';
  static const lockHeart = '<path d="M7 10h10a3 3 0 0 1 3 3v5a3 3 0 0 1 -3 3h-10a3 3 0 0 1 -3 -3v-5a3 3 0 0 1 3 -3Z" style="fill:var(--pink);stroke:var(--pink)" fill-opacity=".2"/><path d="M8 10V7a4 4 0 0 1 8 0v3" style="stroke:var(--pink)"/><path d="M12 18.4s-3-1.7-3-3.7a1.5 1.5 0 0 1 3-.4 1.5 1.5 0 0 1 3 .4c0 2-3 3.7-3 3.7Z" stroke="none" style="fill:var(--pink)"/>';
  static const gauge = '<path d="M4.2 13.5a7.8 7.8 0 1 0 15.6 0a7.8 7.8 0 1 0 -15.6 0Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M10 2.5h4 M12 2.5v3" style="stroke:var(--orange)"/><path d="M12 13.5l3-3.5" style="stroke:var(--orange)"/>';
  static const briefcase = '<path d="M6 7h12a3 3 0 0 1 3 3v7a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-7a3 3 0 0 1 3 -3Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M8.5 7V5.5a2 2 0 0 1 2-2h3a2 2 0 0 1 2 2V7" style="stroke:var(--orange)"/><path d="M9 12v2.5 M15 12v2.5" style="stroke:var(--orange)"/>';
  static const rocket = '<path d="M14.5 3.5c3 0 6 3 6 6 0 4-5 7.5-7.5 9L9.5 15 6 11.5C7.5 9 11 3.5 14.5 3.5Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/><path d="M13.2 9a1.8 1.8 0 1 0 3.6 0a1.8 1.8 0 1 0 -3.6 0Z" style="stroke:var(--indigo)"/><path d="M6.5 13.5L3 14l2.5-3.5 M10.5 17.5L10 21l3.5-2.5 M6 17c-1.2.6-2 2.3-2.2 3.8 1.5-.2 3.2-1 3.8-2.2" style="stroke:var(--indigo)"/>';
  static const sticker = '<path d="M5 3h14a2 2 0 0 1 2 2v9l-7 7H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2Z" style="fill:var(--pink);stroke:var(--pink)" fill-opacity=".2"/><path d="M14 20.5V16a2 2 0 0 1 2-2h4.5" style="stroke:var(--pink)"/>';
  static const hand = '<path d="M8 12.5V5.5a1.5 1.5 0 0 1 3 0V11V4a1.5 1.5 0 0 1 3 0v7V5.5a1.5 1.5 0 0 1 3 0V14c0 4.2-2.6 7.5-6.5 7.5-2.4 0-4-1.1-5.2-3L3.6 14a1.5 1.5 0 0 1 2.5-1.7L8 15Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M11 11V7 M14 11V7" style="stroke:var(--orange)"/>';
  static const calc = '<path d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M12 6.5v6 M9 9.5h6 M9 16.5h6" style="stroke:var(--teal)"/>';
  static const brain = '<path d="M12 5.2a3 3 0 0 0-5.6-1.3A3.4 3.4 0 0 0 4.2 9a3.4 3.4 0 0 0 .2 6 3.4 3.4 0 0 0 3.3 4.8A3 3 0 0 0 12 20.5Zm0 0a3 3 0 0 1 5.6-1.3A3.4 3.4 0 0 1 19.8 9a3.4 3.4 0 0 1-.2 6 3.4 3.4 0 0 1-3.3 4.8A3 3 0 0 1 12 20.5Z" style="fill:var(--pink);stroke:var(--pink)" fill-opacity=".2"/><path d="M12 5.5v14.5 M8 9.5c1.2 0 2 .8 2 2 M16 14.5c-1.2 0-2-.8-2-2" style="stroke:var(--pink)"/>';
  static const bookOpen = '<path d="M12 7C10.4 5.5 8 4.9 3.8 5.1v13.4c4.2-.2 6.6.4 8.2 1.9Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M12 7c1.6-1.5 4-2.1 8.2-1.9v13.4c-4.2-.2-6.6.4-8.2 1.9Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/>';
  static const wrench = '<path d="M14.6 3.8a4.6 4.6 0 0 0-4.2 6.1l-6 6a2.1 2.1 0 0 0 3 3l6-6a4.6 4.6 0 0 0 6.1-4.2l-2.6 2.5-2.4-.5-.6-2.4Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/>';
  static const expand = '<path d="M14 5h5v5 M10 19h-5v-5" style="stroke:var(--blue)"/>';
  static const collapse = '<path d="M19 10h-5v-5 M5 14h5v5" style="stroke:var(--blue)"/>';
  static const chevronsUpdown = '<path d="M8 9.5l4-4 4 4 M8 14.5l4 4 4-4" style="stroke:var(--blue)"/>';
  static const terminal = '<path d="M6 4h12a3 3 0 0 1 3 3v10a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-10a3 3 0 0 1 3 -3Z" style="fill:var(--cyan);stroke:var(--cyan)" fill-opacity=".2"/><path d="M7 9.5l3 2.5-3 2.5 M12.5 15h4.5" style="stroke:var(--cyan)"/>';
  static const flame = '<path d="M12 21.5a7 7 0 0 0 7-7c0-3.5-2.5-5.6-3.5-8.6-1 1.8-2 2.6-3 3.1C12.4 6 10.8 4 9.2 2.5 8.6 6 5 8.6 5 14.5a7 7 0 0 0 7 7Z" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/>';
  static const drop = '<path d="M12 3c3.5 4.2 6 7.6 6 11a6 6 0 0 1-12 0c0-3.4 2.5-6.8 6-11Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M9.3 14.3a2.8 2.8 0 0 0 2.7 2.9" style="stroke:var(--blue)"/>';
  static const leaf = '<path d="M20 4c0 9-4.5 14-11 14-1.5 0-2.6-.3-3.6-1C5 10 10 4 20 4Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M4 21l1.9-3.4" style="stroke:var(--ok)"/><path d="M6.4 16.8C8.4 13.6 11 11.6 14 10 M9.4 13.9h3.4 M11.5 12.1l-.2-2.8" style="stroke:var(--ok)"/>';
  static const wind = '<path d="M3 9h11a3 3 0 1 0-3-3 M3 13h15a3 3 0 1 1-3 3 M3 17h7" style="stroke:var(--cyan)"/>';
  static const sun = '<path d="M7.5 12a4.5 4.5 0 1 0 9 0a4.5 4.5 0 1 0 -9 0Z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M12 2v2 M12 20v2 M4.9 4.9l1.4 1.4 M17.7 17.7l1.4 1.4 M2 12h2 M20 12h2 M4.9 19.1l1.4-1.4 M17.7 6.3l1.4-1.4" style="stroke:var(--run)"/>';
  static const moon = '<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/>';
  static const cloudSun = '<path d="M5.3 9a3.7 3.7 0 1 0 7.4 0a3.7 3.7 0 1 0 -7.4 0Z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M9 2.5v1 M3 9H2 M4.6 4.6l.7.7 M13.4 4.6l-.7.7" style="stroke:var(--run)"/><path d="M9.5 20.5a4 4 0 0 1-.5-8 5.2 5.2 0 0 1 9.9 1.4 3.3 3.3 0 0 1-.6 6.6Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/>';
  static const storm = '<path d="M7 16a4.5 4.5 0 0 1-.6-9 6 6 0 0 1 11.4 1.5A3.8 3.8 0 0 1 17.5 16Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M12.8 17.5l-1.8 2.3h2.6l-1.8 2.5" style="stroke:var(--run)"/>';
  static const rain = '<path d="M7 15a4.5 4.5 0 0 1-.6-9 6 6 0 0 1 11.4 1.5A3.8 3.8 0 0 1 17.5 15Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M8 18l-1 2.5 M12 18l-1 2.5 M16 18l-1 2.5" style="stroke:var(--blue)"/>';
  static const snow = '<path d="M7 15a4.5 4.5 0 0 1-.6-9 6 6 0 0 1 11.4 1.5A3.8 3.8 0 0 1 17.5 15Z" style="fill:var(--cyan);stroke:var(--cyan)" fill-opacity=".2"/><path d="M6.9 19a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" style="fill:var(--cyan);stroke:var(--cyan)" fill-opacity=".2"/><path d="M10.9 20.7a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" style="fill:var(--cyan);stroke:var(--cyan)" fill-opacity=".2"/><path d="M14.9 19a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" style="fill:var(--cyan);stroke:var(--cyan)" fill-opacity=".2"/>';
  static const snowflake = '<path d="M12 2.5v19 M3.8 7.2l16.4 9.6 M3.8 16.8l16.4-9.6 M9.6 3.8L12 5.3l2.4-1.5 M9.6 20.2l2.4-1.5 2.4 1.5 M4.2 10.3l2.4-.1 1.2-2.5 M19.8 13.7l-2.4.1-1.2 2.5" style="stroke:var(--cyan)"/>';
  static const fog = '<path d="M3 6h14 M3 10h18 M5 14h16 M3 18h13" style="stroke:var(--mut)"/>';
  static const brush = '<path d="M12 2.5v5" style="stroke:var(--orange)"/><path d="M7 9.5h10v3.5a2 2 0 0 1-2 2H9a2 2 0 0 1-2-2Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M8.5 15v6 M11 15v4.5 M13.5 15v6 M16 15v4.5" style="stroke:var(--orange)"/>';
  static const bucket = '<path d="M6 8h11l-1.5 11a2 2 0 0 1-2 1.7h-4a2 2 0 0 1-2-1.7Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M6 8c0-2.2 2.5-4 5.5-4S17 5.8 17 8" style="stroke:var(--blue)"/><path d="M20 12.5c1 1.5 1.6 2.5 1.6 3.3a1.6 1.6 0 0 1-3.2 0c0-.8.6-1.8 1.6-3.3Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/>';
  static const swatches = '<path d="M6.5 3h0a3.5 3.5 0 0 1 3.5 3.5v11a3.5 3.5 0 0 1 -3.5 3.5h-0a3.5 3.5 0 0 1 -3.5 -3.5v-11a3.5 3.5 0 0 1 3.5 -3.5Z" style="fill:var(--pink);stroke:var(--pink)" fill-opacity=".2"/><path d="M10 9l4.2-4a2 2 0 0 1 2.8.1l1.9 1.9a2 2 0 0 1 0 2.8L10 18.5Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M12 21h7a2 2 0 0 0 2-2v-3a2 2 0 0 0-2-2h-1.2Z" style="fill:var(--ok);stroke:var(--ok)" fill-opacity=".2"/><path d="M5.4 17a1.1 1.1 0 1 0 2.2 0a1.1 1.1 0 1 0 -2.2 0Z" stroke="none" style="fill:var(--pink)"/>';
  static const contrast = '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0Z" style="stroke:var(--indigo)"/><path d="M12 3a9 9 0 0 1 0 18Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/>';
  static const feather = '<path d="M20 4c-6 0-11.5 4-12.6 10.5L6.5 17l2.4-.9C15 15 19 10 20 4Z" style="fill:var(--teal);stroke:var(--teal)" fill-opacity=".2"/><path d="M3.5 20.5L6.8 17.2" style="stroke:var(--teal)"/><path d="M7 17l7-7" style="stroke:var(--teal)"/>';
  static const union = '<path d="M6 3h6a3 3 0 0 1 3 3v6a3 3 0 0 1 -3 3h-6a3 3 0 0 1 -3 -3v-6a3 3 0 0 1 3 -3Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M12 9h6a3 3 0 0 1 3 3v6a3 3 0 0 1 -3 3h-6a3 3 0 0 1 -3 -3v-6a3 3 0 0 1 3 -3Z" style="stroke:var(--plan)"/>';
  static const selectBox = '<path d="M7.5 5h9 M7.5 19h9 M5 7.5v9 M19 7.5v9" style="stroke:var(--blue)"/><path d="M4 3h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M18 3h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M4 17h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M18 17h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/>';
  static const marker = '<path d="M14 3.5l6.5 6.5-7.5 7.5H9.5L6.5 14.5V11Z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M3 21h9 M6.5 14.5l-2 4h3.5l1.5-1" style="stroke:var(--run)"/>';
  static const ruler = '<path d="M3.6 16.4L16.4 3.6a1.4 1.4 0 0 1 2 0l2 2a1.4 1.4 0 0 1 0 2L7.6 20.4a1.4 1.4 0 0 1-2 0l-2-2a1.4 1.4 0 0 1 0-2Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M7 13l2 2 M10 10l2 2 M13 7l2 2" style="stroke:var(--orange)"/>';
  static const layers = '<path d="M12 3l9 5-9 5-9-5Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M3 12.5l9 5 9-5 M3 16.8l9 5 9-5" style="stroke:var(--blue)"/>';
  static const split = '<path d="M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4Z" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/><path d="M12 3.5v17 M7.8 10l-2 2 2 2 M16.2 10l2 2-2 2" style="stroke:var(--indigo)"/>';
  static const penNib = '<path d="M12 3l6 6.5-2.2 7.5H8.2L6 9.5Z" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M12 3.5V11" style="stroke:var(--plan)"/><path d="M10.7 12.4a1.3 1.3 0 1 0 2.6 0a1.3 1.3 0 1 0 -2.6 0Z" stroke="none" style="fill:var(--plan)"/><path d="M7.5 20.5h9" style="stroke:var(--plan)"/>';
  static const roller = '<path d="M6 3h10a2 2 0 0 1 2 2v2a2 2 0 0 1 -2 2h-10a2 2 0 0 1 -2 -2v-2a2 2 0 0 1 2 -2Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M18 6h2a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-8v3" style="stroke:var(--orange)"/><path d="M11.5 14h1a1.5 1.5 0 0 1 1.5 1.5v4.5a1.5 1.5 0 0 1 -1.5 1.5h-1a1.5 1.5 0 0 1 -1.5 -1.5v-4.5a1.5 1.5 0 0 1 1.5 -1.5Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/>';
  static const crop = '<path d="M6 2v14a2 2 0 0 0 2 2h14 M18 22V8a2 2 0 0 0-2-2H2" style="stroke:var(--ok)"/>';
  static const palette = '<path d="M12 3a9 9 0 0 0 0 18c1.3 0 2-.8 2-1.8 0-1.4-1.5-1.8-1.5-3 0-1 .8-1.7 1.8-1.7H17a4 4 0 0 0 4-4C21 6.4 17 3 12 3Z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/><path d="M6.3 11a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0Z" stroke="none" style="fill:var(--run)"/><path d="M8.8 7a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0Z" stroke="none" style="fill:var(--run)"/><path d="M13.3 7a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0Z" stroke="none" style="fill:var(--run)"/><path d="M16.3 10.5a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0Z" stroke="none" style="fill:var(--run)"/>';
  static const bezier = '<path d="M5 15.5C6.5 9.5 17.5 9.5 19 15.5 M3 6h7 M14 6h7" style="stroke:var(--blue)"/><path d="M4 15h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M18 15h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M11 4h2a1 1 0 0 1 1 1v2a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-2a1 1 0 0 1 1 -1Z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/>';
  static const folder = '<path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/><path d="M3.5 10h17" style="stroke:var(--info)"/>';
  static const folderOpen = '<path d="M3 17V6a2 2 0 0 1 2-2h4l2 2h6a2 2 0 0 1 2 2v2H7.5a2 2 0 0 0-1.9 1.4Z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".1" stroke-opacity=".5"/><path d="M5.6 11.4A2 2 0 0 1 7.5 10H20a1.5 1.5 0 0 1 1.4 2l-2 6.6a2 2 0 0 1-1.9 1.4H4.5a1.5 1.5 0 0 1-1.4-2Z" style="fill:var(--run);stroke:var(--run)" fill-opacity=".2"/>';
  static const folders = '<path d="M7 6V5a1.5 1.5 0 0 1 1.5-1.5h3l1.5 1.5h6.5A1.5 1.5 0 0 1 21 6.5V14a1.5 1.5 0 0 1-1.5 1.5H19" style="stroke:var(--info)"/><path d="M3 10a2 2 0 0 1 2-2h3l2 2h5a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2Z" style="fill:var(--info);stroke:var(--info)" fill-opacity=".2"/>';
  static const archive = '<path d="M4.5 4h15a1.5 1.5 0 0 1 1.5 1.5v2a1.5 1.5 0 0 1 -1.5 1.5h-15a1.5 1.5 0 0 1 -1.5 -1.5v-2a1.5 1.5 0 0 1 1.5 -1.5Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M4.5 10h15v8a2 2 0 0 1-2 2h-11a2 2 0 0 1-2-2Z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M10 13.5h4 M3.5 9.5h17" style="stroke:var(--orange)"/>';
  static const planAsterisk = '<path d="M12 3.2v17.6 M4.4 7.6l15.2 8.8 M19.6 7.6l-15.2 8.8" stroke-width="3.4" style="stroke:var(--planRed)"/>';
  static const planSun = '<circle cx="12" cy="12" r="5.4" stroke="none" style="fill:var(--planSun)"/><circle cx="21.30" cy="12.00" r="1.05" stroke="none" style="fill:var(--planSun)"/><circle cx="18.58" cy="18.58" r="1.05" stroke="none" style="fill:var(--planSun)"/><circle cx="12.00" cy="21.30" r="1.05" stroke="none" style="fill:var(--planSun)"/><circle cx="5.42" cy="18.58" r="1.05" stroke="none" style="fill:var(--planSun)"/><circle cx="2.70" cy="12.00" r="1.05" stroke="none" style="fill:var(--planSun)"/><circle cx="5.42" cy="5.42" r="1.05" stroke="none" style="fill:var(--planSun)"/><circle cx="12.00" cy="2.70" r="1.05" stroke="none" style="fill:var(--planSun)"/><circle cx="18.58" cy="5.42" r="1.05" stroke="none" style="fill:var(--planSun)"/>';
  static const planMoon = '<path d="M20.6 14.6A9 9 0 1 1 9.4 3.4a7.3 7.3 0 0 0 11.2 11.2Z" stroke="none" style="fill:var(--planMoon)"/>';
  static const planEvent = '<rect x="3.5" y="3.5" width="17" height="17" rx="5" style="stroke:var(--ink)"/><path d="M3.9 8.4h16.2" style="stroke:var(--ink)"/><circle cx="8.6" cy="16" r="1" stroke="none" style="fill:var(--ink)"/><circle cx="11.8" cy="16" r="1" stroke="none" style="fill:var(--ink)"/><circle cx="12.2" cy="12.4" r="1" stroke="none" style="fill:var(--ink)"/><circle cx="15.8" cy="12.4" r="1" stroke="none" style="fill:var(--ink)"/>';
  static const planBox = '<rect x="3.5" y="3.5" width="17" height="17" rx="6" style="stroke:var(--ink)"/>';
  static const planHabit = '<circle cx="20.50" cy="12.00" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="19.36" cy="16.25" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="16.25" cy="19.36" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="12.00" cy="20.50" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="7.75" cy="19.36" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="4.64" cy="16.25" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="3.50" cy="12.00" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="4.64" cy="7.75" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="7.75" cy="4.64" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="12.00" cy="3.50" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="16.25" cy="4.64" r="0.9" stroke="none" style="fill:var(--ink)"/><circle cx="19.36" cy="7.75" r="0.9" stroke="none" style="fill:var(--ink)"/>';
  static const planGear = '<path d="M12 3.4l7.4 4.3v8.6L12 20.6l-7.4-4.3V7.7Z" stroke-width="4.2" style="stroke:var(--ink)"/>';
  static const planPlus = '<path d="M12 4.5v15 M4.5 12h15" stroke-width="3.2" style="stroke:var(--ink)"/>';
  static const pill = '<path d="M11.29 17.65L17.65 11.29A3.5 3.5 0 0 0 12.71 6.35L6.35 12.71A3.5 3.5 0 0 0 11.29 17.65z" style="fill:var(--pink);stroke:var(--pink)" fill-opacity=".2"/><path d="M9.53 9.53l4.94 4.94" style="stroke:var(--pink)"/>';
  static const film = '<rect x="4" y="5" width="16" height="14" rx="2" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><path d="M8 5v14M16 5v14M4 9.5h4M4 14.5h4M16 9.5h4M16 14.5h4" style="stroke:var(--plan)"/>';
  static const heart = '<path d="M12 20s-7.5-4.6-7.5-10.2A4.3 4.3 0 0 1 12 7.4a4.3 4.3 0 0 1 7.5 2.4C19.5 15.4 12 20 12 20z" style="fill:var(--bad);stroke:var(--bad)" fill-opacity=".2"/>';
  static const bag = '<path d="M6 8h12l1 12H5z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><path d="M9 11V7a3 3 0 0 1 6 0v4" style="stroke:var(--orange)"/>';
  static const food = '<path d="M7 4v6a2 2 0 0 0 4 0V4M9 4v16M16 20V4c-2 1.5-3 4-3 7h3" style="stroke:var(--orange)"/>';
  static const shirt = '<path d="M8 4L3 7l2 4 3-1v10h8V10l3 1 2-4-5-3a4 4 0 0 1-8 0z" style="fill:var(--pink);stroke:var(--pink)" fill-opacity=".2"/>';
  static const book = '<path d="M5 5.5A1.5 1.5 0 0 1 6.5 4H19v13H6.5A1.5 1.5 0 0 0 5 18.5z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/><path d="M5 18.5A1.5 1.5 0 0 0 6.5 20H19v-3M9 8h6" style="stroke:var(--blue)"/>';
  static const dumbbell = '<path d="M3 10v4M6 8v8M18 8v8M21 10v4M6 12h12" style="stroke:var(--teal)"/>';
  static const phone = '<rect x="7" y="3" width="10" height="18" rx="2.5" style="fill:var(--indigo);stroke:var(--indigo)" fill-opacity=".2"/><path d="M11 18h2" style="stroke:var(--indigo)"/>';
  static const plane = '<path d="M21 3L3 10.5l6 2.5 2.5 6z" style="fill:var(--cyan);stroke:var(--cyan)" fill-opacity=".2"/><path d="M9 13l6-5" style="stroke:var(--cyan)"/>';
  static const paw = '<path d="M12 12.5c-3 0-5 2.5-5 4.5 0 1.7 1.5 2.5 3 2.5 1 0 1.5-.5 2-.5s1 .5 2 .5c1.5 0 3-.8 3-2.5 0-2-2-4.5-5-4.5z" style="fill:var(--orange);stroke:var(--orange)" fill-opacity=".2"/><circle cx="6.5" cy="9.5" r="1.6" style="stroke:var(--orange)"/><circle cx="10" cy="6" r="1.6" style="stroke:var(--orange)"/><circle cx="14" cy="6" r="1.6" style="stroke:var(--orange)"/><circle cx="17.5" cy="9.5" r="1.6" style="stroke:var(--orange)"/>';
  static const scissors = '<circle cx="6" cy="6.5" r="2.5" style="stroke:var(--pink)"/><circle cx="6" cy="17.5" r="2.5" style="stroke:var(--pink)"/><path d="M8 8l12 9M8 16l12-9" style="stroke:var(--pink)"/>';
  static const music = '<path d="M9 18V6l10-2v12" style="stroke:var(--plan)"/><circle cx="6.5" cy="18" r="2.5" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/><circle cx="16.5" cy="16" r="2.5" style="fill:var(--plan);stroke:var(--plan)" fill-opacity=".2"/>';
  static const tools = '<path d="M15 4a4.5 4.5 0 0 0-4 6.3L4.5 16.8a2 2 0 0 0 2.7 2.7l6.5-6.5A4.5 4.5 0 0 0 20 9l-3 3-2.5-.5L14 9l3-3a4.5 4.5 0 0 0-2-2z" style="fill:var(--blue);stroke:var(--blue)" fill-opacity=".2"/>';

  static const all = <String, String>{
    'plus': plus,
    'close': close,
    'check': check,
    'search': search,
    'edit': edit,
    'trash': trash,
    'copy': copy,
    'download': download,
    'share': share,
    'link': link,
    'more': more,
    'hash': hash,
    'menu': menu,
    'refresh': refresh,
    'chevron-left': chevronLeft,
    'chevron-right': chevronRight,
    'chevron-down': chevronDown,
    'arrow-right': arrowRight,
    'sort': sort,
    'external': external,
    'logout': logout,
    'file': file,
    'image': image,
    'video': video,
    'code': code,
    'chart': chart,
    'play': play,
    'pause': pause,
    'user': user,
    'chat': chat,
    'call': call,
    'message': message,
    'smile': smile,
    'info': info,
    'error': error,
    'lock': lock,
    'eye': eye,
    'eye-off': eyeOff,
    'shield': shield,
    'clock': clock,
    'bolt': bolt,
    'wallet': wallet,
    'card': card,
    'cart': cart,
    'tag': tag,
    'mic': mic,
    'star': star,
    'bell': bell,
    'target': target,
    'chevron-up': chevronUp,
    'backspace': backspace,
    'settings': settings,
    'photo-round': photoRound,
    'flower': flower,
    'photo-ai': photoAi,
    'panorama': panorama,
    'camera': camera,
    'photo-scan': photoScan,
    'instant': instant,
    'photo-add': photoAdd,
    'camera-flip': cameraFlip,
    'flash-auto': flashAuto,
    'aperture': aperture,
    'photos': photos,
    'iso': iso,
    'sidebar': sidebar,
    'sidebar-menu': sidebarMenu,
    'sidebar-wide': sidebarWide,
    'apps': apps,
    'cursor-click': cursorClick,
    'move': move,
    'fast-forward': fastForward,
    'help': help,
    'warning': warning,
    'check-circle': checkCircle,
    'calendar': calendar,
    'location': location,
    'upload': upload,
    'mail-open': mailOpen,
    'home': home,
    'inbox': inbox,
    'sleep': sleep,
    'no-smoking': noSmoking,
    'key-box': keyBox,
    'cloud': cloud,
    'cloud-moon': cloudMoon,
    'hexagons': hexagons,
    'candles': candles,
    'lock-coin': lockCoin,
    'sparkles': sparkles,
    'network': network,
    'laptop': laptop,
    'presenter': presenter,
    'binary': binary,
    'battery-charge': batteryCharge,
    'banknote': banknote,
    'cube': cube,
    'database': database,
    'search-code': searchCode,
    'bug': bug,
    'ball': ball,
    'trend-up': trendUp,
    'globe': globe,
    'gift': gift,
    'atom': atom,
    'graduation': graduation,
    'car': car,
    'alarm': alarm,
    'cup': cup,
    'key': key,
    'lock-heart': lockHeart,
    'gauge': gauge,
    'briefcase': briefcase,
    'rocket': rocket,
    'sticker': sticker,
    'hand': hand,
    'calc': calc,
    'brain': brain,
    'book-open': bookOpen,
    'wrench': wrench,
    'expand': expand,
    'collapse': collapse,
    'chevrons-updown': chevronsUpdown,
    'terminal': terminal,
    'flame': flame,
    'drop': drop,
    'leaf': leaf,
    'wind': wind,
    'sun': sun,
    'moon': moon,
    'cloud-sun': cloudSun,
    'storm': storm,
    'rain': rain,
    'snow': snow,
    'snowflake': snowflake,
    'fog': fog,
    'brush': brush,
    'bucket': bucket,
    'swatches': swatches,
    'contrast': contrast,
    'feather': feather,
    'union': union,
    'select-box': selectBox,
    'marker': marker,
    'ruler': ruler,
    'layers': layers,
    'split': split,
    'pen-nib': penNib,
    'roller': roller,
    'crop': crop,
    'palette': palette,
    'bezier': bezier,
    'folder': folder,
    'folder-open': folderOpen,
    'folders': folders,
    'archive': archive,
    'plan-asterisk': planAsterisk,
    'plan-sun': planSun,
    'plan-moon': planMoon,
    'plan-event': planEvent,
    'plan-box': planBox,
    'plan-habit': planHabit,
    'plan-gear': planGear,
    'plan-plus': planPlus,
    'pill': pill,
    'film': film,
    'heart': heart,
    'bag': bag,
    'food': food,
    'shirt': shirt,
    'book': book,
    'dumbbell': dumbbell,
    'phone': phone,
    'plane': plane,
    'paw': paw,
    'scissors': scissors,
    'music': music,
    'tools': tools,
  };
}
