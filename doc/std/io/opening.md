[std](../README.md) / [io](README.md) / **opening**

# std.io.opening

which socket holds each native value, as openings

a native socket value names another socket once the first one closed, and the
system says nothing of it. an opening is the stamp std.io.handle puts on each
socket it wraps, drawn from one counter, so of two handles to one value the
older opening is the socket that is gone. this module keeps, for each value, a
floor: every opening at or below it is stale. std draws an opening for every
socket it opens or accepts, local ones included, which raises the value's
floor to just below the new opening, and detaching a stream from its driver
raises it to the stream's own

the floors are arrays indexed by the value, so asking takes no lock and makes
no system call. each chunk is twice the one before, made when a value first
falls in it and kept for the life of the process

Source: [`src/io/opening.mach`](../../../src/io/opening.mach)

| Functions | |
| :--- | :--- |
| [`next`](#next) | draw the opening of the socket that now holds a native value, which makes every earlier opening of that value stale |
| [`reserve`](#reserve) | make sure retire of a value cannot fail, before anything is given up |
| [`retire`](#retire) | make every handle to a value at or below an opening stale |
| [`stale`](#stale) | whether the socket a handle was opened for no longer holds its value, or the handle was retired |

---

## Functions

### next

```mach
pub fun next(value: usize) u64
```

draw the opening of the socket that now holds a native value, which makes
every earlier opening of that value stale. a chunk the system has no memory
for leaves the earlier ones unmarked

| Parameter | |
| :--- | :--- |
| `value` | the native socket |
| **returns** | the opening, never 0 and larger than any drawn before |

### reserve

Only where `capability.HAS_SOCKETS`.

```mach
pub fun reserve(value: usize) bool
```

make sure retire of a value cannot fail, before anything is given up

| Parameter | |
| :--- | :--- |
| `value` | the native socket |
| **returns** | false when its floor cannot be kept, and nothing changes |

### retire

Only where `capability.HAS_SOCKETS`.

```mach
pub fun retire(value: usize, opening: u64)
```

make every handle to a value at or below an opening stale

| Parameter | |
| :--- | :--- |
| `value` | the native socket, for which reserve has returned true |
| `opening` | the newest opening given up |

### stale

Only where `capability.HAS_SOCKETS`.

```mach
pub fun stale(value: usize, opening: u64) bool
```

whether the socket a handle was opened for no longer holds its value, or
the handle was retired

| Parameter | |
| :--- | :--- |
| `value` | the handle's native socket |
| `opening` | the handle's opening, 0 for one that carries none and so is never stale |
| **returns** | true when the handle must not be used |

