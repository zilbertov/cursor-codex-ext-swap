#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 <1|2|3>" >&2
  exit 1
fi

PROFILE="$1"
case "$PROFILE" in
  1|2|3) ;;
  *)
    echo "profile must be 1, 2, or 3" >&2
    exit 1
    ;;
esac

SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
PROFILE_ROOT="$SCRIPT_DIR/profiles/profile_${PROFILE}"
PROFILE_AUTH="$PROFILE_ROOT/.codex/auth.json"
PROFILE_STATE="$PROFILE_ROOT/.codex/state_5.sqlite"
PROFILE_CONFIG="$PROFILE_ROOT/.codex/config.toml"

if [[ ! -f "$PROFILE_AUTH" ]]; then
  echo "missing saved auth file: $PROFILE_AUTH" >&2
  exit 1
fi

CODEX_DIR="$HOME/.codex"
AUTH_JSON="$CODEX_DIR/auth.json"
STATE_DB="$CODEX_DIR/state_5.sqlite"
CONFIG_TOML="$CODEX_DIR/config.toml"

mkdir -p "$CODEX_DIR"

pkill -x Cursor >/dev/null 2>&1 || true

# Restore Codex account auth.
cp -f "$PROFILE_AUTH" "$AUTH_JSON"

# Restore optional companion state.
if [[ -f "$PROFILE_STATE" ]]; then
  cp -f "$PROFILE_STATE" "$STATE_DB"
fi
if [[ -f "$PROFILE_CONFIG" ]]; then
  cp -f "$PROFILE_CONFIG" "$CONFIG_TOML"
fi

rm -f "$CODEX_DIR/state_5.sqlite-wal" "$CODEX_DIR/state_5.sqlite-shm"

echo "$PROFILE" > "$SCRIPT_DIR/.current_profile"

open -a Cursor

echo "switched codex profile to profile_${PROFILE}"
