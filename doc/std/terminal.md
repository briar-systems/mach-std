[std](README.md) / **terminal**

# std.terminal

terminal control: raw mode, single-key polling, and the byte stream a
full-screen program draws with

raw mode turns off line buffering and local echo so keystrokes arrive one
byte at a time without waiting for enter; poll_key / poll_key_decoded then
read at most one key per call without blocking, suiting a per-frame loop.
plain press-enter line input is not a terminal concern and lives in
std.input (it needs no tty and works over pipes and redirects).

a full-screen program takes the same contract on every os: bytes in, bytes
out, size by query. enable_raw_full makes every key arrive as its bytes,
enable_vt_output lets escape sequences through, wait_input waits for input
with a timeout (so a lone ESC can be told from the start of a sequence),
read_input reads what is waiting as utf-8 with VT escape sequences,
write_output writes utf-8 and escape sequences, and size asks for the cell
grid. decoding the keys and drawing the screen are the program's own. on
windows the console's utf-16 is converted both ways, so the bytes are the
ones a unix terminal would carry.

lifecycle: enable_raw (or enable_raw_full) once, poll each frame, disable_raw
on exit, and likewise enable_vt_output with disable_vt_output. always pair
them -- e.g. `fin { terminal.disable_raw(); }` -- so the terminal is
restored even on an early return. raw-mode state is a single process-global
toggle: not thread-safe, not reentrant. all i/o targets the stdin fd.

outcomes: the mode and queue controls return err[TermError] and a poll
returns res[opt[Key], TermError], where an empty queue is absence and a
native read failure is the error. a size query returns Measured, a wait
Ready and a read or write Transfer. TermError nests the native io failure
with its operation.

the Key type, its kinds, and the special-key constants come from
std.terminal.key and the outcome tags from std.terminal.error; both are
re-exported here.

Source: [`src/terminal.mach`](../../src/terminal.mach)

Uses types from [`std.system.os`](system/os.md), [`std.terminal.error`](terminal/error.md).

| Functions | |
| :--- | :--- |
| [`message`](#message) | a static description of a terminal failure |
| [`control_failure`](#control_failure) | a native refusal on a mode or queue control call |
| [`read_failure`](#read_failure) | a native refusal on a poll |
| [`flush_input`](#flush_input) | drop whatever's sitting unread in the input queue, read-ahead keys included |
| [`poll_key`](#poll_key) | read one key without blocking |
| [`poll_key_decoded`](#poll_key_decoded) | poll_key, decoding an arrow escape into a special key |
| [`wait_input`](#wait_input) | wait until input is ready to read, or the timeout passes |
| [`wait_input_with`](#wait_input_with) | wait until input is ready to read, `wake` is ready, or the timeout passes, as wait_input waits |
| [`read_input`](#read_input) | read the input bytes waiting without blocking |

---

## Functions

### message

```mach
pub fun message(e: std.terminal.error.TermError) str
```

a static description of a terminal failure

| Parameter | |
| :--- | :--- |
| `e` | the error |
| **returns** | static text |

### control_failure

```mach
pub fun control_failure(code: i64) std.terminal.error.TermError
```

a native refusal on a mode or queue control call

### read_failure

```mach
pub fun read_failure(code: i64) std.terminal.error.TermError
```

a native refusal on a poll

### flush_input

```mach
pub fun flush_input() std.terminal.error.Operation
```

drop whatever's sitting unread in the input queue, read-ahead keys included

worth calling right before enable_raw / disable_raw so a burst of stale
keystrokes from the old mode doesn't leak into the new one.

| Parameter | |
| :--- | :--- |
| **returns** | ok, or the native refusal |

### poll_key

```mach
pub fun poll_key() std.terminal.error.Poll
```

read one key without blocking

a key poll_key_decoded read ahead and did not consume comes first, then the
backend's own poll. requires raw mode (enable_raw).

| Parameter | |
| :--- | :--- |
| **returns** | some{key} if one was waiting, none when the queue was empty, or the native read failure |

### poll_key_decoded

```mach
pub fun poll_key_decoded() std.terminal.error.Poll
```

poll_key, decoding an arrow escape into a special key

an arrow arrives as the 3-byte sequence ESC '[' 'A'..'D', which this consumes
whole and returns as the matching special key. any other key, including a bare
ESC and a special the backend reports itself, is returned as-is, and what was
read ahead to rule out an arrow is delivered by the following polls.

caveat: on a slow link the follow-up bytes could arrive a poll later than the
ESC, which then reads as a bare ESC. requires raw mode.

| Parameter | |
| :--- | :--- |
| **returns** | some{key} -- a special arrow or an ordinary byte -- none when nothing was waiting, or the native failure of whichever read refused |

### wait_input

```mach
pub fun wait_input(timeout_ms: i64) std.terminal.error.Ready
```

wait until input is ready to read, or the timeout passes

keys poll_key_decoded read ahead count as ready. a signal that interrupts
the wait reads as a timeout.

| Parameter | |
| :--- | :--- |
| `timeout_ms` | milliseconds to wait at most, 0 to only look, negative to wait without limit |
| **returns** | true when input is ready, false when the wait timed out, or the native refusal |

### wait_input_with

```mach
pub fun wait_input_with(wake: std.system.os.Waitable, timeout_ms: i64) std.terminal.error.Ready
```

wait until input is ready to read, `wake` is ready, or the timeout passes, as wait_input
waits. a caller watching more than the terminal, such as std.process.events.waitable, waits
with no timeout and comes round when either is ready

| Parameter | |
| :--- | :--- |
| `wake` | a descriptor polled for reading on posix, a handle on windows |
| `timeout_ms` | milliseconds to wait at most, 0 to only look, negative to wait without limit |
| **returns** | true when input is ready, false when the wait was woken or timed out, or the native refusal |

### read_input

```mach
pub fun read_input(buf: *u8, cap: usize) std.terminal.error.Transfer
```

read the input bytes waiting without blocking

bytes poll_key_decoded read ahead and did not consume come first, and a special
key read ahead, which has no bytes, is dropped. requires raw mode, and
enable_raw_full for the keys to arrive as the bytes a terminal sends rather
than as signals or flow control.

| Parameter | |
| :--- | :--- |
| `buf` | receives the bytes, utf-8 with VT escape sequences |
| `cap` | the room in buf |
| **returns** | the bytes read, 0 when none were waiting, or the native read failure |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `KeyKind` | `def` | [`std.terminal.key.KeyKind`](terminal/key.md#keykind) | key representation (from std.terminal.key) |
| `KIND_NONE` | `val` | [`std.terminal.key.KIND_NONE`](terminal/key.md#constants) | nothing was waiting |
| `KIND_BYTE` | `val` | [`std.terminal.key.KIND_BYTE`](terminal/key.md#constants) | an ordinary byte, in `byte` |
| `KIND_SPECIAL` | `val` | [`std.terminal.key.KIND_SPECIAL`](terminal/key.md#constants) | a special key, in `special` |
| `Special` | `def` | [`std.terminal.key.Special`](terminal/key.md#special) | a special (non-byte) key |
| `KEY_UP` | `val` | [`std.terminal.key.KEY_UP`](terminal/key.md#constants) |  |
| `KEY_DOWN` | `val` | [`std.terminal.key.KEY_DOWN`](terminal/key.md#constants) |  |
| `KEY_LEFT` | `val` | [`std.terminal.key.KEY_LEFT`](terminal/key.md#constants) |  |
| `KEY_RIGHT` | `val` | [`std.terminal.key.KEY_RIGHT`](terminal/key.md#constants) |  |
| `Key` | `rec` | [`std.terminal.key.Key`](terminal/key.md#key) | a single decoded key event |
| `key_none` | `fun` | [`std.terminal.key.key_none`](terminal/key.md#key_none) | a Key meaning nothing was waiting |
| `key_byte` | `fun` | [`std.terminal.key.key_byte`](terminal/key.md#key_byte) | a Key holding an ordinary byte |
| `key_special` | `fun` | [`std.terminal.key.key_special`](terminal/key.md#key_special) | a Key holding a special (non-byte) key |
| `is_none` | `fun` | [`std.terminal.key.is_none`](terminal/key.md#is_none) | whether no key was waiting |
| `is_byte` | `fun` | [`std.terminal.key.is_byte`](terminal/key.md#is_byte) | whether the key is an ordinary byte |
| `is_special` | `fun` | [`std.terminal.key.is_special`](terminal/key.md#is_special) | whether the key is a special (non-byte) key |
| `TermError` | `tag` | [`std.terminal.error.TermError`](terminal/error.md#termerror) | outcomes (from std.terminal.error) |
| `Operation` | `def` | [`std.terminal.error.Operation`](terminal/error.md#operation) | the outcome of a mode or queue control call |
| `Poll` | `def` | [`std.terminal.error.Poll`](terminal/error.md#poll) | the outcome of one poll: a waiting key, absence when the queue is empty, or the native read failure |
| `Measured` | `def` | [`std.terminal.error.Measured`](terminal/error.md#measured) | the outcome of a size query: the visible size, or the native refusal |
| `Ready` | `def` | [`std.terminal.error.Ready`](terminal/error.md#ready) | the outcome of a wait for input: true when input is ready, false when the wait timed out, or the native refusal |
| `Transfer` | `def` | [`std.terminal.error.Transfer`](terminal/error.md#transfer) | the outcome of a read or a write: the bytes moved, or the native refusal |
| `code` | `fun` | [`std.terminal.error.code`](terminal/error.md#code) | the native code behind a terminal failure |
| `Size` | `rec` | [`std.terminal.size.Size`](terminal/size.md#size) | the cell grid (from std.terminal.size) |
| `is_terminal` | `fun` | [`std.terminal.linux.is_terminal`](terminal/linux.md#is_terminal), [`std.terminal.darwin.is_terminal`](terminal/darwin.md#is_terminal) or [`std.terminal.windows.is_terminal`](terminal/windows.md#is_terminal) | whether a descriptor is a terminal, as os.stdout() or any other handle |
| `stdin_is_terminal` | `fun` | [`std.terminal.linux.stdin_is_terminal`](terminal/linux.md#stdin_is_terminal), [`std.terminal.darwin.stdin_is_terminal`](terminal/darwin.md#stdin_is_terminal) or [`std.terminal.windows.stdin_is_terminal`](terminal/windows.md#stdin_is_terminal) | whether standard input or standard output is a terminal |
| `stdout_is_terminal` | `fun` | [`std.terminal.linux.stdout_is_terminal`](terminal/linux.md#stdout_is_terminal), [`std.terminal.darwin.stdout_is_terminal`](terminal/darwin.md#stdout_is_terminal) or [`std.terminal.windows.stdout_is_terminal`](terminal/windows.md#stdout_is_terminal) | whether standard output is a terminal |
| `enable_raw` | `fun` | [`std.terminal.linux.enable_raw`](terminal/linux.md#enable_raw), [`std.terminal.darwin.enable_raw`](terminal/darwin.md#enable_raw) or [`std.terminal.windows.enable_raw`](terminal/windows.md#enable_raw) | mode control (per-os backend) |
| `enable_raw_full` | `fun` | [`std.terminal.linux.enable_raw_full`](terminal/linux.md#enable_raw_full), [`std.terminal.darwin.enable_raw_full`](terminal/darwin.md#enable_raw_full) or [`std.terminal.windows.enable_raw_full`](terminal/windows.md#enable_raw_full) | switch stdin into raw mode for a full-screen program: every key arrives as its bytes |
| `disable_raw` | `fun` | [`std.terminal.linux.disable_raw`](terminal/linux.md#disable_raw), [`std.terminal.darwin.disable_raw`](terminal/darwin.md#disable_raw) or [`std.terminal.windows.disable_raw`](terminal/windows.md#disable_raw) | restore whatever tcgetattr saw before enable_raw ran |
| `is_raw` | `fun` | [`std.terminal.linux.is_raw`](terminal/linux.md#is_raw), [`std.terminal.darwin.is_raw`](terminal/darwin.md#is_raw) or [`std.terminal.windows.is_raw`](terminal/windows.md#is_raw) | whether raw mode is currently active |
| `enable_vt_output` | `fun` | [`std.terminal.linux.enable_vt_output`](terminal/linux.md#enable_vt_output), [`std.terminal.darwin.enable_vt_output`](terminal/darwin.md#enable_vt_output) or [`std.terminal.windows.enable_vt_output`](terminal/windows.md#enable_vt_output) | turn on escape-sequence output: a unix terminal reads them already |
| `disable_vt_output` | `fun` | [`std.terminal.linux.disable_vt_output`](terminal/linux.md#disable_vt_output), [`std.terminal.darwin.disable_vt_output`](terminal/darwin.md#disable_vt_output) or [`std.terminal.windows.disable_vt_output`](terminal/windows.md#disable_vt_output) | undo enable_vt_output, which changed nothing here |
| `size` | `fun` | [`std.terminal.linux.size`](terminal/linux.md#size), [`std.terminal.darwin.size`](terminal/darwin.md#size) or [`std.terminal.windows.size`](terminal/windows.md#size) | the full-screen byte stream (per-os backend) |
| `write_output` | `fun` | [`std.terminal.linux.write_output`](terminal/linux.md#write_output), [`std.terminal.darwin.write_output`](terminal/darwin.md#write_output) or [`std.terminal.windows.write_output`](terminal/windows.md#write_output) | write every byte to standard output, retrying short writes |

