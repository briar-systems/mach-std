[std](../../README.md) / [net](../README.md) / [local](README.md) / **windows**

# std.net.local.windows

what local byte streams need of windows: the socket file's identity, and the
options and peer credentials it does not have

Source: [`src/net/local/windows.mach`](../../../../src/net/local/windows.mach)

Uses types from [`std.net.local.endpoint`](endpoint.md), [`std.net.local.types`](types.md).

| Functions | |
| :--- | :--- |
| [`capture_identity`](#capture_identity) | record which file the bind made, so only that one is removed |
| [`cleanup_listener`](#cleanup_listener) | remove a listener's socket file when the path still names it, whatever its ownership |
| [`prepare_bind`](#prepare_bind) | refuse bind options the target cannot honour |
| [`apply_permissions`](#apply_permissions) | the permissions of a socket file, which prepare_bind admits only as inherited |
| [`read`](#read) | receive bytes on a stream |
| [`write_descriptors`](#write_descriptors) | descriptor passing, which windows local sockets do not support |
| [`read_descriptors`](#read_descriptors) | descriptor passing, which windows local sockets do not support |
| [`close_descriptor`](#close_descriptor) | descriptor closing for passed local descriptors, unsupported on windows |
| [`peer_identity`](#peer_identity) | peer credentials, which windows local sockets do not report |
| [`rename`](#rename) | move a listener's socket file to another path, with no occupancy or identity check |

---

## Functions

### capture_identity

```mach
pub fun capture_identity(listener: *std.net.local.types.Listener) i64
```

record which file the bind made, so only that one is removed

| Parameter | |
| :--- | :--- |
| `listener` | the bound listener |
| **returns** | 0, or a negative native code |

### cleanup_listener

```mach
pub fun cleanup_listener(listener: *std.net.local.types.Listener) i64
```

remove a listener's socket file when the path still names it, whatever its ownership

| Parameter | |
| :--- | :--- |
| `listener` | the listener whose file to remove |
| **returns** | 0 when removed or already gone, a negative native code otherwise, EBUSY when the path names another file or its identity cannot be read |

### prepare_bind

```mach
pub fun prepare_bind(value: std.net.local.endpoint.Endpoint, options: std.net.local.types.BindOptions) i64
```

refuse bind options the target cannot honour

| Parameter | |
| :--- | :--- |
| `value` | the endpoint about to be bound |
| `options` | stale policy and permissions |
| **returns** | 0, or ENOTSUP for a stale policy or permissions other than REJECT_STALE and INHERIT_PERMISSIONS |

### apply_permissions

```mach
pub fun apply_permissions(value: std.net.local.endpoint.Endpoint, permissions: u32) i64
```

the permissions of a socket file, which prepare_bind admits only as inherited

| Parameter | |
| :--- | :--- |
| `value` | unused |
| `permissions` | unused |
| **returns** | 0 |

### read

```mach
pub fun read(handle: usize, buffer: *u8, length: usize) i64
```

receive bytes on a stream

| Parameter | |
| :--- | :--- |
| `handle` | the native socket |
| `buffer` | storage for the bytes |
| `length` | bytes of storage |
| **returns** | bytes received, 0 at the end of the stream, or a negative native code |

### write_descriptors

```mach
pub fun write_descriptors(handle: usize, buffer: *u8, length: usize, descriptors: *std.net.local.types.Descriptor, descriptor_count: usize) i64
```

descriptor passing, which windows local sockets do not support

| Parameter | |
| :--- | :--- |
| `handle` | the native socket, unused |
| `buffer` | unused |
| `length` | unused |
| `descriptors` | unused |
| `descriptor_count` | unused |
| **returns** | ENOTSUP |

### read_descriptors

```mach
pub fun read_descriptors(handle: usize, buffer: *u8, length: usize, descriptors: *std.net.local.types.Descriptor, descriptor_capacity: usize, received_descriptors: *usize) i64
```

descriptor passing, which windows local sockets do not support

| Parameter | |
| :--- | :--- |
| `handle` | the native socket, unused |
| `buffer` | unused |
| `length` | unused |
| `descriptors` | unused |
| `descriptor_capacity` | unused |
| `received_descriptors` | set to 0 when non-nil |
| **returns** | ENOTSUP |

### close_descriptor

```mach
pub fun close_descriptor(raw: usize) i64
```

descriptor closing for passed local descriptors, unsupported on windows

| Parameter | |
| :--- | :--- |
| `raw` | unused |
| **returns** | ENOTSUP |

### peer_identity

```mach
pub fun peer_identity(handle: usize, identity: *std.net.local.types.PeerIdentity) i64
```

peer credentials, which windows local sockets do not report

| Parameter | |
| :--- | :--- |
| `handle` | the native socket, unused |
| `identity` | left untouched |
| **returns** | ENOTSUP |

### rename

```mach
pub fun rename(listener: *std.net.local.types.Listener, replacement: std.net.local.endpoint.Endpoint) i64
```

move a listener's socket file to another path, with no occupancy or identity check

| Parameter | |
| :--- | :--- |
| `listener` | the listener whose file to move |
| `replacement` | the new filesystem endpoint |
| **returns** | 0, or a negative native code |

