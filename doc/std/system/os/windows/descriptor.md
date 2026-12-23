[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **descriptor**

# std.system.os.windows.descriptor

std's descriptors over native handles

the registry that maps one to the other, closing, pipes and inheritance

Source: [`src/system/os/windows/descriptor.mach`](../../../../../src/system/os/windows/descriptor.mach)

| Type | | |
| :--- | :--- | :--- |
| [`FdEntry`](#fdentry) | `rec` | locked: the LOCK_SH or LOCK_EX lock_fd holds on the file, or 0 |

| Functions | |
| :--- | :--- |
| [`CreatePipe`](#createpipe) | create an anonymous pipe and its two ends |
| [`fd_entry`](#fd_entry) | the registry entry of a descriptor, taken under the registry lock |
| [`handle_lock`](#handle_lock) | hold a descriptor's entry against other users of its handle or position |
| [`handle_unlock`](#handle_unlock) | release what handle_lock took |
| [`fd_page_allocate`](#fd_page_allocate) | a zeroed page for the registry, never moved or freed |
| [`alloc_fd`](#alloc_fd) | a descriptor that owns a handle |
| [`alloc_fd_using`](#alloc_fd_using) | alloc_fd with the registry pages taken from a given allocator |
| [`native_handle`](#native_handle) | the native handle behind one of std's descriptors, for a kernel32 call that takes a HANDLE, such as a console mode query on os.stdout() |
| [`get_handle`](#get_handle) | the native handle behind a descriptor |
| [`close`](#close) | close a descriptor and its handle |
| [`set_inheritable`](#set_inheritable) | choose whether child processes inherit a handle |
| [`pipe`](#pipe) | create a unidirectional pipe |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `STDIN_FD` | `i32` | `0` | portable constants |
| `STDOUT_FD` | `i32` | `1` |  |
| `STDERR_FD` | `i32` | `2` |  |
| `DIR_SCAN_START` | `u8` | `0` | where a descriptor's directory listing stands |
| `DIR_SCAN_ACTIVE` | `u8` | `1` |  |
| `DIR_SCAN_END` | `u8` | `2` |  |

## Types

### FdEntry

```mach
pub rec FdEntry {
    handle:          isize;
    lock:            i64;
    next_free:       i32;
    locked:          i32;
    directory_state: u8;
    append:          bool;
}
```

locked: the LOCK_SH or LOCK_EX lock_fd holds on the file, or 0

## Functions

### CreatePipe

```mach
#[library("kernel32")]
pub ext fun CreatePipe(p0: *isize, p1: *isize, p2: ptr, p3: u32) i32
```

create an anonymous pipe and its two ends

### fd_entry

```mach
pub fun fd_entry(fd: i32) *FdEntry
```

the registry entry of a descriptor, taken under the registry lock

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| **returns** | its entry, or nil where fd was never allocated |

### handle_lock

```mach
pub fun handle_lock(fd: i32) bool
```

hold a descriptor's entry against other users of its handle or position

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| **returns** | false where fd names no entry |

### handle_unlock

```mach
pub fun handle_unlock(fd: i32)
```

release what handle_lock took

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |

### fd_page_allocate

```mach
pub fun fd_page_allocate(size: usize) ptr
```

a zeroed page for the registry, never moved or freed

| Parameter | |
| :--- | :--- |
| `size` | the byte count |
| **returns** | the page, or nil |

### alloc_fd

```mach
pub fun alloc_fd(h: isize) i32
```

a descriptor that owns a handle

| Parameter | |
| :--- | :--- |
| `h` | the native handle |
| **returns** | the descriptor, or a negative code |

### alloc_fd_using

```mach
pub fun alloc_fd_using(h: isize, append: bool, allocate_zeroed_page: fun(usize) ptr) i32
```

alloc_fd with the registry pages taken from a given allocator

| Parameter | |
| :--- | :--- |
| `h` | the native handle |
| `append` | whether every write goes to the end of the file |
| `allocate_zeroed_page` | where a missing registry page comes from |
| **returns** | the descriptor, or a negative code |

### native_handle

```mach
pub fun native_handle(fd: i32) isize
```

the native handle behind one of std's descriptors, for a kernel32 call that
takes a HANDLE, such as a console mode query on os.stdout()

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| **returns** | its handle, or INVALID_HANDLE_VALUE when fd names nothing open |

### get_handle

```mach
pub fun get_handle(fd: i32) isize
```

the native handle behind a descriptor

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| **returns** | the handle, or INVALID_HANDLE_VALUE |

### close

```mach
pub fun close(fd: i32) i64
```

close a descriptor and its handle

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| **returns** | 0, EBADF for a descriptor not open, or a negative native code |

### set_inheritable

```mach
pub fun set_inheritable(fd: i32, inheritable: bool) i64
```

choose whether child processes inherit a handle

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| `inheritable` | whether a child inherits it |
| **returns** | 0 on success, or negative errno |

### pipe

```mach
pub fun pipe(fds: *i32) i64
```

create a unidirectional pipe

| Parameter | |
| :--- | :--- |
| `fds` | pointer to two i32s. fds[0] = read end, fds[1] = write end |
| **returns** | 0 on success, or negative errno |

