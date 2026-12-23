[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **entry**

# std.system.os.windows.entry

creating, removing and renaming directory entries, and the publication
guarantees a volume gives for them

Source: [`src/system/os/windows/entry.mach`](../../../../../src/system/os/windows/entry.mach)

| Functions | |
| :--- | :--- |
| [`make_dir_utf8`](#make_dir_utf8) | make a directory at a UTF-8 path with mode 0o777, which keeps the inherited access control |
| [`remove_file_utf8`](#remove_file_utf8) | delete the file a UTF-8 path names, through DeleteFileW |
| [`remove_dir_utf8`](#remove_dir_utf8) | remove the empty directory a UTF-8 path names, through RemoveDirectoryW |
| [`volume_attributes`](#volume_attributes) | the file system attribute flags of the volume holding handle |
| [`publication_capabilities`](#publication_capabilities) | the publication guarantees the volume holding fd gives: all three on a local ntfs volume with posix unlink and rename, claims alone on another local ntfs or refs volume, and none on a remote or other volume |
| [`rename_relative_utf8`](#rename_relative_utf8) | rename_relative_native for UTF-8 components, each converted once |
| [`rename_relative_native`](#rename_relative_native) | rename one wide component to another between pinned directory descriptors |
| [`unlink_force`](#unlink_force) | unlink a UTF-8 path relative to a directory descriptor, overriding the read-only attribute where the volume has posix delete semantics |
| [`unlink_force_native`](#unlink_force_native) | unlink_force for a nul-terminated UTF-16 name, the units unchanged |
| [`unlink`](#unlink) | unlink_native for a UTF-8 path, converted once |
| [`unlink_native`](#unlink_native) | remove a nul-terminated UTF-16 path as given, the units unchanged |
| [`rename`](#rename) | rename_native for UTF-8 paths, each converted once |
| [`rename_native`](#rename_native) | rename for nul-terminated UTF-16 names, the units unchanged |
| [`make_dir`](#make_dir) | make_dir_native for a UTF-8 path, converted once |
| [`make_dir_native`](#make_dir_native) | make_dir for a nul-terminated UTF-16 name, the units unchanged |

---

## Functions

### make_dir_utf8

```mach
pub fun make_dir_utf8(path: *u8) i64
```

make a directory at a UTF-8 path with mode 0o777, which keeps the inherited
access control

| Parameter | |
| :--- | :--- |
| `path` | the path, nul-terminated UTF-8 |
| **returns** | 0, or a negative native code |

### remove_file_utf8

```mach
pub fun remove_file_utf8(path: *u8) i64
```

delete the file a UTF-8 path names, through DeleteFileW

| Parameter | |
| :--- | :--- |
| `path` | the path, nul-terminated UTF-8 |
| **returns** | 0, or a negative native code |

### remove_dir_utf8

```mach
pub fun remove_dir_utf8(path: *u8) i64
```

remove the empty directory a UTF-8 path names, through RemoveDirectoryW

| Parameter | |
| :--- | :--- |
| `path` | the path, nul-terminated UTF-8 |
| **returns** | 0, or a negative native code |

### volume_attributes

```mach
pub fun volume_attributes(query: NtVolumeInformationFun, handle: isize, out: *u32) i64
```

the file system attribute flags of the volume holding handle

| Parameter | |
| :--- | :--- |
| `query` | NtQueryVolumeInformationFile |
| `handle` | an open handle on the volume, borrowed |
| `out` | receives the FILE_SUPPORTS_* and other attribute flags |
| **returns** | 0, or a negative native code |

### publication_capabilities

```mach
pub fun publication_capabilities(fd: i32) i64
```

the publication guarantees the volume holding fd gives: all three on a local
ntfs volume with posix unlink and rename, claims alone on another local ntfs
or refs volume, and none on a remote or other volume

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| **returns** | a mask of the PUBLICATION_* flags, or a negative native code |

### rename_relative_utf8

```mach
pub fun rename_relative_utf8(olddir: i32, oldpath: *u8, oldpath_length: usize, newdir: i32, newpath: *u8, newpath_length: usize) i64
```

rename_relative_native for UTF-8 components, each converted once

| Parameter | |
| :--- | :--- |
| `olddir` | the open directory of the entry |
| `oldpath` | its name, one UTF-8 component |
| `oldpath_length` | the length of oldpath in bytes |
| `newdir` | the open directory it moves to |
| `newpath` | its new name, one UTF-8 component |
| `newpath_length` | the length of newpath in bytes |
| **returns** | 0, or a negative native code |

### rename_relative_native

```mach
pub fun rename_relative_native(olddir: i32, old_name: *u16, old_length: usize, newdir: i32, new_name: *u16, new_length: usize) i64
```

rename one wide component to another between pinned directory descriptors

| Parameter | |
| :--- | :--- |
| `olddir` | the directory descriptor that resolves the old name |
| `old_name` | the entry, a single component |
| `old_length` | its units |
| `newdir` | the directory descriptor that resolves the new name |
| `new_name` | its new name, a single component |
| `new_length` | its units |
| **returns** | 0, or a negative native code |

### unlink_force

```mach
pub fun unlink_force(dirfd: i32, path: *u8, flags: i32) i64
```

unlink a UTF-8 path relative to a directory descriptor, overriding the
read-only attribute where the volume has posix delete semantics

| Parameter | |
| :--- | :--- |
| `dirfd` | a directory descriptor, never AT_FDCWD |
| `path` | the path, nul-terminated UTF-8 |
| `flags` | AT_REMOVEDIR to remove a directory, or 0 |
| **returns** | 0, ENOTSUP for a read-only file the volume cannot delete that way, or a negative native code |

### unlink_force_native

```mach
pub fun unlink_force_native(dirfd: i32, path: *u16, flags: i32) i64
```

unlink_force for a nul-terminated UTF-16 name, the units unchanged

| Parameter | |
| :--- | :--- |
| `dirfd` | an open directory, never AT_FDCWD |
| `path` | the entry's path below it |
| `flags` | AT_REMOVEDIR for a directory, 0 for anything else |
| **returns** | 0, or a negative native code |

### unlink

```mach
pub fun unlink(dirfd: i32, path: *u8, flags: i32) i64
```

unlink_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory a relative path starts from, or AT_FDCWD |
| `path` | the entry's path, nul-terminated UTF-8 |
| `flags` | AT_REMOVEDIR for a directory, 0 for anything else |
| **returns** | 0, EISDIR or ENOTDIR for the other kind, or a negative native code |

### unlink_native

```mach
pub fun unlink_native(dirfd: i32, path: *u16, flags: i32) i64
```

remove a nul-terminated UTF-16 path as given, the units unchanged

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory a relative path starts from, or AT_FDCWD |
| `path` | the entry's path. a link is removed itself, not what it names |
| `flags` | AT_REMOVEDIR for a directory, 0 for anything else |
| **returns** | 0, EISDIR or ENOTDIR for the other kind, or a negative native code |

### rename

```mach
pub fun rename(olddir: i32, oldpath: *u8, newdir: i32, newpath: *u8) i64
```

rename_native for UTF-8 paths, each converted once

| Parameter | |
| :--- | :--- |
| `olddir` | the directory descriptor that resolves oldpath, or AT_FDCWD |
| `oldpath` | the entry, nul-terminated UTF-8 |
| `newdir` | the directory descriptor that resolves newpath, or AT_FDCWD |
| `newpath` | its new path, nul-terminated UTF-8 |
| **returns** | 0, or a negative native code |

### rename_native

```mach
pub fun rename_native(olddir: i32, oldpath: *u16, newdir: i32, newpath: *u16) i64
```

rename for nul-terminated UTF-16 names, the units unchanged

| Parameter | |
| :--- | :--- |
| `olddir` | the directory descriptor that resolves the old name |
| `oldpath` | the entry |
| `newdir` | the directory descriptor that resolves the new name |
| `newpath` | its new name |
| **returns** | 0, or a negative native code |

### make_dir

```mach
pub fun make_dir(dirfd: i32, path: *u8, mode: i32) i64
```

make_dir_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves path, or AT_FDCWD |
| `path` | the path, nul-terminated UTF-8 |
| `mode` | the permission bits |
| **returns** | 0, or a negative native code |

### make_dir_native

```mach
pub fun make_dir_native(dirfd: i32, path: *u16, mode: i32) i64
```

make_dir for a nul-terminated UTF-16 name, the units unchanged

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `path` | the path |
| `mode` | the permission bits |
| **returns** | 0, or a negative native code |

