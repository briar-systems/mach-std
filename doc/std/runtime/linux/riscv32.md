[std](../../README.md) / [runtime](../README.md) / [linux](README.md) / **riscv32**

# std.runtime.linux.riscv32

riscv32 (ilp32) linux entrypoint

Source: [`src/runtime/linux/riscv32.mach`](../../../../src/runtime/linux/riscv32.mach)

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

