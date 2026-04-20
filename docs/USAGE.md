# Usage

## Скрипты

- `scripts/codex_profiles/save_profile.sh <1|2|3>`
- `scripts/codex_profiles/switch.sh <1|2|3>`
- `scripts/codex_profiles/watcher.sh`
- `scripts/codex_profiles/discover_storage.sh <before|after|diff>`

## Что сохраняется в профиль

`save_profile.sh` сохраняет:

- `~/.codex/auth.json` (основной файл токенов)
- `~/.codex/state_5.sqlite` (если существует)
- `~/.codex/config.toml` (если существует)

в каталог:

- `scripts/codex_profiles/profiles/profile_<N>/`

## Как происходит переключение

`switch.sh` делает:

1. `pkill -x Cursor`
2. восстановление файлов профиля в `~/.codex/`
3. удаление stale `state_5.sqlite-wal` и `state_5.sqlite-shm`
4. `open -a Cursor`

## Рекомендованный порядок настройки

1. Подготовить права:

```bash
chmod +x scripts/codex_profiles/*.sh
```

2. Создать `profile_1` / `profile_2` / `profile_3` после ручного логина в нужный Codex аккаунт.

3. Проверить переключение между профилями 1 ↔ 2 ↔ 3.

## Автоматический fallback

`watcher.sh` слушает `Codex*.log` в логах расширения Cursor и переключает профиль по кругу при совпадениях:

- `limit reached`
- `quota exceeded`
- `429`

Запуск:

```bash
nohup ./scripts/codex_profiles/watcher.sh >/tmp/codex_watcher.log 2>&1 &
```

## Типовые ошибки

- `missing codex auth file`:
  - сначала выполните логин в Codex extension, чтобы появился `~/.codex/auth.json`.
- `missing saved auth file`:
  - нужный профиль не был сохранён (`save_profile.sh N`).

