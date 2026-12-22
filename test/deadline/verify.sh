#!/usr/bin/env bash
# a deadline is a monotonic time.Instant. a wall-clock time.Time handed to any
# deadline surface must fail to build, which the in-process suite cannot show.
#
# usage: verify.sh [path-to-mach]   (defaults to `mach` on PATH)
set -euo pipefail

mach="${1:-mach}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

fail() { echo "FAIL: $1" >&2; exit 1; }

"$mach" dep pull "$here" --quiet

cd "$here"
set +e
report="$("$mach" build . --report lines 2>&1)"
code=$?
set -e
[ "$code" -ne 0 ] || fail "a wall-clock Time was accepted as a deadline"

# each surface is refused at its own line, matched by diagnostic code and not by its wording
refusals=0
for call in 'cancel.make_root(scope' 'cancel.expire(scope, wall)' \
    'runtime.submit_timer(r, wall, 0)' 'time.remaining(wall)'; do
    line="$(grep -nF "$call" src/refusals.mach | cut -d: -f1)"
    [ -n "$line" ] || fail "src/refusals.mach has no $call"
    grep -qE "^diagnostic.*\scode=type\.mismatch\s.*\sprimary\.file=src/refusals\.mach\s+primary\.line=$line\s" <<< "$report" \
        || { echo "$report" >&2; fail "no type mismatch at $call"; }
    refusals=$((refusals + 1))
done
[ "$(grep -cE '^diagnostic.*\sseverity=error\s' <<< "$report")" = "$refusals" ] \
    || { echo "$report" >&2; fail "the fixture has errors besides the four refusals"; }
echo "OK: a wall-clock Time is refused by every deadline surface"
