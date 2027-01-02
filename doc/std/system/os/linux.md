[std](../../README.md) / [system](../README.md) / [os](README.md) / **linux**

# std.system.os.linux

linux OS interface

forwards the complete surface: threads and the thread pointer's block from
std.system.os.linux.thread, everything else from std.system.os.linux.shared.
consumers who need linux-specific functionality import this module
directly rather than going through std.system.os.

Source: [`src/system/os/linux.mach`](../../../../src/system/os/linux.mach)

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `stat_t` | `rec` | [`std.system.os.linux.shared.stat_t`](linux/shared.md#stat_t) | kernel ABI types |
| `timespec` | `rec` | [`std.system.os.linux.shared.timespec`](linux/shared.md#timespec) | time specification with seconds and nanoseconds |
| `DirectoryCursor` | `rec` | [`std.system.os.linux.shared.DirectoryCursor`](linux/shared.md#directorycursor) | an open enumeration of one directory descriptor's entries |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `separator` | `val` | [`std.system.os.linux.shared.separator`](linux/shared.md#constants) | path |
| `STDIN_FD` | `val` | [`std.system.os.linux.shared.STDIN_FD`](linux/shared.md#constants) | constants |
| `STDOUT_FD` | `val` | [`std.system.os.linux.shared.STDOUT_FD`](linux/shared.md#constants) |  |
| `STDERR_FD` | `val` | [`std.system.os.linux.shared.STDERR_FD`](linux/shared.md#constants) |  |
| `O_RDONLY` | `val` | [`std.system.os.linux.shared.O_RDONLY`](linux/shared.md#constants) |  |
| `O_WRONLY` | `val` | [`std.system.os.linux.shared.O_WRONLY`](linux/shared.md#constants) |  |
| `O_RDWR` | `val` | [`std.system.os.linux.shared.O_RDWR`](linux/shared.md#constants) |  |
| `O_CREAT` | `val` | [`std.system.os.linux.shared.O_CREAT`](linux/shared.md#constants) |  |
| `O_EXCL` | `val` | [`std.system.os.linux.shared.O_EXCL`](linux/shared.md#constants) |  |
| `O_TRUNC` | `val` | [`std.system.os.linux.shared.O_TRUNC`](linux/shared.md#constants) |  |
| `O_APPEND` | `val` | [`std.system.os.linux.shared.O_APPEND`](linux/shared.md#constants) |  |
| `O_NONBLOCK` | `val` | [`std.system.os.linux.shared.O_NONBLOCK`](linux/shared.md#constants) |  |
| `O_DIRECTORY` | `val` | [`std.system.os.linux.shared.O_DIRECTORY`](linux/shared.md#constants) | O_DIRECTORY, O_NOFOLLOW, and O_DIRECT are arch-gated, and ARM shifts them relative to asm-generic |
| `O_NOFOLLOW` | `val` | [`std.system.os.linux.shared.O_NOFOLLOW`](linux/shared.md#constants) | O_DIRECTORY, O_NOFOLLOW, and O_DIRECT are arch-gated, and ARM shifts them relative to asm-generic |
| `AT_FDCWD` | `val` | [`std.system.os.linux.shared.AT_FDCWD`](linux/shared.md#constants) |  |
| `AT_SYMLINK_NOFOLLOW` | `val` | [`std.system.os.linux.shared.AT_SYMLINK_NOFOLLOW`](linux/shared.md#constants) |  |
| `AT_REMOVEDIR` | `val` | [`std.system.os.linux.shared.AT_REMOVEDIR`](linux/shared.md#constants) |  |
| `X_OK` | `val` | [`std.system.os.linux.shared.X_OK`](linux/shared.md#constants) | the access mode that asks whether a file may be executed or a directory searched |
| `LOCK_SH` | `val` | [`std.system.os.linux.shared.LOCK_SH`](linux/shared.md#constants) | advisory file-lock operations |
| `LOCK_EX` | `val` | [`std.system.os.linux.shared.LOCK_EX`](linux/shared.md#constants) |  |
| `LOCK_NB` | `val` | [`std.system.os.linux.shared.LOCK_NB`](linux/shared.md#constants) |  |
| `LOCK_UN` | `val` | [`std.system.os.linux.shared.LOCK_UN`](linux/shared.md#constants) |  |
| `S_IFMT` | `val` | [`std.system.os.linux.shared.S_IFMT`](linux/shared.md#constants) |  |
| `S_IFDIR` | `val` | [`std.system.os.linux.shared.S_IFDIR`](linux/shared.md#constants) |  |
| `S_IFREG` | `val` | [`std.system.os.linux.shared.S_IFREG`](linux/shared.md#constants) |  |
| `S_IFLNK` | `val` | [`std.system.os.linux.shared.S_IFLNK`](linux/shared.md#constants) |  |
| `WNOHANG` | `val` | [`std.system.os.linux.shared.WNOHANG`](linux/shared.md#constants) |  |
| `WUNTRACED` | `val` | [`std.system.os.linux.shared.WUNTRACED`](linux/shared.md#constants) |  |
| `WCONTINUED` | `val` | [`std.system.os.linux.shared.WCONTINUED`](linux/shared.md#constants) |  |
| `CLOCK_REALTIME` | `val` | [`std.system.os.linux.shared.CLOCK_REALTIME`](linux/shared.md#constants) |  |
| `CLOCK_MONOTONIC` | `val` | [`std.system.os.linux.shared.CLOCK_MONOTONIC`](linux/shared.md#constants) |  |
| `EPERM` | `val` | [`std.system.os.linux.shared.EPERM`](linux/shared.md#constants) |  |
| `ENOENT` | `val` | [`std.system.os.linux.shared.ENOENT`](linux/shared.md#constants) |  |
| `ESRCH` | `val` | [`std.system.os.linux.shared.ESRCH`](linux/shared.md#constants) |  |
| `EINTR` | `val` | [`std.system.os.linux.shared.EINTR`](linux/shared.md#constants) |  |
| `EIO` | `val` | [`std.system.os.linux.shared.EIO`](linux/shared.md#constants) |  |
| `EMSGSIZE` | `val` | [`std.system.os.linux.shared.EMSGSIZE`](linux/shared.md#constants) |  |
| `ENXIO` | `val` | [`std.system.os.linux.shared.ENXIO`](linux/shared.md#constants) |  |
| `E2BIG` | `val` | [`std.system.os.linux.shared.E2BIG`](linux/shared.md#constants) |  |
| `EBADF` | `val` | [`std.system.os.linux.shared.EBADF`](linux/shared.md#constants) |  |
| `ECHILD` | `val` | [`std.system.os.linux.shared.ECHILD`](linux/shared.md#constants) |  |
| `EAGAIN` | `val` | [`std.system.os.linux.shared.EAGAIN`](linux/shared.md#constants) |  |
| `ENOMEM` | `val` | [`std.system.os.linux.shared.ENOMEM`](linux/shared.md#constants) |  |
| `EACCES` | `val` | [`std.system.os.linux.shared.EACCES`](linux/shared.md#constants) |  |
| `EFAULT` | `val` | [`std.system.os.linux.shared.EFAULT`](linux/shared.md#constants) |  |
| `EBUSY` | `val` | [`std.system.os.linux.shared.EBUSY`](linux/shared.md#constants) |  |
| `EEXIST` | `val` | [`std.system.os.linux.shared.EEXIST`](linux/shared.md#constants) |  |
| `ENODEV` | `val` | [`std.system.os.linux.shared.ENODEV`](linux/shared.md#constants) |  |
| `ENOTDIR` | `val` | [`std.system.os.linux.shared.ENOTDIR`](linux/shared.md#constants) |  |
| `EISDIR` | `val` | [`std.system.os.linux.shared.EISDIR`](linux/shared.md#constants) |  |
| `EINVAL` | `val` | [`std.system.os.linux.shared.EINVAL`](linux/shared.md#constants) |  |
| `ENFILE` | `val` | [`std.system.os.linux.shared.ENFILE`](linux/shared.md#constants) |  |
| `EMFILE` | `val` | [`std.system.os.linux.shared.EMFILE`](linux/shared.md#constants) |  |
| `ETXTBSY` | `val` | [`std.system.os.linux.shared.ETXTBSY`](linux/shared.md#constants) |  |
| `ENOSPC` | `val` | [`std.system.os.linux.shared.ENOSPC`](linux/shared.md#constants) |  |
| `EROFS` | `val` | [`std.system.os.linux.shared.EROFS`](linux/shared.md#constants) |  |
| `EPIPE` | `val` | [`std.system.os.linux.shared.EPIPE`](linux/shared.md#constants) |  |
| `ENAMETOOLONG` | `val` | [`std.system.os.linux.shared.ENAMETOOLONG`](linux/shared.md#constants) |  |
| `ENOSYS` | `val` | [`std.system.os.linux.shared.ENOSYS`](linux/shared.md#constants) |  |
| `ERANGE` | `val` | [`std.system.os.linux.shared.ERANGE`](linux/shared.md#constants) |  |
| `ENOTEMPTY` | `val` | [`std.system.os.linux.shared.ENOTEMPTY`](linux/shared.md#constants) |  |
| `ELOOP` | `val` | [`std.system.os.linux.shared.ELOOP`](linux/shared.md#constants) |  |
| `ENOTSUP` | `val` | [`std.system.os.linux.shared.ENOTSUP`](linux/shared.md#constants) |  |
| `EADDRINUSE` | `val` | [`std.system.os.linux.shared.EADDRINUSE`](linux/shared.md#constants) |  |
| `ENETUNREACH` | `val` | [`std.system.os.linux.shared.ENETUNREACH`](linux/shared.md#constants) |  |
| `ECONNABORTED` | `val` | [`std.system.os.linux.shared.ECONNABORTED`](linux/shared.md#constants) |  |
| `ECONNRESET` | `val` | [`std.system.os.linux.shared.ECONNRESET`](linux/shared.md#constants) |  |
| `ENOTCONN` | `val` | [`std.system.os.linux.shared.ENOTCONN`](linux/shared.md#constants) |  |
| `ETIMEDOUT` | `val` | [`std.system.os.linux.shared.ETIMEDOUT`](linux/shared.md#constants) |  |
| `ECONNREFUSED` | `val` | [`std.system.os.linux.shared.ECONNREFUSED`](linux/shared.md#constants) |  |
| `EHOSTUNREACH` | `val` | [`std.system.os.linux.shared.EHOSTUNREACH`](linux/shared.md#constants) |  |
| `ECANCELED` | `val` | [`std.system.os.linux.shared.ECANCELED`](linux/shared.md#constants) |  |
| `EINTR_MAX_RETRIES` | `val` | [`std.system.os.linux.shared.EINTR_MAX_RETRIES`](linux/shared.md#constants) |  |
| `has_numa` | `fun` | [`std.system.os.linux.shared.has_numa`](linux/shared.md#has_numa) | feature detection |
| `has_huge_pages` | `fun` | [`std.system.os.linux.shared.has_huge_pages`](linux/shared.md#has_huge_pages) | check if the kernel supports huge page allocation |
| `syscall0` | `fun` | [`std.system.os.linux.shared.syscall0`](linux/shared.md#syscall0) | syscall wrappers |
| `syscall1` | `fun` | [`std.system.os.linux.shared.syscall1`](linux/shared.md#syscall1) | execute a syscall with 1 argument |
| `syscall2` | `fun` | [`std.system.os.linux.shared.syscall2`](linux/shared.md#syscall2) | execute a syscall with 2 arguments |
| `syscall3` | `fun` | [`std.system.os.linux.shared.syscall3`](linux/shared.md#syscall3) | execute a syscall with 3 arguments |
| `syscall4` | `fun` | [`std.system.os.linux.shared.syscall4`](linux/shared.md#syscall4) | execute a syscall with 4 arguments |
| `syscall5` | `fun` | [`std.system.os.linux.shared.syscall5`](linux/shared.md#syscall5) | execute a syscall with 5 arguments |
| `syscall6` | `fun` | [`std.system.os.linux.shared.syscall6`](linux/shared.md#syscall6) | execute a syscall with 6 arguments |
| `allocate` | `fun` | [`std.system.os.linux.shared.allocate`](linux/shared.md#allocate) | memory |
| `deallocate` | `fun` | [`std.system.os.linux.shared.deallocate`](linux/shared.md#deallocate) | free memory via munmap |
| `reserve` | `fun` | [`std.system.os.linux.shared.reserve`](linux/shared.md#reserve) | reserve address space with no access and no commit charge, for commit to make usable a piece at a time |
| `commit` | `fun` | [`std.system.os.linux.shared.commit`](linux/shared.md#commit) | make reserved pages readable and writable via mprotect, charged on commit |
| `reallocate` | `fun` | [`std.system.os.linux.shared.reallocate`](linux/shared.md#reallocate) | resize a memory region via mremap |
| `grow` | `fun` | [`std.system.os.linux.shared.grow`](linux/shared.md#grow) | grow a mapping without a copy, in place or moved to a start aligned to align |
| `heap_region_base` | `fun` | [`std.system.os.linux.shared.heap_region_base`](linux/shared.md#heap_region_base) | query the current program break via brk(0) |
| `heap_region_extend` | `fun` | [`std.system.os.linux.shared.heap_region_extend`](linux/shared.md#heap_region_extend) | set the program break to addr via brk |
| `protect` | `fun` | [`std.system.os.linux.shared.protect`](linux/shared.md#protect) | change protection on a memory region via mprotect |
| `lock` | `fun` | [`std.system.os.linux.shared.lock`](linux/shared.md#lock) | lock a memory region into physical RAM via mlock |
| `unlock` | `fun` | [`std.system.os.linux.shared.unlock`](linux/shared.md#unlock) | unlock a previously locked memory region via munlock |
| `advise` | `fun` | [`std.system.os.linux.shared.advise`](linux/shared.md#advise) | advise the kernel on expected access patterns via madvise |
| `page_size` | `fun` | [`std.system.os.linux.shared.page_size`](linux/shared.md#page_size) | return the system page size |
| `map_alignment` | `fun` | [`std.system.os.linux.shared.map_alignment`](linux/shared.md#map_alignment) | the alignment map_file requires of an offset, the page size |
| `allocate_huge` | `fun` | [`std.system.os.linux.shared.allocate_huge`](linux/shared.md#allocate_huge) | allocate memory backed by huge pages via mmap |
| `numa_node_count` | `fun` | [`std.system.os.linux.shared.numa_node_count`](linux/shared.md#numa_node_count) | return the number of NUMA nodes via get_mempolicy |
| `numa_current_node` | `fun` | [`std.system.os.linux.shared.numa_current_node`](linux/shared.md#numa_current_node) | return the NUMA node of the current CPU via getcpu |
| `numa_allocate` | `fun` | [`std.system.os.linux.shared.numa_allocate`](linux/shared.md#numa_allocate) | allocate memory pinned to a specific NUMA node |
| `numa_move` | `fun` | [`std.system.os.linux.shared.numa_move`](linux/shared.md#numa_move) | move a memory region to a different NUMA node via mbind |
| `map_file` | `fun` | [`std.system.os.linux.shared.map_file`](linux/shared.md#map_file) | map a file descriptor into memory via mmap |
| `sync_file` | `fun` | [`std.system.os.linux.shared.sync_file`](linux/shared.md#sync_file) | flush a memory-mapped region to its backing file via msync |
| `read` | `fun` | [`std.system.os.linux.shared.read`](linux/shared.md#read) | filesystem |
| `write` | `fun` | [`std.system.os.linux.shared.write`](linux/shared.md#write) | write bytes to a file descriptor |
| `write_vector` | `fun` | [`std.system.os.linux.shared.write_vector`](linux/shared.md#write_vector) | write several buffers to a file descriptor in order, in one call |
| `read_at` | `fun` | [`std.system.os.linux.shared.read_at`](linux/shared.md#read_at) | positioned file access does not mutate the descriptor offset |
| `write_at` | `fun` | [`std.system.os.linux.shared.write_at`](linux/shared.md#write_at) | write bytes at a file offset without moving the descriptor offset |
| `open` | `fun` | [`std.system.os.linux.shared.open`](linux/shared.md#open) | openat: open a file relative to a directory file descriptor |
| `open_native` | `fun` | [`std.system.os.linux.shared.open`](linux/shared.md#open) | the kernel takes a name as bytes, so the native-unit open is open itself |
| `close` | `fun` | [`std.system.os.linux.shared.close`](linux/shared.md#close) | close a file descriptor |
| `sync_fd` | `fun` | [`std.system.os.linux.shared.sync_fd`](linux/shared.md#sync_fd) | flush an open file's data and metadata to its backing storage |
| `stat` | `fun` | [`std.system.os.linux.shared.stat`](linux/shared.md#stat) | get file status by file descriptor |
| `stat_identity` | `fun` | [`std.system.os.linux.shared.stat_identity`](linux/shared.md#stat_identity) | the metadata and the identity of the object a descriptor holds |
| `set_mode` | `fun` | [`std.system.os.linux.shared.set_mode`](linux/shared.md#set_mode) | set permission bits through a held descriptor |
| `set_mode_at` | `fun` | [`std.system.os.linux.shared.set_mode_at`](linux/shared.md#set_mode_at) | no following fallback is permitted when the flags-aware syscall is unavailable |
| `set_mode_at_native` | `fun` | [`std.system.os.linux.shared.set_mode_at`](linux/shared.md#set_mode_at) | every name below reaches the kernel as bytes, so each native form is the UTF-8 primitive itself |
| `file_identity` | `fun` | [`std.system.os.linux.shared.file_identity`](linux/shared.md#file_identity) | observational ids do not retain an object after this call |
| `identity_at` | `fun` | [`std.system.os.linux.shared.identity_at`](linux/shared.md#identity_at) | the identity of the entry path names, without following a final symlink |
| `identity_at_native` | `fun` | [`std.system.os.linux.shared.identity_at`](linux/shared.md#identity_at) | the identity of the entry path names, without following a final symlink |
| `retain_identity_at` | `fun` | [`std.system.os.linux.shared.retain_identity_at`](linux/shared.md#retain_identity_at) | o_path pins the entry without acquiring content-read permission |
| `retain_identity_at_native` | `fun` | [`std.system.os.linux.shared.retain_identity_at`](linux/shared.md#retain_identity_at) | o_path pins the entry without acquiring content-read permission |
| `publication_capabilities` | `fun` | [`std.system.os.linux.shared.publication_capabilities`](linux/shared.md#publication_capabilities) | the cooperative publication capabilities of the filesystem fd lives on |
| `stat_path` | `fun` | [`std.system.os.linux.shared.stat_path`](linux/shared.md#stat_path) | get file status relative to a directory fd |
| `stat_path_native` | `fun` | [`std.system.os.linux.shared.stat_path`](linux/shared.md#stat_path) | get file status relative to a directory fd |
| `stat_mode` | `fun` | [`std.system.os.linux.shared.stat_mode`](linux/shared.md#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| `stat_birth` | `fun` | [`std.system.os.linux.shared.stat_birth`](linux/shared.md#stat_birth) | the birth time of a stat record, when the filesystem recorded one |
| `unlink` | `fun` | [`std.system.os.linux.shared.unlink`](linux/shared.md#unlink) | unlinkat: remove a file or directory relative to a directory fd |
| `unlink_native` | `fun` | [`std.system.os.linux.shared.unlink`](linux/shared.md#unlink) | unlinkat: remove a file or directory relative to a directory fd |
| `unlink_force` | `fun` | [`std.system.os.linux.shared.unlink_force`](linux/shared.md#unlink_force) | unlink, for a rooted entry whose attributes may protect it: no attribute protects an entry here, so it is unlink with the working directory refused |
| `unlink_force_native` | `fun` | [`std.system.os.linux.shared.unlink_force`](linux/shared.md#unlink_force) | unlink, for a rooted entry whose attributes may protect it: no attribute protects an entry here, so it is unlink with the working directory refused |
| `rename` | `fun` | [`std.system.os.linux.shared.rename`](linux/shared.md#rename) | renameat: rename a file relative to directory fds |
| `rename_native` | `fun` | [`std.system.os.linux.shared.rename`](linux/shared.md#rename) | renameat: rename a file relative to directory fds |
| `ioctl` | `fun` | [`std.system.os.linux.shared.ioctl`](linux/shared.md#ioctl) | control a device |
| `symlink` | `fun` | [`std.system.os.linux.shared.symlink`](linux/shared.md#symlink) | create a symbolic link at linkpath pointing to target |
| `symlink_native` | `fun` | [`std.system.os.linux.shared.symlink`](linux/shared.md#symlink) | create a symbolic link at linkpath pointing to target |
| `read_link` | `fun` | [`std.system.os.linux.shared.read_link`](linux/shared.md#read_link) | read the target a symbolic link holds, as it was stored and not resolved |
| `read_link_native` | `fun` | [`std.system.os.linux.shared.read_link`](linux/shared.md#read_link) | read the target a symbolic link holds, as it was stored and not resolved |
| `make_dir` | `fun` | [`std.system.os.linux.shared.make_dir`](linux/shared.md#make_dir) | mkdirat: create a directory relative to a directory fd |
| `make_dir_native` | `fun` | [`std.system.os.linux.shared.make_dir`](linux/shared.md#make_dir) | mkdirat: create a directory relative to a directory fd |
| `directory_init` | `fun` | [`std.system.os.linux.shared.directory_init`](linux/shared.md#directory_init) | start enumerating a directory from its first entry, whatever the descriptor's position, so entries made since it was opened are listed too |
| `directory_next` | `fun` | [`std.system.os.linux.shared.directory_next`](linux/shared.md#directory_next) | read the next entry of a directory |
| `directory_refused_native` | `fun` | [`std.system.os.linux.shared.directory_refused_native`](linux/shared.md#directory_refused_native) | the name the last directory_next refused, of which this system has none, since its names are bytes |
| `directory_dnit` | `fun` | [`std.system.os.linux.shared.directory_dnit`](linux/shared.md#directory_dnit) | consumes the owner, including when native release reports failure |
| `access` | `fun` | [`std.system.os.linux.shared.access`](linux/shared.md#access) | faccessat: check file accessibility relative to a directory fd |
| `access_native` | `fun` | [`std.system.os.linux.shared.access`](linux/shared.md#access) | faccessat: check file accessibility relative to a directory fd |
| `seek` | `fun` | [`std.system.os.linux.shared.seek`](linux/shared.md#seek) | lseek: reposition read/write offset of a file descriptor |
| `lock_fd` | `fun` | [`std.system.os.linux.shared.lock_fd`](linux/shared.md#lock_fd) | flock: take or release an advisory whole-file lock on an open descriptor |
| `terminate` | `fun` | [`std.system.os.linux.shared.terminate`](linux/shared.md#terminate) | process |
| `abort` | `fun` | [`std.system.os.linux.shared.abort`](linux/shared.md#abort) | abort the process immediately with exit code 255 |
| `terminate_child` | `fun` | [`std.system.os.linux.shared.terminate_child`](linux/shared.md#terminate_child) | forcefully stop a spawned child without reaping it |
| `setpgid` | `fun` | [`std.system.os.linux.shared.setpgid`](linux/shared.md#setpgid) | setpgid: set (or join) the process group ID of a process |
| `getpgid` | `fun` | [`std.system.os.linux.shared.getpgid`](linux/shared.md#getpgid) | getpgid: read the process group ID of a process |
| `getsid` | `fun` | [`std.system.os.linux.shared.getsid`](linux/shared.md#getsid) | getsid: read the session ID of a process |
| `terminate_group` | `fun` | [`std.system.os.linux.shared.terminate_group`](linux/shared.md#terminate_group) | signal every process in a group without reaping any of them |
| `kill_group` | `fun` | [`std.system.os.linux.shared.kill_group`](linux/shared.md#kill_group) | forcefully stop every process in a group without reaping any of them |
| `release_group` | `fun` | [`std.system.os.linux.shared.release_group`](linux/shared.md#release_group) | let the processes of a group outlive the child that leads it |
| `probe_group` | `fun` | [`std.system.os.linux.shared.probe_group`](linux/shared.md#probe_group) | whether any process is left in a group, without signalling it |
| `process_watch` | `fun` | [`std.system.os.linux.shared.process_watch`](linux/shared.md#process_watch) | make the end of the child `pid` a readiness event on `queue`, so the queue's wait returns once the child ends |
| `process_unwatch` | `fun` | [`std.system.os.linux.shared.process_unwatch`](linux/shared.md#process_unwatch) | release a watch process_watch made, whether or not it fired |
| `spawn` | `fun` | [`std.system.os.linux.shared.spawn`](linux/shared.md#spawn) | create a child process running the given program |
| `spawn_grouped` | `fun` | [`std.system.os.linux.shared.spawn_grouped`](linux/shared.md#spawn_grouped) | create a child process running the given program, placed as the leader of its own new process group (see spawn_redirected_in_grouped) |
| `spawn_in` | `fun` | [`std.system.os.linux.shared.spawn_in`](linux/shared.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_redirected` | `fun` | [`std.system.os.linux.shared.spawn_redirected`](linux/shared.md#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors |
| `spawn_redirected_grouped` | `fun` | [`std.system.os.linux.shared.spawn_redirected_grouped`](linux/shared.md#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed as the leader of its own new process group (see spawn_redirected_in_grouped) |
| `spawn_redirected_in` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in`](linux/shared.md#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| `spawn_redirected_in_grouped` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in_grouped`](linux/shared.md#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new process group |
| `spawn_redirected_in_detached` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in_detached`](linux/shared.md#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new session with no controlling terminal |
| `spawn_redirected_in_foreground` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in_foreground`](linux/shared.md#spawn_redirected_in_foreground) | spawn a child as spawn_redirected_in_grouped does, with its group given the terminal this process's group has |
| `spawn_with` | `fun` | [`std.system.os.linux.shared.spawn_with`](linux/shared.md#spawn_with) | spawn a child with redirected streams, working directory, and explicit placement |
| `terminal_reclaim` | `fun` | [`std.system.os.linux.shared.terminal_reclaim`](linux/shared.md#terminal_reclaim) | take the terminal back from a group spawn_redirected_in_foreground gave it to, whether or not anything is left of the group |
| `spawn_native` | `fun` | [`std.system.os.linux.shared.spawn`](linux/shared.md#spawn) | the kernel takes paths and arguments as bytes, so the native-unit spawns are the spawns themselves |
| `spawn_in_native` | `fun` | [`std.system.os.linux.shared.spawn_in`](linux/shared.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_redirected_native` | `fun` | [`std.system.os.linux.shared.spawn_redirected`](linux/shared.md#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors |
| `spawn_redirected_in_native` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in`](linux/shared.md#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| `spawn_redirected_in_grouped_native` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in_grouped`](linux/shared.md#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new process group |
| `spawn_redirected_in_detached_native` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in_detached`](linux/shared.md#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new session with no controlling terminal |
| `spawn_redirected_in_foreground_native` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in_foreground`](linux/shared.md#spawn_redirected_in_foreground) | spawn a child as spawn_redirected_in_grouped does, with its group given the terminal this process's group has |
| `spawn_native_with` | `fun` | [`std.system.os.linux.shared.spawn_with`](linux/shared.md#spawn_with) | spawn a child with redirected streams, working directory, and explicit placement |
| `spawn_command_line` | `fun` | [`std.system.os.linux.shared.spawn_command_line`](linux/shared.md#spawn_command_line) | a program takes an argument array here and no command line, so this always fails |
| `spawn_command_line_with` | `fun` | [`std.system.os.linux.shared.spawn_command_line_with`](linux/shared.md#spawn_command_line_with) | a program takes an argument array here and no command line, so this always fails |
| `SYS_PPOLL` | `val` | [`std.system.os.linux.shared.SYS_PPOLL`](linux/shared.md#constants) | the ppoll syscall number differs between x86_64, riscv32 (time64), and generic arches |
| `SYS_WAITID` | `val` | [`std.system.os.linux.shared.SYS_WAITID`](linux/shared.md#constants) | syscall numbers are architecture-specific: x86_64 has its own table, while aarch64, riscv64 and riscv32 share the asm-generic/unistd one, with the few numbers they differ in gated below it |
| `SYS_FCNTL` | `val` | [`std.system.os.linux.shared.SYS_FCNTL`](linux/shared.md#constants) | syscall numbers are architecture-specific: x86_64 has its own table, while aarch64, riscv64 and riscv32 share the asm-generic/unistd one, with the few numbers they differ in gated below it |
| `P_PID` | `val` | [`std.system.os.linux.shared.P_PID`](linux/shared.md#constants) |  |
| `WEXITED` | `val` | [`std.system.os.linux.shared.WEXITED`](linux/shared.md#constants) |  |
| `WNOWAIT` | `val` | [`std.system.os.linux.shared.WNOWAIT`](linux/shared.md#constants) |  |
| `O_CLOEXEC` | `val` | [`std.system.os.linux.shared.O_CLOEXEC`](linux/shared.md#constants) | the close-on-exec flag of open, pipe2 and dup3, one value on every arch here |
| `F_DUPFD_CLOEXEC` | `val` | [`std.system.os.linux.shared.F_DUPFD_CLOEXEC`](linux/shared.md#constants) |  |
| `TIOCGWINSZ` | `val` | [`std.system.os.linux.shared.TIOCGWINSZ`](linux/shared.md#constants) |  |
| `TIOCSWINSZ` | `val` | [`std.system.os.linux.shared.TIOCSWINSZ`](linux/shared.md#constants) |  |
| `Winsize` | `rec` | [`std.system.os.linux.shared.Winsize`](linux/shared.md#winsize) | kernel struct winsize (8 bytes) |
| `PollFd` | `rec` | [`std.system.os.linux.shared.PollFd`](linux/shared.md#pollfd) | kernel struct pollfd (8 bytes) |
| `POLLIN` | `val` | [`std.system.os.linux.shared.POLLIN`](linux/shared.md#constants) |  |
| `POLLOUT` | `val` | [`std.system.os.linux.shared.POLLOUT`](linux/shared.md#constants) |  |
| `POLLERR` | `val` | [`std.system.os.linux.shared.POLLERR`](linux/shared.md#constants) |  |
| `POLLHUP` | `val` | [`std.system.os.linux.shared.POLLHUP`](linux/shared.md#constants) |  |
| `POLLNVAL` | `val` | [`std.system.os.linux.shared.POLLNVAL`](linux/shared.md#constants) |  |
| `getpid` | `fun` | [`std.system.os.linux.shared.getpid`](linux/shared.md#getpid) | return the current process ID |
| `running_under_user_emulation` | `fun` | [`std.system.os.linux.shared.running_under_user_emulation`](linux/shared.md#running_under_user_emulation) | detect a user-mode emulator such as qemu-user |
| `pipe` | `fun` | [`std.system.os.linux.shared.pipe`](linux/shared.md#pipe) | create a unidirectional pipe, both ends close-on-exec (see set_inheritable) unless an end takes a standard stream's number (see keep_stream) |
| `set_inheritable` | `fun` | [`std.system.os.linux.shared.set_inheritable`](linux/shared.md#set_inheritable) | choose whether a descriptor stays open across exec |
| `ignore_sigpipe` | `fun` | [`std.system.os.linux.shared.ignore_sigpipe`](linux/shared.md#ignore_sigpipe) | ignore SIGPIPE for this process |
| `SignalAction` | `rec` | [`std.system.os.linux.shared.SignalAction`](linux/shared.md#signalaction) | one signal's whole disposition, in the kernel's layout |
| `signal_install` | `fun` | [`std.system.os.linux.shared.signal_install`](linux/shared.md#signal_install) | set the process's disposition of a signal |
| `signal_restore` | `fun` | [`std.system.os.linux.shared.signal_restore`](linux/shared.md#signal_restore) | put back a disposition signal_install returned |
| `signal_ignored` | `fun` | [`std.system.os.linux.shared.signal_ignored`](linux/shared.md#signal_ignored) | whether the process ignores a signal, as one a parent started ignoring it does |
| `console_watch` | `fun` | [`std.system.os.linux.shared.console_watch`](linux/shared.md#console_watch) | linux has no console events |
| `console_unwatch` | `fun` | [`std.system.os.linux.shared.console_unwatch`](linux/shared.md#console_unwatch) | linux has no console events |
| `sleep` | `fun` | [`std.system.os.linux.shared.sleep`](linux/shared.md#sleep) | suspend execution for the given number of nanoseconds |
| `cpu_count` | `fun` | [`std.system.os.linux.shared.cpu_count`](linux/shared.md#cpu_count) | the number of CPUs available to this process |
| `cpu_extensions` | `fun` | [`std.system.os.linux.shared.cpu_extensions`](linux/shared.md#cpu_extensions) | whether the processor has each extension std can ask about |
| `cpu_features` | `fun` | [`std.system.os.linux.shared.cpu_features`](linux/shared.md#cpu_features) | the running processor's instruction-set extensions |
| `cpu_dit` | `fun` | [`std.system.os.linux.shared.cpu_dit`](linux/shared.md#cpu_dit) | whether the processor and kernel provide the data-independent-timing mode |
| `thread_affinity` | `fun` | [`std.system.os.linux.shared.thread_affinity`](linux/shared.md#thread_affinity) | read the calling thread's CPU affinity |
| `set_thread_affinity` | `fun` | [`std.system.os.linux.shared.set_thread_affinity`](linux/shared.md#set_thread_affinity) | pin the calling thread to the CPUs set in words |
| `thread_priority` | `fun` | [`std.system.os.linux.shared.thread_priority`](linux/shared.md#thread_priority) | the calling thread's priority level |
| `set_thread_priority` | `fun` | [`std.system.os.linux.shared.set_thread_priority`](linux/shared.md#set_thread_priority) | move the calling thread to a priority level by its nice |
| `getcwd` | `fun` | [`std.system.os.linux.shared.getcwd`](linux/shared.md#getcwd) | get the current working directory |
| `getcwd_native` | `fun` | [`std.system.os.linux.shared.getcwd`](linux/shared.md#getcwd) | get the current working directory |
| `executable_path` | `fun` | [`std.system.os.linux.shared.executable_path`](linux/shared.md#executable_path) | get the absolute path of the running executable |
| `executable_path_native` | `fun` | [`std.system.os.linux.shared.executable_path`](linux/shared.md#executable_path) | the path is bytes, so its native read is the read itself |
| `getenv` | `fun` | [`std.system.os.linux.shared.getenv`](linux/shared.md#getenv) | look up an environment variable by name |
| `environ` | `fun` | [`std.system.os.linux.shared.environ`](linux/shared.md#environ) | pointer to the environment captured by the runtime at program start (null-terminated array of "NAME=value" strings) |
| `getenv_native` | `fun` | [`std.system.os.linux.shared.getenv`](linux/shared.md#getenv) | the environment is the bytes the kernel passed, so its native reads are the reads themselves |
| `environ_native` | `fun` | [`std.system.os.linux.shared.environ`](linux/shared.md#environ) | pointer to the environment captured by the runtime at program start (null-terminated array of "NAME=value" strings) |
| `temp_dir` | `fun` | [`std.system.os.linux.shared.temp_dir`](linux/shared.md#temp_dir) | the directory designated for temporary files: $TMPDIR, else "/tmp" |
| `temp_dir_native` | `fun` | [`std.system.os.linux.shared.temp_dir`](linux/shared.md#temp_dir) | the directory designated for temporary files: $TMPDIR, else "/tmp" |
| `environment_name_compare` | `fun` | [`std.system.os.linux.shared.environment_name_compare`](linux/shared.md#environment_name_compare) | compare complete variable names, byte by byte |
| `environment_name_compare_native` | `fun` | [`std.system.os.linux.shared.environment_name_compare_native`](linux/shared.md#environment_name_compare_native) | environment_name_compare for names given by length, a name's bytes being its native units |
| `known_folder` | `fun` | [`std.system.os.linux.shared.known_folder`](linux/shared.md#known_folder) | this host registers no folders by id, so naming one always fails |
| `fork` | `fun` | [`std.system.os.linux.shared.fork`](linux/shared.md#fork) | create a new child process |
| `vfork` | `fun` | [`std.system.os.linux.shared.vfork`](linux/shared.md#vfork) | create child process sharing memory with parent |
| `exec` | `fun` | [`std.system.os.linux.shared.exec`](linux/shared.md#exec) | execve: replace the current process image with a new program |
| `wait` | `fun` | [`std.system.os.linux.shared.wait`](linux/shared.md#wait) | failures and no-event results leave the caller's status unchanged |
| `wait_pid` | `fun` | [`std.system.os.linux.shared.wait_pid`](linux/shared.md#wait_pid) | wait for a child state, as wait does with no resource usage |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](shared.md#memorylimit) | the locked-memory limit in bytes |
| `MemoryStatus` | `rec` | [`std.system.os.shared.MemoryStatus`](shared.md#memorystatus) | how much memory a process may use, in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](shared.md#constants) | a limit with no bound |
| `open_file_limit` | `fun` | [`std.system.os.linux.shared.open_file_limit`](linux/shared.md#open_file_limit) | read this process's open-file limit |
| `set_open_file_limit` | `fun` | [`std.system.os.linux.shared.set_open_file_limit`](linux/shared.md#set_open_file_limit) | set this process's open-file limit |
| `locked_memory_limit` | `fun` | [`std.system.os.linux.shared.locked_memory_limit`](linux/shared.md#locked_memory_limit) | read this process's locked-memory limit in bytes |
| `memory_status` | `fun` | [`std.system.os.linux.memory.memory_status`](linux/memory.md#memory_status) | read how much memory this process may use |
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
| `AF_INET` | `val` | [`std.system.os.linux.shared.AF_INET`](linux/shared.md#constants) | sockets |
| `AF_INET6` | `val` | [`std.system.os.linux.shared.AF_INET6`](linux/shared.md#constants) |  |
| `SOCK_STREAM` | `val` | [`std.system.os.linux.shared.SOCK_STREAM`](linux/shared.md#constants) |  |
| `SOCK_DGRAM` | `val` | [`std.system.os.linux.shared.SOCK_DGRAM`](linux/shared.md#constants) |  |
| `SOCK_NONBLOCK` | `val` | [`std.system.os.linux.shared.SOCK_NONBLOCK`](linux/shared.md#constants) |  |
| `SOCK_CLOEXEC` | `val` | [`std.system.os.linux.shared.SOCK_CLOEXEC`](linux/shared.md#constants) |  |
| `SOL_SOCKET` | `val` | [`std.system.os.linux.shared.SOL_SOCKET`](linux/shared.md#constants) |  |
| `SO_UNSUPPORTED` | `val` | [`std.system.os.linux.shared.SO_UNSUPPORTED`](linux/shared.md#constants) |  |
| `SO_REUSEADDR` | `val` | [`std.system.os.linux.shared.SO_REUSEADDR`](linux/shared.md#constants) |  |
| `SO_REUSEPORT` | `val` | [`std.system.os.linux.shared.SO_REUSEPORT`](linux/shared.md#constants) |  |
| `SO_EXCLUSIVEADDRUSE` | `val` | [`std.system.os.linux.shared.SO_EXCLUSIVEADDRUSE`](linux/shared.md#constants) |  |
| `SO_KEEPALIVE` | `val` | [`std.system.os.linux.shared.SO_KEEPALIVE`](linux/shared.md#constants) |  |
| `SO_SNDBUF` | `val` | [`std.system.os.linux.shared.SO_SNDBUF`](linux/shared.md#constants) |  |
| `SO_RCVBUF` | `val` | [`std.system.os.linux.shared.SO_RCVBUF`](linux/shared.md#constants) |  |
| `SO_LINGER` | `val` | [`std.system.os.linux.shared.SO_LINGER`](linux/shared.md#constants) |  |
| `SO_RCVTIMEO` | `val` | [`std.system.os.linux.shared.SO_RCVTIMEO`](linux/shared.md#constants) | riscv32 takes the 64-bit timeval sock_set_rcvtimeo writes only as SO_RCVTIMEO_NEW |
| `IPPROTO_IP` | `val` | [`std.system.os.linux.shared.IPPROTO_IP`](linux/shared.md#constants) |  |
| `IPPROTO_TCP` | `val` | [`std.system.os.linux.shared.IPPROTO_TCP`](linux/shared.md#constants) |  |
| `IPPROTO_IPV6` | `val` | [`std.system.os.linux.shared.IPPROTO_IPV6`](linux/shared.md#constants) |  |
| `IP_TOS` | `val` | [`std.system.os.linux.shared.IP_TOS`](linux/shared.md#constants) |  |
| `IPV6_V6ONLY` | `val` | [`std.system.os.linux.shared.IPV6_V6ONLY`](linux/shared.md#constants) |  |
| `IPV6_TCLASS` | `val` | [`std.system.os.linux.shared.IPV6_TCLASS`](linux/shared.md#constants) |  |
| `TCP_NODELAY` | `val` | [`std.system.os.linux.shared.TCP_NODELAY`](linux/shared.md#constants) |  |
| `TCP_KEEPIDLE` | `val` | [`std.system.os.linux.shared.TCP_KEEPIDLE`](linux/shared.md#constants) |  |
| `TCP_KEEPINTVL` | `val` | [`std.system.os.linux.shared.TCP_KEEPINTVL`](linux/shared.md#constants) |  |
| `TCP_KEEPCNT` | `val` | [`std.system.os.linux.shared.TCP_KEEPCNT`](linux/shared.md#constants) |  |
| `TCP_FASTOPEN` | `val` | [`std.system.os.linux.shared.TCP_FASTOPEN`](linux/shared.md#constants) |  |
| `SHUT_RD` | `val` | [`std.system.os.linux.shared.SHUT_RD`](linux/shared.md#constants) |  |
| `SHUT_WR` | `val` | [`std.system.os.linux.shared.SHUT_WR`](linux/shared.md#constants) |  |
| `SHUT_RDWR` | `val` | [`std.system.os.linux.shared.SHUT_RDWR`](linux/shared.md#constants) |  |
| `SOCKADDR_IN_SIZE` | `val` | [`std.system.os.linux.shared.SOCKADDR_IN_SIZE`](linux/shared.md#constants) |  |
| `SOCKADDR_IN6_SIZE` | `val` | [`std.system.os.linux.shared.SOCKADDR_IN6_SIZE`](linux/shared.md#constants) |  |
| `SOCKADDR_STORAGE_SIZE` | `val` | [`std.system.os.linux.shared.SOCKADDR_STORAGE_SIZE`](linux/shared.md#constants) |  |
| `sock_send` | `fun` | [`std.system.os.linux.shared.sock_send`](linux/shared.md#sock_send) | send data on a connected socket, without SIGPIPE |
| `sock_send_file` | `fun` | [`std.system.os.linux.shared.sock_send_file`](linux/shared.md#sock_send_file) | send part of a file on a connected socket, without SIGPIPE and without reading or moving the file's own offset |
| `sock_recv` | `fun` | [`std.system.os.linux.shared.sock_recv`](linux/shared.md#sock_recv) | receive data from a connected socket |
| `IoVector` | `rec` | [`std.system.os.shared.IoVector`](shared.md#iovector) | one buffer of a gather write, laid out as struct iovec on linux and darwin and as wasi's ciovec |
| `sock_write_vector` | `fun` | [`std.system.os.linux.shared.sock_write_vector`](linux/shared.md#sock_write_vector) | write several buffers to a socket in one call, without SIGPIPE |
| `sock_send_message` | `fun` | [`std.system.os.linux.shared.sock_send_message`](linux/shared.md#sock_send_message) | send buffers with an optional address and control records, without SIGPIPE |
| `sock_receive_message` | `fun` | [`std.system.os.linux.shared.sock_receive_message`](linux/shared.md#sock_receive_message) | receive into buffers along with the sender's address and control records |
| `MessageHeader` | `rec` | [`std.system.os.linux.shared.MessageHeader`](linux/shared.md#messageheader) | one message of a batch, the native msghdr |
| `Message` | `rec` | [`std.system.os.linux.shared.Message`](linux/shared.md#message) | a message and what became of it, the native mmsghdr |
| `sock_send_messages` | `fun` | [`std.system.os.linux.shared.sock_send_messages`](linux/shared.md#sock_send_messages) | send messages in order with one call, without SIGPIPE |
| `sock_receive_messages` | `fun` | [`std.system.os.linux.shared.sock_receive_messages`](linux/shared.md#sock_receive_messages) | receive messages with one call, as many as are queued on a nonblocking socket |
| `MSG_CTRUNC` | `val` | [`std.system.os.linux.shared.MSG_CTRUNC`](linux/shared.md#constants) |  |
| `MSG_CMSG_CLOEXEC` | `val` | [`std.system.os.linux.shared.MSG_CMSG_CLOEXEC`](linux/shared.md#constants) |  |
| `SCM_RIGHTS` | `val` | [`std.system.os.linux.shared.SCM_RIGHTS`](linux/shared.md#constants) |  |
| `SCM_CREDENTIALS` | `val` | [`std.system.os.linux.shared.SCM_CREDENTIALS`](linux/shared.md#constants) |  |
| `SCM_PIDFD` | `val` | [`std.system.os.linux.shared.SCM_PIDFD`](linux/shared.md#constants) |  |
| `SCM_MAX_FD` | `val` | [`std.system.os.linux.shared.SCM_MAX_FD`](linux/shared.md#constants) | net/scm.h SCM_MAX_FD: sendmsg refuses a larger descriptor set, and a stream receive returns at most one set (unix_stream_read_generic stops after the record that carries it) |
| `LOCAL_CONTROL_CAPACITY` | `val` | [`std.system.os.linux.shared.LOCAL_CONTROL_CAPACITY`](linux/shared.md#constants) | CMSG_SPACE(253 descriptors) + CMSG_SPACE(ucred) + CMSG_SPACE(pidfd): the largest descriptor set together with the fixed-size records SO_PASSCRED and SO_PASSPIDFD prepend to it |
| `sock_recv_close_rights` | `fun` | [`std.system.os.linux.shared.sock_recv_close_rights`](linux/shared.md#sock_recv_close_rights) | receives bytes and closes every descriptor the kernel installed for them |
| `local_stream_recv` | `fun` | [`std.system.os.linux.shared.local_stream_recv`](linux/shared.md#local_stream_recv) | byte reception for local streams: rights a peer attaches are observed and closed |
| `local_stream_send_rights` | `fun` | [`std.system.os.linux.shared.local_stream_send_rights`](linux/shared.md#local_stream_send_rights) | send bytes together with borrowed descriptor rights over a local stream |
| `sock_recv_rights` | `fun` | [`std.system.os.linux.shared.sock_recv_rights`](linux/shared.md#sock_recv_rights) | receive bytes and SCM_RIGHTS descriptors into caller storage with MSG_CMSG_CLOEXEC |
| `local_stream_recv_rights` | `fun` | [`std.system.os.linux.shared.local_stream_recv_rights`](linux/shared.md#local_stream_recv_rights) | receive bytes and SCM_RIGHTS descriptors on a local stream with bounded control storage |
| `sock_set_nonblocking` | `fun` | [`std.system.os.linux.shared.sock_set_nonblocking`](linux/shared.md#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| `sock_connect_begin` | `fun` | [`std.system.os.linux.shared.sock_connect_begin`](linux/shared.md#sock_connect_begin) | start a connect on a nonblocking socket |
| `sock_connect_poll` | `fun` | [`std.system.os.linux.shared.sock_connect_poll`](linux/shared.md#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| `CONNECT_PENDING` | `val` | [`std.system.os.linux.shared.CONNECT_PENDING`](linux/shared.md#constants) | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `sock_close` | `fun` | [`std.system.os.linux.shared.sock_close`](linux/shared.md#sock_close) | close a socket file descriptor |
| `sock_create` | `fun` | [`std.system.os.linux.shared.sock_create`](linux/shared.md#sock_create) | create a socket file descriptor |
| `sock_create_flags` | `fun` | [`std.system.os.linux.shared.sock_create_flags`](linux/shared.md#sock_create_flags) | create a socket file descriptor with its blocking and inheritance chosen |
| `sock_bind` | `fun` | [`std.system.os.linux.shared.sock_bind`](linux/shared.md#sock_bind) | bind a socket to an address |
| `sock_listen` | `fun` | [`std.system.os.linux.shared.sock_listen`](linux/shared.md#sock_listen) | mark a socket as a passive listener |
| `sock_accept` | `fun` | [`std.system.os.linux.shared.sock_accept`](linux/shared.md#sock_accept) | accept a connection on a listening socket |
| `sock_accept_flags` | `fun` | [`std.system.os.linux.shared.sock_accept_flags`](linux/shared.md#sock_accept_flags) | accept a connection with the accepted socket's blocking and inheritance chosen |
| `sock_connect` | `fun` | [`std.system.os.linux.shared.sock_connect`](linux/shared.md#sock_connect) | connect a socket to a remote address |
| `sock_sendto` | `fun` | [`std.system.os.linux.shared.sock_sendto`](linux/shared.md#sock_sendto) | send data to a specific address, without SIGPIPE |
| `sock_recvfrom` | `fun` | [`std.system.os.linux.shared.sock_recvfrom`](linux/shared.md#sock_recvfrom) | receive data and source address |
| `sock_peek_readable` | `fun` | [`std.system.os.linux.shared.sock_peek_readable`](linux/shared.md#sock_peek_readable) | peek at a stream socket without consuming or blocking |
| `sock_shutdown` | `fun` | [`std.system.os.linux.shared.sock_shutdown`](linux/shared.md#sock_shutdown) | shut down part or all of a socket connection |
| `sock_setopt` | `fun` | [`std.system.os.linux.shared.sock_setopt`](linux/shared.md#sock_setopt) | set a socket option |
| `sock_getopt` | `fun` | [`std.system.os.linux.shared.sock_getopt`](linux/shared.md#sock_getopt) | read a socket option |
| `sock_unacknowledged` | `fun` | [`std.system.os.linux.shared.sock_unacknowledged`](linux/shared.md#sock_unacknowledged) | how many of the bytes a TCP socket has taken its peer has yet to acknowledge, whether they have been sent or not |
| `sock_local_addr` | `fun` | [`std.system.os.linux.shared.sock_local_addr`](linux/shared.md#sock_local_addr) | the address a socket is bound to |
| `sock_remote_addr` | `fun` | [`std.system.os.linux.shared.sock_remote_addr`](linux/shared.md#sock_remote_addr) | the address of a connected socket's peer |
| `sock_inheritable` | `fun` | [`std.system.os.linux.shared.sock_inheritable`](linux/shared.md#sock_inheritable) | whether a socket stays open across exec |
| `IoCompletion` | `rec` | [`std.system.os.shared.IoCompletion`](shared.md#iocompletion) | one completion a poll collected |
| `IO_EVENT_READ` | `val` | [`std.system.os.shared.IO_EVENT_READ`](shared.md#constants) | what a completion reports, as bits |
| `IO_EVENT_WRITE` | `val` | [`std.system.os.shared.IO_EVENT_WRITE`](shared.md#constants) |  |
| `IO_EVENT_ERROR` | `val` | [`std.system.os.shared.IO_EVENT_ERROR`](shared.md#constants) |  |
| `IO_EVENT_HANGUP` | `val` | [`std.system.os.shared.IO_EVENT_HANGUP`](shared.md#constants) |  |
| `IO_EVENT_WAKE` | `val` | [`std.system.os.shared.IO_EVENT_WAKE`](shared.md#constants) |  |
| `io_queue_create` | `fun` | [`std.system.os.linux.shared.io_queue_create`](linux/shared.md#io_queue_create) | open a completion queue: an epoll instance with a wake eventfd watched under context 0 |
| `io_queue_wait` | `fun` | [`std.system.os.linux.shared.io_queue_wait`](linux/shared.md#io_queue_wait) | wait for one completion and discard it |
| `io_queue_watch` | `fun` | [`std.system.os.linux.shared.io_queue_watch`](linux/shared.md#io_queue_watch) | registers a resource that has no registration on the queue yet, for one readiness event |
| `io_queue_rearm` | `fun` | [`std.system.os.linux.shared.io_queue_rearm`](linux/shared.md#io_queue_rearm) | arms again a registration the caller made with io_queue_watch |
| `duplicate_to` | `fun` | [`std.system.os.linux.shared.duplicate_to`](linux/shared.md#duplicate_to) | makes the descriptor to name what from names, closing whatever to named before, in one step |
| `io_queue_unwatch` | `fun` | [`std.system.os.linux.shared.io_queue_unwatch`](linux/shared.md#io_queue_unwatch) | remove a resource's registration from the queue |
| `io_queue_poll` | `fun` | [`std.system.os.linux.shared.io_queue_poll`](linux/shared.md#io_queue_poll) | collect ready completions, waiting up to timeout_ms |
| `io_queue_wake` | `fun` | [`std.system.os.linux.shared.io_queue_wake`](linux/shared.md#io_queue_wake) | wake a thread waiting on the queue |
| `io_queue_close` | `fun` | [`std.system.os.linux.shared.io_queue_close`](linux/shared.md#io_queue_close) | close a queue's descriptors and mark it closed |
| `WatchPort` | `rec` | [`std.system.os.linux.shared.WatchPort`](linux/shared.md#watchport) | a watcher: one inotify instance and the slots watching through it, held by its caller at a fixed address from watch_open to watch_close |
| `WatchSlot` | `rec` | [`std.system.os.linux.shared.WatchSlot`](linux/shared.md#watchslot) | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| `watch_open` | `fun` | [`std.system.os.linux.shared.watch_open`](linux/shared.md#watch_open) | open a watcher with no watches |
| `watch_close` | `fun` | [`std.system.os.linux.shared.watch_close`](linux/shared.md#watch_close) | close a watcher, ending every watch added to it |
| `watch_waitable` | `fun` | [`std.system.os.linux.shared.watch_waitable`](linux/shared.md#watch_waitable) | what a wait can watch beside others: readable once a notice can be read |
| `watch_attend` | `fun` | [`std.system.os.linux.shared.watch_attend`](linux/shared.md#watch_attend) | have queue's wait return once the watcher has a notice to read |
| `watch_leave` | `fun` | [`std.system.os.linux.shared.watch_leave`](linux/shared.md#watch_leave) | take the watcher off a queue watch_attend put it on |
| `watch_add` | `fun` | [`std.system.os.linux.shared.watch_add`](linux/shared.md#watch_add) | watch what path names against dirfd, as kind says |
| `watch_add_native` | `fun` | [`std.system.os.linux.shared.watch_add`](linux/shared.md#watch_add) | watch what path names against dirfd, as kind says |
| `watch_drop` | `fun` | [`std.system.os.linux.shared.watch_drop`](linux/shared.md#watch_drop) | end a watch, whose slot its caller may then release |
| `watch_read` | `fun` | [`std.system.os.linux.shared.watch_read`](linux/shared.md#watch_read) | read the notices waiting, without waiting for one |
| `sock_set_rcvtimeo` | `fun` | [`std.system.os.linux.shared.sock_set_rcvtimeo`](linux/shared.md#sock_set_rcvtimeo) | set the receive timeout on a socket |
| `sock_wait_readable` | `fun` | [`std.system.os.linux.shared.sock_wait_readable`](linux/shared.md#sock_wait_readable) | wait until a receive on a socket would not block, or the time passes |
| `DNS_HOSTS_PATH` | `val` | [`std.system.os.linux.shared.DNS_HOSTS_PATH`](linux/shared.md#constants) | dns |
| `random_fill` | `fun` | [`std.system.os.linux.shared.random_fill`](linux/shared.md#random_fill) | random |
| `thread_spawn` | `fun` | [`std.system.os.linux.thread.thread_spawn`](linux/thread.md#thread_spawn) | threads |
| `thread_join` | `fun` | [`std.system.os.linux.thread.thread_join`](linux/thread.md#thread_join) | wait for a thread thread_spawn made to end and its stack to be released |
| `thread_detach` | `fun` | [`std.system.os.linux.thread.thread_detach`](linux/thread.md#thread_detach) | give up joining a thread thread_spawn made |
| `thread_current_id` | `fun` | [`std.system.os.linux.shared.thread_current_id`](linux/shared.md#thread_current_id) | the calling thread's kernel thread id |
| `thread_current_name` | `fun` | [`std.system.os.linux.shared.thread_current_name`](linux/shared.md#thread_current_name) | read the calling thread's native diagnostic name |
| `thread_wait` | `fun` | [`std.system.os.linux.shared.thread_wait`](linux/shared.md#thread_wait) | block until the value at addr changes from expected |
| `thread_wait_until` | `fun` | [`std.system.os.linux.shared.thread_wait_until`](linux/shared.md#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| `thread_wake` | `fun` | [`std.system.os.linux.shared.thread_wake`](linux/shared.md#thread_wake) | wake one thread blocked on a futex wait at addr |
| `thread_wake_all` | `fun` | [`std.system.os.linux.shared.thread_wake_all`](linux/shared.md#thread_wake_all) | wake every thread blocked on a futex wait at addr |
| `thread_block` | `fun` | [`std.system.os.linux.thread.thread_block`](linux/thread.md#thread_block) | the calling thread's block, found from the thread pointer without a system call |
| `thread_block_enter` | `fun` | [`std.system.os.linux.thread.thread_block_enter`](linux/thread.md#thread_block_enter) | install block as the calling thread's, through its thread pointer |
| `thread_exit_arm` | `fun` | [`std.system.os.linux.thread.thread_exit_arm`](linux/thread.md#thread_exit_arm) | run f(arg) when the calling thread ends, for a thread std did not create |
| `stack_bounds` | `fun` | [`std.system.os.linux.thread.stack_bounds`](linux/thread.md#stack_bounds) | the calling thread's stack bounds, read without a system call |
| `clock_gettime` | `fun` | [`std.system.os.linux.shared.clock_gettime`](linux/shared.md#clock_gettime) | time |
| `error_kind` | `fun` | [`std.system.os.errors.error_kind`](errors.md#error_kind) | errno |
| `error_message` | `fun` | [`std.system.os.linux.shared.error_message`](linux/shared.md#error_message) | return a human-readable message for a negated errno code |

