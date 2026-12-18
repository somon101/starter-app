// Операции карточками: значок, название и дата, сумма (цвет только у числа). Нужен tokens.dart и icons.dart.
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

class FtTxn {
  const FtTxn(this.title, this.sub, this.amount, this.icon);
  final String title, sub, icon;
  final double amount;
}

class FtTxnList extends StatelessWidget {
  const FtTxnList({super.key, required this.items, this.onTap, this.fmt});
  final List<FtTxn> items;
  final ValueChanged<int>? onTap;
  /// Как писать деньги без знака (валюта приложения). По умолчанию рубли.
  final String Function(num)? fmt;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: p.hmCard, borderRadius: BorderRadius.circular(18)),
        child: Text('Сегодня 0 операций. Нажмите «Расход» или «Доход».', style: TextStyle(fontSize: 14, color: p.mut)),
      );
    }
    return Column(children: [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) const SizedBox(height: 8),
        GestureDetector(
          onTap: () => onTap?.call(i),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(color: p.hmCard, borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.hmTrack, borderRadius: BorderRadius.circular(12)),
                child: SIcon(items[i].icon, size: 20, color: p.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(items[i].title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink)),
                  Text(items[i].sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: p.mut)),
                ]),
              ),
              const SizedBox(width: 8),
              Text('${items[i].amount > 0 ? '+' : (items[i].amount < 0 ? '−' : '')}${(fmt ?? _rub)(items[i].amount.abs())}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: items[i].amount > 0 ? p.ok : p.bad)),
            ]),
          ),
        ),
      ],
    ]);
  }
}
