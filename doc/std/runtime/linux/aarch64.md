[std](../../README.md) / [runtime](../README.md) / [linux](README.md) / **aarch64**

# std.runtime.linux.aarch64

aarch64 (AAPCS64) linux entrypoint

Source: [`src/runtime/linux/aarch64.mach`](../../../../src/runtime/linux/aarch64.mach)

| Functions | |
| :--- | :--- |
| [`_start`](#_start) | the ELF entry, the steps the module comment lists |

---

## Functions

### _start

```mach
#[naked]
#[noreturn]
#[symbol("_start")]
pub fun _start()
```

the ELF entry, the steps the module comment lists

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `native_args` | `fun` | [`std.runtime.linux.start.native_args`](start.md#native_args) | the shared globals and functions `_start` names, which its asm reaches by symbol |

