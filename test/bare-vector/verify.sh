#!/usr/bin/env bash
# the vector state an entry with no operating system must turn on itself. a bare-metal
# program that computes in its target's widest vectors runs to its end under qemu on
# riscv64 and riscv32 with V and on x86_64 with AVX2, where loader.s hands it the machine
# in long mode, and as a uefi application where the firmware at OVMF_CODE exists. qemu
# emulates no AVX-512, so that image is only built.
#
# a machine whose vector state stayed off traps and never reports: the riscv harts loop at
# the trap vector until the timeout, and the x86_64 core resets, which ends qemu with 0.
#
# usage: verify.sh [mach]
set -euo pipefail

mach="${1:-mach}"
firmware="${OVMF_CODE:-/usr/share/edk2/x64/OVMF_CODE.4m.fd}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$here"

fail() { echo "FAIL: $1" >&2; exit 1; }

"$mach" dep pull . --quiet
for target in riscv64 riscv32 x86_64 x86_64-avx512 x86_64-uefi; do
    "$mach" build . -t "$target"
done

# the exit device's status for the code main reports
reported=$((42 * 2 + 1))

# run <what> <expected status> <command...>
run() {
    local what="$1" want="$2" code=0
    shift 2
    timeout 60 "$@" -display none -serial none -monitor none -nodefaults -no-reboot || code=$?
    [ "$code" = "$want" ] || fail "$what: the program did not reach its end (qemu exited $code, not $want)"
    echo "OK: $what"
}

for arch in riscv64 riscv32; do
    run "$arch computes with V" 0 "qemu-system-$arch" -M virt -cpu max -bios none \
        -kernel "out/$arch/debug/bare_vector"
done

image="out/x86_64/debug/bare_vector"
entry="$(readelf -h "$image" | sed -n 's/.*Entry point address: *//p')"
as --32 loader.s -o out/loader.o
ld -m elf_i386 -Ttext 0x100000 --defsym "entry=$entry" out/loader.o -o out/loader
run "x86_64 computes with AVX2" "$reported" qemu-system-x86_64 -cpu max -m 64 \
    -device isa-debug-exit,iobase=0xf4,iosize=4 -kernel out/loader -device "loader,file=$image"

if [ -f "$firmware" ]; then
    rm -rf out/esp
    mkdir -p out/esp/EFI/BOOT
    cp out/x86_64-uefi/debug/bare_vector.efi out/esp/EFI/BOOT/BOOTX64.EFI
    run "x86_64 uefi computes with AVX2" "$reported" qemu-system-x86_64 -cpu max -m 256 \
        -device isa-debug-exit,iobase=0xf4,iosize=4 \
        -drive "if=pflash,format=raw,readonly=on,file=$firmware" -drive "format=raw,file=fat:rw:out/esp"
else
    echo "SKIP: no uefi firmware at $firmware"
fi
