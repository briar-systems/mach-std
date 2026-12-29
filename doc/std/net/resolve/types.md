[std](../../README.md) / [net](../README.md) / [resolve](README.md) / **types**

# std.net.resolve.types

portable asynchronous resolver types

Source: [`src/net/resolve/types.mach`](../../../../src/net/resolve/types.mach)

Uses types from [`std.allocator`](../../allocator.md), [`std.net.ip`](../ip.md), [`std.sync.cancel`](../../sync/cancel.md).

| Type | | |
| :--- | :--- | :--- |
| [`Family`](#family) | `def` | which address families a lookup wants |
| [`SocketKind`](#socketkind) | `def` | which socket kind a service is looked up for |
| [`ErrorKind`](#errorkind) | `def` | what kind of failure a lookup ended with |
| [`Error`](#error) | `rec` | a resolver failure |
| [`Token`](#token) | `rec` | names one submitted lookup |
| [`Query`](#query) | `rec` | what a lookup asks for |
| [`ResultLimits`](#resultlimits) | `rec` | caps on what one resolution may allocate |
| [`Resolution`](#resolution) | `rec` | one lookup's result, owned by the caller once its completion is dequeued |
| [`Completion`](#completion) | `rec` | one finished lookup as the resolver delivers it |
| [`AdapterFun`](#adapterfun) | `def` | a resolver backend: context, the scope that bounds and cancels the lookup, the query, the result's allocator, its limits and the result to fill |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `ANY_FAMILY` | `Family` | `0` | IPv4 and IPv6 addresses |
| `IPV4_ONLY` | `Family` | `1` | IPv4 addresses alone |
| `IPV6_ONLY` | `Family` | `2` | IPv6 addresses alone |
| `ANY_SOCKET` | `SocketKind` | `0` | a service of either kind |
| `STREAM_SOCKET` | `SocketKind` | `1` | a TCP service |
| `DATAGRAM_SOCKET` | `SocketKind` | `2` | a UDP service |
| `CANONICAL_NAME` | `u32` | `1` | query flag: report the host's canonical name |
| `NUMERIC_HOST` | `u32` | `2` | query flag: the host is an address, or absent in a passive query, and no name is looked up |
| `NUMERIC_SERVICE` | `u32` | `4` | query flag: the service is a decimal port, and no service is looked up |
| `PASSIVE` | `u32` | `8` | query flag: the addresses are for binding, so a nil host means the unspecified ones |
| `NO_ERROR` | `ErrorKind` | `0` | the lookup succeeded |
| `INVALID` | `ErrorKind` | `1` | a refused argument, query or scope |
| `OVERLOADED` | `ErrorKind` | `2` | no room: every operation is live, the pool is full, or the result is past its limits |
| `CLOSED` | `ErrorKind` | `3` | the resolver, its pool or its runtime no longer accepts lookups |
| `OUT_OF_MEMORY` | `ErrorKind` | `4` | an allocation was refused |
| `NO_NAME` | `ErrorKind` | `5` | the host or service does not exist, or has no address of the families wanted |
| `TEMPORARY` | `ErrorKind` | `6` | a nameserver did not answer |
| `MALFORMED` | `ErrorKind` | `7` | the backend delivered a result that is not a valid resolution |
| `SYSTEM_FAILURE` | `ErrorKind` | `8` | the system refused, native_code saying how |
| `CANCELLED` | `ErrorKind` | `9` | the scope or the token was cancelled |
| `TIMED_OUT` | `ErrorKind` | `10` | the scope's deadline passed |

## Types

### Family

```mach
pub def Family: u8
```

which address families a lookup wants

### SocketKind

```mach
pub def SocketKind: u8
```

which socket kind a service is looked up for

### ErrorKind

```mach
pub def ErrorKind: u8
```

what kind of failure a lookup ended with

### Error

```mach
pub rec Error {
    kind:        ErrorKind;
    native_code: i64;
}
```

a resolver failure

| Field | Type | |
| :--- | :--- | :--- |
| `kind` | `ErrorKind` | what kind of failure it is |
| `native_code` | `i64` | the backend's own status, 0 when there is none |

### Token

```mach
pub rec Token {
    index:      u32;
    generation: u32;
}
```

names one submitted lookup

| Field | Type | |
| :--- | :--- | :--- |
| `index` | `u32` | the lookup slot |
| `generation` | `u32` | the slot's use count, so a stale token never names a later lookup |

### Query

```mach
pub rec Query {
    host:        str;
    service:     str;
    family:      Family;
    socket_kind: SocketKind;
    protocol:    i32;
    flags:       u32;
}
```

what a lookup asks for

| Field | Type | |
| :--- | :--- | :--- |
| `host` | `str` | nul-terminated host name or numeric address, an IPv6 one with its zone as in fe80::1%2, nil only with PASSIVE |
| `service` | `str` | nul-terminated service name or port, nil for port zero |
| `family` | `Family` | the address families wanted |
| `socket_kind` | `SocketKind` | the socket kind the service is looked up for |
| `protocol` | `i32` | the protocol number handed to the system resolver, 0 for any |
| `flags` | `u32` | CANONICAL_NAME, NUMERIC_HOST, NUMERIC_SERVICE and PASSIVE bits |

### ResultLimits

```mach
pub rec ResultLimits {
    max_endpoints:            usize;
    max_canonical_name_bytes: usize;
}
```

caps on what one resolution may allocate

| Field | Type | |
| :--- | :--- | :--- |
| `max_endpoints` | `usize` | the most endpoints a resolution may hold. a host with more distinct ones is refused as OVERLOADED, and none of them is reported |
| `max_canonical_name_bytes` | `usize` | the most bytes a canonical name may take, its terminator included |

### Resolution

```mach
pub rec Resolution {
    endpoints:          *std.net.ip.Endpoint;
    len:                usize;
    endpoint_capacity:  usize;
    canonical_name:     *u8;
    canonical_length:   usize;
    canonical_capacity: usize;
    allocator:          *std.allocator.Allocator;
}
```

one lookup's result, owned by the caller once its completion is dequeued

| Field | Type | |
| :--- | :--- | :--- |
| `endpoints` | `*std.net.ip.Endpoint` | the distinct endpoints, in the order to try them |
| `len` | `usize` | valid entries in endpoints |
| `endpoint_capacity` | `usize` | entries endpoints was allocated for |
| `canonical_name` | `*u8` | the nul-terminated canonical name, nil when there is none |
| `canonical_length` | `usize` | its length, the terminator not counted |
| `canonical_capacity` | `usize` | bytes canonical_name was allocated for |
| `allocator` | `*std.allocator.Allocator` | the owner of both buffers |

### Completion

```mach
pub rec Completion {
    token:      Token;
    context:    usize;
    resolution: Resolution;
    has_error:  bool;
    error:      Error;
}
```

one finished lookup as the resolver delivers it

| Field | Type | |
| :--- | :--- | :--- |
| `token` | `Token` | the lookup it finishes |
| `context` | `usize` | the caller's value given at submission |
| `resolution` | `Resolution` | the result, which the caller owns once the completion is dequeued |
| `has_error` | `bool` | the lookup failed and error says how |
| `error` | `Error` | the failure, kind NO_ERROR on success |

### AdapterFun

```mach
pub def AdapterFun: fun(ptr, *std.sync.cancel.Scope, *Query, *std.allocator.Allocator, ResultLimits, *Resolution) Error
```

a resolver backend: context, the scope that bounds and cancels the lookup,
the query, the result's allocator, its limits and the result to fill. when
the scope ends, a backend returns within shared.POLL_MSEC with the scope's
reason (shared.ended) and holds nothing of the caller's afterwards: whatever
the system still does for the lookup is the backend's to own and free

