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

### code

```mach
pub fun code(e: TermError) i64
```

the native code behind a terminal failure

