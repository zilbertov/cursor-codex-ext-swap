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

CODEX_DIR="$HOME/.codex"
AUTH_JSON="$CODEX_DIR/auth.json"
STATE_DB="$CODEX_DIR/state_5.sqlite"
CONFIG_TOML="$CODEX_DIR/config.toml"

if [[ ! -f "$AUTH_JSON" ]]; then
  echo "missing codex auth file: $AUTH_JSON" >&2
  exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
PROFILE_ROOT="$SCRIPT_DIR/profiles/profile_${PROFILE}"

rm -rf "$PROFILE_ROOT"
mkdir -p "$PROFILE_ROOT/.codex"

# Primary auth artifact for Codex extension accounts.
cp -f "$AUTH_JSON" "$PROFILE_ROOT/.codex/auth.json"

# Optional companion state (kept for consistency across versions).
cp -f "$CONFIG_TOML" "$PROFILE_ROOT/.codex/config.toml" 2>/dev/null || true
if [[ -f "$STATE_DB" ]]; then
  sqlite3 "$STATE_DB" ".timeout 3000" ".backup '$PROFILE_ROOT/.codex/state_5.sqlite'"
fi

cat > "$PROFILE_ROOT/manifest.txt" <<MANIFEST
saved_at_utc=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
profile=$PROFILE
source_auth_json=$AUTH_JSON
source_state_db=$STATE_DB
source_config_toml=$CONFIG_TOML
MANIFEST

echo "saved codex profile_${PROFILE} -> $PROFILE_ROOT"
