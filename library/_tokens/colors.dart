// Сгенерировано из tokens/tokens.json. Руками не менять: node tools/build.js
import 'package:flutter/material.dart';

class Pal extends ThemeExtension<Pal> {
  const Pal({required this.bg, required this.card, required this.card2, required this.ink, required this.mut, required this.line, required this.accent, required this.onAccent, required this.ok, required this.bad, required this.run, required this.info, required this.plan, required this.off, required this.brand, required this.brandSoft, required this.onBrand, required this.track, required this.blue, required this.pink, required this.orange, required this.teal, required this.cyan, required this.indigo, required this.edit, required this.coinA, required this.coinB, required this.planInk, required this.planMut, required this.planSoft, required this.planPill, required this.planRed, required this.planSun, required this.planMoon, required this.calBg, required this.calCell, required this.calVoid, required this.calPill, required this.calInk, required this.calYear, required this.calDay, required this.calMut, required this.codePage, required this.codeBox, required this.codeBlue, required this.codeSoft, required this.codeSub, required this.codeLink, required this.dayPage, required this.dayCard, required this.dayMut, required this.dayLine, required this.dayRing, required this.dayDoneFill, required this.dayDone, required this.dayFade, required this.dayPanel, required this.nodePage, required this.nodeDot, required this.nodeEdge, required this.nodeLine, required this.nodeInk, required this.nodePort, required this.nodeLink, required this.livScreen, required this.livSkyA, required this.livSkyB, required this.livSkyC, required this.livCloud, required this.livShade, required this.livBtn, required this.livPill, required this.livPillInk, required this.livDot, required this.updBg, required this.updLine, required this.updGroup, required this.updSep, required this.updInk, required this.updMut, required this.updLink, required this.updBtn, required this.updMenu, required this.updMenuLine, required this.updHl, required this.updOnHl, required this.updPrimary, required this.hmHdA, required this.hmHdB, required this.hmHdC, required this.hmPage, required this.hmCard, required this.hmTrack, required this.hmNav, required this.hmGreen, required this.hmLink, required this.hmYel, required this.hmOnYel});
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
  final Color brand; // фиолетовый GuYo: выбранное, прогресс
  final Color brandSoft; // мягкий фиолетовый: фон выбранного
  final Color onBrand; // знак и текст на brand (логотипы)
  final Color track; // дорожка прогресса, заготовки загрузки
  final Color blue; // синий: радар, выделение текста, маркер
  final Color pink; // розовый: значки, маркер, аватары
  final Color orange; // оранжевый: плеер, значки, маркер
  final Color teal; // бирюзовый: выполнено в календаре задач, аватары
  final Color cyan; // голубой: аватары
  final Color indigo; // индиго: значок Word, аватары
  final Color edit; // правили в проекте (метка файла)
  final Color coinA; // монета в обмене: сиреневая (цвет с картинки владельца)
  final Color coinB; // монета в обмене: зелёная (цвет с картинки владельца)
  final Color planInk; // план дня: основной текст и «Fri»
  final Color planMut; // план дня: дата справа и серые значки
  final Color planSoft; // план дня: время, дни недели и выполненное
  final Color planPill; // план дня: кнопка «+» и круглые кнопки внизу
  final Color planRed; // план дня: красная точка и звёздочка
  final Color planSun; // план дня: солнце
  final Color planMoon; // план дня: луна
  final Color calBg; // календарь подписок: фон
  final Color calCell; // календарь подписок: день
  final Color calVoid; // календарь подписок: пустой день
  final Color calPill; // календарь подписок: день недели
  final Color calInk; // календарь подписок: месяц и сумма
  final Color calYear; // календарь подписок: год
  final Color calDay; // календарь подписок: число
  final Color calMut; // календарь подписок: подпись
  final Color codePage; // код: фон под окном
  final Color codeBox; // код: клетка цифры
  final Color codeBlue; // код: синий
  final Color codeSoft; // код: светло-синий
  final Color codeSub; // код: подпись
  final Color codeLink; // код: ссылка
  final Color dayPage; // мой день: фон
  final Color dayCard; // мой день: карточка
  final Color dayMut; // мой день: дата и время
  final Color dayLine; // мой день: разделитель
  final Color dayRing; // мой день: кружок
  final Color dayDoneFill; // мой день: выполнено, заливка
  final Color dayDone; // мой день: выполнено
  final Color dayFade; // мой день: выполненный текст
  final Color dayPanel; // мой день: подложка
  final Color nodePage; // поле узлов: фон
  final Color nodeDot; // поле узлов: точки сетки
  final Color nodeEdge; // узел: светлая кромка сверху
  final Color nodeLine; // узел: рамка и линия под заголовком
  final Color nodeInk; // узел: заголовок, значок, стекло карточки
  final Color nodePort; // узел: подписи портов
  final Color nodeLink; // узел: связь между портами
  final Color livScreen; // раскрывающаяся карточка: фон экрана (с видео владельца)
  final Color livSkyA; // раскрывающаяся карточка: небо сверху
  final Color livSkyB; // раскрывающаяся карточка: небо, насыщенный синий
  final Color livSkyC; // раскрывающаяся карточка: небо у облаков
  final Color livCloud; // раскрывающаяся карточка: облака
  final Color livShade; // раскрывающаяся карточка: тень облаков
  final Color livBtn; // раскрывающаяся карточка: кнопка под карточкой
  final Color livPill; // раскрывающаяся карточка: белая кнопка и круг внутри
  final Color livPillInk; // раскрывающаяся карточка: текст белой кнопки
  final Color livDot; // раскрывающаяся карточка: красная точка «в эфире»
  final Color updBg; // окно с выбором: фон окна (с картинки владельца)
  final Color updLine; // окно с выбором: рамка окна
  final Color updGroup; // окно с выбором: блок строк
  final Color updSep; // окно с выбором: линия между строками и над кнопкой
  final Color updInk; // окно с выбором: текст строк и пунктов
  final Color updMut; // окно с выбором: пояснение мелким
  final Color updLink; // окно с выбором: ссылка
  final Color updBtn; // окно с выбором: кнопка выпадающего списка
  final Color updMenu; // окно с выбором: фон выпадающего списка
  final Color updMenuLine; // окно с выбором: рамка выпадающего списка
  final Color updHl; // окно с выбором: подсветка пункта и рамка нажатой кнопки
  final Color updOnHl; // окно с выбором: текст на синем
  final Color updPrimary; // окно с выбором: кнопка «Готово»
  final Color hmHdA; // главная FinTrack: шапка, светлая лавандовая часть градиента (с картинки владельца)
  final Color hmHdB; // главная FinTrack: шапка, тёмная сине-фиолетовая часть градиента
  final Color hmHdC; // главная FinTrack: шапка, нижняя пурпурная часть градиента
  final Color hmPage; // главная FinTrack: фон экрана
  final Color hmCard; // главная FinTrack: карточки бюджетов и операций
  final Color hmTrack; // главная FinTrack: плитка значка и дорожка полосы
  final Color hmNav; // главная FinTrack: нижнее меню
  final Color hmGreen; // главная FinTrack: полоса бюджета
  final Color hmLink; // главная FinTrack: ссылка «Все»
  final Color hmYel; // главная FinTrack: круглая кнопка в меню (скан чека)
  final Color hmOnYel; // главная FinTrack: значок на жёлтой кнопке (всегда тёмный)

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
    brand: Color(0xFF7C84F0),
    brandSoft: Color(0xFF262A46),
    onBrand: Color(0xFFFFFFFF),
    track: Color(0xFF2C3150),
    blue: Color(0xFF5B86F5),
    pink: Color(0xFFFF7AB6),
    orange: Color(0xFFFF9F45),
    teal: Color(0xFF2DD4BF),
    cyan: Color(0xFF5CE1E6),
    indigo: Color(0xFF8B93FF),
    edit: Color(0xFFFF9A5F),
    coinA: Color(0xFFE595FF),
    coinB: Color(0xFF529C3B),
    planInk: Color(0xFFF4F5F7),
    planMut: Color(0xFF8D929C),
    planSoft: Color(0xFF5C616B),
    planPill: Color(0xFF1D1D21),
    planRed: Color(0xFFE45942),
    planSun: Color(0xFFFEB92E),
    planMoon: Color(0xFF5325E0),
    calBg: Color(0xFF000000),
    calCell: Color(0xFF1C1A1D),
    calVoid: Color(0xFF0B090A),
    calPill: Color(0xFF2E2C2D),
    calInk: Color(0xFFEFEDEE),
    calYear: Color(0xFF7A7A7A),
    calDay: Color(0xFF9B999A),
    calMut: Color(0xFF676767),
    codePage: Color(0xFF0E0E10),
    codeBox: Color(0xFF26262B),
    codeBlue: Color(0xFF5AA2F5),
    codeSoft: Color(0xFF16263A),
    codeSub: Color(0xFF8D929C),
    codeLink: Color(0xFFC8CAD0),
    dayPage: Color(0xFF0E0E10),
    dayCard: Color(0xFF17171A),
    dayMut: Color(0xFF9A98A0),
    dayLine: Color(0xFF26262B),
    dayRing: Color(0xFF5C616B),
    dayDoneFill: Color(0xFF123824),
    dayDone: Color(0xFF3DDC7A),
    dayFade: Color(0xFF5C616B),
    dayPanel: Color(0xFF1D1D21),
    nodePage: Color(0xFF000000),
    nodeDot: Color(0xFF282828),
    nodeEdge: Color(0xFF3F3F3F),
    nodeLine: Color(0xFF303030),
    nodeInk: Color(0xFFFFFFFF),
    nodePort: Color(0xFFE4E4E4),
    nodeLink: Color(0xFF4150C9),
    livScreen: Color(0xFF000000),
    livSkyA: Color(0xFF80A4D5),
    livSkyB: Color(0xFF4F93C8),
    livSkyC: Color(0xFFC3DAEA),
    livCloud: Color(0xFFF4F8FC),
    livShade: Color(0xFFD8E6F1),
    livBtn: Color(0xFF1C1C1E),
    livPill: Color(0xFFFFFFFF),
    livPillInk: Color(0xFF111111),
    livDot: Color(0xFFF64758),
    updBg: Color(0xFF242424),
    updLine: Color(0xFF424242),
    updGroup: Color(0xFF2B2B2B),
    updSep: Color(0xFF313131),
    updInk: Color(0xFFE4E4E4),
    updMut: Color(0xFF8D8D8D),
    updLink: Color(0xFF6594C8),
    updBtn: Color(0xFF4A4947),
    updMenu: Color(0xFF1E1E20),
    updMenuLine: Color(0xFF4E4E4E),
    updHl: Color(0xFF2164CF),
    updOnHl: Color(0xFFFFFFFF),
    updPrimary: Color(0xFF007AFF),
    hmHdA: Color(0xFF9568F7),
    hmHdB: Color(0xFF6A3CE5),
    hmHdC: Color(0xFFA728F5),
    hmPage: Color(0xFF16172D),
    hmCard: Color(0xFF37394B),
    hmTrack: Color(0xFF4C4D59),
    hmNav: Color(0xFF111227),
    hmGreen: Color(0xFF43BE53),
    hmLink: Color(0xFF9D8EDF),
    hmYel: Color(0xFFFFE94E),
    hmOnYel: Color(0xFF111227),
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
    brand: Color(0xFF5862DD),
    brandSoft: Color(0xFFEEF0FF),
    onBrand: Color(0xFFFFFFFF),
    track: Color(0xFFE4E7F5),
    blue: Color(0xFF2F5DE0),
    pink: Color(0xFFD6337A),
    orange: Color(0xFFD9730D),
    teal: Color(0xFF0F9488),
    cyan: Color(0xFF0E9AA7),
    indigo: Color(0xFF4F46E5),
    edit: Color(0xFFE0702A),
    coinA: Color(0xFFE595FF),
    coinB: Color(0xFF529C3B),
    planInk: Color(0xFF000000),
    planMut: Color(0xFF767676),
    planSoft: Color(0xFFB4B4B4),
    planPill: Color(0xFFF5F5F5),
    planRed: Color(0xFFE45942),
    planSun: Color(0xFFFEB92E),
    planMoon: Color(0xFF5325E0),
    calBg: Color(0xFFFFFFFF),
    calCell: Color(0xFFF1F1F3),
    calVoid: Color(0xFFF8F8F9),
    calPill: Color(0xFFE6E6E9),
    calInk: Color(0xFF111114),
    calYear: Color(0xFF9C9CA2),
    calDay: Color(0xFF6B6B72),
    calMut: Color(0xFF8C8C93),
    codePage: Color(0xFFEAEAEC),
    codeBox: Color(0xFFF2F3F5),
    codeBlue: Color(0xFF1669C7),
    codeSoft: Color(0xFFE2EFFF),
    codeSub: Color(0xFF717171),
    codeLink: Color(0xFF434446),
    dayPage: Color(0xFFF8F8F8),
    dayCard: Color(0xFFFCFAFD),
    dayMut: Color(0xFF636162),
    dayLine: Color(0xFFF4F2F5),
    dayRing: Color(0xFFA9A9A9),
    dayDoneFill: Color(0xFFC4FED8),
    dayDone: Color(0xFF149051),
    dayFade: Color(0xFFA6A4A5),
    dayPanel: Color(0xFFE2E2E2),
    nodePage: Color(0xFFF4F4F5),
    nodeDot: Color(0xFFD4D4D8),
    nodeEdge: Color(0xFFFFFFFF),
    nodeLine: Color(0xFFD9D9DE),
    nodeInk: Color(0xFF111111),
    nodePort: Color(0xFF3F3F46),
    nodeLink: Color(0xFF3140B8),
    livScreen: Color(0xFFFDFDFD),
    livSkyA: Color(0xFF80A4D5),
    livSkyB: Color(0xFF4F93C8),
    livSkyC: Color(0xFFC3DAEA),
    livCloud: Color(0xFFF4F8FC),
    livShade: Color(0xFFD8E6F1),
    livBtn: Color(0xFFF6F6F6),
    livPill: Color(0xFFFFFFFF),
    livPillInk: Color(0xFF111111),
    livDot: Color(0xFFF64758),
    updBg: Color(0xFFECECEC),
    updLine: Color(0xFFC9C9C9),
    updGroup: Color(0xFFE3E3E3),
    updSep: Color(0xFFD4D4D4),
    updInk: Color(0xFF1F1F1F),
    updMut: Color(0xFF808080),
    updLink: Color(0xFF2F6FD0),
    updBtn: Color(0xFFFFFFFF),
    updMenu: Color(0xFFF5F5F5),
    updMenuLine: Color(0xFFCFCFCF),
    updHl: Color(0xFF2164CF),
    updOnHl: Color(0xFFFFFFFF),
    updPrimary: Color(0xFF007AFF),
    hmHdA: Color(0xFF9568F7),
    hmHdB: Color(0xFF6A3CE5),
    hmHdC: Color(0xFFA728F5),
    hmPage: Color(0xFFF1F0FA),
    hmCard: Color(0xFFFFFFFF),
    hmTrack: Color(0xFFDADBE6),
    hmNav: Color(0xFFFFFFFF),
    hmGreen: Color(0xFF2FA34A),
    hmLink: Color(0xFF5B3FD0),
    hmYel: Color(0xFFFFE94E),
    hmOnYel: Color(0xFF111227),
  );

  @override
  Pal copyWith() => this;

  @override
  Pal lerp(ThemeExtension<Pal>? other, double t) => t < .5 || other is! Pal ? this : other;
}

extension PalX on BuildContext {
  Pal get pal => Theme.of(this).extension<Pal>() ?? Pal.dark;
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
