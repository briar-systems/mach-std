[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [linux](README.md) / **riscv32**

# std.system.os.linux.riscv32

riscv32-specific linux thread primitives

the instructions std.system.os.linux.thread builds threads from: the thread
pointer, the clone into a new thread and the exit off its stack. everything
else is in shared.mach.

Source: [`src/system/os/linux/riscv32.mach`](../../../../../src/system/os/linux/riscv32.mach)

Uses types from [`std.system.os.linux.shared`](shared.md).

| Functions | |
| :--- | :--- |
| [`thread_pointer`](#thread_pointer) | the calling thread's tp |
| [`thread_pointer_set`](#thread_pointer_set) | set the calling thread's tp |
| [`thread_clone`](#thread_clone) | start a thread that runs _std_thread_main(stack) on that stack |
| [`thread_leave`](#thread_leave) | release the calling thread's stack and end the thread |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `TLS_LAYOUT` | `std.system.os.linux.shared.TlsLayout` | `shared.TlsLayout{...}` | variant I with the thread-local block at tp, the block below it |

## Functions

### thread_pointer

```mach
pub fun thread_pointer() usize
```

the calling thread's tp

| Parameter | |
| :--- | :--- |
| **returns** | the thread pointer |

### thread_pointer_set

```mach
pub fun thread_pointer_set(tp: usize) i64
```

set the calling thread's tp

the compiler reserves tp, so mach code never writes it otherwise

| Parameter | |
| :--- | :--- |
| `tp` | the thread pointer |
| **returns** | 0, since setting tp cannot fail |

### thread_clone

```mach
pub fun thread_clone(flags: usize, stack: usize, tp: usize) i64
```

start a thread that runs _std_thread_main(stack) on that stack

the two sides are told apart in registers alone. with CLONE_VM the child's
frame pointer still addresses the parent's frame, so a stack local written by
both would race (issue #195). the child leaves for the trampoline off its own
stack, and only the parent goes on here. the fence orders what the stack holds
before the clone.

a conditional branch reaches only a numeric local label, not a symbol, so the
parent skips over the child's tail. the kernel takes tls before ctid on this
architecture

| Parameter | |
| :--- | :--- |
| `flags` | the CLONE_* flags, CLONE_VM and CLONE_SETTLS among them |
| `stack` | the child's stack pointer, 16-aligned, and the body's argument. what the body reads there is written before the call |
| `tp` | the child's thread pointer |
| **returns** | the thread id, or the negative errno clone refused with |

### thread_leave

```mach
#[noreturn]
pub fun thread_leave(stack: usize, stack_size: usize, reclaimable: *u32, owner: usize, owner_size: usize, detached: bool)
```

release the calling thread's stack and end the thread

nothing is left to run on once the stack is unmapped, so this is one block that
keeps every value in a register. the reclaim word is an i64, set to 1 as two
word stores, the high one zero

| Parameter | |
| :--- | :--- |
| `stack` | the base of the stack mapping, guard included |
| `stack_size` | the mapping's size in bytes |
| `reclaimable` | the word a joiner waits on, set to 1 and woken once the stack is gone, unless the thread is detached |
| `owner` | the owner's block, unmapped when the thread is detached |
| `owner_size` | the block's size in bytes |
| `detached` | whether no joiner is left |

