// Сгенерировано из tokens/tokens.json. Руками не менять: node tools/build.js
import 'package:flutter/material.dart';

class Pal extends ThemeExtension<Pal> {
  const Pal({required this.bg, required this.card, required this.card2, required this.ink, required this.mut, required this.line, required this.accent, required this.onAccent, required this.ok, required this.bad, required this.run, required this.info, required this.plan, required this.off});
  final Color bg; // фон экрана
  final Color card; // карточки, меню
  final Color card2; // вложенные поверхности
  final Color ink; // основной текст
  final Color mut; // подписи
  final Color line; // рамки, разделители
  final Color accent; // главная кнопка, активный пункт
  final Color onAccent; // текст на accent
  final Color ok; // успех
  final Color bad; // ошибка, удаление
  final Color run; // идёт, ожидание
  final Color info; // только данные (графики)
  final Color plan; // только данные (метки)
  final Color off; // выключенный тумблер

  static const dark = Pal(
    bg: Color(0xFF0B0B0D),
    card: Color(0xFF17171A),
    card2: Color(0xFF1D1D21),
    ink: Color(0xFFF4F5F7),
    mut: Color(0xFF8D929C),
    line: Color(0x14FFFFFF),
    accent: Color(0xFFF4F5F7),
    onAccent: Color(0xFF0B0C0E),
    ok: Color(0xFF3DDC7A),
    bad: Color(0xFFFF6B7D),
    run: Color(0xFFFFD25F),
    info: Color(0xFF6FB0FF),
    plan: Color(0xFFB99DFF),
    off: Color(0xFF3A3A40),
  );
  static const light = Pal(
    bg: Color(0xFFECECEF),
    card: Color(0xFFFFFFFF),
    card2: Color(0xFFF4F4F6),
    ink: Color(0xFF0D0F12),
    mut: Color(0xFF6B7280),
    line: Color(0x170D0F12),
    accent: Color(0xFF0D0F12),
    onAccent: Color(0xFFFFFFFF),
    ok: Color(0xFF16A34A),
    bad: Color(0xFFD7334A),
    run: Color(0xFFC88A00),
    info: Color(0xFF2F6BFF),
    plan: Color(0xFF7C5CFF),
    off: Color(0xFFC9CBD3),
  );

  @override
  Pal copyWith() => this;

  @override
  Pal lerp(ThemeExtension<Pal>? other, double t) => t < .5 || other is! Pal ? this : other;
}

extension PalX on BuildContext {
  Pal get pal => Theme.of(this).extension<Pal>() ?? Pal.dark;
}

class Radii {
  static const double item = 15;
  static const double card = 20;
  static const double menu = 22;
  static const double pill = 999;
}

class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

class FontSize {
  static const double small = 13;
  static const double body = 15;
  static const double button = 15;
  static const double title = 28;
}

class Motion {
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 180);
  static const curve = Cubic(0.2, 0.9, 0.3, 1.1);
}

/// Тема приложения: Theme(data: studioTheme(Brightness.dark))
ThemeData studioTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  return ThemeData(
    brightness: b,
    scaffoldBackgroundColor: p.bg,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(seedColor: p.accent, brightness: b),
    extensions: [p],
  );
}
