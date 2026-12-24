[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **identity**

# std.system.os.windows.identity

the identity of the object a handle or a path names, and retaining it

Source: [`src/system/os/windows/identity.mach`](../../../../../src/system/os/windows/identity.mach)

Uses types from [`std.system.file_identity`](../../file_identity.md).

| Functions | |
| :--- | :--- |
| [`handle_identity`](#handle_identity) | the identity of the object a native handle holds |
| [`file_identity`](#file_identity) | the identity of the object fd holds, as handle_identity takes it |
| [`stat_identity`](#stat_identity) | the metadata and the identity of the object a descriptor holds two queries, as the kernel's file ids are wider than what its metadata carries |
| [`retain_identity_at`](#retain_identity_at) | retain_identity_at_native for a UTF-8 path, converted once |
| [`retain_identity_at_native`](#retain_identity_at_native) | retain_identity_at for a nul-terminated UTF-16 name, the units unchanged |
| [`identity_at`](#identity_at) | identity_at_native for a UTF-8 path, converted once |
| [`identity_at_native`](#identity_at_native) | identity_at for a nul-terminated UTF-16 name, the units unchanged |

---

## Functions

### handle_identity

```mach
pub fun handle_identity(handle: isize, out: *std.system.file_identity.Identity) i64
```

the identity of the object a native handle holds. a volume that opens files
by id gives its stable file id (WINDOWS_LOCAL). any other local volume, such
as fat or exfat, gives its 64-bit file index, which names the directory entry
rather than the file (WINDOWS_ENTRY, see file_identity.lasting)

| Parameter | |
| :--- | :--- |
| `handle` | an open native handle, borrowed |
| `out` | filled on success |
| **returns** | 0, ENOTSUP on a remote volume, or a negative native code |

### file_identity

```mach
pub fun file_identity(fd: i32, out: *std.system.file_identity.Identity) i64
```

the identity of the object fd holds, as handle_identity takes it

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `out` | filled on success |
| **returns** | 0, ENOTSUP on a remote volume, or a negative native code |

### stat_identity

```mach
pub fun stat_identity(fd: i32, st: *stat_t, out: *std.system.file_identity.Identity) i64
```

the metadata and the identity of the object a descriptor holds
two queries, as the kernel's file ids are wider than what its metadata carries.
the descriptor stays locked across both, so they answer for one object

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `st` | filled with the metadata on success |
| `out` | receives the identity on success |
| **returns** | 0 on success, or a negative native code |

### retain_identity_at

```mach
pub fun retain_identity_at(dirfd: i32, path: *u8, access: std.system.file_identity.Access, out: *std.system.file_identity.Identity) i64
```

retain_identity_at_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves path, or AT_FDCWD |
| `path` | the path, nul-terminated UTF-8 |
| `access` | what the retained descriptor may be used for |
| `out` | receives the identity |
| **returns** | the retained descriptor, or a negative native code |

### retain_identity_at_native

```mach
pub fun retain_identity_at_native(dirfd: i32, path: *u16, access: std.system.file_identity.Access, out: *std.system.file_identity.Identity) i64
```

retain_identity_at for a nul-terminated UTF-16 name, the units unchanged

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `path` | the path |
| `access` | what the retained descriptor may be used for |
| `out` | receives the result |
| **returns** | the descriptor, for the caller to close, or a negative native code |

### identity_at

```mach
pub fun identity_at(dirfd: i32, path: *u8, out: *std.system.file_identity.Identity) i64
```

identity_at_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves path, or AT_FDCWD |
| `path` | the path, nul-terminated UTF-8 |
| `out` | receives the identity |
| **returns** | 0, or a negative native code |

### identity_at_native

```mach
pub fun identity_at_native(dirfd: i32, path: *u16, out: *std.system.file_identity.Identity) i64
```

identity_at for a nul-terminated UTF-16 name, the units unchanged

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `path` | the path |
| `out` | receives the result |
| **returns** | 0, or a negative native code |

