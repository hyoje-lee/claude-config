#!/bin/bash
# Attach unlabeled hc workers to this Herdr tab as one right column beside the
# orchestrator ($HC_TERMINAL_ID), stacked top to bottom in the given order.
#
#   attach-workers.sh <unit>...   (units in plan order)
#
# The column is split by halves, not always at the lowest pane, so rows differ
# by at most a factor of two. Each attach is retried briefly, because Herdr may
# not know a terminal yet right after `hc run`. Focus returns to the
# orchestrator at the end. Exits 1 if any attach failed.
#
# Kept as a script, not inline in SKILL.md: Claude Code substitutes positional
# arguments ($1, $2, ...) in a skill body with the invocation's arguments.
set -u

if [ "$#" -lt 1 ]; then
    echo "usage: $(basename "$0") <unit>..." >&2
    exit 2
fi
if [ -z "${HC_TERMINAL_ID:-}" ]; then
    echo "HC_TERMINAL_ID is not set" >&2
    exit 2
fi

tab=$(hc get "$HC_TERMINAL_ID" --json | jq -r '.labels["herdr.tab"] // empty')
if [ -z "$tab" ]; then
    echo "this terminal has no herdr.tab label" >&2
    exit 2
fi

# herdr-app needs terminal addresses, not names.
addr=()
for unit in "$@"; do
    a=$(hc get "$unit" --json 2>/dev/null | jq -r '.address // empty')
    if [ -z "$a" ]; then
        echo "unknown unit: $unit" >&2
        exit 1
    fi
    addr+=("$a")
done

failed=0

# keep <target address> <worker address> <right|down>
keep() {
    local target=$1 worker=$2 place=$3 reply
    for _ in 1 2 3 4 5 6 7 8 9 10; do
        # terminal.keep splits the focused pane, so focus the target right before it.
        if herdr-app do pane.focus --terminal "$target" >/dev/null 2>&1 &&
            reply=$(herdr-app do terminal.keep --terminal "$worker" --place "$place" 2>/dev/null) &&
            [ "$(jq -r '.tab // empty' <<<"$reply")" = "$tab" ]; then
            echo "attached $worker $place of $target"
            return 0
        fi
        sleep 0.5
    done
    echo "attach failed: $worker ($place of $target)" >&2
    failed=1
    return 1
}

# stack <lo> <hi>: the pane of addr[lo] holds rows lo..hi; split off the second half.
stack() {
    local lo=$1 hi=$2 mid
    [ "$hi" -le "$lo" ] && return 0
    mid=$((lo + (hi - lo + 2) / 2))
    keep "${addr[$lo]}" "${addr[$mid]}" down
    stack "$lo" $((mid - 1))
    stack "$mid" "$hi"
}

if keep "$HC_TERMINAL_ID" "${addr[0]}" right; then
    stack 0 $((${#addr[@]} - 1))
fi
herdr-app do pane.focus --terminal "$HC_TERMINAL_ID" >/dev/null
exit "$failed"
