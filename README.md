# Студия

Живая библиотека компонентов для своих приложений: кнопки, поля, меню, анимации, экраны. Каждый компонент — настоящий код в двух видах: **HTML/CSS/JS** для сайта и **Dart** для Flutter. В Студии его видно вживую и можно скопировать. Агенты берут код отсюда же.

## Как устроено

```
tokens/tokens.json      цвета, скругления, отступы, шрифт, анимации — один источник
library/<компонент>/    info.json + web/ (HTML, CSS, JS) + flutter/ (Dart)
library/_tokens/        colors.* и sizes.* (цвета и размеры), tokens.* — оба вместе; собираются из tokens.json
projects/<проект>/      project.json + RULES.md (правила проекта)
AGENTS.md               правила Студии, обязательные для всех агентов
studio/                 программа Студии (Windows / macOS / Linux, Electron)
tools/build.js          сборка токенов и каталога, проверка компонентов
tools/build-flutter.js  сборка живых Flutter-превью в previews/flutter (делает GitHub Actions)
```

## Программа для ПК

- **Скачать для Windows (без входа в GitHub):** [Studio-Setup.exe](https://github.com/somon101/starter-app/releases/latest/download/Studio-Setup.exe) (установщик) или [Studio-portable.exe](https://github.com/somon101/starter-app/releases/latest/download/Studio-portable.exe) (без установки). Каждая сборка в GitHub Actions («Studio desktop») сама обновляет эти файлы.
- При первом запуске: **Настройки → Скачать** (или «Выбрать папку», если репозиторий уже скачан). Нужен установленный git.
- **Проверить обновления** — Студия спрашивает GitHub, что изменилось, и показывает список. **Принять** — изменения скачиваются и сразу видны.
- Изменения в папке (например, агент сохранил компонент у вас на компьютере) появляются сразу, без кнопок.
- **HTML / Dart** наверху: карточки одинаковые, элементы живые (нажимаются). Dart-карточки — настоящий Flutter, собранный заранее в GitHub Actions («Flutter preview»), открываются сразу.
- **Код** в карточке: Описание, HTML, CSS, JS, Dart с подсветкой и копированием. **Открыть папку** — папка компонента в проводнике.
- **Новый компонент**: название, категория, HTML/CSS/JS и Dart; HTML видно сразу, Dart проверяется кнопкой «Компилировать» (DartPad). «Сохранить» пишет `library/<id>/` и отправляет в GitHub, там один раз соберётся Flutter-превью.

## Разработка

```bash
node tools/build.js          # токены + каталог (и проверка)
node tools/build-flutter.js  # Flutter-превью (нужен Flutter SDK)
cd studio && npm install && npm start
npm run dist:win             # сборка для Windows (лучше в GitHub Actions)
```

Без программы: после `node tools/build.js` откройте `studio/ui/index.html` в браузере (только просмотр).

## Для агентов

Любой агент начинает с `AGENTS.md` (правила владельца) и `docs/LESSONS.md` (прошлые ошибки). Для Claude Code то же самое подтягивает `CLAUDE.md`.
