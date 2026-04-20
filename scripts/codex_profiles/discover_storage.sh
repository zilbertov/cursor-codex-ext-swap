#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./discover_storage.sh before
#   # perform login/logout in Codex extension
#   ./discover_storage.sh after
#   ./discover_storage.sh diff

if [[ $# -ne 1 ]]; then
  echo "usage: $0 <before|after|diff>" >&2
  exit 1
fi

MODE="$1"
SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
SNAP_DIR="$SCRIPT_DIR/.snapshots"
BEFORE_DIR="$SNAP_DIR/before"
AFTER_DIR="$SNAP_DIR/after"

CURSOR_USER_DIR="$HOME/Library/Application Support/Cursor/User"
CURSOR_GS_DIR="$CURSOR_USER_DIR/globalStorage"
CURSOR_WS_DIR="$CURSOR_USER_DIR/workspaceStorage"
CURSOR_EXT_DIR="$HOME/.cursor/extensions"
CURSOR_LOGS_DIR="$HOME/Library/Application Support/Cursor/logs"
OPENAI_APP_DIR="$HOME/Library/Application Support/com.openai.chat/app_pairing_extensions"
CODEX_DIR="$HOME/.codex"

snapshot_one() {
  local out_dir="$1"
  rm -rf "$out_dir"
  mkdir -p "$out_dir"

  {
    echo "# generated_at_utc=$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "# target=$CURSOR_GS_DIR"
    find "$CURSOR_GS_DIR" -type f -print0 2>/dev/null \
      | xargs -0 shasum -a 256 2>/dev/null \
      | sort
  } > "$out_dir/globalStorage.sha256"

  {
    echo "# generated_at_utc=$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "# target=$CURSOR_WS_DIR"
    find "$CURSOR_WS_DIR" -type f -name '*.vscdb' -print0 2>/dev/null \
      | xargs -0 shasum -a 256 2>/dev/null \
      | sort
  } > "$out_dir/workspaceStorage_vscdb.sha256"

  {
    echo "# generated_at_utc=$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "# target=$CURSOR_EXT_DIR"
    find "$CURSOR_EXT_DIR" -type f -print0 2>/dev/null \
      | xargs -0 shasum -a 256 2>/dev/null \
      | sort
  } > "$out_dir/extensions.sha256"

  {
    echo "# generated_at_utc=$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "# target=$CURSOR_USER_DIR/settings.json"
    if [[ -f "$CURSOR_USER_DIR/settings.json" ]]; then
      shasum -a 256 "$CURSOR_USER_DIR/settings.json"
    fi
  } > "$out_dir/settings.sha256"

  {
    echo "# generated_at_utc=$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "# target=$CODEX_DIR"
    find "$CODEX_DIR" -maxdepth 1 -type f -print0 2>/dev/null \
      | xargs -0 shasum -a 256 2>/dev/null \
      | sort
  } > "$out_dir/codex_root.sha256"

  {
    echo "# generated_at_utc=$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "# focus_file=$CODEX_DIR/auth.json"
    if [[ -f "$CODEX_DIR/auth.json" ]]; then
      shasum -a 256 "$CODEX_DIR/auth.json"
      jq '{auth_mode, has_tokens:(.tokens!=null), token_fields:(.tokens|keys), last_refresh}' "$CODEX_DIR/auth.json" 2>/dev/null || true
    fi
  } > "$out_dir/codex_auth.summary"

  {
    echo "# generated_at_utc=$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "# target=$OPENAI_APP_DIR"
    find "$OPENAI_APP_DIR" -type f -print0 2>/dev/null \
      | xargs -0 shasum -a 256 2>/dev/null \
      | sort
  } > "$out_dir/openai_app_pairing.sha256"

  {
    echo "# generated_at_utc=$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    echo "# target=$CURSOR_LOGS_DIR (openai.chatgpt only)"
    find "$CURSOR_LOGS_DIR" -type f -path '*openai.chatgpt*' -name '*.log' -print0 2>/dev/null \
      | xargs -0 shasum -a 256 2>/dev/null \
      | sort
  } > "$out_dir/openai_logs.sha256"

  echo "snapshot written: $out_dir"
}

run_diff() {
  if [[ ! -d "$BEFORE_DIR" || ! -d "$AFTER_DIR" ]]; then
    echo "missing snapshots: run before and after first" >&2
    exit 1
  fi

  local out="$SNAP_DIR/diff_report.txt"
  : > "$out"

  for f in \
    globalStorage.sha256 \
    workspaceStorage_vscdb.sha256 \
    extensions.sha256 \
    settings.sha256 \
    codex_root.sha256 \
    codex_auth.summary \
    openai_app_pairing.sha256 \
    openai_logs.sha256
  do
    {
      echo "===== $f ====="
      diff -u "$BEFORE_DIR/$f" "$AFTER_DIR/$f" || true
      echo
    } >> "$out"
  done

  echo "diff report: $out"
  echo "changed files summary:" 
  rg -n '^[+-][^+-]' "$out" | head -n 200 || true
}

case "$MODE" in
  before) snapshot_one "$BEFORE_DIR" ;;
  after)  snapshot_one "$AFTER_DIR" ;;
  diff)   run_diff ;;
  *)
    echo "unknown mode: $MODE" >&2
    exit 1
    ;;
esac
