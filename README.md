# Codex Account Switcher for Cursor (macOS)

Минимальный набор скриптов для быстрого переключения между несколькими аккаунтами **Codex/OpenAI extension** (`openai.chatgpt`) в Cursor без повторного ручного логина.

## Что это делает

- Сохраняет профили авторизации Codex в `scripts/codex_profiles/profiles/profile_<N>/`.
- Переключает профиль за один запуск команды:
  1. завершает Cursor,
  2. подменяет auth-файлы Codex,
  3. запускает Cursor обратно.
- Опционально автоматически переключает профиль при `429`/`quota exceeded`/`limit reached` по логам расширения.

## Важно

- Это переключение **только аккаунтов Codex/OpenAI extension**.
- Аккаунт Cursor IDE не трогается.
- Основной auth-артефакт Codex: `~/.codex/auth.json`.

## Требования

- macOS
- установлен Cursor
- установлен `sqlite3` (по умолчанию есть в macOS)
- shell `bash`/`zsh`

## Быстрый старт

1. Перейдите в проект:

```bash
cd /Users/zilbertov/Desktop/work/codex_accChange
```

2. Выдайте права на запуск:

```bash
chmod +x scripts/codex_profiles/*.sh
```

3. Создайте профили (последовательно):

- Войдите в Codex аккаунт #1 в Cursor, затем:

```bash
./scripts/codex_profiles/save_profile.sh 1
```

- Выйдите/войдите в Codex аккаунт #2, затем:

```bash
./scripts/codex_profiles/save_profile.sh 2
```

- Выйдите/войдите в Codex аккаунт #3, затем:

```bash
./scripts/codex_profiles/save_profile.sh 3
```

4. Переключение:

```bash
./scripts/codex_profiles/switch.sh 1
./scripts/codex_profiles/switch.sh 2
./scripts/codex_profiles/switch.sh 3
```

## Автопереключение (опционально)

```bash
nohup ./scripts/codex_profiles/watcher.sh >/tmp/codex_watcher.log 2>&1 &
```

Остановить watcher:

```bash
pkill -f scripts/codex_profiles/watcher.sh
```

## Проверка хранилища (before/after diff)

```bash
./scripts/codex_profiles/discover_storage.sh before
# логин/логаут в Codex extension
./scripts/codex_profiles/discover_storage.sh after
./scripts/codex_profiles/discover_storage.sh diff
```

Результат diff: `scripts/codex_profiles/.snapshots/diff_report.txt`.

## Документация

- `docs/USAGE.md` — рабочие сценарии и команды
- `docs/SECURITY.md` — как безопасно передавать проект
- `docs/TESTING.md` — чеклист тестирования
- `docs/HANDOFF.md` — инструкция для босса/коллег при приёмке
