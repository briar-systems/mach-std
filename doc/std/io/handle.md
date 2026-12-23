[std](../README.md) / [io](README.md) / **handle**

# std.io.handle

opaque native-width resource handles

Source: [`src/io/handle.mach`](../../../src/io/handle.mach)

| Type | | |
| :--- | :--- | :--- |
| [`FileHandle`](#filehandle) | `rec` | file handle owned by the filesystem layer |
| [`SocketHandle`](#sockethandle) | `rec` | socket handle owned by the networking layer |

| Functions | |
| :--- | :--- |
| [`invalid_file`](#invalid_file) | a file handle that refers to no file |
| [`invalid_socket`](#invalid_socket) | a socket handle that refers to no socket |
| [`socket`](#socket) | a handle for a native socket this process has just opened or accepted |
| [`file_is_valid`](#file_is_valid) | whether a file handle refers to a file |
| [`socket_is_valid`](#socket_is_valid) | whether a socket handle refers to a socket |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `INVALID_VALUE` | `usize` | `(-1)::isize::usize` | the native value no file or socket has |

## Types

### FileHandle

```mach
pub rec FileHandle {
    value: usize;
}
```

file handle owned by the filesystem layer

| Field | Type | |
| :--- | :--- | :--- |
| `value` | `usize` | the native file, INVALID_VALUE for none |

### SocketHandle

```mach
pub rec SocketHandle {
    value:   usize;
    opening: u64;
}
```

socket handle owned by the networking layer

opening tells one socket from another that later reuses its native value.
the networking layer stamps it once, when it opens or accepts the socket,
and every copy of the handle carries the same stamp. an async driver keys
its state by value and opening together, so a socket closed outside its
driver is detected on the next submission rather than mistaken for the
socket that took over its value (std.io.opening)

| Field | Type | |
| :--- | :--- | :--- |
| `value` | `usize` | the native socket |
| `opening` | `u64` | the stamp, 0 for a handle that refers to no socket |

## Functions

### invalid_file

```mach
pub fun invalid_file() FileHandle
```

a file handle that refers to no file

| Parameter | |
| :--- | :--- |
| **returns** | a handle holding INVALID_VALUE |

### invalid_socket

```mach
pub fun invalid_socket() SocketHandle
```

a socket handle that refers to no socket

| Parameter | |
| :--- | :--- |
| **returns** | a handle holding INVALID_VALUE with opening 0 |

### socket

```mach
pub fun socket(value: usize) SocketHandle
```

a handle for a native socket this process has just opened or accepted

each call stamps a new opening, so wrap a native socket exactly once and pass
the handle around. two handles made from one live socket look like two
sockets, and an async driver treats the older one as closed from then on

| Parameter | |
| :--- | :--- |
| `value` | the native socket |
| **returns** | the handle, with an opening no other handle in this process shares |

### file_is_valid

```mach
pub fun file_is_valid(handle: FileHandle) bool
```

whether a file handle refers to a file

| Parameter | |
| :--- | :--- |
| `handle` | the handle to test |
| **returns** | true unless the handle holds INVALID_VALUE |

### socket_is_valid

```mach
pub fun socket_is_valid(handle: SocketHandle) bool
```

whether a socket handle refers to a socket

| Parameter | |
| :--- | :--- |
| `handle` | the handle to test |
| **returns** | true unless the handle holds INVALID_VALUE |

