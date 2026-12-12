// Зашифрованный файл: значок файла с окошком-платой, по дорожкам бегут огоньки, в центре чип с состоянием.
// Отключено — нажатие подключает. Нужен tokens.dart.
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum CryptState { on, encrypting, off }

class EncryptedFile extends StatefulWidget {
  const EncryptedFile({super.key, this.state = CryptState.on, this.ext = 'TXT', this.title = 'ЗАШИФРОВАН', this.onChanged});
  final CryptState state;
  final String ext, title;
  final ValueChanged<CryptState>? onChanged;

  @override
  State<EncryptedFile> createState() => _EncryptedFileState();
}

class _EncryptedFileState extends State<EncryptedFile> with TickerProviderStateMixin {
  late CryptState _s = widget.state;
  late final AnimationController _flow = AnimationController(vsync: this, duration: _flowTime)..repeat();
  late final AnimationController _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  int _pc = 64;
  bool _fromOff = false;
  Timer? _t;

  Duration get _flowTime => Duration(milliseconds: _s == CryptState.encrypting ? 900 : 2200);

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void didUpdateWidget(EncryptedFile old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _set(widget.state);
  }

  void _set(CryptState s, {bool fromOff = false}) {
    setState(() {
      _s = s;
      _fromOff = fromOff;
      _pc = fromOff ? 0 : 64;
    });
    _flow
      ..duration = _flowTime
      ..repeat();
    _run();
  }

  void _run() {
    _t?.cancel();
    if (_s != CryptState.encrypting) return;
    _t = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (!mounted) return;
      final next = math.min(100, _pc + 3);
      if (next >= 100 && _fromOff) {
        _set(CryptState.on);
        widget.onChanged?.call(CryptState.on);
        return;
      }
      setState(() => _pc = next >= 100 ? 0 : next);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _flow.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final body = light ? Color.lerp(p.card2, p.mut, .3)! : Color.lerp(p.card2, p.ink, .18)!;
    final deep = light ? p.ink : Color.lerp(p.bg, p.card, .3)!;
    final emb = light ? Color.lerp(body, p.ink, .18)! : Color.lerp(body, p.bg, .2)!;
    final chip = light ? Color.lerp(p.ink, p.card, .1)! : Color.lerp(p.card, p.bg, .85)!;
    final cht = light ? p.card : p.ink;
    final dot = switch (_s) { CryptState.on => p.ok, CryptState.encrypting => p.run, CryptState.off => p.mut };
    final (String a, String b, String c) = switch (_s) {
      CryptState.on => ('ПОДКЛЮЧЕНО', 'шифрование идёт', 'АКТИВНО'),
      CryptState.encrypting => ('ШИФРУЕТСЯ', 'готово $_pc%', 'РАБОТА'),
      CryptState.off => ('ОТКЛЮЧЕНО', 'нажмите, чтобы подключить', 'ВЫКЛ'),
    };
    final shadow = light ? p.ink.withValues(alpha: .18) : p.bg.withValues(alpha: .7);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final file = LayoutBuilder(builder: (context, cons) {
      final W = math.min(cons.maxWidth.isFinite ? cons.maxWidth : 260.0, 260.0), H = W * 480 / 340;
      final embShadow = [Shadow(color: p.ink.withValues(alpha: .10), offset: const Offset(0, 1)), Shadow(color: p.bg.withValues(alpha: .4), offset: const Offset(0, -1))];
      final win = Rect.fromLTWH(W * .15, H * .28, W * .7, H * .44);
      final chipR = Rect.fromLTRB(win.width * .16, win.height * .14, win.width * .84, win.height * .86);
      return SizedBox(
        width: W,
        height: H,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: CustomPaint(painter: _Body(body: body, fold: Color.lerp(body, p.ink, .2)!, shadow: shadow, perf: p.ink.withValues(alpha: .16), light: light))),
          Positioned(
            left: W * .15,
            top: H * .11,
            child: Text(widget.ext, style: TextStyle(fontSize: (W * .11).clamp(20, 32), fontWeight: FontWeight.w900, letterSpacing: (W * .11).clamp(20, 32) * .04, color: emb, height: 1, shadows: embShadow)),
          ),
          Positioned.fromRect(
            rect: win,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: deep, borderRadius: BorderRadius.circular(win.width * .06)),
              child: Stack(children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _flow,
                    builder: (_, __) => CustomPaint(painter: _Circuit(line: p.mut.withValues(alpha: .35), glow: _s == CryptState.off ? null : dot, t: still ? 0 : _flow.value)),
                  ),
                ),
                // внутренняя тень окошка
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: .35), Colors.black.withValues(alpha: 0)], stops: const [0, .06]),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: chipR,
                  child: Container(
                    decoration: BoxDecoration(
                      color: chip,
                      borderRadius: BorderRadius.circular(chipR.width * .07),
                      border: Border.all(color: p.ink.withValues(alpha: .10)),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .45), blurRadius: 14, offset: const Offset(0, 6))],
                    ),
                    child: Stack(clipBehavior: Clip.none, children: [
                      for (final left in [true, false])
                        Positioned(
                          left: left ? -chipR.width * .05 : null,
                          right: left ? null : -chipR.width * .05,
                          top: chipR.height * .1,
                          bottom: chipR.height * .1,
                          width: chipR.width * .05,
                          child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            for (var i = 0; i < 9; i++) Container(height: 1.5, decoration: BoxDecoration(color: p.ink.withValues(alpha: .45), borderRadius: BorderRadius.circular(1))),
                          ]),
                        ),
                      Positioned(
                        right: chipR.width * .07,
                        top: chipR.height * .05,
                        child: Row(children: [
                          Text(c, style: TextStyle(fontSize: (W * .026).clamp(6, 8), color: p.mut, letterSpacing: (W * .026).clamp(6, 8) * .06)),
                          const SizedBox(width: 4),
                          AnimatedBuilder(
                            animation: _blink,
                            builder: (_, __) {
                              final k = _s == CryptState.off || still ? 1.0 : 1 - .65 * (1 - (2 * _blink.value - 1).abs());
                              return Opacity(
                                opacity: k,
                                child: Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle, boxShadow: _s == CryptState.off ? null : [BoxShadow(color: dot, blurRadius: 6)]),
                                ),
                              );
                            },
                          ),
                        ]),
                      ),
                      Positioned(
                        left: chipR.width * .09,
                        right: 0,
                        top: chipR.height * .44,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(a, style: TextStyle(fontSize: (W * .042).clamp(8, 12), fontWeight: FontWeight.w600, letterSpacing: .2, height: 1.2, color: cht)),
                          Text(b, style: TextStyle(fontSize: (W * .042).clamp(8, 12) * .62, fontWeight: FontWeight.w500, letterSpacing: .4, height: 1.2, color: p.mut)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: H * .055,
            child: Text(widget.title, textAlign: TextAlign.center, style: TextStyle(fontSize: (W * .10).clamp(18, 30), fontWeight: FontWeight.w900, letterSpacing: (W * .10).clamp(18, 30) * .06, color: emb, height: 1, shadows: embShadow)),
          ),
        ]),
      );
    });

    return Semantics(
      button: _s == CryptState.off,
      label: 'Файл ${widget.title.toLowerCase()}: ${a.toLowerCase()}',
      child: MouseRegion(
        cursor: _s == CryptState.off ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          onTap: _s == CryptState.off ? () => _set(CryptState.encrypting, fromOff: true) : null,
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 260), child: file),
        ),
      ),
    );
  }
}

/// Корпус файла: скруглённый прямоугольник со срезанным углом, сгиб, вырезы по бокам и линия отрыва.
class _Body extends CustomPainter {
  _Body({required this.body, required this.fold, required this.shadow, required this.perf, required this.light});
  final Color body, fold, shadow, perf;
  final bool light;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final rr = Path()..addRRect(RRect.fromRectAndCorners(Offset.zero & s, topLeft: Radius.elliptical(w * .07, h * .05), bottomLeft: Radius.elliptical(w * .07, h * .05), bottomRight: Radius.elliptical(w * .07, h * .05)));
    final cut = Path()
      ..moveTo(0, 0)
      ..lineTo(w * .74, 0)
      ..lineTo(w, h * .185)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final nr = math.sqrt(math.pow(w * .51, 2) + math.pow(h * .82, 2)) * .033;
    final notch = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, h * .82), radius: nr))
      ..addOval(Rect.fromCircle(center: Offset(w, h * .82), radius: nr));
    final shape = Path.combine(PathOperation.difference, Path.combine(PathOperation.intersect, rr, cut), notch);
    canvas.drawPath(shape.shift(Offset(0, light ? 16 : 18)), Paint()
      ..color = shadow
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, light ? 13 : 15));
    canvas.drawPath(shape, Paint()..color = body);
    // сгиб: треугольник в срезанном углу, нижний левый угол скруглён
    final fw = w * .26, fh = fw / .98, r = fw * .14;
    final f = Path()
      ..moveTo(w - fw, 0)
      ..lineTo(w, fh)
      ..lineTo(w - fw + r, fh)
      ..quadraticBezierTo(w - fw, fh, w - fw, fh - r)
      ..close();
    canvas.drawPath(f, Paint()..color = fold);
    // линия отрыва
    final y = h * .82, dash = 4.5, gap = 3.0;
    final pen = Paint()
      ..color = perf
      ..strokeWidth = 1.5;
    for (var x = w * .05; x < w * .95; x += dash + gap) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + dash, w * .95), y), pen);
    }
  }

  @override
  bool shouldRepaint(_Body o) => o.body != body || o.fold != fold || o.shadow != shadow || o.perf != perf;
}

/// Дорожки платы; по каждой бежит огонёк (штрих 6 на 60, как в CSS).
class _Circuit extends CustomPainter {
  _Circuit({required this.line, required this.glow, required this.t});
  final Color line;
  final Color? glow;
  final double t;

  static const _d = ['M0 20h10q4 0 4 4v8h6', 'M0 34h8q3 0 3 3v10h9', 'M0 56h12q3 0 3-3v-4h5', 'M0 70h6q4 0 4-4v-3h10', 'M0 84h14q3 0 3-3v-6h3', 'M100 22h-9q-4 0-4 4v6h-7', 'M100 40h-12q-3 0-3 3v4h-5', 'M100 60h-6q-3 0-3 3v2h-11', 'M100 78h-10q-4 0-4-4v-3h-6', 'M30 0v8q0 3 3 3h6v3', 'M62 0v6q0 3-3 3h-4v5', 'M40 100v-6q0-3 3-3h4v-5', 'M70 100v-8q0-3-3-3h-5v-3'];

  static Path _parse(String d, double sx, double sy) {
    final path = Path();
    var x = 0.0, y = 0.0;
    for (final m in RegExp(r'([MhvqHV])([^MhvqHV]*)').allMatches(d)) {
      final n = RegExp(r'-?\d*\.?\d+').allMatches(m.group(2)!).map((e) => double.parse(e.group(0)!)).toList();
      switch (m.group(1)) {
        case 'M':
          x = n[0];
          y = n[1];
          path.moveTo(x * sx, y * sy);
        case 'h':
          x += n[0];
          path.lineTo(x * sx, y * sy);
        case 'v':
          y += n[0];
          path.lineTo(x * sx, y * sy);
        case 'q':
          path.quadraticBezierTo((x + n[0]) * sx, (y + n[1]) * sy, (x + n[2]) * sx, (y + n[3]) * sy);
          x += n[2];
          y += n[3];
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size s) {
    final sx = s.width / 100, sy = s.height / 100, k = (sx + sy) / 2;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8 * k
      ..color = line;
    final fl = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1 * k
      ..color = (glow ?? line).withValues(alpha: .9);
    for (var i = 0; i < _d.length; i++) {
      final path = _parse(_d[i], sx, sy);
      canvas.drawPath(path, base);
      if (glow == null) continue;
      final off = ((t + (i * .37 % 2) / 2.2) % 1) * 66 * k;
      for (final m in path.computeMetrics()) {
        for (var a = off - 66 * k; a < m.length; a += 66 * k) {
          final from = math.max(0.0, a), to = math.min(m.length, a + 6 * k);
          if (to > from) canvas.drawPath(m.extractPath(from, to), fl);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Circuit o) => o.t != t || o.glow != glow || o.line != line;
}
