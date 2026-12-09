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
deadline all end

Source: [`src/net/resolve.mach`](../../../src/net/resolve.mach)

Uses types from [`std.allocator`](../allocator.md), [`std.chrono.time`](../chrono/time.md), [`std.io.runtime`](../io/runtime.md), [`std.net.resolve.types`](resolve/types.md), [`std.sync.cancel`](../sync/cancel.md), [`std.sync.condition`](../sync/condition.md), [`std.sync.mutex`](../sync/mutex.md), [`std.sync.worker_pool`](../sync/worker_pool.md).

| Type | | |
| :--- | :--- | :--- |
| [`Resolver`](#resolver) | `rec` | operation and completion storage is fixed after construction the worker pool and allocator must remain live and drain accepted tasks allocator callbacks must support concurrent calls from the pool's workers |

| Functions | |
| :--- | :--- |
| [`init_with_adapter`](#init_with_adapter) | initialize a resolver in place over caller-owned storage; a refused acquisition releases what was acquired and leaves the storage unowned |
| [`init`](#init) | initialize a resolver in place that resolves through the system backend |
| [`init_runtime_with_adapter`](#init_runtime_with_adapter) | initialize a resolver attached to an io runtime, with a caller's backend |
| [`init_runtime`](#init_runtime) | initialize a resolver attached to an io runtime that resolves through the system backend |
| [`submit`](#submit) | start a lookup on a resolver that is not attached to a runtime |
| [`submit_runtime`](#submit_runtime) | start a lookup on a runtime-attached resolver, completed through the runtime |
| [`cancel`](#cancel) | cancel a live operation |
| [`poll`](#poll) | take the completions ready now, without blocking |
| [`wait`](#wait) | block until a completion is ready or no operation is live, then take them |
| [`wait_until`](#wait_until) | wait, giving up at a deadline |
| [`close`](#close) | stop admitting submissions; CLOSED when the resolver is not open |
| [`resolution_dnit`](#resolution_dnit) | release a dequeued completion's storage; a refused release keeps the storage owned so the caller can retry |
| [`dnit`](#dnit) | release the resolver's storage: INVALID before close, and INVALID while operations, completions or waiters remain |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `MAX_HOST_LENGTH` | `usize` | `253` |  |
| `MAX_SERVICE_LENGTH` | `usize` | `31` |  |
| `OPEN` | `u8` | `0` |  |
| `CLOSING` | `u8` | `1` |  |
| `DESTROYED` | `u8` | `2` |  |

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
    # runtime-owned operations queued and not yet published, oldest first
    queued_head: u32;
    queued_tail: u32;
    # open addressed on the runtime token index, holding operation index + 1
    routes:         *u32;
    route_capacity: usize;
    head:           usize;
    tail:           usize;
    count:          usize;
    live:           usize;
    state:          u8;
    lock:           std.sync.mutex.Mutex;
    ready:          std.sync.condition.Condition;
}
```

operation and completion storage is fixed after construction
the worker pool and allocator must remain live and drain accepted tasks
allocator callbacks must support concurrent calls from the pool's workers

## Functions

### init_with_adapter

```mach
pub fun init_with_adapter(resolver: *Resolver, pool: *std.sync.worker_pool.Pool, owner: *std.allocator.Allocator,
    capacity: usize, result_limits: std.net.resolve.types.ResultLimits, adapter_context: ptr, adapter: std.net.resolve.types.AdapterFun) err[std.net.resolve.types.Error]
```

initialize a resolver in place over caller-owned storage; a refused
acquisition releases what was acquired and leaves the storage unowned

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
once. a numeric host with a numeric service completes without the pool. the
completion is collected with poll, wait or wait_until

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

| Parameter | |
| :--- | :--- |
| **returns** | whether this call changed the operation's reason (false when a deadline or an earlier cancellation already ended it); `invalid` for a nil resolver or an out-of-range token, `stale` for a token whose slot has been reused or released, `busy` for a runtime-owned operation, which the runtime's own cancellation reaches |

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

stop admitting submissions; CLOSED when the resolver is not open

### resolution_dnit

```mach
pub fun resolution_dnit(resolution: *std.net.resolve.types.Resolution) err[std.net.resolve.types.Error]
```

release a dequeued completion's storage; a refused release keeps the
storage owned so the caller can retry

### dnit

```mach
pub fun dnit(resolver: *Resolver) err[std.net.resolve.types.Error]
```

release the resolver's storage: INVALID before close, and INVALID while
operations, completions or waiters remain. a refused
release reports the runtime's or the allocator's failure after every
release has been attempted

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Family` | `def` | [`std.net.resolve.types.Family`](resolve/types.md#family) |  |
| `ANY_FAMILY` | `val` | [`std.net.resolve.types.ANY_FAMILY`](resolve/types.md#constants) |  |
| `IPV4_ONLY` | `val` | [`std.net.resolve.types.IPV4_ONLY`](resolve/types.md#constants) |  |
| `IPV6_ONLY` | `val` | [`std.net.resolve.types.IPV6_ONLY`](resolve/types.md#constants) |  |
| `SocketKind` | `def` | [`std.net.resolve.types.SocketKind`](resolve/types.md#socketkind) |  |
| `ANY_SOCKET` | `val` | [`std.net.resolve.types.ANY_SOCKET`](resolve/types.md#constants) |  |
| `STREAM_SOCKET` | `val` | [`std.net.resolve.types.STREAM_SOCKET`](resolve/types.md#constants) |  |
| `DATAGRAM_SOCKET` | `val` | [`std.net.resolve.types.DATAGRAM_SOCKET`](resolve/types.md#constants) |  |
| `CANONICAL_NAME` | `val` | [`std.net.resolve.types.CANONICAL_NAME`](resolve/types.md#constants) |  |
| `NUMERIC_HOST` | `val` | [`std.net.resolve.types.NUMERIC_HOST`](resolve/types.md#constants) |  |
| `NUMERIC_SERVICE` | `val` | [`std.net.resolve.types.NUMERIC_SERVICE`](resolve/types.md#constants) |  |
| `PASSIVE` | `val` | [`std.net.resolve.types.PASSIVE`](resolve/types.md#constants) |  |
| `ErrorKind` | `def` | [`std.net.resolve.types.ErrorKind`](resolve/types.md#errorkind) |  |
| `NO_ERROR` | `val` | [`std.net.resolve.types.NO_ERROR`](resolve/types.md#constants) |  |
| `INVALID` | `val` | [`std.net.resolve.types.INVALID`](resolve/types.md#constants) |  |
| `OVERLOADED` | `val` | [`std.net.resolve.types.OVERLOADED`](resolve/types.md#constants) |  |
| `CLOSED` | `val` | [`std.net.resolve.types.CLOSED`](resolve/types.md#constants) |  |
| `OUT_OF_MEMORY` | `val` | [`std.net.resolve.types.OUT_OF_MEMORY`](resolve/types.md#constants) |  |
| `NO_NAME` | `val` | [`std.net.resolve.types.NO_NAME`](resolve/types.md#constants) |  |
| `TEMPORARY` | `val` | [`std.net.resolve.types.TEMPORARY`](resolve/types.md#constants) |  |
| `MALFORMED` | `val` | [`std.net.resolve.types.MALFORMED`](resolve/types.md#constants) |  |
| `SYSTEM_FAILURE` | `val` | [`std.net.resolve.types.SYSTEM_FAILURE`](resolve/types.md#constants) |  |
| `CANCELLED` | `val` | [`std.net.resolve.types.CANCELLED`](resolve/types.md#constants) |  |
| `TIMED_OUT` | `val` | [`std.net.resolve.types.TIMED_OUT`](resolve/types.md#constants) |  |
| `Error` | `rec` | [`std.net.resolve.types.Error`](resolve/types.md#error) | a resolver failure |
| `Token` | `rec` | [`std.net.resolve.types.Token`](resolve/types.md#token) | names one submitted lookup |
| `Query` | `rec` | [`std.net.resolve.types.Query`](resolve/types.md#query) | what a lookup asks for |
| `ResultLimits` | `rec` | [`std.net.resolve.types.ResultLimits`](resolve/types.md#resultlimits) | caps on what one resolution may allocate |
| `Resolution` | `rec` | [`std.net.resolve.types.Resolution`](resolve/types.md#resolution) | result storage belongs to the caller after completion is dequeued |
| `Completion` | `rec` | [`std.net.resolve.types.Completion`](resolve/types.md#completion) | one finished lookup as the resolver delivers it |
| `AdapterFun` | `def` | [`std.net.resolve.types.AdapterFun`](resolve/types.md#adapterfun) | a resolver backend: context, the scope that bounds and cancels the lookup, the query, the result's allocator, its limits and the result to fill |

