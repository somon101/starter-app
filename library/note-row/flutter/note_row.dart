// Строка заметки: название, начало текста, дата; закрытая — с замком; справа может быть картинка.
import 'package:flutter/material.dart';
import 'tokens.dart';
import 'icons.dart';

class NoteRow extends StatefulWidget {
  const NoteRow(this.title, {super.key, this.text, this.date, this.locked = false, this.image, this.onTap});
  final String title;
  final String? text; // начало текста, серым
  final String? date;
  final bool locked; // закрытая: вместо названия «Заметка закрыта», текст спрятан
  final Widget? image; // картинка справа 48×48 (фото или надпись)
  final VoidCallback? onTap;

  @override
  State<NoteRow> createState() => _NoteRowState();
}

class _NoteRowState extends State<NoteRow> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    final p = context.pal, w = widget;
    return GestureDetector(
      onTap: w.onTap,
      onTapDown: (_) => setState(() => down = true),
      onTapUp: (_) => setState(() => down = false),
      onTapCancel: () => setState(() => down = false),
      child: AnimatedScale(
        scale: down ? .98 : 1,
        duration: Motion.fast,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(Radii.card), border: Border.all(color: p.line)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(w.locked ? 'Заметка закрыта' : w.title,
                    style: TextStyle(color: w.locked ? p.mut : p.ink, fontSize: 16, fontWeight: w.locked ? FontWeight.w600 : FontWeight.w700, height: 1.3)),
                if (w.text != null && w.text!.isNotEmpty && !w.locked)
                  Padding(padding: const EdgeInsets.only(top: 1), child: Text(w.text!, style: TextStyle(color: p.mut, fontSize: 14, height: 1.35))),
                if (w.date != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(w.date!, style: TextStyle(color: p.mut, fontSize: 12))),
              ]),
            ),
            if (w.locked) ...[const SizedBox(width: 12), Padding(padding: const EdgeInsets.only(top: 2), child: Tooltip(message: 'Закрыта', child: SIcon(SIcons.lock, size: 18, color: p.mut)))],
            if (w.image != null) ...[
              const SizedBox(width: 12),
              Container(
                width: 48,
                height: 48,
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.card2, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.line)),
                child: DefaultTextStyle(style: TextStyle(color: p.ink, fontSize: 14, fontWeight: FontWeight.w800), child: w.image!),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}
