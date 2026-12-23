[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **thread**

# std.system.os.windows.thread

threads: the TLS block, exit routines, stack bounds, creation, priority and
wait-on-address

Source: [`src/system/os/windows/thread.mach`](../../../../../src/system/os/windows/thread.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Functions | |
| :--- | :--- |
| [`CreateThread`](#createthread) | create a thread of this process |
| [`thread_priority`](#thread_priority) | the calling thread's priority level |
| [`set_thread_priority`](#set_thread_priority) | move the calling thread to a priority level by its thread priority |
| [`thread_block_enter`](#thread_block_enter) | install block as the calling thread's |
| [`thread_exit_arm`](#thread_exit_arm) | run f(arg) when the calling thread ends, through a fiber-local callback |
| [`thread_block`](#thread_block) | the calling thread's block, read from its TEB without a system call |
| [`stack_bounds`](#stack_bounds) | the calling thread's stack bounds, read from its TEB without a system call |
| [`thread_exit_wipe`](#thread_exit_wipe) | wipe the calling thread's thread-local block as the thread ends |
| [`thread_spawn`](#thread_spawn) | create a thread with a retained native handle |
| [`thread_join`](#thread_join) | wait for a thread thread_spawn made to end and close its handle |
| [`thread_detach`](#thread_detach) | close a spawned thread's handle and let it run on unjoined |
| [`thread_current_id`](#thread_current_id) | the calling thread's id |
| [`thread_current_name`](#thread_current_name) | the calling thread's description, which must be ASCII |
| [`thread_wait`](#thread_wait) | block until the value at addr changes from expected |
| [`thread_wait_until`](#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| [`thread_wake`](#thread_wake) | wake one thread blocked on WaitOnAddress at addr |
| [`thread_wake_all`](#thread_wake_all) | wake every thread blocked on WaitOnAddress at addr |

---

## Functions

### CreateThread

```mach
#[library("kernel32")]
pub ext fun CreateThread(p0: ptr, p1: usize, p2: usize, p3: ptr, p4: u32, p5: *u32) isize
```

create a thread of this process

### thread_priority

```mach
pub fun thread_priority() i64
```

the calling thread's priority level

a thread priority below normal reads as background, anything else as normal

| Parameter | |
| :--- | :--- |
| **returns** | THREAD_PRIORITY_NORMAL or THREAD_PRIORITY_BACKGROUND, or the native refusal |

### set_thread_priority

```mach
pub fun set_thread_priority(level: u8) i64
```

move the calling thread to a priority level by its thread priority

a thread already at the level is left as it is. background is below normal,
normal is normal

| Parameter | |
| :--- | :--- |
| `level` | THREAD_PRIORITY_NORMAL or THREAD_PRIORITY_BACKGROUND |
| **returns** | 0, EINVAL for another level, or the native refusal |

### thread_block_enter

```mach
pub fun thread_block_enter(block: *std.system.os.shared.ThreadBlock) i64
```

install block as the calling thread's

| Parameter | |
| :--- | :--- |
| `block` | the block, which must outlive the thread |
| **returns** | 0, or the refusal of TlsAlloc or TlsSetValue |

### thread_exit_arm

```mach
pub fun thread_exit_arm(f: std.system.os.shared.ExitRoutine, arg: ptr) i64
```

run f(arg) when the calling thread ends, through a fiber-local callback

the index is allocated once, with the f of the first call as its callback, so
every call in a process passes the same routine. windows runs it as the thread
exits, and not for threads ExitProcess ends

| Parameter | |
| :--- | :--- |
| `f` | the routine |
| `arg` | what it is called with |
| **returns** | 0 once armed, or the refusal of FlsAlloc or FlsSetValue |

### thread_block

```mach
pub fun thread_block() *std.system.os.shared.ThreadBlock
```

the calling thread's block, read from its TEB without a system call

| Parameter | |
| :--- | :--- |
| **returns** | the block, or nil on a thread nothing installed one on |

### stack_bounds

```mach
pub fun stack_bounds(low: *usize, high: *usize) bool
```

the calling thread's stack bounds, read from its TEB without a system call

StackBase is the top of the stack and DeallocationStack the base of its
reserve, which the stack commits down toward as it grows, so the bounds hold
for every thread whoever created it. the block records none

| Parameter | |
| :--- | :--- |
| `low` | receives the lowest address of the stack |
| `high` | receives the address past its top |
| **returns** | true, every thread has a TEB |

### thread_exit_wipe

```mach
pub fun thread_exit_wipe()
```

wipe the calling thread's thread-local block as the thread ends

thread-locals may hold secrets, so the whole block is zeroed with stores no
pass removes. nothing may read a thread-local after this

### thread_spawn

```mach
pub fun thread_spawn(
    f: fun(*u8), arg: *u8, state: *i64, reclaimable: *u32,
    owner: ptr, owner_size: usize, name: *u8,
    stack_reserve: usize, stack_commit: usize, native: *usize,
) i64
```

create a thread with a retained native handle

| Parameter | |
| :--- | :--- |
| `f` | the function the thread runs |
| `arg` | its argument |
| `state` | the join state, 0 at the start. the thread sets it to 1 as it ends, or frees owner when a detach changed it first |
| `reclaimable` | set to 1 once a thread that was not detached has left its storage |
| `owner` | the thread's record |
| `owner_size` | the record's size |
| `name` | its diagnostic name, empty for none |
| `stack_reserve` | the stack's address space in bytes |
| `stack_commit` | 0, any other value is refused |
| `native` | receives the native thread |
| **returns** | the thread's id, or a negative native code |

### thread_join

```mach
pub fun thread_join(native: usize, reclaimable: *u32) i64
```

wait for a thread thread_spawn made to end and close its handle

| Parameter | |
| :--- | :--- |
| `native` | the handle thread_spawn wrote |
| `reclaimable` | unused here |
| **returns** | 0, or a negative native code |

### thread_detach

```mach
pub fun thread_detach(native: usize) i64
```

close a spawned thread's handle and let it run on unjoined

| Parameter | |
| :--- | :--- |
| `native` | the thread handle |
| **returns** | 0, or a negative native code |

### thread_current_id

```mach
pub fun thread_current_id() i64
```

the calling thread's id

| Parameter | |
| :--- | :--- |
| **returns** | the id |

### thread_current_name

```mach
pub fun thread_current_name(name: *u8, cap: usize) i64
```

the calling thread's description, which must be ASCII

| Parameter | |
| :--- | :--- |
| `name` | destination for the nul-terminated name |
| `cap` | its capacity in bytes, terminator included |
| **returns** | the name's length, -22 when cap is 0 or too small or the name is not ASCII, or the negative HRESULT of a failed query |

### thread_wait

```mach
pub fun thread_wait(addr: *u32, expected: u32) i64
```

block until the value at addr changes from expected

wraps WaitOnAddress. returns at once if *addr does not equal expected.
spurious wakeups are possible.

| Parameter | |
| :--- | :--- |
| `addr` | pointer to the futex word |
| `expected` | value to compare against |
| **returns** | 0 after a wake or a mismatch, or negative errno |

### thread_wait_until

```mach
pub fun thread_wait_until(addr: *u32, expected: u32, deadline: *std.system.os.shared.Timespec) i64
```

block until the word changes or an absolute monotonic deadline is reached

| Parameter | |
| :--- | :--- |
| `addr` | the word to wait on |
| `expected` | the value it is waited on to leave |
| `deadline` | when to give up, on the monotonic clock |
| **returns** | 0 after a wake or a mismatch, ETIMEDOUT at the deadline, or a negative native code |

### thread_wake

```mach
pub fun thread_wake(addr: *u32) i64
```

wake one thread blocked on WaitOnAddress at addr

| Parameter | |
| :--- | :--- |
| `addr` | pointer to the futex word |
| **returns** | 0 (always succeeds) |

### thread_wake_all

```mach
pub fun thread_wake_all(addr: *u32) i64
```

wake every thread blocked on WaitOnAddress at addr

| Parameter | |
| :--- | :--- |
| `addr` | pointer to the futex word |
| **returns** | 0 (always succeeds) |

