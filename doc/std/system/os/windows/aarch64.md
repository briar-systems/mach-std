[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **aarch64**

# std.system.os.windows.aarch64

aarch64-specific windows OS primitives

windows has no architecture-specific OS code, all Win32 API calls are
arch-independent. this module exists only for ISA dispatch and forwards
everything from shared.mach.

Source: [`src/system/os/windows/aarch64.mach`](../../../../../src/system/os/windows/aarch64.mach)

| Forwards | |
| :--- | :--- |
| [`stat_t`](#stat_t) | kernel ABI types |
| [`timespec`](#timespec), [`DirectoryCursor`](#directorycursor), [`DirectoryEntry`](#directoryentry), [`NativeEntry`](#nativeentry), [`DirectoryInitResult`](#directoryinitresult) | |
| [`separator`](#separator) | path |
| [`STDIN_FD`](#stdin_fd) | constants |
| [`STDOUT_FD`](#stdout_fd), [`STDERR_FD`](#stderr_fd), [`O_RDONLY`](#o_rdonly), [`O_WRONLY`](#o_wronly), [`O_RDWR`](#o_rdwr), [`O_CREAT`](#o_creat), [`O_EXCL`](#o_excl), [`O_TRUNC`](#o_trunc), [`O_APPEND`](#o_append), [`O_DIRECTORY`](#o_directory), [`AT_FDCWD`](#at_fdcwd), [`AT_SYMLINK_NOFOLLOW`](#at_symlink_nofollow), [`AT_REMOVEDIR`](#at_removedir) | |
| [`LOCK_SH`](#lock_sh) | advisory file-lock operations |
| [`LOCK_EX`](#lock_ex), [`LOCK_NB`](#lock_nb), [`LOCK_UN`](#lock_un), [`S_IFMT`](#s_ifmt), [`S_IFDIR`](#s_ifdir), [`S_IFREG`](#s_ifreg), [`S_IFLNK`](#s_iflnk), [`WNOHANG`](#wnohang), [`WUNTRACED`](#wuntraced), [`WCONTINUED`](#wcontinued), [`CLOCK_REALTIME`](#clock_realtime), [`CLOCK_MONOTONIC`](#clock_monotonic), [`EPERM`](#eperm), [`ENOENT`](#enoent), [`ESRCH`](#esrch), [`EINTR`](#eintr), [`EIO`](#eio), [`ENXIO`](#enxio), [`E2BIG`](#e2big), [`EBADF`](#ebadf), [`ECHILD`](#echild), [`EAGAIN`](#eagain), [`ENOMEM`](#enomem), [`EACCES`](#eacces), [`EFAULT`](#efault), [`EBUSY`](#ebusy), [`EEXIST`](#eexist), [`ENODEV`](#enodev), [`ENOTDIR`](#enotdir), [`EISDIR`](#eisdir), [`EINVAL`](#einval), [`ENFILE`](#enfile), [`EMFILE`](#emfile), [`ETXTBSY`](#etxtbsy), [`ENOSPC`](#enospc), [`EROFS`](#erofs), [`EPIPE`](#epipe), [`ENAMETOOLONG`](#enametoolong), [`ERANGE`](#erange), [`ENOTEMPTY`](#enotempty), [`ELOOP`](#eloop), [`ENOTSUP`](#enotsup), [`EINTR_MAX_RETRIES`](#eintr_max_retries) | |
| [`allocate`](#allocate) | memory |
| [`deallocate`](#deallocate), [`reallocate`](#reallocate), [`heap_region_base`](#heap_region_base), [`heap_region_extend`](#heap_region_extend), [`protect`](#protect), [`lock`](#lock), [`unlock`](#unlock), [`advise`](#advise), [`page_size`](#page_size), [`map_alignment`](#map_alignment), [`map_file`](#map_file), [`sync_file`](#sync_file), [`unmap_file`](#unmap_file) | |
| [`read`](#read) | filesystem |
| [`write`](#write), [`write_vector`](#write_vector), [`read_at`](#read_at), [`write_at`](#write_at), [`open`](#open), [`open_native`](#open_native), [`native_path`](#native_path), [`native_path_release`](#native_path_release), [`native_spelling`](#native_spelling), [`confined_path`](#confined_path), [`open_root_utf8`](#open_root_utf8), [`open_root_native`](#open_root_native), [`open_relative_utf8`](#open_relative_utf8), [`open_relative_native`](#open_relative_native), [`make_dir_utf8`](#make_dir_utf8), [`remove_file_utf8`](#remove_file_utf8), [`remove_dir_utf8`](#remove_dir_utf8), [`close`](#close), [`sync_fd`](#sync_fd), [`stat`](#stat), [`set_mode`](#set_mode), [`set_mode_at`](#set_mode_at), [`set_mode_at_native`](#set_mode_at_native), [`file_identity`](#file_identity), [`identity_at`](#identity_at), [`identity_at_native`](#identity_at_native), [`retain_identity_at`](#retain_identity_at), [`retain_identity_at_native`](#retain_identity_at_native), [`publication_capabilities`](#publication_capabilities), [`stat_path`](#stat_path), [`stat_path_native`](#stat_path_native), [`stat_mode`](#stat_mode), [`stat_birth`](#stat_birth), [`unlink`](#unlink), [`unlink_native`](#unlink_native), [`unlink_force`](#unlink_force), [`unlink_force_native`](#unlink_force_native), [`rename`](#rename), [`rename_native`](#rename_native), [`rename_relative_utf8`](#rename_relative_utf8), [`rename_relative_native`](#rename_relative_native), [`symlink`](#symlink), [`symlink_native`](#symlink_native), [`make_dir`](#make_dir), [`make_dir_native`](#make_dir_native), [`directory_init`](#directory_init), [`directory_next`](#directory_next), [`directory_next_native`](#directory_next_native), [`directory_refused_native`](#directory_refused_native), [`directory_dnit`](#directory_dnit), [`access`](#access), [`access_native`](#access_native), [`seek`](#seek), [`lock_fd`](#lock_fd) | |
| [`terminate`](#terminate) | process |
| [`abort`](#abort), [`terminate_child`](#terminate_child), [`terminate_group`](#terminate_group), [`probe_group`](#probe_group), [`process_watch`](#process_watch), [`process_unwatch`](#process_unwatch), [`spawn`](#spawn), [`spawn_grouped`](#spawn_grouped), [`spawn_in`](#spawn_in), [`spawn_redirected`](#spawn_redirected), [`spawn_redirected_grouped`](#spawn_redirected_grouped), [`spawn_redirected_in`](#spawn_redirected_in), [`spawn_redirected_in_grouped`](#spawn_redirected_in_grouped), [`spawn_native`](#spawn_native), [`spawn_in_native`](#spawn_in_native), [`spawn_redirected_native`](#spawn_redirected_native), [`spawn_redirected_in_native`](#spawn_redirected_in_native), [`spawn_redirected_in_grouped_native`](#spawn_redirected_in_grouped_native), [`spawn_command_line`](#spawn_command_line), [`getpid`](#getpid), [`pipe`](#pipe), [`ignore_sigpipe`](#ignore_sigpipe), [`sleep`](#sleep), [`cpu_count`](#cpu_count), [`cpu_features`](#cpu_features), [`cpu_dit`](#cpu_dit), [`thread_affinity`](#thread_affinity), [`set_thread_affinity`](#set_thread_affinity), [`thread_priority`](#thread_priority), [`set_thread_priority`](#set_thread_priority), [`getcwd`](#getcwd), [`getcwd_native`](#getcwd_native), [`executable_path_native`](#executable_path_native), [`getenv`](#getenv), [`executable_path`](#executable_path), [`getenv_native`](#getenv_native), [`temp_dir`](#temp_dir), [`temp_dir_native`](#temp_dir_native), [`environ_native`](#environ_native), [`wait`](#wait), [`wait_pid`](#wait_pid), [`ProcessStatus`](#processstatus), [`FileLimit`](#filelimit), [`MemoryLimit`](#memorylimit), [`LIMIT_UNLIMITED`](#limit_unlimited), [`open_file_limit`](#open_file_limit), [`set_open_file_limit`](#set_open_file_limit), [`locked_memory_limit`](#locked_memory_limit), [`ProcessWaitError`](#processwaiterror), [`WaitResult`](#waitresult), [`PROCESS_OP_WAIT`](#process_op_wait), [`PROCESS_OP_STATUS`](#process_op_status), [`PROCESS_OP_CLOSE`](#process_op_close), [`PROCESS_OP_SPAWN`](#process_op_spawn), [`PROCESS_OP_READ`](#process_op_read), [`PROCESS_OP_PIPE`](#process_op_pipe), [`PROCESS_OP_TERMINATE`](#process_op_terminate), [`PROCESS_EXITED`](#process_exited), [`PROCESS_SIGNALED`](#process_signaled), [`PROCESS_STOPPED`](#process_stopped), [`PROCESS_CONTINUED`](#process_continued) | |
| [`AF_INET`](#af_inet) | sockets |
| [`SOCK_STREAM`](#sock_stream), [`SOCK_DGRAM`](#sock_dgram), [`SOL_SOCKET`](#sol_socket), [`SO_UNSUPPORTED`](#so_unsupported), [`SO_REUSEADDR`](#so_reuseaddr), [`SO_REUSEPORT`](#so_reuseport), [`SO_EXCLUSIVEADDRUSE`](#so_exclusiveaddruse), [`SO_KEEPALIVE`](#so_keepalive), [`SO_SNDBUF`](#so_sndbuf), [`SO_RCVBUF`](#so_rcvbuf), [`SO_LINGER`](#so_linger), [`SO_RCVTIMEO`](#so_rcvtimeo), [`IPPROTO_IP`](#ipproto_ip), [`IPPROTO_TCP`](#ipproto_tcp), [`IPPROTO_IPV6`](#ipproto_ipv6), [`IP_TOS`](#ip_tos), [`IPV6_V6ONLY`](#ipv6_v6only), [`IPV6_TCLASS`](#ipv6_tclass), [`TCP_NODELAY`](#tcp_nodelay), [`TCP_KEEPIDLE`](#tcp_keepidle), [`TCP_KEEPINTVL`](#tcp_keepintvl), [`TCP_KEEPCNT`](#tcp_keepcnt), [`TCP_FASTOPEN`](#tcp_fastopen), [`SHUT_RD`](#shut_rd), [`SHUT_WR`](#shut_wr), [`SHUT_RDWR`](#shut_rdwr), [`SOCKADDR_IN_SIZE`](#sockaddr_in_size), [`sock_send`](#sock_send), [`sock_recv`](#sock_recv), [`sock_close`](#sock_close), [`sock_create`](#sock_create), [`sock_create_flags`](#sock_create_flags), [`sock_bind`](#sock_bind), [`sock_listen`](#sock_listen), [`sock_accept`](#sock_accept), [`sock_accept_flags`](#sock_accept_flags), [`sock_connect`](#sock_connect), [`sock_sendto`](#sock_sendto), [`sock_recvfrom`](#sock_recvfrom), [`sock_shutdown`](#sock_shutdown), [`sock_setopt`](#sock_setopt), [`sock_getopt`](#sock_getopt), [`sock_local_addr`](#sock_local_addr), [`sock_remote_addr`](#sock_remote_addr), [`sock_inheritable`](#sock_inheritable), [`sock_set_nonblocking`](#sock_set_nonblocking), [`sock_connect_begin`](#sock_connect_begin), [`sock_connect_poll`](#sock_connect_poll), [`CONNECT_PENDING`](#connect_pending), [`local_endpoint_identity`](#local_endpoint_identity), [`local_endpoint_path`](#local_endpoint_path), [`IO_EVENT_READ`](#io_event_read), [`IO_EVENT_WRITE`](#io_event_write), [`IO_EVENT_ERROR`](#io_event_error), [`IO_EVENT_HANGUP`](#io_event_hangup), [`IO_EVENT_WAKE`](#io_event_wake), [`IoCompletion`](#iocompletion), [`io_queue_create`](#io_queue_create), [`io_queue_attach`](#io_queue_attach), [`io_queue_detach`](#io_queue_detach), [`io_queue_poll`](#io_queue_poll), [`io_queue_restore`](#io_queue_restore), [`io_queue_wait`](#io_queue_wait), [`io_queue_wake`](#io_queue_wake), [`io_queue_close`](#io_queue_close), [`io_queue_cancel`](#io_queue_cancel), [`sock_async_accept`](#sock_async_accept), [`sock_async_connect`](#sock_async_connect), [`sock_async_receive`](#sock_async_receive), [`sock_async_send`](#sock_async_send), [`sock_async_receive_message`](#sock_async_receive_message), [`sock_pending_bytes`](#sock_pending_bytes), [`sock_receive_message_ready`](#sock_receive_message_ready), [`sock_async_send_message`](#sock_async_send_message), [`sock_async_result`](#sock_async_result), [`sock_accept_context`](#sock_accept_context), [`sock_connect_context`](#sock_connect_context), [`sock_set_rcvtimeo`](#sock_set_rcvtimeo) | |
| [`DNS_HOSTS_PATH`](#dns_hosts_path) | dns |
| [`random_fill`](#random_fill) | random |
| [`thread_spawn`](#thread_spawn) | threads |
| [`thread_join`](#thread_join), [`thread_detach`](#thread_detach), [`thread_current_id`](#thread_current_id), [`thread_current_name`](#thread_current_name), [`thread_wait`](#thread_wait), [`thread_wait_until`](#thread_wait_until), [`thread_wake`](#thread_wake), [`thread_block`](#thread_block), [`thread_block_enter`](#thread_block_enter), [`thread_exit_wipe`](#thread_exit_wipe), [`stack_bounds`](#stack_bounds) | |
| [`running_under_wine`](#running_under_wine) | runtime environment |
| [`clock_gettime`](#clock_gettime) | time |
| [`error_message`](#error_message) | errno |

---

## Forwards

### stat_t

Forwards [`std.system.os.windows.shared.stat_t`](shared.md#stat_t).

```mach
pub rec stat_t {
    st_dev:        u64;
    st_ino:        u64;
    st_nlink:      u64;
    st_mode:       u32;
    st_uid:        u32;
    st_gid:        u32;
    pad0:          i32;
    st_rdev:       u64;
    st_size:       i64;
    st_blksize:    i64;
    st_blocks:     i64;
    st_atime:      i64;
    st_atime_nsec: i64;
    st_mtime:      i64;
    st_mtime_nsec: i64;
    st_ctime:      i64;
    st_ctime_nsec: i64;
    _reserved0:    i64;
    _reserved1:    i64;
    _reserved2:    i64;
}
```

kernel ABI types

### timespec

Forwards [`std.system.os.windows.shared.timespec`](shared.md#timespec).

```mach
pub rec timespec {
    tv_sec:  i64;
    tv_nsec: i64;
}
```

a time as clock_gettime reports it

### DirectoryCursor

Forwards [`std.system.os.windows.shared.DirectoryCursor`](shared.md#directorycursor).

```mach
pub rec DirectoryCursor {
    address:         usize;
    fd:              i32;
    active:          bool;
    ended:           bool;
    error:           i64;
    buffer:          ptr;
    capacity:        usize;
    native_capacity: usize;
    procedure:       ptr;
    entry_units:     usize;
    entry_type:      u8;
    refused:         bool;
}
```

the current entry's units are kept, terminated, just past the native area,
and its UTF-8 spelling past them

### DirectoryEntry

Forwards [`std.system.os.windows.shared.DirectoryEntry`](shared.md#directoryentry).

```mach
pub rec DirectoryEntry {
    name:      str;
    length:    usize;
    type_hint: u8;
}
```

the name is borrowed until the next cursor operation, including eof or failure

### NativeEntry

Forwards [`std.system.os.windows.shared.NativeEntry`](shared.md#nativeentry).

```mach
pub rec NativeEntry {
    name:      *Unit;
    length:    usize;
    type_hint: u8;
}
```

a directory entry in native units, borrowed until the next cursor
operation like a DirectoryEntry

### DirectoryInitResult

Forwards [`std.system.os.windows.shared.DirectoryInitResult`](shared.md#directoryinitresult).

```mach
pub rec DirectoryInitResult {
    code:         i64;
    cleanup_code: i64;
}
```

initialization failure and failed duplicate cleanup remain independent

### separator

Forwards [`std.system.os.windows.shared.separator`](shared.md#constants).

```mach
pub val separator: u8 = '\\'
```

path

### STDIN_FD

Forwards [`std.system.os.windows.shared.STDIN_FD`](shared.md#constants).

```mach
pub val STDIN_FD:  i32 = 0
```

constants

### STDOUT_FD

Forwards [`std.system.os.windows.shared.STDOUT_FD`](shared.md#constants).

```mach
pub val STDOUT_FD: i32 = 1
```

### STDERR_FD

Forwards [`std.system.os.windows.shared.STDERR_FD`](shared.md#constants).

```mach
pub val STDERR_FD: i32 = 2
```

### O_RDONLY

Forwards [`std.system.os.windows.shared.O_RDONLY`](shared.md#constants).

```mach
pub val O_RDONLY:    i32 = 0
```

### O_WRONLY

Forwards [`std.system.os.windows.shared.O_WRONLY`](shared.md#constants).

```mach
pub val O_WRONLY:    i32 = 1
```

### O_RDWR

Forwards [`std.system.os.windows.shared.O_RDWR`](shared.md#constants).

```mach
pub val O_RDWR:      i32 = 2
```

### O_CREAT

Forwards [`std.system.os.windows.shared.O_CREAT`](shared.md#constants).

```mach
pub val O_CREAT:     i32 = 0x100
```

### O_EXCL

Forwards [`std.system.os.windows.shared.O_EXCL`](shared.md#constants).

```mach
pub val O_EXCL:      i32 = 0x200
```

### O_TRUNC

Forwards [`std.system.os.windows.shared.O_TRUNC`](shared.md#constants).

```mach
pub val O_TRUNC:     i32 = 0x400
```

### O_APPEND

Forwards [`std.system.os.windows.shared.O_APPEND`](shared.md#constants).

```mach
pub val O_APPEND:    i32 = 0x800
```

### O_DIRECTORY

Forwards [`std.system.os.windows.shared.O_DIRECTORY`](shared.md#constants).

```mach
pub val O_DIRECTORY: i32 = 0x10000
```

### AT_FDCWD

Forwards [`std.system.os.windows.shared.AT_FDCWD`](shared.md#constants).

```mach
pub val AT_FDCWD:            i32 = -100
```

### AT_SYMLINK_NOFOLLOW

Forwards [`std.system.os.windows.shared.AT_SYMLINK_NOFOLLOW`](shared.md#constants).

```mach
pub val AT_SYMLINK_NOFOLLOW: i32 = 0x0100
```

### AT_REMOVEDIR

Forwards [`std.system.os.windows.shared.AT_REMOVEDIR`](shared.md#constants).

```mach
pub val AT_REMOVEDIR:        i32 = 0x0200
```

### LOCK_SH

Forwards [`std.system.os.windows.shared.LOCK_SH`](shared.md#constants).

```mach
pub val LOCK_SH: i32 = 1
```

advisory file-lock operations

### LOCK_EX

Forwards [`std.system.os.windows.shared.LOCK_EX`](shared.md#constants).

```mach
pub val LOCK_EX: i32 = 2
```

### LOCK_NB

Forwards [`std.system.os.windows.shared.LOCK_NB`](shared.md#constants).

```mach
pub val LOCK_NB: i32 = 4
```

### LOCK_UN

Forwards [`std.system.os.windows.shared.LOCK_UN`](shared.md#constants).

```mach
pub val LOCK_UN: i32 = 8
```

### S_IFMT

Forwards [`std.system.os.windows.shared.S_IFMT`](shared.md#constants).

```mach
pub val S_IFMT:  u32 = 0o170000
```

### S_IFDIR

Forwards [`std.system.os.windows.shared.S_IFDIR`](shared.md#constants).

```mach
pub val S_IFDIR: u32 = 0o040000
```

### S_IFREG

Forwards [`std.system.os.windows.shared.S_IFREG`](shared.md#constants).

```mach
pub val S_IFREG: u32 = 0o100000
```

### S_IFLNK

Forwards [`std.system.os.windows.shared.S_IFLNK`](shared.md#constants).

```mach
pub val S_IFLNK: u32 = 0o120000
```

### WNOHANG

Forwards [`std.system.os.windows.shared.WNOHANG`](shared.md#constants).

```mach
pub val WNOHANG:    i32 = 1
```

### WUNTRACED

Forwards [`std.system.os.windows.shared.WUNTRACED`](shared.md#constants).

```mach
pub val WUNTRACED:  i32 = 2
```

### WCONTINUED

Forwards [`std.system.os.windows.shared.WCONTINUED`](shared.md#constants).

```mach
pub val WCONTINUED: i32 = 8
```

### CLOCK_REALTIME

Forwards [`std.system.os.windows.shared.CLOCK_REALTIME`](shared.md#constants).

```mach
pub val CLOCK_REALTIME:  i32 = 0
```

### CLOCK_MONOTONIC

Forwards [`std.system.os.windows.shared.CLOCK_MONOTONIC`](shared.md#constants).

```mach
pub val CLOCK_MONOTONIC: i32 = 1
```

### EPERM

Forwards [`std.system.os.windows.shared.EPERM`](shared.md#constants).

```mach
pub val EPERM:        i64 = -1
```

### ENOENT

Forwards [`std.system.os.windows.shared.ENOENT`](shared.md#constants).

```mach
pub val ENOENT:       i64 = -2
```

### ESRCH

Forwards [`std.system.os.windows.shared.ESRCH`](shared.md#constants).

```mach
pub val ESRCH:        i64 = -3
```

### EINTR

Forwards [`std.system.os.windows.shared.EINTR`](shared.md#constants).

```mach
pub val EINTR:        i64 = -4
```

### EIO

Forwards [`std.system.os.windows.shared.EIO`](shared.md#constants).

```mach
pub val EIO:          i64 = -5
```

### ENXIO

Forwards [`std.system.os.windows.shared.ENXIO`](shared.md#constants).

```mach
pub val ENXIO:        i64 = -6
```

### E2BIG

Forwards [`std.system.os.windows.shared.E2BIG`](shared.md#constants).

```mach
pub val E2BIG:        i64 = -7
```

### EBADF

Forwards [`std.system.os.windows.shared.EBADF`](shared.md#constants).

```mach
pub val EBADF:        i64 = -9
```

### ECHILD

Forwards [`std.system.os.windows.shared.ECHILD`](shared.md#constants).

```mach
pub val ECHILD:       i64 = -10
```

### EAGAIN

Forwards [`std.system.os.windows.shared.EAGAIN`](shared.md#constants).

```mach
pub val EAGAIN:       i64 = -11
```

### ENOMEM

Forwards [`std.system.os.windows.shared.ENOMEM`](shared.md#constants).

```mach
pub val ENOMEM:       i64 = -12
```

### EACCES

Forwards [`std.system.os.windows.shared.EACCES`](shared.md#constants).

```mach
pub val EACCES:       i64 = -13
```

### EFAULT

Forwards [`std.system.os.windows.shared.EFAULT`](shared.md#constants).

```mach
pub val EFAULT:       i64 = -14
```

### EBUSY

Forwards [`std.system.os.windows.shared.EBUSY`](shared.md#constants).

```mach
pub val EBUSY:        i64 = -16
```

### EEXIST

Forwards [`std.system.os.windows.shared.EEXIST`](shared.md#constants).

```mach
pub val EEXIST:       i64 = -17
```

### ENODEV

Forwards [`std.system.os.windows.shared.ENODEV`](shared.md#constants).

```mach
pub val ENODEV:       i64 = -19
```

### ENOTDIR

Forwards [`std.system.os.windows.shared.ENOTDIR`](shared.md#constants).

```mach
pub val ENOTDIR:      i64 = -20
```

### EISDIR

Forwards [`std.system.os.windows.shared.EISDIR`](shared.md#constants).

```mach
pub val EISDIR:       i64 = -21
```

### EINVAL

Forwards [`std.system.os.windows.shared.EINVAL`](shared.md#constants).

```mach
pub val EINVAL:       i64 = -22
```

### ENFILE

Forwards [`std.system.os.windows.shared.ENFILE`](shared.md#constants).

```mach
pub val ENFILE:       i64 = -23
```

### EMFILE

Forwards [`std.system.os.windows.shared.EMFILE`](shared.md#constants).

```mach
pub val EMFILE:       i64 = -24
```

### ETXTBSY

Forwards [`std.system.os.windows.shared.ETXTBSY`](shared.md#constants).

```mach
pub val ETXTBSY:      i64 = -26
```

### ENOSPC

Forwards [`std.system.os.windows.shared.ENOSPC`](shared.md#constants).

```mach
pub val ENOSPC:       i64 = -28
```

### EROFS

Forwards [`std.system.os.windows.shared.EROFS`](shared.md#constants).

```mach
pub val EROFS:        i64 = -30
```

### EPIPE

Forwards [`std.system.os.windows.shared.EPIPE`](shared.md#constants).

```mach
pub val EPIPE:        i64 = -32
```

### ENAMETOOLONG

Forwards [`std.system.os.windows.shared.ENAMETOOLONG`](shared.md#constants).

```mach
pub val ENAMETOOLONG: i64 = -36
```

### ERANGE

Forwards [`std.system.os.windows.shared.ERANGE`](shared.md#constants).

```mach
pub val ERANGE:       i64 = -34
```

### ENOTEMPTY

Forwards [`std.system.os.windows.shared.ENOTEMPTY`](shared.md#constants).

```mach
pub val ENOTEMPTY:    i64 = -39
```

### ELOOP

Forwards [`std.system.os.windows.shared.ELOOP`](shared.md#constants).

```mach
pub val ELOOP:        i64 = -40
```

### ENOTSUP

Forwards [`std.system.os.windows.shared.ENOTSUP`](shared.md#constants).

```mach
pub val ENOTSUP:      i64 = -95
```

### EINTR_MAX_RETRIES

Forwards [`std.system.os.windows.shared.EINTR_MAX_RETRIES`](shared.md#constants).

```mach
pub val EINTR_MAX_RETRIES: usize = 8
```

### allocate

Forwards [`std.system.os.windows.shared.allocate`](shared.md#allocate).

```mach
pub fun allocate(size: usize) ptr
```

memory

### deallocate

Forwards [`std.system.os.windows.shared.deallocate`](shared.md#deallocate).

```mach
pub fun deallocate(p: ptr, size: usize) i64
```

release pages allocate returned

### reallocate

Forwards [`std.system.os.windows.shared.reallocate`](shared.md#reallocate).

```mach
pub fun reallocate(p: ptr, old_size: usize, new_size: usize) ptr
```

move an allocation into fresh pages of a new size, copying what fits

### heap_region_base

Forwards [`std.system.os.windows.shared.heap_region_base`](shared.md#heap_region_base).

```mach
pub fun heap_region_base() usize
```

the current end of the heap region, reserving the region on first use

### heap_region_extend

Forwards [`std.system.os.windows.shared.heap_region_extend`](shared.md#heap_region_extend).

```mach
pub fun heap_region_extend(addr: usize) usize
```

commit the heap region up to addr

### protect

Forwards [`std.system.os.windows.shared.protect`](shared.md#protect).

```mach
pub fun protect(p: ptr, size: usize, prot: u32) i64
```

change the protection of a range of pages

### lock

Forwards [`std.system.os.windows.shared.lock`](shared.md#lock).

```mach
pub fun lock(p: ptr, size: usize) i64
```

keep a range of pages resident with VirtualLock, growing the process working
set when the default quota is reached

### unlock

Forwards [`std.system.os.windows.shared.unlock`](shared.md#unlock).

```mach
pub fun unlock(p: ptr, size: usize) i64
```

release a range lock took

### advise

Forwards [`std.system.os.windows.shared.advise`](shared.md#advise).

```mach
pub fun advise(p: ptr, size: usize, advice: u32) i64
```

accept a memory usage hint, which windows does not act on

### page_size

Forwards [`std.system.os.windows.shared.page_size`](shared.md#page_size).

```mach
pub fun page_size() usize
```

the page size, a fixed 4096

### map_alignment

Forwards [`std.system.os.windows.shared.map_alignment`](shared.md#map_alignment).

```mach
pub fun map_alignment() usize
```

the alignment map_file requires of an offset, the 64 KiB allocation granularity
MapViewOfFile demands

### map_file

Forwards [`std.system.os.windows.shared.map_file`](shared.md#map_file).

```mach
pub fun map_file(fd: i32, offset: usize, size: usize, prot: u32) ptr
```

map a file descriptor into memory via CreateFileMapping + MapViewOfFile

### sync_file

Forwards [`std.system.os.windows.shared.sync_file`](shared.md#sync_file).

```mach
pub fun sync_file(p: ptr, size: usize) i64
```

flush a memory-mapped region to its backing file via FlushViewOfFile

### unmap_file

Forwards [`std.system.os.windows.shared.unmap_file`](shared.md#unmap_file).

```mach
pub fun unmap_file(p: ptr, size: usize) i64
```

unmap a view map_file returned

### read

Forwards [`std.system.os.windows.shared.read`](shared.md#read).

```mach
pub fun read(fd: i32, buf: *u8, count: usize) i64
```

filesystem

### write

Forwards [`std.system.os.windows.shared.write`](shared.md#write).

```mach
pub fun write(fd: i32, buf: *u8, count: usize) i64
```

write up to count bytes at the file pointer

### write_vector

Forwards [`std.system.os.windows.shared.write_vector`](shared.md#write_vector).

```mach
pub fun write_vector(fd: i32, vectors: *std.system.os.shared.IoVector, count: usize) i64
```

write several buffers in order: windows has no gather write for consoles and
pipes, so the pieces are joined in a stack buffer and each full buffer is one
write, a long piece taking as many as it fills

### read_at

Forwards [`std.system.os.windows.shared.read_at`](shared.md#read_at).

```mach
pub fun read_at(fd: i32, buffer: *u8, count: usize, offset: u64) i64
```

read at an offset without moving the descriptor's file pointer

### write_at

Forwards [`std.system.os.windows.shared.write_at`](shared.md#write_at).

```mach
pub fun write_at(fd: i32, buffer: *u8, count: usize, offset: u64) i64
```

write at an offset without moving the descriptor's file pointer

### open

Forwards [`std.system.os.windows.shared.open`](shared.md#open).

```mach
pub fun open(dirfd: i32, path: *u8, flags: i32, mode: i32) i64
```

open_native for a UTF-8 path, converted once

### open_native

Forwards [`std.system.os.windows.shared.open_native`](shared.md#open_native).

```mach
pub fun open_native(dirfd: i32, path: *u16, flags: i32, mode: i32) i64
```

open a nul-terminated UTF-16 path as given: the units reach the W APIs
unchanged, so a name holding an unpaired surrogate opens what it names

### native_path

Forwards [`std.system.os.windows.shared.native_path`](shared.md#native_path).

```mach
pub fun native_path(path: *u8, out: *std.system.os.shared.NativePath) i64
```

convert a UTF-8 path once into an owned native path, as every UTF-8
primitive does, for a caller that walks the name itself

### native_path_release

Forwards [`std.system.os.windows.shared.native_path_release`](shared.md#native_path_release).

```mach
pub fun native_path_release(path: *std.system.os.shared.NativePath)
```

release what native_path or confined_path converted, leaving path empty

### native_spelling

Forwards [`std.system.os.windows.shared.native_spelling`](shared.md#native_spelling).

```mach
pub fun native_spelling(name: *u16, length: usize, out: *u8, capacity: usize) i64
```

a name in UTF-16 units spelled in UTF-8 through the one converter, not
terminated: the byte count written, or measured when out is nil, EINVAL for
a name with no UTF-8 spelling, or ERANGE when out is too small

### confined_path

Forwards [`std.system.os.windows.shared.confined_path`](shared.md#confined_path).

```mach
pub fun confined_path(path: *u8, out: *std.system.os.shared.NativePath) i64
```

a confined path, walked a component at a time, converted once: a path over
the converter's limit is ENAMETOOLONG, as each of its components would be

### open_root_utf8

Forwards [`std.system.os.windows.shared.open_root_utf8`](shared.md#open_root_utf8).

```mach
pub fun open_root_utf8(path: *u8) i64
```

open_root_native for a UTF-8 path, converted once

### open_root_native

Forwards [`std.system.os.windows.shared.open_root_native`](shared.md#open_root_native).

```mach
pub fun open_root_native(path: *u16) i64
```

open a directory by a wide path, resolved by the W API

### open_relative_utf8

Forwards [`std.system.os.windows.shared.open_relative_utf8`](shared.md#open_relative_utf8).

```mach
pub fun open_relative_utf8(dirfd: i32, path: *u8, path_length: usize, flags: i32, mode: i32) i64
```

open one utf-8 component from a pinned directory descriptor

### open_relative_native

Forwards [`std.system.os.windows.shared.open_relative_native`](shared.md#open_relative_native).

```mach
pub fun open_relative_native(dirfd: i32, name: *u16, name_length: usize, flags: i32, mode: i32) i64
```

open one wide component from a pinned directory descriptor

### make_dir_utf8

Forwards [`std.system.os.windows.shared.make_dir_utf8`](shared.md#make_dir_utf8).

```mach
pub fun make_dir_utf8(path: *u8) i64
```

make a directory at a UTF-8 path with mode 0o777, which keeps the inherited
access control

### remove_file_utf8

Forwards [`std.system.os.windows.shared.remove_file_utf8`](shared.md#remove_file_utf8).

```mach
pub fun remove_file_utf8(path: *u8) i64
```

delete the file a UTF-8 path names, through DeleteFileW

### remove_dir_utf8

Forwards [`std.system.os.windows.shared.remove_dir_utf8`](shared.md#remove_dir_utf8).

```mach
pub fun remove_dir_utf8(path: *u8) i64
```

remove the empty directory a UTF-8 path names, through RemoveDirectoryW

### close

Forwards [`std.system.os.windows.shared.close`](shared.md#close).

```mach
pub fun close(fd: i32) i64
```

close a descriptor and its handle

### sync_fd

Forwards [`std.system.os.windows.shared.sync_fd`](shared.md#sync_fd).

```mach
pub fun sync_fd(fd: i32) i64
```

flush file data or ntfs directory metadata through the pinned object
other windows filesystems cannot certify directory persistence and return enotsup

### stat

Forwards [`std.system.os.windows.shared.stat`](shared.md#stat).

```mach
pub fun stat(fd: i32, st: *stat_t) i64
```

read the metadata of the object fd holds

### set_mode

Forwards [`std.system.os.windows.shared.set_mode`](shared.md#set_mode).

```mach
pub fun set_mode(fd: i32, mode: i32) i64
```

an owner-only mode is enforced with a protected dacl granting only the
current user, who also becomes the owner. any other mode has no faithful
windows form, since access control has no group or other split, so it
returns ENOTSUP and leaves the object unchanged

### set_mode_at

Forwards [`std.system.os.windows.shared.set_mode_at`](shared.md#set_mode_at).

```mach
pub fun set_mode_at(dirfd: i32, name: *u8, mode: i32) i64
```

the same mapping as set_mode, for the object named relative to dirfd. a
reparse point is refused rather than followed

### set_mode_at_native

Forwards [`std.system.os.windows.shared.set_mode_at_native`](shared.md#set_mode_at_native).

```mach
pub fun set_mode_at_native(dirfd: i32, name: *u16, mode: i32) i64
```

set_mode_at for a nul-terminated UTF-16 name, the units unchanged

### file_identity

Forwards [`std.system.os.windows.shared.file_identity`](shared.md#file_identity).

```mach
pub fun file_identity(fd: i32, out: *std.system.file_identity.Identity) i64
```

the identity of the object fd holds, as handle_identity takes it

### identity_at

Forwards [`std.system.os.windows.shared.identity_at`](shared.md#identity_at).

```mach
pub fun identity_at(dirfd: i32, path: *u8, out: *std.system.file_identity.Identity) i64
```

identity_at_native for a UTF-8 path, converted once

### identity_at_native

Forwards [`std.system.os.windows.shared.identity_at_native`](shared.md#identity_at_native).

```mach
pub fun identity_at_native(dirfd: i32, path: *u16, out: *std.system.file_identity.Identity) i64
```

identity_at for a nul-terminated UTF-16 name, the units unchanged

### retain_identity_at

Forwards [`std.system.os.windows.shared.retain_identity_at`](shared.md#retain_identity_at).

```mach
pub fun retain_identity_at(dirfd: i32, path: *u8, access: std.system.file_identity.Access, out: *std.system.file_identity.Identity) i64
```

retain_identity_at_native for a UTF-8 path, converted once

### retain_identity_at_native

Forwards [`std.system.os.windows.shared.retain_identity_at_native`](shared.md#retain_identity_at_native).

```mach
pub fun retain_identity_at_native(dirfd: i32, path: *u16, access: std.system.file_identity.Access, out: *std.system.file_identity.Identity) i64
```

retain_identity_at for a nul-terminated UTF-16 name, the units unchanged

### publication_capabilities

Forwards [`std.system.os.windows.shared.publication_capabilities`](shared.md#publication_capabilities).

```mach
pub fun publication_capabilities(fd: i32) i64
```

the publication guarantees the volume holding fd gives: all three on a local
ntfs volume with posix unlink and rename, claims alone on another local ntfs
or refs volume, and none on a remote or other volume

### stat_path

Forwards [`std.system.os.windows.shared.stat_path`](shared.md#stat_path).

```mach
pub fun stat_path(dirfd: i32, path: *u8, st: *stat_t, flags: i32) i64
```

stat_path_native for a UTF-8 path, converted once

### stat_path_native

Forwards [`std.system.os.windows.shared.stat_path_native`](shared.md#stat_path_native).

```mach
pub fun stat_path_native(dirfd: i32, path: *u16, st: *stat_t, flags: i32) i64
```

stat_path for a nul-terminated UTF-16 name, the units unchanged

### stat_mode

Forwards [`std.system.os.windows.shared.stat_mode`](shared.md#stat_mode).

```mach
pub fun stat_mode(st: *stat_t) u32
```

read the type/permission bits from a filled stat buffer as a 32-bit word

st_mode is 32-bit in the synthesized windows stat_t; the accessor exists so
portable callers read the mode uniformly across platforms (darwin's is 16-bit).

### stat_birth

Forwards [`std.system.os.windows.shared.stat_birth`](shared.md#stat_birth).

```mach
pub fun stat_birth(st: *stat_t, sec: *i64, nsec: *i64) bool
```

the birth time of a stat record, which stat fills from ftCreationTime

### unlink

Forwards [`std.system.os.windows.shared.unlink`](shared.md#unlink).

```mach
pub fun unlink(dirfd: i32, path: *u8, flags: i32) i64
```

unlink_native for a UTF-8 path, converted once

### unlink_native

Forwards [`std.system.os.windows.shared.unlink_native`](shared.md#unlink_native).

```mach
pub fun unlink_native(dirfd: i32, path: *u16, flags: i32) i64
```

remove a nul-terminated UTF-16 path as given, the units unchanged

### unlink_force

Forwards [`std.system.os.windows.shared.unlink_force`](shared.md#unlink_force).

```mach
pub fun unlink_force(dirfd: i32, path: *u8, flags: i32) i64
```

unlink a UTF-8 path relative to a directory descriptor, overriding the
read-only attribute where the volume has posix delete semantics

### unlink_force_native

Forwards [`std.system.os.windows.shared.unlink_force_native`](shared.md#unlink_force_native).

```mach
pub fun unlink_force_native(dirfd: i32, path: *u16, flags: i32) i64
```

unlink_force for a nul-terminated UTF-16 name, the units unchanged

### rename

Forwards [`std.system.os.windows.shared.rename`](shared.md#rename).

```mach
pub fun rename(olddir: i32, oldpath: *u8, newdir: i32, newpath: *u8) i64
```

rename_native for UTF-8 paths, each converted once

### rename_native

Forwards [`std.system.os.windows.shared.rename_native`](shared.md#rename_native).

```mach
pub fun rename_native(olddir: i32, oldpath: *u16, newdir: i32, newpath: *u16) i64
```

rename for nul-terminated UTF-16 names, the units unchanged

### rename_relative_utf8

Forwards [`std.system.os.windows.shared.rename_relative_utf8`](shared.md#rename_relative_utf8).

```mach
pub fun rename_relative_utf8(olddir: i32, oldpath: *u8, oldpath_length: usize, newdir: i32, newpath: *u8, newpath_length: usize) i64
```

rename_relative_native for UTF-8 components, each converted once

### rename_relative_native

Forwards [`std.system.os.windows.shared.rename_relative_native`](shared.md#rename_relative_native).

```mach
pub fun rename_relative_native(olddir: i32, old_name: *u16, old_length: usize, newdir: i32, new_name: *u16, new_length: usize) i64
```

rename one wide component to another between pinned directory descriptors

### symlink

Forwards [`std.system.os.windows.shared.symlink`](shared.md#symlink).

```mach
pub fun symlink(target: *u8, linkpath: *u8) i64
```

relative targets remain relative, with native separators in the reparse data

### symlink_native

Forwards [`std.system.os.windows.shared.symlink_native`](shared.md#symlink_native).

```mach
pub fun symlink_native(target: *u16, linkpath: *u16) i64
```

symlink for nul-terminated UTF-16 names, the units unchanged. the target is
copied, since its separators are made native in the copy

### make_dir

Forwards [`std.system.os.windows.shared.make_dir`](shared.md#make_dir).

```mach
pub fun make_dir(dirfd: i32, path: *u8, mode: i32) i64
```

make_dir_native for a UTF-8 path, converted once

### make_dir_native

Forwards [`std.system.os.windows.shared.make_dir_native`](shared.md#make_dir_native).

```mach
pub fun make_dir_native(dirfd: i32, path: *u16, mode: i32) i64
```

make_dir for a nul-terminated UTF-16 name, the units unchanged

### directory_init

Forwards [`std.system.os.windows.shared.directory_init`](shared.md#directory_init).

```mach
pub fun directory_init(out: *DirectoryCursor, fd: i32) DirectoryInitResult
```

fd and its aliases lend exclusive enumeration and seek access until close

### directory_next

Forwards [`std.system.os.windows.shared.directory_next`](shared.md#directory_next).

```mach
pub fun directory_next(cursor: *DirectoryCursor, out: *DirectoryEntry) i64
```

the next entry spelled in UTF-8, converted once from the native entry. an
entry with no UTF-8 spelling is refused by itself: the converter's EINVAL,
out untouched, the native name kept for directory_refused_native, and the
next call goes on to the following entry

### directory_next_native

Forwards [`std.system.os.windows.shared.directory_next_native`](shared.md#directory_next_native).

```mach
pub fun directory_next_native(cursor: *DirectoryCursor, out: *NativeEntry) i64
```

the next entry in UTF-16 units as the kernel gives it, so a name holding an
unpaired surrogate is yielded like any other

### directory_refused_native

Forwards [`std.system.os.windows.shared.directory_refused_native`](shared.md#directory_refused_native).

```mach
pub fun directory_refused_native(cursor: *DirectoryCursor, out: *NativeEntry) i64
```

the entry the last directory_next refused for having no UTF-8 spelling, in
native units and borrowed like an entry: 1 with out filled, or 0 when the
last call refused nothing

### directory_dnit

Forwards [`std.system.os.windows.shared.directory_dnit`](shared.md#directory_dnit).

```mach
pub fun directory_dnit(cursor: *DirectoryCursor) i64
```

consumes the owner, including when native release reports failure

### access

Forwards [`std.system.os.windows.shared.access`](shared.md#access).

```mach
pub fun access(dirfd: i32, path: *u8, mode: i32, flags: i32) i64
```

check a UTF-8 path relative to dirfd by reading it as stat_path does

### access_native

Forwards [`std.system.os.windows.shared.access_native`](shared.md#access_native).

```mach
pub fun access_native(dirfd: i32, path: *u16, mode: i32, flags: i32) i64
```

access for a nul-terminated UTF-16 name, the units unchanged

### seek

Forwards [`std.system.os.windows.shared.seek`](shared.md#seek).

```mach
pub fun seek(fd: i32, offset: i64, whence: i32) i64
```

move a descriptor's file pointer, or rewind a directory's listing

### lock_fd

Forwards [`std.system.os.windows.shared.lock_fd`](shared.md#lock_fd).

```mach
pub fun lock_fd(fd: i32, op: i32) i64
```

lock_fd: take or release an advisory whole-file lock on an open descriptor

windows has no flock, so the lock is a LockFileEx byte-range lock over the
whole 64-bit range, which gives the same whole-file exclusion. the lock is
owned by the file HANDLE, and windows releases every lock a handle holds when
the handle closes, including the implicit close a terminating process performs.
a holder that crashes therefore leaves no lock behind, matching the unix
guarantee this call exists to provide.

unlike unix, a windows DIRECTORY handle cannot be locked. a caller that wants
to exclude writers from a directory must lock a regular file inside it.

### terminate

Forwards [`std.system.os.windows.shared.terminate`](shared.md#terminate).

```mach
#[noreturn]
pub fun terminate(code: i64)
```

process

### abort

Forwards [`std.system.os.windows.shared.abort`](shared.md#abort).

```mach
#[noreturn]
pub fun abort()
```

end the process with exit code 255, never returning

### terminate_child

Forwards [`std.system.os.windows.shared.terminate_child`](shared.md#terminate_child).

```mach
pub fun terminate_child(pid: i64) i64
```

forcefully stop a spawned child without reaping it

the retained process handle identifies the exact child even if Windows has
reused its numeric PID. the handle stays registered and open after
TerminateProcess, so wait_pid remains responsible for collecting the exit
status and closing it.
for parity with POSIX, callers must serialize termination and reaping of the
same child; concurrent waits on one child are not supported.

### terminate_group

Forwards [`std.system.os.windows.shared.terminate_group`](shared.md#terminate_group).

```mach
pub fun terminate_group(group: i64) i64
```

terminate every process in a group's job without reaping its child

the group token is the child pid, pinned until its retained process handle
closes. reaping the child closes its job and ends every process left in it,
so a group whose child is gone has no process left: ESRCH, as kill gives for
an empty group on posix.

### probe_group

Forwards [`std.system.os.windows.shared.probe_group`](shared.md#probe_group).

```mach
pub fun probe_group(group: i64) i64
```

whether any process is left in a group's job

reaping the group's child closes its job, and the job's kill-on-close limit
ends every process left in it, so a group whose child is gone has none left.

### process_watch

Forwards [`std.system.os.windows.shared.process_watch`](shared.md#process_watch).

```mach
pub fun process_watch(queue: *std.system.os.shared.IoQueue, pid: i64, context: u64) i64
```

make the end of the tracked child `pid` a completion on `queue`, so the
queue's wait returns once the child ends: a wait completion packet
associated with the child's handle (windows 8 and later) carries `context`
as its overlapped pointer

### process_unwatch

Forwards [`std.system.os.windows.shared.process_unwatch`](shared.md#process_unwatch).

```mach
pub fun process_unwatch(queue: *std.system.os.shared.IoQueue, watch: i64) i64
```

release a watch process_watch made, whether or not it fired, removing a
completion it queued and nobody took

### spawn

Forwards [`std.system.os.windows.shared.spawn`](shared.md#spawn).

```mach
pub fun spawn(pathname: *u8, argv: **u8, envp: Environment) i64
```

create a child process running the given program

collapses onto spawn_redirected with all three streams inherited.

### spawn_grouped

Forwards [`std.system.os.windows.shared.spawn_grouped`](shared.md#spawn_grouped).

```mach
pub fun spawn_grouped(pathname: *u8, argv: **u8, envp: Environment, job_out: *isize) i64
```

create a child process running the given program, placed in its own new
job object (see spawn_redirected_in_grouped)

### spawn_in

Forwards [`std.system.os.windows.shared.spawn_in`](shared.md#spawn_in).

```mach
pub fun spawn_in(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8) i64
```

create a child process running the given program from `cwd`

### spawn_redirected

Forwards [`std.system.os.windows.shared.spawn_redirected`](shared.md#spawn_redirected).

```mach
pub fun spawn_redirected(pathname: *u8, argv: **u8, envp: Environment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with its standard streams bound to
caller-supplied descriptors (-1 inherits the parent's stream).

with no redirection the child inherits the parent's streams natively;
otherwise inheritance is scoped to exactly the child's std handles via
PROC_THREAD_ATTRIBUTE_HANDLE_LIST (see create_redirected). the process
handle is tracked in the process table for wait/wait_pid. envp maps to
the CreateProcess environment block, and inherit to its NULL block, the
parent's own. a nil given environment is refused with EINVAL. an argv
whose joined command line exceeds the 32 KiB windows limit fails with E2BIG.

### spawn_redirected_grouped

Forwards [`std.system.os.windows.shared.spawn_redirected_grouped`](shared.md#spawn_redirected_grouped).

```mach
pub fun spawn_redirected_grouped(pathname: *u8, argv: **u8, envp: Environment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, job_out: *isize) i64
```

spawn a child with its standard streams bound to caller-supplied
descriptors, placed in its own new job object (see
spawn_redirected_in_grouped)

### spawn_redirected_in

Forwards [`std.system.os.windows.shared.spawn_redirected_in`](shared.md#spawn_redirected_in).

```mach
pub fun spawn_redirected_in(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with redirected streams and an explicit working directory

`cwd` is the directory the child starts in, or nil to inherit the parent's.
passing it here rather than prefixing a `cd` onto a shell command keeps the
path out of the command line, where it would have to survive a quoting
convention the target program may not share (mach#2587).

the executable, each argument, the directory and each environment entry
are converted to UTF-16 once, refusing malformed UTF-8 with EINVAL, and
spawned by spawn_redirected_in_native

### spawn_redirected_in_grouped

Forwards [`std.system.os.windows.shared.spawn_redirected_in_grouped`](shared.md#spawn_redirected_in_grouped).

```mach
pub fun spawn_redirected_in_grouped(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, job_out: *isize) i64
```

spawn a child with redirected streams and an explicit working directory,
placed in its own new job object (process group)

identical to spawn_redirected_in except the child is created CREATE_SUSPENDED
so it (and anything it might otherwise race to spawn before the group
exists) cannot run before AssignProcessToJobObject completes; see
register_child_grouped for the assign-then-resume sequence and its own
failure cleanup. the job carries JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE.

### spawn_native

Forwards [`std.system.os.windows.shared.spawn_native`](shared.md#spawn_native).

```mach
pub fun spawn_native(pathname: *u16, argv: **u16, envp: NativeEnvironment) i64
```

spawn as spawn does, from an executable and arguments in UTF-16

### spawn_in_native

Forwards [`std.system.os.windows.shared.spawn_in_native`](shared.md#spawn_in_native).

```mach
pub fun spawn_in_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16) i64
```

spawn as spawn_in does, from an executable, arguments and directory in UTF-16

### spawn_redirected_native

Forwards [`std.system.os.windows.shared.spawn_redirected_native`](shared.md#spawn_redirected_native).

```mach
pub fun spawn_redirected_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn as spawn_redirected does, from an executable and arguments in UTF-16

### spawn_redirected_in_native

Forwards [`std.system.os.windows.shared.spawn_redirected_in_native`](shared.md#spawn_redirected_in_native).

```mach
pub fun spawn_redirected_in_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn as spawn_redirected_in does, from nul-terminated UTF-16 given as is

the executable, the directory and each environment entry reach
CreateProcessW unchanged, and each argument enters the command line unit for
unit under the CRT quoting, so an unpaired surrogate launches, starts in or
reaches the child as it was given

### spawn_redirected_in_grouped_native

Forwards [`std.system.os.windows.shared.spawn_redirected_in_grouped_native`](shared.md#spawn_redirected_in_grouped_native).

```mach
pub fun spawn_redirected_in_grouped_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, job_out: *isize) i64
```

spawn as spawn_redirected_in_grouped does, from nul-terminated UTF-16 given as is

### spawn_command_line

Forwards [`std.system.os.windows.shared.spawn_command_line`](shared.md#spawn_command_line).

```mach
pub fun spawn_command_line(application: *u8, command_line: *u8, envp: Environment, cwd: *u8) i64
```

spawn a program from a verbatim native command line, inheriting the streams

windows only, and outside the std.system.os contract: an escape hatch, not a
portable primitive. the contract's argv spawn cannot express it, because
cmd.exe does not read the CRT quoting that spawn produces. std.process.exec
uses it only to start the shell, and never for an ordinary argv spawn

the argv spawns encode their arguments with the CRT convention. a program
that parses its command line another way, such as cmd.exe, needs the line
exactly as it will read it, and this is the only spawn that passes one
through untouched. application is the resolved executable, so no PATH or
current-directory search happens. each string and environment entry is
converted to UTF-16 once, as the argv spawns convert theirs

### getpid

Forwards [`std.system.os.windows.shared.getpid`](shared.md#getpid).

```mach
pub fun getpid() i64
```

return the current process ID

### pipe

Forwards [`std.system.os.windows.shared.pipe`](shared.md#pipe).

```mach
pub fun pipe(fds: *i32) i64
```

create a unidirectional pipe

### ignore_sigpipe

Forwards [`std.system.os.windows.shared.ignore_sigpipe`](shared.md#ignore_sigpipe).

```mach
pub fun ignore_sigpipe() i64
```

ignore SIGPIPE for this process

windows does not deliver SIGPIPE for a broken pipe, so this portable surface
is a no-op. writes already report EPIPE through their normal error return.

### sleep

Forwards [`std.system.os.windows.shared.sleep`](shared.md#sleep).

```mach
pub fun sleep(nsec: i64)
```

suspend execution for the given number of nanoseconds

### cpu_count

Forwards [`std.system.os.windows.shared.cpu_count`](shared.md#cpu_count).

```mach
pub fun cpu_count() i64
```

the number of CPUs available to this process

GetActiveProcessorCount over all processor groups, so machines with more
than 64 logical processors report fully. never returns less than 1.

### cpu_features

Forwards [`std.system.os.windows.shared.cpu_features`](shared.md#cpu_features).

```mach
pub fun cpu_features(out: *std.system.cpu.features.Features) i64
```

the running processor's instruction-set extensions

x86_64 reads cpuid, which needs no OS. aarch64 asks the kernel, which reports
the armv8 crypto extensions as one feature

### cpu_dit

Forwards [`std.system.os.windows.shared.cpu_dit`](shared.md#cpu_dit).

```mach
pub fun cpu_dit() i64
```

windows offers no way to set the data-independent-timing mode

### thread_affinity

Forwards [`std.system.os.windows.shared.thread_affinity`](shared.md#thread_affinity).

```mach
pub fun thread_affinity(words: *u64, capacity: usize, out_count: *usize) i64
```

read the calling thread's CPU affinity, as global CPU indices

CPU i is bit i % 64 of words[i / 64]. out_count covers every active
processor across all groups, and only the thread's own group has bits set.

### set_thread_affinity

Forwards [`std.system.os.windows.shared.set_thread_affinity`](shared.md#set_thread_affinity).

```mach
pub fun set_thread_affinity(words: *u64, count: usize) i64
```

pin the calling thread to the CPUs set in words

every set CPU must lie in one processor group, since a thread's affinity is a
single group's mask. a set spanning groups is refused rather than truncated.

### thread_priority

Forwards [`std.system.os.windows.shared.thread_priority`](shared.md#thread_priority).

```mach
pub fun thread_priority() i64
```

the calling thread's priority level

a thread priority below normal reads as background, anything else as normal

### set_thread_priority

Forwards [`std.system.os.windows.shared.set_thread_priority`](shared.md#set_thread_priority).

```mach
pub fun set_thread_priority(level: u8) i64
```

move the calling thread to a priority level by its thread priority

a thread already at the level is left as it is. background is below normal,
normal is normal

### getcwd

Forwards [`std.system.os.windows.shared.getcwd`](shared.md#getcwd).

```mach
pub fun getcwd(buf: *u8, size: usize) i64
```

get the current working directory

GetCurrentDirectoryW overloads its return: on success it is the length
written, and when the destination is too small it is the size required
INCLUDING the terminator, with nothing written. Passing both through as a
success let a caller read an untouched buffer and believe it held a path, so
the too-small case is reported as ERANGE the way linux and darwin report it.

### getcwd_native

Forwards [`std.system.os.windows.shared.getcwd_native`](shared.md#getcwd_native).

```mach
pub fun getcwd_native(buf: *u16, size: usize) i64
```

getcwd in UTF-16 units, as the W API gives the path: a directory whose path
holds an unpaired surrogate is reported as it is. size counts units

### executable_path_native

Forwards [`std.system.os.windows.shared.executable_path_native`](shared.md#executable_path_native).

```mach
pub fun executable_path_native(buf: *u16, size: usize) i64
```

get the absolute path of the running executable in UTF-16 units, as
GetModuleFileNameW gives it: a path that holds an unpaired surrogate is
reported as it is. GetModuleFileNameW truncates to the capacity and returns
it, so a path that fills the buffer is ERANGE, as getcwd_native reports one
that does not fit

### getenv

Forwards [`std.system.os.windows.shared.getenv`](shared.md#getenv).

```mach
pub fun getenv(name: *u8, buf: *u8, cap: usize) i64
```

look up an environment variable by name

when the value fits (ret \< cap) it is copied and null-terminated.
always returns the full value length, so ret >= cap signals truncation
(buffer contents unspecified) and ret + 1 is the capacity to retry with.

### executable_path

Forwards [`std.system.os.windows.shared.executable_path`](shared.md#executable_path).

```mach
pub fun executable_path(buf: *u8, size: usize) i64
```

get the absolute path of the running executable in UTF-8

reads the units into a buffer that doubles from MODULE_PATH_PROBE until the
path fits, then converts them once. a path with no UTF-8 spelling is EINVAL,
and one that does not fit `size` is ERANGE, as getcwd reports it

### getenv_native

Forwards [`std.system.os.windows.shared.getenv_native`](shared.md#getenv_native).

```mach
pub fun getenv_native(name: *u16, buf: *u16, cap: usize) i64
```

getenv in UTF-16 units: the value is read with GetEnvironmentVariableW and
not converted, so one holding an unpaired surrogate reads as it is. below
cap it is copied with its terminator, and the full length is always returned

### temp_dir

Forwards [`std.system.os.windows.shared.temp_dir`](shared.md#temp_dir).

```mach
pub fun temp_dir(buf: *u8, cap: usize) i64
```

resolve the directory designated for temporary files

GetTempPathW consults TMP, then TEMP, then USERPROFILE, then the windows
directory, returning the first as a path that ends with a separator. it
follows the getenv truncation contract: ret \< cap means the path was
copied and null-terminated; ret >= cap means the buffer was too small and
ret is the full path length.

### temp_dir_native

Forwards [`std.system.os.windows.shared.temp_dir_native`](shared.md#temp_dir_native).

```mach
pub fun temp_dir_native(buf: *u16, cap: usize) i64
```

temp_dir in UTF-16 units, under the same truncation contract with cap in units

### environ_native

Forwards [`std.system.os.windows.shared.environ_native`](shared.md#environ_native).

```mach
pub fun environ_native() **u16
```

captures the block once as UTF-16 entries, unconverted, and skips hidden
drive-current-directory names

### wait

Forwards [`std.system.os.windows.shared.wait`](shared.md#wait).

```mach
pub fun wait(pid: i64, status: *std.system.os.shared.ProcessStatus, options: i32, rusage: *u8) std.system.os.shared.WaitResult
```

wait for a tracked child to end and reap it

### wait_pid

Forwards [`std.system.os.windows.shared.wait_pid`](shared.md#wait_pid).

```mach
pub fun wait_pid(pid: i64, status: *std.system.os.shared.ProcessStatus, options: i32) std.system.os.shared.WaitResult
```

wait with no resource usage

### ProcessStatus

Forwards [`std.system.os.windows.shared.ProcessStatus`](shared.md#processstatus).

```mach
pub rec ProcessStatus {
    kind:        u8;
    code:        u32;
    signal:      i32;
    core_dumped: bool;
}
```

one observed change in a child's state

### FileLimit

Forwards [`std.system.os.windows.shared.FileLimit`](shared.md#filelimit).

```mach
pub rec FileLimit {
    soft:    u64;
    hard:    u64;
    ceiling: u64;
}
```

the open-file limit. soft is the limit in force, hard its ceiling for an
unprivileged raise, and ceiling the highest soft value this process may set,
which the implementation fills and a set ignores

### MemoryLimit

Forwards [`std.system.os.windows.shared.MemoryLimit`](shared.md#memorylimit).

```mach
pub rec MemoryLimit {
    soft: u64;
    hard: u64;
}
```

the locked-memory limit in bytes. soft is the limit in force and hard its
ceiling for an unprivileged raise

### LIMIT_UNLIMITED

Forwards [`std.system.os.windows.shared.LIMIT_UNLIMITED`](shared.md#limit_unlimited).

```mach
pub val LIMIT_UNLIMITED: u64 = 0xffffffffffffffff
```

a limit with no bound

### open_file_limit

Forwards [`std.system.os.windows.shared.open_file_limit`](shared.md#open_file_limit).

```mach
pub fun open_file_limit(out: *std.system.os.shared.FileLimit) i64
```

windows has no settable per-process descriptor limit: handles are bounded by
kernel memory, so neither query nor set has a faithful answer

### set_open_file_limit

Forwards [`std.system.os.windows.shared.set_open_file_limit`](shared.md#set_open_file_limit).

```mach
pub fun set_open_file_limit(limit: std.system.os.shared.FileLimit) i64
```

windows has no settable descriptor limit

### locked_memory_limit

Forwards [`std.system.os.windows.shared.locked_memory_limit`](shared.md#locked_memory_limit).

```mach
pub fun locked_memory_limit(out: *std.system.os.shared.MemoryLimit) i64
```

windows bounds VirtualLock by process working set rather than a fixed rlimit

### ProcessWaitError

Forwards [`std.system.os.windows.shared.ProcessWaitError`](shared.md#processwaiterror).

```mach
pub rec ProcessWaitError {
    code:        i64;
    native_code: u32;
    operation:   u8;
}
```

why a process wait or the release of a child's handle failed

### WaitResult

Forwards [`std.system.os.windows.shared.WaitResult`](shared.md#waitresult).

```mach
pub rec WaitResult {
    pid:   i64;
    error: ProcessWaitError;
}
```

pid is positive for an observation, zero for no event or an error

### PROCESS_OP_WAIT

Forwards [`std.system.os.windows.shared.PROCESS_OP_WAIT`](shared.md#process_op_wait).

```mach
pub val PROCESS_OP_WAIT:      u8 = 1
```

### PROCESS_OP_STATUS

Forwards [`std.system.os.windows.shared.PROCESS_OP_STATUS`](shared.md#process_op_status).

```mach
pub val PROCESS_OP_STATUS:    u8 = 2
```

### PROCESS_OP_CLOSE

Forwards [`std.system.os.windows.shared.PROCESS_OP_CLOSE`](shared.md#process_op_close).

```mach
pub val PROCESS_OP_CLOSE:     u8 = 3
```

### PROCESS_OP_SPAWN

Forwards [`std.system.os.windows.shared.PROCESS_OP_SPAWN`](shared.md#process_op_spawn).

```mach
pub val PROCESS_OP_SPAWN:     u8 = 4
```

### PROCESS_OP_READ

Forwards [`std.system.os.windows.shared.PROCESS_OP_READ`](shared.md#process_op_read).

```mach
pub val PROCESS_OP_READ:      u8 = 5
```

### PROCESS_OP_PIPE

Forwards [`std.system.os.windows.shared.PROCESS_OP_PIPE`](shared.md#process_op_pipe).

```mach
pub val PROCESS_OP_PIPE:      u8 = 6
```

### PROCESS_OP_TERMINATE

Forwards [`std.system.os.windows.shared.PROCESS_OP_TERMINATE`](shared.md#process_op_terminate).

```mach
pub val PROCESS_OP_TERMINATE: u8 = 7
```

### PROCESS_EXITED

Forwards [`std.system.os.windows.shared.PROCESS_EXITED`](shared.md#process_exited).

```mach
pub val PROCESS_EXITED:    u8 = 1
```

a process state observation, with a full native windows exit code

### PROCESS_SIGNALED

Forwards [`std.system.os.windows.shared.PROCESS_SIGNALED`](shared.md#process_signaled).

```mach
pub val PROCESS_SIGNALED:  u8 = 2
```

### PROCESS_STOPPED

Forwards [`std.system.os.windows.shared.PROCESS_STOPPED`](shared.md#process_stopped).

```mach
pub val PROCESS_STOPPED:   u8 = 3
```

### PROCESS_CONTINUED

Forwards [`std.system.os.windows.shared.PROCESS_CONTINUED`](shared.md#process_continued).

```mach
pub val PROCESS_CONTINUED: u8 = 4
```

### AF_INET

Forwards [`std.system.os.windows.shared.AF_INET`](shared.md#constants).

```mach
pub val AF_INET:             i32 = 2
```

sockets

### SOCK_STREAM

Forwards [`std.system.os.windows.shared.SOCK_STREAM`](shared.md#constants).

```mach
pub val SOCK_STREAM:         i32 = 1
```

### SOCK_DGRAM

Forwards [`std.system.os.windows.shared.SOCK_DGRAM`](shared.md#constants).

```mach
pub val SOCK_DGRAM:          i32 = 2
```

### SOL_SOCKET

Forwards [`std.system.os.windows.shared.SOL_SOCKET`](shared.md#constants).

```mach
pub val SOL_SOCKET:          i32 = 0xFFFF
```

### SO_UNSUPPORTED

Forwards [`std.system.os.windows.shared.SO_UNSUPPORTED`](shared.md#constants).

```mach
pub val SO_UNSUPPORTED:      i32 = -2147483648
```

### SO_REUSEADDR

Forwards [`std.system.os.windows.shared.SO_REUSEADDR`](shared.md#constants).

```mach
pub val SO_REUSEADDR:        i32 = 4
```

### SO_REUSEPORT

Forwards [`std.system.os.windows.shared.SO_REUSEPORT`](shared.md#constants).

```mach
pub val SO_REUSEPORT:        i32 = SO_UNSUPPORTED
```

### SO_EXCLUSIVEADDRUSE

Forwards [`std.system.os.windows.shared.SO_EXCLUSIVEADDRUSE`](shared.md#constants).

```mach
pub val SO_EXCLUSIVEADDRUSE: i32 = -5
```

### SO_KEEPALIVE

Forwards [`std.system.os.windows.shared.SO_KEEPALIVE`](shared.md#constants).

```mach
pub val SO_KEEPALIVE:        i32 = 8
```

### SO_SNDBUF

Forwards [`std.system.os.windows.shared.SO_SNDBUF`](shared.md#constants).

```mach
pub val SO_SNDBUF:           i32 = 0x1001
```

### SO_RCVBUF

Forwards [`std.system.os.windows.shared.SO_RCVBUF`](shared.md#constants).

```mach
pub val SO_RCVBUF:           i32 = 0x1002
```

### SO_LINGER

Forwards [`std.system.os.windows.shared.SO_LINGER`](shared.md#constants).

```mach
pub val SO_LINGER:           i32 = 0x0080
```

### SO_RCVTIMEO

Forwards [`std.system.os.windows.shared.SO_RCVTIMEO`](shared.md#constants).

```mach
pub val SO_RCVTIMEO:         i32 = 0x1006
```

### IPPROTO_IP

Forwards [`std.system.os.windows.shared.IPPROTO_IP`](shared.md#constants).

```mach
pub val IPPROTO_IP:          i32 = 0
```

### IPPROTO_TCP

Forwards [`std.system.os.windows.shared.IPPROTO_TCP`](shared.md#constants).

```mach
pub val IPPROTO_TCP:         i32 = 6
```

### IPPROTO_IPV6

Forwards [`std.system.os.windows.shared.IPPROTO_IPV6`](shared.md#constants).

```mach
pub val IPPROTO_IPV6:        i32 = 41
```

### IP_TOS

Forwards [`std.system.os.windows.shared.IP_TOS`](shared.md#constants).

```mach
pub val IP_TOS:              i32 = 3
```

### IPV6_V6ONLY

Forwards [`std.system.os.windows.shared.IPV6_V6ONLY`](shared.md#constants).

```mach
pub val IPV6_V6ONLY:         i32 = 27
```

### IPV6_TCLASS

Forwards [`std.system.os.windows.shared.IPV6_TCLASS`](shared.md#constants).

```mach
pub val IPV6_TCLASS:         i32 = 39
```

### TCP_NODELAY

Forwards [`std.system.os.windows.shared.TCP_NODELAY`](shared.md#constants).

```mach
pub val TCP_NODELAY:         i32 = 1
```

### TCP_KEEPIDLE

Forwards [`std.system.os.windows.shared.TCP_KEEPIDLE`](shared.md#constants).

```mach
pub val TCP_KEEPIDLE:        i32 = 3
```

### TCP_KEEPINTVL

Forwards [`std.system.os.windows.shared.TCP_KEEPINTVL`](shared.md#constants).

```mach
pub val TCP_KEEPINTVL:       i32 = 17
```

### TCP_KEEPCNT

Forwards [`std.system.os.windows.shared.TCP_KEEPCNT`](shared.md#constants).

```mach
pub val TCP_KEEPCNT:         i32 = 16
```

### TCP_FASTOPEN

Forwards [`std.system.os.windows.shared.TCP_FASTOPEN`](shared.md#constants).

```mach
pub val TCP_FASTOPEN:        i32 = 15
```

### SHUT_RD

Forwards [`std.system.os.windows.shared.SHUT_RD`](shared.md#constants).

```mach
pub val SHUT_RD:             i32 = 0
```

### SHUT_WR

Forwards [`std.system.os.windows.shared.SHUT_WR`](shared.md#constants).

```mach
pub val SHUT_WR:             i32 = 1
```

### SHUT_RDWR

Forwards [`std.system.os.windows.shared.SHUT_RDWR`](shared.md#constants).

```mach
pub val SHUT_RDWR:           i32 = 2
```

### SOCKADDR_IN_SIZE

Forwards [`std.system.os.windows.shared.SOCKADDR_IN_SIZE`](shared.md#constants).

```mach
pub val SOCKADDR_IN_SIZE:      usize = 16
```

### sock_send

Forwards [`std.system.os.windows.shared.sock_send`](shared.md#sock_send).

```mach
pub fun sock_send(fd: usize, buf: *u8, len: usize) i64
```

send up to len bytes on a connected socket

### sock_recv

Forwards [`std.system.os.windows.shared.sock_recv`](shared.md#sock_recv).

```mach
pub fun sock_recv(fd: usize, buf: *u8, len: usize) i64
```

receive up to len bytes from a connected socket

### sock_close

Forwards [`std.system.os.windows.shared.sock_close`](shared.md#sock_close).

```mach
pub fun sock_close(fd: usize) i64
```

close a socket

### sock_create

Forwards [`std.system.os.windows.shared.sock_create`](shared.md#sock_create).

```mach
pub fun sock_create(domain: i32, typ: i32, protocol: i32, out: *usize) i64
```

sock_create_flags for a blocking, non-inheritable socket

### sock_create_flags

Forwards [`std.system.os.windows.shared.sock_create_flags`](shared.md#sock_create_flags).

```mach
pub fun sock_create_flags(domain: i32, typ: i32, protocol: i32, nonblocking: bool, non_inheritable: bool, out: *usize) i64
```

create an overlapped socket

### sock_bind

Forwards [`std.system.os.windows.shared.sock_bind`](shared.md#sock_bind).

```mach
pub fun sock_bind(fd: usize, addr: *u8, addrlen: usize) i64
```

bind a socket to an address

### sock_listen

Forwards [`std.system.os.windows.shared.sock_listen`](shared.md#sock_listen).

```mach
pub fun sock_listen(fd: usize, backlog: i32) i64
```

mark a bound socket as listening

### sock_accept

Forwards [`std.system.os.windows.shared.sock_accept`](shared.md#sock_accept).

```mach
pub fun sock_accept(fd: usize, addr: *u8, addrlen: *u32, out: *usize) i64
```

sock_accept_flags for a blocking, non-inheritable socket

### sock_accept_flags

Forwards [`std.system.os.windows.shared.sock_accept_flags`](shared.md#sock_accept_flags).

```mach
pub fun sock_accept_flags(fd: usize, addr: *u8, addrlen: *u32, nonblocking: bool, non_inheritable: bool, out: *usize) i64
```

accept a connection on a listening socket

### sock_connect

Forwards [`std.system.os.windows.shared.sock_connect`](shared.md#sock_connect).

```mach
pub fun sock_connect(fd: usize, addr: *u8, addrlen: usize) i64
```

connect a socket to an address

### sock_sendto

Forwards [`std.system.os.windows.shared.sock_sendto`](shared.md#sock_sendto).

```mach
pub fun sock_sendto(fd: usize, buf: *u8, len: usize, flags: i32, addr: *u8, addrlen: usize) i64
```

send a datagram to an address

### sock_recvfrom

Forwards [`std.system.os.windows.shared.sock_recvfrom`](shared.md#sock_recvfrom).

```mach
pub fun sock_recvfrom(fd: usize, buf: *u8, len: usize, flags: i32, addr: *u8, addrlen: *u32) i64
```

receive a datagram and its sender's address

### sock_shutdown

Forwards [`std.system.os.windows.shared.sock_shutdown`](shared.md#sock_shutdown).

```mach
pub fun sock_shutdown(fd: usize, how: i32) i64
```

shut down one or both directions of a socket

### sock_setopt

Forwards [`std.system.os.windows.shared.sock_setopt`](shared.md#sock_setopt).

```mach
pub fun sock_setopt(fd: usize, level: i32, opt: i32, value: *u8, vallen: usize) i64
```

set a socket option

### sock_getopt

Forwards [`std.system.os.windows.shared.sock_getopt`](shared.md#sock_getopt).

```mach
pub fun sock_getopt(fd: usize, level: i32, opt: i32, value: *u8, vallen: *u32) i64
```

read a socket option

### sock_local_addr

Forwards [`std.system.os.windows.shared.sock_local_addr`](shared.md#sock_local_addr).

```mach
pub fun sock_local_addr(fd: usize, addr: *u8, addrlen: *u32) i64
```

the address a socket is bound to

### sock_remote_addr

Forwards [`std.system.os.windows.shared.sock_remote_addr`](shared.md#sock_remote_addr).

```mach
pub fun sock_remote_addr(fd: usize, addr: *u8, addrlen: *u32) i64
```

the address of a socket's peer

### sock_inheritable

Forwards [`std.system.os.windows.shared.sock_inheritable`](shared.md#sock_inheritable).

```mach
pub fun sock_inheritable(fd: usize, out: *bool) i64
```

whether child processes inherit a socket

### sock_set_nonblocking

Forwards [`std.system.os.windows.shared.sock_set_nonblocking`](shared.md#sock_set_nonblocking).

```mach
pub fun sock_set_nonblocking(fd: usize, enabled: bool) i64
```

switch a socket between blocking and nonblocking

### sock_connect_begin

Forwards [`std.system.os.windows.shared.sock_connect_begin`](shared.md#sock_connect_begin).

```mach
pub fun sock_connect_begin(fd: usize, addr: *u8, addrlen: usize) i64
```

start a connect on a nonblocking socket

### sock_connect_poll

Forwards [`std.system.os.windows.shared.sock_connect_poll`](shared.md#sock_connect_poll).

```mach
pub fun sock_connect_poll(fd: usize) i64
```

ask whether a connect sock_connect_begin started has settled, without waiting

SO_CONNECT_TIME reads 0xffffffff until the socket is connected, which is
winsock's own answer: getpeername is not, since a socket can name its peer
before the connect completes

### CONNECT_PENDING

Forwards [`std.system.os.windows.shared.CONNECT_PENDING`](shared.md#constants).

```mach
pub val CONNECT_PENDING: i64 = 1
```

what sock_connect_begin and sock_connect_poll return while the connect is in flight

### local_endpoint_identity

Forwards [`std.system.os.windows.shared.local_endpoint_identity`](shared.md#local_endpoint_identity).

```mach
pub fun local_endpoint_identity(path: *u8, device: *u64, file: *u64) i64
```

the volume and file index of the AF_UNIX socket a UTF-8 path names

### local_endpoint_path

Forwards [`std.system.os.windows.shared.local_endpoint_path`](shared.md#local_endpoint_path).

```mach
pub fun local_endpoint_path(name: *u16, output: *u8, capacity: usize) i64
```

the sun_path bytes of a nul-terminated UTF-16 socket path, converted once.
sun_path is a byte string spelled in UTF-8, as local_endpoint_identity reads
it back, so an unpaired surrogate has no spelling there and is refused here

### IO_EVENT_READ

Forwards [`std.system.os.windows.shared.IO_EVENT_READ`](shared.md#constants).

```mach
pub val IO_EVENT_READ:   u32 = 0x01
```

### IO_EVENT_WRITE

Forwards [`std.system.os.windows.shared.IO_EVENT_WRITE`](shared.md#constants).

```mach
pub val IO_EVENT_WRITE:  u32 = 0x02
```

### IO_EVENT_ERROR

Forwards [`std.system.os.windows.shared.IO_EVENT_ERROR`](shared.md#constants).

```mach
pub val IO_EVENT_ERROR:  u32 = 0x04
```

### IO_EVENT_HANGUP

Forwards [`std.system.os.windows.shared.IO_EVENT_HANGUP`](shared.md#constants).

```mach
pub val IO_EVENT_HANGUP: u32 = 0x08
```

### IO_EVENT_WAKE

Forwards [`std.system.os.windows.shared.IO_EVENT_WAKE`](shared.md#constants).

```mach
pub val IO_EVENT_WAKE:   u32 = 0x10
```

### IoCompletion

Forwards [`std.system.os.windows.shared.IoCompletion`](shared.md#iocompletion).

```mach
pub rec IoCompletion {
    context: u64;
    events:  u32;
    source:  u16;
    status:  i64;
    flags:   u64;
}
```

source: the id of the source that registered the context, 0 for a wake. it
        sits in the padding after events, so the record stays 32 bytes

### io_queue_create

Forwards [`std.system.os.windows.shared.io_queue_create`](shared.md#io_queue_create).

```mach
pub fun io_queue_create(queue: *std.system.os.shared.IoQueue) i64
```

create an io completion port for queue

### io_queue_attach

Forwards [`std.system.os.windows.shared.io_queue_attach`](shared.md#io_queue_attach).

```mach
pub fun io_queue_attach(queue: *std.system.os.shared.IoQueue, resource: usize, source: u16) i64
```

every completion for resource reports source

### io_queue_detach

Forwards [`std.system.os.windows.shared.io_queue_detach`](shared.md#io_queue_detach).

```mach
pub fun io_queue_detach(queue: *std.system.os.shared.IoQueue, resource: usize) i64
```

resource leaves the completion port it is attached to, so another queue can
attach it. the resource must have no request outstanding. windows 8.1 and
later replace a handle's port this way

### io_queue_poll

Forwards [`std.system.os.windows.shared.io_queue_poll`](shared.md#io_queue_poll).

```mach
pub fun io_queue_poll(queue: *std.system.os.shared.IoQueue, completions: *IoCompletion, capacity: usize, timeout_ms: i32) i64
```

context is the stable OVERLAPPED address, flags carries transferred bytes and
source comes from the completion key

### io_queue_restore

Forwards [`std.system.os.windows.shared.io_queue_restore`](shared.md#io_queue_restore).

```mach
pub fun io_queue_restore(queue: *std.system.os.shared.IoQueue, completion: IoCompletion) i64
```

move one dequeued packet to the tail without changing its portable status

the net.async backends no longer call this: their cancel is asynchronous, and
restoring foreign packets reorders them behind later ones. its presence is
not a recommendation to drain and restore a shared queue

### io_queue_wait

Forwards [`std.system.os.windows.shared.io_queue_wait`](shared.md#io_queue_wait).

```mach
pub fun io_queue_wait(queue: *std.system.os.shared.IoQueue, timeout_ms: i32) i64
```

take one completion and discard it

### io_queue_wake

Forwards [`std.system.os.windows.shared.io_queue_wake`](shared.md#io_queue_wake).

```mach
pub fun io_queue_wake(queue: *std.system.os.shared.IoQueue) i64
```

nil is invalid use and a closed queue is EBADF on every platform

### io_queue_close

Forwards [`std.system.os.windows.shared.io_queue_close`](shared.md#io_queue_close).

```mach
pub fun io_queue_close(queue: *std.system.os.shared.IoQueue) i64
```

close a queue's port. a queue already closed is 0

### io_queue_cancel

Forwards [`std.system.os.windows.shared.io_queue_cancel`](shared.md#io_queue_cancel).

```mach
pub fun io_queue_cancel(resource: usize, overlapped: ptr) i64
```

cancel one outstanding request on resource. a request already finished is 0

### sock_async_accept

Forwards [`std.system.os.windows.shared.sock_async_accept`](shared.md#sock_async_accept).

```mach
pub fun sock_async_accept(listener: usize, accepted: usize, address: *u8, address_capacity: usize, bytes: *u32, overlapped: ptr) i64
```

start an overlapped AcceptEx on listener into accepted

### sock_async_connect

Forwards [`std.system.os.windows.shared.sock_async_connect`](shared.md#sock_async_connect).

```mach
pub fun sock_async_connect(resource: usize, address: *u8, address_length: usize, bytes: *u32, overlapped: ptr) i64
```

start an overlapped ConnectEx to address on a bound socket

### sock_async_receive

Forwards [`std.system.os.windows.shared.sock_async_receive`](shared.md#sock_async_receive).

```mach
pub fun sock_async_receive(resource: usize, buffers: ptr, count: usize, flags: *u32, overlapped: ptr) i64
```

start an overlapped WSARecv into count WSABUFs

### sock_async_send

Forwards [`std.system.os.windows.shared.sock_async_send`](shared.md#sock_async_send).

```mach
pub fun sock_async_send(resource: usize, buffers: ptr, count: usize, flags: u32, overlapped: ptr) i64
```

start an overlapped WSASend from count WSABUFs

### sock_async_receive_message

Forwards [`std.system.os.windows.shared.sock_async_receive_message`](shared.md#sock_async_receive_message).

```mach
pub fun sock_async_receive_message(resource: usize, message: ptr, overlapped: ptr) i64
```

start an overlapped WSARecvMsg into a WSAMSG

### sock_pending_bytes

Forwards [`std.system.os.windows.shared.sock_pending_bytes`](shared.md#sock_pending_bytes).

```mach
pub fun sock_pending_bytes(resource: usize, out: *usize) i64
```

the bytes queued for reading on a socket. for a datagram socket a nonzero
count means a datagram is waiting, so a receive would not pend

### sock_receive_message_ready

Forwards [`std.system.os.windows.shared.sock_receive_message_ready`](shared.md#sock_receive_message_ready).

```mach
pub fun sock_receive_message_ready(resource: usize, message: ptr, bytes: *u32) i64
```

receive one message now, without an overlapped operation. the caller has
checked that a datagram is queued (sock_pending_bytes), so the call does not
wait

### sock_async_send_message

Forwards [`std.system.os.windows.shared.sock_async_send_message`](shared.md#sock_async_send_message).

```mach
pub fun sock_async_send_message(resource: usize, message: ptr, flags: u32, overlapped: ptr) i64
```

start an overlapped WSASendMsg from a WSAMSG

### sock_async_result

Forwards [`std.system.os.windows.shared.sock_async_result`](shared.md#sock_async_result).

```mach
pub fun sock_async_result(resource: usize, overlapped: ptr, bytes: *u32, flags: *u32, wait: bool) i64
```

the outcome of an overlapped socket request

### sock_accept_context

Forwards [`std.system.os.windows.shared.sock_accept_context`](shared.md#sock_accept_context).

```mach
pub fun sock_accept_context(accepted: usize, listener: usize) i64
```

give a socket AcceptEx accepted its listener's context

### sock_connect_context

Forwards [`std.system.os.windows.shared.sock_connect_context`](shared.md#sock_connect_context).

```mach
pub fun sock_connect_context(resource: usize) i64
```

update a socket ConnectEx connected to its connected context

### sock_set_rcvtimeo

Forwards [`std.system.os.windows.shared.sock_set_rcvtimeo`](shared.md#sock_set_rcvtimeo).

```mach
pub fun sock_set_rcvtimeo(fd: usize, ms: u64) i64
```

set the receive timeout on a socket

winsock takes SO_RCVTIMEO as a DWORD of milliseconds, not a timeval. ms == 0
clears the timeout, restoring indefinite blocking. once set, a recv with no
data pending fails with WSAETIMEDOUT (mapped to ETIMEDOUT) after the interval.

### DNS_HOSTS_PATH

Forwards [`std.system.os.windows.shared.DNS_HOSTS_PATH`](shared.md#constants).

```mach
pub val DNS_HOSTS_PATH: str = "C:/Windows/System32/drivers/etc/hosts"
```

dns

### random_fill

Forwards [`std.system.os.windows.shared.random_fill`](shared.md#random_fill).

```mach
pub fun random_fill(buf: *u8, len: usize) i64
```

random

### thread_spawn

Forwards [`std.system.os.windows.shared.thread_spawn`](shared.md#thread_spawn).

```mach
pub fun thread_spawn(
    f: fun(*u8), arg: *u8, state: *i64, reclaimable: *i64,
    owner: ptr, owner_size: usize, name: *u8,
    stack_reserve: usize, stack_commit: usize, native: *usize,
) i64
```

threads

### thread_join

Forwards [`std.system.os.windows.shared.thread_join`](shared.md#thread_join).

```mach
pub fun thread_join(native: usize, reclaimable: *i64) i64
```

wait for a thread thread_spawn made to end and close its handle

### thread_detach

Forwards [`std.system.os.windows.shared.thread_detach`](shared.md#thread_detach).

```mach
pub fun thread_detach(native: usize) i64
```

close a spawned thread's handle and let it run on unjoined

### thread_current_id

Forwards [`std.system.os.windows.shared.thread_current_id`](shared.md#thread_current_id).

```mach
pub fun thread_current_id() i64
```

the calling thread's id

### thread_current_name

Forwards [`std.system.os.windows.shared.thread_current_name`](shared.md#thread_current_name).

```mach
pub fun thread_current_name(name: *u8, cap: usize) i64
```

the calling thread's description, which must be ASCII

### thread_wait

Forwards [`std.system.os.windows.shared.thread_wait`](shared.md#thread_wait).

```mach
pub fun thread_wait(addr: *i64, expected: i64) i64
```

block until the value at addr changes from expected

wraps WaitOnAddress for 64-bit compare-and-wait. returns immediately
if *addr does not equal expected. spurious wakeups are possible.

### thread_wait_until

Forwards [`std.system.os.windows.shared.thread_wait_until`](shared.md#thread_wait_until).

```mach
pub fun thread_wait_until(addr: *i64, expected: i64, deadline: *std.system.os.shared.Timespec) i64
```

block until the word changes or an absolute monotonic deadline is reached

### thread_wake

Forwards [`std.system.os.windows.shared.thread_wake`](shared.md#thread_wake).

```mach
pub fun thread_wake(addr: *i64) i64
```

wake one thread blocked on WaitOnAddress at addr

### thread_block

Forwards [`std.system.os.windows.shared.thread_block`](shared.md#thread_block).

```mach
pub fun thread_block() *std.system.os.shared.ThreadBlock
```

the calling thread's block, read from its TEB without a system call

### thread_block_enter

Forwards [`std.system.os.windows.shared.thread_block_enter`](shared.md#thread_block_enter).

```mach
pub fun thread_block_enter(block: *std.system.os.shared.ThreadBlock) i64
```

install block as the calling thread's

### thread_exit_wipe

Forwards [`std.system.os.windows.shared.thread_exit_wipe`](shared.md#thread_exit_wipe).

```mach
pub fun thread_exit_wipe()
```

wipe the calling thread's thread-local block as the thread ends

thread-locals may hold secrets, so the whole block is zeroed with stores no
pass removes. nothing may read a thread-local after this

### stack_bounds

Forwards [`std.system.os.windows.shared.stack_bounds`](shared.md#stack_bounds).

```mach
pub fun stack_bounds(low: *usize, high: *usize) bool
```

the calling thread's stack bounds, read from its TEB without a system call

StackBase is the top of the stack and DeallocationStack the base of its
reserve, which the stack commits down toward as it grows, so the bounds hold
for every thread whoever created it. the block records none

### running_under_wine

Forwards [`std.system.os.windows.shared.running_under_wine`](shared.md#running_under_wine).

```mach
pub fun running_under_wine() bool
```

runtime environment

### clock_gettime

Forwards [`std.system.os.windows.shared.clock_gettime`](shared.md#clock_gettime).

```mach
pub fun clock_gettime(clock_id: i32, ts: *timespec) i64
```

time

### error_message

Forwards [`std.system.os.windows.shared.error_message`](shared.md#error_message).

```mach
pub fun error_message(code: i64) str
```

errno

