[std](../../README.md) / [process](../README.md) / [pty](README.md) / **posix**

# std.process.pty.posix

shared POSIX pseudo-terminal logic for linux and darwin

Source: [`src/process/pty/posix.mach`](../../../../src/process/pty/posix.mach)

Uses types from [`std.process.exec`](../exec.md), [`std.process.pty.types`](types.md), [`std.system.os`](../../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`PtyState`](#ptystate) | `rec` | POSIX pseudo-terminal control descriptor state (write, resize, interrupt, lent slave) |
| [`OutputState`](#outputstate) | `rec` | POSIX pseudo-terminal output descriptor state, independent of PtyState so reading and waiting can proceed concurrently with Pty control and close |

| Functions | |
| :--- | :--- |
| [`attach`](#attach) | finish attaching a spawned child to the PTY by closing the parent's copy of the slave descriptor so EOF occurs once the child exits |
| [`abort`](#abort) | clean up PTY and Output state when a spawn or attach fails |
| [`slave_path`](#slave_path) | the slave device path of a lent PTY, or "" if none |
| [`read`](#read) | read bytes from the PTY output descriptor, blocking until data or EOF arrives |
| [`write`](#write) | write bytes to the master PTY, blocking if the input buffer is full |
| [`interrupt`](#interrupt) | write Ctrl-C (0x03) to the terminal input |
| [`waitable`](#waitable) | waitable handle for polling PTY output readability |
| [`release`](#release) | release the held slave descriptor of a lent PTY pair |
| [`close_handles`](#close_handles) | close master and any held slave descriptor without closing OutputState.fd |
| [`close`](#close) | close PtyState, killing and reaping the child process group when should_reap is true, without closing OutputState.fd |
| [`close_output`](#close_output) | close the independent output descriptor without touching PtyState |
| [`remaining_ms`](#remaining_ms) | remaining milliseconds until deadline, or 0 if already elapsed |

---

## Types

### PtyState

```mach
pub rec PtyState {
    master:     usize;
    slave:      usize;
    slave_path: [types.SLAVE_PATH_CAP]u8;
}
```

POSIX pseudo-terminal control descriptor state (write, resize, interrupt, lent slave)

| Field | Type | |
| :--- | :--- | :--- |
| `master` | `usize` | master PTY descriptor, os.INVALID_HANDLE when closed |
| `slave` | `usize` | held slave PTY descriptor while spawning or lent, os.INVALID_HANDLE otherwise |
| `slave_path` | `[types.SLAVE_PATH_CAP]u8` | nul-terminated slave device path when lent |

### OutputState

```mach
pub rec OutputState {
    fd: usize;
}
```

POSIX pseudo-terminal output descriptor state, independent of PtyState so
reading and waiting can proceed concurrently with Pty control and close

| Field | Type | |
| :--- | :--- | :--- |
| `fd` | `usize` | duplicated close-on-exec master PTY descriptor, os.INVALID_HANDLE when closed |

## Functions

### attach

```mach
pub fun attach(p: *PtyState, o: *OutputState, pid: i64) err[std.process.pty.types.Error]
```

finish attaching a spawned child to the PTY by closing the parent's copy of
the slave descriptor so EOF occurs once the child exits

| Parameter | |
| :--- | :--- |
| `p` | open PTY control state |
| `o` | open PTY output state |
| `pid` | spawned child PID |
| **returns** | ok, or close failure |

### abort

```mach
pub fun abort(p: *PtyState, o: *OutputState)
```

clean up PTY and Output state when a spawn or attach fails

| Parameter | |
| :--- | :--- |
| `p` | PTY control state |
| `o` | PTY output state |

### slave_path

```mach
pub fun slave_path(p: *PtyState) str
```

the slave device path of a lent PTY, or "" if none

| Parameter | |
| :--- | :--- |
| `p` | PTY control state |
| **returns** | borrowed nul-terminated path valid until close |

### read

```mach
pub fun read(o: *OutputState, buf: *u8, len: usize) res[usize, std.process.pty.types.Error]
```

read bytes from the PTY output descriptor, blocking until data or EOF arrives

maps both 0 and EIO (linux / darwin master EOF when all slaves close) to ok{0}.

| Parameter | |
| :--- | :--- |
| `o` | open PTY output state |
| `buf` | destination buffer |
| `len` | maximum bytes to read |
| **returns** | bytes read (0 at EOF), or the native failure |

### write

```mach
pub fun write(p: *PtyState, buf: *u8, len: usize) res[usize, std.process.pty.types.Error]
```

write bytes to the master PTY, blocking if the input buffer is full

| Parameter | |
| :--- | :--- |
| `p` | open PTY control state |
| `buf` | source bytes |
| `len` | bytes to write |
| **returns** | bytes accepted, or the failure |

### interrupt

```mach
pub fun interrupt(p: *PtyState) err[std.process.pty.types.Error]
```

write Ctrl-C (0x03) to the terminal input

| Parameter | |
| :--- | :--- |
| `p` | open PTY control state |
| **returns** | ok, or write failure |

### waitable

```mach
pub fun waitable(o: *OutputState) std.system.os.Waitable
```

waitable handle for polling PTY output readability

| Parameter | |
| :--- | :--- |
| `o` | PTY output state |
| **returns** | the Waitable wrapping the output descriptor |

### release

```mach
pub fun release(p: *PtyState) err[std.process.pty.types.Error]
```

release the held slave descriptor of a lent PTY pair

| Parameter | |
| :--- | :--- |
| `p` | PTY control state |
| **returns** | ok, or the close failure |

### close_handles

```mach
pub fun close_handles(p: *PtyState) err[std.process.pty.types.Error]
```

close master and any held slave descriptor without closing OutputState.fd

| Parameter | |
| :--- | :--- |
| `p` | PTY control state |
| **returns** | ok, or the first close failure |

### close

```mach
pub fun close(p: *PtyState, child: std.process.exec.Child, should_reap: bool) res[opt[std.process.exec.ExitStatus], std.process.pty.types.Error]
```

close PtyState, killing and reaping the child process group when should_reap
is true, without closing OutputState.fd

| Parameter | |
| :--- | :--- |
| `p` | PTY control state |
| `child` | child process handle |
| `should_reap` | true to kill the child group and reap the leader |
| **returns** | reaped status if should_reap was true, or the first cleanup error |

### close_output

```mach
pub fun close_output(o: *OutputState) err[std.process.pty.types.Error]
```

close the independent output descriptor without touching PtyState

| Parameter | |
| :--- | :--- |
| `o` | PTY output state |
| **returns** | ok, or close failure |

### remaining_ms

```mach
pub fun remaining_ms(start: std.system.os.Timespec, timeout_ms: i64) i64
```

remaining milliseconds until deadline, or 0 if already elapsed

| Parameter | |
| :--- | :--- |
| `start` | monotonic start timestamp |
| `timeout_ms` | original total timeout in milliseconds (> 0) |
| **returns** | remaining milliseconds (0 when expired) |

