[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [darwin](README.md) / **aarch64**

# std.system.os.darwin.aarch64

aarch64-specific darwin OS primitives

provides pipe.
everything else is in shared.mach.

Source: [`src/system/os/darwin/aarch64.mach`](../../../../../src/system/os/darwin/aarch64.mach)

| Functions | |
| :--- | :--- |
| [`pipe`](#pipe) | create a unidirectional pipe |

---

## Functions

### pipe

```mach
pub fun pipe(fds: *i32) i64
```

create a unidirectional pipe

this was hand-written asm for one reason: the raw XNU pipe trap returns the
two descriptors in x0/x1 and signals failure through the carry flag, and the
syscall DSL captures neither. libSystem's pipe(2) is an ordinary C function
that writes both descriptors through the caller's array and reports failure
as -1, so the arch-specific asm has nothing left to do and the wrapper is now
identical on both darwin architectures - it lives here only because `pipe` is
part of the per-arch module's published surface.

| Parameter | |
| :--- | :--- |
| `fds` | pointer to two i32s; fds[0] = read end, fds[1] = write end |
| **returns** | 0 on success, or negative errno |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `stat_t` | `rec` | [`std.system.os.darwin.shared.stat_t`](shared.md#stat_t) | kernel ABI types |
| `timespec` | `rec` | [`std.system.os.darwin.shared.timespec`](shared.md#timespec) | time specification with seconds and nanoseconds |
| `DirectoryCursor` | `rec` | [`std.system.os.darwin.shared.DirectoryCursor`](shared.md#directorycursor) | an open directory enumeration, which directory_init fills in place |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](../shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](../shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `separator` | `val` | [`std.system.os.darwin.shared.separator`](shared.md#constants) | path |
| `STDIN_FD` | `val` | [`std.system.os.darwin.shared.STDIN_FD`](shared.md#constants) | constants |
| `STDOUT_FD` | `val` | [`std.system.os.darwin.shared.STDOUT_FD`](shared.md#constants) |  |
| `STDERR_FD` | `val` | [`std.system.os.darwin.shared.STDERR_FD`](shared.md#constants) |  |
| `O_RDONLY` | `val` | [`std.system.os.darwin.shared.O_RDONLY`](shared.md#constants) |  |
| `O_WRONLY` | `val` | [`std.system.os.darwin.shared.O_WRONLY`](shared.md#constants) |  |
| `O_RDWR` | `val` | [`std.system.os.darwin.shared.O_RDWR`](shared.md#constants) |  |
| `O_CREAT` | `val` | [`std.system.os.darwin.shared.O_CREAT`](shared.md#constants) |  |
| `O_EXCL` | `val` | [`std.system.os.darwin.shared.O_EXCL`](shared.md#constants) |  |
| `O_TRUNC` | `val` | [`std.system.os.darwin.shared.O_TRUNC`](shared.md#constants) |  |
| `O_APPEND` | `val` | [`std.system.os.darwin.shared.O_APPEND`](shared.md#constants) |  |
| `O_NONBLOCK` | `val` | [`std.system.os.darwin.shared.O_NONBLOCK`](shared.md#constants) |  |
| `O_DIRECTORY` | `val` | [`std.system.os.darwin.shared.O_DIRECTORY`](shared.md#constants) |  |
| `O_NOFOLLOW` | `val` | [`std.system.os.darwin.shared.O_NOFOLLOW`](shared.md#constants) |  |
| `AT_FDCWD` | `val` | [`std.system.os.darwin.shared.AT_FDCWD`](shared.md#constants) |  |
| `AT_SYMLINK_NOFOLLOW` | `val` | [`std.system.os.darwin.shared.AT_SYMLINK_NOFOLLOW`](shared.md#constants) |  |
| `AT_REMOVEDIR` | `val` | [`std.system.os.darwin.shared.AT_REMOVEDIR`](shared.md#constants) |  |
| `LOCK_SH` | `val` | [`std.system.os.darwin.shared.LOCK_SH`](shared.md#constants) | advisory file-lock operations |
| `LOCK_EX` | `val` | [`std.system.os.darwin.shared.LOCK_EX`](shared.md#constants) |  |
| `LOCK_NB` | `val` | [`std.system.os.darwin.shared.LOCK_NB`](shared.md#constants) |  |
| `LOCK_UN` | `val` | [`std.system.os.darwin.shared.LOCK_UN`](shared.md#constants) |  |
| `S_IFMT` | `val` | [`std.system.os.darwin.shared.S_IFMT`](shared.md#constants) |  |
| `S_IFDIR` | `val` | [`std.system.os.darwin.shared.S_IFDIR`](shared.md#constants) |  |
| `S_IFREG` | `val` | [`std.system.os.darwin.shared.S_IFREG`](shared.md#constants) |  |
| `S_IFLNK` | `val` | [`std.system.os.darwin.shared.S_IFLNK`](shared.md#constants) |  |
| `WNOHANG` | `val` | [`std.system.os.darwin.shared.WNOHANG`](shared.md#constants) |  |
| `WUNTRACED` | `val` | [`std.system.os.darwin.shared.WUNTRACED`](shared.md#constants) |  |
| `WCONTINUED` | `val` | [`std.system.os.darwin.shared.WCONTINUED`](shared.md#constants) |  |
| `CLOCK_REALTIME` | `val` | [`std.system.os.darwin.shared.CLOCK_REALTIME`](shared.md#constants) |  |
| `CLOCK_MONOTONIC` | `val` | [`std.system.os.darwin.shared.CLOCK_MONOTONIC`](shared.md#constants) |  |
| `EPERM` | `val` | [`std.system.os.darwin.shared.EPERM`](shared.md#constants) |  |
| `ENOENT` | `val` | [`std.system.os.darwin.shared.ENOENT`](shared.md#constants) |  |
| `ESRCH` | `val` | [`std.system.os.darwin.shared.ESRCH`](shared.md#constants) |  |
| `EINTR` | `val` | [`std.system.os.darwin.shared.EINTR`](shared.md#constants) |  |
| `EIO` | `val` | [`std.system.os.darwin.shared.EIO`](shared.md#constants) |  |
| `ENXIO` | `val` | [`std.system.os.darwin.shared.ENXIO`](shared.md#constants) |  |
| `E2BIG` | `val` | [`std.system.os.darwin.shared.E2BIG`](shared.md#constants) |  |
| `EBADF` | `val` | [`std.system.os.darwin.shared.EBADF`](shared.md#constants) |  |
| `ECHILD` | `val` | [`std.system.os.darwin.shared.ECHILD`](shared.md#constants) |  |
| `EAGAIN` | `val` | [`std.system.os.darwin.shared.EAGAIN`](shared.md#constants) |  |
| `ENOMEM` | `val` | [`std.system.os.darwin.shared.ENOMEM`](shared.md#constants) |  |
| `EACCES` | `val` | [`std.system.os.darwin.shared.EACCES`](shared.md#constants) |  |
| `EFAULT` | `val` | [`std.system.os.darwin.shared.EFAULT`](shared.md#constants) |  |
| `EBUSY` | `val` | [`std.system.os.darwin.shared.EBUSY`](shared.md#constants) |  |
| `EEXIST` | `val` | [`std.system.os.darwin.shared.EEXIST`](shared.md#constants) |  |
| `ENODEV` | `val` | [`std.system.os.darwin.shared.ENODEV`](shared.md#constants) |  |
| `ENOTDIR` | `val` | [`std.system.os.darwin.shared.ENOTDIR`](shared.md#constants) |  |
| `EISDIR` | `val` | [`std.system.os.darwin.shared.EISDIR`](shared.md#constants) |  |
| `EINVAL` | `val` | [`std.system.os.darwin.shared.EINVAL`](shared.md#constants) |  |
| `ENFILE` | `val` | [`std.system.os.darwin.shared.ENFILE`](shared.md#constants) |  |
| `EMFILE` | `val` | [`std.system.os.darwin.shared.EMFILE`](shared.md#constants) |  |
| `ETXTBSY` | `val` | [`std.system.os.darwin.shared.ETXTBSY`](shared.md#constants) |  |
| `ENOSPC` | `val` | [`std.system.os.darwin.shared.ENOSPC`](shared.md#constants) |  |
| `EROFS` | `val` | [`std.system.os.darwin.shared.EROFS`](shared.md#constants) |  |
| `EPIPE` | `val` | [`std.system.os.darwin.shared.EPIPE`](shared.md#constants) |  |
| `ELOOP` | `val` | [`std.system.os.darwin.shared.ELOOP`](shared.md#constants) |  |
| `ENAMETOOLONG` | `val` | [`std.system.os.darwin.shared.ENAMETOOLONG`](shared.md#constants) |  |
| `ERANGE` | `val` | [`std.system.os.darwin.shared.ERANGE`](shared.md#constants) |  |
| `ENOTEMPTY` | `val` | [`std.system.os.darwin.shared.ENOTEMPTY`](shared.md#constants) |  |
| `ENOTSUP` | `val` | [`std.system.os.darwin.shared.ENOTSUP`](shared.md#constants) |  |
| `EINTR_MAX_RETRIES` | `val` | [`std.system.os.darwin.shared.EINTR_MAX_RETRIES`](shared.md#constants) |  |
| `terminate` | `fun` | [`std.system.os.darwin.shared.terminate`](shared.md#terminate) | process |
| `abort` | `fun` | [`std.system.os.darwin.shared.abort`](shared.md#abort) | abort the process immediately with exit code 255 |
| `terminate_child` | `fun` | [`std.system.os.darwin.shared.terminate_child`](shared.md#terminate_child) | forcefully stop a spawned child without reaping it |
| `setpgid` | `fun` | [`std.system.os.darwin.shared.setpgid`](shared.md#setpgid) | setpgid: set (or join) the process group ID of a process |
| `getpgid` | `fun` | [`std.system.os.darwin.shared.getpgid`](shared.md#getpgid) | getpgid: read the process group ID of a process |
| `getsid` | `fun` | [`std.system.os.darwin.shared.getsid`](shared.md#getsid) | getsid: read the session ID of a process |
| `terminate_group` | `fun` | [`std.system.os.darwin.shared.terminate_group`](shared.md#terminate_group) | signal every process in a group without reaping any of them |
| `kill_group` | `fun` | [`std.system.os.darwin.shared.kill_group`](shared.md#kill_group) | forcefully stop every process in a group without reaping any of them |
| `probe_group` | `fun` | [`std.system.os.darwin.shared.probe_group`](shared.md#probe_group) | whether any process is left in a group, without signalling it |
| `process_watch` | `fun` | [`std.system.os.darwin.shared.process_watch`](shared.md#process_watch) | make the end of the child `pid` a readiness event on `queue`, so the queue's wait returns once the child ends: a one-shot EVFILT_PROC NOTE_EXIT filter |
| `process_unwatch` | `fun` | [`std.system.os.darwin.shared.process_unwatch`](shared.md#process_unwatch) | release a watch process_watch made, whether or not it fired |
| `spawn` | `fun` | [`std.system.os.darwin.shared.spawn`](shared.md#spawn) | create a child process running the given program |
| `spawn_grouped` | `fun` | [`std.system.os.darwin.shared.spawn_grouped`](shared.md#spawn_grouped) | create a child process running the given program, placed as the leader of its own new process group (see spawn_redirected_in_grouped) |
| `spawn_in` | `fun` | [`std.system.os.darwin.shared.spawn_in`](shared.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_redirected` | `fun` | [`std.system.os.darwin.shared.spawn_redirected`](shared.md#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors |
| `spawn_redirected_grouped` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_grouped`](shared.md#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed as the leader of its own new process group (see spawn_redirected_in_grouped) |
| `spawn_redirected_in` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in`](shared.md#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| `spawn_redirected_in_grouped` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in_grouped`](shared.md#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new process group |
| `spawn_redirected_in_detached` | `fun` | [`std.system.os.darwin.shared.spawn_redirected_in_detached`](shared.md#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new session with no controlling terminal |
| `getpid` | `fun` | [`std.system.os.darwin.shared.getpid`](shared.md#getpid) | return the current process ID |
| `ignore_sigpipe` | `fun` | [`std.system.os.darwin.shared.ignore_sigpipe`](shared.md#ignore_sigpipe) | ignore SIGPIPE for this process |
| `sleep` | `fun` | [`std.system.os.darwin.shared.sleep`](shared.md#sleep) | suspend execution for the given number of nanoseconds |
| `cpu_count` | `fun` | [`std.system.os.darwin.shared.cpu_count`](shared.md#cpu_count) | the currently active processor count reads hw.activecpu, with a minimum of one if the query fails |
| `cpu_features` | `fun` | [`std.system.os.darwin.shared.cpu_features`](shared.md#cpu_features) | the running processor's instruction-set extensions |
| `cpu_dit` | `fun` | [`std.system.os.darwin.shared.cpu_dit`](shared.md#cpu_dit) | whether the processor provides the data-independent-timing mode |
| `thread_affinity` | `fun` | [`std.system.os.darwin.shared.thread_affinity`](shared.md#thread_affinity) | darwin has no hard CPU affinity: THREAD_AFFINITY_POLICY is a scheduling hint over tags, not a CPU set, so neither affinity primitive is offered |
| `set_thread_affinity` | `fun` | [`std.system.os.darwin.shared.set_thread_affinity`](shared.md#set_thread_affinity) | darwin has no hard CPU affinity, so a thread cannot be pinned |
| `thread_priority` | `fun` | [`std.system.os.darwin.shared.thread_priority`](shared.md#thread_priority) | the calling thread's priority level |
| `set_thread_priority` | `fun` | [`std.system.os.darwin.shared.set_thread_priority`](shared.md#set_thread_priority) | move the calling thread to a priority level by its qos class |
| `getcwd` | `fun` | [`std.system.os.darwin.shared.getcwd`](shared.md#getcwd) | get the current working directory, through getcwd(3), which honours `size` and reports a path that does not fit as ERANGE |
| `getenv` | `fun` | [`std.system.os.darwin.shared.getenv`](shared.md#getenv) | look up an environment variable by name |
| `executable_path` | `fun` | [`std.system.os.darwin.shared.executable_path`](shared.md#executable_path) | get the absolute path of the running executable |
| `fork` | `fun` | [`std.system.os.darwin.shared.fork`](shared.md#fork) | create a child process by duplicating the caller |
| `vfork` | `fun` | [`std.system.os.darwin.shared.vfork`](shared.md#vfork) | create a child process |
| `exec` | `fun` | [`std.system.os.darwin.shared.exec`](shared.md#exec) | replace the calling process image; returns only on failure |
| `wait` | `fun` | [`std.system.os.darwin.shared.wait`](shared.md#wait) | failures and no-event results leave the caller's status unchanged |
| `wait_pid` | `fun` | [`std.system.os.darwin.shared.wait_pid`](shared.md#wait_pid) | wait for a child to change state, as wait does without resource usage |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](../shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](../shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](../shared.md#memorylimit) | the locked-memory limit in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](../shared.md#constants) | a limit with no bound |
| `open_file_limit` | `fun` | [`std.system.os.darwin.shared.open_file_limit`](shared.md#open_file_limit) | read this process's open-file limit |
| `set_open_file_limit` | `fun` | [`std.system.os.darwin.shared.set_open_file_limit`](shared.md#set_open_file_limit) | set this process's open-file limit |
| `locked_memory_limit` | `fun` | [`std.system.os.darwin.shared.locked_memory_limit`](shared.md#locked_memory_limit) | read this process's locked-memory limit in bytes |
| `ProcessWaitError` | `rec` | [`std.system.os.shared.ProcessWaitError`](../shared.md#processwaiterror) | why a process wait or the release of a child's handle failed |
| `WaitResult` | `rec` | [`std.system.os.shared.WaitResult`](../shared.md#waitresult) | pid is positive for an observation, zero for no event or an error |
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
| `allocate` | `fun` | [`std.system.os.darwin.shared.allocate`](shared.md#allocate) | memory |
| `deallocate` | `fun` | [`std.system.os.darwin.shared.deallocate`](shared.md#deallocate) | unmap memory allocate mapped |
| `reserve` | `fun` | [`std.system.os.darwin.shared.reserve`](shared.md#reserve) | reserve address space with no access, for commit to make usable a piece at a time |
| `commit` | `fun` | [`std.system.os.darwin.shared.commit`](shared.md#commit) | make reserved pages readable and writable via mprotect |
| `reallocate` | `fun` | [`std.system.os.darwin.shared.reallocate`](shared.md#reallocate) | darwin has no mremap, allocate new, copy, free old |
| `grow` | `fun` | [`std.system.os.darwin.shared.grow`](shared.md#grow) | grow a mapping in place by mapping the free range past it, never moved |
| `heap_region_base` | `fun` | [`std.system.os.darwin.shared.heap_region_base`](shared.md#heap_region_base) | the current end of the simulated program break |
| `heap_region_extend` | `fun` | [`std.system.os.darwin.shared.heap_region_extend`](shared.md#heap_region_extend) | move the simulated program break up to addr |
| `protect` | `fun` | [`std.system.os.darwin.shared.protect`](shared.md#protect) | change the protection of a memory region |
| `lock` | `fun` | [`std.system.os.darwin.shared.lock`](shared.md#lock) | lock a memory region into physical memory, keeping it out of swap |
| `unlock` | `fun` | [`std.system.os.darwin.shared.unlock`](shared.md#unlock) | unlock a memory region lock locked |
| `advise` | `fun` | [`std.system.os.darwin.shared.advise`](shared.md#advise) | advise the kernel how a memory region will be accessed |
| `page_size` | `fun` | [`std.system.os.darwin.shared.page_size`](shared.md#page_size) | the size of a page, 16 KiB on apple silicon |
| `map_alignment` | `fun` | [`std.system.os.darwin.shared.map_alignment`](shared.md#map_alignment) | the alignment map_file requires of an offset, the page size |
| `map_file` | `fun` | [`std.system.os.darwin.shared.map_file`](shared.md#map_file) | map part of a file into memory, shared with the file |
| `sync_file` | `fun` | [`std.system.os.darwin.shared.sync_file`](shared.md#sync_file) | flush a shared file mapping to its file and wait for the write |
| `_envp` | `var` | [`std.system.os.darwin.shared._envp`](shared.md#variables) | environment |
| `environ` | `fun` | [`std.system.os.darwin.shared.environ`](shared.md#environ) | pointer to the environment captured by the runtime at program start (null-terminated array of "NAME=value" strings) |
| `read` | `fun` | [`std.system.os.darwin.shared.read`](shared.md#read) | filesystem |
| `write` | `fun` | [`std.system.os.darwin.shared.write`](shared.md#write) | write bytes to a descriptor |
| `write_vector` | `fun` | [`std.system.os.darwin.shared.write_vector`](shared.md#write_vector) | write several buffers to a file descriptor in order, in one call |
| `read_at` | `fun` | [`std.system.os.darwin.shared.read_at`](shared.md#read_at) | positioned file access does not mutate the descriptor offset |
| `write_at` | `fun` | [`std.system.os.darwin.shared.write_at`](shared.md#write_at) | write bytes at a file offset without moving the descriptor offset |
| `open` | `fun` | [`std.system.os.darwin.shared.open`](shared.md#open) | open a path relative to a directory descriptor |
| `close` | `fun` | [`std.system.os.darwin.shared.close`](shared.md#close) | close a descriptor |
| `sync_fd` | `fun` | [`std.system.os.darwin.shared.sync_fd`](shared.md#sync_fd) | flush an open file's data and metadata to its backing storage |
| `stat` | `fun` | [`std.system.os.darwin.shared.stat`](shared.md#stat) | read an open file's metadata |
| `set_mode` | `fun` | [`std.system.os.darwin.shared.set_mode`](shared.md#set_mode) | set a file's permission bits through an open descriptor |
| `set_mode_at` | `fun` | [`std.system.os.darwin.shared.set_mode_at`](shared.md#set_mode_at) | set the permission bits of a path relative to a directory, without following a final symlink |
| `file_identity` | `fun` | [`std.system.os.darwin.shared.file_identity`](shared.md#file_identity) | observational ids do not retain an object after this call |
| `identity_at` | `fun` | [`std.system.os.darwin.shared.identity_at`](shared.md#identity_at) | the identity of the object a path relative to a directory names, without following a final symlink |
| `retain_identity_at` | `fun` | [`std.system.os.darwin.shared.retain_identity_at`](shared.md#retain_identity_at) | o_evtonly retains identity without data i/o after explicit read authorization |
| `publication_capabilities` | `fun` | [`std.system.os.darwin.shared.publication_capabilities`](shared.md#publication_capabilities) | the cooperative publication capabilities of the filesystem holding fd |
| `stat_path` | `fun` | [`std.system.os.darwin.shared.stat_path`](shared.md#stat_path) | read a path's metadata relative to a directory |
| `stat_mode` | `fun` | [`std.system.os.darwin.shared.stat_mode`](shared.md#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| `stat_birth` | `fun` | [`std.system.os.darwin.shared.stat_birth`](shared.md#stat_birth) | the birth time of a stat record |
| `unlink` | `fun` | [`std.system.os.darwin.shared.unlink`](shared.md#unlink) | remove a name relative to a directory |
| `rename` | `fun` | [`std.system.os.darwin.shared.rename`](shared.md#rename) | rename a path, each side relative to its own directory |
| `symlink` | `fun` | [`std.system.os.darwin.shared.symlink`](shared.md#symlink) | create a symbolic link at linkpath pointing to target |
| `make_dir` | `fun` | [`std.system.os.darwin.shared.make_dir`](shared.md#make_dir) | create a directory relative to a directory |
| `directory_init` | `fun` | [`std.system.os.darwin.shared.directory_init`](shared.md#directory_init) | fd and its aliases lend exclusive enumeration and seek access until close |
| `directory_next` | `fun` | [`std.system.os.darwin.shared.directory_next`](shared.md#directory_next) | read the next entry of a directory cursor |
| `directory_dnit` | `fun` | [`std.system.os.darwin.shared.directory_dnit`](shared.md#directory_dnit) | closedir consumes its stream even when the underlying close fails |
| `access` | `fun` | [`std.system.os.darwin.shared.access`](shared.md#access) | check access to a path relative to a directory |
| `seek` | `fun` | [`std.system.os.darwin.shared.seek`](shared.md#seek) | reposition a descriptor's offset |
| `lock_fd` | `fun` | [`std.system.os.darwin.shared.lock_fd`](shared.md#lock_fd) | flock: take or release an advisory whole-file lock on an open descriptor |
| `AF_INET` | `val` | [`std.system.os.darwin.shared.AF_INET`](shared.md#constants) | sockets |
| `SOCK_STREAM` | `val` | [`std.system.os.darwin.shared.SOCK_STREAM`](shared.md#constants) |  |
| `SOCK_DGRAM` | `val` | [`std.system.os.darwin.shared.SOCK_DGRAM`](shared.md#constants) |  |
| `SOL_SOCKET` | `val` | [`std.system.os.darwin.shared.SOL_SOCKET`](shared.md#constants) |  |
| `SO_UNSUPPORTED` | `val` | [`std.system.os.darwin.shared.SO_UNSUPPORTED`](shared.md#constants) |  |
| `SO_REUSEADDR` | `val` | [`std.system.os.darwin.shared.SO_REUSEADDR`](shared.md#constants) |  |
| `SO_REUSEPORT` | `val` | [`std.system.os.darwin.shared.SO_REUSEPORT`](shared.md#constants) |  |
| `SO_EXCLUSIVEADDRUSE` | `val` | [`std.system.os.darwin.shared.SO_EXCLUSIVEADDRUSE`](shared.md#constants) |  |
| `SO_KEEPALIVE` | `val` | [`std.system.os.darwin.shared.SO_KEEPALIVE`](shared.md#constants) |  |
| `SO_SNDBUF` | `val` | [`std.system.os.darwin.shared.SO_SNDBUF`](shared.md#constants) |  |
| `SO_RCVBUF` | `val` | [`std.system.os.darwin.shared.SO_RCVBUF`](shared.md#constants) |  |
| `SO_LINGER` | `val` | [`std.system.os.darwin.shared.SO_LINGER`](shared.md#constants) |  |
| `SO_RCVTIMEO` | `val` | [`std.system.os.darwin.shared.SO_RCVTIMEO`](shared.md#constants) |  |
| `IPPROTO_IP` | `val` | [`std.system.os.darwin.shared.IPPROTO_IP`](shared.md#constants) |  |
| `IPPROTO_TCP` | `val` | [`std.system.os.darwin.shared.IPPROTO_TCP`](shared.md#constants) |  |
| `IPPROTO_IPV6` | `val` | [`std.system.os.darwin.shared.IPPROTO_IPV6`](shared.md#constants) |  |
| `IP_TOS` | `val` | [`std.system.os.darwin.shared.IP_TOS`](shared.md#constants) |  |
| `IPV6_V6ONLY` | `val` | [`std.system.os.darwin.shared.IPV6_V6ONLY`](shared.md#constants) |  |
| `IPV6_TCLASS` | `val` | [`std.system.os.darwin.shared.IPV6_TCLASS`](shared.md#constants) |  |
| `TCP_NODELAY` | `val` | [`std.system.os.darwin.shared.TCP_NODELAY`](shared.md#constants) |  |
| `TCP_KEEPIDLE` | `val` | [`std.system.os.darwin.shared.TCP_KEEPIDLE`](shared.md#constants) |  |
| `TCP_KEEPINTVL` | `val` | [`std.system.os.darwin.shared.TCP_KEEPINTVL`](shared.md#constants) |  |
| `TCP_KEEPCNT` | `val` | [`std.system.os.darwin.shared.TCP_KEEPCNT`](shared.md#constants) |  |
| `TCP_FASTOPEN` | `val` | [`std.system.os.darwin.shared.TCP_FASTOPEN`](shared.md#constants) |  |
| `SHUT_RD` | `val` | [`std.system.os.darwin.shared.SHUT_RD`](shared.md#constants) |  |
| `SHUT_WR` | `val` | [`std.system.os.darwin.shared.SHUT_WR`](shared.md#constants) |  |
| `SHUT_RDWR` | `val` | [`std.system.os.darwin.shared.SHUT_RDWR`](shared.md#constants) |  |
| `SOCKADDR_IN_SIZE` | `val` | [`std.system.os.darwin.shared.SOCKADDR_IN_SIZE`](shared.md#constants) |  |
| `sock_send` | `fun` | [`std.system.os.darwin.shared.sock_send`](shared.md#sock_send) | send bytes on a connected socket through write |
| `sock_recv` | `fun` | [`std.system.os.darwin.shared.sock_recv`](shared.md#sock_recv) | raw native read semantics do not safely discard ancillary descriptor rights |
| `IoVector` | `rec` | [`std.system.os.shared.IoVector`](../shared.md#iovector) | one buffer of a gather write, laid out as struct iovec on linux and darwin and as wasi's ciovec |
| `sock_write_vector` | `fun` | [`std.system.os.darwin.shared.sock_write_vector`](shared.md#sock_write_vector) | write a gather list to a socket |
| `sock_send_message` | `fun` | [`std.system.os.darwin.shared.sock_send_message`](shared.md#sock_send_message) | send a gather list with an optional address and ancillary data |
| `sock_receive_message` | `fun` | [`std.system.os.darwin.shared.sock_receive_message`](shared.md#sock_receive_message) | raw recvmsg preserves native ancillary ownership and truncation behavior |
| `sock_set_nonblocking` | `fun` | [`std.system.os.darwin.shared.sock_set_nonblocking`](shared.md#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| `sock_connect_begin` | `fun` | [`std.system.os.darwin.shared.sock_connect_begin`](shared.md#sock_connect_begin) | start a connect on a nonblocking socket |
| `sock_connect_poll` | `fun` | [`std.system.os.darwin.shared.sock_connect_poll`](shared.md#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| `CONNECT_PENDING` | `val` | [`std.system.os.darwin.shared.CONNECT_PENDING`](shared.md#constants) | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `sock_close` | `fun` | [`std.system.os.darwin.shared.sock_close`](shared.md#sock_close) | close a socket |
| `sock_create` | `fun` | [`std.system.os.darwin.shared.sock_create`](shared.md#sock_create) | create a blocking, close-on-exec socket |
| `sock_create_flags` | `fun` | [`std.system.os.darwin.shared.sock_create_flags`](shared.md#sock_create_flags) | create a socket with chosen blocking and inheritance |
| `sock_bind` | `fun` | [`std.system.os.darwin.shared.sock_bind`](shared.md#sock_bind) | bind a socket to a local address |
| `sock_listen` | `fun` | [`std.system.os.darwin.shared.sock_listen`](shared.md#sock_listen) | mark a socket as accepting connections |
| `sock_accept` | `fun` | [`std.system.os.darwin.shared.sock_accept`](shared.md#sock_accept) | accept a connection as a blocking, close-on-exec socket |
| `sock_accept_flags` | `fun` | [`std.system.os.darwin.shared.sock_accept_flags`](shared.md#sock_accept_flags) | accept a connection with chosen blocking and inheritance |
| `sock_connect` | `fun` | [`std.system.os.darwin.shared.sock_connect`](shared.md#sock_connect) | connect a socket to a peer |
| `sock_sendto` | `fun` | [`std.system.os.darwin.shared.sock_sendto`](shared.md#sock_sendto) | send bytes to an address |
| `sock_recvfrom` | `fun` | [`std.system.os.darwin.shared.sock_recvfrom`](shared.md#sock_recvfrom) | receive bytes with the sender's address |
| `sock_peek_readable` | `fun` | [`std.system.os.darwin.shared.sock_peek_readable`](shared.md#sock_peek_readable) | peek at a stream socket without consuming or blocking |
| `sock_shutdown` | `fun` | [`std.system.os.darwin.shared.sock_shutdown`](shared.md#sock_shutdown) | shut down one or both directions of a socket |
| `sock_setopt` | `fun` | [`std.system.os.darwin.shared.sock_setopt`](shared.md#sock_setopt) | set a socket option |
| `sock_getopt` | `fun` | [`std.system.os.darwin.shared.sock_getopt`](shared.md#sock_getopt) | read a socket option |
| `sock_local_addr` | `fun` | [`std.system.os.darwin.shared.sock_local_addr`](shared.md#sock_local_addr) | read a socket's local address |
| `sock_remote_addr` | `fun` | [`std.system.os.darwin.shared.sock_remote_addr`](shared.md#sock_remote_addr) | read a connected socket's peer address |
| `sock_inheritable` | `fun` | [`std.system.os.darwin.shared.sock_inheritable`](shared.md#sock_inheritable) | whether a child process would inherit a socket |
| `io_queue_create` | `fun` | [`std.system.os.darwin.shared.io_queue_create`](shared.md#io_queue_create) | open a close-on-exec kqueue for queue, with the user event io_queue_wake posts already registered |
| `io_queue_wait` | `fun` | [`std.system.os.darwin.shared.io_queue_wait`](shared.md#io_queue_wait) | wait up to timeout_ms for one completion and discard it |
| `IoCompletion` | `rec` | [`std.system.os.darwin.shared.IoCompletion`](shared.md#iocompletion) | context is opaque to the OS and zero is reserved for the runtime wake source source: the id of the source that registered the context, 0 for a wake |
| `IO_EVENT_READ` | `val` | [`std.system.os.darwin.shared.IO_EVENT_READ`](shared.md#constants) |  |
| `IO_EVENT_WRITE` | `val` | [`std.system.os.darwin.shared.IO_EVENT_WRITE`](shared.md#constants) |  |
| `IO_EVENT_ERROR` | `val` | [`std.system.os.darwin.shared.IO_EVENT_ERROR`](shared.md#constants) |  |
| `IO_EVENT_HANGUP` | `val` | [`std.system.os.darwin.shared.IO_EVENT_HANGUP`](shared.md#constants) |  |
| `IO_EVENT_WAKE` | `val` | [`std.system.os.darwin.shared.IO_EVENT_WAKE`](shared.md#constants) |  |
| `io_queue_watch` | `fun` | [`std.system.os.darwin.shared.io_queue_watch`](shared.md#io_queue_watch) | register one-shot readiness interest in a descriptor |
| `io_queue_rearm` | `fun` | [`std.system.os.darwin.shared.io_queue_rearm`](shared.md#io_queue_rearm) | arms again a registration the caller made with io_queue_watch |
| `duplicate_to` | `fun` | [`std.system.os.darwin.shared.duplicate_to`](shared.md#duplicate_to) | makes the descriptor to name what from names, closing whatever to named before, in one step |
| `io_queue_unwatch` | `fun` | [`std.system.os.darwin.shared.io_queue_unwatch`](shared.md#io_queue_unwatch) | drop both readiness filters of a descriptor, where one that is not registered is not an error |
| `io_queue_poll` | `fun` | [`std.system.os.darwin.shared.io_queue_poll`](shared.md#io_queue_poll) | collect ready completions, waiting up to timeout_ms |
| `io_queue_wake` | `fun` | [`std.system.os.darwin.shared.io_queue_wake`](shared.md#io_queue_wake) | wake a thread waiting on queue |
| `io_queue_close` | `fun` | [`std.system.os.darwin.shared.io_queue_close`](shared.md#io_queue_close) | close the kqueue behind queue, where closing a closed queue returns 0 |
| `WatchPort` | `rec` | [`std.system.os.darwin.shared.WatchPort`](shared.md#watchport) | a watcher: a kqueue of its own and the slots watching through it, held by its caller at a fixed address from watch_open to watch_close |
| `WatchSlot` | `rec` | [`std.system.os.darwin.shared.WatchSlot`](shared.md#watchslot) | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| `watch_open` | `fun` | [`std.system.os.darwin.shared.watch_open`](shared.md#watch_open) | open a watcher with no watches |
| `watch_close` | `fun` | [`std.system.os.darwin.shared.watch_close`](shared.md#watch_close) | close a watcher, ending every watch added to it |
| `watch_waitable` | `fun` | [`std.system.os.darwin.shared.watch_waitable`](shared.md#watch_waitable) | what a wait can watch beside others: readable once a notice can be read |
| `watch_attend` | `fun` | [`std.system.os.darwin.shared.watch_attend`](shared.md#watch_attend) | have queue's wait return once the watcher has a notice to read |
| `watch_leave` | `fun` | [`std.system.os.darwin.shared.watch_leave`](shared.md#watch_leave) | take the watcher off a queue watch_attend put it on |
| `watch_add` | `fun` | [`std.system.os.darwin.shared.watch_add`](shared.md#watch_add) | watch what path names against dirfd, as kind says |
| `watch_drop` | `fun` | [`std.system.os.darwin.shared.watch_drop`](shared.md#watch_drop) | end a watch, whose slot its caller may then release |
| `watch_read` | `fun` | [`std.system.os.darwin.shared.watch_read`](shared.md#watch_read) | read the notices waiting, without waiting for one |
| `sock_set_rcvtimeo` | `fun` | [`std.system.os.darwin.shared.sock_set_rcvtimeo`](shared.md#sock_set_rcvtimeo) | set the receive timeout on a socket |
| `DNS_HOSTS_PATH` | `val` | [`std.system.os.darwin.shared.DNS_HOSTS_PATH`](shared.md#constants) | dns |
| `random_fill` | `fun` | [`std.system.os.darwin.shared.random_fill`](shared.md#random_fill) | random |
| `thread_spawn` | `fun` | [`std.system.os.darwin.shared.thread_spawn`](shared.md#thread_spawn) | threads |
| `thread_join` | `fun` | [`std.system.os.darwin.shared.thread_join`](shared.md#thread_join) | wait for a thread thread_spawn created to end, and release its native handle |
| `thread_detach` | `fun` | [`std.system.os.darwin.shared.thread_detach`](shared.md#thread_detach) | hand a thread's native teardown to libpthread, so it is never joined |
| `thread_current_id` | `fun` | [`std.system.os.darwin.shared.thread_current_id`](shared.md#thread_current_id) | the calling thread's system-wide id |
| `thread_current_name` | `fun` | [`std.system.os.darwin.shared.thread_current_name`](shared.md#thread_current_name) | copy the calling thread's name into name, null-terminated |
| `thread_wait` | `fun` | [`std.system.os.darwin.shared.thread_wait`](shared.md#thread_wait) | block until the value at addr changes from expected |
| `thread_wait_until` | `fun` | [`std.system.os.darwin.shared.thread_wait_until`](shared.md#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| `thread_wake` | `fun` | [`std.system.os.darwin.shared.thread_wake`](shared.md#thread_wake) | wake threads blocked in thread_wait on addr |
| `thread_block` | `fun` | [`std.system.os.darwin.shared.thread_block`](shared.md#thread_block) | the calling thread's block, read from its pthread TSD without a system call |
| `thread_block_enter` | `fun` | [`std.system.os.darwin.shared.thread_block_enter`](shared.md#thread_block_enter) | install block as the calling thread's |
| `thread_exit_arm` | `fun` | [`std.system.os.darwin.shared.thread_exit_arm`](shared.md#thread_exit_arm) | run f(arg) when the calling thread ends, through a pthread key destructor |
| `thread_exit_wipe` | `fun` | [`std.system.os.darwin.shared.thread_exit_wipe`](shared.md#thread_exit_wipe) | wipe the calling thread's thread-local block as the thread ends |
| `stack_bounds` | `fun` | [`std.system.os.darwin.shared.stack_bounds`](shared.md#stack_bounds) | the calling thread's stack bounds, recorded in its block when it was installed, or asked of libpthread on a thread std did not create |
| `clock_gettime` | `fun` | [`std.system.os.darwin.shared.clock_gettime`](shared.md#clock_gettime) | time |
| `error_message` | `fun` | [`std.system.os.darwin.shared.error_message`](shared.md#error_message) | errno |

