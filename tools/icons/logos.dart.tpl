// Сгенерировано из library/_logos. Руками не менять: node tools/build.js
// Логотипы Студии: SLogo(SLogos.studio, kind: LogoKind.full, height: 32). Цвета берутся из темы (context.pal).
import 'package:flutter/material.dart';
import 'colors.dart';
import 'icons.dart';

enum LogoKind { full, mark, app }

class SLogoData {
  const SLogoData(this.name, {this.full = '', this.mark = '', this.app = ''});
  final String name, full, mark, app;
  String of(LogoKind k) {
    final s = switch (k) { LogoKind.full => full, LogoKind.mark => mark, LogoKind.app => app };
    return s.isNotEmpty ? s : (mark.isNotEmpty ? mark : full);
  }
}

/// Цвет токена по имени из var(--имя) в SVG логотипа.
Color? palColor(Pal p, String name) => switch (name) {
/*PAL*/
      _ => null,
    };

class SLogo extends StatelessWidget {
  const SLogo(this.logo, {super.key, this.kind = LogoKind.full, this.height = 32});
  final SLogoData logo;
  final LogoKind kind;
  final double height;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return SvgLiteView(logo.of(kind), height: height, color: p.ink, tok: (n) => palColor(p, n));
  }
}

class SLogos {
/*DATA*/
}
