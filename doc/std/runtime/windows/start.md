[std](../../README.md) / [runtime](../README.md) / [windows](README.md) / **start**

# std.runtime.windows.start

windows program start, the same on every architecture

provides `_start` (via `mainCRTStartup`), the PE entry point of windows
executables.

windows does not pass argc/argv on the stack. this entrypoint:
  0. on x86_64 has the processor checked first where the build selects anything past
     windows' floor (std.runtime.windows.x86_64)
  1. calls _rt_init to install the main thread's block
  2. calls _rt_args, which reads GetCommandLineW and splits it into UTF-8
     arguments and into the UTF-16 ones std.runtime.native reads, in
     storage it allocates, with no cap on their count
     (std.runtime.windows.cmdline holds the rules)
  3. calls user-supplied `main(argc, argv)`
  4. exits via ExitProcess with the return code from main

user code must define:
  #[symbol("main")]
  fun main(argc: i64, argv: **u8) i64 { ... }

Source: [`src/runtime/windows/start.mach`](../../../../src/runtime/windows/start.mach)

Uses types from [`std.runtime.native.view`](../native/view.md).

| Functions | |
| :--- | :--- |
| [`native_args`](#native_args) | the arguments as the UTF-16 units the command line held, for std.runtime.native |
| [`_start`](#_start) | the PE entry, the steps the module comment lists past the check |

---

## Functions

### native_args

```mach
pub fun native_args() std.runtime.native.view.Args
```

the arguments as the UTF-16 units the command line held, for std.runtime.native

| Parameter | |
| :--- | :--- |
| **returns** | the wide split _rt_args filled before main |

### _start

```mach
#[symbol(ENTRY)]
pub fun _start()
```

the PE entry, the steps the module comment lists past the check

the loader calls it as any function, with the stack aligned as the platform's
convention states, so it is ordinary mach code: the compiler gives its frame the
unwind data a stack walk needs to pass it

