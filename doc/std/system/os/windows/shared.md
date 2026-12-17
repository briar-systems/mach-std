[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **shared**

# std.system.os.windows.shared

code shared across all windows ISA implementations

windows has no stable syscall interface. all OS interaction goes through
kernel32.dll and ntdll.dll via ext fun declarations, plus ws2_32.dll for
sockets, bcrypt.dll for system entropy, advapi32.dll for access control,
shell32.dll and ole32.dll for known folders, and
api-ms-win-core-synch-l1-2-0.dll for the wait-on-address family. every import
carries an explicit `#[library]` attribute naming its providing DLL, so the PE
import directory attributes each to the right DLL rather than the first
dependency. a HANDLE-to-fd mapping table bridges the POSIX-style fd interface
used by os.mach.

Source: [`src/system/os/windows/shared.mach`](../../../../../src/system/os/windows/shared.mach)

Uses types from [`std.system.cpu.features`](../../cpu/features.md), [`std.system.file_identity`](../../file_identity.md), [`std.system.os.shared`](../shared.md).

| Type | | |
| :--- | :--- | :--- |
| [`stat_t`](#stat_t) | `rec` | file metadata in the posix layout os.mach reads, filled from the windows file information by stat, stat_path and their native forms |
| [`timespec`](#timespec) | `rec` | a time as clock_gettime reports it |
| [`DirectoryCursor`](#directorycursor) | `rec` | the current entry's units are kept, terminated, just past the native area, and its UTF-8 spelling past them |
| [`IoCompletion`](#iocompletion) | `rec` | source: the id of the source that registered the context, 0 for a wake |
| [`WatchSlot`](#watchslot) | `rec` | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| [`WatchPort`](#watchport) | `rec` | a watcher: an event every finished read signals and the slots reading, held by its caller at a fixed address from watch_open to watch_close |

| Functions | |
| :--- | :--- |
| [`native_handle`](#native_handle) | the native handle behind one of std's descriptors, for a kernel32 call that takes a HANDLE, such as a console mode query on os.stdout() |
| [`last_error`](#last_error) | the calling thread's last Win32 error as a negated POSIX errno, for a consumer that binds a kernel32 call of its own (std.terminal.windows) |
| [`allocate`](#allocate) | commit size bytes of fresh zero-filled read-write pages |
| [`deallocate`](#deallocate) | release pages allocate returned |
| [`grow`](#grow) | grow a mapping in place by committing its reservation past it, never moved |
| [`reserve`](#reserve) | reserve address space with nothing committed, for commit to make usable a piece at a time |
| [`commit`](#commit) | commit reserved pages read-write, charged against the commit limit |
| [`map_secret`](#map_secret) | map storage for secret-welded data: span locked bytes between two reserved, uncommitted guard pages, page aligned and zero-filled |
| [`reallocate`](#reallocate) | move an allocation into fresh pages of a new size, copying what fits |
| [`heap_region_base`](#heap_region_base) | the current end of the heap region, reserving the region on first use |
| [`heap_region_extend`](#heap_region_extend) | commit the heap region up to addr |
| [`protect`](#protect) | change the protection of a range of pages |
| [`lock`](#lock) | keep a range of pages resident with VirtualLock, growing the process working set when the default quota is reached |
| [`unlock`](#unlock) | release a range lock took |
| [`advise`](#advise) | accept a memory usage hint, which windows does not act on |
| [`page_size`](#page_size) | the page size, a fixed 4096 |
| [`map_alignment`](#map_alignment) | the alignment map_file requires of an offset, the 64 KiB allocation granularity MapViewOfFile demands |
| [`map_file`](#map_file) | map a file descriptor into memory via CreateFileMapping + MapViewOfFile |
| [`sync_file`](#sync_file) | flush a memory-mapped region to its backing file via FlushViewOfFile |
| [`unmap_file`](#unmap_file) | unmap a view map_file returned |
| [`native_spelling`](#native_spelling) | a name in UTF-16 units spelled in UTF-8 through the one converter, not terminated: the byte count written, or measured when out is nil, EINVAL for a name with no UTF-8 spelling, or ERANGE when out is too small |
| [`native_path`](#native_path) | convert a UTF-8 path once into an owned native path, as every UTF-8 primitive does, for a caller that walks the name itself |
| [`confined_path`](#confined_path) | a confined path, walked a component at a time, converted once: a path over the converter's limit is ENAMETOOLONG, as each of its components would be |
| [`native_path_release`](#native_path_release) | release what native_path or confined_path converted, leaving path empty |
| [`open_root_utf8`](#open_root_utf8) | open_root_native for a UTF-8 path, converted once |
| [`open_root_native`](#open_root_native) | open a directory by a wide path, resolved by the W API |
| [`make_dir_utf8`](#make_dir_utf8) | make a directory at a UTF-8 path with mode 0o777, which keeps the inherited access control |
| [`remove_file_utf8`](#remove_file_utf8) | delete the file a UTF-8 path names, through DeleteFileW |
| [`remove_dir_utf8`](#remove_dir_utf8) | remove the empty directory a UTF-8 path names, through RemoveDirectoryW |
| [`open_relative_utf8`](#open_relative_utf8) | open one utf-8 component from a pinned directory descriptor |
| [`open_relative_native`](#open_relative_native) | open one wide component from a pinned directory descriptor |
| [`positioned_begin`](#positioned_begin) | pin a descriptor's handle and file pointer around one positioned transfer: the entry lock serializes position changes and `positioned_end` restores the pointer the transfer moved |
| [`positioned_end`](#positioned_end) | restore the file pointer positioned_begin saved and release the entry lock |
| [`read_at`](#read_at) | read at an offset without moving the descriptor's file pointer |
| [`write_at`](#write_at) | write at an offset without moving the descriptor's file pointer |
| [`publication_capabilities`](#publication_capabilities) | the publication guarantees the volume holding fd gives: all three on a local ntfs volume with posix unlink and rename, claims alone on another local ntfs or refs volume, and none on a remote or other volume |
| [`rename_relative_utf8`](#rename_relative_utf8) | rename_relative_native for UTF-8 components, each converted once |
| [`rename_relative_native`](#rename_relative_native) | rename one wide component to another between pinned directory descriptors |
| [`read`](#read) | read up to count bytes at the file pointer |
| [`write`](#write) | write up to count bytes at the file pointer |
| [`write_vector`](#write_vector) | write several buffers in order: windows has no gather write for consoles and pipes, so the pieces are joined in a stack buffer and each full buffer is one write, a long piece taking as many as it fills |
| [`open`](#open) | open_native for a UTF-8 path, converted once |
| [`open_native`](#open_native) | open a nul-terminated UTF-16 path as given: the units reach the W APIs unchanged, so a name holding an unpaired surrogate opens what it names |
| [`close`](#close) | close a descriptor and its handle |
| [`lock_fd`](#lock_fd) | lock_fd: take or release an advisory whole-file lock on an open descriptor |
| [`sync_fd`](#sync_fd) | flush file data or ntfs directory metadata through the pinned object other windows filesystems cannot certify directory persistence and return enotsup |
| [`set_mode`](#set_mode) | an owner-only mode is enforced with a protected dacl granting only the current user, who also becomes the owner |
| [`set_mode_at`](#set_mode_at) | the same mapping as set_mode, for the object named relative to dirfd |
| [`set_mode_at_native`](#set_mode_at_native) | set_mode_at for a nul-terminated UTF-16 name, the units unchanged |
| [`stat`](#stat) | read the metadata of the object fd holds |
| [`handle_identity`](#handle_identity) | the identity of the object a native handle holds |
| [`file_identity`](#file_identity) | the identity of the object fd holds, as handle_identity takes it |
| [`retain_identity_at`](#retain_identity_at) | retain_identity_at_native for a UTF-8 path, converted once |
| [`retain_identity_at_native`](#retain_identity_at_native) | retain_identity_at for a nul-terminated UTF-16 name, the units unchanged |
| [`identity_at`](#identity_at) | identity_at_native for a UTF-8 path, converted once |
| [`identity_at_native`](#identity_at_native) | identity_at for a nul-terminated UTF-16 name, the units unchanged |
| [`stat_mode`](#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| [`stat_birth`](#stat_birth) | the birth time of a stat record, which stat fills from ftCreationTime |
| [`stat_path`](#stat_path) | stat_path_native for a UTF-8 path, converted once |
| [`stat_path_native`](#stat_path_native) | stat_path for a nul-terminated UTF-16 name, the units unchanged |
| [`local_endpoint_path`](#local_endpoint_path) | the sun_path bytes of a nul-terminated UTF-16 socket path, converted once |
| [`local_endpoint_identity`](#local_endpoint_identity) | the volume and file index of the AF_UNIX socket a UTF-8 path names |
| [`unlink_force`](#unlink_force) | unlink a UTF-8 path relative to a directory descriptor, overriding the read-only attribute where the volume has posix delete semantics |
| [`unlink_force_native`](#unlink_force_native) | unlink_force for a nul-terminated UTF-16 name, the units unchanged |
| [`unlink`](#unlink) | unlink_native for a UTF-8 path, converted once |
| [`unlink_native`](#unlink_native) | remove a nul-terminated UTF-16 path as given, the units unchanged |
| [`rename`](#rename) | rename_native for UTF-8 paths, each converted once |
| [`rename_native`](#rename_native) | rename for nul-terminated UTF-16 names, the units unchanged |
| [`symlink`](#symlink) | relative targets remain relative, with native separators in the reparse data |
| [`symlink_native`](#symlink_native) | symlink for nul-terminated UTF-16 names, the units unchanged |
| [`make_dir`](#make_dir) | make_dir_native for a UTF-8 path, converted once |
| [`make_dir_native`](#make_dir_native) | make_dir for a nul-terminated UTF-16 name, the units unchanged |
| [`directory_init`](#directory_init) | fd and its aliases lend exclusive enumeration and seek access until close |
| [`directory_next_native`](#directory_next_native) | the next entry in UTF-16 units as the kernel gives it, so a name holding an unpaired surrogate is yielded like any other |
| [`directory_next`](#directory_next) | the next entry spelled in UTF-8, converted once from the native entry |
| [`directory_refused_native`](#directory_refused_native) | the entry the last directory_next refused for having no UTF-8 spelling, in native units and borrowed like an entry: 1 with out filled, or 0 when the last call refused nothing |
| [`directory_dnit`](#directory_dnit) | consumes the owner, including when native release reports failure |
| [`access`](#access) | check a UTF-8 path relative to dirfd by reading it as stat_path does |
| [`access_native`](#access_native) | access for a nul-terminated UTF-16 name, the units unchanged |
| [`seek`](#seek) | move a descriptor's file pointer, or rewind a directory's listing |
| [`terminate`](#terminate) | end the process with the low 32 bits of code as its exit code, never returning |
| [`abort`](#abort) | end the process with exit code 255, never returning |
| [`environment_name_compare`](#environment_name_compare) | compare complete UTF-8 names, each converted once and compared as environment_name_compare_native compares their units |
| [`environment_name_compare_native`](#environment_name_compare_native) | compare complete names in UTF-16 units as given, with the operating system's ordinal case table and no conversion, so unpaired surrogates compare as units |
| [`spawn`](#spawn) | create a child process running the given program |
| [`spawn_grouped`](#spawn_grouped) | create a child process running the given program, placed in its own new job object (see spawn_redirected_in_grouped) |
| [`spawn_in`](#spawn_in) | create a child process running the given program from `cwd` |
| [`spawn_redirected`](#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors (-1 inherits the parent's stream) |
| [`spawn_redirected_grouped`](#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed in its own new job object (see spawn_redirected_in_grouped) |
| [`spawn_redirected_in`](#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| [`spawn_redirected_in_grouped`](#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object (process group) |
| [`spawn_native`](#spawn_native) | spawn as spawn does, from an executable and arguments in UTF-16 |
| [`spawn_in_native`](#spawn_in_native) | spawn as spawn_in does, from an executable, arguments and directory in UTF-16 |
| [`spawn_redirected_native`](#spawn_redirected_native) | spawn as spawn_redirected does, from an executable and arguments in UTF-16 |
| [`spawn_redirected_in_native`](#spawn_redirected_in_native) | spawn as spawn_redirected_in does, from nul-terminated UTF-16 given as is |
| [`spawn_redirected_in_grouped_native`](#spawn_redirected_in_grouped_native) | spawn as spawn_redirected_in_grouped does, from nul-terminated UTF-16 given as is |
| [`spawn_redirected_in_detached`](#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object with no console |
| [`spawn_redirected_in_detached_native`](#spawn_redirected_in_detached_native) | spawn as spawn_redirected_in_detached does, from nul-terminated UTF-16 given as is |
| [`spawn_command_line`](#spawn_command_line) | spawn a program from a verbatim native command line, inheriting the streams |
| [`terminate_child`](#terminate_child) | forcefully stop a spawned child without reaping it |
| [`terminate_group`](#terminate_group) | terminate every process in a group's job without reaping its child |
| [`probe_group`](#probe_group) | whether any process is left in a group's job |
| [`process_watch`](#process_watch) | make the end of the tracked child `pid` a completion on `queue`, so the queue's wait returns once the child ends: a wait completion packet associated with the child's handle (windows 8 and later) carries `context` as its overlapped pointer |
| [`process_unwatch`](#process_unwatch) | release a watch process_watch made, whether or not it fired, removing a completion it queued and nobody took |
| [`getpid`](#getpid) | return the current process ID |
| [`open_file_limit`](#open_file_limit) | windows has no settable per-process descriptor limit: handles are bounded by kernel memory, so neither query nor set has a faithful answer |
| [`set_open_file_limit`](#set_open_file_limit) | windows has no settable descriptor limit |
| [`locked_memory_limit`](#locked_memory_limit) | windows bounds VirtualLock by process working set rather than a fixed rlimit |
| [`ignore_sigpipe`](#ignore_sigpipe) | ignore SIGPIPE for this process |
| [`pipe`](#pipe) | create a unidirectional pipe |
| [`sleep`](#sleep) | suspend execution for the given number of nanoseconds |
| [`cpu_count`](#cpu_count) | the number of CPUs available to this process |
| [`cpu_features`](#cpu_features) | the running processor's instruction-set extensions |
| [`cpu_dit`](#cpu_dit) | windows offers no way to set the data-independent-timing mode |
| [`thread_affinity`](#thread_affinity) | read the calling thread's CPU affinity, as global CPU indices |
| [`set_thread_affinity`](#set_thread_affinity) | pin the calling thread to the CPUs set in words |
| [`thread_priority`](#thread_priority) | the calling thread's priority level |
| [`set_thread_priority`](#set_thread_priority) | move the calling thread to a priority level by its thread priority |
| [`getcwd`](#getcwd) | get the current working directory |
| [`getcwd_native`](#getcwd_native) | getcwd in UTF-16 units, as the W API gives the path: a directory whose path holds an unpaired surrogate is reported as it is |
| [`known_folder`](#known_folder) | a known folder's path in UTF-8, as SHGetKnownFolderPath gives it for the current user |
| [`executable_path_native`](#executable_path_native) | get the absolute path of the running executable in UTF-16 units, as GetModuleFileNameW gives it: a path that holds an unpaired surrogate is reported as it is |
| [`executable_path`](#executable_path) | get the absolute path of the running executable in UTF-8 |
| [`getenv`](#getenv) | look up an environment variable by name |
| [`getenv_native`](#getenv_native) | getenv in UTF-16 units: the value is read with GetEnvironmentVariableW and not converted, so one holding an unpaired surrogate reads as it is |
| [`temp_dir`](#temp_dir) | resolve the directory designated for temporary files |
| [`temp_dir_native`](#temp_dir_native) | temp_dir in UTF-16 units, under the same truncation contract with cap in units |
| [`environ_native`](#environ_native) | captures the block once as UTF-16 entries, unconverted, and skips hidden drive-current-directory names |
| [`wait`](#wait) | wait for a tracked child to end and reap it |
| [`wait_pid`](#wait_pid) | wait with no resource usage |
| [`thread_block_enter`](#thread_block_enter) | install block as the calling thread's |
| [`thread_exit_arm`](#thread_exit_arm) | run f(arg) when the calling thread ends, through a fiber-local callback |
| [`thread_block`](#thread_block) | the calling thread's block, read from its TEB without a system call |
| [`stack_bounds`](#stack_bounds) | the calling thread's stack bounds, read from its TEB without a system call |
| [`thread_exit_wipe`](#thread_exit_wipe) | wipe the calling thread's thread-local block as the thread ends |
| [`thread_spawn`](#thread_spawn) | create a thread with a retained native handle |
| [`thread_join`](#thread_join) | wait for a thread thread_spawn made to end and close its handle |
| [`thread_detach`](#thread_detach) | close a spawned thread's handle and let it run on unjoined |
| [`thread_current_id`](#thread_current_id) | the calling thread's id |
| [`thread_current_name`](#thread_current_name) | the calling thread's description, which must be ASCII |
| [`thread_wait`](#thread_wait) | block until the value at addr changes from expected |
| [`thread_wait_until`](#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| [`thread_wake`](#thread_wake) | wake one thread blocked on WaitOnAddress at addr |
| [`io_queue_create`](#io_queue_create) | create an io completion port for queue |
| [`io_queue_attach`](#io_queue_attach) | every completion for resource reports source |
| [`io_queue_detach`](#io_queue_detach) | resource leaves the completion port it is attached to, so another queue can attach it |
| [`io_queue_poll`](#io_queue_poll) | context is the stable OVERLAPPED address, flags carries transferred bytes and source comes from the completion key |
| [`io_queue_wait`](#io_queue_wait) | take one completion and discard it |
| [`io_queue_wake`](#io_queue_wake) | nil is invalid use and a closed queue is EBADF on every platform |
| [`io_queue_restore`](#io_queue_restore) | move one dequeued packet to the tail without changing its portable status |
| [`io_queue_close`](#io_queue_close) | close a queue's port |
| [`watch_open`](#watch_open) | open a watcher with no watches |
| [`watch_leave`](#watch_leave) | take the watcher off a queue watch_attend put it on |
| [`watch_close`](#watch_close) | close a watcher, ending every watch added to it and leaving the queue it attends |
| [`watch_waitable`](#watch_waitable) | what a wait can watch beside others: signalled once a notice can be read |
| [`watch_attend`](#watch_attend) | have queue's wait return once the watcher has a notice to read: a wait completion packet (windows 8 and later) makes the watcher's event a completion on the queue's port |
| [`watch_add_native`](#watch_add_native) | watch what a native name names against dirfd, as kind says |
| [`watch_add`](#watch_add) | watch_add_native for a UTF-8 path, converted once |
| [`watch_drop`](#watch_drop) | end a watch, whose slot its caller may then release |
| [`watch_read`](#watch_read) | read the notices waiting, without waiting for one |
| [`io_queue_cancel`](#io_queue_cancel) | cancel one outstanding request on resource |
| [`running_under_wine`](#running_under_wine) | detect whether the process is running under the wine windows compatibility layer rather than on genuine windows |
| [`sock_send`](#sock_send) | send up to len bytes on a connected socket |
| [`sock_recv`](#sock_recv) | receive up to len bytes from a connected socket |
| [`sock_close`](#sock_close) | close a socket |
| [`sock_async_accept`](#sock_async_accept) | start an overlapped AcceptEx on listener into accepted |
| [`sock_async_connect`](#sock_async_connect) | start an overlapped ConnectEx to address on a bound socket |
| [`sock_async_receive`](#sock_async_receive) | start an overlapped WSARecv into count WSABUFs |
| [`sock_async_send`](#sock_async_send) | start an overlapped WSASend from count WSABUFs |
| [`sock_pending_bytes`](#sock_pending_bytes) | the bytes queued for reading on a socket |
| [`sock_async_receive_message`](#sock_async_receive_message) | start an overlapped WSARecvMsg into a WSAMSG |
| [`sock_receive_message_ready`](#sock_receive_message_ready) | receive one message now, without an overlapped operation |
| [`sock_async_send_message`](#sock_async_send_message) | start an overlapped WSASendMsg from a WSAMSG |
| [`sock_async_result`](#sock_async_result) | the outcome of an overlapped socket request |
| [`sock_accept_context`](#sock_accept_context) | give a socket AcceptEx accepted its listener's context |
| [`sock_connect_context`](#sock_connect_context) | update a socket ConnectEx connected to its connected context |
| [`sock_create`](#sock_create) | sock_create_flags for a blocking, non-inheritable socket |
| [`sock_create_flags`](#sock_create_flags) | create an overlapped socket |
| [`sock_bind`](#sock_bind) | bind a socket to an address |
| [`sock_listen`](#sock_listen) | mark a bound socket as listening |
| [`sock_accept`](#sock_accept) | sock_accept_flags for a blocking, non-inheritable socket |
| [`sock_accept_flags`](#sock_accept_flags) | accept a connection on a listening socket |
| [`sock_connect`](#sock_connect) | connect a socket to an address |
| [`sock_sendto`](#sock_sendto) | send a datagram to an address |
| [`sock_recvfrom`](#sock_recvfrom) | receive a datagram and its sender's address |
| [`sock_shutdown`](#sock_shutdown) | shut down one or both directions of a socket |
| [`sock_setopt`](#sock_setopt) | set a socket option |
| [`sock_getopt`](#sock_getopt) | read a socket option |
| [`sock_local_addr`](#sock_local_addr) | the address a socket is bound to |
| [`sock_remote_addr`](#sock_remote_addr) | the address of a socket's peer |
| [`sock_set_nonblocking`](#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| [`sock_connect_begin`](#sock_connect_begin) | start a connect on a nonblocking socket |
| [`sock_connect_poll`](#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| [`sock_inheritable`](#sock_inheritable) | whether child processes inherit a socket |
| [`sock_set_rcvtimeo`](#sock_set_rcvtimeo) | set the receive timeout on a socket |
| [`random_fill`](#random_fill) | fill a buffer with cryptographic random bytes via BCryptGenRandom |
| [`clock_gettime`](#clock_gettime) | read a clock |
| [`error_message`](#error_message) | the text for a negated errno code, "unknown error" for one with none |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `ECONNREFUSED` | `i64` | `-111` |  |
| `ETIMEDOUT` | `i64` | `-110` |  |
| `ECONNRESET` | `i64` | `-104` |  |
| `ECONNABORTED` | `i64` | `-103` |  |
| `ENETUNREACH` | `i64` | `-101` |  |
| `EADDRINUSE` | `i64` | `-98` |  |
| `EHOSTUNREACH` | `i64` | `-113` |  |
| `ENOTCONN` | `i64` | `-107` |  |
| `ENOTSOCK` | `i64` | `-88` |  |
| `ECANCELED` | `i64` | `-125` |  |
| `separator` | `u8` | `'\\'` | path |
| `STDIN_FD` | `i32` | `0` | portable constants |
| `STDOUT_FD` | `i32` | `1` |  |
| `STDERR_FD` | `i32` | `2` |  |
| `O_RDONLY` | `i32` | `0` |  |
| `O_WRONLY` | `i32` | `1` |  |
| `O_RDWR` | `i32` | `2` |  |
| `O_CREAT` | `i32` | `0x100` |  |
| `O_EXCL` | `i32` | `0x200` |  |
| `O_TRUNC` | `i32` | `0x400` |  |
| `O_APPEND` | `i32` | `0x800` |  |
| `O_DIRECTORY` | `i32` | `0x10000` |  |
| `AT_FDCWD` | `i32` | `-100` |  |
| `AT_SYMLINK_NOFOLLOW` | `i32` | `0x0100` |  |
| `AT_REMOVEDIR` | `i32` | `0x0200` |  |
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
| `WCONTINUED` | `i32` | `8` |  |
| `CLOCK_REALTIME` | `i32` | `0` |  |
| `CLOCK_MONOTONIC` | `i32` | `1` |  |
| `EPERM` | `i64` | `-1` |  |
| `ENOENT` | `i64` | `-2` |  |
| `ESRCH` | `i64` | `-3` |  |
| `EINTR` | `i64` | `-4` |  |
| `EIO` | `i64` | `-5` |  |
| `ENXIO` | `i64` | `-6` |  |
| `E2BIG` | `i64` | `-7` |  |
| `EBADF` | `i64` | `-9` |  |
| `ECHILD` | `i64` | `-10` |  |
| `EAGAIN` | `i64` | `-11` |  |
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
| `ENAMETOOLONG` | `i64` | `-36` |  |
| `ENOTEMPTY` | `i64` | `-39` |  |
| `ELOOP` | `i64` | `-40` |  |
| `ENOTSUP` | `i64` | `-95` |  |
| `ENOSYS` | `i64` | `-38` |  |
| `ERANGE` | `i64` | `-34` |  |
| `EINTR_MAX_RETRIES` | `usize` | `8` |  |
| `IO_EVENT_READ` | `u32` | `0x01` |  |
| `IO_EVENT_WRITE` | `u32` | `0x02` |  |
| `IO_EVENT_ERROR` | `u32` | `0x04` |  |
| `IO_EVENT_HANGUP` | `u32` | `0x08` |  |
| `IO_EVENT_WAKE` | `u32` | `0x10` |  |
| `AF_INET` | `i32` | `2` |  |
| `AF_INET6` | `i32` | `23` |  |
| `SOCK_STREAM` | `i32` | `1` |  |
| `SOCK_DGRAM` | `i32` | `2` |  |
| `SOL_SOCKET` | `i32` | `0xFFFF` |  |
| `SO_UNSUPPORTED` | `i32` | `-2147483648` |  |
| `SO_REUSEADDR` | `i32` | `4` |  |
| `SO_REUSEPORT` | `i32` | `SO_UNSUPPORTED` |  |
| `SO_EXCLUSIVEADDRUSE` | `i32` | `-5` |  |
| `SO_KEEPALIVE` | `i32` | `8` |  |
| `SO_SNDBUF` | `i32` | `0x1001` |  |
| `SO_RCVBUF` | `i32` | `0x1002` |  |
| `SO_LINGER` | `i32` | `0x0080` |  |
| `SO_RCVTIMEO` | `i32` | `0x1006` |  |
| `IPPROTO_IP` | `i32` | `0` |  |
| `IPPROTO_TCP` | `i32` | `6` |  |
| `IPPROTO_IPV6` | `i32` | `41` |  |
| `IP_TOS` | `i32` | `3` |  |
| `IPV6_V6ONLY` | `i32` | `27` |  |
| `IPV6_TCLASS` | `i32` | `39` |  |
| `TCP_NODELAY` | `i32` | `1` |  |
| `TCP_KEEPIDLE` | `i32` | `3` |  |
| `TCP_KEEPINTVL` | `i32` | `17` |  |
| `TCP_KEEPCNT` | `i32` | `16` |  |
| `TCP_FASTOPEN` | `i32` | `15` |  |
| `SHUT_RD` | `i32` | `0` |  |
| `SHUT_WR` | `i32` | `1` |  |
| `SHUT_RDWR` | `i32` | `2` |  |
| `SOCKADDR_IN_SIZE` | `usize` | `16` |  |
| `SOCKADDR_IN6_SIZE` | `usize` | `28` |  |
| `SOCKADDR_STORAGE_SIZE` | `usize` | `128` |  |
| `SOCKET_EXTENSION_ACCEPT` | `u8` | `1` |  |
| `SOCKET_EXTENSION_CONNECT` | `u8` | `2` |  |
| `SOCKET_EXTENSION_RECEIVE_MESSAGE` | `u8` | `3` |  |
| `SOCKET_EXTENSION_SEND_MESSAGE` | `u8` | `4` |  |
| `CONNECT_PENDING` | `i64` | `1` | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `DNS_HOSTS_PATH` | `str` | `"C:/Windows/System32/drivers/etc/hosts"` |  |

## Types

### stat_t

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

file metadata in the posix layout os.mach reads, filled from the windows
file information by stat, stat_path and their native forms

| Field | Type | |
| :--- | :--- | :--- |
| `st_dev` | `u64` | the volume serial number |
| `st_ino` | `u64` | the file index |
| `st_nlink` | `u64` | the link count |
| `st_mode` | `u32` | the S_IF type bits and the permission bits: 0o777 for a reparse point, else the owner bits an owner-only protected dacl enforces or a conventional default, with the write bits cleared for a read-only file |
| `st_uid` | `u32` | always 0 |
| `st_gid` | `u32` | always 0 |
| `pad0` | `i32` | padding |
| `st_rdev` | `u64` | always 0 |
| `st_size` | `i64` | the size in bytes |
| `st_blksize` | `i64` | always 4096 |
| `st_blocks` | `i64` | the size in 512-byte blocks, rounded up |
| `st_atime` | `i64` | last access, unix seconds |
| `st_atime_nsec` | `i64` | last access, nanoseconds past st_atime |
| `st_mtime` | `i64` | last write, unix seconds |
| `st_mtime_nsec` | `i64` | last write, nanoseconds past st_mtime |
| `st_ctime` | `i64` | creation time, unix seconds |
| `st_ctime_nsec` | `i64` | creation time, nanoseconds past st_ctime |
| `_reserved0` | `i64` | unused |
| `_reserved1` | `i64` | unused |
| `_reserved2` | `i64` | unused |

### timespec

```mach
pub rec timespec {
    tv_sec:  i64;
    tv_nsec: i64;
}
```

a time as clock_gettime reports it

| Field | Type | |
| :--- | :--- | :--- |
| `tv_sec` | `i64` | whole seconds |
| `tv_nsec` | `i64` | nanoseconds past tv_sec, below one second |

### DirectoryCursor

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

### IoCompletion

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

### WatchSlot

```mach
pub rec WatchSlot {
    next:       *WatchSlot;
    prev:       *WatchSlot;
    port:       *WatchPort;
    handle:     isize;
    kind:       u32;
    length:     u32;
    reading:    bool;
    overlapped: OVERLAPPED;
    name:       [256]u16;
    buffer:     [WATCH_WORDS]u32;
}
```

one watch, held by its caller at a fixed address from watch_add to watch_drop

every watch is an overlapped read of a directory's changes: the directory's
own for its names, and for a file the directory that holds it, filtered by
the file's name there, so the watch outlives a file replaced by a rename
over it

| Field | Type | |
| :--- | :--- | :--- |
| `next` | `*WatchSlot` | the slot added before this one |
| `prev` | `*WatchSlot` | the slot added after it |
| `port` | `*WatchPort` | the watcher it is added to, nil when it is not added |
| `handle` | `isize` | the directory, 0 once it left |
| `kind` | `u32` | WATCH_ENTRIES or WATCH_FILE |
| `length` | `u32` | the units of name |
| `reading` | `bool` | a read is outstanding, and writes overlapped and buffer when it ends |
| `overlapped` | `OVERLAPPED` | the outstanding read's block |
| `name` | `[256]u16` | for a file, its name in its directory |
| `buffer` | `[WATCH_WORDS]u32` | the change records the read fills |

### WatchPort

```mach
pub rec WatchPort {
    head:   *WatchSlot;
    event:  isize;
    packet: isize;
}
```

a watcher: an event every finished read signals and the slots reading, held
by its caller at a fixed address from watch_open to watch_close

| Field | Type | |
| :--- | :--- | :--- |
| `head` | `*WatchSlot` | the slots added, newest first |
| `event` | `isize` | manual-reset, set when a read of any slot ends, 0 when closed |
| `packet` | `isize` | the wait packet that reports event on a queue, 0 when attending none |

## Functions

### native_handle

```mach
pub fun native_handle(fd: i32) isize
```

the native handle behind one of std's descriptors, for a kernel32 call that
takes a HANDLE, such as a console mode query on os.stdout()

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor |
| **returns** | its handle, or INVALID_HANDLE_VALUE when fd names nothing open |

### last_error

```mach
pub fun last_error() i64
```

the calling thread's last Win32 error as a negated POSIX errno, for a
consumer that binds a kernel32 call of its own (std.terminal.windows)

### allocate

```mach
pub fun allocate(size: usize) ptr
```

commit size bytes of fresh zero-filled read-write pages

| Parameter | |
| :--- | :--- |
| `size` | the byte count, rounded up to whole pages by the system |
| **returns** | the pages, released with deallocate, or nil when size is 0 or the system refuses |

### deallocate

```mach
pub fun deallocate(p: ptr, size: usize) i64
```

release pages allocate returned

| Parameter | |
| :--- | :--- |
| `p` | the start allocate returned, or nil to do nothing |
| `size` | the size allocate was given, 0 to do nothing |
| **returns** | 0, or a negative native code |

### grow

```mach
pub fun grow(p: ptr, size: usize, new_size: usize, align: usize) ptr
```

grow a mapping in place by committing its reservation past it, never moved

the reservation allocate made has no record but the system's, so VirtualQuery
bounds it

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

reserve address space with nothing committed, for commit to make usable a
piece at a time

| Parameter | |
| :--- | :--- |
| `size` | the byte count, rounded up to whole pages by the system |
| **returns** | the reservation, released whole with deallocate, or nil when size is 0 or the system refuses |

### commit

```mach
pub fun commit(p: ptr, size: usize) i64
```

commit reserved pages read-write, charged against the commit limit

| Parameter | |
| :--- | :--- |
| `p` | page-aligned start inside a reservation |
| `size` | bytes to commit |
| **returns** | 0, or a negative native code |

### map_secret

```mach
pub fun map_secret(span: usize, page: usize, out: *ptr, locking: *bool) i64
```

map storage for secret-welded data: span locked bytes between two reserved,
uncommitted guard pages, page aligned and zero-filled

VirtualLock keeps the span resident within the process's minimum working
set, growing it when needed, and a refused lock is reported as one, never
served unlocked

| Parameter | |
| :--- | :--- |
| `span` | usable bytes, a nonzero multiple of page |
| `page` | the page size |
| `out` | receives the first usable byte, one page past the reservation's start |
| `locking` | set when the failure was the system refusing to lock the span |
| **returns** | 0, or the negated errno of the step that failed, with nothing mapped |

### reallocate

```mach
pub fun reallocate(p: ptr, old_size: usize, new_size: usize) ptr
```

move an allocation into fresh pages of a new size, copying what fits

| Parameter | |
| :--- | :--- |
| `p` | the allocation, or nil to allocate new_size bytes |
| `old_size` | its size |
| `new_size` | the size wanted, 0 to release p |
| **returns** | the new allocation, nil when new_size is 0 and p was released, or nil when the system refuses, leaving p allocated |

### heap_region_base

```mach
pub fun heap_region_base() usize
```

the current end of the heap region, reserving the region on first use

| Parameter | |
| :--- | :--- |
| **returns** | the end of the committed region, or 0 when the reservation is refused |

### heap_region_extend

```mach
pub fun heap_region_extend(addr: usize) usize
```

commit the heap region up to addr

| Parameter | |
| :--- | :--- |
| `addr` | the new end wanted |
| **returns** | the end after the call, unchanged when addr is not past it, lies beyond the reservation or cannot be committed, or 0 when there is no region |

### protect

```mach
pub fun protect(p: ptr, size: usize, prot: u32) i64
```

change the protection of a range of pages

| Parameter | |
| :--- | :--- |
| `p` | the first page |
| `size` | the byte count |
| `prot` | PROT_READ, PROT_WRITE and PROT_EXEC combined, or PROT_NONE |
| **returns** | 0, or a negative native code |

### lock

```mach
pub fun lock(p: ptr, size: usize) i64
```

keep a range of pages resident with VirtualLock, growing the process working
set when the default quota is reached

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### unlock

```mach
pub fun unlock(p: ptr, size: usize) i64
```

release a range lock took

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### advise

```mach
pub fun advise(p: ptr, size: usize, advice: u32) i64
```

accept a memory usage hint, which windows does not act on

| Parameter | |
| :--- | :--- |
| **returns** | always 0 |

### page_size

```mach
pub fun page_size() usize
```

the page size, a fixed 4096

### map_alignment

```mach
pub fun map_alignment() usize
```

the alignment map_file requires of an offset, the 64 KiB allocation granularity
MapViewOfFile demands

### map_file

```mach
pub fun map_file(fd: i32, offset: usize, size: usize, prot: u32) ptr
```

map a file descriptor into memory via CreateFileMapping + MapViewOfFile

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor to map |
| `offset` | offset into the file, a multiple of map_alignment() |
| `size` | number of bytes to map; if 0, returns nil |
| `prot` | protection flags (PROT_READ, PROT_WRITE, PROT_EXEC) |
| **returns** | pointer to mapped region, or nil on failure |

### sync_file

```mach
pub fun sync_file(p: ptr, size: usize) i64
```

flush a memory-mapped region to its backing file via FlushViewOfFile

| Parameter | |
| :--- | :--- |
| `p` | pointer to the mapped region |
| `size` | size of the region in bytes |
| **returns** | 0 on success, or negative errno |

### unmap_file

```mach
pub fun unmap_file(p: ptr, size: usize) i64
```

unmap a view map_file returned

| Parameter | |
| :--- | :--- |
| `p` | the view |
| `size` | its size, which must not be 0 |
| **returns** | 0, EINVAL for a nil view or a zero size, or a negative native code |

### native_spelling

```mach
pub fun native_spelling(name: *u16, length: usize, out: *u8, capacity: usize) i64
```

a name in UTF-16 units spelled in UTF-8 through the one converter, not
terminated: the byte count written, or measured when out is nil, EINVAL for
a name with no UTF-8 spelling, or ERANGE when out is too small

### native_path

```mach
pub fun native_path(path: *u8, out: *std.system.os.shared.NativePath) i64
```

convert a UTF-8 path once into an owned native path, as every UTF-8
primitive does, for a caller that walks the name itself

### confined_path

```mach
pub fun confined_path(path: *u8, out: *std.system.os.shared.NativePath) i64
```

a confined path, walked a component at a time, converted once: a path over
the converter's limit is ENAMETOOLONG, as each of its components would be

### native_path_release

```mach
pub fun native_path_release(path: *std.system.os.shared.NativePath)
```

release what native_path or confined_path converted, leaving path empty

### open_root_utf8

```mach
pub fun open_root_utf8(path: *u8) i64
```

open_root_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| **returns** | the new descriptor, or a negative native code |

### open_root_native

```mach
pub fun open_root_native(path: *u16) i64
```

open a directory by a wide path, resolved by the W API

### make_dir_utf8

```mach
pub fun make_dir_utf8(path: *u8) i64
```

make a directory at a UTF-8 path with mode 0o777, which keeps the inherited
access control

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### remove_file_utf8

```mach
pub fun remove_file_utf8(path: *u8) i64
```

delete the file a UTF-8 path names, through DeleteFileW

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### remove_dir_utf8

```mach
pub fun remove_dir_utf8(path: *u8) i64
```

remove the empty directory a UTF-8 path names, through RemoveDirectoryW

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### open_relative_utf8

```mach
pub fun open_relative_utf8(dirfd: i32, path: *u8, path_length: usize, flags: i32, mode: i32) i64
```

open one utf-8 component from a pinned directory descriptor

### open_relative_native

```mach
pub fun open_relative_native(dirfd: i32, name: *u16, name_length: usize, flags: i32, mode: i32) i64
```

open one wide component from a pinned directory descriptor

### positioned_begin

```mach
pub fun positioned_begin(fd: i32, handle: *isize, saved: *i64) i64
```

pin a descriptor's handle and file pointer around one positioned transfer:
the entry lock serializes position changes and `positioned_end` restores the
pointer the transfer moved. the secret OS boundary shares this discipline
for its welded transfers

### positioned_end

```mach
pub fun positioned_end(fd: i32, handle: isize, saved: i64) i64
```

restore the file pointer positioned_begin saved and release the entry lock

| Parameter | |
| :--- | :--- |
| `fd` | the descriptor positioned_begin pinned |
| `handle` | the handle it gave |
| `saved` | the offset it gave |
| **returns** | 0, or the native code of a failed restore |

### read_at

```mach
pub fun read_at(fd: i32, buffer: *u8, count: usize, offset: u64) i64
```

read at an offset without moving the descriptor's file pointer

| Parameter | |
| :--- | :--- |
| `fd` | an open descriptor |
| `buffer` | receives the bytes |
| `count` | the most bytes to read, a larger count a short read of 0xffffffff |
| `offset` | the byte offset, at most the largest i64 |
| **returns** | bytes read, 0 at end of file, or a negative native code |

### write_at

```mach
pub fun write_at(fd: i32, buffer: *u8, count: usize, offset: u64) i64
```

write at an offset without moving the descriptor's file pointer

| Parameter | |
| :--- | :--- |
| `fd` | an open descriptor |
| `buffer` | the bytes |
| `count` | the most bytes to write, at most 0xffffffff |
| `offset` | the byte offset, at most the largest i64 |
| **returns** | bytes written, or a negative native code |

### publication_capabilities

```mach
pub fun publication_capabilities(fd: i32) i64
```

the publication guarantees the volume holding fd gives: all three on a local
ntfs volume with posix unlink and rename, claims alone on another local ntfs
or refs volume, and none on a remote or other volume

| Parameter | |
| :--- | :--- |
| **returns** | a mask of the PUBLICATION_* flags, or a negative native code |

### rename_relative_utf8

```mach
pub fun rename_relative_utf8(olddir: i32, oldpath: *u8, oldpath_length: usize, newdir: i32, newpath: *u8, newpath_length: usize) i64
```

rename_relative_native for UTF-8 components, each converted once

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### rename_relative_native

```mach
pub fun rename_relative_native(olddir: i32, old_name: *u16, old_length: usize, newdir: i32, new_name: *u16, new_length: usize) i64
```

rename one wide component to another between pinned directory descriptors

### read

```mach
pub fun read(fd: i32, buf: *u8, count: usize) i64
```

read up to count bytes at the file pointer

| Parameter | |
| :--- | :--- |
| **returns** | bytes read, zero at end of file or from a pipe whose writers all closed, or a negative native code |

### write

```mach
pub fun write(fd: i32, buf: *u8, count: usize) i64
```

write up to count bytes at the file pointer

| Parameter | |
| :--- | :--- |
| **returns** | bytes written, EPIPE when a pipe's reader has closed, or another negative native code |

### write_vector

```mach
pub fun write_vector(fd: i32, vectors: *std.system.os.shared.IoVector, count: usize) i64
```

write several buffers in order: windows has no gather write for consoles and
pipes, so the pieces are joined in a stack buffer and each full buffer is one
write, a long piece taking as many as it fills

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `vectors` | the buffers, in order |
| `count` | number of buffers |
| **returns** | bytes written, which stop at the first short or refused write, or the negative native code when nothing was written |

### open

```mach
pub fun open(dirfd: i32, path: *u8, flags: i32, mode: i32) i64
```

open_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| **returns** | the new descriptor, or a negative native code |

### open_native

```mach
pub fun open_native(dirfd: i32, path: *u16, flags: i32, mode: i32) i64
```

open a nul-terminated UTF-16 path as given: the units reach the W APIs
unchanged, so a name holding an unpaired surrogate opens what it names

### close

```mach
pub fun close(fd: i32) i64
```

close a descriptor and its handle

| Parameter | |
| :--- | :--- |
| **returns** | 0, EBADF for a descriptor not open, or a negative native code |

### lock_fd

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

| Parameter | |
| :--- | :--- |
| `fd` | open descriptor to lock, which must refer to a regular file |
| `op` | LOCK_SH, LOCK_EX or LOCK_UN, optionally combined with LOCK_NB |
| **returns** | 0 on success, or negative errno; EAGAIN when LOCK_NB was set and another holder has the lock |

### sync_fd

```mach
pub fun sync_fd(fd: i32) i64
```

flush file data or ntfs directory metadata through the pinned object
other windows filesystems cannot certify directory persistence and return enotsup

### set_mode

```mach
pub fun set_mode(fd: i32, mode: i32) i64
```

an owner-only mode is enforced with a protected dacl granting only the
current user, who also becomes the owner. any other mode has no faithful
windows form, since access control has no group or other split, so it
returns ENOTSUP and leaves the object unchanged

### set_mode_at

```mach
pub fun set_mode_at(dirfd: i32, name: *u8, mode: i32) i64
```

the same mapping as set_mode, for the object named relative to dirfd. a
reparse point is refused rather than followed

### set_mode_at_native

```mach
pub fun set_mode_at_native(dirfd: i32, name: *u16, mode: i32) i64
```

set_mode_at for a nul-terminated UTF-16 name, the units unchanged

### stat

```mach
pub fun stat(fd: i32, st: *stat_t) i64
```

read the metadata of the object fd holds

| Parameter | |
| :--- | :--- |
| `st` | filled on success |
| **returns** | 0, or a negative native code |

### handle_identity

```mach
pub fun handle_identity(handle: isize, out: *std.system.file_identity.Identity) i64
```

the identity of the object a native handle holds. a volume that opens files
by id gives its stable file id (WINDOWS_LOCAL). any other local volume, such
as fat or exfat, gives its 64-bit file index, which names the directory entry
rather than the file (WINDOWS_ENTRY, see file_identity.lasting)

| Parameter | |
| :--- | :--- |
| `handle` | an open native handle, borrowed |
| `out` | filled on success |
| **returns** | 0, ENOTSUP on a remote volume, or a negative native code |

### file_identity

```mach
pub fun file_identity(fd: i32, out: *std.system.file_identity.Identity) i64
```

the identity of the object fd holds, as handle_identity takes it

| Parameter | |
| :--- | :--- |
| `out` | filled on success |
| **returns** | 0, ENOTSUP on a remote volume, or a negative native code |

### retain_identity_at

```mach
pub fun retain_identity_at(dirfd: i32, path: *u8, access: std.system.file_identity.Access, out: *std.system.file_identity.Identity) i64
```

retain_identity_at_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| **returns** | the retained descriptor, or a negative native code |

### retain_identity_at_native

```mach
pub fun retain_identity_at_native(dirfd: i32, path: *u16, access: std.system.file_identity.Access, out: *std.system.file_identity.Identity) i64
```

retain_identity_at for a nul-terminated UTF-16 name, the units unchanged

### identity_at

```mach
pub fun identity_at(dirfd: i32, path: *u8, out: *std.system.file_identity.Identity) i64
```

identity_at_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### identity_at_native

```mach
pub fun identity_at_native(dirfd: i32, path: *u16, out: *std.system.file_identity.Identity) i64
```

identity_at for a nul-terminated UTF-16 name, the units unchanged

### stat_mode

```mach
pub fun stat_mode(st: *stat_t) u32
```

read the type/permission bits from a filled stat buffer as a 32-bit word

st_mode is 32-bit in the synthesized windows stat_t; the accessor exists so
portable callers read the mode uniformly across platforms (darwin's is 16-bit).

| Parameter | |
| :--- | :--- |
| `st` | pointer to a filled stat_t |
| **returns** | the raw mode bits, widened to 32 bits |

### stat_birth

```mach
pub fun stat_birth(st: *stat_t, sec: *i64, nsec: *i64) bool
```

the birth time of a stat record, which stat fills from ftCreationTime

| Parameter | |
| :--- | :--- |
| `st` | pointer to a filled stat_t |
| `sec` | receives unix seconds |
| `nsec` | receives nanoseconds past sec |
| **returns** | true, windows records a creation time for every file |

### stat_path

```mach
pub fun stat_path(dirfd: i32, path: *u8, st: *stat_t, flags: i32) i64
```

stat_path_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### stat_path_native

```mach
pub fun stat_path_native(dirfd: i32, path: *u16, st: *stat_t, flags: i32) i64
```

stat_path for a nul-terminated UTF-16 name, the units unchanged

### local_endpoint_path

```mach
pub fun local_endpoint_path(name: *u16, output: *u8, capacity: usize) i64
```

the sun_path bytes of a nul-terminated UTF-16 socket path, converted once.
sun_path is a byte string spelled in UTF-8, as local_endpoint_identity reads
it back, so an unpaired surrogate has no spelling there and is refused here

| Parameter | |
| :--- | :--- |
| `name` | the path in UTF-16 |
| `output` | destination for the bytes, not nul-terminated |
| `capacity` | size of output in bytes |
| **returns** | the byte count, or a negative native code |

### local_endpoint_identity

```mach
pub fun local_endpoint_identity(path: *u8, device: *u64, file: *u64) i64
```

the volume and file index of the AF_UNIX socket a UTF-8 path names

| Parameter | |
| :--- | :--- |
| `device` | receives the volume serial number |
| `file` | receives the file index |
| **returns** | 0, ENOTSUP when the path is not an AF_UNIX reparse point, or a negative native code |

### unlink_force

```mach
pub fun unlink_force(dirfd: i32, path: *u8, flags: i32) i64
```

unlink a UTF-8 path relative to a directory descriptor, overriding the
read-only attribute where the volume has posix delete semantics

| Parameter | |
| :--- | :--- |
| `dirfd` | a directory descriptor, never AT_FDCWD |
| `flags` | AT_REMOVEDIR to remove a directory, or 0 |
| **returns** | 0, ENOTSUP for a read-only file the volume cannot delete that way, or a negative native code |

### unlink_force_native

```mach
pub fun unlink_force_native(dirfd: i32, path: *u16, flags: i32) i64
```

unlink_force for a nul-terminated UTF-16 name, the units unchanged

### unlink

```mach
pub fun unlink(dirfd: i32, path: *u8, flags: i32) i64
```

unlink_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### unlink_native

```mach
pub fun unlink_native(dirfd: i32, path: *u16, flags: i32) i64
```

remove a nul-terminated UTF-16 path as given, the units unchanged

### rename

```mach
pub fun rename(olddir: i32, oldpath: *u8, newdir: i32, newpath: *u8) i64
```

rename_native for UTF-8 paths, each converted once

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### rename_native

```mach
pub fun rename_native(olddir: i32, oldpath: *u16, newdir: i32, newpath: *u16) i64
```

rename for nul-terminated UTF-16 names, the units unchanged

### symlink

```mach
pub fun symlink(target: *u8, linkpath: *u8) i64
```

relative targets remain relative, with native separators in the reparse data

### symlink_native

```mach
pub fun symlink_native(target: *u16, linkpath: *u16) i64
```

symlink for nul-terminated UTF-16 names, the units unchanged. the target is
copied, since its separators are made native in the copy

### make_dir

```mach
pub fun make_dir(dirfd: i32, path: *u8, mode: i32) i64
```

make_dir_native for a UTF-8 path, converted once

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### make_dir_native

```mach
pub fun make_dir_native(dirfd: i32, path: *u16, mode: i32) i64
```

make_dir for a nul-terminated UTF-16 name, the units unchanged

### directory_init

```mach
pub fun directory_init(out: *DirectoryCursor, fd: i32) DirectoryInitResult
```

fd and its aliases lend exclusive enumeration and seek access until close

### directory_next_native

```mach
pub fun directory_next_native(cursor: *DirectoryCursor, out: *NativeEntry) i64
```

the next entry in UTF-16 units as the kernel gives it, so a name holding an
unpaired surrogate is yielded like any other

### directory_next

```mach
pub fun directory_next(cursor: *DirectoryCursor, out: *DirectoryEntry) i64
```

the next entry spelled in UTF-8, converted once from the native entry. an
entry with no UTF-8 spelling is refused by itself: the converter's EINVAL,
out untouched, the native name kept for directory_refused_native, and the
next call goes on to the following entry

### directory_refused_native

```mach
pub fun directory_refused_native(cursor: *DirectoryCursor, out: *NativeEntry) i64
```

the entry the last directory_next refused for having no UTF-8 spelling, in
native units and borrowed like an entry: 1 with out filled, or 0 when the
last call refused nothing

### directory_dnit

```mach
pub fun directory_dnit(cursor: *DirectoryCursor) i64
```

consumes the owner, including when native release reports failure

### access

```mach
pub fun access(dirfd: i32, path: *u8, mode: i32, flags: i32) i64
```

check a UTF-8 path relative to dirfd by reading it as stat_path does

| Parameter | |
| :--- | :--- |
| `mode` | ignored |
| `flags` | passed to stat_path |
| **returns** | 0, or stat_path's negative native code |

### access_native

```mach
pub fun access_native(dirfd: i32, path: *u16, mode: i32, flags: i32) i64
```

access for a nul-terminated UTF-16 name, the units unchanged

### seek

```mach
pub fun seek(fd: i32, offset: i64, whence: i32) i64
```

move a descriptor's file pointer, or rewind a directory's listing

| Parameter | |
| :--- | :--- |
| `offset` | the byte offset, relative to whence. a directory takes only 0 |
| `whence` | SEEK_SET, SEEK_CUR or SEEK_END. a directory takes only SEEK_SET |
| **returns** | the resulting offset, 0 for a directory, or a negative native code |

### terminate

```mach
#[noreturn]
pub fun terminate(code: i64)
```

end the process with the low 32 bits of code as its exit code, never returning

### abort

```mach
#[cold]
#[noreturn]
pub fun abort()
```

end the process with exit code 255, never returning

### environment_name_compare

```mach
pub fun environment_name_compare(left: *u8, right: *u8, output: *i32) i64
```

compare complete UTF-8 names, each converted once and compared as
environment_name_compare_native compares their units

### environment_name_compare_native

```mach
pub fun environment_name_compare_native(left: *u16, left_units: usize, right: *u16, right_units: usize, output: *i32) i64
```

compare complete names in UTF-16 units as given, with the operating system's
ordinal case table and no conversion, so unpaired surrogates compare as units

| Parameter | |
| :--- | :--- |
| `output` | -1, 0 or 1, written only on success |
| **returns** | 0, E2BIG for a length past the i32 CompareStringOrdinal takes, or EINVAL when it refuses |

### spawn

```mach
pub fun spawn(pathname: *u8, argv: **u8, envp: Environment) i64
```

create a child process running the given program

collapses onto spawn_redirected with all three streams inherited.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| **returns** | child PID on success, or negative errno |

### spawn_grouped

```mach
pub fun spawn_grouped(pathname: *u8, argv: **u8, envp: Environment, job_out: *isize) i64
```

create a child process running the given program, placed in its own new
job object (see spawn_redirected_in_grouped)

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `job_out` | receives the tracked child group token on success |
| **returns** | child PID on success, or negative errno |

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
caller-supplied descriptors (-1 inherits the parent's stream).

with no redirection the child inherits the parent's streams natively;
otherwise inheritance is scoped to exactly the child's std handles via
PROC_THREAD_ATTRIBUTE_HANDLE_LIST (see create_redirected). the process
handle is tracked in the process table for wait/wait_pid. envp maps to
the CreateProcess environment block, and inherit to its NULL block, the
parent's own. a nil given environment is refused with EINVAL. an argv
whose joined command line exceeds the 32 KiB windows limit fails with E2BIG.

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
pub fun spawn_redirected_grouped(pathname: *u8, argv: **u8, envp: Environment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, job_out: *isize) i64
```

spawn a child with its standard streams bound to caller-supplied
descriptors, placed in its own new job object (see
spawn_redirected_in_grouped)

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| `job_out` | receives the tracked child group token on success |
| **returns** | child PID on success, or negative errno |

### spawn_redirected_in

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
pub fun spawn_redirected_in_grouped(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, job_out: *isize) i64
```

spawn a child with redirected streams and an explicit working directory,
placed in its own new job object (process group)

identical to spawn_redirected_in except the child is created CREATE_SUSPENDED
so it (and anything it might otherwise race to spawn before the group
exists) cannot run before AssignProcessToJobObject completes; see
register_child_grouped for the assign-then-resume sequence and its own
failure cleanup. the job carries JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| `job_out` | receives the tracked child group token on success |
| **returns** | child PID on success, or negative errno (job_out untouched) |

### spawn_native

```mach
pub fun spawn_native(pathname: *u16, argv: **u16, envp: NativeEnvironment) i64
```

spawn as spawn does, from an executable and arguments in UTF-16

### spawn_in_native

```mach
pub fun spawn_in_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16) i64
```

spawn as spawn_in does, from an executable, arguments and directory in UTF-16

### spawn_redirected_native

```mach
pub fun spawn_redirected_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn as spawn_redirected does, from an executable and arguments in UTF-16

### spawn_redirected_in_native

```mach
pub fun spawn_redirected_in_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn as spawn_redirected_in does, from nul-terminated UTF-16 given as is

the executable, the directory and each environment entry reach
CreateProcessW unchanged, and each argument enters the command line unit for
unit under the CRT quoting, so an unpaired surrogate launches, starts in or
reaches the child as it was given

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_redirected_in_grouped_native

```mach
pub fun spawn_redirected_in_grouped_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, job_out: *isize) i64
```

spawn as spawn_redirected_in_grouped does, from nul-terminated UTF-16 given as is

### spawn_redirected_in_detached

```mach
pub fun spawn_redirected_in_detached(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, job_out: *isize) i64
```

spawn a child with redirected streams and an explicit working directory,
placed in its own new job object with no console

identical to spawn_redirected_in_grouped except the child is created with
DETACHED_PROCESS, so it has no console and an open of CONIN$ or CONOUT$ in it
fails. handles redirected to pipes, files or the null device work as
before. a stream left to inherit (-1) that is a console handle does not:
the child has no console for it to name, so redirect all three streams of a
detached child. a console program the child starts in turn has no console
to inherit and gets a new one of its own, in a window, unless the child
starts it with CREATE_NO_WINDOW or DETACHED_PROCESS.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| `job_out` | receives the tracked child group token on success |
| **returns** | child PID on success, or negative errno (job_out untouched) |

### spawn_redirected_in_detached_native

```mach
pub fun spawn_redirected_in_detached_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, job_out: *isize) i64
```

spawn as spawn_redirected_in_detached does, from nul-terminated UTF-16 given as is

### spawn_command_line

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

| Parameter | |
| :--- | :--- |
| `application` | path to the executable |
| `command_line` | the complete native command line, program name included |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| **returns** | child PID on success, or a negative native code |

### terminate_child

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

| Parameter | |
| :--- | :--- |
| `pid` | child process ID returned by spawn |
| **returns** | 0 on success, or negative errno |

### terminate_group

```mach
pub fun terminate_group(group: i64) i64
```

terminate every process in a group's job without reaping its child

the group token is the child pid, pinned until its retained process handle
closes. reaping the child closes its job and ends every process left in it,
so a group whose child is gone has no process left: ESRCH, as kill gives for
an empty group on posix.

| Parameter | |
| :--- | :--- |
| `group` | the group token from a grouped spawn |
| **returns** | 0 on success, ESRCH once no process is left, or another negative errno |

### probe_group

```mach
pub fun probe_group(group: i64) i64
```

whether any process is left in a group's job

reaping the group's child closes its job, and the job's kill-on-close limit
ends every process left in it, so a group whose child is gone has none left.

| Parameter | |
| :--- | :--- |
| `group` | the group token from a grouped spawn |
| **returns** | 0 while a process is left, ESRCH once none is, or another negative errno |

### process_watch

```mach
pub fun process_watch(queue: *std.system.os.shared.IoQueue, pid: i64, context: u64) i64
```

make the end of the tracked child `pid` a completion on `queue`, so the
queue's wait returns once the child ends: a wait completion packet
associated with the child's handle (windows 8 and later) carries `context`
as its overlapped pointer

| Parameter | |
| :--- | :--- |
| `context` | the nonzero context the completion carries |
| **returns** | the watch, the packet's handle, which process_unwatch releases, or negative errno (ECHILD for a pid this process does not track) |

### process_unwatch

```mach
pub fun process_unwatch(queue: *std.system.os.shared.IoQueue, watch: i64) i64
```

release a watch process_watch made, whether or not it fired, removing a
completion it queued and nobody took

| Parameter | |
| :--- | :--- |
| **returns** | 0, or the negative errno |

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

windows has no settable per-process descriptor limit: handles are bounded by
kernel memory, so neither query nor set has a faithful answer

### set_open_file_limit

```mach
pub fun set_open_file_limit(limit: std.system.os.shared.FileLimit) i64
```

windows has no settable descriptor limit

| Parameter | |
| :--- | :--- |
| **returns** | always ENOTSUP |

### locked_memory_limit

```mach
pub fun locked_memory_limit(out: *std.system.os.shared.MemoryLimit) i64
```

windows bounds VirtualLock by process working set rather than a fixed rlimit

| Parameter | |
| :--- | :--- |
| **returns** | always ENOTSUP |

### ignore_sigpipe

```mach
pub fun ignore_sigpipe() i64
```

ignore SIGPIPE for this process

windows does not deliver SIGPIPE for a broken pipe, so this portable surface
is a no-op. writes already report EPIPE through their normal error return.

| Parameter | |
| :--- | :--- |
| **returns** | always 0 |

### pipe

```mach
pub fun pipe(fds: *i32) i64
```

create a unidirectional pipe

| Parameter | |
| :--- | :--- |
| `fds` | pointer to two i32s; fds[0] = read end, fds[1] = write end |
| **returns** | 0 on success, or negative errno |

### sleep

```mach
pub fun sleep(nsec: i64)
```

suspend execution for the given number of nanoseconds

| Parameter | |
| :--- | :--- |
| `nsec` | nanoseconds to sleep |

### cpu_count

```mach
pub fun cpu_count() i64
```

the number of CPUs available to this process

GetActiveProcessorCount over all processor groups, so machines with more
than 64 logical processors report fully. never returns less than 1.

| Parameter | |
| :--- | :--- |
| **returns** | usable CPU count (>= 1) |

### cpu_features

```mach
pub fun cpu_features(out: *std.system.cpu.features.Features) i64
```

the running processor's instruction-set extensions

x86_64 reads cpuid, which needs no OS. aarch64 asks the kernel, which reports
the armv8 crypto extensions as one feature

| Parameter | |
| :--- | :--- |
| `out` | filled with the extensions the processor has |
| **returns** | 0 |

### cpu_dit

```mach
pub fun cpu_dit() i64
```

windows offers no way to set the data-independent-timing mode

| Parameter | |
| :--- | :--- |
| **returns** | ENOTSUP |

### thread_affinity

```mach
pub fun thread_affinity(words: *u64, capacity: usize, out_count: *usize) i64
```

read the calling thread's CPU affinity, as global CPU indices

CPU i is bit i % 64 of words[i / 64]. out_count covers every active
processor across all groups, and only the thread's own group has bits set.

| Parameter | |
| :--- | :--- |
| `words` | destination for the mask words |
| `capacity` | number of words the destination holds |
| `out_count` | words written, or words needed when capacity is too small |
| **returns** | 0, ERANGE when capacity is too small, or the native refusal |

### set_thread_affinity

```mach
pub fun set_thread_affinity(words: *u64, count: usize) i64
```

pin the calling thread to the CPUs set in words

every set CPU must lie in one processor group, since a thread's affinity is a
single group's mask. a set spanning groups is refused rather than truncated.

| Parameter | |
| :--- | :--- |
| `words` | mask words, CPU i is bit i % 64 of words[i / 64] |
| `count` | number of mask words |
| **returns** | 0, EINVAL for an empty set or an inactive CPU, ENOTSUP for a set spanning groups, or the native refusal |

### thread_priority

```mach
pub fun thread_priority() i64
```

the calling thread's priority level

a thread priority below normal reads as background, anything else as normal

| Parameter | |
| :--- | :--- |
| **returns** | THREAD_PRIORITY_NORMAL or THREAD_PRIORITY_BACKGROUND, or the native refusal |

### set_thread_priority

```mach
pub fun set_thread_priority(level: u8) i64
```

move the calling thread to a priority level by its thread priority

a thread already at the level is left as it is. background is below normal,
normal is normal

| Parameter | |
| :--- | :--- |
| `level` | THREAD_PRIORITY_NORMAL or THREAD_PRIORITY_BACKGROUND |
| **returns** | 0, EINVAL for another level, or the native refusal |

### getcwd

```mach
pub fun getcwd(buf: *u8, size: usize) i64
```

get the current working directory

GetCurrentDirectoryW overloads its return: on success it is the length
written, and when the destination is too small it is the size required
INCLUDING the terminator, with nothing written. Passing both through as a
success let a caller read an untouched buffer and believe it held a path, so
the too-small case is reported as ERANGE the way linux and darwin report it.

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the path, excluding the terminator, or negative errno |

### getcwd_native

```mach
pub fun getcwd_native(buf: *u16, size: usize) i64
```

getcwd in UTF-16 units, as the W API gives the path: a directory whose path
holds an unpaired surrogate is reported as it is. size counts units

### known_folder

```mach
pub fun known_folder(id: ptr, buf: *u8, size: usize) i64
```

a known folder's path in UTF-8, as SHGetKnownFolderPath gives it for the
current user

below size the path is copied with its terminator, otherwise nothing is
written and its full length is returned. a path with no UTF-8 spelling is
EINVAL

| Parameter | |
| :--- | :--- |
| `id` | the folder's KNOWNFOLDERID, 16 bytes in the GUID layout |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the path in bytes, excluding the terminator, or a negative native code: the mapped Win32 error, or the negative HRESULT of any other refusal |

### executable_path_native

```mach
pub fun executable_path_native(buf: *u16, size: usize) i64
```

get the absolute path of the running executable in UTF-16 units, as
GetModuleFileNameW gives it: a path that holds an unpaired surrogate is
reported as it is. GetModuleFileNameW truncates to the capacity and returns
it, so a path that fills the buffer is ERANGE, as getcwd_native reports one
that does not fit

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `size` | buffer capacity in units, including room for the terminator |
| **returns** | length of the path in units, excluding the terminator, or a negative native code |

### executable_path

```mach
pub fun executable_path(buf: *u8, size: usize) i64
```

get the absolute path of the running executable in UTF-8

reads the units into a buffer that doubles from MODULE_PATH_PROBE until the
path fits, then converts them once. a path with no UTF-8 spelling is EINVAL,
and one that does not fit `size` is ERANGE, as getcwd reports it

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the path, excluding the terminator, or a negative native code |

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
| **returns** | full length of the value, ENOENT when the variable is unset, or a negative native code |

### getenv_native

```mach
pub fun getenv_native(name: *u16, buf: *u16, cap: usize) i64
```

getenv in UTF-16 units: the value is read with GetEnvironmentVariableW and
not converted, so one holding an unpaired surrogate reads as it is. below
cap it is copied with its terminator, and the full length is always returned

| Parameter | |
| :--- | :--- |
| `name` | nul-terminated variable name |
| `buf` | destination for the value |
| `cap` | capacity in units |
| **returns** | full length of the value in units, ENOENT when the variable is unset, EINVAL for a nil name, or a negative native code |

### temp_dir

```mach
pub fun temp_dir(buf: *u8, cap: usize) i64
```

resolve the directory designated for temporary files

GetTempPathW consults TMP, then TEMP, then USERPROFILE, then the windows
directory, returning the first as a path that ends with a separator. it
follows the getenv truncation contract: ret \< cap means the path was
copied and null-terminated; ret >= cap means the buffer was too small and
ret is the full path length.

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer for the path |
| `cap` | buffer capacity in bytes |
| **returns** | full length of the path, or negative errno |

### temp_dir_native

```mach
pub fun temp_dir_native(buf: *u16, cap: usize) i64
```

temp_dir in UTF-16 units, under the same truncation contract with cap in units

### environ_native

```mach
pub fun environ_native() **u16
```

captures the block once as UTF-16 entries, unconverted, and skips hidden
drive-current-directory names

| Parameter | |
| :--- | :--- |
| **returns** | nil-terminated array of nul-terminated NAME=value entries, or nil when the block cannot be read or copied |

### wait

```mach
pub fun wait(pid: i64, status: *std.system.os.shared.ProcessStatus, options: i32, rusage: *u8) std.system.os.shared.WaitResult
```

wait for a tracked child to end and reap it

| Parameter | |
| :--- | :--- |
| `pid` | a child's pid, or -1 for any tracked child |
| `status` | receives how the child ended, or nil |
| `options` | WNOHANG or 0. anything else is ENOTSUP |
| `rusage` | must be nil, anything else is ENOTSUP |
| **returns** | the reaped pid, a zero pid when WNOHANG found none ended, or the error, ECHILD when no such child is tracked |

### wait_pid

```mach
pub fun wait_pid(pid: i64, status: *std.system.os.shared.ProcessStatus, options: i32) std.system.os.shared.WaitResult
```

wait with no resource usage

### thread_block_enter

```mach
pub fun thread_block_enter(block: *std.system.os.shared.ThreadBlock) i64
```

install block as the calling thread's

| Parameter | |
| :--- | :--- |
| **returns** | 0, or the refusal of TlsAlloc or TlsSetValue |

### thread_exit_arm

```mach
pub fun thread_exit_arm(f: std.system.os.shared.ExitRoutine, arg: ptr) i64
```

run f(arg) when the calling thread ends, through a fiber-local callback

the index is allocated once, with the f of the first call as its callback, so
every call in a process passes the same routine. windows runs it as the thread
exits, and not for threads ExitProcess ends

| Parameter | |
| :--- | :--- |
| **returns** | 0 once armed, or the refusal of FlsAlloc or FlsSetValue |

### thread_block

```mach
pub fun thread_block() *std.system.os.shared.ThreadBlock
```

the calling thread's block, read from its TEB without a system call

| Parameter | |
| :--- | :--- |
| **returns** | the block, or nil on a thread nothing installed one on |

### stack_bounds

```mach
pub fun stack_bounds(low: *usize, high: *usize) bool
```

the calling thread's stack bounds, read from its TEB without a system call

StackBase is the top of the stack and DeallocationStack the base of its
reserve, which the stack commits down toward as it grows, so the bounds hold
for every thread whoever created it. the block records none

| Parameter | |
| :--- | :--- |
| **returns** | true, every thread has a TEB |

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
    f: fun(*u8), arg: *u8, state: *i64, reclaimable: *i64,
    owner: ptr, owner_size: usize, name: *u8,
    stack_reserve: usize, stack_commit: usize, native: *usize,
) i64
```

create a thread with a retained native handle

### thread_join

```mach
pub fun thread_join(native: usize, reclaimable: *i64) i64
```

wait for a thread thread_spawn made to end and close its handle

| Parameter | |
| :--- | :--- |
| `native` | the handle thread_spawn wrote |
| `reclaimable` | unused here |
| **returns** | 0, or a negative native code |

### thread_detach

```mach
pub fun thread_detach(native: usize) i64
```

close a spawned thread's handle and let it run on unjoined

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### thread_current_id

```mach
pub fun thread_current_id() i64
```

the calling thread's id

### thread_current_name

```mach
pub fun thread_current_name(name: *u8, cap: usize) i64
```

the calling thread's description, which must be ASCII

| Parameter | |
| :--- | :--- |
| `name` | destination for the nul-terminated name |
| `cap` | its capacity in bytes, terminator included |
| **returns** | the name's length, -22 when cap is 0 or too small or the name is not ASCII, or the negative HRESULT of a failed query |

### thread_wait

```mach
pub fun thread_wait(addr: *i64, expected: i64) i64
```

block until the value at addr changes from expected

wraps WaitOnAddress for 64-bit compare-and-wait. returns immediately
if *addr does not equal expected. spurious wakeups are possible.

| Parameter | |
| :--- | :--- |
| `addr` | pointer to the futex word |
| `expected` | value to compare against |
| **returns** | 0 on wake, or negative errno |

### thread_wait_until

```mach
pub fun thread_wait_until(addr: *i64, expected: i64, deadline: *std.system.os.shared.Timespec) i64
```

block until the word changes or an absolute monotonic deadline is reached

### thread_wake

```mach
pub fun thread_wake(addr: *i64) i64
```

wake one thread blocked on WaitOnAddress at addr

| Parameter | |
| :--- | :--- |
| `addr` | pointer to the futex word |
| **returns** | 0 (always succeeds) |

### io_queue_create

```mach
pub fun io_queue_create(queue: *std.system.os.shared.IoQueue) i64
```

create an io completion port for queue

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### io_queue_attach

```mach
pub fun io_queue_attach(queue: *std.system.os.shared.IoQueue, resource: usize, source: u16) i64
```

every completion for resource reports source

### io_queue_detach

```mach
pub fun io_queue_detach(queue: *std.system.os.shared.IoQueue, resource: usize) i64
```

resource leaves the completion port it is attached to, so another queue can
attach it. the resource must have no request outstanding. windows 8.1 and
later replace a handle's port this way

### io_queue_poll

```mach
pub fun io_queue_poll(queue: *std.system.os.shared.IoQueue, completions: *IoCompletion, capacity: usize, timeout_ms: i32) i64
```

context is the stable OVERLAPPED address, flags carries transferred bytes and
source comes from the completion key

### io_queue_wait

```mach
pub fun io_queue_wait(queue: *std.system.os.shared.IoQueue, timeout_ms: i32) i64
```

take one completion and discard it

| Parameter | |
| :--- | :--- |
| `timeout_ms` | the wait in milliseconds, -1 for none |
| **returns** | 1 when a completion was taken, 0 on timeout, or a negative native code |

### io_queue_wake

```mach
pub fun io_queue_wake(queue: *std.system.os.shared.IoQueue) i64
```

nil is invalid use and a closed queue is EBADF on every platform

### io_queue_restore

```mach
pub fun io_queue_restore(queue: *std.system.os.shared.IoQueue, completion: IoCompletion) i64
```

move one dequeued packet to the tail without changing its portable status

the net.async backends no longer call this: their cancel is asynchronous, and
restoring foreign packets reorders them behind later ones. its presence is
not a recommendation to drain and restore a shared queue

### io_queue_close

```mach
pub fun io_queue_close(queue: *std.system.os.shared.IoQueue) i64
```

close a queue's port. a queue already closed is 0

| Parameter | |
| :--- | :--- |
| **returns** | 0, EINVAL for nil, or a negative native code |

### watch_open

```mach
pub fun watch_open(port: *WatchPort) i64
```

open a watcher with no watches

| Parameter | |
| :--- | :--- |
| `port` | receives the watcher |
| **returns** | 0, or a negative native code |

### watch_leave

```mach
pub fun watch_leave(port: *WatchPort, queue: *std.system.os.shared.IoQueue) i64
```

take the watcher off a queue watch_attend put it on

| Parameter | |
| :--- | :--- |
| **returns** | 0, also when it was not attending, or a negative native code |

### watch_close

```mach
pub fun watch_close(port: *WatchPort) i64
```

close a watcher, ending every watch added to it and leaving the queue it
attends. a watcher already closed is 0

| Parameter | |
| :--- | :--- |
| **returns** | 0, EINVAL for nil, or a negative native code |

### watch_waitable

```mach
pub fun watch_waitable(port: *WatchPort) std.system.os.shared.Waitable
```

what a wait can watch beside others: signalled once a notice can be read

### watch_attend

```mach
pub fun watch_attend(port: *WatchPort, queue: *std.system.os.shared.IoQueue, context: u64) i64
```

have queue's wait return once the watcher has a notice to read: a wait
completion packet (windows 8 and later) makes the watcher's event a
completion on the queue's port. the queue reports it once: a call for a
watcher already attending arms it again, and reports at once when a notice
is waiting

| Parameter | |
| :--- | :--- |
| `context` | the nonzero context the queue's event carries, as its overlapped pointer |
| **returns** | 0, or a negative native code |

### watch_add_native

```mach
pub fun watch_add_native(port: *WatchPort, slot: *WatchSlot, dirfd: i32, path: *u16, kind: u32) i64
```

watch what a native name names against dirfd, as kind says. a file need not
exist, its directory must

| Parameter | |
| :--- | :--- |
| `slot` | receives the watch, and stays where it is until watch_drop |
| `kind` | WATCH_ENTRIES for a directory's names, WATCH_FILE for a file by its path |
| **returns** | 0, or a negative native code, which leaves the slot not added |

### watch_add

```mach
pub fun watch_add(port: *WatchPort, slot: *WatchSlot, dirfd: i32, path: *u8, kind: u32) i64
```

watch_add_native for a UTF-8 path, converted once

### watch_drop

```mach
pub fun watch_drop(port: *WatchPort, slot: *WatchSlot) i64
```

end a watch, whose slot its caller may then release. notices already read
for it are the caller's to discard

| Parameter | |
| :--- | :--- |
| **returns** | 0, or EINVAL for a slot not added to port |

### watch_read

```mach
pub fun watch_read(port: *WatchPort, out: *std.system.os.shared.WatchNotice, capacity: usize) i64
```

read the notices waiting, without waiting for one

| Parameter | |
| :--- | :--- |
| `out` | receives the notices |
| `capacity` | the notices out holds, at least one |
| **returns** | the notices written, 0 when none is waiting, or a negative native code |

### io_queue_cancel

```mach
pub fun io_queue_cancel(resource: usize, overlapped: ptr) i64
```

cancel one outstanding request on resource. a request already finished is 0

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### running_under_wine

```mach
pub fun running_under_wine() bool
```

detect whether the process is running under the wine
windows compatibility layer rather than on genuine windows.

probes ntdll for the wine-only `wine_get_version` export, the canonical
wine marker; it is absent on real windows. ntdll is always mapped into a
win32 process, so GetModuleHandleA resolves it without a load.

| Parameter | |
| :--- | :--- |
| **returns** | true under wine, false on genuine windows |

### sock_send

```mach
pub fun sock_send(fd: usize, buf: *u8, len: usize) i64
```

send up to len bytes on a connected socket

| Parameter | |
| :--- | :--- |
| **returns** | bytes sent, or a negative native code |

### sock_recv

```mach
pub fun sock_recv(fd: usize, buf: *u8, len: usize) i64
```

receive up to len bytes from a connected socket

| Parameter | |
| :--- | :--- |
| **returns** | bytes received, zero at an orderly shutdown, or a negative native code |

### sock_close

```mach
pub fun sock_close(fd: usize) i64
```

close a socket

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### sock_async_accept

```mach
pub fun sock_async_accept(listener: usize, accepted: usize, address: *u8, address_capacity: usize, bytes: *u32, overlapped: ptr) i64
```

start an overlapped AcceptEx on listener into accepted

| Parameter | |
| :--- | :--- |
| `address` | receives both addresses, at least 288 bytes |
| `address_capacity` | its size |
| `bytes` | receives the bytes received |
| `overlapped` | the request's OVERLAPPED |
| **returns** | 0 when started or done, or a negative native code |

### sock_async_connect

```mach
pub fun sock_async_connect(resource: usize, address: *u8, address_length: usize, bytes: *u32, overlapped: ptr) i64
```

start an overlapped ConnectEx to address on a bound socket

| Parameter | |
| :--- | :--- |
| **returns** | 0 when started or done, or a negative native code |

### sock_async_receive

```mach
pub fun sock_async_receive(resource: usize, buffers: ptr, count: usize, flags: *u32, overlapped: ptr) i64
```

start an overlapped WSARecv into count WSABUFs

| Parameter | |
| :--- | :--- |
| **returns** | 0 when started or done, or a negative native code |

### sock_async_send

```mach
pub fun sock_async_send(resource: usize, buffers: ptr, count: usize, flags: u32, overlapped: ptr) i64
```

start an overlapped WSASend from count WSABUFs

| Parameter | |
| :--- | :--- |
| **returns** | 0 when started or done, or a negative native code |

### sock_pending_bytes

```mach
pub fun sock_pending_bytes(resource: usize, out: *usize) i64
```

the bytes queued for reading on a socket. for a datagram socket a nonzero
count means a datagram is waiting, so a receive would not pend

| Parameter | |
| :--- | :--- |
| `resource` | the socket |
| `out` | receives the queued byte count |
| **returns** | 0, or a negative native code |

### sock_async_receive_message

```mach
pub fun sock_async_receive_message(resource: usize, message: ptr, overlapped: ptr) i64
```

start an overlapped WSARecvMsg into a WSAMSG

| Parameter | |
| :--- | :--- |
| **returns** | 0 when started or done, or a negative native code |

### sock_receive_message_ready

```mach
pub fun sock_receive_message_ready(resource: usize, message: ptr, bytes: *u32) i64
```

receive one message now, without an overlapped operation. the caller has
checked that a datagram is queued (sock_pending_bytes), so the call does not
wait

| Parameter | |
| :--- | :--- |
| `resource` | the socket |
| `message` | the WSAMSG to fill |
| `bytes` | receives the byte count |
| **returns** | 0, or a negative native code (EMSGSIZE for a truncated datagram) |

### sock_async_send_message

```mach
pub fun sock_async_send_message(resource: usize, message: ptr, flags: u32, overlapped: ptr) i64
```

start an overlapped WSASendMsg from a WSAMSG

| Parameter | |
| :--- | :--- |
| **returns** | 0 when started or done, or a negative native code |

### sock_async_result

```mach
pub fun sock_async_result(resource: usize, overlapped: ptr, bytes: *u32, flags: *u32, wait: bool) i64
```

the outcome of an overlapped socket request

| Parameter | |
| :--- | :--- |
| `bytes` | receives the bytes transferred |
| `flags` | receives the request's flags |
| `wait` | true to block until the request finishes |
| **returns** | 0, or a negative native code |

### sock_accept_context

```mach
pub fun sock_accept_context(accepted: usize, listener: usize) i64
```

give a socket AcceptEx accepted its listener's context

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### sock_connect_context

```mach
pub fun sock_connect_context(resource: usize) i64
```

update a socket ConnectEx connected to its connected context

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### sock_create

```mach
pub fun sock_create(domain: i32, typ: i32, protocol: i32, out: *usize) i64
```

sock_create_flags for a blocking, non-inheritable socket

### sock_create_flags

```mach
pub fun sock_create_flags(domain: i32, typ: i32, protocol: i32, nonblocking: bool, non_inheritable: bool, out: *usize) i64
```

create an overlapped socket

| Parameter | |
| :--- | :--- |
| `out` | the socket on success, INVALID_SOCKET otherwise |
| **returns** | 0, EIO when winsock cannot start, or a negative native code |

### sock_bind

```mach
pub fun sock_bind(fd: usize, addr: *u8, addrlen: usize) i64
```

bind a socket to an address

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### sock_listen

```mach
pub fun sock_listen(fd: usize, backlog: i32) i64
```

mark a bound socket as listening

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### sock_accept

```mach
pub fun sock_accept(fd: usize, addr: *u8, addrlen: *u32, out: *usize) i64
```

sock_accept_flags for a blocking, non-inheritable socket

### sock_accept_flags

```mach
pub fun sock_accept_flags(fd: usize, addr: *u8, addrlen: *u32, nonblocking: bool, non_inheritable: bool, out: *usize) i64
```

accept a connection on a listening socket

| Parameter | |
| :--- | :--- |
| `addr` | receives the peer's address, or nil |
| `addrlen` | its capacity in, its length out |
| `out` | the accepted socket on success, INVALID_SOCKET otherwise |
| **returns** | 0, or a negative native code |

### sock_connect

```mach
pub fun sock_connect(fd: usize, addr: *u8, addrlen: usize) i64
```

connect a socket to an address

| Parameter | |
| :--- | :--- |
| **returns** | 0, or a negative native code |

### sock_sendto

```mach
pub fun sock_sendto(fd: usize, buf: *u8, len: usize, flags: i32, addr: *u8, addrlen: usize) i64
```

send a datagram to an address

| Parameter | |
| :--- | :--- |
| **returns** | bytes sent, or a negative native code |

### sock_recvfrom

```mach
pub fun sock_recvfrom(fd: usize, buf: *u8, len: usize, flags: i32, addr: *u8, addrlen: *u32) i64
```

receive a datagram and its sender's address

| Parameter | |
| :--- | :--- |
| `addrlen` | the address capacity in, its length out |
| **returns** | bytes received, or a negative native code |

### sock_shutdown

```mach
pub fun sock_shutdown(fd: usize, how: i32) i64
```

shut down one or both directions of a socket

| Parameter | |
| :--- | :--- |
| `how` | SHUT_RD, SHUT_WR or SHUT_RDWR |
| **returns** | 0, or a negative native code |

### sock_setopt

```mach
pub fun sock_setopt(fd: usize, level: i32, opt: i32, value: *u8, vallen: usize) i64
```

set a socket option

| Parameter | |
| :--- | :--- |
| **returns** | 0, ENOTSUP for SO_UNSUPPORTED, or a negative native code |

### sock_getopt

```mach
pub fun sock_getopt(fd: usize, level: i32, opt: i32, value: *u8, vallen: *u32) i64
```

read a socket option

| Parameter | |
| :--- | :--- |
| `vallen` | the value capacity in, its length out |
| **returns** | 0, ENOTSUP for SO_UNSUPPORTED, or a negative native code |

### sock_local_addr

```mach
pub fun sock_local_addr(fd: usize, addr: *u8, addrlen: *u32) i64
```

the address a socket is bound to

| Parameter | |
| :--- | :--- |
| `addrlen` | the address capacity in, its length out |
| **returns** | 0, or a negative native code |

### sock_remote_addr

```mach
pub fun sock_remote_addr(fd: usize, addr: *u8, addrlen: *u32) i64
```

the address of a socket's peer

| Parameter | |
| :--- | :--- |
| `addrlen` | the address capacity in, its length out |
| **returns** | 0, or a negative native code |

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
| **returns** | 0 once connected, CONNECT_PENDING while in flight, or the negated errno winsock's failure maps to |

### sock_connect_poll

```mach
pub fun sock_connect_poll(fd: usize) i64
```

ask whether a connect sock_connect_begin started has settled, without waiting

SO_CONNECT_TIME reads 0xffffffff until the socket is connected, which is
winsock's own answer: getpeername is not, since a socket can name its peer
before the connect completes

| Parameter | |
| :--- | :--- |
| `fd` | the socket sock_connect_begin returned CONNECT_PENDING for |
| **returns** | 0 once connected, CONNECT_PENDING while in flight, or the connect's failure |

### sock_inheritable

```mach
pub fun sock_inheritable(fd: usize, out: *bool) i64
```

whether child processes inherit a socket

| Parameter | |
| :--- | :--- |
| `out` | receives the answer |
| **returns** | 0, EINVAL for a nil out, or EIO when the handle cannot be read |

### sock_set_rcvtimeo

```mach
pub fun sock_set_rcvtimeo(fd: usize, ms: u64) i64
```

set the receive timeout on a socket

winsock takes SO_RCVTIMEO as a DWORD of milliseconds, not a timeval. ms == 0
clears the timeout, restoring indefinite blocking. once set, a recv with no
data pending fails with WSAETIMEDOUT (mapped to ETIMEDOUT) after the interval.

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `ms` | timeout in milliseconds, or 0 for no timeout |
| **returns** | 0 on success, or negative errno |

### random_fill

```mach
pub fun random_fill(buf: *u8, len: usize) i64
```

fill a buffer with cryptographic random bytes via BCryptGenRandom

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `len` | number of bytes to fill |
| **returns** | 0 on success, or negative errno |

### clock_gettime

```mach
pub fun clock_gettime(clock_id: i32, ts: *timespec) i64
```

read a clock. CLOCK_MONOTONIC reads the performance counter and any other id
the system wall clock

| Parameter | |
| :--- | :--- |
| `ts` | filled on success |
| **returns** | 0, or EIO when the performance counter has no frequency |

### error_message

```mach
pub fun error_message(code: i64) str
```

the text for a negated errno code, "unknown error" for one with none

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](../shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `NativeEntry` | `rec` | [`std.system.os.shared.NativeEntry`](../shared.md#nativeentry) | a directory entry in native units, borrowed until the next cursor operation like a DirectoryEntry |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](../shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](../shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](../shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](../shared.md#memorylimit) | the locked-memory limit in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](../shared.md#constants) | a limit with no bound |
| `ProcessWaitError` | `rec` | [`std.system.os.shared.ProcessWaitError`](../shared.md#processwaiterror) | why a process wait or the release of a child's handle failed |
| `WaitResult` | `rec` | [`std.system.os.shared.WaitResult`](../shared.md#waitresult) | pid is positive for an observation, zero for no event or an error |
| `PROCESS_EXITED` | `val` | [`std.system.os.shared.PROCESS_EXITED`](../shared.md#constants) | a process state observation, with a full native windows exit code |
| `PROCESS_SIGNALED` | `val` | [`std.system.os.shared.PROCESS_SIGNALED`](../shared.md#constants) |  |
| `PROCESS_STOPPED` | `val` | [`std.system.os.shared.PROCESS_STOPPED`](../shared.md#constants) |  |
| `PROCESS_CONTINUED` | `val` | [`std.system.os.shared.PROCESS_CONTINUED`](../shared.md#constants) |  |
| `PROCESS_OP_WAIT` | `val` | [`std.system.os.shared.PROCESS_OP_WAIT`](../shared.md#constants) |  |
| `PROCESS_OP_STATUS` | `val` | [`std.system.os.shared.PROCESS_OP_STATUS`](../shared.md#constants) |  |
| `PROCESS_OP_CLOSE` | `val` | [`std.system.os.shared.PROCESS_OP_CLOSE`](../shared.md#constants) |  |
| `PROCESS_OP_SPAWN` | `val` | [`std.system.os.shared.PROCESS_OP_SPAWN`](../shared.md#constants) |  |
| `PROCESS_OP_READ` | `val` | [`std.system.os.shared.PROCESS_OP_READ`](../shared.md#constants) |  |
| `PROCESS_OP_PIPE` | `val` | [`std.system.os.shared.PROCESS_OP_PIPE`](../shared.md#constants) |  |
| `PROCESS_OP_TERMINATE` | `val` | [`std.system.os.shared.PROCESS_OP_TERMINATE`](../shared.md#constants) |  |

