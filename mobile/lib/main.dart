// Студия для телефона: нативное Flutter-приложение из компонентов library/.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'ui.dart';
import 'gen/tokens.dart';
import 'chat.dart';
import 'library_page.dart';
import 'mockups.dart';
import 'other.dart';
import 'desk/repo.dart';
import 'desk/mockups_page.dart';
import 'desk/rules_page.dart';
import 'desk/projects_page.dart';
import 'desk/settings_page.dart';
import 'desk/account.dart';
import 'desk/github.dart';
import 'desk/web_view.dart';
import 'desk/library_page.dart';
import 'desk/chat_page.dart';
import 'desk/kit.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cat = await Catalog.load();
  final store = await Store.open(cat);
  if (isDesk) {
    await Desk.i.init(cat);
    Gh.i.init();
    WebPool.warm(); // один встроенный браузер готовится заранее: макет откроется без ожидания
  }
  runApp(StoreScope(store: store, child: const StudioApp()));
}

/// Программа для ПК (Windows/macOS/Linux): разделы как в старой версии и работа с папкой репозитория.
final deskNav = GlobalKey<NavigatorState>();
final isDesk = !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

/// Куда переключаться и что передать в чат из других разделов.
class Nav {
  static final tab = ValueNotifier<int>(0);
  static final chatDraft = ValueNotifier<String?>(null);
  static void toChat(BuildContext c, String draft) {
    chatDraft.value = draft;
    Navigator.of(c).popUntil((r) => r.isFirst);
    tab.value = 0;
  }
}

class StudioApp extends StatelessWidget {
  const StudioApp({super.key});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final b = s.light ? Brightness.light : Brightness.dark;
    final t = studioTheme(b);
    final p = t.extension<Pal>()!;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: s.light ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: p.bg,
      systemNavigationBarIconBrightness: s.light ? Brightness.dark : Brightness.light,
    ));
    if (isDesk) {
      Desk.i.nav = deskNav;
      Desk.i.onAuto = (n) {
        final c = deskNav.currentContext;
        if (c != null) toast(c, 'Обновлено автоматически: $n');
      };
      Desk.i.onStash = () {
        final c = deskNav.currentContext;
        if (c != null) toast(c, 'Ваши правки не легли поверх обновления. Они целы: git stash, «Студия: до обновления»');
      };
      Gh.i.onSynced = (np, nf) {
        final c = deskNav.currentContext;
        if (c != null) toast(c, 'Проекты обновлены сами: $np (файлов: $nf)');
      };
    }
    return MaterialApp(
      navigatorKey: deskNav,
      title: 'Студия',
      debugShowCheckedModeBanner: false,
      theme: t.copyWith(
        splashFactory: InkSparkle.splashFactory,
        dividerColor: p.line,
        textSelectionTheme: TextSelectionThemeData(cursorColor: p.ink, selectionColor: p.info.withValues(alpha: .35), selectionHandleColor: p.ink),
        pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: PredictiveBackPageTransitionsBuilder()}),
        popupMenuTheme: PopupMenuThemeData(
          color: p.card2,
          elevation: 12,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: p.line)),
        ),
        dialogTheme: DialogThemeData(backgroundColor: p.card, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))),
      ),
      home: const Shell(),
    );
  }
}

class Shell extends StatelessWidget {
  const Shell({super.key});
  static const tabs = [
    (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Чат'),
    (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Компоненты'),
    (Icons.web_outlined, Icons.web_rounded, 'Макеты'),
    (Icons.folder_outlined, Icons.folder_rounded, 'Проекты'),
    (Icons.shield_outlined, Icons.shield_rounded, 'Правила'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    final s = StoreScope.of(context);
    final discCat = s.cat.mockups.where((m) => s.statusOf(m) == 'run').length;
    final disc = discCat;
    const pages = [ChatPage(), LibraryPage(), MockupsPage(), ProjectsPage(), RulesPage()];
    void go(int i) {
      Nav.tab.value = i;
      // список проектов обновляется сам, пока открыты «Проекты» или «Настройки»
      Gh.i.autoRefresh = i == 3 || i == 5;
    }

    final deskPages = [
      DeskChatPage(goLib: (pg) {
        LibNav.page.value = pg;
        go(1);
      }),
      const DeskLibraryPage(),
      const DeskMockupsPage(),
      DeskProjectsPage(
        cat: s.cat,
        goSettings: () => go(5),
        goLib: (pg) {
          LibNav.page.value = pg;
          go(1);
        },
      ),
      const DeskRulesPage(),
      const DeskSettingsPage(),
      const DeskProfilePage(),
    ];
    if (isWide(context)) {
      // на ПК «Обсуждаем» считается по папке репозитория, как в самом разделе «Макеты»
      return ListenableBuilder(
        listenable: Listenable.merge([Nav.tab, Desk.i, HeadNav.slots]),
        builder: (context, _) {
          final tab = Nav.tab.value;
          final disc = isDesk ? Desk.i.mockups.where((m) => m.status == 'run').length : discCat;
          return Scaffold(
            body: Column(children: [
              Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
                child: Row(children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: isDesk && tab == 1
                          ? ListenableBuilder(
                              listenable: Listenable.merge([Desk.i, LibNav.page]),
                              builder: (context, _) => Desk.i.repo
                                  ? Material(
                                      color: LibNav.page.value == 'new' ? p.card2 : p.accent,
                                      borderRadius: BorderRadius.circular(11),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(11),
                                        onTap: () => LibNav.go('new'),
                                        child: Container(
                                          height: 38,
                                          padding: const EdgeInsets.fromLTRB(12, 0, 15, 0),
                                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                                            Icon(Icons.add_rounded, size: 16, color: LibNav.page.value == 'new' ? p.ink : p.onAccent),
                                            const SizedBox(width: 8),
                                            Text('Новый компонент', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: LibNav.page.value == 'new' ? p.ink : p.onAccent)),
                                          ]),
                                        ),
                                      ),
                                    )
                                  : const SizedBox(),
                            )
                          : isDesk && HeadNav.slots.value[tab] != null
                              ? HeadCrumbs(HeadNav.slots.value[tab]!)
                              : const SizedBox(),
                    ),
                  ),
                  for (var i = 0; i < tabs.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Material(
                        color: i == tab ? p.card2 : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => go(i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                            child: Row(children: [
                              Icon(i == tab ? tabs[i].$2 : tabs[i].$1, size: 18, color: i == tab ? p.ink : p.mut),
                              const SizedBox(width: 7),
                              Text(tabs[i].$3, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: i == tab ? p.ink : p.mut)),
                              if (i == 2 && disc > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  constraints: const BoxConstraints(minWidth: 18),
                                  height: 18,
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(color: p.run.withValues(alpha: .18), borderRadius: BorderRadius.circular(9)),
                                  child: Text('$disc', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: p.run)),
                                ),
                              ],
                            ]),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: isDesk
                          ? Row(mainAxisSize: MainAxisSize.min, children: [
                              _Refresh(slot: HeadNav.slots.value[tab]),
                              const SizedBox(width: 8),
                              DeskAccount(go: go),
                            ])
                          : Material(
                              color: p.card,
                              shape: StadiumBorder(side: BorderSide(color: p.line)),
                              child: InkWell(
                                customBorder: const StadiumBorder(),
                                onTap: () => accountSheet(context),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
                                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                                    Avatar(s.account, size: 30),
                                    const SizedBox(width: 9),
                                    Text(s.account, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    Icon(Icons.expand_more_rounded, color: p.mut, size: 20),
                                  ]),
                                ),
                              ),
                            ),
                    ),
                  ),
                ]),
              ),
              Expanded(child: Padding(padding: EdgeInsets.symmetric(horizontal: isDesk ? 0 : 16), child: isDesk ? LazyTabs(index: tab, children: deskPages) : IndexedStack(index: tab, children: pages))),
            ]),
          );
        },
      );
    }
    return ValueListenableBuilder<int>(
      valueListenable: Nav.tab,
      builder: (context, tab, _) => PopScope(
        canPop: tab == 0,
        onPopInvokedWithResult: (did, _) {
          if (!did) Nav.tab.value = 0;
        },
        child: Scaffold(
          body: IndexedStack(index: tab, children: pages),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(color: p.bg, border: Border(top: BorderSide(color: p.line))),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 62,
                child: Row(children: [
                  for (var i = 0; i < tabs.length; i++)
                    Expanded(
                      child: InkResponse(
                        onTap: () {
                          haptic();
                          Nav.tab.value = i;
                        },
                        radius: 40,
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Stack(clipBehavior: Clip.none, children: [
                            AnimatedContainer(
                              duration: Motion.normal,
                              width: 54,
                              height: 28,
                              decoration: BoxDecoration(color: i == tab ? p.card2 : Colors.transparent, borderRadius: BorderRadius.circular(14)),
                              child: Icon(i == tab ? tabs[i].$2 : tabs[i].$1, size: 21, color: i == tab ? p.ink : p.mut),
                            ),
                            if (i == 2 && disc > 0)
                              Positioned(
                                right: 6,
                                top: -3,
                                child: Container(
                                  constraints: const BoxConstraints(minWidth: 15),
                                  height: 15,
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(color: p.run, borderRadius: BorderRadius.circular(8)),
                                  child: Text('$disc', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Color(0xFF111111))),
                                ),
                              ),
                          ]),
                          const SizedBox(height: 3),
                          Text(tabs[i].$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 10.5, fontWeight: i == tab ? FontWeight.w600 : FontWeight.w500, color: i == tab ? p.ink : p.mut)),
                        ]),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Шапка раздела: заголовок, действия справа, аватар.
class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.title, this.actions = const [], this.avatar = true});
  final String title;
  final List<Widget> actions;
  final bool avatar;
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 52,
        child: Row(children: [
          const SizedBox(width: 18),
          Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: isWide(context) ? 24 : 19, fontWeight: FontWeight.w700))),
          ...actions,
          if (avatar && !isWide(context)) IconButton(onPressed: () => accountSheet(context), icon: Avatar(s.account)),
          const SizedBox(width: 6),
        ]),
      ),
    );
  }
}

/// Разделы ПК: раздел строится при первом открытии (а не все при запуске) и остаётся в памяти,
/// чтобы возврат был мгновенным. Скрытые разделы «спят»: анимации и встроенные браузеры в них стоят.
class LazyTabs extends StatefulWidget {
  const LazyTabs({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;
  @override
  State<LazyTabs> createState() => _LazyTabsState();
}

class _LazyTabsState extends State<LazyTabs> {
  final _seen = <int>{};
  @override
  Widget build(BuildContext context) {
    _seen.add(widget.index);
    return IndexedStack(index: widget.index, children: [
      for (var i = 0; i < widget.children.length; i++) TickerMode(enabled: i == widget.index, child: _seen.contains(i) ? widget.children[i] : const SizedBox.shrink()),
    ]);
  }
}

/// «Обновить» в шапке: одна кнопка на все разделы. Экран может дать своё действие (проект перечитывается),
/// иначе проверяются обновления Студии и список проектов.
class _Refresh extends StatefulWidget {
  const _Refresh({this.slot});
  final HeadSlot? slot;
  @override
  State<_Refresh> createState() => _RefreshState();
}

class _RefreshState extends State<_Refresh> with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _busy = false;

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy) return;
    setState(() => _busy = true);
    _spin.repeat();
    try {
      final own = widget.slot?.onRefresh;
      await Future.wait([
        if (own != null) own(),
        if (Desk.i.git) Desk.i.check(),
        if (Gh.i.connected) Gh.i.load(force: true),
      ]);
    } finally {
      _spin.stop();
      _spin.reset();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
        turns: _spin,
        child: DIcb(Icons.refresh_rounded, big: true, tip: widget.slot?.refreshTip ?? 'Обновить: Студия и проекты с GitHub', onTap: _go),
      );
}
