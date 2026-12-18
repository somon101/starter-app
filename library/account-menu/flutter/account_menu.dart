// Меню счетов: кнопка с именем счёта и список всех счетов. Нужен tokens.dart и icons.dart.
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

class FtAcc {
  const FtAcc(this.name, this.icon, this.sum);
  final String name, icon;
  final double sum;
}

const ftAccounts = [
  FtAcc('Личные деньги', SIcons.wallet, 48250),
  FtAcc('Фонд', SIcons.gift, 6000),
  FtAcc('Наличные', SIcons.banknote, 3500),
  FtAcc('Карта', SIcons.card, 12800),
];

/// Кнопка на цветной шапке (стекло) и список под ней. [open] — открыть сразу (для показа).
class FtAccountMenu extends StatefulWidget {
  const FtAccountMenu({super.key, this.accounts = ftAccounts, this.selected = 0, this.onPick, this.onOpen, this.open = false, this.fmt});
  final List<FtAcc> accounts;
  final int selected;
  final ValueChanged<int>? onPick;
  final ValueChanged<bool>? onOpen;
  final bool open;
  /// Как писать деньги (валюта приложения). По умолчанию рубли.
  final String Function(num)? fmt;

  @override
  State<FtAccountMenu> createState() => _FtAccountMenuState();
}

class _FtAccountMenuState extends State<FtAccountMenu> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  bool _open = false;

  @override
  void initState() {
    super.initState();
    if (widget.open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _set(true);
      });
    }
  }

  void _set(bool v) {
    setState(() => _open = v);
    if (v) {
      _portal.show();
    } else {
      _portal.hide();
    }
  }

  Widget _menu(BuildContext _) {
    final p = context.pal;
    return Stack(children: [
      Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: () => _set(false))),
      CompositedTransformFollower(
        link: _link,
        targetAnchor: Alignment.bottomLeft,
        followerAnchor: Alignment.topLeft,
        offset: const Offset(0, 6),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 284,
            child: Material(
              color: p.hmNav,
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.menu), side: BorderSide(color: p.line)),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  for (var i = 0; i < widget.accounts.length; i++)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _set(false);
                        widget.onPick?.call(i);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: i == widget.selected ? p.hmCard : null, borderRadius: BorderRadius.circular(16)),
                        child: Row(children: [
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: p.hmTrack, borderRadius: BorderRadius.circular(10)),
                            child: SIcon(widget.accounts[i].icon, size: 16, color: p.ink),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(widget.accounts[i].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink))),
                          const SizedBox(width: 8),
                          Text((widget.fmt ?? _rub)(widget.accounts[i].sum), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.mut)),
                        ]),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final cur = widget.accounts[widget.selected.clamp(0, widget.accounts.length - 1)];
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: _menu,
        child: GestureDetector(
          onTap: () {
            widget.onOpen?.call(!_open);
            _set(!_open);
          },
          child: Container(
            height: 34,
            padding: const EdgeInsets.fromLTRB(14, 0, 10, 0),
            decoration: BoxDecoration(color: p.onBrand.withValues(alpha: .16), borderRadius: BorderRadius.circular(Radii.pill)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(cur.name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.onBrand)),
              const SizedBox(width: 6),
              AnimatedRotation(turns: _open ? .5 : 0, duration: Motion.normal, child: SIcon(SIcons.chevronDown, size: 18, color: p.onBrand)),
            ]),
          ),
        ),
      ),
    );
  }
}
