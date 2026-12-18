#!/bin/bash
# Arrange labeled hc workers in this Herdr tab by rewriting the tab's layout in
# this machine's core document `herdr-app`. For machines without the herdr-app
# CLI, such as a core that a Herdr window on another computer connects to.
#
#   arrange-workers-doc.sh --check                       exit 0 if usable here
#   arrange-workers-doc.sh [--left <share>] <unit>...    units in plan order
#
# The workers must already carry this tab's herdr.space/herdr.tab labels. The
# script waits until Herdr has adopted every one into the tab, then replaces
# only this tab's root: unlisted panes stay on the left (share --left, default
# 0.5) and the listed workers form one right column, top to bottom, with equal
# heights. Panes left in that column by an earlier run stay below the listed
# workers, so no pane is dropped. The write is version-checked and retried.
#
# The `herdr-app` document is Herdr's own storage, not a documented interface.
# If it does not have the expected shape, the script changes nothing and
# exits 1, leaving Herdr's default placement.
#
# Kept as a script, not inline in SKILL.md: Claude Code substitutes positional
# arguments ($1, $2, ...) in a skill body with the invocation's arguments.
set -u

usage() {
    echo "usage: $(basename "$0") --check | [--left <share>] <unit>..." >&2
    exit 2
}

check=0
left=0.5
while [ "$#" -gt 0 ]; do
    case $1 in
    --check) check=1; shift ;;
    --left) [ "$#" -ge 2 ] || usage; left=$2; shift 2 ;;
    --) shift; break ;;
    -*) usage ;;
    *) break ;;
    esac
done
if ! share=$(jq -en --arg l "$left" '$l | tonumber | select(. > 0 and . < 1)' 2>/dev/null); then
    echo "--left must be a number between 0 and 1: $left" >&2
    exit 2
fi
left=$share
[ "$check" = 1 ] || [ "$#" -ge 1 ] || usage

if [ -z "${HC_TERMINAL_ID:-}" ]; then
    echo "HC_TERMINAL_ID is not set" >&2
    exit 2
fi
self=$(hc get "$HC_TERMINAL_ID" --json)
tab=$(jq -r '.labels["herdr.tab"] // empty' <<<"$self")
me=$(jq -r '.address // empty' <<<"$self")
if [ -z "$tab" ] || [ -z "$me" ]; then
    echo "this terminal has no herdr.tab label" >&2
    exit 2
fi

doc_get() {
    echo '{"jsonrpc":"2.0","id":1,"method":"doc.get","params":{"name":"herdr-app"}}' | hc connect
}

# The tab must appear exactly once, as a container root holding this session.
tab_ok() {
    jq -e --arg tab "$tab" --arg me "$me" '
        [.result.value.spaces[]?.tabs[]? | select(.id == $tab)]
        | length == 1 and (.[0].root.children | type) == "array"
          and any(.[0].root | .. | objects; .type == "block" and .content.terminal? == $me)
    ' >/dev/null 2>&1
}

if [ "$check" = 1 ]; then
    doc_get | tab_ok && exit 0
    echo "this tab is not in the core's herdr-app document" >&2
    exit 1
fi

# The document holds terminal addresses, not names.
addrs=()
for unit in "$@"; do
    a=$(hc get "$unit" --json 2>/dev/null | jq -r '.address // empty')
    if [ -z "$a" ]; then
        echo "unknown unit: $unit" >&2
        exit 1
    fi
    if [ "$a" = "$me" ]; then
        echo "a unit cannot be this session: $unit" >&2
        exit 1
    fi
    addrs+=("$a")
done
workers=$(printf '%s\n' "${addrs[@]}" | jq -R . | jq -sc .)

# Builds the doc.set request, or exits 3 when a worker is not adopted yet and
# 4 when the result would not keep exactly the same panes.
build='
def blocks: [.. | objects | select(.type == "block")];
def listed($w): .type == "block" and (.content.terminal? as $t | $t != null and any($w[]; . == $t));
# Remove the listed workers and the old worker column; collapse containers
# left with one child, keeping the container size.
def strip($w; $col):
    if listed($w) then empty
    elif .id == $col then empty
    elif (.children | type) == "array" then
        .children = [.children[] | strip($w; $col)]
        | if (.children | length) == 0 then empty
          elif (.children | length) == 1 then
              .children[0] + (if has("size") then {size} else {} end)
          else . end
    else . end;

.result as $r
| ($r.value.spaces[].tabs[] | select(.id == $tab) | .root) as $root
| ($root | blocks) as $all
| [$w[] as $t | first($all[] | select(.content.terminal? == $t)) // null] as $found
| if any($found[]; . == null) then "" | halt_error(3) else . end
| [$root | .. | objects | select(.id? == $col) | blocks[] | select(listed($w) | not)] as $extra
| ([$root | strip($w; $col)] | first // null) as $rest
| if $rest == null then "" | halt_error(4) else . end
| {id: $tab, type: "row", children: [
    ($rest | if .id == $tab then .id = ("orch-main-" + $tab) else . end
           | .size = {weight: $left}),
    {id: $col, type: "column", size: {weight: (1 - $left)},
     children: [($found + $extra)[] | .size = {weight: 1}]}
  ]} as $new
| if ([$all[].id] | sort) != ([$new | blocks[].id] | sort) then "" | halt_error(4) else . end
| ($r.value | (.spaces[].tabs[] | select(.id == $tab) | .root) = $new) as $v
| {jsonrpc: "2.0", id: 2, method: "doc.set",
   params: {name: "herdr-app", version: $r.version, value: $v}}
'

col="orch-col-$tab"
tries=0
while :; do
    tries=$((tries + 1))
    doc=$(doc_get)
    if ! tab_ok <<<"$doc"; then
        echo "this tab is not in the core's herdr-app document; layout unchanged" >&2
        exit 1
    fi
    req=$(jq -c --arg tab "$tab" --arg col "$col" --argjson w "$workers" \
        --argjson left "$left" "$build" <<<"$doc")
    rc=$?
    if [ "$rc" = 3 ] && [ "$tries" -lt 40 ]; then
        sleep 0.5 # Herdr adopts a labeled terminal shortly after hc run.
        continue
    fi
    if [ "$rc" = 3 ]; then
        echo "not every worker appeared in this tab; layout unchanged" >&2
        exit 1
    fi
    if [ "$rc" != 0 ]; then
        echo "unexpected layout document; layout unchanged" >&2
        exit 1
    fi
    reply=$(hc connect <<<"$req")
    if jq -e '.result.version' >/dev/null 2>&1 <<<"$reply"; then
        echo "arranged ${#addrs[@]} worker(s) in the right column: ${addrs[*]} (left $left)"
        exit 0
    fi
    if [ "$tries" -ge 40 ]; then
        echo "layout write failed: $(jq -c '.error // .' <<<"$reply")" >&2
        exit 1
    fi
    sleep 0.2 # The document changed since it was read; read it again.
done
