[std](../README.md) / [system](README.md) / **os**

# std.system.os

the OS contract: a small set of primitives, one implementation per OS

the primitives fall into capability groups (core, pages, clock, entropy,
threads, files, io queue, sockets, process). std.system.capability says which
groups a target provides, and a target that claims a group exports every
member of it: each `fwd` below fails the build where the per-OS module lacks
the name. OS-CONTRACT.md lists the members and the assumptions the contract
holds. for platform-specific functionality, import the target module directly
(e.g. std.system.os.linux).

Source: [`src/system/os.mach`](../../../src/system/os.mach)

Uses types from [`std.io.error`](../io/error.md), [`std.system.file_identity`](file_identity.md), [`std.system.os.shared`](os/shared.md).

| Functions | |
| :--- | :--- |
| [`stdin`](#stdin) | the process's standard input, output and error |
| [`stdout`](#stdout) | the handle of the process's standard output |
| [`stderr`](#stderr) | the handle of the process's standard error |
| [`working_dir`](#working_dir) | the directory handle that resolves a relative path against the working directory |
| [`allocate_secret`](#allocate_secret) | a zero-initialized welded region of size bytes, written through out |
| [`free_secret`](#free_secret) | release a region allocate_secret returned, without wiping it |
| [`allocate_secret_typed`](#allocate_secret_typed) | a zero-initialized region of total bytes typed as T, written through out |
| [`free_secret_typed`](#free_secret_typed) | release a region allocate_secret_typed returned, without wiping it |
| [`random_fill_secret`](#random_fill_secret) | fill up to RANDOM_FILL_SECRET_MAX welded bytes from the csprng in one call |
| [`read_at_secret`](#read_at_secret) | one positioned read into welded storage |
| [`write_at_secret`](#write_at_secret) | one positioned write from welded storage |
| [`map_file`](#map_file) | map a file's pages, at an offset that is a multiple of map_alignment() |
| [`read`](#read) | read up to count bytes |
| [`write`](#write) | write up to count bytes |
| [`write_vector`](#write_vector) | write several buffers in order, in one call where the OS has a gather write |
| [`open`](#open) | open a UTF-8 path relative to dir |
| [`open_native`](#open_native) | open a name given in the host's native units relative to dir |
| [`native_path`](#native_path) | convert a UTF-8 path once into native units, as each UTF-8 primitive does, for a caller that walks or splits the name before it reaches the kernel |
| [`native_path_dnit`](#native_path_dnit) | release a path native_path gave, owned or borrowed |
| [`native_spelling`](#native_spelling) | a native name spelled in UTF-8, the reverse of native_path, not terminated |
| [`close`](#close) | close a handle |
| [`sync_fd`](#sync_fd) | windows directory sync certifies ntfs only and returns enotsup on other filesystems |
| [`stat`](#stat) | read the metadata of the object a handle holds |
| [`set_mode`](#set_mode) | set the permission bits of the object a handle holds |
| [`set_mode_at`](#set_mode_at) | set_mode for a UTF-8 name relative to dir, which does not follow a final link |
| [`set_mode_at_native`](#set_mode_at_native) | set_mode_at for a name in the host's native units, which reach the kernel unchanged |
| [`file_identity`](#file_identity) | the identity of the object a handle holds |
| [`identity_at`](#identity_at) | the identity of the object a UTF-8 path names relative to dir |
| [`identity_at_native`](#identity_at_native) | identity_at for a name in the host's native units |
| [`retain_identity_at`](#retain_identity_at) | open path relative to dir and pin its identity |
| [`retain_identity_at_native`](#retain_identity_at_native) | retain_identity_at for a name in the host's native units |
| [`publication_capabilities`](#publication_capabilities) | the publication guarantees the filesystem holding handle gives |
| [`stat_path`](#stat_path) | read the metadata of the object a UTF-8 path names relative to dir |
| [`stat_path_native`](#stat_path_native) | stat_path for a name in the host's native units |
| [`unlink`](#unlink) | remove a UTF-8 path relative to dir, converted as open converts it |
| [`unlink_native`](#unlink_native) | remove a name given in the host's native units, which reach the kernel unchanged |
| [`rename`](#rename) | rename a UTF-8 path relative to old_dir to one relative to new_dir |
| [`rename_native`](#rename_native) | rename names given in the host's native units |
| [`make_dir`](#make_dir) | make a directory at a UTF-8 path relative to dir |
| [`make_dir_native`](#make_dir_native) | make_dir for a name in the host's native units |
| [`directory_init`](#directory_init) | initialize a cursor in its final storage |
| [`directory_next_native`](#directory_next_native) | next in the host's native units: one borrowed entry, zero eof or a terminal negative error |
| [`directory_refused_native`](#directory_refused_native) | the entry the last directory_next refused for having no UTF-8 spelling |
| [`access`](#access) | check that a UTF-8 path relative to dir is accessible |
| [`access_native`](#access_native) | access for a name in the host's native units |
| [`seek`](#seek) | move a handle's file offset |
| [`lock_fd`](#lock_fd) | take or release an advisory whole-file lock |
| [`exit`](#exit) | end the process with status, never returning |
| [`spawn_redirected`](#spawn_redirected) | spawn with the child's standard handles replaced |
| [`spawn_redirected_in`](#spawn_redirected_in) | spawn_redirected with the child starting in cwd |
| [`spawn_redirected_native`](#spawn_redirected_native) | spawn_redirected from an executable, arguments and environment in native units |
| [`spawn_redirected_in_native`](#spawn_redirected_in_native) | spawn_redirected_in from an executable, arguments, environment and directory in native units |
| [`pipe`](#pipe) | a unidirectional pipe |
| [`watch_add`](#watch_add) | watch what a UTF-8 path names against dir, as kind says |
| [`watch_add_native`](#watch_add_native) | watch_add for a name in the host's native units, which reach the kernel unchanged |
| [`realtime`](#realtime) | read the wall-clock time |
| [`monotonic`](#monotonic) | read the monotonic clock |
| [`error_message`](#error_message) | the native text for a code, "not an error" for one that is not negative |
| [`error`](#error) | the io error for a native code a primitive returned |
| [`message`](#message) | the text for an io error: the native message when a native code is behind it, otherwise the name of its kind |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `INVALID_HANDLE` | `usize` | `io_handle.INVALID_VALUE` | the handle no resource ever has |

## Functions

### stdin

```mach
pub fun stdin() usize
```

the process's standard input, output and error

### stdout

```mach
pub fun stdout() usize
```

the handle of the process's standard output

### stderr

```mach
pub fun stderr() usize
```

the handle of the process's standard error

### working_dir

```mach
pub fun working_dir() usize
```

the directory handle that resolves a relative path against the working directory

### allocate_secret

```mach
pub fun allocate_secret(size: usize, out: **^u8) SecretStatus
```

a zero-initialized welded region of size bytes, written through out

### free_secret

```mach
pub fun free_secret(data: *^u8, size: usize) i64
```

release a region allocate_secret returned, without wiping it

### allocate_secret_typed

```mach
pub fun allocate_secret_typed[T](total: usize, out: **T) SecretStatus
```

a zero-initialized region of total bytes typed as T, written through out

### free_secret_typed

```mach
pub fun free_secret_typed[T](base: *T, total: usize) i64
```

release a region allocate_secret_typed returned, without wiping it

### random_fill_secret

```mach
pub fun random_fill_secret(data: *^u8, len: usize) i64
```

fill up to RANDOM_FILL_SECRET_MAX welded bytes from the csprng in one call

| Parameter | |
| :--- | :--- |
| **returns** | bytes filled, possibly fewer than len, or a negative native code |

### read_at_secret

```mach
pub fun read_at_secret(handle: usize, data: *^u8, len: usize, offset: u64) i64
```

one positioned read into welded storage

| Parameter | |
| :--- | :--- |
| **returns** | bytes delivered, zero at end of file, or a negative native code |

### write_at_secret

```mach
pub fun write_at_secret(handle: usize, data: *^u8, len: usize, offset: u64) i64
```

one positioned write from welded storage

| Parameter | |
| :--- | :--- |
| **returns** | bytes persisted, or a negative native code |

### map_file

```mach
pub fun map_file(handle: usize, offset: usize, size: usize, prot: u32) ptr
```

map a file's pages, at an offset that is a multiple of map_alignment()

### read

```mach
pub fun read(handle: usize, buf: *u8, count: usize) i64
```

read up to count bytes

| Parameter | |
| :--- | :--- |
| **returns** | bytes read, zero at end of file, or a negative native code |

### write

```mach
pub fun write(handle: usize, buf: *u8, count: usize) i64
```

write up to count bytes

| Parameter | |
| :--- | :--- |
| **returns** | bytes written, or a negative native code |

### write_vector

```mach
pub fun write_vector(handle: usize, vectors: *IoVector, count: usize) i64
```

write several buffers in order, in one call where the OS has a gather write

| Parameter | |
| :--- | :--- |
| **returns** | bytes written, which may stop short of the whole, or a negative native code |

### open

```mach
pub fun open(dir: usize, path: *u8, flags: i32, mode: i32, out: *usize) i64
```

open a UTF-8 path relative to dir

on linux and darwin the bytes are the native name, so this is open_native.
on windows the path is converted to UTF-16 once, refusing malformed UTF-8,
and opened by open_native

| Parameter | |
| :--- | :--- |
| `dir` | a directory handle, or working_dir() |
| `out` | the new handle, written only on success |
| **returns** | 0, or a negative native code |

### open_native

```mach
pub fun open_native(dir: usize, name: *Unit, flags: i32, mode: i32, out: *usize) i64
```

open a name given in the host's native units relative to dir

the units reach the kernel unchanged: UTF-16 to the W APIs on windows, so an
unpaired surrogate opens what it names, and bytes to the open syscall on
linux and darwin, valid UTF-8 or not

| Parameter | |
| :--- | :--- |
| `dir` | a directory handle, or working_dir() |
| `name` | the nul-terminated name, in std.runtime.native units |
| `out` | the new handle, written only on success |
| **returns** | 0, or a negative native code |

### native_path

```mach
pub fun native_path(path: *u8, out: *NativePath) i64
```

convert a UTF-8 path once into native units, as each UTF-8 primitive does,
for a caller that walks or splits the name before it reaches the kernel

on linux and darwin the bytes already are the native name, so the path is
borrowed and only nil is refused. on windows it is converted to an owned
UTF-16 path with the refusals of every UTF-8 primitive: nil, empty or
malformed UTF-8 is EINVAL and a path over the converter's limit ERANGE

| Parameter | |
| :--- | :--- |
| `out` | the native path, written only on success and released with native_path_dnit |
| **returns** | 0, or a negative native code |

### native_path_dnit

```mach
pub fun native_path_dnit(path: *NativePath)
```

release a path native_path gave, owned or borrowed

### native_spelling

```mach
pub fun native_spelling(name: *Unit, length: usize, out: *u8, capacity: usize) i64
```

a native name spelled in UTF-8, the reverse of native_path, not terminated

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| `length` | its length in units |
| `out` | destination for the bytes, or nil to measure |
| **returns** | the byte count written or measured, EINVAL for a name with no UTF-8 spelling, which only windows can hold, or ERANGE when out is too small. linux and darwin names are bytes, spelled as they are |

### close

```mach
pub fun close(handle: usize) i64
```

close a handle

| Parameter | |
| :--- | :--- |
| `handle` | the handle to release, invalid after the call whatever it returns |
| **returns** | 0, or a negative native code |

### sync_fd

```mach
pub fun sync_fd(handle: usize) i64
```

windows directory sync certifies ntfs only and returns enotsup on other filesystems

### stat

```mach
pub fun stat(handle: usize, st: *impl.stat_t) i64
```

read the metadata of the object a handle holds

| Parameter | |
| :--- | :--- |
| `handle` | an open handle |
| `st` | filled on success |
| **returns** | 0, or a negative native code |

### set_mode

```mach
pub fun set_mode(handle: usize, mode: i32) i64
```

set the permission bits of the object a handle holds

a host whose access control cannot represent mode refuses it with a code
error_kind reads as unsupported and leaves the object unchanged

| Parameter | |
| :--- | :--- |
| `handle` | an open handle |
| `mode` | the permission bits |
| **returns** | 0, or a negative native code |

### set_mode_at

```mach
pub fun set_mode_at(dir: usize, name: *u8, mode: i32) i64
```

set_mode for a UTF-8 name relative to dir, which does not follow a final link

| Parameter | |
| :--- | :--- |
| `dir` | a directory handle, or working_dir() |
| `name` | the nul-terminated name |
| `mode` | the permission bits |
| **returns** | 0, or a negative native code |

### set_mode_at_native

```mach
pub fun set_mode_at_native(dir: usize, name: *Unit, mode: i32) i64
```

set_mode_at for a name in the host's native units, which reach the kernel unchanged

### file_identity

```mach
pub fun file_identity(handle: usize, out: *std.system.file_identity.Identity) i64
```

the identity of the object a handle holds

| Parameter | |
| :--- | :--- |
| `handle` | an open handle |
| `out` | filled on success |
| **returns** | 0, or a negative native code |

### identity_at

```mach
pub fun identity_at(dir: usize, path: *u8, out: *std.system.file_identity.Identity) i64
```

the identity of the object a UTF-8 path names relative to dir

| Parameter | |
| :--- | :--- |
| `dir` | a directory handle, or working_dir() |
| `path` | the nul-terminated path |
| `out` | filled on success |
| **returns** | 0, or a negative native code |

### identity_at_native

```mach
pub fun identity_at_native(dir: usize, name: *Unit, out: *std.system.file_identity.Identity) i64
```

identity_at for a name in the host's native units

### retain_identity_at

```mach
pub fun retain_identity_at(dir: usize, path: *u8, access: std.system.file_identity.Access, out: *std.system.file_identity.Identity, handle: *usize) i64
```

open path relative to dir and pin its identity

| Parameter | |
| :--- | :--- |
| `handle` | the retained handle, written only on success |
| **returns** | 0, or a negative native code |

### retain_identity_at_native

```mach
pub fun retain_identity_at_native(dir: usize, name: *Unit, access: std.system.file_identity.Access, out: *std.system.file_identity.Identity, handle: *usize) i64
```

retain_identity_at for a name in the host's native units

### publication_capabilities

```mach
pub fun publication_capabilities(handle: usize) i64
```

the publication guarantees the filesystem holding handle gives

| Parameter | |
| :--- | :--- |
| `handle` | an open handle on the filesystem |
| **returns** | a mask of PUBLICATION_CLAIMS, PUBLICATION_RETAIN_REPLACE and PUBLICATION_READ_RETAIN_REPLACE, or a negative native code |

### stat_path

```mach
pub fun stat_path(dir: usize, path: *u8, st: *impl.stat_t, flags: i32) i64
```

read the metadata of the object a UTF-8 path names relative to dir

| Parameter | |
| :--- | :--- |
| `dir` | a directory handle, or working_dir() |
| `path` | the nul-terminated path |
| `st` | filled on success |
| `flags` | AT_SYMLINK_NOFOLLOW to read a final link itself, or 0 |
| **returns** | 0, or a negative native code |

### stat_path_native

```mach
pub fun stat_path_native(dir: usize, name: *Unit, st: *impl.stat_t, flags: i32) i64
```

stat_path for a name in the host's native units

### unlink

```mach
pub fun unlink(dir: usize, path: *u8, flags: i32) i64
```

remove a UTF-8 path relative to dir, converted as open converts it

### unlink_native

```mach
pub fun unlink_native(dir: usize, name: *Unit, flags: i32) i64
```

remove a name given in the host's native units, which reach the kernel unchanged

### rename

```mach
pub fun rename(old_dir: usize, old_path: *u8, new_dir: usize, new_path: *u8) i64
```

rename a UTF-8 path relative to old_dir to one relative to new_dir

| Parameter | |
| :--- | :--- |
| `old_dir` | a directory handle, or working_dir() |
| `old_path` | the nul-terminated source path |
| `new_dir` | a directory handle, or working_dir() |
| `new_path` | the nul-terminated destination path |
| **returns** | 0, or a negative native code |

### rename_native

```mach
pub fun rename_native(old_dir: usize, old_name: *Unit, new_dir: usize, new_name: *Unit) i64
```

rename names given in the host's native units

### make_dir

```mach
pub fun make_dir(dir: usize, path: *u8, mode: i32) i64
```

make a directory at a UTF-8 path relative to dir

| Parameter | |
| :--- | :--- |
| `dir` | a directory handle, or working_dir() |
| `path` | the nul-terminated path |
| `mode` | the permission bits |
| **returns** | 0, or a negative native code |

### make_dir_native

```mach
pub fun make_dir_native(dir: usize, name: *Unit, mode: i32) i64
```

make_dir for a name in the host's native units

### directory_init

```mach
pub fun directory_init(out: *impl.DirectoryCursor, handle: usize) impl.DirectoryInitResult
```

initialize a cursor in its final storage. it borrows handle until directory_dnit

### directory_next_native

```mach
pub fun directory_next_native(cursor: *impl.DirectoryCursor, out: *NativeEntry) i64
```

next in the host's native units: one borrowed entry, zero eof or a terminal
negative error. every entry is yielded, whatever its spelling

### directory_refused_native

```mach
pub fun directory_refused_native(cursor: *impl.DirectoryCursor, out: *NativeEntry) i64
```

the entry the last directory_next refused for having no UTF-8 spelling

| Parameter | |
| :--- | :--- |
| `out` | the entry in native units, borrowed until the next cursor operation |
| **returns** | 1 with out filled, 0 when the last call refused no entry, or EINVAL for a cursor that is not active. linux and darwin names are bytes, so there it is always 0 |

### access

```mach
pub fun access(dir: usize, path: *u8, mode: i32, flags: i32) i64
```

check that a UTF-8 path relative to dir is accessible

| Parameter | |
| :--- | :--- |
| `dir` | a directory handle, or working_dir() |
| `path` | the nul-terminated path |
| `mode` | the access to check, which windows ignores, checking only that the path can be read as stat_path reads it |
| `flags` | AT_* flags |
| **returns** | 0 when accessible, or a negative native code |

### access_native

```mach
pub fun access_native(dir: usize, name: *Unit, mode: i32, flags: i32) i64
```

access for a name in the host's native units

### seek

```mach
pub fun seek(handle: usize, offset: i64, whence: i32) i64
```

move a handle's file offset

| Parameter | |
| :--- | :--- |
| `handle` | an open handle |
| `offset` | the byte offset, relative to whence |
| `whence` | SEEK_SET, SEEK_CUR or SEEK_END |
| **returns** | the resulting offset, or a negative native code |

### lock_fd

```mach
pub fun lock_fd(handle: usize, op: i32) i64
```

take or release an advisory whole-file lock

| Parameter | |
| :--- | :--- |
| `handle` | an open handle, a regular file where the lock must be portable |
| `op` | LOCK_SH, LOCK_EX or LOCK_UN, optionally combined with LOCK_NB |
| **returns** | 0, or a negative native code, EAGAIN when LOCK_NB was set and another holder has the lock |

### exit

```mach
#[noreturn]
pub fun exit(status: u32)
```

end the process with status, never returning

### spawn_redirected

```mach
pub fun spawn_redirected(pathname: *u8, argv: **u8, envp: std.system.os.shared.Environment, input: usize, output: usize, error_out: usize) i64
```

spawn with the child's standard handles replaced

| Parameter | |
| :--- | :--- |
| **returns** | the child's pid, or a negative native code |

### spawn_redirected_in

```mach
pub fun spawn_redirected_in(pathname: *u8, argv: **u8, envp: std.system.os.shared.Environment, cwd: *u8, input: usize, output: usize, error_out: usize) i64
```

spawn_redirected with the child starting in cwd

| Parameter | |
| :--- | :--- |
| `cwd` | the child's working directory, or nil to inherit this process's |
| **returns** | the child's pid, or a negative native code |

### spawn_redirected_native

```mach
pub fun spawn_redirected_native(pathname: *Unit, argv: **Unit, envp: std.system.os.shared.NativeEnvironment, input: usize, output: usize, error_out: usize) i64
```

spawn_redirected from an executable, arguments and environment in native units

### spawn_redirected_in_native

```mach
pub fun spawn_redirected_in_native(pathname: *Unit, argv: **Unit, envp: std.system.os.shared.NativeEnvironment, cwd: *Unit, input: usize, output: usize, error_out: usize) i64
```

spawn_redirected_in from an executable, arguments, environment and directory
in native units

### pipe

```mach
pub fun pipe(read_end: *usize, write_end: *usize) i64
```

a unidirectional pipe

| Parameter | |
| :--- | :--- |
| `read_end` | the reading handle, written only on success |
| `write_end` | the writing handle, written only on success |
| **returns** | 0, or a negative native code |

### watch_add

Only where `capability.HAS_WATCH`.

```mach
pub fun watch_add(port: *impl.WatchPort, slot: *impl.WatchSlot, dir: usize, path: *u8, kind: u32) i64
```

watch what a UTF-8 path names against dir, as kind says

WATCH_ENTRIES watches the names a directory holds: a notice follows a
name added, removed or renamed in it, and none a write to a file in it.
WATCH_FILE watches a file by its path: a notice follows a write, a status
change, its removal, its replacement by another file and its appearing
where none was, so the file need not exist, though its directory must.
linux and darwin follow a last component that is a symbolic link to the
file it names. windows watches it as its directory holds it

| Parameter | |
| :--- | :--- |
| `port` | the open watcher |
| `slot` | receives the watch, and stays where it is until watch_drop |
| `dir` | a directory handle, or working_dir(), which stays open until watch_drop |
| `path` | what to watch, which stays readable and unchanged until watch_drop |
| `kind` | WATCH_ENTRIES or WATCH_FILE |
| **returns** | 0, or a negative native code, which leaves the slot not added |

### watch_add_native

Only where `capability.HAS_WATCH`.

```mach
pub fun watch_add_native(port: *impl.WatchPort, slot: *impl.WatchSlot, dir: usize, name: *Unit, kind: u32) i64
```

watch_add for a name in the host's native units, which reach the kernel
unchanged

### realtime

```mach
pub fun realtime(out: *Timespec) i64
```

read the wall-clock time

| Parameter | |
| :--- | :--- |
| `out` | pointer to Timespec to populate |
| **returns** | 0 on success, negative errno on failure |

### monotonic

```mach
pub fun monotonic(out: *Timespec) i64
```

read the monotonic clock

| Parameter | |
| :--- | :--- |
| `out` | pointer to Timespec to populate |
| **returns** | 0 on success, negative errno on failure |

### error_message

```mach
pub fun error_message(code: i64) str
```

the native text for a code, "not an error" for one that is not negative

### error

```mach
pub fun error(code: i64, operation: std.io.error.Operation) std.io.error.Error
```

the io error for a native code a primitive returned

| Parameter | |
| :--- | :--- |
| `code` | the primitive's negative return |
| `operation` | the operation that failed |
| **returns** | the error, classified by error_kind and keeping the native code |

### message

```mach
pub fun message(failure: std.io.error.Error) str
```

the text for an io error: the native message when a native code is behind
it, otherwise the name of its kind

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Timespec` | `rec` | [`std.system.os.shared.Timespec`](os/shared.md#timespec) | abstract types |
| `IoQueue` | `rec` | [`std.system.os.shared.IoQueue`](os/shared.md#ioqueue) | native wait queue state owned by the portable completion runtime |
| `Waitable` | `rec` | [`std.system.os.shared.Waitable`](os/shared.md#waitable) | a native object a wait can watch beside others: a descriptor polled for reading on posix, a handle a wait is signalled through on windows |
| `NativePath` | `rec` | [`std.system.os.shared.NativePath`](os/shared.md#nativepath) | a whole path in native units, nul-terminated, as native_path gives it |
| `IoVector` | `rec` | [`std.system.os.shared.IoVector`](os/shared.md#iovector) | one buffer of a gather write, laid out as struct iovec on linux and darwin and as wasi's ciovec |
| `stat_t` | `rec` | [`std.system.os.linux.shared.stat_t`](os/linux/shared.md#stat_t), [`std.system.os.darwin.shared.stat_t`](os/darwin/shared.md#stat_t), [`std.system.os.windows.shared.stat_t`](os/windows/shared.md#stat_t) or [`std.system.os.wasi.preview1.stat_t`](os/wasi/preview1.md#stat_t) | kernel ABI types |
| `DirectoryCursor` | `rec` | [`std.system.os.linux.shared.DirectoryCursor`](os/linux/shared.md#directorycursor), [`std.system.os.darwin.shared.DirectoryCursor`](os/darwin/shared.md#directorycursor), [`std.system.os.windows.shared.DirectoryCursor`](os/windows/shared.md#directorycursor) or [`std.system.os.wasi.preview1.DirectoryCursor`](os/wasi/preview1.md#directorycursor) | initialize cursors in final storage and keep the borrowed fd open until close |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](os/shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `NativeEntry` | `rec` | [`std.system.os.shared.NativeEntry`](os/shared.md#nativeentry) | a directory entry in native units, borrowed until the next cursor operation like a DirectoryEntry |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](os/shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `O_RDONLY` | `val` | [`std.system.os.linux.shared.O_RDONLY`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.O_RDONLY`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.O_RDONLY`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.O_RDONLY`](os/wasi/shared.md#constants) | file access modes |
| `O_WRONLY` | `val` | [`std.system.os.linux.shared.O_WRONLY`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.O_WRONLY`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.O_WRONLY`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.O_WRONLY`](os/wasi/shared.md#constants) |  |
| `O_RDWR` | `val` | [`std.system.os.linux.shared.O_RDWR`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.O_RDWR`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.O_RDWR`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.O_RDWR`](os/wasi/shared.md#constants) |  |
| `O_CREAT` | `val` | [`std.system.os.linux.shared.O_CREAT`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.O_CREAT`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.O_CREAT`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.O_CREAT`](os/wasi/shared.md#constants) |  |
| `O_EXCL` | `val` | [`std.system.os.linux.shared.O_EXCL`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.O_EXCL`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.O_EXCL`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.O_EXCL`](os/wasi/shared.md#constants) |  |
| `O_TRUNC` | `val` | [`std.system.os.linux.shared.O_TRUNC`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.O_TRUNC`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.O_TRUNC`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.O_TRUNC`](os/wasi/shared.md#constants) |  |
| `O_APPEND` | `val` | [`std.system.os.linux.shared.O_APPEND`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.O_APPEND`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.O_APPEND`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.O_APPEND`](os/wasi/shared.md#constants) |  |
| `O_DIRECTORY` | `val` | [`std.system.os.linux.shared.O_DIRECTORY`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.O_DIRECTORY`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.O_DIRECTORY`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.O_DIRECTORY`](os/wasi/shared.md#constants) | O_DIRECTORY, O_NOFOLLOW, and O_DIRECT are arch-gated, and ARM shifts them relative to asm-generic |
| `AT_SYMLINK_NOFOLLOW` | `val` | [`std.system.os.linux.shared.AT_SYMLINK_NOFOLLOW`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.AT_SYMLINK_NOFOLLOW`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.AT_SYMLINK_NOFOLLOW`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.AT_SYMLINK_NOFOLLOW`](os/wasi/shared.md#constants) | directory helpers |
| `AT_REMOVEDIR` | `val` | [`std.system.os.linux.shared.AT_REMOVEDIR`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.AT_REMOVEDIR`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.AT_REMOVEDIR`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.AT_REMOVEDIR`](os/wasi/shared.md#constants) |  |
| `LOCK_SH` | `val` | [`std.system.os.linux.shared.LOCK_SH`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.LOCK_SH`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.LOCK_SH`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.LOCK_SH`](os/wasi/shared.md#constants) | advisory file-lock operations |
| `LOCK_EX` | `val` | [`std.system.os.linux.shared.LOCK_EX`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.LOCK_EX`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.LOCK_EX`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.LOCK_EX`](os/wasi/shared.md#constants) |  |
| `LOCK_NB` | `val` | [`std.system.os.linux.shared.LOCK_NB`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.LOCK_NB`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.LOCK_NB`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.LOCK_NB`](os/wasi/shared.md#constants) |  |
| `LOCK_UN` | `val` | [`std.system.os.linux.shared.LOCK_UN`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.LOCK_UN`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.LOCK_UN`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.LOCK_UN`](os/wasi/shared.md#constants) |  |
| `S_IFMT` | `val` | [`std.system.os.linux.shared.S_IFMT`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.S_IFMT`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.S_IFMT`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.S_IFMT`](os/wasi/shared.md#constants) | stat mode flags |
| `S_IFDIR` | `val` | [`std.system.os.linux.shared.S_IFDIR`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.S_IFDIR`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.S_IFDIR`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.S_IFDIR`](os/wasi/shared.md#constants) |  |
| `S_IFREG` | `val` | [`std.system.os.linux.shared.S_IFREG`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.S_IFREG`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.S_IFREG`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.S_IFREG`](os/wasi/shared.md#constants) |  |
| `S_IFLNK` | `val` | [`std.system.os.linux.shared.S_IFLNK`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.S_IFLNK`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.S_IFLNK`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.S_IFLNK`](os/wasi/shared.md#constants) |  |
| `SEEK_SET` | `val` | [`std.system.os.shared.SEEK_SET`](os/shared.md#constants) | seek whence |
| `SEEK_CUR` | `val` | [`std.system.os.shared.SEEK_CUR`](os/shared.md#constants) |  |
| `SEEK_END` | `val` | [`std.system.os.shared.SEEK_END`](os/shared.md#constants) |  |
| `THREAD_PRIORITY_NORMAL` | `val` | [`std.system.os.shared.THREAD_PRIORITY_NORMAL`](os/shared.md#constants) | thread priority levels |
| `THREAD_PRIORITY_BACKGROUND` | `val` | [`std.system.os.shared.THREAD_PRIORITY_BACKGROUND`](os/shared.md#constants) |  |
| `PROT_NONE` | `val` | [`std.system.os.shared.PROT_NONE`](os/shared.md#constants) | memory protection |
| `PROT_READ` | `val` | [`std.system.os.shared.PROT_READ`](os/shared.md#constants) |  |
| `PROT_WRITE` | `val` | [`std.system.os.shared.PROT_WRITE`](os/shared.md#constants) |  |
| `PROT_EXEC` | `val` | [`std.system.os.shared.PROT_EXEC`](os/shared.md#constants) |  |
| `ADVISE_NORMAL` | `val` | [`std.system.os.shared.ADVISE_NORMAL`](os/shared.md#constants) | memory advisory hints |
| `ADVISE_RANDOM` | `val` | [`std.system.os.shared.ADVISE_RANDOM`](os/shared.md#constants) |  |
| `ADVISE_SEQUENTIAL` | `val` | [`std.system.os.shared.ADVISE_SEQUENTIAL`](os/shared.md#constants) |  |
| `ADVISE_WILL_NEED` | `val` | [`std.system.os.shared.ADVISE_WILL_NEED`](os/shared.md#constants) |  |
| `ADVISE_DONT_NEED` | `val` | [`std.system.os.shared.ADVISE_DONT_NEED`](os/shared.md#constants) |  |
| `allocate` | `fun` | [`std.system.os.linux.shared.allocate`](os/linux/shared.md#allocate), [`std.system.os.darwin.shared.allocate`](os/darwin/shared.md#allocate), [`std.system.os.windows.shared.allocate`](os/windows/shared.md#allocate) or [`std.memory.linear.allocate`](../memory/linear.md#allocate) | memory |
| `deallocate` | `fun` | [`std.system.os.linux.shared.deallocate`](os/linux/shared.md#deallocate), [`std.system.os.darwin.shared.deallocate`](os/darwin/shared.md#deallocate), [`std.system.os.windows.shared.deallocate`](os/windows/shared.md#deallocate) or [`std.system.os.wasi.shared.deallocate`](os/wasi/shared.md#deallocate) | free memory via munmap |
| `reserve` | `fun` | [`std.system.os.linux.shared.reserve`](os/linux/shared.md#reserve), [`std.system.os.darwin.shared.reserve`](os/darwin/shared.md#reserve), [`std.system.os.windows.shared.reserve`](os/windows/shared.md#reserve) or [`std.system.os.wasi.shared.reserve`](os/wasi/shared.md#reserve) | reserve address space with no access and no commit charge, for commit to make usable a piece at a time |
| `commit` | `fun` | [`std.system.os.linux.shared.commit`](os/linux/shared.md#commit), [`std.system.os.darwin.shared.commit`](os/darwin/shared.md#commit), [`std.system.os.windows.shared.commit`](os/windows/shared.md#commit) or [`std.system.os.wasi.shared.commit`](os/wasi/shared.md#commit) | make reserved pages readable and writable via mprotect, charged on commit |
| `reallocate` | `fun` | [`std.system.os.linux.shared.reallocate`](os/linux/shared.md#reallocate), [`std.system.os.darwin.shared.reallocate`](os/darwin/shared.md#reallocate), [`std.system.os.windows.shared.reallocate`](os/windows/shared.md#reallocate) or [`std.memory.linear.reallocate`](../memory/linear.md#reallocate) | resize a memory region via mremap |
| `grow` | `fun` | [`std.system.os.linux.shared.grow`](os/linux/shared.md#grow), [`std.system.os.darwin.shared.grow`](os/darwin/shared.md#grow), [`std.system.os.windows.shared.grow`](os/windows/shared.md#grow) or [`std.system.os.wasi.shared.grow`](os/wasi/shared.md#grow) | grow a mapping without a copy, in place or moved to a start aligned to align |
| `RANDOM_FILL_SECRET_MAX` | `val` | [`std.system.os.secret.RANDOM_FILL_MAX`](os/secret.md#constants) | the most bytes one random_fill_secret call accepts |
| `SECRET_ALIGN` | `val` | [`std.system.os.secret.ALIGN`](os/secret.md#constants) | the alignment every secret allocation starts on |
| `SECRET_LOCKS` | `val` | [`std.system.os.secret.LOCKS`](os/secret.md#constants) | whether this host locks secret pages |
| `SecretStatus` | `rec` | [`std.system.os.secret.Status`](os/secret.md#status) | how a secret allocation ended: a native code, and whether the host refused the lock |
| `heap_region_base` | `fun` | [`std.system.os.linux.shared.heap_region_base`](os/linux/shared.md#heap_region_base), [`std.system.os.darwin.shared.heap_region_base`](os/darwin/shared.md#heap_region_base), [`std.system.os.windows.shared.heap_region_base`](os/windows/shared.md#heap_region_base) or [`std.memory.linear.heap_region_base`](../memory/linear.md#heap_region_base) | query the current program break via brk(0) |
| `heap_region_extend` | `fun` | [`std.system.os.linux.shared.heap_region_extend`](os/linux/shared.md#heap_region_extend), [`std.system.os.darwin.shared.heap_region_extend`](os/darwin/shared.md#heap_region_extend), [`std.system.os.windows.shared.heap_region_extend`](os/windows/shared.md#heap_region_extend) or [`std.memory.linear.heap_region_extend`](../memory/linear.md#heap_region_extend) | set the program break to addr via brk |
| `protect` | `fun` | [`std.system.os.linux.shared.protect`](os/linux/shared.md#protect), [`std.system.os.darwin.shared.protect`](os/darwin/shared.md#protect), [`std.system.os.windows.shared.protect`](os/windows/shared.md#protect) or [`std.system.os.wasi.shared.protect`](os/wasi/shared.md#protect) | change protection on a memory region via mprotect |
| `lock` | `fun` | [`std.system.os.linux.shared.lock`](os/linux/shared.md#lock), [`std.system.os.darwin.shared.lock`](os/darwin/shared.md#lock), [`std.system.os.windows.shared.lock`](os/windows/shared.md#lock) or [`std.system.os.wasi.shared.lock`](os/wasi/shared.md#lock) | lock a memory region into physical RAM via mlock |
| `unlock` | `fun` | [`std.system.os.linux.shared.unlock`](os/linux/shared.md#unlock), [`std.system.os.darwin.shared.unlock`](os/darwin/shared.md#unlock), [`std.system.os.windows.shared.unlock`](os/windows/shared.md#unlock) or [`std.system.os.wasi.shared.unlock`](os/wasi/shared.md#unlock) | unlock a previously locked memory region via munlock |
| `advise` | `fun` | [`std.system.os.linux.shared.advise`](os/linux/shared.md#advise), [`std.system.os.darwin.shared.advise`](os/darwin/shared.md#advise), [`std.system.os.windows.shared.advise`](os/windows/shared.md#advise) or [`std.system.os.wasi.shared.advise`](os/wasi/shared.md#advise) | advise the kernel on expected access patterns via madvise |
| `page_size` | `fun` | [`std.system.os.linux.x86_64.page_size`](os/linux/x86_64.md#page_size), [`std.system.os.linux.aarch64.page_size`](os/linux/aarch64.md#page_size), [`std.system.os.linux.riscv64.page_size`](os/linux/riscv64.md#page_size), [`std.system.os.linux.riscv32.page_size`](os/linux/riscv32.md#page_size), [`std.system.os.darwin.shared.page_size`](os/darwin/shared.md#page_size), [`std.system.os.windows.shared.page_size`](os/windows/shared.md#page_size) or [`std.memory.linear.page_size`](../memory/linear.md#page_size) | return the system page size |
| `map_alignment` | `fun` | [`std.system.os.linux.x86_64.map_alignment`](os/linux/x86_64.md#map_alignment), [`std.system.os.linux.aarch64.map_alignment`](os/linux/aarch64.md#map_alignment), [`std.system.os.linux.riscv64.map_alignment`](os/linux/riscv64.md#map_alignment), [`std.system.os.linux.riscv32.map_alignment`](os/linux/riscv32.md#map_alignment), [`std.system.os.darwin.shared.map_alignment`](os/darwin/shared.md#map_alignment), [`std.system.os.windows.shared.map_alignment`](os/windows/shared.md#map_alignment) or [`std.system.os.wasi.shared.map_alignment`](os/wasi/shared.md#map_alignment) | the alignment map_file requires of an offset, the page size |
| `sync_file` | `fun` | [`std.system.os.linux.shared.sync_file`](os/linux/shared.md#sync_file), [`std.system.os.darwin.shared.sync_file`](os/darwin/shared.md#sync_file), [`std.system.os.windows.shared.sync_file`](os/windows/shared.md#sync_file) or [`std.system.os.wasi.preview1.sync_file`](os/wasi/preview1.md#sync_file) | flush a memory-mapped region to its backing file via msync |
| `PUBLICATION_CLAIMS` | `val` | [`std.system.os.shared.PUBLICATION_CLAIMS`](os/shared.md#constants) | independently qualified cooperative publication capabilities |
| `PUBLICATION_RETAIN_REPLACE` | `val` | [`std.system.os.shared.PUBLICATION_RETAIN_REPLACE`](os/shared.md#constants) |  |
| `PUBLICATION_READ_RETAIN_REPLACE` | `val` | [`std.system.os.shared.PUBLICATION_READ_RETAIN_REPLACE`](os/shared.md#constants) |  |
| `symlink` | `fun` | [`std.system.os.linux.shared.symlink`](os/linux/shared.md#symlink), [`std.system.os.darwin.shared.symlink`](os/darwin/shared.md#symlink), [`std.system.os.windows.shared.symlink`](os/windows/shared.md#symlink) or [`std.system.os.wasi.preview1.symlink`](os/wasi/preview1.md#symlink) | create a symbolic link at linkpath pointing to target |
| `symlink_native` | `fun` | [`std.system.os.linux.shared.symlink`](os/linux/shared.md#symlink), [`std.system.os.darwin.shared.symlink`](os/darwin/shared.md#symlink), [`std.system.os.windows.shared.symlink_native`](os/windows/shared.md#symlink_native) or [`std.system.os.wasi.preview1.symlink`](os/wasi/preview1.md#symlink) | symlink(target, linkpath) for names in the host's native units |
| `directory_next` | `fun` | [`std.system.os.linux.shared.directory_next`](os/linux/shared.md#directory_next), [`std.system.os.darwin.shared.directory_next`](os/darwin/shared.md#directory_next), [`std.system.os.windows.shared.directory_next`](os/windows/shared.md#directory_next) or [`std.system.os.wasi.preview1.directory_next`](os/wasi/preview1.md#directory_next) | next returns one borrowed entry, zero eof or a negative error |
| `directory_dnit` | `fun` | [`std.system.os.linux.shared.directory_dnit`](os/linux/shared.md#directory_dnit), [`std.system.os.darwin.shared.directory_dnit`](os/darwin/shared.md#directory_dnit), [`std.system.os.windows.shared.directory_dnit`](os/windows/shared.md#directory_dnit) or [`std.system.os.wasi.preview1.directory_dnit`](os/wasi/preview1.md#directory_dnit) | directory_dnit consumes the cursor and reports cleanup independently of iteration |
| `abort` | `fun` | [`std.system.os.linux.shared.abort`](os/linux/shared.md#abort), [`std.system.os.darwin.shared.abort`](os/darwin/shared.md#abort), [`std.system.os.windows.shared.abort`](os/windows/shared.md#abort) or [`std.system.os.wasi.preview1.abort`](os/wasi/preview1.md#abort) | abort the process immediately with exit code 255 |
| `stack_bounds` | `fun` | [`std.system.os.linux.x86_64.stack_bounds`](os/linux/x86_64.md#stack_bounds), [`std.system.os.linux.aarch64.stack_bounds`](os/linux/aarch64.md#stack_bounds), [`std.system.os.linux.riscv64.stack_bounds`](os/linux/riscv64.md#stack_bounds), [`std.system.os.linux.riscv32.stack_bounds`](os/linux/riscv32.md#stack_bounds), [`std.system.os.darwin.shared.stack_bounds`](os/darwin/shared.md#stack_bounds), [`std.system.os.windows.shared.stack_bounds`](os/windows/shared.md#stack_bounds) or [`std.system.os.wasi.preview1.stack_bounds`](os/wasi/preview1.md#stack_bounds) | the calling thread's stack bounds, low to one past high, read without a system call from what the implementation recorded once; false where it knows none |
| `panic_sink` | `fun` | [`std.system.panic.panic_sink`](panic.md#panic_sink) | write msg to the process's error stream and end the process, never returning |
| `terminate_child` | `fun` | [`std.system.os.linux.shared.terminate_child`](os/linux/shared.md#terminate_child), [`std.system.os.darwin.shared.terminate_child`](os/darwin/shared.md#terminate_child), [`std.system.os.windows.shared.terminate_child`](os/windows/shared.md#terminate_child) or [`std.system.os.wasi.preview1.terminate_child`](os/wasi/preview1.md#terminate_child) | forcefully stop a spawned child without reaping it |
| `EnvironmentOf` | `tag` | [`std.system.os.shared.EnvironmentOf`](os/shared.md#environmentof) | the spawns take the executable, the arguments, the environment entries and the working directory as UTF-8 or, in the _native forms, as nul-terminated std.runtime.native units that reach the kernel unchanged |
| `Environment` | `def` | [`std.system.os.shared.Environment`](os/shared.md#environment) | the environment of a UTF-8 spawn, its entries in UTF-8 |
| `NativeEnvironment` | `def` | [`std.system.os.shared.NativeEnvironment`](os/shared.md#nativeenvironment) | the environment of a native spawn, its entries in std.runtime.native units |
| `spawn` | `fun` | [`std.system.os.linux.shared.spawn`](os/linux/shared.md#spawn), [`std.system.os.darwin.shared.spawn`](os/darwin/shared.md#spawn), [`std.system.os.windows.shared.spawn`](os/windows/shared.md#spawn) or [`std.system.os.wasi.preview1.spawn`](os/wasi/preview1.md#spawn) | create a child process running the given program |
| `spawn_in` | `fun` | [`std.system.os.linux.shared.spawn_in`](os/linux/shared.md#spawn_in), [`std.system.os.darwin.shared.spawn_in`](os/darwin/shared.md#spawn_in), [`std.system.os.windows.shared.spawn_in`](os/windows/shared.md#spawn_in) or [`std.system.os.wasi.preview1.spawn_in`](os/wasi/preview1.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_native` | `fun` | [`std.system.os.linux.shared.spawn`](os/linux/shared.md#spawn), [`std.system.os.darwin.shared.spawn`](os/darwin/shared.md#spawn), [`std.system.os.windows.shared.spawn_native`](os/windows/shared.md#spawn_native) or [`std.system.os.wasi.preview1.spawn`](os/wasi/preview1.md#spawn) | create a child process running the given program |
| `spawn_in_native` | `fun` | [`std.system.os.linux.shared.spawn_in`](os/linux/shared.md#spawn_in), [`std.system.os.darwin.shared.spawn_in`](os/darwin/shared.md#spawn_in), [`std.system.os.windows.shared.spawn_in_native`](os/windows/shared.md#spawn_in_native) or [`std.system.os.wasi.preview1.spawn_in`](os/wasi/preview1.md#spawn_in) | create a child process running the given program from `cwd` |
| `getpid` | `fun` | [`std.system.os.linux.shared.getpid`](os/linux/shared.md#getpid), [`std.system.os.darwin.shared.getpid`](os/darwin/shared.md#getpid), [`std.system.os.windows.shared.getpid`](os/windows/shared.md#getpid) or [`std.system.os.wasi.preview1.getpid`](os/wasi/preview1.md#getpid) | return the current process ID |
| `ignore_sigpipe` | `fun` | [`std.system.os.linux.shared.ignore_sigpipe`](os/linux/shared.md#ignore_sigpipe), [`std.system.os.darwin.shared.ignore_sigpipe`](os/darwin/shared.md#ignore_sigpipe), [`std.system.os.windows.shared.ignore_sigpipe`](os/windows/shared.md#ignore_sigpipe) or [`std.system.os.wasi.preview1.ignore_sigpipe`](os/wasi/preview1.md#ignore_sigpipe) | ignore SIGPIPE for this process |
| `sleep` | `fun` | [`std.system.os.linux.shared.sleep`](os/linux/shared.md#sleep), [`std.system.os.darwin.shared.sleep`](os/darwin/shared.md#sleep), [`std.system.os.windows.shared.sleep`](os/windows/shared.md#sleep) or [`std.system.os.wasi.preview1.sleep`](os/wasi/preview1.md#sleep) | suspend execution for the given number of nanoseconds |
| `cpu_features` |  | [`std.system.os.linux.shared.cpu_features`](os/linux/shared.md#cpu_features), [`std.system.os.darwin.shared.cpu_features`](os/darwin/shared.md#cpu_features), [`std.system.os.windows.shared.cpu_features`](os/windows/shared.md#cpu_features) or [`std.system.os.wasi.cpu_features`](os/wasi.md) | a group a target does not claim has no member here, so naming one fails the build |
| `cpu_dit` |  | [`std.system.os.linux.shared.cpu_dit`](os/linux/shared.md#cpu_dit), [`std.system.os.darwin.shared.cpu_dit`](os/darwin/shared.md#cpu_dit), [`std.system.os.windows.shared.cpu_dit`](os/windows/shared.md#cpu_dit) or [`std.system.os.wasi.cpu_dit`](os/wasi.md) | a group a target does not claim has no member here, so naming one fails the build |
| `cpu_count` |  | [`std.system.os.linux.shared.cpu_count`](os/linux/shared.md#cpu_count), [`std.system.os.darwin.shared.cpu_count`](os/darwin/shared.md#cpu_count), [`std.system.os.windows.shared.cpu_count`](os/windows/shared.md#cpu_count) or [`std.system.os.wasi.cpu_count`](os/wasi.md) | the number of CPUs available to this process |
| `thread_affinity` |  | [`std.system.os.linux.shared.thread_affinity`](os/linux/shared.md#thread_affinity), [`std.system.os.darwin.shared.thread_affinity`](os/darwin/shared.md#thread_affinity), [`std.system.os.windows.shared.thread_affinity`](os/windows/shared.md#thread_affinity) or [`std.system.os.wasi.thread_affinity`](os/wasi.md) | read the calling thread's CPU affinity |
| `set_thread_affinity` |  | [`std.system.os.linux.shared.set_thread_affinity`](os/linux/shared.md#set_thread_affinity), [`std.system.os.darwin.shared.set_thread_affinity`](os/darwin/shared.md#set_thread_affinity), [`std.system.os.windows.shared.set_thread_affinity`](os/windows/shared.md#set_thread_affinity) or [`std.system.os.wasi.set_thread_affinity`](os/wasi.md) | pin the calling thread to the CPUs set in words |
| `thread_priority` |  | [`std.system.os.linux.shared.thread_priority`](os/linux/shared.md#thread_priority), [`std.system.os.darwin.shared.thread_priority`](os/darwin/shared.md#thread_priority), [`std.system.os.windows.shared.thread_priority`](os/windows/shared.md#thread_priority) or [`std.system.os.wasi.thread_priority`](os/wasi.md) | the calling thread's priority level |
| `set_thread_priority` |  | [`std.system.os.linux.shared.set_thread_priority`](os/linux/shared.md#set_thread_priority), [`std.system.os.darwin.shared.set_thread_priority`](os/darwin/shared.md#set_thread_priority), [`std.system.os.windows.shared.set_thread_priority`](os/windows/shared.md#set_thread_priority) or [`std.system.os.wasi.set_thread_priority`](os/wasi.md) | move the calling thread to a priority level by its nice |
| `getcwd` | `fun` | [`std.system.os.linux.shared.getcwd`](os/linux/shared.md#getcwd), [`std.system.os.darwin.shared.getcwd`](os/darwin/shared.md#getcwd), [`std.system.os.windows.shared.getcwd`](os/windows/shared.md#getcwd) or [`std.system.os.wasi.preview1.getcwd`](os/wasi/preview1.md#getcwd) | get the current working directory |
| `getcwd_native` | `fun` | [`std.system.os.linux.shared.getcwd`](os/linux/shared.md#getcwd), [`std.system.os.darwin.shared.getcwd`](os/darwin/shared.md#getcwd), [`std.system.os.windows.shared.getcwd_native`](os/windows/shared.md#getcwd_native) or [`std.system.os.wasi.preview1.getcwd`](os/wasi/preview1.md#getcwd) | getcwd(buf, size) in the host's native units, size counted in units, so a working directory whose path has no UTF-8 spelling is still reported |
| `getenv` | `fun` | [`std.system.os.linux.shared.getenv`](os/linux/shared.md#getenv), [`std.system.os.darwin.shared.getenv`](os/darwin/shared.md#getenv), [`std.system.os.windows.shared.getenv`](os/windows/shared.md#getenv) or [`std.system.os.wasi.preview1.getenv`](os/wasi/preview1.md#getenv) | look up an environment variable by name |
| `getenv_native` | `fun` | [`std.system.os.linux.shared.getenv`](os/linux/shared.md#getenv), [`std.system.os.darwin.shared.getenv`](os/darwin/shared.md#getenv), [`std.system.os.windows.shared.getenv_native`](os/windows/shared.md#getenv_native) or [`std.system.os.wasi.preview1.getenv`](os/wasi/preview1.md#getenv) | getenv(name, buf, cap) in the host's native units, cap and the length counted in units, so a value with no UTF-8 spelling is still read |
| `environ_native` | `fun` | [`std.system.os.linux.shared.environ`](os/linux/shared.md#environ), [`std.system.os.darwin.shared.environ`](os/darwin/shared.md#environ), [`std.system.os.windows.shared.environ_native`](os/windows/shared.md#environ_native) or [`std.system.os.wasi.preview1.environ`](os/wasi/preview1.md#environ) | the environment as the host holds it: a nil-terminated array of nul-terminated NAME=value entries in native units, captured once and kept for the life of the process, or nil when it cannot be read |
| `executable_path` | `fun` | [`std.system.os.linux.shared.executable_path`](os/linux/shared.md#executable_path), [`std.system.os.darwin.shared.executable_path`](os/darwin/shared.md#executable_path), [`std.system.os.windows.shared.executable_path`](os/windows/shared.md#executable_path) or [`std.system.os.wasi.preview1.executable_path`](os/wasi/preview1.md#executable_path) | the absolute path of the running executable under getcwd's contract: the length excluding the terminator, or ERANGE when it does not fit |
| `executable_path_native` | `fun` | [`std.system.os.linux.shared.executable_path`](os/linux/shared.md#executable_path), [`std.system.os.darwin.shared.executable_path`](os/darwin/shared.md#executable_path), [`std.system.os.windows.shared.executable_path_native`](os/windows/shared.md#executable_path_native) or [`std.system.os.wasi.preview1.executable_path`](os/wasi/preview1.md#executable_path) | executable_path(buf, size) in the host's native units, size counted in units, so a path with no UTF-8 spelling is still reported |
| `WNOHANG` | `val` | [`std.system.os.linux.shared.WNOHANG`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.WNOHANG`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.WNOHANG`](os/windows/shared.md#constants) or [`std.system.os.wasi.shared.WNOHANG`](os/wasi/shared.md#constants) |  |
| `wait` | `fun` | [`std.system.os.linux.shared.wait`](os/linux/shared.md#wait), [`std.system.os.darwin.shared.wait`](os/darwin/shared.md#wait), [`std.system.os.windows.shared.wait`](os/windows/shared.md#wait) or [`std.system.os.wasi.preview1.wait`](os/wasi/preview1.md#wait) | failures and no-event results leave the caller's status unchanged |
| `wait_pid` | `fun` | [`std.system.os.linux.shared.wait_pid`](os/linux/shared.md#wait_pid), [`std.system.os.darwin.shared.wait_pid`](os/darwin/shared.md#wait_pid), [`std.system.os.windows.shared.wait_pid`](os/windows/shared.md#wait_pid) or [`std.system.os.wasi.preview1.wait_pid`](os/wasi/preview1.md#wait_pid) | wait for a child state, as wait does with no resource usage |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](os/shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](os/shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](os/shared.md#memorylimit) | the locked-memory limit in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](os/shared.md#constants) | a limit with no bound |
| `open_file_limit` | `fun` | [`std.system.os.linux.shared.open_file_limit`](os/linux/shared.md#open_file_limit), [`std.system.os.darwin.shared.open_file_limit`](os/darwin/shared.md#open_file_limit), [`std.system.os.windows.shared.open_file_limit`](os/windows/shared.md#open_file_limit) or [`std.system.os.wasi.preview1.open_file_limit`](os/wasi/preview1.md#open_file_limit) | read this process's open-file limit |
| `set_open_file_limit` | `fun` | [`std.system.os.linux.shared.set_open_file_limit`](os/linux/shared.md#set_open_file_limit), [`std.system.os.darwin.shared.set_open_file_limit`](os/darwin/shared.md#set_open_file_limit), [`std.system.os.windows.shared.set_open_file_limit`](os/windows/shared.md#set_open_file_limit) or [`std.system.os.wasi.preview1.set_open_file_limit`](os/wasi/preview1.md#set_open_file_limit) | set this process's open-file limit |
| `locked_memory_limit` | `fun` | [`std.system.os.linux.shared.locked_memory_limit`](os/linux/shared.md#locked_memory_limit), [`std.system.os.darwin.shared.locked_memory_limit`](os/darwin/shared.md#locked_memory_limit), [`std.system.os.windows.shared.locked_memory_limit`](os/windows/shared.md#locked_memory_limit) or [`std.system.os.wasi.preview1.locked_memory_limit`](os/wasi/preview1.md#locked_memory_limit) | read this process's locked-memory limit in bytes |
| `ProcessWaitError` | `rec` | [`std.system.os.shared.ProcessWaitError`](os/shared.md#processwaiterror) | why a process wait or the release of a child's handle failed |
| `WaitResult` | `rec` | [`std.system.os.shared.WaitResult`](os/shared.md#waitresult) | pid is positive for an observation, zero for no event or an error |
| `PROCESS_OP_WAIT` | `val` | [`std.system.os.shared.PROCESS_OP_WAIT`](os/shared.md#constants) |  |
| `PROCESS_OP_STATUS` | `val` | [`std.system.os.shared.PROCESS_OP_STATUS`](os/shared.md#constants) |  |
| `PROCESS_OP_CLOSE` | `val` | [`std.system.os.shared.PROCESS_OP_CLOSE`](os/shared.md#constants) |  |
| `PROCESS_OP_SPAWN` | `val` | [`std.system.os.shared.PROCESS_OP_SPAWN`](os/shared.md#constants) |  |
| `PROCESS_OP_READ` | `val` | [`std.system.os.shared.PROCESS_OP_READ`](os/shared.md#constants) |  |
| `PROCESS_OP_PIPE` | `val` | [`std.system.os.shared.PROCESS_OP_PIPE`](os/shared.md#constants) |  |
| `PROCESS_OP_TERMINATE` | `val` | [`std.system.os.shared.PROCESS_OP_TERMINATE`](os/shared.md#constants) |  |
| `PROCESS_EXITED` | `val` | [`std.system.os.shared.PROCESS_EXITED`](os/shared.md#constants) | a process state observation, with a full native windows exit code |
| `PROCESS_SIGNALED` | `val` | [`std.system.os.shared.PROCESS_SIGNALED`](os/shared.md#constants) |  |
| `PROCESS_STOPPED` | `val` | [`std.system.os.shared.PROCESS_STOPPED`](os/shared.md#constants) |  |
| `PROCESS_CONTINUED` | `val` | [`std.system.os.shared.PROCESS_CONTINUED`](os/shared.md#constants) |  |
| `io_queue_create` |  | [`std.system.os.linux.shared.io_queue_create`](os/linux/shared.md#io_queue_create), [`std.system.os.darwin.shared.io_queue_create`](os/darwin/shared.md#io_queue_create), [`std.system.os.windows.shared.io_queue_create`](os/windows/shared.md#io_queue_create) or [`std.system.os.wasi.io_queue_create`](os/wasi.md) | completion wait queue |
| `io_queue_wait` |  | [`std.system.os.linux.shared.io_queue_wait`](os/linux/shared.md#io_queue_wait), [`std.system.os.darwin.shared.io_queue_wait`](os/darwin/shared.md#io_queue_wait), [`std.system.os.windows.shared.io_queue_wait`](os/windows/shared.md#io_queue_wait) or [`std.system.os.wasi.io_queue_wait`](os/wasi.md) | completion wait queue |
| `io_queue_wake` |  | [`std.system.os.linux.shared.io_queue_wake`](os/linux/shared.md#io_queue_wake), [`std.system.os.darwin.shared.io_queue_wake`](os/darwin/shared.md#io_queue_wake), [`std.system.os.windows.shared.io_queue_wake`](os/windows/shared.md#io_queue_wake) or [`std.system.os.wasi.io_queue_wake`](os/wasi.md) | completion wait queue |
| `io_queue_close` |  | [`std.system.os.linux.shared.io_queue_close`](os/linux/shared.md#io_queue_close), [`std.system.os.darwin.shared.io_queue_close`](os/darwin/shared.md#io_queue_close), [`std.system.os.windows.shared.io_queue_close`](os/windows/shared.md#io_queue_close) or [`std.system.os.wasi.io_queue_close`](os/wasi.md) | completion wait queue |
| `WatchPort` |  | [`std.system.os.linux.shared.WatchPort`](os/linux/shared.md#watchport), [`std.system.os.darwin.shared.WatchPort`](os/darwin/shared.md#watchport), [`std.system.os.windows.shared.WatchPort`](os/windows/shared.md#watchport) or [`std.system.os.wasi.WatchPort`](os/wasi.md) | watching: notices that a directory's names or a file changed, read without polling |
| `WatchSlot` |  | [`std.system.os.linux.shared.WatchSlot`](os/linux/shared.md#watchslot), [`std.system.os.darwin.shared.WatchSlot`](os/darwin/shared.md#watchslot), [`std.system.os.windows.shared.WatchSlot`](os/windows/shared.md#watchslot) or [`std.system.os.wasi.WatchSlot`](os/wasi.md) | watching: notices that a directory's names or a file changed, read without polling |
| `WatchNotice` | `rec` | [`std.system.os.shared.WatchNotice`](os/shared.md#watchnotice) | watching: notices that a directory's names or a file changed, read without polling |
| `WATCH_ENTRIES` | `val` | [`std.system.os.shared.WATCH_ENTRIES`](os/shared.md#constants) | watching: notices that a directory's names or a file changed, read without polling |
| `WATCH_FILE` | `val` | [`std.system.os.shared.WATCH_FILE`](os/shared.md#constants) | watching: notices that a directory's names or a file changed, read without polling |
| `WATCH_CHANGED` | `val` | [`std.system.os.shared.WATCH_CHANGED`](os/shared.md#constants) | watching: notices that a directory's names or a file changed, read without polling |
| `WATCH_GONE` | `val` | [`std.system.os.shared.WATCH_GONE`](os/shared.md#constants) | watching: notices that a directory's names or a file changed, read without polling |
| `WATCH_LOST` | `val` | [`std.system.os.shared.WATCH_LOST`](os/shared.md#constants) | watching: notices that a directory's names or a file changed, read without polling |
| `watch_open` |  | [`std.system.os.linux.shared.watch_open`](os/linux/shared.md#watch_open), [`std.system.os.darwin.shared.watch_open`](os/darwin/shared.md#watch_open), [`std.system.os.windows.shared.watch_open`](os/windows/shared.md#watch_open) or [`std.system.os.wasi.watch_open`](os/wasi.md) | watching: notices that a directory's names or a file changed, read without polling |
| `watch_close` |  | [`std.system.os.linux.shared.watch_close`](os/linux/shared.md#watch_close), [`std.system.os.darwin.shared.watch_close`](os/darwin/shared.md#watch_close), [`std.system.os.windows.shared.watch_close`](os/windows/shared.md#watch_close) or [`std.system.os.wasi.watch_close`](os/wasi.md) | watching: notices that a directory's names or a file changed, read without polling |
| `watch_waitable` |  | [`std.system.os.linux.shared.watch_waitable`](os/linux/shared.md#watch_waitable), [`std.system.os.darwin.shared.watch_waitable`](os/darwin/shared.md#watch_waitable), [`std.system.os.windows.shared.watch_waitable`](os/windows/shared.md#watch_waitable) or [`std.system.os.wasi.watch_waitable`](os/wasi.md) | watching: notices that a directory's names or a file changed, read without polling |
| `watch_attend` |  | [`std.system.os.linux.shared.watch_attend`](os/linux/shared.md#watch_attend), [`std.system.os.darwin.shared.watch_attend`](os/darwin/shared.md#watch_attend), [`std.system.os.windows.shared.watch_attend`](os/windows/shared.md#watch_attend) or [`std.system.os.wasi.watch_attend`](os/wasi.md) | watching: notices that a directory's names or a file changed, read without polling |
| `watch_leave` |  | [`std.system.os.linux.shared.watch_leave`](os/linux/shared.md#watch_leave), [`std.system.os.darwin.shared.watch_leave`](os/darwin/shared.md#watch_leave), [`std.system.os.windows.shared.watch_leave`](os/windows/shared.md#watch_leave) or [`std.system.os.wasi.watch_leave`](os/wasi.md) | watching: notices that a directory's names or a file changed, read without polling |
| `watch_drop` |  | [`std.system.os.linux.shared.watch_drop`](os/linux/shared.md#watch_drop), [`std.system.os.darwin.shared.watch_drop`](os/darwin/shared.md#watch_drop), [`std.system.os.windows.shared.watch_drop`](os/windows/shared.md#watch_drop) or [`std.system.os.wasi.watch_drop`](os/wasi.md) | watching: notices that a directory's names or a file changed, read without polling |
| `watch_read` |  | [`std.system.os.linux.shared.watch_read`](os/linux/shared.md#watch_read), [`std.system.os.darwin.shared.watch_read`](os/darwin/shared.md#watch_read), [`std.system.os.windows.shared.watch_read`](os/windows/shared.md#watch_read) or [`std.system.os.wasi.watch_read`](os/wasi.md) | watching: notices that a directory's names or a file changed, read without polling |
| `AF_INET` |  | [`std.system.os.linux.shared.AF_INET`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.AF_INET`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.AF_INET`](os/windows/shared.md#constants) or [`std.system.os.wasi.AF_INET`](os/wasi.md) | sockets |
| `AF_INET6` |  | [`std.system.os.linux.shared.AF_INET6`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.AF_INET6`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.AF_INET6`](os/windows/shared.md#constants) or [`std.system.os.wasi.AF_INET6`](os/wasi.md) | sockets |
| `SOCK_STREAM` |  | [`std.system.os.linux.shared.SOCK_STREAM`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SOCK_STREAM`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SOCK_STREAM`](os/windows/shared.md#constants) or [`std.system.os.wasi.SOCK_STREAM`](os/wasi.md) | sockets |
| `SOCK_DGRAM` |  | [`std.system.os.linux.shared.SOCK_DGRAM`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SOCK_DGRAM`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SOCK_DGRAM`](os/windows/shared.md#constants) or [`std.system.os.wasi.SOCK_DGRAM`](os/wasi.md) | sockets |
| `SOL_SOCKET` |  | [`std.system.os.linux.shared.SOL_SOCKET`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SOL_SOCKET`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SOL_SOCKET`](os/windows/shared.md#constants) or [`std.system.os.wasi.SOL_SOCKET`](os/wasi.md) | sockets |
| `SO_UNSUPPORTED` |  | [`std.system.os.linux.shared.SO_UNSUPPORTED`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SO_UNSUPPORTED`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SO_UNSUPPORTED`](os/windows/shared.md#constants) or [`std.system.os.wasi.SO_UNSUPPORTED`](os/wasi.md) | sockets |
| `SO_REUSEADDR` |  | [`std.system.os.linux.shared.SO_REUSEADDR`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SO_REUSEADDR`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SO_REUSEADDR`](os/windows/shared.md#constants) or [`std.system.os.wasi.SO_REUSEADDR`](os/wasi.md) | sockets |
| `SO_REUSEPORT` |  | [`std.system.os.linux.shared.SO_REUSEPORT`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SO_REUSEPORT`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SO_REUSEPORT`](os/windows/shared.md#constants) or [`std.system.os.wasi.SO_REUSEPORT`](os/wasi.md) | sockets |
| `SO_EXCLUSIVEADDRUSE` |  | [`std.system.os.linux.shared.SO_EXCLUSIVEADDRUSE`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SO_EXCLUSIVEADDRUSE`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SO_EXCLUSIVEADDRUSE`](os/windows/shared.md#constants) or [`std.system.os.wasi.SO_EXCLUSIVEADDRUSE`](os/wasi.md) | sockets |
| `SO_KEEPALIVE` |  | [`std.system.os.linux.shared.SO_KEEPALIVE`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SO_KEEPALIVE`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SO_KEEPALIVE`](os/windows/shared.md#constants) or [`std.system.os.wasi.SO_KEEPALIVE`](os/wasi.md) | sockets |
| `SO_SNDBUF` |  | [`std.system.os.linux.shared.SO_SNDBUF`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SO_SNDBUF`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SO_SNDBUF`](os/windows/shared.md#constants) or [`std.system.os.wasi.SO_SNDBUF`](os/wasi.md) | sockets |
| `SO_RCVBUF` |  | [`std.system.os.linux.shared.SO_RCVBUF`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SO_RCVBUF`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SO_RCVBUF`](os/windows/shared.md#constants) or [`std.system.os.wasi.SO_RCVBUF`](os/wasi.md) | sockets |
| `SO_LINGER` |  | [`std.system.os.linux.shared.SO_LINGER`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SO_LINGER`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SO_LINGER`](os/windows/shared.md#constants) or [`std.system.os.wasi.SO_LINGER`](os/wasi.md) | sockets |
| `SO_RCVTIMEO` |  | [`std.system.os.linux.shared.SO_RCVTIMEO`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SO_RCVTIMEO`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SO_RCVTIMEO`](os/windows/shared.md#constants) or [`std.system.os.wasi.SO_RCVTIMEO`](os/wasi.md) | sockets |
| `IPPROTO_IP` |  | [`std.system.os.linux.shared.IPPROTO_IP`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.IPPROTO_IP`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.IPPROTO_IP`](os/windows/shared.md#constants) or [`std.system.os.wasi.IPPROTO_IP`](os/wasi.md) | sockets |
| `IPPROTO_TCP` |  | [`std.system.os.linux.shared.IPPROTO_TCP`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.IPPROTO_TCP`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.IPPROTO_TCP`](os/windows/shared.md#constants) or [`std.system.os.wasi.IPPROTO_TCP`](os/wasi.md) | sockets |
| `IPPROTO_IPV6` |  | [`std.system.os.linux.shared.IPPROTO_IPV6`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.IPPROTO_IPV6`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.IPPROTO_IPV6`](os/windows/shared.md#constants) or [`std.system.os.wasi.IPPROTO_IPV6`](os/wasi.md) | sockets |
| `IP_TOS` |  | [`std.system.os.linux.shared.IP_TOS`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.IP_TOS`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.IP_TOS`](os/windows/shared.md#constants) or [`std.system.os.wasi.IP_TOS`](os/wasi.md) | sockets |
| `IPV6_V6ONLY` |  | [`std.system.os.linux.shared.IPV6_V6ONLY`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.IPV6_V6ONLY`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.IPV6_V6ONLY`](os/windows/shared.md#constants) or [`std.system.os.wasi.IPV6_V6ONLY`](os/wasi.md) | sockets |
| `IPV6_TCLASS` |  | [`std.system.os.linux.shared.IPV6_TCLASS`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.IPV6_TCLASS`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.IPV6_TCLASS`](os/windows/shared.md#constants) or [`std.system.os.wasi.IPV6_TCLASS`](os/wasi.md) | sockets |
| `TCP_NODELAY` |  | [`std.system.os.linux.shared.TCP_NODELAY`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.TCP_NODELAY`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.TCP_NODELAY`](os/windows/shared.md#constants) or [`std.system.os.wasi.TCP_NODELAY`](os/wasi.md) | sockets |
| `TCP_KEEPIDLE` |  | [`std.system.os.linux.shared.TCP_KEEPIDLE`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.TCP_KEEPIDLE`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.TCP_KEEPIDLE`](os/windows/shared.md#constants) or [`std.system.os.wasi.TCP_KEEPIDLE`](os/wasi.md) | sockets |
| `TCP_KEEPINTVL` |  | [`std.system.os.linux.shared.TCP_KEEPINTVL`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.TCP_KEEPINTVL`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.TCP_KEEPINTVL`](os/windows/shared.md#constants) or [`std.system.os.wasi.TCP_KEEPINTVL`](os/wasi.md) | sockets |
| `TCP_KEEPCNT` |  | [`std.system.os.linux.shared.TCP_KEEPCNT`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.TCP_KEEPCNT`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.TCP_KEEPCNT`](os/windows/shared.md#constants) or [`std.system.os.wasi.TCP_KEEPCNT`](os/wasi.md) | sockets |
| `TCP_FASTOPEN` |  | [`std.system.os.linux.shared.TCP_FASTOPEN`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.TCP_FASTOPEN`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.TCP_FASTOPEN`](os/windows/shared.md#constants) or [`std.system.os.wasi.TCP_FASTOPEN`](os/wasi.md) | sockets |
| `SHUT_RD` |  | [`std.system.os.linux.shared.SHUT_RD`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SHUT_RD`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SHUT_RD`](os/windows/shared.md#constants) or [`std.system.os.wasi.SHUT_RD`](os/wasi.md) | sockets |
| `SHUT_WR` |  | [`std.system.os.linux.shared.SHUT_WR`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SHUT_WR`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SHUT_WR`](os/windows/shared.md#constants) or [`std.system.os.wasi.SHUT_WR`](os/wasi.md) | sockets |
| `SHUT_RDWR` |  | [`std.system.os.linux.shared.SHUT_RDWR`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SHUT_RDWR`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SHUT_RDWR`](os/windows/shared.md#constants) or [`std.system.os.wasi.SHUT_RDWR`](os/wasi.md) | sockets |
| `SOCKADDR_IN_SIZE` |  | [`std.system.os.linux.shared.SOCKADDR_IN_SIZE`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SOCKADDR_IN_SIZE`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SOCKADDR_IN_SIZE`](os/windows/shared.md#constants) or [`std.system.os.wasi.SOCKADDR_IN_SIZE`](os/wasi.md) | sockets |
| `SOCKADDR_IN6_SIZE` |  | [`std.system.os.linux.shared.SOCKADDR_IN6_SIZE`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SOCKADDR_IN6_SIZE`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SOCKADDR_IN6_SIZE`](os/windows/shared.md#constants) or [`std.system.os.wasi.SOCKADDR_IN6_SIZE`](os/wasi.md) | sockets |
| `SOCKADDR_STORAGE_SIZE` |  | [`std.system.os.linux.shared.SOCKADDR_STORAGE_SIZE`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.SOCKADDR_STORAGE_SIZE`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.SOCKADDR_STORAGE_SIZE`](os/windows/shared.md#constants) or [`std.system.os.wasi.SOCKADDR_STORAGE_SIZE`](os/wasi.md) | sockets |
| `sock_send` |  | [`std.system.os.linux.shared.sock_send`](os/linux/shared.md#sock_send), [`std.system.os.darwin.shared.sock_send`](os/darwin/shared.md#sock_send), [`std.system.os.windows.shared.sock_send`](os/windows/shared.md#sock_send) or [`std.system.os.wasi.sock_send`](os/wasi.md) | sockets |
| `sock_recv` |  | [`std.system.os.linux.shared.sock_recv`](os/linux/shared.md#sock_recv), [`std.system.os.darwin.shared.sock_recv`](os/darwin/shared.md#sock_recv), [`std.system.os.windows.shared.sock_recv`](os/windows/shared.md#sock_recv) or [`std.system.os.wasi.sock_recv`](os/wasi.md) | sockets |
| `sock_close` |  | [`std.system.os.linux.shared.sock_close`](os/linux/shared.md#sock_close), [`std.system.os.darwin.shared.sock_close`](os/darwin/shared.md#sock_close), [`std.system.os.windows.shared.sock_close`](os/windows/shared.md#sock_close) or [`std.system.os.wasi.sock_close`](os/wasi.md) | sockets |
| `sock_create` |  | [`std.system.os.linux.shared.sock_create`](os/linux/shared.md#sock_create), [`std.system.os.darwin.shared.sock_create`](os/darwin/shared.md#sock_create), [`std.system.os.windows.shared.sock_create`](os/windows/shared.md#sock_create) or [`std.system.os.wasi.sock_create`](os/wasi.md) | sockets |
| `sock_create_flags` |  | [`std.system.os.linux.shared.sock_create_flags`](os/linux/shared.md#sock_create_flags), [`std.system.os.darwin.shared.sock_create_flags`](os/darwin/shared.md#sock_create_flags), [`std.system.os.windows.shared.sock_create_flags`](os/windows/shared.md#sock_create_flags) or [`std.system.os.wasi.sock_create_flags`](os/wasi.md) | sockets |
| `sock_bind` |  | [`std.system.os.linux.shared.sock_bind`](os/linux/shared.md#sock_bind), [`std.system.os.darwin.shared.sock_bind`](os/darwin/shared.md#sock_bind), [`std.system.os.windows.shared.sock_bind`](os/windows/shared.md#sock_bind) or [`std.system.os.wasi.sock_bind`](os/wasi.md) | sockets |
| `sock_listen` |  | [`std.system.os.linux.shared.sock_listen`](os/linux/shared.md#sock_listen), [`std.system.os.darwin.shared.sock_listen`](os/darwin/shared.md#sock_listen), [`std.system.os.windows.shared.sock_listen`](os/windows/shared.md#sock_listen) or [`std.system.os.wasi.sock_listen`](os/wasi.md) | sockets |
| `sock_accept` |  | [`std.system.os.linux.shared.sock_accept`](os/linux/shared.md#sock_accept), [`std.system.os.darwin.shared.sock_accept`](os/darwin/shared.md#sock_accept), [`std.system.os.windows.shared.sock_accept`](os/windows/shared.md#sock_accept) or [`std.system.os.wasi.sock_accept`](os/wasi.md) | sockets |
| `sock_accept_flags` |  | [`std.system.os.linux.shared.sock_accept_flags`](os/linux/shared.md#sock_accept_flags), [`std.system.os.darwin.shared.sock_accept_flags`](os/darwin/shared.md#sock_accept_flags), [`std.system.os.windows.shared.sock_accept_flags`](os/windows/shared.md#sock_accept_flags) or [`std.system.os.wasi.sock_accept_flags`](os/wasi.md) | sockets |
| `sock_connect` |  | [`std.system.os.linux.shared.sock_connect`](os/linux/shared.md#sock_connect), [`std.system.os.darwin.shared.sock_connect`](os/darwin/shared.md#sock_connect), [`std.system.os.windows.shared.sock_connect`](os/windows/shared.md#sock_connect) or [`std.system.os.wasi.sock_connect`](os/wasi.md) | sockets |
| `sock_sendto` |  | [`std.system.os.linux.shared.sock_sendto`](os/linux/shared.md#sock_sendto), [`std.system.os.darwin.shared.sock_sendto`](os/darwin/shared.md#sock_sendto), [`std.system.os.windows.shared.sock_sendto`](os/windows/shared.md#sock_sendto) or [`std.system.os.wasi.sock_sendto`](os/wasi.md) | sockets |
| `sock_recvfrom` |  | [`std.system.os.linux.shared.sock_recvfrom`](os/linux/shared.md#sock_recvfrom), [`std.system.os.darwin.shared.sock_recvfrom`](os/darwin/shared.md#sock_recvfrom), [`std.system.os.windows.shared.sock_recvfrom`](os/windows/shared.md#sock_recvfrom) or [`std.system.os.wasi.sock_recvfrom`](os/wasi.md) | sockets |
| `sock_shutdown` |  | [`std.system.os.linux.shared.sock_shutdown`](os/linux/shared.md#sock_shutdown), [`std.system.os.darwin.shared.sock_shutdown`](os/darwin/shared.md#sock_shutdown), [`std.system.os.windows.shared.sock_shutdown`](os/windows/shared.md#sock_shutdown) or [`std.system.os.wasi.sock_shutdown`](os/wasi.md) | sockets |
| `sock_setopt` |  | [`std.system.os.linux.shared.sock_setopt`](os/linux/shared.md#sock_setopt), [`std.system.os.darwin.shared.sock_setopt`](os/darwin/shared.md#sock_setopt), [`std.system.os.windows.shared.sock_setopt`](os/windows/shared.md#sock_setopt) or [`std.system.os.wasi.sock_setopt`](os/wasi.md) | sockets |
| `sock_getopt` |  | [`std.system.os.linux.shared.sock_getopt`](os/linux/shared.md#sock_getopt), [`std.system.os.darwin.shared.sock_getopt`](os/darwin/shared.md#sock_getopt), [`std.system.os.windows.shared.sock_getopt`](os/windows/shared.md#sock_getopt) or [`std.system.os.wasi.sock_getopt`](os/wasi.md) | sockets |
| `sock_local_addr` |  | [`std.system.os.linux.shared.sock_local_addr`](os/linux/shared.md#sock_local_addr), [`std.system.os.darwin.shared.sock_local_addr`](os/darwin/shared.md#sock_local_addr), [`std.system.os.windows.shared.sock_local_addr`](os/windows/shared.md#sock_local_addr) or [`std.system.os.wasi.sock_local_addr`](os/wasi.md) | sockets |
| `sock_remote_addr` |  | [`std.system.os.linux.shared.sock_remote_addr`](os/linux/shared.md#sock_remote_addr), [`std.system.os.darwin.shared.sock_remote_addr`](os/darwin/shared.md#sock_remote_addr), [`std.system.os.windows.shared.sock_remote_addr`](os/windows/shared.md#sock_remote_addr) or [`std.system.os.wasi.sock_remote_addr`](os/wasi.md) | sockets |
| `sock_inheritable` |  | [`std.system.os.linux.shared.sock_inheritable`](os/linux/shared.md#sock_inheritable), [`std.system.os.darwin.shared.sock_inheritable`](os/darwin/shared.md#sock_inheritable), [`std.system.os.windows.shared.sock_inheritable`](os/windows/shared.md#sock_inheritable) or [`std.system.os.wasi.sock_inheritable`](os/wasi.md) | sockets |
| `sock_set_nonblocking` |  | [`std.system.os.linux.shared.sock_set_nonblocking`](os/linux/shared.md#sock_set_nonblocking), [`std.system.os.darwin.shared.sock_set_nonblocking`](os/darwin/shared.md#sock_set_nonblocking), [`std.system.os.windows.shared.sock_set_nonblocking`](os/windows/shared.md#sock_set_nonblocking) or [`std.system.os.wasi.sock_set_nonblocking`](os/wasi.md) | sockets |
| `sock_connect_begin` |  | [`std.system.os.linux.shared.sock_connect_begin`](os/linux/shared.md#sock_connect_begin), [`std.system.os.darwin.shared.sock_connect_begin`](os/darwin/shared.md#sock_connect_begin), [`std.system.os.windows.shared.sock_connect_begin`](os/windows/shared.md#sock_connect_begin) or [`std.system.os.wasi.sock_connect_begin`](os/wasi.md) | sockets |
| `sock_connect_poll` |  | [`std.system.os.linux.shared.sock_connect_poll`](os/linux/shared.md#sock_connect_poll), [`std.system.os.darwin.shared.sock_connect_poll`](os/darwin/shared.md#sock_connect_poll), [`std.system.os.windows.shared.sock_connect_poll`](os/windows/shared.md#sock_connect_poll) or [`std.system.os.wasi.sock_connect_poll`](os/wasi.md) | sockets |
| `CONNECT_PENDING` |  | [`std.system.os.linux.shared.CONNECT_PENDING`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.CONNECT_PENDING`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.CONNECT_PENDING`](os/windows/shared.md#constants) or [`std.system.os.wasi.CONNECT_PENDING`](os/wasi.md) | sockets |
| `sock_set_rcvtimeo` |  | [`std.system.os.linux.shared.sock_set_rcvtimeo`](os/linux/shared.md#sock_set_rcvtimeo), [`std.system.os.darwin.shared.sock_set_rcvtimeo`](os/darwin/shared.md#sock_set_rcvtimeo), [`std.system.os.windows.shared.sock_set_rcvtimeo`](os/windows/shared.md#sock_set_rcvtimeo) or [`std.system.os.wasi.sock_set_rcvtimeo`](os/wasi.md) | sockets |
| `DNS_HOSTS_PATH` |  | [`std.system.os.linux.shared.DNS_HOSTS_PATH`](os/linux/shared.md#constants), [`std.system.os.darwin.shared.DNS_HOSTS_PATH`](os/darwin/shared.md#constants), [`std.system.os.windows.shared.DNS_HOSTS_PATH`](os/windows/shared.md#constants) or [`std.system.os.wasi.DNS_HOSTS_PATH`](os/wasi.md) | sockets |
| `random_fill` | `fun` | [`std.system.os.linux.shared.random_fill`](os/linux/shared.md#random_fill), [`std.system.os.darwin.shared.random_fill`](os/darwin/shared.md#random_fill), [`std.system.os.windows.shared.random_fill`](os/windows/shared.md#random_fill) or [`std.system.os.wasi.preview1.random_fill`](os/wasi/preview1.md#random_fill) | random |
| `thread_spawn` |  | [`std.system.os.linux.x86_64.thread_spawn`](os/linux/x86_64.md#thread_spawn), [`std.system.os.linux.aarch64.thread_spawn`](os/linux/aarch64.md#thread_spawn), [`std.system.os.linux.riscv64.thread_spawn`](os/linux/riscv64.md#thread_spawn), [`std.system.os.linux.riscv32.thread_spawn`](os/linux/riscv32.md#thread_spawn), [`std.system.os.darwin.shared.thread_spawn`](os/darwin/shared.md#thread_spawn), [`std.system.os.windows.shared.thread_spawn`](os/windows/shared.md#thread_spawn) or [`std.system.os.wasi.thread_spawn`](os/wasi.md) | threads |
| `thread_join` |  | [`std.system.os.linux.x86_64.thread_join`](os/linux/x86_64.md#thread_join), [`std.system.os.linux.aarch64.thread_join`](os/linux/aarch64.md#thread_join), [`std.system.os.linux.riscv64.thread_join`](os/linux/riscv64.md#thread_join), [`std.system.os.linux.riscv32.thread_join`](os/linux/riscv32.md#thread_join), [`std.system.os.darwin.shared.thread_join`](os/darwin/shared.md#thread_join), [`std.system.os.windows.shared.thread_join`](os/windows/shared.md#thread_join) or [`std.system.os.wasi.thread_join`](os/wasi.md) | threads |
| `thread_detach` |  | [`std.system.os.linux.x86_64.thread_detach`](os/linux/x86_64.md#thread_detach), [`std.system.os.linux.aarch64.thread_detach`](os/linux/aarch64.md#thread_detach), [`std.system.os.linux.riscv64.thread_detach`](os/linux/riscv64.md#thread_detach), [`std.system.os.linux.riscv32.thread_detach`](os/linux/riscv32.md#thread_detach), [`std.system.os.darwin.shared.thread_detach`](os/darwin/shared.md#thread_detach), [`std.system.os.windows.shared.thread_detach`](os/windows/shared.md#thread_detach) or [`std.system.os.wasi.thread_detach`](os/wasi.md) | threads |
| `thread_current_id` |  | [`std.system.os.linux.shared.thread_current_id`](os/linux/shared.md#thread_current_id), [`std.system.os.darwin.shared.thread_current_id`](os/darwin/shared.md#thread_current_id), [`std.system.os.windows.shared.thread_current_id`](os/windows/shared.md#thread_current_id) or [`std.system.os.wasi.thread_current_id`](os/wasi.md) | threads |
| `thread_current_name` |  | [`std.system.os.linux.shared.thread_current_name`](os/linux/shared.md#thread_current_name), [`std.system.os.darwin.shared.thread_current_name`](os/darwin/shared.md#thread_current_name), [`std.system.os.windows.shared.thread_current_name`](os/windows/shared.md#thread_current_name) or [`std.system.os.wasi.thread_current_name`](os/wasi.md) | threads |
| `thread_wait` |  | [`std.system.os.linux.shared.thread_wait`](os/linux/shared.md#thread_wait), [`std.system.os.darwin.shared.thread_wait`](os/darwin/shared.md#thread_wait), [`std.system.os.windows.shared.thread_wait`](os/windows/shared.md#thread_wait) or [`std.system.os.wasi.thread_wait`](os/wasi.md) | threads |
| `thread_wait_until` |  | [`std.system.os.linux.shared.thread_wait_until`](os/linux/shared.md#thread_wait_until), [`std.system.os.darwin.shared.thread_wait_until`](os/darwin/shared.md#thread_wait_until), [`std.system.os.windows.shared.thread_wait_until`](os/windows/shared.md#thread_wait_until) or [`std.system.os.wasi.thread_wait_until`](os/wasi.md) | threads |
| `thread_wake` |  | [`std.system.os.linux.shared.thread_wake`](os/linux/shared.md#thread_wake), [`std.system.os.darwin.shared.thread_wake`](os/darwin/shared.md#thread_wake), [`std.system.os.windows.shared.thread_wake`](os/windows/shared.md#thread_wake) or [`std.system.os.wasi.thread_wake`](os/wasi.md) | threads |
| `ThreadBlock` | `rec` | [`std.system.os.shared.ThreadBlock`](os/shared.md#threadblock) | threads |
| `thread_block` |  | [`std.system.os.linux.x86_64.thread_block`](os/linux/x86_64.md#thread_block), [`std.system.os.linux.aarch64.thread_block`](os/linux/aarch64.md#thread_block), [`std.system.os.linux.riscv64.thread_block`](os/linux/riscv64.md#thread_block), [`std.system.os.linux.riscv32.thread_block`](os/linux/riscv32.md#thread_block), [`std.system.os.darwin.shared.thread_block`](os/darwin/shared.md#thread_block), [`std.system.os.windows.shared.thread_block`](os/windows/shared.md#thread_block) or [`std.system.os.wasi.thread_block`](os/wasi.md) | the calling thread's block, read without a system call; nil where none is installed |
| `thread_block_enter` |  | [`std.system.os.linux.x86_64.thread_block_enter`](os/linux/x86_64.md#thread_block_enter), [`std.system.os.linux.aarch64.thread_block_enter`](os/linux/aarch64.md#thread_block_enter), [`std.system.os.linux.riscv64.thread_block_enter`](os/linux/riscv64.md#thread_block_enter), [`std.system.os.linux.riscv32.thread_block_enter`](os/linux/riscv32.md#thread_block_enter), [`std.system.os.darwin.shared.thread_block_enter`](os/darwin/shared.md#thread_block_enter), [`std.system.os.windows.shared.thread_block_enter`](os/windows/shared.md#thread_block_enter) or [`std.system.os.wasi.thread_block_enter`](os/wasi.md) | install block as the calling thread's; the runtime does this for the main thread |
| `ExitRoutine` | `def` | [`std.system.os.shared.ExitRoutine`](os/shared.md#exitroutine) | threads |
| `thread_exit_arm` |  | [`std.system.os.linux.x86_64.thread_exit_arm`](os/linux/x86_64.md#thread_exit_arm), [`std.system.os.linux.aarch64.thread_exit_arm`](os/linux/aarch64.md#thread_exit_arm), [`std.system.os.linux.riscv64.thread_exit_arm`](os/linux/riscv64.md#thread_exit_arm), [`std.system.os.linux.riscv32.thread_exit_arm`](os/linux/riscv32.md#thread_exit_arm), [`std.system.os.darwin.shared.thread_exit_arm`](os/darwin/shared.md#thread_exit_arm), [`std.system.os.windows.shared.thread_exit_arm`](os/windows/shared.md#thread_exit_arm) or [`std.system.os.wasi.thread_exit_arm`](os/wasi.md) | run a routine when the calling thread ends, a thread std did not create |
| `error_kind` | `fun` | [`std.system.os.errors.error_kind`](os/errors.md#error_kind) | the portable kind of a native error code |

