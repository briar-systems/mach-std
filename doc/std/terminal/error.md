[std](../README.md) / [terminal](README.md) / **error**

# std.terminal.error

terminal outcomes shared by std.terminal and its per-os backends

lives in its own module so the parent and the backends name one tag without
a circular import, the same split std.terminal.key makes for Key.

Source: [`src/terminal/error.mach`](../../../src/terminal/error.mach)

Uses types from [`std.io.error`](../io/error.md), [`std.terminal.key`](key.md), [`std.terminal.size`](size.md).

| Type | | |
| :--- | :--- | :--- |
| [`TermError`](#termerror) | `tag` | every way a terminal operation can fail |
| [`Operation`](#operation) | `def` | the outcome of a mode or queue control call |
| [`Poll`](#poll) | `def` | the outcome of one poll: a waiting key, absence when the queue is empty, or the native read failure |
| [`Measured`](#measured) | `def` | the outcome of a size query: the visible size, or the native refusal |
| [`Ready`](#ready) | `def` | the outcome of a wait for input: true when input is ready, false when the wait timed out, or the native refusal |
| [`Transfer`](#transfer) | `def` | the outcome of a read or a write: the bytes moved, or the native refusal |

| Functions | |
| :--- | :--- |
| [`wait_outcome`](#wait_outcome) | what a posix wait that woke on the terminal reports |
| [`code`](#code) | the native code behind a terminal failure |

---

## Types

### TermError

```mach
pub tag TermError: u8 {
    native: std.io.error.Error;
}
```

every way a terminal operation can fail

| Case | Payload | |
| :--- | :--- | :--- |
| `native` | `std.io.error.Error` | the terminal call failed; payload carries the native failure, its operation being OP_OPTION for a mode, queue or size call, OP_READ for a poll or read, OP_WAIT for a wait and OP_WRITE for a write |

### Operation

```mach
pub def Operation: err[TermError]
```

the outcome of a mode or queue control call

### Poll

```mach
pub def Poll: res[opt[std.terminal.key.Key], TermError]
```

the outcome of one poll: a waiting key, absence when the queue is empty, or
the native read failure

### Measured

```mach
pub def Measured: res[std.terminal.size.Size, TermError]
```

the outcome of a size query: the visible size, or the native refusal

### Ready

```mach
pub def Ready: res[bool, TermError]
```

the outcome of a wait for input: true when input is ready, false when the
wait timed out, or the native refusal

### Transfer

```mach
pub def Transfer: res[usize, TermError]
```

the outcome of a read or a write: the bytes moved, or the native refusal

## Functions

### wait_outcome

```mach
pub fun wait_outcome(readable: bool, hung: bool, queued: usize, failure: std.io.error.Error) Ready
```

what a posix wait that woke on the terminal reports. a hung-up terminal polls as
readable for good while every read returns nothing, so a hang-up is settled
before readiness: only bytes still queued are input

| Parameter | |
| :--- | :--- |
| `readable` | the poll reported input |
| `hung` | the poll reported a hang-up, an error or a closed descriptor |
| `queued` | when hung, the bytes still queued, 0 when the system would not say |
| `failure` | the error of a hung-up terminal, which the backend builds from its system's EIO so this module needs no operating system |
| **returns** | true when input is ready, false when nothing is, or failure once hung up with nothing queued |

### code

```mach
pub fun code(e: TermError) i64
```

the native code behind a terminal failure

