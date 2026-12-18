// Экран «Главная FinTrack»: шапка со счётом, поиск, бюджеты, операции и нижнее меню. Нужен tokens.dart и icons.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';
import 'home_hero.dart';
import 'account_menu.dart';
import 'home_search.dart';
import 'budget_card.dart';
import 'txn_card.dart';
import 'home_nav.dart';
import 'sounds.dart';

/// [empty] — ничего ещё не внесено: суммы 0, бюджетов и операций нет, подсказки.
class FtHomeScreen extends StatefulWidget {
  const FtHomeScreen({super.key, this.empty = false});
  final bool empty;

  @override
  State<FtHomeScreen> createState() => _FtHomeScreenState();
}

class _FtHomeScreenState extends State<FtHomeScreen> {
  int _cur = 0, _tab = 0;
  bool _hidden = false;
  double? _from;

  // подпись, сумма, доход за месяц, процент
  static const _labels = ['Мои личные деньги', 'Баланс фонда', 'На счёте', 'На счёте'];
  static const _sums = [48250.0, 6000.0, 3500.0, 12800.0];
  static const _months = [60000.0, 6000.0, 0.0, 0.0];
  static const _pcts = ['2,1', '0,9', '0', '0'];
  static const _budgets = [
    FtBudget('Продукты', SIcons.cart, 6200, 12000),
    FtBudget('Транспорт', SIcons.car, 2700, 3000),
    FtBudget('Кафе', SIcons.cup, 1800, 4000),
    FtBudget('Уход', SIcons.drop, 900, 2400),
  ];
  static const _txns = [
    FtTxn('Пятёрочка', '18 дек, 10:20 · Продукты', -1240, SIcons.cart),
    FtTxn('Зарплата', '18 дек, 09:00 · в фонд 10%', 60000, SIcons.banknote),
    FtTxn('Такси', '17 дек, 21:45 · Транспорт', -380, SIcons.car),
  ];

  void _tick() => SSound.play('tick');

  Widget _sec(Pal p, String t) => Row(children: [
        Expanded(child: Text(t, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink))),
        GestureDetector(onTap: _tick, child: Text('Все', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.hmLink))),
      ]);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final e = widget.empty;
    return Container(
      color: p.hmPage,
      child: Stack(children: [
        Positioned.fill(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
            children: [
              FtHero(
                label: _labels[_cur],
                sum: e ? 0 : _sums[_cur],
                from: _from,
                month: e ? 0 : _months[_cur],
                pct: e ? '0' : _pcts[_cur],
                hidden: _hidden,
                account: FtAccountMenu(
                  selected: _cur,
                  onOpen: (_) => _tick(),
                  onPick: (i) {
                    if (i == _cur) return;
                    setState(() {
                      _from = e ? 0 : _sums[_cur];
                      _cur = i;
                    });
                    _tick();
                    Future.delayed(const Duration(milliseconds: 90), () => SSound.play('count'));
                  },
                ),
                onEye: () {
                  setState(() {
                    _hidden = !_hidden;
                    _from = null;
                  });
                  _tick();
                },
                onTile: (_) => _tick(),
              ),
              const SizedBox(height: 14),
              const FtSearch(),
              const SizedBox(height: 14),
              _sec(p, 'Мои бюджеты'),
              const SizedBox(height: 14),
              FtBudgetRow(items: e ? const [] : _budgets),
              const SizedBox(height: 14),
              _sec(p, 'Последние операции'),
              const SizedBox(height: 14),
              FtTxnList(items: e ? const [] : _txns, onTap: (_) => _tick()),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: FtNav(
            index: _tab,
            onTab: (i) {
              setState(() => _tab = i);
              _tick();
            },
            onScan: _tick,
          ),
        ),
      ]),
    );
  }
}
