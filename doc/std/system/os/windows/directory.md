[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **directory**

# std.system.os.windows.directory

enumeration of a directory's entries through NtQueryDirectoryFile

Source: [`src/system/os/windows/directory.mach`](../../../../../src/system/os/windows/directory.mach)

| Type | | |
| :--- | :--- | :--- |
| [`DirectoryCursor`](#directorycursor) | `rec` | an open enumeration of one directory descriptor's entries |

| Functions | |
| :--- | :--- |
| [`directory_init`](#directory_init) | start enumerating a directory from its first entry, whatever the descriptor's position, so entries made since it was opened are listed too |
| [`directory_next_native`](#directory_next_native) | the next entry in UTF-16 units as the kernel gives it, so a name holding an unpaired surrogate is yielded like any other |
| [`directory_next`](#directory_next) | the next entry spelled in UTF-8, converted once from the native entry |
| [`directory_refused_native`](#directory_refused_native) | the entry the last directory_next refused for having no UTF-8 spelling, in native units and borrowed like an entry: 1 with out filled, or 0 when the last call refused nothing |
| [`directory_dnit`](#directory_dnit) | consumes the owner, including when native release reports failure |

---

## Types

### DirectoryCursor

```mach
pub rec DirectoryCursor {
    address:         usize;
    fd:              i32;
    active:          bool;
    ended:           bool;
    error:           i64;
    buffer:          ptr;
    capacity:        usize;
    native_capacity: usize;
    procedure:       ptr;
    entry_units:     usize;
    entry_type:      u8;
    refused:         bool;
}
```

an open enumeration of one directory descriptor's entries

the current entry's units are kept, terminated, just past the native area,
and its UTF-8 spelling past them

| Field | Type | |
| :--- | :--- | :--- |
| `address` | `usize` | the cursor's own address, set by directory_init, so a moved or uninitialized cursor is refused |
| `fd` | `i32` | the directory descriptor being enumerated |
| `active` | `bool` | whether directory_init succeeded and directory_dnit has not run |
| `ended` | `bool` | whether the end of the directory was reached |
| `error` | `i64` | the negative code that stopped enumeration, returned by every later directory_next |
| `buffer` | `ptr` | the heap buffer, owned by the cursor |
| `capacity` | `usize` | the bytes in buffer |
| `native_capacity` | `usize` | the bytes at its start that NtQueryDirectoryFile fills |
| `procedure` | `ptr` | NtQueryDirectoryFile |
| `entry_units` | `usize` | the UTF-16 units in the current entry's name |
| `entry_type` | `u8` | the current entry's type hint |
| `refused` | `bool` | whether the last entry had no UTF-8 spelling |

## Functions

### directory_init

```mach
pub fun directory_init(out: *DirectoryCursor, fd: i32) DirectoryInitResult
```

start enumerating a directory from its first entry, whatever the descriptor's
position, so entries made since it was opened are listed too

| Parameter | |
| :--- | :--- |
| `out` | the cursor, zeroed or one directory_dnit closed |
| `fd` | an open directory descriptor. it and its aliases lend their enumeration and seek access to the cursor until directory_dnit |
| **returns** | a zero code, or EINVAL for a cursor in use, ENOTDIR, ENOMEM or a native code |

### directory_next_native

```mach
pub fun directory_next_native(cursor: *DirectoryCursor, out: *NativeEntry) i64
```

the next entry in UTF-16 units as the kernel gives it, so a name holding an
unpaired surrogate is yielded like any other

| Parameter | |
| :--- | :--- |
| `cursor` | the cursor |
| `out` | receives the entry, valid until the next call |
| **returns** | 1 with an entry, 0 at the end, or a negative native code |

### directory_next

```mach
pub fun directory_next(cursor: *DirectoryCursor, out: *DirectoryEntry) i64
```

the next entry spelled in UTF-8, converted once from the native entry. an
entry with no UTF-8 spelling is refused by itself: the converter's EINVAL,
out untouched, the native name kept for directory_refused_native, and the
next call goes on to the following entry

| Parameter | |
| :--- | :--- |
| `cursor` | the cursor |
| `out` | receives the entry, valid until the next call |
| **returns** | 1 with an entry, 0 at the end, or a negative native code |

### directory_refused_native

```mach
pub fun directory_refused_native(cursor: *DirectoryCursor, out: *NativeEntry) i64
```

the entry the last directory_next refused for having no UTF-8 spelling, in
native units and borrowed like an entry: 1 with out filled, or 0 when the
last call refused nothing

| Parameter | |
| :--- | :--- |
| `cursor` | the cursor |
| `out` | receives the result |
| **returns** | 1, 0, or EINVAL for a cursor that is not active |

### directory_dnit

```mach
pub fun directory_dnit(cursor: *DirectoryCursor) i64
```

consumes the owner, including when native release reports failure

| Parameter | |
| :--- | :--- |
| `cursor` | the cursor |
| **returns** | 0, or a negative native code |

