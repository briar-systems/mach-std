[std](../README.md) / [filesystem](README.md) / **watch**

# std.filesystem.watch

notices that a directory's names or a file changed, without polling

a watcher holds any number of watches and says which of them to look at
again. a notice is a hint and no record of what happened: it says the watch's
subject may differ from what its caller last read, and the caller reads the
subject again to learn how. notices are coalesced, one may arrive for a
change that left nothing different, and none carries a name.

a watch has one of two subjects. ENTRIES is the names a directory holds: a
notice follows a name added, removed or renamed in it, and none follows a
write to a file in it. FILE is a file by its path: a notice follows a write,
a status change, its removal, its replacement by another file and its
appearing where none was. the path is followed and not the file, so the
watch outlives a writer that renames a new file over the old one. a path
that ends in a symbolic link is followed through it where `capabilities`
says `links`: a write to the file the link names is told, and so is the link
coming to name another. a link that names no file does not tell of that file
appearing, nor a chain of links of a later one being pointed elsewhere.
where `links` reads false the link is watched as its directory holds it, and
a write through it goes unreported.

no watch is recursive. a caller that shows a tree watches the directories it
shows.

the watcher and every watch are records the caller holds at a fixed address,
the watcher from make to close and a watch from add to drop, and nothing is
allocated. a watch's path is borrowed for as long: a host may read it again
to see what it names now. a watcher belongs to the thread that made it.

nothing here waits. `waitable` is what a wait watches beside its other
objects, and `attend` puts the watcher on a wait queue, so the wait a program
already makes returns once a notice can be read:

  attend(?w, queue, 7);
  for {
      os.io_queue_wait(queue, -1);
      for {
          val e: res[opt[Event], io_error.Error] = next(?w);
          if (sel e.err || sel e.ok.none) { brk; }
          # e.ok.some.watch is stale: read its subject again
      }
  }

a host refuses a watch it cannot keep, as one past the user's limit of them.
the caller then falls back to looking on its own schedule, as with
std.io.file's watch_scan, which is also the only way to learn of a change
on a filesystem that sends no notices.

Source: [`src/filesystem/watch.mach`](../../../src/filesystem/watch.mach)

Uses types from [`std.io.error`](../io/error.md), [`std.system.os`](../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`Subject`](#subject) | `def` | what a watch looks at |
| [`Kind`](#kind) | `def` | what a notice says |
| [`Watch`](#watch) | `rec` | one watch, held at a fixed address from add to drop |
| [`Watcher`](#watcher) | `rec` | a watcher, held at a fixed address from make to close |
| [`Event`](#event) | `rec` | one notice |
| [`Capabilities`](#capabilities) | `rec` | what watching provides on this target |

| Functions | |
| :--- | :--- |
| [`capabilities`](#capabilities-1) | watching's capabilities on this target |
| [`make`](#make) | make a watcher with no watches |
| [`close`](#close) | close a watcher, ending every watch added to it and taking it off the queue it attends |
| [`add`](#add) | watch what a path names |
| [`add_native`](#add_native) | add for a name in std.runtime.native units, which reach the host unchanged |
| [`drop`](#drop) | end a watch, after which its record is the caller's to release |
| [`next`](#next) | the next notice, without waiting for one |
| [`waitable`](#waitable) | what a wait can watch beside its own objects to end once a notice can be read: a descriptor polled for reading on linux and darwin, a handle on windows |
| [`attend`](#attend) | have a queue's wait return once the watcher has a notice to read, alongside whatever else the queue watches |
| [`leave`](#leave) | take the watcher off the queue it attends |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `ENTRIES` | `Subject` | `1` | the names a directory holds |
| `FILE` | `Subject` | `2` | a file by its path |
| `CHANGED` | `Kind` | `1` | the watch's subject may differ from what was last read of it |
| `GONE` | `Kind` | `2` | the watch ended, since the directory that held it was removed or moved |
| `LOST` | `Kind` | `3` | the host dropped notices: every watch of the watcher may have changed |

## Types

### Subject

```mach
pub def Subject: u8
```

what a watch looks at

### Kind

```mach
pub def Kind: u8
```

what a notice says

### Watch

```mach
pub rec Watch {
    slot:  std.system.os.WatchSlot;
    owner: *Watcher;
    key:   usize;
}
```

one watch, held at a fixed address from add to drop

| Field | Type | |
| :--- | :--- | :--- |
| `slot` | `std.system.os.WatchSlot` | the host's watch. it is the record's first field, so a notice's slot is its watch |
| `owner` | `*Watcher` | the watcher it was last added to, nil when it was never added or was dropped |
| `key` | `usize` | the caller's own word, which add and drop leave alone |

### Watcher

```mach
pub rec Watcher {
    port:    std.system.os.WatchPort;
    queue:   *std.system.os.IoQueue;
    context: u64;
    pending: [PENDING]std.system.os.WatchNotice;
    at:      usize;
    count:   usize;
    open:    bool;
}
```

a watcher, held at a fixed address from make to close

| Field | Type | |
| :--- | :--- | :--- |
| `port` | `std.system.os.WatchPort` | the host's watcher |
| `queue` | `*std.system.os.IoQueue` | the queue it attends, nil for none |
| `context` | `u64` | the context that queue's event carries |
| `pending` | `[PENDING]std.system.os.WatchNotice` | notices read from the host and not yet returned |
| `at` | `usize` | the next of pending to return |
| `count` | `usize` | the notices pending holds |
| `open` | `bool` | made and not closed |

### Event

```mach
pub rec Event {
    kind:  Kind;
    watch: *Watch;
}
```

one notice

| Field | Type | |
| :--- | :--- | :--- |
| `kind` | `Kind` | CHANGED, GONE or LOST |
| `watch` | `*Watch` | the watch it is for, nil for LOST |

### Capabilities

```mach
pub rec Capabilities {
    recursive: bool;
    moves:     bool;
    links:     bool;
}
```

what watching provides on this target

| Field | Type | |
| :--- | :--- | :--- |
| `recursive` | `bool` | a watch covers a directory's descendants |
| `moves` | `bool` | a watched directory that is renamed reports GONE. where this reads false its watch goes on reporting from where the directory went, and whoever watches the directory above it learns that it moved |
| `links` | `bool` | a FILE whose path ends in a symbolic link reports a write to the file the link names. where this reads false the link is watched as its directory holds it |

## Functions

### capabilities

```mach
pub fun capabilities() Capabilities
```

watching's capabilities on this target

### make

```mach
pub fun make(w: *Watcher) err[std.io.error.Error]
```

make a watcher with no watches

| Parameter | |
| :--- | :--- |
| `w` | receives the watcher, which stays where it is until close |
| **returns** | the native refusal |

### close

```mach
pub fun close(w: *Watcher) err[std.io.error.Error]
```

close a watcher, ending every watch added to it and taking it off the queue
it attends. a watcher already closed is closed again without complaint

| Parameter | |
| :--- | :--- |
| **returns** | the first native refusal, after every step has run |

### add

```mach
pub fun add(w: *Watcher, watch: *Watch, path: Path, subject: Subject) err[std.io.error.Error]
```

watch what a path names. a relative path is resolved against the working
directory, so a program that changes its working directory gives absolute
ones. a FILE need not exist, though its directory must

| Parameter | |
| :--- | :--- |
| `w` | the open watcher |
| `watch` | receives the watch. it stays where it is until drop, and is added to one watcher at a time: one still added is refused with INVALID |
| `path` | the directory for ENTRIES, the file for FILE, borrowed until drop |
| `subject` | ENTRIES or FILE |
| **returns** | INVALID for a watch still added, which stays as it was, or the native refusal, which leaves the watch not added |

### add_native

```mach
pub fun add_native(w: *Watcher, watch: *Watch, name: *Unit, subject: Subject) err[std.io.error.Error]
```

add for a name in std.runtime.native units, which reach the host unchanged

| Parameter | |
| :--- | :--- |
| `w` | the open watcher |
| `watch` | receives the watch, as in add |
| `name` | what to watch, borrowed until drop |
| `subject` | ENTRIES or FILE |
| **returns** | INVALID for a watch still added, or the native refusal |

### drop

```mach
pub fun drop(w: *Watcher, watch: *Watch) err[std.io.error.Error]
```

end a watch, after which its record is the caller's to release. no notice
for it is returned afterwards, one read before the drop included. a watch
that is not added, or whose watcher closed, is dropped without complaint

| Parameter | |
| :--- | :--- |
| **returns** | INVALID for a watch added to another watcher, or the native refusal |

### next

```mach
pub fun next(w: *Watcher) res[opt[Event], std.io.error.Error]
```

the next notice, without waiting for one. a watch is reported CHANGED once
however often its subject changed since the last read of the host. a watcher
that attends a queue is armed on it again by the call that finds no notice

| Parameter | |
| :--- | :--- |
| **returns** | the notice, absent when none is waiting, or the native refusal |

### waitable

```mach
pub fun waitable(w: *Watcher) res[std.system.os.Waitable, std.io.error.Error]
```

what a wait can watch beside its own objects to end once a notice can be
read: a descriptor polled for reading on linux and darwin, a handle on
windows. `next` until it has none takes what woke the wait

| Parameter | |
| :--- | :--- |
| **returns** | the waitable, borrowed until close, or CLOSED |

### attend

```mach
pub fun attend(w: *Watcher, queue: *std.system.os.IoQueue, context: u64) err[std.io.error.Error]
```

have a queue's wait return once the watcher has a notice to read, alongside
whatever else the queue watches

the queue reports the watcher once and `next` arms it again when it finds no
notice, so after the queue's wait returns, read with `next` until it has
none. attending with a notice already waiting reports at once

| Parameter | |
| :--- | :--- |
| `queue` | the queue to wake, which outlives the watcher or its `leave` |
| `context` | the nonzero context the queue's event carries |
| **returns** | INVALID for a watcher that attends another queue, or the native refusal |

### leave

```mach
pub fun leave(w: *Watcher) err[std.io.error.Error]
```

take the watcher off the queue it attends. one that attends none is left alone

| Parameter | |
| :--- | :--- |
| **returns** | the native refusal |

