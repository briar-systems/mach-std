[std](../README.md) / [net](README.md) / **socket**

# std.net.socket

portable socket creation, options, and endpoint queries

Source: [`src/net/socket.mach`](../../../src/net/socket.mach)

Uses types from [`std.io.error`](../io/error.md), [`std.io.handle`](../io/handle.md), [`std.net.ip`](ip.md).

| Type | | |
| :--- | :--- | :--- |
| [`Flags`](#flags) | `rec` | creation state is established before a handle reaches application code |
| [`BoolOption`](#booloption) | `def` |  |
| [`ValueOption`](#valueoption) | `def` |  |
| [`Linger`](#linger) | `rec` | the SO_LINGER setting of a socket |
| [`BindOptions`](#bindoptions) | `rec` | how a socket is created and set up before it is bound |

| Functions | |
| :--- | :--- |
| [`blocking_flags`](#blocking_flags) | the flags for a blocking socket that child processes do not inherit |
| [`async_flags`](#async_flags) | the flags for a nonblocking socket that child processes do not inherit |
| [`bind_options`](#bind_options) | the options the plain bind and listen functions use: a blocking socket that child processes do not inherit, SO_REUSEADDR and no SO_REUSEPORT |
| [`check_bind_options`](#check_bind_options) | refuses options the target cannot apply, before any socket exists |
| [`apply_bind_options`](#apply_bind_options) | applies bind options to a freshly created socket |
| [`create`](#create) | create a socket |
| [`accept`](#accept) | accept a pending connection on a listening socket |
| [`bool_option_supported`](#bool_option_supported) | whether the target supports a boolean option |
| [`value_option_supported`](#value_option_supported) | whether the target supports a value option |
| [`set_bool`](#set_bool) | turn a boolean option on or off |
| [`get_bool`](#get_bool) | read a boolean option |
| [`set_value`](#set_value) | set an option that takes a number |
| [`get_value`](#get_value) | read a value option |
| [`acknowledged`](#acknowledged) | how many of the bytes written to a connected TCP socket its peer has acknowledged |
| [`wait_readable`](#wait_readable) | wait until a receive on a socket would not block, or the time passes |
| [`set_linger`](#set_linger) | set a socket's SO_LINGER |
| [`get_linger`](#get_linger) | read a socket's SO_LINGER |
| [`local_endpoint`](#local_endpoint) | the local endpoint a socket is bound to |
| [`remote_endpoint`](#remote_endpoint) | the remote endpoint a socket is connected to |
| [`inheritable`](#inheritable) | whether child processes inherit a socket |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `REUSE_ADDRESS` | `BoolOption` | `0` |  |
| `REUSE_PORT` | `BoolOption` | `1` |  |
| `EXCLUSIVE_ADDRESS` | `BoolOption` | `2` |  |
| `NO_DELAY` | `BoolOption` | `3` |  |
| `KEEP_ALIVE` | `BoolOption` | `4` |  |
| `IPV6_ONLY` | `BoolOption` | `5` |  |
| `FAST_OPEN` | `BoolOption` | `6` |  |
| `KEEP_IDLE_SECONDS` | `ValueOption` | `0` |  |
| `KEEP_INTERVAL_SECONDS` | `ValueOption` | `1` |  |
| `KEEP_PROBE_COUNT` | `ValueOption` | `2` |  |
| `SEND_BUFFER_BYTES` | `ValueOption` | `3` |  |
| `RECEIVE_BUFFER_BYTES` | `ValueOption` | `4` |  |
| `TRAFFIC_CLASS_IPV4` | `ValueOption` | `5` |  |
| `TRAFFIC_CLASS_IPV6` | `ValueOption` | `6` |  |

## Types

### Flags

```mach
pub rec Flags {
    nonblocking:     bool;
    non_inheritable: bool;
}
```

creation state is established before a handle reaches application code

| Field | Type | |
| :--- | :--- | :--- |
| `nonblocking` | `bool` | the socket is created in nonblocking mode |
| `non_inheritable` | `bool` | child processes do not inherit the socket |

### BoolOption

```mach
pub def BoolOption: u8
```

### ValueOption

```mach
pub def ValueOption: u8
```

### Linger

```mach
pub rec Linger {
    enabled: bool;
    seconds: u32;
}
```

the SO_LINGER setting of a socket

| Field | Type | |
| :--- | :--- | :--- |
| `enabled` | `bool` | close waits for unsent data, up to seconds |
| `seconds` | `u32` | how long close waits |

### BindOptions

```mach
pub rec BindOptions {
    flags:         Flags;
    reuse_address: bool;
    reuse_port:    bool;
}
```

how a socket is created and set up before it is bound

bind_options gives the values the plain bind and listen functions use. a
literal that omits flags asks for a blocking socket that child processes
inherit, so start from bind_options and change what differs

| Field | Type | |
| :--- | :--- | :--- |
| `flags` | `Flags` | the creation state the handle starts with |
| `reuse_address` | `bool` | rebind an address whose closed connections still linger, set by default as the plain bind functions do. SO_REUSEADDR does this on posix. windows does it without an option, and its SO_REUSEADDR would let the socket take an address another socket is using, so nothing is set there |
| `reuse_port` | `bool` | SO_REUSEPORT, so several sockets can bind one address. linux spreads the traffic across them, and only linux does, which std.system.capability.REUSE_PORT_BALANCES answers per target. darwin binds them all but delivers everything to the last one bound, which still serves a fast restart and not a multi-worker server. windows refuses with UNSUPPORTED |

## Functions

### blocking_flags

```mach
pub fun blocking_flags() Flags
```

the flags for a blocking socket that child processes do not inherit

| Parameter | |
| :--- | :--- |
| **returns** | the flags |

### async_flags

```mach
pub fun async_flags() Flags
```

the flags for a nonblocking socket that child processes do not inherit

| Parameter | |
| :--- | :--- |
| **returns** | the flags |

### bind_options

```mach
pub fun bind_options() BindOptions
```

the options the plain bind and listen functions use: a blocking socket that
child processes do not inherit, SO_REUSEADDR and no SO_REUSEPORT

| Parameter | |
| :--- | :--- |
| **returns** | the options |

### check_bind_options

```mach
pub fun check_bind_options(options: BindOptions, op: std.io.error.Operation) err[std.io.error.Error]
```

refuses options the target cannot apply, before any socket exists

| Parameter | |
| :--- | :--- |
| `options` | the requested options |
| `op` | the operation a refusal is reported for |
| **returns** | ok, or UNSUPPORTED |

### apply_bind_options

```mach
pub fun apply_bind_options(handle: std.io.handle.SocketHandle, options: BindOptions) err[std.io.error.Error]
```

applies bind options to a freshly created socket

| Parameter | |
| :--- | :--- |
| `handle` | the socket, created with the options' flags and not yet bound |
| `options` | the options to apply |
| **returns** | ok, or the native refusal |

### create

```mach
pub fun create(family: i32, typ: i32, protocol: i32, flags: Flags) res[std.io.handle.SocketHandle, std.io.error.Error]
```

create a socket

| Parameter | |
| :--- | :--- |
| `family` | the address family, such as AF_INET or AF_INET6 |
| `typ` | the socket type, such as SOCK_STREAM or SOCK_DGRAM |
| `protocol` | the protocol, 0 for the type's default |
| `flags` | the creation state the handle starts with |
| **returns** | the handle, which the caller owns and closes, or the failure |

### accept

```mach
pub fun accept(handle: std.io.handle.SocketHandle, flags: Flags, peer: *std.net.ip.Endpoint) res[std.io.handle.SocketHandle, std.io.error.Error]
```

accept a pending connection on a listening socket

| Parameter | |
| :--- | :--- |
| `handle` | the listening socket |
| `flags` | the creation state the accepted handle starts with |
| `peer` | filled with the peer's endpoint, or nil |
| **returns** | the accepted handle, which the caller owns and closes, or the failure. UNSUPPORTED when the peer address cannot be read as an IP endpoint, and the accepted socket is then closed |

### bool_option_supported

```mach
pub fun bool_option_supported(option: BoolOption) bool
```

whether the target supports a boolean option

| Parameter | |
| :--- | :--- |
| `option` | the option |
| **returns** | true when set_bool and get_bool can reach it |

### value_option_supported

```mach
pub fun value_option_supported(option: ValueOption) bool
```

whether the target supports a value option

| Parameter | |
| :--- | :--- |
| `option` | the option |
| **returns** | true when set_value and get_value can reach it |

### set_bool

```mach
pub fun set_bool(handle: std.io.handle.SocketHandle, option: BoolOption, enabled: bool) err[std.io.error.Error]
```

turn a boolean option on or off

| Parameter | |
| :--- | :--- |
| `handle` | the socket |
| `option` | the option |
| `enabled` | whether to turn it on |
| **returns** | ok, or the failure. UNSUPPORTED where the target lacks the option |

### get_bool

```mach
pub fun get_bool(handle: std.io.handle.SocketHandle, option: BoolOption) res[bool, std.io.error.Error]
```

read a boolean option

| Parameter | |
| :--- | :--- |
| `handle` | the socket |
| `option` | the option |
| **returns** | whether it is on, or the failure. UNSUPPORTED where the target lacks the option |

### set_value

```mach
pub fun set_value(handle: std.io.handle.SocketHandle, option: ValueOption, value: u32) err[std.io.error.Error]
```

set an option that takes a number

the unit is the option's own: seconds, a probe count, bytes, or an 8-bit
traffic class

| Parameter | |
| :--- | :--- |
| `handle` | the socket |
| `option` | the option |
| `value` | the value, copied before the call returns |
| **returns** | none on success, or the refusal |

### get_value

```mach
pub fun get_value(handle: std.io.handle.SocketHandle, option: ValueOption) res[u32, std.io.error.Error]
```

read a value option

| Parameter | |
| :--- | :--- |
| `handle` | the socket |
| `option` | the option |
| **returns** | the value, or the failure. UNSUPPORTED where the target lacks the option, INVALID when the native value is negative |

### acknowledged

```mach
pub fun acknowledged(handle: std.io.handle.SocketHandle, written: u64) res[u64, std.io.error.Error]
```

how many of the bytes written to a connected TCP socket its peer has acknowledged

A write ends once the host has taken its bytes, which may be long before the peer has
them. The host only knows what is still to be acknowledged, sent or not, so the answer is
`written` less that, and zero where that is more. It is too low by whatever `written`
leaves out, such as what a write under way has already passed on. A stream shut for
writing has its end to deliver too, which linux counts as one byte.

| Parameter | |
| :--- | :--- |
| `handle` | the socket |
| `written` | every byte the socket has taken since it was connected |
| **returns** | the count, or the failure. UNSUPPORTED on windows, which does not say |

### wait_readable

```mach
pub fun wait_readable(handle: std.io.handle.SocketHandle, ms: u64) res[bool, std.io.error.Error]
```

wait until a receive on a socket would not block, or the time passes

nothing is received and the socket is left as it was, so a caller can wait on it again
and again. a read timeout does not allow that on windows, where a receive that timed out
leaves the socket fit only to be closed

| Parameter | |
| :--- | :--- |
| `handle` | the socket, with no other reader taking what arrives |
| `ms` | milliseconds to wait at most, 0 to only look |
| **returns** | true when a receive would not block, whether it gives data, the end of the stream or a failure, false when the time passed, or the wait's own failure. INTERRUPTED when a signal ended it |

### set_linger

```mach
pub fun set_linger(handle: std.io.handle.SocketHandle, value: Linger) err[std.io.error.Error]
```

set a socket's SO_LINGER

| Parameter | |
| :--- | :--- |
| `handle` | the socket |
| `value` | the linger setting |
| **returns** | ok, or the failure. INVALID when seconds exceeds what the target stores, 65535 on windows, 327 on darwin and 0x7fffffff on linux |

### get_linger

```mach
pub fun get_linger(handle: std.io.handle.SocketHandle) res[Linger, std.io.error.Error]
```

read a socket's SO_LINGER

| Parameter | |
| :--- | :--- |
| `handle` | the socket |
| **returns** | the linger setting, or the failure |

### local_endpoint

```mach
pub fun local_endpoint(handle: std.io.handle.SocketHandle) res[std.net.ip.Endpoint, std.io.error.Error]
```

the local endpoint a socket is bound to

| Parameter | |
| :--- | :--- |
| `handle` | the socket |
| **returns** | the endpoint, or the failure. UNSUPPORTED when the address is not IP |

### remote_endpoint

```mach
pub fun remote_endpoint(handle: std.io.handle.SocketHandle) res[std.net.ip.Endpoint, std.io.error.Error]
```

the remote endpoint a socket is connected to

| Parameter | |
| :--- | :--- |
| `handle` | the socket |
| **returns** | the endpoint, or the failure. UNSUPPORTED when the address is not IP |

### inheritable

```mach
pub fun inheritable(handle: std.io.handle.SocketHandle) res[bool, std.io.error.Error]
```

whether child processes inherit a socket

| Parameter | |
| :--- | :--- |
| `handle` | the socket |
| **returns** | true when the socket is inherited, or the failure |

