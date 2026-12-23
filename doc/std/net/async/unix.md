[std](../../README.md) / [net](../README.md) / [async](README.md) / **unix**

# std.net.async.unix

bounded linux and darwin readiness backend for internet sockets
backend for std.net.async, signatures may change in a minor release (README, API surface)
the engine is std.net.async.readiness, and std.net.async.linux and .darwin hold
the control-message layout and the batch calls that differ between the two.
a local socket carries descriptor rights this byte backend cannot observe. std.net.async.local owns those.
attached handles remain exclusively owned by this backend through completion and close.

Source: [`src/net/async/unix.mach`](../../../../src/net/async/unix.mach)

Uses types from [`std.allocator`](../../allocator.md), [`std.net.async.readiness`](readiness.md), [`std.net.async.types`](types.md), [`std.net.ip`](../ip.md), [`std.system.os.shared`](../../system/os/shared.md).

| Functions | |
| :--- | :--- |
| [`close_socket`](#close_socket) | close a socket the driver owns, with no operation on it, and drop its record |
| [`init`](#init) | initial is the size the backend starts at: the operation, resource and ready tables grow on demand and the resource map rehashes with them |
| [`submit_accept`](#submit_accept) | queue an accept on a listening socket |
| [`submit_connect`](#submit_connect) | queue a connect of a socket to a peer |
| [`submit_write_vector`](#submit_write_vector) | queue a vectored write |
| [`submit_receive_batch`](#submit_receive_batch) | queue a receive of up to count datagrams |
| [`submit_send_batch`](#submit_send_batch) | queue a send of count datagrams, each to its own peer |
| [`detach`](#detach) | give up a socket with nothing queued on it, so another backend can take it |
| [`adopt`](#adopt) | take a socket another backend detached, under the opening its handle now carries, so a handle with an older opening is refused as stale |

---

## Functions

### close_socket

```mach
pub fun close_socket(backend: *std.net.async.readiness.Backend, native: usize, opening: u64) i64
```

close a socket the driver owns, with no operation on it, and drop its record

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `native` | the native socket |
| `opening` | the opening it was submitted under. a record goes by the native value alone here |
| **returns** | 0, or a negative native error |

### init

```mach
pub fun init(backend: *std.net.async.readiness.Backend, queue: *std.system.os.shared.IoQueue, a: *std.allocator.Allocator, initial: usize, source_id: u16) i64
```

initial is the size the backend starts at: the operation, resource and ready
tables grow on demand and the resource map rehashes with them

| Parameter | |
| :--- | :--- |
| `backend` | the backend to initialize |
| `queue` | the runtime's queue, borrowed |
| `a` | where the tables, the resource map and the completion batch come from. the backend keeps a copy, so a's context must outlive it |
| `initial` | the records each table starts with |
| `source_id` | the runtime's id for this driver, never 0 |
| **returns** | 0, or a negative native error |

### submit_accept

```mach
pub fun submit_accept(backend: *std.net.async.readiness.Backend, listener: usize, opening: u64, peer: *std.net.ip.Endpoint, context: u64, token: *std.net.async.types.Token) i64
```

queue an accept on a listening socket

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `listener` | the native listening socket |
| `opening` | the handle's opening |
| `peer` | receives the peer's endpoint, nil to skip it. borrowed until the operation completes |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error or STATUS_STALE. the completion's resource is the accepted socket, nonblocking and owned by the caller |

### submit_connect

```mach
pub fun submit_connect(backend: *std.net.async.readiness.Backend, native: usize, opening: u64, peer: std.net.ip.Endpoint, context: u64, token: *std.net.async.types.Token) i64
```

queue a connect of a socket to a peer

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `native` | the native socket |
| `opening` | the handle's opening |
| `peer` | the endpoint to connect to, copied |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error or STATUS_STALE |

### submit_write_vector

```mach
pub fun submit_write_vector(backend: *std.net.async.readiness.Backend, native: usize, opening: u64, vectors: *std.system.os.shared.IoVector, count: usize, context: u64, token: *std.net.async.types.Token) i64
```

queue a vectored write

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `native` | the native socket |
| `opening` | the handle's opening |
| `vectors` | the buffers, borrowed with their bytes until the operation completes |
| `count` | buffers in vectors, 1 to 1024 |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error or STATUS_STALE |

### submit_receive_batch

```mach
pub fun submit_receive_batch(backend: *std.net.async.readiness.Backend, native: usize, opening: u64, packets: *std.net.async.types.Packet, count: usize, context: u64, token: *std.net.async.types.Token) i64
```

queue a receive of up to count datagrams. the socket is configured to report
packet metadata the first time it is seen under an opening

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `native` | the native datagram socket |
| `opening` | the handle's opening |
| `packets` | the packets to fill, borrowed until the operation completes |
| `count` | packets in the batch, at least 1 |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error or STATUS_STALE. the completion's items is the packets filled |

### submit_send_batch

```mach
pub fun submit_send_batch(backend: *std.net.async.readiness.Backend, native: usize, opening: u64, packets: *std.net.async.types.Packet, count: usize, context: u64, token: *std.net.async.types.Token) i64
```

queue a send of count datagrams, each to its own peer

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `native` | the native datagram socket |
| `opening` | the handle's opening |
| `packets` | the packets to send, borrowed until the operation completes |
| `count` | packets in the batch, at least 1 |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, a negative native error or STATUS_STALE, or the refusal of an invalid packet. the completion's items is the packets sent |

### detach

```mach
pub fun detach(backend: *std.net.async.readiness.Backend, native: usize, opening: u64) i64
```

give up a socket with nothing queued on it, so another backend can take it.
its registration goes and the socket stays open. its resource is kept, retired
under opening, so a handle still carrying opening is refused as stale until a
newer opening reuses the value

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `native` | the native socket |
| `opening` | the handle's opening |
| **returns** | 0, EBUSY while an operation or a close is queued on it, STATUS_STALE for a handle this backend already knows to be stale, ENOMEM when no resource can be kept, or the native refusal to deregister, which leaves the resource as it was |

### adopt

```mach
pub fun adopt(backend: *std.net.async.readiness.Backend, native: usize, opening: u64) i64
```

take a socket another backend detached, under the opening its handle now
carries, so a handle with an older opening is refused as stale. the socket is
registered with its first operation

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `native` | the native socket |
| `opening` | the handle's opening |
| **returns** | 0, STATUS_STALE when this backend knows the value under a newer opening, the refusal of a socket that is not an internet socket, or ENOMEM |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Packet` | `rec` | [`std.net.async.types.Packet`](types.md#packet) | packet storage is borrowed until its operation completes |
| `Token` | `rec` | [`std.net.async.types.Token`](types.md#token) | names one operation a backend holds, refused once the slot is reused |
| `NativeCompletion` | `rec` | [`std.net.async.types.NativeCompletion`](types.md#nativecompletion) | what a backend reports for one finished operation |
| `CANCEL_NEEDS_NATIVE_CONTROL` | `val` | [`std.net.async.readiness.CANCEL_NEEDS_NATIVE_CONTROL`](readiness.md#constants) | cancel ends native access synchronously, so it runs while no thread is inside the native wait |
| `Backend` | `rec` | [`std.net.async.readiness.Backend`](readiness.md#backend) | a readiness backend: the native queue, the tables and the finished queue |
| `aliases` | `fun` | [`std.net.async.readiness.aliases`](readiness.md#aliases) | whether a caller range overlaps memory the backend owns |
| `submit_read` | `fun` | [`std.net.async.readiness.submit_read`](readiness.md#submit_read) | queue a read into a borrowed buffer |
| `submit_readable` | `fun` | [`std.net.async.readiness.submit_readable`](readiness.md#submit_readable) | wait for the stream to be readable without a buffer: the completion reports end_of_stream at orderly EOF, and nothing is read |
| `submit_write` | `fun` | [`std.net.async.readiness.submit_write`](readiness.md#submit_write) | queue a write from a borrowed buffer |
| `submit_send_file` | `fun` | [`std.net.async.readiness.submit_send_file`](readiness.md#submit_send_file) | queue a send of part of a file |
| `submit_shutdown_write` | `fun` | [`std.net.async.readiness.submit_shutdown_write`](readiness.md#submit_shutdown_write) | queue a shutdown of the write side, behind the writes already queued |
| `submit_close` | `fun` | [`std.net.async.readiness.submit_close`](readiness.md#submit_close) | queue a close, which cancels every queued operation and closes the native socket |
| `cancel` | `fun` | [`std.net.async.readiness.cancel`](readiness.md#cancel) | cancel an operation |
| `flush` | `fun` | [`std.net.async.readiness.flush`](readiness.md#flush) | publish the finished operations without waiting |
| `dispatch` | `fun` | [`std.net.async.readiness.dispatch`](readiness.md#dispatch) | handle one event the runtime's shared queue delivered |
| `poll` | `fun` | [`std.net.async.readiness.poll`](readiness.md#poll) | one thread owns poll and completion retrieval |
| `completion` | `fun` | [`std.net.async.readiness.completion`](readiness.md#completion) | copy out one completion the last publish made readable |
| `dnit` | `fun` | [`std.net.async.readiness.dnit`](readiness.md#dnit) | release the backend, its idle resources and their registrations |

