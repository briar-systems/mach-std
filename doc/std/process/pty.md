[std](../README.md) / [process](README.md) / **pty**

# std.process.pty

portable pseudo-terminal (PTY) process spawning and control

spawns a child process attached to a new pseudo-terminal: a session leader
with a controlling terminal (/dev/ptmx + TIOCSCTTY on linux, posix_openpt +
TIOCSCTTY on darwin, ConPTY CreatePseudoConsole on windows). also supports
lending a bare PTY pair (lend + release) so an external program such as a
debugger can open the slave device path while output streams through the
master.

I/O on the master side is non-blocking: read returns ok{0} at end-of-file
once the slave closes and all buffered output drains, or Error.io with
WOULD_BLOCK when nothing is queued yet. wait_read waits with a timeout until
bytes or EOF are ready, and waitable exposes the underlying os.Waitable for
multiplexing alongside other handles.

lifecycle: spawn (or lend), drive I/O and control calls, wait or try_wait for
the child's ExitStatus, and always close(?p) (e.g. `fin { pty.close(?p); }`)
to release all handles and reap any unfinished child.

Source: [`src/process/pty.mach`](../../../src/process/pty.mach)

Uses types from [`std.io.reader`](../io/reader.md), [`std.io.writer`](../io/writer.md), [`std.process.exec`](exec.md), [`std.system.os`](../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`Pty`](#pty) | `rec` | a pseudo-terminal and its optional child process |

| Functions | |
| :--- | :--- |
| [`spawn`](#spawn) | spawn a process attached to a new pseudo-terminal |
| [`spawn_native`](#spawn_native) | spawn a process from native units attached to a new pseudo-terminal |
| [`spawn_shell`](#spawn_shell) | run a command through the host command interpreter on a new pseudo-terminal |
| [`lend`](#lend) | open a bare pseudo-terminal pair with no child process, keeping the slave open until release so external processes can open slave_path(p) |
| [`release`](#release) | release the held slave descriptor of a lent PTY so the master reaches EOF once external holders close the slave |
| [`slave_path`](#slave_path) | the slave device path of a lent PTY (e.g. "/dev/pts/4"), or "" if not lent or closed |
| [`is_lent`](#is_lent) | whether p was created by lend with no child process of its own |
| [`child`](#child) | the child process handle for a spawned PTY (pid 0 when lent or closed) |
| [`read`](#read) | read output bytes from the PTY without blocking |
| [`wait_read`](#wait_read) | wait until output bytes or EOF are ready to read, or timeout_ms passes |
| [`waitable`](#waitable) | return an os.Waitable for multiplexing PTY readability beside other handles |
| [`write`](#write) | write bytes to the PTY input without blocking |
| [`write_all`](#write_all) | write all len bytes from buf to the PTY, waiting if the buffer fills |
| [`resize`](#resize) | notify the PTY of a new terminal window size |
| [`interrupt`](#interrupt) | send an interrupt (Ctrl-C / SIGINT) to the PTY's foreground process group |
| [`terminate`](#terminate) | request the child process group to terminate (SIGTERM on POSIX, job termination on Windows) without reaping it |
| [`kill`](#kill) | forcefully kill the child process group (SIGKILL on POSIX, job termination on Windows) without reaping it |
| [`try_wait`](#try_wait) | check whether the child has exited without blocking, reaping it if so |
| [`wait`](#wait) | wait for the child process to exit and reap it |
| [`close`](#close) | close the PTY, releasing all handles and terminating/reaping any unfinished child |
| [`reader`](#reader) | adapt a Pty into a std.io.reader.Reader borrowing p until close |
| [`writer`](#writer) | adapt a Pty into a std.io.writer.Writer borrowing p until close |

---

## Types

### Pty

```mach
pub rec Pty {
    backend: impl.State;
    child:   std.process.exec.Child;
    status:  std.process.exec.ExitStatus;
    open:    bool;
    lent:    bool;
    reaped:  bool;
}
```

a pseudo-terminal and its optional child process

created by spawn, spawn_native, spawn_shell, or lend, and released by close.

| Field | Type | |
| :--- | :--- | :--- |
| `backend` | `impl.State` | OS-specific PTY handle state |
| `child` | `std.process.exec.Child` | child process handle (pid 0 when lent) |
| `status` | `std.process.exec.ExitStatus` | cached exit status once reaped |
| `open` | `bool` | true between creation and close |
| `lent` | `bool` | true when created by lend with no child process |
| `reaped` | `bool` | true once wait or try_wait collected status |

## Functions

### spawn

```mach
pub fun spawn(pathname: str, argv: **u8, envp: std.system.os.Environment, opts: Options) res[Pty, Error]
```

spawn a process attached to a new pseudo-terminal

on linux and darwin the child starts in its own session with the PTY slave
as its controlling terminal and standard streams (0, 1, 2), and SIGPIPE is
restored to default if this process enabled os.ignore_sigpipe(). on windows
the child is attached to a new ConPTY pseudo console inside its own job
object.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `opts` | working directory and initial terminal dimensions |
| **returns** | the open Pty, or an error |

### spawn_native

```mach
pub fun spawn_native(pathname: *Unit, argv: **Unit, envp: std.system.os.NativeEnvironment, opts: NativeOptions) res[Pty, Error]
```

spawn a process from native units attached to a new pseudo-terminal

on linux and darwin the native units are bytes and this forwards to spawn.
on windows the UTF-16 strings reach CreateProcessW unconverted.

| Parameter | |
| :--- | :--- |
| `pathname` | nul-terminated path to executable in std.runtime.native units |
| `argv` | null-terminated array of nul-terminated arguments |
| `envp` | the child's environment, given native entries or inherited |
| `opts` | native working directory and initial terminal dimensions |
| **returns** | the open Pty, or an error |

### spawn_shell

```mach
pub fun spawn_shell(command: str, envp: std.system.os.Environment, opts: Options) res[Pty, Error]
```

run a command through the host command interpreter on a new pseudo-terminal

on linux and darwin this runs `/bin/sh -c <command>`; on windows it runs
`%ComSpec% /s /c "<command>"` verbatim, matching std.process.exec.run_shell.

| Parameter | |
| :--- | :--- |
| `command` | command line for the host shell |
| `envp` | the child's environment, given entries or inherited |
| `opts` | working directory and initial terminal dimensions |
| **returns** | the open Pty, or an error |

### lend

```mach
pub fun lend(rows: u16, cols: u16) res[Pty, Error]
```

open a bare pseudo-terminal pair with no child process, keeping the slave
open until release so external processes can open slave_path(p)

returns Error.io with UNSUPPORTED on windows, where ConPTY has no slave path.

| Parameter | |
| :--- | :--- |
| `rows` | initial terminal rows (> 0) |
| `cols` | initial terminal columns (> 0) |
| **returns** | the open lent Pty, or an error |

### release

```mach
pub fun release(p: *Pty) err[Error]
```

release the held slave descriptor of a lent PTY so the master reaches EOF once
external holders close the slave. safe to call multiple times or on non-lent
PTYs (no-op)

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

### child

```mach
pub fun child(p: *Pty) std.process.exec.Child
```

the child process handle for a spawned PTY (pid 0 when lent or closed)

| Parameter | |
| :--- | :--- |
| `p` | the Pty |
| **returns** | the exec.Child handle |

### read

```mach
pub fun read(p: *Pty, buf: *u8, len: usize) res[usize, Error]
```

read output bytes from the PTY without blocking

returns ok{0} at end-of-file once the child (or all slave holders) has exited
and all buffered output has been drained. returns Error.io with WOULD_BLOCK
when no bytes are currently available and the PTY is still open.

| Parameter | |
| :--- | :--- |
| `p` | the open Pty |
| `buf` | destination buffer |
| `len` | maximum bytes to read |
| **returns** | bytes read (0 at EOF), or the failure |

### wait_read

```mach
pub fun wait_read(p: *Pty, timeout_ms: i64) res[bool, Error]
```

wait until output bytes or EOF are ready to read, or timeout_ms passes

| Parameter | |
| :--- | :--- |
| `p` | the open Pty |
| `timeout_ms` | milliseconds to wait at most (0 to poll, negative to wait indefinitely) |
| **returns** | true when read() is ready (data or EOF), false on timeout, or error |

### waitable

```mach
pub fun waitable(p: *Pty) res[std.system.os.Waitable, Error]
```

return an os.Waitable for multiplexing PTY readability beside other handles

| Parameter | |
| :--- | :--- |
| `p` | the open Pty |
| **returns** | the Waitable (descriptor on POSIX, event handle on Windows), or CLOSED |

### write

```mach
pub fun write(p: *Pty, buf: *u8, len: usize) res[usize, Error]
```

write bytes to the PTY input without blocking

| Parameter | |
| :--- | :--- |
| `p` | the open Pty |
| `buf` | source bytes |
| `len` | bytes to write |
| **returns** | bytes written, or error (WOULD_BLOCK if full on POSIX) |

### write_all

```mach
pub fun write_all(p: *Pty, buf: *u8, len: usize) err[Error]
```

write all len bytes from buf to the PTY, waiting if the buffer fills

| Parameter | |
| :--- | :--- |
| `p` | the open Pty |
| `buf` | source bytes |
| `len` | exact bytes to write |
| **returns** | ok, or the first write/wait failure |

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

send an interrupt (Ctrl-C / SIGINT) to the PTY's foreground process group

| Parameter | |
| :--- | :--- |
| `p` | the open Pty |
| **returns** | ok, or CLOSED / native failure |

### terminate

```mach
pub fun terminate(p: *Pty) err[Error]
```

request the child process group to terminate (SIGTERM on POSIX, job
termination on Windows) without reaping it

| Parameter | |
| :--- | :--- |
| `p` | the open Pty with a spawned child |
| **returns** | ok, or CLOSED / INVALID (lent) / exec failure |

### kill

```mach
pub fun kill(p: *Pty) err[Error]
```

forcefully kill the child process group (SIGKILL on POSIX, job termination on
Windows) without reaping it

| Parameter | |
| :--- | :--- |
| `p` | the open Pty with a spawned child |
| **returns** | ok, or CLOSED / INVALID (lent) / exec failure |

### try_wait

```mach
pub fun try_wait(p: *Pty) res[opt[std.process.exec.ExitStatus], Error]
```

check whether the child has exited without blocking, reaping it if so

| Parameter | |
| :--- | :--- |
| `p` | the open Pty with a spawned child |
| **returns** | some{status} once exited, none while still running, or error |

### wait

```mach
pub fun wait(p: *Pty) res[std.process.exec.ExitStatus, Error]
```

wait for the child process to exit and reap it

| Parameter | |
| :--- | :--- |
| `p` | the open Pty with a spawned child |
| **returns** | the child's ExitStatus, or error |

### close

```mach
pub fun close(p: *Pty) err[Error]
```

close the PTY, releasing all handles and terminating/reaping any unfinished
child. safe to call on an already-closed Pty (no-op)

| Parameter | |
| :--- | :--- |
| `p` | the Pty to close |
| **returns** | ok, or the first cleanup failure |

### reader

```mach
pub fun reader(p: *Pty) std.io.reader.Reader
```

adapt a Pty into a std.io.reader.Reader borrowing p until close

| Parameter | |
| :--- | :--- |
| `p` | open Pty |
| **returns** | Reader whose read yields ok{n}, eof at child exit, or would_block |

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

