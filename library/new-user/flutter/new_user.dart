// Новый пользователь: окно с фото слева и полями справа. Нужен tokens.dart.
// Имя и должность с подсказками «?», главная кнопка «Сохранить». Без фото — буквы имени. Фото больше 2 МБ — красная подсказка.
// Пустое имя — красная рамка и «Введите имя». На узком экране (до 380 px) фото встаёт над полями.
// Выбор файла даёт приложение: параметр pickPhoto (во Flutter нет своего окна выбора файлов).
import 'dart:async';
import 'package:flutter/material.dart';
import 'tokens.dart';

enum NewUserState { empty, fill, err, saved }

Color _mix(Color a, Color b, double pa) => Color.lerp(b, a, pa)!;

class PickedPhoto {
  const PickedPhoto(this.image, this.bytes, this.name);
  final ImageProvider image;
  final int bytes;
  final String name;
}

class NewUser extends StatefulWidget {
  const NewUser({super.key, this.state = NewUserState.empty, this.pickPhoto, this.onSave});
  final NewUserState state;
  final Future<PickedPhoto?> Function()? pickPhoto;
  final void Function(String name, String title)? onSave;
  @override
  State<NewUser> createState() => _NewUserState();
}

class _NewUserState extends State<NewUser> {
  final _n = TextEditingController(), _t = TextEditingController();
  final _nf = FocusNode(), _tf = FocusNode();
  bool _saved = false, _busy = false, _closed = false, _hintBad = false;
  String? _err;
  String _hint = 'До 2 МБ';
  ImageProvider? _photo;
  Timer? _tm;

  @override
  void initState() {
    super.initState();
    _load();
    _nf.addListener(() => setState(() {}));
    _tf.addListener(() => setState(() {}));
  }

  void _load() {
    final (n, t) = switch (widget.state) {
      NewUserState.empty => ('', ''),
      NewUserState.fill => ('Андрей Ким', 'Дизайнер интерфейсов'),
      NewUserState.err => ('', 'Дизайнер интерфейсов'),
      NewUserState.saved => ('Андрей Ким', 'Дизайнер интерфейсов'),
    };
    _n.text = n;
    _t.text = t;
    _saved = widget.state == NewUserState.saved;
    _err = widget.state == NewUserState.err ? 'Введите имя' : null;
    _busy = false;
    _closed = false;
    _photo = null;
    _hint = 'До 2 МБ';
    _hintBad = false;
  }

  @override
  void didUpdateWidget(NewUser o) {
    super.didUpdateWidget(o);
    if (o.state != widget.state) {
      _tm?.cancel();
      _load();
    }
  }

  @override
  void dispose() {
    _tm?.cancel();
    _n.dispose();
    _t.dispose();
    _nf.dispose();
    _tf.dispose();
    super.dispose();
  }

  void _edit() => setState(() {
        _saved = false;
        if (_n.text.trim().isNotEmpty) _err = null;
      });

  void _save() {
    if (_saved || _busy) return;
    if (_n.text.trim().isEmpty) {
      setState(() => _err = 'Введите имя');
      _nf.requestFocus();
      return;
    }
    setState(() => _busy = true);
    _tm = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _saved = true;
      });
      widget.onSave?.call(_n.text.trim(), _t.text.trim());
    });
  }

  Future<void> _pick() async {
    final f = await widget.pickPhoto?.call();
    if (f == null || !mounted) return;
    setState(() {
      if (f.bytes > 2 * 1024 * 1024) {
        _hint = 'Файл больше 2 МБ';
        _hintBad = true;
        return;
      }
      _hint = f.name.length > 18 ? 'Фото выбрано' : f.name;
      _hintBad = false;
      _photo = f.image;
      _saved = false;
    });
  }

  static const _x = '<path d="M6 6l12 12M18 6L6 18"/>';
  static const _cam = '<path d="M4 8h3l2-2.5h6L17 8h3v11H4z"/><circle cx="12" cy="13" r="3.2"/>';
  static const _pers = '<circle cx="12" cy="8" r="4.2"/><path d="M3.5 21c1-5 4.6-7.5 8.5-7.5s7.5 2.5 8.5 7.5z"/>';
  static const _ok = '<path d="M5 12.5l4.5 4.5L19 7.5"/>';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    if (_closed) {
      return Center(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: p.line)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(child: Text('Окно закрыто', style: TextStyle(fontSize: 14, color: p.mut))),
            const SizedBox(width: 12),
            _Ghost(label: 'Открыть', onTap: () => setState(() {
                  _closed = false;
                  _n.text = '';
                  _t.text = '';
                  _saved = false;
                  _err = null;
                  _photo = null;
                })),
          ]),
        ),
      );
    }
    final name = _n.text.trim();
    final ini = name.split(' ').where((w) => w.isNotEmpty).map((w) => w.characters.first).join().characters.take(2).toString();
    final avatar = Semantics(
      button: true,
      label: 'Выбрать фото',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: _pick,
          child: SizedBox(
            width: 64,
            height: 64,
            child: Stack(clipBehavior: Clip.none, children: [
              Container(
                width: 64,
                height: 64,
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _mix(p.mut, p.card2, .25),
                  image: _photo != null ? DecorationImage(image: _photo!, fit: BoxFit.cover) : null,
                  gradient: _photo == null && name.isNotEmpty
                      ? LinearGradient(begin: const Alignment(-.5, -.87), end: const Alignment(.5, .87), colors: [_mix(p.blue, Colors.white, .7), p.blue])
                      : null,
                ),
                child: _photo != null
                    ? null
                    : name.isNotEmpty
                        ? Text(ini, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white))
                        : Transform.translate(offset: const Offset(0, 14), child: _Ico(_pers, size: 64, solid: true, stroke: 0, color: _mix(p.mut, p.card2, .55))),
              ),
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: p.accent, border: Border.all(color: p.card, width: 2)),
                  child: _Ico(_cam, size: 13, stroke: 2, color: p.onAccent),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
    final hint = Text(_hint, style: TextStyle(fontSize: 12.5, height: 1.5, color: _hintBad ? p.bad : p.mut));
    final upTitle = Text('Загрузить фото', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.5, color: p.ink));

    Widget field(String label, String tip, TextEditingController c, FocusNode f, String ph, bool bad) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.5, color: p.ink)),
            const SizedBox(width: 5),
            Tooltip(
              message: tip,
              child: MouseRegion(
                cursor: SystemMouseCursors.help,
                child: Container(
                  width: 15,
                  height: 15,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: p.mut.withValues(alpha: p.mut.a * .7)),
                  child: Text('?', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, height: 1, color: p.card)),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: p.card2,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: bad ? p.bad : f.hasFocus ? p.blue : p.line),
            ),
            child: TextField(
              controller: c,
              focusNode: f,
              onChanged: (_) => _edit(),
              cursorColor: p.ink,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: p.ink),
              decoration: InputDecoration.collapsed(hintText: ph, hintStyle: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: p.mut)),
            ),
          ),
        ]);

    final ok = _saved;
    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      field('Имя', 'Так человека увидят в проектах', _n, _nf, 'Например, Анна Ким', _err != null),
      const SizedBox(height: 10),
      field('Должность', 'Необязательно', _t, _tf, 'Например, дизайнер', false),
      const SizedBox(height: 6),
      ConstrainedBox(constraints: const BoxConstraints(minHeight: 16), child: Text(_err ?? '', style: TextStyle(fontSize: 12, height: 1.5, color: p.bad))),
      const SizedBox(height: 10),
      MouseRegion(
        cursor: ok || _busy ? SystemMouseCursors.basic : SystemMouseCursors.click,
        child: GestureDetector(
          onTap: _save,
          child: Opacity(
            opacity: _busy ? .45 : 1,
            child: Container(
              height: 38,
              decoration: BoxDecoration(color: ok ? p.ok : p.accent, borderRadius: BorderRadius.circular(99)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (ok) ...[_Ico(_ok, size: 16, stroke: 2.2, color: Colors.white), const SizedBox(width: 8)],
                if (_busy) ...[_Spin(color: p.onAccent), const SizedBox(width: 8)],
                Text(ok ? 'Сохранено' : _busy ? 'Сохраняем…' : 'Сохранить', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: ok ? Colors.white : p.onAccent)),
              ]),
            ),
          ),
        ),
      ),
    ]);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.line),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .24), blurRadius: 44, offset: const Offset(0, 20))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
              decoration: BoxDecoration(color: _mix(p.ink, p.card, .03), border: Border(bottom: BorderSide(color: p.line))),
              child: Row(children: [
                Expanded(child: Text('Новый пользователь', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink))),
                const SizedBox(width: 10),
                _XBtn(icon: _x, label: 'Закрыть', onTap: () => setState(() => _closed = true)),
              ]),
            ),
            LayoutBuilder(builder: (_, c) {
              final narrow = c.maxWidth + 2 <= 380;
              final pick = Padding(padding: EdgeInsets.only(top: narrow ? 4 : 8), child: _Ghost(label: 'Выбрать фото', h: 32, font: 12.5, onTap: _pick));
              if (narrow) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Container(
                      padding: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        avatar,
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [upTitle, const SizedBox(height: 4), hint, const SizedBox(height: 4), pick]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    form,
                  ]),
                );
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                child: IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Container(
                      width: 132,
                      padding: const EdgeInsets.only(right: 18),
                      decoration: BoxDecoration(border: Border(right: BorderSide(color: p.line))),
                      child: Column(children: [
                        avatar,
                        const SizedBox(height: 12),
                        upTitle,
                        const SizedBox(height: 4),
                        hint,
                        const SizedBox(height: 4),
                        pick,
                      ]),
                    ),
                    const SizedBox(width: 18),
                    Expanded(child: Align(alignment: Alignment.topCenter, child: form)),
                  ]),
                ),
              );
            }),
          ]),
        ),
      ),
    );
  }
}

class _Spin extends StatefulWidget {
  const _Spin({required this.color});
  final Color color;
  @override
  State<_Spin> createState() => _SpinState();
}

class _SpinState extends State<_Spin> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(turns: _c, child: SizedBox(width: 15, height: 15, child: CustomPaint(painter: _SpinPaint(widget.color))));
}

class _SpinPaint extends CustomPainter {
  const _SpinPaint(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);
    canvas.drawArc(r, 3.1416 * .25, 3.1416 * 1.5, false, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_SpinPaint o) => o.color != color;
}
class _XBtn extends StatefulWidget {
  const _XBtn({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;
  @override
  State<_XBtn> createState() => _XBtnState();
}

class _XBtnState extends State<_XBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Semantics(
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
            child: _Ico(widget.icon, size: 18, color: _h ? p.ink : p.mut),
          ),
        ),
      ),
    );
  }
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
