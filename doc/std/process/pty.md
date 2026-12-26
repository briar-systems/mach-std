[std](../README.md) / [process](README.md) / **pty**

# std.process.pty

portable pseudo-terminal (PTY) process spawning and control

spawns a child process attached to a new pseudo-terminal: a session leader
with a controlling terminal (/dev/ptmx + TIOCSCTTY on linux, posix_openpt +
TIOCSCTTY on darwin, ConPTY CreatePseudoConsole on windows). also supports
lending a bare PTY pair (lend + release) so an external program such as a
debugger can open the slave device path while output streams through Output.

spawn, spawn_native, spawn_shell, and lend return a Session containing two
independent handles: Pty (control, input, resize, interrupt, signal, wait,
close) and Output (read, try_read, wait_read, waitable, reader, close_output).
one thread can block in Output.read / wait_read while another drives Pty.write,
resize, interrupt, wait, or close without races or handle-closing hazards.

lifecycle: drive I/O and control calls, call wait or try_wait for ExitStatus
(which observes exit without reaping the leader so process-group signals remain
safe), and always close both handles (`close(?s.pty)` kills the child group or
job and reaps the leader; `close_ended(?s.pty)` reaps a leader that has ended and
spares the rest of its group; `close_output(?s.output)` drops the output side).

Source: [`src/process/pty.mach`](../../../src/process/pty.mach)

Uses types from [`std.io.reader`](../io/reader.md), [`std.io.writer`](../io/writer.md), [`std.process.exec`](exec.md), [`std.system.os`](../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`Pty`](#pty) | `rec` | pseudo-terminal control handle for input, window size, signals, and child lifetime |
| [`Output`](#output) | `rec` | independent pseudo-terminal output handle for reading and readiness waiting |
| [`Session`](#session) | `rec` | paired pseudo-terminal control handle and independent output stream |

| Functions | |
| :--- | :--- |
| [`spawn`](#spawn) | spawn a process attached to a new pseudo-terminal |
| [`spawn_native`](#spawn_native) | spawn a process from native units attached to a new pseudo-terminal |
| [`spawn_shell`](#spawn_shell) | run a command through the host command interpreter on a new pseudo-terminal |
| [`lend`](#lend) | open a bare pseudo-terminal pair with no child process, keeping the slave open until release so external processes can open slave_path(p) |
| [`release`](#release) | release the held slave descriptor of a lent PTY |
| [`slave_path`](#slave_path) | the slave device path of a lent PTY (e.g. "/dev/pts/4"), or "" if not lent or closed |
| [`is_lent`](#is_lent) | whether p was created by lend with no child process of its own |
| [`pid`](#pid) | process ID of the PTY child (0 when lent or closed) |
| [`write`](#write) | write bytes to the PTY input |
| [`write_all`](#write_all) | write all len bytes from buf to the PTY input |
| [`resize`](#resize) | notify the PTY of a new terminal window size |
| [`interrupt`](#interrupt) | send Ctrl-C (0x03) to the PTY input stream |
| [`terminate`](#terminate) | request the child process group to terminate (SIGTERM on POSIX, job termination on Windows) without reaping the leader |
| [`kill`](#kill) | forcefully kill the child process group (SIGKILL on POSIX, job termination on Windows) without reaping the leader |
| [`try_wait`](#try_wait) | check whether the child has exited without blocking and without reaping it |
| [`wait`](#wait) | wait for the child process to exit without reaping the leader |
| [`close`](#close) | close the PTY control handle, killing any remaining processes in the child group or job and reaping the leader, without closing Output |
| [`close_ended`](#close_ended) | close the PTY control handle of a child that has ended, reaping it, and leave what it started running |
| [`read`](#read) | read output bytes from the PTY output stream, blocking until bytes or EOF arrive |
| [`try_read`](#try_read) | read output bytes from the PTY output stream without blocking |
| [`wait_read`](#wait_read) | wait until output bytes or EOF are ready to read, or timeout_ms passes |
| [`waitable`](#waitable) | return an os.Waitable for multiplexing Output readability beside other handles |
| [`close_output`](#close_output) | close the Output handle without touching Pty or waiting on a live child |
| [`reader`](#reader) | adapt an Output into a blocking std.io.reader.Reader borrowing o until close_output |
| [`writer`](#writer) | adapt a Pty into a std.io.writer.Writer borrowing p until close |

---

## Types

### Pty

```mach
pub rec Pty {
    backend: impl.PtyState;
    child:   std.process.exec.Child;
    status:  std.process.exec.ExitStatus;
    open:    bool;
    lent:    bool;
    exited:  bool;
    reaped:  bool;
}
```

pseudo-terminal control handle for input, window size, signals, and child lifetime

| Field | Type | |
| :--- | :--- | :--- |
| `backend` | `impl.PtyState` | OS-specific PTY control state |
| `child` | `std.process.exec.Child` | internal child handle (kept unreaped until close so group kill stays safe) |
| `status` | `std.process.exec.ExitStatus` | cached exit status once exited is true |
| `open` | `bool` | true between creation and close |
| `lent` | `bool` | true when created by lend with no child process |
| `exited` | `bool` | true once wait or try_wait observed child termination |
| `reaped` | `bool` | true once close reaped the leader |

### Output

```mach
pub rec Output {
    backend: impl.OutputState;
    open:    bool;
}
```

independent pseudo-terminal output handle for reading and readiness waiting

| Field | Type | |
| :--- | :--- | :--- |
| `backend` | `impl.OutputState` | OS-specific PTY output state |
| `open` | `bool` | true between creation and close_output |

### Session

```mach
pub rec Session {
    pty:    Pty;
    output: Output;
}
```

paired pseudo-terminal control handle and independent output stream

| Field | Type | |
| :--- | :--- | :--- |
| `pty` | `Pty` | control and input handle |
| `output` | `Output` | output reading and waiting handle |

## Functions

### spawn

```mach
pub fun spawn(pathname: str, argv: **u8, envp: std.system.os.Environment, opts: Options) res[Session, Error]
```

spawn a process attached to a new pseudo-terminal

on linux and darwin the child starts in its own session with the PTY slave
as its controlling terminal and standard streams (0, 1, 2), with the signals a
terminal raises at their default whatever this process ignores, and SIGPIPE
restored to default if this process enabled os.ignore_sigpipe(). on windows
the child is attached to a new ConPTY pseudo console inside its own job
object.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `opts` | working directory and initial terminal dimensions |
| **returns** | Session holding Pty and Output, or an error |

### spawn_native

```mach
pub fun spawn_native(pathname: *Unit, argv: **Unit, envp: std.system.os.NativeEnvironment, opts: NativeOptions) res[Session, Error]
```

spawn a process from native units attached to a new pseudo-terminal

on linux and darwin native units are bytes; on windows UTF-16 strings reach
CreateProcessW unconverted.

| Parameter | |
| :--- | :--- |
| `pathname` | nul-terminated path to executable in std.runtime.native units |
| `argv` | null-terminated array of nul-terminated arguments |
| `envp` | the child's environment, given native entries or inherited |
| `opts` | native working directory and initial terminal dimensions |
| **returns** | Session holding Pty and Output, or an error |

### spawn_shell

```mach
pub fun spawn_shell(command: str, envp: std.system.os.Environment, opts: Options) res[Session, Error]
```

run a command through the host command interpreter on a new pseudo-terminal

on linux and darwin this runs `/bin/sh -c <command>`; on windows it runs
`%ComSpec% /s /c "<command>"` verbatim, matching std.process.exec.run_shell.

| Parameter | |
| :--- | :--- |
| `command` | command line for the host shell |
| `envp` | the child's environment, given entries or inherited |
| `opts` | working directory and initial terminal dimensions |
| **returns** | Session holding Pty and Output, or an error |

### lend

```mach
pub fun lend(rows: u16, cols: u16) res[Session, Error]
```

open a bare pseudo-terminal pair with no child process, keeping the slave
open until release so external processes can open slave_path(p)

returns Error.io with UNSUPPORTED on windows, where ConPTY has no slave path.

| Parameter | |
| :--- | :--- |
| `rows` | initial terminal rows (> 0) |
| `cols` | initial terminal columns (> 0) |
| **returns** | Session holding lent Pty and Output, or an error |

### release

```mach
pub fun release(p: *Pty) err[Error]
```

release the held slave descriptor of a lent PTY

once all external holders also close their slave descriptors, waiting
Output.read calls drain remaining buffered output and return ok{0} (EOF),
and Output.wait_read returns ok{true}. safe to call multiple times or on
non-lent PTYs (no-op).

| Parameter | |
| :--- | :--- |
| `p` | the Pty |
| **returns** | ok, or CLOSED / close failure |

### slave_path

```mach
pub fun slave_path(p: *Pty) str
```

the slave device path of a lent PTY (e.g. "/dev/pts/4"), or "" if not lent or closed

| Parameter | |
| :--- | :--- |
| `p` | the Pty |
| **returns** | borrowed nul-terminated path valid until close(p) |

### is_lent

```mach
pub fun is_lent(p: *Pty) bool
```

whether p was created by lend with no child process of its own

| Parameter | |
| :--- | :--- |
| `p` | the Pty |
| **returns** | true when lent |

### pid

```mach
pub fun pid(p: *Pty) i64
```

process ID of the PTY child (0 when lent or closed)

| Parameter | |
| :--- | :--- |
| `p` | the Pty |
| **returns** | child process ID |

### write

```mach
pub fun write(p: *Pty, buf: *u8, len: usize) res[usize, Error]
```

write bytes to the PTY input

may block if the terminal input buffer is full until the child reads or the
PTY closes.

| Parameter | |
| :--- | :--- |
| `p` | the open Pty |
| `buf` | source bytes |
| `len` | bytes to write |
| **returns** | bytes written, or error |

### write_all

```mach
pub fun write_all(p: *Pty, buf: *u8, len: usize) err[Error]
```

write all len bytes from buf to the PTY input

may block when the terminal input buffer is full.

| Parameter | |
| :--- | :--- |
| `p` | the open Pty |
| `buf` | source bytes |
| `len` | exact bytes to write |
| **returns** | ok, or write failure |

### resize

```mach
pub fun resize(p: *Pty, rows: u16, cols: u16) err[Error]
```

notify the PTY of a new terminal window size

| Parameter | |
| :--- | :--- |
| `p` | the open Pty |
| `rows` | new row count (> 0) |
| `cols` | new column count (> 0) |
| **returns** | ok, or INVALID / CLOSED / native failure |

### interrupt

```mach
pub fun interrupt(p: *Pty) err[Error]
```

send Ctrl-C (0x03) to the PTY input stream

in canonical/ISIG mode this raises SIGINT / CTRL_C_EVENT for the terminal's
foreground process group; in raw mode it delivers byte 0x03 directly. use
terminate or kill to stop the child group unconditionally regardless of
terminal mode.

| Parameter | |
| :--- | :--- |
| `p` | the open Pty |
| **returns** | ok, or CLOSED / write failure |

### terminate

```mach
pub fun terminate(p: *Pty) err[Error]
```

request the child process group to terminate (SIGTERM on POSIX, job
termination on Windows) without reaping the leader

remains safe even after wait / try_wait observed leader exit because the
leader is not reaped until close(?p), preventing PID/PGID reuse while
descendants are still alive.

| Parameter | |
| :--- | :--- |
| `p` | the open Pty with a spawned child |
| **returns** | ok, or CLOSED / INVALID (lent) / exec failure |

### kill

```mach
pub fun kill(p: *Pty) err[Error]
```

forcefully kill the child process group (SIGKILL on POSIX, job termination on
Windows) without reaping the leader

remains safe even after wait / try_wait observed leader exit until close(?p).

| Parameter | |
| :--- | :--- |
| `p` | the open Pty with a spawned child |
| **returns** | ok, or CLOSED / INVALID (lent) / exec failure |

### try_wait

```mach
pub fun try_wait(p: *Pty) res[opt[std.process.exec.ExitStatus], Error]
```

check whether the child has exited without blocking and without reaping it

| Parameter | |
| :--- | :--- |
| `p` | the open Pty with a spawned child |
| **returns** | some{status} once exited, none while still running, or error |

### wait

```mach
pub fun wait(p: *Pty) res[std.process.exec.ExitStatus, Error]
```

wait for the child process to exit without reaping the leader

caches ExitStatus so subsequent wait / try_wait calls return it immediately,
while keeping the leader unreaped until close(?p) so terminate / kill still
address the process group safely. note: wait can block if the child fills the
terminal output buffer and nothing is reading from the paired Output handle. on
darwin any unread output is enough: the child does not end until it is read.

| Parameter | |
| :--- | :--- |
| `p` | the open Pty with a spawned child |
| **returns** | the child's ExitStatus, or error |

### close

```mach
pub fun close(p: *Pty) err[Error]
```

close the PTY control handle, killing any remaining processes in the child
group or job and reaping the leader, without closing Output

when close runs on a live spawned child, it terminates the process group and
may discard unread buffered output so closing never deadlocks on an unread
Output handle; any thread blocked in Output.read or Output.wait_read wakes up
and reaches ok{0} (EOF) once all slave descriptors close. on a lent PTY
without external slave holders, closing releases the held slave and lets
Output reach EOF as well. safe to call multiple times (no-op).

| Parameter | |
| :--- | :--- |
| `p` | the Pty to close |
| **returns** | ok, or the first cleanup failure |

### close_ended

```mach
pub fun close_ended(p: *Pty) err[Error]
```

close the PTY control handle of a child that has ended, reaping it, and leave
what it started running

close ends every process left in the child's group. this ends none, so a server
a shell left in the background goes on. a process still attached to the terminal
loses it, which on windows ends it. on a lent PTY this is close.

wait need not have been called. while the child runs this is refused, and the
session is as it was. on darwin a child runs until its output is read, so read
Output to its end first. safe to call multiple times (no-op).

| Parameter | |
| :--- | :--- |
| `p` | the Pty to close |
| **returns** | ok, BUSY while the child runs, or the first cleanup failure |

### read

```mach
pub fun read(o: *Output, buf: *u8, len: usize) res[usize, Error]
```

read output bytes from the PTY output stream, blocking until bytes or EOF arrive

returns ok{0} at end-of-file once the child (and any external slave holders)
has exited or Pty.close / Pty.release closed the slave side and all buffered
output has drained.

| Parameter | |
| :--- | :--- |
| `o` | the open Output handle |
| `buf` | destination buffer |
| `len` | maximum bytes to read |
| **returns** | bytes read (0 at EOF), or failure |

### try_read

```mach
pub fun try_read(o: *Output, buf: *u8, len: usize) res[usize, Error]
```

read output bytes from the PTY output stream without blocking

returns ok{0} at EOF or Error.io with WOULD_BLOCK when no bytes are ready and
the stream is still open.

| Parameter | |
| :--- | :--- |
| `o` | the open Output handle |
| `buf` | destination buffer |
| `len` | maximum bytes to read |
| **returns** | bytes read (0 at EOF), or WOULD_BLOCK / failure |

### wait_read

```mach
pub fun wait_read(o: *Output, timeout_ms: i64) res[bool, Error]
```

wait until output bytes or EOF are ready to read, or timeout_ms passes

returns ok{true} both when bytes are queued and when the slave side closed
(EOF) after Pty.close, Pty.release, or child exit.

| Parameter | |
| :--- | :--- |
| `o` | the open Output handle |
| `timeout_ms` | milliseconds to wait at most (0 to poll, negative to wait indefinitely) |
| **returns** | true when read / try_read will not block (data or EOF), false on timeout, or error |

### waitable

```mach
pub fun waitable(o: *Output) res[std.system.os.Waitable, Error]
```

return an os.Waitable for multiplexing Output readability beside other handles

| Parameter | |
| :--- | :--- |
| `o` | the open Output handle |
| **returns** | the Waitable (descriptor on POSIX, event handle on Windows), or CLOSED |

### close_output

```mach
pub fun close_output(o: *Output) err[Error]
```

close the Output handle without touching Pty or waiting on a live child

safe to call multiple times (no-op).

| Parameter | |
| :--- | :--- |
| `o` | the Output handle to close |
| **returns** | ok, or close failure |

### reader

```mach
pub fun reader(o: *Output) std.io.reader.Reader
```

adapt an Output into a blocking std.io.reader.Reader borrowing o until close_output

| Parameter | |
| :--- | :--- |
| `o` | open Output |
| **returns** | Reader whose read blocks until bytes arrive or eof |

### writer

```mach
pub fun writer(p: *Pty) std.io.writer.Writer
```

adapt a Pty into a std.io.writer.Writer borrowing p until close

| Parameter | |
| :--- | :--- |
| `p` | open Pty |
| **returns** | Writer writing to the PTY input |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Options` | `rec` | [`std.process.pty.types.Options`](pty/types.md#options) | configuration and outcome types (from std.process.pty.types) |
| `NativeOptions` | `rec` | [`std.process.pty.types.NativeOptions`](pty/types.md#nativeoptions) | native configuration for spawn_native, with the working directory in std.runtime.native units |
| `options` | `fun` | [`std.process.pty.types.options`](pty/types.md#options-1) | default pseudo-terminal options: inherit working directory, 24 rows by 80 columns |
| `native_options` | `fun` | [`std.process.pty.types.native_options`](pty/types.md#native_options) | default native pseudo-terminal options: inherit working directory, 24 rows by 80 columns |
| `Error` | `tag` | [`std.process.pty.types.Error`](pty/types.md#error) | why a pseudo-terminal operation failed |
| `message` | `fun` | [`std.process.pty.types.message`](pty/types.md#message) | a static description of a pseudo-terminal failure |
| `DEFAULT_ROWS` | `val` | [`std.process.pty.types.DEFAULT_ROWS`](pty/types.md#constants) | default terminal grid dimensions when an Options literal leaves them zero |
| `DEFAULT_COLS` | `val` | [`std.process.pty.types.DEFAULT_COLS`](pty/types.md#constants) |  |
| `SLAVE_PATH_CAP` | `val` | [`std.process.pty.types.SLAVE_PATH_CAP`](pty/types.md#constants) | maximum byte capacity of a lent slave device path, including its terminator |

