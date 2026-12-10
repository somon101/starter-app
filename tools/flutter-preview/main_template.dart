// Сгенерировано: node tools/build-flutter.js. Руками не менять.
// Приложение-превью Студии: одно Flutter-приложение, много окон (по окну на карточку).
import 'dart:js_interop';
import 'dart:ui' show FlutterView;
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'tokens.dart';
/*IMPORTS*/

typedef VariantBuilder = Widget Function(BuildContext context);

final Map<String, List<VariantBuilder>> variants = {
/*REGISTRY*/
};

void main() => runWidget(const _MultiView());

class _MultiView extends StatefulWidget {
  const _MultiView();
  @override
  State<_MultiView> createState() => _MultiViewState();
}

class _MultiViewState extends State<_MultiView> with WidgetsBindingObserver {
  Map<int, Widget> _views = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _update();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _update();

  void _update() {
    final next = <int, Widget>{};
    for (final FlutterView v in WidgetsBinding.instance.platformDispatcher.views) {
      next[v.viewId] = _views[v.viewId] ?? View(view: v, child: _Preview(viewId: v.viewId));
    }
    setState(() => _views = next);
  }

  @override
  Widget build(BuildContext context) => ViewCollection(views: _views.values.toList(growable: false));
}

class _Preview extends StatelessWidget {
  const _Preview({required this.viewId});
  final int viewId;

  @override
  Widget build(BuildContext context) {
    final raw = ui_web.views.getInitialData(viewId).dartify();
    final data = raw is Map ? raw : const {};
    final id = '${data['c'] ?? ''}';
    final index = int.tryParse('${data['v'] ?? 0}') ?? 0;
    final light = data['theme'] == 'light';
    final list = variants[id];
    final phone = data['phone'] == true;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: studioTheme(light ? Brightness.light : Brightness.dark),
      home: Scaffold(
        body: phone && list != null && index < list.length
            ? Builder(builder: list[index])
            : Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: list == null || index >= list.length
                ? Text('Нет превью: $id #$index', style: TextStyle(color: (light ? Pal.light : Pal.dark).mut))
                : Builder(builder: list[index]),
          ),
        ),
      ),
    );
  }
}
