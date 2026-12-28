[std](../README.md) / [net](README.md) / **tcp**

# std.net.tcp

TCP socket operations

Source: [`src/net/tcp.mach`](../../../src/net/tcp.mach)

Uses types from [`std.io.error`](../io/error.md), [`std.io.handle`](../io/handle.md), [`std.net.ip`](ip.md), [`std.net.socket`](socket.md), [`std.sync.cancel`](../sync/cancel.md).

| Type | | |
| :--- | :--- | :--- |
| [`Listener`](#listener) | `rec` | a bound TCP socket listening for connections |
| [`Stream`](#stream) | `rec` | a connected TCP socket for reading and writing |
| [`ListenOptions`](#listenoptions) | `rec` | how a listener is created and set up before it listens |

| Functions | |
| :--- | :--- |
| [`listen`](#listen) | create a TCP listener bound to an endpoint |
| [`listen_options`](#listen_options) | the options listen uses: a blocking socket, SO_REUSEADDR, no SO_REUSEPORT |
| [`listen_with`](#listen_with) | create a TCP listener with explicit options |
| [`accept`](#accept) | accept a new connection on a listener |
| [`accept_with_flags`](#accept_with_flags) | accept a new connection on a listener with explicit creation flags |
| [`accept_ep`](#accept_ep) | accept a new connection and populate the remote endpoint |
| [`accept_ep_with_flags`](#accept_ep_with_flags) | accept a new connection with explicit creation flags and populate the remote endpoint |
| [`connect`](#connect) | establish a TCP connection to a remote endpoint |
| [`connect_with_flags`](#connect_with_flags) | establish a TCP connection to a remote endpoint with explicit creation flags |
| [`connect_within`](#connect_within) | establish a TCP connection to a remote endpoint within a cancellation scope |
| [`listener_local_endpoint`](#listener_local_endpoint) | the local endpoint a listener is bound to, which names the port it was given |
| [`stream_local_endpoint`](#stream_local_endpoint) | the local endpoint of a stream |
| [`stream_remote_endpoint`](#stream_remote_endpoint) | the remote endpoint of a stream |
| [`stream_read`](#stream_read) | read bytes from a TCP stream |
| [`stream_set_read_timeout`](#stream_set_read_timeout) | bound blocking reads on a TCP stream to a timeout |
| [`stream_wait_readable`](#stream_wait_readable) | wait until a read on a TCP stream would not block, or the time passes |
| [`stream_write`](#stream_write) | write bytes to a TCP stream |
| [`stream_shutdown`](#stream_shutdown) | shut down part or all of a TCP stream |
| [`stream_close`](#stream_close) | close a TCP stream |
| [`listener_close`](#listener_close) | close a TCP listener |

---

## Types

### Listener

```mach
pub rec Listener {
    handle: std.io.handle.SocketHandle;
}
```

a bound TCP socket listening for connections

| Field | Type | |
| :--- | :--- | :--- |
| `handle` | `std.io.handle.SocketHandle` | the native-width socket handle |

### Stream

```mach
pub rec Stream {
    handle: std.io.handle.SocketHandle;
}
```

a connected TCP socket for reading and writing

| Field | Type | |
| :--- | :--- | :--- |
| `handle` | `std.io.handle.SocketHandle` | the native-width socket handle |

### ListenOptions

```mach
pub rec ListenOptions {
    bind:    std.net.socket.BindOptions;
    backlog: i32;
}
```

how a listener is created and set up before it listens

| Field | Type | |
| :--- | :--- | :--- |
| `bind` | `std.net.socket.BindOptions` | creation flags and the options applied before the bind |
| `backlog` | `i32` | maximum pending connection queue length |

## Functions

### listen

```mach
pub fun listen(ep: std.net.ip.Endpoint, backlog: i32) res[Listener, std.io.error.Error]
```

create a TCP listener bound to an endpoint

creates a blocking socket, sets SO_REUSEADDR except on windows, which
rebinds such an address without it, binds to the address and port, and
begins listening with the given backlog.

| Parameter | |
| :--- | :--- |
| `ep` | endpoint to bind to |
| `backlog` | maximum pending connection queue length |
| **returns** | the Listener, which the caller closes with listener_close, or the failure |

### listen_options

```mach
pub fun listen_options(backlog: i32) ListenOptions
```

the options listen uses: a blocking socket, SO_REUSEADDR, no SO_REUSEPORT

| Parameter | |
| :--- | :--- |
| `backlog` | maximum pending connection queue length |
| **returns** | the options |

### listen_with

```mach
pub fun listen_with(ep: std.net.ip.Endpoint, options: ListenOptions) res[Listener, std.io.error.Error]
```

create a TCP listener with explicit options

| Parameter | |
| :--- | :--- |
| `ep` | endpoint to bind to |
| `options` | creation flags, bind options and backlog |
| **returns** | the Listener, or the refusal. reuse_port where the target has no SO_REUSEPORT is UNSUPPORTED, and no socket is created |

### accept

```mach
pub fun accept(ln: *Listener) res[Stream, std.io.error.Error]
```

accept a new connection on a listener

| Parameter | |
| :--- | :--- |
| `ln` | the listener to accept on |
| **returns** | a connected blocking Stream, which the caller closes with stream_close, or the failure |

### accept_with_flags

```mach
pub fun accept_with_flags(ln: *Listener, flags: std.net.socket.Flags) res[Stream, std.io.error.Error]
```

accept a new connection on a listener with explicit creation flags

| Parameter | |
| :--- | :--- |
| `ln` | the listener to accept on |
| `flags` | the creation state the accepted socket starts with |
| **returns** | a connected Stream, or the failure |

### accept_ep

```mach
pub fun accept_ep(ln: *Listener, ep: *std.net.ip.Endpoint) res[Stream, std.io.error.Error]
```

accept a new connection and populate the remote endpoint

| Parameter | |
| :--- | :--- |
| `ln` | the listener to accept on |
| `ep` | pointer to an Endpoint to fill with the remote address |
| **returns** | a connected Stream, or the failure. UNSUPPORTED when the remote address is not IP, and the accepted socket is then closed |

### accept_ep_with_flags

```mach
pub fun accept_ep_with_flags(ln: *Listener, ep: *std.net.ip.Endpoint, flags: std.net.socket.Flags) res[Stream, std.io.error.Error]
```

accept a new connection with explicit creation flags and populate the remote endpoint

| Parameter | |
| :--- | :--- |
| `ln` | the listener to accept on |
| `ep` | pointer to an Endpoint to fill with the remote address, or nil |
| `flags` | the creation state the accepted socket starts with |
| **returns** | a connected Stream, or the failure. UNSUPPORTED when the remote address is not IP, and the accepted socket is then closed |

### connect

```mach
pub fun connect(ep: std.net.ip.Endpoint) res[Stream, std.io.error.Error]
```

establish a TCP connection to a remote endpoint

| Parameter | |
| :--- | :--- |
| `ep` | endpoint to connect to |
| **returns** | a connected Stream, which the caller closes with stream_close, or the failure |

### connect_with_flags

```mach
pub fun connect_with_flags(ep: std.net.ip.Endpoint, flags: std.net.socket.Flags) res[Stream, std.io.error.Error]
```

establish a TCP connection to a remote endpoint with explicit creation flags

| Parameter | |
| :--- | :--- |
| `ep` | endpoint to connect to |
| `flags` | socket creation flags |
| **returns** | a connected Stream, or the failure, after which no socket is left open |

### connect_within

Only where `capability.HAS_THREADS && capability.HAS_CLOCK`.

```mach
pub fun connect_within(ep: std.net.ip.Endpoint, scope: *std.sync.cancel.Scope) res[Stream, std.io.error.Error]
```

establish a TCP connection to a remote endpoint within a cancellation scope

the connect itself never blocks. while it is in flight the call asks
whether it settled, applies the scope's deadline and reads its reason
every millisecond, the way process.exec.wait_within supervises a child, so
a scope that ends returns the call within about a millisecond with no
socket left open. the stream it returns blocks, like connect's

| Parameter | |
| :--- | :--- |
| `ep` | endpoint to connect to |
| `scope` | bounds and cancels the connect |
| **returns** | a connected Stream, the connect's failure, or the end of the scope: CANCELLED for a cancel, TIMEOUT for its deadline, INVALID for a nil or destroyed scope |

### listener_local_endpoint

```mach
pub fun listener_local_endpoint(ln: *Listener) res[std.net.ip.Endpoint, std.io.error.Error]
```

the local endpoint a listener is bound to, which names the port it was given

| Parameter | |
| :--- | :--- |
| `ln` | the listener |
| **returns** | the endpoint, or the failure |

### stream_local_endpoint

```mach
pub fun stream_local_endpoint(stream: *Stream) res[std.net.ip.Endpoint, std.io.error.Error]
```

the local endpoint of a stream

| Parameter | |
| :--- | :--- |
| `stream` | the stream |
| **returns** | the endpoint, or the failure |

### stream_remote_endpoint

```mach
pub fun stream_remote_endpoint(stream: *Stream) res[std.net.ip.Endpoint, std.io.error.Error]
```

the remote endpoint of a stream

| Parameter | |
| :--- | :--- |
| `stream` | the stream |
| **returns** | the endpoint, or the failure |

### stream_read

```mach
pub fun stream_read(s: *Stream, buf: *u8, len: usize) res[usize, std.io.error.Error]
```

read bytes from a TCP stream

| Parameter | |
| :--- | :--- |
| `s` | the stream to read from |
| `buf` | destination buffer |
| `len` | maximum bytes to read |
| **returns** | bytes read, 0 on peer close, or a normalized I/O error |

### stream_set_read_timeout

```mach
pub fun stream_set_read_timeout(s: *Stream, ms: u64) err[std.io.error.Error]
```

bound blocking reads on a TCP stream to a timeout

sets SO_RCVTIMEO on the stream. after ms elapses with no data pending, a
stream_read returns a normalized timeout or would-block error after the
interval, distinct from a peer close. ms == 0 restores indefinite blocking.
on windows a read that timed out leaves the connection in an indeterminate
state, and the stream is then only to be closed. stream_wait_readable bounds a
wait for a caller that goes on with the stream after it.

| Parameter | |
| :--- | :--- |
| `s` | the stream to bound reads on |
| `ms` | timeout in milliseconds, or 0 for no timeout |
| **returns** | ok on success, or the failure |

### stream_wait_readable

```mach
pub fun stream_wait_readable(s: *Stream, ms: u64) res[bool, std.io.error.Error]
```

wait until a read on a TCP stream would not block, or the time passes

nothing is read, and the stream can be waited on again on every target

| Parameter | |
| :--- | :--- |
| `s` | the stream to wait on, with no other reader taking what arrives |
| `ms` | milliseconds to wait at most, 0 to only look |
| **returns** | true when stream_read would not block, whether it gives data, the peer's close or a failure, false when the time passed, or the wait's own failure. INTERRUPTED when a signal ended it |

### stream_write

```mach
pub fun stream_write(s: *Stream, buf: *u8, len: usize) res[usize, std.io.error.Error]
```

write bytes to a TCP stream

| Parameter | |
| :--- | :--- |
| `s` | the stream to write to |
| `buf` | source buffer |
| `len` | number of bytes to write |
| **returns** | number of bytes written, which may be fewer than len, or the failure |

### stream_shutdown

```mach
pub fun stream_shutdown(s: *Stream, how: i32) err[std.io.error.Error]
```

shut down part or all of a TCP stream

| Parameter | |
| :--- | :--- |
| `s` | the stream to shut down |
| `how` | SHUT_RD (0), SHUT_WR (1), or SHUT_RDWR (2) |
| **returns** | ok, or the failure |

### stream_close

```mach
pub fun stream_close(s: *Stream) err[std.io.error.Error]
```

close a TCP stream

| Parameter | |
| :--- | :--- |
| `s` | the stream to close, whose handle is invalid afterwards |
| **returns** | ok, or the failure. CLOSED when the stream was already closed |

### listener_close

```mach
pub fun listener_close(ln: *Listener) err[std.io.error.Error]
```

close a TCP listener

| Parameter | |
| :--- | :--- |
| `ln` | the listener to close, whose handle is invalid afterwards |
| **returns** | ok, or the failure. CLOSED when the listener was already closed |

