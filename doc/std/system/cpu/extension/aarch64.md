[std](../../../README.md) / [system](../../README.md) / [cpu](../README.md) / [extension](README.md) / **aarch64**

# std.system.cpu.extension.aarch64

the aarch64 extensions linux answers for, and where

this is the one place std states an AT_HWCAP bit of an extension.
`std.system.cpu.extension` reads every row as it runs, `os.cpu_features` takes the bits of
its fields from here, and the check before main (std.runtime.require) reads the rows the
build selects.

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
| `ROWS` | `[86]Row` | `[86]Row{...}` | every extension, in the order of its word and bit |
| `COUNT` | `u64` | `86` | how many rows there are |
| `SELECTED` | `u32` | `$mach.build.ext.FEAT_AES::u32 + $mach.build.ext.FEAT_PMULL::u32 + $mach.build.ext.FEAT_SHA1::u32 + $mach.build.ext.FEAT_SHA256::u32 + $mach.build.ext.FEAT_CRC32::u32 + $mach.build.ext.FEAT_LSE::u32 + $mach.build.ext.FEAT_FP16::u32 + $mach.build.ext.FEAT_RDM::u32 + $mach.build.ext.FEAT_JSCVT::u32 + $mach.build.ext.FEAT_FCMA::u32 + $mach.build.ext.FEAT_LRCPC::u32 + $mach.build.ext.FEAT_DPB::u32 + $mach.build.ext.FEAT_SHA3::u32 + $mach.build.ext.FEAT_SM3::u32 + $mach.build.ext.FEAT_SM4::u32 + $mach.build.ext.FEAT_DotProd::u32 + $mach.build.ext.FEAT_SHA512::u32 + $mach.build.ext.FEAT_SVE::u32 + $mach.build.ext.FEAT_FHM::u32 + $mach.build.ext.FEAT_DIT::u32 + $mach.build.ext.FEAT_LSE2::u32 + $mach.build.ext.FEAT_LRCPC2::u32 + $mach.build.ext.FEAT_FlagM::u32 + $mach.build.ext.FEAT_SB::u32 + $mach.build.ext.FEAT_CMPBR::u32 + $mach.build.ext.FEAT_FPRCVT::u32 + $mach.build.ext.FEAT_F8F32MM::u32 + $mach.build.ext.FEAT_F8F16MM::u32 + $mach.build.ext.FEAT_SVE_AES2::u32 + $mach.build.ext.FEAT_SVE_BFSCALE::u32 + $mach.build.ext.FEAT_SVE2p2::u32 + $mach.build.ext.FEAT_SME2p2::u32 + $mach.build.ext.FEAT_SSVE_BitPerm::u32 + $mach.build.ext.FEAT_SSVE_AES::u32 + $mach.build.ext.FEAT_SSVE_FEXPA::u32 + $mach.build.ext.FEAT_SME_TMOP::u32 + $mach.build.ext.FEAT_SME_MOP4::u32 + $mach.build.ext.FEAT_DPB2::u32 + $mach.build.ext.FEAT_SVE2::u32 + $mach.build.ext.FEAT_SVE_AES::u32 + $mach.build.ext.FEAT_SVE_PMULL128::u32 + $mach.build.ext.FEAT_SVE_BitPerm::u32 + $mach.build.ext.FEAT_SVE_SHA3::u32 + $mach.build.ext.FEAT_SVE_SM4::u32 + $mach.build.ext.FEAT_FlagM2::u32 + $mach.build.ext.FEAT_FRINTTS::u32 + $mach.build.ext.FEAT_F32MM::u32 + $mach.build.ext.FEAT_F64MM::u32 + $mach.build.ext.FEAT_I8MM::u32 + $mach.build.ext.FEAT_BF16::u32 + $mach.build.ext.FEAT_RNG::u32 + $mach.build.ext.FEAT_SME::u32 + $mach.build.ext.FEAT_SME_I16I64::u32 + $mach.build.ext.FEAT_SME_F64F64::u32 + $mach.build.ext.FEAT_SME_FA64::u32 + $mach.build.ext.FEAT_CSSC::u32 + $mach.build.ext.FEAT_SVE2p1::u32 + $mach.build.ext.FEAT_SME2::u32 + $mach.build.ext.FEAT_SME2p1::u32 + $mach.build.ext.FEAT_SME_B16B16::u32 + $mach.build.ext.FEAT_SME_F16F16::u32 + $mach.build.ext.FEAT_MOPS::u32 + $mach.build.ext.FEAT_HBC::u32 + $mach.build.ext.FEAT_SVE_B16B16::u32 + $mach.build.ext.FEAT_LRCPC3::u32 + $mach.build.ext.FEAT_LSE128::u32 + $mach.build.ext.FEAT_FPMR::u32 + $mach.build.ext.FEAT_LUT::u32 + $mach.build.ext.FEAT_FAMINMAX::u32 + $mach.build.ext.FEAT_FP8::u32 + $mach.build.ext.FEAT_FP8FMA::u32 + $mach.build.ext.FEAT_FP8DOT4::u32 + $mach.build.ext.FEAT_FP8DOT2::u32 + $mach.build.ext.FEAT_SME_LUTv2::u32 + $mach.build.ext.FEAT_SME_F8F16::u32 + $mach.build.ext.FEAT_SME_F8F32::u32 + $mach.build.ext.FEAT_SSVE_FP8FMA::u32 + $mach.build.ext.FEAT_SSVE_FP8DOT4::u32 + $mach.build.ext.FEAT_SSVE_FP8DOT2::u32 + $mach.build.ext.FEAT_LSFE::u32 + $mach.build.ext.FEAT_SVE_B16MM::u32 + $mach.build.ext.FEAT_SVE2p3::u32 + $mach.build.ext.FEAT_SME2p3::u32 + $mach.build.ext.FEAT_F16MM::u32 + $mach.build.ext.FEAT_F16F32DOT::u32 + $mach.build.ext.FEAT_F16F32MM::u32` | how many of the rows the build selects |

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

