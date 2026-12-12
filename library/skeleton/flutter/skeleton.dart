// Загрузка: заготовки на месте содержимого (из GuYo). Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

/// Мягко пульсирует всё внутри. Заготовки внутри — SkelBox.
class SkelPulse extends StatefulWidget {
  const SkelPulse({super.key, required this.child});
  final Widget child;

  @override
  State<SkelPulse> createState() => _SkelPulseState();
}

class _SkelPulseState extends State<SkelPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return widget.child;
    return FadeTransition(opacity: Tween(begin: 1.0, end: .45).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)), child: widget.child);
  }
}

class SkelBox extends StatelessWidget {
  const SkelBox({super.key, this.width, required this.height, this.radius = 16, this.circle = false});
  const SkelBox.line({super.key, this.width, this.height = 12}) : radius = 6, circle = false;
  const SkelBox.circle(double size, {super.key}) : width = size, height = size, radius = 0, circle = true;
  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final c = context.pal.track;
    return Container(
      width: width,
      height: height,
      decoration: circle ? BoxDecoration(color: c, shape: BoxShape.circle) : BoxDecoration(color: c, borderRadius: BorderRadius.circular(radius)),
    );
  }
}

/// Список: кружок и две строки.
class SkelList extends StatelessWidget {
  const SkelList({super.key, this.rows = 3});
  final int rows;

  @override
  Widget build(BuildContext context) {
    return SkelPulse(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < rows; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : Space.md),
            child: Row(children: [
              const SkelBox.circle(44),
              const SizedBox(width: Space.md),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, b) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SkelBox.line(width: b.maxWidth * .7),
                    const SizedBox(height: Space.sm),
                    SkelBox.line(width: b.maxWidth * .45, height: 10),
                  ]),
                ),
              ),
            ]),
          ),
      ]),
    );
  }
}

/// Форма: поля одно под другим.
class SkelForm extends StatelessWidget {
  const SkelForm({super.key, this.fields = 3});
  final int fields;

  @override
  Widget build(BuildContext context) {
    return SkelPulse(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < fields; i++) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : Space.md), child: const SkelBox(height: 48)),
      ]),
    );
  }
}

/// Упражнение: шапка и варианты ответа.
class SkelExercise extends StatelessWidget {
  const SkelExercise({super.key, this.options = 2});
  final int options;

  @override
  Widget build(BuildContext context) {
    return SkelPulse(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SkelBox(height: 44),
        const SizedBox(height: Space.lg),
        for (var i = 0; i < options; i++) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 10), child: const SkelBox(height: 54, radius: 14)),
      ]),
    );
  }
}
