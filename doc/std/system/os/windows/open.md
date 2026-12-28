[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **open**

# std.system.os.windows.open

opening a path as a descriptor, resolved against a directory as openat does

Source: [`src/system/os/windows/open.mach`](../../../../../src/system/os/windows/open.mach)

| Type | | |
| :--- | :--- | :--- |
| [`NativeParent`](#nativeparent) | `rec` | where a path leads: a directory and the entry of it the path ends at |

| Functions | |
| :--- | :--- |
| [`holds_entries`](#holds_entries) | whether the open object is a directory, and not a link to one |
| [`native_open_relative_kind`](#native_open_relative_kind) | open one component of the directory root holds |
| [`native_parent_close`](#native_parent_close) | close what native_parent opened to locate an entry |
| [`entry_links`](#entry_links) | how to open the entry a path names and not what a link there leads to |
| [`native_open_leaf`](#native_open_leaf) | open what a located path names |
| [`handle_path`](#handle_path) | the path the system has for an open object, whatever name it was reached by |
| [`native_parent`](#native_parent) | locate the entry a path names, as openat resolves one: an absolute path whatever dirfd is, and a relative one walked from dirfd a component at a time, through links and dot entries |
| [`open_root_utf8`](#open_root_utf8) | open_root_native for a UTF-8 path, converted once |
| [`native_open_path`](#native_open_path) | open what a path names by CreateFileW, sharing it for every use |
| [`open_root_native`](#open_root_native) | open a directory by a wide path, resolved by the W API |
| [`open_relative_utf8`](#open_relative_utf8) | open one utf-8 component from a pinned directory descriptor |
| [`open_relative_native`](#open_relative_native) | open one wide component from a pinned directory descriptor |
| [`open`](#open) | open_native for a UTF-8 path, converted once |
| [`open_native`](#open_native) | open a nul-terminated UTF-16 path as given: the units reach the W APIs unchanged, so a name holding an unpaired surrogate opens what it names |
| [`reopen_directory`](#reopen_directory) | open the directory a handle holds again with other access rights |
| [`reopen_handle`](#reopen_handle) | open the object a handle holds again with other access rights and options |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `O_RDONLY` | `i32` | `0` | open flags |
| `O_WRONLY` | `i32` | `1` |  |
| `O_RDWR` | `i32` | `2` |  |
| `O_CREAT` | `i32` | `0x100` |  |
| `O_EXCL` | `i32` | `0x200` |  |
| `O_TRUNC` | `i32` | `0x400` |  |
| `O_APPEND` | `i32` | `0x800` |  |
| `O_DIRECTORY` | `i32` | `0x10000` |  |
| `O_NOFOLLOW` | `i32` | `0x20000` | a last component that is a link is refused with ELOOP and not followed |
| `O_NONBLOCK` | `i32` | `0` | an open never waits here, so the flag that forbids it asks for nothing |
| `AT_FDCWD` | `i32` | `-100` | directory-relative operation flags |
| `AT_SYMLINK_NOFOLLOW` | `i32` | `0x0100` |  |
| `AT_REMOVEDIR` | `i32` | `0x0200` |  |
| `LINKS_FOLLOW` | `u8` | `0` | what an open does with a last name that is a link: opens what it names, opens the link itself, or refuses it with ELOOP |
| `LINKS_OPEN` | `u8` | `1` |  |
| `LINKS_REFUSE` | `u8` | `2` |  |

## Types

### NativeParent

```mach
pub rec NativeParent {
    fd:        i32;
    owned:     bool;
    directory: bool;
    leaf:      *u16;
    length:    usize;
}
```

where a path leads: a directory and the entry of it the path ends at

| Field | Type | |
| :--- | :--- | :--- |
| `fd` | `i32` | the directory's descriptor |
| `owned` | `bool` | the walk opened fd, and native_parent_close closes it |
| `directory` | `bool` | the path ended in a separator, so what it names is a directory |
| `leaf` | `*u16` | the entry's name, borrowed from the path |
| `length` | `usize` | its units, 0 for a path that ends at the directory itself |

## Functions

### holds_entries

```mach
pub fun holds_entries(handle: isize) bool
```

whether the open object is a directory, and not a link to one

### native_open_relative_kind

```mach
pub fun native_open_relative_kind(root: isize, name: *u16, name_length: usize, flags: i32,
    desired_override: u32, write_through: bool, kind: u32,
    links: u8, security: ptr, output: *isize) i64
```

open one component of the directory root holds

| Parameter | |
| :--- | :--- |
| `root` | the directory's handle |
| `name` | the component, which no separator, dot entry or stream passes as |
| `name_length` | its units |
| `flags` | O_* flags, which choose the rights and what creation does |
| `desired_override` | the rights to ask for in place of those flags choose, or 0 |
| `write_through` | write through the file cache |
| `kind` | FILE_DIRECTORY_FILE, FILE_NON_DIRECTORY_FILE, or 0 for either |
| `links` | LINKS_FOLLOW, LINKS_OPEN or LINKS_REFUSE |
| `security` | the descriptor a created object receives, nil for the inherited default |
| `output` | receives the handle, written only on success |
| **returns** | 0, or a negative native code |

### native_parent_close

```mach
pub fun native_parent_close(parent: *NativeParent)
```

close what native_parent opened to locate an entry

| Parameter | |
| :--- | :--- |
| `parent` | the located entry |

### entry_links

```mach
pub fun entry_links(parent: *NativeParent) u8
```

how to open the entry a path names and not what a link there leads to. a
separator after a link asks for the directory it names all the same

### native_open_leaf

```mach
pub fun native_open_leaf(parent: *NativeParent, flags: i32, desired: u32, write_through: bool, kind: u32,
    links: u8, security: ptr, output: *isize) i64
```

open what a located path names. the parameters are native_open_relative_kind's

| Parameter | |
| :--- | :--- |
| **returns** | 0, EISDIR where a directory cannot be what kind asks for, ENOTDIR for a name with a separator after it that is no directory, or a negative native code |

### handle_path

```mach
pub fun handle_path(handle: isize, out: *WIDE_PATH) i64
```

the path the system has for an open object, whatever name it was reached by

| Parameter | |
| :--- | :--- |
| `out` | receives the verbatim path, released with wide_path_dnit |
| **returns** | 0, or a negative native code |

### native_parent

```mach
pub fun native_parent(dirfd: i32, path: *u16, parent: *NativeParent) i64
```

locate the entry a path names, as openat resolves one: an absolute path
whatever dirfd is, and a relative one walked from dirfd a component at a
time, through links and dot entries. a last component that is a link is left
to the open. the native call takes no path of its own for this, since below a
handle it knows neither "." nor ".."

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory a relative path starts from, AT_FDCWD for the working one |
| `path` | the path, borrowed by parent |
| `parent` | receives what the path leads to, closed with native_parent_close |
| **returns** | 0, or a negative native code, which leaves nothing to close |

### open_root_utf8

```mach
pub fun open_root_utf8(path: *u8) i64
```

open_root_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| `path` | the path, nul-terminated UTF-8 |
| **returns** | the new descriptor, or a negative native code |

### native_open_path

```mach
pub fun native_open_path(path: *u16, desired: u32, security: ptr, creation: u32, attributes: u32, output: *isize) i64
```

open what a path names by CreateFileW, sharing it for every use

| Parameter | |
| :--- | :--- |
| `path` | the path, resolved by the W API |
| `desired` | the access rights |
| `security` | the attributes a created object receives, nil for the inherited default |
| `creation` | the CREATE_*, OPEN_* or TRUNCATE_* disposition |
| `attributes` | FILE_ATTRIBUTE_* and FILE_FLAG_* |
| `output` | receives the handle, written only on success |
| **returns** | 0, or a negative native code |

### open_root_native

```mach
pub fun open_root_native(path: *u16) i64
```

open a directory by a wide path, resolved by the W API

| Parameter | |
| :--- | :--- |
| `path` | the path |
| **returns** | the descriptor, or a negative native code |

### open_relative_utf8

```mach
pub fun open_relative_utf8(dirfd: i32, path: *u8, path_length: usize, flags: i32, mode: i32) i64
```

open one utf-8 component from a pinned directory descriptor

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `path` | the component |
| `path_length` | its bytes |
| `flags` | O_ flags |
| `mode` | the permission bits |
| **returns** | the descriptor, or a negative native code |

### open_relative_native

```mach
pub fun open_relative_native(dirfd: i32, name: *u16, name_length: usize, flags: i32, mode: i32) i64
```

open one wide component from a pinned directory descriptor. a link is refused
with ELOOP

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `name` | the component |
| `name_length` | its units |
| `flags` | O_ flags |
| `mode` | the permission bits |
| **returns** | the descriptor, or a negative native code |

### open

```mach
pub fun open(dirfd: i32, path: *u8, flags: i32, mode: i32) i64
```

open_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves path, or AT_FDCWD |
| `path` | the path, nul-terminated UTF-8 |
| `flags` | O_ flags |
| `mode` | the permission bits of a file it creates |
| **returns** | the new descriptor, or a negative native code |

### open_native

```mach
pub fun open_native(dirfd: i32, path: *u16, flags: i32, mode: i32) i64
```

open a nul-terminated UTF-16 path as given: the units reach the W APIs
unchanged, so a name holding an unpaired surrogate opens what it names

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `path` | the path |
| `flags` | O_ flags |
| `mode` | the permission bits |
| **returns** | the descriptor, or a negative native code |

### reopen_directory

```mach
pub fun reopen_directory(handle: isize, desired: u32, output: *isize) i64
```

open the directory a handle holds again with other access rights

| Parameter | |
| :--- | :--- |
| `handle` | the open directory |
| `desired` | the access rights |
| `output` | receives the new handle |
| **returns** | 0, or a negative code |

### reopen_handle

```mach
pub fun reopen_handle(handle: isize, desired: u32, options: u32, output: *isize) i64
```

open the object a handle holds again with other access rights and options

| Parameter | |
| :--- | :--- |
| `handle` | the open object |
| `desired` | the access rights |
| `options` | the NtCreateFile create options |
| `output` | receives the new handle |
| **returns** | 0, or a negative code |

