[std](../../README.md) / [runtime](../README.md) / [freestanding](README.md) / **riscv64**

# std.runtime.freestanding.riscv64

riscv64 freestanding entrypoint

Source: [`src/runtime/freestanding/riscv64.mach`](../../../../src/runtime/freestanding/riscv64.mach)

| Functions | |
| :--- | :--- |
| [`_start`](#_start) | the image entry, the steps the module comment lists |

---

## Functions

### _start

```mach
#[naked]
#[noreturn]
#[section(".start")]
#[symbol("_start")]
pub fun _start()
```

the image entry, the steps the module comment lists

