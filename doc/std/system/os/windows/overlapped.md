[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **overlapped**

# std.system.os.windows.overlapped

the overlapped socket operations, whose results arrive on a completion queue

Source: [`src/system/os/windows/overlapped.mach`](../../../../../src/system/os/windows/overlapped.mach)

| Functions | |
| :--- | :--- |
| [`sock_async_accept`](#sock_async_accept) | start an overlapped AcceptEx on listener into accepted |
| [`sock_async_connect`](#sock_async_connect) | start an overlapped ConnectEx to address on a bound socket |
| [`sock_async_receive`](#sock_async_receive) | start an overlapped WSARecv into count WSABUFs |
| [`sock_async_send`](#sock_async_send) | start an overlapped WSASend from count WSABUFs |
| [`sock_async_send_file`](#sock_async_send_file) | start an overlapped TransmitFile of part of a file |
| [`sock_send_file_end`](#sock_send_file_end) | let go of what a file send read through, once its request ended |
| [`sock_pending_bytes`](#sock_pending_bytes) | the bytes queued for reading on a socket |
| [`sock_async_receive_message`](#sock_async_receive_message) | start an overlapped WSARecvMsg into a WSAMSG |
| [`sock_receive_message_ready`](#sock_receive_message_ready) | receive one message now, without an overlapped operation |
| [`sock_async_send_message`](#sock_async_send_message) | start an overlapped WSASendMsg from a WSAMSG |
| [`sock_async_result`](#sock_async_result) | the outcome of an overlapped socket request |
| [`sock_accept_context`](#sock_accept_context) | give a socket AcceptEx accepted its listener's context |
| [`sock_connect_context`](#sock_connect_context) | update a socket ConnectEx connected to its connected context |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `SOCKET_EXTENSION_ACCEPT` | `u8` | `1` | the winsock extensions looked up at run time |
| `SOCKET_EXTENSION_CONNECT` | `u8` | `2` |  |
| `SOCKET_EXTENSION_RECEIVE_MESSAGE` | `u8` | `3` |  |
| `SOCKET_EXTENSION_SEND_MESSAGE` | `u8` | `4` |  |
| `SOCKET_EXTENSION_TRANSMIT_FILE` | `u8` | `5` |  |

## Functions

### sock_async_accept

```mach
pub fun sock_async_accept(listener: usize, accepted: usize, address: *u8, address_capacity: usize, bytes: *u32, overlapped: ptr) i64
```

start an overlapped AcceptEx on listener into accepted

| Parameter | |
| :--- | :--- |
| `listener` | the listening socket |
| `accepted` | an unconnected socket that takes the connection |
| `address` | receives both addresses, at least 288 bytes |
| `address_capacity` | its size |
| `bytes` | receives the bytes received |
| `overlapped` | the request's OVERLAPPED |
| **returns** | 0 when started or done, or a negative native code |

### sock_async_connect

```mach
pub fun sock_async_connect(resource: usize, address: *u8, address_length: usize, bytes: *u32, overlapped: ptr) i64
```

start an overlapped ConnectEx to address on a bound socket

| Parameter | |
| :--- | :--- |
| `resource` | the native socket |
| `address` | the peer's socket address |
| `address_length` | its length in bytes |
| `bytes` | receives the bytes sent, always 0 |
| `overlapped` | the request's OVERLAPPED |
| **returns** | 0 when started or done, or a negative native code |

### sock_async_receive

```mach
pub fun sock_async_receive(resource: usize, buffers: ptr, count: usize, flags: *u32, overlapped: ptr) i64
```

start an overlapped WSARecv into count WSABUFs

| Parameter | |
| :--- | :--- |
| `resource` | the native socket |
| `buffers` | the WSABUFs, whose memory is held until the request ends |
| `count` | how many WSABUFs |
| `flags` | MSG_ flags in, those of the receive out |
| `overlapped` | the request's OVERLAPPED |
| **returns** | 0 when started or done, or a negative native code |

### sock_async_send

```mach
pub fun sock_async_send(resource: usize, buffers: ptr, count: usize, flags: u32, overlapped: ptr) i64
```

start an overlapped WSASend from count WSABUFs

| Parameter | |
| :--- | :--- |
| `resource` | the native socket |
| `buffers` | the WSABUFs, whose memory is held until the request ends |
| `count` | how many WSABUFs |
| `flags` | MSG_ flags |
| `overlapped` | the request's OVERLAPPED |
| **returns** | 0 when started or done, or a negative native code |

### sock_async_send_file

```mach
pub fun sock_async_send_file(resource: usize, file: i32, offset: u64, length: usize, overlapped: ptr, source: *isize) i64
```

start an overlapped TransmitFile of part of a file

| Parameter | |
| :--- | :--- |
| `resource` | the native socket |
| `file` | the file's descriptor |
| `offset` | where in the file to start, which the OVERLAPPED carries as well |
| `length` | bytes to send, a larger count than one request takes is a short send |
| `overlapped` | the request's OVERLAPPED |
| `source` | receives the handle the request reads through, for sock_send_file_end once the request ends, or 0 when none was started because the file ends at or before offset |
| **returns** | 0 when started or nothing is left to send, ENOTSUP for a file that cannot be sent this way, or a negative native code |

### sock_send_file_end

```mach
pub fun sock_send_file_end(source: isize)
```

let go of what a file send read through, once its request ended

| Parameter | |
| :--- | :--- |
| `source` | the handle sock_async_send_file gave |

### sock_pending_bytes

```mach
pub fun sock_pending_bytes(resource: usize, out: *usize) i64
```

the bytes queued for reading on a socket. for a datagram socket a nonzero
count means a datagram is waiting, so a receive would not pend

| Parameter | |
| :--- | :--- |
| `resource` | the socket |
| `out` | receives the queued byte count |
| **returns** | 0, or a negative native code |

### sock_async_receive_message

```mach
pub fun sock_async_receive_message(resource: usize, message: ptr, overlapped: ptr) i64
```

start an overlapped WSARecvMsg into a WSAMSG

| Parameter | |
| :--- | :--- |
| `resource` | the native socket |
| `message` | the WSAMSG, held with its memory until the request ends |
| `overlapped` | the request's OVERLAPPED |
| **returns** | 0 when started or done, or a negative native code |

### sock_receive_message_ready

```mach
pub fun sock_receive_message_ready(resource: usize, message: ptr, bytes: *u32) i64
```

receive one message now, without an overlapped operation. the caller has
checked that a datagram is queued (sock_pending_bytes), so the call does not
wait

| Parameter | |
| :--- | :--- |
| `resource` | the socket |
| `message` | the WSAMSG to fill |
| `bytes` | receives the byte count |
| **returns** | 0, or a negative native code (EMSGSIZE for a truncated datagram) |

### sock_async_send_message

```mach
pub fun sock_async_send_message(resource: usize, message: ptr, flags: u32, overlapped: ptr) i64
```

start an overlapped WSASendMsg from a WSAMSG

| Parameter | |
| :--- | :--- |
| `resource` | the native socket |
| `message` | the WSAMSG, held with its memory until the request ends |
| `flags` | MSG_ flags |
| `overlapped` | the request's OVERLAPPED |
| **returns** | 0 when started or done, or a negative native code |

### sock_async_result

```mach
pub fun sock_async_result(resource: usize, overlapped: ptr, bytes: *u32, flags: *u32, wait: bool) i64
```

the outcome of an overlapped socket request

| Parameter | |
| :--- | :--- |
| `resource` | the native socket |
| `overlapped` | the request's OVERLAPPED |
| `bytes` | receives the bytes transferred |
| `flags` | receives the request's flags |
| `wait` | true to block until the request finishes |
| **returns** | 0, or a negative native code |

### sock_accept_context

```mach
pub fun sock_accept_context(accepted: usize, listener: usize) i64
```

give a socket AcceptEx accepted its listener's context

| Parameter | |
| :--- | :--- |
| `accepted` | the accepted socket |
| `listener` | the listening socket |
| **returns** | 0, or a negative native code |

### sock_connect_context

```mach
pub fun sock_connect_context(resource: usize) i64
```

update a socket ConnectEx connected to its connected context

| Parameter | |
| :--- | :--- |
| `resource` | the native socket |
| **returns** | 0, or a negative native code |

