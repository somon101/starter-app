// Карточки бюджетов вбок: значок, лимит, полоса. Нужен tokens.dart и icons.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

String _rub(num n) {
  final s = n.abs().round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('\u00A0');
    b.write(s[i]);
  }
  return '$b\u00A0₽';
}

class FtBudget {
  const FtBudget(this.name, this.icon, this.spent, this.limit);
  final String name, icon;
  final double spent, limit;
}

/// Полоса: до 80 % зелёная, от 80 % жёлтая, больше 100 % красная. Пусто: ноль и подсказка.
class FtBudgetRow extends StatelessWidget {
  const FtBudgetRow({super.key, required this.items, this.onTap, this.fmt});
  final List<FtBudget> items;
  final ValueChanged<int>? onTap;
  /// Как писать деньги (валюта приложения). По умолчанию рубли.
  final String Function(num)? fmt;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: p.hmCard, borderRadius: BorderRadius.circular(20)),
        child: Text('0 бюджетов. Нажмите «+ Бюджет», чтобы задать лимит на месяц.', style: TextStyle(fontSize: 14, color: p.mut)),
      );
    }
    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final b = items[i];
          final share = b.limit > 0 ? b.spent / b.limit : 0.0;
          final pc = (share * 100).round();
          final color = share > 1 ? p.bad : (share >= .8 ? p.run : p.hmGreen);
          final edge = share > 1 ? p.bad : (share >= .8 ? p.run : null);
          return GestureDetector(
            onTap: () => onTap?.call(i),
            child: Container(
            width: 176,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.hmCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: edge != null ? edge.withValues(alpha: .45) : const Color(0x00000000)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.hmTrack, borderRadius: BorderRadius.circular(12)),
                  child: SIcon(b.icon, size: 20, color: p.ink),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(b.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink))),
              ]),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text('Лимит на месяц', maxLines: 1, style: TextStyle(fontSize: 12, color: p.mut)),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text((fmt ?? _rub)(b.limit), maxLines: 1, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink)),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: Container(
                      height: 6,
                      color: p.hmTrack,
                      alignment: Alignment.centerLeft,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: share.clamp(0.0, 1.0)),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => FractionallySizedBox(widthFactor: v, child: Container(color: color)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text('$pc%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: share > 1 ? p.bad : p.ink)),
              ]),
            ]),
            ),
          );
        },
      ),
    );
  }
}
