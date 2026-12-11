// Живой HTML-макет внутри окна ПК-версии (WebView2 на Windows).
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
      .replaceAllMapped(RegExp(r'<link([^>]*fonts\.googleapis\.com[^>]*)>'), (m) => m.group(1)!.contains('rel="stylesheet"') ? '<link${m.group(1)} media="print" onload="this.media=\'all\'">' : m.group(0)!);
  final tag = '<base href="$base">';
  final head = RegExp(r'<head[^>]*>', caseSensitive: false).firstMatch(h);
  h = head != null ? h.replaceRange(head.end, head.end, tag) : '$tag$h';
  return h;
}

const _repoHost = 'studio.repo', _pageHost = 'studio.page';

class MockWeb extends StatefulWidget {
  /// [root] — папка репозитория, [rel] — путь файла от корня (mockups/id/index.html)
  const MockWeb({super.key, required this.root, required this.rel, this.interactive = true});
  final String root, rel;
  final bool interactive;
  @override
  State<MockWeb> createState() => _MockWebState();
}

class _MockWebState extends State<MockWeb> {
  WebviewController? _c;
  bool _ready = false;
  String _err = '';
  static int _n = 0;
  static Directory? _tmp;

  bool get _supported => !kIsWeb && Platform.isWindows;

  @override
  void initState() {
    super.initState();
    if (_supported) _init();
  }

  @override
  void didUpdateWidget(MockWeb old) {
    super.didUpdateWidget(old);
    if (old.rel != widget.rel || old.root != widget.root) _load();
  }

  Future<void> _init() async {
    try {
      final c = WebviewController();
      await c.initialize();
      if (!mounted) {
        c.dispose();
        return;
      }
      await c.setBackgroundColor(Colors.transparent);
      await c.setPopupWindowPolicy(WebviewPopupWindowPolicy.deny);
      await c.addVirtualHostNameMapping(_repoHost, widget.root, WebviewHostResourceAccessKind.allow);
      _tmp ??= Directory(pth.join(Directory.systemTemp.path, 'studio-mockups'))..createSync(recursive: true);
      await c.addVirtualHostNameMapping(_pageHost, _tmp!.path, WebviewHostResourceAccessKind.allow);
      _c = c;
      await _load();
      if (mounted) setState(() => _ready = true);
    } catch (e) {
      if (mounted) setState(() => _err = 'Нужен Microsoft Edge WebView2: $e');
    }
  }

  Future<void> _load() async {
    final c = _c;
    if (c == null) return;
    final f = File(pth.join(widget.root, widget.rel));
    if (!f.existsSync()) return;
    final relUrl = widget.rel.replaceAll('\\', '/').split('/').map(Uri.encodeComponent).join('/');
    final dirUrl = relUrl.contains('/') ? relUrl.substring(0, relUrl.lastIndexOf('/') + 1) : '';
    final name = 'm${_n++}.html';
    File(pth.join(_tmp!.path, name)).writeAsStringSync(softHtml(f.readAsStringSync(), 'https://$_repoHost/$dirUrl'));
    await c.loadUrl('https://$_pageHost/$name');
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = pal(context);
    if (!_supported) {
      return Container(
        color: p.bg,
        alignment: Alignment.center,
        child: Text('Живой макет — в программе для Windows', style: TextStyle(color: p.mut, fontSize: 13)),
      );
    }
    if (_err.isNotEmpty) return Center(child: Padding(padding: const EdgeInsets.all(16), child: Text(_err, style: TextStyle(color: p.mut, fontSize: 13))));
    if (!_ready || _c == null) return const SizedBox.expand();
    final w = Webview(_c!);
    return widget.interactive ? w : IgnorePointer(child: w);
  }
}
