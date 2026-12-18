// Шапка счёта: градиент, баланс, плитки действий. Нужен tokens.dart и icons.dart.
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
  return '${n < 0 ? '−' : ''}$b\u00A0₽';
}

/// Шапка главной: имя, колокольчик, выбор счёта (слот [account]), сумма с «глазом», плитки действий.
/// [from] — прежняя сумма: при смене счёта новая докручивается от неё.
class FtHero extends StatelessWidget {
  const FtHero({
    super.key,
    required this.label,
    required this.sum,
    this.name = 'Мария',
    this.from,
    this.month = 0,
    this.pct = '0',
    this.hidden = false,
    this.account,
    this.onEye,
    this.onTile,
    this.onProfile,
    this.onBell,
    this.bellDot = true,
    this.fmt,
    this.avatar,
  });
  final String label, name, pct;
  final double sum, month;
  final double? from;
  final bool hidden, bellDot;
  /// Как писать деньги (валюта приложения). По умолчанию рубли.
  final String Function(num)? fmt;
  /// Своя картинка профиля вместо значка (размер 46).
  final Widget? avatar;
  final Widget? account;
  final VoidCallback? onEye, onProfile, onBell;
  final ValueChanged<int>? onTile;

  static const _tiles = ['Расход', 'Доход', 'Перевод', 'Ещё'];

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final money = fmt ?? _rub;
    final glass = p.onBrand.withValues(alpha: .16);
    final soft = p.onBrand.withValues(alpha: .85);
    final chipBg = Color.alphaBlend(p.ok.withValues(alpha: .24), p.hmHdB);
    Widget chip(String t) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(color: chipBg, borderRadius: BorderRadius.circular(Radii.pill)),
          child: Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.onBrand)),
        );
    Widget tileIcon(int i) {
      final icon = i == 0 ? SIcons.arrowRight : (i == 1 ? SIcons.arrowRight : (i == 2 ? SIcons.sort : SIcons.apps));
      final w = SIcon(icon, size: 22, color: p.onBrand);
      if (i == 0) return Transform.rotate(angle: -0.7854, child: w);
      if (i == 1) return Transform.rotate(angle: 2.3562, child: w);
      return w;
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: const Alignment(0.34, -1),
          end: const Alignment(-0.34, 1),
          colors: [p.hmHdB, p.hmHdA, p.hmHdC],
          stops: const [0, .45, 1],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onProfile,
                child: Row(children: [
                  avatar ??
                      Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: glass, borderRadius: BorderRadius.circular(15)),
                        child: SIcon(SIcons.user, size: 24, color: p.onBrand),
                      ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text('Добрый день', style: TextStyle(fontSize: 12, color: p.onBrand.withValues(alpha: .8))),
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.onBrand)),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onBell,
              child: SizedBox(
                width: 42,
                height: 42,
                child: Stack(children: [
                  Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: glass, shape: BoxShape.circle),
                    child: SIcon(SIcons.bell, size: 20, color: p.onBrand),
                  ),
                  if (bellDot) Positioned(top: 9, right: 10, child: Container(width: 8, height: 8, decoration: BoxDecoration(color: p.bad, shape: BoxShape.circle))),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          account ?? const SizedBox(height: 34),
          const SizedBox(height: 14),
          Text(label, style: TextStyle(fontSize: 13, color: soft)),
          Row(children: [
            Expanded(
              child: TweenAnimationBuilder<double>(
                key: ValueKey('$sum$hidden'),
                tween: Tween<double>(begin: from ?? sum, end: sum),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(hidden ? '••••••' : money(v), style: TextStyle(fontSize: 40, height: 1.1, fontWeight: FontWeight.w800, letterSpacing: -1.4, color: p.onBrand)),
                ),
              ),
            ),
            GestureDetector(
              onTap: onEye,
              child: SizedBox(width: 34, height: 34, child: Center(child: SIcon(hidden ? SIcons.eyeOff : SIcons.eye, size: 22, color: soft))),
            ),
          ]),
          const SizedBox(height: 4),
          if (month > 0)
            Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              chip('+${money(month)}'),
              chip(pct.startsWith('-') ? '$pct%' : '+$pct%'),
              Text('за месяц', style: TextStyle(fontSize: 13, color: soft)),
            ])
          else
            Text('В этом месяце 0 доходов. Нажмите «Доход».', style: TextStyle(fontSize: 13, color: soft)),
          const SizedBox(height: 14),
          Row(children: [
            for (var i = 0; i < _tiles.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => onTile?.call(i),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
                    decoration: BoxDecoration(color: glass, borderRadius: BorderRadius.circular(16)),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      tileIcon(i),
                      const SizedBox(height: 6),
                      Text(_tiles[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.onBrand)),
                    ]),
                  ),
                ),
              ),
            ],
          ]),
        ],
      ),
    );
  }
}
