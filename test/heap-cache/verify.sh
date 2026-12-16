#!/usr/bin/env bash
set -euo pipefail

mach="${1:-mach}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

"$mach" dep pull "$here" --quiet
"$mach" build "$here" --profile release --quiet
"$mach" run "$here" --profile release
