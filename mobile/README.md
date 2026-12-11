# Студия для телефона (Flutter)

Нативное Android-приложение. Компоненты внутри — настоящие Flutter-виджеты из `library/`, не веб.

- `node tools/build-mobile.js` — переносит токены, компоненты, макеты и правила в `lib/gen/` и `assets/` (они не хранятся в git).
- `cd mobile && flutter build apk --release` — сборка. В CI это делает задача `android` в `.github/workflows/studio-desktop.yml`, APK публикуется в релиз `studio-latest` как `Studio.apk`.
- Свой код: `lib/main.dart` (вкладки), `chat.dart` (чат и панель чатов), `library_page.dart` (каталог, экран компонента, цвета, размеры), `mockups.dart`, `other.dart` (проекты, правила, аккаунт).
- Ключ подписи `android/app/studio-debug.keystore` — отладочный (пароль `android`), нужен, чтобы новая версия ставилась поверх старой.
