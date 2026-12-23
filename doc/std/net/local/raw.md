[std](../../README.md) / [net](../README.md) / [local](README.md) / **raw**

# std.net.local.raw

raw local stream sockets: the steps the blocking and the asynchronous
transports share, over the os contract, each answering with a native code

Source: [`src/net/local/raw.mach`](../../../../src/net/local/raw.mach)

Uses types from [`std.net.local.endpoint`](endpoint.md).

| Functions | |
| :--- | :--- |
| [`create_stream`](#create_stream) | create an unbound local stream socket |
| [`bind_address`](#bind_address) | bind a socket to an endpoint |
| [`connect_start`](#connect_start) | connect a socket to an endpoint |
| [`connect_begin`](#connect_begin) | connect_start on a nonblocking socket, under the contract's sock_connect_begin |
| [`connect`](#connect) | create a socket and connect it to an endpoint |

---

## Functions

### create_stream

```mach
pub fun create_stream(asynchronous: bool, handle: *usize) i64
```

create an unbound local stream socket

| Parameter | |
| :--- | :--- |
| `asynchronous` | make it nonblocking |
| `handle` | receives the native socket, which the caller closes |
| **returns** | 0, or a negative native code |

### bind_address

```mach
pub fun bind_address(handle: usize, value: std.net.local.endpoint.Endpoint) i64
```

bind a socket to an endpoint

| Parameter | |
| :--- | :--- |
| `handle` | the native socket |
| `value` | the endpoint to bind |
| **returns** | 0, or a negative native code, ENOTSUP for a kind with no sockaddr form and EINVAL for an endpoint that does not encode |

### connect_start

```mach
pub fun connect_start(handle: usize, value: std.net.local.endpoint.Endpoint) i64
```

connect a socket to an endpoint

| Parameter | |
| :--- | :--- |
| `handle` | the native socket |
| `value` | the endpoint to connect to |
| **returns** | 0, or a negative native code, ENOTSUP for a kind with no sockaddr form and EINVAL for an endpoint that does not encode |

### connect_begin

```mach
pub fun connect_begin(handle: usize, value: std.net.local.endpoint.Endpoint) i64
```

connect_start on a nonblocking socket, under the contract's sock_connect_begin

| Parameter | |
| :--- | :--- |
| `handle` | a nonblocking stream socket |
| `value` | the endpoint to connect to |
| **returns** | 0 once connected, CONNECT_PENDING while in flight, or a negative native code, ENOTSUP or EINVAL for an endpoint with no sockaddr |

### connect

```mach
pub fun connect(value: std.net.local.endpoint.Endpoint, asynchronous: bool, handle: *usize) i64
```

create a socket and connect it to an endpoint

| Parameter | |
| :--- | :--- |
| `value` | the endpoint to connect to |
| `asynchronous` | make the socket nonblocking |
| `handle` | receives the connected socket, which the caller closes. left untouched on failure |
| **returns** | 0, or a negative native code |

