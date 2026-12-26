[std](../../README.md) / [system](../README.md) / [os](README.md) / **shared**

# std.system.os.shared

abstract types and constants for the OS interface

types here are target-independent. every OS implementation populates them.

Source: [`src/system/os/shared.mach`](../../../../src/system/os/shared.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Timespec`](#timespec) | `rec` | seconds and nanoseconds from a clock source |
| [`IoVector`](#iovector) | `rec` | one buffer of a gather write, laid out as struct iovec on linux and darwin and as wasi's ciovec |
| [`Waitable`](#waitable) | `rec` | a native object a wait can watch beside others: a descriptor polled for reading on posix, a handle a wait is signalled through on windows |
| [`WatchNotice`](#watchnotice) | `rec` | one notice a watcher read |
| [`IoQueue`](#ioqueue) | `rec` | native wait queue state owned by the portable completion runtime |
| [`IoCompletion`](#iocompletion) | `rec` | one completion a poll collected |
| [`SpawnStreams`](#spawnstreams) | `def` | the descriptors a spawned child takes as its standard streams, by stream: a non-negative one is installed there and -1 inherits the parent's stream |
| [`ThreadBlock`](#threadblock) | `rec` | the per-thread block std installs for each thread it runs |
| [`ExitRoutine`](#exitroutine) | `def` | a routine run on a thread as it ends, given the value it was armed with |
| [`DirectoryEntry`](#directoryentry) | `rec` | the name is borrowed until the next cursor operation, including eof or failure |
| [`NativePath`](#nativepath) | `rec` | a whole path in native units, nul-terminated, as native_path gives it |
| [`NativeEntry`](#nativeentry) | `rec` | a directory entry in native units, borrowed until the next cursor operation like a DirectoryEntry |
| [`DirectoryInitResult`](#directoryinitresult) | `rec` | initialization failure and failed duplicate cleanup remain independent |
| [`ProcessStatus`](#processstatus) | `rec` | one observed change in a child's state |
| [`ProcessWaitError`](#processwaiterror) | `rec` | why a process wait or the release of a child's handle failed |
| [`FileLimit`](#filelimit) | `rec` | the open-file limit |
| [`MemoryLimit`](#memorylimit) | `rec` | the locked-memory limit in bytes |
| [`MemoryStatus`](#memorystatus) | `rec` | how much memory a process may use, in bytes |
| [`WaitResult`](#waitresult) | `rec` | what a wait for a child came to |
| [`EnvironmentOf`](#environmentof) | `tag` | the environment a spawn or exec hands its child, its entries in units T |
| [`Environment`](#environment) | `def` | the environment of a UTF-8 spawn, its entries in UTF-8 |
| [`NativeEnvironment`](#nativeenvironment) | `def` | the environment of a native spawn, its entries in std.runtime.native units |
| [`SpawnPlacement`](#spawnplacement) | `tag` | where a spawn puts its child |

| Functions | |
| :--- | :--- |
| [`timespec_after`](#timespec_after) | the point on a clock some nanoseconds past another |
| [`timespec_left_ms`](#timespec_left_ms) | the whole milliseconds that cover the time left until a deadline |
| [`io_wake_claim`](#io_wake_claim) | whether this request must post the native wake: only the first since the last harvest does, and only for a waiter |
| [`io_wake_harvested`](#io_wake_harvested) | the posted wake was taken, or a claimed one could not be posted |
| [`io_poll_begin`](#io_poll_begin) | start a poll of the queue |
| [`io_poll_end`](#io_poll_end) | end a poll of the queue, reporting a wake that is pending but was not collected, which is one no waiter needed when it was asked for |
| [`io_context_source`](#io_context_source) | the source id a registered readiness context carries |
| [`io_source_context`](#io_source_context) | a readiness context for source from the source's own 48 low bits |
| [`spawn_streams_lift`](#spawn_streams_lift) | move the sources an install would overwrite out of the standard streams, so the three installs that follow take what the caller named in any order |
| [`posix_status`](#posix_status) | native producers identify their own continued encoding before decoding |
| [`posix_temp_dir`](#posix_temp_dir) | the posix temp directory: $TMPDIR as getenv found it, else "/tmp", under getenv's truncation contract |
| [`posix_name_compare`](#posix_name_compare) | the order of two variable names on a host that takes them as bytes: the first byte that differs decides, and a name sorts before one it prefixes |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `WATCH_ENTRIES` | `u32` | `1` | what a watch looks at: the names a directory holds, or a file by its path |
| `WATCH_FILE` | `u32` | `2` |  |
| `WATCH_CHANGED` | `u32` | `1` | what a notice says: the watch's subject may differ from what was last read of it, the watch ended because what held it left, or the host dropped notices and every watch of the watcher may have changed |
| `WATCH_GONE` | `u32` | `2` |  |
| `WATCH_LOST` | `u32` | `3` |  |
| `IO_EVENT_READ` | `u32` | `0x01` | what a completion reports, as bits |
| `IO_EVENT_WRITE` | `u32` | `0x02` |  |
| `IO_EVENT_ERROR` | `u32` | `0x04` |  |
| `IO_EVENT_HANGUP` | `u32` | `0x08` |  |
| `IO_EVENT_WAKE` | `u32` | `0x10` |  |
| `IO_SOURCE_SHIFT` | `u64` | `48` | a registered readiness context carries its source id in the top 16 bits, the rest belongs to the source |
| `PUBLICATION_CLAIMS` | `i64` | `1` | independently qualified cooperative publication capabilities |
| `PUBLICATION_RETAIN_REPLACE` | `i64` | `2` |  |
| `PUBLICATION_READ_RETAIN_REPLACE` | `i64` | `4` |  |
| `SEEK_SET` | `i32` | `0` | seek whence |
| `SEEK_CUR` | `i32` | `1` |  |
| `SEEK_END` | `i32` | `2` |  |
| `THREAD_PRIORITY_NORMAL` | `u8` | `0` | thread priority levels, as thread_priority reports and set_thread_priority takes them |
| `THREAD_PRIORITY_BACKGROUND` | `u8` | `1` |  |
| `PROT_NONE` | `u32` | `0b000` | memory protection flags |
| `PROT_READ` | `u32` | `0b001` |  |
| `PROT_WRITE` | `u32` | `0b010` |  |
| `PROT_EXEC` | `u32` | `0b100` |  |
| `ADVISE_NORMAL` | `u32` | `0` | memory advisory hints |
| `ADVISE_RANDOM` | `u32` | `1` |  |
| `ADVISE_SEQUENTIAL` | `u32` | `2` |  |
| `ADVISE_WILL_NEED` | `u32` | `3` |  |
| `ADVISE_DONT_NEED` | `u32` | `4` |  |
| `HUGE_2MB` | `usize` | `2097152` | standard huge page sizes |
| `HUGE_1GB` | `usize` | `1073741824` |  |
| `HEAP_RESERVE` | `usize` | `268435456` | heap region reserve size (256MB) |
| `PROCESS_EXITED` | `u8` | `1` | a process state observation, with a full native windows exit code |
| `PROCESS_SIGNALED` | `u8` | `2` |  |
| `PROCESS_STOPPED` | `u8` | `3` |  |
| `PROCESS_CONTINUED` | `u8` | `4` |  |
| `PROCESS_OP_WAIT` | `u8` | `1` |  |
| `PROCESS_OP_STATUS` | `u8` | `2` |  |
| `PROCESS_OP_CLOSE` | `u8` | `3` |  |
| `PROCESS_OP_SPAWN` | `u8` | `4` |  |
| `PROCESS_OP_READ` | `u8` | `5` |  |
| `PROCESS_OP_PIPE` | `u8` | `6` |  |
| `PROCESS_OP_TERMINATE` | `u8` | `7` |  |
| `LIMIT_UNLIMITED` | `u64` | `0xffffffffffffffff` | a limit with no bound |

## Types

### Timespec

```mach
pub rec Timespec {
    sec:  i64;
    nsec: i64;
}
```

seconds and nanoseconds from a clock source

| Field | Type | |
| :--- | :--- | :--- |
| `sec` | `i64` | whole seconds |
| `nsec` | `i64` | nanoseconds within second [0, 999999999] |

### IoVector

```mach
pub rec IoVector {
    data:   *u8;
    length: usize;
}
```

one buffer of a gather write, laid out as struct iovec on linux and darwin
and as wasi's ciovec

| Field | Type | |
| :--- | :--- | :--- |
| `data` | `*u8` | start of the buffer |
| `length` | `usize` | its size in bytes |

### Waitable

```mach
pub rec Waitable {
    native: usize;
}
```

a native object a wait can watch beside others: a descriptor polled for reading on posix, a
handle a wait is signalled through on windows

| Field | Type | |
| :--- | :--- | :--- |
| `native` | `usize` | the descriptor or the handle |

### WatchNotice

```mach
pub rec WatchNotice {
    slot: ptr;
    kind: u32;
}
```

one notice a watcher read

| Field | Type | |
| :--- | :--- | :--- |
| `slot` | `ptr` | the slot the notice is for, nil for WATCH_LOST |
| `kind` | `u32` | WATCH_CHANGED, WATCH_GONE or WATCH_LOST |

### IoQueue

```mach
pub rec IoQueue {
    handle:       usize;
    wake:         usize;
    wake_pending: usize;
    exposed:      usize;
    waiters:      usize;
}
```

native wait queue state owned by the portable completion runtime

| Field | Type | |
| :--- | :--- | :--- |
| `handle` | `usize` | the epoll or kqueue descriptor, or the completion port, which is also a Waitable ready while the queue holds anything its wait would take |
| `wake_pending` | `usize` | 1 from the first wake request until a poll takes it, so later requests in that window do nothing |
| `exposed` | `usize` | 1 while something other than a poll of the queue may wait on handle, as in a new queue. 0 only for an owner that keeps handle to itself |
| `waiters` | `usize` | the polls that may block  a wake reaches the kernel only when exposed or waiters is not 0. a poll that may block counts itself and then looks at wake_pending, and a wake sets wake_pending and then looks at the count, so whichever comes second sees the first, and the poll does not block or the wake is posted.  all are words because a signal handler can wake the queue, and word atomics take no lock on any target |

### IoCompletion

```mach
pub rec IoCompletion {
    context: u64;
    events:  u32;
    source:  u16;
    status:  i64;
    flags:   u64;
}
```

one completion a poll collected

| Field | Type | |
| :--- | :--- | :--- |
| `context` | `u64` | the value the registration carried, opaque to the OS, 0 for a wake. windows reports the address of the request's OVERLAPPED |
| `events` | `u32` | the IO_EVENT_ bits |
| `source` | `u16` | the id of the source that registered the context, 0 for a wake. it sits in the padding after events, so the record stays 32 bytes |
| `status` | `i64` | 0, or a negative native code |
| `flags` | `u64` | what the host adds, 0 where it adds nothing. windows reports the bytes the request transferred |

### SpawnStreams

```mach
pub def SpawnStreams: [3]i32
```

the descriptors a spawned child takes as its standard streams, by stream: a
non-negative one is installed there and -1 inherits the parent's stream

### ThreadBlock

```mach
pub rec ThreadBlock {
    self_addr:  usize;
    stack_low:  usize;
    stack_high: usize;
}
```

the per-thread block std installs for each thread it runs

the implementation owns the block of every thread it spawns and installs it
before the thread runs any std code. the runtime installs a static one for the
main thread before main, unless a loader owns that thread's thread pointer
(see OS-CONTRACT.md). its address identifies the thread while it lives.
it is not general thread-local storage. on linux it shares an area with the
thread's copy of the executable's thread-local template, at the thread
pointer on x86_64 and just below it on aarch64, riscv64 and riscv32.

| Field | Type | |
| :--- | :--- | :--- |
| `self_addr` | `usize` | the block's own address, written when it is installed. x86_64 linux reads the thread pointer through it (fs:[0]), as the psABI has every thread control block do |
| `stack_low` | `usize` | the lowest address of the thread's stack, recorded once where the implementation keeps the bounds here |
| `stack_high` | `usize` | one past the highest usable address of the thread's stack, or 0 where the block records no bounds |

### ExitRoutine

```mach
#[convention("platform")]
pub def ExitRoutine: fun(ptr)
```

a routine run on a thread as it ends, given the value it was armed with. the
system or a C backend calls it, so it takes the platform's convention

### DirectoryEntry

```mach
pub rec DirectoryEntry {
    name:      str;
    length:    usize;
    type_hint: u8;
}
```

the name is borrowed until the next cursor operation, including eof or failure

| Field | Type | |
| :--- | :--- | :--- |
| `name` | `str` | the entry's nul-terminated name |
| `length` | `usize` | its length in bytes |
| `type_hint` | `u8` | the entry's type as a DT_* value (0 unknown, 1 fifo, 2 character device, 4 directory, 6 block device, 8 regular, 10 symlink, 12 socket) |

### NativePath

```mach
pub rec NativePath {
    units: *Unit;
    size:  usize;
}
```

a whole path in native units, nul-terminated, as native_path gives it

| Field | Type | |
| :--- | :--- | :--- |
| `units` | `*Unit` | the path, borrowed from the UTF-8 input where that already is the native name, owned otherwise |
| `size` | `usize` | bytes owned, 0 when borrowed |

### NativeEntry

```mach
pub rec NativeEntry {
    name:      *Unit;
    length:    usize;
    type_hint: u8;
}
```

a directory entry in native units, borrowed until the next cursor
operation like a DirectoryEntry

| Field | Type | |
| :--- | :--- | :--- |
| `name` | `*Unit` | the entry's nul-terminated name in std.runtime.native units |
| `length` | `usize` | its length in units |

### DirectoryInitResult

```mach
pub rec DirectoryInitResult {
    code:         i64;
    cleanup_code: i64;
}
```

initialization failure and failed duplicate cleanup remain independent

| Field | Type | |
| :--- | :--- | :--- |
| `code` | `i64` | 0, or the negative code that stopped the initialization |
| `cleanup_code` | `i64` | 0, or the negative code of a duplicate that would not close |

### ProcessStatus

```mach
pub rec ProcessStatus {
    kind:        u8;
    code:        u32;
    signal:      i32;
    core_dumped: bool;
}
```

one observed change in a child's state

| Field | Type | |
| :--- | :--- | :--- |
| `kind` | `u8` | which change it is, one of the PROCESS_* states above |
| `code` | `u32` | the exit code when kind is PROCESS_EXITED, zero otherwise |
| `signal` | `i32` | the terminating or stopping signal for PROCESS_SIGNALED and PROCESS_STOPPED, zero otherwise |
| `core_dumped` | `bool` | whether a signaled child left a core dump |

### ProcessWaitError

```mach
pub rec ProcessWaitError {
    code:        i64;
    native_code: u32;
    operation:   u8;
}
```

why a process wait or the release of a child's handle failed

| Field | Type | |
| :--- | :--- | :--- |
| `code` | `i64` | the negated errno, zero when nothing failed |
| `native_code` | `u32` | the exact windows GetLastError, zero on posix |
| `operation` | `u8` | the PROCESS_OP_* stage that failed |

### FileLimit

```mach
pub rec FileLimit {
    soft:    u64;
    hard:    u64;
    ceiling: u64;
}
```

the open-file limit

| Field | Type | |
| :--- | :--- | :--- |
| `soft` | `u64` | the limit in force |
| `hard` | `u64` | its ceiling for an unprivileged raise |
| `ceiling` | `u64` | the highest soft value this process may set, which the implementation fills and a set ignores |

### MemoryLimit

```mach
pub rec MemoryLimit {
    soft: u64;
    hard: u64;
}
```

the locked-memory limit in bytes

| Field | Type | |
| :--- | :--- | :--- |
| `soft` | `u64` | the limit in force |
| `hard` | `u64` | its ceiling for an unprivileged raise |

### MemoryStatus

```mach
pub rec MemoryStatus {
    limit:     u64;
    available: u64;
}
```

how much memory a process may use, in bytes

| Field | Type | |
| :--- | :--- | :--- |
| `limit` | `u64` | the most it could come to hold: the machine's memory, or less where something around the process allows less |
| `available` | `u64` | how much more it could take now before the host swaps or refuses it. a file cache the host would drop to make room counts as available |

### WaitResult

```mach
pub rec WaitResult {
    pid:   i64;
    error: ProcessWaitError;
}
```

what a wait for a child came to

| Field | Type | |
| :--- | :--- | :--- |
| `pid` | `i64` | the child observed, 0 for no event or an error |
| `error` | `ProcessWaitError` | why nothing was observed |

### EnvironmentOf

```mach
pub tag EnvironmentOf[T]: u8 {
    given: **T;
    inherit;
}
```

the environment a spawn or exec hands its child, its entries in units T

| Case | Payload | |
| :--- | :--- | :--- |
| `given` | `**T` | a nil-terminated array of nul-terminated NAME=value entries in T, passed as given. a nil array is not an environment and is refused with EINVAL. it is the first case, so a zeroed environment is refused rather than inherited |
| `inherit` |  | this process's own environment in native units, with no conversion: CreateProcessW's NULL environment on windows, the envp the kernel gave the process on linux and darwin |

### Environment

```mach
pub def Environment: EnvironmentOf[u8]
```

the environment of a UTF-8 spawn, its entries in UTF-8

### NativeEnvironment

```mach
pub def NativeEnvironment: EnvironmentOf[Unit]
```

the environment of a native spawn, its entries in std.runtime.native units.
on linux and darwin the units are bytes, so it is Environment itself

### SpawnPlacement

```mach
pub tag SpawnPlacement: u8 {
    plain;
    grouped;
    detached;
    foreground;
    pty: isize;
}
```

where a spawn puts its child

| Case | Payload | |
| :--- | :--- | :--- |
| `plain` |  | in this process's group, with its terminal |
| `grouped` |  | leading a new group, a process group on linux and darwin and a job object on windows |
| `detached` |  | leading a new group, with no terminal |
| `foreground` |  | leading a new group that has this process's terminal, which every group has on windows, so there it is grouped |
| `pty` | `isize` | attached to a pseudo-terminal: slave fd on linux and darwin (used as the controlling terminal in a new session), HPCON on windows (inside a new job object) |

## Functions

### timespec_after

```mach
pub fun timespec_after(from: Timespec, nsec: i64) Timespec
```

the point on a clock some nanoseconds past another

| Parameter | |
| :--- | :--- |
| `from` | a point on the clock |
| `nsec` | how far past it, 0 or more |
| **returns** | the later point |

### timespec_left_ms

```mach
pub fun timespec_left_ms(now: Timespec, deadline: Timespec) i32
```

the whole milliseconds that cover the time left until a deadline

| Parameter | |
| :--- | :--- |
| `now` | the present on the deadline's clock |
| `deadline` | the point waited for, less than 2^31 milliseconds away |
| **returns** | the milliseconds, rounded up, 0 once the deadline is reached |

### io_wake_claim

```mach
pub fun io_wake_claim(queue: *IoQueue) bool
```

whether this request must post the native wake: only the first since the
last harvest does, and only for a waiter. a later request finds its work done
by the poll that takes the pending one, because that poll clears the flag
before its caller looks for work

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| **returns** | true when the caller must post the wake |

### io_wake_harvested

```mach
pub fun io_wake_harvested(queue: *IoQueue)
```

the posted wake was taken, or a claimed one could not be posted

| Parameter | |
| :--- | :--- |
| `queue` | the queue |

### io_poll_begin

```mach
pub fun io_poll_begin(queue: *IoQueue, timeout_ms: i32) i32
```

start a poll of the queue

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `timeout_ms` | how long the caller lets the poll block, negative for no limit |
| **returns** | how long it may block, which is not at all while a wake is pending |

### io_poll_end

```mach
pub fun io_poll_end(queue: *IoQueue, timeout_ms: i32, completions: *IoCompletion, capacity: usize, result: i64) i64
```

end a poll of the queue, reporting a wake that is pending but was not
collected, which is one no waiter needed when it was asked for

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `timeout_ms` | the timeout io_poll_begin was given |
| `completions` | what the poll filled |
| `capacity` | records completions holds. a pending wake that does not fit stays pending |
| `result` | completions filled, or a negative native code |
| **returns** | completions filled now, or that code |

### io_context_source

```mach
pub fun io_context_source(context: u64) u16
```

the source id a registered readiness context carries

| Parameter | |
| :--- | :--- |
| `context` | the context |
| **returns** | the source id, 0 for the runtime's own |

### io_source_context

```mach
pub fun io_source_context(source: u16, low: u64) u64
```

a readiness context for source from the source's own 48 low bits

| Parameter | |
| :--- | :--- |
| `source` | the source id |
| `low` | the source's own bits, the high 16 clear |
| **returns** | the context |

### spawn_streams_lift

```mach
pub fun spawn_streams_lift(streams: *SpawnStreams, lift: fun(i32) i64) i64
```

move the sources an install would overwrite out of the standard streams, so
the three installs that follow take what the caller named in any order

the child calls it before its first install, on descriptors of its own. the
copies are left for the child to close with everything else it inherited

| Parameter | |
| :--- | :--- |
| `streams` | the sources, each one below 3 that is not already its own stream replaced by a copy at 3 or above |
| `lift` | copies a descriptor to one at 3 or above, or returns a negative code |
| **returns** | 0, or the code of the copy that failed |

### posix_status

```mach
pub fun posix_status(raw: i32, continued: bool) ProcessStatus
```

native producers identify their own continued encoding before decoding

| Parameter | |
| :--- | :--- |
| `raw` | the wait status as the kernel gave it |
| `continued` | the caller's native code for a continued child matched |
| **returns** | the decoded status |

### posix_temp_dir

```mach
pub fun posix_temp_dir(found: i64, buf: *u8, cap: usize) i64
```

the posix temp directory: $TMPDIR as getenv found it, else "/tmp", under
getenv's truncation contract

| Parameter | |
| :--- | :--- |
| `found` | getenv's result for TMPDIR, already copied into buf when it fit |
| `buf` | destination buffer for the path |
| `cap` | buffer capacity in bytes |
| **returns** | full length of the path |

### posix_name_compare

```mach
pub fun posix_name_compare(left: *u8, left_length: usize, right: *u8, right_length: usize, output: *i32, too_long: i64) i64
```

the order of two variable names on a host that takes them as bytes: the first
byte that differs decides, and a name sorts before one it prefixes

| Parameter | |
| :--- | :--- |
| `left` | the left name, not terminated |
| `left_length` | its length in bytes, any pointer when zero |
| `right` | the right name, not terminated |
| `right_length` | its length in bytes, any pointer when zero |
| `output` | -1, 0 or 1, written only on success |
| `too_long` | the caller's native code for a length no object has |
| **returns** | 0, or too_long |

