[std](../README.md) / [terminal](README.md) / **windows**

# std.terminal.windows

windows terminal keyboard input backend (see ../terminal.mach)

windows has no termios/ioctl -- console mode is toggled via kernel32's
GetConsoleMode/SetConsoleMode, and input arrives as structured key-event
records rather than a byte stream. poll_key and read_input take from one
stream over them: each record's utf-16 is converted to utf-8 by
std.terminal.wide, and the bytes of a key are held until they are taken.

with ENABLE_VIRTUAL_TERMINAL_INPUT, which full raw mode sets, the console
encodes every key as the escape sequences a unix terminal sends. without it an
arrow carries no char, and poll_key reports it as the special key itself.
output goes through WriteConsoleW from utf-8, after enable_vt_output turns on
escape-sequence processing.

raw-mode and vt state, held key bytes and a held character are process-global
and not thread-safe.

Source: [`src/terminal/windows.mach`](../../../src/terminal/windows.mach)

Uses types from [`std.system.os`](../system/os.md), [`std.terminal.error`](error.md).

| Functions | |
| :--- | :--- |
| [`is_raw`](#is_raw) | whether raw mode is currently active |
| [`flush_input`](#flush_input) | drop the input waiting on the console, held bytes included |
| [`is_terminal`](#is_terminal) | whether a descriptor is a terminal |
| [`stdin_is_terminal`](#stdin_is_terminal) | whether standard input is a console |
| [`stdout_is_terminal`](#stdout_is_terminal) | whether standard output is a console |
| [`enable_raw`](#enable_raw) | switch stdin into raw mode -- same semantics as terminal.linux.enable_raw: no line buffering, no local echo |
| [`enable_raw_full`](#enable_raw_full) | switch stdin into full raw mode -- same semantics as terminal.linux.enable_raw_full: the console stops handling ctrl-c itself and encodes every key as utf-8 and escape sequences (ENABLE_VIRTUAL_TERMINAL_INPUT), the byte stream read_input reads |
| [`disable_raw`](#disable_raw) | restore whatever GetConsoleMode saw before enable_raw ran |
| [`poll_key`](#poll_key) | read one key without blocking |
| [`size`](#size) | the visible size of the console standard output writes to |
| [`wait_input`](#wait_input) | wait until standard input has a key to read, or the timeout passes |
| [`wait_input_with`](#wait_input_with) | wait until standard input has bytes to read, `wake` is signalled, or the timeout passes, as wait_input waits |
| [`read_input`](#read_input) | read the input bytes waiting on standard input without blocking |
| [`write_output`](#write_output) | write every byte to standard output |
| [`enable_vt_output`](#enable_vt_output) | turn on escape-sequence processing and utf-8 output on the standard output console |
| [`disable_vt_output`](#disable_vt_output) | restore the output mode and code page enable_vt_output replaced, and drop a character a write ended inside |

---

## Functions

### is_raw

```mach
pub fun is_raw() bool
```

whether raw mode is currently active

### flush_input

```mach
pub fun flush_input() std.terminal.error.Operation
```

drop the input waiting on the console, held bytes included

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal (stdin is not a console) |

### is_terminal

```mach
pub fun is_terminal(fd: usize) bool
```

whether a descriptor is a terminal

| Parameter | |
| :--- | :--- |
| `fd` | std's descriptor to test, as os.stdout() |
| **returns** | true when the handle behind fd is a console handle whose mode can be read |

### stdin_is_terminal

```mach
pub fun stdin_is_terminal() bool
```

whether standard input is a console

| Parameter | |
| :--- | :--- |
| **returns** | the standard input handle's console mode can be read |

### stdout_is_terminal

```mach
pub fun stdout_is_terminal() bool
```

whether standard output is a console

| Parameter | |
| :--- | :--- |
| **returns** | the standard output handle's console mode can be read |

### enable_raw

```mach
pub fun enable_raw() std.terminal.error.Operation
```

switch stdin into raw mode -- same semantics as terminal.linux.enable_raw:
no line buffering, no local echo. windows has no VMIN/VTIME equivalent;
non-blocking reads come from checking GetNumberOfConsoleInputEvents before
reading, in next_record, rather than from the mode itself.

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal (EINVAL when stdin is not a console) |

### enable_raw_full

```mach
pub fun enable_raw_full() std.terminal.error.Operation
```

switch stdin into full raw mode -- same semantics as
terminal.linux.enable_raw_full: the console stops handling ctrl-c itself and
encodes every key as utf-8 and escape sequences (ENABLE_VIRTUAL_TERMINAL_INPUT),
the byte stream read_input reads.

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal: stdin is not a console, or a console too old for virtual-terminal input |

### disable_raw

```mach
pub fun disable_raw() std.terminal.error.Operation
```

restore whatever GetConsoleMode saw before enable_raw ran

safe to call even if raw mode isn't active (no-op). pair with
`fin { terminal.disable_raw(); }` after a successful enable_raw.

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal; raw mode stays active after a refusal |

### poll_key

```mach
pub fun poll_key() std.terminal.error.Poll
```

read one key without blocking

the key's bytes come one a call, the same bytes read_input reads. an arrow the
console reports with no char, as it does without virtual-terminal input, is the
special key. events that are neither, such as a key release, a resize or a
mouse move, are consumed on the way.

| Parameter | |
| :--- | :--- |
| **returns** | some{key}, none when nothing usable was queued, or the native console failure |

### size

```mach
pub fun size() std.terminal.error.Measured
```

the visible size of the console standard output writes to

| Parameter | |
| :--- | :--- |
| **returns** | the window's columns and rows, or the native refusal when stdout is not a console |

### wait_input

```mach
pub fun wait_input(timeout_ms: i64) std.terminal.error.Ready
```

wait until standard input has a key to read, or the timeout passes

the console signals its handle for every input event, so a wait woken by a
key release, a focus change or a mouse move consumes those events and waits
again for the rest of the timeout. a resize ends the wait, so the caller
reads the new size.

| Parameter | |
| :--- | :--- |
| `timeout_ms` | milliseconds to wait at most, 0 to only look, negative to wait without limit |
| **returns** | true when input is ready, false when the wait timed out or the console was resized, or the native console failure |

### wait_input_with

```mach
pub fun wait_input_with(wake: std.system.os.Waitable, timeout_ms: i64) std.terminal.error.Ready
```

wait until standard input has bytes to read, `wake` is signalled, or the timeout passes, as
wait_input waits

| Parameter | |
| :--- | :--- |
| `wake` | a handle that ends the wait once signalled |
| `timeout_ms` | milliseconds to wait at most, 0 to only look, negative to wait without limit |
| **returns** | true when input is ready, false when the wait was woken, timed out or the console was resized, or the native console failure |

### read_input

```mach
pub fun read_input(buf: *u8, cap: usize) std.terminal.error.Transfer
```

read the input bytes waiting on standard input without blocking

the console's key events converted from utf-16 to utf-8, so in full raw mode
the bytes are the ones a unix terminal sends. what does not fit buf is held for
the next read. an arrow the console reports with no char has no bytes and is
dropped.

| Parameter | |
| :--- | :--- |
| `buf` | receives the bytes |
| `cap` | the room in buf |
| **returns** | the bytes read, 0 when none were waiting, or the native console failure |

### write_output

```mach
pub fun write_output(buf: *u8, n: usize) std.terminal.error.Transfer
```

write every byte to standard output

a console takes the bytes as utf-8 converted to utf-16 for WriteConsoleW,
whatever its code page. a character a write ends inside is held, counted as
written, and completed by the next one. anything else, a file or a pipe, takes
them as they are.

| Parameter | |
| :--- | :--- |
| `buf` | the utf-8 bytes |
| `n` | how many |
| **returns** | n, or the native write failure |

### enable_vt_output

```mach
pub fun enable_vt_output() std.terminal.error.Operation
```

turn on escape-sequence processing and utf-8 output on the standard output console

the mode and code page it replaced are restored by disable_vt_output, and
calling it twice is a no-op. a console that refuses
ENABLE_VIRTUAL_TERMINAL_PROCESSING predates windows 10 and cannot draw
escape sequences, so that refusal is the error.

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal: stdout is not a console, or the console is too old |

### disable_vt_output

```mach
pub fun disable_vt_output() std.terminal.error.Operation
```

restore the output mode and code page enable_vt_output replaced, and drop a
character a write ended inside

safe to call when enable_vt_output never ran.

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal; vt output stays active after a refusal |

