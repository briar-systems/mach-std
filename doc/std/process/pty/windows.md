[std](../../README.md) / [process](../README.md) / [pty](README.md) / **windows**

# std.process.pty.windows

windows ConPTY pseudo-terminal backend

a pseudo console keeps its output pipe open after the child exits until
ClosePseudoConsole is called. a detached watch_exit thread waits on a
duplicated child process handle and closes the pseudo console (without holding
the lock or setting closing) so buffered >64KB output drains whole to EOF. a
detached read_pump thread fills a ring buffer, discarding overflow once closing
or output_closed is set so ClosePseudoConsole never hangs waiting on a full
pipe, and maintains a manual-reset Win32 Event plus a condition variable for
blocking read, try_read, wait_read, and waitable.

Source: [`src/process/pty/windows.mach`](../../../../src/process/pty/windows.mach)

Uses types from [`std.process.exec`](../exec.md), [`std.process.pty.types`](types.md), [`std.system.os`](../../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`PtyState`](#ptystate) | `rec` | Windows PTY control handle wrapping refcounted Shared state |
| [`OutputState`](#outputstate) | `rec` | Windows PTY output handle wrapping the same refcounted Shared state |

| Functions | |
| :--- | :--- |
| [`open`](#open) | open ConPTY and hand its HPCON placement to exec.spawn*_with_placement |
| [`attach`](#attach) | attach background ConPTY workers to the newly spawned child PID |
| [`abort`](#abort) | release PtyState and OutputState refs when spawn or attach fails |
| [`lend`](#lend) | bare PTY lending is unsupported on Windows (ConPTY has no slave device path) |
| [`release`](#release) | no-op on Windows (lent PTYs are unsupported) |
| [`slave_path`](#slave_path) | empty string on Windows (no slave device path) |
| [`read`](#read) | read buffered output from ConPTY, blocking until bytes or EOF arrive |
| [`try_read`](#try_read) | read buffered output from ConPTY without blocking |
| [`wait_read`](#wait_read) | wait until output bytes or EOF are ready to read, or timeout_ms elapses |
| [`waitable`](#waitable) | return the manual-reset Win32 Event handle signalled when output or EOF is ready |
| [`write`](#write) | write bytes to the ConPTY input pipe (may block when pipe buffer is full) |
| [`resize`](#resize) | resize the ConPTY pseudo console |
| [`interrupt`](#interrupt) | send Ctrl-C (0x03) into the ConPTY input stream |
| [`wait_child`](#wait_child) | observe whether the child has exited without reaping p.child from std.system.os |
| [`close`](#close) | close PtyState: kill child job if requested, mark closing, claim console and in_w under lock, close outside lock, reap child, and drop PtyState's ref |
| [`close_output`](#close_output) | close OutputState immediately without waiting on a live child |

---

## Types

### PtyState

```mach
pub rec PtyState {
    shared: *Shared;
}
```

Windows PTY control handle wrapping refcounted Shared state

| Field | Type | |
| :--- | :--- | :--- |
| `shared` | `*Shared` | pointer to refcounted ConPTY state, nil when closed |

### OutputState

```mach
pub rec OutputState {
    shared: *Shared;
}
```

Windows PTY output handle wrapping the same refcounted Shared state

| Field | Type | |
| :--- | :--- | :--- |
| `shared` | `*Shared` | pointer to refcounted ConPTY state, nil when closed |

## Functions

### open

```mach
pub fun open(p: *PtyState, o: *OutputState, rows: u16, cols: u16) res[std.system.os.SpawnPlacement, std.process.pty.types.Error]
```

open ConPTY and hand its HPCON placement to exec.spawn*_with_placement

| Parameter | |
| :--- | :--- |
| `p` | receives PtyState holding one ref |
| `o` | receives OutputState holding one ref |
| `rows` | initial rows (> 0) |
| `cols` | initial columns (> 0) |
| **returns** | SpawnPlacement.pty carrying HPCON, or failure |

### attach

```mach
pub fun attach(p: *PtyState, o: *OutputState, pid: i64) err[std.process.pty.types.Error]
```

attach background ConPTY workers to the newly spawned child PID

| Parameter | |
| :--- | :--- |
| `p` | open PtyState |
| `o` | open OutputState |
| `pid` | child PID |
| **returns** | ok, or resource/handle duplication failure |

### abort

```mach
pub fun abort(p: *PtyState, o: *OutputState)
```

release PtyState and OutputState refs when spawn or attach fails

| Parameter | |
| :--- | :--- |
| `p` | PtyState |
| `o` | OutputState |

### lend

```mach
pub fun lend(p: *PtyState, o: *OutputState, rows: u16, cols: u16) err[std.process.pty.types.Error]
```

bare PTY lending is unsupported on Windows (ConPTY has no slave device path)

| Parameter | |
| :--- | :--- |
| `p` | unused |
| `o` | unused |
| `rows` | unused |
| `cols` | unused |
| **returns** | UNSUPPORTED |

### release

```mach
pub fun release(p: *PtyState) err[std.process.pty.types.Error]
```

no-op on Windows (lent PTYs are unsupported)

| Parameter | |
| :--- | :--- |
| `p` | PtyState |
| **returns** | ok |

### slave_path

```mach
pub fun slave_path(p: *PtyState) str
```

empty string on Windows (no slave device path)

| Parameter | |
| :--- | :--- |
| `p` | PtyState |
| **returns** | "" |

### read

```mach
pub fun read(o: *OutputState, buf: *u8, len: usize) res[usize, std.process.pty.types.Error]
```

read buffered output from ConPTY, blocking until bytes or EOF arrive

| Parameter | |
| :--- | :--- |
| `o` | open OutputState |
| `buf` | destination buffer |
| `len` | maximum bytes to copy |
| **returns** | bytes copied (0 at EOF), or error |

### try_read

```mach
pub fun try_read(o: *OutputState, buf: *u8, len: usize) res[usize, std.process.pty.types.Error]
```

read buffered output from ConPTY without blocking

| Parameter | |
| :--- | :--- |
| `o` | open OutputState |
| `buf` | destination buffer |
| `len` | maximum bytes to copy |
| **returns** | bytes copied (0 at EOF), or WOULD_BLOCK / error |

### wait_read

```mach
pub fun wait_read(o: *OutputState, timeout_ms: i64) res[bool, std.process.pty.types.Error]
```

wait until output bytes or EOF are ready to read, or timeout_ms elapses

| Parameter | |
| :--- | :--- |
| `o` | open OutputState |
| `timeout_ms` | milliseconds to wait (\< 0 indefinite, 0 poll) |
| **returns** | true when ready (or EOF), false on timeout, or error |

### waitable

```mach
pub fun waitable(o: *OutputState) std.system.os.Waitable
```

return the manual-reset Win32 Event handle signalled when output or EOF is ready

| Parameter | |
| :--- | :--- |
| `o` | OutputState |
| **returns** | os.Waitable |

### write

```mach
pub fun write(p: *PtyState, buf: *u8, len: usize) res[usize, std.process.pty.types.Error]
```

write bytes to the ConPTY input pipe (may block when pipe buffer is full)

| Parameter | |
| :--- | :--- |
| `p` | open PtyState |
| `buf` | source bytes |
| `len` | bytes to write |
| **returns** | bytes written, or error |

### resize

```mach
pub fun resize(p: *PtyState, rows: u16, cols: u16) err[std.process.pty.types.Error]
```

resize the ConPTY pseudo console

| Parameter | |
| :--- | :--- |
| `p` | open PtyState |
| `rows` | new rows (> 0) |
| `cols` | new columns (> 0) |
| **returns** | ok, or failure |

### interrupt

```mach
pub fun interrupt(p: *PtyState) err[std.process.pty.types.Error]
```

send Ctrl-C (0x03) into the ConPTY input stream

| Parameter | |
| :--- | :--- |
| `p` | open PtyState |
| **returns** | ok, or write failure |

### wait_child

```mach
pub fun wait_child(p: *PtyState, pid: i64, hang: bool) res[opt[std.process.exec.ExitStatus], std.process.pty.types.Error]
```

observe whether the child has exited without reaping p.child from std.system.os

| Parameter | |
| :--- | :--- |
| `p` | open PtyState |
| `pid` | child PID (unused; c.proc_dup pins the process) |
| `hang` | true to wait until exit, false to poll |
| **returns** | some{status} once exited, none if still running under !hang, or error |

### close

```mach
pub fun close(p: *PtyState, child: std.process.exec.Child, should_reap: bool) res[opt[std.process.exec.ExitStatus], std.process.pty.types.Error]
```

close PtyState: kill child job if requested, mark closing, claim console and
in_w under lock, close outside lock, reap child, and drop PtyState's ref

| Parameter | |
| :--- | :--- |
| `p` | PtyState |
| `child` | child process handle |
| `should_reap` | true to terminate the job and reap the leader |
| **returns** | reaped status if should_reap was true, or the first cleanup error |

### close_output

```mach
pub fun close_output(o: *OutputState) err[std.process.pty.types.Error]
```

close OutputState immediately without waiting on a live child

| Parameter | |
| :--- | :--- |
| `o` | OutputState |
| **returns** | ok |

