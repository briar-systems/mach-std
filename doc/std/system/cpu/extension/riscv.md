[std](../../../README.md) / [system](../../README.md) / [cpu](../README.md) / [extension](README.md) / **riscv**

# std.system.cpu.extension.riscv

the riscv extensions linux answers for, and where

`std.system.cpu.extension` reads every row as it runs, and the check before main
(std.runtime.require) reads the rows the build needs. the single letters of the base every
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
| `ROWS` | `[_]Row` | `[_]Row{...}` | every extension, in the order of its word and bit |
| `COUNT` | `u64` | `$length_of(ROWS)` | how many rows there are |
| `NEEDED` | `u32` | `TERMS % ROW` | how many of the rows the build needs |

## Types

### Row

```mach
pub rec Row {
    name:   [20]u8;
    since:  u16;
    word:   u8;
    needed: u1;
    mask:   u64;
}
```

one extension and where linux answers for it. the check reads the rows from asm, by the
offsets `require__the_rows_lie_where_the_check_reads_them` holds

| Field | Type | |
| :--- | :--- | :--- |
| `name` | `[20]u8` | the compiler's name, filled with spaces to its size |
| `since` | `u16` | the first kernel that answers for it, its major version times 256 and its minor |
| `word` | `u8` | the word of the answer, an index into what `os.cpu_words` reads |
| `needed` | `u1` | whether the build selects it and the system's floor does not hold it |
| `mask` | `u64` | the bit of the word |

