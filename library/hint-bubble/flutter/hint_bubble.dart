// Подсказка у кнопки: кнопка-значок, над ней пузырь с заголовком, текстом и хвостиком к кнопке.
// Открывается наведением или нажатием, закрывается уходом мыши, нажатием мимо или Esc. Нужен tokens.dart.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.dart';

class HintBubble extends StatefulWidget {
  const HintBubble({
    super.key,
    this.open = true,
    this.title = 'Подсказка',
    this.text = 'Попробуйте подключиться к другому серверу. Если ошибка повторится, подождите немного, а если ничего не изменится, напишите нам на почту.',
    this.icon = Icons.tips_and_updates_outlined,
  });
  final bool open;
  final String title, text;
  final IconData icon;

  @override
  State<HintBubble> createState() => _HintBubbleState();
}

class _HintBubbleState extends State<HintBubble> {
  late bool _open = widget.open;
  bool _hover = false;
  bool _down = false;

  void _set(bool v) {
    if (v != _open) setState(() => _open = v);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final light = Theme.of(context).brightness == Brightness.light;
    final sh = light ? p.ink.withValues(alpha: .12) : p.bg.withValues(alpha: .7);
    const btnLeft = 24.0, btn = 52.0;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: SizedBox(
        height: 300,
        child: TapRegion(
          onTapOutside: (_) => _set(false),
          child: MouseRegion(
            onExit: (_) {
              if (_hover) {
                _hover = false;
                _set(false);
              }
            },
            child: LayoutBuilder(builder: (context, c) {
              final w = math.min(c.maxWidth, 300.0);
              return Stack(clipBehavior: Clip.none, children: [
                if (_open)
                  Positioned(
                    left: 0,
                    bottom: 92,
                    width: w,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Motion.normal,
                      curve: Motion.curve,
                      builder: (_, v, ch) => Opacity(
                        opacity: v.clamp(0, 1),
                        child: Transform.translate(
                          offset: Offset(0, 6 * (1 - v)),
                          child: Transform.scale(scale: .94 + .06 * v, alignment: Alignment((btnLeft + btn / 2) / w * 2 - 1, 1), child: ch),
                        ),
                      ),
                      child: Semantics(
                        liveRegion: true,
                        child: CustomPaint(
                          foregroundPainter: _Tail(color: p.card, x: btnLeft + btn / 2),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                            decoration: BoxDecoration(
                              color: p.card,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: p.line),
                              boxShadow: [BoxShadow(color: sh, blurRadius: 34, offset: const Offset(0, 14))],
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                              Text(widget.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink)),
                              const SizedBox(height: 6),
                              Text(widget.text, style: TextStyle(fontSize: 13.5, height: 1.5, color: p.mut)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: btnLeft,
                  bottom: 24,
                  child: Focus(
                    onKeyEvent: (_, e) {
                      if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape && _open) {
                        _set(false);
                        return KeyEventResult.handled;
                      }
                      return KeyEventResult.ignored;
                    },
                    child: Semantics(
                      button: true,
                      expanded: _open,
                      label: widget.title,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) {
                          _hover = true;
                          _set(true);
                        },
                        child: GestureDetector(
                          onTapDown: (_) => setState(() => _down = true),
                          onTapCancel: () => setState(() => _down = false),
                          onTapUp: (_) => setState(() => _down = false),
                          onTap: () {
                            _hover = false;
                            _set(!_open);
                          },
                          child: AnimatedScale(
                            scale: _down ? .94 : 1,
                            duration: Motion.fast,
                            child: Container(
                              width: btn,
                              height: btn,
                              decoration: BoxDecoration(
                                color: p.card,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: p.line),
                                boxShadow: [BoxShadow(color: sh, blurRadius: 24, offset: const Offset(0, 10))],
                              ),
                              child: Icon(widget.icon, size: 24, color: p.ink),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (!_open)
                  Positioned(left: 92, right: 0, bottom: 40, child: Text('Наведите или нажмите', style: TextStyle(fontSize: 13, color: p.mut))),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}

/// Хвостик под пузырём, остриём к кнопке.
class _Tail extends CustomPainter {
  _Tail({required this.color, required this.x});
  final Color color;
  final double x;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - 1.5; // заходит под нижний край, чтобы не было шва
    final path = Path()
      ..moveTo(x - 9, y)
      ..lineTo(x + 9, y)
      ..lineTo(x + 1.44, y + 11)
      ..quadraticBezierTo(x, y + 12, x - 1.44, y + 11)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Tail o) => o.color != color || o.x != x;
}
