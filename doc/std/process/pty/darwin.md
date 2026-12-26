[std](../../README.md) / [process](../README.md) / [pty](README.md) / **darwin**

# std.process.pty.darwin

darwin pseudo-terminal backend (posix_openpt + grantpt + unlockpt + ptsname_r + waitid WNOWAIT)

Source: [`src/process/pty/darwin.mach`](../../../../src/process/pty/darwin.mach)

Uses types from [`std.process.exec`](../exec.md), [`std.process.pty.posix`](posix.md), [`std.process.pty.types`](types.md), [`std.system.os`](../../system/os.md).

| Functions | |
| :--- | :--- |
| [`open`](#open) | open a PTY pair for spawning a child and return SpawnPlacement.pty{slave_fd} |
| [`lend`](#lend) | open a bare lent PTY pair keeping both slave descriptor and slave_path |
| [`resize`](#resize) | resize the PTY window |
| [`wait_child`](#wait_child) | observe whether the child has exited without reaping it (WNOWAIT) so the leader's PID/PGID stay pinned until Pty.close kills the group and reaps |
| [`try_read`](#try_read) | read available bytes from PTY output without blocking |
| [`wait_read`](#wait_read) | wait until PTY output has readable bytes or hangup (EOF), or timeout_ms passes |
| [`close`](#close) | close PtyState, killing the child group and flushing XNU output queues while reaping so ptsclose()/ttywait() cannot hang on an unread OutputState.fd |

---

## Functions

### open

```mach
pub fun open(p: *PtyState, o: *OutputState, rows: u16, cols: u16) res[std.system.os.SpawnPlacement, std.process.pty.types.Error]
```

open a PTY pair for spawning a child and return SpawnPlacement.pty{slave_fd}

| Parameter | |
| :--- | :--- |
| `p` | receives master and slave descriptors |
| `o` | receives duplicated output descriptor |
| `rows` | initial rows (> 0) |
| `cols` | initial columns (> 0) |
| **returns** | SpawnPlacement.pty carrying the slave fd, or failure |

### lend

```mach
pub fun lend(p: *PtyState, o: *OutputState, rows: u16, cols: u16) err[std.process.pty.types.Error]
```

open a bare lent PTY pair keeping both slave descriptor and slave_path

| Parameter | |
| :--- | :--- |
| `p` | receives master, held slave, and slave_path |
| `o` | receives duplicated output descriptor |
| `rows` | initial rows (> 0) |
| `cols` | initial columns (> 0) |
| **returns** | ok, or failure |

### resize

```mach
pub fun resize(p: *PtyState, rows: u16, cols: u16) err[std.process.pty.types.Error]
```

resize the PTY window

| Parameter | |
| :--- | :--- |
| `p` | open PTY control state |
| `rows` | new rows (> 0) |
| `cols` | new columns (> 0) |
| **returns** | ok, or the ioctl refusal |

### wait_child

```mach
pub fun wait_child(p: *PtyState, pid: i64, hang: bool) res[opt[std.process.exec.ExitStatus], std.process.pty.types.Error]
```

observe whether the child has exited without reaping it (WNOWAIT) so the
leader's PID/PGID stay pinned until Pty.close kills the group and reaps

| Parameter | |
| :--- | :--- |
| `p` | PTY control state |
| `pid` | child PID |
| `hang` | true to block until exit, false to poll with WNOHANG |
| **returns** | some{status} once exited, none if still running under !hang, or error |

### try_read

```mach
pub fun try_read(o: *OutputState, buf: *u8, len: usize) res[usize, std.process.pty.types.Error]
```

read available bytes from PTY output without blocking

| Parameter | |
| :--- | :--- |
| `o` | open PTY output state |
| `buf` | destination buffer |
| `len` | maximum bytes to read |
| **returns** | bytes read (0 at EOF), or WOULD_BLOCK / failure |

### wait_read

```mach
pub fun wait_read(o: *OutputState, timeout_ms: i64) res[bool, std.process.pty.types.Error]
```

wait until PTY output has readable bytes or hangup (EOF), or timeout_ms passes

| Parameter | |
| :--- | :--- |
| `o` | open PTY output state |
| `timeout_ms` | milliseconds to wait (\< 0 indefinite, 0 poll) |
| **returns** | true when read() is ready (data or EOF), false on timeout, or error |

### close

```mach
pub fun close(p: *std.process.pty.posix.PtyState, child: std.process.exec.Child, should_reap: bool) res[opt[std.process.exec.ExitStatus], std.process.pty.types.Error]
```

close PtyState, killing the child group and flushing XNU output queues while
reaping so ptsclose()/ttywait() cannot hang on an unread OutputState.fd

| Parameter | |
| :--- | :--- |
| `p` | PTY control state |
| `child` | child process handle |
| `should_reap` | true to kill the child group, flush queues, and reap the leader |
| **returns** | reaped status if should_reap was true, or the first cleanup error |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `PtyState` | `rec` | [`std.process.pty.posix.PtyState`](posix.md#ptystate) | POSIX pseudo-terminal control descriptor state (write, resize, interrupt, lent slave) |
| `OutputState` | `rec` | [`std.process.pty.posix.OutputState`](posix.md#outputstate) | POSIX pseudo-terminal output descriptor state, independent of PtyState so reading and waiting can proceed concurrently with Pty control and close |
| `attach` | `fun` | [`std.process.pty.posix.attach`](posix.md#attach) | finish attaching a spawned child to the PTY by closing the parent's copy of the slave descriptor so EOF occurs once the child exits |
| `abort` | `fun` | [`std.process.pty.posix.abort`](posix.md#abort) | clean up PTY and Output state when a spawn or attach fails |
| `release` | `fun` | [`std.process.pty.posix.release`](posix.md#release) | release the held slave descriptor of a lent PTY pair |
| `slave_path` | `fun` | [`std.process.pty.posix.slave_path`](posix.md#slave_path) | the slave device path of a lent PTY, or "" if none |
| `write` | `fun` | [`std.process.pty.posix.write`](posix.md#write) | write bytes to the master PTY, blocking if the input buffer is full |
| `interrupt` | `fun` | [`std.process.pty.posix.interrupt`](posix.md#interrupt) | write Ctrl-C (0x03) to the terminal input |
| `read` | `fun` | [`std.process.pty.posix.read`](posix.md#read) | read bytes from the PTY output descriptor, blocking until data or EOF arrives |
| `waitable` | `fun` | [`std.process.pty.posix.waitable`](posix.md#waitable) | waitable handle for polling PTY output readability |
| `close_output` | `fun` | [`std.process.pty.posix.close_output`](posix.md#close_output) | close the independent output descriptor without touching PtyState |

