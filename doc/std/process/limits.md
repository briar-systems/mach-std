[std](../README.md) / [process](README.md) / **limits**

# std.process.limits

per-process resource limits

the open-file limit bounds how many descriptors a process may hold, so a
server that expects many connections raises it at startup. the limit itself
is read and set through the os contract; this module holds no OS knowledge

Source: [`src/process/limits.mach`](../../../src/process/limits.mach)

Uses types from [`std.io.error`](../io/error.md), [`std.system.os`](../system/os.md).

| Functions | |
| :--- | :--- |
| [`open_files`](#open_files) | read the open-file limit |
| [`set_open_files`](#set_open_files) | set the open-file limit |
| [`raise_open_files`](#raise_open_files) | raise the soft open-file limit as far as this process may, leaving the hard limit unchanged |
| [`locked_memory`](#locked_memory) | read the locked-memory limit in bytes |

---

## Functions

### open_files

```mach
pub fun open_files() res[std.system.os.FileLimit, std.io.error.Error]
```

read the open-file limit

| Parameter | |
| :--- | :--- |
| **returns** | the soft limit in force, the hard limit, and the highest soft limit this process may set, or the failure. UNSUPPORTED where the platform has no such limit |

### set_open_files

```mach
pub fun set_open_files(limit: std.system.os.FileLimit) err[std.io.error.Error]
```

set the open-file limit

a soft limit above the hard one is INVALID, and raising the hard limit
without privilege is PERMISSION. the record's ceiling is ignored

| Parameter | |
| :--- | :--- |
| `limit` | the soft and hard limits to set |
| **returns** | success, or the failure |

### raise_open_files

```mach
pub fun raise_open_files() res[std.system.os.FileLimit, std.io.error.Error]
```

raise the soft open-file limit as far as this process may, leaving the hard
limit unchanged

| Parameter | |
| :--- | :--- |
| **returns** | the limit now in force, or the failure |

### locked_memory

```mach
pub fun locked_memory() res[std.system.os.MemoryLimit, std.io.error.Error]
```

read the locked-memory limit in bytes

| Parameter | |
| :--- | :--- |
| **returns** | the soft and hard limits in force, or the failure. UNSUPPORTED where the platform has no per-process lock limit |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](../system/os/shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](../system/os/shared.md#memorylimit) | the locked-memory limit in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](../system/os/shared.md#constants) | a limit with no bound |

