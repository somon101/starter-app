// Живой HTML внутри окна ПК-версии (WebView2 на Windows): макеты и HTML-превью компонентов.
//
// Встроенный браузер — дорогая вещь: каждый занимает отдельные процессы Edge и рисует кадры, даже
// когда его не видно. Поэтому (правило «Код программы Студии», п. 8):
// - браузеры создаются по одному, в очереди, а не все сразу (WebPool);
// - один готовый браузер всегда ждёт заранее: макет открывается без задержки на запуск;
// - браузер в карточке создаётся, только когда карточка показалась на экране;
// - браузеры невидимых разделов засыпают (suspend) и просыпаются при возврате.
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as pth;
import 'package:webview_windows/webview_windows.dart';
import '../ui.dart';

/// Макеты тянут шрифты с fonts.googleapis.com, а обычная `<link rel=stylesheet>` блокирует отрисовку:
/// если Google недоступен, страница пустая. Делаем шрифты фоновыми и добавляем `<base>`, чтобы
/// картинки и соседние файлы макета брались из папки репозитория.
String softHtml(String html, String base) {
  var h = html
      .replaceAll(RegExp(r'<link rel="preconnect"[^>]*fonts\.g[^>]*>'), '')
      .replaceAllMapped(RegExp(r'<link([^>]*fonts\.googleapis\.com[^>]*)>'), (m) => m.group(1)!.contains('rel="stylesheet"') && !m.group(1)!.contains('media=') ? '<link${m.group(1)} media="print" onload="this.media=\'all\'">' : m.group(0)!);
  final tag = '<base href="$base">';
  final head = RegExp(r'<head[^>]*>', caseSensitive: false).firstMatch(h);
  h = head != null ? h.replaceRange(head.end, head.end, tag) : '$tag$h';
  return h;
}

const _repoHost = 'studio.repo', _pageHost = 'studio.page';

/// Очередь и запас встроенных браузеров.
class WebPool {
  static bool get ok => !kIsWeb && Platform.isWindows;
  static Future<void> _q = Future.value();
  static final _free = <WebviewController>[];
  static bool _warming = false;
  static final _mapped = Expando<String>('root');
  static Directory? _tmp;

  static Directory get tmp => _tmp ??= Directory(pth.join(Directory.systemTemp.path, 'studio-mockups'))..createSync(recursive: true);

  /// Создание браузера — по одному: десяток сразу подвешивает программу.
  static Future<WebviewController> _create() {
    final done = Completer<WebviewController>();
    _q = _q.then((_) async {
      try {
        final c = WebviewController();
        await c.initialize();
        await c.setBackgroundColor(Colors.transparent);
        await c.setPopupWindowPolicy(WebviewPopupWindowPolicy.deny);
        await c.addVirtualHostNameMapping(_pageHost, tmp.path, WebviewHostResourceAccessKind.allow);
        done.complete(c);
      } catch (e, s) {
        done.completeError(e, s);
      }
    });
    return done.future;
  }

  /// Готовый браузер: из запаса (мгновенно) или новый. Запас сразу пополняется в фоне.
  static Future<WebviewController> take() async {
    WebviewController c;
    if (_free.isNotEmpty) {
      c = _free.removeLast();
      try {
        await c.resume();
      } catch (_) {}
    } else {
      c = await _create();
    }
    warm();
    return c;
  }

  /// Вернуть браузер: он очищается и засыпает до следующего раза (держим не больше двух).
  static Future<void> give(WebviewController c) async {
    try {
      await c.loadUrl('about:blank');
      await c.suspend();
    } catch (_) {
      unawaited(c.dispose());
      return;
    }
    if (_free.length < 2) {
      _free.add(c);
    } else {
      unawaited(c.dispose());
    }
  }

  /// Держать один браузер готовым заранее.
  static void warm() {
    if (!ok || _free.isNotEmpty || _warming) return;
    _warming = true;
    _create().then((c) async {
      try {
        await c.suspend();
      } catch (_) {}
      _free.add(c);
    }).catchError((_) {}).whenComplete(() => _warming = false);
  }

  /// Папка репозитория видна браузеру как https://studio.repo/…
  static Future<void> mapRepo(WebviewController c, String root) async {
    if (_mapped[c] == root) return;
    if (_mapped[c] != null) {
      try {
        await c.removeVirtualHostNameMapping(_repoHost);
      } catch (_) {}
    }
    await c.addVirtualHostNameMapping(_repoHost, root, WebviewHostResourceAccessKind.allow);
    _mapped[c] = root;
  }
}

/// Общее для живых браузеров: появляется на экране — создаётся, раздел скрыт — засыпает.
mixin LiveWeb<T extends StatefulWidget> on State<T> {
  WebviewController? web;
  bool webReady = false;
  String webErr = '';
  bool _awake = true, _asked = false, _shown = true;
  ScrollPosition? _pos;

  /// true — браузер нужен сразу (окно макета), false — когда карточка покажется на экране.
  bool get eager => false;

  /// Загрузить содержимое в готовый браузер.
  Future<void> fill(WebviewController c);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!WebPool.ok) return;
    _awake = TickerMode.of(context);
    _sleep();
    final pos = Scrollable.maybeOf(context)?.position;
    if (pos != _pos) {
      _pos?.removeListener(_check);
      _pos = pos;
      _pos?.addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  bool _onScreen() {
    if (!mounted || !TickerMode.of(context)) return false;
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return false;
    final r = ro.localToGlobal(Offset.zero) & ro.size;
    return r.overlaps((Offset.zero & MediaQuery.sizeOf(context)).inflate(400));
  }

  /// Спит, если раздел скрыт или карточка ушла за край экрана; просыпается, когда снова видна.
  void _sleep() {
    final c = web;
    final want = _awake && _shown;
    if (c == null || want == _was) return;
    _was = want;
    (want ? c.resume() : c.suspend()).catchError((_) {});
  }

  bool _was = true;

  void _check() {
    if (!WebPool.ok || !mounted) return;
    final vis = eager || _onScreen();
    if (_asked) {
      if (!eager && vis != _shown) {
        _shown = vis;
        _sleep();
      }
      return;
    }
    if (!vis) return;
    _asked = true;
    _start();
  }

  Future<void> _start() async {
    try {
      final c = await WebPool.take();
      if (!mounted) {
        unawaited(WebPool.give(c));
        return;
      }
      web = c;
      await fill(c);
      _was = true;
      _sleep();
      if (mounted) setState(() => webReady = true);
    } catch (e) {
      if (mounted) setState(() => webErr = 'Нужен Microsoft Edge WebView2: $e');
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_check);
    final c = web;
    web = null;
    if (c != null) unawaited(WebPool.give(c));
    super.dispose();
  }
}

class MockWeb extends StatefulWidget {
  /// [root] — папка репозитория, [rel] — путь файла от корня (mockups/id/index.html)
  const MockWeb({super.key, required this.root, required this.rel, this.interactive = true});
  final String root, rel;
  final bool interactive;
  @override
  State<MockWeb> createState() => _MockWebState();
}

class _MockWebState extends State<MockWeb> with LiveWeb<MockWeb> {
  static int _n = 0;

  @override
  bool get eager => widget.interactive;

  @override
  void didUpdateWidget(MockWeb old) {
    super.didUpdateWidget(old);
    final c = web;
    if (c != null && (old.rel != widget.rel || old.root != widget.root)) fill(c);
  }

  @override
  Future<void> fill(WebviewController c) async {
    await WebPool.mapRepo(c, widget.root);
    final f = File(pth.join(widget.root, widget.rel));
    if (!f.existsSync()) return;
    final relUrl = widget.rel.replaceAll('\\', '/').split('/').map(Uri.encodeComponent).join('/');
    final dirUrl = relUrl.contains('/') ? relUrl.substring(0, relUrl.lastIndexOf('/') + 1) : '';
    final name = 'm${_n++ % 50}.html';
    File(pth.join(WebPool.tmp.path, name)).writeAsStringSync(softHtml(f.readAsStringSync(), 'https://$_repoHost/$dirUrl'));
    await c.loadUrl('https://$_pageHost/$name');
  }

  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    if (!WebPool.ok) {
      return Container(
        color: p.bg,
        alignment: Alignment.center,
        child: Text('Живой макет — в программе для Windows', style: TextStyle(color: p.mut, fontSize: 13)),
      );
    }
    if (webErr.isNotEmpty) return Center(child: Padding(padding: const EdgeInsets.all(16), child: Text(webErr, style: TextStyle(color: p.mut, fontSize: 13))));
    if (!webReady || web == null) return const SizedBox.expand();
    final w = Webview(web!);
    return widget.interactive ? w : IgnorePointer(child: w);
  }
}
