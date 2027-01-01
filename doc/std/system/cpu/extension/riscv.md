[std](../../../README.md) / [system](../../README.md) / [cpu](../README.md) / [extension](README.md) / **riscv**

# std.system.cpu.extension.riscv

the riscv extensions linux answers for, and where

`std.system.cpu.extension` reads every row as it runs, and the check before main
(std.runtime.require) reads the rows the build selects. the single letters of the base every
linux has are `std.system.cpu.features`' own.

the names are masc's, the compiler's own, so a row whose name the compiler drops or
renames fails to compile. the bits are those of riscv_hwprobe's RISCV_HWPROBE_KEY_IMA_EXT_0
(arch/riscv/include/uapi/asm/hwprobe.h).

a zero bit means the processor lacks the extension only on a kernel that knows it, so each
row says which did first, by the headers of 4.19 to 7.4. 4.19 stands for every kernel up to
it. what has no row is not asked about and not checked:
- i, m, a, f, d, c, zicsr and zifencei, the base linux itself needs, and what a and c are
  made of: zaamo, zalrsc, zca, zcd and zcf
- hints, which fault nowhere, and promises about what another instruction does: zicbop,
  zihintntl, zihintpause, zkt, zvkt, ztso and the rows of RISCV_HWPROBE_KEY_IMA_EXT_1
- what the system grants: supm, zicfilp and zicfiss
- zalasr, zilsd and zclsd, which qemu's user mode runs without reporting
- what linux has no bit for

it imports nothing bound to an operating system.

Source: [`src/system/cpu/extension/riscv.mach`](../../../../../src/system/cpu/extension/riscv.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Row`](#row) | `rec` | one extension and where linux answers for it |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `ROWS` | `[46]Row` | `[46]Row{...}` | every extension, in the order of its word and bit |
| `COUNT` | `u64` | `46` | how many rows there are |
| `SELECTED` | `u32` | `$mach.build.ext.v::u32 + $mach.build.ext.zba::u32 + $mach.build.ext.zbb::u32 + $mach.build.ext.zbs::u32 + $mach.build.ext.zicboz::u32 + $mach.build.ext.zbc::u32 + $mach.build.ext.zbkb::u32 + $mach.build.ext.zbkc::u32 + $mach.build.ext.zbkx::u32 + $mach.build.ext.zknd::u32 + $mach.build.ext.zkne::u32 + $mach.build.ext.zknh::u32 + $mach.build.ext.zksed::u32 + $mach.build.ext.zksh::u32 + $mach.build.ext.zvbb::u32 + $mach.build.ext.zvbc::u32 + $mach.build.ext.zvkb::u32 + $mach.build.ext.zvkg::u32 + $mach.build.ext.zvkned::u32 + $mach.build.ext.zvknha::u32 + $mach.build.ext.zvknhb::u32 + $mach.build.ext.zvksed::u32 + $mach.build.ext.zvksh::u32 + $mach.build.ext.zfh::u32 + $mach.build.ext.zfhmin::u32 + $mach.build.ext.zvfh::u32 + $mach.build.ext.zvfhmin::u32 + $mach.build.ext.zfa::u32 + $mach.build.ext.zacas::u32 + $mach.build.ext.zicond::u32 + $mach.build.ext.zve32x::u32 + $mach.build.ext.zve32f::u32 + $mach.build.ext.zve64x::u32 + $mach.build.ext.zve64f::u32 + $mach.build.ext.zve64d::u32 + $mach.build.ext.zimop::u32 + $mach.build.ext.zcb::u32 + $mach.build.ext.zcmop::u32 + $mach.build.ext.zawrs::u32 + $mach.build.ext.zicntr::u32 + $mach.build.ext.zihpm::u32 + $mach.build.ext.zfbfmin::u32 + $mach.build.ext.zvfbfmin::u32 + $mach.build.ext.zvfbfwma::u32 + $mach.build.ext.zicbom::u32 + $mach.build.ext.zabha::u32` | how many of the rows the build selects |

## Types

### Row

```mach
pub rec Row {
    name:     [20]u8;
    since:    u16;
    word:     u8;
    selected: u1;
    mask:     u64;
}
```

one extension and where linux answers for it. the check reads the rows from asm, by the
offsets `require__the_rows_lie_where_the_check_reads_them` holds

| Field | Type | |
| :--- | :--- | :--- |
| `name` | `[20]u8` | the compiler's name, filled with spaces to its size |
| `since` | `u16` | the first kernel that answers for it, its major version times 256 and its minor |
| `word` | `u8` | the word of the answer, an index into what `os.cpu_words` reads |
| `selected` | `u1` | whether the build selects it |
| `mask` | `u64` | the bit of the word |

