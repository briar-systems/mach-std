[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [linux](README.md) / **thread**

# std.system.os.linux.thread

thread creation, join and detach on linux, and the calling thread's block

this is the whole protocol, written once. what takes instructions of its own,
the thread pointer, the clone into the new thread and the exit off a stack
that is gone, comes from the architecture's module, which states:

- TLS_LAYOUT, where its psABI puts the thread-local block
- thread_pointer and thread_pointer_set, the calling thread's thread pointer
- thread_clone, which starts a thread at _std_thread_main on a given stack
- thread_leave, which releases the calling thread's stack and ends it

Source: [`src/system/os/linux/thread.mach`](../../../../../src/system/os/linux/thread.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Functions | |
| :--- | :--- |
| [`thread_spawn`](#thread_spawn) | create a new thread sharing the current address space |
| [`thread_join`](#thread_join) | wait for a thread thread_spawn made to end and its stack to be released |
| [`thread_detach`](#thread_detach) | give up joining a thread thread_spawn made |
| [`thread_exit_arm`](#thread_exit_arm) | run f(arg) when the calling thread ends, for a thread std did not create |
| [`thread_block_enter`](#thread_block_enter) | install block as the calling thread's, through its thread pointer |
| [`thread_block`](#thread_block) | the calling thread's block, found from the thread pointer without a system call |
| [`main_thread_block`](#main_thread_block) | the main thread's block, in an area with its thread-local block when the executable has thread-locals, else the static fallback |
| [`thread_exit_wipe`](#thread_exit_wipe) | wipe the calling thread's thread-local block as the thread ends |
| [`stack_bounds`](#stack_bounds) | the calling thread's stack bounds, read without a system call |

---

## Functions

### thread_spawn

```mach
pub fun thread_spawn(
    f: fun(*u8), arg: *u8, state: *i64, reclaimable: *u32,
    owner: ptr, owner_size: usize, name: *u8,
    stack_reserve: usize, stack_commit: usize, native: *usize,
) i64
```

create a new thread sharing the current address space

clone shares the memory, files, filesystem state and signals. the thread's
area, its block and its copy of the executable's thread-local template, sits
at the top of its stack mapping, above the handoff, and clone installs its
thread pointer before its first instruction. the thread wipes its thread-local
block and unmaps the area with the stack as it ends.

a process a loader started gets its threads from the backend instead
(std.system.os.linux.hosted)

| Parameter | |
| :--- | :--- |
| `f` | the routine to run |
| `arg` | its argument |
| `state` | the join state, 0, which the thread sets to 1 as it ends unless a detach changed it first |
| `reclaimable` | 0, set to 1 once the thread needs nothing the owner holds. a detached thread leaves it and unmaps owner instead |
| `owner` | the block that holds the words above |
| `owner_size` | its size in bytes |
| `name` | the diagnostic name, empty for none |
| `stack_reserve` | the usable stack in bytes, a multiple of the page size |
| `stack_commit` | must be 0 for a cloned thread |
| `native` | receives the handle thread_join and thread_detach take |
| **returns** | the thread id, or a negative errno with no thread left behind |

### thread_join

```mach
pub fun thread_join(native: usize, reclaimable: *u32) i64
```

wait for a thread thread_spawn made to end and its stack to be released

| Parameter | |
| :--- | :--- |
| `native` | the handle thread_spawn stored, used only on a loader-hosted thread |
| `reclaimable` | the reclaim word given to thread_spawn, which the thread sets once its stack is unmapped |
| **returns** | 0, or the backend's negative errno on a loader-hosted thread |

### thread_detach

```mach
pub fun thread_detach(native: usize) i64
```

give up joining a thread thread_spawn made

a std thread needs nothing here, as the join state the caller holds decides
who releases the owner block. a loader-hosted thread's handle is handed back
to the backend

| Parameter | |
| :--- | :--- |
| `native` | the handle thread_spawn stored |
| **returns** | 0, or the backend's negative errno on a loader-hosted thread |

### thread_exit_arm

```mach
pub fun thread_exit_arm(f: std.system.os.shared.ExitRoutine, arg: ptr) i64
```

run f(arg) when the calling thread ends, for a thread std did not create

a process no loader started has none, since std creates every thread there, so
it refuses. a loader-hosted one asks the backend, whose default refuses

| Parameter | |
| :--- | :--- |
| `f` | the routine to run |
| `arg` | the value it is given |
| **returns** | 0 once armed, or ENOTSUP |

### thread_block_enter

```mach
pub fun thread_block_enter(block: *std.system.os.shared.ThreadBlock) i64
```

install block as the calling thread's, through its thread pointer

a block thread_spawn or main_thread_block laid out carries the executable's
thread-locals beside it. one laid out anywhere else reaches none

| Parameter | |
| :--- | :--- |
| `block` | the block to install, kept valid while it is installed |
| **returns** | 0, or the negative errno the kernel refused with where setting the thread pointer is a system call |

### thread_block

```mach
pub fun thread_block() *std.system.os.shared.ThreadBlock
```

the calling thread's block, found from the thread pointer without a system
call

this is std's block where std owns the thread pointer. on a thread a C runtime
owns, the main thread under a loader or a thread C code created, it is memory
of that runtime. std reads nothing through that one, and its address still
names the thread. a thread whose thread pointer is 0 faults here on x86_64,
which only a raw clone that sets it so can make

| Parameter | |
| :--- | :--- |
| **returns** | the block, never nil |

### main_thread_block

```mach
pub fun main_thread_block(fallback: *std.system.os.shared.ThreadBlock) *std.system.os.shared.ThreadBlock
```

the main thread's block, in an area with its thread-local block when the
executable has thread-locals, else the static fallback

| Parameter | |
| :--- | :--- |
| `fallback` | a static block to use when there are no thread-locals |
| **returns** | the block to install, or nil when the area could not be mapped |

### thread_exit_wipe

```mach
pub fun thread_exit_wipe()
```

wipe the calling thread's thread-local block as the thread ends

### stack_bounds

```mach
pub fun stack_bounds(low: *usize, high: *usize) bool
```

the calling thread's stack bounds, read without a system call

| Parameter | |
| :--- | :--- |
| `low` | receives the lowest address, written only when known |
| `high` | receives the highest address plus one, written only when known |
| **returns** | whether the bounds are known (see shared.stack_bounds_of) |

