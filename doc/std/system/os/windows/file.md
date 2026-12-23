[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **file**

# std.system.os.windows.file

transfers on an open descriptor, its file pointer, its advisory lock and
flushing it to disk

Source: [`src/system/os/windows/file.mach`](../../../../../src/system/os/windows/file.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Functions | |
| :--- | :--- |
| [`ReadFile`](#readfile) | read from a handle |
| [`positioned_begin`](#positioned_begin) | pin a descriptor's handle and file pointer around one positioned transfer: the entry lock serializes position changes and `positioned_end` restores the pointer the transfer moved |
| [`positioned_end`](#positioned_end) | restore the file pointer positioned_begin saved and release the entry lock |
| [`read_at`](#read_at) | read at an offset without moving the descriptor's file pointer |
| [`write_at`](#write_at) | write at an offset without moving the descriptor's file pointer |
| [`read`](#read) | read up to count bytes at the file pointer |
| [`write`](#write) | write up to count bytes at the file pointer |
| [`write_vector`](#write_vector) | write several buffers in order: windows has no gather write for consoles and pipes, so the pieces are joined in a stack buffer and each full buffer is one write, a long piece taking as many as it fills |
| [`lock_fd`](#lock_fd) | lock_fd: take, convert or release a whole-file lock on an open descriptor |
| [`finish_directory_sync`](#finish_directory_sync) | close the handle a directory was flushed through and report the first failure |
| [`flush_owned_directory`](#flush_owned_directory) | flush a directory through a handle this call consumes |
| [`sync_fd`](#sync_fd) | flush file data or ntfs directory metadata through the pinned object other windows filesystems cannot certify directory persistence and return enotsup |
| [`seek`](#seek) | move a descriptor's file pointer, or rewind a directory's listing |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `SEEK_SET` | `i32` | `0` | lseek whence |
| `LOCK_SH` | `i32` | `1` | advisory whole-file lock operations, passed to lock_fd |
| `LOCK_EX` | `i32` | `2` |  |
| `LOCK_NB` | `i32` | `4` |  |
| `LOCK_UN` | `i32` | `8` |  |

## Functions

### ReadFile

```mach
#[library("kernel32")]
pub ext fun ReadFile(p0: isize, p1: *u8, p2: u32, p3: *u32, p4: ptr) i32
```

read from a handle

### positioned_begin

```mach
pub fun positioned_begin(fd: i32, handle: *isize, saved: *i64) i64
```

pin a descriptor's handle and file pointer around one positioned transfer:
the entry lock serializes position changes and `positioned_end` restores the
pointer the transfer moved. the secret OS boundary shares this discipline
for its welded transfers

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `handle` | receives the native handle |
| `saved` | receives the position to restore |
| **returns** | 0, or a negative native code |

### positioned_end

```mach
pub fun positioned_end(fd: i32, handle: isize, saved: i64) i64
```

restore the file pointer positioned_begin saved and release the entry lock

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor positioned_begin pinned |
| `handle` | the handle it gave |
| `saved` | the offset it gave |
| **returns** | 0, or the native code of a failed restore |

### read_at

```mach
pub fun read_at(fd: i32, buffer: *u8, count: usize, offset: u64) i64
```

read at an offset without moving the descriptor's file pointer

| Parameter | |
| :--- | :--- |
| `fd` | an open descriptor |
| `buffer` | receives the bytes |
| `count` | the most bytes to read, a larger count a short read of 0xffffffff |
| `offset` | the byte offset, at most the largest i64 |
| **returns** | bytes read, 0 at end of file, or a negative native code |

### write_at

```mach
pub fun write_at(fd: i32, buffer: *u8, count: usize, offset: u64) i64
```

write at an offset without moving the descriptor's file pointer

| Parameter | |
| :--- | :--- |
| `fd` | an open descriptor |
| `buffer` | the bytes |
| `count` | the most bytes to write, at most 0xffffffff |
| `offset` | the byte offset, at most the largest i64 |
| **returns** | bytes written, or a negative native code |

### read

```mach
pub fun read(fd: i32, buf: *u8, count: usize) i64
```

read up to count bytes at the file pointer

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `buf` | receives the bytes |
| `count` | bytes to read at most |
| **returns** | bytes read, zero at end of file or from a pipe whose writers all closed, or a negative native code |

### write

```mach
pub fun write(fd: i32, buf: *u8, count: usize) i64
```

write up to count bytes at the file pointer

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `buf` | the bytes |
| `count` | bytes to write at most |
| **returns** | bytes written, EPIPE when a pipe's reader has closed, or another negative native code |

### write_vector

```mach
pub fun write_vector(fd: i32, vectors: *std.system.os.shared.IoVector, count: usize) i64
```

write several buffers in order: windows has no gather write for consoles and
pipes, so the pieces are joined in a stack buffer and each full buffer is one
write, a long piece taking as many as it fills

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `vectors` | the buffers, in order |
| `count` | number of buffers |
| **returns** | bytes written, which stop at the first short or refused write, or the negative native code when nothing was written |

### lock_fd

```mach
pub fun lock_fd(fd: i32, op: i32) i64
```

lock_fd: take, convert or release a whole-file lock on an open descriptor

windows has no flock, so the lock is a LockFileEx byte-range lock over the
whole 64-bit range, which gives the same whole-file exclusion. the lock is
owned by the file HANDLE, and windows releases every lock a handle holds when
the handle closes, including the implicit close a terminating process performs.
a holder that crashes therefore leaves no lock behind, matching the unix
guarantee this call exists to provide.

the lock is mandatory here where flock's is advisory: under a shared lock no
handle writes the file, not even this one, and under an exclusive one no other
handle reads or writes it.

windows would stack a second lock on the first and has no conversion, so the
descriptor remembers its mode. asking for the mode it holds does nothing, and
asking for the other one releases the lock and takes it anew, as flock does,
so a conversion that fails leaves the descriptor with none.

unlike unix, a windows DIRECTORY handle cannot be locked. a caller that wants
to exclude writers from a directory must lock a regular file inside it.

| Parameter | |
| :--- | :--- |
| `fd` | open descriptor to lock, which must refer to a regular file |
| `op` | LOCK_SH, LOCK_EX or LOCK_UN, optionally combined with LOCK_NB |
| **returns** | 0 on success, or negative errno. EAGAIN when LOCK_NB was set and another holder has the lock |

### finish_directory_sync

```mach
pub fun finish_directory_sync(handle: isize, flushed: i64) i64
```

close the handle a directory was flushed through and report the first failure

| Parameter | |
| :--- | :--- |
| `handle` | the handle to close |
| `flushed` | the outcome of the flush |
| **returns** | 0, or the negative code of the flush or else the close |

### flush_owned_directory

```mach
pub fun flush_owned_directory(handle: isize) i64
```

flush a directory through a handle this call consumes

| Parameter | |
| :--- | :--- |
| `handle` | the writable directory handle |
| **returns** | 0, or a negative code |

### sync_fd

```mach
pub fun sync_fd(fd: i32) i64
```

flush file data or ntfs directory metadata through the pinned object
other windows filesystems cannot certify directory persistence and return enotsup

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| **returns** | 0, or a negative native code |

### seek

```mach
pub fun seek(fd: i32, offset: i64, whence: i32) i64
```

move a descriptor's file pointer, or rewind a directory's listing

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `offset` | the byte offset, relative to whence. a directory takes only 0 |
| `whence` | SEEK_SET, SEEK_CUR or SEEK_END. a directory takes only SEEK_SET |
| **returns** | the resulting offset, 0 for a directory, or a negative native code |

