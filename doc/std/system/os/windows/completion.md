[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **completion**

# std.system.os.windows.completion

the native completion queue, an I/O completion port and the packets read from
it

Source: [`src/system/os/windows/completion.mach`](../../../../../src/system/os/windows/completion.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Functions | |
| :--- | :--- |
| [`io_queue_create`](#io_queue_create) | create an io completion port for queue |
| [`io_queue_attach`](#io_queue_attach) | every completion for resource reports source |
| [`io_queue_detach`](#io_queue_detach) | resource leaves the completion port it is attached to, so another queue can attach it |
| [`io_queue_poll`](#io_queue_poll) | context is the stable OVERLAPPED address, flags carries transferred bytes and source comes from the completion key |
| [`io_queue_wait`](#io_queue_wait) | take one completion and discard it |
| [`io_queue_wake`](#io_queue_wake) | wake a thread waiting on the queue |
| [`io_queue_restore`](#io_queue_restore) | move one dequeued packet to the tail without changing its portable status |
| [`io_queue_close`](#io_queue_close) | close a queue's port |
| [`io_queue_cancel`](#io_queue_cancel) | cancel one outstanding request on resource |

---

## Functions

### io_queue_create

```mach
pub fun io_queue_create(queue: *std.system.os.shared.IoQueue) i64
```

create an io completion port for queue

| Parameter | |
| :--- | :--- |
| `queue` | receives the queue |
| **returns** | 0, or a negative native code |

### io_queue_attach

```mach
pub fun io_queue_attach(queue: *std.system.os.shared.IoQueue, resource: usize, source: u16) i64
```

every completion for resource reports source

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `resource` | the socket or file |
| `source` | the id its completions carry |
| **returns** | 0, or a negative native code |

### io_queue_detach

```mach
pub fun io_queue_detach(queue: *std.system.os.shared.IoQueue, resource: usize) i64
```

resource leaves the completion port it is attached to, so another queue can
attach it. the resource must have no request outstanding. windows 8.1 and
later replace a handle's port this way

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `resource` | the socket or file |
| **returns** | 0, or a negative native code |

### io_queue_poll

```mach
pub fun io_queue_poll(queue: *std.system.os.shared.IoQueue, completions: *IoCompletion, capacity: usize, timeout_ms: i32) i64
```

context is the stable OVERLAPPED address, flags carries transferred bytes and
source comes from the completion key

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `completions` | receives the completions |
| `capacity` | records completions holds |
| `timeout_ms` | milliseconds to wait, -1 for no limit, below it is EINVAL |
| **returns** | completions filled, 0 on timeout, or a negative native code |

### io_queue_wait

```mach
pub fun io_queue_wait(queue: *std.system.os.shared.IoQueue, timeout_ms: i32) i64
```

take one completion and discard it

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `timeout_ms` | the wait in milliseconds, -1 for none |
| **returns** | 1 when a completion was taken, 0 on timeout, or a negative native code |

### io_queue_wake

```mach
pub fun io_queue_wake(queue: *std.system.os.shared.IoQueue) i64
```

wake a thread waiting on the queue

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| **returns** | 0, EINVAL for nil, EBADF for a closed queue, or a negative native code |

### io_queue_restore

```mach
pub fun io_queue_restore(queue: *std.system.os.shared.IoQueue, completion: IoCompletion) i64
```

move one dequeued packet to the tail without changing its portable status

the net.async backends no longer call this: their cancel is asynchronous, and
restoring foreign packets reorders them behind later ones. its presence is
not a recommendation to drain and restore a shared queue

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `completion` | the packet |
| **returns** | 0, or a negative native code |

### io_queue_close

```mach
pub fun io_queue_close(queue: *std.system.os.shared.IoQueue) i64
```

close a queue's port. a queue already closed is 0

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| **returns** | 0, EINVAL for nil, or a negative native code |

### io_queue_cancel

```mach
pub fun io_queue_cancel(resource: usize, overlapped: ptr) i64
```

cancel one outstanding request on resource. a request already finished is 0

| Parameter | |
| :--- | :--- |
| `resource` | the native socket |
| `overlapped` | the request's OVERLAPPED |
| **returns** | 0, or a negative native code |

