[std](../README.md) / [net](README.md) / **resolve**

# std.net.resolve

bounded asynchronous system name resolution

every lookup runs under a cancellation scope and keeps one contract on every
platform: when the scope ends, the lookup returns within shared.POLL_MSEC
(10 ms) with the scope's reason, and holds nothing of the caller's
afterwards. what the system is still doing for it is the backend's business
and never reaches the caller. linux asks its nameservers itself and bounds
every wait by the poll, the TCP retry's connect included. windows runs
GetAddrInfoExW asynchronously into a request the library owns and asks
GetAddrInfoExCancel to end it. darwin runs getaddrinfo, which nothing can
interrupt, on a helper thread that owns the request and frees it when the
system lets it finish. an operation here hands its backend a scope of its
own, which the caller's scope, a token cancellation, the runtime and the
deadline all end.

nothing that ends a lookup waits for the backend. a lookup no worker has
started is taken back from the pool and completes at once, on the thread that
ended it, and one whose deadline passes there is ended by whoever polls or
waits for it. a started lookup's completion is queued by the last of those
still using the operation, so no hook and no holder of the resolver's lock
waits for another

Source: [`src/net/resolve.mach`](../../../src/net/resolve.mach)

Uses types from [`std.allocator`](../allocator.md), [`std.chrono.time`](../chrono/time.md), [`std.io.runtime`](../io/runtime.md), [`std.net.resolve.types`](resolve/types.md), [`std.sync.cancel`](../sync/cancel.md), [`std.sync.condition`](../sync/condition.md), [`std.sync.mutex`](../sync/mutex.md), [`std.sync.worker_pool`](../sync/worker_pool.md).

| Type | | |
| :--- | :--- | :--- |
| [`Resolver`](#resolver) | `rec` | a bounded set of lookups run on a worker pool |

| Functions | |
| :--- | :--- |
| [`init_with_adapter`](#init_with_adapter) | initialize a resolver in place with a caller's backend |
| [`init`](#init) | initialize a resolver in place that resolves through the system backend |
| [`init_runtime_with_adapter`](#init_runtime_with_adapter) | initialize a resolver attached to an io runtime, with a caller's backend |
| [`init_runtime`](#init_runtime) | initialize a resolver attached to an io runtime that resolves through the system backend |
| [`submit`](#submit) | start a lookup on a resolver that is not attached to a runtime |
| [`submit_runtime`](#submit_runtime) | start a lookup on a runtime-attached resolver, completed through the runtime |
| [`cancel`](#cancel) | cancel a live operation |
| [`poll`](#poll) | take the completions ready now, without blocking |
| [`wait`](#wait) | block until a completion is ready or no operation is live, then take them |
| [`wait_until`](#wait_until) | wait, giving up at a deadline |
| [`close`](#close) | stop admitting submissions, while live operations run on |
| [`resolution_dnit`](#resolution_dnit) | release a dequeued completion's storage |
| [`dnit`](#dnit) | release a closed resolver's storage |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `MAX_HOST_LENGTH` | `usize` | `253` | the longest host a query may carry, its terminator not counted |
| `MAX_SERVICE_LENGTH` | `usize` | `31` | the longest service a query may carry, its terminator not counted |
| `OPEN` | `u8` | `0` | a resolver's state while it accepts lookups |
| `CLOSING` | `u8` | `1` | a resolver's state after close, until dnit |
| `DESTROYED` | `u8` | `2` | a resolver's state once dnit released its storage |

## Types

### Resolver

```mach
pub rec Resolver {
    pool:               *std.sync.worker_pool.Pool;
    allocator:          *std.allocator.Allocator;
    fn_adapter:         std.net.resolve.types.AdapterFun;
    adapter_context:    ptr;
    result_limits:      std.net.resolve.types.ResultLimits;
    runtime:            *std.io.runtime.Runtime;
    runtime_source:     std.io.runtime.SourceToken;
    runtime_registered: bool;
    operations:         *Operation;
    completions:        *std.net.resolve.types.Completion;
    capacity:           usize;
    free_head:          u32;
    free_tail:          u32;
    queued_head:        u32;
    queued_tail:        u32;
    waiting_head:       u32;
    waiting_tail:       u32;
    expiry:             opt[std.chrono.time.Instant];
    routes:             *u32;
    route_capacity:     usize;
    head:               usize;
    tail:               usize;
    count:              usize;
    live:               usize;
    state:              u8;
    lock:               std.sync.mutex.Mutex;
    ready:              std.sync.condition.Condition;
}
```

a bounded set of lookups run on a worker pool

operation and completion storage is fixed after construction. the worker pool
and allocator must remain live and drain accepted tasks, and the allocator's
callbacks must support concurrent calls from the pool's workers. the fields
are internal

| Field | Type | |
| :--- | :--- | :--- |
| `pool` | `*std.sync.worker_pool.Pool` | the pool lookups run on |
| `allocator` | `*std.allocator.Allocator` | owns the resolver's storage and every result |
| `fn_adapter` | `std.net.resolve.types.AdapterFun` | the backend |
| `adapter_context` | `ptr` | the context the backend is called with |
| `result_limits` | `std.net.resolve.types.ResultLimits` | the bounds of each resolution |
| `runtime` | `*std.io.runtime.Runtime` | the attached io runtime, or nil |
| `runtime_source` | `std.io.runtime.SourceToken` | the resolver's source there |
| `runtime_registered` | `bool` | whether runtime_source is registered |
| `operations` | `*Operation` | capacity operation slots |
| `completions` | `*std.net.resolve.types.Completion` | a ring of capacity completions |
| `capacity` | `usize` | how many operations may be live |
| `free_head` | `u32` | first free slot |
| `free_tail` | `u32` | last free slot |
| `queued_head` | `u32` | oldest runtime-owned operation done and not yet published |
| `queued_tail` | `u32` | newest one |
| `waiting_head` | `u32` | oldest operation with a deadline in the pool's queue |
| `waiting_tail` | `u32` | newest one |
| `expiry` | `opt[std.chrono.time.Instant]` | no waiting operation's deadline is earlier, none without one |
| `routes` | `*u32` | operation index + 1 by runtime token, open addressed |
| `route_capacity` | `usize` | slots in routes, a power of two |
| `head` | `usize` | oldest completion in the ring |
| `tail` | `usize` | where the next completion goes |
| `count` | `usize` | completions in the ring |
| `live` | `usize` | operations claimed and not yet released |
| `state` | `u8` | OPEN, CLOSING or DESTROYED |
| `lock` | `std.sync.mutex.Mutex` | guards every field above and the operations |
| `ready` | `std.sync.condition.Condition` | signalled when a completion is queued, when expiry moves earlier, when no operation is live and on close |

## Functions

### init_with_adapter

```mach
pub fun init_with_adapter(resolver: *Resolver, pool: *std.sync.worker_pool.Pool, owner: *std.allocator.Allocator,
    capacity: usize, result_limits: std.net.resolve.types.ResultLimits, adapter_context: ptr, adapter: std.net.resolve.types.AdapterFun) err[std.net.resolve.types.Error]
```

initialize a resolver in place with a caller's backend

a refusal releases what was acquired and leaves the storage unowned

| Parameter | |
| :--- | :--- |
| `resolver` | the storage to initialize, released with close then dnit |
| `pool` | the worker pool lookups run on, accepting work |
| `owner` | the allocator of the resolver's storage and every result |
| `capacity` | how many operations may be live or queued at once |
| `result_limits` | the bounds of each resolution |
| `adapter_context` | the context the adapter is called with |
| `adapter` | the backend that resolves each query |
| **returns** | ok, or INVALID for a nil argument or adapter, a capacity of zero or of 0xffffffff and above, zero limits or an invalid pool, CLOSED for a pool that no longer accepts work, OUT_OF_MEMORY when the storage cannot be allocated |

### init

```mach
pub fun init(resolver: *Resolver, pool: *std.sync.worker_pool.Pool, owner: *std.allocator.Allocator,
    capacity: usize, result_limits: std.net.resolve.types.ResultLimits) err[std.net.resolve.types.Error]
```

initialize a resolver in place that resolves through the system backend

| Parameter | |
| :--- | :--- |
| `resolver` | the storage to initialize, released with close then dnit |
| `pool` | the worker pool lookups run on, accepting work |
| `owner` | the allocator of the resolver's storage and every result |
| `capacity` | how many operations may be live or queued at once |
| `result_limits` | the bounds of each resolution |
| **returns** | ok, or INVALID for a nil argument, a capacity of zero or of 0xffffffff and above, zero limits or an invalid pool, CLOSED for a pool that no longer accepts work, OUT_OF_MEMORY when the storage cannot be allocated |

### init_runtime_with_adapter

```mach
pub fun init_runtime_with_adapter(resolver: *Resolver, runtime: *std.io.runtime.Runtime,
    pool: *std.sync.worker_pool.Pool, owner: *std.allocator.Allocator, capacity: usize,
    result_limits: std.net.resolve.types.ResultLimits, adapter_context: ptr, adapter: std.net.resolve.types.AdapterFun) err[std.net.resolve.types.Error]
```

initialize a resolver attached to an io runtime, with a caller's backend

lookups are submitted with submit_runtime and complete through the runtime

| Parameter | |
| :--- | :--- |
| `resolver` | the storage to initialize, released with close then dnit |
| `runtime` | the runtime the resolver registers with as a source |
| `pool` | the worker pool lookups run on |
| `owner` | the allocator of the resolver's storage and every result |
| `capacity` | how many operations may be live or queued at once |
| `result_limits` | the bounds of each resolution |
| `adapter_context` | the context the adapter is called with |
| `adapter` | the backend that resolves each query |
| **returns** | ok, or the failure as init_with_adapter reports it, INVALID for a nil runtime, or the runtime's refusal to register, after which nothing is left allocated |

### init_runtime

```mach
pub fun init_runtime(resolver: *Resolver, runtime: *std.io.runtime.Runtime,
    pool: *std.sync.worker_pool.Pool, owner: *std.allocator.Allocator, capacity: usize,
    result_limits: std.net.resolve.types.ResultLimits) err[std.net.resolve.types.Error]
```

initialize a resolver attached to an io runtime that resolves through the system backend

| Parameter | |
| :--- | :--- |
| `resolver` | the storage to initialize, released with close then dnit |
| `runtime` | the runtime the resolver registers with as a source |
| `pool` | the worker pool lookups run on |
| `owner` | the allocator of the resolver's storage and every result |
| `capacity` | how many operations may be live or queued at once |
| `result_limits` | the bounds of each resolution |
| **returns** | ok, or the failure as init_runtime_with_adapter reports it |

### submit

```mach
pub fun submit(resolver: *Resolver, scope: *std.sync.cancel.Scope, query: *std.net.resolve.types.Query, context: usize) res[std.net.resolve.types.Token, std.net.resolve.types.Error]
```

start a lookup on a resolver that is not attached to a runtime

the query's host and service are copied, so the caller's strings may go at
once. a query that needs no lookup, its host being an address or absent and
its service numeric, completes without the pool. the completion is collected
with poll, wait or wait_until

| Parameter | |
| :--- | :--- |
| `resolver` | the resolver, made with init or init_with_adapter |
| `scope` | bounds and cancels the lookup |
| `query` | what to resolve |
| `context` | a value the completion carries back |
| **returns** | the operation's token, or INVALID for a nil argument, an invalid query or a runtime-attached resolver, SYSTEM_FAILURE when the clock cannot be read, the scope's reason when it has already ended, CLOSED when the resolver is not open, OVERLOADED when every operation is live, or the pool's refusal |

### submit_runtime

```mach
pub fun submit_runtime(resolver: *Resolver, scope: *std.sync.cancel.Scope,
    query: *std.net.resolve.types.Query, context: usize) res[std.io.runtime.Token, std.net.resolve.types.Error]
```

start a lookup on a runtime-attached resolver, completed through the runtime

| Parameter | |
| :--- | :--- |
| `resolver` | the resolver, made with init_runtime or init_runtime_with_adapter |
| `scope` | bounds and cancels the lookup, enforced by the runtime |
| `query` | what to resolve |
| `context` | a value the completion carries back |
| **returns** | the runtime token of the operation, or INVALID for a nil argument, an invalid query or a resolver with no runtime, CLOSED when the resolver is not open, OVERLOADED when every operation is live, or the runtime's refusal |

### cancel

```mach
pub fun cancel(resolver: *Resolver, token: std.net.resolve.types.Token) res[bool, StateError]
```

cancel a live operation

a lookup no worker has started completes before this returns. a running one
completes when its backend sees the cancellation. neither is waited for

| Parameter | |
| :--- | :--- |
| `resolver` | the resolver |
| `token` | the operation, as submit returned it |
| **returns** | whether this call changed the operation's reason, false when a deadline or an earlier cancellation already ended it, `invalid` for a nil resolver or an out-of-range token, `stale` for a token whose completion is queued or whose slot has been reused or released, `busy` for a runtime-owned operation, which the runtime's own cancellation reaches |

### poll

```mach
pub fun poll(resolver: *Resolver, output: *std.net.resolve.types.Completion, capacity: usize) usize
```

take the completions ready now, without blocking

| Parameter | |
| :--- | :--- |
| `resolver` | the resolver |
| `output` | room for capacity completions, each resolution then owned by the caller and released with resolution_dnit |
| `capacity` | how many completions output holds |
| **returns** | the completions written, 0 for a nil argument or a zero capacity |

### wait

```mach
pub fun wait(resolver: *Resolver, output: *std.net.resolve.types.Completion, capacity: usize) usize
```

block until a completion is ready or no operation is live, then take them

a runtime-attached resolver does not block here and polls instead

| Parameter | |
| :--- | :--- |
| `resolver` | the resolver |
| `output` | room for capacity completions, each resolution then owned by the caller and released with resolution_dnit |
| `capacity` | how many completions output holds |
| **returns** | the completions written, 0 when none is live or for a nil argument or a zero capacity |

### wait_until

```mach
pub fun wait_until(resolver: *Resolver, output: *std.net.resolve.types.Completion, capacity: usize, deadline: std.chrono.time.Instant) usize
```

wait, giving up at a deadline

| Parameter | |
| :--- | :--- |
| `resolver` | the resolver |
| `output` | room for capacity completions, each resolution then owned by the caller and released with resolution_dnit |
| `capacity` | how many completions output holds |
| `deadline` | when to stop waiting |
| **returns** | the completions written, 0 when the deadline passed first, none is live, or for a nil argument or a zero capacity |

### close

```mach
pub fun close(resolver: *Resolver) err[std.net.resolve.types.Error]
```

stop admitting submissions, while live operations run on

| Parameter | |
| :--- | :--- |
| `resolver` | the resolver |
| **returns** | ok, INVALID for nil, or CLOSED when the resolver is not open |

### resolution_dnit

```mach
pub fun resolution_dnit(resolution: *std.net.resolve.types.Resolution) err[std.net.resolve.types.Error]
```

release a dequeued completion's storage

| Parameter | |
| :--- | :--- |
| `resolution` | the resolution |
| **returns** | ok, or the allocator's refusal, which keeps the storage owned so the caller can retry |

### dnit

```mach
pub fun dnit(resolver: *Resolver) err[std.net.resolve.types.Error]
```

release a closed resolver's storage

| Parameter | |
| :--- | :--- |
| `resolver` | the resolver, closed and drained |
| **returns** | ok, or INVALID for nil, before close, or while operations, completions or waiters remain. the runtime's or the allocator's refusal comes back after every release has been attempted |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Family` | `def` | [`std.net.resolve.types.Family`](resolve/types.md#family) | which address families a lookup wants |
| `ANY_FAMILY` | `val` | [`std.net.resolve.types.ANY_FAMILY`](resolve/types.md#constants) | IPv4 and IPv6 addresses |
| `IPV4_ONLY` | `val` | [`std.net.resolve.types.IPV4_ONLY`](resolve/types.md#constants) | IPv4 addresses alone |
| `IPV6_ONLY` | `val` | [`std.net.resolve.types.IPV6_ONLY`](resolve/types.md#constants) | IPv6 addresses alone |
| `SocketKind` | `def` | [`std.net.resolve.types.SocketKind`](resolve/types.md#socketkind) | which socket kind a service is looked up for |
| `ANY_SOCKET` | `val` | [`std.net.resolve.types.ANY_SOCKET`](resolve/types.md#constants) | a service of either kind |
| `STREAM_SOCKET` | `val` | [`std.net.resolve.types.STREAM_SOCKET`](resolve/types.md#constants) | a TCP service |
| `DATAGRAM_SOCKET` | `val` | [`std.net.resolve.types.DATAGRAM_SOCKET`](resolve/types.md#constants) | a UDP service |
| `CANONICAL_NAME` | `val` | [`std.net.resolve.types.CANONICAL_NAME`](resolve/types.md#constants) | query flag: report the host's canonical name |
| `NUMERIC_HOST` | `val` | [`std.net.resolve.types.NUMERIC_HOST`](resolve/types.md#constants) | query flag: the host is an address, or absent in a passive query, and no name is looked up |
| `NUMERIC_SERVICE` | `val` | [`std.net.resolve.types.NUMERIC_SERVICE`](resolve/types.md#constants) | query flag: the service is a decimal port, and no service is looked up |
| `PASSIVE` | `val` | [`std.net.resolve.types.PASSIVE`](resolve/types.md#constants) | query flag: the addresses are for binding, so a nil host means the unspecified ones |
| `ErrorKind` | `def` | [`std.net.resolve.types.ErrorKind`](resolve/types.md#errorkind) | what kind of failure a lookup ended with |
| `NO_ERROR` | `val` | [`std.net.resolve.types.NO_ERROR`](resolve/types.md#constants) | the lookup succeeded |
| `INVALID` | `val` | [`std.net.resolve.types.INVALID`](resolve/types.md#constants) | a refused argument, query or scope |
| `OVERLOADED` | `val` | [`std.net.resolve.types.OVERLOADED`](resolve/types.md#constants) | no room: every operation is live, the pool is full, or the result is past its limits |
| `CLOSED` | `val` | [`std.net.resolve.types.CLOSED`](resolve/types.md#constants) | the resolver, its pool or its runtime no longer accepts lookups |
| `OUT_OF_MEMORY` | `val` | [`std.net.resolve.types.OUT_OF_MEMORY`](resolve/types.md#constants) | an allocation was refused |
| `NO_NAME` | `val` | [`std.net.resolve.types.NO_NAME`](resolve/types.md#constants) | the host or service does not exist, or has no address of the families wanted |
| `TEMPORARY` | `val` | [`std.net.resolve.types.TEMPORARY`](resolve/types.md#constants) | a nameserver did not answer |
| `MALFORMED` | `val` | [`std.net.resolve.types.MALFORMED`](resolve/types.md#constants) | the backend delivered a result that is not a valid resolution |
| `SYSTEM_FAILURE` | `val` | [`std.net.resolve.types.SYSTEM_FAILURE`](resolve/types.md#constants) | the system refused, native_code saying how |
| `CANCELLED` | `val` | [`std.net.resolve.types.CANCELLED`](resolve/types.md#constants) | the scope or the token was cancelled |
| `TIMED_OUT` | `val` | [`std.net.resolve.types.TIMED_OUT`](resolve/types.md#constants) | the scope's deadline passed |
| `Error` | `rec` | [`std.net.resolve.types.Error`](resolve/types.md#error) | a resolver failure |
| `Token` | `rec` | [`std.net.resolve.types.Token`](resolve/types.md#token) | names one submitted lookup |
| `Query` | `rec` | [`std.net.resolve.types.Query`](resolve/types.md#query) | what a lookup asks for |
| `ResultLimits` | `rec` | [`std.net.resolve.types.ResultLimits`](resolve/types.md#resultlimits) | caps on what one resolution may allocate |
| `Resolution` | `rec` | [`std.net.resolve.types.Resolution`](resolve/types.md#resolution) | one lookup's result, owned by the caller once its completion is dequeued |
| `Completion` | `rec` | [`std.net.resolve.types.Completion`](resolve/types.md#completion) | one finished lookup as the resolver delivers it |
| `AdapterFun` | `def` | [`std.net.resolve.types.AdapterFun`](resolve/types.md#adapterfun) | a resolver backend: context, the scope that bounds and cancels the lookup, the query, the result's allocator, its limits and the result to fill |

