[std](../README.md) / [simd](README.md) / **unit**

# std.simd.unit

what the build's vector unit computes over the 128-bit lane types

each fact is 1 where mirl packs those operations on the build's target, so a
std.simd function gated on `$mach.build.simd == $mach.simd.scalarize` or its
fact never reaches a scalar expansion a `simd = "require"` build refuses.
riscv V packs no rounding and no ieee minimum or maximum yet (mirl#1151), and
wasm simd128 has no fused multiply-add. riscv32 with V cannot be built yet
(mirl#1154), so it claims nothing.

Source: [`src/simd/unit.mach`](../../../src/simd/unit.mach)

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `LANES` | `u1` | `1` where `$mach.build.arch == $mach.arch.x86_64`; `1` where `$mach.build.arch == $mach.arch.aarch64 \|\| $mach.build.arch == $mach.arch.arm64e \|\| $mach.build.arch == $mach.arch.arm64ec`; `$mach.build.ext.v == 1` where `$mach.build.arch == $mach.arch.riscv64`; `$mach.build.ext.simd128 == 1` where `$mach.build.arch == $mach.arch.wasm32`; `0` otherwise | integer and float lane arithmetic, widening, sqrt, abs, copysign and the number min and max |
| `ROUNDS` | `u1` | `$mach.build.ext.sse41 == 1` where `$mach.build.arch == $mach.arch.x86_64`; `1` where `$mach.build.arch == $mach.arch.aarch64 \|\| $mach.build.arch == $mach.arch.arm64e \|\| $mach.build.arch == $mach.arch.arm64ec`; `0` where `$mach.build.arch == $mach.arch.riscv64`; `$mach.build.ext.simd128 == 1` where `$mach.build.arch == $mach.arch.wasm32`; `0` otherwise | floor, ceil, trunc and round to even |
| `FUSES` | `u1` | `$mach.build.ext.fma == 1` where `$mach.build.arch == $mach.arch.x86_64`; `1` where `$mach.build.arch == $mach.arch.aarch64 \|\| $mach.build.arch == $mach.arch.arm64e \|\| $mach.build.arch == $mach.arch.arm64ec`; `$mach.build.ext.v == 1` where `$mach.build.arch == $mach.arch.riscv64`; `0` where `$mach.build.arch == $mach.arch.wasm32`; `0` otherwise | fused multiply-add |
| `ORDERS` | `u1` | `1` where `$mach.build.arch == $mach.arch.x86_64`; `1` where `$mach.build.arch == $mach.arch.aarch64 \|\| $mach.build.arch == $mach.arch.arm64e \|\| $mach.build.arch == $mach.arch.arm64ec`; `0` where `$mach.build.arch == $mach.arch.riscv64`; `$mach.build.ext.simd128 == 1` where `$mach.build.arch == $mach.arch.wasm32`; `0` otherwise | ieee minimum and maximum |

