[std](../../../README.md) / [system](../../README.md) / [cpu](../README.md) / [extension](README.md) / **table**

# std.system.cpu.extension.table

the extensions std can ask the running processor about, on the build's architecture

the rows say where the processor or the operating system answers for each, in the module of
the architecture, and its comment says which extensions have none. it imports nothing bound
to an operating system, so that the per-OS modules can fill an answer for each row.

Source: [`src/system/cpu/extension/table.mach`](../../../../../src/system/cpu/extension/table.mach)

Uses types from [`std.types.view`](../../../types/view.md).

| Type | | |
| :--- | :--- | :--- |
| [`Answer`](#answer) | `tag` | whether the running processor has an extension |
| [`Answers`](#answers) | `def` | an answer for each extension, in the order of `name` |

| Functions | |
| :--- | :--- |
| [`name`](#name) | the compiler's name of an extension, as `$mach.build.ext` and a target's `ext` spell it |
| [`probe`](#probe) | the processor's own answer for every extension, through cpuid and xcr0 |
| [`decode`](#decode) | the answers linux's words hold |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `COUNT` | `usize` | `rows.COUNT::usize` | how many extensions there are |

## Types

### Answer

```mach
pub tag Answer: u8 {
    unknown;
    absent;
    present;
}
```

whether the running processor has an extension

x86_64 never answers unknown, since cpuid answers for every row: a processor older than the
leaf that tells of an extension lacks it

| Case | Payload | |
| :--- | :--- | :--- |
| `unknown` |  | nothing says, as on a kernel older than the extension |
| `absent` |  | it lacks it, or the system does not save its registers |
| `present` |  | a program may use it |

### Answers

```mach
pub def Answers: [COUNT]Answer
```

an answer for each extension, in the order of `name`

## Functions

### name

```mach
pub fun name(index: usize) std.types.view.View
```

the compiler's name of an extension, as `$mach.build.ext` and a target's `ext` spell it

| Parameter | |
| :--- | :--- |
| `index` | which one, below COUNT |
| **returns** | the name |

### probe

Only where `$mach.build.arch == $mach.arch.x86_64`.

```mach
pub fun probe(out: *Answers, lazy: u32)
```

the processor's own answer for every extension, through cpuid and xcr0

| Parameter | |
| :--- | :--- |
| `out` | receives the answer for each |
| `lazy` | the xcr0 bits the system enables on a program's first use and leaves out until then |

### decode

Only where not `$mach.build.arch == $mach.arch.x86_64`.

```mach
pub fun decode(out: *Answers, words: *[3]u64, version: u32)
```

the answers linux's words hold

| Parameter | |
| :--- | :--- |
| `out` | receives the answer for each |
| `words` | the words, indexed by a row's |
| `version` | the kernel's major version times 256 and its minor one, which says whether a zero bit means anything |

