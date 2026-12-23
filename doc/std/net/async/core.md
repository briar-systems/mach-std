[std](../../README.md) / [net](../README.md) / [async](README.md) / **core**

# std.net.async.core

the driver core under std.net.async and std.net.async.local

a driver is one source of an io runtime over one native backend. the core
holds what every driver needs whatever it moves: the runtime source, one slot
for each runtime operation the driver has in flight, and the paths an
operation takes through them (claim, publish, cancel, resolve, release). the
driver keeps the resources its operations act on and supplies Hooks where its
protocol decides

a driver's record starts with its Core, and its slot record with a Slot. the
lock guards both, the backend and the driver's own tables, and a function
named _locked is called with it held

Source: [`src/net/async/core.mach`](../../../../src/net/async/core.mach)

Uses types from [`std.allocator`](../../allocator.md), [`std.io.error`](../../io/error.md), [`std.io.runtime`](../../io/runtime.md), [`std.memory.table`](../../memory/table.md), [`std.net.async.types`](types.md), [`std.sync.cancel`](../../sync/cancel.md), [`std.sync.mutex`](../../sync/mutex.md), [`std.system.os`](../../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`Slot`](#slot) | `rec` | the core's part of one operation's slot, at the index of its runtime token |
| [`Hooks`](#hooks) | `rec` | what a driver's protocol decides |
| [`Core`](#core) | `rec` |  |
| [`Claim`](#claim) | `rec` | an operation the runtime took |

| Functions | |
| :--- | :--- |
| [`aliases`](#aliases) | whether a byte range overlaps the core, its backend or its runtime |
| [`invalid`](#invalid) | an INVALID refusal |
| [`exhausted`](#exhausted) | a RESOURCE_EXHAUSTED refusal |
| [`operation_for_kind`](#operation_for_kind) | the operation an error names for a kind |
| [`token_context`](#token_context) | the context the backend carries for an operation: the generation above the index plus one, so never 0 |
| [`slot_take`](#slot_take) | the slot of a token the runtime just routed to this driver, now active, or nil when the table cannot grow to it |
| [`slot_release`](#slot_release) | free a released token's slot, and what a peak grew once the slots in it are free |
| [`slot_for`](#slot_for) | the active slot of a token the runtime routed here |
| [`slot_next`](#slot_next) | walk the active slots, the operations whose completions wait has not returned |
| [`claim_locked`](#claim_locked) | submit an operation to the runtime and take its slot |
| [`publish_submission_locked`](#publish_submission_locked) | record what the backend made of a submission, or fail the operation with its refusal |
| [`release_locked`](#release_locked) | settle what an operation held and free its slot |
| [`init`](#init) | register a driver with a runtime and start its backend |
| [`awaiting_cancellations`](#awaiting_cancellations) | operations cancelled on this driver whose native request has not yet reported back |
| [`wait`](#wait) | wait for completions of the driver's runtime |
| [`dnit`](#dnit) | tear down an idle driver: retire its runtime source, close what it holds, destroy its backend and free the tables |

---

## Types

### Slot

```mach
pub rec Slot {
    state:         u8;
    generation:    u32;
    next:          u32;
    previous:      u32;
    native_active: bool;
    native:        std.net.async.types.Token;
    kind:          std.io.runtime.Kind;
    resource:      usize;
}
```

the core's part of one operation's slot, at the index of its runtime token

| Field | Type | |
| :--- | :--- | :--- |
| `state` | `u8` | free or active |
| `generation` | `u32` | the runtime token's generation |
| `next` | `u32` | the next active slot's index |
| `previous` | `u32` | the previous active slot's index |
| `native_active` | `bool` | the backend still holds the operation |
| `native` | `std.net.async.types.Token` | the backend's token for it |
| `kind` | `std.io.runtime.Kind` | the operation kind |
| `resource` | `usize` | the native handle it acts on |

### Hooks

```mach
pub rec Hooks {
    start:   fun(*native.Backend, *std.system.os.IoQueue, *std.allocator.Allocator, usize, u16) i64;
    finish:  fun(ptr, std.io.runtime.Token, *Slot, *std.net.async.types.NativeCompletion);
    release: fun(ptr, *Slot, *std.io.runtime.Completion);
    close:   fun(ptr) i64;
    free:    fun(ptr) err[std.allocator.Error];
}
```

what a driver's protocol decides. every hook takes the driver, and all but
start run under the core's lock

| Field | Type | |
| :--- | :--- | :--- |
| `start` | `fun(*native.Backend, *std.system.os.IoQueue, *std.allocator.Allocator, usize, u16) i64` | set the backend up for the protocol, from the queue, the allocator, the records each table starts with and the runtime's source id. 0, or a negative native code |
| `finish` | `fun(ptr, std.io.runtime.Token, *Slot, *std.net.async.types.NativeCompletion)` | complete an operation that succeeded and is not an accept |
| `release` | `fun(ptr, *Slot, *std.io.runtime.Completion)` | settle what the operation held for the completion the caller takes, which it may rewrite. the slot is freed after it |
| `close` | `fun(ptr) i64` | close what the driver still holds, before the backend goes, and return the first native refusal or 0. it runs again when a refused teardown is retried. nil for a driver that holds nothing |
| `free` | `fun(ptr) err[std.allocator.Error]` | give the driver's own tables back. nil for a driver without any |

### Core

```mach
pub rec Core {
    runtime:           *std.io.runtime.Runtime;
    source:            std.io.runtime.SourceToken;
    backend:           native.Backend;
    slots:             std.memory.table.Table;
    slot_live:         [table.DIRECTORY]usize;
    active:            u32;
    backend_destroyed: bool;
    teardown:          i64;
    lock:              std.sync.mutex.Mutex;
    driver:            ptr;
    hooks:             Hooks;
}
```

| Field | Type | |
| :--- | :--- | :--- |
| `runtime` | `*std.io.runtime.Runtime` | the runtime it is registered with, borrowed. nil before init and after dnit |
| `source` | `std.io.runtime.SourceToken` | its registration there |
| `backend` | `native.Backend` | the native backend |
| `slots` | `std.memory.table.Table` | the operations' slots. the runtime's generations tell every token apart, so a slot needs no floor of its own |
| `slot_live` | `[table.DIRECTORY]usize` | active slots per chunk of the slot table |
| `active` | `u32` | the first active slot's index |
| `backend_destroyed` | `bool` | dnit has already released the backend |
| `teardown` | `i64` | the first native refusal dnit met |
| `lock` | `std.sync.mutex.Mutex` | guards the core, the backend and the driver's tables |
| `driver` | `ptr` | the driver, as its hooks take it |
| `hooks` | `Hooks` | the driver's protocol |

### Claim

```mach
pub rec Claim {
    token: std.io.runtime.Token;
    slot:  *Slot;
}
```

an operation the runtime took

| Field | Type | |
| :--- | :--- | :--- |
| `token` | `std.io.runtime.Token` | the operation's token |
| `slot` | `*Slot` | its slot, or nil when none could be made and the operation has already been failed |

## Functions

### aliases

```mach
pub fun aliases(core: *Core, data: *u8, len: usize) bool
```

whether a byte range overlaps the core, its backend or its runtime. the
contract is std.io.runtime.aliases's

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `data` | start of the range |
| `len` | bytes in the range |
| **returns** | true on overlap |

### invalid

```mach
pub fun invalid(operation: std.io.error.Operation) std.io.error.Error
```

an INVALID refusal

| Parameter | |
| :--- | :--- |
| `operation` | the operation refused |
| **returns** | the error |

### exhausted

```mach
pub fun exhausted(operation: std.io.error.Operation) std.io.error.Error
```

a RESOURCE_EXHAUSTED refusal

| Parameter | |
| :--- | :--- |
| `operation` | the operation refused |
| **returns** | the error |

### operation_for_kind

```mach
pub fun operation_for_kind(kind: std.io.runtime.Kind) std.io.error.Operation
```

the operation an error names for a kind

| Parameter | |
| :--- | :--- |
| `kind` | the operation kind |
| **returns** | its io_error operation, OP_UNKNOWN for a kind no driver submits |

### token_context

```mach
pub fun token_context(token: std.io.runtime.Token) u64
```

the context the backend carries for an operation: the generation above the
index plus one, so never 0

| Parameter | |
| :--- | :--- |
| `token` | the operation's token |
| **returns** | its context |

### slot_take

```mach
pub fun slot_take(core: *Core, token: std.io.runtime.Token, kind: std.io.runtime.Kind, resource: usize) *Slot
```

the slot of a token the runtime just routed to this driver, now active, or
nil when the table cannot grow to it

the runtime owns the index space and hands out an index only once the
operation it last held, on any source, is released, so the slot is free
whatever its bytes hold. growth writes no slot, and none is read before this
wrote it. a driver's own slot fields are its to write after this

| Parameter | |
| :--- | :--- |
| `core` | the locked core |
| `token` | the runtime's token |
| `kind` | the operation kind |
| `resource` | the native handle it acts on |
| **returns** | the slot, or nil |

### slot_release

```mach
pub fun slot_release(core: *Core, slot: *Slot, token: std.io.runtime.Token)
```

free a released token's slot, and what a peak grew once the slots in it are
free. a live slot pins its chunk and the chunk below it, so none moves

| Parameter | |
| :--- | :--- |
| `core` | the locked core |
| `slot` | the token's slot |
| `token` | the released token |

### slot_for

```mach
pub fun slot_for(core: *Core, token: std.io.runtime.Token) *Slot
```

the active slot of a token the runtime routed here

| Parameter | |
| :--- | :--- |
| `core` | the locked core |
| `token` | the operation's token |
| **returns** | the slot, or nil when the operation has been released |

### slot_next

```mach
pub fun slot_next(core: *Core, slot: *Slot) *Slot
```

walk the active slots, the operations whose completions wait has not returned

| Parameter | |
| :--- | :--- |
| `core` | the locked core |
| `slot` | the slot to go on from, nil for the first |
| **returns** | the next active slot, or nil at the end |

### claim_locked

```mach
pub fun claim_locked(core: *Core, scope: *std.sync.cancel.Scope, operation: std.io.runtime.Operation) res[Claim, std.io.error.Error]
```

submit an operation to the runtime and take its slot

| Parameter | |
| :--- | :--- |
| `core` | the locked core |
| `scope` | the cancel scope the operation joins |
| `operation` | the operation |
| **returns** | the claim, or the runtime's refusal |

### publish_submission_locked

```mach
pub fun publish_submission_locked(core: *Core, claim: Claim, submitted: std.net.async.types.Token, code: i64)
```

record what the backend made of a submission, or fail the operation with its refusal

| Parameter | |
| :--- | :--- |
| `core` | the locked core |
| `claim` | the operation, with a slot |
| `submitted` | the backend's token for it |
| `code` | what the backend's submit returned |

### release_locked

```mach
pub fun release_locked(core: *Core, completion: *std.io.runtime.Completion)
```

settle what an operation held and free its slot

| Parameter | |
| :--- | :--- |
| `core` | the locked core |
| `completion` | the completion the caller is taking |

### init

```mach
pub fun init(core: *Core, runtime: *std.io.runtime.Runtime, driver: ptr, slot_size: usize, hooks: Hooks) err[std.io.error.Error]
```

register a driver with a runtime and start its backend. the core starts at
the runtime's initial size, grows with it, and draws from the allocator the
runtime was made with

| Parameter | |
| :--- | :--- |
| `core` | the core to initialize |
| `runtime` | the runtime that dispatches it, which must outlive it |
| `driver` | the driver |
| `slot_size` | the bytes of the driver's slot, which starts with a Slot |
| `hooks` | the driver's protocol |
| **returns** | ok, or the failure, which leaves nothing held |

### awaiting_cancellations

```mach
pub fun awaiting_cancellations(core: *Core) usize
```

operations cancelled on this driver whose native request has not yet reported
back. always 0 on linux and darwin, which cancel synchronously

| Parameter | |
| :--- | :--- |
| `core` | the core |
| **returns** | the number of such operations |

### wait

```mach
pub fun wait(core: *Core, output: *std.io.runtime.Completion, output_capacity: usize, timeout_ms: i32) res[usize, std.io.error.Error]
```

wait for completions of the driver's runtime

| Parameter | |
| :--- | :--- |
| `core` | the core |
| `output` | receives completions |
| `output_capacity` | entries output holds |
| `timeout_ms` | how long to block, -1 for no limit |
| **returns** | completions written, or the failure |

### dnit

```mach
pub fun dnit(core: *Core) err[std.io.error.Error]
```

tear down an idle driver: retire its runtime source, close what it holds,
destroy its backend and free the tables. the runtime stays the caller's to
close

| Parameter | |
| :--- | :--- |
| `core` | the core |
| **returns** | ok, INVALID for one that is not up, BUSY while any operation's completion has not been released, or the first refusal. the driver is still up, and dnit may be called again, exactly while runtime is not nil |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `CANCEL_NEEDS_NATIVE_CONTROL` | `val` | [`std.net.async.iocp.port.CANCEL_NEEDS_NATIVE_CONTROL`](iocp/port.md#constants) or [`std.net.async.readiness.CANCEL_NEEDS_NATIVE_CONTROL`](readiness.md#constants) | whether cancel needs every thread out of the native wait, which is the backend's to say |

