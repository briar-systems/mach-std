[std](../../README.md) / [net](../README.md) / [local](README.md) / **unix**

# std.net.local.unix

what local byte streams need of linux and darwin: the socket file's identity,
staleness and permissions, byte reads and peer credentials

Source: [`src/net/local/unix.mach`](../../../../src/net/local/unix.mach)

Uses types from [`std.net.local.endpoint`](endpoint.md), [`std.net.local.types`](types.md).

| Functions | |
| :--- | :--- |
| [`capture_identity`](#capture_identity) | record which file the bind made, so only that one is removed or moved |
| [`cleanup_listener`](#cleanup_listener) | remove a listener's socket file when the path still names it, whatever its ownership |
| [`apply_permissions`](#apply_permissions) | give the bound socket file its mode |
| [`prepare_bind`](#prepare_bind) | refuse bind options the target cannot honour, and clear the way for the bind |
| [`read`](#read) | bytes only: linux closes every right the peer attached, darwin refuses before installing any |
| [`write_descriptors`](#write_descriptors) | send bytes together with borrowed descriptors over a local stream |
| [`read_descriptors`](#read_descriptors) | receive bytes and descriptors over a local stream |
| [`close_descriptor`](#close_descriptor) | close a raw native descriptor without truncating values above i32 range |
| [`peer_identity`](#peer_identity) | fill in the peer's credentials, process too on linux, user and group on darwin |
| [`rename`](#rename) | move an owned listener's socket file to another path |

---

## Functions

### capture_identity

```mach
pub fun capture_identity(listener: *std.net.local.types.Listener) i64
```

record which file the bind made, so only that one is removed or moved

| Parameter | |
| :--- | :--- |
| `listener` | the bound listener |
| **returns** | 0, or a negative native code, EEXIST when the path is not a socket |

### cleanup_listener

```mach
pub fun cleanup_listener(listener: *std.net.local.types.Listener) i64
```

remove a listener's socket file when the path still names it, whatever its ownership

| Parameter | |
| :--- | :--- |
| `listener` | the listener whose file to remove |
| **returns** | 0 when removed or already gone, a negative native code otherwise, EBUSY when the path names another file |

### apply_permissions

```mach
pub fun apply_permissions(value: std.net.local.endpoint.Endpoint, permissions: u32) i64
```

give the bound socket file its mode

| Parameter | |
| :--- | :--- |
| `value` | the bound endpoint |
| `permissions` | mode bits 0o777, or INHERIT_PERMISSIONS to leave them |
| **returns** | 0, or a negative native code, EINVAL for other bits |

### prepare_bind

```mach
pub fun prepare_bind(value: std.net.local.endpoint.Endpoint, options: std.net.local.types.BindOptions) i64
```

refuse bind options the target cannot honour, and clear the way for the bind

| Parameter | |
| :--- | :--- |
| `value` | the endpoint about to be bound |
| `options` | stale policy and permissions |
| **returns** | 0, or remove_stale's negative native code |

### read

```mach
pub fun read(handle: usize, buffer: *u8, length: usize) i64
```

bytes only: linux closes every right the peer attached, darwin refuses before installing any

| Parameter | |
| :--- | :--- |
| `handle` | the native socket |
| `buffer` | where the bytes go |
| `length` | the buffer size in bytes |
| **returns** | bytes read, 0 at end of stream, or a negative native code |

### write_descriptors

```mach
pub fun write_descriptors(handle: usize, buffer: *u8, length: usize, descriptors: *std.net.local.types.Descriptor, descriptor_count: usize) i64
```

send bytes together with borrowed descriptors over a local stream

| Parameter | |
| :--- | :--- |
| `handle` | the native socket |
| `buffer` | bytes to send, nil only when length is 0 |
| `length` | bytes to send |
| `descriptors` | borrowed descriptors, nil only when descriptor_count is 0 |
| `descriptor_count` | count of descriptors to send |
| **returns** | bytes sent, or a negative native code |

### read_descriptors

```mach
pub fun read_descriptors(handle: usize, buffer: *u8, length: usize, descriptors: *std.net.local.types.Descriptor, descriptor_capacity: usize, received_descriptors: *usize) i64
```

receive bytes and descriptors over a local stream

| Parameter | |
| :--- | :--- |
| `handle` | the native socket |
| `buffer` | where the bytes go |
| `length` | the buffer size in bytes |
| `descriptors` | receives installed descriptors |
| `descriptor_capacity` | capacity of descriptors in entries |
| `received_descriptors` | receives the count written into descriptors |
| **returns** | bytes read, 0 at end of stream, or a negative native code |

### close_descriptor

```mach
pub fun close_descriptor(raw: usize) i64
```

close a raw native descriptor without truncating values above i32 range

| Parameter | |
| :--- | :--- |
| `raw` | the native descriptor |
| **returns** | 0, EBADF when raw exceeds i32 range, or a negative native code |

### peer_identity

```mach
pub fun peer_identity(handle: usize, identity: *std.net.local.types.PeerIdentity) i64
```

fill in the peer's credentials, process too on linux, user and group on darwin

| Parameter | |
| :--- | :--- |
| `handle` | the native socket |
| `identity` | receives the credentials and their has_ flags |
| **returns** | 0, or a negative native code |

### rename

```mach
pub fun rename(listener: *std.net.local.types.Listener, replacement: std.net.local.endpoint.Endpoint) i64
```

move an owned listener's socket file to another path

refused when the destination exists or the source no longer names the
listener's file, which a racing directory change can still defeat

| Parameter | |
| :--- | :--- |
| `listener` | the listener whose file to move |
| `replacement` | the new filesystem endpoint |
| **returns** | 0, or a negative native code, EEXIST for an occupied destination and EBUSY when the source is another file |

