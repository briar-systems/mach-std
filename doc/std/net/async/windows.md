[std](../../README.md) / [net](../README.md) / [async](README.md) / **windows**

# std.net.async.windows

bounded windows IOCP backend and overlapped socket operations
backend for std.net.async, signatures may change in a minor release (README, API surface)

Source: [`src/net/async/windows.mach`](../../../../src/net/async/windows.mach)

Uses types from [`std.allocator`](../../allocator.md), [`std.net.async.iocp.port`](iocp/port.md), [`std.net.async.types`](types.md), [`std.net.ip`](../ip.md), [`std.system.os.shared`](../../system/os/shared.md).

| Type | | |
| :--- | :--- | :--- |
| [`Operation`](#operation) | `rec` | every field touched by the kernel is stable until its IOCP packet is consumed |

| Functions | |
| :--- | :--- |
| [`init`](#init) | initial is the size the backend starts at: every table grows on demand |
| [`detach`](#detach) | give up a socket with nothing on it, so another backend can take it: the socket leaves the completion port and stays open, and its record is retired under opening so a handle still carrying it is refused as stale |
| [`submit_read`](#submit_read) | post an overlapped read into a borrowed buffer |
| [`submit_readable`](#submit_readable) | wait for the stream to be readable without a buffer: an overlapped zero-byte receive, settled on completion by the queued byte count |
| [`submit_write`](#submit_write) | post an overlapped write from a borrowed buffer |
| [`submit_write_vector`](#submit_write_vector) | post an overlapped vectored write |
| [`submit_accept`](#submit_accept) | post an overlapped accept on a listening socket, into a socket made for it here |
| [`submit_connect`](#submit_connect) | post an overlapped connect, binding the socket first when it is unbound |
| [`submit_receive_batch`](#submit_receive_batch) | post a receive of up to count datagrams |
| [`submit_send_batch`](#submit_send_batch) | post a send of count datagrams, one after another, each to its own peer |

---

## Types

### Operation

```mach
pub rec Operation {
    header:         std.net.async.iocp.port.Header;
    vectors:        [16]std.net.async.iocp.port.NativeBuffer;
    vector_count:   usize;
    peer:           *std.net.ip.Endpoint;
    packets:        *std.net.async.types.Packet;
    packet_count:   usize;
    packet_index:   usize;
    batch_bytes:    usize;
    address_length: i32;
    control:        [128]u8;
    message:        NativeMessage;
}
```

every field touched by the kernel is stable until its IOCP packet is consumed

| Field | Type | |
| :--- | :--- | :--- |
| `header` | `std.net.async.iocp.port.Header` | the part the completion port layer owns, first so one address names both |

## Functions

### init

```mach
pub fun init(backend: *Backend, queue: *std.system.os.shared.IoQueue, a: *std.allocator.Allocator, initial: usize, source_id: u16) i64
```

initial is the size the backend starts at: every table grows on demand

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `queue` | the runtime's queue, borrowed |
| `a` | where the tables come from, whose context outlives the backend |
| `initial` | the records each table starts with |
| `source_id` | the runtime's id for this driver, never 0 |
| **returns** | 0, or a negative native error |

### detach

```mach
pub fun detach(backend: *Backend, resource: usize, opening: u64) i64
```

give up a socket with nothing on it, so another backend can take it: the
socket leaves the completion port and stays open, and its record is retired
under opening so a handle still carrying it is refused as stale

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource` | the native socket |
| `opening` | the handle's opening |
| **returns** | 0, or a negative native error or STATUS_STALE |

### submit_read

```mach
pub fun submit_read(backend: *Backend, resource: usize, opening: u64, buffer: *u8, length: usize, context: u64, token: *std.net.async.types.Token) i64
```

post an overlapped read into a borrowed buffer

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource` | the native socket |
| `opening` | the handle's opening |
| `buffer` | where the bytes go, borrowed until the operation completes |
| `length` | the buffer size in bytes, at most 0xffffffff |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once posted or held behind an earlier readiness wait, or a negative native error or STATUS_STALE |

### submit_readable

```mach
pub fun submit_readable(backend: *Backend, resource: usize, opening: u64, context: u64, token: *std.net.async.types.Token) i64
```

wait for the stream to be readable without a buffer: an overlapped zero-byte
receive, settled on completion by the queued byte count

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource` | the native socket |
| `opening` | the handle's opening |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error or STATUS_STALE |

### submit_write

```mach
pub fun submit_write(backend: *Backend, resource: usize, opening: u64, buffer: *u8, length: usize, context: u64, token: *std.net.async.types.Token) i64
```

post an overlapped write from a borrowed buffer

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource` | the native socket |
| `opening` | the handle's opening |
| `buffer` | the bytes to send, borrowed until the operation completes |
| `length` | bytes to send, at most 0xffffffff |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once posted, or a negative native error or STATUS_STALE |

### submit_write_vector

```mach
pub fun submit_write_vector(backend: *Backend, resource: usize, opening: u64, vectors: *std.system.os.shared.IoVector, count: usize, context: u64, token: *std.net.async.types.Token) i64
```

post an overlapped vectored write

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource` | the native socket |
| `opening` | the handle's opening |
| `vectors` | the buffers, copied into the operation. their bytes are borrowed until it completes |
| `count` | buffers in vectors, 1 to 16, totalling at most 0xffffffff bytes |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once posted, or a negative native error or STATUS_STALE |

### submit_accept

```mach
pub fun submit_accept(backend: *Backend, listener: usize, opening: u64, peer: *std.net.ip.Endpoint, context: u64, token: *std.net.async.types.Token) i64
```

post an overlapped accept on a listening socket, into a socket made for it here

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `listener` | the native listening socket |
| `opening` | the handle's opening |
| `peer` | receives the peer's endpoint, nil to skip it. borrowed until the operation completes |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once posted, or a negative native error or STATUS_STALE. the completion's resource is the accepted socket, owned by the caller |

### submit_connect

```mach
pub fun submit_connect(backend: *Backend, resource: usize, opening: u64, peer: std.net.ip.Endpoint, context: u64, token: *std.net.async.types.Token) i64
```

post an overlapped connect, binding the socket first when it is unbound

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource` | the native socket |
| `opening` | the handle's opening |
| `peer` | the endpoint to connect to, copied |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once posted, or a negative native error or STATUS_STALE |

### submit_receive_batch

```mach
pub fun submit_receive_batch(backend: *Backend, resource: usize, opening: u64, packets: *std.net.async.types.Packet, count: usize, context: u64, token: *std.net.async.types.Token) i64
```

post a receive of up to count datagrams. after the first it takes only those already queued

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource` | the native datagram socket |
| `opening` | the handle's opening |
| `packets` | the packets to fill, borrowed until the operation completes |
| `count` | packets in the batch, at least 1 |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once posted, or a negative native error or STATUS_STALE. the completion's items is the packets filled |

### submit_send_batch

```mach
pub fun submit_send_batch(backend: *Backend, resource: usize, opening: u64, packets: *std.net.async.types.Packet, count: usize, context: u64, token: *std.net.async.types.Token) i64
```

post a send of count datagrams, one after another, each to its own peer

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource` | the native datagram socket |
| `opening` | the handle's opening |
| `packets` | the packets to send, borrowed until the operation completes |
| `count` | packets in the batch, at least 1 |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once posted, a negative native error or STATUS_STALE, or the refusal of an invalid packet. the completion's items is the packets sent |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Packet` | `rec` | [`std.net.async.types.Packet`](types.md#packet) | packet storage is borrowed until its operation completes |
| `Token` | `rec` | [`std.net.async.types.Token`](types.md#token) | names one operation a backend holds, refused once the slot is reused |
| `NativeCompletion` | `rec` | [`std.net.async.types.NativeCompletion`](types.md#nativecompletion) | what a backend reports for one finished operation |
| `CANCEL_NEEDS_NATIVE_CONTROL` | `val` | [`std.net.async.iocp.port.CANCEL_NEEDS_NATIVE_CONTROL`](iocp/port.md#constants) | cancel only requests the abort and its packet settles it through dispatch, so it never needs the native wait to yield |
| `Backend` | `rec` | [`std.net.async.iocp.port.Backend`](iocp/port.md#backend) | a bounded completion port backend |
| `aliases` | `fun` | [`std.net.async.iocp.port.aliases`](iocp/port.md#aliases) | whether a caller range overlaps memory the backend owns |
| `submit_shutdown_write` | `fun` | [`std.net.async.iocp.port.submit_shutdown_write`](iocp/port.md#submit_shutdown_write) | a shutdown waits for the socket's writes, and runs once none is left |
| `submit_send_file` | `fun` | [`std.net.async.iocp.port.submit_send_file`](iocp/port.md#submit_send_file) | a send of part of a file |
| `submit_close` | `fun` | [`std.net.async.iocp.port.submit_close`](iocp/port.md#submit_close) | a close aborts the socket's requests and completes once they have all left |
| `close_socket` | `fun` | [`std.net.async.iocp.port.close_socket`](iocp/port.md#close_socket) | close a socket without a completion |
| `cancel` | `fun` | [`std.net.async.iocp.port.cancel`](iocp/port.md#cancel) | cancellation is asynchronous for a request the kernel holds |
| `flush` | `fun` | [`std.net.async.iocp.port.flush`](iocp/port.md#flush) | publish the settled controls without waiting |
| `dispatch` | `fun` | [`std.net.async.iocp.port.dispatch`](iocp/port.md#dispatch) | handle one packet the runtime's shared queue delivered |
| `poll` | `fun` | [`std.net.async.iocp.port.poll`](iocp/port.md#poll) | one thread owns poll and completion storage |
| `completion` | `fun` | [`std.net.async.iocp.port.completion`](iocp/port.md#completion) | copy out one completion the last publish made readable |
| `dnit` | `fun` | [`std.net.async.iocp.port.dnit`](iocp/port.md#dnit) | a cancelled operation keeps the backend busy until its packet is consumed |
| `awaiting_cancellations` | `fun` | [`std.net.async.iocp.port.awaiting_cancellations`](iocp/port.md#awaiting_cancellations) | cancelled operations whose packet has not arrived yet |
| `adopt` | `fun` | [`std.net.async.iocp.port.adopt`](iocp/port.md#adopt) | take a socket another backend detached, under the opening its handle now carries, so a handle with an older opening is refused as stale |

