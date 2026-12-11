#!/usr/bin/env bash
choice=$(cliphist list | anyrun --plugins libstdin.so --show-results-immediately true --hide-icons true --max-entries 15)
[ -z "$choice" ] && exit 0

half=$(( ${#choice} / 2 ))
if (( ${#choice} % 2 == 0 )) && [ "${choice:0:half}" = "${choice:half}" ]; then
    choice=${choice:0:half}
fi

printf '%s' "$choice" | cliphist decode | wl-copy
