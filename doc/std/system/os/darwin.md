[std](../../README.md) / [system](../README.md) / [os](README.md) / **darwin**

# std.system.os.darwin

darwin OS interface

forwards the complete surface from std.system.os.darwin.shared, which serves
every architecture. consumers who need darwin-specific functionality import
this module directly rather than going through std.system.os.

Source: [`src/system/os/darwin.mach`](../../../../src/system/os/darwin.mach)

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `stat_t` | `rec` | [`std.system.os.darwin.shared.stat_t`](darwin/shared.md#stat_t) | kernel ABI types |
| `timespec` | `rec` | [`std.system.os.darwin.shared.timespec`](darwin/shared.md#timespec) | time specification with seconds and nanoseconds |
| `DirectoryCursor` | `rec` | [`std.system.os.darwin.shared.DirectoryCursor`](darwin/shared.md#directorycursor) | an open directory enumeration, which directory_init fills in place |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `separator` | `val` | [`std.system.os.darwin.shared.separator`](darwin/shared.md#constants) | path |
| `STDIN_FD` | `val` | [`std.system.os.darwin.shared.STDIN_FD`](darwin/shared.md#constants) | constants |
| `STDOUT_FD` | `val` | [`std.system.os.darwin.shared.STDOUT_FD`](darwin/shared.md#constants) |  |
| `STDERR_FD` | `val` | [`std.system.os.darwin.shared.STDERR_FD`](darwin/shared.md#constants) |  |
| `O_RDONLY` | `val` | [`std.system.os.darwin.shared.O_RDONLY`](darwin/shared.md#constants) |  |
| `O_WRONLY` | `val` | [`std.system.os.darwin.shared.O_WRONLY`](darwin/shared.md#constants) |  |
| `O_RDWR` | `val` | [`std.system.os.darwin.shared.O_RDWR`](darwin/shared.md#constants) |  |
| `O_CREAT` | `val` | [`std.system.os.darwin.shared.O_CREAT`](darwin/shared.md#constants) |  |
| `O_EXCL` | `val` | [`std.system.os.darwin.shared.O_EXCL`](darwin/shared.md#constants) |  |
| `O_TRUNC` | `val` | [`std.system.os.darwin.shared.O_TRUNC`](darwin/shared.md#constants) |  |
| `O_APPEND` | `val` | [`std.system.os.darwin.shared.O_APPEND`](darwin/shared.md#constants) |  |
| `O_NONBLOCK` | `val` | [`std.system.os.darwin.shared.O_NONBLOCK`](darwin/shared.md#constants) |  |
| `O_DIRECTORY` | `val` | [`std.system.os.darwin.shared.O_DIRECTORY`](darwin/shared.md#constants) |  |
| `O_NOFOLLOW` | `val` | [`std.system.os.darwin.shared.O_NOFOLLOW`](darwin/shared.md#constants) |  |
| `AT_FDCWD` | `val` | [`std.system.os.darwin.shared.AT_FDCWD`](darwin/shared.md#constants) |  |
| `AT_SYMLINK_NOFOLLOW` | `val` | [`std.system.os.darwin.shared.AT_SYMLINK_NOFOLLOW`](darwin/shared.md#constants) |  |
| `AT_REMOVEDIR` | `val` | [`std.system.os.darwin.shared.AT_REMOVEDIR`](darwin/shared.md#constants) |  |
| `X_OK` | `val` | [`std.system.os.darwin.shared.X_OK`](darwin/shared.md#constants) | the access mode that asks whether a file may be executed or a directory searched |
| `LOCK_SH` | `val` | [`std.system.os.darwin.shared.LOCK_SH`](darwin/shared.md#constants) | advisory file-lock operations |
| `LOCK_EX` | `val` | [`std.system.os.darwin.shared.LOCK_EX`](darwin/shared.md#constants) |  |
| `LOCK_NB` | `val` | [`std.system.os.darwin.shared.LOCK_NB`](darwin/shared.md#constants) |  |
| `LOCK_UN` | `val` | [`std.system.os.darwin.shared.LOCK_UN`](darwin/shared.md#constants) |  |
| `S_IFMT` | `val` | [`std.system.os.darwin.shared.S_IFMT`](darwin/shared.md#constants) |  |
| `S_IFDIR` | `val` | [`std.system.os.darwin.shared.S_IFDIR`](darwin/shared.md#constants) |  |
| `S_IFREG` | `val` | [`std.system.os.darwin.shared.S_IFREG`](darwin/shared.md#constants) |  |
| `S_IFLNK` | `val` | [`std.system.os.darwin.shared.S_IFLNK`](darwin/shared.md#constants) |  |
| `WNOHANG` | `val` | [`std.system.os.darwin.shared.WNOHANG`](darwin/shared.md#constants) |  |
| `WUNTRACED` | `val` | [`std.system.os.darwin.shared.WUNTRACED`](darwin/shared.md#constants) |  |
| `WCONTINUED` | `val` | [`std.system.os.darwin.shared.WCONTINUED`](darwin/shared.md#constants) |  |
| `CLOCK_REALTIME` | `val` | [`std.system.os.darwin.shared.CLOCK_REALTIME`](darwin/shared.md#constants) |  |
| `CLOCK_MONOTONIC` | `val` | [`std.system.os.darwin.shared.CLOCK_MONOTONIC`](darwin/shared.md#constants) |  |
| `EPERM` | `val` | [`std.system.os.darwin.shared.EPERM`](darwin/shared.md#constants) |  |
| `ENOENT` | `val` | [`std.system.os.darwin.shared.ENOENT`](darwin/shared.md#constants) |  |
| `ESRCH` | `val` | [`std.system.os.darwin.shared.ESRCH`](darwin/shared.md#constants) |  |
| `EINTR` | `val` | [`std.system.os.darwin.shared.EINTR`](darwin/shared.md#constants) |  |
| `EIO` | `val` | [`std.system.os.darwin.shared.EIO`](darwin/shared.md#constants) |  |
| `ENXIO` | `val` | [`std.system.os.darwin.shared.ENXIO`](darwin/shared.md#constants) |  |
| `E2BIG` | `val` | [`std.system.os.darwin.shared.E2BIG`](darwin/shared.md#constants) |  |
| `EBADF` | `val` | [`std.system.os.darwin.shared.EBADF`](darwin/shared.md#constants) |  |
| `ECHILD` | `val` | [`std.system.os.darwin.shared.ECHILD`](darwin/shared.md#constants) |  |
| `EAGAIN` | `val` | [`std.system.os.darwin.shared.EAGAIN`](darwin/shared.md#constants) |  |
| `ENOMEM` | `val` | [`std.system.os.darwin.shared.ENOMEM`](darwin/shared.md#constants) |  |
| `EACCES` | `val` | [`std.system.os.darwin.shared.EACCES`](darwin/shared.md#constants) |  |
| `EFAULT` | `val` | [`std.system.os.darwin.shared.EFAULT`](darwin/shared.md#constants) |  |
| `EBUSY` | `val` | [`std.system.os.darwin.shared.EBUSY`](darwin/shared.md#constants) |  |
| `EEXIST` | `val` | [`std.system.os.darwin.shared.EEXIST`](darwin/shared.md#constants) |  |
| `ENODEV` | `val` | [`std.system.os.darwin.shared.ENODEV`](darwin/shared.md#constants) |  |
| `ENOTDIR` | `val` | [`std.system.os.darwin.shared.ENOTDIR`](darwin/shared.md#constants) |  |
| `EISDIR` | `val` | [`std.system.os.darwin.shared.EISDIR`](darwin/shared.md#constants) |  |
| `EINVAL` | `val` | [`std.system.os.darwin.shared.EINVAL`](darwin/shared.md#constants) |  |
| `ENFILE` | `val` | [`std.system.os.darwin.shared.ENFILE`](darwin/shared.md#constants) |  |
| `EMFILE` | `val` | [`std.system.os.darwin.shared.EMFILE`](darwin/shared.md#constants) |  |
| `ETXTBSY` | `val` | [`std.system.os.darwin.shared.ETXTBSY`](darwin/shared.md#constants) |  |
| `ENOSPC` | `val` | [`std.system.os.darwin.shared.ENOSPC`](darwin/shared.md#constants) |  |
| `EROFS` | `val` | [`std.system.os.darwin.shared.EROFS`](darwin/shared.md#constants) |  |
| `EPIPE` | `val` | [`std.system.os.darwin.shared.EPIPE`](darwin/shared.md#constants) |  |
| `ELOOP` | `val` | [`std.system.os.darwin.shared.ELOOP`](darwin/shared.md#constants) |  |
| `ENAMETOOLONG` | `val` | [`std.system.os.darwin.shared.ENAMETOOLONG`](darwin/shared.md#constants) |  |
| `ERANGE` | `val` | [`std.system.os.darwin.shared.ERANGE`](darwin/shared.md#constants) |  |
| `ENOTEMPTY` | `val` | [`std.system.os.darwin.shared.ENOTEMPTY`](darwin/shared.md#constants) |  |
| `ENOTSUP` | `val` | [`std.system.os.darwin.shared.ENOTSUP`](darwin/shared.md#constants) |  |
| `EADDRINUSE` | `val` | [`std.system.os.darwin.shared.EADDRINUSE`](darwin/shared.md#constants) |  |
| `ENETUNREACH` | `val` | [`std.system.os.darwin.shared.ENETUNREACH`](darwin/shared.md#constants) |  |
| `ECONNABORTED` | `val` | [`std.system.os.darwin.shared.ECONNABORTED`](darwin/shared.md#constants) |  |
| `ECONNRESET` | `val` | [`std.system.os.darwin.shared.ECONNRESET`](darwin/shared.md#constants) |  |
| `ENOTCONN` | `val` | [`std.system.os.darwin.shared.ENOTCONN`](darwin/shared.md#constants) |  |
| `ETIMEDOUT` | `val` | [`std.system.os.darwin.shared.ETIMEDOUT`](darwin/shared.md#constants) |  |
| `ECONNREFUSED` | `val` | [`std.system.os.darwin.shared.ECONNREFUSED`](darwin/shared.md#constants) |  |
| `EHOSTUNREACH` | `val` | [`std.system.os.darwin.shared.EHOSTUNREACH`](darwin/shared.md#constants) |  |
| `ECANCELED` | `val` | [`std.system.os.darwin.shared.ECANCELED`](darwin/shared.md#constants) |  |
| `EINTR_MAX_RETRIES` | `val` | [`std.system.os.darwin.shared.EINTR_MAX_RETRIES`](darwin/shared.md#constants) |  |
| `allocate` | `fun` | [`std.system.os.darwin.shared.allocate`](darwin/shared.md#allocate) | memory |
| `deallocate` | `fun` | [`std.system.os.darwin.shared.deallocate`](darwin/shared.md#deallocate) | unmap memory allocate mapped |
| `reserve` | `fun` | [`std.system.os.darwin.shared.reserve`](darwin/shared.md#reserve) | reserve address space with no access, for commit to make usable a piece at a time |
| `commit` | `fun` | [`std.system.os.darwin.shared.commit`](darwin/shared.md#commit) | make reserved pages readable and writable via mprotect |
| `reallocate` | `fun` | [`std.system.os.darwin.shared.reallocate`](darwin/shared.md#reallocate) | darwin has no mremap, allocate new, copy, free old |
| `grow` | `fun` | [`std.system.os.darwin.shared.grow`](darwin/shared.md#grow) | grow a mapping in place by mapping the free range past it, never moved |
| `heap_region_base` | `fun` | [`std.system.os.darwin.shared.heap_region_base`](darwin/shared.md#heap_region_base) | the current end of the simulated program break |
| `heap_region_extend` | `fun` | [`std.system.os.darwin.shared.heap_region_extend`](darwin/shared.md#heap_region_extend) | move the simulated program break up to addr |
| `protect` | `fun` | [`std.system.os.darwin.shared.protect`](darwin/shared.md#protect) | change the protection of a memory region |
| `lock` | `fun` | [`std.system.os.darwin.shared.lock`](darwin/shared.md#lock) | lock a memory region into physical memory, keeping it out of swap |
| `unlock` | `fun` | [`std.system.os.darwin.shared.unlock`](darwin/shared.md#unlock) | unlock a memory region lock locked |
| `advise` | `fun` | [`std.system.os.darwin.shared.advise`](darwin/shared.md#advise) | advise the kernel how a memory region will be accessed |
| `page_size` | `fun` | [`std.system.os.darwin.shared.page_size`](darwin/shared.md#page_size) | the size of a page, 16 KiB on apple silicon |
| `map_alignment` | `fun` | [`std.system.os.darwin.shared.map_alignment`](darwin/shared.md#map_alignment) | the alignment map_file requires of an offset, the page size |
| `map_file` | `fun` | [`std.system.os.darwin.shared.map_file`](darwin/shared.md#map_file) | map part of a file into memory, shared with the file |
| `sync_file` | `fun` | [`std.system.os.darwin.shared.sync_file`](darwin/shared.md#sync_file) | flush a shared file mapping to its file and wait for the write |
| `read` | `fun` | [`std.system.os.darwin.shared.read`](darwin/shared.md#read) | filesystem |
| `write` | `fun` | [`std.system.os.darwin.shared.write`](darwin/shared.md#write) | write bytes to a descriptor |
| `write_vector` | `fun` | [`std.system.os.darwin.shared.write_vector`](darwin/shared.md#write_vector) | write several buffers to a file descriptor in order, in one call |
| `read_at` | `fun` | [`std.system.os.darwin.shared.read_at`](darwin/shared.md#read_at) | positioned file access does not mutate the descriptor offset |
| `write_at` | `fun` | [`std.system.os.darwin.shared.write_at`](darwin/shared.md#write_at) | write bytes at a file offset without moving the descriptor offset |
| `open` | `fun` | [`std.system.os.darwin.shared.open`](darwin/shared.md#open) | open a path relative to a directory descriptor |
| `open_native` | `fun` | [`std.system.os.darwin.shared.open`](darwin/shared.md#open) | the kernel takes a name as bytes, so the native-unit open is open itself |
| `close` | `fun` | [`std.system.os.darwin.shared.close`](darwin/shared.md#close) | close a descriptor |
| `sync_fd` | `fun` | [`std.system.os.darwin.shared.sync_fd`](darwin/shared.md#sync_fd) | flush an open file's data and metadata to its backing storage |
| `stat` | `fun` | [`std.system.os.darwin.shared.stat`](darwin/shared.md#stat) | read an open file's metadata |
| `stat_identity` | `fun` | [`std.system.os.darwin.shared.stat_identity`](darwin/shared.md#stat_identity) | the metadata and the identity of the object a descriptor holds |
| `set_mode` | `fun` | [`std.system.os.darwin.shared.set_mode`](darwin/shared.md#set_mode) | set a file's permission bits through an open descriptor |
| `set_mode_at` | `fun` | [`std.system.os.darwin.shared.set_mode_at`](darwin/shared.md#set_mode_at) | set the permission bits of a path relative to a directory, without following a final symlink |
| `set_mode_at_native` | `fun` | [`std.system.os.darwin.shared.set_mode_at`](darwin/shared.md#set_mode_at) | every name below reaches the kernel as bytes, so each native form is the UTF-8 primitive itself |
| `file_identity` | `fun` | [`std.system.os.darwin.shared.file_identity`](darwin/shared.md#file_identity) | observational ids do not retain an object after this call |
| `identity_at` | `fun` | [`std.system.os.darwin.shared.identity_at`](darwin/shared.md#identity_at) | the identity of the object a path relative to a directory names, without following a final symlink |
| `identity_at_native` | `fun` | [`std.system.os.darwin.shared.identity_at`](darwin/shared.md#identity_at) | the identity of the object a path relative to a directory names, without following a final symlink |
| `retain_identity_at` | `fun` | [`std.system.os.darwin.shared.retain_identity_at`](darwin/shared.md#retain_identity_at) | o_evtonly retains identity without data i/o after explicit read authorization |
| `retain_identity_at_native` | `fun` | [`std.system.os.darwin.shared.retain_identity_at`](darwin/shared.md#retain_identity_at) | o_evtonly retains identity without data i/o after explicit read authorization |
| `publication_capabilities` | `fun` | [`std.system.os.darwin.shared.publication_capabilities`](darwin/shared.md#publication_capabilities) | the cooperative publication capabilities of the filesystem holding fd |
| `stat_path` | `fun` | [`std.system.os.darwin.shared.stat_path`](darwin/shared.md#stat_path) | read a path's metadata relative to a directory |
| `stat_path_native` | `fun` | [`std.system.os.darwin.shared.stat_path`](darwin/shared.md#stat_path) | read a path's metadata relative to a directory |
| `stat_mode` | `fun` | [`std.system.os.darwin.shared.stat_mode`](darwin/shared.md#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| `stat_birth` | `fun` | [`std.system.os.darwin.shared.stat_birth`](darwin/shared.md#stat_birth) | the birth time of a stat record |
| `unlink` | `fun` | [`std.system.os.darwin.shared.unlink`](darwin/shared.md#unlink) | remove a name relative to a directory |
| `unlink_native` | `fun` | [`std.system.os.darwin.shared.unlink`](darwin/shared.md#unlink) | remove a name relative to a directory |
| `unlink_force` | `fun` | [`std.system.os.darwin.shared.unlink_force`](darwin/shared.md#unlink_force) | unlink, for a rooted entry whose attributes may protect it: no attribute protects an entry here, so it is unlink with the working directory refused |
| `unlink_force_native` | `fun` | [`std.system.os.darwin.shared.unlink_force`](darwin/shared.md#unlink_force) | unlink, for a rooted entry whose attributes may protect it: no attribute protects an entry here, so it is unlink with the working directory refused |
| `rename` | `fun` | [`std.system.os.darwin.shared.rename`](darwin/shared.md#rename) | rename a path, each side relative to its own directory |
| `rename_native` | `fun` | [`std.system.os.darwin.shared.rename`](darwin/shared.md#rename) | rename a path, each side relative to its own directory |
| `symlink` | `fun` | [`std.system.os.darwin.shared.symlink`](darwin/shared.md#symlink) | create a symbolic link at linkpath pointing to target |
| `symlink_native` | `fun` | [`std.system.os.darwin.shared.symlink`](darwin/shared.md#symlink) | create a symbolic link at linkpath pointing to target |
| `read_link` | `fun` | [`std.system.os.darwin.shared.read_link`](darwin/shared.md#read_link) | read the target a symbolic link holds, as it was stored and not resolved |
| `read_link_native` | `fun` | [`std.system.os.darwin.shared.read_link`](darwin/shared.md#read_link) | read the target a symbolic link holds, as it was stored and not resolved |
| `make_dir` | `fun` | [`std.system.os.darwin.shared.make_dir`](darwin/shared.md#make_dir) | create a directory relative to a directory |
| `make_dir_native` | `fun` | [`std.system.os.darwin.shared.make_dir`](darwin/shared.md#make_dir) | create a directory relative to a directory |
| `directory_init` | `fun` | [`std.system.os.darwin.shared.directory_init`](darwin/shared.md#directory_init) | start enumerating a directory from its first entry, whatever the descriptor's position, so entries made since it was opened are listed too |
| `directory_next` | `fun` | [`std.system.os.darwin.shared.directory_next`](darwin/shared.md#directory_next) | read the next entry of a directory cursor |
| `directory_refused_native` | `fun` | [`std.system.os.darwin.shared.directory_refused_native`](darwin/shared.md#directory_refused_native) | the name the last directory_next refused, of which this system has none, since its names are bytes |
| `directory_dnit` | `fun` | [`std.system.os.darwin.shared.directory_dnit`](darwin/shared.md#directory_dnit) | closedir consumes its stream even when the underlying close fails |
| `access` | `fun` | [`std.system.os.darwin.shared.access`](darwin/shared.md#access) | check access to a path relative to a directory |
| `access_native` | `fun` | [`std.system.os.darwin.shared.access`](darwin/shared.md#access) | check access to a path relative to a directory |
| `seek` | `fun` | [`std.system.os.darwin.shared.seek`](darwin/shared.md#seek) | reposition a descriptor's offset |
| `lock_fd` | `fun` | [`std.system.os.darwin.shared.lock_fd`](darwin/shared.md#lock_fd) | flock: take or release an advisory whole-file lock on an open descriptor |
| `terminate` | `fun` | [`std.system.os.darwin.shared.terminate`](darwin/shared.md#terminate) | process |
| `abort` | `fun` | [`std.system.os.darwin.shared.abort`](darwin/shared.md#abort) | abort the process immediately with exit code 255 |
| `terminate_child` | `fun` | [`std.system.os.darwin.shared.terminate_child`](darwin/shared.md#terminate_child) | forcefully stop a spawned child without reaping it |
| `setpgid` | `fun` | [`std.system.os.darwin.shared.setpgid`](darwin/shared.md#setpgid) | setpgid: set (or join) the process group ID of a process |
| `getpgid` | `fun` | [`std.system.os.darwin.shared.getpgid`](darwin/shared.md#getpgid) | getpgid: read the process group ID of a process |
| `getsid` | `fun` | [`std.system.os.darwin.shared.getsid`](darwin/shared.md#getsid) | getsid: read the session ID of a process |
| `terminate_group` | `fun` | [`std.system.os.darwin.shared.terminate_group`](darwin/shared.md#terminate_group) | signal every process in a group without reaping any of them |
| `kill_group` | `fun` | [`std.system.os.darwin.shared.kill_group`](darwin/shared.md#kill_group) | forcefully stop every process in a group without reaping any of them |
| `release_group` | `fun` | [`std.system.os.darwin.shared.release_group`](darwin/shared.md#release_group) | let the processes of a group outlive the child that leads it |
| `probe_group` | `fun` | [`std.system.os.darwin.shared.probe_group`](darwin/shared.md#probe_group) | whether any process is left in a group, without signalling it |
| `process_watch` | `fun` | [`std.system.os.darwin.shared.process_watch`](darwin/shared.md#process_watch) | make the end of the child `pid` a readiness event on `queue`, so the queue's wait returns once the child ends and can be reaped: a one-shot EVFILT_PROC NOTE_EXIT filter |
| `process_unwatch` | `fun` | [`std.system.os.darwin.shared.process_unwatch`](darwin/shared.md#process_unwatch) | release a watch process_watch made, whether or not it fired |
| `spawn` | `fun` | [`std.system.os.darwin.shared.spawn`](darwin/shared.md#spawn) | create a child process running the given program |
| `spawn_grouped` | `fun` | [`std.system.os.darwin.shared.spawn_grouped`](darwin/shared.md#spawn_grouped) | create a child process running the given program, placed as the leader of its own new process group (see spawn_redirected_in_grouped) |
| `spawn_in` | `fun` | [`std.system.os.darwin.shared.spawn_in`](darwin/shared.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_redirected` | `fun` | [`std.system.os.darwin.shared.spawn_redirected`](darwin/shared.md#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors |
| `spawn_redirected_grouped` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_grouped`](darwin/shared.md#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed as the leader of its own new process group (see spawn_redirected_in_grouped) |
| `spawn_redirected_in` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in`](darwin/shared.md#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| `spawn_redirected_in_grouped` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in_grouped`](darwin/shared.md#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new process group |
| `spawn_redirected_in_detached` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in_detached`](darwin/shared.md#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new session with no controlling terminal |
| `spawn_redirected_in_foreground` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in_foreground`](darwin/shared.md#spawn_redirected_in_foreground) | spawn a child as spawn_redirected_in_grouped does, with its group given the terminal this process's group has |
| `spawn_with` | `fun` | [`std.system.os.darwin.shared.spawn_with`](darwin/shared.md#spawn_with) | spawn a child with redirected streams, working directory, and explicit placement |
| `terminal_reclaim` | `fun` | [`std.system.os.darwin.shared.terminal_reclaim`](darwin/shared.md#terminal_reclaim) | take the terminal back from a group spawn_redirected_in_foreground gave it to, whether or not anything is left of the group |
| `spawn_native` | `fun` | [`std.system.os.darwin.shared.spawn`](darwin/shared.md#spawn) | the kernel takes paths and arguments as bytes, so the native-unit spawns are the spawns themselves |
| `spawn_in_native` | `fun` | [`std.system.os.darwin.shared.spawn_in`](darwin/shared.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_redirected_native` | `fun` | [`std.system.os.darwin.shared.spawn_redirected`](darwin/shared.md#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors |
| `spawn_redirected_in_native` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in`](darwin/shared.md#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| `spawn_redirected_in_grouped_native` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in_grouped`](darwin/shared.md#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new process group |
| `spawn_redirected_in_detached_native` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in_detached`](darwin/shared.md#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new session with no controlling terminal |
| `spawn_redirected_in_foreground_native` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in_foreground`](darwin/shared.md#spawn_redirected_in_foreground) | spawn a child as spawn_redirected_in_grouped does, with its group given the terminal this process's group has |
| `spawn_native_with` | `fun` | [`std.system.os.darwin.shared.spawn_with`](darwin/shared.md#spawn_with) | spawn a child with redirected streams, working directory, and explicit placement |
| `spawn_command_line` | `fun` | [`std.system.os.darwin.shared.spawn_command_line`](darwin/shared.md#spawn_command_line) | a program takes an argument array here and no command line, so this always fails |
| `spawn_command_line_with` | `fun` | [`std.system.os.darwin.shared.spawn_command_line_with`](darwin/shared.md#spawn_command_line_with) | a program takes an argument array here and no command line, so this always fails |
| `getpid` | `fun` | [`std.system.os.darwin.shared.getpid`](darwin/shared.md#getpid) | return the current process ID |
| `pipe` | `fun` | [`std.system.os.darwin.shared.pipe`](darwin/shared.md#pipe) | create a unidirectional pipe, both ends close-on-exec (see set_inheritable) unless an end takes a standard stream's number (see keep_stream) |
| `set_inheritable` | `fun` | [`std.system.os.darwin.shared.set_inheritable`](darwin/shared.md#set_inheritable) | choose whether a descriptor stays open across exec |
| `ignore_sigpipe` | `fun` | [`std.system.os.darwin.shared.ignore_sigpipe`](darwin/shared.md#ignore_sigpipe) | ignore SIGPIPE for this process |
| `SignalAction` | `rec` | [`std.system.os.darwin.shared.SignalAction`](darwin/shared.md#signalaction) | one signal's whole disposition, in libSystem's layout |
| `signal_install` | `fun` | [`std.system.os.darwin.shared.signal_install`](darwin/shared.md#signal_install) | set the process's disposition of a signal |
| `signal_restore` | `fun` | [`std.system.os.darwin.shared.signal_restore`](darwin/shared.md#signal_restore) | put back a disposition signal_install returned |
| `signal_ignored` | `fun` | [`std.system.os.darwin.shared.signal_ignored`](darwin/shared.md#signal_ignored) | whether the process ignores a signal, as one a parent started ignoring it does |
| `console_watch` | `fun` | [`std.system.os.darwin.shared.console_watch`](darwin/shared.md#console_watch) | darwin has no console events |
| `console_unwatch` | `fun` | [`std.system.os.darwin.shared.console_unwatch`](darwin/shared.md#console_unwatch) | darwin has no console events |
| `sleep` | `fun` | [`std.system.os.darwin.shared.sleep`](darwin/shared.md#sleep) | suspend execution for the given number of nanoseconds |
| `cpu_count` | `fun` | [`std.system.os.darwin.shared.cpu_count`](darwin/shared.md#cpu_count) | the currently active processor count reads hw.activecpu, with a minimum of one if the query fails |
| `cpu_extensions` | `fun` | [`std.system.os.darwin.shared.cpu_extensions`](darwin/shared.md#cpu_extensions) | whether the processor has each extension std can ask about |
| `cpu_features` | `fun` | [`std.system.os.darwin.shared.cpu_features`](darwin/shared.md#cpu_features) | the running processor's instruction-set extensions |
| `cpu_dit` | `fun` | [`std.system.os.darwin.shared.cpu_dit`](darwin/shared.md#cpu_dit) | whether the processor provides the data-independent-timing mode |
| `thread_affinity` | `fun` | [`std.system.os.darwin.shared.thread_affinity`](darwin/shared.md#thread_affinity) | darwin has no hard CPU affinity: THREAD_AFFINITY_POLICY is a scheduling hint over tags, not a CPU set, so neither affinity primitive is offered |
| `set_thread_affinity` | `fun` | [`std.system.os.darwin.shared.set_thread_affinity`](darwin/shared.md#set_thread_affinity) | darwin has no hard CPU affinity, so a thread cannot be pinned |
| `thread_priority` | `fun` | [`std.system.os.darwin.shared.thread_priority`](darwin/shared.md#thread_priority) | the calling thread's priority level |
| `set_thread_priority` | `fun` | [`std.system.os.darwin.shared.set_thread_priority`](darwin/shared.md#set_thread_priority) | move the calling thread to a priority level by its qos class |
| `getcwd` | `fun` | [`std.system.os.darwin.shared.getcwd`](darwin/shared.md#getcwd) | get the current working directory, through getcwd(3), which honours `size` and reports a path that does not fit as ERANGE |
| `getcwd_native` | `fun` | [`std.system.os.darwin.shared.getcwd`](darwin/shared.md#getcwd) | get the current working directory, through getcwd(3), which honours `size` and reports a path that does not fit as ERANGE |
| `executable_path` | `fun` | [`std.system.os.darwin.shared.executable_path`](darwin/shared.md#executable_path) | get the absolute path of the running executable |
| `executable_path_native` | `fun` | [`std.system.os.darwin.shared.executable_path`](darwin/shared.md#executable_path) | the path is bytes, so its native read is the read itself |
| `getenv` | `fun` | [`std.system.os.darwin.shared.getenv`](darwin/shared.md#getenv) | look up an environment variable by name |
| `environ` | `fun` | [`std.system.os.darwin.shared.environ`](darwin/shared.md#environ) | pointer to the environment captured by the runtime at program start (null-terminated array of "NAME=value" strings) |
| `getenv_native` | `fun` | [`std.system.os.darwin.shared.getenv`](darwin/shared.md#getenv) | the environment is the bytes the kernel passed, so its native reads are the reads themselves |
| `environ_native` | `fun` | [`std.system.os.darwin.shared.environ`](darwin/shared.md#environ) | pointer to the environment captured by the runtime at program start (null-terminated array of "NAME=value" strings) |
| `temp_dir` | `fun` | [`std.system.os.darwin.shared.temp_dir`](darwin/shared.md#temp_dir) | the directory designated for temporary files: $TMPDIR, else "/tmp" |
| `temp_dir_native` | `fun` | [`std.system.os.darwin.shared.temp_dir`](darwin/shared.md#temp_dir) | the directory designated for temporary files: $TMPDIR, else "/tmp" |
| `environment_name_compare` | `fun` | [`std.system.os.darwin.shared.environment_name_compare`](darwin/shared.md#environment_name_compare) | compare complete variable names, byte by byte |
| `environment_name_compare_native` | `fun` | [`std.system.os.darwin.shared.environment_name_compare_native`](darwin/shared.md#environment_name_compare_native) | environment_name_compare for names given by length, a name's bytes being its native units |
| `known_folder` | `fun` | [`std.system.os.darwin.shared.known_folder`](darwin/shared.md#known_folder) | this host registers no folders by id, so naming one always fails |
| `fork` | `fun` | [`std.system.os.darwin.shared.fork`](darwin/shared.md#fork) | create a child process by duplicating the caller |
| `vfork` | `fun` | [`std.system.os.darwin.shared.vfork`](darwin/shared.md#vfork) | create a child process |
| `exec` | `fun` | [`std.system.os.darwin.shared.exec`](darwin/shared.md#exec) | replace the calling process image |
| `wait` | `fun` | [`std.system.os.darwin.shared.wait`](darwin/shared.md#wait) | failures and no-event results leave the caller's status unchanged |
| `wait_pid` | `fun` | [`std.system.os.darwin.shared.wait_pid`](darwin/shared.md#wait_pid) | wait for a child to change state, as wait does without resource usage |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](shared.md#memorylimit) | the locked-memory limit in bytes |
| `MemoryStatus` | `rec` | [`std.system.os.shared.MemoryStatus`](shared.md#memorystatus) | how much memory a process may use, in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](shared.md#constants) | a limit with no bound |
| `open_file_limit` | `fun` | [`std.system.os.darwin.shared.open_file_limit`](darwin/shared.md#open_file_limit) | read this process's open-file limit |
| `set_open_file_limit` | `fun` | [`std.system.os.darwin.shared.set_open_file_limit`](darwin/shared.md#set_open_file_limit) | set this process's open-file limit |
| `locked_memory_limit` | `fun` | [`std.system.os.darwin.shared.locked_memory_limit`](darwin/shared.md#locked_memory_limit) | read this process's locked-memory limit in bytes |
| `memory_status` | `fun` | [`std.system.os.darwin.shared.memory_status`](darwin/shared.md#memory_status) | read how much memory this process may use |
| `ProcessWaitError` | `rec` | [`std.system.os.shared.ProcessWaitError`](shared.md#processwaiterror) | why a process wait or the release of a child's handle failed |
| `WaitResult` | `rec` | [`std.system.os.shared.WaitResult`](shared.md#waitresult) | what a wait for a child came to |
| `PROCESS_OP_WAIT` | `val` | [`std.system.os.shared.PROCESS_OP_WAIT`](shared.md#constants) |  |
| `PROCESS_OP_STATUS` | `val` | [`std.system.os.shared.PROCESS_OP_STATUS`](shared.md#constants) |  |
| `PROCESS_OP_CLOSE` | `val` | [`std.system.os.shared.PROCESS_OP_CLOSE`](shared.md#constants) |  |
| `PROCESS_OP_SPAWN` | `val` | [`std.system.os.shared.PROCESS_OP_SPAWN`](shared.md#constants) |  |
| `PROCESS_OP_READ` | `val` | [`std.system.os.shared.PROCESS_OP_READ`](shared.md#constants) |  |
| `PROCESS_OP_PIPE` | `val` | [`std.system.os.shared.PROCESS_OP_PIPE`](shared.md#constants) |  |
| `PROCESS_OP_TERMINATE` | `val` | [`std.system.os.shared.PROCESS_OP_TERMINATE`](shared.md#constants) |  |
| `PROCESS_EXITED` | `val` | [`std.system.os.shared.PROCESS_EXITED`](shared.md#constants) | a process state observation, with a full native windows exit code |
| `PROCESS_SIGNALED` | `val` | [`std.system.os.shared.PROCESS_SIGNALED`](shared.md#constants) |  |
| `PROCESS_STOPPED` | `val` | [`std.system.os.shared.PROCESS_STOPPED`](shared.md#constants) |  |
| `PROCESS_CONTINUED` | `val` | [`std.system.os.shared.PROCESS_CONTINUED`](shared.md#constants) |  |
| `AF_INET` | `val` | [`std.system.os.darwin.shared.AF_INET`](darwin/shared.md#constants) | sockets |
| `AF_INET6` | `val` | [`std.system.os.darwin.shared.AF_INET6`](darwin/shared.md#constants) |  |
| `SOCK_STREAM` | `val` | [`std.system.os.darwin.shared.SOCK_STREAM`](darwin/shared.md#constants) |  |
| `SOCK_DGRAM` | `val` | [`std.system.os.darwin.shared.SOCK_DGRAM`](darwin/shared.md#constants) |  |
| `SOL_SOCKET` | `val` | [`std.system.os.darwin.shared.SOL_SOCKET`](darwin/shared.md#constants) |  |
| `SO_UNSUPPORTED` | `val` | [`std.system.os.darwin.shared.SO_UNSUPPORTED`](darwin/shared.md#constants) |  |
| `SO_REUSEADDR` | `val` | [`std.system.os.darwin.shared.SO_REUSEADDR`](darwin/shared.md#constants) |  |
| `SO_REUSEPORT` | `val` | [`std.system.os.darwin.shared.SO_REUSEPORT`](darwin/shared.md#constants) |  |
| `SO_EXCLUSIVEADDRUSE` | `val` | [`std.system.os.darwin.shared.SO_EXCLUSIVEADDRUSE`](darwin/shared.md#constants) |  |
| `SO_KEEPALIVE` | `val` | [`std.system.os.darwin.shared.SO_KEEPALIVE`](darwin/shared.md#constants) |  |
| `SO_SNDBUF` | `val` | [`std.system.os.darwin.shared.SO_SNDBUF`](darwin/shared.md#constants) |  |
| `SO_RCVBUF` | `val` | [`std.system.os.darwin.shared.SO_RCVBUF`](darwin/shared.md#constants) |  |
| `SO_LINGER` | `val` | [`std.system.os.darwin.shared.SO_LINGER`](darwin/shared.md#constants) | the header's SO_LINGER_SEC |
| `SO_RCVTIMEO` | `val` | [`std.system.os.darwin.shared.SO_RCVTIMEO`](darwin/shared.md#constants) |  |
| `IPPROTO_IP` | `val` | [`std.system.os.darwin.shared.IPPROTO_IP`](darwin/shared.md#constants) |  |
| `IPPROTO_TCP` | `val` | [`std.system.os.darwin.shared.IPPROTO_TCP`](darwin/shared.md#constants) |  |
| `IPPROTO_IPV6` | `val` | [`std.system.os.darwin.shared.IPPROTO_IPV6`](darwin/shared.md#constants) |  |
| `IP_TOS` | `val` | [`std.system.os.darwin.shared.IP_TOS`](darwin/shared.md#constants) |  |
| `IPV6_V6ONLY` | `val` | [`std.system.os.darwin.shared.IPV6_V6ONLY`](darwin/shared.md#constants) |  |
| `IPV6_TCLASS` | `val` | [`std.system.os.darwin.shared.IPV6_TCLASS`](darwin/shared.md#constants) |  |
| `TCP_NODELAY` | `val` | [`std.system.os.darwin.shared.TCP_NODELAY`](darwin/shared.md#constants) |  |
| `TCP_KEEPIDLE` | `val` | [`std.system.os.darwin.shared.TCP_KEEPIDLE`](darwin/shared.md#constants) |  |
| `TCP_KEEPINTVL` | `val` | [`std.system.os.darwin.shared.TCP_KEEPINTVL`](darwin/shared.md#constants) |  |
| `TCP_KEEPCNT` | `val` | [`std.system.os.darwin.shared.TCP_KEEPCNT`](darwin/shared.md#constants) |  |
| `TCP_FASTOPEN` | `val` | [`std.system.os.darwin.shared.TCP_FASTOPEN`](darwin/shared.md#constants) |  |
| `SHUT_RD` | `val` | [`std.system.os.darwin.shared.SHUT_RD`](darwin/shared.md#constants) |  |
| `SHUT_WR` | `val` | [`std.system.os.darwin.shared.SHUT_WR`](darwin/shared.md#constants) |  |
| `SHUT_RDWR` | `val` | [`std.system.os.darwin.shared.SHUT_RDWR`](darwin/shared.md#constants) |  |
| `SOCKADDR_IN_SIZE` | `val` | [`std.system.os.darwin.shared.SOCKADDR_IN_SIZE`](darwin/shared.md#constants) |  |
| `SOCKADDR_IN6_SIZE` | `val` | [`std.system.os.darwin.shared.SOCKADDR_IN6_SIZE`](darwin/shared.md#constants) |  |
| `SOCKADDR_STORAGE_SIZE` | `val` | [`std.system.os.darwin.shared.SOCKADDR_STORAGE_SIZE`](darwin/shared.md#constants) |  |
| `sock_send` | `fun` | [`std.system.os.darwin.shared.sock_send`](darwin/shared.md#sock_send) | send bytes on a connected socket through write |
| `sock_send_file` | `fun` | [`std.system.os.darwin.shared.sock_send_file`](darwin/shared.md#sock_send_file) | send part of a file on a connected socket without reading or moving the file's own offset |
| `sock_recv` | `fun` | [`std.system.os.darwin.shared.sock_recv`](darwin/shared.md#sock_recv) | raw native read semantics do not safely discard ancillary descriptor rights |
| `SCM_RIGHTS` | `val` | [`std.system.os.darwin.shared.SCM_RIGHTS`](darwin/shared.md#constants) |  |
| `SCM_MAX_FD` | `val` | [`std.system.os.darwin.shared.SCM_MAX_FD`](darwin/shared.md#constants) |  |
| `LOCAL_CONTROL_CAPACITY` | `val` | [`std.system.os.darwin.shared.LOCAL_CONTROL_CAPACITY`](darwin/shared.md#constants) |  |
| `local_stream_recv` | `fun` | [`std.system.os.darwin.shared.local_stream_recv`](darwin/shared.md#local_stream_recv) | exclusively borrow the receive queue through peek and consume, including all aliases |
| `local_stream_send_rights` | `fun` | [`std.system.os.darwin.shared.local_stream_send_rights`](darwin/shared.md#local_stream_send_rights) | send bytes together with borrowed descriptor rights over a local stream |
| `local_stream_recv_rights` | `fun` | [`std.system.os.darwin.shared.local_stream_recv_rights`](darwin/shared.md#local_stream_recv_rights) | receive bytes and SCM_RIGHTS descriptors on a local stream |
| `IoVector` | `rec` | [`std.system.os.shared.IoVector`](shared.md#iovector) | one buffer of a gather write, laid out as struct iovec on linux and darwin and as wasi's ciovec |
| `sock_write_vector` | `fun` | [`std.system.os.darwin.shared.sock_write_vector`](darwin/shared.md#sock_write_vector) | write a gather list to a socket |
| `sock_send_message` | `fun` | [`std.system.os.darwin.shared.sock_send_message`](darwin/shared.md#sock_send_message) | send a gather list with an optional address and ancillary data |
| `sock_receive_message` | `fun` | [`std.system.os.darwin.shared.sock_receive_message`](darwin/shared.md#sock_receive_message) | raw recvmsg preserves native ancillary ownership and truncation behavior |
| `sock_set_nonblocking` | `fun` | [`std.system.os.darwin.shared.sock_set_nonblocking`](darwin/shared.md#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| `sock_connect_begin` | `fun` | [`std.system.os.darwin.shared.sock_connect_begin`](darwin/shared.md#sock_connect_begin) | start a connect on a nonblocking socket |
| `sock_connect_poll` | `fun` | [`std.system.os.darwin.shared.sock_connect_poll`](darwin/shared.md#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| `CONNECT_PENDING` | `val` | [`std.system.os.darwin.shared.CONNECT_PENDING`](darwin/shared.md#constants) | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `sock_close` | `fun` | [`std.system.os.darwin.shared.sock_close`](darwin/shared.md#sock_close) | close a socket |
| `sock_create` | `fun` | [`std.system.os.darwin.shared.sock_create`](darwin/shared.md#sock_create) | create a blocking, close-on-exec socket |
| `sock_create_flags` | `fun` | [`std.system.os.darwin.shared.sock_create_flags`](darwin/shared.md#sock_create_flags) | create a socket with chosen blocking and inheritance, whose sends raise no SIGPIPE |
| `sock_bind` | `fun` | [`std.system.os.darwin.shared.sock_bind`](darwin/shared.md#sock_bind) | bind a socket to a local address |
| `sock_listen` | `fun` | [`std.system.os.darwin.shared.sock_listen`](darwin/shared.md#sock_listen) | mark a socket as accepting connections |
| `sock_accept` | `fun` | [`std.system.os.darwin.shared.sock_accept`](darwin/shared.md#sock_accept) | accept a connection as a blocking, close-on-exec socket |
| `sock_accept_flags` | `fun` | [`std.system.os.darwin.shared.sock_accept_flags`](darwin/shared.md#sock_accept_flags) | accept a connection with chosen blocking and inheritance, as a socket whose sends raise no SIGPIPE |
| `sock_connect` | `fun` | [`std.system.os.darwin.shared.sock_connect`](darwin/shared.md#sock_connect) | connect a socket to a peer |
| `sock_sendto` | `fun` | [`std.system.os.darwin.shared.sock_sendto`](darwin/shared.md#sock_sendto) | send bytes to an address |
| `sock_recvfrom` | `fun` | [`std.system.os.darwin.shared.sock_recvfrom`](darwin/shared.md#sock_recvfrom) | receive bytes with the sender's address |
| `sock_peek_readable` | `fun` | [`std.system.os.darwin.shared.sock_peek_readable`](darwin/shared.md#sock_peek_readable) | peek at a stream socket without consuming or blocking |
| `sock_shutdown` | `fun` | [`std.system.os.darwin.shared.sock_shutdown`](darwin/shared.md#sock_shutdown) | shut down one or both directions of a socket |
| `sock_setopt` | `fun` | [`std.system.os.darwin.shared.sock_setopt`](darwin/shared.md#sock_setopt) | set a socket option |
| `sock_getopt` | `fun` | [`std.system.os.darwin.shared.sock_getopt`](darwin/shared.md#sock_getopt) | read a socket option |
| `sock_unacknowledged` | `fun` | [`std.system.os.darwin.shared.sock_unacknowledged`](darwin/shared.md#sock_unacknowledged) | how many of the bytes a TCP socket has taken its peer has yet to acknowledge, whether they have been sent or not |
| `sock_local_addr` | `fun` | [`std.system.os.darwin.shared.sock_local_addr`](darwin/shared.md#sock_local_addr) | read a socket's local address |
| `sock_remote_addr` | `fun` | [`std.system.os.darwin.shared.sock_remote_addr`](darwin/shared.md#sock_remote_addr) | read a connected socket's peer address |
| `sock_inheritable` | `fun` | [`std.system.os.darwin.shared.sock_inheritable`](darwin/shared.md#sock_inheritable) | whether a child process would inherit a socket |
| `IoCompletion` | `rec` | [`std.system.os.shared.IoCompletion`](shared.md#iocompletion) | one completion a poll collected |
| `IO_EVENT_READ` | `val` | [`std.system.os.shared.IO_EVENT_READ`](shared.md#constants) | what a completion reports, as bits |
| `IO_EVENT_WRITE` | `val` | [`std.system.os.shared.IO_EVENT_WRITE`](shared.md#constants) |  |
| `IO_EVENT_ERROR` | `val` | [`std.system.os.shared.IO_EVENT_ERROR`](shared.md#constants) |  |
| `IO_EVENT_HANGUP` | `val` | [`std.system.os.shared.IO_EVENT_HANGUP`](shared.md#constants) |  |
| `IO_EVENT_WAKE` | `val` | [`std.system.os.shared.IO_EVENT_WAKE`](shared.md#constants) |  |
| `io_queue_create` | `fun` | [`std.system.os.darwin.shared.io_queue_create`](darwin/shared.md#io_queue_create) | open a close-on-exec kqueue for queue, with the user event io_queue_wake posts already registered |
| `io_queue_wait` | `fun` | [`std.system.os.darwin.shared.io_queue_wait`](darwin/shared.md#io_queue_wait) | wait up to timeout_ms for one completion and discard it |
| `io_queue_watch` | `fun` | [`std.system.os.darwin.shared.io_queue_watch`](darwin/shared.md#io_queue_watch) | register one-shot readiness interest in a descriptor |
| `io_queue_rearm` | `fun` | [`std.system.os.darwin.shared.io_queue_rearm`](darwin/shared.md#io_queue_rearm) | arms again a registration the caller made with io_queue_watch |
| `duplicate_to` | `fun` | [`std.system.os.darwin.shared.duplicate_to`](darwin/shared.md#duplicate_to) | makes the descriptor to name what from names, closing whatever to named before, in one step |
| `io_queue_unwatch` | `fun` | [`std.system.os.darwin.shared.io_queue_unwatch`](darwin/shared.md#io_queue_unwatch) | drop both readiness filters of a descriptor, where one that is not registered is not an error |
| `io_queue_poll` | `fun` | [`std.system.os.darwin.shared.io_queue_poll`](darwin/shared.md#io_queue_poll) | collect ready completions, waiting up to timeout_ms |
| `io_queue_wake` | `fun` | [`std.system.os.darwin.shared.io_queue_wake`](darwin/shared.md#io_queue_wake) | wake a thread waiting on queue |
| `io_queue_close` | `fun` | [`std.system.os.darwin.shared.io_queue_close`](darwin/shared.md#io_queue_close) | close the kqueue behind queue, where closing a closed queue returns 0 |
| `WatchPort` | `rec` | [`std.system.os.darwin.shared.WatchPort`](darwin/shared.md#watchport) | a watcher: a kqueue of its own and the slots watching through it, held by its caller at a fixed address from watch_open to watch_close |
| `WatchSlot` | `rec` | [`std.system.os.darwin.shared.WatchSlot`](darwin/shared.md#watchslot) | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| `watch_open` | `fun` | [`std.system.os.darwin.shared.watch_open`](darwin/shared.md#watch_open) | open a watcher with no watches |
| `watch_close` | `fun` | [`std.system.os.darwin.shared.watch_close`](darwin/shared.md#watch_close) | close a watcher, ending every watch added to it |
| `watch_waitable` | `fun` | [`std.system.os.darwin.shared.watch_waitable`](darwin/shared.md#watch_waitable) | what a wait can watch beside others: readable once a notice can be read |
| `watch_attend` | `fun` | [`std.system.os.darwin.shared.watch_attend`](darwin/shared.md#watch_attend) | have queue's wait return once the watcher has a notice to read |
| `watch_leave` | `fun` | [`std.system.os.darwin.shared.watch_leave`](darwin/shared.md#watch_leave) | take the watcher off a queue watch_attend put it on |
| `watch_add` | `fun` | [`std.system.os.darwin.shared.watch_add`](darwin/shared.md#watch_add) | watch what path names against dirfd, as kind says |
| `watch_drop` | `fun` | [`std.system.os.darwin.shared.watch_drop`](darwin/shared.md#watch_drop) | end a watch, whose slot its caller may then release |
| `watch_read` | `fun` | [`std.system.os.darwin.shared.watch_read`](darwin/shared.md#watch_read) | read the notices waiting, without waiting for one |
| `watch_add_native` | `fun` | [`std.system.os.darwin.shared.watch_add`](darwin/shared.md#watch_add) | watch what path names against dirfd, as kind says |
| `sock_set_rcvtimeo` | `fun` | [`std.system.os.darwin.shared.sock_set_rcvtimeo`](darwin/shared.md#sock_set_rcvtimeo) | set the receive timeout on a socket |
| `sock_wait_readable` | `fun` | [`std.system.os.darwin.shared.sock_wait_readable`](darwin/shared.md#sock_wait_readable) | wait until a receive on a socket would not block, or the time passes |
| `DNS_HOSTS_PATH` | `val` | [`std.system.os.darwin.shared.DNS_HOSTS_PATH`](darwin/shared.md#constants) | dns |
| `random_fill` | `fun` | [`std.system.os.darwin.shared.random_fill`](darwin/shared.md#random_fill) | random |
| `thread_spawn` | `fun` | [`std.system.os.darwin.shared.thread_spawn`](darwin/shared.md#thread_spawn) | threads |
| `thread_join` | `fun` | [`std.system.os.darwin.shared.thread_join`](darwin/shared.md#thread_join) | wait for a thread thread_spawn created to end, and release its native handle |
| `thread_detach` | `fun` | [`std.system.os.darwin.shared.thread_detach`](darwin/shared.md#thread_detach) | hand a thread's native teardown to libpthread, so it is never joined |
| `thread_current_id` | `fun` | [`std.system.os.darwin.shared.thread_current_id`](darwin/shared.md#thread_current_id) | the calling thread's system-wide id |
| `thread_current_name` | `fun` | [`std.system.os.darwin.shared.thread_current_name`](darwin/shared.md#thread_current_name) | copy the calling thread's name into name, null-terminated |
| `thread_wait` | `fun` | [`std.system.os.darwin.shared.thread_wait`](darwin/shared.md#thread_wait) | block until the value at addr changes from expected |
| `thread_wait_until` | `fun` | [`std.system.os.darwin.shared.thread_wait_until`](darwin/shared.md#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| `thread_wake` | `fun` | [`std.system.os.darwin.shared.thread_wake`](darwin/shared.md#thread_wake) | wake threads blocked in thread_wait on addr |
| `thread_wake_all` | `fun` | [`std.system.os.darwin.shared.thread_wake_all`](darwin/shared.md#thread_wake_all) | wake every thread blocked in thread_wait on addr, which thread_wake already does |
| `thread_block` | `fun` | [`std.system.os.darwin.shared.thread_block`](darwin/shared.md#thread_block) | the calling thread's block, read from its pthread TSD without a system call |
| `thread_block_enter` | `fun` | [`std.system.os.darwin.shared.thread_block_enter`](darwin/shared.md#thread_block_enter) | install block as the calling thread's |
| `thread_exit_arm` | `fun` | [`std.system.os.darwin.shared.thread_exit_arm`](darwin/shared.md#thread_exit_arm) | run f(arg) when the calling thread ends, through a pthread key destructor |
| `stack_bounds` | `fun` | [`std.system.os.darwin.shared.stack_bounds`](darwin/shared.md#stack_bounds) | the calling thread's stack bounds, recorded in its block when it was installed, or asked of libpthread on a thread std did not create |
| `clock_gettime` | `fun` | [`std.system.os.darwin.shared.clock_gettime`](darwin/shared.md#clock_gettime) | time |
| `error_kind` | `fun` | [`std.system.os.errors.error_kind`](errors.md#error_kind) | errno |
| `error_message` | `fun` | [`std.system.os.darwin.shared.error_message`](darwin/shared.md#error_message) | a human-readable message for a negated errno |

