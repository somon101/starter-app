// Студия для ПК: аккаунт в шапке (.accb) и выпадающее меню (.am), страница «Профиль». Как studio/ui/app.js.
import 'package:flutter/material.dart';
import '../data.dart';
import '../ui.dart';
import 'github.dart';
import 'kit.dart';
import 'repo.dart';

// Цвета аватаров по номеру аккаунта, как AV в старой версии
const _av = [
  [Color(0xFFFFB36B), Color(0xFFFF6B3D)],
  [Color(0xFF8FD3FF), Color(0xFF6B8BFF)],
  [Color(0xFF9EE3C3), Color(0xFF3DDC9A)],
  [Color(0xFFD7B0FF), Color(0xFF8B5CFF)],
];

Widget deskAv(String n, int i, {double size = 30}) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _av[i % _av.length])),
      child: Text(n.isEmpty ? '?' : n[0].toUpperCase(), style: TextStyle(color: const Color(0xFF111111), fontWeight: FontWeight.w800, fontSize: size * .43)),
    );

/// Аккаунты: вошедший в GitHub — первым.
(List<String>, int) deskAccounts(Store s) {
  var l = [...s.accounts];
  final gu = Gh.i.connected ? Gh.i.user!.login : null;
  if (gu != null) l = [gu, ...l.where((x) => x != gu)];
  if (l.isEmpty) l = ['somon101'];
  final cur = l.indexOf(s.account).clamp(0, l.length - 1);
  return (l, gu != null && !s.accounts.contains(s.account) ? 0 : cur);
}

String deskSrcText() {
  final d = Desk.i;
  return d.repo ? d.root : 'копия внутри программы';
}

class DeskAccount extends StatefulWidget {
  const DeskAccount({super.key, required this.go});
  final void Function(int page) go;
  @override
  State<DeskAccount> createState() => _DeskAccountState();
}

class _DeskAccountState extends State<DeskAccount> {
  final _link = LayerLink();
  OverlayEntry? _menu;
  bool _add = false;
  final _addCtl = TextEditingController();

  void _close() {
    _menu?.remove();
    _menu = null;
    _add = false;
    if (mounted) setState(() {});
  }

  void _open() {
    if (_menu != null) return _close();
    _menu = OverlayEntry(builder: (c) {
      final p = dp(c);
      final s = StoreScope.of(context);
      final (l, cur) = deskAccounts(s);
      Widget it(Widget lead, String t, VoidCallback on, {bool onDot = false, Color? color}) => InkWell(
            borderRadius: BorderRadius.circular(10),
            hoverColor: Colors.white.withValues(alpha: .05),
            onTap: on,
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(children: [
                lead,
                const SizedBox(width: 10),
                Expanded(child: Text(t, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: color ?? p.ink))),
                if (onDot) Container(width: 7, height: 7, decoration: BoxDecoration(color: p.ok, shape: BoxShape.circle)),
              ]),
            ),
          );
      Widget hr() => Container(height: 1, margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2), color: p.line);
      return Stack(children: [
        Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: _close)),
        CompositedTransformFollower(
          link: _link,
          targetAnchor: Alignment.bottomRight,
          followerAnchor: Alignment.topRight,
          offset: const Offset(0, 8),
          child: Material(
            color: p.card2,
            elevation: 20,
            shadowColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: p.line)),
            child: StatefulBuilder(builder: (c, set) {
              return Container(
                width: 290,
                padding: const EdgeInsets.all(6),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    hoverColor: Colors.white.withValues(alpha: .05),
                    onTap: () {
                      _close();
                      widget.go(6);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(children: [
                        deskAv(l[cur], cur, size: 40),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(l[cur], style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink)),
                            Text('Открыть профиль', style: TextStyle(fontSize: 12.5, color: p.mut)),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                  hr(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
                    child: Text('АККАУНТЫ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .66, color: p.mut)),
                  ),
                  for (var i = 0; i < l.length; i++)
                    it(deskAv(l[i], i, size: 26), l[i], () {
                      if (!s.accounts.contains(l[i])) s.addAccount(l[i]);
                      s.setAccount(l[i]);
                      _close();
                    }, onDot: i == cur),
                  if (_add)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Row(children: [
                        Expanded(
                          child: SizedBox(
                            height: 36,
                            child: TextField(
                              controller: _addCtl,
                              autofocus: true,
                              style: TextStyle(fontSize: 14, color: p.ink),
                              decoration: deskField(p, hint: 'Логин GitHub', r: 10).copyWith(contentPadding: const EdgeInsets.symmetric(horizontal: 10)),
                              onSubmitted: (v) {
                                if (v.trim().isNotEmpty) {
                                  s.addAccount(v.trim());
                                  s.setAccount(v.trim());
                                }
                                _addCtl.clear();
                                _close();
                              },
                            ),
                          ),
                        ),
                      ]),
                    )
                  else
                    it(Icon(Icons.add_rounded, size: 16, color: p.mut), 'Добавить аккаунт', () => set(() => _add = true)),
                  hr(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
                    child: Text('${deskSrcText()}${Desk.i.git ? ' · ветка ${Desk.i.branch}' : ''}', style: TextStyle(fontSize: 12, color: p.mut)),
                  ),
                  it(Icon(Icons.settings_outlined, size: 16, color: p.mut), 'Настройки', () {
                    _close();
                    widget.go(5);
                  }),
                  it(Icon(Icons.logout_rounded, size: 16, color: p.bad), 'Выйти', () {
                    _close();
                    if (Gh.i.connected) {
                      Gh.i.logout();
                      toast(context, 'Вы вышли из GitHub');
                    } else {
                      toast(context, 'Выход — скоро');
                    }
                  }, color: p.bad),
                ]),
              );
            }),
          ),
        ),
      ]);
    });
    Overlay.of(context).insert(_menu!);
    setState(() {});
  }

  @override
  void dispose() {
    _menu?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final s = StoreScope.of(context);
    return ListenableBuilder(
      listenable: Gh.i,
      builder: (context, _) {
        final (l, cur) = deskAccounts(s);
        return CompositedTransformTarget(
          link: _link,
          child: Material(
            color: p.card,
            shape: StadiumBorder(side: BorderSide(color: p.line)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              hoverColor: p.card2,
              onTap: _open,
              child: Container(
                height: 40,
                constraints: const BoxConstraints(maxWidth: 240),
                padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  deskAv(l[cur], cur),
                  const SizedBox(width: 9),
                  Flexible(child: Text(l[cur], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink))),
                  const SizedBox(width: 9),
                  AnimatedRotation(turns: _menu != null ? .5 : 0, duration: const Duration(milliseconds: 180), child: Icon(Icons.expand_more_rounded, size: 16, color: p.mut)),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Страница «Профиль»
class DeskProfilePage extends StatelessWidget {
  const DeskProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    final p = dp(context);
    final s = StoreScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([Gh.i, Desk.i]),
      builder: (context, _) {
        final (l, cur) = deskAccounts(s);
        final d = Desk.i;
        final lead = TextStyle(fontSize: 15, color: p.mut, height: 1.5);
        final b = TextStyle(fontWeight: FontWeight.w700, color: p.ink);
        return Column(children: [
          const DTop('Профиль', help: 'prof'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                deskAv(l[cur], cur, size: 84),
                const SizedBox(height: 14),
                Text(l[cur], style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: p.ink)),
                const SizedBox(height: 12),
                Text.rich(TextSpan(children: [
                  const TextSpan(text: 'Источник: '),
                  TextSpan(text: deskSrcText(), style: b),
                  if (d.git) ...[const TextSpan(text: ', ветка '), TextSpan(text: d.branch, style: b)],
                  const TextSpan(text: '.'),
                ]), style: lead),
                const SizedBox(height: 10),
                Text('Вход через GitHub и папка Студии: в «Настройках» (меню аккаунта справа вверху). Проекты аккаунта: в разделе «Проекты».', style: lead),
              ]),
            ),
          ),
        ]);
      },
    );
  }
}
