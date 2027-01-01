#!/usr/bin/env bash
# std.system.cpu's aes, carry-less multiply, sha and, on x86_64, avx and fma fields against the host.
# mach-crypto's sha256 picks its backend from the sha field (a unit test there pins
# that), so this is also the check that the backend choice matches the processor.
#
# the probe program prints what std.system.cpu.features() reports and what
# os.cpu_features reads. both must match the OS's own view of the processor:
# /proc/cpuinfo on linux, sysctl on darwin. windows has no OS view of these x86
# bits, so there the two answers must agree and hold across runs.
#
# on a linux host with qemu-user on the path, the x86_64 probe also runs under
# `qemu-x86_64 -cpu max` (both present) and `-cpu qemu64` (both absent, read
# false with no error, avx, avx2 and fma too, and `-cpu max,-xsave` reads avx,
# avx2 and fma false because no OS saves ymm state there), and the arm64 probe
# under `qemu-aarch64 -cpu max`. no
# qemu aarch64 model lacks AES, so the arm64 false case is not exercised.
#
# a build that selects an extension starts only on a processor that has it
# (std.runtime.require). the builds for linux-x86_64-aes, -fma and -v3 and for
# linux-aarch64-lse and linux-riscv64-zvkned print what a lesser qemu model
# lacks and end with status 126, and run on one that has it all.
#
# usage: verify.sh <mach> <target>
set -euo pipefail

mach="${1:-mach}"
target="${2:-linux-x86_64}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$here"

fail() { echo "FAIL: $1" >&2; exit 1; }

rm -rf dep out
"$mach" dep pull . --quiet

case "$target" in
    *x86_64) names=(aes pclmul sha avx avx2 avx512f fma) ;;
    *) names=(aes pmull sha2) ;;
esac
lacks="extensions this processor lacks:"

build() {
    "$mach" build . --target "$1" >/dev/null
    local bin
    bin="$(find "out/$1" -name 'cpu' -type f -print -quit)"
    [ -z "$bin" ] && bin="$(find "out/$1" -name 'cpu.exe' -type f -print -quit)"
    [ -n "$bin" ] || fail "no probe binary for $1"
    echo "$bin"
}

# the probe's answer without its sha, avx and fma fields, which the crypto checks do not pin
crypto() {
    sed -E 's/ sha2?=[01]//g; s/ avx[0-9a-z]*=[01]//g; s/ fma=[01]//g' <<<"$(probe "$@")"
}

# the probe's avx and fma fields alone
vectors() {
    sed -E 's/(^|\|)[^|]*(avx=)/\1\2/g' <<<"$(probe "$@")"
}

# runs the probe and prints "<features line>|<probed line>"
probe() {
    local out code
    set +e
    out="$("$@")"
    code=$?
    set -e
    [ "$code" -eq 0 ] || fail "probe exited $code under: $*"
    local have probed
    have="$(echo "$out" | tr -d '\r' | sed -n 's/^features //p')"
    probed="$(echo "$out" | tr -d '\r' | sed -n 's/^probed //p')"
    [ -n "$have" ] && [ -n "$probed" ] || fail "no probe output under: $*"
    echo "$have|$probed"
}

# a build that selects an extension ends with status 126 and the message where the
# processor lacks it
# ---
# $1:  the message after "this program needs "
# $2-: the command
refused() {
    local message="this program needs $1" out code
    shift
    set +e
    out="$("$@" 2>&1 >/dev/null)"
    code=$?
    set -e
    [ "$code" -eq 126 ] || fail "exit $code, not 126, under: $*"
    [ "$out" = "$message" ] || fail "said '$out', not '$message', under: $*"
    echo "OK: $* says: $out"
}

# the expected "a=0 b=1" line from the OS's own view
os_view() {
    local flags=() line=""
    case "$target" in
        linux-x86_64)
            grep -qw aes /proc/cpuinfo && flags+=(1) || flags+=(0)
            grep -qw pclmulqdq /proc/cpuinfo && flags+=(1) || flags+=(0)
            grep -qw sha_ni /proc/cpuinfo && flags+=(1) || flags+=(0)
            grep -qw avx /proc/cpuinfo && flags+=(1) || flags+=(0)
            grep -qw avx2 /proc/cpuinfo && flags+=(1) || flags+=(0)
            grep -qw avx512f /proc/cpuinfo && flags+=(1) || flags+=(0)
            grep -qw fma /proc/cpuinfo && flags+=(1) || flags+=(0) ;;
        linux-aarch64)
            grep -qw aes /proc/cpuinfo && flags+=(1) || flags+=(0)
            grep -qw pmull /proc/cpuinfo && flags+=(1) || flags+=(0)
            grep -qw sha2 /proc/cpuinfo && flags+=(1) || flags+=(0) ;;
        darwin-aarch64)
            [ "$(sysctl -n hw.optional.arm.FEAT_AES 2>/dev/null || echo 0)" = 1 ] && flags+=(1) || flags+=(0)
            [ "$(sysctl -n hw.optional.arm.FEAT_PMULL 2>/dev/null || echo 0)" = 1 ] && flags+=(1) || flags+=(0)
            [ "$(sysctl -n hw.optional.arm.FEAT_SHA256 2>/dev/null || echo 0)" = 1 ] && flags+=(1) || flags+=(0) ;;
        darwin-x86_64)
            sysctl -n machdep.cpu.features | grep -qw AES && flags+=(1) || flags+=(0)
            sysctl -n machdep.cpu.features | grep -qw PCLMULQDQ && flags+=(1) || flags+=(0)
            { sysctl -n machdep.cpu.leaf7_features 2>/dev/null || true; } | grep -qw SHA && flags+=(1) || flags+=(0)
            [ "$(sysctl -n hw.optional.avx1_0 2>/dev/null || echo 0)" = 1 ] && flags+=(1) || flags+=(0)
            [ "$(sysctl -n hw.optional.avx2_0 2>/dev/null || echo 0)" = 1 ] && flags+=(1) || flags+=(0)
            [ "$(sysctl -n hw.optional.avx512f 2>/dev/null || echo 0)" = 1 ] && flags+=(1) || flags+=(0)
            sysctl -n machdep.cpu.features | grep -qw FMA && flags+=(1) || flags+=(0) ;;
        *) return 0 ;;
    esac
    local i
    for i in "${!names[@]}"; do
        line+="${line:+ }${names[$i]}=${flags[$i]}"
    done
    echo "$line"
}

bin="$(build "$target")"
first="$(probe "$bin")"
have="${first%%|*}" probed="${first##*|}"
echo "$target: features $have, probed $probed"
[ "$have" = "$probed" ] || fail "features() and the OS probe disagree on $target: $have vs $probed"
[ "$(probe "$bin")" = "$first" ] || fail "a second run on $target reports differently"
expected="$(os_view)"
if [ -n "$expected" ]; then
    [ "$have" = "$expected" ] || fail "$target reports $have but the OS reports $expected"
    echo "OK: $target matches the OS ($expected)"
else
    echo "OK: $target is consistent across the probe, features() and a second run (no OS view of these bits)"
fi

# qemu models where this host can run them
if [ "$target" = linux-x86_64 ] && command -v qemu-x86_64 >/dev/null; then
    [ "$(crypto qemu-x86_64 -cpu max "$bin")" = "aes=1 pclmul=1|aes=1 pclmul=1" ] \
        || fail "qemu-x86_64 -cpu max does not report aes and pclmul"
    echo "OK: qemu-x86_64 -cpu max reports aes=1 pclmul=1"
    [ "$(crypto qemu-x86_64 -cpu qemu64 "$bin")" = "aes=0 pclmul=0|aes=0 pclmul=0" ] \
        || fail "qemu-x86_64 -cpu qemu64 does not read aes and pclmul absent"
    echo "OK: qemu-x86_64 -cpu qemu64 reads aes=0 pclmul=0 without error"
    [ "$(vectors qemu-x86_64 -cpu qemu64 "$bin")" = "avx=0 avx2=0 avx512f=0 fma=0|avx=0 avx2=0 avx512f=0 fma=0" ] \
        || fail "qemu-x86_64 -cpu qemu64 does not read avx, avx2, avx512f and fma absent"
    echo "OK: qemu-x86_64 -cpu qemu64 reads avx=0 avx2=0 avx512f=0 fma=0"
    [ "$(vectors qemu-x86_64 -cpu max "$bin")" = "avx=1 avx2=1 avx512f=0 fma=1|avx=1 avx2=1 avx512f=0 fma=1" ] \
        || fail "qemu-x86_64 -cpu max does not report avx, avx2 and fma"
    echo "OK: qemu-x86_64 -cpu max reports avx=1 avx2=1 fma=1"
    [ "$(vectors qemu-x86_64 -cpu max,-xsave "$bin")" = "avx=0 avx2=0 avx512f=0 fma=0|avx=0 avx2=0 avx512f=0 fma=0" ] \
        || fail "qemu-x86_64 -cpu max,-xsave reports avx or fma without osxsave"
    echo "OK: qemu-x86_64 -cpu max,-xsave reads avx=0 avx2=0 fma=0, the processor has them but no OS saves ymm"
    [ "$(vectors qemu-x86_64 -cpu max,-fma "$bin")" = "avx=1 avx2=1 avx512f=0 fma=0|avx=1 avx2=1 avx512f=0 fma=0" ] \
        || fail "qemu-x86_64 -cpu max,-fma reports fma"
    echo "OK: qemu-x86_64 -cpu max,-fma reads fma=0 beside avx=1, so fma is its own bit"

    fused="$(build linux-x86_64-fma)"
    refused "$lacks fma" qemu-x86_64 -cpu max,-fma "$fused"
    probe qemu-x86_64 -cpu max "$fused" >/dev/null
    echo "OK: a build selecting fma runs under max"

    aes="$(build linux-x86_64-aes)"
    refused "$lacks pclmul, aes" qemu-x86_64 -cpu qemu64 "$aes"
    probe qemu-x86_64 -cpu max "$aes" >/dev/null
    echo "OK: a build selecting aes and pclmul runs under max"

    # the processor has avx, and no system saves its registers
    level="$(build linux-x86_64-v3)"
    refused "an x86-64-v3 processor, and this one lacks fma, movbe, xsave, osxsave, avx, f16c, bmi1, avx2, bmi2, lzcnt" \
        qemu-x86_64 -cpu Nehalem "$level"
    refused "an x86-64-v3 processor, and this one lacks fma, xsave, osxsave, avx, f16c, avx2" \
        qemu-x86_64 -cpu max,-xsave "$level"
    probe qemu-x86_64 -cpu max "$level" >/dev/null
    echo "OK: a build selecting x86-64-v3 runs under max"
fi
if [ "$target" = linux-x86_64 ] && command -v qemu-aarch64 >/dev/null; then
    arm="$(build linux-aarch64)"
    [ "$(crypto qemu-aarch64 -cpu max "$arm")" = "aes=1 pmull=1|aes=1 pmull=1" ] \
        || fail "qemu-aarch64 -cpu max does not report aes and pmull"
    echo "OK: qemu-aarch64 -cpu max reports aes=1 pmull=1"

    lse="$(build linux-aarch64-lse)"
    refused "$lacks FEAT_LSE" qemu-aarch64 -cpu cortex-a53 "$lse"
    probe qemu-aarch64 -cpu neoverse-n1 "$lse" >/dev/null
    echo "OK: a build selecting lse runs under neoverse-n1"
fi
if [ "$target" = linux-x86_64 ] && command -v qemu-riscv64 >/dev/null; then
    vector="$(build linux-riscv64-zvkned)"
    refused "$lacks zvkned, zve32x" qemu-riscv64 -cpu rv64 -r 6.11 "$vector"
    # a kernel older than the bit does not say, so nothing is refused
    qemu-riscv64 -cpu rv64 -r 6.7 "$vector" >/dev/null || fail "a 6.7 kernel's silence about zvkned refuses the program"
    qemu-riscv64 -cpu max "$vector" >/dev/null || fail "qemu-riscv64 -cpu max does not run a build selecting zvkned"
    echo "OK: a build selecting zvkned runs under max, and on a kernel that cannot tell"
fi
