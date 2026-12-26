[std](../../README.md) / [process](../README.md) / [pty](README.md) / **posix**

# std.process.pty.posix

shared POSIX pseudo-terminal logic for linux and darwin

Source: [`src/process/pty/posix.mach`](../../../../src/process/pty/posix.mach)

Uses types from [`std.process.pty.types`](types.md), [`std.system.os`](../../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`State`](#state) | `rec` | POSIX pseudo-terminal descriptor state |

| Functions | |
| :--- | :--- |
| [`set_nonblocking_fd`](#set_nonblocking_fd) | enable O_NONBLOCK on a master PTY descriptor |
| [`read`](#read) | read bytes from the master PTY without blocking |
| [`write`](#write) | write bytes to the master PTY without blocking |
| [`waitable`](#waitable) | waitable handle for polling the master PTY for readability |
| [`release`](#release) | release the held slave descriptor of a lent PTY pair |
| [`close`](#close) | close both master and any held slave descriptor |
| [`remaining_ms`](#remaining_ms) | remaining milliseconds until deadline, or 0 if already elapsed |

---

## Types

### State

```mach
pub rec State {
    master:     usize;
    slave:      usize;
    slave_path: [128]u8;
}
```

POSIX pseudo-terminal descriptor state

| Field | Type | |
| :--- | :--- | :--- |
| `master` | `usize` | master PTY descriptor, os.INVALID_HANDLE when closed |
| `slave` | `usize` | held slave PTY descriptor for lent pairs, os.INVALID_HANDLE otherwise |
| `slave_path` | `[128]u8` | nul-terminated slave device path when lent |

## Functions

### set_nonblocking_fd

```mach
pub fun set_nonblocking_fd(fd: i32) i64
```

enable O_NONBLOCK on a master PTY descriptor

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| **returns** | 0, or a negative errno |

### read

```mach
pub fun read(s: *State, buf: *u8, len: usize) res[usize, std.process.pty.types.Error]
```

read bytes from the master PTY without blocking

returns ok{0} at end-of-file (once the slave side has closed and all buffered
output is drained: linux reports EIO at EOF on a PTY master, darwin reports 0
or EIO). returns WOULD_BLOCK when the slave is still open and nothing is queued.

| Parameter | |
| :--- | :--- |
| `s` | the POSIX PTY state |
| `buf` | destination buffer |
| `len` | maximum bytes to read |
| **returns** | bytes read (0 at EOF), or the failure |

### write

```mach
pub fun write(s: *State, buf: *u8, len: usize) res[usize, std.process.pty.types.Error]
```

write bytes to the master PTY without blocking

| Parameter | |
| :--- | :--- |
| `s` | the POSIX PTY state |
| `buf` | source bytes |
| `len` | bytes to write |
| **returns** | bytes accepted, or the failure (WOULD_BLOCK when the input buffer is full) |

### waitable

```mach
pub fun waitable(s: *State) std.system.os.Waitable
```

waitable handle for polling the master PTY for readability

| Parameter | |
| :--- | :--- |
| `s` | the POSIX PTY state |
| **returns** | the Waitable wrapping the master descriptor |

### release

```mach
pub fun release(s: *State) err[std.process.pty.types.Error]
```

release the held slave descriptor of a lent PTY pair

| Parameter | |
| :--- | :--- |
| `s` | the POSIX PTY state |
| **returns** | ok, or the close failure |

### close

```mach
pub fun close(s: *State) err[std.process.pty.types.Error]
```

close both master and any held slave descriptor

| Parameter | |
| :--- | :--- |
| `s` | the POSIX PTY state |
| **returns** | ok, or the first close failure |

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

