[std](../../README.md) / [io](../README.md) / [file](README.md) / **adapter**

# std.io.file.adapter

bounded worker-backed file completion adapter

Source: [`src/io/file/adapter.mach`](../../../../src/io/file/adapter.mach)

Uses types from [`std.io.error`](../error.md), [`std.io.runtime`](../runtime.md), [`std.io.stream`](../stream.md), [`std.memory.secret`](../../memory/secret.md), [`std.sync.cancel`](../../sync/cancel.md), [`std.sync.mutex`](../../sync/mutex.md), [`std.sync.thread`](../../sync/thread.md), [`std.sync.worker_pool`](../../sync/worker_pool.md).

| Type | | |
| :--- | :--- | :--- |
| [`Request`](#request) | `rec` | one transfer in flight, a slot of the caller's storage |
| [`Adapter`](#adapter) | `rec` | positioned file transfers run by a pool of workers and completed on a runtime |

| Functions | |
| :--- | :--- |
| [`init`](#init) | initializes an adapter in place, registers it with the runtime and starts its workers |
| [`submit_read`](#submit_read) | read from a file at an offset on a worker |
| [`submit_write`](#submit_write) | write to a file at an offset on a worker |
| [`attach_secret_scratch`](#attach_secret_scratch) | lend welded scratch to the adapter for secret requests: one span of max_transfer bytes per request, the same geometry as the public scratch |
| [`submit_secret_read`](#submit_secret_read) | read from a file at an offset into welded storage |
| [`submit_secret_write`](#submit_secret_write) | write welded bytes to a file at an offset |
| [`shutdown_drain`](#shutdown_drain) | stops new submissions, lets queued and running requests finish and joins the workers |
| [`shutdown_abort`](#shutdown_abort) | stops new submissions, fails queued requests as CANCELLED and joins the workers |
| [`active`](#active) | the number of requests claimed and not yet retired |
| [`dnit`](#dnit) | retires the runtime source, destroys the pool and ends the secret scratch borrow |

---

## Types

### Request

```mach
pub rec Request {
    adapter:        *Adapter;
    state:          i64;
    kind:           std.io.runtime.Kind;
    file:           std.io.stream.File;
    length:         usize;
    offset:         u64;
    scratch:        *u8;
    token:          std.io.runtime.Token;
    secret:         bool;
    scratch_offset: usize;
    arrivals:       usize;
    borrow:         std.memory.secret.Borrow;
}
```

one transfer in flight, a slot of the caller's storage

a secret request names its scratch span and read destination by borrow
handle only: no welded pointer is stored here, so the request stays a `ptr`
context the worker pool and the runtime can carry. a secret request is
retired by the later of two arrivals, its resolution (PUBLISHED, not FREE)
and the runtime dequeuing its completion. the dequeue is when the delivered
prefix lands in the caller's welded storage, and the retire is when the
scratch span is wiped and the borrow ends

| Field | Type | |
| :--- | :--- | :--- |
| `adapter` | `*Adapter` | the adapter the slot belongs to |
| `state` | `i64` | a REQUEST_ value, atomic. every other field belongs to whoever the state names |
| `kind` | `std.io.runtime.Kind` | FILE_READ or FILE_WRITE |
| `file` | `std.io.stream.File` | the file, its handle borrowed |
| `length` | `usize` | the length asked for in bytes |
| `offset` | `u64` | the file offset the transfer starts at |
| `scratch` | `*u8` | the slot's span of public scratch |
| `token` | `std.io.runtime.Token` | the runtime operation the slot completes |
| `secret` | `bool` | whether the transfer goes through the secret scratch |
| `scratch_offset` | `usize` | where the slot's span starts, in either scratch |
| `arrivals` | `usize` | how many of a secret request's two ends have come |
| `borrow` | `std.memory.secret.Borrow` | the welded destination of a secret read longer than 0 |

### Adapter

```mach
pub rec Adapter {
    runtime:          *std.io.runtime.Runtime;
    source:           std.io.runtime.SourceToken;
    requests:         *Request;
    request_capacity: usize;
    scratch:          *u8;
    scratch_length:   usize;
    max_transfer:     usize;
    secret_scratch:   std.memory.secret.Borrow;
    secret_attached:  bool;
    tasks:            *std.sync.worker_pool.Task;
    abort_tasks:      *std.sync.worker_pool.Task;
    threads:          *std.sync.thread.Thread;
    workers:          *std.sync.worker_pool.Worker;
    worker_count:     usize;
    pool:             std.sync.worker_pool.Pool;
    next_request:     usize;
    active:           usize;
    state:            u8;
    initialized:      bool;
    lock:             std.sync.mutex.Mutex;
}
```

positioned file transfers run by a pool of workers and completed on a runtime

request, task, abort, worker, thread, and scratch storage are caller-owned.
the adapter is initialized in place by init: the runtime source and the
worker pool hold its address until dnit

| Field | Type | |
| :--- | :--- | :--- |
| `runtime` | `*std.io.runtime.Runtime` | the runtime completions are published to |
| `source` | `std.io.runtime.SourceToken` | the adapter's registration with it |
| `requests` | `*Request` | the request slots |
| `request_capacity` | `usize` | how many there are, the most requests in flight |
| `scratch` | `*u8` | the public staging storage, one span per request |
| `scratch_length` | `usize` | its size in bytes |
| `max_transfer` | `usize` | the largest single transfer, the size of a span |
| `secret_scratch` | `std.memory.secret.Borrow` | the borrowed welded staging storage, spanned the same way |
| `secret_attached` | `bool` | whether attach_secret_scratch lent it |
| `tasks` | `*std.sync.worker_pool.Task` | the pool's queue storage |
| `abort_tasks` | `*std.sync.worker_pool.Task` | where an abort receives the queued tasks |
| `threads` | `*std.sync.thread.Thread` | the pool's thread slots |
| `workers` | `*std.sync.worker_pool.Worker` | the pool's worker slots |
| `worker_count` | `usize` | how many workers there are |
| `pool` | `std.sync.worker_pool.Pool` | the worker pool |
| `next_request` | `usize` | the slot the next claim looks at first |
| `active` | `usize` | slots claimed and not yet given back |
| `state` | `u8` | an ADAPTER_ value, how far a shutdown or dnit has come |
| `initialized` | `bool` | true between init and dnit |
| `lock` | `std.sync.mutex.Mutex` | guards every field that changes after init and the slots' claims |

## Functions

### init

```mach
pub fun init(
    adapter: *Adapter,
    runtime: *std.io.runtime.Runtime,
    requests: *Request,
    request_capacity: usize,
    scratch: *u8,
    scratch_length: usize,
    max_transfer: usize,
    tasks: *std.sync.worker_pool.Task,
    abort_tasks: *std.sync.worker_pool.Task,
    threads: *std.sync.thread.Thread,
    workers: *std.sync.worker_pool.Worker,
    worker_count: usize,
) err[std.io.error.Error]
```

initializes an adapter in place, registers it with the runtime and starts its workers

| Parameter | |
| :--- | :--- |
| `adapter` | the adapter to initialize, address-bound until dnit |
| `runtime` | the runtime completions are published to |
| `requests` | request_capacity request slots |
| `request_capacity` | the most requests in flight at once |
| `scratch` | public staging storage, one max_transfer span per request |
| `scratch_length` | size of scratch in bytes, at least request_capacity * max_transfer |
| `max_transfer` | the largest single read or write in bytes |
| `tasks` | request_capacity task slots for the worker pool queue |
| `abort_tasks` | request_capacity task slots that receive queued work on abort |
| `threads` | worker_count thread slots |
| `workers` | worker_count worker slots |
| `worker_count` | the number of worker threads |
| **returns** | the failure. INVALID for a nil pointer, a zero count or a zero max_transfer, RESOURCE_EXHAUSTED when scratch is too small or its required size overflows, the runtime's registration failure, or WOULD_BLOCK when the pool refused to start |

### submit_read

```mach
pub fun submit_read(adapter: *Adapter, scope: *std.sync.cancel.Scope, file: *std.io.stream.File, buffer: *u8, length: usize, offset: u64, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

read from a file at an offset on a worker

| Parameter | |
| :--- | :--- |
| `adapter` | the adapter, open |
| `scope` | the cancellation scope, borrowed until the request retires |
| `file` | the open file, its handle borrowed until the request retires |
| `buffer` | receives the bytes, borrowed until the completion is dequeued |
| `length` | the most bytes to read, at most the adapter's max_transfer |
| `offset` | the file offset to read from |
| `context` | the caller's value, carried to the completion |
| **returns** | the operation's token, or the refusal. INVALID for a nil argument or a closed file, CLOSED once a shutdown began, RESOURCE_EXHAUSTED for a length above max_transfer or no free slot, or the runtime's own |

### submit_write

```mach
pub fun submit_write(adapter: *Adapter, scope: *std.sync.cancel.Scope, file: *std.io.stream.File, buffer: *u8, length: usize, offset: u64, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

write to a file at an offset on a worker

the bytes are copied into the adapter's scratch before this call succeeds

| Parameter | |
| :--- | :--- |
| `adapter` | the adapter, open |
| `scope` | the cancellation scope, borrowed until the request retires |
| `file` | the open file, its handle borrowed until the request retires |
| `buffer` | the bytes to write, not used after the return |
| `length` | how many there are, at most the adapter's max_transfer |
| `offset` | the file offset to write at |
| `context` | the caller's value, carried to the completion |
| **returns** | the operation's token, or the refusal, as submit_read's |

### attach_secret_scratch

```mach
pub fun attach_secret_scratch(adapter: *Adapter, scratch: *^u8, scratch_length: usize) err[std.io.error.Error]
```

lend welded scratch to the adapter for secret requests: one span of
max_transfer bytes per request, the same geometry as the public scratch.
the storage stays the caller's. the adapter wipes each span after its
request's terminal completion is dequeued, wipes the whole of it and ends
the borrow in dnit, and the caller releases it after that

| Parameter | |
| :--- | :--- |
| `adapter` | the adapter, open and with no secret scratch yet |
| `scratch` | the welded storage |
| `scratch_length` | its size in bytes, at least request_capacity * max_transfer |
| **returns** | the failure. INVALID for a nil argument, CLOSED unless the adapter is open, BUSY when scratch is already attached, RESOURCE_EXHAUSTED when it is too small, or the borrow's own |

### submit_secret_read

```mach
pub fun submit_secret_read(adapter: *Adapter, scope: *std.sync.cancel.Scope, file: *std.io.stream.File, buffer: *^u8, length: usize, offset: u64, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

read from a file at an offset into welded storage

the welded destination is borrowed until the completion is dequeued, and is
written exactly then with exactly the delivered prefix. on any error or
cancellation it is unchanged

| Parameter | |
| :--- | :--- |
| `adapter` | the adapter, open |
| `scope` | the cancellation scope, borrowed until the request retires |
| `file` | the open file, its handle borrowed until the request retires |
| `buffer` | the welded destination |
| `length` | the most bytes to read, at most the adapter's max_transfer |
| `offset` | the file offset to read from |
| `context` | the caller's value, carried to the completion |
| **returns** | the operation's token, or the refusal. submit_read's, or UNSUPPORTED with no secret scratch attached, or the failure to borrow buffer |

### submit_secret_write

```mach
pub fun submit_secret_write(adapter: *Adapter, scope: *std.sync.cancel.Scope, file: *std.io.stream.File, buffer: *^u8, length: usize, offset: u64, context: usize) res[std.io.runtime.Token, std.io.error.Error]
```

write welded bytes to a file at an offset

they are copied into the attached secret scratch before this call
succeeds. the caller's storage is not borrowed past the return

| Parameter | |
| :--- | :--- |
| `adapter` | the adapter, open |
| `scope` | the cancellation scope, borrowed until the request retires |
| `file` | the open file, its handle borrowed until the request retires |
| `buffer` | the welded bytes to write |
| `length` | how many there are, at most the adapter's max_transfer |
| `offset` | the file offset to write at |
| `context` | the caller's value, carried to the completion |
| **returns** | the operation's token, or the refusal. submit_read's, or UNSUPPORTED with no secret scratch attached |

### shutdown_drain

```mach
pub fun shutdown_drain(adapter: *Adapter) res[bool, std.io.error.Error]
```

stops new submissions, lets queued and running requests finish and joins the workers

| Parameter | |
| :--- | :--- |
| `adapter` | the adapter to drain |
| **returns** | true when this call drained it, false when it was already joined. INVALID for a nil or uninitialized adapter, BUSY while another shutdown is under way or after dnit began, IO when the pool fails to close or join |

### shutdown_abort

```mach
pub fun shutdown_abort(adapter: *Adapter) res[usize, std.io.error.Error]
```

stops new submissions, fails queued requests as CANCELLED and joins the workers

requests already running finish normally

| Parameter | |
| :--- | :--- |
| `adapter` | the adapter to abort |
| **returns** | the number of queued requests failed, or the failure. INVALID for a nil or uninitialized adapter, BUSY unless the adapter is open, IO when the pool fails to close or join |

### active

```mach
pub fun active(adapter: *Adapter) usize
```

the number of requests claimed and not yet retired

| Parameter | |
| :--- | :--- |
| `adapter` | the adapter to inspect |
| **returns** | the count, 0 for a nil or uninitialized adapter |

### dnit

```mach
pub fun dnit(adapter: *Adapter) err[std.io.error.Error]
```

retires the runtime source, destroys the pool and ends the secret scratch borrow

the adapter must be joined by a shutdown with no request outstanding. a call
that fails part-way may be repeated and resumes where it stopped

| Parameter | |
| :--- | :--- |
| `adapter` | the adapter to tear down |
| **returns** | the failure. INVALID for a nil or uninitialized adapter, BUSY before the join or while requests are outstanding, the runtime's retire or release failure, or IO when the pool cannot be destroyed |

