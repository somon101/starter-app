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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cat = await Catalog.load();
  final store = await Store.open(cat);
  runApp(StoreScope(store: store, child: const StudioApp()));
}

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
    return MaterialApp(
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
    final disc = s.cat.mockups.where((m) => s.statusOf(m) == 'run').length;
    return ValueListenableBuilder<int>(
      valueListenable: Nav.tab,
      builder: (context, tab, _) => PopScope(
        canPop: tab == 0,
        onPopInvokedWithResult: (did, _) {
          if (!did) Nav.tab.value = 0;
        },
        child: Scaffold(
          body: IndexedStack(index: tab, children: const [ChatPage(), LibraryPage(), MockupsPage(), ProjectsPage(), RulesPage()]),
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
          Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700))),
          ...actions,
          if (avatar)
            IconButton(onPressed: () => accountSheet(context), icon: Avatar(s.account)),
          const SizedBox(width: 6),
        ]),
      ),
    );
  }
}
