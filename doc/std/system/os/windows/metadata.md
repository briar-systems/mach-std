[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **metadata**

# std.system.os.windows.metadata

reading an object's stat record, checking access to it and setting its mode

Source: [`src/system/os/windows/metadata.mach`](../../../../../src/system/os/windows/metadata.mach)

| Type | | |
| :--- | :--- | :--- |
| [`stat_t`](#stat_t) | `rec` | file metadata in the posix layout os.mach reads, filled from the windows file information by stat, stat_path and their native forms |

| Functions | |
| :--- | :--- |
| [`set_mode`](#set_mode) | an owner-only mode is enforced with a protected dacl granting only the current user, who also becomes the owner |
| [`set_mode_at`](#set_mode_at) | the same mapping as set_mode, for the object named relative to dirfd |
| [`set_mode_at_native`](#set_mode_at_native) | set_mode_at for a nul-terminated UTF-16 name, the units unchanged |
| [`stat`](#stat) | read the metadata of the object fd holds |
| [`stat_handle`](#stat_handle) | the metadata of the object a raw handle holds |
| [`stat_mode`](#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| [`stat_birth`](#stat_birth) | the birth time of a stat record, which stat fills from ftCreationTime |
| [`stat_path`](#stat_path) | stat_path_native for a UTF-8 path, converted once |
| [`stat_path_native`](#stat_path_native) | stat_path for a nul-terminated UTF-16 name, the units unchanged |
| [`access`](#access) | check a UTF-8 path relative to dirfd by reading it as stat_path does |
| [`access_native`](#access_native) | access for a nul-terminated UTF-16 name, the units unchanged |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `X_OK` | `i32` | `1` | the access mode that asks whether a file may be executed |
| `S_IFMT` | `u32` | `0o170000` | stat mode file types |
| `S_IFDIR` | `u32` | `0o040000` |  |
| `S_IFREG` | `u32` | `0o100000` |  |
| `S_IFLNK` | `u32` | `0o120000` |  |

## Types

### stat_t

```mach
pub rec stat_t {
    st_dev:        u64;
    st_ino:        u64;
    st_nlink:      u64;
    st_mode:       u32;
    st_uid:        u32;
    st_gid:        u32;
    pad0:          i32;
    st_rdev:       u64;
    st_size:       i64;
    st_blksize:    i64;
    st_blocks:     i64;
    st_atime:      i64;
    st_atime_nsec: i64;
    st_mtime:      i64;
    st_mtime_nsec: i64;
    st_ctime:      i64;
    st_ctime_nsec: i64;
    _reserved0:    i64;
    _reserved1:    i64;
    _reserved2:    i64;
}
```

file metadata in the posix layout os.mach reads, filled from the windows
file information by stat, stat_path and their native forms

| Field | Type | |
| :--- | :--- | :--- |
| `st_dev` | `u64` | the volume serial number |
| `st_ino` | `u64` | the file index |
| `st_nlink` | `u64` | the link count |
| `st_mode` | `u32` | the S_IF type bits and the permission bits: 0o777 for a reparse point, else the owner bits an owner-only protected dacl enforces or a conventional default, with the write bits cleared for a read-only file |
| `st_uid` | `u32` | always 0 |
| `st_gid` | `u32` | always 0 |
| `pad0` | `i32` | padding |
| `st_rdev` | `u64` | always 0 |
| `st_size` | `i64` | the size in bytes |
| `st_blksize` | `i64` | always 4096 |
| `st_blocks` | `i64` | the size in 512-byte blocks, rounded up |
| `st_atime` | `i64` | last access, unix seconds |
| `st_atime_nsec` | `i64` | last access, nanoseconds past st_atime |
| `st_mtime` | `i64` | last write, unix seconds |
| `st_mtime_nsec` | `i64` | last write, nanoseconds past st_mtime |
| `st_ctime` | `i64` | creation time, unix seconds |
| `st_ctime_nsec` | `i64` | creation time, nanoseconds past st_ctime |
| `_reserved0` | `i64` | unused |
| `_reserved1` | `i64` | unused |
| `_reserved2` | `i64` | unused |

## Functions

### set_mode

```mach
pub fun set_mode(fd: i32, mode: i32) i64
```

an owner-only mode is enforced with a protected dacl granting only the
current user, who also becomes the owner. any other mode has no faithful
windows form, since access control has no group or other split, so it
returns ENOTSUP and leaves the object unchanged

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `mode` | the permission bits |
| **returns** | 0, or a negative native code |

### set_mode_at

```mach
pub fun set_mode_at(dirfd: i32, name: *u8, mode: i32) i64
```

the same mapping as set_mode, for the object named relative to dirfd. a
reparse point is refused rather than followed

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `name` | the name |
| `mode` | the permission bits |
| **returns** | 0, or a negative native code |

### set_mode_at_native

```mach
pub fun set_mode_at_native(dirfd: i32, name: *u16, mode: i32) i64
```

set_mode_at for a nul-terminated UTF-16 name, the units unchanged

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `name` | the name |
| `mode` | the permission bits |
| **returns** | 0, or a negative native code |

### stat

```mach
pub fun stat(fd: i32, st: *stat_t) i64
```

read the metadata of the object fd holds

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `st` | filled on success |
| **returns** | 0, or a negative native code |

### stat_handle

```mach
pub fun stat_handle(h: isize, st: *stat_t) i64
```

the metadata of the object a raw handle holds

| Parameter | |
| :--- | :--- |
| `h` | the handle |
| `st` | filled on success |
| **returns** | 0, or a negative native code |

### stat_mode

```mach
pub fun stat_mode(st: *stat_t) u32
```

read the type/permission bits from a filled stat buffer as a 32-bit word

st_mode is 32-bit in the synthesized windows stat_t. the accessor exists so
portable callers read the mode uniformly across platforms (darwin's is 16-bit).

| Parameter | |
| :--- | :--- |
| `st` | pointer to a filled stat_t |
| **returns** | the raw mode bits, widened to 32 bits |

### stat_birth

```mach
pub fun stat_birth(st: *stat_t, sec: *i64, nsec: *i64) bool
```

the birth time of a stat record, which stat fills from ftCreationTime

| Parameter | |
| :--- | :--- |
| `st` | pointer to a filled stat_t |
| `sec` | receives unix seconds |
| `nsec` | receives nanoseconds past sec |
| **returns** | true, windows records a creation time for every file |

### stat_path

```mach
pub fun stat_path(dirfd: i32, path: *u8, st: *stat_t, flags: i32) i64
```

stat_path_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves path, or AT_FDCWD |
| `path` | the path, nul-terminated UTF-8 |
| `st` | filled on success |
| `flags` | AT_ flags |
| **returns** | 0, or a negative native code |

### stat_path_native

```mach
pub fun stat_path_native(dirfd: i32, path: *u16, st: *stat_t, flags: i32) i64
```

stat_path for a nul-terminated UTF-16 name, the units unchanged

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `path` | the path |
| `st` | receives the metadata |
| `flags` | AT_ flags |
| **returns** | 0, or a negative native code |

### access

```mach
pub fun access(dirfd: i32, path: *u8, mode: i32, flags: i32) i64
```

check a UTF-8 path relative to dirfd by reading it as stat_path does

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves path, or AT_FDCWD |
| `path` | the path, nul-terminated UTF-8 |
| `mode` | ignored |
| `flags` | passed to stat_path |
| **returns** | 0, or stat_path's negative native code |

### access_native

```mach
pub fun access_native(dirfd: i32, path: *u16, mode: i32, flags: i32) i64
```

access for a nul-terminated UTF-16 name, the units unchanged

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `path` | the path |
| `mode` | ignored, the path is checked as stat_path reads it |
| `flags` | AT_ flags |
| **returns** | 0, or a negative native code |

