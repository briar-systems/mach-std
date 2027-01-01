[std](../../README.md) / [runtime](../README.md) / [require](README.md) / **words**

# std.runtime.require.words

the part of std.runtime.require that reads linux's words on an aarch64 or riscv64 processor

a zero bit says the processor lacks an extension only on a kernel that knows the bit, so
the kernel's version is read on the first zero bit and a row it predates is passed over. a
kernel whose version cannot be read knows none.

Source: [`src/runtime/require/words.mach`](../../../../src/runtime/require/words.mach)

| Functions | |
| :--- | :--- |
| [`lacks`](#lacks) | what the processor lacks of the rows the build needs, written out |

---

## Functions

### lacks

```mach
#[naked]
#[symbol("_rt_lacks")]
pub fun lacks(rows: *Row, count: u64, head: *u8, out: *u8, words: *u64) u64
```

what the processor lacks of the rows the build needs, written out

a row the build does not need is passed over

| Parameter | |
| :--- | :--- |
| `rows` | the rows |
| `count` | how many there are |
| `head` | what comes before the first name, ended by a zero byte |
| `out` | receives `head`, the names and a newline where something is lacking, up to 22 bytes for each row past the head's |
| `words` | linux's words, indexed by a row's |
| **returns** | the bytes written, 0 where the processor has every row the build needs |

