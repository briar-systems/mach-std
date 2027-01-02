[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [darwin](README.md) / **shared**

# std.system.os.darwin.shared

every darwin OS primitive, for every architecture

contains types, constants and every OS primitive, each a call into
libSystem (std.system.os.darwin.libsystem): no darwin primitive issues a
trap, because apple promises none.

Source: [`src/system/os/darwin/shared.mach`](../../../../../src/system/os/darwin/shared.mach)

Uses types from [`std.system.cpu.extension.table`](../../cpu/extension/table.md), [`std.system.cpu.features`](../../cpu/features.md), [`std.system.file_identity`](../../file_identity.md), [`std.system.os.darwin.libsystem`](libsystem.md), [`std.system.os.shared`](../shared.md).

| Type | | |
| :--- | :--- | :--- |
| [`stat_t`](#stat_t) | `rec` | darwin stat64 structure for file metadata |
| [`timespec`](#timespec) | `rec` | time specification with seconds and nanoseconds |
| [`DirectoryCursor`](#directorycursor) | `rec` | an open directory enumeration, which directory_init fills in place |
| [`SignalAction`](#signalaction) | `rec` | one signal's whole disposition, in libSystem's layout |
| [`WatchSlot`](#watchslot) | `rec` | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| [`WatchPort`](#watchport) | `rec` | a watcher: a kqueue of its own and the slots watching through it, held by its caller at a fixed address from watch_open to watch_close |

| Functions | |
| :--- | :--- |
| [`terminate`](#terminate) | exit the process with the given code |
| [`abort`](#abort) | abort the process immediately with exit code 255 |
| [`allocate`](#allocate) | map anonymous read-write memory |
| [`deallocate`](#deallocate) | unmap memory allocate mapped |
| [`grow`](#grow) | grow a mapping in place by mapping the free range past it, never moved |
| [`reserve`](#reserve) | reserve address space with no access, for commit to make usable a piece at a time |
| [`commit`](#commit) | make reserved pages readable and writable via mprotect |
| [`map_guarded`](#map_guarded) | map storage for secret-welded data: span bytes between two inaccessible guard pages, page aligned and zero-filled |
| [`map_secret`](#map_secret) | map_guarded with the span locked in memory |
| [`reallocate`](#reallocate) | darwin has no mremap, allocate new, copy, free old |
| [`page_size`](#page_size) | the size of a page, 16 KiB on apple silicon |
| [`map_alignment`](#map_alignment) | the alignment map_file requires of an offset, the page size |
| [`heap_region_base`](#heap_region_base) | the current end of the simulated program break |
| [`heap_region_extend`](#heap_region_extend) | move the simulated program break up to addr |
| [`protect`](#protect) | change the protection of a memory region |
| [`lock`](#lock) | lock a memory region into physical memory, keeping it out of swap |
| [`unlock`](#unlock) | unlock a memory region lock locked |
| [`advise`](#advise) | advise the kernel how a memory region will be accessed |
| [`map_file`](#map_file) | map part of a file into memory, shared with the file |
| [`sync_file`](#sync_file) | flush a shared file mapping to its file and wait for the write |
| [`environ`](#environ) | pointer to the environment captured by the runtime at program start (null-terminated array of "NAME=value" strings) |
| [`read`](#read) | read bytes from a descriptor |
| [`write`](#write) | write bytes to a descriptor |
| [`write_vector`](#write_vector) | write several buffers to a file descriptor in order, in one call |
| [`read_at`](#read_at) | positioned file access does not mutate the descriptor offset |
| [`write_at`](#write_at) | write bytes at a file offset without moving the descriptor offset |
| [`open`](#open) | open a path relative to a directory descriptor |
| [`close`](#close) | close a descriptor |
| [`sync_fd`](#sync_fd) | flush an open file's data and metadata to its backing storage |
| [`set_mode`](#set_mode) | set a file's permission bits through an open descriptor |
| [`set_mode_at`](#set_mode_at) | set the permission bits of a path relative to a directory, without following a final symlink |
| [`stat`](#stat) | read an open file's metadata |
| [`publication_capabilities`](#publication_capabilities) | the cooperative publication capabilities of the filesystem holding fd |
| [`file_identity`](#file_identity) | observational ids do not retain an object after this call |
| [`stat_identity`](#stat_identity) | the metadata and the identity of the object a descriptor holds |
| [`retain_identity_at`](#retain_identity_at) | o_evtonly retains identity without data i/o after explicit read authorization |
| [`identity_at`](#identity_at) | the identity of the object a path relative to a directory names, without following a final symlink |
| [`stat_path`](#stat_path) | read a path's metadata relative to a directory |
| [`stat_mode`](#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| [`stat_birth`](#stat_birth) | the birth time of a stat record |
| [`unlink`](#unlink) | remove a name relative to a directory |
| [`unlink_force`](#unlink_force) | unlink, for a rooted entry whose attributes may protect it: no attribute protects an entry here, so it is unlink with the working directory refused |
| [`lock_fd`](#lock_fd) | flock: take or release an advisory whole-file lock on an open descriptor |
| [`rename`](#rename) | rename a path, each side relative to its own directory |
| [`symlink`](#symlink) | create a symbolic link at linkpath pointing to target |
| [`read_link`](#read_link) | read the target a symbolic link holds, as it was stored and not resolved |
| [`make_dir`](#make_dir) | create a directory relative to a directory |
| [`directory_init`](#directory_init) | start enumerating a directory from its first entry, whatever the descriptor's position, so entries made since it was opened are listed too |
| [`directory_next`](#directory_next) | read the next entry of a directory cursor |
| [`directory_refused_native`](#directory_refused_native) | the name the last directory_next refused, of which this system has none, since its names are bytes |
| [`directory_dnit`](#directory_dnit) | closedir consumes its stream even when the underlying close fails |
| [`access`](#access) | check access to a path relative to a directory |
| [`seek`](#seek) | reposition a descriptor's offset |
| [`fd_flags`](#fd_flags) | read a descriptor's descriptor-level flags (FD_CLOEXEC) |
| [`set_fd_flags`](#set_fd_flags) | set a descriptor's descriptor-level flags |
| [`pipe`](#pipe) | create a unidirectional pipe, both ends close-on-exec (see set_inheritable) unless an end takes a standard stream's number (see keep_stream) |
| [`set_inheritable`](#set_inheritable) | choose whether a descriptor stays open across exec |
| [`file_flags`](#file_flags) | read a descriptor's file-status flags (access mode, O_APPEND, O_NONBLOCK) |
| [`set_file_flags`](#set_file_flags) | set a descriptor's file-status flags |
| [`fork`](#fork) | create a child process by duplicating the caller |
| [`vfork`](#vfork) | create a child process |
| [`exec`](#exec) | replace the calling process image |
| [`wait`](#wait) | failures and no-event results leave the caller's status unchanged |
| [`wait_pid`](#wait_pid) | wait for a child to change state, as wait does without resource usage |
| [`terminate_child`](#terminate_child) | forcefully stop a spawned child without reaping it |
| [`setpgid`](#setpgid) | setpgid: set (or join) the process group ID of a process |
| [`getpgid`](#getpgid) | getpgid: read the process group ID of a process |
| [`getsid`](#getsid) | getsid: read the session ID of a process |
| [`terminal_reclaim`](#terminal_reclaim) | take the terminal back from a group spawn_redirected_in_foreground gave it to, whether or not anything is left of the group |
| [`terminate_group`](#terminate_group) | signal every process in a group without reaping any of them |
| [`kill_group`](#kill_group) | forcefully stop every process in a group without reaping any of them |
| [`release_group`](#release_group) | let the processes of a group outlive the child that leads it |
| [`probe_group`](#probe_group) | whether any process is left in a group, without signalling it |
| [`process_watch`](#process_watch) | make the end of the child `pid` a readiness event on `queue`, so the queue's wait returns once the child ends and can be reaped: a one-shot EVFILT_PROC NOTE_EXIT filter |
| [`process_unwatch`](#process_unwatch) | release a watch process_watch made, whether or not it fired |
| [`spawn`](#spawn) | create a child process running the given program |
| [`spawn_grouped`](#spawn_grouped) | create a child process running the given program, placed as the leader of its own new process group (see spawn_redirected_in_grouped) |
| [`spawn_in`](#spawn_in) | create a child process running the given program from `cwd` |
| [`spawn_redirected`](#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors |
| [`spawn_redirected_grouped`](#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed as the leader of its own new process group (see spawn_redirected_in_grouped) |
| [`spawn_redirected_in`](#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| [`spawn_redirected_in_grouped`](#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new process group |
| [`spawn_redirected_in_detached`](#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed as the leader of its own new session with no controlling terminal |
| [`spawn_redirected_in_foreground`](#spawn_redirected_in_foreground) | spawn a child as spawn_redirected_in_grouped does, with its group given the terminal this process's group has |
| [`spawn_with`](#spawn_with) | spawn a child with redirected streams, working directory, and explicit placement |
| [`getpid`](#getpid) | return the current process ID |
| [`open_file_limit`](#open_file_limit) | read this process's open-file limit |
| [`set_open_file_limit`](#set_open_file_limit) | set this process's open-file limit |
| [`locked_memory_limit`](#locked_memory_limit) | read this process's locked-memory limit in bytes |
| [`memory_status`](#memory_status) | read how much memory this process may use |
| [`signal_install`](#signal_install) | set the process's disposition of a signal |
| [`signal_restore`](#signal_restore) | put back a disposition signal_install returned |
| [`signal_ignored`](#signal_ignored) | whether the process ignores a signal, as one a parent started ignoring it does |
| [`console_watch`](#console_watch) | darwin has no console events |
| [`console_unwatch`](#console_unwatch) | darwin has no console events |
| [`ignore_sigpipe`](#ignore_sigpipe) | ignore SIGPIPE for this process |
| [`sleep`](#sleep) | suspend execution for the given number of nanoseconds |
| [`cpu_count`](#cpu_count) | the currently active processor count reads hw.activecpu, with a minimum of one if the query fails |
| [`cpu_features`](#cpu_features) | the running processor's instruction-set extensions |
| [`cpu_extensions`](#cpu_extensions) | whether the processor has each extension std can ask about |
| [`cpu_dit`](#cpu_dit) | whether the processor provides the data-independent-timing mode |
| [`thread_affinity`](#thread_affinity) | darwin has no hard CPU affinity: THREAD_AFFINITY_POLICY is a scheduling hint over tags, not a CPU set, so neither affinity primitive is offered |
| [`set_thread_affinity`](#set_thread_affinity) | darwin has no hard CPU affinity, so a thread cannot be pinned |
| [`thread_priority`](#thread_priority) | the calling thread's priority level |
| [`set_thread_priority`](#set_thread_priority) | move the calling thread to a priority level by its qos class |
| [`getcwd`](#getcwd) | get the current working directory, through getcwd(3), which honours `size` and reports a path that does not fit as ERANGE |
| [`executable_path`](#executable_path) | get the absolute path of the running executable |
| [`getenv`](#getenv) | look up an environment variable by name |
| [`temp_dir`](#temp_dir) | the directory designated for temporary files: $TMPDIR, else "/tmp" |
| [`environment_name_compare`](#environment_name_compare) | compare complete variable names, byte by byte |
| [`environment_name_compare_native`](#environment_name_compare_native) | environment_name_compare for names given by length, a name's bytes being its native units |
| [`known_folder`](#known_folder) | this host registers no folders by id, so naming one always fails |
| [`spawn_command_line`](#spawn_command_line) | a program takes an argument array here and no command line, so this always fails |
| [`spawn_command_line_with`](#spawn_command_line_with) | a program takes an argument array here and no command line, so this always fails |
| [`thread_block_enter`](#thread_block_enter) | install block as the calling thread's |
| [`thread_block`](#thread_block) | the calling thread's block, read from its pthread TSD without a system call |
| [`thread_exit_arm`](#thread_exit_arm) | run f(arg) when the calling thread ends, through a pthread key destructor |
| [`stack_bounds`](#stack_bounds) | the calling thread's stack bounds, recorded in its block when it was installed, or asked of libpthread on a thread std did not create |
| [`thread_exit_wipe`](#thread_exit_wipe) | wipe the calling thread's thread-local block as the thread ends |
| [`thread_spawn`](#thread_spawn) | create a joinable pthread and release it only through join or detach |
| [`thread_join`](#thread_join) | wait for a thread thread_spawn created to end, and release its native handle |
| [`thread_detach`](#thread_detach) | hand a thread's native teardown to libpthread, so it is never joined |
| [`thread_current_id`](#thread_current_id) | the calling thread's system-wide id |
| [`thread_current_name`](#thread_current_name) | copy the calling thread's name into name, null-terminated |
| [`thread_wait`](#thread_wait) | block until the value at addr changes from expected |
| [`thread_wait_until`](#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| [`thread_wake`](#thread_wake) | wake threads blocked in thread_wait on addr |
| [`thread_wake_all`](#thread_wake_all) | wake every thread blocked in thread_wait on addr, which thread_wake already does |
| [`io_queue_create`](#io_queue_create) | open a close-on-exec kqueue for queue, with the user event io_queue_wake posts already registered |
| [`io_queue_watch`](#io_queue_watch) | register one-shot readiness interest in a descriptor |
| [`duplicate_to`](#duplicate_to) | makes the descriptor to name what from names, closing whatever to named before, in one step |
| [`io_queue_rearm`](#io_queue_rearm) | arms again a registration the caller made with io_queue_watch |
| [`io_queue_unwatch`](#io_queue_unwatch) | drop both readiness filters of a descriptor, where one that is not registered is not an error |
| [`io_queue_poll`](#io_queue_poll) | collect ready completions, waiting up to timeout_ms |
| [`io_queue_wait`](#io_queue_wait) | wait up to timeout_ms for one completion and discard it |
| [`io_queue_wake`](#io_queue_wake) | wake a thread waiting on queue |
| [`io_queue_close`](#io_queue_close) | close the kqueue behind queue, where closing a closed queue returns 0 |
| [`watch_open`](#watch_open) | open a watcher with no watches |
| [`watch_close`](#watch_close) | close a watcher, ending every watch added to it |
| [`watch_waitable`](#watch_waitable) | what a wait can watch beside others: readable once a notice can be read |
| [`watch_attend`](#watch_attend) | have queue's wait return once the watcher has a notice to read |
| [`watch_leave`](#watch_leave) | take the watcher off a queue watch_attend put it on |
| [`watch_add`](#watch_add) | watch what path names against dirfd, as kind says |
| [`watch_drop`](#watch_drop) | end a watch, whose slot its caller may then release |
| [`watch_read`](#watch_read) | read the notices waiting, without waiting for one |
| [`sock_send`](#sock_send) | send bytes on a connected socket through write |
| [`sock_send_file`](#sock_send_file) | send part of a file on a connected socket without reading or moving the file's own offset |
| [`sock_recv`](#sock_recv) | raw native read semantics do not safely discard ancillary descriptor rights |
| [`local_stream_recv`](#local_stream_recv) | exclusively borrow the receive queue through peek and consume, including all aliases |
| [`local_stream_send_rights`](#local_stream_send_rights) | send bytes together with borrowed descriptor rights over a local stream |
| [`local_stream_recv_rights`](#local_stream_recv_rights) | receive bytes and SCM_RIGHTS descriptors on a local stream |
| [`sock_write_vector`](#sock_write_vector) | write a gather list to a socket |
| [`sock_send_message`](#sock_send_message) | send a gather list with an optional address and ancillary data |
| [`sock_receive_message`](#sock_receive_message) | raw recvmsg preserves native ancillary ownership and truncation behavior |
| [`sock_set_nonblocking`](#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| [`sock_connect_begin`](#sock_connect_begin) | start a connect on a nonblocking socket |
| [`sock_connect_poll`](#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| [`sock_close`](#sock_close) | close a socket |
| [`sock_create`](#sock_create) | create a blocking, close-on-exec socket |
| [`sock_create_flags`](#sock_create_flags) | create a socket with chosen blocking and inheritance, whose sends raise no SIGPIPE |
| [`sock_bind`](#sock_bind) | bind a socket to a local address |
| [`sock_listen`](#sock_listen) | mark a socket as accepting connections |
| [`sock_accept`](#sock_accept) | accept a connection as a blocking, close-on-exec socket |
| [`sock_accept_flags`](#sock_accept_flags) | accept a connection with chosen blocking and inheritance, as a socket whose sends raise no SIGPIPE |
| [`sock_connect`](#sock_connect) | connect a socket to a peer |
| [`sock_sendto`](#sock_sendto) | send bytes to an address |
| [`sock_peek_readable`](#sock_peek_readable) | peek at a stream socket without consuming or blocking |
| [`sock_recvfrom`](#sock_recvfrom) | receive bytes with the sender's address |
| [`sock_shutdown`](#sock_shutdown) | shut down one or both directions of a socket |
| [`sock_setopt`](#sock_setopt) | set a socket option |
| [`sock_getopt`](#sock_getopt) | read a socket option |
| [`sock_unacknowledged`](#sock_unacknowledged) | how many of the bytes a TCP socket has taken its peer has yet to acknowledge, whether they have been sent or not |
| [`sock_local_addr`](#sock_local_addr) | read a socket's local address |
| [`sock_remote_addr`](#sock_remote_addr) | read a connected socket's peer address |
| [`sock_inheritable`](#sock_inheritable) | whether a child process would inherit a socket |
| [`sock_set_rcvtimeo`](#sock_set_rcvtimeo) | set the receive timeout on a socket |
| [`sock_wait_readable`](#sock_wait_readable) | wait until a receive on a socket would not block, or the time passes |
| [`random_fill`](#random_fill) | fill a buffer with cryptographic random bytes via getentropy |
| [`clock_gettime`](#clock_gettime) | read a clock into a timespec |
| [`error_message`](#error_message) | a human-readable message for a negated errno |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `F_GETFD` | `i32` | `1` | fcntl commands |
| `F_SETFD` | `i32` | `2` |  |
| `F_GETFL` | `i32` | `3` |  |
| `F_SETFL` | `i32` | `4` |  |
| `FD_CLOEXEC` | `i32` | `1` |  |
| `O_NONBLOCK` | `i32` | `4` |  |
| `O_EVTONLY` | `i32` | `0x00008000` |  |
| `O_CLOEXEC` | `i32` | `0x01000000` |  |
| `separator` | `u8` | `'/'` | path |
| `STDIN_FD` | `i32` | `0` | portable constants |
| `STDOUT_FD` | `i32` | `1` |  |
| `STDERR_FD` | `i32` | `2` |  |
| `O_RDONLY` | `i32` | `0` |  |
| `O_WRONLY` | `i32` | `1` |  |
| `O_RDWR` | `i32` | `2` |  |
| `O_CREAT` | `i32` | `0x200` |  |
| `O_EXCL` | `i32` | `0x800` |  |
| `O_TRUNC` | `i32` | `0x400` |  |
| `O_APPEND` | `i32` | `8` |  |
| `O_DIRECTORY` | `i32` | `0x100000` |  |
| `O_NOFOLLOW` | `i32` | `0x00000100` |  |
| `AT_FDCWD` | `i32` | `-2` |  |
| `AT_SYMLINK_NOFOLLOW` | `i32` | `0x0020` |  |
| `AT_REMOVEDIR` | `i32` | `0x0080` |  |
| `X_OK` | `i32` | `1` | the access mode that asks whether a file may be executed or a directory searched |
| `LOCK_SH` | `i32` | `1` | advisory whole-file lock operations, passed to lock_fd |
| `LOCK_EX` | `i32` | `2` |  |
| `LOCK_NB` | `i32` | `4` |  |
| `LOCK_UN` | `i32` | `8` |  |
| `S_IFMT` | `u32` | `0o170000` |  |
| `S_IFDIR` | `u32` | `0o040000` |  |
| `S_IFREG` | `u32` | `0o100000` |  |
| `S_IFLNK` | `u32` | `0o120000` |  |
| `WNOHANG` | `i32` | `1` |  |
| `WUNTRACED` | `i32` | `2` |  |
| `WCONTINUED` | `i32` | `0x10` |  |
| `CLOCK_REALTIME` | `i32` | `0` |  |
| `CLOCK_MONOTONIC` | `i32` | `6` |  |
| `EPERM` | `i64` | `-1` |  |
| `ENOENT` | `i64` | `-2` |  |
| `ESRCH` | `i64` | `-3` |  |
| `EINTR` | `i64` | `-4` |  |
| `EIO` | `i64` | `-5` |  |
| `ENXIO` | `i64` | `-6` |  |
| `E2BIG` | `i64` | `-7` |  |
| `EBADF` | `i64` | `-9` |  |
| `ECHILD` | `i64` | `-10` |  |
| `EAGAIN` | `i64` | `-35` |  |
| `ENOMEM` | `i64` | `-12` |  |
| `EACCES` | `i64` | `-13` |  |
| `EFAULT` | `i64` | `-14` |  |
| `EBUSY` | `i64` | `-16` |  |
| `EEXIST` | `i64` | `-17` |  |
| `ENODEV` | `i64` | `-19` |  |
| `ENOTDIR` | `i64` | `-20` |  |
| `EISDIR` | `i64` | `-21` |  |
| `EINVAL` | `i64` | `-22` |  |
| `ENFILE` | `i64` | `-23` |  |
| `EMFILE` | `i64` | `-24` |  |
| `ETXTBSY` | `i64` | `-26` |  |
| `ENOSPC` | `i64` | `-28` |  |
| `EROFS` | `i64` | `-30` |  |
| `EPIPE` | `i64` | `-32` |  |
| `ELOOP` | `i64` | `-62` |  |
| `ENAMETOOLONG` | `i64` | `-63` |  |
| `ENOTEMPTY` | `i64` | `-66` |  |
| `ENOTSUP` | `i64` | `-45` |  |
| `ENOSYS` | `i64` | `-78` |  |
| `ERANGE` | `i64` | `-34` |  |
| `EADDRINUSE` | `i64` | `-48` |  |
| `ENETUNREACH` | `i64` | `-51` |  |
| `ECONNABORTED` | `i64` | `-53` |  |
| `ECONNRESET` | `i64` | `-54` |  |
| `ENOTCONN` | `i64` | `-57` |  |
| `ETIMEDOUT` | `i64` | `-60` |  |
| `ECONNREFUSED` | `i64` | `-61` |  |
| `EHOSTUNREACH` | `i64` | `-65` |  |
| `ECANCELED` | `i64` | `-89` |  |
| `EINTR_MAX_RETRIES` | `usize` | `8` |  |
| `AF_INET` | `i32` | `2` |  |
| `AF_INET6` | `i32` | `30` |  |
| `SOCK_STREAM` | `i32` | `1` |  |
| `SOCK_DGRAM` | `i32` | `2` |  |
| `SOL_SOCKET` | `i32` | `0xFFFF` |  |
| `SO_UNSUPPORTED` | `i32` | `-2147483648` |  |
| `SO_REUSEADDR` | `i32` | `4` |  |
| `SO_REUSEPORT` | `i32` | `0x0200` |  |
| `SO_EXCLUSIVEADDRUSE` | `i32` | `SO_UNSUPPORTED` |  |
| `SO_KEEPALIVE` | `i32` | `0x0008` |  |
| `SO_SNDBUF` | `i32` | `0x1001` |  |
| `SO_RCVBUF` | `i32` | `0x1002` |  |
| `SO_LINGER` | `i32` | `0x1080` | the header's SO_LINGER_SEC |
| `SO_RCVTIMEO` | `i32` | `0x1006` |  |
| `IPPROTO_IP` | `i32` | `0` |  |
| `IPPROTO_TCP` | `i32` | `6` |  |
| `IPPROTO_IPV6` | `i32` | `41` |  |
| `IP_TOS` | `i32` | `1` |  |
| `IPV6_V6ONLY` | `i32` | `27` |  |
| `IPV6_TCLASS` | `i32` | `36` |  |
| `TCP_NODELAY` | `i32` | `1` |  |
| `TCP_KEEPIDLE` | `i32` | `0x10` |  |
| `TCP_KEEPINTVL` | `i32` | `0x101` |  |
| `TCP_KEEPCNT` | `i32` | `0x102` |  |
| `TCP_FASTOPEN` | `i32` | `0x105` |  |
| `SHUT_RD` | `i32` | `0` |  |
| `SHUT_WR` | `i32` | `1` |  |
| `SHUT_RDWR` | `i32` | `2` |  |
| `SOCKADDR_IN_SIZE` | `usize` | `16` |  |
| `SOCKADDR_IN6_SIZE` | `usize` | `28` |  |
| `SOCKADDR_STORAGE_SIZE` | `usize` | `128` |  |
| `SCM_RIGHTS` | `i32` | `1` |  |
| `SCM_MAX_FD` | `usize` | `253` |  |
| `LOCAL_CONTROL_CAPACITY` | `usize` | `4096` |  |
| `CONNECT_PENDING` | `i64` | `1` | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `DNS_HOSTS_PATH` | `str` | `"/etc/hosts"` |  |

## Variables

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `_envp` | `usize` | `0` | environment (set by runtime at program start) |

## Types

### stat_t

```mach
pub rec stat_t {
    st_dev:            i32;
    st_mode:           u16;
    st_nlink:          u16;
    st_ino:            u64;
    st_uid:            u32;
    st_gid:            u32;
    st_rdev:           i32;
    st_atime:          i64;
    st_atime_nsec:     i64;
    st_mtime:          i64;
    st_mtime_nsec:     i64;
    st_ctime:          i64;
    st_ctime_nsec:     i64;
    st_birthtime:      i64;
    st_birthtime_nsec: i64;
    st_size:           i64;
    st_blocks:         i64;
    st_blksize:        i32;
    st_flags:          u32;
    st_gen:            u32;
    _reserved0:        i32;
    _reserved1:        i64;
    _reserved2:        i64;
}
```

darwin stat64 structure for file metadata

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
| `tv_nsec` | `i64` | nanoseconds, below one second |

### DirectoryCursor

```mach
pub rec DirectoryCursor {
    address: usize;
    active:  bool;
    ended:   bool;
    error:   i64;
    stream:  std.system.os.darwin.libsystem.DirectoryStream;
}
```

an open directory enumeration, which directory_init fills in place

| Field | Type | |
| :--- | :--- | :--- |
| `address` | `usize` | the cursor's own address, so a moved or foreign cursor is refused |
| `active` | `bool` | set from directory_init until directory_dnit |
| `ended` | `bool` | set once the stream reported its end |
| `error` | `i64` | the sticky negative errno of a failed read, 0 before one |
| `stream` | `std.system.os.darwin.libsystem.DirectoryStream` | the libSystem stream over a duplicate of the caller's descriptor |

### SignalAction

```mach
pub rec SignalAction {
    words: [2]usize;
}
```

one signal's whole disposition, in libSystem's layout

| Field | Type | |
| :--- | :--- | :--- |
| `words` | `[2]usize` | struct sigaction: the handler, then a 32-bit mask and 32-bit flags |

### WatchSlot

```mach
pub rec WatchSlot {
    next:   *WatchSlot;
    prev:   *WatchSlot;
    port:   *WatchPort;
    kind:   u32;
    dir:    i32;
    file:   i32;
    stamp:  u32;
    length: u32;
    name:   [256]u8;
}
```

one watch, held by its caller at a fixed address from watch_add to watch_drop

a directory's names are watched on a descriptor of the directory. a file is
watched on a descriptor of its own, which says it was written, and on one of
the directory that holds it, which says the name may hold another file now,
so the watch outlives a file replaced by a rename over it. the file is the
one its name leads to, through a symbolic link when the name is one

| Field | Type | |
| :--- | :--- | :--- |
| `next` | `*WatchSlot` | the slot added before this one |
| `prev` | `*WatchSlot` | the slot added after it |
| `port` | `*WatchPort` | the watcher it is added to, nil when it is not added |
| `kind` | `u32` | WATCH_ENTRIES or WATCH_FILE |
| `dir` | `i32` | the watched directory, or the one that holds the file, -1 once it left |
| `file` | `i32` | for a file, its descriptor, -1 while its path names nothing |
| `stamp` | `u32` | the read pass that last reported it changed |
| `length` | `u32` | the bytes of name |
| `name` | `[256]u8` | for a file, its terminated name in its directory |

### WatchPort

```mach
pub rec WatchPort {
    head:  *WatchSlot;
    fd:    i32;
    stamp: u32;
}
```

a watcher: a kqueue of its own and the slots watching through it, held by
its caller at a fixed address from watch_open to watch_close

| Field | Type | |
| :--- | :--- | :--- |
| `head` | `*WatchSlot` | the slots added, newest first |
| `fd` | `i32` | the kqueue, -1 when closed |
| `stamp` | `u32` | the read pass, so a slot is reported changed once in each |

## Functions

### terminate

```mach
#[noreturn]
pub fun terminate(code: i64)
```

exit the process with the given code

`_exit(2)`, not `exit(3)`: std registers no atexit handlers and the raw
trap this replaces ran none. `_exit` is declared `noreturn`, so nothing follows it.

| Parameter | |
| :--- | :--- |
| `code` | exit code |

### abort

```mach
#[cold]
#[noreturn]
pub fun abort()
```

abort the process immediately with exit code 255

the process-wide SIGABRT is what a debugger or crash reporter sees. if it
is ignored or handled, the exit below still ends the process.

### allocate

```mach
pub fun allocate(size: usize) ptr
```

map anonymous read-write memory

| Parameter | |
| :--- | :--- |
| `size` | bytes to map |
| **returns** | the mapping, or nil when size is 0 or mmap fails |

### deallocate

```mach
pub fun deallocate(p: ptr, size: usize) i64
```

unmap memory allocate mapped

| Parameter | |
| :--- | :--- |
| `p` | the mapping, nil returns 0 |
| `size` | the size it was mapped with, 0 returns 0 |
| **returns** | 0 on success, or negative errno |

### grow

```mach
pub fun grow(p: ptr, size: usize, new_size: usize, align: usize) ptr
```

grow a mapping in place by mapping the free range past it, never moved

| Parameter | |
| :--- | :--- |
| `p` | the mapping |
| `size` | its size, whole pages |
| `new_size` | the size wanted, whole pages and larger than size |
| `align` | the alignment a moved start would keep, unused |
| **returns** | p when grown, or nil with the mapping untouched |

### reserve

```mach
pub fun reserve(size: usize) ptr
```

reserve address space with no access, for commit to make usable a piece at a time

| Parameter | |
| :--- | :--- |
| `size` | bytes to reserve |
| **returns** | the page-aligned reservation, released with deallocate, or nil when size is 0 or mmap fails |

### commit

```mach
pub fun commit(p: ptr, size: usize) i64
```

make reserved pages readable and writable via mprotect

| Parameter | |
| :--- | :--- |
| `p` | page-aligned start inside a reservation |
| `size` | bytes to commit |
| **returns** | 0 on success, or negative errno |

### map_guarded

```mach
pub fun map_guarded(span: usize, page: usize, out: *ptr) i64
```

map storage for secret-welded data: span bytes between two inaccessible guard
pages, page aligned and zero-filled. xnu has no per-mapping dump exclusion

| Parameter | |
| :--- | :--- |
| `span` | usable bytes, a nonzero multiple of page |
| `page` | the page size |
| `out` | receives the first usable byte, one page past the mapping's start |
| **returns** | 0, or the negative errno of the step that failed, with nothing mapped |

### map_secret

```mach
pub fun map_secret(span: usize, page: usize, out: *ptr, locking: *bool) i64
```

map_guarded with the span locked in memory. a refused lock is reported as one

| Parameter | |
| :--- | :--- |
| `span` | usable bytes, a nonzero multiple of page |
| `page` | the page size |
| `out` | receives the first usable byte, one page past the mapping's start |
| `locking` | set when the failure was the kernel refusing to lock the span |
| **returns** | 0, or the negative errno of the step that failed, with nothing mapped |

### reallocate

```mach
pub fun reallocate(p: ptr, old_size: usize, new_size: usize) ptr
```

darwin has no mremap, allocate new, copy, free old

| Parameter | |
| :--- | :--- |
| `p` | the region |
| `old_size` | its size in bytes |
| `new_size` | the size it is to have |
| **returns** | the new region, nil with p left as it was when there is no memory, or nil with p freed for a new_size of 0 |

### page_size

```mach
pub fun page_size() usize
```

the size of a page, 16 KiB on apple silicon

| Parameter | |
| :--- | :--- |
| **returns** | the size in bytes |

### map_alignment

```mach
pub fun map_alignment() usize
```

the alignment map_file requires of an offset, the page size

| Parameter | |
| :--- | :--- |
| **returns** | the alignment in bytes |

### heap_region_base

```mach
pub fun heap_region_base() usize
```

the current end of the simulated program break

the first call reserves HEAP_RESERVE bytes of inaccessible address space, and
the break starts at its base

| Parameter | |
| :--- | :--- |
| **returns** | the current break address, or 0 when the reservation fails |

### heap_region_extend

```mach
pub fun heap_region_extend(addr: usize) usize
```

move the simulated program break up to addr

the pages between the old and the new break are made read-write. the break
never moves down and never past the reserve

| Parameter | |
| :--- | :--- |
| `addr` | the desired break address |
| **returns** | the break after the call, unchanged when addr is not above it, lies past the reserve or the commit fails, or 0 when the reserve cannot be made |

### protect

```mach
pub fun protect(p: ptr, size: usize, prot: u32) i64
```

change the protection of a memory region

| Parameter | |
| :--- | :--- |
| `p` | page-aligned start of the region |
| `size` | region size in bytes |
| `prot` | PROT_* bits |
| **returns** | 0 on success, or negative errno |

### lock

```mach
pub fun lock(p: ptr, size: usize) i64
```

lock a memory region into physical memory, keeping it out of swap

| Parameter | |
| :--- | :--- |
| `p` | start of the region |
| `size` | region size in bytes |
| **returns** | 0 on success, or negative errno |

### unlock

```mach
pub fun unlock(p: ptr, size: usize) i64
```

unlock a memory region lock locked

| Parameter | |
| :--- | :--- |
| `p` | start of the region |
| `size` | region size in bytes |
| **returns** | 0 on success, or negative errno |

### advise

```mach
pub fun advise(p: ptr, size: usize, advice: u32) i64
```

advise the kernel how a memory region will be accessed

| Parameter | |
| :--- | :--- |
| `p` | start of the region |
| `size` | region size in bytes |
| `advice` | MADV_* value |
| **returns** | 0 on success, or negative errno |

### map_file

```mach
pub fun map_file(fd: i32, offset: usize, size: usize, prot: u32, out: *ptr) i64
```

map part of a file into memory, shared with the file

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor to map |
| `offset` | byte offset into the file, a multiple of map_alignment() |
| `size` | bytes to map |
| `prot` | PROT_* bits |
| `out` | the mapping, written only on success |
| **returns** | 0 on success, or negative errno, EINVAL for a size of 0 or an offset above i64 range |

### sync_file

```mach
pub fun sync_file(p: ptr, size: usize) i64
```

flush a shared file mapping to its file and wait for the write

| Parameter | |
| :--- | :--- |
| `p` | start of the mapped region, nil returns 0 |
| `size` | region size in bytes, 0 returns 0 |
| **returns** | 0 on success, or negative errno |

### environ

```mach
pub fun environ() **u8
```

pointer to the environment captured by the runtime at program
start (null-terminated array of "NAME=value" strings). nil before
runtime init.

| Parameter | |
| :--- | :--- |
| **returns** | the array, or nil |

### read

```mach
pub fun read(fd: i32, buf: *u8, count: usize) i64
```

read bytes from a descriptor

a call EINTR interrupts is tried again, for at most EINTR_MAX_RETRIES attempts
in all

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `buf` | destination buffer |
| `count` | most bytes to read |
| **returns** | bytes read, 0 at end of file, or negative errno (EINTR once the retries run out) |

### write

```mach
pub fun write(fd: i32, buf: *u8, count: usize) i64
```

write bytes to a descriptor

a call EINTR interrupts is tried again, for at most EINTR_MAX_RETRIES attempts
in all

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `buf` | source bytes |
| `count` | bytes to write |
| **returns** | bytes written, or negative errno (EINTR once the retries run out) |

### write_vector

```mach
pub fun write_vector(fd: i32, vectors: *IoVector, count: usize) i64
```

write several buffers to a file descriptor in order, in one call

a call EINTR interrupts is tried again, for at most EINTR_MAX_RETRIES attempts
in all

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `vectors` | the buffers, in order |
| `count` | number of buffers |
| **returns** | bytes written, which may stop short of the whole, or negative errno |

### read_at

```mach
pub fun read_at(fd: i32, buf: *u8, count: usize, offset: u64) i64
```

positioned file access does not mutate the descriptor offset

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `buf` | receives the bytes |
| `count` | bytes to read at most |
| `offset` | where in the file to read |
| **returns** | bytes read, 0 at the end, or a negative native code |

### write_at

```mach
pub fun write_at(fd: i32, buf: *u8, count: usize, offset: u64) i64
```

write bytes at a file offset without moving the descriptor offset

a call EINTR interrupts is tried again, for at most EINTR_MAX_RETRIES attempts
in all

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `buf` | source bytes |
| `count` | bytes to write |
| `offset` | file offset to write at, above i64 range is EINVAL |
| **returns** | bytes written, or negative errno (EINTR once the retries run out) |

### open

```mach
pub fun open(dirfd: i32, path: *u8, flags: i32, mode: i32) i64
```

open a path relative to a directory descriptor

`mode` is only consulted by the kernel when `flags` carries O_CREAT, so it is
passed in the variadic tail only in that case. the two forms are not
interchangeable spellings of one call: apple arm64 passes the whole variadic
tail on the stack, so the no-O_CREAT form genuinely passes nothing rather
than passing an ignored register.
the descriptor is opened close-on-exec (see set_inheritable), except one that
takes a standard stream's number (see keep_stream).

| Parameter | |
| :--- | :--- |
| `dirfd` | directory descriptor the path resolves against, or AT_FDCWD |
| `path` | null-terminated path |
| `flags` | O_* flags |
| `mode` | permission bits for a created file. ignored without O_CREAT |
| **returns** | the new descriptor, or negative errno |

### close

```mach
pub fun close(fd: i32) i64
```

close a descriptor

a failed close does NOT mean the descriptor is still open: darwin has already
released it by the time an error is reported. callers must not retry, and
none do - the return exists to surface a deferred write error.

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| **returns** | 0, or a negative native code |

### sync_fd

```mach
pub fun sync_fd(fd: i32) i64
```

flush an open file's data and metadata to its backing storage

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| **returns** | 0, or a negative native code |

### set_mode

```mach
pub fun set_mode(fd: i32, mode: i32) i64
```

set a file's permission bits through an open descriptor

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `mode` | permission bits |
| **returns** | 0 on success, or negative errno |

### set_mode_at

```mach
pub fun set_mode_at(dirfd: i32, name: *u8, mode: i32) i64
```

set the permission bits of a path relative to a directory, without following
a final symlink

| Parameter | |
| :--- | :--- |
| `dirfd` | directory descriptor, or AT_FDCWD |
| `name` | null-terminated path, nil is EINVAL |
| `mode` | permission bits |
| **returns** | 0 on success, or negative errno |

### stat

```mach
pub fun stat(fd: i32, st: *stat_t) i64
```

read an open file's metadata

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `st` | receives the metadata |
| **returns** | 0 on success, or negative errno |

### publication_capabilities

```mach
pub fun publication_capabilities(fd: i32) i64
```

the cooperative publication capabilities of the filesystem holding fd

only a local apfs or hfs volume has any, and it has PUBLICATION_CLAIMS and
PUBLICATION_READ_RETAIN_REPLACE

| Parameter | |
| :--- | :--- |
| `fd` | an open descriptor on the filesystem |
| **returns** | the PUBLICATION_* bits, 0 when none applies, or negative errno |

### file_identity

```mach
pub fun file_identity(fd: i32, out: *std.system.file_identity.Identity) i64
```

observational ids do not retain an object after this call

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `out` | receives the result |
| **returns** | 0, or a negative native code |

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

### retain_identity_at

```mach
pub fun retain_identity_at(dirfd: i32, path: *u8, access: std.system.file_identity.Access, out: *std.system.file_identity.Identity) i64
```

o_evtonly retains identity without data i/o after explicit read authorization

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `path` | the name |
| `access` | what the retained descriptor may be used for |
| `out` | receives the result |
| **returns** | the descriptor, for the caller to close, or a negative native code |

### identity_at

```mach
pub fun identity_at(dirfd: i32, path: *u8, out: *std.system.file_identity.Identity) i64
```

the identity of the object a path relative to a directory names, without
following a final symlink

the identity is observational and retains nothing

| Parameter | |
| :--- | :--- |
| `dirfd` | directory descriptor, or AT_FDCWD |
| `path` | null-terminated path, nil is EINVAL |
| `out` | receives the identity, nil is EINVAL |
| **returns** | 0 on success, or negative errno |

### stat_path

```mach
pub fun stat_path(dirfd: i32, path: *u8, st: *stat_t, flags: i32) i64
```

read a path's metadata relative to a directory

| Parameter | |
| :--- | :--- |
| `dirfd` | directory descriptor, or AT_FDCWD |
| `path` | null-terminated path |
| `st` | receives the metadata |
| `flags` | AT_SYMLINK_NOFOLLOW to describe a final symlink itself, or 0 |
| **returns** | 0 on success, or negative errno |

### stat_mode

```mach
pub fun stat_mode(st: *stat_t) u32
```

read the type/permission bits from a filled stat buffer as a 32-bit word

st_mode is 16-bit in the darwin stat64 ABI (mode_t is __uint16_t). widen it
so portable callers read the mode uniformly with the 32-bit platforms.

| Parameter | |
| :--- | :--- |
| `st` | pointer to a filled stat_t |
| **returns** | the raw mode bits, widened to 32 bits |

### stat_birth

```mach
pub fun stat_birth(st: *stat_t, sec: *i64, nsec: *i64) bool
```

the birth time of a stat record

| Parameter | |
| :--- | :--- |
| `st` | pointer to a filled stat_t |
| `sec` | receives unix seconds |
| `nsec` | receives nanoseconds past sec |
| **returns** | true, darwin records a birth time for every file |

### unlink

```mach
pub fun unlink(dirfd: i32, path: *u8, flags: i32) i64
```

remove a name relative to a directory

| Parameter | |
| :--- | :--- |
| `dirfd` | directory descriptor, or AT_FDCWD |
| `path` | null-terminated path |
| `flags` | AT_REMOVEDIR to remove an empty directory, or 0 |
| **returns** | 0 on success, or negative errno |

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

### lock_fd

```mach
pub fun lock_fd(fd: i32, op: i32) i64
```

flock: take or release an advisory whole-file lock on an open descriptor

the lock lives on the open file description, not on the directory entry, so
darwin drops it when the last descriptor referring to that description is
closed, including the implicit close every exiting process performs, however
it exits. a holder that crashes therefore leaves no lock behind, which is what
makes a live holder distinguishable from a dead one's residue.

a directory descriptor is lockable on darwin, but windows cannot lock one, so
portable callers that want to exclude writers from a directory lock a regular
file inside it rather than the directory itself.

| Parameter | |
| :--- | :--- |
| `fd` | open descriptor to lock, which may refer to a directory |
| `op` | LOCK_SH, LOCK_EX or LOCK_UN, optionally combined with LOCK_NB |
| **returns** | 0 on success, or negative errno. EAGAIN when LOCK_NB was set and another holder has the lock |

### rename

```mach
pub fun rename(olddir: i32, oldpath: *u8, newdir: i32, newpath: *u8) i64
```

rename a path, each side relative to its own directory

| Parameter | |
| :--- | :--- |
| `olddir` | source directory descriptor, or AT_FDCWD |
| `oldpath` | source path |
| `newdir` | destination directory descriptor, or AT_FDCWD |
| `newpath` | destination path |
| **returns** | 0 on success, or negative errno |

### symlink

```mach
pub fun symlink(target: *u8, linkpath: *u8) i64
```

create a symbolic link at linkpath pointing to target

target is stored verbatim: a relative target stays relative, so the link
keeps resolving correctly after the containing tree is moved.

| Parameter | |
| :--- | :--- |
| `target` | path the link points to (stored as given, not resolved) |
| `linkpath` | path of the link to create |
| **returns** | 0 on success, or negative errno |

### read_link

```mach
pub fun read_link(path: *u8, buf: *u8, size: usize) i64
```

read the target a symbolic link holds, as it was stored and not resolved

the target is copied with its terminator. one that does not fit is ERANGE and
leaves the buffer unspecified

| Parameter | |
| :--- | :--- |
| `path` | path of the link |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the target, excluding the terminator, or negative errno, EINVAL when path names no symbolic link |

### make_dir

```mach
pub fun make_dir(dirfd: i32, path: *u8, mode: i32) i64
```

create a directory relative to a directory

| Parameter | |
| :--- | :--- |
| `dirfd` | directory descriptor, or AT_FDCWD |
| `path` | null-terminated path |
| `mode` | permission bits, before the umask |
| **returns** | 0 on success, or negative errno |

### directory_init

```mach
pub fun directory_init(out: *DirectoryCursor, fd: i32) DirectoryInitResult
```

start enumerating a directory from its first entry, whatever the descriptor's
position, so entries made since it was opened are listed too

| Parameter | |
| :--- | :--- |
| `out` | the cursor, zeroed or one directory_dnit closed |
| `fd` | an open directory descriptor. it and its aliases lend their enumeration and seek access to the cursor until directory_dnit |
| **returns** | a zero code, or EINVAL for a cursor in use, ENOTDIR or a native code |

### directory_next

```mach
pub fun directory_next(cursor: *DirectoryCursor, out: *DirectoryEntry) i64
```

read the next entry of a directory cursor

a failure is sticky, so every later call returns the same code. a record
with an empty name, a name or terminator past its extent, or a null byte
inside the name is EIO

| Parameter | |
| :--- | :--- |
| `cursor` | a cursor directory_init activated |
| `out` | receives the entry, whose name is borrowed until the next cursor operation |
| **returns** | 1 with an entry, 0 at the end, EINVAL for a cursor that is not active, or negative errno |

### directory_refused_native

```mach
pub fun directory_refused_native(cursor: *DirectoryCursor, out: *std.system.os.shared.NativeEntry) i64
```

the name the last directory_next refused, of which this system has none, since
its names are bytes

| Parameter | |
| :--- | :--- |
| `cursor` | a cursor directory_init made active |
| `out` | left as it was |
| **returns** | 0, or EINVAL for an inactive or moved cursor |

### directory_dnit

```mach
pub fun directory_dnit(cursor: *DirectoryCursor) i64
```

closedir consumes its stream even when the underlying close fails

| Parameter | |
| :--- | :--- |
| `cursor` | the cursor |
| **returns** | 0, or a negative native code |

### access

```mach
pub fun access(dirfd: i32, path: *u8, mode: i32, flags: i32) i64
```

check access to a path relative to a directory

| Parameter | |
| :--- | :--- |
| `dirfd` | directory descriptor, or AT_FDCWD |
| `path` | null-terminated path |
| `mode` | R_OK, W_OK and X_OK bits, or F_OK |
| `flags` | AT_* flags |
| **returns** | 0 when accessible, or negative errno |

### seek

```mach
pub fun seek(fd: i32, offset: i64, whence: i32) i64
```

reposition a descriptor's offset

lseek's failure sentinel is exactly -1, not "negative": the success value is
a file offset, which is never negative but IS returned as a signed 64-bit
number that a caller may legitimately compare against. testing for the
documented sentinel rather than for a sign keeps that distinction.

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| `offset` | the distance to move, from the point whence names |
| `whence` | SEEK_SET, SEEK_CUR or SEEK_END |
| **returns** | the resulting absolute offset, or negative errno |

### fd_flags

```mach
pub fun fd_flags(fd: i32) i64
```

read a descriptor's descriptor-level flags (FD_CLOEXEC)

F_GETFD is a TWO-argument fcntl: it reads no third argument, so none is
passed. that is not a micro-optimisation - on apple arm64 the variadic tail
is stack-passed, so "pass a dummy zero" and "pass nothing" put genuinely
different bytes at the callee's stack slot. the two forms are kept distinct
everywhere fcntl is called.

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| **returns** | the flag word, or negative errno |

### set_fd_flags

```mach
pub fun set_fd_flags(fd: i32, flags: i32) i64
```

set a descriptor's descriptor-level flags

F_SETFD is a three-argument fcntl: exactly one int rides the variadic tail.

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| `flags` | the flag word, FD_CLOEXEC or 0 |
| **returns** | 0 on success, or negative errno |

### pipe

```mach
pub fun pipe(fds: *i32) i64
```

create a unidirectional pipe, both ends close-on-exec (see set_inheritable)
unless an end takes a standard stream's number (see keep_stream)

darwin has no pipe2, so the flag is set after the pipe exists and a fork on
another thread in between keeps the ends.

| Parameter | |
| :--- | :--- |
| `fds` | pointer to two i32s. fds[0] = read end, fds[1] = write end |
| **returns** | 0 on success, or negative errno with nothing left open |

### set_inheritable

```mach
pub fun set_inheritable(fd: i32, inheritable: bool) i64
```

choose whether a descriptor stays open across exec

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| `inheritable` | true to keep it across exec, false to close it there |
| **returns** | 0 on success, or negative errno |

### file_flags

```mach
pub fun file_flags(fd: i32) i64
```

read a descriptor's file-status flags (access mode, O_APPEND, O_NONBLOCK)

F_GETFL, like F_GETFD, takes no third argument.

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| **returns** | the status flag word, or negative errno |

### set_file_flags

```mach
pub fun set_file_flags(fd: i32, flags: i32) i64
```

set a descriptor's file-status flags

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| `flags` | the status flag word, which replaces the one it has |
| **returns** | 0 on success, or negative errno |

### fork

```mach
pub fun fork() i64
```

create a child process by duplicating the caller

| Parameter | |
| :--- | :--- |
| **returns** | child PID in the parent, 0 in the child, or negative errno |

### vfork

```mach
pub fun vfork() i64
```

create a child process

darwin vfork(2) shares the parent's stack frame until exec/exit, so a normal
mach wrapper returning from it overwrites the parent's return address. this
wrapper forwards to fork(2), matching its documented fork-only contract.

| Parameter | |
| :--- | :--- |
| **returns** | child PID in the parent, 0 in the child, or negative errno |

### exec

```mach
pub fun exec(pathname: *u8, argv: **u8, envp: Environment) i64
```

replace the calling process image. returns only on failure

| Parameter | |
| :--- | :--- |
| `pathname` | the nul-terminated path of the executable |
| `argv` | the nil-terminated arguments, the program's name first |
| `envp` | the environment the program starts with, given entries or inherited |
| **returns** | negative errno |

### wait

```mach
pub fun wait(pid: i64, status: *std.system.os.shared.ProcessStatus, options: i32, rusage: *u8) std.system.os.shared.WaitResult
```

failures and no-event results leave the caller's status unchanged

| Parameter | |
| :--- | :--- |
| `pid` | the child, or -1 for any |
| `status` | receives the child's status |
| `options` | WNOHANG and the other wait flags |
| `rusage` | receives the resource usage, or nil |
| **returns** | the child and its error, or neither when there is no event |

### wait_pid

```mach
pub fun wait_pid(pid: i64, status: *std.system.os.shared.ProcessStatus, options: i32) std.system.os.shared.WaitResult
```

wait for a child to change state, as wait does without resource usage

| Parameter | |
| :--- | :--- |
| `pid` | the child, or -1 for any child |
| `status` | receives the decoded status when a child changed state, may be nil |
| `options` | WNOHANG, WUNTRACED, WCONTINUED |
| **returns** | the pid of the child that changed state, 0 under WNOHANG when nothing changed, or an error tagged PROCESS_OP_WAIT |

### terminate_child

```mach
pub fun terminate_child(pid: i64) i64
```

forcefully stop a spawned child without reaping it

waitid with WNOWAIT first asks the kernel to verify that `pid` is still a
child of this process. this rejects unknown and already-reaped PIDs before
kill can affect them, while preserving an exited child's wait status.
callers must not concurrently reap this child through wait or wait_pid: a
reaper could release the numeric PID between the ownership check and kill.

| Parameter | |
| :--- | :--- |
| `pid` | child process ID returned by spawn |
| **returns** | 0 on success, or negative errno |

### setpgid

```mach
pub fun setpgid(pid: i64, pgid: i64) i64
```

setpgid: set (or join) the process group ID of a process

| Parameter | |
| :--- | :--- |
| `pid` | target process ID (0 = caller) |
| `pgid` | desired process group ID (0 = pid becomes the leader of a new group) |
| **returns** | 0 on success, or negative errno |

### getpgid

```mach
pub fun getpgid(pid: i64) i64
```

getpgid: read the process group ID of a process

| Parameter | |
| :--- | :--- |
| `pid` | target process ID (0 = caller) |
| **returns** | process group ID, or negative errno |

### getsid

```mach
pub fun getsid(pid: i64) i64
```

getsid: read the session ID of a process

| Parameter | |
| :--- | :--- |
| `pid` | target process ID (0 = caller) |
| **returns** | session ID, or negative errno |

### terminal_reclaim

```mach
pub fun terminal_reclaim(group: i64) i64
```

take the terminal back from a group spawn_redirected_in_foreground gave it to,
whether or not anything is left of the group

| Parameter | |
| :--- | :--- |
| `group` | the child's group |
| **returns** | 0, also when the group does not have the terminal, or negative errno |

### terminate_group

```mach
pub fun terminate_group(pgid: i64) i64
```

signal every process in a group without reaping any of them

unlike terminate_child, there is no waitid ownership probe first: a process
group is not tracked as a child of this process, so kill(-pgid, SIGTERM) is
the only available primitive. surviving members stay individually waitable
through wait/wait_any exactly as before.

| Parameter | |
| :--- | :--- |
| `pgid` | process group ID (must be > 0, as a negated pgid targets the whole group) |
| **returns** | 0 on success, or negative errno |

### kill_group

```mach
pub fun kill_group(pgid: i64) i64
```

forcefully stop every process in a group without reaping any of them

the group's members get SIGKILL, which none of them can catch or ignore.
as with terminate_group there is no ownership probe, and members stay
individually waitable.

| Parameter | |
| :--- | :--- |
| `pgid` | process group ID (must be > 0) |
| **returns** | 0 on success, or negative errno |

### release_group

```mach
pub fun release_group(pgid: i64) i64
```

let the processes of a group outlive the child that leads it

reaping a child leaves the rest of its group running, so there is nothing to undo.

| Parameter | |
| :--- | :--- |
| `pgid` | process group ID (must be > 0) |
| **returns** | 0, or EINVAL |

### probe_group

```mach
pub fun probe_group(pgid: i64) i64
```

whether any process is left in a group, without signalling it

kill(-pgid, 0) checks for members and delivers nothing. a member this
process may not signal still counts, so EPERM reads as present.

| Parameter | |
| :--- | :--- |
| `pgid` | process group ID (must be > 0) |
| **returns** | 0 while a member is left, ESRCH once none is, or another negative errno |

### process_watch

```mach
pub fun process_watch(queue: *std.system.os.shared.IoQueue, pid: i64, context: u64) i64
```

make the end of the child `pid` a readiness event on `queue`, so the queue's
wait returns once the child ends and can be reaped: a one-shot EVFILT_PROC
NOTE_EXIT filter

| Parameter | |
| :--- | :--- |
| `queue` | the queue whose wait the child's end returns |
| `pid` | the child to watch |
| `context` | the nonzero context the event carries |
| **returns** | the watch, which process_unwatch releases, or negative errno (ESRCH when the child has already ended, and can be reaped) |

### process_unwatch

```mach
pub fun process_unwatch(queue: *std.system.os.shared.IoQueue, watch: i64) i64
```

release a watch process_watch made, whether or not it fired

| Parameter | |
| :--- | :--- |
| `queue` | the queue process_watch was given |
| `watch` | the watch it returned |
| **returns** | 0, or the negative errno |

### spawn

```mach
pub fun spawn(pathname: *u8, argv: **u8, envp: Environment) i64
```

create a child process running the given program

closes inherited file descriptors >= 3 in the child before exec to
prevent leaking parent FDs (pipes, sockets, etc.) to the child.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| **returns** | child PID on success, or negative errno |

### spawn_grouped

```mach
pub fun spawn_grouped(pathname: *u8, argv: **u8, envp: Environment) i64
```

create a child process running the given program, placed as the leader of
its own new process group (see spawn_redirected_in_grouped)

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| **returns** | child PID on success, or negative errno. the child's pgid equals its pid |

### spawn_in

```mach
pub fun spawn_in(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8) i64
```

create a child process running the given program from `cwd`

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_redirected

```mach
pub fun spawn_redirected(pathname: *u8, argv: **u8, envp: Environment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with its standard streams bound to
caller-supplied descriptors.

forks, duplicates each non-negative descriptor onto the matching
standard stream (-1 inherits the parent's stream), closes inherited
descriptors >= 3 (including both ends of a capture pipe), and execs.
the parent keeps ownership of the passed descriptors. pairing one with
a pipe end lets the parent stream the child's stdio. the child exits
126 when a redirect fails and 127 when exec fails.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_redirected_grouped

```mach
pub fun spawn_redirected_grouped(pathname: *u8, argv: **u8, envp: Environment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with its standard streams bound to caller-supplied
descriptors, placed as the leader of its own new process group (see
spawn_redirected_in_grouped)

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno. the child's pgid equals its pid |

### spawn_redirected_in

```mach
pub fun spawn_redirected_in(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with redirected streams and an explicit working directory

`cwd` is the directory the child starts in, or nil to inherit the parent's.
the chdir happens in the child, after the fork, so the parent's own
working directory is untouched. passing it here rather than prefixing a `cd`
onto a shell command keeps the path out of the command line, where it would
have to survive a quoting convention the target program may not share
(mach#2587).

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_redirected_in_grouped

```mach
pub fun spawn_redirected_in_grouped(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with redirected streams and an explicit working directory,
placed as the leader of its own new process group

the child alone creates the group and acknowledges it through a private pipe.
the parent returns only after receiving readiness, so immediate group signals
cannot race establishment. failed handshakes close their pipes and reap the
unexposed child before returning the native error.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno. the child's pgid equals its pid |

### spawn_redirected_in_detached

```mach
pub fun spawn_redirected_in_detached(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with redirected streams and an explicit working directory,
placed as the leader of its own new session with no controlling terminal

the grouped spawn's handshake with setsid in place of setpgid. a session
leader also leads its own process group, so the child's pgid equals its pid
and terminate_group reaches it. with no controlling terminal, an open of
/dev/tty in the child or anything it starts fails rather than reaching the
terminal this process runs in.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno. the child's sid and pgid equal its pid |

### spawn_redirected_in_foreground

```mach
pub fun spawn_redirected_in_foreground(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child as spawn_redirected_in_grouped does, with its group given the
terminal this process's group has

the child takes the terminal itself before its exec, so it never reads as a
background process and is never stopped for it. a process with no controlling
terminal, or one whose own group is in the background, has none to give, and the
child is then merely grouped. terminal_reclaim takes the terminal back

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno. the child's pgid equals its pid |

### spawn_with

```mach
pub fun spawn_with(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, placement: SpawnPlacement) i64
```

spawn a child with redirected streams, working directory, and explicit placement

when placement is pty{slave_fd}, any -1 stream defaults to slave_fd and the
child starts in a new session with slave_fd as its controlling terminal.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit (or slave_fd for pty) |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit (or slave_fd for pty) |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit (or slave_fd for pty) |
| `placement` | child group, terminal, or PTY placement |
| **returns** | child PID on success, or negative errno |

### getpid

```mach
pub fun getpid() i64
```

return the current process ID

| Parameter | |
| :--- | :--- |
| **returns** | process ID |

### open_file_limit

```mach
pub fun open_file_limit(out: *std.system.os.shared.FileLimit) i64
```

read this process's open-file limit.

darwin refuses a soft limit above kern.maxfilesperproc even when the hard
limit is RLIM_INFINITY (setrlimit(2) COMPATIBILITY), so the ceiling is the
smaller of the two. this is the rule Go's runtime applies before raising the
limit (os/rlimit_darwin.go)

| Parameter | |
| :--- | :--- |
| `out` | filled with the limit in force |
| **returns** | 0, or a negative native code |

### set_open_file_limit

```mach
pub fun set_open_file_limit(limit: std.system.os.shared.FileLimit) i64
```

set this process's open-file limit. ceiling is ignored, and darwin's own
refusal of a soft limit above its per-process maximum passes through

| Parameter | |
| :--- | :--- |
| `limit` | the soft and hard limits to set |
| **returns** | 0, or a negative native code |

### locked_memory_limit

```mach
pub fun locked_memory_limit(out: *std.system.os.shared.MemoryLimit) i64
```

read this process's locked-memory limit in bytes

| Parameter | |
| :--- | :--- |
| `out` | filled with the limit in force |
| **returns** | 0, or a negative native code |

### memory_status

```mach
pub fun memory_status(out: *std.system.os.shared.MemoryStatus) i64
```

read how much memory this process may use

hw.memsize is the machine's memory, and kern.memorystatus_level the percentage of
it the kernel holds to be available, free and file-backed pages alike, which is
what it decides by when it runs short. darwin has no limit around a group of
processes

| Parameter | |
| :--- | :--- |
| `out` | filled with the limit and what is available under it |
| **returns** | 0, or a negative native code |

### signal_install

```mach
pub fun signal_install(signal: i32, handler: usize, blocked: u64, restart: bool, previous: *SignalAction) i64
```

set the process's disposition of a signal

| Parameter | |
| :--- | :--- |
| `signal` | the signal number |
| `handler` | SIG_DFL, SIG_IGN or the address of a platform-convention fun(i32) |
| `blocked` | the signals held back while the handler runs, bit n - 1 for signal n |
| `restart` | a call the signal interrupts starts over |
| `previous` | receives the disposition replaced, nil to discard it |
| **returns** | 0, or a negative errno with the disposition unchanged |

### signal_restore

```mach
pub fun signal_restore(signal: i32, previous: *SignalAction) i64
```

put back a disposition signal_install returned

| Parameter | |
| :--- | :--- |
| `signal` | the signal number |
| `previous` | the disposition to set |
| **returns** | 0, or a negative errno |

### signal_ignored

```mach
pub fun signal_ignored(signal: i32) i64
```

whether the process ignores a signal, as one a parent started ignoring it does

| Parameter | |
| :--- | :--- |
| `signal` | the signal number |
| **returns** | 1 when it is ignored, 0 when it is not, or a negative errno |

### console_watch

```mach
pub fun console_watch(handler: usize) i64
```

darwin has no console events

| Parameter | |
| :--- | :--- |
| `handler` | unused |
| **returns** | always ENOTSUP |

### console_unwatch

```mach
pub fun console_unwatch(handler: usize) i64
```

darwin has no console events

| Parameter | |
| :--- | :--- |
| `handler` | unused |
| **returns** | always ENOTSUP |

### ignore_sigpipe

```mach
pub fun ignore_sigpipe() i64
```

ignore SIGPIPE for this process

the disposition is process-wide, so subsequent writes from every thread
return EPIPE when their pipe has no reader instead of terminating the process.
a child a spawn function starts gets the default back, unless this process
was itself started ignoring the signal. exec leaves it ignored.

| Parameter | |
| :--- | :--- |
| **returns** | 0 on success, or negative errno |

### sleep

```mach
pub fun sleep(nsec: i64)
```

suspend execution for the given number of nanoseconds

a signal that cuts the sleep short leaves the unslept remainder in `rem`, and
the sleep goes on for that, so it neither ends early nor starts over

| Parameter | |
| :--- | :--- |
| `nsec` | nanoseconds to sleep |

### cpu_count

```mach
pub fun cpu_count() i64
```

the currently active processor count
reads hw.activecpu, with a minimum of one if the query fails

| Parameter | |
| :--- | :--- |
| **returns** | the count, at least 1 |

### cpu_features

```mach
pub fun cpu_features(out: *std.system.cpu.features.Features) i64
```

the running processor's instruction-set extensions

x86_64 reads cpuid and xcr0, which need no OS, except that darwin saves avx-512
state only after a thread first uses it, so xcr0 leaves it out until then and
hw.optional.avx512f answers instead. aarch64 asks sysctl for
hw.optional.arm.FEAT_SHA256, FEAT_AES and FEAT_PMULL, each an int that is 0
or absent when the processor lacks it, as hw.activecpu is read above

| Parameter | |
| :--- | :--- |
| `out` | filled with the extensions the processor has |
| **returns** | 0, or a negative native code |

### cpu_extensions

```mach
pub fun cpu_extensions(out: *std.system.cpu.extension.table.Answers) i64
```

whether the processor has each extension std can ask about

x86_64 reads cpuid and xcr0. darwin saves avx-512 state only after a thread first uses it,
so xcr0 leaves it out until then, and hw.optional.avx512f says that it will. aarch64 asks
sysctl for hw.optional.arm.\<name>, and a name this kernel does not know reads unknown

| Parameter | |
| :--- | :--- |
| `out` | receives the answer for each, in the order of the rows |
| **returns** | 0 |

### cpu_dit

```mach
pub fun cpu_dit() i64
```

whether the processor provides the data-independent-timing mode

aarch64 asks sysctl for hw.optional.arm.FEAT_DIT, as `cpu_features` asks for
FEAT_SHA256. a failed read counts as absent, since the caller fails closed

| Parameter | |
| :--- | :--- |
| **returns** | 1 when present, 0 when absent or unreadable, ENOTSUP on x86_64 |

### thread_affinity

```mach
pub fun thread_affinity(words: *u64, capacity: usize, out_count: *usize) i64
```

darwin has no hard CPU affinity: THREAD_AFFINITY_POLICY is a scheduling hint
over tags, not a CPU set, so neither affinity primitive is offered

| Parameter | |
| :--- | :--- |
| `words` | ignored |
| `capacity` | ignored |
| `out_count` | ignored |
| **returns** | ENOTSUP |

### set_thread_affinity

```mach
pub fun set_thread_affinity(words: *u64, count: usize) i64
```

darwin has no hard CPU affinity, so a thread cannot be pinned

| Parameter | |
| :--- | :--- |
| `words` | ignored |
| `count` | ignored |
| **returns** | ENOTSUP |

### thread_priority

```mach
pub fun thread_priority() i64
```

the calling thread's priority level

a qos class of utility or below (background) reads as background, anything
else, unspecified included, as normal

| Parameter | |
| :--- | :--- |
| **returns** | THREAD_PRIORITY_NORMAL or THREAD_PRIORITY_BACKGROUND |

### set_thread_priority

```mach
pub fun set_thread_priority(level: u8) i64
```

move the calling thread to a priority level by its qos class

a thread already at the level is left as it is. background is utility,
normal is default

| Parameter | |
| :--- | :--- |
| `level` | THREAD_PRIORITY_NORMAL or THREAD_PRIORITY_BACKGROUND |
| **returns** | 0, EINVAL for another level, or pthread_set_qos_class_self_np's negated error |

### getcwd

```mach
pub fun getcwd(buf: *u8, size: usize) i64
```

get the current working directory, through getcwd(3), which honours `size` and
reports a path that does not fit as ERANGE

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of path on success, or negative errno |

### executable_path

```mach
pub fun executable_path(buf: *u8, size: usize) i64
```

get the absolute path of the running executable

_NSGetExecutablePath gives the path dyld loaded the image by, which may be
relative or pass through symlinks, so realpath resolves it to the absolute
path with symlinks resolved that linux reports. realpath never writes more
than REALPATH_MAX, so both reads use buffers of that size and only the copy
out honours `size`, reporting a path that does not fit as ERANGE as getcwd
does. a loaded path past REALPATH_MAX, which realpath could not resolve, is
ENAMETOOLONG

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the path, excluding the terminator, or negative errno |

### getenv

```mach
pub fun getenv(name: *u8, buf: *u8, cap: usize) i64
```

look up an environment variable by name

when the value fits (ret \< cap) it is copied and null-terminated.
always returns the full value length, so ret >= cap signals truncation
(buffer contents unspecified) and ret + 1 is the capacity to retry with.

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

### spawn_command_line

```mach
pub fun spawn_command_line(application: *u8, command_line: *u8, envp: Environment, cwd: *u8) i64
```

a program takes an argument array here and no command line, so this always fails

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

a program takes an argument array here and no command line, so this always fails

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

### thread_block_enter

```mach
pub fun thread_block_enter(block: *std.system.os.shared.ThreadBlock) i64
```

install block as the calling thread's

| Parameter | |
| :--- | :--- |
| `block` | the block to install, kept valid while it is installed |
| **returns** | 0, or the negated refusal of pthread_key_create or pthread_setspecific |

### thread_block

```mach
pub fun thread_block() *std.system.os.shared.ThreadBlock
```

the calling thread's block, read from its pthread TSD without a system call

| Parameter | |
| :--- | :--- |
| **returns** | the block, or nil on a thread nothing installed one on |

### thread_exit_arm

```mach
pub fun thread_exit_arm(f: std.system.os.shared.ExitRoutine, arg: ptr) i64
```

run f(arg) when the calling thread ends, through a pthread key destructor

the key is made once, with the f of the first call as its destructor, so every
call in a process passes the same routine. libpthread runs it as the thread
exits, before its thread-local storage is torn down or after, in no stated
order, so f reaches its state through arg alone

| Parameter | |
| :--- | :--- |
| `f` | the routine to run |
| `arg` | the value it is given |
| **returns** | 0 once armed, or the negated refusal of pthread_key_create or pthread_setspecific |

### stack_bounds

```mach
pub fun stack_bounds(low: *usize, high: *usize) bool
```

the calling thread's stack bounds, recorded in its block when it was
installed, or asked of libpthread on a thread std did not create

| Parameter | |
| :--- | :--- |
| `low` | receives the lowest address, written only when known |
| `high` | receives the highest address plus one, written only when known |
| **returns** | true, libpthread knows every thread's stack |

### thread_exit_wipe

```mach
pub fun thread_exit_wipe()
```

wipe the calling thread's thread-local block as the thread ends

thread-locals may hold secrets, so the whole block is zeroed with stores no
pass removes. nothing may read a thread-local after this

### thread_spawn

```mach
pub fun thread_spawn(
    f: fun(*u8), arg: *u8, state: *i64, reclaimable: *u32,
    owner: ptr, owner_size: usize, name: *u8,
    stack_reserve: usize, stack_commit: usize, native: *usize,
) i64
```

create a joinable pthread and release it only through join or detach

| Parameter | |
| :--- | :--- |
| `f` | the function the thread runs |
| `arg` | its argument |
| `state` | the join state, 0 at the start. the thread sets it to 1 as it ends, or frees owner when a detach changed it first |
| `reclaimable` | set to 1 once a thread that was not detached has left its storage |
| `owner` | the thread's record |
| `owner_size` | the record's size |
| `name` | its diagnostic name, empty for none |
| `stack_reserve` | the stack's address space in bytes |
| `stack_commit` | 0, any other value is refused |
| `native` | receives the native thread |
| **returns** | the thread's id, or a negative native code |

### thread_join

```mach
pub fun thread_join(native: usize, reclaimable: *u32) i64
```

wait for a thread thread_spawn created to end, and release its native handle

| Parameter | |
| :--- | :--- |
| `native` | the handle thread_spawn stored |
| `reclaimable` | unused, the join is itself the teardown barrier |
| **returns** | 0, or pthread_join's negated error |

### thread_detach

```mach
pub fun thread_detach(native: usize) i64
```

hand a thread's native teardown to libpthread, so it is never joined

| Parameter | |
| :--- | :--- |
| `native` | the handle thread_spawn stored |
| **returns** | 0, or pthread_detach's negated error |

### thread_current_id

```mach
pub fun thread_current_id() i64
```

the calling thread's system-wide id

| Parameter | |
| :--- | :--- |
| **returns** | the id, or pthread_threadid_np's negated error |

### thread_current_name

```mach
pub fun thread_current_name(name: *u8, cap: usize) i64
```

copy the calling thread's name into name, null-terminated

| Parameter | |
| :--- | :--- |
| `name` | destination buffer |
| `cap` | capacity of name including the terminator, 0 is EINVAL |
| **returns** | the name's length, or pthread_getname_np's negated error |

### thread_wait

```mach
pub fun thread_wait(addr: *u32, expected: u32) i64
```

block until the value at addr changes from expected

returns at once if *addr does not equal expected, all 64 bits compared where
linux compares the low 32 (OS-CONTRACT.md, threads). spurious wakeups are
possible and are expected: bucket sharing means a wake for a different
address can land here (see the bucket-table note above), so every caller must
re-test its own condition in a loop.

| Parameter | |
| :--- | :--- |
| `addr` | pointer to the futex word |
| `expected` | value to compare against |
| **returns** | 0 after a wake or a mismatch, or negative errno |

### thread_wait_until

```mach
pub fun thread_wait_until(addr: *u32, expected: u32, deadline: *std.system.os.shared.Timespec) i64
```

block until the word changes or an absolute monotonic deadline is reached

| Parameter | |
| :--- | :--- |
| `addr` | the word to wait on |
| `expected` | the value it is waited on to leave |
| `deadline` | when to give up, on the monotonic clock |
| **returns** | 0 after a wake or a mismatch, ETIMEDOUT at the deadline, or a negative native code |

### thread_wake

```mach
pub fun thread_wake(addr: *u32) i64
```

wake threads blocked in thread_wait on addr

broadcasts rather than signals: buckets are shared by address hash, so a
signal could be delivered to a waiter on an unrelated address and the wake
this call was meant to deliver would be lost.

| Parameter | |
| :--- | :--- |
| `addr` | pointer to the futex word |
| **returns** | 0 on success, or negative errno |

### thread_wake_all

```mach
pub fun thread_wake_all(addr: *u32) i64
```

wake every thread blocked in thread_wait on addr, which thread_wake already does

| Parameter | |
| :--- | :--- |
| `addr` | pointer to the futex word |
| **returns** | 0 on success, or negative errno |

### io_queue_create

```mach
pub fun io_queue_create(queue: *std.system.os.shared.IoQueue) i64
```

open a close-on-exec kqueue for queue, with the user event io_queue_wake
posts already registered

| Parameter | |
| :--- | :--- |
| `queue` | the queue to fill, its handle left invalid on failure |
| **returns** | 0, or negative errno |

### io_queue_watch

```mach
pub fun io_queue_watch(queue: *std.system.os.shared.IoQueue, resource: usize, context: u64, events: u32) i64
```

register one-shot readiness interest in a descriptor

each requested direction gets its own one-shot filter, which fires once until
it is armed again. registering an existing filter updates it

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `resource` | the descriptor |
| `context` | the nonzero value its completions carry, 0 is EINVAL |
| `events` | IO_EVENT_READ, IO_EVENT_WRITE or both, neither is EINVAL |
| **returns** | 0, or negative errno |

### duplicate_to

```mach
pub fun duplicate_to(from: usize, to: usize) i64
```

makes the descriptor to name what from names, closing whatever to named
before, in one step

| Parameter | |
| :--- | :--- |
| `from` | an open descriptor |
| `to` | the descriptor number to take over |
| **returns** | 0, or the native failure |

### io_queue_rearm

```mach
pub fun io_queue_rearm(queue: *std.system.os.shared.IoQueue, resource: usize, context: u64, events: u32) i64
```

arms again a registration the caller made with io_queue_watch. kqueue's
EV_ADD updates an existing filter, and the kernel drops every filter when the
descriptor closes, so re-arming and registering are the same change. whether
the descriptor still names the socket it registered is the caller's to know:
nothing here reports that another one took its value

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `resource` | the descriptor |
| `context` | the nonzero value its completions carry, 0 is EINVAL |
| `events` | IO_EVENT_READ, IO_EVENT_WRITE or both, neither is EINVAL |
| **returns** | 0, or negative errno |

### io_queue_unwatch

```mach
pub fun io_queue_unwatch(queue: *std.system.os.shared.IoQueue, resource: usize) i64
```

drop both readiness filters of a descriptor, where one that is not
registered is not an error

| Parameter | |
| :--- | :--- |
| `queue` | the queue, nil is EINVAL |
| `resource` | the descriptor |
| **returns** | 0, or the read filter's negative errno before the write filter's |

### io_queue_poll

```mach
pub fun io_queue_poll(queue: *std.system.os.shared.IoQueue, completions: *IoCompletion, capacity: usize, timeout_ms: i32) i64
```

collect ready completions, waiting up to timeout_ms

a signal does not end the wait: it goes on for the time left, and a handler
that wakes the queue ends it through that wake. completions is also the native
kevent buffer, and each record is rewritten in place. a wake reports
IO_EVENT_WAKE with source 0

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `completions` | receives the completions |
| `capacity` | records completions holds, 0 or above i32 range is EINVAL |
| `timeout_ms` | milliseconds to wait, negative waits indefinitely |
| **returns** | completions filled, 0 on timeout, or negative errno |

### io_queue_wait

```mach
pub fun io_queue_wait(queue: *std.system.os.shared.IoQueue, timeout_ms: i32) i64
```

wait up to timeout_ms for one completion and discard it

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `timeout_ms` | milliseconds to wait, negative waits indefinitely |
| **returns** | 1 when a completion arrived, 0 on timeout, or negative errno |

### io_queue_wake

```mach
pub fun io_queue_wake(queue: *std.system.os.shared.IoQueue) i64
```

wake a thread waiting on queue

only the first request before a poll harvests the wake posts the event, and
later requests in that window return 0 having posted nothing

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| **returns** | 0, EINVAL for nil, EBADF for a closed queue, or negative errno |

### io_queue_close

```mach
pub fun io_queue_close(queue: *std.system.os.shared.IoQueue) i64
```

close the kqueue behind queue, where closing a closed queue returns 0

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| **returns** | 0, EINVAL for nil, or close's negative errno |

### watch_open

```mach
pub fun watch_open(port: *WatchPort) i64
```

open a watcher with no watches

| Parameter | |
| :--- | :--- |
| `port` | receives the watcher |
| **returns** | 0, or negative errno |

### watch_close

```mach
pub fun watch_close(port: *WatchPort) i64
```

close a watcher, ending every watch added to it. a watcher already closed is 0

| Parameter | |
| :--- | :--- |
| `port` | the watcher to close, or nil |
| **returns** | 0, EINVAL for nil, or negative errno |

### watch_waitable

```mach
pub fun watch_waitable(port: *WatchPort) std.system.os.shared.Waitable
```

what a wait can watch beside others: readable once a notice can be read

| Parameter | |
| :--- | :--- |
| `port` | the watch port |
| **returns** | the waitable, valid while the port is open |

### watch_attend

```mach
pub fun watch_attend(port: *WatchPort, queue: *std.system.os.shared.IoQueue, context: u64) i64
```

have queue's wait return once the watcher has a notice to read. the queue
reports it once: a call for a watcher already attending arms it again, and
reports at once when a notice is waiting

| Parameter | |
| :--- | :--- |
| `port` | an open watcher |
| `queue` | the queue to report it to |
| `context` | the nonzero context the queue's event carries |
| **returns** | 0, or negative errno |

### watch_leave

```mach
pub fun watch_leave(port: *WatchPort, queue: *std.system.os.shared.IoQueue) i64
```

take the watcher off a queue watch_attend put it on

| Parameter | |
| :--- | :--- |
| `port` | an open watcher |
| `queue` | the queue it was attending |
| **returns** | 0, also when it was not attending, or negative errno |

### watch_add

```mach
pub fun watch_add(port: *WatchPort, slot: *WatchSlot, dirfd: i32, path: *u8, kind: u32) i64
```

watch what path names against dirfd, as kind says. a file need not exist,
its directory must

| Parameter | |
| :--- | :--- |
| `port` | an open watcher |
| `slot` | receives the watch, and stays where it is until watch_drop |
| `dirfd` | the directory path is resolved against, which stays open until watch_drop |
| `path` | what to watch, which stays readable and unchanged until watch_drop |
| `kind` | WATCH_ENTRIES for a directory's names, WATCH_FILE for a file by its path |
| **returns** | 0, EINVAL for a slot port already holds, which stays added, or negative errno, which leaves the slot not added |

### watch_drop

```mach
pub fun watch_drop(port: *WatchPort, slot: *WatchSlot) i64
```

end a watch, whose slot its caller may then release. notices already read
for it are the caller's to discard

| Parameter | |
| :--- | :--- |
| `port` | the watcher the slot was added to |
| `slot` | the watch to end |
| **returns** | 0, or EINVAL for a slot not added to port |

### watch_read

```mach
pub fun watch_read(port: *WatchPort, out: *std.system.os.shared.WatchNotice, capacity: usize) i64
```

read the notices waiting, without waiting for one. a slot is reported
changed once in a call however often its subject changed

| Parameter | |
| :--- | :--- |
| `port` | an open watcher |
| `out` | receives the notices |
| `capacity` | the notices out holds, at least one |
| **returns** | the notices written, 0 when none is waiting, or negative errno |

### sock_send

```mach
pub fun sock_send(fd: usize, buf: *u8, len: usize) i64
```

send bytes on a connected socket through write. SIGPIPE is off on every
socket sock_create and sock_accept made

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `buf` | source bytes |
| `len` | bytes to send |
| **returns** | bytes sent, or negative errno |

### sock_send_file

```mach
pub fun sock_send_file(fd: usize, file: i32, offset: u64, len: usize) i64
```

send part of a file on a connected socket without reading or moving the
file's own offset. SIGPIPE is off on every socket sock_create and sock_accept
made

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `file` | the open file |
| `offset` | where in the file to start, at most the largest i64 |
| `len` | bytes to send |
| **returns** | bytes sent, 0 when the file ends at or before offset, ENOTSUP for a file or socket that cannot be sent this way, or negative errno |

### sock_recv

```mach
pub fun sock_recv(fd: usize, buf: *u8, len: usize) i64
```

raw native read semantics do not safely discard ancillary descriptor rights.
a darwin peer can send scm_rights that install descriptors without returning them.

| Parameter | |
| :--- | :--- |
| `fd` | the socket |
| `buf` | receives the bytes |
| `len` | bytes to read at most |
| **returns** | bytes read, 0 at the end, or a negative native code |

### local_stream_recv

```mach
pub fun local_stream_recv(fd: usize, buffer: *u8, length: usize) i64
```

exclusively borrow the receive queue through peek and consume, including all aliases.
ancillary refusal leaves the socket and its queued rights owned by the caller.

| Parameter | |
| :--- | :--- |
| `fd` | the socket |
| `buffer` | receives the bytes |
| `length` | bytes to read at most |
| **returns** | bytes read, 0 at the end, or a negative native code |

### local_stream_send_rights

```mach
pub fun local_stream_send_rights(fd: usize, buffer: *u8, length: usize, descriptors: *usize, descriptor_count: usize) i64
```

send bytes together with borrowed descriptor rights over a local stream

a zero descriptor_count sends plain bytes without an empty SCM_RIGHTS record.
descriptors remain owned by the caller; on a partial positive byte write the
kernel has already sent the rights with the first chunk.

| Parameter | |
| :--- | :--- |
| `fd` | the open socket descriptor |
| `buffer` | bytes to send, nil only when length is 0 |
| `length` | bytes to send, must be non-zero when descriptor_count > 0 |
| `descriptors` | borrowed native descriptors, nil only when descriptor_count is 0 |
| `descriptor_count` | count of descriptors to send, at most SCM_MAX_FD |
| **returns** | bytes sent, or a negative native code |

### local_stream_recv_rights

```mach
pub fun local_stream_recv_rights(fd: usize, buffer: *u8, length: usize, descriptors: *usize, descriptor_capacity: usize, received_descriptors: *usize) i64
```

receive bytes and SCM_RIGHTS descriptors on a local stream

darwin lacks MSG_CMSG_CLOEXEC, so FD_CLOEXEC is applied via fcntl(F_SETFD,
FD_CLOEXEC) right after recvmsg returns; an inherent narrow window exists if
another thread calls fork/exec concurrently. output slots are pre-filled with
-1 and received_descriptors is zeroed before any validation return. when a
read fails with ERANGE (undersized descriptor array or MSG_CTRUNC) or another
post-recvmsg refusal (malformed control data or FD_CLOEXEC failure), the
descriptors are closed and the bytes that arrived with them have already been
consumed, with the stream continuing behind them; the caller should close the
stream.

| Parameter | |
| :--- | :--- |
| `fd` | the open socket descriptor |
| `buffer` | receives the bytes |
| `length` | bytes to read at most, must be non-zero |
| `descriptors` | receives installed SCM_RIGHTS descriptors |
| `descriptor_capacity` | capacity of descriptors in entries |
| `received_descriptors` | receives the count written into descriptors |
| **returns** | bytes read, 0 at end of stream, or a negative native code |

### sock_write_vector

```mach
pub fun sock_write_vector(fd: usize, vectors: *IoVector, count: usize) i64
```

write a gather list to a socket

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `vectors` | the buffers, written in order, nil is EINVAL |
| `count` | entries in vectors, 1 to 1024, otherwise EINVAL |
| **returns** | bytes written, or negative errno |

### sock_send_message

```mach
pub fun sock_send_message(fd: usize, vectors: *IoVector, vector_count: usize, address: *u8, address_length: u32, control: *u8, control_length: usize) i64
```

send a gather list with an optional address and ancillary data

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `vectors` | the buffers, nil is EINVAL |
| `vector_count` | entries in vectors, 1 to 1024, otherwise EINVAL |
| `address` | destination sockaddr, or nil |
| `address_length` | size of address |
| `control` | ancillary data, or nil |
| `control_length` | size of control, above u32 range is EINVAL |
| **returns** | bytes sent, or negative errno |

### sock_receive_message

```mach
pub fun sock_receive_message(fd: usize, vectors: *IoVector, vector_count: usize, address: *u8, address_length: *u32, control: *u8, control_length: *usize, flags: *i32) i64
```

raw recvmsg preserves native ancillary ownership and truncation behavior.
darwin can install unreported scm_rights descriptors with nil or undersized control.
callers receiving rights must provide adequate control storage and close each result.

| Parameter | |
| :--- | :--- |
| `fd` | the socket |
| `vectors` | the buffers that receive the bytes |
| `vector_count` | how many |
| `address` | receives the sender's address, or nil |
| `address_length` | its capacity, then its length |
| `control` | receives the control messages |
| `control_length` | the capacity of control, then its length |
| `flags` | MSG_ flags, then those of the message |
| **returns** | bytes read, 0 at the end, or a negative native code |

### sock_set_nonblocking

```mach
pub fun sock_set_nonblocking(fd: usize, enabled: bool) i64
```

switch a socket between blocking and nonblocking

| Parameter | |
| :--- | :--- |
| `fd` | socket handle |
| `enabled` | true for nonblocking |
| **returns** | 0, or the native failure |

### sock_connect_begin

```mach
pub fun sock_connect_begin(fd: usize, addr: *u8, addrlen: usize) i64
```

start a connect on a nonblocking socket

| Parameter | |
| :--- | :--- |
| `fd` | a nonblocking stream socket |
| `addr` | pointer to the peer's sockaddr |
| `addrlen` | size of the sockaddr |
| **returns** | 0 once connected, CONNECT_PENDING while in flight, or negative errno |

### sock_connect_poll

```mach
pub fun sock_connect_poll(fd: usize) i64
```

ask whether a connect sock_connect_begin started has settled, without waiting

| Parameter | |
| :--- | :--- |
| `fd` | the socket sock_connect_begin returned CONNECT_PENDING for |
| **returns** | 0 once connected, CONNECT_PENDING while in flight, or the connect's negative errno |

### sock_close

```mach
pub fun sock_close(fd: usize) i64
```

close a socket

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| **returns** | 0, or negative errno |

### sock_create

```mach
pub fun sock_create(domain: i32, typ: i32, protocol: i32, out: *usize) i64
```

create a blocking, close-on-exec socket

| Parameter | |
| :--- | :--- |
| `domain` | AF_* family |
| `typ` | SOCK_* type |
| `protocol` | protocol, or 0 for the default |
| `out` | receives the handle, all bits one on failure |
| **returns** | 0, or negative errno |

### sock_create_flags

```mach
pub fun sock_create_flags(domain: i32, typ: i32, protocol: i32, nonblocking: bool, non_inheritable: bool, out: *usize) i64
```

create a socket with chosen blocking and inheritance, whose sends raise no
SIGPIPE

| Parameter | |
| :--- | :--- |
| `domain` | AF_* family |
| `typ` | SOCK_* type |
| `protocol` | protocol, or 0 for the default |
| `nonblocking` | true for a nonblocking socket |
| `non_inheritable` | true to set close-on-exec |
| `out` | receives the handle, all bits one on failure, nil is EINVAL |
| **returns** | 0, or negative errno |

### sock_bind

```mach
pub fun sock_bind(fd: usize, addr: *u8, addrlen: usize) i64
```

bind a socket to a local address

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `addr` | the sockaddr |
| `addrlen` | size of the sockaddr, above u32 range is EINVAL |
| **returns** | 0, or negative errno |

### sock_listen

```mach
pub fun sock_listen(fd: usize, backlog: i32) i64
```

mark a socket as accepting connections

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `backlog` | most pending connections to queue |
| **returns** | 0, or negative errno |

### sock_accept

```mach
pub fun sock_accept(fd: usize, addr: *u8, addrlen: *u32, out: *usize) i64
```

accept a connection as a blocking, close-on-exec socket

| Parameter | |
| :--- | :--- |
| `fd` | listening socket fd |
| `addr` | receives the peer address, or nil |
| `addrlen` | in, the capacity of addr, out, its size |
| `out` | receives the handle, all bits one on failure |
| **returns** | 0, or negative errno |

### sock_accept_flags

```mach
pub fun sock_accept_flags(fd: usize, addr: *u8, addrlen: *u32, nonblocking: bool, non_inheritable: bool, out: *usize) i64
```

accept a connection with chosen blocking and inheritance, as a socket whose
sends raise no SIGPIPE

| Parameter | |
| :--- | :--- |
| `fd` | listening socket fd |
| `addr` | receives the peer address, or nil |
| `addrlen` | in, the capacity of addr, out, its size |
| `nonblocking` | true for a nonblocking socket |
| `non_inheritable` | true to set close-on-exec |
| `out` | receives the handle, all bits one on failure, nil is EINVAL |
| **returns** | 0, or negative errno |

### sock_connect

```mach
pub fun sock_connect(fd: usize, addr: *u8, addrlen: usize) i64
```

connect a socket to a peer

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `addr` | the peer sockaddr |
| `addrlen` | size of the sockaddr, above u32 range is EINVAL |
| **returns** | 0, or negative errno (EINPROGRESS on a nonblocking socket) |

### sock_sendto

```mach
pub fun sock_sendto(fd: usize, buf: *u8, len: usize, flags: i32, addr: *u8, addrlen: usize) i64
```

send bytes to an address

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `buf` | source bytes |
| `len` | bytes to send |
| `flags` | MSG_* bits |
| `addr` | destination sockaddr, or nil on a connected socket |
| `addrlen` | size of addr, above u32 range is EINVAL |
| **returns** | bytes sent, or negative errno |

### sock_peek_readable

```mach
pub fun sock_peek_readable(fd: usize) i64
```

peek at a stream socket without consuming or blocking

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| **returns** | 1 when a byte is readable, 0 at orderly end of stream, EAGAIN when nothing is ready yet, or the socket's negative errno |

### sock_recvfrom

```mach
pub fun sock_recvfrom(fd: usize, buf: *u8, len: usize, flags: i32, addr: *u8, addrlen: *u32) i64
```

receive bytes with the sender's address

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `buf` | destination buffer |
| `len` | most bytes to receive |
| `flags` | MSG_* bits |
| `addr` | receives the sender address, or nil |
| `addrlen` | in, the capacity of addr, out, its size, or nil |
| **returns** | bytes received, 0 at orderly end, or negative errno |

### sock_shutdown

```mach
pub fun sock_shutdown(fd: usize, how: i32) i64
```

shut down one or both directions of a socket

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `how` | SHUT_RD, SHUT_WR or SHUT_RDWR |
| **returns** | 0, or negative errno |

### sock_setopt

```mach
pub fun sock_setopt(fd: usize, level: i32, opt: i32, value: *u8, vallen: usize) i64
```

set a socket option

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `level` | option level (SOL_SOCKET, IPPROTO_TCP, etc.) |
| `opt` | option name |
| `value` | the option value |
| `vallen` | size of value, above u32 range is EINVAL |
| **returns** | 0, ENOTSUP for SO_UNSUPPORTED or an option the protocol lacks, or negative errno |

### sock_getopt

```mach
pub fun sock_getopt(fd: usize, level: i32, opt: i32, value: *u8, vallen: *u32) i64
```

read a socket option

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `level` | option level (SOL_SOCKET, IPPROTO_TCP, etc.) |
| `opt` | option name |
| `value` | receives the option value |
| `vallen` | in, the capacity of value, out, its size |
| **returns** | 0, ENOTSUP for SO_UNSUPPORTED or an option the protocol lacks, or negative errno |

### sock_unacknowledged

```mach
pub fun sock_unacknowledged(fd: usize, output: *u64) i64
```

how many of the bytes a TCP socket has taken its peer has yet to acknowledge, whether
they have been sent or not

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `output` | receives the count |
| **returns** | 0, or negative errno |

### sock_local_addr

```mach
pub fun sock_local_addr(fd: usize, addr: *u8, addrlen: *u32) i64
```

read a socket's local address

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `addr` | receives the sockaddr |
| `addrlen` | in, the capacity of addr, out, its size |
| **returns** | 0, or negative errno |

### sock_remote_addr

```mach
pub fun sock_remote_addr(fd: usize, addr: *u8, addrlen: *u32) i64
```

read a connected socket's peer address

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `addr` | receives the sockaddr |
| `addrlen` | in, the capacity of addr, out, its size |
| **returns** | 0, or negative errno (ENOTCONN while unconnected) |

### sock_inheritable

```mach
pub fun sock_inheritable(fd: usize, out: *bool) i64
```

whether a child process would inherit a socket

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `out` | receives true when close-on-exec is clear, nil is EINVAL |
| **returns** | 0, or negative errno |

### sock_set_rcvtimeo

```mach
pub fun sock_set_rcvtimeo(fd: usize, ms: u64) i64
```

set the receive timeout on a socket

writes a struct timeval (tv_sec, tv_usec) derived from ms as the SO_RCVTIMEO
option value. ms == 0 clears the timeout, restoring indefinite blocking. once
set, a recv with no data pending fails with EAGAIN after the interval elapses.
darwin's tv_usec is 32-bit with 4 trailing pad bytes. a sub-second usec fits
the low word and the padding stays zero, so the byte image matches the linux
64-bit-tv_usec layout.

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `ms` | timeout in milliseconds, or 0 for no timeout |
| **returns** | 0 on success, or negative errno |

### sock_wait_readable

```mach
pub fun sock_wait_readable(fd: usize, ms: u64) i64
```

wait until a receive on a socket would not block, or the time passes

nothing is received and the socket is left as it was, so it can be waited on again

| Parameter | |
| :--- | :--- |
| `fd` | the native socket |
| `ms` | milliseconds to wait at most, capped at 0x7fffffff, 0 to only look |
| **returns** | 1 when a receive would not block, a failure the socket holds and the end of its stream included, 0 when the time passed, or negative errno, EINTR for a wait a signal ended |

### random_fill

```mach
pub fun random_fill(buf: *u8, len: usize) i64
```

fill a buffer with cryptographic random bytes via getentropy

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `len` | number of bytes to fill |
| **returns** | 0 on success, or negative errno |

### clock_gettime

```mach
pub fun clock_gettime(clock_id: i32, ts: *timespec) i64
```

read a clock into a timespec

CLOCK_REALTIME (0) and CLOCK_MONOTONIC (6) are darwin's own `clockid_t`
values from \<time.h>, not linux's - they happen to have been correct already,
because the constants were always written against darwin's header even while
the call underneath was a trap that does not exist.

| Parameter | |
| :--- | :--- |
| `clock_id` | CLOCK_REALTIME or CLOCK_MONOTONIC |
| `ts` | output timespec |
| **returns** | 0 on success, or negative errno |

### error_message

```mach
pub fun error_message(code: i64) str
```

a human-readable message for a negated errno

| Parameter | |
| :--- | :--- |
| `code` | negated errno value |
| **returns** | the message, "unknown error" for a code it does not name |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](../shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](../shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `IoVector` | `rec` | [`std.system.os.shared.IoVector`](../shared.md#iovector) | one buffer of a gather write, laid out as struct iovec on linux and darwin and as wasi's ciovec |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](../shared.md#processstatus) | canonical process observations |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](../shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](../shared.md#memorylimit) | the locked-memory limit in bytes |
| `MemoryStatus` | `rec` | [`std.system.os.shared.MemoryStatus`](../shared.md#memorystatus) | how much memory a process may use, in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](../shared.md#constants) | a limit with no bound |
| `ProcessWaitError` | `rec` | [`std.system.os.shared.ProcessWaitError`](../shared.md#processwaiterror) | why a process wait or the release of a child's handle failed |
| `WaitResult` | `rec` | [`std.system.os.shared.WaitResult`](../shared.md#waitresult) | what a wait for a child came to |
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
| `IO_EVENT_READ` | `val` | [`std.system.os.shared.IO_EVENT_READ`](../shared.md#constants) | what a completion reports, as bits |
| `IO_EVENT_WRITE` | `val` | [`std.system.os.shared.IO_EVENT_WRITE`](../shared.md#constants) |  |
| `IO_EVENT_ERROR` | `val` | [`std.system.os.shared.IO_EVENT_ERROR`](../shared.md#constants) |  |
| `IO_EVENT_HANGUP` | `val` | [`std.system.os.shared.IO_EVENT_HANGUP`](../shared.md#constants) |  |
| `IO_EVENT_WAKE` | `val` | [`std.system.os.shared.IO_EVENT_WAKE`](../shared.md#constants) |  |
| `IoCompletion` | `rec` | [`std.system.os.shared.IoCompletion`](../shared.md#iocompletion) | one completion a poll collected |

