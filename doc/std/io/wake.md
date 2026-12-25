[std](../README.md) / [io](README.md) / **wake**

# std.io.wake

waking the owners a thread runs

a thread that drives many owners, such as the connections of a server, runs
each one until it has to wait. an owner that waits on something other than its
own io leaves a Waker with what it waits for. waking it puts the owner's id on
the thread's Queue, and the thread takes the ids and runs the owners again.

a Queue belongs to one thread, which makes it, wakes on it and takes from it
without a lock. another thread reaches it only through `post`, which also ends
the wait of the runtime that the thread sleeps in.

a wake is a hint and never carries work. waking an owner that has nothing to do
or that is gone costs one wasted step, so an id has to be one the thread can
recognise as stale.

Source: [`src/io/wake.mach`](../../../src/io/wake.mach)

Uses types from [`std.allocator`](../allocator.md), [`std.collections.vector`](../collections/vector.md), [`std.io.error`](error.md), [`std.io.runtime`](runtime.md), [`std.sync.mutex`](../sync/mutex.md).

| Type | | |
| :--- | :--- | :--- |
| [`Queue`](#queue) | `rec` | the wakes one thread has yet to take |
| [`Wake`](#wake) | `rec` | one wake as the thread takes it |
| [`Waker`](#waker) | `rec` | names an owner to wake and the queue of the thread that runs it |
| [`Settle`](#settle) | `def` | runs on the queue's thread once it has received a post |
| [`Posted`](#posted) | `rec` | a wake another thread hands over |

| Functions | |
| :--- | :--- |
| [`init`](#init) | make a queue with nothing on it and no runtime |
| [`dnit`](#dnit) | release a queue |
| [`attach_runtime`](#attach_runtime) | name the runtime whose wait a post ends, which lets other threads post |
| [`detach_runtime`](#detach_runtime) | let go of the runtime |
| [`waker`](#waker-1) | a waker for an owner |
| [`for_call`](#for_call) | the same owner's waker for one call it serves, so the wake runs that call and none of its others |
| [`no_waker`](#no_waker) | a waker that wakes nobody |
| [`valid`](#valid) | whether a waker names somebody |
| [`wake`](#wake-1) | wake an owner, on its own thread |
| [`post`](#post) | wake an owner from any thread |
| [`receive`](#receive) | queue the wakes other threads posted and settle each, on the queue's thread |
| [`posted`](#posted-1) | whether another thread posted something that has not been received |
| [`pending`](#pending) | whether the thread has anything to take or to receive, so must not sleep |
| [`take`](#take) | take the oldest wakes |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `NO_CALL` | `u32` | `0xffffffff` | the call of a wake that is for its owner as a whole |

## Types

### Queue

```mach
pub rec Queue {
    wakes:       std.collections.vector.Vector[Wake];
    inbox_lock:  std.sync.mutex.Mutex;
    inbox_head:  *Posted;
    inbox_tail:  *Posted;
    inbox_count: i64;
    runtime:     *std.io.runtime.Runtime;
}
```

the wakes one thread has yet to take

it stays where it is from `init` to `dnit`, since wakers and posts point at it.

| Field | Type | |
| :--- | :--- | :--- |
| `wakes` | `std.collections.vector.Vector[Wake]` | the wakes in the order they were made, the queue's own storage |
| `inbox_lock` | `std.sync.mutex.Mutex` | held over the fields below |
| `inbox_head` | `*Posted` | the first node another thread posted, nil for none |
| `inbox_tail` | `*Posted` | the last one |
| `inbox_count` | `i64` | how many there are, also read without the lock |
| `runtime` | `*std.io.runtime.Runtime` | the runtime whose wait a post ends, nil while none is attached |

### Wake

```mach
pub rec Wake {
    owner: u64;
    call:  u32;
}
```

one wake as the thread takes it

| Field | Type | |
| :--- | :--- | :--- |
| `owner` | `u64` | the owner to run |
| `call` | `u32` | the owner's own index for the call it is for, or NO_CALL |

### Waker

```mach
pub rec Waker {
    queue: *Queue;
    owner: u64;
    call:  u32;
}
```

names an owner to wake and the queue of the thread that runs it

a plain value that owns nothing. a zeroed one wakes nobody.

| Field | Type | |
| :--- | :--- | :--- |
| `queue` | `*Queue` | the queue, nil for nobody |
| `owner` | `u64` | the owner's id |
| `call` | `u32` | the owner's own index for a call, or NO_CALL |

### Settle

```mach
pub def Settle: fun(ptr)
```

runs on the queue's thread once it has received a post

the node is no longer the queue's, so this may free it or post it again.

| Field | Type | |
| :--- | :--- | :--- |
| `context` |  | the node's context |

### Posted

```mach
pub rec Posted {
    next:    *Posted;
    waker:   Waker;
    settle:  Settle;
    context: ptr;
}
```

a wake another thread hands over

the caller provides it. from a `post` that succeeds until its settle runs it
belongs to the queue and stays where it is, unchanged.

| Field | Type | |
| :--- | :--- | :--- |
| `next` | `*Posted` | the queue's own link |
| `waker` | `Waker` | who to wake |
| `settle` | `Settle` | runs when it is received |
| `context` | `ptr` | handed to settle |

## Functions

### init

```mach
pub fun init(queue: *Queue, a: *std.allocator.Allocator)
```

make a queue with nothing on it and no runtime

| Parameter | |
| :--- | :--- |
| `queue` | the queue to make, not in use |
| `a` | where its storage comes from, which outlives it |

### dnit

```mach
pub fun dnit(queue: *Queue) err[std.allocator.Error]
```

release a queue

its runtime is detached first, so no post reaches it from then on. wakes that
were not taken are dropped. wakers that name it must not be used afterwards.

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| **returns** | nothing, INVALID while something posted has not been received, or the allocator's refusal. on either the queue is whole but detached, and this may be called again |

### attach_runtime

```mach
pub fun attach_runtime(queue: *Queue, runtime: *std.io.runtime.Runtime)
```

name the runtime whose wait a post ends, which lets other threads post

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `runtime` | the runtime its thread waits on, which outlives the attachment |

### detach_runtime

```mach
pub fun detach_runtime(queue: *Queue)
```

let go of the runtime. once this returns no post touches it, so it can be
released, and every further post is refused

| Parameter | |
| :--- | :--- |
| `queue` | the queue |

### waker

```mach
pub fun waker(queue: *Queue, owner: u64) Waker
```

a waker for an owner

| Parameter | |
| :--- | :--- |
| `queue` | the queue of the thread that runs it |
| `owner` | its id |
| **returns** | the waker |

### for_call

```mach
pub fun for_call(base: Waker, call: u32) Waker
```

the same owner's waker for one call it serves, so the wake runs that call and
none of its others

| Parameter | |
| :--- | :--- |
| `base` | the owner's waker |
| `call` | the owner's own index for the call |
| **returns** | the waker |

### no_waker

```mach
pub fun no_waker() Waker
```

a waker that wakes nobody

| Parameter | |
| :--- | :--- |
| **returns** | the waker |

### valid

```mach
pub fun valid(value: *Waker) bool
```

whether a waker names somebody

| Parameter | |
| :--- | :--- |
| `value` | the waker |
| **returns** | false for nil, a zeroed waker and `no_waker` |

### wake

```mach
pub fun wake(value: *Waker) err[std.allocator.Error]
```

wake an owner, on its own thread

| Parameter | |
| :--- | :--- |
| `value` | its waker |
| **returns** | nothing, INVALID for a waker that names nobody, or the allocator's refusal. on a refusal the owner is not run, so the caller has to end its wait another way |

### post

```mach
pub fun post(node: *Posted) err[std.io.error.Error]
```

wake an owner from any thread

| Parameter | |
| :--- | :--- |
| `node` | the wake, with its waker, settle and context filled in |
| **returns** | nothing, INVALID for a node without a waker or a settle and for a queue with no runtime, or the runtime's refusal. on any of them nothing was posted and the node is still the caller's |

### receive

```mach
pub fun receive(queue: *Queue) err[std.allocator.Error]
```

queue the wakes other threads posted and settle each, on the queue's thread

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| **returns** | nothing, or the allocator's refusal. the posts that no wake could be queued for are then still posted, and the next call goes on with them |

### posted

```mach
pub fun posted(queue: *Queue) bool
```

whether another thread posted something that has not been received

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| **returns** | true when `receive` has something to do |

### pending

```mach
pub fun pending(queue: *Queue) bool
```

whether the thread has anything to take or to receive, so must not sleep

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| **returns** | true when there is |

### take

```mach
pub fun take(queue: *Queue, output: *Wake, capacity: usize) usize
```

take the oldest wakes

what other threads posted is among them only once `receive` has run. a wake
made while the caller runs these waits for the next take.

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `output` | room for the wakes |
| `capacity` | how many it has room for |
| **returns** | how many were taken |

