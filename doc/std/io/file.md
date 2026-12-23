[std](../README.md) / [io](README.md) / **file**

# std.io.file

bounded asynchronous and handle-relative file operations

Source: [`src/io/file.mach`](../../../src/io/file.mach)

Uses types from [`std.filesystem`](../filesystem.md), [`std.io.error`](error.md), [`std.io.stream`](stream.md), [`std.sync.mutex`](../sync/mutex.md), [`std.system.os`](../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`Access`](#access) | `def` | the access an open file grants |
| [`OpenOptions`](#openoptions) | `rec` | how open_confined opens a file |
| [`Root`](#root) | `rec` | a directory every confined operation resolves beneath |
| [`Capabilities`](#capabilities) | `rec` | what the file layer provides on this target |
| [`Mapping`](#mapping) | `rec` | a file region mapped into memory |
| [`TransferReport`](#transferreport) | `rec` | what transfer copied |
| [`TransferError`](#transfererror) | `rec` | a failed transfer and what it had copied |
| [`WatchCapabilities`](#watchcapabilities) | `rec` | what watching provides on this target |
| [`WatchEvent`](#watchevent) | `def` | what a watch scan found changed |
| [`Watch`](#watch) | `rec` | the state of one watched file |

| Functions | |
| :--- | :--- |
| [`read_options`](#read_options) | options that open an existing file read-only |
| [`write_options`](#write_options) | options that open a file write-only, creating it when missing |
| [`capabilities`](#capabilities-1) | the file layer's capabilities on this target |
| [`root_open`](#root_open) | the root path is trusted once and every later resolution starts from its handle the root is initialized in place: watches borrow its address and admitted work waits on its condition, so it never moves after this call succeeds |
| [`root_open_native`](#root_open_native) | root_open for a directory named in native units |
| [`root_close`](#root_close) | close rejects new resolution and waits for admitted handle-relative work |
| [`open_confined`](#open_confined) | relative components are opened one at a time from pinned directory handles |
| [`open_confined_native`](#open_confined_native) | open_confined for a relative name in native units, split into components in those units |
| [`replace_confined`](#replace_confined) | success confirms os data and namespace flush requests, not media persistence |
| [`replace_confined_native`](#replace_confined_native) | replace_confined for relative names in native units |
| [`read_at`](#read_at) | reads at an offset without using the file position |
| [`write_at`](#write_at) | writes at an offset without using the file position |
| [`map`](#map) | mappings own their virtual region independently of the file handle |
| [`mapping_sync`](#mapping_sync) | flushes a writable mapping's changes to the file |
| [`mapping_close`](#mapping_close) | unmaps a mapping and clears it |
| [`transfer`](#transfer) | copy a span of one file to a position in another |
| [`watch_capabilities`](#watch_capabilities) | watching's capabilities on this target |
| [`watch_init`](#watch_init) | the root and path remain borrowed until watch_dnit |
| [`watch_init_native`](#watch_init_native) | watch_init for a relative name in native units |
| [`watch_scan`](#watch_scan) | scans observe identity without pinning it between calls or detecting every intervening write |
| [`watch_dnit`](#watch_dnit) | releases the borrowed root and path and the converted name |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `READ_ONLY` | `Access` | `0` | reads and no writes |
| `WRITE_ONLY` | `Access` | `1` | writes and no reads |
| `READ_WRITE` | `Access` | `2` | both reads and writes |
| `WATCH_UNCHANGED` | `WatchEvent` | `0` | nothing observable changed since the last scan |
| `WATCH_CREATED` | `WatchEvent` | `1` | the name appeared |
| `WATCH_REMOVED` | `WatchEvent` | `2` | the name disappeared |
| `WATCH_REPLACED` | `WatchEvent` | `3` | the name refers to another file |
| `WATCH_MODIFIED` | `WatchEvent` | `4` | the same file's contents changed |
| `WATCH_METADATA` | `WatchEvent` | `5` | the same file's metadata alone changed |

## Types

### Access

```mach
pub def Access: u8
```

the access an open file grants

### OpenOptions

```mach
pub rec OpenOptions {
    access:    Access;
    create:    bool;
    exclusive: bool;
    truncate:  bool;
    directory: bool;
    mode:      i32;
}
```

how open_confined opens a file

| Field | Type | |
| :--- | :--- | :--- |
| `access` | `Access` | the access the opened file grants |
| `create` | `bool` | create the file when it is missing |
| `exclusive` | `bool` | refuse a file that already exists, valid only with create |
| `truncate` | `bool` | empty an existing file |
| `directory` | `bool` | open a directory, valid only read-only without create or truncate |
| `mode` | `i32` | permission bits for a created file |

### Root

```mach
pub rec Root {
    directory:   std.io.stream.File;
    active:      usize;
    initialized: bool;
    closing:     bool;
    lock:        std.sync.mutex.Mutex;
    idle:        Idle;
}
```

a directory every confined operation resolves beneath

opened in place by root_open and closed by root_close. it never moves while open

| Field | Type | |
| :--- | :--- | :--- |
| `directory` | `std.io.stream.File` | the pinned directory handle |
| `active` | `usize` | operations admitted and not yet finished |
| `initialized` | `bool` | true between a successful open and close |
| `closing` | `bool` | true while root_close waits for admitted work |
| `lock` | `std.sync.mutex.Mutex` | guards active, initialized and closing |
| `idle` | `Idle` | signalled when active drops to zero |

### Capabilities

```mach
pub rec Capabilities {
    positioned_io:                      bool;
    native_async:                       bool;
    bounded_workers:                    bool;
    confined_open:                      bool;
    replacement_flush_request:          bool;
    replacement_persistence_guaranteed: bool;
    mapping:                            bool;
    watching:                           bool;
    accelerated_transfer:               bool;
}
```

what the file layer provides on this target

| Field | Type | |
| :--- | :--- | :--- |
| `positioned_io` | `bool` | reads and writes at an offset are available |
| `native_async` | `bool` | the host completes file requests asynchronously |
| `bounded_workers` | `bool` | async requests run on a bounded worker adapter |
| `confined_open` | `bool` | opens resolve beneath a root without escaping it |
| `replacement_flush_request` | `bool` | replace_confined requests a flush before renaming |
| `replacement_persistence_guaranteed` | `bool` | a replacement is guaranteed to reach the media |
| `mapping` | `bool` | files can be mapped into memory |
| `watching` | `bool` | a path can be watched for changes |
| `accelerated_transfer` | `bool` | transfer uses a native copy path |

### Mapping

```mach
pub rec Mapping {
    data:        ptr;
    length:      usize;
    offset:      u64;
    writable:    bool;
    initialized: bool;
}
```

a file region mapped into memory

| Field | Type | |
| :--- | :--- | :--- |
| `data` | `ptr` | the first mapped byte |
| `length` | `usize` | the mapped length in bytes |
| `offset` | `u64` | the file offset the mapping starts at |
| `writable` | `bool` | true when writes reach the file |
| `initialized` | `bool` | true until mapping_close |

### TransferReport

```mach
pub rec TransferReport {
    bytes:       usize;
    end_of_file: bool;
    accelerated: bool;
}
```

what transfer copied

| Field | Type | |
| :--- | :--- | :--- |
| `bytes` | `usize` | bytes copied |
| `end_of_file` | `bool` | true when the source ended before length bytes were copied |
| `accelerated` | `bool` | true when a native copy path was used |

### TransferError

```mach
pub rec TransferError {
    bytes: usize;
    error: std.io.error.Error;
}
```

a failed transfer and what it had copied

the destination holds exactly bytes of the span, so a caller resumes by
moving both offsets past them

| Field | Type | |
| :--- | :--- | :--- |
| `bytes` | `usize` | bytes written to the destination before the failure |
| `error` | `std.io.error.Error` | the failure |

### WatchCapabilities

```mach
pub rec WatchCapabilities {
    supported:     bool;
    recursive:     bool;
    native:        bool;
    requires_scan: bool;
}
```

what watching provides on this target

| Field | Type | |
| :--- | :--- | :--- |
| `supported` | `bool` | a path can be watched |
| `recursive` | `bool` | a watch covers a directory's descendants |
| `native` | `bool` | the host reports changes itself |
| `requires_scan` | `bool` | changes are found only by calling watch_scan |

### WatchEvent

```mach
pub def WatchEvent: u8
```

what a watch scan found changed

### Watch

```mach
pub rec Watch {
    root:        *Root;
    path:        Path;
    name:        std.system.os.NativePath;
    metadata:    std.filesystem.Metadata;
    identity:    std.filesystem.Identity;
    exists:      bool;
    initialized: bool;
}
```

the state of one watched file

| Field | Type | |
| :--- | :--- | :--- |
| `root` | `*Root` | the root it is watched beneath, borrowed |
| `path` | `Path` | the UTF-8 path watch_init borrowed, nil for watch_init_native |
| `name` | `std.system.os.NativePath` | the watched name in native units, which every scan looks up |
| `metadata` | `std.filesystem.Metadata` | the last observed metadata, while exists |
| `identity` | `std.filesystem.Identity` | the last observed identity, while exists |
| `exists` | `bool` | whether the file was there at the last observation |
| `initialized` | `bool` | true from watch_init until watch_dnit |

## Functions

### read_options

```mach
pub fun read_options() OpenOptions
```

options that open an existing file read-only

| Parameter | |
| :--- | :--- |
| **returns** | READ_ONLY access with every flag off |

### write_options

```mach
pub fun write_options(mode: i32) OpenOptions
```

options that open a file write-only, creating it when missing

| Parameter | |
| :--- | :--- |
| `mode` | permission bits for a created file |
| **returns** | WRITE_ONLY access with create set, not exclusive and not truncating |

### capabilities

```mach
pub fun capabilities() Capabilities
```

the file layer's capabilities on this target

| Parameter | |
| :--- | :--- |
| **returns** | the capabilities of the build target |

### root_open

```mach
pub fun root_open(root: *Root, path: Path) err[std.io.error.Error]
```

the root path is trusted once and every later resolution starts from its handle
the root is initialized in place: watches borrow its address and admitted work
waits on its condition, so it never moves after this call succeeds

| Parameter | |
| :--- | :--- |
| `root` | storage to open in place |
| `path` | the directory |
| **returns** | nothing, or the failure |

### root_open_native

```mach
pub fun root_open_native(root: *Root, name: *Unit) err[std.io.error.Error]
```

root_open for a directory named in native units

| Parameter | |
| :--- | :--- |
| `root` | storage to open in place |
| `name` | the directory in native units |
| **returns** | nothing, or the failure |

### root_close

```mach
pub fun root_close(root: *Root) err[std.io.error.Error]
```

close rejects new resolution and waits for admitted handle-relative work

| Parameter | |
| :--- | :--- |
| `root` | the root to close |
| **returns** | the directory close failure, or CLOSED when root is nil, not open or already closing |

### open_confined

```mach
pub fun open_confined(root: *Root, path: Path, options: OpenOptions) res[std.io.stream.File, std.io.error.Error]
```

relative components are opened one at a time from pinned directory handles

| Parameter | |
| :--- | :--- |
| `root` | the confining root |
| `path` | the relative path |
| `options` | how to open it |
| **returns** | the file, owned by the caller, or the failure |

### open_confined_native

```mach
pub fun open_confined_native(root: *Root, name: *Unit, options: OpenOptions) res[std.io.stream.File, std.io.error.Error]
```

open_confined for a relative name in native units, split into components
in those units

| Parameter | |
| :--- | :--- |
| `root` | the confining root |
| `name` | the relative name in native units |
| `options` | how to open it |
| **returns** | the file, owned by the caller, or the failure |

### replace_confined

```mach
pub fun replace_confined(root: *Root, temporary: Path, destination: Path) err[std.io.error.Error]
```

success confirms os data and namespace flush requests, not media persistence

both names are converted once before anything is flushed, so a name that
cannot be converted leaves the temporary untouched

| Parameter | |
| :--- | :--- |
| `root` | the confining root |
| `temporary` | relative path of the replacement |
| `destination` | relative path it takes the place of |
| **returns** | nothing, or the failure |

### replace_confined_native

```mach
pub fun replace_confined_native(root: *Root, temporary: *Unit, destination: *Unit) err[std.io.error.Error]
```

replace_confined for relative names in native units

| Parameter | |
| :--- | :--- |
| `root` | the confining root |
| `temporary` | name of the replacement |
| `destination` | name it takes the place of |
| **returns** | nothing, or the failure |

### read_at

```mach
pub fun read_at(file: std.io.stream.File, buffer: *u8, length: usize, offset: u64) res[usize, std.io.error.Error]
```

reads at an offset without using the file position

| Parameter | |
| :--- | :--- |
| `file` | the file to read |
| `buffer` | receives the bytes, may be nil only when length is 0 |
| `length` | the most bytes to read |
| `offset` | the file offset to read from |
| **returns** | bytes read, 0 at end of file, or the failure. an invalid handle, nil buffer or offset past the largest file offset is INVALID |

### write_at

```mach
pub fun write_at(file: std.io.stream.File, buffer: *u8, length: usize, offset: u64) res[usize, std.io.error.Error]
```

writes at an offset without using the file position

| Parameter | |
| :--- | :--- |
| `file` | the file to write |
| `buffer` | the bytes to write, may be nil only when length is 0 |
| `length` | the number of bytes to write |
| `offset` | the file offset to write at |
| **returns** | bytes written, which may be short, or the failure. an invalid handle, nil buffer or offset past the largest file offset is INVALID |

### map

```mach
pub fun map(file: std.io.stream.File, offset: u64, length: usize, writable: bool) res[Mapping, std.io.error.Error]
```

mappings own their virtual region independently of the file handle

| Parameter | |
| :--- | :--- |
| `file` | the file to map |
| `offset` | byte offset, a multiple of the mapping alignment |
| `length` | bytes to map, not zero |
| `writable` | whether writes reach the file |
| **returns** | the mapping, or the failure with the system's code. UNSUPPORTED where the target maps no files, INVALID for a span or offset it cannot take |

### mapping_sync

```mach
pub fun mapping_sync(mapping: *Mapping) err[std.io.error.Error]
```

flushes a writable mapping's changes to the file

| Parameter | |
| :--- | :--- |
| `mapping` | the mapping to flush |
| **returns** | the failure, INVALID for a nil, closed or read-only mapping |

### mapping_close

```mach
pub fun mapping_close(mapping: *Mapping) err[std.io.error.Error]
```

unmaps a mapping and clears it

| Parameter | |
| :--- | :--- |
| `mapping` | the mapping to release |
| **returns** | the failure, INVALID for a nil or closed mapping |

### transfer

```mach
pub fun transfer(source: std.io.stream.File, destination: std.io.stream.File, source_offset: u64, destination_offset: u64, length: usize) res[TransferReport, TransferError]
```

copy a span of one file to a position in another

the portable transfer uses fixed stack storage and preserves both file offsets

| Parameter | |
| :--- | :--- |
| `source` | file to read |
| `destination` | file to write |
| `source_offset` | offset to read from |
| `destination_offset` | offset to write at |
| `length` | the most bytes to copy |
| **returns** | what was copied, or the failure and the bytes written before it, INVALID with none written for a span past the largest file offset |

### watch_capabilities

```mach
pub fun watch_capabilities() WatchCapabilities
```

watching's capabilities on this target

| Parameter | |
| :--- | :--- |
| **returns** | supported and scan-driven, neither recursive nor native |

### watch_init

```mach
pub fun watch_init(watch: *Watch, root: *Root, path: Path) res[bool, std.io.error.Error]
```

the root and path remain borrowed until watch_dnit. the path is converted
once here, and every scan looks up the converted name

| Parameter | |
| :--- | :--- |
| `watch` | storage to fill |
| `root` | the confining root |
| `path` | the relative path |
| **returns** | whether the path exists now, or the failure, LOOP for a symbolic link |

### watch_init_native

```mach
pub fun watch_init_native(watch: *Watch, root: *Root, name: *Unit) res[bool, std.io.error.Error]
```

watch_init for a relative name in native units. the root and name remain
borrowed until watch_dnit

| Parameter | |
| :--- | :--- |
| `watch` | storage to fill |
| `root` | the confining root |
| `name` | the relative name in native units |
| **returns** | whether the name exists now, or the failure, LOOP for a symbolic link |

### watch_scan

```mach
pub fun watch_scan(watch: *Watch) res[WatchEvent, std.io.error.Error]
```

scans observe identity without pinning it between calls or detecting every intervening write

| Parameter | |
| :--- | :--- |
| `watch` | an initialized watch |
| **returns** | how the file changed since the last observation, or the failure |

### watch_dnit

```mach
pub fun watch_dnit(watch: *Watch) err[std.io.error.Error]
```

releases the borrowed root and path and the converted name. a watch that
was never opened is INVALID

| Parameter | |
| :--- | :--- |
| `watch` | the watch to release |
| **returns** | nothing, or INVALID |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Request` | `rec` | [`std.io.file.adapter.Request`](file/adapter.md#request) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `Adapter` | `rec` | [`std.io.file.adapter.Adapter`](file/adapter.md#adapter) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `init` | `fun` | [`std.io.file.adapter.init`](file/adapter.md#init) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `submit_read` | `fun` | [`std.io.file.adapter.submit_read`](file/adapter.md#submit_read) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `submit_write` | `fun` | [`std.io.file.adapter.submit_write`](file/adapter.md#submit_write) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `attach_secret_scratch` | `fun` | [`std.io.file.adapter.attach_secret_scratch`](file/adapter.md#attach_secret_scratch) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `submit_secret_read` | `fun` | [`std.io.file.adapter.submit_secret_read`](file/adapter.md#submit_secret_read) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `submit_secret_write` | `fun` | [`std.io.file.adapter.submit_secret_write`](file/adapter.md#submit_secret_write) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `shutdown_drain` | `fun` | [`std.io.file.adapter.shutdown_drain`](file/adapter.md#shutdown_drain) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `shutdown_abort` | `fun` | [`std.io.file.adapter.shutdown_abort`](file/adapter.md#shutdown_abort) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `active` | `fun` | [`std.io.file.adapter.active`](file/adapter.md#active) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |
| `dnit` | `fun` | [`std.io.file.adapter.dnit`](file/adapter.md#dnit) | the background request adapter runs on threads, and a thread is what a root's close waits for, so a threadless target has neither |

