# Security

## Критично

`~/.codex/auth.json` содержит рабочие токены доступа и refresh token.

Любая копия профилей в `scripts/codex_profiles/profiles/` также содержит секреты.

## Правила безопасной передачи

1. Никогда не коммитить:
- `scripts/codex_profiles/profiles/profile_*/`
- `scripts/codex_profiles/.snapshots/`
- `scripts/codex_profiles/.current_profile`

2. Перед пушем проверять, что секреты не попали в индекс:

```bash
git status --short
git grep -n "refresh_token\|access_token\|id_token" -- . ':(exclude)docs/*' || true
```

3. Передавать коллегам только код скриптов и документацию, без сохранённых профилей.

4. Каждый коллега должен создавать профили локально у себя.

## Ротация

Если есть подозрение на утечку:

1. Разлогиниться в Codex/OpenAI account.
2. Сменить пароль/включить MFA.
3. Отозвать активные сессии (в интерфейсе аккаунта OpenAI).
4. Удалить локальные профили и создать их заново.

