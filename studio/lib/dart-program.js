// Собирает один Dart-файл для DartPad. Работает и в Node (require), и в окне Студии (window.dartProgram).
(function (root) {
// ---------- сборка одного Dart-файла для DartPad ----------
// Берёт tokens.dart + Dart-файлы компонента и всех, кого он использует (uses), и выражение варианта.
function dartProgram(cat, comp, expr, theme) {
  const seen = new Set();
  const parts = [cat.tokens.colorsDart || cat.tokens.dart, cat.tokens.sizesDart || ''];
  const add = (id) => {
    if (seen.has(id)) return;
    seen.add(id);
    const c = cat.components.find((x) => x.id === id);
    if (!c) return;
    (c.uses || []).forEach(add);
    if (c.flutter && c.flutter.code) parts.push(c.flutter.code);
  };
  add(comp.id);
  const imports = new Set();
  const body = parts
    .map((p) => p.split('\n').filter((l) => {
      if (/^import\s/.test(l)) { if (!/tokens\.dart|^import\s+'(?!package:|dart:)/.test(l)) imports.add(l.trim()); return false; }
      return true;
    }).join('\n'))
    .join('\n\n');
  imports.add("import 'package:flutter/material.dart';");
  const b = theme === 'light' ? 'Brightness.light' : 'Brightness.dark';
  return `${[...imports].sort().join('\n')}

// Превью Студии: ${comp.title}
void main() => runApp(const _StudioPreview());

class _StudioPreview extends StatelessWidget {
  const _StudioPreview();
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: studioTheme(${b}),
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Builder(builder: (context) =>
                ${expr.trim()}
              ),
            ),
          ),
        ),
      );
}

/// Для живых примеров: хранит одно значение.
class Live<T> extends StatefulWidget {
  const Live(this.initial, this.builder, {super.key});
  final T initial;
  final Widget Function(T value, void Function(T) set) builder;
  @override
  State<Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<Live<T>> {
  late T v = widget.initial;
  @override
  Widget build(BuildContext context) => widget.builder(v, (x) => setState(() => v = x));
}

${body}
`;
}


  if (typeof module !== 'undefined' && module.exports) module.exports = { dartProgram };
  else root.dartProgram = dartProgram;
})(typeof window !== 'undefined' ? window : globalThis);
