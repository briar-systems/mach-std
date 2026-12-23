[std](../../README.md) / [net](../README.md) / [async](README.md) / **iocp**

# std.net.async.iocp

per-socket bookkeeping shared by the windows completion port backends
backend for std.net.async and std.net.async.local, signatures may change in a minor release (README, API surface)

the core decides what each state change on a socket makes due and makes no
native call itself, so a backend performs whatever a decision asks for and
every decision costs the same whatever else the backend holds. a backend
embeds one Link in each operation and hands the core the operation table and
the link's offset, so the core never owns or moves an operation

Source: [`src/net/async/iocp.mach`](../../../../src/net/async/iocp.mach)

Uses types from [`std.allocator`](../../allocator.md), [`std.io.runtime`](../../io/runtime.md), [`std.memory.table`](../../memory/table.md).

| Type | | |
| :--- | :--- | :--- |
| [`Link`](#link) | `rec` | the core's part of an operation, embedded in the backend's operation record |
| [`Lane`](#lane) | `rec` | the requests one direction of a socket has posted and those it holds back |
| [`Socket`](#socket) | `rec` | one native socket under one opening |
| [`Core`](#core) | `rec` | the socket records of one backend, their map and the control lists |

| Functions | |
| :--- | :--- |
| [`link`](#link-1) | the Link embedded in an operation record |
| [`socket_at`](#socket_at) | the socket record at a table index, which must be inside the table |
| [`reported_kind`](#reported_kind) | the kind a completion reports for an operation's |
| [`init`](#init) | the socket table starts at initial records and grows on demand |
| [`dnit`](#dnit) | release the socket table and map |
| [`aliases`](#aliases) | whether a caller range overlaps the socket table or the map |
| [`lookup`](#lookup) | the mapped record for a socket value, or NONE |
| [`trim`](#trim) | give back the socket records a peak grew: a chunk goes once it and the chunk below it hold no record in use, and the map is rehashed to the smaller table |
| [`acquire`](#acquire) | the record a submit for socket under opening joins |
| [`abort`](#abort) | an operation on a socket that is going away settles with status: an active request once its aborted packet arrives, a held request at once, and a pending control too when controls is set |
| [`unmap`](#unmap) | a submit no longer finds the record, so a reused socket value attaches fresh |
| [`transition`](#transition) | every state change goes through here, so the lane lists and the socket's in flight counts always agree with the states |
| [`must_defer`](#must_defer) | whether a request submitted now must wait behind the socket's earlier ones in its direction |
| [`forbids`](#forbids) | whether the socket's control refuses a new request of kind |
| [`join`](#join) | a free operation joins the socket record in state |
| [`release`](#release) | the operation leaves its socket and becomes free |
| [`take_deferred`](#take_deferred) | the oldest held request of either direction, now active, once nothing in flight holds it back |
| [`progress`](#progress) | settle what the socket's control is now waiting on |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `NONE` | `u32` | `0xffffffff` | no record or operation index |
| `FREE` | `u8` | `0` | an operation record not in use |
| `ACTIVE` | `u8` | `1` | an operation whose native request is outstanding |
| `CANCELLED` | `u8` | `2` | a driver cancel that waits for the operation's packet itself |
| `CANCEL_READY` | `u8` | `3` | settled with its result once its aborted packet arrives |
| `CONTROL_PENDING` | `u8` | `4` | a control waiting for its socket to allow it |
| `CONTROL_READY` | `u8` | `5` | settled with its result without a packet |
| `DEFERRED` | `u8` | `6` | a request held back so its lane posts in submission order |
| `ACQUIRED` | `u8` | `0` | acquire found the record of this opening |
| `CREATED` | `u8` | `1` | acquire made a record |
| `STALE` | `u8` | `2` | the handle's socket was closed and its value reused by a newer opening |
| `EXHAUSTED` | `u8` | `3` | acquire could not back a record |
| `SEND_FILE` | `std.io.runtime.Kind` | `0xff` | a write whose bytes come from a file, a kind of this layer's own that completes as a WRITE |

## Types

### Link

```mach
pub rec Link {
    state:     u8;
    kind:      std.io.runtime.Kind;
    socket:    u32;
    sock_prev: u32;
    sock_next: u32;
    lane_prev: u32;
    lane_next: u32;
    result:    i64;
}
```

the core's part of an operation, embedded in the backend's operation record

| Field | Type | |
| :--- | :--- | :--- |
| `state` | `u8` | one of the slot states above, changed only through the core |
| `kind` | `std.io.runtime.Kind` | the runtime kind the operation was joined with |
| `socket` | `u32` | index of the socket record the operation belongs to |
| `sock_prev` | `u32` | previous operation on the same socket |
| `sock_next` | `u32` | next operation on the same socket |
| `lane_prev` | `u32` | previous operation on the one lane list the state implies |
| `lane_next` | `u32` | next operation on that lane list |
| `result` | `i64` | the status a ready or cancel-ready operation settles with |

### Lane

```mach
pub rec Lane {
    inflight:      usize;
    alone:         usize;
    deferred_head: u32;
    deferred_tail: u32;
}
```

the requests one direction of a socket has posted and those it holds back

| Field | Type | |
| :--- | :--- | :--- |
| `inflight` | `usize` | requests whose native request is outstanding |
| `alone` | `usize` | the ones among them nothing else may be posted beside |
| `deferred_head` | `u32` | oldest held request |
| `deferred_tail` | `u32` | newest held request |

### Socket

```mach
pub rec Socket {
    socket:      usize;
    opening:     u64;
    ops_head:    u32;
    ops_tail:    u32;
    op_count:    usize;
    reads:       Lane;
    writes:      Lane;
    write_count: usize;
    control:     u32;
    mapped:      bool;
    associated:  bool;
    retired:     bool;
    live:        bool;
    index:       u32;
    next_free:   usize;
}
```

one native socket under one opening

| Field | Type | |
| :--- | :--- | :--- |
| `socket` | `usize` | the native socket value |
| `opening` | `u64` | the opening of the handle the record was acquired for |
| `ops_head` | `u32` | first operation on the socket |
| `ops_tail` | `u32` | last operation on the socket |
| `op_count` | `usize` | operations on the socket, the control included |
| `reads` | `Lane` | the read lane, where a readiness wait is posted alone |
| `writes` | `Lane` | the write lane, where a file's bytes are posted alone |
| `write_count` | `usize` | write-lane operations on the socket, in any state |
| `control` | `u32` | the socket's one shutdown or close, or NONE |
| `mapped` | `bool` | whether a submit for the socket value finds this record |
| `associated` | `bool` | whether the socket is associated with the completion port |
| `retired` | `bool` | whether the socket was detached under its opening, so a handle still carrying that opening is stale |
| `live` | `bool` | whether the record is in use |

### Core

```mach
pub rec Core {
    allocator:    std.allocator.Allocator;
    link_offset:  usize;
    sockets:      std.memory.table.Table;
    socket_pool:  std.memory.table.Pool;
    socket_map:   *u32;
    map_capacity: usize;
    mapped_count: usize;
    live_count:   usize;
    ready_head:   u32;
    ready_tail:   u32;
    pending_head: u32;
    pending_tail: u32;
}
```

the socket records of one backend, their map and the control lists

| Field | Type | |
| :--- | :--- | :--- |
| `allocator` | `std.allocator.Allocator` | where the socket table and map come from |
| `link_offset` | `usize` | offset of the Link inside the backend's operation record |
| `socket_pool` | `std.memory.table.Pool` | free records, lowest chunk first. a record is referenced only by the operations on it and by the map while mapped, never by a token, so it carries no generation |
| `socket_map` | `*u32` | open-addressed map from socket value to record index plus one |
| `mapped_count` | `usize` | records a submit can find |
| `live_count` | `usize` | records in use, mapped or still draining |
| `ready_head` | `u32` | oldest operation in the control-ready state |
| `pending_head` | `u32` | an operation in the control-pending state |

## Functions

### link

```mach
pub fun link(core: *Core, ops: *std.memory.table.Table, index: u32) *Link
```

the Link embedded in an operation record

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `ops` | the backend's operation table |
| `index` | the operation index |
| **returns** | the operation's Link |

### socket_at

```mach
pub fun socket_at(core: *Core, index: u32) *Socket
```

the socket record at a table index, which must be inside the table

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `index` | the record index |
| **returns** | the record |

### reported_kind

```mach
pub fun reported_kind(kind: std.io.runtime.Kind) std.io.runtime.Kind
```

the kind a completion reports for an operation's

| Parameter | |
| :--- | :--- |
| `kind` | the operation's kind |
| **returns** | the runtime kind |

### init

```mach
pub fun init(core: *Core, a: *std.allocator.Allocator, link_offset: usize, initial: usize) bool
```

the socket table starts at initial records and grows on demand

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `a` | where the tables come from, whose context outlives the core |
| `link_offset` | where an operation record keeps its Link |
| `initial` | the records the socket table starts with |
| **returns** | false when there is no memory |

### dnit

```mach
pub fun dnit(core: *Core) err[std.allocator.Error]
```

release the socket table and map. operations still joined are not touched

| Parameter | |
| :--- | :--- |
| `core` | the core, nil is ignored |
| **returns** | ok, or the first refusal the allocator reported, with the core empty either way |

### aliases

```mach
pub fun aliases(core: *Core, data: *u8, len: usize) bool
```

whether a caller range overlaps the socket table or the map

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `data` | start of the range |
| `len` | bytes in the range |
| **returns** | true on overlap, and also when the map size cannot be computed |

### lookup

```mach
pub fun lookup(core: *Core, socket: usize) u32
```

the mapped record for a socket value, or NONE

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `socket` | the native socket |
| **returns** | the record's index, or NONE |

### trim

```mach
pub fun trim(core: *Core)
```

give back the socket records a peak grew: a chunk goes once it and the chunk
below it hold no record in use, and the map is rehashed to the smaller table.
only free records are released, so no operation's socket moves

| Parameter | |
| :--- | :--- |
| `core` | the core |

### acquire

```mach
pub fun acquire(core: *Core, ops: *std.memory.table.Table, socket: usize, opening: u64, index: *u32) u8
```

the record a submit for socket under opening joins. an older opening is a
handle whose socket was closed outside the driver and reused, and a retired
record's own opening is a handle whose socket was detached, here or on any
other driver. a record whose value another socket has taken over since, known
from the value's opening or from this one being newer, is dropped, and its
operations settle in the background

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `ops` | the operation table |
| `socket` | the native socket |
| `opening` | the handle's opening |
| `index` | receives the record on ACQUIRED or CREATED |
| **returns** | ACQUIRED, CREATED, STALE or EXHAUSTED |

### abort

```mach
pub fun abort(core: *Core, ops: *std.memory.table.Table, index: u32, controls: bool, status: i64) bool
```

an operation on a socket that is going away settles with status: an active
request once its aborted packet arrives, a held request at once, and a
pending control too when controls is set

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `ops` | the operation table |
| `index` | the operation's index |
| `controls` | settle a pending shutdown or close too |
| `status` | the status it completes with |
| **returns** | whether the request was active, so the caller must abort it natively |

### unmap

```mach
pub fun unmap(core: *Core, index: u32)
```

a submit no longer finds the record, so a reused socket value attaches fresh.
the record is recycled once its last operation leaves

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `index` | the socket record's index |

### transition

```mach
pub fun transition(core: *Core, ops: *std.memory.table.Table, index: u32, state: u8, result: i64)
```

every state change goes through here, so the lane lists and the socket's in
flight counts always agree with the states

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `ops` | the operation table |
| `index` | the operation's index |
| `state` | the state to enter |
| `result` | the status a control-ready operation completes with |

### must_defer

```mach
pub fun must_defer(core: *Core, sock: u32, kind: std.io.runtime.Kind) bool
```

whether a request submitted now must wait behind the socket's earlier ones in
its direction. a readiness wait and the reads around it settle in submission
order, since a zero-byte receive posted beside a read could find the read's
bytes already taken and report a false end of stream. a file and the writes
around it do too, since a file goes out in several sends of the kernel's own
and nothing keeps another write from landing between them. the rest post at once

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `sock` | the socket record's index |
| `kind` | the operation kind |
| **returns** | true when it must wait |

### forbids

```mach
pub fun forbids(core: *Core, ops: *std.memory.table.Table, sock: u32, kind: std.io.runtime.Kind) bool
```

whether the socket's control refuses a new request of kind. a close refuses
every request, and a shutdown refuses writes and a second shutdown

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `ops` | the backend's operation table |
| `sock` | the socket record |
| `kind` | the kind asking to join |
| **returns** | whether the request must be refused |

### join

```mach
pub fun join(core: *Core, ops: *std.memory.table.Table, sock: u32, index: u32, kind: std.io.runtime.Kind, state: u8)
```

a free operation joins the socket record in state

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `ops` | the operation table |
| `sock` | the socket record's index |
| `index` | the operation's index |
| `kind` | the operation kind |
| `state` | the state it starts in |

### release

```mach
pub fun release(core: *Core, ops: *std.memory.table.Table, index: u32) u32
```

the operation leaves its socket and becomes free

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `ops` | the operation table |
| `index` | the operation's index |
| **returns** | the socket record, or NONE once the record was recycled |

### take_deferred

```mach
pub fun take_deferred(core: *Core, ops: *std.memory.table.Table, sock: u32) u32
```

the oldest held request of either direction, now active, once nothing in
flight holds it back. the caller posts it

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `ops` | the operation table |
| `sock` | the socket record's index |
| **returns** | the operation to post, or NONE |

### progress

```mach
pub fun progress(core: *Core, ops: *std.memory.table.Table, sock: u32) u32
```

settle what the socket's control is now waiting on. a close becomes ready
once it is the socket's last operation. a shutdown is due once no write is
left, and the caller shuts the socket down and moves it to ready

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `ops` | the operation table |
| `sock` | the socket record's index |
| **returns** | a shutdown that is due, or NONE |

