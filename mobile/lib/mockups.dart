// Макеты: список и экран макета (превью на весь экран, детали шторкой).
import 'dart:io' show Platform, File;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as pth;
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'data.dart';
import 'ui.dart';
import 'main.dart';

class MockupsPage extends StatelessWidget {
  const MockupsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = pal(context);
    final list = [...s.cat.mockups]..sort((a, b) => (s.statusOf(a) == 'run' ? 0 : 1).compareTo(s.statusOf(b) == 'run' ? 0 : 1));
    String vw(int n) => n == 1 ? '1 версия' : n < 5 ? '$n версии' : '$n версий';
    return Column(children: [
      const TopBar(title: 'Макеты'),
      Expanded(
        child: list.isEmpty
            ? Center(child: Text('Макетов пока нет', style: TextStyle(color: p.mut)))
            : ListView(padding: const EdgeInsets.only(top: 4, bottom: 16), children: [
                Group([
                  for (final m in list)
                    RowItem(
                      icon: Icons.web_outlined,
                      title: m.title,
                      sub: '${vw(m.versions.length)}${m.date.isEmpty ? '' : ' · ${m.date}'}',
                      trail: StatusChip(s.statusOf(m)),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MockupPage(m))),
                    ),
                ]),
              ]),
      ),
    ]);
  }
}

class MockupPage extends StatefulWidget {
  const MockupPage(this.m, {super.key});
  final Mockup m;
  @override
  State<MockupPage> createState() => _MockupPageState();
}

class _MockupPageState extends State<MockupPage> {
  int _v = 0;
  String _dev = 'ph';
  WebViewController? _web;
  bool _loading = true;

  static const widths = {'pc': 1440, 'tb': 820, 'ph': 0};

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      _web = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFF0B0B0D))
        ..setNavigationDelegate(NavigationDelegate(
          onPageStarted: (_) => setState(() => _loading = true),
          onPageFinished: (_) {
            _applyDevice();
            setState(() => _loading = false);
          },
        ));
      _load();
    }
  }

  /// ПК: HTML-файл макета лежит рядом с программой (data/flutter_assets) — открываем в браузере.
  Future<void> _openBrowser() async {
    final m = widget.m;
    final rel = 'assets/mockups/${m.id}/${m.versions.isEmpty ? 'index.html' : m.versions[_v].file}';
    Uri u;
    if (kIsWeb) {
      u = Uri.base.resolve('assets/$rel');
    } else {
      final f = File(pth.join(pth.dirname(Platform.resolvedExecutable), 'data', 'flutter_assets', rel));
      u = Uri.file(f.path);
    }
    if (!await launchUrl(u) && mounted) toast(context, 'Не удалось открыть: $rel');
  }

  void _load() => _web?.loadFlutterAsset('assets/mockups/${widget.m.id}/${widget.m.versions.isEmpty ? 'index.html' : widget.m.versions[_v].file}');

  /// ПК и планшет: страница считает, что экран шире, и WebView уменьшает её под телефон.
  void _applyDevice() {
    final w = widths[_dev]!;
    _web?.runJavaScript('''(function(){var m=document.querySelector('meta[name=viewport]');
      if(!m){m=document.createElement('meta');m.name='viewport';document.head.appendChild(m);}
      m.content=${w == 0 ? "'width=device-width,initial-scale=1'" : "'width=$w'"};})();''');
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreScope.of(context);
    final p = pal(context);
    final m = widget.m;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          SizedBox(
            height: 52,
            child: Row(children: [
              const SizedBox(width: 2),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20)),
              Expanded(child: Text(m.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
              StatusChip(s.statusOf(m)),
              const SizedBox(width: 14),
            ]),
          ),
          Expanded(
            child: Stack(children: [
              Positioned.fill(
                child: _web == null
                    ? Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.open_in_browser_rounded, size: 40, color: p.mut),
                          const SizedBox(height: 10),
                          Text('На компьютере макет открывается в браузере', style: TextStyle(color: p.mut)),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(backgroundColor: p.accent, foregroundColor: p.onAccent),
                            onPressed: _openBrowser,
                            icon: const Icon(Icons.open_in_new_rounded, size: 18),
                            label: const Text('Открыть в браузере'),
                          ),
                        ]),
                      )
                    : WebViewWidget(controller: _web!),
              ),
              if (_loading && _web != null) const Center(child: SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5))),
            ]),
          ),
          Container(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Row(children: [
              Expanded(
                child: Material(
                  color: p.card,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: p.line)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: m.versions.length < 2 ? null : _versions,
                    child: SizedBox(
                      height: 38,
                      child: Row(children: [
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(m.versions.isEmpty ? 'Версия' : m.versions[_v].name,
                                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5))),
                        Text('${_v + 1}/${m.versions.length}', style: TextStyle(color: p.mut, fontSize: 12)),
                        Icon(Icons.expand_more_rounded, color: p.mut, size: 20),
                        const SizedBox(width: 4),
                      ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Seg<String>(
                items: const {'pc': Icon(Icons.desktop_windows_outlined), 'tb': Icon(Icons.tablet_outlined), 'ph': Icon(Icons.smartphone_outlined)},
                value: _dev,
                onChanged: (d) {
                  setState(() => _dev = d);
                  _applyDevice();
                },
              ),
              const SizedBox(width: 8),
              Material(
                color: p.card,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: p.line)),
                child: InkWell(borderRadius: BorderRadius.circular(12), onTap: _info, child: const SizedBox(width: 38, height: 38, child: Icon(Icons.info_outline_rounded, size: 20))),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  void _versions() {
    final m = widget.m;
    sheet(context, (ctx) {
      final p = pal(ctx);
      return ListView(shrinkWrap: true, padding: const EdgeInsets.only(bottom: 16), children: [
        const SheetTitle('Версии'),
        for (var i = 0; i < m.versions.length; i++)
          RowItem(
            lead: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(10)),
                child: Text('${m.versions.length - i}', style: TextStyle(color: p.mut, fontWeight: FontWeight.w600))),
            title: m.versions[i].name,
            sub: i == 0 ? 'последняя' : 'раньше',
            trail: i == _v ? Icon(Icons.check_rounded, color: p.ok) : null,
            onTap: () {
              Navigator.pop(ctx);
              setState(() => _v = i);
              _load();
            },
          ),
      ]);
    });
  }

  void _info() {
    final m = widget.m;
    final note = TextEditingController(text: StoreScope.read(context).notes[m.id] ?? '');
    sheet(context, full: true, (ctx) => StatefulBuilder(builder: (ctx, set) {
          final s = StoreScope.of(ctx);
          final p = pal(ctx);
          return ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 20), children: [
            Text(m.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(m.about, style: TextStyle(color: p.mut, fontSize: 13.5, height: 1.45)),
            const Label('Статус', pad: EdgeInsets.fromLTRB(0, 16, 0, 6)),
            Row(children: [
              for (final st in ['run', 'ok', 'no'])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: GestureDetector(
                      onTap: () {
                        haptic();
                        s.setStatus(m, st);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: s.statusOf(m) == st ? statusColor(p, st).withValues(alpha: .14) : Colors.transparent,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: s.statusOf(m) == st ? Colors.transparent : p.line),
                        ),
                        child: Text(statusName[st]!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: s.statusOf(m) == st ? statusColor(p, st) : p.mut)),
                      ),
                    ),
                  ),
                ),
            ]),
            const Label('Заметка для агента', pad: EdgeInsets.fromLTRB(0, 16, 0, 6)),
            TextField(
              controller: note,
              minLines: 2,
              maxLines: 5,
              onChanged: (v) => s.setNote(m, v),
              decoration: InputDecoration(
                hintText: 'Что поправить — агент прочитает вместе с макетом',
                hintStyle: TextStyle(color: p.mut, fontSize: 13.5),
                filled: true,
                fillColor: p.bg,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.line)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.line)),
              ),
            ),
            const Label('Файлы', pad: EdgeInsets.fromLTRB(0, 16, 0, 6)),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(12)),
              child: Text('mockups/${m.id}/ · index.html · info.json${m.versions.length > 1 ? ' · versions/' : ''}', style: mono.copyWith(color: p.mut)),
            ),
            const SizedBox(height: 10),
            RowItem(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'Обсудить в чате',
              onTap: () {
                Navigator.pop(ctx);
                Nav.toChat(context, 'Макет «${m.title}»: ${note.text}');
              },
            ),
          ]);
        }));
  }
}
