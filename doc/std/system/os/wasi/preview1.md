[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [wasi](README.md) / **preview1**

# std.system.os.wasi.preview1

the os contract over wasi preview 1

every import below resolves from wasi_snapshot_preview1, the module the
target's environment names. a call answers with an errno and writes its
results through pointers.

the preview has no working directory and no absolute paths: a path is always
relative to a directory descriptor, and the host hands the program a set of
preopened directories at known names. an absolute path, or a relative one
against AT_FDCWD, which behaves as the root, is taken onto the preopen that
holds its longest leading part. a preopen named "." or "/" holds everything
no longer one does. a path under no preopen is ENOENT.

threads, the io queue, sockets and cpu features are groups this row does not
claim, so nothing here names them. everything the process group claims and
the preview cannot do answers ENOTSUP: there is no spawn, wait, pid or
open-file limit, and locks, modes and file mappings stop there too.

Source: [`src/system/os/wasi/preview1.mach`](../../../../../src/system/os/wasi/preview1.mach)

Uses types from [`std.system.file_identity`](../../file_identity.md), [`std.system.os.shared`](../shared.md).

| Type | | |
| :--- | :--- | :--- |
| [`stat_t`](#stat_t) | `rec` | the attributes of a file as the contract's consumers read them |
| [`timespec`](#timespec) | `rec` | time specification with seconds and nanoseconds |
| [`DirectoryCursor`](#directorycursor) | `rec` | an open enumeration of one directory descriptor's entries |
| [`SignalAction`](#signalaction) | `rec` | a signal's disposition, which wasi has none of |

| Functions | |
| :--- | :--- |
| [`read`](#read) | read bytes from a file descriptor |
| [`write`](#write) | write bytes to a file descriptor |
| [`write_vector`](#write_vector) | write several buffers to a file descriptor in order, in one call |
| [`read_at`](#read_at) | read bytes at a file offset without moving the descriptor offset |
| [`write_at`](#write_at) | write bytes at a file offset without moving the descriptor offset |
| [`open`](#open) | open a path, the rights asked for cut to what its directory may pass on |
| [`close`](#close) | close a file descriptor |
| [`sync_fd`](#sync_fd) | the preview syncs files, and a host may refuse a directory, which is the host not supporting it rather than a bad descriptor |
| [`stat`](#stat) | get file status by file descriptor |
| [`stat_path`](#stat_path) | get file status of a path, an absolute or AT_FDCWD path resolved onto a preopen |
| [`stat_mode`](#stat_mode) | read the mode word from a filled stat buffer, the file type alone here |
| [`stat_birth`](#stat_birth) | the birth time of a stat record, which preview1 filestat does not carry |
| [`access`](#access) | check that a path exists, as the preview has no permission bits to test mode against |
| [`set_mode`](#set_mode) | the preview has no permission bits, so setting them always fails |
| [`set_mode_at`](#set_mode_at) | the preview has no permission bits, so setting them always fails |
| [`file_identity`](#file_identity) | the identity of the file a descriptor names, retaining nothing after the call |
| [`stat_identity`](#stat_identity) | the metadata and the identity of the object a descriptor holds |
| [`identity_at`](#identity_at) | the identity of the entry path names, without following a final symlink |
| [`retain_identity_at`](#retain_identity_at) | a handle that only names a file does not exist here, so metadata alone is ENOTSUP |
| [`publication_capabilities`](#publication_capabilities) | no file claims without advisory locks |
| [`unlink`](#unlink) | remove a file or directory, an absolute or AT_FDCWD path resolved onto a preopen |
| [`unlink_force`](#unlink_force) | unlink, for a rooted entry whose attributes may protect it: no attribute protects an entry here, so it is unlink with the working directory refused |
| [`rename`](#rename) | rename a file, an absolute or AT_FDCWD path resolved onto a preopen |
| [`symlink`](#symlink) | create a symbolic link at linkpath pointing to target |
| [`read_link`](#read_link) | read the target a symbolic link holds, as it was stored and not resolved |
| [`make_dir`](#make_dir) | create a directory, an absolute or AT_FDCWD path resolved onto a preopen |
| [`seek`](#seek) | a directory has no position here: each cursor reads from cookie zero, so rewinding one moves nothing and any other seek on it is unsupported |
| [`lock_fd`](#lock_fd) | the preview has no advisory locks, so locking always fails |
| [`pipe`](#pipe) | the preview cannot create pipes, so this always fails |
| [`set_inheritable`](#set_inheritable) | the preview has no exec and so no inheritance to choose |
| [`map_file`](#map_file) | the preview cannot map files, so this always fails |
| [`sync_file`](#sync_file) | the preview cannot map files, so there is no mapping to flush |
| [`directory_init`](#directory_init) | start enumerating a directory descriptor |
| [`directory_next`](#directory_next) | read the next entry of a directory |
| [`directory_refused_native`](#directory_refused_native) | the name the last directory_next refused, of which this system has none, since its names are UTF-8 |
| [`directory_dnit`](#directory_dnit) | end an enumeration and release the cursor's buffer |
| [`getcwd`](#getcwd) | the preview has one directory the program starts in, the root |
| [`executable_path`](#executable_path) | the preview names no file the program was loaded from |
| [`capture_process`](#capture_process) | take the arguments and the environment from the host before main, where any reader would otherwise take each on its first use |
| [`arguments`](#arguments) | the program's arguments |
| [`argument_total`](#argument_total) | how many arguments the program has |
| [`environ`](#environ) | the program's environment |
| [`getenv`](#getenv) | look up an environment variable by name |
| [`temp_dir`](#temp_dir) | the directory designated for temporary files: $TMPDIR, else "/tmp" |
| [`environment_name_compare`](#environment_name_compare) | compare complete variable names, byte by byte |
| [`environment_name_compare_native`](#environment_name_compare_native) | environment_name_compare for names given by length, a name's bytes being its native units |
| [`known_folder`](#known_folder) | this host registers no folders by id, so naming one always fails |
| [`spawn_with`](#spawn_with) | the preview cannot start processes, so this always fails |
| [`spawn_command_line`](#spawn_command_line) | the preview cannot start processes, so this always fails |
| [`spawn_command_line_with`](#spawn_command_line_with) | the preview cannot start processes, so this always fails |
| [`terminate`](#terminate) | exit the process with the given code |
| [`abort`](#abort) | abort the process immediately with exit code 255 |
| [`getpid`](#getpid) | the preview runs one process and knows no other |
| [`terminate_child`](#terminate_child) | the preview has no child processes, so this always fails |
| [`spawn`](#spawn) | the preview cannot start processes, so this always fails |
| [`spawn_in`](#spawn_in) | the preview cannot start processes, so this always fails |
| [`spawn_redirected`](#spawn_redirected) | the preview cannot start processes, so this always fails |
| [`spawn_redirected_in`](#spawn_redirected_in) | the preview cannot start processes, so this always fails |
| [`spawn_redirected_in_grouped`](#spawn_redirected_in_grouped) | the preview cannot start processes, so this always fails |
| [`spawn_redirected_in_detached`](#spawn_redirected_in_detached) | the preview cannot start processes, so this always fails |
| [`spawn_redirected_in_foreground`](#spawn_redirected_in_foreground) | the preview cannot start processes, so this always fails |
| [`terminal_reclaim`](#terminal_reclaim) | the preview has no process groups, so taking a terminal from one always fails |
| [`terminate_group`](#terminate_group) | the preview has no process groups, so signalling one always fails |
| [`kill_group`](#kill_group) | the preview has no process groups, so stopping one always fails |
| [`release_group`](#release_group) | the preview has no process groups, so letting go of one always fails |
| [`probe_group`](#probe_group) | the preview has no process groups, so looking for one always fails |
| [`wait`](#wait) | the preview has no child processes, so waiting always fails |
| [`wait_pid`](#wait_pid) | the preview has no child processes, so waiting always fails |
| [`signal_install`](#signal_install) | wasi delivers no signals |
| [`signal_restore`](#signal_restore) | wasi delivers no signals |
| [`signal_ignored`](#signal_ignored) | wasi delivers no signals |
| [`console_watch`](#console_watch) | wasi has no console events |
| [`console_unwatch`](#console_unwatch) | wasi has no console events |
| [`ignore_sigpipe`](#ignore_sigpipe) | the preview delivers no signals, so there is nothing to ignore |
| [`open_file_limit`](#open_file_limit) | the preview states no open-file limit, so reading it always fails |
| [`set_open_file_limit`](#set_open_file_limit) | the preview states no open-file limit, so setting it always fails |
| [`locked_memory_limit`](#locked_memory_limit) | the preview states no locked-memory limit, so reading it always fails |
| [`memory_status`](#memory_status) | the preview tells nothing of the host's memory, so reading it always fails |
| [`random_fill`](#random_fill) | fill a buffer with cryptographic random bytes from the host |
| [`clock_gettime`](#clock_gettime) | get time from a clock source |
| [`sleep`](#sleep) | block the one thread for nsec nanoseconds |
| [`stack_bounds`](#stack_bounds) | linear memory holds its stack with no bound the module can read |

---

## Types

### stat_t

```mach
pub rec stat_t {
    st_dev:        u64;
    st_ino:        u64;
    st_mode:       u32;
    st_nlink:      u64;
    st_size:       i64;
    st_atime:      i64;
    st_atime_nsec: i64;
    st_mtime:      i64;
    st_mtime_nsec: i64;
    st_ctime:      i64;
    st_ctime_nsec: i64;
}
```

the attributes of a file as the contract's consumers read them

### timespec

```mach
pub rec timespec {
    tv_sec:  i64;
    tv_nsec: i64;
}
```

time specification with seconds and nanoseconds

| Field | Type | |
| :--- | :--- | :--- |
| `tv_sec` | `i64` | whole seconds |
| `tv_nsec` | `i64` | nanoseconds within the second |

### DirectoryCursor

```mach
pub rec DirectoryCursor {
    address: usize;
    fd:      i32;
    active:  bool;
    ended:   bool;
    error:   i64;
    buffer:  ptr;
    offset:  usize;
    count:   usize;
    cookie:  u64;
}
```

an open enumeration of one directory descriptor's entries

| Field | Type | |
| :--- | :--- | :--- |
| `address` | `usize` | the cursor's own address, set by directory_init, so a moved or uninitialized cursor is refused |
| `fd` | `i32` | the directory descriptor being enumerated |
| `active` | `bool` | whether directory_init succeeded and directory_dnit has not run |
| `ended` | `bool` | whether the host reported the end of the directory |
| `error` | `i64` | the native code of the failure that stopped enumeration, kept and returned by every later directory_next |
| `buffer` | `ptr` | DIRECTORY_BUFFER_SIZE bytes owned by the cursor, entries in the first half and the yielded name in the second |
| `offset` | `usize` | the byte offset of the next unread entry in buffer |
| `count` | `usize` | the bytes the last fd_readdir filled |
| `cookie` | `u64` | where the next fd_readdir resumes |

### SignalAction

```mach
pub rec SignalAction {
    unused: u8;
}
```

a signal's disposition, which wasi has none of

| Field | Type | |
| :--- | :--- | :--- |
| `unused` | `u8` | nothing is kept |

## Functions

### read

```mach
pub fun read(fd: i32, buf: *u8, count: usize) i64
```

read bytes from a file descriptor

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `buf` | destination buffer |
| `count` | maximum bytes to read |
| **returns** | bytes read, or a negative native code |

### write

```mach
pub fun write(fd: i32, buf: *u8, count: usize) i64
```

write bytes to a file descriptor

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `buf` | source buffer |
| `count` | bytes to write |
| **returns** | bytes written, or a negative native code |

### write_vector

```mach
pub fun write_vector(fd: i32, vectors: *std.system.os.shared.IoVector, count: usize) i64
```

write several buffers to a file descriptor in order, in one call

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `vectors` | the buffers, in order |
| `count` | number of buffers |
| **returns** | bytes written, which may stop short of the whole, or a negative native code |

### read_at

```mach
pub fun read_at(fd: i32, buf: *u8, count: usize, offset: u64) i64
```

read bytes at a file offset without moving the descriptor offset

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `buf` | destination buffer |
| `count` | maximum bytes to read |
| `offset` | file offset to read at |
| **returns** | bytes read, or a negative native code |

### write_at

```mach
pub fun write_at(fd: i32, buf: *u8, count: usize, offset: u64) i64
```

write bytes at a file offset without moving the descriptor offset

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `buf` | source buffer |
| `count` | bytes to write |
| `offset` | file offset to write at |
| **returns** | bytes written, or a negative native code |

### open

```mach
pub fun open(dirfd: i32, path: *u8, flags: i32, mode: i32) i64
```

open a path, the rights asked for cut to what its directory may pass on

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory a relative path starts at, or AT_FDCWD |
| `path` | the nul-terminated path |
| `flags` | the O_ flags |
| `mode` | unused, as the preview has no permission bits |
| **returns** | the descriptor, or a negative native code |

### close

```mach
pub fun close(fd: i32) i64
```

close a file descriptor

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| **returns** | 0 on success, or a negative native code |

### sync_fd

```mach
pub fun sync_fd(fd: i32) i64
```

the preview syncs files, and a host may refuse a directory, which is the host
not supporting it rather than a bad descriptor

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| **returns** | 0, ENOTSUP for a directory the host will not sync, or a negative native code |

### stat

```mach
pub fun stat(fd: i32, st: *stat_t) i64
```

get file status by file descriptor

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `st` | pointer to stat_t to fill |
| **returns** | 0 on success, or a negative native code |

### stat_path

```mach
pub fun stat_path(dirfd: i32, path: *u8, st: *stat_t, flags: i32) i64
```

get file status of a path, an absolute or AT_FDCWD path resolved onto a preopen

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `st` | pointer to stat_t to fill |
| `flags` | AT_SYMLINK_NOFOLLOW to stat a final symlink itself |
| **returns** | 0 on success, ENOENT for a path under no preopen, or a negative native code |

### stat_mode

```mach
pub fun stat_mode(st: *stat_t) u32
```

read the mode word from a filled stat buffer, the file type alone here

| Parameter | |
| :--- | :--- |
| `st` | pointer to a filled stat_t |
| **returns** | the mode bits |

### stat_birth

```mach
pub fun stat_birth(st: *stat_t, sec: *i64, nsec: *i64) bool
```

the birth time of a stat record, which preview1 filestat does not carry

| Parameter | |
| :--- | :--- |
| `st` | pointer to a filled stat_t |
| `sec` | left unwritten |
| `nsec` | left unwritten |
| **returns** | false |

### access

```mach
pub fun access(dirfd: i32, path: *u8, mode: i32, flags: i32) i64
```

check that a path exists, as the preview has no permission bits to test mode against

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `mode` | access mode flags, ignored |
| `flags` | AT_SYMLINK_NOFOLLOW to check a final symlink itself |
| **returns** | 0 when the path exists, or a negative native code |

### set_mode

```mach
pub fun set_mode(fd: i32, mode: i32) i64
```

the preview has no permission bits, so setting them always fails

| Parameter | |
| :--- | :--- |
| `fd` | unused |
| `mode` | unused |
| **returns** | ENOTSUP |

### set_mode_at

```mach
pub fun set_mode_at(dirfd: i32, name: *u8, mode: i32) i64
```

the preview has no permission bits, so setting them always fails

| Parameter | |
| :--- | :--- |
| `dirfd` | unused |
| `name` | unused |
| `mode` | unused |
| **returns** | ENOTSUP |

### file_identity

```mach
pub fun file_identity(fd: i32, out: *std.system.file_identity.Identity) i64
```

the identity of the file a descriptor names, retaining nothing after the call

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `out` | receives the identity, untouched on failure |
| **returns** | 0 on success, or a negative native code |

### stat_identity

```mach
pub fun stat_identity(fd: i32, st: *stat_t, out: *std.system.file_identity.Identity) i64
```

the metadata and the identity of the object a descriptor holds

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `st` | filled with the metadata on success |
| `out` | receives the identity on success |
| **returns** | 0 on success, or a negative native code |

### identity_at

```mach
pub fun identity_at(dirfd: i32, path: *u8, out: *std.system.file_identity.Identity) i64
```

the identity of the entry path names, without following a final symlink

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `out` | receives the identity, untouched on failure |
| **returns** | 0 on success, or a negative native code |

### retain_identity_at

```mach
pub fun retain_identity_at(dirfd: i32, path: *u8, access: std.system.file_identity.Access, out: *std.system.file_identity.Identity) i64
```

a handle that only names a file does not exist here, so metadata alone is ENOTSUP

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory a relative path starts at, or AT_FDCWD |
| `path` | the nul-terminated path |
| `access` | what the handle must allow |
| `out` | receives the identity |
| **returns** | the handle, or a negative native code |

### publication_capabilities

```mach
pub fun publication_capabilities(fd: i32) i64
```

no file claims without advisory locks

| Parameter | |
| :--- | :--- |
| `fd` | unused |
| **returns** | 0 |

### unlink

```mach
pub fun unlink(dirfd: i32, path: *u8, flags: i32) i64
```

remove a file or directory, an absolute or AT_FDCWD path resolved onto a preopen

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `flags` | AT_REMOVEDIR to remove a directory |
| **returns** | 0 on success, or a negative native code |

### unlink_force

```mach
pub fun unlink_force(dirfd: i32, path: *u8, flags: i32) i64
```

unlink, for a rooted entry whose attributes may protect it: no attribute
protects an entry here, so it is unlink with the working directory refused

| Parameter | |
| :--- | :--- |
| `dirfd` | an open directory, never AT_FDCWD |
| `path` | null-terminated path below it |
| `flags` | AT_REMOVEDIR to remove a directory |
| **returns** | 0, EINVAL for AT_FDCWD, or a negative native code |

### rename

```mach
pub fun rename(olddir: i32, oldpath: *u8, newdir: i32, newpath: *u8) i64
```

rename a file, an absolute or AT_FDCWD path resolved onto a preopen

| Parameter | |
| :--- | :--- |
| `olddir` | source directory fd (or AT_FDCWD) |
| `oldpath` | source path |
| `newdir` | destination directory fd (or AT_FDCWD) |
| `newpath` | destination path |
| **returns** | 0 on success, or a negative native code |

### symlink

```mach
pub fun symlink(target: *u8, linkpath: *u8) i64
```

create a symbolic link at linkpath pointing to target

| Parameter | |
| :--- | :--- |
| `target` | path the link points to, stored as given |
| `linkpath` | path of the link to create, resolved onto a preopen |
| **returns** | 0 on success, or a negative native code |

### read_link

```mach
pub fun read_link(path: *u8, buf: *u8, size: usize) i64
```

read the target a symbolic link holds, as it was stored and not resolved

the target is copied with its terminator. one that does not fit is ERANGE and
leaves the buffer unspecified

| Parameter | |
| :--- | :--- |
| `path` | path of the link, resolved onto a preopen |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the target, excluding the terminator, or a negative native code, EINVAL when path names no symbolic link |

### make_dir

```mach
pub fun make_dir(dirfd: i32, path: *u8, mode: i32) i64
```

create a directory, an absolute or AT_FDCWD path resolved onto a preopen

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `mode` | permission bits, ignored as the preview has none |
| **returns** | 0 on success, or a negative native code |

### seek

```mach
pub fun seek(fd: i32, offset: i64, whence: i32) i64
```

a directory has no position here: each cursor reads from cookie zero, so
rewinding one moves nothing and any other seek on it is unsupported

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| `offset` | the distance from whence |
| `whence` | a SEEK_ value |
| **returns** | the new position, or a negative native code |

### lock_fd

```mach
pub fun lock_fd(fd: i32, op: i32) i64
```

the preview has no advisory locks, so locking always fails

| Parameter | |
| :--- | :--- |
| `fd` | unused |
| `op` | unused |
| **returns** | ENOTSUP |

### pipe

```mach
pub fun pipe(fds: *i32) i64
```

the preview cannot create pipes, so this always fails

| Parameter | |
| :--- | :--- |
| `fds` | unused |
| **returns** | ENOTSUP |

### set_inheritable

```mach
pub fun set_inheritable(fd: i32, inheritable: bool) i64
```

the preview has no exec and so no inheritance to choose

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| `inheritable` | whether a child would keep it |
| **returns** | ENOTSUP |

### map_file

```mach
pub fun map_file(fd: i32, offset: usize, size: usize, prot: u32, out: *ptr) i64
```

the preview cannot map files, so this always fails

| Parameter | |
| :--- | :--- |
| `fd` | unused |
| `offset` | unused |
| `size` | unused |
| `prot` | unused |
| `out` | left as it is |
| **returns** | ENOTSUP |

### sync_file

```mach
pub fun sync_file(p: ptr, size: usize) i64
```

the preview cannot map files, so there is no mapping to flush

| Parameter | |
| :--- | :--- |
| `p` | unused |
| `size` | unused |
| **returns** | ENOTSUP |

### directory_init

```mach
pub fun directory_init(out: *DirectoryCursor, fd: i32) DirectoryInitResult
```

start enumerating a directory descriptor

| Parameter | |
| :--- | :--- |
| `out` | the cursor, zeroed or one directory_dnit closed |
| `fd` | an open directory descriptor, lent to the cursor until directory_dnit |
| **returns** | a zero code, or EINVAL for a cursor in use, ENOTDIR, ENOMEM or a native code |

### directory_next

```mach
pub fun directory_next(cursor: *DirectoryCursor, out: *DirectoryEntry) i64
```

read the next entry of a directory

the entry's name is borrowed from the cursor's buffer until the next cursor
operation. a failure is kept, so every later call returns it again

| Parameter | |
| :--- | :--- |
| `cursor` | a cursor directory_init made active |
| `out` | receives the entry, untouched unless 1 is returned |
| **returns** | 1 for an entry, 0 at the end, EINVAL for an inactive or moved cursor, ENAMETOOLONG for an entry that does not fit the buffer, or a native code |

### directory_refused_native

```mach
pub fun directory_refused_native(cursor: *DirectoryCursor, out: *std.system.os.shared.NativeEntry) i64
```

the name the last directory_next refused, of which this system has none, since
its names are UTF-8

| Parameter | |
| :--- | :--- |
| `cursor` | a cursor directory_init made active |
| `out` | left as it was |
| **returns** | 0, or EINVAL for an inactive or moved cursor |

### directory_dnit

```mach
pub fun directory_dnit(cursor: *DirectoryCursor) i64
```

end an enumeration and release the cursor's buffer

| Parameter | |
| :--- | :--- |
| `cursor` | a cursor directory_init opened, or one already ended |
| **returns** | 0, EINVAL for a cursor never opened or since moved, or the code of a failed release |

### getcwd

```mach
pub fun getcwd(buf: *u8, size: usize) i64
```

the preview has one directory the program starts in, the root

| Parameter | |
| :--- | :--- |
| `buf` | receives the nul-terminated path |
| `size` | the bytes buf holds |
| **returns** | the length without the terminator, or a negative native code |

### executable_path

```mach
pub fun executable_path(buf: *u8, size: usize) i64
```

the preview names no file the program was loaded from

| Parameter | |
| :--- | :--- |
| `buf` | unused |
| `size` | unused |
| **returns** | ENOTSUP |

### capture_process

```mach
pub fun capture_process() bool
```

take the arguments and the environment from the host before main, where any reader would
otherwise take each on its first use

| Parameter | |
| :--- | :--- |
| **returns** | whether the host answered both |

### arguments

```mach
pub fun arguments() **u8
```

the program's arguments

| Parameter | |
| :--- | :--- |
| **returns** | a nil-terminated array of nul-terminated arguments, nil when the host refused them |

### argument_total

```mach
pub fun argument_total() usize
```

how many arguments the program has

| Parameter | |
| :--- | :--- |
| **returns** | the argument count, 0 when the host refused them |

### environ

```mach
pub fun environ() **u8
```

the program's environment

| Parameter | |
| :--- | :--- |
| **returns** | a nil-terminated array of NAME=value entries, nil when the host refused it |

### getenv

```mach
pub fun getenv(name: *u8, buf: *u8, cap: usize) i64
```

look up an environment variable by name

when the value fits (ret \< cap) it is copied and null-terminated.
always returns the full value length, so ret >= cap signals truncation.

| Parameter | |
| :--- | :--- |
| `name` | null-terminated variable name |
| `buf` | destination buffer for the value |
| `cap` | buffer capacity in bytes |
| **returns** | full length of the value, or ENOENT when the variable is unset |

### temp_dir

```mach
pub fun temp_dir(buf: *u8, cap: usize) i64
```

the directory designated for temporary files: $TMPDIR, else "/tmp"

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer for the path |
| `cap` | buffer capacity in bytes |
| **returns** | full length of the path, so ret >= cap signals truncation |

### environment_name_compare

```mach
pub fun environment_name_compare(left: *u8, right: *u8, output: *i32) i64
```

compare complete variable names, byte by byte

| Parameter | |
| :--- | :--- |
| `left` | one name, nil for an empty one |
| `right` | the other |
| `output` | -1, 0 or 1 as left sorts before, with or after right |
| **returns** | 0, always |

### environment_name_compare_native

```mach
pub fun environment_name_compare_native(left: *u8, left_length: usize, right: *u8, right_length: usize, output: *i32) i64
```

environment_name_compare for names given by length, a name's bytes being its
native units

| Parameter | |
| :--- | :--- |
| `left` | the left name, not terminated |
| `left_length` | its length in bytes, any pointer when zero |
| `right` | the right name, not terminated |
| `right_length` | its length in bytes, any pointer when zero |
| `output` | -1, 0 or 1, written only on success |
| **returns** | 0, or E2BIG for a length past the isize maximum |

### known_folder

```mach
pub fun known_folder(id: ptr, buf: *u8, size: usize) i64
```

this host registers no folders by id, so naming one always fails

| Parameter | |
| :--- | :--- |
| `id` | unused |
| `buf` | unused |
| `size` | unused |
| **returns** | ENOTSUP |

### spawn_with

```mach
pub fun spawn_with(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, placement: SpawnPlacement) i64
```

the preview cannot start processes, so this always fails

| Parameter | |
| :--- | :--- |
| `pathname` | unused |
| `argv` | unused |
| `envp` | unused |
| `cwd` | unused |
| `stdin_fd` | unused |
| `stdout_fd` | unused |
| `stderr_fd` | unused |
| `placement` | unused |
| **returns** | ENOTSUP |

### spawn_command_line

```mach
pub fun spawn_command_line(application: *u8, command_line: *u8, envp: Environment, cwd: *u8) i64
```

the preview cannot start processes, so this always fails

| Parameter | |
| :--- | :--- |
| `application` | unused |
| `command_line` | unused |
| `envp` | unused |
| `cwd` | unused |
| **returns** | ENOTSUP |

### spawn_command_line_with

```mach
pub fun spawn_command_line_with(application: *u8, command_line: *u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, placement: SpawnPlacement) i64
```

the preview cannot start processes, so this always fails

| Parameter | |
| :--- | :--- |
| `application` | unused |
| `command_line` | unused |
| `envp` | unused |
| `cwd` | unused |
| `stdin_fd` | unused |
| `stdout_fd` | unused |
| `stderr_fd` | unused |
| `placement` | unused |
| **returns** | ENOTSUP |

### terminate

```mach
#[noreturn]
pub fun terminate(code: i64)
```

exit the process with the given code

| Parameter | |
| :--- | :--- |
| `code` | exit code, passed to the host as a u32 |

### abort

```mach
#[cold]
#[noreturn]
pub fun abort()
```

abort the process immediately with exit code 255

### getpid

```mach
pub fun getpid() i64
```

the preview runs one process and knows no other

| Parameter | |
| :--- | :--- |
| **returns** | ENOTSUP |

### terminate_child

```mach
pub fun terminate_child(pid: i64) i64
```

the preview has no child processes, so this always fails

| Parameter | |
| :--- | :--- |
| `pid` | unused |
| **returns** | ENOTSUP |

### spawn

```mach
pub fun spawn(pathname: *u8, argv: **u8, envp: Environment) i64
```

the preview cannot start processes, so this always fails

| Parameter | |
| :--- | :--- |
| `pathname` | unused |
| `argv` | unused |
| `envp` | unused |
| **returns** | ENOTSUP |

### spawn_in

```mach
pub fun spawn_in(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8) i64
```

the preview cannot start processes, so this always fails

| Parameter | |
| :--- | :--- |
| `pathname` | unused |
| `argv` | unused |
| `envp` | unused |
| `cwd` | unused |
| **returns** | ENOTSUP |

### spawn_redirected

```mach
pub fun spawn_redirected(pathname: *u8, argv: **u8, envp: Environment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

the preview cannot start processes, so this always fails

| Parameter | |
| :--- | :--- |
| `pathname` | unused |
| `argv` | unused |
| `envp` | unused |
| `stdin_fd` | unused |
| `stdout_fd` | unused |
| `stderr_fd` | unused |
| **returns** | ENOTSUP |

### spawn_redirected_in

```mach
pub fun spawn_redirected_in(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

the preview cannot start processes, so this always fails

| Parameter | |
| :--- | :--- |
| `pathname` | unused |
| `argv` | unused |
| `envp` | unused |
| `cwd` | unused |
| `stdin_fd` | unused |
| `stdout_fd` | unused |
| `stderr_fd` | unused |
| **returns** | ENOTSUP |

### spawn_redirected_in_grouped

```mach
pub fun spawn_redirected_in_grouped(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

the preview cannot start processes, so this always fails

| Parameter | |
| :--- | :--- |
| `pathname` | unused |
| `argv` | unused |
| `envp` | unused |
| `cwd` | unused |
| `stdin_fd` | unused |
| `stdout_fd` | unused |
| `stderr_fd` | unused |
| **returns** | ENOTSUP |

### spawn_redirected_in_detached

```mach
pub fun spawn_redirected_in_detached(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

the preview cannot start processes, so this always fails

| Parameter | |
| :--- | :--- |
| `pathname` | unused |
| `argv` | unused |
| `envp` | unused |
| `cwd` | unused |
| `stdin_fd` | unused |
| `stdout_fd` | unused |
| `stderr_fd` | unused |
| **returns** | ENOTSUP |

### spawn_redirected_in_foreground

```mach
pub fun spawn_redirected_in_foreground(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

the preview cannot start processes, so this always fails

| Parameter | |
| :--- | :--- |
| `pathname` | unused |
| `argv` | unused |
| `envp` | unused |
| `cwd` | unused |
| `stdin_fd` | unused |
| `stdout_fd` | unused |
| `stderr_fd` | unused |
| **returns** | ENOTSUP |

### terminal_reclaim

```mach
pub fun terminal_reclaim(group: i64) i64
```

the preview has no process groups, so taking a terminal from one always fails

| Parameter | |
| :--- | :--- |
| `group` | unused |
| **returns** | ENOTSUP |

### terminate_group

```mach
pub fun terminate_group(group: i64) i64
```

the preview has no process groups, so signalling one always fails

| Parameter | |
| :--- | :--- |
| `group` | unused |
| **returns** | ENOTSUP |

### kill_group

```mach
pub fun kill_group(group: i64) i64
```

the preview has no process groups, so stopping one always fails

| Parameter | |
| :--- | :--- |
| `group` | unused |
| **returns** | ENOTSUP |

### release_group

```mach
pub fun release_group(group: i64) i64
```

the preview has no process groups, so letting go of one always fails

| Parameter | |
| :--- | :--- |
| `group` | unused |
| **returns** | ENOTSUP |

### probe_group

```mach
pub fun probe_group(group: i64) i64
```

the preview has no process groups, so looking for one always fails

| Parameter | |
| :--- | :--- |
| `group` | unused |
| **returns** | ENOTSUP |

### wait

```mach
pub fun wait(pid: i64, status: *ProcessStatus, options: i32, rusage: *u8) WaitResult
```

the preview has no child processes, so waiting always fails

| Parameter | |
| :--- | :--- |
| `pid` | unused |
| `status` | unused |
| `options` | unused |
| `rusage` | unused |
| **returns** | a zero pid with an ENOTSUP error naming PROCESS_OP_WAIT |

### wait_pid

```mach
pub fun wait_pid(pid: i64, status: *ProcessStatus, options: i32) WaitResult
```

the preview has no child processes, so waiting always fails

| Parameter | |
| :--- | :--- |
| `pid` | unused |
| `status` | unused |
| `options` | unused |
| **returns** | a zero pid with an ENOTSUP error naming PROCESS_OP_WAIT |

### signal_install

```mach
pub fun signal_install(signal: i32, handler: usize, blocked: u64, restart: bool, previous: *SignalAction) i64
```

wasi delivers no signals

| Parameter | |
| :--- | :--- |
| `signal` | unused |
| `handler` | unused |
| `blocked` | unused |
| `restart` | unused |
| `previous` | left as it is |
| **returns** | always ENOTSUP |

### signal_restore

```mach
pub fun signal_restore(signal: i32, previous: *SignalAction) i64
```

wasi delivers no signals

| Parameter | |
| :--- | :--- |
| `signal` | unused |
| `previous` | unused |
| **returns** | always ENOTSUP |

### signal_ignored

```mach
pub fun signal_ignored(signal: i32) i64
```

wasi delivers no signals

| Parameter | |
| :--- | :--- |
| `signal` | unused |
| **returns** | always ENOTSUP |

### console_watch

```mach
pub fun console_watch(handler: usize) i64
```

wasi has no console events

| Parameter | |
| :--- | :--- |
| `handler` | unused |
| **returns** | always ENOTSUP |

### console_unwatch

```mach
pub fun console_unwatch(handler: usize) i64
```

wasi has no console events

| Parameter | |
| :--- | :--- |
| `handler` | unused |
| **returns** | always ENOTSUP |

### ignore_sigpipe

```mach
pub fun ignore_sigpipe() i64
```

the preview delivers no signals, so there is nothing to ignore

| Parameter | |
| :--- | :--- |
| **returns** | 0 |

### open_file_limit

```mach
pub fun open_file_limit(out: *FileLimit) i64
```

the preview states no open-file limit, so reading it always fails

| Parameter | |
| :--- | :--- |
| `out` | unused |
| **returns** | ENOTSUP |

### set_open_file_limit

```mach
pub fun set_open_file_limit(limit: FileLimit) i64
```

the preview states no open-file limit, so setting it always fails

| Parameter | |
| :--- | :--- |
| `limit` | unused |
| **returns** | ENOTSUP |

### locked_memory_limit

```mach
pub fun locked_memory_limit(out: *MemoryLimit) i64
```

the preview states no locked-memory limit, so reading it always fails

| Parameter | |
| :--- | :--- |
| `out` | unused |
| **returns** | ENOTSUP |

### memory_status

```mach
pub fun memory_status(out: *MemoryStatus) i64
```

the preview tells nothing of the host's memory, so reading it always fails

| Parameter | |
| :--- | :--- |
| `out` | unused |
| **returns** | ENOTSUP |

### random_fill

```mach
pub fun random_fill(buf: *u8, len: usize) i64
```

fill a buffer with cryptographic random bytes from the host

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `len` | number of bytes to fill |
| **returns** | 0 on success, or a negative native code |

### clock_gettime

```mach
pub fun clock_gettime(clock_id: i32, ts: *timespec) i64
```

get time from a clock source

| Parameter | |
| :--- | :--- |
| `clock_id` | clock to query (CLOCK_REALTIME, CLOCK_MONOTONIC) |
| `ts` | pointer to timespec to fill, untouched on failure |
| **returns** | 0 on success, or a negative native code |

### sleep

```mach
pub fun sleep(nsec: i64)
```

block the one thread for nsec nanoseconds

| Parameter | |
| :--- | :--- |
| `nsec` | nanoseconds to sleep |

### stack_bounds

```mach
pub fun stack_bounds(low: *usize, high: *usize) bool
```

linear memory holds its stack with no bound the module can read

| Parameter | |
| :--- | :--- |
| `low` | unused |
| `high` | unused |
| **returns** | false |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](../shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](../shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](../shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](../shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](../shared.md#memorylimit) | the locked-memory limit in bytes |
| `MemoryStatus` | `rec` | [`std.system.os.shared.MemoryStatus`](../shared.md#memorystatus) | how much memory a process may use, in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](../shared.md#constants) | a limit with no bound |
| `ProcessWaitError` | `rec` | [`std.system.os.shared.ProcessWaitError`](../shared.md#processwaiterror) | why a process wait or the release of a child's handle failed |
| `WaitResult` | `rec` | [`std.system.os.shared.WaitResult`](../shared.md#waitresult) | what a wait for a child came to |
| `Environment` | `def` | [`std.system.os.shared.Environment`](../shared.md#environment) | the environment of a UTF-8 spawn, its entries in UTF-8 |
| `SpawnPlacement` | `tag` | [`std.system.os.shared.SpawnPlacement`](../shared.md#spawnplacement) | where a spawn puts its child |
| `PROCESS_OP_WAIT` | `val` | [`std.system.os.shared.PROCESS_OP_WAIT`](../shared.md#constants) |  |
| `PROCESS_OP_STATUS` | `val` | [`std.system.os.shared.PROCESS_OP_STATUS`](../shared.md#constants) |  |
| `PROCESS_OP_CLOSE` | `val` | [`std.system.os.shared.PROCESS_OP_CLOSE`](../shared.md#constants) |  |
| `PROCESS_OP_SPAWN` | `val` | [`std.system.os.shared.PROCESS_OP_SPAWN`](../shared.md#constants) |  |
| `PROCESS_OP_READ` | `val` | [`std.system.os.shared.PROCESS_OP_READ`](../shared.md#constants) |  |
| `PROCESS_OP_PIPE` | `val` | [`std.system.os.shared.PROCESS_OP_PIPE`](../shared.md#constants) |  |
| `PROCESS_OP_TERMINATE` | `val` | [`std.system.os.shared.PROCESS_OP_TERMINATE`](../shared.md#constants) |  |
| `PROCESS_EXITED` | `val` | [`std.system.os.shared.PROCESS_EXITED`](../shared.md#constants) | a process state observation, with a full native windows exit code |
| `PROCESS_SIGNALED` | `val` | [`std.system.os.shared.PROCESS_SIGNALED`](../shared.md#constants) |  |
| `PROCESS_STOPPED` | `val` | [`std.system.os.shared.PROCESS_STOPPED`](../shared.md#constants) |  |
| `PROCESS_CONTINUED` | `val` | [`std.system.os.shared.PROCESS_CONTINUED`](../shared.md#constants) |  |

