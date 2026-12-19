// Раскрывающаяся карточка: внизу экрана карточка с облаками, фото или своим содержимым (например, видео) и кругом.
// Нажатие на круг: за 0,42 с карточка растёт на весь экран, круг поднимается в верхний правый угол и становится «свернуть»,
// остальное уходит вверх и гаснет. Свёрнута — кадр заполняет карточку; раскрыта — кадр целиком,
// приближение двумя пальцами, двойным нажатием (2,5 раза) или колесом, приближенный кадр двигается пальцем.
// Видео: передайте свой плеер в child и его размер в childSize (пакет video_player). Нужны tokens.dart, icons.dart, sounds.dart.
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';
import 'sounds.dart';

class ExpandCard extends StatefulWidget {
  const ExpandCard({super.key, this.open = false, this.image, this.child, this.childSize, this.onChange, this.screen});
  final bool open;
  final ImageProvider? image;
  final Widget? child;
  final Size? childSize;
  final ValueChanged<bool>? onChange;
  /// свой экран за карточкой; по умолчанию серые полосы-заглушка
  final Widget? screen;
  @override
  State<ExpandCard> createState() => _ExpandCardState();
}

const _w = 390.0, _h = 852.0, _cw = 378.0, _ch = 240.0, _oh = 750.0;
const _curve = Cubic(.32, .72, 0, 1);

class _ExpandCardState extends State<ExpandCard> with TickerProviderStateMixin {
  late final AnimationController a = AnimationController(vsync: this, duration: const Duration(milliseconds: 420), value: widget.open ? 1 : 0);
  late final AnimationController za = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  Size? media;
  ImageStream? _st;
  ImageStreamListener? _ls;
  // приближение: z — во сколько раз, x/y — сдвиг (в точках карточки)
  double z = 1, x = 0, y = 0;
  Offset? _f0;
  double _z0 = 1, _x0 = 0, _y0 = 0;
  Tween<double>? _tz, _tx, _ty;


  @override
  void initState() {
    super.initState();
    za.addListener(() { final t = _curve.transform(za.value); setState(() { z = _tz!.transform(t); x = _tx!.transform(t); y = _ty!.transform(t); }); });
    _load();
  }

  @override
  void didUpdateWidget(ExpandCard o) {
    super.didUpdateWidget(o);
    if (o.image != widget.image) _load();
    if (o.open != widget.open) set(widget.open);
  }

  void _load() {
    if (_ls != null) _st?.removeListener(_ls!);
    media = widget.childSize;
    final im = widget.image;
    if (im == null) return;
    _st = im.resolve(ImageConfiguration.empty);
    _ls = ImageStreamListener((info, _) { if (mounted) setState(() => media = Size(info.image.width.toDouble(), info.image.height.toDouble())); });
    _st!.addListener(_ls!);
  }

  @override
  void dispose() {
    if (_ls != null) _st?.removeListener(_ls!);
    a.dispose();
    za.dispose();
    super.dispose();
  }

  void set(bool v) {
    _zoomTo(1, 0, 0);
    v ? a.animateTo(1, curve: Curves.linear) : a.animateTo(0, curve: Curves.linear);
    widget.onChange?.call(v);
  }

  void _zoomTo(double nz, double nx, double ny) {
    _tz = Tween(begin: z, end: nz); _tx = Tween(begin: x, end: nx); _ty = Tween(begin: y, end: ny);
    za.forward(from: 0);
  }

  // кадр целиком в раскрытой карточке
  Rect get _fit {
    final m = media ?? const Size(_cw, _oh);
    final k = math.min(_cw / m.width, _oh / m.height);
    final w = m.width * k, h = m.height * k;
    return Rect.fromLTWH((_cw - w) / 2, (_oh - h) / 2, w, h);
  }

  // края кадра не уходят внутрь; меньший кадр стоит по центру
  void _clamp() {
    final r = _fit;
    double ax(double lo, double sz, double wv, double v) {
      final s = z * sz;
      if (s <= wv) return (wv - s) / 2 - z * lo;
      return v.clamp(wv - z * (lo + sz), -z * lo);
    }
    x = ax(r.left, r.width, _cw, x);
    y = ax(r.top, r.height, _oh, y);
  }

  void _zoomAt(double nz, Offset p) {
    nz = nz.clamp(1.0, 5.0);
    x = p.dx - (p.dx - x) * nz / z;
    y = p.dy - (p.dy - y) * nz / z;
    z = nz;
    _clamp();
  }

  bool get _live => a.value == 1 && (widget.image != null || widget.child != null);

  Widget _media() => widget.image != null ? Image(image: widget.image!, fit: BoxFit.fill, gaplessPlayback: true) : widget.child!;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return LayoutBuilder(builder: (c, bx) {
      final s = math.min(bx.maxWidth / _w, bx.maxHeight / _h);
      return Container(
        color: p.livScreen,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: _w * s,
          height: _h * s,
          child: FittedBox(
            child: SizedBox(
              width: _w,
              height: _h,
              child: AnimatedBuilder(
                animation: a,
                builder: (context, _) {
                  final t = _curve.transform(a.value);
                  double l(double from, double to) => from + (to - from) * t;
                  final top = l(485, 58), hh = l(_ch, _oh), rad = l(42, 46);
                  final hasMedia = widget.image != null || widget.child != null;
                  // кадр: свёрнута — «заполнить», раскрыта — «целиком»
                  Rect mr = Rect.zero;
                  if (hasMedia) {
                    final m = media ?? const Size(_cw, _oh);
                    final kc = math.max(_cw / m.width, _ch / m.height), ko = math.min(_cw / m.width, _oh / m.height);
                    final rc = Rect.fromCenter(center: const Offset(_cw / 2, _ch / 2), width: m.width * kc, height: m.height * kc);
                    final ro = Rect.fromCenter(center: const Offset(_cw / 2, _oh / 2), width: m.width * ko, height: m.height * ko);
                    mr = Rect.lerp(rc, ro, t)!;
                  }
                  return Stack(clipBehavior: Clip.hardEdge, children: [
                    Positioned(left: 34, top: 20, child: Text('9:41', style: TextStyle(color: p.ink, fontSize: 16, fontWeight: FontWeight.w600, height: 20 / 16))),
                    Positioned(
                      left: 6, right: 6, top: 58 - 44 * t, height: 410,
                      child: Opacity(
                        opacity: 1 - t,
                        child: widget.screen ??
                            Padding(
                              padding: const EdgeInsets.only(top: 24),
                              child: Column(children: [
                                for (final (w, h, m) in const [(80.0, 80.0, 0.0), (150.0, 22.0, 14.0), (230.0, 16.0, 14.0), (330.0, 12.0, 28.0), (250.0, 30.0, 28.0)])
                                  Padding(padding: EdgeInsets.only(top: m), child: Container(width: w, height: h, decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(999)))),
                              ]),
                            ),
                      ),
                    ),
                    Positioned(
                      left: 6, width: _cw, top: top, height: hh,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(rad),
                        child: ColoredBox(
                          color: hasMedia ? p.livScreen : p.livSkyB,
                          child: Stack(clipBehavior: Clip.hardEdge, children: [
                            if (!hasMedia) Positioned(left: 0, width: _cw, top: l(-164, 0), height: _oh, child: CustomPaint(painter: _Clouds(p))),
                            if (hasMedia)
                              Positioned.fill(
                                child: Listener(
                                  onPointerSignal: (e) {
                                    if (e is PointerScrollEvent && _live) {
                                      GestureBinding.instance.pointerSignalResolver.register(e, (_) => setState(() => _zoomAt(z * math.exp(-e.scrollDelta.dy * .0025), e.localPosition)));
                                    }
                                  },
                                  child: GestureDetector(
                                    onScaleStart: (d) { if (!_live) return; za.stop(); _f0 = d.localFocalPoint; _z0 = z; _x0 = x; _y0 = y; },
                                    onScaleUpdate: (d) {
                                      if (!_live || _f0 == null) return;
                                      setState(() {
                                        final nz = (_z0 * d.scale).clamp(1.0, 5.0);
                                        final cx = (_f0!.dx - _x0) / _z0, cy = (_f0!.dy - _y0) / _z0;
                                        z = nz; x = d.localFocalPoint.dx - cx * nz; y = d.localFocalPoint.dy - cy * nz;
                                        _clamp();
                                      });
                                    },
                                    onScaleEnd: (_) => _f0 = null,
                                    onDoubleTapDown: (d) {
                                      if (!_live) return;
                                      if (z > 1.01) { _zoomTo(1, 0, 0); return; }
                                      final oz = z, ox = x, oy = y;
                                      _zoomAt(2.5, d.localPosition);
                                      final nz = z, nx = x, ny = y;
                                      z = oz; x = ox; y = oy;
                                      _zoomTo(nz, nx, ny);
                                    },
                                    onDoubleTap: () {},
                                    child: ClipRect(
                                      child: Transform(
                                        transform: Matrix4.identity()..translateByDouble(x, y, 0, 1)..scaleByDouble(z, z, 1, 1),
                                        child: Stack(clipBehavior: Clip.none, children: [Positioned.fromRect(rect: mr, child: _media())]),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            Positioned(
                              right: 24, top: l(171, 24),
                              child: GestureDetector(
                                onTap: () { SSound.play('tick'); set(a.value < .5); },
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: ClipOval(
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                      child: Container(
                                        width: 45, height: 45, alignment: Alignment.center,
                                        color: p.livPill.withValues(alpha: .88),
                                        child: SIcon(t > .5 ? SIcons.collapse : SIcons.expand, size: 20, color: p.livPillInk),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                    Positioned(left: (_w - 134) / 2, bottom: 8, child: Container(width: 134, height: 5, decoration: BoxDecoration(color: p.ink.withValues(alpha: .18), borderRadius: BorderRadius.circular(3)))),
                  ]);
                },
              ),
            ),
          ),
        ),
      );
    });
  }
}

// нарисованные облака: небо сверху вниз и пухлые облака с тенью, как в веб-версии
class _Clouds extends CustomPainter {
  _Clouds(this.p);
  final Pal p;
  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [p.livSkyA, p.livSkyB, p.livSkyC, p.livShade, p.livCloud], stops: const [0, .18, .31, .6, 1]).createShader(r));
    var seed = 7;
    double rnd() { seed = (seed * 9301 + 49297) % 233280; return seed / 233280; }
    final hz = Paint()..color = p.livCloud.withValues(alpha: .9)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);
    final sh = Paint()..color = p.livShade..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final hi = Paint()..color = p.livCloud..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);
    final hzR = <Rect>[], shR = <Rect>[], hiR = <Rect>[];
    for (var i = 0; i < 30; i++) {
      final cx = rnd() * 400 - 10, cy = 226 + rnd() * 12, rx = 16 + rnd() * 30, ry = 5 + rnd() * 6;
      hzR.add(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2));
    }
    for (var row = 0; row < 11; row++) {
      final y0 = 244 + row * 50.0, k = 1 + row * .14;
      for (var i = 0; i < 8; i++) {
        final cx = i * 54 - 24 + rnd() * 40, rx = (26 + rnd() * 30) * k, ry = (14 + rnd() * 12) * k, yy = y0 + rnd() * 24;
        shR.add(Rect.fromCenter(center: Offset(cx, yy + ry * .45), width: rx * 2.1, height: ry * 1.8));
        hiR.add(Rect.fromCenter(center: Offset(cx - rx * .1, yy - ry * .15), width: rx * 1.7, height: ry * 1.6));
      }
    }
    for (final e in hzR) { c.drawOval(e, hz); }
    for (final e in shR) { c.drawOval(e, sh); }
    for (final e in hiR) { c.drawOval(e, hi); }
  }
  @override
  bool shouldRepaint(_Clouds o) => o.p != p;
}
