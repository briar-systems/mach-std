[std](../../../README.md) / [net](../../README.md) / [async](../README.md) / [local](README.md) / **unix**

# std.net.async.local.unix

bounded local unix readiness backend
backend for std.net.async.local, signatures may change in a minor release (README, API surface)
the engine is std.net.async.readiness. a local handle carries no opening.

Source: [`src/net/async/local/unix.mach`](../../../../../src/net/async/local/unix.mach)

Uses types from [`std.allocator`](../../../allocator.md), [`std.net.async.readiness`](../readiness.md), [`std.net.async.types`](../types.md), [`std.net.local.endpoint`](../../local/endpoint.md), [`std.net.local.types`](../../local/types.md), [`std.system.os.shared`](../../../system/os/shared.md).

| Functions | |
| :--- | :--- |
| [`init`](#init) | initial is the size the backend starts at: the operation, resource and ready tables grow on demand and the resource map rehashes with them |
| [`create_connect`](#create_connect) | create a nonblocking local stream socket to connect to an endpoint |
| [`cleanup_listener`](#cleanup_listener) | remove a listener's socket file when it is still the node the listener bound |
| [`rename_listener`](#rename_listener) | move a listener's socket file to another path |
| [`detach`](#detach) | give up a socket with nothing queued on it, so another backend can take it: its registration and record go and the socket stays open |
| [`submit_accept`](#submit_accept) | queue an accept on a listening socket |
| [`submit_connect`](#submit_connect) | queue a connect of a socket to a local endpoint |
| [`submit_read`](#submit_read) | queue a read into a borrowed buffer |
| [`submit_readable`](#submit_readable) | queue a wait for the stream to be readable, reading nothing |
| [`submit_write`](#submit_write) | queue a write from a borrowed buffer |
| [`submit_send_file`](#submit_send_file) | queue a send of part of a file |
| [`submit_shutdown_write`](#submit_shutdown_write) | queue a shutdown of the write side, behind the writes already queued |
| [`submit_close`](#submit_close) | queue a close, which cancels every queued operation and closes the native socket |

---

## Functions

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

### create_connect

```mach
pub fun create_connect(value: std.net.local.endpoint.Endpoint, resource: *usize) i64
```

create a nonblocking local stream socket to connect to an endpoint

| Parameter | |
| :--- | :--- |
| `value` | the endpoint it will connect to |
| `resource` | receives the socket, owned by the caller |
| **returns** | 0, or a negative native error |

### cleanup_listener

```mach
pub fun cleanup_listener(listener: *std.net.local.types.Listener) i64
```

remove a listener's socket file when it is still the node the listener bound

| Parameter | |
| :--- | :--- |
| `listener` | the listener |
| **returns** | 0, also when nothing is there, EBUSY when the path is not the listener's node, or a negative native error |

### rename_listener

```mach
pub fun rename_listener(listener: *std.net.local.types.Listener, replacement: std.net.local.endpoint.Endpoint) i64
```

move a listener's socket file to another path

| Parameter | |
| :--- | :--- |
| `listener` | the listener |
| `replacement` | the new endpoint |
| **returns** | 0, EEXIST when the new path is taken, EBUSY when the old path is not the listener's node, or a negative native error |

### detach

```mach
pub fun detach(backend: *std.net.async.readiness.Backend, resource_value: usize) i64
```

give up a socket with nothing queued on it, so another backend can take it:
its registration and record go and the socket stays open

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource_value` | the socket to give up |
| **returns** | 0, EBUSY while an operation or a close is queued on it, or the native refusal to deregister, which leaves the record as it was |

### submit_accept

```mach
pub fun submit_accept(backend: *std.net.async.readiness.Backend, listener: usize, context: u64, token: *std.net.async.types.Token) i64
```

queue an accept on a listening socket

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `listener` | the native listening socket |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error. the completion's resource is the accepted socket, nonblocking and owned by the caller |

### submit_connect

```mach
pub fun submit_connect(backend: *std.net.async.readiness.Backend, resource_value: usize, peer: std.net.local.endpoint.Endpoint, context: u64, token: *std.net.async.types.Token) i64
```

queue a connect of a socket to a local endpoint

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource_value` | the native socket |
| `peer` | the endpoint to connect to, copied |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error |

### submit_read

```mach
pub fun submit_read(backend: *std.net.async.readiness.Backend, resource_value: usize, buffer: *u8, length: usize, context: u64, token: *std.net.async.types.Token) i64
```

queue a read into a borrowed buffer. descriptor rights sent with the bytes are
closed on linux and fail the read with ENOTSUP on darwin

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource_value` | the native socket |
| `buffer` | where the bytes go, borrowed until the operation completes |
| `length` | the buffer size in bytes |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error |

### submit_readable

```mach
pub fun submit_readable(backend: *std.net.async.readiness.Backend, resource_value: usize, context: u64, token: *std.net.async.types.Token) i64
```

queue a wait for the stream to be readable, reading nothing

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource_value` | the native socket |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error |

### submit_write

```mach
pub fun submit_write(backend: *std.net.async.readiness.Backend, resource_value: usize, buffer: *u8, length: usize, context: u64, token: *std.net.async.types.Token) i64
```

queue a write from a borrowed buffer

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource_value` | the native socket |
| `buffer` | the bytes to send, borrowed until the operation completes |
| `length` | bytes to send |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error |

### submit_send_file

```mach
pub fun submit_send_file(backend: *std.net.async.readiness.Backend, resource_value: usize, file: i32, offset: u64, length: usize, context: u64, token: *std.net.async.types.Token) i64
```

queue a send of part of a file

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource_value` | the native socket |
| `file` | the open file, borrowed until the operation completes |
| `offset` | where in the file to start, at most the largest i64 |
| `length` | bytes to send |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error |

### submit_shutdown_write

```mach
pub fun submit_shutdown_write(backend: *std.net.async.readiness.Backend, resource_value: usize, context: u64, token: *std.net.async.types.Token) i64
```

queue a shutdown of the write side, behind the writes already queued

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource_value` | the native socket |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error |

### submit_close

```mach
pub fun submit_close(backend: *std.net.async.readiness.Backend, resource_value: usize, context: u64, token: *std.net.async.types.Token) i64
```

queue a close, which cancels every queued operation and closes the native socket

| Parameter | |
| :--- | :--- |
| `backend` | the backend |
| `resource_value` | the native socket, owned by the backend from here |
| `context` | the caller's context, carried to the completion |
| `token` | receives the operation's token |
| **returns** | 0 once queued, or a negative native error |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Token` | `rec` | [`std.net.async.types.Token`](../types.md#token) | names one operation a backend holds, refused once the slot is reused |
| `NativeCompletion` | `rec` | [`std.net.async.types.NativeCompletion`](../types.md#nativecompletion) | what a backend reports for one finished operation |
| `CANCEL_NEEDS_NATIVE_CONTROL` | `val` | [`std.net.async.readiness.CANCEL_NEEDS_NATIVE_CONTROL`](../readiness.md#constants) | cancel ends native access synchronously, so it runs while no thread is inside the native wait |
| `Backend` | `rec` | [`std.net.async.readiness.Backend`](../readiness.md#backend) | a readiness backend: the native queue, the tables and the finished queue |
| `aliases` | `fun` | [`std.net.async.readiness.aliases`](../readiness.md#aliases) | whether a caller range overlaps memory the backend owns |
| `cancel` | `fun` | [`std.net.async.readiness.cancel`](../readiness.md#cancel) | cancel an operation |
| `close_resource` | `fun` | [`std.net.async.readiness.close_resource`](../readiness.md#close_resource) | close a socket outside any operation |
| `flush` | `fun` | [`std.net.async.readiness.flush`](../readiness.md#flush) | publish the finished operations without waiting |
| `dispatch` | `fun` | [`std.net.async.readiness.dispatch`](../readiness.md#dispatch) | handle one event the runtime's shared queue delivered |
| `poll` | `fun` | [`std.net.async.readiness.poll`](../readiness.md#poll) | one thread owns poll and completion retrieval |
| `completion` | `fun` | [`std.net.async.readiness.completion`](../readiness.md#completion) | copy out one completion the last publish made readable |
| `dnit` | `fun` | [`std.net.async.readiness.dnit`](../readiness.md#dnit) | release the backend, its idle resources and their registrations |

