[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [linux](README.md) / **riscv64**

# std.system.os.linux.riscv64

riscv64-specific linux OS primitives

provides page_size, thread creation, join and detach, and the thread
pointer's block, which require arch-specific assembly. everything else is in
shared.mach.

Source: [`src/system/os/linux/riscv64.mach`](../../../../../src/system/os/linux/riscv64.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Functions | |
| :--- | :--- |
| [`page_size`](#page_size) | return the system page size |
| [`map_alignment`](#map_alignment) | the alignment map_file requires of an offset, the page size |
| [`thread_spawn`](#thread_spawn) | create a new thread sharing the current address space |
| [`thread_join`](#thread_join) | wait for a thread thread_spawn made to end and its stack to be released |
| [`thread_exit_arm`](#thread_exit_arm) | run f(arg) when the calling thread ends, for a thread std did not create |
| [`thread_detach`](#thread_detach) | give up joining a thread thread_spawn made |
| [`thread_block_enter`](#thread_block_enter) | install block as the calling thread's, as the tp just above it |
| [`thread_block`](#thread_block) | the calling thread's block, just below tp, without a system call |
| [`main_thread_block`](#main_thread_block) | the main thread's block, in an area with its thread-local block when the executable has thread-locals, else the static fallback |
| [`thread_exit_wipe`](#thread_exit_wipe) | wipe the calling thread's thread-local block as the thread ends |
| [`stack_bounds`](#stack_bounds) | the calling thread's stack bounds, read without a system call |

---

## Functions

### page_size

```mach
pub fun page_size() usize
```

return the system page size

riscv64 linux uses 4 KiB base pages (Sv39/Sv48/Sv57 all share the 4 KiB leaf),
but it reads the runtime AT_PAGESZ the entrypoint captured
(shared.capture_pagesz) for one page-size source of truth. AT_PAGESZ is
mandatory on linux, so a 0 here means the auxv lacked it or a caller ran before
runtime init; page_size() panics rather than fabricating a default.

| Parameter | |
| :--- | :--- |
| **returns** | page size in bytes |

### map_alignment

```mach
pub fun map_alignment() usize
```

the alignment map_file requires of an offset, the page size

### thread_spawn

```mach
pub fun thread_spawn(
    f: fun(*u8), arg: *u8, state: *i64, reclaimable: *i64,
    owner: ptr, owner_size: usize, name: *u8,
    stack_reserve: usize, stack_commit: usize, native: *usize,
) i64
```

create a new thread sharing the current address space

uses clone with shared VM, FS, files, and signals. target-owned stack metadata
and portable owner pointers ride on the child stack without global handoff.
the child's area, its block and its copy of the executable's thread-local
template, sits at the top of its stack mapping, above the handoff words, and
clone installs its thread pointer before the child's first instruction. the
trampoline wipes the thread-local block and unmaps the area with the stack at
exit.

| Parameter | |
| :--- | :--- |
| **returns** | thread ID on success, or negative errno on failure |

### thread_join

```mach
pub fun thread_join(native: usize, reclaimable: *i64) i64
```

wait for a thread thread_spawn made to end and its stack to be released

| Parameter | |
| :--- | :--- |
| `native` | the handle thread_spawn stored, used only on a loader-hosted thread |
| `reclaimable` | the reclaim word given to thread_spawn, which the thread sets once its stack is unmapped |
| **returns** | 0, or the backend's negative errno on a loader-hosted thread |

### thread_exit_arm

```mach
pub fun thread_exit_arm(f: std.system.os.shared.ExitRoutine, arg: ptr) i64
```

run f(arg) when the calling thread ends, for a thread std did not create

a process no loader started has none, since std creates every thread there, so
it refuses. a loader-hosted one asks the backend, whose default refuses

| Parameter | |
| :--- | :--- |
| **returns** | 0 once armed, or ENOTSUP |

### thread_detach

```mach
pub fun thread_detach(native: usize) i64
```

give up joining a thread thread_spawn made

a std thread needs nothing here, as the join state the caller holds decides
who releases the owner block. a loader-hosted thread's handle is handed back
to the backend

| Parameter | |
| :--- | :--- |
| `native` | the handle thread_spawn stored |
| **returns** | 0, or the backend's negative errno on a loader-hosted thread |

### thread_block_enter

```mach
pub fun thread_block_enter(block: *std.system.os.shared.ThreadBlock) i64
```

install block as the calling thread's, as the tp just above it

a block thread_spawn or main_thread_block laid out carries the thread-local
block above it. one laid out anywhere else reaches no thread-locals.
the compiler reserves tp, so mach code never writes it otherwise. a loader
sets it before the entry point, and the runtime then leaves the main thread's
alone

| Parameter | |
| :--- | :--- |
| **returns** | 0, since setting tp cannot fail |

### thread_block

```mach
pub fun thread_block() *std.system.os.shared.ThreadBlock
```

the calling thread's block, just below tp, without a system call

this is found from the thread pointer whoever owns it: std's block where std
owns it, and memory of a C runtime's thread on the main thread under a loader
or a thread C code created. std reads nothing through that one, and its
address still names the thread

| Parameter | |
| :--- | :--- |
| **returns** | the block below the thread pointer |

### main_thread_block

```mach
pub fun main_thread_block(fallback: *std.system.os.shared.ThreadBlock) *std.system.os.shared.ThreadBlock
```

the main thread's block, in an area with its thread-local block when the
executable has thread-locals, else the static fallback

| Parameter | |
| :--- | :--- |
| **returns** | the block to install, or nil when the area could not be mapped |

### thread_exit_wipe

```mach
pub fun thread_exit_wipe()
```

wipe the calling thread's thread-local block as the thread ends

### stack_bounds

```mach
pub fun stack_bounds(low: *usize, high: *usize) bool
```

the calling thread's stack bounds, read without a system call

| Parameter | |
| :--- | :--- |
| **returns** | whether the bounds are known (see shared.stack_bounds_of) |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `stat_t` | `rec` | [`std.system.os.linux.shared.stat_t`](shared.md#stat_t) | kernel ABI types |
| `timespec` | `rec` | [`std.system.os.linux.shared.timespec`](shared.md#timespec) | time specification with seconds and nanoseconds |
| `DirectoryCursor` | `rec` | [`std.system.os.linux.shared.DirectoryCursor`](shared.md#directorycursor) | an open enumeration of one directory descriptor's entries |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](../shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](../shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `separator` | `val` | [`std.system.os.linux.shared.separator`](shared.md#constants) | path |
| `STDIN_FD` | `val` | [`std.system.os.linux.shared.STDIN_FD`](shared.md#constants) | constants |
| `STDOUT_FD` | `val` | [`std.system.os.linux.shared.STDOUT_FD`](shared.md#constants) |  |
| `STDERR_FD` | `val` | [`std.system.os.linux.shared.STDERR_FD`](shared.md#constants) |  |
| `O_RDONLY` | `val` | [`std.system.os.linux.shared.O_RDONLY`](shared.md#constants) |  |
| `O_WRONLY` | `val` | [`std.system.os.linux.shared.O_WRONLY`](shared.md#constants) |  |
| `O_RDWR` | `val` | [`std.system.os.linux.shared.O_RDWR`](shared.md#constants) |  |
| `O_CREAT` | `val` | [`std.system.os.linux.shared.O_CREAT`](shared.md#constants) |  |
| `O_EXCL` | `val` | [`std.system.os.linux.shared.O_EXCL`](shared.md#constants) |  |
| `O_TRUNC` | `val` | [`std.system.os.linux.shared.O_TRUNC`](shared.md#constants) |  |
| `O_APPEND` | `val` | [`std.system.os.linux.shared.O_APPEND`](shared.md#constants) |  |
| `O_NONBLOCK` | `val` | [`std.system.os.linux.shared.O_NONBLOCK`](shared.md#constants) |  |
| `O_DIRECTORY` | `val` | [`std.system.os.linux.shared.O_DIRECTORY`](shared.md#constants) | O_DIRECTORY, O_NOFOLLOW, and O_DIRECT are arch-gated, and ARM shifts them relative to asm-generic |
| `O_NOFOLLOW` | `val` | [`std.system.os.linux.shared.O_NOFOLLOW`](shared.md#constants) | O_DIRECTORY, O_NOFOLLOW, and O_DIRECT are arch-gated, and ARM shifts them relative to asm-generic |
| `AT_FDCWD` | `val` | [`std.system.os.linux.shared.AT_FDCWD`](shared.md#constants) |  |
| `AT_SYMLINK_NOFOLLOW` | `val` | [`std.system.os.linux.shared.AT_SYMLINK_NOFOLLOW`](shared.md#constants) |  |
| `AT_REMOVEDIR` | `val` | [`std.system.os.linux.shared.AT_REMOVEDIR`](shared.md#constants) |  |
| `LOCK_SH` | `val` | [`std.system.os.linux.shared.LOCK_SH`](shared.md#constants) | advisory file-lock operations |
| `LOCK_EX` | `val` | [`std.system.os.linux.shared.LOCK_EX`](shared.md#constants) |  |
| `LOCK_NB` | `val` | [`std.system.os.linux.shared.LOCK_NB`](shared.md#constants) |  |
| `LOCK_UN` | `val` | [`std.system.os.linux.shared.LOCK_UN`](shared.md#constants) |  |
| `S_IFMT` | `val` | [`std.system.os.linux.shared.S_IFMT`](shared.md#constants) |  |
| `S_IFDIR` | `val` | [`std.system.os.linux.shared.S_IFDIR`](shared.md#constants) |  |
| `S_IFREG` | `val` | [`std.system.os.linux.shared.S_IFREG`](shared.md#constants) |  |
| `S_IFLNK` | `val` | [`std.system.os.linux.shared.S_IFLNK`](shared.md#constants) |  |
| `WNOHANG` | `val` | [`std.system.os.linux.shared.WNOHANG`](shared.md#constants) |  |
| `WUNTRACED` | `val` | [`std.system.os.linux.shared.WUNTRACED`](shared.md#constants) |  |
| `WCONTINUED` | `val` | [`std.system.os.linux.shared.WCONTINUED`](shared.md#constants) |  |
| `CLOCK_REALTIME` | `val` | [`std.system.os.linux.shared.CLOCK_REALTIME`](shared.md#constants) |  |
| `CLOCK_MONOTONIC` | `val` | [`std.system.os.linux.shared.CLOCK_MONOTONIC`](shared.md#constants) |  |
| `EPERM` | `val` | [`std.system.os.linux.shared.EPERM`](shared.md#constants) |  |
| `ENOENT` | `val` | [`std.system.os.linux.shared.ENOENT`](shared.md#constants) |  |
| `ESRCH` | `val` | [`std.system.os.linux.shared.ESRCH`](shared.md#constants) |  |
| `EINTR` | `val` | [`std.system.os.linux.shared.EINTR`](shared.md#constants) |  |
| `EIO` | `val` | [`std.system.os.linux.shared.EIO`](shared.md#constants) |  |
| `ENXIO` | `val` | [`std.system.os.linux.shared.ENXIO`](shared.md#constants) |  |
| `E2BIG` | `val` | [`std.system.os.linux.shared.E2BIG`](shared.md#constants) |  |
| `EBADF` | `val` | [`std.system.os.linux.shared.EBADF`](shared.md#constants) |  |
| `ECHILD` | `val` | [`std.system.os.linux.shared.ECHILD`](shared.md#constants) |  |
| `EAGAIN` | `val` | [`std.system.os.linux.shared.EAGAIN`](shared.md#constants) |  |
| `ENOMEM` | `val` | [`std.system.os.linux.shared.ENOMEM`](shared.md#constants) |  |
| `EACCES` | `val` | [`std.system.os.linux.shared.EACCES`](shared.md#constants) |  |
| `EFAULT` | `val` | [`std.system.os.linux.shared.EFAULT`](shared.md#constants) |  |
| `EBUSY` | `val` | [`std.system.os.linux.shared.EBUSY`](shared.md#constants) |  |
| `EEXIST` | `val` | [`std.system.os.linux.shared.EEXIST`](shared.md#constants) |  |
| `ENODEV` | `val` | [`std.system.os.linux.shared.ENODEV`](shared.md#constants) |  |
| `ENOTDIR` | `val` | [`std.system.os.linux.shared.ENOTDIR`](shared.md#constants) |  |
| `EISDIR` | `val` | [`std.system.os.linux.shared.EISDIR`](shared.md#constants) |  |
| `EINVAL` | `val` | [`std.system.os.linux.shared.EINVAL`](shared.md#constants) |  |
| `ENFILE` | `val` | [`std.system.os.linux.shared.ENFILE`](shared.md#constants) |  |
| `EMFILE` | `val` | [`std.system.os.linux.shared.EMFILE`](shared.md#constants) |  |
| `ETXTBSY` | `val` | [`std.system.os.linux.shared.ETXTBSY`](shared.md#constants) |  |
| `ENOSPC` | `val` | [`std.system.os.linux.shared.ENOSPC`](shared.md#constants) |  |
| `EROFS` | `val` | [`std.system.os.linux.shared.EROFS`](shared.md#constants) |  |
| `EPIPE` | `val` | [`std.system.os.linux.shared.EPIPE`](shared.md#constants) |  |
| `ENAMETOOLONG` | `val` | [`std.system.os.linux.shared.ENAMETOOLONG`](shared.md#constants) |  |
| `ERANGE` | `val` | [`std.system.os.linux.shared.ERANGE`](shared.md#constants) |  |
| `ENOTEMPTY` | `val` | [`std.system.os.linux.shared.ENOTEMPTY`](shared.md#constants) |  |
| `ELOOP` | `val` | [`std.system.os.linux.shared.ELOOP`](shared.md#constants) |  |
| `ENOTSUP` | `val` | [`std.system.os.linux.shared.ENOTSUP`](shared.md#constants) |  |
| `EINTR_MAX_RETRIES` | `val` | [`std.system.os.linux.shared.EINTR_MAX_RETRIES`](shared.md#constants) |  |
| `has_numa` | `fun` | [`std.system.os.linux.shared.has_numa`](shared.md#has_numa) | feature detection |
| `has_huge_pages` | `fun` | [`std.system.os.linux.shared.has_huge_pages`](shared.md#has_huge_pages) | check if the kernel supports huge page allocation |
| `syscall0` | `fun` | [`std.system.os.linux.shared.syscall0`](shared.md#syscall0) | syscall wrappers |
| `syscall1` | `fun` | [`std.system.os.linux.shared.syscall1`](shared.md#syscall1) | execute a syscall with 1 argument |
| `syscall2` | `fun` | [`std.system.os.linux.shared.syscall2`](shared.md#syscall2) | execute a syscall with 2 arguments |
| `syscall3` | `fun` | [`std.system.os.linux.shared.syscall3`](shared.md#syscall3) | execute a syscall with 3 arguments |
| `syscall4` | `fun` | [`std.system.os.linux.shared.syscall4`](shared.md#syscall4) | execute a syscall with 4 arguments |
| `syscall5` | `fun` | [`std.system.os.linux.shared.syscall5`](shared.md#syscall5) | execute a syscall with 5 arguments |
| `syscall6` | `fun` | [`std.system.os.linux.shared.syscall6`](shared.md#syscall6) | execute a syscall with 6 arguments |
| `allocate` | `fun` | [`std.system.os.linux.shared.allocate`](shared.md#allocate) | memory |
| `deallocate` | `fun` | [`std.system.os.linux.shared.deallocate`](shared.md#deallocate) | free memory via munmap |
| `reserve` | `fun` | [`std.system.os.linux.shared.reserve`](shared.md#reserve) | reserve address space with no access and no commit charge, for commit to make usable a piece at a time |
| `commit` | `fun` | [`std.system.os.linux.shared.commit`](shared.md#commit) | make reserved pages readable and writable via mprotect, charged on commit |
| `reallocate` | `fun` | [`std.system.os.linux.shared.reallocate`](shared.md#reallocate) | resize a memory region via mremap |
| `grow` | `fun` | [`std.system.os.linux.shared.grow`](shared.md#grow) | grow a mapping without a copy, in place or moved to a start aligned to align |
| `heap_region_base` | `fun` | [`std.system.os.linux.shared.heap_region_base`](shared.md#heap_region_base) | query the current program break via brk(0) |
| `heap_region_extend` | `fun` | [`std.system.os.linux.shared.heap_region_extend`](shared.md#heap_region_extend) | set the program break to addr via brk |
| `protect` | `fun` | [`std.system.os.linux.shared.protect`](shared.md#protect) | change protection on a memory region via mprotect |
| `lock` | `fun` | [`std.system.os.linux.shared.lock`](shared.md#lock) | lock a memory region into physical RAM via mlock |
| `unlock` | `fun` | [`std.system.os.linux.shared.unlock`](shared.md#unlock) | unlock a previously locked memory region via munlock |
| `advise` | `fun` | [`std.system.os.linux.shared.advise`](shared.md#advise) | advise the kernel on expected access patterns via madvise |
| `allocate_huge` | `fun` | [`std.system.os.linux.shared.allocate_huge`](shared.md#allocate_huge) | allocate memory backed by huge pages via mmap |
| `numa_node_count` | `fun` | [`std.system.os.linux.shared.numa_node_count`](shared.md#numa_node_count) | return the number of NUMA nodes via get_mempolicy |
| `numa_current_node` | `fun` | [`std.system.os.linux.shared.numa_current_node`](shared.md#numa_current_node) | return the NUMA node of the current CPU via getcpu |
| `numa_allocate` | `fun` | [`std.system.os.linux.shared.numa_allocate`](shared.md#numa_allocate) | allocate memory pinned to a specific NUMA node |
| `numa_move` | `fun` | [`std.system.os.linux.shared.numa_move`](shared.md#numa_move) | move a memory region to a different NUMA node via mbind |
| `map_file` | `fun` | [`std.system.os.linux.shared.map_file`](shared.md#map_file) | map a file descriptor into memory via mmap |
| `sync_file` | `fun` | [`std.system.os.linux.shared.sync_file`](shared.md#sync_file) | flush a memory-mapped region to its backing file via msync |
| `_envp` | `var` | [`std.system.os.linux.shared._envp`](shared.md#variables) | environment |
| `capture_envp` | `fun` | [`std.system.os.linux.shared.capture_envp`](shared.md#capture_envp) | publish the program's envp and the auxiliary vector past it, once at entry |
| `environ` | `fun` | [`std.system.os.linux.shared.environ`](shared.md#environ) | pointer to the environment captured by the runtime at program start (null-terminated array of "NAME=value" strings) |
| `capture_pagesz` | `fun` | [`std.system.os.linux.shared.capture_pagesz`](shared.md#capture_pagesz) | publish the auxv page size into `_pagesz` |
| `loader_present` | `fun` | [`std.system.os.linux.shared.loader_present`](shared.md#loader_present) | whether a program interpreter started this process |
| `capture_thread_pointer` | `fun` | [`std.system.os.linux.shared.capture_thread_pointer`](shared.md#capture_thread_pointer) | record, once at entry after capture_pagesz, whether std owns the thread pointer, which it does where no loader started the process |
| `thread_pointer_owned` | `fun` | [`std.system.os.linux.shared.thread_pointer_owned`](shared.md#thread_pointer_owned) | whether the block a thread reads through its thread pointer is std's |
| `capture_tls` | `fun` | [`std.system.os.linux.shared.capture_tls`](shared.md#capture_tls) | read the executable's thread-local template from its program headers |
| `read` | `fun` | [`std.system.os.linux.shared.read`](shared.md#read) | filesystem |
| `write` | `fun` | [`std.system.os.linux.shared.write`](shared.md#write) | write bytes to a file descriptor |
| `write_vector` | `fun` | [`std.system.os.linux.shared.write_vector`](shared.md#write_vector) | write several buffers to a file descriptor in order, in one call |
| `read_at` | `fun` | [`std.system.os.linux.shared.read_at`](shared.md#read_at) | positioned file access does not mutate the descriptor offset |
| `write_at` | `fun` | [`std.system.os.linux.shared.write_at`](shared.md#write_at) | write bytes at a file offset without moving the descriptor offset |
| `open` | `fun` | [`std.system.os.linux.shared.open`](shared.md#open) | openat: open a file relative to a directory file descriptor |
| `close` | `fun` | [`std.system.os.linux.shared.close`](shared.md#close) | close a file descriptor |
| `sync_fd` | `fun` | [`std.system.os.linux.shared.sync_fd`](shared.md#sync_fd) | flush an open file's data and metadata to its backing storage |
| `stat` | `fun` | [`std.system.os.linux.shared.stat`](shared.md#stat) | get file status by file descriptor |
| `set_mode` | `fun` | [`std.system.os.linux.shared.set_mode`](shared.md#set_mode) | set permission bits through a held descriptor |
| `set_mode_at` | `fun` | [`std.system.os.linux.shared.set_mode_at`](shared.md#set_mode_at) | no following fallback is permitted when the flags-aware syscall is unavailable |
| `file_identity` | `fun` | [`std.system.os.linux.shared.file_identity`](shared.md#file_identity) | observational ids do not retain an object after this call |
| `identity_at` | `fun` | [`std.system.os.linux.shared.identity_at`](shared.md#identity_at) | the identity of the entry path names, without following a final symlink |
| `retain_identity_at` | `fun` | [`std.system.os.linux.shared.retain_identity_at`](shared.md#retain_identity_at) | o_path pins the entry without acquiring content-read permission |
| `publication_capabilities` | `fun` | [`std.system.os.linux.shared.publication_capabilities`](shared.md#publication_capabilities) | the cooperative publication capabilities of the filesystem fd lives on |
| `stat_path` | `fun` | [`std.system.os.linux.shared.stat_path`](shared.md#stat_path) | get file status relative to a directory fd |
| `stat_mode` | `fun` | [`std.system.os.linux.shared.stat_mode`](shared.md#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| `stat_birth` | `fun` | [`std.system.os.linux.shared.stat_birth`](shared.md#stat_birth) | the birth time of a stat record, when the filesystem recorded one |
| `unlink` | `fun` | [`std.system.os.linux.shared.unlink`](shared.md#unlink) | unlinkat: remove a file or directory relative to a directory fd |
| `rename` | `fun` | [`std.system.os.linux.shared.rename`](shared.md#rename) | renameat: rename a file relative to directory fds |
| `symlink` | `fun` | [`std.system.os.linux.shared.symlink`](shared.md#symlink) | create a symbolic link at linkpath pointing to target |
| `make_dir` | `fun` | [`std.system.os.linux.shared.make_dir`](shared.md#make_dir) | mkdirat: create a directory relative to a directory fd |
| `directory_init` | `fun` | [`std.system.os.linux.shared.directory_init`](shared.md#directory_init) | fd and its aliases lend exclusive enumeration and seek access until close |
| `directory_next` | `fun` | [`std.system.os.linux.shared.directory_next`](shared.md#directory_next) | read the next entry of a directory |
| `directory_dnit` | `fun` | [`std.system.os.linux.shared.directory_dnit`](shared.md#directory_dnit) | consumes the owner, including when native release reports failure |
| `access` | `fun` | [`std.system.os.linux.shared.access`](shared.md#access) | faccessat: check file accessibility relative to a directory fd |
| `seek` | `fun` | [`std.system.os.linux.shared.seek`](shared.md#seek) | lseek: reposition read/write offset of a file descriptor |
| `lock_fd` | `fun` | [`std.system.os.linux.shared.lock_fd`](shared.md#lock_fd) | flock: take or release an advisory whole-file lock on an open descriptor |
| `terminate` | `fun` | [`std.system.os.linux.shared.terminate`](shared.md#terminate) | process |
| `abort` | `fun` | [`std.system.os.linux.shared.abort`](shared.md#abort) | abort the process immediately with exit code 255 |
| `terminate_child` | `fun` | [`std.system.os.linux.shared.terminate_child`](shared.md#terminate_child) | forcefully stop a spawned child without reaping it |
| `setpgid` | `fun` | [`std.system.os.linux.shared.setpgid`](shared.md#setpgid) | setpgid: set (or join) the process group ID of a process |
| `getpgid` | `fun` | [`std.system.os.linux.shared.getpgid`](shared.md#getpgid) | getpgid: read the process group ID of a process |
| `getsid` | `fun` | [`std.system.os.linux.shared.getsid`](shared.md#getsid) | getsid: read the session ID of a process |
| `terminate_group` | `fun` | [`std.system.os.linux.shared.terminate_group`](shared.md#terminate_group) | signal every process in a group without reaping any of them |
| `kill_group` | `fun` | [`std.system.os.linux.shared.kill_group`](shared.md#kill_group) | forcefully stop every process in a group without reaping any of them |
| `probe_group` | `fun` | [`std.system.os.linux.shared.probe_group`](shared.md#probe_group) | whether any process is left in a group, without signalling it |
| `process_watch` | `fun` | [`std.system.os.linux.shared.process_watch`](shared.md#process_watch) | make the end of the child `pid` a readiness event on `queue`, so the queue's wait returns once the child ends |
| `process_unwatch` | `fun` | [`std.system.os.linux.shared.process_unwatch`](shared.md#process_unwatch) | release a watch process_watch made, whether or not it fired |
| `spawn` | `fun` | [`std.system.os.linux.shared.spawn`](shared.md#spawn) | create a child process running the given program |
| `spawn_grouped` | `fun` | [`std.system.os.linux.shared.spawn_grouped`](shared.md#spawn_grouped) | create a child process running the given program, placed as the leader of its own new process group (see spawn_redirected_in_grouped) |
| `spawn_in` | `fun` | [`std.system.os.linux.shared.spawn_in`](shared.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_redirected` | `fun` | [`std.system.os.linux.shared.spawn_redirected`](shared.md#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors |
| `spawn_redirected_grouped` | `fun` | [`std.system.os.linux.shared.spawn_redirected_grouped`](shared.md#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed as the leader of its own new process group (see spawn_redirected_in_grouped) |
| `spawn_redirected_in` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in`](shared.md#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| `spawn_redirected_in_grouped` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in_grouped`](shared.md#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new process group |
| `spawn_redirected_in_detached` | `fun` | [`std.system.os.linux.shared.spawn_redirected_in_detached`](shared.md#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new session with no controlling terminal |
| `getpid` | `fun` | [`std.system.os.linux.shared.getpid`](shared.md#getpid) | return the current process ID |
| `pipe` | `fun` | [`std.system.os.linux.shared.pipe`](shared.md#pipe) | create a unidirectional pipe |
| `ignore_sigpipe` | `fun` | [`std.system.os.linux.shared.ignore_sigpipe`](shared.md#ignore_sigpipe) | ignore SIGPIPE for this process |
| `sleep` | `fun` | [`std.system.os.linux.shared.sleep`](shared.md#sleep) | suspend execution for the given number of nanoseconds |
| `cpu_count` | `fun` | [`std.system.os.linux.shared.cpu_count`](shared.md#cpu_count) | the number of CPUs available to this process |
| `cpu_features` | `fun` | [`std.system.os.linux.shared.cpu_features`](shared.md#cpu_features) | the running processor's instruction-set extensions |
| `cpu_dit` | `fun` | [`std.system.os.linux.shared.cpu_dit`](shared.md#cpu_dit) | whether the processor and kernel provide the data-independent-timing mode |
| `thread_affinity` | `fun` | [`std.system.os.linux.shared.thread_affinity`](shared.md#thread_affinity) | read the calling thread's CPU affinity |
| `set_thread_affinity` | `fun` | [`std.system.os.linux.shared.set_thread_affinity`](shared.md#set_thread_affinity) | pin the calling thread to the CPUs set in words |
| `thread_priority` | `fun` | [`std.system.os.linux.shared.thread_priority`](shared.md#thread_priority) | the calling thread's priority level |
| `set_thread_priority` | `fun` | [`std.system.os.linux.shared.set_thread_priority`](shared.md#set_thread_priority) | move the calling thread to a priority level by its nice |
| `getcwd` | `fun` | [`std.system.os.linux.shared.getcwd`](shared.md#getcwd) | get the current working directory |
| `getenv` | `fun` | [`std.system.os.linux.shared.getenv`](shared.md#getenv) | look up an environment variable by name |
| `executable_path` | `fun` | [`std.system.os.linux.shared.executable_path`](shared.md#executable_path) | get the absolute path of the running executable |
| `fork` | `fun` | [`std.system.os.linux.shared.fork`](shared.md#fork) | create a new child process |
| `vfork` | `fun` | [`std.system.os.linux.shared.vfork`](shared.md#vfork) | create child process sharing memory with parent |
| `exec` | `fun` | [`std.system.os.linux.shared.exec`](shared.md#exec) | execve: replace the current process image with a new program |
| `wait` | `fun` | [`std.system.os.linux.shared.wait`](shared.md#wait) | failures and no-event results leave the caller's status unchanged |
| `wait_pid` | `fun` | [`std.system.os.linux.shared.wait_pid`](shared.md#wait_pid) | wait for a child state, as wait does with no resource usage |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](../shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](../shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](../shared.md#memorylimit) | the locked-memory limit in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](../shared.md#constants) | a limit with no bound |
| `open_file_limit` | `fun` | [`std.system.os.linux.shared.open_file_limit`](shared.md#open_file_limit) | read this process's open-file limit |
| `set_open_file_limit` | `fun` | [`std.system.os.linux.shared.set_open_file_limit`](shared.md#set_open_file_limit) | set this process's open-file limit |
| `locked_memory_limit` | `fun` | [`std.system.os.linux.shared.locked_memory_limit`](shared.md#locked_memory_limit) | read this process's locked-memory limit in bytes |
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
| `AF_INET` | `val` | [`std.system.os.linux.shared.AF_INET`](shared.md#constants) | sockets |
| `SOCK_STREAM` | `val` | [`std.system.os.linux.shared.SOCK_STREAM`](shared.md#constants) |  |
| `SOCK_DGRAM` | `val` | [`std.system.os.linux.shared.SOCK_DGRAM`](shared.md#constants) |  |
| `SOCK_NONBLOCK` | `val` | [`std.system.os.linux.shared.SOCK_NONBLOCK`](shared.md#constants) |  |
| `SOCK_CLOEXEC` | `val` | [`std.system.os.linux.shared.SOCK_CLOEXEC`](shared.md#constants) |  |
| `SOL_SOCKET` | `val` | [`std.system.os.linux.shared.SOL_SOCKET`](shared.md#constants) |  |
| `SO_UNSUPPORTED` | `val` | [`std.system.os.linux.shared.SO_UNSUPPORTED`](shared.md#constants) |  |
| `SO_REUSEADDR` | `val` | [`std.system.os.linux.shared.SO_REUSEADDR`](shared.md#constants) |  |
| `SO_REUSEPORT` | `val` | [`std.system.os.linux.shared.SO_REUSEPORT`](shared.md#constants) |  |
| `SO_EXCLUSIVEADDRUSE` | `val` | [`std.system.os.linux.shared.SO_EXCLUSIVEADDRUSE`](shared.md#constants) |  |
| `SO_KEEPALIVE` | `val` | [`std.system.os.linux.shared.SO_KEEPALIVE`](shared.md#constants) |  |
| `SO_SNDBUF` | `val` | [`std.system.os.linux.shared.SO_SNDBUF`](shared.md#constants) |  |
| `SO_RCVBUF` | `val` | [`std.system.os.linux.shared.SO_RCVBUF`](shared.md#constants) |  |
| `SO_LINGER` | `val` | [`std.system.os.linux.shared.SO_LINGER`](shared.md#constants) |  |
| `SO_RCVTIMEO` | `val` | [`std.system.os.linux.shared.SO_RCVTIMEO`](shared.md#constants) | riscv32 takes the 64-bit timeval sock_set_rcvtimeo writes only as SO_RCVTIMEO_NEW |
| `IPPROTO_IP` | `val` | [`std.system.os.linux.shared.IPPROTO_IP`](shared.md#constants) |  |
| `IPPROTO_TCP` | `val` | [`std.system.os.linux.shared.IPPROTO_TCP`](shared.md#constants) |  |
| `IPPROTO_IPV6` | `val` | [`std.system.os.linux.shared.IPPROTO_IPV6`](shared.md#constants) |  |
| `IP_TOS` | `val` | [`std.system.os.linux.shared.IP_TOS`](shared.md#constants) |  |
| `IPV6_V6ONLY` | `val` | [`std.system.os.linux.shared.IPV6_V6ONLY`](shared.md#constants) |  |
| `IPV6_TCLASS` | `val` | [`std.system.os.linux.shared.IPV6_TCLASS`](shared.md#constants) |  |
| `TCP_NODELAY` | `val` | [`std.system.os.linux.shared.TCP_NODELAY`](shared.md#constants) |  |
| `TCP_KEEPIDLE` | `val` | [`std.system.os.linux.shared.TCP_KEEPIDLE`](shared.md#constants) |  |
| `TCP_KEEPINTVL` | `val` | [`std.system.os.linux.shared.TCP_KEEPINTVL`](shared.md#constants) |  |
| `TCP_KEEPCNT` | `val` | [`std.system.os.linux.shared.TCP_KEEPCNT`](shared.md#constants) |  |
| `TCP_FASTOPEN` | `val` | [`std.system.os.linux.shared.TCP_FASTOPEN`](shared.md#constants) |  |
| `SHUT_RD` | `val` | [`std.system.os.linux.shared.SHUT_RD`](shared.md#constants) |  |
| `SHUT_WR` | `val` | [`std.system.os.linux.shared.SHUT_WR`](shared.md#constants) |  |
| `SHUT_RDWR` | `val` | [`std.system.os.linux.shared.SHUT_RDWR`](shared.md#constants) |  |
| `SOCKADDR_IN_SIZE` | `val` | [`std.system.os.linux.shared.SOCKADDR_IN_SIZE`](shared.md#constants) |  |
| `sock_send` | `fun` | [`std.system.os.linux.shared.sock_send`](shared.md#sock_send) | send data on a connected socket |
| `sock_recv` | `fun` | [`std.system.os.linux.shared.sock_recv`](shared.md#sock_recv) | receive data from a connected socket |
| `IoVector` | `rec` | [`std.system.os.shared.IoVector`](../shared.md#iovector) | one buffer of a gather write, laid out as struct iovec on linux and darwin and as wasi's ciovec |
| `sock_write_vector` | `fun` | [`std.system.os.linux.shared.sock_write_vector`](shared.md#sock_write_vector) | write several buffers to a socket in one call |
| `sock_send_message` | `fun` | [`std.system.os.linux.shared.sock_send_message`](shared.md#sock_send_message) | send buffers with an optional address and control records, without SIGPIPE |
| `sock_receive_message` | `fun` | [`std.system.os.linux.shared.sock_receive_message`](shared.md#sock_receive_message) | receive into buffers along with the sender's address and control records |
| `sock_set_nonblocking` | `fun` | [`std.system.os.linux.shared.sock_set_nonblocking`](shared.md#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| `sock_connect_begin` | `fun` | [`std.system.os.linux.shared.sock_connect_begin`](shared.md#sock_connect_begin) | start a connect on a nonblocking socket |
| `sock_connect_poll` | `fun` | [`std.system.os.linux.shared.sock_connect_poll`](shared.md#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| `CONNECT_PENDING` | `val` | [`std.system.os.linux.shared.CONNECT_PENDING`](shared.md#constants) | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `sock_close` | `fun` | [`std.system.os.linux.shared.sock_close`](shared.md#sock_close) | close a socket file descriptor |
| `sock_create` | `fun` | [`std.system.os.linux.shared.sock_create`](shared.md#sock_create) | create a socket file descriptor |
| `sock_create_flags` | `fun` | [`std.system.os.linux.shared.sock_create_flags`](shared.md#sock_create_flags) | create a socket file descriptor with its blocking and inheritance chosen |
| `sock_bind` | `fun` | [`std.system.os.linux.shared.sock_bind`](shared.md#sock_bind) | bind a socket to an address |
| `sock_listen` | `fun` | [`std.system.os.linux.shared.sock_listen`](shared.md#sock_listen) | mark a socket as a passive listener |
| `sock_accept` | `fun` | [`std.system.os.linux.shared.sock_accept`](shared.md#sock_accept) | accept a connection on a listening socket |
| `sock_accept_flags` | `fun` | [`std.system.os.linux.shared.sock_accept_flags`](shared.md#sock_accept_flags) | accept a connection with the accepted socket's blocking and inheritance chosen |
| `sock_connect` | `fun` | [`std.system.os.linux.shared.sock_connect`](shared.md#sock_connect) | connect a socket to a remote address |
| `sock_sendto` | `fun` | [`std.system.os.linux.shared.sock_sendto`](shared.md#sock_sendto) | send data to a specific address |
| `sock_recvfrom` | `fun` | [`std.system.os.linux.shared.sock_recvfrom`](shared.md#sock_recvfrom) | receive data and source address |
| `sock_peek_readable` | `fun` | [`std.system.os.linux.shared.sock_peek_readable`](shared.md#sock_peek_readable) | peek at a stream socket without consuming or blocking |
| `sock_shutdown` | `fun` | [`std.system.os.linux.shared.sock_shutdown`](shared.md#sock_shutdown) | shut down part or all of a socket connection |
| `sock_setopt` | `fun` | [`std.system.os.linux.shared.sock_setopt`](shared.md#sock_setopt) | set a socket option |
| `sock_getopt` | `fun` | [`std.system.os.linux.shared.sock_getopt`](shared.md#sock_getopt) | read a socket option |
| `sock_local_addr` | `fun` | [`std.system.os.linux.shared.sock_local_addr`](shared.md#sock_local_addr) | the address a socket is bound to |
| `sock_remote_addr` | `fun` | [`std.system.os.linux.shared.sock_remote_addr`](shared.md#sock_remote_addr) | the address of a connected socket's peer |
| `sock_inheritable` | `fun` | [`std.system.os.linux.shared.sock_inheritable`](shared.md#sock_inheritable) | whether a socket stays open across exec |
| `io_queue_create` | `fun` | [`std.system.os.linux.shared.io_queue_create`](shared.md#io_queue_create) | open a completion queue: an epoll instance with a wake eventfd watched under context 0 |
| `io_queue_wait` | `fun` | [`std.system.os.linux.shared.io_queue_wait`](shared.md#io_queue_wait) | wait for one completion and discard it |
| `IoCompletion` | `rec` | [`std.system.os.linux.shared.IoCompletion`](shared.md#iocompletion) | context is opaque to the OS and zero is reserved for the runtime wake source source: the id of the source that registered the context, 0 for a wake |
| `IO_EVENT_READ` | `val` | [`std.system.os.linux.shared.IO_EVENT_READ`](shared.md#constants) |  |
| `IO_EVENT_WRITE` | `val` | [`std.system.os.linux.shared.IO_EVENT_WRITE`](shared.md#constants) |  |
| `IO_EVENT_ERROR` | `val` | [`std.system.os.linux.shared.IO_EVENT_ERROR`](shared.md#constants) |  |
| `IO_EVENT_HANGUP` | `val` | [`std.system.os.linux.shared.IO_EVENT_HANGUP`](shared.md#constants) |  |
| `IO_EVENT_WAKE` | `val` | [`std.system.os.linux.shared.IO_EVENT_WAKE`](shared.md#constants) |  |
| `io_queue_watch` | `fun` | [`std.system.os.linux.shared.io_queue_watch`](shared.md#io_queue_watch) | registers a resource that has no registration on the queue yet |
| `io_queue_rearm` | `fun` | [`std.system.os.linux.shared.io_queue_rearm`](shared.md#io_queue_rearm) | arms again a registration the caller made with io_queue_watch |
| `duplicate_to` | `fun` | [`std.system.os.linux.shared.duplicate_to`](shared.md#duplicate_to) | makes the descriptor to name what from names, closing whatever to named before, in one step |
| `io_queue_unwatch` | `fun` | [`std.system.os.linux.shared.io_queue_unwatch`](shared.md#io_queue_unwatch) | remove a resource's registration from the queue |
| `io_queue_poll` | `fun` | [`std.system.os.linux.shared.io_queue_poll`](shared.md#io_queue_poll) | completions is also the kernel scratch buffer |
| `io_queue_wake` | `fun` | [`std.system.os.linux.shared.io_queue_wake`](shared.md#io_queue_wake) | nil is invalid use and a closed queue is EBADF on every platform |
| `io_queue_close` | `fun` | [`std.system.os.linux.shared.io_queue_close`](shared.md#io_queue_close) | close a queue's descriptors and mark it closed |
| `WatchPort` | `rec` | [`std.system.os.linux.shared.WatchPort`](shared.md#watchport) | a watcher: one inotify instance and the slots watching through it, held by its caller at a fixed address from watch_open to watch_close |
| `WatchSlot` | `rec` | [`std.system.os.linux.shared.WatchSlot`](shared.md#watchslot) | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| `watch_open` | `fun` | [`std.system.os.linux.shared.watch_open`](shared.md#watch_open) | open a watcher with no watches |
| `watch_close` | `fun` | [`std.system.os.linux.shared.watch_close`](shared.md#watch_close) | close a watcher, ending every watch added to it |
| `watch_waitable` | `fun` | [`std.system.os.linux.shared.watch_waitable`](shared.md#watch_waitable) | what a wait can watch beside others: readable once a notice can be read |
| `watch_attend` | `fun` | [`std.system.os.linux.shared.watch_attend`](shared.md#watch_attend) | have queue's wait return once the watcher has a notice to read |
| `watch_leave` | `fun` | [`std.system.os.linux.shared.watch_leave`](shared.md#watch_leave) | take the watcher off a queue watch_attend put it on |
| `watch_add` | `fun` | [`std.system.os.linux.shared.watch_add`](shared.md#watch_add) | watch what path names against dirfd, as kind says |
| `watch_drop` | `fun` | [`std.system.os.linux.shared.watch_drop`](shared.md#watch_drop) | end a watch, whose slot its caller may then release |
| `watch_read` | `fun` | [`std.system.os.linux.shared.watch_read`](shared.md#watch_read) | read the notices waiting, without waiting for one |
| `sock_set_rcvtimeo` | `fun` | [`std.system.os.linux.shared.sock_set_rcvtimeo`](shared.md#sock_set_rcvtimeo) | set the receive timeout on a socket |
| `DNS_HOSTS_PATH` | `val` | [`std.system.os.linux.shared.DNS_HOSTS_PATH`](shared.md#constants) | dns |
| `random_fill` | `fun` | [`std.system.os.linux.shared.random_fill`](shared.md#random_fill) | random |
| `thread_current_id` | `fun` | [`std.system.os.linux.shared.thread_current_id`](shared.md#thread_current_id) | threads |
| `thread_current_name` | `fun` | [`std.system.os.linux.shared.thread_current_name`](shared.md#thread_current_name) | read the calling thread's native diagnostic name |
| `thread_wait` | `fun` | [`std.system.os.linux.shared.thread_wait`](shared.md#thread_wait) | block until the value at addr changes from expected |
| `thread_wait_until` | `fun` | [`std.system.os.linux.shared.thread_wait_until`](shared.md#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| `thread_wake` | `fun` | [`std.system.os.linux.shared.thread_wake`](shared.md#thread_wake) | wake one thread blocked on a futex wait at addr |
| `clock_gettime` | `fun` | [`std.system.os.linux.shared.clock_gettime`](shared.md#clock_gettime) | time |
| `error_message` | `fun` | [`std.system.os.linux.shared.error_message`](shared.md#error_message) | errno |

