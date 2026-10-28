#!/usr/bin/env bash
# Claude Code status line: model + context-window usage widget.
# Reads the status line JSON on stdin (see docs.claude.com statusline).
set -euo pipefail

input="$(cat)"

IFS=$'\t' read -r MODEL PCT USED MAX EXCEEDS < <(
  echo "$input" | jq -r '
    [ (.model.display_name // "?"),
      (.context_window.used_percentage // 0 | floor),
      (.context_window.total_input_tokens // 0),
      (.context_window.context_window_size // 200000),
      (.exceeds_200k_tokens // false)
    ] | @tsv'
)

# Human-readable token count (e.g. 15.5k / 200k).
human() {
  local n="$1"
  if [ "$n" -ge 1000000 ]; then
    awk -v n="$n" 'BEGIN{v=n/1000000; printf (v==int(v)?"%.0fM":"%.1fM"), v}'
  elif [ "$n" -ge 1000 ]; then
    awk -v n="$n" 'BEGIN{v=n/1000; printf (v==int(v)?"%.0fk":"%.1fk"), v}'
  else
    echo "$n"
  fi
}

# 10-segment bar.
WIDTH=10
FILLED=$(( PCT * WIDTH / 100 ))
[ "$FILLED" -gt "$WIDTH" ] && FILLED=$WIDTH
[ "$FILLED" -lt 0 ] && FILLED=0
EMPTY=$(( WIDTH - FILLED ))
BAR=""
for ((i=0;i<FILLED;i++)); do BAR+="█"; done
for ((i=0;i<EMPTY;i++));  do BAR+="░"; done

# Colour by pressure: green <60, yellow <85, red otherwise.
if [ "$PCT" -ge 85 ] || [ "$EXCEEDS" = "true" ]; then
  COL=$'\033[31m'      # red
elif [ "$PCT" -ge 60 ]; then
  COL=$'\033[33m'      # yellow
else
  COL=$'\033[32m'      # green
fi
DIM=$'\033[2m'
RESET=$'\033[0m'

printf '%s%s%s  %sctx %s %s%%%s %s(%s/%s)%s\n' \
  "$DIM" "$MODEL" "$RESET" \
  "$COL" "$BAR" "$PCT" "$RESET" \
  "$DIM" "$(human "$USED")" "$(human "$MAX")" "$RESET"
