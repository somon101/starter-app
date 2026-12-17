// Шапка экрана с поиском: название, кружок «Поиск» и «+ Слово»; поиск открывает поле под шапкой.
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

class HeaderSearch extends StatefulWidget {
  const HeaderSearch(this.title, {super.key, this.add, this.onAdd, this.onQuery, this.open = false, this.hint = 'Найти'});
  final String title;
  final String? add; // слово для «+ Слово», null — без кнопки
  final VoidCallback? onAdd;
  final ValueChanged<String>? onQuery; // текст поиска; '' — поиск закрыт
  final bool open;
  final String hint;

  @override
  State<HeaderSearch> createState() => _HeaderSearchState();
}

class _HeaderSearchState extends State<HeaderSearch> {
  late bool open = widget.open;
  final c = TextEditingController();
  final focus = FocusNode();

  @override
  void dispose() {
    c.dispose();
    focus.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => open = !open);
    if (open) {
      focus.requestFocus();
    } else {
      c.clear();
      widget.onQuery?.call('');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Top(widget.title,
          big: true,
          right: Row(mainAxisSize: MainAxisSize.min, children: [
            Tooltip(
              message: open ? 'Закрыть поиск' : 'Поиск',
              child: GestureDetector(
                onTap: _toggle,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: p.card, border: Border.all(color: p.line)),
                  child: SIcon(open ? SIcons.close : SIcons.search, size: 20, color: p.ink),
                ),
              ),
            ),
            if (widget.add != null) ...[const SizedBox(width: Space.sm), AddBtn(widget.add!, widget.onAdd ?? () {})],
          ])),
      if (open)
        Padding(
          padding: const EdgeInsets.only(top: Space.sm),
          child: TextField(
            controller: c,
            focusNode: focus,
            onChanged: widget.onQuery,
            // как поле Студии (field), только без подписи
            style: TextStyle(color: p.ink, fontSize: 16),
            cursorColor: p.ink,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: TextStyle(color: p.mut),
              filled: true,
              fillColor: p.card2,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.item), borderSide: BorderSide(color: p.line)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.item), borderSide: BorderSide(color: p.accent)),
            ),
          ),
        ),
    ]);
  }
}
