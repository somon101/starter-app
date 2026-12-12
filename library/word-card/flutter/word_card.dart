// Карточка слова (из GuYo). Нужен tokens.dart.
import 'package:flutter/material.dart';
import 'tokens.dart';

class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.word,
    this.transcription,
    required this.translation,
    this.level,
    this.levelColor,
    this.onAudio,
    this.onTap,
    this.selected = false,
  });
  final String word;
  final String? transcription;
  final String translation;
  final String? level;
  final Color? levelColor; // цвет из палитры: ok, run, brand
  final VoidCallback? onAudio; // нет звука — null, место под кнопку остаётся
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final lv = levelColor ?? p.brand;
    return Material(
      color: selected ? Color.alphaBlend(p.brand.withValues(alpha: .06), p.card) : p.card,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? p.brand.withValues(alpha: .35) : p.line),
          ),
          child: IntrinsicHeight(
            child: Row(children: [
              Container(width: 5, color: lv),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                  child: Row(children: [
                    Expanded(
                      flex: 5,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                        Text(word, style: TextStyle(fontSize: 15, height: 1.25, fontWeight: FontWeight.w800, color: p.ink)),
                        if (transcription != null && transcription!.isNotEmpty)
                          Text(transcription!, style: TextStyle(fontSize: 12, color: p.mut)),
                      ]),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 34,
                      height: 34,
                      child: onAudio == null
                          ? null
                          : IconButton(
                              padding: EdgeInsets.zero,
                              onPressed: onAudio,
                              icon: Icon(Icons.volume_up_outlined, size: 18, color: p.brand),
                            ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 4,
                      child: Text(translation, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, height: 1.3, color: p.mut)),
                    ),
                    if (level != null) ...[const SizedBox(width: 6), _LevelPill(level!, lv)],
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _LevelPill extends StatelessWidget {
  const _LevelPill(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(Radii.pill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 80),
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ),
      ]),
    );
  }
}
