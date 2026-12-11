# Студия на Flutter: телефон и ПК

Нативное приложение для Android и Windows: на узком экране телефонный вид, на широком — компьютерный. Компоненты внутри — настоящие Flutter-виджеты из `library/`, не веб.

- `node tools/build-mobile.js` — переносит токены, компоненты, макеты и правила в `lib/gen/` и `assets/` (они не хранятся в git).
- `cd mobile && flutter build apk --release` (телефон) или `flutter build windows --release` (ПК). В CI это задачи `android` и `windows-flutter` в `.github/workflows/studio-desktop.yml`: в релиз `studio-latest` попадают `Studio.apk` и `Studio-Flutter-Windows.zip`.
- Свой код: `lib/main.dart` (вкладки), `chat.dart` (чат и панель чатов), `library_page.dart` (каталог, экран компонента, цвета, размеры), `mockups.dart`, `other.dart` (проекты, правила, аккаунт).
- Ключ подписи `android/app/studio-debug.keystore` — отладочный (пароль `android`), нужен, чтобы новая версия ставилась поверх старой.
