[std](../README.md) / [terminal](README.md) / **linux**

# std.terminal.linux

linux terminal keyboard input backend (see ../terminal.mach)

raw ioctl(TCGETS/TCSETSF) over std.system.os.linux's syscall3 -- no libc,
matching the rest of std.system.os.linux. owns only the genuinely per-os
pieces (mode toggle and single-byte poll); the portable Key type and arrow
decoding live in the parent. raw-mode state is a single process-global toggle
(_raw_active) and is not thread-safe.

Source: [`src/terminal/linux.mach`](../../../src/terminal/linux.mach)

Uses types from [`std.system.os`](../system/os.md), [`std.terminal.error`](error.md).

| Functions | |
| :--- | :--- |
| [`is_terminal`](#is_terminal) | whether a descriptor is a terminal |
| [`flush_input`](#flush_input) | drop whatever's sitting unread in the input queue |
| [`is_raw`](#is_raw) | whether raw mode is currently active |
| [`enable_raw`](#enable_raw) | switch stdin into raw mode: no line buffering, no local echo, reads return immediately whether or not a byte is waiting (VMIN=0, VTIME=0 -- the tty's own non-blocking convention, distinct from O_NONBLOCK on the fd) |
| [`enable_raw_full`](#enable_raw_full) | switch stdin into raw mode for a full-screen program: every key arrives as its bytes |
| [`disable_raw`](#disable_raw) | restore whatever tcgetattr saw before enable_raw ran |
| [`poll_key`](#poll_key) | read one raw byte without blocking |
| [`stdin_is_terminal`](#stdin_is_terminal) | whether standard input is a terminal |
| [`stdout_is_terminal`](#stdout_is_terminal) | whether standard output is a terminal |
| [`size`](#size) | the size of the terminal standard output writes to |
| [`wait_input`](#wait_input) | wait until standard input has bytes to read, or the timeout passes |
| [`wait_input_with`](#wait_input_with) | wait until standard input has bytes to read, `wake` is readable, or the timeout passes |
| [`read_input`](#read_input) | read the input bytes waiting on standard input without blocking |
| [`write_output`](#write_output) | write every byte to standard output, retrying short writes |
| [`enable_vt_output`](#enable_vt_output) | turn on escape-sequence output: a unix terminal reads them already |
| [`disable_vt_output`](#disable_vt_output) | undo enable_vt_output, which changed nothing here |

---

## Functions

### is_terminal

```mach
pub fun is_terminal(fd: usize) bool
```

whether a descriptor is a terminal

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor to test |
| **returns** | true when the terminal attributes of fd can be read, false for a pipe, a file or a closed descriptor |

### flush_input

```mach
pub fun flush_input() std.terminal.error.Operation
```

drop whatever's sitting unread in the input queue

worth calling right before enable_raw / disable_raw so a burst of stale
keystrokes from the old mode doesn't leak into the new one.

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal |

### is_raw

```mach
pub fun is_raw() bool
```

whether raw mode is currently active

### enable_raw

```mach
pub fun enable_raw() std.terminal.error.Operation
```

switch stdin into raw mode: no line buffering, no local echo, reads return
immediately whether or not a byte is waiting (VMIN=0, VTIME=0 -- the tty's
own non-blocking convention, distinct from O_NONBLOCK on the fd).

the previous settings are saved and restored by disable_raw. calling this
twice without a matching disable_raw is a no-op.

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal (ENOTTY when stdin is not a terminal) |

### enable_raw_full

```mach
pub fun enable_raw_full() std.terminal.error.Operation
```

switch stdin into raw mode for a full-screen program: every key arrives as
its bytes

beyond enable_raw this stops the terminal acting on the keys itself, as
cfmakeraw does: ctrl-c, ctrl-z and ctrl-\\ arrive as bytes instead of
signals, ctrl-s and ctrl-q instead of flow control, ctrl-v instead of a
literal-next prefix, and enter as a carriage return rather than translated
to a newline. output processing is left on, so a newline written still
returns the carriage as it does on a windows console. disable_raw restores
the previous settings and calling either enable twice is a no-op.

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal (ENOTTY when stdin is not a terminal) |

### disable_raw

```mach
pub fun disable_raw() std.terminal.error.Operation
```

restore whatever tcgetattr saw before enable_raw ran

safe to call even if raw mode isn't active (no-op). pair with
`fin { terminal.disable_raw(); }` after a successful enable_raw so the
terminal comes back even if the caller returns early or panics.

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal; raw mode stays active after a refusal |

### poll_key

```mach
pub fun poll_key() std.terminal.error.Poll
```

read one raw byte without blocking

requires raw mode (enable_raw); call once per game-loop tick. a genuine read
failure is the error, distinct from an empty queue (absence).

| Parameter | |
| :--- | :--- |
| **returns** | some{byte} if one was waiting, none when the queue was empty, or the native read failure |

### stdin_is_terminal

```mach
pub fun stdin_is_terminal() bool
```

whether standard input is a terminal

| Parameter | |
| :--- | :--- |
| **returns** | stdin's terminal attributes can be read |

### stdout_is_terminal

```mach
pub fun stdout_is_terminal() bool
```

whether standard output is a terminal

| Parameter | |
| :--- | :--- |
| **returns** | stdout's terminal attributes can be read |

### size

```mach
pub fun size() std.terminal.error.Measured
```

the size of the terminal standard output writes to

| Parameter | |
| :--- | :--- |
| **returns** | its columns and rows, or the native refusal (ENOTTY when stdout is not a terminal) |

### wait_input

```mach
pub fun wait_input(timeout_ms: i64) std.terminal.error.Ready
```

wait until standard input has bytes to read, or the timeout passes

a signal that interrupts the wait reads as a timeout, so the caller's loop
comes round and looks again.

| Parameter | |
| :--- | :--- |
| `timeout_ms` | milliseconds to wait at most, 0 to only look, negative to wait without limit |
| **returns** | true when input is ready, false when the wait timed out, or the native refusal (EIO once the terminal has hung up) |

### wait_input_with

```mach
pub fun wait_input_with(wake: std.system.os.Waitable, timeout_ms: i64) std.terminal.error.Ready
```

wait until standard input has bytes to read, `wake` is readable, or the timeout passes

a wake and a signal read as a timeout, so the caller's loop comes round and
looks again.

| Parameter | |
| :--- | :--- |
| `wake` | a descriptor that ends the wait once readable |
| `timeout_ms` | milliseconds to wait at most, 0 to only look, negative to wait without limit |
| **returns** | true when input is ready, false when the wait was woken or timed out, or the native refusal (EIO once the terminal has hung up) |

### read_input

```mach
pub fun read_input(buf: *u8, cap: usize) std.terminal.error.Transfer
```

read the input bytes waiting on standard input without blocking

requires raw mode, whose zero VMIN and VTIME make an empty queue read 0.

| Parameter | |
| :--- | :--- |
| `buf` | receives the bytes |
| `cap` | the room in buf |
| **returns** | the bytes read, 0 when none were waiting, or the native read failure |

### write_output

```mach
pub fun write_output(buf: *u8, n: usize) std.terminal.error.Transfer
```

write every byte to standard output, retrying short writes

| Parameter | |
| :--- | :--- |
| `buf` | the bytes |
| `n` | how many |
| **returns** | n, or the native write failure |

### enable_vt_output

```mach
pub fun enable_vt_output() std.terminal.error.Operation
```

turn on escape-sequence output: a unix terminal reads them already

| Parameter | |
| :--- | :--- |
| **returns** | ok |

### disable_vt_output

```mach
pub fun disable_vt_output() std.terminal.error.Operation
```

undo enable_vt_output, which changed nothing here

| Parameter | |
| :--- | :--- |
| **returns** | ok |

