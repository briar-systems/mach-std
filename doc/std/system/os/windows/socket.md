[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **socket**

# std.system.os.windows.socket

Winsock sockets: creation, connection, transfer, options and addresses

Source: [`src/system/os/windows/socket.mach`](../../../../../src/system/os/windows/socket.mach)

| Functions | |
| :--- | :--- |
| [`sock_send`](#sock_send) | send up to len bytes on a connected socket |
| [`sock_recv`](#sock_recv) | receive up to len bytes from a connected socket |
| [`sock_close`](#sock_close) | close a socket |
| [`wsa_last_error`](#wsa_last_error) | the last Winsock error as a negated errno |
| [`ensure_wsa`](#ensure_wsa) | start Winsock once for the process |
| [`sock_create`](#sock_create) | sock_create_flags for a blocking, non-inheritable socket |
| [`sock_create_flags`](#sock_create_flags) | create an overlapped socket |
| [`sock_bind`](#sock_bind) | bind a socket to an address |
| [`sock_listen`](#sock_listen) | mark a bound socket as listening |
| [`sock_accept`](#sock_accept) | sock_accept_flags for a blocking, non-inheritable socket |
| [`sock_accept_flags`](#sock_accept_flags) | accept a connection on a listening socket |
| [`sock_connect`](#sock_connect) | connect a socket to an address |
| [`sock_sendto`](#sock_sendto) | send a datagram to an address |
| [`sock_recvfrom`](#sock_recvfrom) | receive a datagram and its sender's address |
| [`sock_shutdown`](#sock_shutdown) | shut down one or both directions of a socket |
| [`sock_setopt`](#sock_setopt) | set a socket option |
| [`sock_getopt`](#sock_getopt) | read a socket option |
| [`sock_unacknowledged`](#sock_unacknowledged) | how many of the bytes a TCP socket has taken its peer has yet to acknowledge |
| [`sock_local_addr`](#sock_local_addr) | the address a socket is bound to |
| [`sock_remote_addr`](#sock_remote_addr) | the address of a socket's peer |
| [`sock_set_nonblocking`](#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| [`sock_connect_begin`](#sock_connect_begin) | start a connect on a nonblocking socket |
| [`sock_connect_poll`](#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| [`sock_inheritable`](#sock_inheritable) | whether child processes inherit a socket |
| [`sock_set_rcvtimeo`](#sock_set_rcvtimeo) | set the receive timeout on a socket |
| [`sock_wait_readable`](#sock_wait_readable) | wait until a receive on a socket would not block, or the time passes |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `AF_INET` | `i32` | `2` | address families, socket types and options |
| `AF_INET6` | `i32` | `23` |  |
| `SOCK_STREAM` | `i32` | `1` |  |
| `SOCK_DGRAM` | `i32` | `2` |  |
| `SOL_SOCKET` | `i32` | `0xFFFF` |  |
| `SO_UNSUPPORTED` | `i32` | `-2147483648` |  |
| `SO_REUSEADDR` | `i32` | `4` |  |
| `SO_REUSEPORT` | `i32` | `SO_UNSUPPORTED` |  |
| `SO_EXCLUSIVEADDRUSE` | `i32` | `-5` |  |
| `SO_KEEPALIVE` | `i32` | `8` |  |
| `SO_SNDBUF` | `i32` | `0x1001` |  |
| `SO_RCVBUF` | `i32` | `0x1002` |  |
| `SO_LINGER` | `i32` | `0x0080` |  |
| `SO_RCVTIMEO` | `i32` | `0x1006` |  |
| `IPPROTO_IP` | `i32` | `0` |  |
| `IPPROTO_TCP` | `i32` | `6` |  |
| `IPPROTO_IPV6` | `i32` | `41` |  |
| `IP_TOS` | `i32` | `3` |  |
| `IPV6_V6ONLY` | `i32` | `27` |  |
| `IPV6_TCLASS` | `i32` | `39` |  |
| `TCP_NODELAY` | `i32` | `1` |  |
| `TCP_KEEPIDLE` | `i32` | `3` |  |
| `TCP_KEEPINTVL` | `i32` | `17` |  |
| `TCP_KEEPCNT` | `i32` | `16` |  |
| `TCP_FASTOPEN` | `i32` | `15` |  |
| `SHUT_RD` | `i32` | `0` |  |
| `SHUT_WR` | `i32` | `1` |  |
| `SHUT_RDWR` | `i32` | `2` |  |
| `SOCKADDR_IN_SIZE` | `usize` | `16` | socket address sizes |
| `SOCKADDR_IN6_SIZE` | `usize` | `28` |  |
| `SOCKADDR_STORAGE_SIZE` | `usize` | `128` |  |
| `CONNECT_PENDING` | `i64` | `1` | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `DNS_HOSTS_PATH` | `str` | `"C:/Windows/System32/drivers/etc/hosts"` | the system's hosts file |

## Functions

### sock_send

```mach
pub fun sock_send(fd: usize, buf: *u8, len: usize) i64
```

send up to len bytes on a connected socket

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `buf` | the bytes to send |
| `len` | how many |
| **returns** | bytes sent, or a negative native code |

### sock_recv

```mach
pub fun sock_recv(fd: usize, buf: *u8, len: usize) i64
```

receive up to len bytes from a connected socket

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `buf` | receives the bytes |
| `len` | bytes to receive at most |
| **returns** | bytes received, zero at an orderly shutdown, or a negative native code |

### sock_close

```mach
pub fun sock_close(fd: usize) i64
```

close a socket

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| **returns** | 0, or a negative native code |

### wsa_last_error

```mach
pub fun wsa_last_error() i64
```

the last Winsock error as a negated errno

| Parameter | |
| :--- | :--- |
| **returns** | the negative code |

### ensure_wsa

```mach
pub fun ensure_wsa() bool
```

start Winsock once for the process

| Parameter | |
| :--- | :--- |
| **returns** | false where it cannot be started |

### sock_create

```mach
pub fun sock_create(domain: i32, typ: i32, protocol: i32, out: *usize) i64
```

sock_create_flags for a blocking, non-inheritable socket

| Parameter | |
| :--- | :--- |
| `domain` | the address family |
| `typ` | the socket type |
| `protocol` | the protocol, 0 for the type's own |
| `out` | receives the socket |
| **returns** | 0, or a negative native code |

### sock_create_flags

```mach
pub fun sock_create_flags(domain: i32, typ: i32, protocol: i32, nonblocking: bool, non_inheritable: bool, out: *usize) i64
```

create an overlapped socket

| Parameter | |
| :--- | :--- |
| `domain` | the AF_ family |
| `typ` | the SOCK_ type |
| `protocol` | the IPPROTO_ protocol, 0 for the type's own |
| `nonblocking` | make its calls return EAGAIN rather than wait |
| `non_inheritable` | keep it out of child processes |
| `out` | the socket on success, INVALID_SOCKET otherwise |
| **returns** | 0, EIO when winsock cannot start, or a negative native code |

### sock_bind

```mach
pub fun sock_bind(fd: usize, addr: *u8, addrlen: usize) i64
```

bind a socket to an address

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `addr` | the address |
| `addrlen` | its length in bytes |
| **returns** | 0, or a negative native code |

### sock_listen

```mach
pub fun sock_listen(fd: usize, backlog: i32) i64
```

mark a bound socket as listening

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `backlog` | pending connections to hold |
| **returns** | 0, or a negative native code |

### sock_accept

```mach
pub fun sock_accept(fd: usize, addr: *u8, addrlen: *u32, out: *usize) i64
```

sock_accept_flags for a blocking, non-inheritable socket

| Parameter | |
| :--- | :--- |
| `fd` | the listener |
| `addr` | receives the peer's address, or nil |
| `addrlen` | its capacity, then its length |
| `out` | receives the socket |
| **returns** | 0, or a negative native code |

### sock_accept_flags

```mach
pub fun sock_accept_flags(fd: usize, addr: *u8, addrlen: *u32, nonblocking: bool, non_inheritable: bool, out: *usize) i64
```

accept a connection on a listening socket

| Parameter | |
| :--- | :--- |
| `fd` | the listening socket |
| `addr` | receives the peer's address, or nil |
| `addrlen` | its capacity in, its length out |
| `nonblocking` | make its calls return EAGAIN rather than wait |
| `non_inheritable` | keep it out of child processes |
| `out` | the accepted socket on success, INVALID_SOCKET otherwise |
| **returns** | 0, or a negative native code |

### sock_connect

```mach
pub fun sock_connect(fd: usize, addr: *u8, addrlen: usize) i64
```

connect a socket to an address

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `addr` | the address |
| `addrlen` | its length in bytes |
| **returns** | 0, or a negative native code |

### sock_sendto

```mach
pub fun sock_sendto(fd: usize, buf: *u8, len: usize, flags: i32, addr: *u8, addrlen: usize) i64
```

send a datagram to an address

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `buf` | the bytes to send |
| `len` | how many |
| `flags` | MSG_ flags |
| `addr` | the address |
| `addrlen` | its length in bytes |
| **returns** | bytes sent, or a negative native code |

### sock_recvfrom

```mach
pub fun sock_recvfrom(fd: usize, buf: *u8, len: usize, flags: i32, addr: *u8, addrlen: *u32) i64
```

receive a datagram and its sender's address

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `buf` | receives the bytes |
| `len` | bytes to receive at most |
| `flags` | MSG_ flags |
| `addr` | receives the sender's address, or nil |
| `addrlen` | the address capacity in, its length out |
| **returns** | bytes received, or a negative native code |

### sock_shutdown

```mach
pub fun sock_shutdown(fd: usize, how: i32) i64
```

shut down one or both directions of a socket

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `how` | SHUT_RD, SHUT_WR or SHUT_RDWR |
| **returns** | 0, or a negative native code |

### sock_setopt

```mach
pub fun sock_setopt(fd: usize, level: i32, opt: i32, value: *u8, vallen: usize) i64
```

set a socket option

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `level` | the SOL_ or IPPROTO_ level |
| `opt` | the option |
| `value` | the option's native value |
| `vallen` | its length in bytes |
| **returns** | 0, ENOTSUP for SO_UNSUPPORTED, or a negative native code |

### sock_getopt

```mach
pub fun sock_getopt(fd: usize, level: i32, opt: i32, value: *u8, vallen: *u32) i64
```

read a socket option

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `level` | the SOL_ or IPPROTO_ level |
| `opt` | the option |
| `value` | receives the option's native value |
| `vallen` | the value capacity in, its length out |
| **returns** | 0, ENOTSUP for SO_UNSUPPORTED, or a negative native code |

### sock_unacknowledged

```mach
pub fun sock_unacknowledged(fd: usize, output: *u64) i64
```

how many of the bytes a TCP socket has taken its peer has yet to acknowledge. winsock
doesn't say: `SIO_TCP_INFO` counts what is in flight and not what waits to be sent

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `output` | left as it is |
| **returns** | ENOTSUP |

### sock_local_addr

```mach
pub fun sock_local_addr(fd: usize, addr: *u8, addrlen: *u32) i64
```

the address a socket is bound to

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `addr` | receives the address |
| `addrlen` | the address capacity in, its length out |
| **returns** | 0, or a negative native code |

### sock_remote_addr

```mach
pub fun sock_remote_addr(fd: usize, addr: *u8, addrlen: *u32) i64
```

the address of a socket's peer

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `addr` | receives the address |
| `addrlen` | the address capacity in, its length out |
| **returns** | 0, or a negative native code |

### sock_set_nonblocking

```mach
pub fun sock_set_nonblocking(fd: usize, enabled: bool) i64
```

switch a socket between blocking and nonblocking

| Parameter | |
| :--- | :--- |
| `fd` | socket handle |
| `enabled` | true for nonblocking |
| **returns** | 0, or the native failure |

### sock_connect_begin

```mach
pub fun sock_connect_begin(fd: usize, addr: *u8, addrlen: usize) i64
```

start a connect on a nonblocking socket

| Parameter | |
| :--- | :--- |
| `fd` | a nonblocking stream socket |
| `addr` | pointer to the peer's sockaddr |
| `addrlen` | size of the sockaddr |
| **returns** | 0 once connected, CONNECT_PENDING while in flight, or the negated errno winsock's failure maps to |

### sock_connect_poll

```mach
pub fun sock_connect_poll(fd: usize) i64
```

ask whether a connect sock_connect_begin started has settled, without waiting

SO_CONNECT_TIME reads 0xffffffff until the socket is connected, which is
winsock's own answer: getpeername is not, since a socket can name its peer
before the connect completes

| Parameter | |
| :--- | :--- |
| `fd` | the socket sock_connect_begin returned CONNECT_PENDING for |
| **returns** | 0 once connected, CONNECT_PENDING while in flight, or the connect's failure |

### sock_inheritable

```mach
pub fun sock_inheritable(fd: usize, out: *bool) i64
```

whether child processes inherit a socket

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `out` | receives the answer |
| **returns** | 0, EINVAL for a nil out, or EIO when the handle cannot be read |

### sock_set_rcvtimeo

```mach
pub fun sock_set_rcvtimeo(fd: usize, ms: u64) i64
```

set the receive timeout on a socket

winsock takes SO_RCVTIMEO as a DWORD of milliseconds, not a timeval. ms == 0
clears the timeout, restoring indefinite blocking. once set, a recv with no
data pending fails with WSAETIMEDOUT (mapped to ETIMEDOUT) after the interval.
winsock documents that this leaves the connection in an indeterminate state,
fit only to be closed. sock_wait_readable bounds a wait and spares the socket.

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `ms` | timeout in milliseconds, or 0 for no timeout |
| **returns** | 0 on success, or negative errno |

### sock_wait_readable

```mach
pub fun sock_wait_readable(fd: usize, ms: u64) i64
```

wait until a receive on a socket would not block, or the time passes

nothing is received and the socket is left as it was, so it can be waited on again

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `ms` | milliseconds to wait at most, capped at 0x7fffffff, 0 to only look |
| **returns** | 1 when a receive would not block, a failure the socket holds and the end of its stream included, 0 when the time passed, or a negative native code |

