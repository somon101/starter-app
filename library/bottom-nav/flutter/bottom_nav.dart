// Плавающее нижнее меню. Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

class BottomDock extends StatelessWidget {
  const BottomDock({super.key, required this.index, required this.onTap, this.icons = const [], this.svgs, this.tips});
  final int index; // -1 = ничего не выбрано
  final ValueChanged<int> onTap;
  final List<IconData> icons;
  final List<String>? svgs; // иконки набора Студии: [SIcons.check, ...] вместо icons
  final List<String>? tips; // подсказки при наведении

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: p.line),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < (svgs?.length ?? icons.length); i++)
          Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
            child: Tooltip(
              message: tips != null && i < tips!.length ? tips![i] : '',
              child: GestureDetector(
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: Motion.normal,
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: i == index ? p.accent : Colors.transparent),
                  child: svgs != null
                      ? SIcon(svgs![i], size: 22, color: i == index ? p.onAccent : p.mut)
                      : Icon(icons[i], size: 22, color: i == index ? p.onAccent : p.mut),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
