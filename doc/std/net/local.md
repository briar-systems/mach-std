[std](../README.md) / [net](README.md) / **local**

# std.net.local

portable local byte-stream descriptors and endpoint ownership

a stream has one closing owner. its receive queue is borrowed exclusively for
each read, across every raw or duplicated alias: a concurrent receive, receive
shutdown or close through another alias is invalid. peer writes and
operations on unrelated descriptors may run concurrently.

reads deliver bytes only. a peer may attach descriptor rights to those bytes,
and the stream never hands them to the caller or lets them occupy its
descriptor table:

- linux receives with MSG_CMSG_CLOEXEC into control storage sized for the
  kernel's bound (SCM_MAX_FD plus the SO_PASSCRED and SO_PASSPIDFD records)
  and closes every SCM_RIGHTS and SCM_PIDFD descriptor it reports. the storage
  is zero-filled first, so a native failure after rights were installed is
  still walked. MSG_CTRUNC means the kernel dropped records it could not
  report, and it installs none it does not report, so the walk is complete.
  std.system.os.linux.sock_recv_close_rights is that primitive with caller
  storage, and local_stream_recv supplies the bound.
- darwin inspects without consuming (MSG_PEEK with one control header),
  refuses any ancillary data or truncation as UNSUPPORTED, and otherwise
  consumes at most the inspected byte count. a zero-length read does not
  inspect. a refusal leaves the socket open with its queued rights still owned
  by it, and closing the stream releases them. native failures keep their
  cause, and buffer contents on failure are unspecified.
- windows local sockets carry no rights, so reads are plain.

opt-in descriptor passing (when capabilities().descriptor_passing is true, on
linux and darwin) is provided by stream_write_descriptors,
stream_read_descriptors, and the Descriptor helpers. callers own every
returned Descriptor and must close or transfer it with descriptor_close,
descriptor_close_all, or descriptor_into_raw. mach zero-initialization yields 0
(POSIX STDIN), not INVALID_DESCRIPTOR, so initialize unused Descriptor slots
with descriptor_invalid(). sent descriptors are borrowed and remain owned by
the caller. on linux received descriptors use MSG_CMSG_CLOEXEC; on darwin
FD_CLOEXEC is applied via fcntl(F_SETFD, FD_CLOEXEC) immediately after recvmsg
returns, leaving an inherent narrow window if another thread forks and execs
concurrently.

on linux stream sockets, one read can join a preceding plain write with the
descriptor-bearing write after it (for example, "abc" written plainly then "d"
with one descriptor yields "abcd" and the descriptor in a 16-byte read), so a
caller cannot assume the first byte read is the byte the descriptors were sent
with. a protocol carrying descriptors needs its own framing, such as reading
exact byte counts up to the message that carries descriptors.

when a read fails with RANGE (undersized descriptor array or MSG_CTRUNC) or
another post-recvmsg refusal (malformed control data or darwin FD_CLOEXEC
failure), the descriptors are closed and the bytes that arrived with them
have already been consumed, with the stream continuing behind them; the caller
should close the stream.

raw os sock_recv and sock_receive_message keep native ancillary behaviour and
do not give this byte-only contract.

a filesystem endpoint is named by the bytes of its path. filesystem takes the
path as UTF-8 and filesystem_native in std.runtime.native units: bytes on
linux and darwin, passed through unchanged, and UTF-16 on windows, converted
once to UTF-8. windows sun_path is a byte string too, so the kernel cannot
name a socket at a path holding an unpaired surrogate, which has no UTF-8
spelling. filesystem_native refuses such a path with INVALID before any
socket call.

Source: [`src/net/local.mach`](../../../src/net/local.mach)

Uses types from [`std.io.error`](../io/error.md), [`std.io.lifecycle`](../io/lifecycle.md), [`std.net.local.endpoint`](local/endpoint.md), [`std.net.local.types`](local/types.md).

| Functions | |
| :--- | :--- |
| [`capabilities`](#capabilities) | the local transport capabilities of the build target |
| [`maximum_descriptors`](#maximum_descriptors) | the maximum number of descriptors one local stream call may pass or receive |
| [`descriptor_invalid`](#descriptor_invalid) | an empty or closed descriptor value |
| [`descriptor_is_valid`](#descriptor_is_valid) | whether a descriptor does not hold INVALID_DESCRIPTOR |
| [`descriptor_from_raw`](#descriptor_from_raw) | wrap a raw native descriptor value |
| [`descriptor_into_raw`](#descriptor_into_raw) | take ownership of a descriptor's raw value, leaving it INVALID_DESCRIPTOR |
| [`descriptor_close`](#descriptor_close) | close a descriptor and unconditionally set it to INVALID_DESCRIPTOR |
| [`descriptor_close_all`](#descriptor_close_all) | close every valid descriptor in an array, skipping INVALID_DESCRIPTOR slots |
| [`filesystem`](#filesystem) | a filesystem endpoint named by a nul-terminated UTF-8 path |
| [`filesystem_bytes`](#filesystem_bytes) | a filesystem endpoint named by length bytes of a path |
| [`filesystem_native`](#filesystem_native) | a filesystem endpoint from a path in native units (see endpoint.filesystem_native) |
| [`abstract`](#abstract) | a linux abstract endpoint named by length bytes |
| [`target`](#target) | a target-name endpoint named by a nul-terminated name |
| [`target_bytes`](#target_bytes) | a target-name endpoint named by length bytes |
| [`default_listen_options`](#default_listen_options) | listen options with a backlog of 128, an owned socket file, stale files rejected and inherited permissions |
| [`default_bind_options`](#default_bind_options) | bind options with an owned socket file, stale files rejected and inherited permissions |
| [`bind`](#bind) | filesystem ownership is race-free when the caller controls mutations in the parent directory |
| [`listener_start`](#listener_start) | start accepting connections on a bound listener |
| [`listen`](#listen) | bind an endpoint and start listening on it |
| [`connect`](#connect) | connect a blocking stream to a listening endpoint |
| [`accept`](#accept) | wait for and accept one connection as a blocking stream |
| [`stream_read`](#stream_read) | exclusively borrow the stream receive queue and close state, including raw aliases |
| [`stream_write`](#stream_write) | write bytes to a stream |
| [`stream_write_descriptors`](#stream_write_descriptors) | write bytes together with borrowed descriptors over a local stream |
| [`stream_read_descriptors`](#stream_read_descriptors) | read bytes together with opt-in descriptors from a local stream |
| [`stream_shutdown_write`](#stream_shutdown_write) | shut down the sending side, so the peer reads the end of the stream |
| [`peer_identity`](#peer_identity) | the credentials of a stream's peer, as far as the target reports them |
| [`listener_rename`](#listener_rename) | rename never knowingly replaces an occupied path callers must serialize parent directory mutation where atomic no-replace rename is unavailable |
| [`stream_close`](#stream_close) | close a stream, shutting down its sending side first when graceful |
| [`listener_close`](#listener_close) | close a listener, and when it is owned remove its socket file if the path still names it |

---

## Functions

### capabilities

```mach
pub fun capabilities() std.net.local.endpoint.Capabilities
```

the local transport capabilities of the build target

| Parameter | |
| :--- | :--- |
| **returns** | the capability set (see endpoint.capabilities) |

### maximum_descriptors

```mach
pub fun maximum_descriptors() usize
```

the maximum number of descriptors one local stream call may pass or receive

| Parameter | |
| :--- | :--- |
| **returns** | SCM_MAX_FD (253) on linux and darwin, 0 on all other targets |

### descriptor_invalid

```mach
pub fun descriptor_invalid() std.net.local.types.Descriptor
```

an empty or closed descriptor value

| Parameter | |
| :--- | :--- |
| **returns** | a Descriptor holding INVALID_DESCRIPTOR |

### descriptor_is_valid

```mach
pub fun descriptor_is_valid(descriptor: std.net.local.types.Descriptor) bool
```

whether a descriptor does not hold INVALID_DESCRIPTOR

| Parameter | |
| :--- | :--- |
| `descriptor` | the descriptor to inspect |
| **returns** | true when descriptor.value != INVALID_DESCRIPTOR |

### descriptor_from_raw

```mach
pub fun descriptor_from_raw(raw: usize) std.net.local.types.Descriptor
```

wrap a raw native descriptor value

| Parameter | |
| :--- | :--- |
| `raw` | the native descriptor value |
| **returns** | a Descriptor holding raw |

### descriptor_into_raw

```mach
pub fun descriptor_into_raw(descriptor: *std.net.local.types.Descriptor) res[usize, std.io.error.Error]
```

take ownership of a descriptor's raw value, leaving it INVALID_DESCRIPTOR

| Parameter | |
| :--- | :--- |
| `descriptor` | the descriptor to empty |
| **returns** | the raw value, INVALID for nil, or CLOSED when already invalid |

### descriptor_close

```mach
pub fun descriptor_close(descriptor: *std.net.local.types.Descriptor) err[std.io.error.Error]
```

close a descriptor and unconditionally set it to INVALID_DESCRIPTOR

| Parameter | |
| :--- | :--- |
| `descriptor` | the descriptor to close |
| **returns** | ok, UNSUPPORTED where descriptor passing is unavailable, INVALID for nil or a value above i32 range, CLOSED when already invalid, or the native close failure |

### descriptor_close_all

```mach
pub fun descriptor_close_all(descriptors: *std.net.local.types.Descriptor, count: usize) err[std.io.error.Error]
```

close every valid descriptor in an array, skipping INVALID_DESCRIPTOR slots

continues closing remaining valid slots after an error and reports the first
failure encountered

| Parameter | |
| :--- | :--- |
| `descriptors` | array of descriptors, nil only when count is 0 |
| `count` | number of slots in descriptors |
| **returns** | ok, UNSUPPORTED where descriptor passing is unavailable, INVALID for nil with non-zero count, or the first close error |

### filesystem

```mach
pub fun filesystem(path: str) res[std.net.local.endpoint.Endpoint, std.io.error.Error]
```

a filesystem endpoint named by a nul-terminated UTF-8 path

| Parameter | |
| :--- | :--- |
| `path` | the path, copied |
| **returns** | the endpoint, or the refusal (see endpoint.filesystem_bytes) |

### filesystem_bytes

```mach
pub fun filesystem_bytes(data: *u8, length: usize) res[std.net.local.endpoint.Endpoint, std.io.error.Error]
```

a filesystem endpoint named by length bytes of a path

| Parameter | |
| :--- | :--- |
| `data` | the path bytes, copied |
| `length` | path bytes |
| **returns** | the endpoint, or the refusal (see endpoint.filesystem_bytes) |

### filesystem_native

```mach
pub fun filesystem_native(name: *Unit) res[std.net.local.endpoint.Endpoint, std.io.error.Error]
```

a filesystem endpoint from a path in native units (see endpoint.filesystem_native)

| Parameter | |
| :--- | :--- |
| `name` | the path in native units, copied |
| **returns** | the endpoint, or the refusal |

### abstract

```mach
pub fun abstract(data: *u8, length: usize) res[std.net.local.endpoint.Endpoint, std.io.error.Error]
```

a linux abstract endpoint named by length bytes

| Parameter | |
| :--- | :--- |
| `data` | the name bytes, copied |
| `length` | name bytes |
| **returns** | the endpoint, or the refusal (see endpoint.abstract) |

### target

```mach
pub fun target(name: str) res[std.net.local.endpoint.Endpoint, std.io.error.Error]
```

a target-name endpoint named by a nul-terminated name

| Parameter | |
| :--- | :--- |
| `name` | the name, copied |
| **returns** | the endpoint, or the refusal (see endpoint.target_bytes) |

### target_bytes

```mach
pub fun target_bytes(data: *u8, length: usize) res[std.net.local.endpoint.Endpoint, std.io.error.Error]
```

a target-name endpoint named by length bytes

| Parameter | |
| :--- | :--- |
| `data` | the name bytes, copied |
| `length` | name bytes |
| **returns** | the endpoint, or the refusal (see endpoint.target_bytes) |

### default_listen_options

```mach
pub fun default_listen_options() std.net.local.types.ListenOptions
```

listen options with a backlog of 128, an owned socket file, stale files
rejected and inherited permissions

| Parameter | |
| :--- | :--- |
| **returns** | the options |

### default_bind_options

```mach
pub fun default_bind_options() std.net.local.types.BindOptions
```

bind options with an owned socket file, stale files rejected and inherited
permissions

| Parameter | |
| :--- | :--- |
| **returns** | the options |

### bind

```mach
pub fun bind(bound: std.net.local.endpoint.Endpoint, options: std.net.local.types.BindOptions) res[std.net.local.types.Listener, std.io.error.Error]
```

filesystem ownership is race-free when the caller controls mutations in the parent directory

| Parameter | |
| :--- | :--- |
| `bound` | the endpoint to bind |
| `options` | ownership, stale policy and permissions |
| **returns** | the bound listener, not yet listening, which the caller closes with listener_close, INVALID for an unsupported endpoint or bad options, ADDRESS_IN_USE when a server answers at the path, or the bind failure |

### listener_start

```mach
pub fun listener_start(listener: *std.net.local.types.Listener, backlog: i32) err[std.io.error.Error]
```

start accepting connections on a bound listener

| Parameter | |
| :--- | :--- |
| `listener` | the bound listener |
| `backlog` | pending connections the system may queue, above zero |
| **returns** | ok, INVALID for a nil or closed listener or a backlog of zero or less, or the listen failure |

### listen

```mach
pub fun listen(bound: std.net.local.endpoint.Endpoint, options: std.net.local.types.ListenOptions) res[std.net.local.types.Listener, std.io.error.Error]
```

bind an endpoint and start listening on it

when listening fails the listener is closed as owned, removing a socket file
it created

| Parameter | |
| :--- | :--- |
| `bound` | the endpoint to bind |
| `options` | backlog, ownership, stale policy and permissions |
| **returns** | the listening listener, which the caller closes with listener_close, INVALID for a backlog of zero or less, or the bind or listen failure |

### connect

```mach
pub fun connect(remote: std.net.local.endpoint.Endpoint) res[std.net.local.types.Stream, std.io.error.Error]
```

connect a blocking stream to a listening endpoint

| Parameter | |
| :--- | :--- |
| `remote` | the endpoint to connect to |
| **returns** | the stream, which the caller closes with stream_close, INVALID for an unsupported endpoint, or the connect failure |

### accept

```mach
pub fun accept(listener: *std.net.local.types.Listener) res[std.net.local.types.Stream, std.io.error.Error]
```

wait for and accept one connection as a blocking stream

| Parameter | |
| :--- | :--- |
| `listener` | the listening listener |
| **returns** | the server-side stream, which the caller closes with stream_close, INVALID for a nil or closed listener, or the accept failure |

### stream_read

```mach
pub fun stream_read(stream: *std.net.local.types.Stream, buffer: *u8, length: usize) res[usize, std.io.error.Error]
```

exclusively borrow the stream receive queue and close state, including raw aliases.
darwin rejects ancillary input without consuming it and leaves the stream owned.

| Parameter | |
| :--- | :--- |
| `stream` | the stream |
| `buffer` | where the bytes go |
| `length` | the buffer size in bytes |
| **returns** | bytes read, 0 at end of stream, or the failure |

### stream_write

```mach
pub fun stream_write(stream: *std.net.local.types.Stream, buffer: *u8, length: usize) res[usize, std.io.error.Error]
```

write bytes to a stream

| Parameter | |
| :--- | :--- |
| `stream` | the open stream |
| `buffer` | the bytes to send, nil only for a zero length |
| `length` | bytes to send |
| **returns** | bytes written, which may be fewer than length, INVALID for a nil or closed stream or nil buffer, or the write failure |

### stream_write_descriptors

```mach
pub fun stream_write_descriptors(stream: *std.net.local.types.Stream, buffer: *u8, length: usize, descriptors: *std.net.local.types.Descriptor, descriptor_count: usize) res[usize, std.io.error.Error]
```

write bytes together with borrowed descriptors over a local stream

descriptors remain owned by the caller and are never closed by this call.
on a partial write (sent > 0), the descriptors were already sent with the
first chunk and must not be re-sent. a zero descriptor_count sends plain
bytes without an empty control record.

| Parameter | |
| :--- | :--- |
| `stream` | the open stream |
| `buffer` | bytes to send, nil only for a zero length |
| `length` | bytes to send, must be non-zero when descriptor_count > 0 |
| `descriptors` | borrowed descriptors, nil only for a zero count |
| `descriptor_count` | count of descriptors to send, at most maximum_descriptors() |
| **returns** | bytes written, UNSUPPORTED where descriptor passing is unavailable, INVALID for bad arguments or descriptors, or the write failure |

### stream_read_descriptors

```mach
pub fun stream_read_descriptors(stream: *std.net.local.types.Stream, buffer: *u8, length: usize, descriptors: *std.net.local.types.Descriptor, descriptor_capacity: usize) res[std.net.local.types.Received, std.io.error.Error]
```

read bytes together with opt-in descriptors from a local stream

descriptors[0..descriptor_capacity] are pre-filled with descriptor_invalid()
before any capability or argument check. callers own the returned descriptors
and must close or transfer them. on linux MSG_CMSG_CLOEXEC is used; on darwin
FD_CLOEXEC is set immediately after recvmsg returns.

on linux stream sockets, one read can join a preceding plain write with the
descriptor-bearing write after it (for example, "abc" written plainly then "d"
with one descriptor yields "abcd" and the descriptor in a 16-byte read), so a
caller cannot assume the first byte read is the byte the descriptors were sent
with. a protocol carrying descriptors needs its own framing, such as reading
exact byte counts up to the message that carries descriptors.

when a read fails with RANGE (undersized descriptor array or MSG_CTRUNC) or
another post-recvmsg refusal (malformed control data or darwin FD_CLOEXEC
failure), the descriptors are closed and the bytes that arrived with them
have already been consumed, with the stream continuing behind them; the caller
should close the stream.

| Parameter | |
| :--- | :--- |
| `stream` | the open stream |
| `buffer` | where the bytes go |
| `length` | buffer size in bytes, must be non-zero |
| `descriptors` | output slots for received descriptors |
| `descriptor_capacity` | capacity of descriptors in entries |
| **returns** | bytes and descriptor counts, UNSUPPORTED where descriptor passing is unavailable, INVALID for bad arguments, RANGE when more descriptors arrive than fit or control data is truncated (all closed, bytes consumed), or the read failure |

### stream_shutdown_write

```mach
pub fun stream_shutdown_write(stream: *std.net.local.types.Stream) err[std.io.error.Error]
```

shut down the sending side, so the peer reads the end of the stream

| Parameter | |
| :--- | :--- |
| `stream` | the open stream |
| **returns** | ok, INVALID for a nil or closed stream, or the shutdown failure |

### peer_identity

```mach
pub fun peer_identity(stream: *std.net.local.types.Stream) res[std.net.local.types.PeerIdentity, std.io.error.Error]
```

the credentials of a stream's peer, as far as the target reports them

| Parameter | |
| :--- | :--- |
| `stream` | the open stream |
| **returns** | the identity with its has_ flags set for what was reported, INVALID for a nil or closed stream, or the failure, UNSUPPORTED where the target reports none |

### listener_rename

```mach
pub fun listener_rename(listener: *std.net.local.types.Listener, replacement: std.net.local.endpoint.Endpoint) err[std.io.error.Error]
```

rename never knowingly replaces an occupied path
callers must serialize parent directory mutation where atomic no-replace rename is unavailable

| Parameter | |
| :--- | :--- |
| `listener` | the listener to move |
| `replacement` | the new filesystem endpoint |
| **returns** | ok, or the refusal or native failure |

### stream_close

```mach
pub fun stream_close(stream: *std.net.local.types.Stream, mode: std.io.lifecycle.Mode) err[std.io.error.Error]
```

close a stream, shutting down its sending side first when graceful

the handle is closed and the stream marked closed even when shutdown fails

| Parameter | |
| :--- | :--- |
| `stream` | the open stream |
| `mode` | lifecycle.GRACEFUL or lifecycle.ABORTIVE |
| **returns** | ok, INVALID for a nil or closed stream or an unknown mode, the shutdown failure, or the close failure |

### listener_close

```mach
pub fun listener_close(listener: *std.net.local.types.Listener) err[std.io.error.Error]
```

close a listener, and when it is owned remove its socket file if the path
still names it

the listener is marked closed whatever the outcome

| Parameter | |
| :--- | :--- |
| `listener` | the open listener |
| **returns** | ok, INVALID for a nil or closed listener, the close failure, or the removal failure, BUSY when the path names another file |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Kind` | `def` | [`std.net.local.endpoint.Kind`](local/endpoint.md#kind) | how an endpoint is named |
| `Endpoint` | `rec` | [`std.net.local.endpoint.Endpoint`](local/endpoint.md#endpoint) | names are byte sequences and are never truncated or implicitly normalized |
| `Capabilities` | `rec` | [`std.net.local.endpoint.Capabilities`](local/endpoint.md#capabilities) | what the target's local transport supports |
| `FILESYSTEM` | `val` | [`std.net.local.endpoint.FILESYSTEM`](local/endpoint.md#constants) | a path in the filesystem |
| `ABSTRACT` | `val` | [`std.net.local.endpoint.ABSTRACT`](local/endpoint.md#constants) | a name in linux's abstract namespace, with no file |
| `TARGET` | `val` | [`std.net.local.endpoint.TARGET`](local/endpoint.md#constants) | reserved for an address form of a target's own, which no target has yet |
| `Ownership` | `def` | [`std.net.local.types.Ownership`](local/types.md#ownership) | whether a listener removes its socket file when it closes |
| `BORROWED` | `val` | [`std.net.local.types.BORROWED`](local/types.md#constants) | the socket file is left in place |
| `OWNED` | `val` | [`std.net.local.types.OWNED`](local/types.md#constants) | the socket file is removed with the listener |
| `StalePolicy` | `def` | [`std.net.local.types.StalePolicy`](local/types.md#stalepolicy) | what a bind does about a socket file already at its path |
| `REJECT_STALE` | `val` | [`std.net.local.types.REJECT_STALE`](local/types.md#constants) | the bind fails while a file is at the path |
| `REMOVE_STALE_SOCKET` | `val` | [`std.net.local.types.REMOVE_STALE_SOCKET`](local/types.md#constants) | a socket file nothing answers at is replaced |
| `INHERIT_PERMISSIONS` | `val` | [`std.net.local.types.INHERIT_PERMISSIONS`](local/types.md#constants) | leave the socket file's permissions as the process creates them |
| `BindOptions` | `rec` | [`std.net.local.types.BindOptions`](local/types.md#bindoptions) | how a listener is bound |
| `ListenOptions` | `rec` | [`std.net.local.types.ListenOptions`](local/types.md#listenoptions) | how a listener is bound and started |
| `Listener` | `rec` | [`std.net.local.types.Listener`](local/types.md#listener) | a bound local listener |
| `Stream` | `rec` | [`std.net.local.types.Stream`](local/types.md#stream) | one owner closes the handle, and receive operations exclude aliased reads and close |
| `PeerIdentity` | `rec` | [`std.net.local.types.PeerIdentity`](local/types.md#peeridentity) | the credentials of a connected peer, as far as the target reports them |
| `INVALID_DESCRIPTOR` | `val` | [`std.net.local.types.INVALID_DESCRIPTOR`](local/types.md#constants) | sentinel value for an empty or closed Descriptor |
| `Descriptor` | `rec` | [`std.net.local.types.Descriptor`](local/types.md#descriptor) | a raw native descriptor carried by local stream descriptor passing |
| `Received` | `rec` | [`std.net.local.types.Received`](local/types.md#received) | the outcome of a local stream read that accepts descriptors |

