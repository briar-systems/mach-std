[std](../../README.md) / [process](../README.md) / [pty](README.md) / **windows**

# std.process.pty.windows

windows ConPTY pseudo-terminal backend

a pseudo console keeps its output pipe open after the child exits until
ClosePseudoConsole is called. a background watcher waits on a duplicated
child process handle and closes the pseudo console on exit so output drains
cleanly to EOF. a reader thread buffers pipe output into a ring buffer and
maintains a manual-reset Win32 Event handle for os.Waitable and timed waits.

Source: [`src/process/pty/windows.mach`](../../../../src/process/pty/windows.mach)

Uses types from [`std.process.pty.types`](types.md), [`std.system.os`](../../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`State`](#state) | `rec` | Windows PTY handle wrapping heap-allocated Shared state so Pty is movable |

| Functions | |
| :--- | :--- |
| [`spawn`](#spawn) | spawn a UTF-8 executable on a new ConPTY pseudo console |
| [`spawn_native`](#spawn_native) | spawn a native UTF-16 executable on a new ConPTY pseudo console |
| [`spawn_shell`](#spawn_shell) | spawn a shell command line on a new ConPTY pseudo console via %ComSpec% /s /c |
| [`read`](#read) | read buffered output from the ConPTY without blocking |
| [`wait_read`](#wait_read) | wait until output bytes or EOF are ready to read, or timeout_ms elapses |
| [`waitable`](#waitable) | return the manual-reset Win32 Event handle signalled when output or EOF is ready |
| [`write`](#write) | write bytes to the ConPTY input pipe |
| [`resize`](#resize) | resize the ConPTY pseudo console |
| [`interrupt`](#interrupt) | send Ctrl-C (0x03) into the ConPTY input stream |
| [`close`](#close) | tear down the ConPTY, cancel and join the reader thread, and release handles |

---

## Types

### State

```mach
pub rec State {
    shared: *Shared;
}
```

Windows PTY handle wrapping heap-allocated Shared state so Pty is movable

| Field | Type | |
| :--- | :--- | :--- |
| `shared` | `*Shared` | pointer to refcounted ConPTY state, nil when closed |

## Functions

### spawn

```mach
pub fun spawn(s: *State, pathname: str, argv: **u8, envp: std.system.os.Environment, cwd: *u8, rows: u16, cols: u16) res[i64, std.process.pty.types.Error]
```

spawn a UTF-8 executable on a new ConPTY pseudo console

| Parameter | |
| :--- | :--- |
| `s` | receives the Windows PTY state |
| `pathname` | executable path |
| `argv` | null-terminated argument array |
| `envp` | child environment |
| `cwd` | working directory, or nil to inherit |
| `rows` | initial rows (> 0) |
| `cols` | initial columns (> 0) |
| **returns** | child PID, or failure |

### spawn_native

```mach
pub fun spawn_native(s: *State, pathname: *Unit, argv: **Unit, envp: std.system.os.NativeEnvironment, cwd: *Unit, rows: u16, cols: u16) res[i64, std.process.pty.types.Error]
```

spawn a native UTF-16 executable on a new ConPTY pseudo console

| Parameter | |
| :--- | :--- |
| `s` | receives the Windows PTY state |
| `pathname` | nul-terminated UTF-16 executable path |
| `argv` | null-terminated array of UTF-16 arguments |
| `envp` | native child environment |
| `cwd` | nul-terminated UTF-16 working directory, or nil to inherit |
| `rows` | initial rows (> 0) |
| `cols` | initial columns (> 0) |
| **returns** | child PID, or failure |

### spawn_shell

```mach
pub fun spawn_shell(s: *State, command: str, envp: std.system.os.Environment, cwd: *u8, rows: u16, cols: u16) res[i64, std.process.pty.types.Error]
```

spawn a shell command line on a new ConPTY pseudo console via %ComSpec% /s /c

| Parameter | |
| :--- | :--- |
| `s` | receives the Windows PTY state |
| `command` | command string passed verbatim after /s /c |
| `envp` | child environment |
| `cwd` | working directory, or nil to inherit |
| `rows` | initial rows (> 0) |
| `cols` | initial columns (> 0) |
| **returns** | child PID, or failure |

### read

```mach
pub fun read(s: *State, buf: *u8, len: usize) res[usize, std.process.pty.types.Error]
```

read buffered output from the ConPTY without blocking

| Parameter | |
| :--- | :--- |
| `s` | Windows PTY state |
| `buf` | destination buffer |
| `len` | maximum bytes to copy |
| **returns** | bytes copied (0 at EOF), or WOULD_BLOCK / error |

### wait_read

```mach
pub fun wait_read(s: *State, timeout_ms: i64) res[bool, std.process.pty.types.Error]
```

wait until output bytes or EOF are ready to read, or timeout_ms elapses

| Parameter | |
| :--- | :--- |
| `s` | Windows PTY state |
| `timeout_ms` | milliseconds to wait (\< 0 indefinite, 0 poll) |
| **returns** | true when ready (or EOF), false on timeout, or error |

### waitable

```mach
pub fun waitable(s: *State) std.system.os.Waitable
```

return the manual-reset Win32 Event handle signalled when output or EOF is ready

| Parameter | |
| :--- | :--- |
| `s` | Windows PTY state |
| **returns** | os.Waitable |

### write

```mach
pub fun write(s: *State, buf: *u8, len: usize) res[usize, std.process.pty.types.Error]
```

write bytes to the ConPTY input pipe

| Parameter | |
| :--- | :--- |
| `s` | Windows PTY state |
| `buf` | source bytes |
| `len` | bytes to write |
| **returns** | bytes written, or error |

### resize

```mach
pub fun resize(s: *State, rows: u16, cols: u16) err[std.process.pty.types.Error]
```

resize the ConPTY pseudo console

| Parameter | |
| :--- | :--- |
| `s` | Windows PTY state |
| `rows` | new rows (> 0) |
| `cols` | new columns (> 0) |
| **returns** | ok, or failure |

### interrupt

```mach
pub fun interrupt(s: *State) err[std.process.pty.types.Error]
```

send Ctrl-C (0x03) into the ConPTY input stream

| Parameter | |
| :--- | :--- |
| `s` | Windows PTY state |
| **returns** | ok, or write failure |

### close

```mach
pub fun close(s: *State) err[std.process.pty.types.Error]
```

tear down the ConPTY, cancel and join the reader thread, and release handles

| Parameter | |
| :--- | :--- |
| `s` | Windows PTY state |
| **returns** | ok |

