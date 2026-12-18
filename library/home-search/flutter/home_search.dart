// Строка поиска таблеткой. Нужен tokens.dart и icons.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

class FtSearch extends StatefulWidget {
  const FtSearch({super.key, this.text = '', this.onChanged});
  final String text;
  final ValueChanged<String>? onChanged;

  @override
  State<FtSearch> createState() => _FtSearchState();
}

class _FtSearchState extends State<FtSearch> {
  late final TextEditingController _c = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: p.hmCard, borderRadius: BorderRadius.circular(Radii.pill)),
      child: Row(children: [
        SIcon(SIcons.search, size: 20, color: p.mut),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _c,
            onChanged: widget.onChanged,
            cursorColor: p.ink,
            style: TextStyle(fontSize: 14, color: p.ink),
            decoration: InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              hintText: 'Поиск операций',
              hintStyle: TextStyle(fontSize: 14, color: p.mut),
            ),
          ),
        ),
      ]),
    );
  }
}
