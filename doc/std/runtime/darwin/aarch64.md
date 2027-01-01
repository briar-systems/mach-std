[std](../../README.md) / [runtime](../README.md) / [darwin](README.md) / **aarch64**

# std.runtime.darwin.aarch64

aarch64 darwin entrypoint

provides `_start` (via `start`), the Mach-O entry point for aarch64 darwin executables.

darwin arm64 executables are PIE `LC_MAIN` images: dyld enters the program like a
C `main(argc, argv, envp)`, with the arguments in registers, not on the stack:
  x0 = argc
  x1 = argv
  x2 = envp

this entrypoint:
  0. has the processor checked where the build selects anything past darwin's floor
     (std.runtime.require)
  1. captures argc/argv/envp from x0/x1/x2 for the runtime
  2. calls `_rt_init` then `main(argc, argv)` (the stack dyld hands the LC_MAIN
     entry is already 16-byte aligned, an arm64 invariant)
  3. exits through `_rt_exit`, which is `_exit(2)` via libSystem, with the
     return code from main. the entry never returns to dyld: `exit(3)` would
     run atexit handlers std never registers, and a raw exit trap is exactly
     the unsupported surface this runtime no longer touches.

user code must define:
  #[symbol("main")]
  fun main(argc: i64, argv: **u8) i64 { ... }

Source: [`src/runtime/darwin/aarch64.mach`](../../../../src/runtime/darwin/aarch64.mach)

| Functions | |
| :--- | :--- |
| [`require_selected`](#require_selected) | end the process with what the processor lacks of what the build needs, or return with the registers the entry's arguments come in as they were |
| [`_start`](#_start) | the asm names each symbol as mach-o spells it, with a leading underscore |

---

## Functions

### require_selected

```mach
#[naked]
#[symbol("_rt_require")]
pub fun require_selected()
```

end the process with what the processor lacks of what the build needs, or return with the
registers the entry's arguments come in as they were

4096 bytes of stack hold the longest message, `require__every_name_fits_the_entrys_buffer`

### _start

```mach
#[naked]
#[noreturn]
#[symbol("start")]
pub fun _start()
```

the asm names each symbol as mach-o spells it, with a leading underscore

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `native_args` | `fun` | [`std.runtime.darwin.start.native_args`](start.md#native_args) | the shared globals and functions `_start` names, which its asm reaches by symbol |

