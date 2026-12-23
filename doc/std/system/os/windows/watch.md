[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **watch**

# std.system.os.windows.watch

notices of changes to a directory's names or to a file, read without polling

Source: [`src/system/os/windows/watch.mach`](../../../../../src/system/os/windows/watch.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Type | | |
| :--- | :--- | :--- |
| [`WatchSlot`](#watchslot) | `rec` | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| [`WatchPort`](#watchport) | `rec` | a watcher: an event every finished read signals and the slots reading, held by its caller at a fixed address from watch_open to watch_close |

| Functions | |
| :--- | :--- |
| [`watch_open`](#watch_open) | open a watcher with no watches |
| [`watch_leave`](#watch_leave) | take the watcher off a queue watch_attend put it on |
| [`watch_close`](#watch_close) | close a watcher, ending every watch added to it and leaving the queue it attends |
| [`watch_waitable`](#watch_waitable) | what a wait can watch beside others: signalled once a notice can be read |
| [`watch_attend`](#watch_attend) | have queue's wait return once the watcher has a notice to read: a wait completion packet (windows 8 and later) makes the watcher's event a completion on the queue's port |
| [`watch_add_native`](#watch_add_native) | watch what a native name names against dirfd, as kind says |
| [`watch_add`](#watch_add) | watch_add_native for a UTF-8 path, converted once |
| [`watch_drop`](#watch_drop) | end a watch, whose slot its caller may then release |
| [`watch_read`](#watch_read) | read the notices waiting, without waiting for one |

---

## Types

### WatchSlot

```mach
pub rec WatchSlot {
    next:       *WatchSlot;
    prev:       *WatchSlot;
    port:       *WatchPort;
    handle:     isize;
    kind:       u32;
    length:     u32;
    reading:    bool;
    overlapped: OVERLAPPED;
    name:       [256]u16;
    buffer:     [WATCH_WORDS]u32;
}
```

one watch, held by its caller at a fixed address from watch_add to watch_drop

every watch is an overlapped read of a directory's changes: the directory's
own for its names, and for a file the directory that holds it, filtered by
the file's name there, so the watch outlives a file replaced by a rename
over it

| Field | Type | |
| :--- | :--- | :--- |
| `next` | `*WatchSlot` | the slot added before this one |
| `prev` | `*WatchSlot` | the slot added after it |
| `port` | `*WatchPort` | the watcher it is added to, nil when it is not added |
| `handle` | `isize` | the directory, 0 once it left |
| `kind` | `u32` | WATCH_ENTRIES or WATCH_FILE |
| `length` | `u32` | the units of name |
| `reading` | `bool` | a read is outstanding, and writes overlapped and buffer when it ends |
| `overlapped` | `OVERLAPPED` | the outstanding read's block |
| `name` | `[256]u16` | for a file, its name in its directory |
| `buffer` | `[WATCH_WORDS]u32` | the change records the read fills |

### WatchPort

```mach
pub rec WatchPort {
    head:   *WatchSlot;
    event:  isize;
    packet: isize;
}
```

a watcher: an event every finished read signals and the slots reading, held
by its caller at a fixed address from watch_open to watch_close

| Field | Type | |
| :--- | :--- | :--- |
| `head` | `*WatchSlot` | the slots added, newest first |
| `event` | `isize` | manual-reset, set when a read of any slot ends, 0 when closed |
| `packet` | `isize` | the wait packet that reports event on a queue, 0 when attending none |

## Functions

### watch_open

```mach
pub fun watch_open(port: *WatchPort) i64
```

open a watcher with no watches

| Parameter | |
| :--- | :--- |
| `port` | receives the watcher |
| **returns** | 0, or a negative native code |

### watch_leave

```mach
pub fun watch_leave(port: *WatchPort, queue: *std.system.os.shared.IoQueue) i64
```

take the watcher off a queue watch_attend put it on

| Parameter | |
| :--- | :--- |
| `port` | the watcher |
| `queue` | the queue it attends |
| **returns** | 0, also when it was not attending, or a negative native code |

### watch_close

```mach
pub fun watch_close(port: *WatchPort) i64
```

close a watcher, ending every watch added to it and leaving the queue it
attends. a watcher already closed is 0

| Parameter | |
| :--- | :--- |
| `port` | the watcher |
| **returns** | 0, EINVAL for nil, or a negative native code |

### watch_waitable

```mach
pub fun watch_waitable(port: *WatchPort) std.system.os.shared.Waitable
```

what a wait can watch beside others: signalled once a notice can be read

| Parameter | |
| :--- | :--- |
| `port` | the watch port |
| **returns** | the waitable, valid while the port is open |

### watch_attend

```mach
pub fun watch_attend(port: *WatchPort, queue: *std.system.os.shared.IoQueue, context: u64) i64
```

have queue's wait return once the watcher has a notice to read: a wait
completion packet (windows 8 and later) makes the watcher's event a
completion on the queue's port. the queue reports it once: a call for a
watcher already attending arms it again, and reports at once when a notice
is waiting

| Parameter | |
| :--- | :--- |
| `port` | the watcher |
| `queue` | the queue that is to report it |
| `context` | the nonzero context the queue's event carries, as its overlapped pointer |
| **returns** | 0, or a negative native code |

### watch_add_native

```mach
pub fun watch_add_native(port: *WatchPort, slot: *WatchSlot, dirfd: i32, path: *u16, kind: u32) i64
```

watch what a native name names against dirfd, as kind says. a file need not
exist, its directory must

| Parameter | |
| :--- | :--- |
| `port` | the watcher |
| `slot` | receives the watch, and stays where it is until watch_drop |
| `dirfd` | the directory descriptor that resolves path, or AT_FDCWD |
| `path` | the path, nul-terminated UTF-16 |
| `kind` | WATCH_ENTRIES for a directory's names, WATCH_FILE for a file by its path |
| **returns** | 0, EINVAL for a slot port already holds, which stays added, or a negative native code, which leaves the slot not added |

### watch_add

```mach
pub fun watch_add(port: *WatchPort, slot: *WatchSlot, dirfd: i32, path: *u8, kind: u32) i64
```

watch_add_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| `port` | the watch port |
| `slot` | the watch's storage, fixed in place until it is dropped |
| `dirfd` | the directory descriptor that resolves the name |
| `path` | the path |
| `kind` | WATCH_FILE or WATCH_ENTRIES |
| **returns** | 0, or a negative native code |

### watch_drop

```mach
pub fun watch_drop(port: *WatchPort, slot: *WatchSlot) i64
```

end a watch, whose slot its caller may then release. notices already read
for it are the caller's to discard

| Parameter | |
| :--- | :--- |
| `port` | the watcher it was added to |
| `slot` | the watch |
| **returns** | 0, or EINVAL for a slot not added to port |

### watch_read

```mach
pub fun watch_read(port: *WatchPort, out: *std.system.os.shared.WatchNotice, capacity: usize) i64
```

read the notices waiting, without waiting for one

| Parameter | |
| :--- | :--- |
| `port` | the watcher |
| `out` | receives the notices |
| `capacity` | the notices out holds, at least one |
| **returns** | the notices written, 0 when none is waiting, or a negative native code |

