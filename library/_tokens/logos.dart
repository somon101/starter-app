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
      'bg' => p.bg,
      'card' => p.card,
      'card2' => p.card2,
      'ink' => p.ink,
      'mut' => p.mut,
      'line' => p.line,
      'accent' => p.accent,
      'onAccent' => p.onAccent,
      'ok' => p.ok,
      'bad' => p.bad,
      'run' => p.run,
      'info' => p.info,
      'plan' => p.plan,
      'off' => p.off,
      'brand' => p.brand,
      'brandSoft' => p.brandSoft,
      'onBrand' => p.onBrand,
      'track' => p.track,
      'blue' => p.blue,
      'pink' => p.pink,
      'orange' => p.orange,
      'teal' => p.teal,
      'cyan' => p.cyan,
      'indigo' => p.indigo,
      'edit' => p.edit,
      'paper' => p.paper,
      'paper2' => p.paper2,
      'warm' => p.warm,
      'warmSoft' => p.warmSoft,
      'onWarm' => p.onWarm,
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
  static const studio = SLogoData('Студия', full: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 132 32"><rect width="32" height="32" rx="9" style="fill:var(--brand)"/><g style="fill:var(--onBrand)"><rect x="8" y="8" width="7" height="7" rx="2"/><circle cx="20.5" cy="11.5" r="3.6"/><rect x="8" y="17" width="7" height="7" rx="2"/><rect x="17" y="17" width="7" height="7" rx="2" opacity=".55"/></g><text x="42" y="23.5" style="fill:var(--ink)" font-family="Inter, system-ui, sans-serif" font-size="23" font-weight="800" letter-spacing="-0.7">Студия</text></svg>', mark: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="9" style="fill:var(--brand)"/><g style="fill:var(--onBrand)"><rect x="8" y="8" width="7" height="7" rx="2"/><circle cx="20.5" cy="11.5" r="3.6"/><rect x="8" y="17" width="7" height="7" rx="2"/><rect x="17" y="17" width="7" height="7" rx="2" opacity=".55"/></g></svg>', app: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" style="stop-color:var(--brand)"/><stop offset="1" style="stop-color:var(--indigo)"/></linearGradient></defs><rect width="64" height="64" rx="15" fill="url(#g)"/><g style="fill:var(--onBrand)"><rect x="19" y="19" width="11" height="11" rx="3"/><circle cx="39.5" cy="24.5" r="5.6"/><rect x="19" y="34" width="11" height="11" rx="3"/><rect x="34" y="34" width="11" height="11" rx="3" opacity=".55"/></g></svg>');
  static const sample = SLogoData('Пример', full: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 136 32"><circle cx="16" cy="16" r="16" style="fill:var(--teal)"/><path d="M7 17.5c3-5 6-5 9 0s6 5 9 0" style="fill:none;stroke:var(--onBrand);stroke-width:3;stroke-linecap:round"/><circle cx="16" cy="10" r="2" style="fill:var(--onBrand)"/><text x="42" y="23.5" style="fill:var(--ink)" font-family="Inter, system-ui, sans-serif" font-size="23" font-weight="800" letter-spacing="-0.7">Пример</text></svg>', mark: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><circle cx="16" cy="16" r="16" style="fill:var(--teal)"/><path d="M7 17.5c3-5 6-5 9 0s6 5 9 0" style="fill:none;stroke:var(--onBrand);stroke-width:3;stroke-linecap:round"/><circle cx="16" cy="10" r="2" style="fill:var(--onBrand)"/></svg>', app: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" style="stop-color:var(--teal)"/><stop offset="1" style="stop-color:var(--cyan)"/></linearGradient></defs><rect width="64" height="64" rx="15" fill="url(#g)"/><path d="M17 35c5-8 10-8 15 0s10 8 15 0" style="fill:none;stroke:var(--onBrand);stroke-width:4.5;stroke-linecap:round"/><circle cx="32" cy="24" r="3.2" style="fill:var(--onBrand)"/></svg>');

  static const all = <String, SLogoData>{
    'studio': studio,
    'sample': sample,
  };
}
