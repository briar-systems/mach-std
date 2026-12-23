[std](../README.md) / [io](README.md) / **stream**

# std.io.stream

open files and the standard streams

a File is one open handle, whoever opened it: std.filesystem opens one by
path, the standard streams are already open, and a pipe end wraps into one.
this module moves bytes through it and closes it, and adapts it to the
std.io Reader and Writer contracts

outcomes are the canonical tags, a refusal being the io_error.Error of the
native call

Source: [`src/io/stream.mach`](../../../src/io/stream.mach)

Uses types from [`std.io.error`](error.md), [`std.io.handle`](handle.md), [`std.io.reader`](reader.md), [`std.io.writer`](writer.md).

| Type | | |
| :--- | :--- | :--- |
| [`File`](#file) | `rec` | an open file with a native-width opaque handle |

| Functions | |
| :--- | :--- |
| [`close`](#close) | close an open file |
| [`sync`](#sync) | flush an open file's data and metadata to its backing storage |
| [`read`](#read) | read up to len bytes into buf |
| [`write`](#write) | write up to len bytes from buf |
| [`write_vector`](#write_vector) | write several buffers in order, in one call where the OS has a gather write |
| [`seek`](#seek) | reposition the file offset |
| [`reader`](#reader) | adapt a file to an io.Reader (the file must outlive the reader) |
| [`writer`](#writer) | adapt a file to an io.Writer (the file must outlive the writer) |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `STDIN` | `File` | `File{...}` | the standard streams, as already-open files |
| `STDOUT` | `File` | `File{...}` | the standard output and error files |
| `STDERR` | `File` | `File{...}` |  |

## Types

### File

```mach
pub rec File {
    handle: std.io.handle.FileHandle;
}
```

an open file with a native-width opaque handle

| Field | Type | |
| :--- | :--- | :--- |
| `handle` | `std.io.handle.FileHandle` | the open handle |

## Functions

### close

```mach
pub fun close(f: *File) err[std.io.error.Error]
```

close an open file. the handle is invalid afterwards whatever the outcome

| Parameter | |
| :--- | :--- |
| `f` | file to close |
| **returns** | ok, or the native refusal (a closed handle is EBADF) |

### sync

```mach
pub fun sync(f: File) err[std.io.error.Error]
```

flush an open file's data and metadata to its backing storage

| Parameter | |
| :--- | :--- |
| `f` | file to flush |
| **returns** | ok, or the native refusal |

### read

```mach
pub fun read(f: File, buf: *u8, len: usize) res[usize, std.io.error.Error]
```

read up to len bytes into buf

| Parameter | |
| :--- | :--- |
| `f` | file to read from |
| `buf` | destination buffer |
| `len` | maximum bytes to read |
| **returns** | bytes read (0 at end of file), or the native refusal |

### write

```mach
pub fun write(f: File, buf: *u8, len: usize) res[usize, std.io.error.Error]
```

write up to len bytes from buf

| Parameter | |
| :--- | :--- |
| `f` | file to write to |
| `buf` | source buffer |
| `len` | bytes to write |
| **returns** | bytes written, or the native refusal |

### write_vector

```mach
pub fun write_vector(f: File, vectors: *IoVector, count: usize) res[usize, std.io.error.Error]
```

write several buffers in order, in one call where the OS has a gather write

| Parameter | |
| :--- | :--- |
| `f` | file to write to |
| `vectors` | the buffers, in order |
| `count` | number of buffers |
| **returns** | bytes written, which may stop short of the whole, or the native refusal |

### seek

```mach
pub fun seek(f: File, offset: i64, whence: i32) res[i64, std.io.error.Error]
```

reposition the file offset

| Parameter | |
| :--- | :--- |
| `f` | file to seek |
| `offset` | byte offset relative to whence |
| `whence` | SEEK_SET, SEEK_CUR, or SEEK_END |
| **returns** | the resulting absolute offset, or the native refusal |

### reader

```mach
pub fun reader(f: File) std.io.reader.Reader
```

adapt a file to an io.Reader (the file must outlive the reader)

| Parameter | |
| :--- | :--- |
| `f` | file to read from |
| **returns** | a Reader drawing from f |

### writer

```mach
pub fun writer(f: File) std.io.writer.Writer
```

adapt a file to an io.Writer (the file must outlive the writer)

| Parameter | |
| :--- | :--- |
| `f` | file to write to |
| **returns** | a Writer feeding f |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `IoVector` | `rec` | [`std.system.os.shared.IoVector`](../system/os/shared.md#iovector) | one buffer of write_vector's gather list |
| `SEEK_SET` | `val` | [`std.system.os.shared.SEEK_SET`](../system/os/shared.md#constants) | seek anchors for `seek` |
| `SEEK_CUR` | `val` | [`std.system.os.shared.SEEK_CUR`](../system/os/shared.md#constants) |  |
| `SEEK_END` | `val` | [`std.system.os.shared.SEEK_END`](../system/os/shared.md#constants) |  |

