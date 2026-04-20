# Testing Checklist

## Preconditions

- Cursor установлен и запускается
- в Codex extension можно выполнить login/logout
- выполнено `chmod +x scripts/codex_profiles/*.sh`

## Functional

1. Сохранение профиля:

```bash
./scripts/codex_profiles/save_profile.sh 1
```

Ожидается: `saved codex profile_1 ...`

2. Переключение:

```bash
./scripts/codex_profiles/switch.sh 1
```

Ожидается:
- Cursor перезапустился
- в extension активен аккаунт профиля 1

3. Сохранить второй профиль, затем переключить на него:

```bash
./scripts/codex_profiles/save_profile.sh 2
./scripts/codex_profiles/switch.sh 2
```

Ожидается: активен другой Codex аккаунт.

4. Возврат на профиль 1:

```bash
./scripts/codex_profiles/switch.sh 1
```

Ожидается: активен первый аккаунт.

## Diff-based validation (опционально)

```bash
./scripts/codex_profiles/discover_storage.sh before
# login/logout в Codex
./scripts/codex_profiles/discover_storage.sh after
./scripts/codex_profiles/discover_storage.sh diff
```

Ожидается: в diff присутствуют изменения, связанные с `.codex/auth.json`.

## Watcher

1. Запуск:

```bash
nohup ./scripts/codex_profiles/watcher.sh >/tmp/codex_watcher.log 2>&1 &
```

2. Имитация события в `Codex*.log` (ручная проверка):
- при появлении `429`/`quota exceeded`/`limit reached` должен вызываться `switch.sh`.

3. Остановка:

```bash
pkill -f scripts/codex_profiles/watcher.sh
```

