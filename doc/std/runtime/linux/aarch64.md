[std](../../README.md) / [runtime](../README.md) / [linux](README.md) / **aarch64**

# std.runtime.linux.aarch64

aarch64 (AAPCS64) linux entrypoint

Source: [`src/runtime/linux/aarch64.mach`](../../../../src/runtime/linux/aarch64.mach)

| Functions | |
| :--- | :--- |
| [`require_selected`](#require_selected) | end the process with what the processor lacks of what the build selects, or return |
| [`_start`](#_start) | the ELF entry, the steps the module comment lists |

---

## Functions

### require_selected

```mach
#[naked]
#[symbol("_rt_require")]
pub fun require_selected(stack: *u64)
```

end the process with what the processor lacks of what the build selects, or return

4096 bytes of stack hold the longest message, `require__every_name_fits_the_entrys_buffer`

| Parameter | |
| :--- | :--- |
| `stack` | the initial stack, argc at its first slot |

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

