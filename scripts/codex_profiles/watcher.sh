#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
SWITCH_SCRIPT="$SCRIPT_DIR/switch.sh"
STATE_FILE="$SCRIPT_DIR/.current_profile"
LOCK_FILE="$SCRIPT_DIR/.watcher_lock"
LOGS_ROOT="$HOME/Library/Application Support/Cursor/logs"

if [[ ! -x "$SWITCH_SCRIPT" ]]; then
  echo "missing executable switch script: $SWITCH_SCRIPT" >&2
  exit 1
fi

if [[ ! -d "$LOGS_ROOT" ]]; then
  echo "missing logs dir: $LOGS_ROOT" >&2
  exit 1
fi

next_profile() {
  local current="1"
  if [[ -f "$STATE_FILE" ]]; then
    current="$(tr -d '[:space:]' < "$STATE_FILE")"
  fi

  case "$current" in
    1) echo "2" ;;
    2) echo "3" ;;
    3) echo "1" ;;
    *) echo "1" ;;
  esac
}

should_switch_line() {
  local line="$1"
  local ll
  ll="$(printf '%s' "$line" | tr '[:upper:]' '[:lower:]')"
  [[ "$ll" == *"limit reached"* || "$ll" == *"quota exceeded"* || "$ll" == *" 429"* || "$ll" == *"status 429"* ]]
}

collect_logs() {
  find "$LOGS_ROOT" -type f -path '*openai.chatgpt*' -name 'Codex*.log' -print0 2>/dev/null \
    | xargs -0 ls -t 2>/dev/null \
    | head -n 12
}

LOG_FILES=()
while IFS= read -r line; do
  [[ -n "$line" ]] && LOG_FILES+=("$line")
done < <(collect_logs)
if [[ ${#LOG_FILES[@]} -eq 0 ]]; then
  echo "no Codex*.log files found under $LOGS_ROOT" >&2
  exit 1
fi

tail -n 0 -F "${LOG_FILES[@]}" | while IFS= read -r line; do
  if should_switch_line "$line"; then
    if [[ -f "$LOCK_FILE" ]]; then
      continue
    fi

    touch "$LOCK_FILE"
    target="$(next_profile)"
    "$SWITCH_SCRIPT" "$target" >/dev/null 2>&1 || true
    sleep 2
    rm -f "$LOCK_FILE"
  fi
done
