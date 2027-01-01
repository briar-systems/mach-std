[std](../../README.md) / [runtime](../README.md) / [require](README.md) / **names**

# std.runtime.require.names

the part of std.runtime.require that asks darwin about an aarch64 processor

darwin answers for `hw.optional.arm.<name>` by the compiler's names, with an int that is 0
where the processor lacks the extension. a name this kernel does not know is passed over.

Source: [`src/runtime/require/names.mach`](../../../../src/runtime/require/names.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Ask`](#ask) | `def` | sysctlbyname |

| Functions | |
| :--- | :--- |
| [`lacks`](#lacks) | what the processor lacks of the rows the build needs, written out |

---

## Types

### Ask

```mach
#[convention("platform")]
pub def Ask: fun(*u8, ptr, *usize, ptr, usize) i32
```

sysctlbyname

## Functions

### lacks

```mach
#[naked]
#[symbol("_rt_lacks")]
pub fun lacks(rows: *Row, count: u64, head: *u8, out: *u8, ask: Ask) u64
```

what the processor lacks of the rows the build needs, written out

a row the build does not need is passed over

| Parameter | |
| :--- | :--- |
| `rows` | the rows |
| `count` | how many there are |
| `head` | what comes before the first name, ended by a zero byte |
| `out` | receives `head`, the names and a newline where something is lacking, up to 22 bytes for each row past the head's |
| `ask` | answers for a name, as sysctlbyname does |
| **returns** | the bytes written, 0 where the processor lacks nothing the build needs |

