#!/usr/bin/env bash
# Ask Gemini (via the Antigravity CLI, `agy`) a one-shot question and print the answer.
# Uses the owner's Google AI Pro sign-in held by agy. Read-only by default (--mode plan).
#
# Usage: ask-gemini.sh [-m MODEL] [-t SECONDS] [-C DIR] [--allow-edits] "prompt"
#        echo "prompt" | ask-gemini.sh [...] -
set -euo pipefail

AGY="${AGY_BIN:-$HOME/.local/bin/agy}"
MODEL="gemini-4-neon-high"
TIMEOUT=600
DIR="$PWD"
MODE="plan"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -m|--model) MODEL="$2"; shift 2 ;;
    -t|--timeout) TIMEOUT="$2"; shift 2 ;;
    -C|--dir) DIR="$2"; shift 2 ;;
    --allow-edits) MODE="auto"; shift ;;
    -h|--help) sed -n '2,7p' "$0"; exit 0 ;;
    -) PROMPT="$(cat)"; shift ;;
    *) PROMPT="$1"; shift ;;
  esac
done

[[ -n "${PROMPT:-}" ]] || { echo "ask-gemini: no prompt given" >&2; exit 2; }
[[ -x "$AGY" ]] || { echo "ask-gemini: agy not found at $AGY" >&2; exit 127; }

cd "$DIR"
# </dev/null: agy -p can hang waiting on stdin when it isn't a TTY (antigravity-cli#318).
OUT="$(timeout $((TIMEOUT + 30)) "$AGY" -p "$PROMPT" \
  --model "$MODEL" --mode "$MODE" --output-format json \
  --print-timeout "${TIMEOUT}s" </dev/null)" || {
  rc=$?
  echo "ask-gemini: agy exited $rc" >&2
  [[ -n "${OUT:-}" ]] && echo "$OUT" >&2
  exit "$rc"
}

python3 -I -c '
import json, sys
d = json.loads(sys.stdin.read())
if d.get("status") != "SUCCESS":
    print("ask-gemini: status=%s error=%s" % (d.get("status"), d.get("error")), file=sys.stderr)
    sys.exit(1)
print(d.get("response", "").rstrip())
u = d.get("usage", {})
denied = d.get("denied_actions")
meta = "[gemini: %s turns, %.0fs, %s tokens%s]" % (
    d.get("num_turns"), d.get("duration_seconds", 0), u.get("total_tokens"),
    ", denied: " + ", ".join(a.get("display_name", "?") for a in denied) if denied else "")
print(meta, file=sys.stderr)
' <<<"$OUT"
