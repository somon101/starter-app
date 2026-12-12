#!/usr/bin/env bash
# Автослияние: работа любого агента (его ветка) попадает в основную ветку, которую смотрит Студия.
# Запускается из .github/workflows/auto-merge.yml. Переменные: BRANCH — ветка агента, DEFAULT — основная ветка.
# Конфликт только в previews/ решается в пользу основной ветки (превью пересоберёт flutter-preview).
# Любой другой конфликт или отказ при отправке: слияние не делается, открывается pull request для владельца.
set -u
GH=${GH:-gh}
BRANCH=${BRANCH:?}
DEFAULT=${DEFAULT:?}

if [ "$BRANCH" = "$DEFAULT" ]; then echo "Это основная ветка, пропускаю"; exit 0; fi
git config user.name "studio-bot"
git config user.email "studio-bot@users.noreply.github.com"
git fetch -q origin "$BRANCH" "$DEFAULT" || { echo "Нет ветки $BRANCH"; exit 0; }
git checkout -q -B "$DEFAULT" "origin/$DEFAULT"

if git merge-base --is-ancestor "origin/$BRANCH" HEAD; then echo "Ветка $BRANCH уже влита"; exit 0; fi

pr() {
  echo "::warning::$1"
  $GH pr create --base "$DEFAULT" --head "$BRANCH" --title "Влить $BRANCH" \
    --body "Автослияние не сработало: $1. Нужно влить вручную." 2>&1 || true
  exit 1
}

if ! git merge --no-ff -m "Автослияние: $BRANCH" "origin/$BRANCH" >/dev/null 2>&1; then
  bad=$(git diff --name-only --diff-filter=U | grep -v '^previews/' || true)
  if [ -n "$bad" ]; then
    git merge --abort
    pr "конфликт в файлах: $(echo "$bad" | tr '\n' ' ')"
  fi
  git checkout -q --ours -- previews
  git add previews
  git commit -q --no-edit
fi

changed=$(git diff --name-only "origin/$DEFAULT" HEAD)
git push -q origin "$DEFAULT" || pr "GitHub не пустил отправку (возможно, ветка меняет файлы в .github/workflows)"
echo "Влито: $BRANCH в $DEFAULT"

# Пуш от GitHub Actions не запускает другие процессы, поэтому сборки в основной ветке запускаем сами.
# Компоненты поменялись: сначала Flutter-превью, программа соберётся после них. Иначе программа сразу.
if echo "$changed" | grep -qE '^(library|tokens)/'; then
  $GH workflow run flutter-preview.yml --ref "$DEFAULT" || true
elif echo "$changed" | grep -qE '^(studio|mobile|previews|tools)/|^AGENTS\.md$|^\.github/workflows/studio-desktop\.yml$'; then
  $GH workflow run studio-desktop.yml --ref "$DEFAULT" || true
fi
