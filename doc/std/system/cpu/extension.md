[std](../../README.md) / [system](../README.md) / [cpu](README.md) / **extension**

# std.system.cpu.extension

which instruction-set extensions the running processor has, by the compiler's names

this is the processor's own answer for every extension std can ask about, whatever the build
selects. a program that picks a path at run time wants `std.system.cpu.features`, whose few
fields are cached and count what the build selects. this asks anew on every call, for a
program that reports on the processor or builds for it.

x86_64 reads cpuid and xcr0. aarch64 and riscv ask the operating system, which answers for
what it knows, so an older kernel leaves extensions unknown. linux and darwin answer for
most of them, windows for fewer. the rows and the extensions left out are in
std.system.cpu.extension.x86_64, aarch64 and riscv.

Source: [`src/system/cpu/extension.mach`](../../../../src/system/cpu/extension.mach)

| Functions | |
| :--- | :--- |
| [`read`](#read) | ask about every extension |

---

## Functions

### read

```mach
pub fun read(out: *Answers) i64
```

ask about every extension

| Parameter | |
| :--- | :--- |
| `out` | receives the answer for each, in the order of `name` |
| **returns** | 0, or a negative native code where the operating system refused to answer |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Answer` | `tag` | [`std.system.cpu.extension.table.Answer`](extension/table.md#answer) | whether the running processor has an extension |
| `Answers` | `def` | [`std.system.cpu.extension.table.Answers`](extension/table.md#answers) | an answer for each extension, in the order of `name` |
| `COUNT` | `val` | [`std.system.cpu.extension.table.COUNT`](extension/table.md#constants) | how many extensions there are |
| `name` | `fun` | [`std.system.cpu.extension.table.name`](extension/table.md#name) | the compiler's name of an extension, as `$mach.build.ext` and a target's `ext` spell it |

