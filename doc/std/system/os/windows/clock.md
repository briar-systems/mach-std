[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **clock**

# std.system.os.windows.clock

the realtime and monotonic clocks, sleeping and the FILETIME conversion

Source: [`src/system/os/windows/clock.mach`](../../../../../src/system/os/windows/clock.mach)

| Type | | |
| :--- | :--- | :--- |
| [`timespec`](#timespec) | `rec` | a time as clock_gettime reports it |

| Functions | |
| :--- | :--- |
| [`Sleep`](#sleep) | suspend the calling thread for a number of milliseconds |
| [`filetime_to_unix`](#filetime_to_unix) | FILETIME to unix seconds + nanoseconds |
| [`sleep`](#sleep-1) | suspend execution for the given number of nanoseconds |
| [`clock_gettime`](#clock_gettime) | read a clock |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `CLOCK_REALTIME` | `i32` | `0` | clock ids |
| `CLOCK_MONOTONIC` | `i32` | `1` |  |

## Types

### timespec

```mach
pub rec timespec {
    tv_sec:  i64;
    tv_nsec: i64;
}
```

a time as clock_gettime reports it

| Field | Type | |
| :--- | :--- | :--- |
| `tv_sec` | `i64` | whole seconds |
| `tv_nsec` | `i64` | nanoseconds past tv_sec, below one second |

## Functions

### Sleep

```mach
#[library("kernel32")]
pub ext fun Sleep(p0: u32)
```

suspend the calling thread for a number of milliseconds

### filetime_to_unix

```mach
pub fun filetime_to_unix(ft: FILETIME, sec: *i64, nsec: *i64)
```

FILETIME to unix seconds + nanoseconds

### sleep

```mach
pub fun sleep(nsec: i64)
```

suspend execution for the given number of nanoseconds

| Parameter | |
| :--- | :--- |
| `nsec` | nanoseconds to sleep |

### clock_gettime

```mach
pub fun clock_gettime(clock_id: i32, ts: *timespec) i64
```

read a clock. CLOCK_MONOTONIC reads the performance counter and any other id
the system wall clock

| Parameter | |
| :--- | :--- |
| `clock_id` | the CLOCK_ id |
| `ts` | filled on success |
| **returns** | 0, or EIO when the performance counter has no frequency |

