[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **errors**

# std.system.os.windows.errors

the negated errno codes the windows backend answers with, and the one mapping
to them from a Win32, Winsock or NTSTATUS error

Source: [`src/system/os/windows/errors.mach`](../../../../../src/system/os/windows/errors.mach)

| Functions | |
| :--- | :--- |
| [`win32_error`](#win32_error) | a Win32 or Winsock error as a negated POSIX errno, EIO for one with no row |
| [`last_error`](#last_error) | the calling thread's last Win32 error as a negated POSIX errno, for a consumer that binds a kernel32 call of its own (std.terminal.windows) |
| [`ntstatus_error`](#ntstatus_error) | an NTSTATUS as a negated errno, by way of the Win32 error it maps to |
| [`error_message`](#error_message) | the text for a negated errno code, "unknown error" for one with none |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `ECONNREFUSED` | `i64` | `-111` | the socket and cancellation codes |
| `ETIMEDOUT` | `i64` | `-110` |  |
| `ECONNRESET` | `i64` | `-104` |  |
| `ECONNABORTED` | `i64` | `-103` |  |
| `ENETUNREACH` | `i64` | `-101` |  |
| `EADDRINUSE` | `i64` | `-98` |  |
| `EHOSTUNREACH` | `i64` | `-113` |  |
| `ENOTCONN` | `i64` | `-107` |  |
| `EINPROGRESS` | `i64` | `-115` |  |
| `ENOTSOCK` | `i64` | `-88` |  |
| `ECANCELED` | `i64` | `-125` |  |
| `EPERM` | `i64` | `-1` | the negated errno codes |
| `ENOENT` | `i64` | `-2` |  |
| `ESRCH` | `i64` | `-3` |  |
| `EINTR` | `i64` | `-4` |  |
| `EIO` | `i64` | `-5` |  |
| `ENXIO` | `i64` | `-6` |  |
| `E2BIG` | `i64` | `-7` |  |
| `ENOEXEC` | `i64` | `-8` |  |
| `EBADF` | `i64` | `-9` |  |
| `ECHILD` | `i64` | `-10` |  |
| `EAGAIN` | `i64` | `-11` |  |
| `ENOMEM` | `i64` | `-12` |  |
| `EACCES` | `i64` | `-13` |  |
| `EFAULT` | `i64` | `-14` |  |
| `EBUSY` | `i64` | `-16` |  |
| `EEXIST` | `i64` | `-17` |  |
| `EXDEV` | `i64` | `-18` |  |
| `ENODEV` | `i64` | `-19` |  |
| `ENOTDIR` | `i64` | `-20` |  |
| `EISDIR` | `i64` | `-21` |  |
| `EINVAL` | `i64` | `-22` |  |
| `ENFILE` | `i64` | `-23` |  |
| `EMFILE` | `i64` | `-24` |  |
| `ETXTBSY` | `i64` | `-26` |  |
| `ENOSPC` | `i64` | `-28` |  |
| `ESPIPE` | `i64` | `-29` |  |
| `EROFS` | `i64` | `-30` |  |
| `EPIPE` | `i64` | `-32` |  |
| `ENAMETOOLONG` | `i64` | `-36` |  |
| `ENOTEMPTY` | `i64` | `-39` |  |
| `ELOOP` | `i64` | `-40` |  |
| `ENOTSUP` | `i64` | `-95` |  |
| `ENOSYS` | `i64` | `-38` |  |
| `ERANGE` | `i64` | `-34` |  |
| `EINTR_MAX_RETRIES` | `usize` | `8` | how many times an interrupted call is retried |

## Functions

### win32_error

```mach
pub fun win32_error(err: u32) i64
```

a Win32 or Winsock error as a negated POSIX errno, EIO for one with no row

### last_error

```mach
pub fun last_error() i64
```

the calling thread's last Win32 error as a negated POSIX errno, for a
consumer that binds a kernel32 call of its own (std.terminal.windows)

| Parameter | |
| :--- | :--- |
| **returns** | the negative code |

### ntstatus_error

```mach
pub fun ntstatus_error(status: i32) i64
```

an NTSTATUS as a negated errno, by way of the Win32 error it maps to

| Parameter | |
| :--- | :--- |
| `status` | the NTSTATUS |
| **returns** | the negative code |

### error_message

```mach
pub fun error_message(code: i64) str
```

the text for a negated errno code, "unknown error" for one with none

| Parameter | |
| :--- | :--- |
| `code` | the negative code |
| **returns** | static text |

