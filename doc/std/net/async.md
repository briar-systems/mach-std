[std](../README.md) / [net](README.md) / **async**

# std.net.async

portable bounded asynchronous TCP and UDP

ownership: a socket this driver has seen in a submission is closed through
the driver (submit_stream_close, submit_datagram_close), never directly. a
socket closed outside the driver is detected on its next submission through
either handle: the old socket's pending work completes CLOSED with code 0,
a submission through the old handle is refused the same way, and the socket
that now holds the native value keeps its own state. the driver tells the
two apart by the handle's opening (std.io.handle.socket), so wrap a native
socket once and pass that handle around

cancellation: an operation cancelled through its scope completes CANCELLED
once the platform gives up its buffers. on windows that happens when the
aborted request reports back, so the completion can arrive after the cancel
returns and destroy stays busy until it does (awaiting_cancellations). a
cancelled completion still reports the transfer that finished before the
cancellation: a read's bytes, which the caller must consume, a write's sent
bytes and a batch's datagrams (submit_read, submit_write), and the socket an
accept took, which the caller owns (accepted)

Source: [`src/net/async.mach`](../../../src/net/async.mach)

Uses types from [`std.io.error`](../io/error.md), [`std.io.lifecycle`](../io/lifecycle.md), [`std.io.runtime`](../io/runtime.md), [`std.io.stream`](../io/stream.md), [`std.net.async.core`](async/core.md), [`std.net.async.types`](async/types.md), [`std.net.ip`](ip.md), [`std.net.socket`](socket.md), [`std.net.tcp`](tcp.md), [`std.net.udp`](udp.md), [`std.sync.cancel`](../sync/cancel.md), [`std.system.os`](../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`Driver`](#driver) | `rec` | the driver borrows one io runtime and never creates a second native queue |
| [`Detached`](#detached) | `rec` | an accepted or connected stream taken out of its driver by detach, owning the socket and nothing of any driver |

| Functions | |
| :--- | :--- |
| [`aliases`](#aliases) | whether a byte range overlaps the driver, its platform backend or its borrowed runtime |
| [`init`](#init) | the driver starts at the runtime's initial size and grows with it |
| [`listen`](#listen) | a nonblocking listener for this driver's runtime |
| [`listen_with`](#listen_with) | a nonblocking listener with explicit options, for this driver's runtime |
| [`bind_datagram`](#bind_datagram) | a nonblocking datagram socket bound to an endpoint |
| [`bind_datagram_with`](#bind_datagram_with) | a nonblocking datagram socket bound with explicit options |
| [`create_datagram`](#create_datagram) | an unbound nonblocking datagram socket |
| [`stream`](#stream) | the stream an accept or connect completion hands over |
| [`accepted`](#accepted) | the stream an accept completion hands over, whether it succeeded or was cancelled after its socket was already accepted |
| [`submit_accept`](#submit_accept) | queue an accept on a listener |
| [`submit_connect`](#submit_connect) | create a stream socket and queue its connect |
| [`submit_read`](#submit_read) | queue a read into a borrowed buffer |
| [`submit_readable`](#submit_readable) | wait until the stream is readable, at orderly end of stream, or failed, without holding a buffer |
| [`submit_write`](#submit_write) | queue a write from a borrowed buffer |
| [`submit_send_file`](#submit_send_file) | queue a send of part of a file |
| [`submit_write_vector`](#submit_write_vector) | queue a gathering write |
| [`submit_receive_batch`](#submit_receive_batch) | receive up to count datagrams into packets |
| [`submit_send_batch`](#submit_send_batch) | queue a batch of datagram sends |
| [`submit_shutdown_write`](#submit_shutdown_write) | queue a shutdown of the write side, behind the writes already queued |
| [`submit_stream_close`](#submit_stream_close) | close a stream the driver knows about |
| [`submit_datagram_close`](#submit_datagram_close) | close a datagram socket the driver knows about |
| [`submit_listener_close`](#submit_listener_close) | close a listener the driver knows about |
| [`detach`](#detach) | take a stream this driver accepted or connected out of it, so another driver, on this thread or another, can adopt it |
| [`adopt`](#adopt) | register a detached stream with this driver |
| [`awaiting_cancellations`](#awaiting_cancellations) | operations cancelled on this driver whose native request has not yet reported back |
| [`wait`](#wait) | one thread owns wait, and submission may run concurrently returns 0 only on timeout, a caller's io.runtime.wake, or a closed runtime |
| [`dnit`](#dnit) | tear down an idle driver: retire its runtime source, destroy its backend and free its slot table |

---

## Types

### Driver

```mach
pub rec Driver {
    core: std.net.async.core.Core;
}
```

the driver borrows one io runtime and never creates a second native queue

| Field | Type | |
| :--- | :--- | :--- |
| `core` | `std.net.async.core.Core` | the runtime source, the backend and the operations in flight |

### Detached

```mach
pub rec Detached {
    stream: std.net.tcp.Stream;
}
```

an accepted or connected stream taken out of its driver by detach, owning the
socket and nothing of any driver. adopt hands it to a driver, and one never
adopted is closed with tcp.stream_close

| Field | Type | |
| :--- | :--- | :--- |
| `stream` | `std.net.tcp.Stream` | the stream, whose handle adopt or tcp.stream_close clears |

## Functions

### aliases

```mach
pub fun aliases(driver: *Driver, data: *u8, len: usize) bool
```

whether a byte range overlaps the driver, its platform backend or its
borrowed runtime. the contract is std.io.runtime.aliases's

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `data` | start of the range |
| `len` | bytes in the range |
| **returns** | true on overlap |

### init

```mach
pub fun init(driver: *Driver, runtime: *std.io.runtime.Runtime) err[std.io.error.Error]
```

the driver starts at the runtime's initial size and grows with it

| Parameter | |
| :--- | :--- |
| `driver` | the driver to initialise |
| `runtime` | the runtime that dispatches it, which must outlive it |
| **returns** | ok, or the failure |

### listen

```mach
pub fun listen(endpoint: std.net.ip.Endpoint, backlog: i32) res[std.net.tcp.Listener, std.io.error.Error]
```

a nonblocking listener for this driver's runtime

| Parameter | |
| :--- | :--- |
| `endpoint` | endpoint to bind to |
| `backlog` | pending connections the system may queue |
| **returns** | the listener, or the refusal |

### listen_with

```mach
pub fun listen_with(endpoint: std.net.ip.Endpoint, options: std.net.tcp.ListenOptions) res[std.net.tcp.Listener, std.io.error.Error]
```

a nonblocking listener with explicit options, for this driver's runtime

| Parameter | |
| :--- | :--- |
| `endpoint` | endpoint to bind to |
| `options` | bind options (reuse_port for one listener per thread where std.system.capability.REUSE_PORT_BALANCES holds) and backlog. the listener is nonblocking whatever its flags ask |
| **returns** | the listener, or the refusal |

### bind_datagram

```mach
pub fun bind_datagram(endpoint: std.net.ip.Endpoint) res[std.net.udp.Socket, std.io.error.Error]
```

a nonblocking datagram socket bound to an endpoint

| Parameter | |
| :--- | :--- |
| `endpoint` | endpoint to bind to |
| **returns** | the socket, or the refusal |

### bind_datagram_with

```mach
pub fun bind_datagram_with(endpoint: std.net.ip.Endpoint, options: std.net.socket.BindOptions) res[std.net.udp.Socket, std.io.error.Error]
```

a nonblocking datagram socket bound with explicit options

| Parameter | |
| :--- | :--- |
| `endpoint` | endpoint to bind to |
| `options` | creation flags and the options applied before the bind. the socket is nonblocking whatever its flags ask |
| **returns** | the socket, or the refusal |

### create_datagram

```mach
pub fun create_datagram(family: i32) res[std.net.udp.Socket, std.io.error.Error]
```

an unbound nonblocking datagram socket

| Parameter | |
| :--- | :--- |
| `family` | os.AF_INET or os.AF_INET6 |
| **returns** | the socket, or the refusal |

### stream

```mach
pub fun stream(completion: *std.io.runtime.Completion) std.net.tcp.Stream
```

the stream an accept or connect completion hands over

the handle keeps the opening the driver recorded for the socket, so the
driver knows the stream as the socket it accepted or connected

| Parameter | |
| :--- | :--- |
| `completion` | a successful ACCEPT or CONNECT completion from this driver |
| **returns** | the stream, which the caller now owns and closes through the driver |

### accepted

```mach
pub fun accepted(completion: *std.io.runtime.Completion) opt[std.net.tcp.Stream]
```

the stream an accept completion hands over, whether it succeeded or was
cancelled after its socket was already accepted

a cancelled accept can have taken a connection first, and its completion is
then the only thing that holds it, so a caller that cancels accepts takes the
stream from every accept completion it receives and serves or closes it

| Parameter | |
| :--- | :--- |
| `completion` | an ACCEPT completion from this driver |
| **returns** | the stream, which the caller now owns and closes through the driver, or none when the completion hands nothing over |

### submit_accept

```mach
pub fun submit_accept(
    driver: *Driver,
    scope: *std.sync.cancel.Scope,
    listener: *std.net.tcp.Listener,
    peer: *std.net.ip.Endpoint,
    context: usize,
) res[std.io.runtime.Token, std.io.error.Error]
```

queue an accept on a listener

the socket is closed through this driver once submitted (module header)

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `scope` | the cancel scope the operation joins |
| `listener` | the listening socket |
| `peer` | receives the peer endpoint, borrowed until completion, or nil |
| `context` | the caller's context, carried to the completion |
| **returns** | the operation's token, or the refusal |

### submit_connect

```mach
pub fun submit_connect(
    driver: *Driver,
    scope: *std.sync.cancel.Scope,
    endpoint: std.net.ip.Endpoint,
    context: usize,
) res[std.io.runtime.Token, std.io.error.Error]
```

create a stream socket and queue its connect

the socket is closed through this driver once submitted (module header)

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `scope` | the cancel scope the operation joins |
| `endpoint` | the peer to connect to |
| `context` | the caller's context, carried to the completion |
| **returns** | the operation's token, or the refusal |

### submit_read

```mach
pub fun submit_read(driver: *Driver, scope: *std.sync.cancel.Scope, stream: *std.net.tcp.Stream, buffer: *u8, length: usize, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

queue a read into a borrowed buffer

the socket is closed through this driver once submitted (module header)

a read cancelled through its scope completes with has_error set and the
cancel or timeout reason, and still reports in bytes and end_of_stream what it
took before the cancellation took effect. those bytes are in buffer and
belong to the stream: the peer considers them delivered and no later read
returns them, so a caller that cancels a read consumes bytes from the
cancelled completion like any other read's

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `scope` | the cancel scope the operation joins |
| `stream` | the stream |
| `buffer` | where the bytes go, borrowed until completion |
| `length` | the buffer size in bytes |
| `context` | the caller's context, carried to the completion |
| **returns** | the operation's token, or the refusal |

### submit_readable

```mach
pub fun submit_readable(driver: *Driver, scope: *std.sync.cancel.Scope, stream: *std.net.tcp.Stream, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

wait until the stream is readable, at orderly end of stream, or failed, without
holding a buffer

the completion has kind READABLE and zero bytes: ok with end_of_stream false
means at least one byte can be read now, ok with end_of_stream true means the
peer closed and nothing is left, and an error is the socket's failure. nothing
is read. the wait queues in order with reads on the same stream, so a read
submitted after it completes after it. a TLS layer may already hold decrypted
bytes the socket no longer shows, so check that buffer before waiting here.
the socket is closed through this driver once submitted (module header)

| Parameter | |
| :--- | :--- |
| `driver` | the driver the stream belongs to |
| `scope` | the cancellation scope the wait is registered on |
| `stream` | the stream to wait on |
| `context` | returned with the completion |
| **returns** | the wait's token, or the refusal |

### submit_write

```mach
pub fun submit_write(driver: *Driver, scope: *std.sync.cancel.Scope, stream: *std.net.tcp.Stream, buffer: *u8, length: usize, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

queue a write from a borrowed buffer

cancelling a write does not unsend it. a cancelled write completes with
has_error set and reports in bytes what it sent before the cancellation took
effect, so the stream continues after exactly those bytes
the socket is closed through this driver once submitted (module header)

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `scope` | the cancel scope the operation joins |
| `stream` | the stream |
| `buffer` | the bytes to send, borrowed until completion |
| `length` | bytes to send |
| `context` | the caller's context, carried to the completion |
| **returns** | the operation's token, or the refusal |

### submit_send_file

```mach
pub fun submit_send_file(
    driver: *Driver,
    scope: *std.sync.cancel.Scope,
    stream: *std.net.tcp.Stream,
    file: std.io.stream.File,
    offset: u64,
    length: usize,
    context: usize,
) res[std.io.runtime.Token, std.io.error.Error]
```

queue a send of part of a file

the bytes go from the file to the stream without passing through the caller,
in order with the writes and the shutdown around them. the completion has kind
WRITE and reports in bytes what was sent, which may be less than length. a
file that ends at or before offset completes with zero bytes and end_of_stream
set, so a file cut short under the caller shows. cancelling follows
submit_write.

on windows a send that is cancelled, or whose file is cut short, once bytes of
it have gone out ends the connection: the peer sees a reset and what is
submitted next completes with an error

a file or stream the platform cannot send this way completes UNSUPPORTED with
nothing sent, and the caller reads the file and writes the bytes instead.
the socket is closed through this driver once submitted (module header)

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `scope` | the cancel scope the operation joins |
| `stream` | the stream |
| `file` | the open file, borrowed until completion. its own position is neither read nor moved, so any number of operations may share it |
| `offset` | where in the file to start |
| `length` | bytes to send |
| `context` | the caller's context, carried to the completion |
| **returns** | the operation's token, or the refusal |

### submit_write_vector

```mach
pub fun submit_write_vector(
    driver: *Driver,
    scope: *std.sync.cancel.Scope,
    stream: *std.net.tcp.Stream,
    vectors: *std.system.os.IoVector,
    count: usize,
    context: usize,
) res[std.io.runtime.Token, std.io.error.Error]
```

queue a gathering write

the socket is closed through this driver once submitted (module header)

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `scope` | the cancel scope the operation joins |
| `stream` | the stream |
| `vectors` | the buffers to send, borrowed until completion |
| `count` | entries in vectors |
| `context` | the caller's context, carried to the completion |
| **returns** | the operation's token, or the refusal |

### submit_receive_batch

```mach
pub fun submit_receive_batch(driver: *Driver, scope: *std.sync.cancel.Scope, socket: *std.net.udp.Socket, packets: *std.net.async.types.Packet, count: usize, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

receive up to count datagrams into packets

the completion arrives as soon as at least one datagram is available and
carries every datagram already queued, up to count. it never waits for the
batch to fill, so its items are between 1 and count

| Parameter | |
| :--- | :--- |
| `driver` | the driver the socket belongs to |
| `scope` | the cancellation scope the operation is registered on |
| `socket` | the datagram socket |
| `packets` | count packets whose buffer and capacity describe the storage. the storage is borrowed until the operation completes |
| `count` | the most datagrams one completion carries |
| `context` | returned with the completion |
| **returns** | the operation's token, or the refusal  the socket is closed through this driver once submitted (module header) |

### submit_send_batch

```mach
pub fun submit_send_batch(driver: *Driver, scope: *std.sync.cancel.Scope, socket: *std.net.udp.Socket, packets: *std.net.async.types.Packet, count: usize, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

queue a batch of datagram sends

the socket is closed through this driver once submitted (module header)

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `scope` | the cancel scope the operation joins |
| `socket` | the datagram socket |
| `packets` | the datagrams to send, borrowed until completion |
| `count` | entries in packets |
| `context` | the caller's context, carried to the completion |
| **returns** | the operation's token, or the refusal |

### submit_shutdown_write

```mach
pub fun submit_shutdown_write(driver: *Driver, scope: *std.sync.cancel.Scope, stream: *std.net.tcp.Stream, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

queue a shutdown of the write side, behind the writes already queued

the socket is closed through this driver once submitted (module header)

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `scope` | the cancel scope the operation joins |
| `stream` | the stream |
| `context` | the caller's context, carried to the completion |
| **returns** | the operation's token, or the refusal |

### submit_stream_close

```mach
pub fun submit_stream_close(
    driver: *Driver,
    scope: *std.sync.cancel.Scope,
    stream: *std.net.tcp.Stream,
    mode: std.io.lifecycle.Mode,
    context: usize,
) res[std.io.runtime.Token, std.io.error.Error]
```

close a stream the driver knows about

a tracked stream is closed here or with submit_shutdown_write, not with
tcp.stream_close, so the backend unregisters it. a graceful close shuts the
write side down behind the queued writes. an abortive close cancels every
pending operation, writes and a pending shutdown included, and closes it
a direct close is detected on next use and never hands the stream's state to
the socket that reuses its value (module header)

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `scope` | the cancel scope the operation joins |
| `stream` | the stream, its handle invalidated once an abortive close is taken |
| `mode` | GRACEFUL or ABORTIVE |
| `context` | the caller's context, carried to the completion |
| **returns** | the operation's token, or the refusal |

### submit_datagram_close

```mach
pub fun submit_datagram_close(driver: *Driver, scope: *std.sync.cancel.Scope, socket: *std.net.udp.Socket, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

close a datagram socket the driver knows about

a tracked socket is closed here, not with udp.socket_close, so the backend
unregisters it. every operation still pending on it completes cancelled
a direct close is detected on next use and never hands the socket's state to
the socket that reuses its value (module header)

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `scope` | the cancel scope the operation joins |
| `socket` | the socket, its handle invalidated once the close is taken |
| `context` | the caller's context, carried to the completion |
| **returns** | the operation's token, or the refusal |

### submit_listener_close

```mach
pub fun submit_listener_close(driver: *Driver, scope: *std.sync.cancel.Scope, listener: *std.net.tcp.Listener, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

close a listener the driver knows about

a listener that has had an accept submitted is tracked by the driver and is
closed here, not with tcp.listener_close, so the backend unregisters it.
every accept still pending on it completes cancelled. on success the
listener's handle is invalidated, and the close completes as its own
operation

| Parameter | |
| :--- | :--- |
| `driver` | the driver the listener belongs to |
| `scope` | the cancellation scope the close is registered on |
| `listener` | the listener to close |
| `context` | returned with the close's completion |
| **returns** | the close's token, or the refusal |

### detach

```mach
pub fun detach(driver: *Driver, stream: *std.net.tcp.Stream) res[Detached, std.io.error.Error]
```

take a stream this driver accepted or connected out of it, so another driver,
on this thread or another, can adopt it

the stream must be idle: every operation submitted on it has had its
completion returned by wait. a stream with an operation in flight is refused
BUSY and nothing changes. on success the socket leaves this driver's native
queue and the detached stream carries a new opening. stream's handle is
invalidated, and the old opening is retired process-wide, so a copy of the old
handle is refused CLOSED on every driver, the adopting one and any that never
saw the socket included

| Parameter | |
| :--- | :--- |
| `driver` | the driver the stream belongs to |
| `stream` | the stream |
| **returns** | the detached stream, which owns the socket, or the refusal: CLOSED for a handle already known to be stale, BUSY while an operation is in flight, RESOURCE_EXHAUSTED when the retirement cannot be recorded, or the platform's refusal to give the socket up |

### adopt

```mach
pub fun adopt(driver: *Driver, detached: *Detached) res[std.net.tcp.Stream, std.io.error.Error]
```

register a detached stream with this driver

the stream is this driver's as though it had accepted or connected it, and is
closed through it. on success detached gives up the socket, so a second
adopt of it is refused

| Parameter | |
| :--- | :--- |
| `driver` | the driver that takes the stream |
| `detached` | the stream detach returned |
| **returns** | the stream, or the refusal, which leaves detached owning the socket |

### awaiting_cancellations

```mach
pub fun awaiting_cancellations(driver: *Driver) usize
```

operations cancelled on this driver whose native request has not yet
reported back. each one keeps the driver busy, so a destroy that keeps
refusing with a nonzero count is waiting for the kernel, which a caller
settles by continuing to wait. always 0 on linux and darwin, which cancel
synchronously

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| **returns** | the number of such operations |

### wait

```mach
pub fun wait(
    driver: *Driver,
    output: *std.io.runtime.Completion,
    output_capacity: usize,
    timeout_ms: i32,
) res[usize, std.io.error.Error]
```

one thread owns wait, and submission may run concurrently
returns 0 only on timeout, a caller's io.runtime.wake, or a closed runtime

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| `output` | receives completions |
| `output_capacity` | entries output holds |
| `timeout_ms` | how long to block, -1 for no limit |
| **returns** | completions written, or the failure |

### dnit

```mach
pub fun dnit(driver: *Driver) err[std.io.error.Error]
```

tear down an idle driver: retire its runtime source, destroy its backend
and free its slot table

the runtime stays the caller's to close

| Parameter | |
| :--- | :--- |
| `driver` | the driver |
| **returns** | ok, INVALID for a nil or torn down driver, BUSY while any operation's completion has not been released, or the runtime's, backend's or allocator's refusal |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `IoVector` | `rec` | [`std.system.os.shared.IoVector`](../system/os/shared.md#iovector) | one buffer of a gather write, laid out as struct iovec on linux and darwin and as wasi's ciovec |
| `Packet` | `rec` | [`std.net.async.types.Packet`](async/types.md#packet) | packet storage is borrowed until its operation completes |

