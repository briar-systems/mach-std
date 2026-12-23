[std](../../README.md) / [runtime](../README.md) / [darwin](README.md) / **start**

# std.runtime.darwin.start

what a darwin program does before and after main, whatever its architecture

each architecture's `_start` stores argc, argv and envp in the globals here,
calls `_rt_init`, calls main, and hands main's return code to `_rt_exit`

Source: [`src/runtime/darwin/start.mach`](../../../../src/runtime/darwin/start.mach)

Uses types from [`std.runtime.native.view`](../native/view.md).

| Functions | |
| :--- | :--- |
| [`native_args`](#native_args) | the arguments as the kernel passed them, for std.runtime.native |

---

## Functions

### native_args

```mach
pub fun native_args() std.runtime.native.view.Args
```

the arguments as the kernel passed them, for std.runtime.native

| Parameter | |
| :--- | :--- |
| **returns** | argc and argv, which are already the native bytes |

