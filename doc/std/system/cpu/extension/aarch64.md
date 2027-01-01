[std](../../../README.md) / [system](../../README.md) / [cpu](../README.md) / [extension](README.md) / **aarch64**

# std.system.cpu.extension.aarch64

the aarch64 extensions linux answers for, and where

this is the one place std states an AT_HWCAP bit of an extension.
`std.system.cpu.extension` reads every row as it runs, `os.cpu_features` takes the bits of
its fields from here, and the check before main (std.runtime.require) reads the rows the
build needs.

the names are masc's, the compiler's own, so a row whose name the compiler drops or
renames fails to compile. the bits are linux's (arch/arm64/include/uapi/asm/hwcap.h), and
the feature each stands for is the one Documentation/arch/arm64/elf_hwcaps.rst names by its
id register field. darwin is asked by the same names, `hw.optional.arm.<name>`.

a zero bit means the processor lacks the extension only on a kernel that knows it, so each
row says which did first, by the headers of 4.19 to 7.4. 4.19 stands for every kernel up to
it. what has no row is not asked about and not checked:
- FEAT_FP and FEAT_AdvSIMD, which every system std runs on has
- what the system grants: FEAT_PAuth, FEAT_BTI, FEAT_GCS, FEAT_S1POE, FEAT_LS64 and the
  FEAT_MTE names
- hints and modes, which fault nowhere: FEAT_DGH, FEAT_RPRFM, FEAT_SSBS, FEAT_AFP,
  FEAT_RPRES and FEAT_EBF16
- FEAT_ECV and FEAT_WFxT, which qemu's user mode runs without reporting
- what linux has no bit for

it imports nothing bound to an operating system.

Source: [`src/system/cpu/extension/aarch64.mach`](../../../../../src/system/cpu/extension/aarch64.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Row`](#row) | `rec` | one extension and where linux answers for it |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `AES` | `Row` | `Row{...}` | the rows `std.system.cpu.features` has a field for |
| `PMULL` | `Row` | `Row{...}` |  |
| `SHA2` | `Row` | `Row{...}` |  |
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

