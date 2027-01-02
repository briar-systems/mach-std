[std](../../README.md) / [net](../README.md) / [local](README.md) / **types**

# std.net.local.types

local transport descriptor and ownership types

Source: [`src/net/local/types.mach`](../../../../src/net/local/types.mach)

Uses types from [`std.net.local.endpoint`](endpoint.md).

| Type | | |
| :--- | :--- | :--- |
| [`Ownership`](#ownership) | `def` | whether a listener removes its socket file when it closes |
| [`StalePolicy`](#stalepolicy) | `def` | what a bind does about a socket file already at its path |
| [`BindOptions`](#bindoptions) | `rec` | how a listener is bound |
| [`ListenOptions`](#listenoptions) | `rec` | how a listener is bound and started |
| [`Listener`](#listener) | `rec` | a bound local listener |
| [`Stream`](#stream) | `rec` | one owner closes the handle, and receive operations exclude aliased reads and close |
| [`PeerIdentity`](#peeridentity) | `rec` | the credentials of a connected peer, as far as the target reports them |
| [`Descriptor`](#descriptor) | `rec` | a raw native descriptor carried by local stream descriptor passing |
| [`Received`](#received) | `rec` | the outcome of a local stream read that accepts descriptors |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `BORROWED` | `Ownership` | `0` | the socket file is left in place |
| `OWNED` | `Ownership` | `1` | the socket file is removed with the listener |
| `REJECT_STALE` | `StalePolicy` | `0` | the bind fails while a file is at the path |
| `REMOVE_STALE_SOCKET` | `StalePolicy` | `1` | a socket file nothing answers at is replaced |
| `INHERIT_PERMISSIONS` | `u32` | `0xffffffff` | leave the socket file's permissions as the process creates them |
| `INVALID_DESCRIPTOR` | `usize` | `(-1)::isize::usize` | sentinel value for an empty or closed Descriptor |

## Types

### Ownership

```mach
pub def Ownership: u8
```

whether a listener removes its socket file when it closes

### StalePolicy

```mach
pub def StalePolicy: u8
```

what a bind does about a socket file already at its path. REMOVE_STALE_SOCKET
connects to it first and unlinks it only when the connect is refused: one a
server answers at fails the bind with ADDRESS_IN_USE, and that server sees a
connection that closes at once. darwin refuses a full backlog as it refuses a
dead socket, so a saturated server there looks stale. on every system a socket
that is bound but not yet listening looks stale too. only a FILESYSTEM
endpoint takes REMOVE_STALE_SOCKET

### BindOptions

```mach
pub rec BindOptions {
    ownership:   Ownership;
    stale:       StalePolicy;
    permissions: u32;
}
```

how a listener is bound

| Field | Type | |
| :--- | :--- | :--- |
| `ownership` | `Ownership` | whether the listener removes its socket file on close |
| `stale` | `StalePolicy` | what to do with a socket file already at the path |
| `permissions` | `u32` | mode bits 0o777 to set on the socket file, or INHERIT_PERMISSIONS, which is the only value an ABSTRACT endpoint takes |

### ListenOptions

```mach
pub rec ListenOptions {
    backlog:     i32;
    ownership:   Ownership;
    stale:       StalePolicy;
    permissions: u32;
}
```

how a listener is bound and started

| Field | Type | |
| :--- | :--- | :--- |
| `backlog` | `i32` | pending connections the system may queue, above zero |
| `ownership` | `Ownership` | whether the listener removes its socket file on close |
| `stale` | `StalePolicy` | what to do with a socket file already at the path |
| `permissions` | `u32` | mode bits 0o777 to set on the socket file, or INHERIT_PERMISSIONS, which is the only value an ABSTRACT endpoint takes |

### Listener

```mach
pub rec Listener {
    handle:            usize;
    endpoint:          std.net.local.endpoint.Endpoint;
    ownership:         Ownership;
    node_device:       u64;
    node_file:         u64;
    has_node_identity: bool;
}
```

a bound local listener

| Field | Type | |
| :--- | :--- | :--- |
| `handle` | `usize` | the native socket, all ones when closed |
| `endpoint` | `std.net.local.endpoint.Endpoint` | the endpoint it is bound to |
| `ownership` | `Ownership` | whether close removes its socket file |
| `node_device` | `u64` | device of the socket file as bound |
| `node_file` | `u64` | file number of the socket file as bound |
| `has_node_identity` | `bool` | node_device and node_file were captured |

### Stream

```mach
pub rec Stream {
    handle:      usize;
    server_side: bool;
}
```

one owner closes the handle, and receive operations exclude aliased reads and close.

| Field | Type | |
| :--- | :--- | :--- |
| `handle` | `usize` | the native socket, all ones when closed |
| `server_side` | `bool` | accepted rather than connected |

### PeerIdentity

```mach
pub rec PeerIdentity {
    process:     u64;
    user:        u64;
    group:       u64;
    has_process: bool;
    has_user:    bool;
    has_group:   bool;
}
```

the credentials of a connected peer, as far as the target reports them

| Field | Type | |
| :--- | :--- | :--- |
| `process` | `u64` | the peer's process id, valid when has_process |
| `user` | `u64` | the peer's user id, valid when has_user |
| `group` | `u64` | the peer's group id, valid when has_group |
| `has_process` | `bool` | process was reported |
| `has_user` | `bool` | user was reported |
| `has_group` | `bool` | group was reported |

### Descriptor

```mach
pub rec Descriptor {
    value: usize;
}
```

a raw native descriptor carried by local stream descriptor passing

mach zero-initialization yields 0 (POSIX STDIN), not INVALID_DESCRIPTOR;
initialize unused slots with descriptor_invalid()

| Field | Type | |
| :--- | :--- | :--- |
| `value` | `usize` | the native descriptor, or INVALID_DESCRIPTOR when empty or closed |

### Received

```mach
pub rec Received {
    bytes:       usize;
    descriptors: usize;
}
```

the outcome of a local stream read that accepts descriptors

| Field | Type | |
| :--- | :--- | :--- |
| `bytes` | `usize` | bytes written into the caller's buffer, 0 at end of stream |
| `descriptors` | `usize` | valid descriptors written into the front of the caller's array |

