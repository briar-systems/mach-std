[std](../../README.md) / [process](../README.md) / [pty](README.md) / **darwin**

# std.process.pty.darwin

darwin pseudo-terminal backend (posix_openpt + grantpt + unlockpt + ptsname_r)

Source: [`src/process/pty/darwin.mach`](../../../../src/process/pty/darwin.mach)

Uses types from [`std.process.pty.posix`](posix.md), [`std.process.pty.types`](types.md), [`std.system.os`](../../system/os.md).

| Functions | |
| :--- | :--- |
| [`open_pair`](#open_pair) | open a master/slave PTY pair, sized and unlocked, with O_NONBLOCK and FD_CLOEXEC on master |
| [`spawn_raw`](#spawn_raw) | spawn a child process onto s.slave, closing s.slave in the parent afterward |
| [`resize`](#resize) | resize the PTY window |
| [`interrupt`](#interrupt) | send Ctrl-C / SIGINT to the terminal's foreground process group |
| [`wait_ready`](#wait_ready) | wait for the master PTY to become readable or hang up (EOF), or writable |

---

## Functions

### open_pair

```mach
pub fun open_pair(s: *std.process.pty.posix.State, rows: u16, cols: u16, need_path: bool) err[std.process.pty.types.Error]
```

open a master/slave PTY pair, sized and unlocked, with O_NONBLOCK and
FD_CLOEXEC on master

| Parameter | |
| :--- | :--- |
| `s` | receives the opened master and slave descriptors (and path if need_path) |
| `rows` | initial rows |
| `cols` | initial columns |
| `need_path` | true when caller keeps s.slave_path populated (lend) |
| **returns** | ok, or the native failure |

### spawn_raw

```mach
pub fun spawn_raw(s: *std.process.pty.posix.State, pathname: *u8, argv: **u8, envp: std.system.os.Environment, cwd: *u8) res[i64, std.process.pty.types.Error]
```

spawn a child process onto s.slave, closing s.slave in the parent afterward

| Parameter | |
| :--- | :--- |
| `s` | open PTY pair |
| `pathname` | executable path |
| `argv` | null-terminated arguments |
| `envp` | child environment |
| `cwd` | working directory, or nil to inherit |
| **returns** | child PID, or spawn failure |

### resize

```mach
pub fun resize(s: *std.process.pty.posix.State, rows: u16, cols: u16) err[std.process.pty.types.Error]
```

resize the PTY window

| Parameter | |
| :--- | :--- |
| `s` | open POSIX PTY state |
| `rows` | new rows (> 0) |
| `cols` | new columns (> 0) |
| **returns** | ok, or the ioctl refusal |

### interrupt

```mach
pub fun interrupt(s: *std.process.pty.posix.State, child_pid: i64) err[std.process.pty.types.Error]
```

send Ctrl-C / SIGINT to the terminal's foreground process group

darwin rejects TIOCGPGRP on a master descriptor outside the session, so when
TIOCGPGRP is unavailable and ISIG is active, we send VINTR (typically 0x03)
through the line discipline so the kernel signals the active foreground group.

| Parameter | |
| :--- | :--- |
| `s` | open POSIX PTY state |
| `child_pid` | spawned child pid (0 if lent) |
| **returns** | ok, or the native failure |

### wait_ready

```mach
pub fun wait_ready(s: *std.process.pty.posix.State, for_write: bool, timeout_ms: i64) res[bool, std.process.pty.types.Error]
```

wait for the master PTY to become readable or hang up (EOF), or writable

| Parameter | |
| :--- | :--- |
| `s` | open POSIX PTY state |
| `for_write` | false to wait for read/hangup, true to wait for write |
| `timeout_ms` | milliseconds to wait (\< 0 indefinite, 0 poll) |
| **returns** | true when ready (or EOF/hangup on read), false on timeout, or error |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `State` | `rec` | [`std.process.pty.posix.State`](posix.md#state) | POSIX pseudo-terminal descriptor state |

