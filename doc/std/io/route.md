[std](../README.md) / [io](README.md) / **route**

# std.io.route

routing completions to whoever submitted the operation

an io runtime hands a completion back with the context its operation was
submitted with, and the thread that waits is rarely the code that submitted.
on a routed runtime every context is a Binding: it names the owner of the
operation and the function that settles it, so the waiting thread delivers a
completion without knowing what it was for.

a runtime is routed whole or not at all. a context is an integer to the
runtime, so nothing can tell a Binding from another value once it is there.
submit every operation with `context` of a Binding, or with zero for one whose
completion the waiting thread takes itself.

Source: [`src/io/route.mach`](../../../src/io/route.mach)

Uses types from [`std.io.error`](error.md), [`std.io.runtime`](runtime.md).

| Type | | |
| :--- | :--- | :--- |
| [`Settle`](#settle) | `def` | settles one completion of an owner's |
| [`Binding`](#binding) | `rec` | who settles the operations submitted with it |

| Functions | |
| :--- | :--- |
| [`make`](#make) | make a Binding |
| [`context`](#context) | the context to submit an operation with |
| [`deliver`](#deliver) | hand a completion to its owner |
| [`pump`](#pump) | wait once on a routed runtime and deliver what completed |

---

## Types

### Settle

```mach
pub def Settle: fun(ptr, usize, std.io.runtime.Completion)
```

settles one completion of an owner's

it runs on the thread that delivers. it may submit again with the same Binding,
and owns whatever the completion hands over, such as an accepted socket.

| Field | Type | |
| :--- | :--- | :--- |
| `owner` |  | the owner the Binding was made with |
| `slot` |  | which of the owner's operations ended, as the Binding says |
| `completion` |  | how it ended |

### Binding

```mach
pub rec Binding {
    owner:  ptr;
    settle: Settle;
    slot:   usize;
}
```

who settles the operations submitted with it

its address is the context, so it stays where it is, unchanged, from the
submission until the last completion that names it has been delivered. it owns
nothing and is dropped without cleanup after that.

| Field | Type | |
| :--- | :--- | :--- |
| `owner` | `ptr` | handed to settle |
| `settle` | `Settle` | what settles a completion |
| `slot` | `usize` | the owner's own name for the operation, never read here |

## Functions

### make

```mach
pub fun make(owner: ptr, settle: Settle, slot: usize) Binding
```

make a Binding

| Parameter | |
| :--- | :--- |
| `owner` | handed to settle, nil when settle needs none |
| `settle` | what settles a completion |
| `slot` | the owner's own name for the operation |
| **returns** | the Binding, to be stored where it stays while operations are in flight |

### context

```mach
pub fun context(binding: *Binding) usize
```

the context to submit an operation with

| Parameter | |
| :--- | :--- |
| `binding` | the Binding that settles it, borrowed until the completion is delivered |
| **returns** | the context |

### deliver

```mach
pub fun deliver(completion: std.io.runtime.Completion) bool
```

hand a completion to its owner

the context has to be zero or a Binding's, as on every routed runtime. any
other value is read as an address.

| Parameter | |
| :--- | :--- |
| `completion` | a completion of a routed runtime |
| **returns** | false when it names no owner. it is then still the caller's, along with a socket it may hand over |

### pump

```mach
pub fun pump(runtime: *std.io.runtime.Runtime, timeout_ms: i32) res[usize, std.io.error.Error]
```

wait once on a routed runtime and deliver what completed

for a thread that does nothing but its runtime's operations. each of them is
submitted with a Binding: a completion that names no owner is dropped, and a
socket it hands over is lost.

| Parameter | |
| :--- | :--- |
| `runtime` | the runtime, waited on by this thread alone |
| `timeout_ms` | relative bound, 0 to collect without blocking, -1 for unbounded |
| **returns** | how many completions were taken, or the failure to wait |

