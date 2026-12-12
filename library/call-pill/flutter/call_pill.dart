// Плашка звонка: трубка, время разговора и волна голоса; нажатие выключает звук. Нужен tokens.dart.
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'tokens.dart';

enum CallState { talk, mute, calling, ended }

class CallPill extends StatefulWidget {
  const CallPill({super.key, this.state = CallState.talk, this.seconds = 2, this.onMute});
  final CallState state;
  final int seconds;
  final ValueChanged<bool>? onMute;

  @override
  State<CallPill> createState() => _CallPillState();
}

class _CallPillState extends State<CallPill> with TickerProviderStateMixin {
  late CallState _s = widget.state;
  late int _sec = widget.seconds;
  Timer? _timer;
  late final AnimationController _wave = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
  late final AnimationController _ring = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  static const _h = [8.0, 14, 20, 12, 24, 16, 26, 18, 22, 10, 16, 12, 8];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_s == CallState.talk || _s == CallState.mute) setState(() => _sec++);
    });
  }

  @override
  void didUpdateWidget(CallPill old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _s = widget.state;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _wave.dispose();
    _ring.dispose();
    super.dispose();
  }

  String get _time => '${_sec ~/ 60}:${(_sec % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bg = light ? p.ink : p.bg;
    final tx = light ? p.card2 : p.ink;
    final ended = _s == CallState.ended;
    final green = ended ? p.mut : p.ok;
    final label = switch (_s) { CallState.calling => 'Вызов', CallState.ended => 'Завершён · $_time', _ => _time };
    return Semantics(
      button: true,
      toggled: _s == CallState.mute,
      label: 'Звонок',
      child: GestureDetector(
        onTap: () {
          if (_s != CallState.talk && _s != CallState.mute) return;
          setState(() => _s = _s == CallState.talk ? CallState.mute : CallState.talk);
          widget.onMute?.call(_s == CallState.mute);
        },
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          height: 60,
          padding: const EdgeInsets.fromLTRB(18, 0, 20, 0),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: light ? null : Border.all(color: p.line),
            boxShadow: [BoxShadow(color: light ? p.ink.withValues(alpha: .22) : p.bg.withValues(alpha: .7), blurRadius: 34, offset: const Offset(0, 16))],
          ),
          // узко: пять тихих точек после волны убираются, чтобы ничего не вылезло
          child: LayoutBuilder(builder: (context, box) {
            final narrow = box.maxWidth < 300;
            return Row(children: [
              AnimatedBuilder(
                animation: _ring,
                builder: (_, child) {
                  var a = 0.0;
                  if (_s == CallState.calling && !still) {
                    final t = _ring.value;
                    a = t < .6 ? math.sin(t / .6 * math.pi * 3) * .22 * (1 - t / .6) : 0;
                  }
                  return Transform.rotate(angle: a, child: child);
                },
                child: Icon(Icons.call_outlined, size: 24, color: green),
              ),
              const SizedBox(width: 10),
              Text(label,
                  style: TextStyle(
                    fontSize: _s == CallState.calling || ended ? 18 : 24,
                    fontWeight: FontWeight.w500,
                    color: _s == CallState.calling ? tx : green,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
              const Spacer(),
              if (_s == CallState.mute) ...[Icon(Icons.mic_off_outlined, size: 22, color: p.bad), const SizedBox(width: 10)],
              if (_s == CallState.calling)
                AnimatedBuilder(
                  animation: _ring,
                  builder: (_, __) => Row(children: [
                    for (var i = 0; i < 3; i++)
                      Container(
                        margin: const EdgeInsets.only(left: 5),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.ok.withValues(alpha: still ? 1 : .25 + .75 * (.5 + .5 * math.sin((_ring.value - i * .17) * math.pi * 2))),
                        ),
                      ),
                  ]),
                )
              else
                _fit(
                    narrow,
                    p,
                    AnimatedBuilder(
                      animation: _wave,
                      builder: (_, __) => SizedBox(
                        height: 28,
                        child: Row(children: [
                          for (var i = 0; i < _h.length; i++)
                            Container(
                              margin: const EdgeInsets.only(left: 3),
                              width: 3,
                              height: _h[i] * _scale(i, still),
                              decoration: BoxDecoration(
                                color: (ended ? p.mut : p.ok).withValues(alpha: _s == CallState.mute ? .5 : 1),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          for (var i = 0; i < (narrow ? 0 : 5); i++)
                            Container(
                              margin: const EdgeInsets.only(left: 3),
                              width: 3,
                              height: 3,
                              decoration: BoxDecoration(
                                color: Color.lerp(p.ok, light ? p.card : p.ink, .65),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                        ]),
                      ),
                    )),
            ]);
          }),
        ),
      ),
    );
  }

  // узко: волна уступает место тексту, левый край затемняется
  Widget _fit(bool narrow, Pal p, Widget wave) {
    if (!narrow) return wave;
    return Flexible(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => LinearGradient(colors: [p.ink.withValues(alpha: 0), p.ink], stops: [0, (16 / r.width).clamp(0, 1)]).createShader(r),
        child: ClipRect(child: OverflowBox(maxWidth: double.infinity, alignment: Alignment.centerRight, child: wave)),
      ),
    );
  }

  double _scale(int i, bool still) {
    if (_s == CallState.mute || _s == CallState.ended) return .2;
    if (still) return 1;
    final t = (_wave.value + i * .17) % 1.0;
    return 1 - .65 * t;
  }
}
