#!/usr/bin/env bash
# build the foreground spawn probe against this checkout's std and run it on a
# terminal of its own. without the hand over the child is stopped reading the
# terminal, and without the reclaim the parent is.
#
# usage: verify.sh [path-to-mach] [target]
set -euo pipefail

mach="${1:-mach}"
target="${2:-linux-x86_64}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$here"

"$mach" dep pull . --quiet
rm -rf out
"$mach" build . --target "$target"
python3 "$here/drive.py" "$here/out/$target/debug/bin/foreground_probe"
