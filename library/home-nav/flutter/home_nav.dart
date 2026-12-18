// Нижнее меню: четыре вкладки и жёлтая круглая кнопка по центру. Нужен tokens.dart и icons.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

class FtNav extends StatelessWidget {
  const FtNav({super.key, this.index = 0, this.onTab, this.onScan, this.names = _names});
  final int index;
  final ValueChanged<int>? onTab;
  final VoidCallback? onScan;
  /// Подписи вкладок для подсказок и озвучки (четыре).
  final List<String> names;

  static const _icons = [SIcons.home, SIcons.chart, SIcons.wallet, SIcons.target];
  static const _names = ['Главная', 'Расходы', 'Бюджет', 'Копилка'];

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Widget tab(int i) => Expanded(
          child: Semantics(
            button: true,
            label: names[i],
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTab?.call(i),
              child: SizedBox(height: 52, child: Center(child: SIcon(_icons[i], size: 24, color: i == index ? p.ink : p.mut))),
            ),
          ),
        );
    return Container(
      height: 84,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      decoration: BoxDecoration(color: p.hmNav, border: Border(top: BorderSide(color: p.line))),
      child: Row(children: [
        tab(0),
        tab(1),
        Transform.translate(
          offset: const Offset(0, -14),
          child: Semantics(
            button: true,
            label: 'Скан чека',
            child: GestureDetector(
              onTap: onScan,
              child: Container(
                width: 58,
                height: 58,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.hmYel,
                  shape: BoxShape.circle,
                  boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 22, offset: Offset(0, 8))],
                ),
                child: SIcon(SIcons.photoScan, size: 26, color: p.hmOnYel),
              ),
            ),
          ),
        ),
        tab(2),
        tab(3),
      ]),
    );
  }
}
