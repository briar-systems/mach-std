[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **process**

# std.system.os.windows.process

this process: ending it, its id and limits, console control events and signals

Source: [`src/system/os/windows/process.mach`](../../../../../src/system/os/windows/process.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Type | | |
| :--- | :--- | :--- |
| [`SignalAction`](#signalaction) | `rec` | a signal's disposition, which windows has none of |

| Functions | |
| :--- | :--- |
| [`terminate`](#terminate) | end the process with the low 32 bits of code as its exit code, never returning |
| [`abort`](#abort) | end the process with exit code 255, never returning |
| [`getpid`](#getpid) | return the current process ID |
| [`open_file_limit`](#open_file_limit) | windows has no settable per-process descriptor limit: handles are bounded by kernel memory, so neither query nor set has a faithful answer |
| [`set_open_file_limit`](#set_open_file_limit) | windows has no settable descriptor limit |
| [`locked_memory_limit`](#locked_memory_limit) | windows bounds VirtualLock by process working set rather than a fixed rlimit |
| [`signal_install`](#signal_install) | windows delivers no signals |
| [`signal_restore`](#signal_restore) | windows delivers no signals |
| [`signal_ignored`](#signal_ignored) | windows delivers no signals |
| [`console_watch`](#console_watch) | have the console's control events call handler, which is asked before any installed earlier |
| [`console_unwatch`](#console_unwatch) | stop the console's control events from calling a handler console_watch took |
| [`ignore_sigpipe`](#ignore_sigpipe) | ignore SIGPIPE for this process |
| [`running_under_wine`](#running_under_wine) | detect whether the process is running under the wine windows compatibility layer rather than on genuine windows |

---

## Types

### SignalAction

```mach
pub rec SignalAction {
    unused: u8;
}
```

a signal's disposition, which windows has none of

| Field | Type | |
| :--- | :--- | :--- |
| `unused` | `u8` | nothing is kept |

## Functions

### terminate

```mach
#[noreturn]
pub fun terminate(code: i64)
```

end the process with the low 32 bits of code as its exit code, never returning

| Parameter | |
| :--- | :--- |
| `code` | the exit code |

### abort

```mach
#[cold]
#[noreturn]
pub fun abort()
```

end the process with exit code 255, never returning

### getpid

```mach
pub fun getpid() i64
```

return the current process ID

| Parameter | |
| :--- | :--- |
| **returns** | process ID |

### open_file_limit

```mach
pub fun open_file_limit(out: *std.system.os.shared.FileLimit) i64
```

windows has no settable per-process descriptor limit: handles are bounded by
kernel memory, so neither query nor set has a faithful answer

| Parameter | |
| :--- | :--- |
| `out` | unused |
| **returns** | ENOTSUP |

### set_open_file_limit

```mach
pub fun set_open_file_limit(limit: std.system.os.shared.FileLimit) i64
```

windows has no settable descriptor limit

| Parameter | |
| :--- | :--- |
| `limit` | the limit, ignored |
| **returns** | always ENOTSUP |

### locked_memory_limit

```mach
pub fun locked_memory_limit(out: *std.system.os.shared.MemoryLimit) i64
```

windows bounds VirtualLock by process working set rather than a fixed rlimit

| Parameter | |
| :--- | :--- |
| `out` | left as it is |
| **returns** | always ENOTSUP |

### signal_install

```mach
pub fun signal_install(signal: i32, handler: usize, blocked: u64, restart: bool, previous: *SignalAction) i64
```

windows delivers no signals

| Parameter | |
| :--- | :--- |
| `signal` | unused |
| `handler` | unused |
| `blocked` | unused |
| `restart` | unused |
| `previous` | left as it is |
| **returns** | always ENOTSUP |

### signal_restore

```mach
pub fun signal_restore(signal: i32, previous: *SignalAction) i64
```

windows delivers no signals

| Parameter | |
| :--- | :--- |
| `signal` | unused |
| `previous` | unused |
| **returns** | always ENOTSUP |

### signal_ignored

```mach
pub fun signal_ignored(signal: i32) i64
```

windows delivers no signals

| Parameter | |
| :--- | :--- |
| `signal` | unused |
| **returns** | always ENOTSUP |

### console_watch

```mach
pub fun console_watch(handler: usize) i64
```

have the console's control events call handler, which is asked before any
installed earlier

| Parameter | |
| :--- | :--- |
| `handler` | a platform-convention fun(i32) i32 taking the CTRL_*_EVENT code, on a thread the system starts for it, and answering 0 to pass the event on |
| **returns** | 0, or the native code of the refusal |

### console_unwatch

```mach
pub fun console_unwatch(handler: usize) i64
```

stop the console's control events from calling a handler console_watch took

| Parameter | |
| :--- | :--- |
| `handler` | the handler |
| **returns** | 0, or the native code of the refusal |

### ignore_sigpipe

```mach
pub fun ignore_sigpipe() i64
```

ignore SIGPIPE for this process

windows does not deliver SIGPIPE for a broken pipe, so this portable surface
is a no-op. writes already report EPIPE through their normal error return.

| Parameter | |
| :--- | :--- |
| **returns** | always 0 |

### running_under_wine

```mach
pub fun running_under_wine() bool
```

detect whether the process is running under the wine
windows compatibility layer rather than on genuine windows.

probes ntdll for the wine-only `wine_get_version` export, the canonical
wine marker. it is absent on real windows. ntdll is always mapped into a
win32 process, so GetModuleHandleA resolves it without a load.

| Parameter | |
| :--- | :--- |
| **returns** | true under wine, false on genuine windows |

