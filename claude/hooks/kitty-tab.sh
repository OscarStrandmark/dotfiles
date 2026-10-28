#!/usr/bin/env bash
# Colors this Claude session's kitty tab: "attention" when Claude waits for the user, "clear" otherwise.
# Usage: kitty-tab.sh attention|clear   (hook JSON arrives on stdin)

[[ -n "$KITTY_WINDOW_ID" ]] && command -v kitty >/dev/null || exit 0

input=$(cat)

# Subagent tool calls (including background agents) must not clear the main session's attention color.
if [[ "$1" == clear ]] && [[ -n "$(jq -r '.agent_id // empty' <<<"$input" 2>/dev/null)" ]]; then
  exit 0
fi

case "$1" in
  attention) color='#D97757' ;;
  clear) color=none ;;
  *) exit 0 ;;
esac

kitty @ set-tab-color --match "window_id:$KITTY_WINDOW_ID" \
  active_bg="$color" inactive_bg="$color" >/dev/null 2>&1
exit 0
