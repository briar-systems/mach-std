[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [linux](README.md) / **shared**

# std.system.os.linux.shared

code shared across all linux ISA implementations

contains types, constants, syscall wrappers, and all OS primitives that
are identical across linux architectures. the module of each architecture
provides thread creation and the thread pointer's block.

Source: [`src/system/os/linux/shared.mach`](../../../../../src/system/os/linux/shared.mach)

Uses types from [`std.system.cpu.extension.table`](../../cpu/extension/table.md), [`std.system.cpu.features`](../../cpu/features.md), [`std.system.file_identity`](../../file_identity.md), [`std.system.os.shared`](../shared.md).

| Type | | |
| :--- | :--- | :--- |
| [`Winsize`](#winsize) | `rec` | kernel struct winsize (8 bytes) |
| [`PollFd`](#pollfd) | `rec` | kernel struct pollfd (8 bytes) |
| [`stat_t`](#stat_t) | `rec` | stat_t: file metadata, filled from statx on every architecture |
| [`timespec`](#timespec) | `rec` | time specification with seconds and nanoseconds |
| [`DirectoryCursor`](#directorycursor) | `rec` | an open enumeration of one directory descriptor's entries |
| [`TlsLayout`](#tlslayout) | `rec` | where an architecture's psABI puts the thread-local block against the thread pointer, as the linker lays out local-exec offsets |
| [`SignalAction`](#signalaction) | `rec` | one signal's whole disposition, in the kernel's layout |
| [`WatchSlot`](#watchslot) | `rec` | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| [`WatchPort`](#watchport) | `rec` | a watcher: one inotify instance and the slots watching through it, held by its caller at a fixed address from watch_open to watch_close |
| [`MessageHeader`](#messageheader) | `rec` | one message of a batch, the native msghdr |
| [`Message`](#message) | `rec` | a message and what became of it, the native mmsghdr |

| Functions | |
| :--- | :--- |
| [`syscall0`](#syscall0) | execute a syscall with no arguments |
| [`syscall1`](#syscall1) | execute a syscall with 1 argument |
| [`syscall2`](#syscall2) | execute a syscall with 2 arguments |
| [`syscall3`](#syscall3) | execute a syscall with 3 arguments |
| [`syscall4`](#syscall4) | execute a syscall with 4 arguments |
| [`syscall5`](#syscall5) | execute a syscall with 5 arguments |
| [`syscall6`](#syscall6) | execute a syscall with 6 arguments |
| [`allocate`](#allocate) | allocate anonymous read-write memory via mmap |
| [`deallocate`](#deallocate) | free memory via munmap |
| [`grow`](#grow) | grow a mapping without a copy, in place or moved to a start aligned to align |
| [`reserve`](#reserve) | reserve address space with no access and no commit charge, for commit to make usable a piece at a time |
| [`commit`](#commit) | make reserved pages readable and writable via mprotect, charged on commit |
| [`map_guarded`](#map_guarded) | map storage for secret-welded data: span dump-excluded bytes between two inaccessible guard pages, page aligned and zero-filled |
| [`map_secret`](#map_secret) | map_guarded with the span locked in memory |
| [`thread_stack_allocate`](#thread_stack_allocate) | allocate a thread stack mapping with a guard below it |
| [`thread_stack_size`](#thread_stack_size) | the whole mapping thread_stack_allocate makes for reserve, guard included |
| [`thread_block_reserve`](#thread_block_reserve) | the bytes a spawned thread's block takes from the top of its stack, a multiple of 16 so the handoff words below it keep their alignment |
| [`thread_block_prepare`](#thread_block_prepare) | fill a thread block before it is installed, with no stack bounds yet |
| [`thread_block_bound`](#thread_block_bound) | record the stack a spawned thread runs on in its block |
| [`capture_tls`](#capture_tls) | read the executable's thread-local template from its program headers |
| [`thread_area_size`](#thread_area_size) | the bytes a thread's area takes: its block, its thread-local block, the control block and the slack that aligns the thread pointer, a multiple of 16 |
| [`thread_area_build`](#thread_area_build) | lay out a thread's area in zeroed memory and fill its thread-local block |
| [`thread_pointer_of`](#thread_pointer_of) | the thread pointer that installs a block |
| [`thread_block_at`](#thread_block_at) | the block a thread pointer installs |
| [`thread_tls_of`](#thread_tls_of) | the start of the thread-local block a thread pointer reaches |
| [`main_thread_block`](#main_thread_block) | the main thread's block: one in an area of its own when the executable has thread-locals, else the static fallback |
| [`thread_tls_present`](#thread_tls_present) | whether the executable has thread-locals, as its template was read at entry |
| [`thread_tls_wipe`](#thread_tls_wipe) | wipe the calling thread's thread-local block before the thread ends |
| [`thread_set_name`](#thread_set_name) | set the current thread's native diagnostic name |
| [`thread_current_id`](#thread_current_id) | the calling thread's kernel thread id |
| [`thread_current_name`](#thread_current_name) | read the calling thread's native diagnostic name |
| [`reallocate`](#reallocate) | resize a memory region via mremap |
| [`heap_region_base`](#heap_region_base) | query the current program break via brk(0) |
| [`heap_region_extend`](#heap_region_extend) | set the program break to addr via brk |
| [`protect`](#protect) | change protection on a memory region via mprotect |
| [`lock`](#lock) | lock a memory region into physical RAM via mlock |
| [`unlock`](#unlock) | unlock a previously locked memory region via munlock |
| [`advise`](#advise) | advise the kernel on expected access patterns via madvise |
| [`allocate_huge`](#allocate_huge) | allocate memory backed by huge pages via mmap |
| [`numa_node_count`](#numa_node_count) | return the number of NUMA nodes via get_mempolicy |
| [`numa_current_node`](#numa_current_node) | return the NUMA node of the current CPU via getcpu |
| [`numa_allocate`](#numa_allocate) | allocate memory pinned to a specific NUMA node |
| [`numa_move`](#numa_move) | move a memory region to a different NUMA node via mbind |
| [`map_file`](#map_file) | map a file descriptor into memory via mmap |
| [`sync_file`](#sync_file) | flush a memory-mapped region to its backing file via msync |
| [`has_numa`](#has_numa) | check if the kernel supports NUMA memory policy |
| [`has_huge_pages`](#has_huge_pages) | check if the kernel supports huge page allocation |
| [`read`](#read) | read bytes from a file descriptor |
| [`write`](#write) | write bytes to a file descriptor |
| [`write_vector`](#write_vector) | write several buffers to a file descriptor in order, in one call |
| [`read_at`](#read_at) | positioned file access does not mutate the descriptor offset |
| [`write_at`](#write_at) | write bytes at a file offset without moving the descriptor offset |
| [`open`](#open) | openat: open a file relative to a directory file descriptor |
| [`close`](#close) | close a file descriptor |
| [`sync_fd`](#sync_fd) | flush an open file's data and metadata to its backing storage |
| [`set_mode`](#set_mode) | set permission bits through a held descriptor |
| [`set_mode_at`](#set_mode_at) | no following fallback is permitted when the flags-aware syscall is unavailable |
| [`stat`](#stat) | get file status by file descriptor |
| [`publication_capabilities`](#publication_capabilities) | the cooperative publication capabilities of the filesystem fd lives on |
| [`file_identity`](#file_identity) | observational ids do not retain an object after this call |
| [`stat_identity`](#stat_identity) | the metadata and the identity of the object a descriptor holds |
| [`retain_identity_at`](#retain_identity_at) | o_path pins the entry without acquiring content-read permission |
| [`identity_at`](#identity_at) | the identity of the entry path names, without following a final symlink |
| [`stat_path`](#stat_path) | get file status relative to a directory fd |
| [`stat_mode`](#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| [`stat_birth`](#stat_birth) | the birth time of a stat record, when the filesystem recorded one |
| [`unlink`](#unlink) | unlinkat: remove a file or directory relative to a directory fd |
| [`unlink_force`](#unlink_force) | unlink, for a rooted entry whose attributes may protect it: no attribute protects an entry here, so it is unlink with the working directory refused |
| [`rename`](#rename) | renameat: rename a file relative to directory fds |
| [`lock_fd`](#lock_fd) | flock: take or release an advisory whole-file lock on an open descriptor |
| [`ioctl`](#ioctl) | control a device |
| [`symlink`](#symlink) | create a symbolic link at linkpath pointing to target |
| [`read_link`](#read_link) | read the target a symbolic link holds, as it was stored and not resolved |
| [`make_dir`](#make_dir) | mkdirat: create a directory relative to a directory fd |
| [`directory_init`](#directory_init) | start enumerating a directory from its first entry, whatever the descriptor's position, so entries made since it was opened are listed too |
| [`directory_next`](#directory_next) | read the next entry of a directory |
| [`directory_refused_native`](#directory_refused_native) | the name the last directory_next refused, of which this system has none, since its names are bytes |
| [`directory_dnit`](#directory_dnit) | consumes the owner, including when native release reports failure |
| [`access`](#access) | faccessat: check file accessibility relative to a directory fd |
| [`seek`](#seek) | lseek: reposition read/write offset of a file descriptor |
| [`environ`](#environ) | pointer to the environment captured by the runtime at program start (null-terminated array of "NAME=value" strings) |
| [`page_size`](#page_size) | return the system page size |
| [`map_alignment`](#map_alignment) | the alignment map_file requires of an offset, the page size |
| [`auxv_of`](#auxv_of) | the auxiliary vector, which the kernel places immediately past the NULL terminator of the null-terminated pointer array `envp` addresses |
| [`capture_envp`](#capture_envp) | publish the program's envp and the auxiliary vector past it, once at entry |
| [`capture_pagesz`](#capture_pagesz) | publish the auxv page size into `_pagesz` |
| [`capture_thread_pointer`](#capture_thread_pointer) | record, once at entry after capture_pagesz, whether std owns the thread pointer, which it does where no loader started the process |
| [`thread_pointer_owned`](#thread_pointer_owned) | whether the block a thread reads through its thread pointer is std's |
| [`stack_bounds_of`](#stack_bounds_of) | the calling thread's stack bounds, from its block or the main thread's record |
| [`loader_started`](#loader_started) | whether a program interpreter ran before the entry point |
| [`loader_present`](#loader_present) | whether a program interpreter started this process |
| [`terminate`](#terminate) | exit the process with the given code |
| [`abort`](#abort) | abort the process immediately with exit code 255 |
| [`fork`](#fork) | create a new child process |
| [`vfork`](#vfork) | create child process sharing memory with parent |
| [`exec`](#exec) | execve: replace the current process image with a new program |
| [`wait`](#wait) | failures and no-event results leave the caller's status unchanged |
| [`wait_pid`](#wait_pid) | wait for a child state, as wait does with no resource usage |
| [`terminate_child`](#terminate_child) | forcefully stop a spawned child without reaping it |
| [`setpgid`](#setpgid) | setpgid: set (or join) the process group ID of a process |
| [`getpgid`](#getpgid) | getpgid: read the process group ID of a process |
| [`getsid`](#getsid) | getsid: read the session ID of a process |
| [`terminal_reclaim`](#terminal_reclaim) | take the terminal back from a group spawn_redirected_in_foreground gave it to, whether or not anything is left of the group |
| [`terminate_group`](#terminate_group) | signal every process in a group without reaping any of them |
| [`kill_group`](#kill_group) | forcefully stop every process in a group without reaping any of them |
| [`release_group`](#release_group) | let the processes of a group outlive the child that leads it |
| [`probe_group`](#probe_group) | whether any process is left in a group, without signalling it |
| [`process_watch`](#process_watch) | make the end of the child `pid` a readiness event on `queue`, so the queue's wait returns once the child ends |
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
| [`running_under_user_emulation`](#running_under_user_emulation) | detect a user-mode emulator such as qemu-user |
| [`getpid`](#getpid) | return the current process ID |
| [`open_file_limit`](#open_file_limit) | read this process's open-file limit |
| [`set_open_file_limit`](#set_open_file_limit) | set this process's open-file limit |
| [`locked_memory_limit`](#locked_memory_limit) | read this process's locked-memory limit in bytes |
| [`address_space_limit`](#address_space_limit) | read this process's address space limit in bytes |
| [`pipe`](#pipe) | create a unidirectional pipe, both ends close-on-exec (see set_inheritable) unless an end takes a standard stream's number (see keep_stream) |
| [`set_inheritable`](#set_inheritable) | choose whether a descriptor stays open across exec |
| [`signal_install`](#signal_install) | set the process's disposition of a signal |
| [`signal_restore`](#signal_restore) | put back a disposition signal_install returned |
| [`signal_ignored`](#signal_ignored) | whether the process ignores a signal, as one a parent started ignoring it does |
| [`console_watch`](#console_watch) | linux has no console events |
| [`console_unwatch`](#console_unwatch) | linux has no console events |
| [`ignore_sigpipe`](#ignore_sigpipe) | ignore SIGPIPE for this process |
| [`sleep`](#sleep) | suspend execution for the given number of nanoseconds |
| [`cpu_features`](#cpu_features) | the running processor's instruction-set extensions |
| [`cpu_extensions`](#cpu_extensions) | whether the processor has each extension std can ask about |
| [`cpu_dit`](#cpu_dit) | whether the processor and kernel provide the data-independent-timing mode |
| [`cpu_count`](#cpu_count) | the number of CPUs available to this process |
| [`thread_affinity`](#thread_affinity) | read the calling thread's CPU affinity |
| [`set_thread_affinity`](#set_thread_affinity) | pin the calling thread to the CPUs set in words |
| [`thread_priority`](#thread_priority) | the calling thread's priority level |
| [`set_thread_priority`](#set_thread_priority) | move the calling thread to a priority level by its nice |
| [`getcwd`](#getcwd) | get the current working directory |
| [`executable_path`](#executable_path) | get the absolute path of the running executable |
| [`getenv`](#getenv) | look up an environment variable by name |
| [`temp_dir`](#temp_dir) | the directory designated for temporary files: $TMPDIR, else "/tmp" |
| [`environment_name_compare`](#environment_name_compare) | compare complete variable names, byte by byte |
| [`environment_name_compare_native`](#environment_name_compare_native) | environment_name_compare for names given by length, a name's bytes being its native units |
| [`known_folder`](#known_folder) | this host registers no folders by id, so naming one always fails |
| [`spawn_command_line`](#spawn_command_line) | a program takes an argument array here and no command line, so this always fails |
| [`spawn_command_line_with`](#spawn_command_line_with) | a program takes an argument array here and no command line, so this always fails |
| [`thread_wait`](#thread_wait) | block until the value at addr changes from expected |
| [`thread_wait_until`](#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| [`thread_wake`](#thread_wake) | wake one thread blocked on a futex wait at addr |
| [`thread_wake_all`](#thread_wake_all) | wake every thread blocked on a futex wait at addr |
| [`io_queue_create`](#io_queue_create) | open a completion queue: an epoll instance with a wake eventfd watched under context 0 |
| [`io_queue_watch`](#io_queue_watch) | registers a resource that has no registration on the queue yet, for one readiness event |
| [`io_queue_rearm`](#io_queue_rearm) | arms again a registration the caller made with io_queue_watch |
| [`duplicate_to`](#duplicate_to) | makes the descriptor to name what from names, closing whatever to named before, in one step |
| [`io_queue_unwatch`](#io_queue_unwatch) | remove a resource's registration from the queue |
| [`io_queue_poll`](#io_queue_poll) | collect ready completions, waiting up to timeout_ms |
| [`io_queue_wait`](#io_queue_wait) | wait for one completion and discard it |
| [`io_queue_wake`](#io_queue_wake) | wake a thread waiting on the queue |
| [`io_queue_close`](#io_queue_close) | close a queue's descriptors and mark it closed |
| [`watch_open`](#watch_open) | open a watcher with no watches |
| [`watch_close`](#watch_close) | close a watcher, ending every watch added to it |
| [`watch_waitable`](#watch_waitable) | what a wait can watch beside others: readable once a notice can be read |
| [`watch_attend`](#watch_attend) | have queue's wait return once the watcher has a notice to read |
| [`watch_leave`](#watch_leave) | take the watcher off a queue watch_attend put it on |
| [`watch_add`](#watch_add) | watch what path names against dirfd, as kind says |
| [`watch_drop`](#watch_drop) | end a watch, whose slot its caller may then release |
| [`watch_read`](#watch_read) | read the notices waiting, without waiting for one |
| [`sock_send`](#sock_send) | send data on a connected socket, without SIGPIPE |
| [`sock_recv`](#sock_recv) | receive data from a connected socket |
| [`sock_peek_readable`](#sock_peek_readable) | peek at a stream socket without consuming or blocking |
| [`sock_send_file`](#sock_send_file) | send part of a file on a connected socket, without SIGPIPE and without reading or moving the file's own offset |
| [`sock_write_vector`](#sock_write_vector) | write several buffers to a socket in one call, without SIGPIPE |
| [`sock_send_message`](#sock_send_message) | send buffers with an optional address and control records, without SIGPIPE |
| [`sock_receive_message`](#sock_receive_message) | receive into buffers along with the sender's address and control records |
| [`sock_send_messages`](#sock_send_messages) | send messages in order with one call, without SIGPIPE |
| [`sock_receive_messages`](#sock_receive_messages) | receive messages with one call, as many as are queued on a nonblocking socket |
| [`sock_recv_close_rights`](#sock_recv_close_rights) | receives bytes and closes every descriptor the kernel installed for them |
| [`local_stream_recv`](#local_stream_recv) | byte reception for local streams: rights a peer attaches are observed and closed |
| [`local_stream_send_rights`](#local_stream_send_rights) | send bytes together with borrowed descriptor rights over a local stream |
| [`sock_recv_rights`](#sock_recv_rights) | receive bytes and SCM_RIGHTS descriptors into caller storage with MSG_CMSG_CLOEXEC |
| [`local_stream_recv_rights`](#local_stream_recv_rights) | receive bytes and SCM_RIGHTS descriptors on a local stream with bounded control storage |
| [`sock_set_nonblocking`](#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| [`sock_connect_begin`](#sock_connect_begin) | start a connect on a nonblocking socket |
| [`sock_connect_poll`](#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| [`sock_close`](#sock_close) | close a socket file descriptor |
| [`sock_create`](#sock_create) | create a socket file descriptor |
| [`sock_create_flags`](#sock_create_flags) | create a socket file descriptor with its blocking and inheritance chosen |
| [`sock_bind`](#sock_bind) | bind a socket to an address |
| [`sock_listen`](#sock_listen) | mark a socket as a passive listener |
| [`sock_accept`](#sock_accept) | accept a connection on a listening socket |
| [`sock_accept_flags`](#sock_accept_flags) | accept a connection with the accepted socket's blocking and inheritance chosen |
| [`sock_connect`](#sock_connect) | connect a socket to a remote address |
| [`sock_sendto`](#sock_sendto) | send data to a specific address, without SIGPIPE |
| [`sock_recvfrom`](#sock_recvfrom) | receive data and source address |
| [`sock_shutdown`](#sock_shutdown) | shut down part or all of a socket connection |
| [`sock_setopt`](#sock_setopt) | set a socket option |
| [`sock_getopt`](#sock_getopt) | read a socket option |
| [`sock_unacknowledged`](#sock_unacknowledged) | how many of the bytes a TCP socket has taken its peer has yet to acknowledge, whether they have been sent or not |
| [`sock_local_addr`](#sock_local_addr) | the address a socket is bound to |
| [`sock_remote_addr`](#sock_remote_addr) | the address of a connected socket's peer |
| [`sock_inheritable`](#sock_inheritable) | whether a socket stays open across exec |
| [`sock_set_rcvtimeo`](#sock_set_rcvtimeo) | set the receive timeout on a socket |
| [`sock_wait_readable`](#sock_wait_readable) | wait until a receive on a socket would not block, or the time passes |
| [`random_fill`](#random_fill) | fill a buffer with cryptographic random bytes via getrandom |
| [`clock_gettime`](#clock_gettime) | get time from a clock source |
| [`capture_clock`](#capture_clock) | find the kernel's clock_gettime, once at entry after capture_envp |
| [`error_message`](#error_message) | return a human-readable message for a negated errno code |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `SYS_FCNTL` | `usize` | `72` where `$mach.build.arch == $mach.arch.x86_64`; `25` where `$mach.build.arch == $mach.arch.aarch64 \|\| $mach.build.arch == $mach.arch.riscv64 \|\| $mach.build.arch == $mach.arch.riscv32` | syscall numbers are architecture-specific: x86_64 has its own table, while aarch64, riscv64 and riscv32 share the asm-generic/unistd one, with the few numbers they differ in gated below it |
| `SYS_WAITID` | `usize` | `247` where `$mach.build.arch == $mach.arch.x86_64`; `95` where `$mach.build.arch == $mach.arch.aarch64 \|\| $mach.build.arch == $mach.arch.riscv64 \|\| $mach.build.arch == $mach.arch.riscv32` | syscall numbers are architecture-specific: x86_64 has its own table, while aarch64, riscv64 and riscv32 share the asm-generic/unistd one, with the few numbers they differ in gated below it |
| `SYS_FUTEX` | `usize` | `202` where `$mach.build.arch == $mach.arch.x86_64`; `422` where `$mach.build.arch == $mach.arch.aarch64 \|\| $mach.build.arch == $mach.arch.riscv64 \|\| $mach.build.arch == $mach.arch.riscv32` and `$mach.build.arch == $mach.arch.riscv32`; `98` where `$mach.build.arch == $mach.arch.aarch64 \|\| $mach.build.arch == $mach.arch.riscv64 \|\| $mach.build.arch == $mach.arch.riscv32` | syscall numbers are architecture-specific: x86_64 has its own table, while aarch64, riscv64 and riscv32 share the asm-generic/unistd one, with the few numbers they differ in gated below it |
| `FUTEX_WAIT` | `usize` | `0` | constants identical across linux architectures (asm-generic matches x86_64 for these), declared once at module scope |
| `FUTEX_WAKE` | `usize` | `1` |  |
| `FUTEX_WAIT_BITSET` | `usize` | `9` |  |
| `FUTEX_BITSET_MATCH_ANY` | `usize` | `0xffffffff` |  |
| `CLONE_VM` | `usize` | `0x00000100` |  |
| `CLONE_FS` | `usize` | `0x00000200` |  |
| `CLONE_FILES` | `usize` | `0x00000400` |  |
| `CLONE_SIGHAND` | `usize` | `0x00000800` |  |
| `CLONE_THREAD` | `usize` | `0x00010000` |  |
| `CLONE_SYSVSEM` | `usize` | `0x00040000` |  |
| `CLONE_SETTLS` | `usize` | `0x00080000` |  |
| `SYS_PPOLL` | `usize` | `271` where `$mach.build.arch == $mach.arch.x86_64`; `414` where `$mach.build.arch == $mach.arch.riscv32`; `73` otherwise | the ppoll syscall number differs between x86_64, riscv32 (time64), and generic arches |
| `TIOCGWINSZ` | `usize` | `0x5413` |  |
| `TIOCSWINSZ` | `usize` | `0x5414` |  |
| `POLLIN` | `i16` | `0x0001` |  |
| `POLLOUT` | `i16` | `0x0004` |  |
| `POLLERR` | `i16` | `0x0008` |  |
| `POLLHUP` | `i16` | `0x0010` |  |
| `POLLNVAL` | `i16` | `0x0020` |  |
| `PROT_READ` | `i32` | `1` | the read-only protection, exported for the static-PIE RELRO re-protection in std.runtime.linux.reloc |
| `ENOSYS` | `i64` | `-38` |  |
| `separator` | `u8` | `'/'` | path |
| `STDIN_FD` | `i32` | `0` | portable constants |
| `STDOUT_FD` | `i32` | `1` |  |
| `STDERR_FD` | `i32` | `2` |  |
| `O_RDONLY` | `i32` | `0` |  |
| `O_WRONLY` | `i32` | `1` |  |
| `O_RDWR` | `i32` | `2` |  |
| `O_CREAT` | `i32` | `64` |  |
| `O_EXCL` | `i32` | `128` |  |
| `O_TRUNC` | `i32` | `512` |  |
| `O_APPEND` | `i32` | `1024` |  |
| `O_NONBLOCK` | `i32` | `0o4000` |  |
| `O_DIRECTORY` | `i32` | `0o40000` where `$mach.build.arch == $mach.arch.aarch64`; `0o200000` otherwise | O_DIRECTORY, O_NOFOLLOW, and O_DIRECT are arch-gated, and ARM shifts them relative to asm-generic |
| `O_NOFOLLOW` | `i32` | `0o100000` where `$mach.build.arch == $mach.arch.aarch64`; `0o400000` otherwise | O_DIRECTORY, O_NOFOLLOW, and O_DIRECT are arch-gated, and ARM shifts them relative to asm-generic |
| `O_DIRECT` | `i32` | `0o200000` where `$mach.build.arch == $mach.arch.aarch64`; `0o40000` otherwise | O_DIRECTORY, O_NOFOLLOW, and O_DIRECT are arch-gated, and ARM shifts them relative to asm-generic |
| `AT_FDCWD` | `i32` | `-100` |  |
| `AT_SYMLINK_NOFOLLOW` | `i32` | `0x0100` |  |
| `AT_REMOVEDIR` | `i32` | `0x0200` |  |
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
| `WCONTINUED` | `i32` | `8` |  |
| `P_PID` | `usize` | `1` |  |
| `WEXITED` | `usize` | `4` |  |
| `WNOWAIT` | `usize` | `0x01000000` |  |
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
| `EMSGSIZE` | `i64` | `-90` |  |
| `ENOTSUP` | `i64` | `-95` |  |
| `ERANGE` | `i64` | `-34` |  |
| `EADDRINUSE` | `i64` | `-98` |  |
| `ENETUNREACH` | `i64` | `-101` |  |
| `ECONNABORTED` | `i64` | `-103` |  |
| `ECONNRESET` | `i64` | `-104` |  |
| `ENOTCONN` | `i64` | `-107` |  |
| `ETIMEDOUT` | `i64` | `-110` |  |
| `ECONNREFUSED` | `i64` | `-111` |  |
| `EHOSTUNREACH` | `i64` | `-113` |  |
| `ECANCELED` | `i64` | `-125` |  |
| `EINTR_MAX_RETRIES` | `usize` | `8` |  |
| `THREAD_STACK_GUARD` | `usize` | `65536` | the inaccessible bytes below every spawned thread's stack, so an overflow faults instead of writing into the mapping below |
| `O_CLOEXEC` | `usize` | `0x80000` | the close-on-exec flag of open, pipe2 and dup3, one value on every arch here |
| `AF_INET` | `i32` | `2` |  |
| `AF_INET6` | `i32` | `10` |  |
| `SOCK_STREAM` | `i32` | `1` |  |
| `SOCK_DGRAM` | `i32` | `2` |  |
| `SOCK_NONBLOCK` | `i32` | `O_NONBLOCK` |  |
| `SOCK_CLOEXEC` | `i32` | `0x80000` |  |
| `F_DUPFD_CLOEXEC` | `i32` | `1030` |  |
| `SOL_SOCKET` | `i32` | `1` |  |
| `SO_UNSUPPORTED` | `i32` | `-2147483648` |  |
| `SO_REUSEADDR` | `i32` | `2` |  |
| `SO_REUSEPORT` | `i32` | `15` |  |
| `SO_EXCLUSIVEADDRUSE` | `i32` | `SO_UNSUPPORTED` |  |
| `SO_KEEPALIVE` | `i32` | `9` |  |
| `SO_SNDBUF` | `i32` | `7` |  |
| `SO_RCVBUF` | `i32` | `8` |  |
| `SO_LINGER` | `i32` | `13` |  |
| `SO_RCVTIMEO` | `i32` | `66` where `$mach.build.arch == $mach.arch.riscv32`; `20` otherwise | riscv32 takes the 64-bit timeval sock_set_rcvtimeo writes only as SO_RCVTIMEO_NEW |
| `IPPROTO_IP` | `i32` | `0` |  |
| `IPPROTO_TCP` | `i32` | `6` |  |
| `IPPROTO_IPV6` | `i32` | `41` |  |
| `IP_TOS` | `i32` | `1` |  |
| `IPV6_V6ONLY` | `i32` | `26` |  |
| `IPV6_TCLASS` | `i32` | `67` |  |
| `TCP_NODELAY` | `i32` | `1` |  |
| `TCP_KEEPIDLE` | `i32` | `4` |  |
| `TCP_KEEPINTVL` | `i32` | `5` |  |
| `TCP_KEEPCNT` | `i32` | `6` |  |
| `TCP_FASTOPEN` | `i32` | `23` |  |
| `SHUT_RD` | `i32` | `0` |  |
| `SHUT_WR` | `i32` | `1` |  |
| `SHUT_RDWR` | `i32` | `2` |  |
| `SOCKADDR_IN_SIZE` | `usize` | `16` |  |
| `SOCKADDR_IN6_SIZE` | `usize` | `28` |  |
| `SOCKADDR_STORAGE_SIZE` | `usize` | `128` |  |
| `MSG_CTRUNC` | `i32` | `0x8` |  |
| `MSG_CMSG_CLOEXEC` | `i32` | `0x40000000` |  |
| `SCM_RIGHTS` | `i32` | `1` |  |
| `SCM_CREDENTIALS` | `i32` | `2` |  |
| `SCM_PIDFD` | `i32` | `4` |  |
| `SCM_MAX_FD` | `usize` | `253` | net/scm.h SCM_MAX_FD: sendmsg refuses a larger descriptor set, and a stream receive returns at most one set (unix_stream_read_generic stops after the record that carries it) |
| `LOCAL_CONTROL_CAPACITY` | `usize` | `1088` where `$mach.build.pointer_width == 8`; `1064` otherwise | CMSG_SPACE(253 descriptors) + CMSG_SPACE(ucred) + CMSG_SPACE(pidfd): the largest descriptor set together with the fixed-size records SO_PASSCRED and SO_PASSPIDFD prepend to it |
| `CONNECT_PENDING` | `i64` | `1` | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `DNS_HOSTS_PATH` | `str` | `"/etc/hosts"` |  |

## Variables

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `_envp` | `usize` | `0` | environment (set by runtime at program start) |
| `_auxv` | `usize` | `0` | the auxiliary vector past it, 0 where std has no envp |
| `_pagesz` | `usize` | `0` | the runtime page size in bytes, read from the auxiliary vector (AT_PAGESZ) at program start |

## Types

### Winsize

```mach
pub rec Winsize {
    rows:   u16;
    cols:   u16;
    xpixel: u16;
    ypixel: u16;
}
```

kernel struct winsize (8 bytes)

### PollFd

```mach
pub rec PollFd {
    fd:      i32;
    events:  i16;
    revents: i16;
}
```

kernel struct pollfd (8 bytes)

### stat_t

```mach
pub rec stat_t {
    st_dev:             u64;
    st_ino:             u64;
    st_mode:            u32;
    st_nlink:           u32;
    st_uid:             u32;
    st_gid:             u32;
    st_rdev:            u64;
    st_size:            i64;
    st_blksize:         i32;
    st_blocks:          i64;
    st_atime:           i64;
    st_atime_nsec:      i64;
    st_mtime:           i64;
    st_mtime_nsec:      i64;
    st_ctime:           i64;
    st_ctime_nsec:      i64;
    st_birthtime:       i64;
    st_birthtime_nsec:  i64;
    st_birthtime_known: bool;
}
```

stat_t: file metadata, filled from statx on every architecture

| Field | Type | |
| :--- | :--- | :--- |
| `st_birthtime_known` | `bool` | whether the filesystem recorded st_birthtime |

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
    fd:      i32;
    active:  bool;
    ended:   bool;
    error:   i64;
    buffer:  ptr;
    offset:  usize;
    count:   usize;
}
```

an open enumeration of one directory descriptor's entries

| Field | Type | |
| :--- | :--- | :--- |
| `address` | `usize` | the cursor's own address, set by directory_init, so a moved or uninitialized cursor is refused |
| `fd` | `i32` | the directory descriptor being enumerated |
| `active` | `bool` | whether directory_init succeeded and directory_dnit has not run |
| `ended` | `bool` | whether getdents64 reported the end of the directory |
| `error` | `i64` | the negated errno of the failure that stopped enumeration, kept and returned by every later directory_next |
| `buffer` | `ptr` | the getdents64 buffer, DIRECTORY_BUFFER_SIZE bytes owned by the cursor |
| `offset` | `usize` | the byte offset of the next unread record in buffer |
| `count` | `usize` | the bytes the last getdents64 filled in buffer |

### TlsLayout

```mach
pub rec TlsLayout {
    below: bool;
    tcb:   usize;
}
```

where an architecture's psABI puts the thread-local block against the thread
pointer, as the linker lays out local-exec offsets

| Field | Type | |
| :--- | :--- | :--- |
| `below` | `bool` | variant II, the block ends at the thread pointer (x86_64) |
| `tcb` | `usize` | variant I, the control block bytes between the thread pointer and the block, which starts at tcb aligned up to the block's alignment |

### SignalAction

```mach
pub rec SignalAction {
    words: [4]usize;
}
```

one signal's whole disposition, in the kernel's layout

| Field | Type | |
| :--- | :--- | :--- |
| `words` | `[4]usize` | the kernel's struct sigaction |

### WatchSlot

```mach
pub rec WatchSlot {
    next:    *WatchSlot;
    prev:    *WatchSlot;
    port:    *WatchPort;
    path:    *u8;
    dirfd:   i32;
    kind:    u32;
    wd:      i32;
    through: i32;
    stamp:   u32;
    held:    u32;
    length:  u32;
}
```

one watch, held by its caller at a fixed address from watch_add to watch_drop

a file is watched through the directory that holds it, by its name there, so
the watch outlives a file replaced by a rename over it. slots of one
directory share its inotify watch. a name that is a symbolic link says
nothing of a write to the file it names, which has an inotify watch of its
own, taken again by the path whenever the name or that file changes hands.
no descriptor is kept for that, since the kernel reports a removed directory
only once nothing holds it open

| Field | Type | |
| :--- | :--- | :--- |
| `next` | `*WatchSlot` | the slot added before this one |
| `prev` | `*WatchSlot` | the slot added after it |
| `port` | `*WatchPort` | the watcher it is added to, nil when it is not added |
| `path` | `*u8` | for a file, the path it was added by, borrowed until watch_drop |
| `dirfd` | `i32` | the directory that path is resolved against, borrowed with it |
| `kind` | `u32` | WATCH_ENTRIES or WATCH_FILE |
| `wd` | `i32` | the inotify watch of its directory, -1 once that ended |
| `through` | `i32` | for a file whose name is a symbolic link, the inotify watch of the file it names, -1 for none |
| `stamp` | `u32` | the read pass that last reported it changed |
| `held` | `u32` | the bytes of path before the file's name |
| `length` | `u32` | the bytes of the file's name |

### WatchPort

```mach
pub rec WatchPort {
    head:   *WatchSlot;
    fd:     i32;
    stamp:  u32;
    at:     u32;
    filled: u32;
    resume: bool;
    buffer: [WATCH_WORDS]u32;
}
```

a watcher: one inotify instance and the slots watching through it, held by
its caller at a fixed address from watch_open to watch_close

| Field | Type | |
| :--- | :--- | :--- |
| `head` | `*WatchSlot` | the slots added, newest first |
| `fd` | `i32` | the inotify descriptor, -1 when closed |
| `stamp` | `u32` | the read pass, so a slot is reported changed once in each |
| `at` | `u32` | the next unread byte of buffer |
| `filled` | `u32` | the bytes of buffer the kernel wrote |
| `resume` | `bool` | the last read ran out of room inside a record, which the next takes up |
| `buffer` | `[WATCH_WORDS]u32` | records read from the kernel and not yet reported |

### MessageHeader

```mach
pub rec MessageHeader {
    address:        *u8;
    address_length: u32;
    vectors:        *IoVector;
    vector_count:   usize;
    control:        *u8;
    control_length: usize;
    flags:          u32;
}
```

one message of a batch, the native msghdr

| Field | Type | |
| :--- | :--- | :--- |
| `address` | `*u8` | the peer's native address, or nil |
| `address_length` | `u32` | bytes of it |
| `vectors` | `*IoVector` | the buffers, in order |
| `vector_count` | `usize` | number of buffers |
| `control` | `*u8` | control records, or nil |
| `control_length` | `usize` | bytes of them |
| `flags` | `u32` | MSG_* flags a received message carries |

### Message

```mach
pub rec Message {
    header: MessageHeader;
    length: u32;
}
```

a message and what became of it, the native mmsghdr

| Field | Type | |
| :--- | :--- | :--- |
| `header` | `MessageHeader` | the message. a receive updates its lengths and flags |
| `length` | `u32` | bytes sent or received |

## Functions

### syscall0

```mach
pub fun syscall0(n: usize) i64
```

execute a syscall with no arguments

| Parameter | |
| :--- | :--- |
| `n` | syscall number |
| **returns** | syscall result (negative on error) |

### syscall1

```mach
pub fun syscall1(n: usize, a0: usize) i64
```

execute a syscall with 1 argument

| Parameter | |
| :--- | :--- |
| `n` | syscall number |
| `a0` | first argument |
| **returns** | syscall result (negative on error) |

### syscall2

```mach
pub fun syscall2(n: usize, a0: usize, a1: usize) i64
```

execute a syscall with 2 arguments

| Parameter | |
| :--- | :--- |
| `n` | syscall number |
| `a0` | first argument |
| `a1` | second argument |
| **returns** | syscall result (negative on error) |

### syscall3

```mach
pub fun syscall3(n: usize, a0: usize, a1: usize, a2: usize) i64
```

execute a syscall with 3 arguments

| Parameter | |
| :--- | :--- |
| `n` | syscall number |
| `a0` | first argument |
| `a1` | second argument |
| `a2` | third argument |
| **returns** | syscall result (negative on error) |

### syscall4

```mach
pub fun syscall4(n: usize, a0: usize, a1: usize, a2: usize, a3: usize) i64
```

execute a syscall with 4 arguments

| Parameter | |
| :--- | :--- |
| `n` | syscall number |
| `a0` | first argument |
| `a1` | second argument |
| `a2` | third argument |
| `a3` | fourth argument |
| **returns** | syscall result (negative on error) |

### syscall5

```mach
pub fun syscall5(n: usize, a0: usize, a1: usize, a2: usize, a3: usize, a4: usize) i64
```

execute a syscall with 5 arguments

| Parameter | |
| :--- | :--- |
| `n` | syscall number |
| `a0` | first argument |
| `a1` | second argument |
| `a2` | third argument |
| `a3` | fourth argument |
| `a4` | fifth argument |
| **returns** | syscall result (negative on error) |

### syscall6

```mach
pub fun syscall6(n: usize, a0: usize, a1: usize, a2: usize, a3: usize, a4: usize, a5: usize) i64
```

execute a syscall with 6 arguments

| Parameter | |
| :--- | :--- |
| `n` | syscall number |
| `a0` | first argument |
| `a1` | second argument |
| `a2` | third argument |
| `a3` | fourth argument |
| `a4` | fifth argument |
| `a5` | sixth argument |
| **returns** | syscall result (negative on error) |

### allocate

```mach
pub fun allocate(size: usize) ptr
```

allocate anonymous read-write memory via mmap

| Parameter | |
| :--- | :--- |
| `size` | number of bytes to allocate. if 0, returns nil |
| **returns** | pointer to allocated memory, or nil on failure |

### deallocate

```mach
pub fun deallocate(p: ptr, size: usize) i64
```

free memory via munmap

| Parameter | |
| :--- | :--- |
| `p` | pointer to memory. if nil, returns 0 |
| `size` | allocation size in bytes. if 0, returns 0 |
| **returns** | 0 on success, or negative errno |

### grow

```mach
pub fun grow(p: ptr, size: usize, new_size: usize, align: usize) ptr
```

grow a mapping without a copy, in place or moved to a start aligned to align

| Parameter | |
| :--- | :--- |
| `p` | the mapping |
| `size` | its size, whole pages |
| `new_size` | the size wanted, whole pages and larger than size |
| `align` | the alignment a moved start keeps, a power of two of at least a page |
| **returns** | the mapping's start, p when grown in place, or nil with it untouched |

### reserve

```mach
pub fun reserve(size: usize) ptr
```

reserve address space with no access and no commit charge, for commit to
make usable a piece at a time

| Parameter | |
| :--- | :--- |
| `size` | bytes to reserve. if 0, returns nil |
| **returns** | the page-aligned reservation, released with deallocate, or nil on failure |

### commit

```mach
pub fun commit(p: ptr, size: usize) i64
```

make reserved pages readable and writable via mprotect, charged on commit

| Parameter | |
| :--- | :--- |
| `p` | page-aligned start inside a reservation |
| `size` | bytes to commit |
| **returns** | 0 on success, or negative errno |

### map_guarded

```mach
pub fun map_guarded(span: usize, page: usize, out: *ptr) i64
```

map storage for secret-welded data: span dump-excluded bytes between two
inaccessible guard pages, page aligned and zero-filled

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

map_guarded with the span locked in memory

mlock faults in and charges every page before it returns, so a refused lock
comes back here and no page of the span faults later

| Parameter | |
| :--- | :--- |
| `span` | usable bytes, a nonzero multiple of page |
| `page` | the page size |
| `out` | receives the first usable byte, one page past the mapping's start |
| `locking` | set when the failure was the kernel refusing to lock the span |
| **returns** | 0, or the negative errno of the step that failed, with nothing mapped |

### thread_stack_allocate

```mach
pub fun thread_stack_allocate(reserve: usize, commit: usize, base: *usize) i64
```

allocate a thread stack mapping with a guard below it

the mapping is the guard followed by reserve writable bytes, so the usable
stack runs from base + THREAD_STACK_GUARD to base + thread_stack_size(reserve)

| Parameter | |
| :--- | :--- |
| `reserve` | the usable stack extent, a multiple of the page size |
| `commit` | must be 0 until safe stack growth is implemented |
| `base` | receives the mapping base, the guard's low end, on success |
| **returns** | 0 on success, or normalized negative error |

### thread_stack_size

```mach
pub fun thread_stack_size(reserve: usize) usize
```

the whole mapping thread_stack_allocate makes for reserve, guard included

| Parameter | |
| :--- | :--- |
| `reserve` | the usable stack in bytes |
| **returns** | the mapping's size in bytes |

### thread_block_reserve

```mach
pub fun thread_block_reserve() usize
```

the bytes a spawned thread's block takes from the top of its stack, a
multiple of 16 so the handoff words below it keep their alignment

| Parameter | |
| :--- | :--- |
| **returns** | the size in bytes |

### thread_block_prepare

```mach
pub fun thread_block_prepare(block: *std.system.os.shared.ThreadBlock)
```

fill a thread block before it is installed, with no stack bounds yet

| Parameter | |
| :--- | :--- |
| `block` | the thread block |

### thread_block_bound

```mach
pub fun thread_block_bound(block: *std.system.os.shared.ThreadBlock, low: usize, high: usize)
```

record the stack a spawned thread runs on in its block

| Parameter | |
| :--- | :--- |
| `block` | the thread block |
| `low` | the lowest usable address |
| `high` | the address past the stack's top |

### capture_tls

```mach
pub fun capture_tls()
```

read the executable's thread-local template from its program headers

AT_PHDR and AT_PHNUM locate the headers, and PT_PHDR gives the load bias of a
position-independent image, which a fixed image without one does not need.
runs once at entry, after relocation and before the main thread's block is
installed

### thread_area_size

```mach
pub fun thread_area_size(l: TlsLayout) usize
```

the bytes a thread's area takes: its block, its thread-local block, the
control block and the slack that aligns the thread pointer, a multiple of 16

| Parameter | |
| :--- | :--- |
| `l` | the thread-local layout |
| **returns** | the size in bytes |

### thread_area_build

```mach
pub fun thread_area_build(base: usize, l: TlsLayout) *std.system.os.shared.ThreadBlock
```

lay out a thread's area in zeroed memory and fill its thread-local block

x86_64 puts the block at the thread pointer and the thread-local block below
it. variant I puts the block just below the thread pointer and the control
block and the thread-local block above it. the thread pointer is aligned to
the template's alignment, so the block's offsets land as the linker laid them
out

| Parameter | |
| :--- | :--- |
| `base` | the area's start, 16-aligned, thread_area_size(l) zeroed bytes |
| `l` | the layout of the executable's thread-locals |
| **returns** | the thread's block, prepared but not installed |

### thread_pointer_of

```mach
pub fun thread_pointer_of(block: *std.system.os.shared.ThreadBlock, l: TlsLayout) usize
```

the thread pointer that installs a block

| Parameter | |
| :--- | :--- |
| `block` | the thread block |
| `l` | the thread-local layout |
| **returns** | the thread pointer |

### thread_block_at

```mach
pub fun thread_block_at(tp: usize, l: TlsLayout) *std.system.os.shared.ThreadBlock
```

the block a thread pointer installs

| Parameter | |
| :--- | :--- |
| `tp` | the thread pointer |
| `l` | the thread-local layout |
| **returns** | the block |

### thread_tls_of

```mach
pub fun thread_tls_of(tp: usize, l: TlsLayout) usize
```

the start of the thread-local block a thread pointer reaches

| Parameter | |
| :--- | :--- |
| `tp` | the thread pointer |
| `l` | the thread-local layout |
| **returns** | its address |

### main_thread_block

```mach
pub fun main_thread_block(fallback: *std.system.os.shared.ThreadBlock, l: TlsLayout) *std.system.os.shared.ThreadBlock
```

the main thread's block: one in an area of its own when the executable has
thread-locals, else the static fallback

| Parameter | |
| :--- | :--- |
| `fallback` | a static block to use when there are no thread-locals |
| `l` | the layout of the executable's thread-locals |
| **returns** | the block to install, or nil when the area could not be mapped |

### thread_tls_present

```mach
pub fun thread_tls_present() bool
```

whether the executable has thread-locals, as its template was read at entry

false too where the template was never read, so a caller asks this before it
reads a thread pointer nothing may have set

| Parameter | |
| :--- | :--- |
| **returns** | true when it has any |

### thread_tls_wipe

```mach
pub fun thread_tls_wipe(tp: usize, l: TlsLayout)
```

wipe the calling thread's thread-local block before the thread ends

thread-locals may hold secrets, so the whole block is zeroed with stores no
pass removes. nothing may read a thread-local after this

| Parameter | |
| :--- | :--- |
| `tp` | the calling thread's thread pointer, read once thread_tls_present holds |
| `l` | the layout the block was laid out with |

### thread_set_name

```mach
pub fun thread_set_name(name: *u8) i64
```

set the current thread's native diagnostic name

| Parameter | |
| :--- | :--- |
| `name` | the name, cut by the kernel at 15 bytes |
| **returns** | 0, or a negative native code |

### thread_current_id

```mach
pub fun thread_current_id() i64
```

the calling thread's kernel thread id

| Parameter | |
| :--- | :--- |
| **returns** | the thread id |

### thread_current_name

```mach
pub fun thread_current_name(name: *u8, cap: usize) i64
```

read the calling thread's native diagnostic name

| Parameter | |
| :--- | :--- |
| `name` | destination, receives the nul-terminated name |
| `cap` | capacity of name in bytes, at least 16 |
| **returns** | length of the name, EINVAL when cap is below 16, or negative errno |

### reallocate

```mach
pub fun reallocate(p: ptr, old_size: usize, new_size: usize) ptr
```

resize a memory region via mremap

| Parameter | |
| :--- | :--- |
| `p` | pointer to memory. if nil, behaves like allocate |
| `old_size` | current allocation size in bytes |
| `new_size` | desired size. if 0, deallocates and returns nil |
| **returns** | pointer to reallocated memory, or nil on failure |

### heap_region_base

```mach
pub fun heap_region_base() usize
```

query the current program break via brk(0)

| Parameter | |
| :--- | :--- |
| **returns** | current break address |

### heap_region_extend

```mach
pub fun heap_region_extend(addr: usize) usize
```

set the program break to addr via brk

| Parameter | |
| :--- | :--- |
| `addr` | desired new break address |
| **returns** | actual break address after the call |

### protect

```mach
pub fun protect(p: ptr, size: usize, prot: u32) i64
```

change protection on a memory region via mprotect

| Parameter | |
| :--- | :--- |
| `p` | page-aligned pointer to the region |
| `size` | size of the region in bytes |
| `prot` | protection flags (PROT_READ, PROT_WRITE, PROT_EXEC, PROT_NONE) |
| **returns** | 0 on success, or negative errno |

### lock

```mach
pub fun lock(p: ptr, size: usize) i64
```

lock a memory region into physical RAM via mlock

| Parameter | |
| :--- | :--- |
| `p` | pointer to the region |
| `size` | size of the region in bytes |
| **returns** | 0 on success, or negative errno |

### unlock

```mach
pub fun unlock(p: ptr, size: usize) i64
```

unlock a previously locked memory region via munlock

| Parameter | |
| :--- | :--- |
| `p` | pointer to the region |
| `size` | size of the region in bytes |
| **returns** | 0 on success, or negative errno |

### advise

```mach
pub fun advise(p: ptr, size: usize, advice: u32) i64
```

advise the kernel on expected access patterns via madvise

| Parameter | |
| :--- | :--- |
| `p` | pointer to the region |
| `size` | size of the region in bytes |
| `advice` | advisory hint (MADV_NORMAL, MADV_RANDOM, etc.) |
| **returns** | 0 on success, or negative errno |

### allocate_huge

```mach
pub fun allocate_huge(size: usize, page_size: usize) ptr
```

allocate memory backed by huge pages via mmap

| Parameter | |
| :--- | :--- |
| `size` | number of bytes. if 0, returns nil |
| `page_size` | huge page size in bytes (must be power of two) |
| **returns** | pointer to allocated memory, or nil on failure |

### numa_node_count

```mach
pub fun numa_node_count() usize
```

return the number of NUMA nodes via get_mempolicy

| Parameter | |
| :--- | :--- |
| **returns** | number of NUMA nodes (at least 1) |

### numa_current_node

```mach
pub fun numa_current_node() usize
```

return the NUMA node of the current CPU via getcpu

| Parameter | |
| :--- | :--- |
| **returns** | NUMA node id (0 on failure) |

### numa_allocate

```mach
pub fun numa_allocate(size: usize, node: usize) ptr
```

allocate memory pinned to a specific NUMA node

| Parameter | |
| :--- | :--- |
| `size` | number of bytes. if 0, returns nil |
| `node` | target NUMA node id |
| **returns** | pointer to allocated memory, or nil on failure |

### numa_move

```mach
pub fun numa_move(p: ptr, size: usize, node: usize) i64
```

move a memory region to a different NUMA node via mbind

| Parameter | |
| :--- | :--- |
| `p` | pointer to the region |
| `size` | size of the region in bytes |
| `node` | target NUMA node id |
| **returns** | 0 on success, or negative errno |

### map_file

```mach
pub fun map_file(fd: i32, offset: usize, size: usize, prot: u32, out: *ptr) i64
```

map a file descriptor into memory via mmap

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor to map |
| `offset` | offset into the file, a multiple of map_alignment() |
| `size` | number of bytes to map |
| `prot` | protection flags |
| `out` | the mapped region, written only on success |
| **returns** | 0 on success, or negative errno, EINVAL for a size of 0 |

### sync_file

```mach
pub fun sync_file(p: ptr, size: usize) i64
```

flush a memory-mapped region to its backing file via msync

| Parameter | |
| :--- | :--- |
| `p` | pointer to the mapped region |
| `size` | size of the region in bytes |
| **returns** | 0 on success, or negative errno |

### has_numa

```mach
pub fun has_numa() bool
```

check if the kernel supports NUMA memory policy

| Parameter | |
| :--- | :--- |
| **returns** | true if get_mempolicy syscall is available |

### has_huge_pages

```mach
pub fun has_huge_pages() bool
```

check if the kernel supports huge page allocation

| Parameter | |
| :--- | :--- |
| **returns** | true if MAP_HUGETLB mmap succeeds |

### read

```mach
pub fun read(fd: i32, buf: *u8, count: usize) i64
```

read bytes from a file descriptor

retries automatically on EINTR.

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `buf` | destination buffer |
| `count` | maximum bytes to read |
| **returns** | bytes read, or negative errno |

### write

```mach
pub fun write(fd: i32, buf: *u8, count: usize) i64
```

write bytes to a file descriptor

retries automatically on EINTR.

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `buf` | source buffer |
| `count` | bytes to write |
| **returns** | bytes written, or negative errno |

### write_vector

```mach
pub fun write_vector(fd: i32, vectors: *IoVector, count: usize) i64
```

write several buffers to a file descriptor in order, in one call

retries automatically on EINTR.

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

retries automatically on EINTR.

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `buf` | source buffer |
| `count` | bytes to write |
| `offset` | file offset to write at |
| **returns** | bytes written, or negative errno |

### open

```mach
pub fun open(dirfd: i32, path: *u8, flags: i32, mode: i32) i64
```

openat: open a file relative to a directory file descriptor

the descriptor is opened close-on-exec (see set_inheritable), except one that
takes a standard stream's number (see keep_stream). retries automatically on
EINTR.

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `flags` | open flags |
| `mode` | permission bits for creation |
| **returns** | new fd, or negative errno |

### close

```mach
pub fun close(fd: i32) i64
```

close a file descriptor

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| **returns** | 0 on success, or negative errno |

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

set permission bits through a held descriptor

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `mode` | the permission bits |
| **returns** | 0, or a negative native code |

### set_mode_at

```mach
pub fun set_mode_at(dirfd: i32, name: *u8, mode: i32) i64
```

no following fallback is permitted when the flags-aware syscall is unavailable

| Parameter | |
| :--- | :--- |
| `dirfd` | the directory descriptor that resolves the name |
| `name` | the name |
| `mode` | the permission bits |
| **returns** | 0, or a negative native code |

### stat

```mach
pub fun stat(fd: i32, st: *stat_t) i64
```

get file status by file descriptor

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `st` | pointer to stat_t to fill |
| **returns** | 0 on success, or negative errno |

### publication_capabilities

```mach
pub fun publication_capabilities(fd: i32) i64
```

the cooperative publication capabilities of the filesystem fd lives on

ext4, tmpfs, xfs and btrfs report every capability, and any other
filesystem reports none

| Parameter | |
| :--- | :--- |
| `fd` | an open descriptor on the filesystem to ask about |
| **returns** | a mask of os_shared PUBLICATION_* bits, or negative errno |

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

o_path pins the entry without acquiring content-read permission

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

the identity of the entry path names, without following a final symlink

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `out` | receives the identity, untouched on failure |
| **returns** | 0 on success, EINVAL for a nil path or out, or negative errno |

### stat_path

```mach
pub fun stat_path(dirfd: i32, path: *u8, st: *stat_t, flags: i32) i64
```

get file status relative to a directory fd

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `st` | pointer to stat_t to fill |
| `flags` | AT_* flags |
| **returns** | 0 on success, or negative errno |

### stat_mode

```mach
pub fun stat_mode(st: *stat_t) u32
```

read the type/permission bits from a filled stat buffer as a 32-bit word

st_mode is 32-bit in the linux stat ABI. the accessor exists so portable
callers read the mode uniformly across platforms (darwin's mode is 16-bit).

| Parameter | |
| :--- | :--- |
| `st` | pointer to a filled stat_t |
| **returns** | the raw mode bits, widened to 32 bits |

### stat_birth

```mach
pub fun stat_birth(st: *stat_t, sec: *i64, nsec: *i64) bool
```

the birth time of a stat record, when the filesystem recorded one

| Parameter | |
| :--- | :--- |
| `st` | pointer to a filled stat_t |
| `sec` | receives the seconds since the epoch, untouched when there is none |
| `nsec` | receives the nanoseconds, untouched when there is none |
| **returns** | true when a birth time was written |

### unlink

```mach
pub fun unlink(dirfd: i32, path: *u8, flags: i32) i64
```

unlinkat: remove a file or directory relative to a directory fd

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `flags` | AT_REMOVEDIR to remove a directory |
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

### rename

```mach
pub fun rename(olddir: i32, oldpath: *u8, newdir: i32, newpath: *u8) i64
```

renameat: rename a file relative to directory fds

| Parameter | |
| :--- | :--- |
| `olddir` | source directory fd |
| `oldpath` | source path |
| `newdir` | destination directory fd |
| `newpath` | destination path |
| **returns** | 0 on success, or negative errno |

### lock_fd

```mach
pub fun lock_fd(fd: i32, op: i32) i64
```

flock: take or release an advisory whole-file lock on an open descriptor

the lock lives on the open file DESCRIPTION, not on the directory entry, so
the kernel drops it when the last descriptor referring to that description is
closed, including the implicit close every exiting process performs, however
it exits. a holder that crashes therefore leaves no lock behind, which is what
makes a live holder distinguishable from a dead one's residue.

a directory descriptor is lockable on linux, but windows cannot lock one, so
portable callers that want to exclude writers from a directory lock a regular
file inside it rather than the directory itself.

| Parameter | |
| :--- | :--- |
| `fd` | open descriptor to lock, which may refer to a directory |
| `op` | LOCK_SH, LOCK_EX or LOCK_UN, optionally combined with LOCK_NB |
| **returns** | 0 on success, or negative errno. EAGAIN when LOCK_NB was set and another holder has the lock |

### ioctl

```mach
pub fun ioctl(fd: i32, request: usize, argument: usize) i64
```

control a device

| Parameter | |
| :--- | :--- |
| `fd` | the device's descriptor |
| `request` | the request |
| `argument` | its argument, often the address of what it reads or fills |
| **returns** | 0 or a request-defined value, or negative errno |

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

mkdirat: create a directory relative to a directory fd

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `mode` | permission bits |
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

read the next entry of a directory

the entry's name is borrowed from the cursor's buffer until the next cursor
operation. a malformed record fails with EIO, and a failure is kept, so every
later call returns it again

| Parameter | |
| :--- | :--- |
| `cursor` | a cursor directory_init made active |
| `out` | receives the entry, untouched unless 1 is returned |
| **returns** | 1 for an entry, 0 at the end, EINVAL for an inactive or moved cursor, or negative errno |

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

consumes the owner, including when native release reports failure

| Parameter | |
| :--- | :--- |
| `cursor` | the cursor |
| **returns** | 0, or a negative native code |

### access

```mach
pub fun access(dirfd: i32, path: *u8, mode: i32, flags: i32) i64
```

faccessat: check file accessibility relative to a directory fd

| Parameter | |
| :--- | :--- |
| `dirfd` | directory fd (or AT_FDCWD) |
| `path` | null-terminated path |
| `mode` | access mode flags |
| `flags` | AT_* flags |
| **returns** | 0 if accessible, or negative errno |

### seek

```mach
pub fun seek(fd: i32, offset: i64, whence: i32) i64
```

lseek: reposition read/write offset of a file descriptor

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor |
| `offset` | byte offset |
| `whence` | SEEK_SET, SEEK_CUR, or SEEK_END |
| **returns** | resulting offset, or negative errno |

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

### page_size

```mach
pub fun page_size() usize
```

return the system page size

every architecture reads the AT_PAGESZ the entrypoint captured (capture_pagesz),
as the size depends on the kernel's configuration: aarch64 has 4, 16 and 64 KiB
pages, the others 4 KiB. AT_PAGESZ is mandatory on linux, so a 0 here means the
auxv lacked it or a caller ran before runtime init, and page_size() panics rather
than answer with a default that could be wrong.

| Parameter | |
| :--- | :--- |
| **returns** | page size in bytes |

### map_alignment

```mach
pub fun map_alignment() usize
```

the alignment map_file requires of an offset, the page size

| Parameter | |
| :--- | :--- |
| **returns** | the page size in bytes |

### auxv_of

```mach
pub fun auxv_of(envp: *usize) *usize
```

the auxiliary vector, which the kernel places immediately past the NULL
terminator of the null-terminated pointer array `envp` addresses

the one walk of the environment std makes to reach it: the entrypoint
publishes it once, and every entry is read from it after

| Parameter | |
| :--- | :--- |
| `envp` | the runtime envp pointer (the value the entrypoint captured) |
| **returns** | the auxv's first word |

### capture_envp

```mach
pub fun capture_envp(envp: usize)
```

publish the program's envp and the auxiliary vector past it, once at entry

| Parameter | |
| :--- | :--- |
| `envp` | the runtime envp pointer (the value the entrypoint captured) |

### capture_pagesz

```mach
pub fun capture_pagesz()
```

publish the auxv page size into `_pagesz`

called once by the entrypoint at startup, after `_auxv` is set and (in a PIE)
after `_rt_relocate` has applied any relocations, so it runs as ordinary
post-relocation code that may touch globals. `_pagesz` stays 0 only if the auxv
lacks the mandatory AT_PAGESZ, which page_size() treats as a fatal invariant
breach rather than fabricating a default.

### capture_thread_pointer

```mach
pub fun capture_thread_pointer()
```

record, once at entry after capture_pagesz, whether std owns the thread
pointer, which it does where no loader started the process

### thread_pointer_owned

```mach
pub fun thread_pointer_owned() bool
```

whether the block a thread reads through its thread pointer is std's

| Parameter | |
| :--- | :--- |
| **returns** | true when it is |

### stack_bounds_of

```mach
pub fun stack_bounds_of(block: *std.system.os.shared.ThreadBlock, low: *usize, high: *usize) bool
```

the calling thread's stack bounds, from its block or the main thread's record

a spawned thread's block carries its stack. the main thread's block carries
none, so a thread whose block has no bounds, or one that has no block std
owns, gets the main thread's when the caller's frame lies inside them

| Parameter | |
| :--- | :--- |
| `block` | the calling thread's block when std owns it, else nil |
| `low` | receives the lowest address, written only when known |
| `high` | receives the highest address plus one, written only when known |
| **returns** | whether the bounds are known |

### loader_started

```mach
pub fun loader_started(auxv: *usize) bool
```

whether a program interpreter ran before the entry point

AT_BASE is the interpreter's load address, and the kernel writes 0 when the
image names none. an interpreter run as the command itself has AT_BASE 0 too,
and hands its program an auxv naming that program's headers, whose PT_INTERP
then tells. the auxv and the headers are kernel facts: std assumes nothing
about the interpreter.

the relocation pass asks this before any relocation, so it touches only envp,
the stack it points into and the headers, and its constants are literals

| Parameter | |
| :--- | :--- |
| `auxv` | the auxiliary vector (`auxv_of` the envp the entrypoint captured) |
| **returns** | true when AT_BASE is nonzero or the image names an interpreter |

### loader_present

```mach
pub fun loader_present() bool
```

whether a program interpreter started this process

whoever starts the process owns the main thread's thread pointer, so the
runtime installs std's block there only when this is false

| Parameter | |
| :--- | :--- |
| **returns** | `loader_started` of the published auxv, false before the runtime publishes it |

### terminate

```mach
#[noreturn]
pub fun terminate(code: i64)
```

exit the process with the given code

uses exit_group so all threads in the process are terminated. plain
exit would only end the calling thread, leaving the process alive.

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

### fork

```mach
pub fun fork() i64
```

create a new child process

| Parameter | |
| :--- | :--- |
| **returns** | in parent: child PID (>0), in child: 0, on error: negative errno |

### vfork

```mach
#[naked]
pub fun vfork() i64
```

create child process sharing memory with parent. the child runs on the
parent's stack until it execs or exits, so this stub keeps no frame and holds
its return address in a register across the syscall

| Parameter | |
| :--- | :--- |
| **returns** | in parent: child PID (>0), in child: 0, on error: negative errno |

### exec

```mach
pub fun exec(pathname: *u8, argv: **u8, envp: Environment) i64
```

execve: replace the current process image with a new program

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| **returns** | does not return on success. negative errno on error |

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

wait for a child state, as wait does with no resource usage

| Parameter | |
| :--- | :--- |
| `pid` | the child to wait for, with wait4's selection rules |
| `status` | receives the observed state, untouched on failure or no event |
| `options` | wait options such as WNOHANG |
| **returns** | the child's pid, a zero pid for no event, or the error |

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
wait returns once the child ends. a pidfd names the child: it reads ready
from the moment the child ends, reaped or not, and is not inherited across exec

| Parameter | |
| :--- | :--- |
| `queue` | the queue whose wait the child's end returns |
| `pid` | the child to watch |
| `context` | the nonzero context the event carries |
| **returns** | the watch, which process_unwatch releases, or negative errno (ESRCH when no such process is left) |

### process_unwatch

```mach
pub fun process_unwatch(queue: *std.system.os.shared.IoQueue, watch: i64) i64
```

release a watch process_watch made, whether or not it fired

| Parameter | |
| :--- | :--- |
| `queue` | the queue process_watch was given |
| `watch` | the watch it returned |
| **returns** | 0, or the first negative errno |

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
the chdir happens in the child, after the fork/clone, so the parent's own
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

identical to spawn_redirected_in except the child calls setpgid(0, 0)
between the clone and the exec (see spawn_main), and the parent ALSO
calls setpgid(pid, pid) once clone returns, ignoring its result (mach#535).
on a real kernel CLONE_VFORK suspends the parent until the child execs or
exits, so the parent-side call is redundant there (it either finds the
child already exec'd, where POSIX's own rule against changing pgid post-exec
makes it a harmless no-op, or - vanishingly rarely - still pre-exec, where it
just repeats what the child was about to do anyway). it is NOT redundant
everywhere this runs: qemu-user (the riscv64 CI lane) silently downgrades
CLONE_VFORK to a plain fork, so the parent truly can run concurrently with
the child there, and a caller's getpgid(pid) right after this call returning
could otherwise observe the parent's own group for a still-ungrouped child.
the same double-setpgid mitigation the darwin backend already needs for its
real fork() closes that window here too.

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

identical to spawn_redirected_in except the child calls setsid between the
clone and the exec (see spawn_main). a session leader also leads its own
process group, so the child's pgid equals its pid as for a grouped spawn and
terminate_group reaches it. with no controlling terminal, an open of
/dev/tty in the child or anything it starts fails with ENXIO rather than
reaching the terminal this process runs in.

the parent cannot repeat the child's step the way the grouped spawn repeats
setpgid: a process the parent has already made a group leader can no longer
call setsid. it waits instead for end-of-file on a close-on-exec pipe whose
write end the child holds until setsid is done, which costs nothing on a
real kernel, where CLONE_VFORK has already run the child to its exec, and
closes the same window under emulators that downgrade CLONE_VFORK to a fork.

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

### running_under_user_emulation

```mach
pub fun running_under_user_emulation() bool
```

detect a user-mode emulator such as qemu-user

the kernel names a process after the image it executed (/proc/self/comm, at most
fifteen bytes), while an emulator presents the guest's own command line through
/proc/self/cmdline. natively the two name the same executable. under emulation the
comm names the emulator. tests use this to decline what an emulator's syscall
translation cannot reproduce, as running_under_wine does on windows.

| Parameter | |
| :--- | :--- |
| **returns** | true when the process image is not the executable the command line names |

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

read this process's open-file limit. linux's RLIM_INFINITY is all ones, the
same value as LIMIT_UNLIMITED, and an unprivileged process may raise its soft
limit up to the hard one

| Parameter | |
| :--- | :--- |
| `out` | filled with the limit in force |
| **returns** | 0, or a negative native code |

### set_open_file_limit

```mach
pub fun set_open_file_limit(limit: std.system.os.shared.FileLimit) i64
```

set this process's open-file limit. ceiling is ignored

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

### address_space_limit

```mach
pub fun address_space_limit(out: *u64) i64
```

read this process's address space limit in bytes

| Parameter | |
| :--- | :--- |
| `out` | receives the soft limit, LIMIT_UNLIMITED for none |
| **returns** | 0, or a negative native code |

### pipe

```mach
pub fun pipe(fds: *i32) i64
```

create a unidirectional pipe, both ends close-on-exec (see set_inheritable)
unless an end takes a standard stream's number (see keep_stream)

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

linux has no console events

| Parameter | |
| :--- | :--- |
| `handler` | unused |
| **returns** | always ENOTSUP |

### console_unwatch

```mach
pub fun console_unwatch(handler: usize) i64
```

linux has no console events

| Parameter | |
| :--- | :--- |
| `handler` | unused |
| **returns** | always ENOTSUP |

### ignore_sigpipe

```mach
pub fun ignore_sigpipe() i64
```

ignore SIGPIPE for this process

the disposition is process-wide: after success, writes from every thread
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

the sleep is to a deadline on the monotonic clock, so a signal that cuts it
short neither ends it nor stretches it

| Parameter | |
| :--- | :--- |
| `nsec` | nanoseconds to sleep |

### cpu_features

```mach
pub fun cpu_features(out: *std.system.cpu.features.Features) i64
```

the running processor's instruction-set extensions

x86_64 reads cpuid, which needs no OS. aarch64 reads AT_HWCAP from the
auxiliary vector past envp, which the kernel filled before the process
started, so the answer is ready before main, and a bit the kernel leaves clear
reads false. riscv asks riscv_hwprobe for the base behaviour and IMA_EXT_0
keys, and on a kernel without the call reads the single-letter extensions
from AT_HWCAP. a caller that runs before the runtime captured envp sees ENOSYS

| Parameter | |
| :--- | :--- |
| `out` | filled with the extensions the processor has |
| **returns** | 0, or a negative native code |

### cpu_extensions

```mach
pub fun cpu_extensions(out: *std.system.cpu.extension.table.Answers) i64
```

whether the processor has each extension std can ask about

x86_64 reads cpuid. aarch64 reads AT_HWCAP, AT_HWCAP2 and AT_HWCAP3, and riscv asks
riscv_hwprobe for the IMA_EXT_0 key. there a bit the kernel leaves clear reads absent only
where the kernel knows the bit, by the version it gives, and unknown on an older one. a
caller that runs before the runtime captured envp sees ENOSYS on aarch64

| Parameter | |
| :--- | :--- |
| `out` | receives the answer for each, in the order of the rows |
| **returns** | 0, or a negative native code |

### cpu_dit

```mach
pub fun cpu_dit() i64
```

whether the processor and kernel provide the data-independent-timing mode

aarch64 reads HWCAP_DIT (bit 24) from AT_HWCAP through the same auxv reader
`cpu_features` uses. the kernel sets it when ID_AA64PFR0_EL1.DIT is 1. a
caller that runs before the runtime captured envp sees ENOSYS. no other
architecture has the mode

| Parameter | |
| :--- | :--- |
| **returns** | 1 when present, 0 when absent, or a negative native code |

### cpu_count

```mach
pub fun cpu_count() i64
```

the number of CPUs available to this process

counts the calling thread's affinity mask, so taskset and cpuset restrictions
are honoured. never returns less than 1.

| Parameter | |
| :--- | :--- |
| **returns** | usable CPU count, 1 when the mask cannot be read |

### thread_affinity

```mach
pub fun thread_affinity(words: *u64, capacity: usize, out_count: *usize) i64
```

read the calling thread's CPU affinity

CPU i is bit i % 64 of words[i / 64]. the kernel reports the bytes it wrote,
which is its own cpumask size, so out_count is that size in words and every
word the kernel wrote is copied, including trailing zero words.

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

| Parameter | |
| :--- | :--- |
| `words` | mask words, CPU i is bit i % 64 of words[i / 64] |
| `count` | number of mask words |
| **returns** | 0, EINVAL for an empty or disallowed set, or the native refusal |

### thread_priority

```mach
pub fun thread_priority() i64
```

the calling thread's priority level

linux keeps nice per thread. getpriority returns 20 - nice so that no success
is negative, and a nice of NICE_BACKGROUND or more reads as background

| Parameter | |
| :--- | :--- |
| **returns** | THREAD_PRIORITY_NORMAL or THREAD_PRIORITY_BACKGROUND, or the native refusal |

### set_thread_priority

```mach
pub fun set_thread_priority(level: u8) i64
```

move the calling thread to a priority level by its nice

a thread already at the level is left as it is, so a thread niced past
NICE_BACKGROUND stays there. background sets nice NICE_BACKGROUND, which never
needs a privilege. normal sets nice 0, which the kernel refuses with EPERM
unless RLIMIT_NICE or CAP_SYS_NICE allows it

| Parameter | |
| :--- | :--- |
| `level` | THREAD_PRIORITY_NORMAL or THREAD_PRIORITY_BACKGROUND |
| **returns** | 0, EINVAL for another level, or the native refusal |

### getcwd

```mach
pub fun getcwd(buf: *u8, size: usize) i64
```

get the current working directory

the raw syscall returns the length INCLUDING the terminator. this layer
reports the path length the way darwin and windows do, so "length of path"
means one thing across the three backends (#432).

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the path, excluding the terminator, or negative errno |

### executable_path

```mach
pub fun executable_path(buf: *u8, size: usize) i64
```

get the absolute path of the running executable

read_link on /proc/self/exe, which the kernel resolves to the executable's
absolute path with symlinks resolved, so a path that does not fit is ERANGE,
as getcwd reports one. a deleted executable reads with the
kernel's " (deleted)" suffix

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

### thread_wait

```mach
pub fun thread_wait(addr: *u32, expected: u32) i64
```

block until the value at addr changes from expected

wraps the futex FUTEX_WAIT operation. returns at once when *addr is not
expected, and spurious wakeups are possible, so a caller tests its own
condition in a loop

| Parameter | |
| :--- | :--- |
| `addr` | the word to wait on |
| `expected` | the value it is waited on to leave |
| **returns** | 0 after a wake, a signal or a mismatch, or negative errno |

### thread_wait_until

```mach
pub fun thread_wait_until(addr: *u32, expected: u32, deadline: *std.system.os.shared.Timespec) i64
```

block until the word changes or an absolute monotonic deadline is reached

| Parameter | |
| :--- | :--- |
| `addr` | the word to wait on |
| `expected` | the value it is waited on to leave |
| `deadline` | when to give up, on CLOCK_MONOTONIC |
| **returns** | 0 after a wake, a signal or a mismatch, ETIMEDOUT at the deadline, EINVAL for a malformed deadline, or negative errno |

### thread_wake

```mach
pub fun thread_wake(addr: *u32) i64
```

wake one thread blocked on a futex wait at addr

| Parameter | |
| :--- | :--- |
| `addr` | pointer to the futex word |
| **returns** | number of threads woken, or negative errno |

### thread_wake_all

```mach
pub fun thread_wake_all(addr: *u32) i64
```

wake every thread blocked on a futex wait at addr

| Parameter | |
| :--- | :--- |
| `addr` | pointer to the futex word |
| **returns** | number of threads woken, or negative errno |

### io_queue_create

```mach
pub fun io_queue_create(queue: *std.system.os.shared.IoQueue) i64
```

open a completion queue: an epoll instance with a wake eventfd watched
under context 0

| Parameter | |
| :--- | :--- |
| `queue` | receives the queue, its descriptors -1 on failure |
| **returns** | 0 on success, or negative errno |

### io_queue_watch

```mach
pub fun io_queue_watch(queue: *std.system.os.shared.IoQueue, resource: usize, context: u64, events: u32) i64
```

registers a resource that has no registration on the queue yet, for one
readiness event. a resource that is already registered is refused with EEXIST,
never taken over

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `resource` | the descriptor |
| `context` | the nonzero value its completions carry, 0 is EINVAL |
| `events` | IO_EVENT_READ, IO_EVENT_WRITE or both, neither is EINVAL |
| **returns** | 0, or negative errno |

### io_queue_rearm

```mach
pub fun io_queue_rearm(queue: *std.system.os.shared.IoQueue, resource: usize, context: u64, events: u32) i64
```

arms again a registration the caller made with io_queue_watch. whether the
descriptor still names the socket it registered is the caller's to know, since
only some hosts can tell: epoll answers ENOENT once the registration went with
its socket, where kqueue registers the new one

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `resource` | the descriptor io_queue_watch registered |
| `context` | the nonzero value its completions carry, 0 is EINVAL |
| `events` | IO_EVENT_READ, IO_EVENT_WRITE or both, neither is EINVAL |
| **returns** | 0, or negative errno |

### duplicate_to

```mach
pub fun duplicate_to(from: usize, to: usize) i64
```

makes the descriptor to name what from names, closing whatever to named
before, in one step. the copy is not inherited across exec

| Parameter | |
| :--- | :--- |
| `from` | an open descriptor |
| `to` | the descriptor number to take over |
| **returns** | 0, or the native failure |

### io_queue_unwatch

```mach
pub fun io_queue_unwatch(queue: *std.system.os.shared.IoQueue, resource: usize) i64
```

remove a resource's registration from the queue

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `resource` | the descriptor io_queue_watch registered |
| **returns** | 0, also when the resource was not registered, or negative errno |

### io_queue_poll

```mach
pub fun io_queue_poll(queue: *std.system.os.shared.IoQueue, completions: *IoCompletion, capacity: usize, timeout_ms: i32) i64
```

collect ready completions, waiting up to timeout_ms

a signal does not end the wait: it goes on for the time left, and a handler
that wakes the queue ends it through that wake. completions is also the kernel
scratch buffer. normalization runs backwards so expanding packed x86-64 epoll
records cannot overwrite unread records.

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

wait for one completion and discard it

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `timeout_ms` | how long to wait, -1 for no limit |
| **returns** | 1 when a completion arrived, 0 on timeout, or negative errno |

### io_queue_wake

```mach
pub fun io_queue_wake(queue: *std.system.os.shared.IoQueue) i64
```

wake a thread waiting on the queue

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| **returns** | 0, EINVAL for nil, EBADF for a closed queue, or negative errno |

### io_queue_close

```mach
pub fun io_queue_close(queue: *std.system.os.shared.IoQueue) i64
```

close a queue's descriptors and mark it closed

| Parameter | |
| :--- | :--- |
| `queue` | the queue, its descriptors set to -1 whatever the closes return |
| **returns** | 0, EINVAL for a nil queue, or the negative errno of the first close that failed |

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
| `port` | the watcher |
| `out` | receives the notices |
| `capacity` | the notices out holds, at least one |
| **returns** | the notices written, 0 when none is waiting, or negative errno |

### sock_send

```mach
pub fun sock_send(fd: usize, buf: *u8, len: usize) i64
```

send data on a connected socket, without SIGPIPE

retries automatically on EINTR.

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `buf` | source buffer |
| `len` | number of bytes to send |
| **returns** | bytes sent, or negative errno |

### sock_recv

```mach
pub fun sock_recv(fd: usize, buf: *u8, len: usize) i64
```

receive data from a connected socket

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `buf` | destination buffer |
| `len` | maximum bytes to receive |
| **returns** | bytes received, or negative errno |

### sock_peek_readable

```mach
pub fun sock_peek_readable(fd: usize) i64
```

peek at a stream socket without consuming or blocking

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| **returns** | 1 when a byte is readable, 0 at orderly end of stream, EAGAIN when nothing is ready yet, or the socket's negative errno |

### sock_send_file

```mach
pub fun sock_send_file(fd: usize, file: i32, offset: u64, len: usize) i64
```

send part of a file on a connected socket, without SIGPIPE and without
reading or moving the file's own offset

retries automatically on EINTR. sendfile takes no MSG_NOSIGNAL, so the signal
a closed connection raises is blocked for the call and taken back after it,
together with one this thread had already held pending.

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `file` | the open file |
| `offset` | where in the file to start, at most the largest i64 |
| `len` | number of bytes to send, a larger count than one call takes is a short send |
| **returns** | bytes sent, 0 when the file ends at or before offset, ENOTSUP for a file that cannot be sent this way, or negative errno |

### sock_write_vector

```mach
pub fun sock_write_vector(fd: usize, vectors: *IoVector, count: usize) i64
```

write several buffers to a socket in one call, without SIGPIPE

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `vectors` | the buffers, in order |
| `count` | number of buffers, 1 to 1024 |
| **returns** | bytes written, EINVAL for no buffers or too many, or negative errno |

### sock_send_message

```mach
pub fun sock_send_message(fd: usize, vectors: *IoVector, vector_count: usize, address: *u8, address_length: u32, control: *u8, control_length: usize) i64
```

send buffers with an optional address and control records, without SIGPIPE

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `vectors` | the buffers, in order |
| `vector_count` | number of buffers, 1 to 1024 |
| `address` | destination sockaddr, or nil for a connected socket |
| `address_length` | size of the sockaddr |
| `control` | control records to attach, or nil |
| `control_length` | bytes of control records |
| **returns** | bytes sent, EINVAL for no buffers or too many, or negative errno |

### sock_receive_message

```mach
pub fun sock_receive_message(fd: usize, vectors: *IoVector, vector_count: usize, address: *u8, address_length: *u32, control: *u8, control_length: *usize, flags: *i32) i64
```

receive into buffers along with the sender's address and control records

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `vectors` | the buffers, in order |
| `vector_count` | number of buffers, 1 to 1024 |
| `address` | receives the sender's sockaddr, or nil |
| `address_length` | capacity of address in, its filled length out |
| `control` | receives control records, or nil |
| `control_length` | capacity of control in, its filled length out |
| `flags` | receives the message flags, such as MSG_CTRUNC |
| **returns** | bytes received, EINVAL for a bad argument, or negative errno |

### sock_send_messages

```mach
pub fun sock_send_messages(fd: usize, messages: *Message, count: usize) i64
```

send messages in order with one call, without SIGPIPE

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `messages` | the messages, length is set on each one sent |
| `count` | number of messages, at least 1 |
| **returns** | messages sent, or the first one's negative errno when none was. an error past the first is not reported, sending the rest again meets it |

### sock_receive_messages

```mach
pub fun sock_receive_messages(fd: usize, messages: *Message, count: usize) i64
```

receive messages with one call, as many as are queued on a nonblocking socket

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `messages` | the messages, whose lengths give the storage and receive what came |
| `count` | number of messages, at least 1 |
| **returns** | messages received, or a negative errno when none was |

### sock_recv_close_rights

```mach
pub fun sock_recv_close_rights(fd: usize, buffer: *u8, length: usize, address: *u8, address_length: *u32, control: *u8, capacity: usize) i64
```

receives bytes and closes every descriptor the kernel installed for them. installation is
close-on-exec, the kernel installs no descriptor it does not report (scm_detach_fds writes
the slot before fd_install and drops what does not fit under MSG_CTRUNC), and close always
releases a descriptor on linux, so the byte count is the outcome and the walk is complete.
address, when given, receives the sender and address_length its extent.

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
| `buffer` | receives the bytes |
| `length` | bytes to read at most |
| `address` | receives the sender's address, or nil |
| `address_length` | its capacity, then its length |
| `control` | receives the control messages |
| `capacity` | the capacity of control |
| **returns** | bytes read, 0 at the end, or a negative native code |

### local_stream_recv

```mach
pub fun local_stream_recv(fd: usize, buffer: *u8, length: usize) i64
```

byte reception for local streams: rights a peer attaches are observed and closed

| Parameter | |
| :--- | :--- |
| `fd` | the open descriptor |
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
kernel has already sent the rights with the first chunk. retries automatically
on EINTR.

| Parameter | |
| :--- | :--- |
| `fd` | the open socket descriptor |
| `buffer` | bytes to send, nil only when length is 0 |
| `length` | bytes to send, must be non-zero when descriptor_count > 0 |
| `descriptors` | borrowed native descriptors, nil only when descriptor_count is 0 |
| `descriptor_count` | count of descriptors to send, at most SCM_MAX_FD |
| **returns** | bytes sent, or a negative native code |

### sock_recv_rights

```mach
pub fun sock_recv_rights(fd: usize, buffer: *u8, length: usize, address: *u8, address_length: *u32, control: *u8, capacity: usize, descriptors: *usize, descriptor_capacity: usize, received_descriptors: *usize) i64
```

receive bytes and SCM_RIGHTS descriptors into caller storage with MSG_CMSG_CLOEXEC

output slots are pre-filled with -1 and received_descriptors is zeroed before
any validation return. malformed records, truncation, or an undersized
descriptor array close every installed descriptor exactly once. SCM_PIDFD
records are closed once without double-closing returned SCM_RIGHTS. when a
read fails with ERANGE (undersized descriptor array or MSG_CTRUNC) or EIO
(malformed control data), the descriptors are closed and the bytes that
arrived with them have already been consumed, with the stream continuing
behind them; the caller should close the stream.

| Parameter | |
| :--- | :--- |
| `fd` | the open socket descriptor |
| `buffer` | receives the bytes |
| `length` | bytes to read at most, must be non-zero |
| `address` | receives the sender's address, or nil |
| `address_length` | its capacity, then its filled length |
| `control` | word-aligned control storage, zero-filled before receive |
| `capacity` | control storage size in bytes |
| `descriptors` | receives installed SCM_RIGHTS descriptors |
| `descriptor_capacity` | capacity of descriptors in entries |
| `received_descriptors` | receives the count written into descriptors |
| **returns** | bytes read, 0 at end of stream, or a negative native code |

### local_stream_recv_rights

```mach
pub fun local_stream_recv_rights(fd: usize, buffer: *u8, length: usize, descriptors: *usize, descriptor_capacity: usize, received_descriptors: *usize) i64
```

receive bytes and SCM_RIGHTS descriptors on a local stream with bounded control storage

| Parameter | |
| :--- | :--- |
| `fd` | the open socket descriptor |
| `buffer` | receives the bytes |
| `length` | bytes to read at most, must be non-zero |
| `descriptors` | receives installed SCM_RIGHTS descriptors |
| `descriptor_capacity` | capacity of descriptors in entries |
| `received_descriptors` | receives the count written into descriptors |
| **returns** | bytes read, 0 at end of stream, or a negative native code |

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

close a socket file descriptor

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| **returns** | 0 on success, or negative errno |

### sock_create

```mach
pub fun sock_create(domain: i32, typ: i32, protocol: i32, out: *usize) i64
```

create a socket file descriptor

| Parameter | |
| :--- | :--- |
| `domain` | address family (AF_INET) |
| `typ` | socket type (SOCK_STREAM, SOCK_DGRAM) |
| `protocol` | protocol (0 for default) |
| `out` | receives the native-width handle |
| **returns** | 0 on success, or negative errno |

### sock_create_flags

```mach
pub fun sock_create_flags(domain: i32, typ: i32, protocol: i32, nonblocking: bool, non_inheritable: bool, out: *usize) i64
```

create a socket file descriptor with its blocking and inheritance chosen

| Parameter | |
| :--- | :--- |
| `domain` | address family (AF_INET, AF_INET6) |
| `typ` | socket type (SOCK_STREAM, SOCK_DGRAM) |
| `protocol` | protocol (0 for default) |
| `nonblocking` | whether the socket starts nonblocking |
| `non_inheritable` | whether the socket is closed across exec |
| `out` | receives the native-width handle, -1 on failure |
| **returns** | 0 on success, or negative errno |

### sock_bind

```mach
pub fun sock_bind(fd: usize, addr: *u8, addrlen: usize) i64
```

bind a socket to an address

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `addr` | pointer to sockaddr structure |
| `addrlen` | size of the sockaddr structure |
| **returns** | 0 on success, or negative errno |

### sock_listen

```mach
pub fun sock_listen(fd: usize, backlog: i32) i64
```

mark a socket as a passive listener

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `backlog` | maximum pending connection queue length |
| **returns** | 0 on success, or negative errno |

### sock_accept

```mach
pub fun sock_accept(fd: usize, addr: *u8, addrlen: *u32, out: *usize) i64
```

accept a connection on a listening socket

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `addr` | pointer to sockaddr to fill with peer address |
| `addrlen` | pointer to sockaddr length (in/out) |
| `out` | receives the native-width accepted handle |
| **returns** | 0 on success, or negative errno |

### sock_accept_flags

```mach
pub fun sock_accept_flags(fd: usize, addr: *u8, addrlen: *u32, nonblocking: bool, non_inheritable: bool, out: *usize) i64
```

accept a connection with the accepted socket's blocking and inheritance chosen

| Parameter | |
| :--- | :--- |
| `fd` | listening socket fd |
| `addr` | pointer to sockaddr to fill with peer address |
| `addrlen` | pointer to sockaddr length (in/out) |
| `nonblocking` | whether the accepted socket is nonblocking |
| `non_inheritable` | whether the accepted socket is closed across exec |
| `out` | receives the native-width accepted handle, -1 on failure |
| **returns** | 0 on success, or negative errno |

### sock_connect

```mach
pub fun sock_connect(fd: usize, addr: *u8, addrlen: usize) i64
```

connect a socket to a remote address

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `addr` | pointer to sockaddr structure |
| `addrlen` | size of the sockaddr structure |
| **returns** | 0 on success, or negative errno |

### sock_sendto

```mach
pub fun sock_sendto(fd: usize, buf: *u8, len: usize, flags: i32, addr: *u8, addrlen: usize) i64
```

send data to a specific address, without SIGPIPE

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `buf` | source buffer |
| `len` | number of bytes to send |
| `flags` | send flags |
| `addr` | pointer to destination sockaddr |
| `addrlen` | size of the sockaddr structure |
| **returns** | bytes sent on success, or negative errno |

### sock_recvfrom

```mach
pub fun sock_recvfrom(fd: usize, buf: *u8, len: usize, flags: i32, addr: *u8, addrlen: *u32) i64
```

receive data and source address

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `buf` | destination buffer |
| `len` | maximum bytes to receive |
| `flags` | recv flags |
| `addr` | pointer to sockaddr to fill with source address |
| `addrlen` | pointer to sockaddr length (in/out) |
| **returns** | bytes received on success, or negative errno |

### sock_shutdown

```mach
pub fun sock_shutdown(fd: usize, how: i32) i64
```

shut down part or all of a socket connection

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `how` | SHUT_RD (0), SHUT_WR (1), or SHUT_RDWR (2) |
| **returns** | 0 on success, or negative errno |

### sock_setopt

```mach
pub fun sock_setopt(fd: usize, level: i32, opt: i32, value: *u8, vallen: usize) i64
```

set a socket option

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `level` | option level (SOL_SOCKET, etc.) |
| `opt` | option name (SO_REUSEADDR, etc.) |
| `value` | pointer to option value |
| `vallen` | size of option value |
| **returns** | 0 on success, or negative errno |

### sock_getopt

```mach
pub fun sock_getopt(fd: usize, level: i32, opt: i32, value: *u8, vallen: *u32) i64
```

read a socket option

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `level` | option level (SOL_SOCKET, etc.) |
| `opt` | option name (SO_REUSEADDR, etc.) |
| `value` | receives the option value |
| `vallen` | capacity of value in, its filled length out |
| **returns** | 0 on success, ENOTSUP for an option this host lacks, or negative errno |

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
| **returns** | 0 on success, or negative errno |

### sock_local_addr

```mach
pub fun sock_local_addr(fd: usize, addr: *u8, addrlen: *u32) i64
```

the address a socket is bound to

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `addr` | receives the sockaddr |
| `addrlen` | capacity of addr in, the address length out |
| **returns** | 0 on success, or negative errno |

### sock_remote_addr

```mach
pub fun sock_remote_addr(fd: usize, addr: *u8, addrlen: *u32) i64
```

the address of a connected socket's peer

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `addr` | receives the sockaddr |
| `addrlen` | capacity of addr in, the address length out |
| **returns** | 0 on success, ENOTCONN when not connected, or negative errno |

### sock_inheritable

```mach
pub fun sock_inheritable(fd: usize, out: *bool) i64
```

whether a socket stays open across exec

| Parameter | |
| :--- | :--- |
| `fd` | socket fd |
| `out` | receives true when the descriptor lacks close-on-exec |
| **returns** | 0 on success, EINVAL for a nil out, or negative errno |

### sock_set_rcvtimeo

```mach
pub fun sock_set_rcvtimeo(fd: usize, ms: u64) i64
```

set the receive timeout on a socket

writes a struct timeval (tv_sec, tv_usec) derived from ms as the SO_RCVTIMEO
option value. ms == 0 clears the timeout, restoring indefinite blocking. once
set, a recv with no data pending fails with EAGAIN after the interval elapses.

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
| `ms` | milliseconds to wait at most, 0 to only look |
| **returns** | 1 when a receive would not block, a failure the socket holds and the end of its stream included, 0 when the time passed, or negative errno, EINTR for a wait a signal ended |

### random_fill

```mach
pub fun random_fill(buf: *u8, len: usize) i64
```

fill a buffer with cryptographic random bytes via getrandom

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `len` | number of bytes to fill |
| **returns** | 0 on success, or negative errno |

### clock_gettime

```mach
pub fun clock_gettime(clock_id: i32, ts: *timespec) i64
```

get time from a clock source

| Parameter | |
| :--- | :--- |
| `clock_id` | clock to query (CLOCK_REALTIME, CLOCK_MONOTONIC) |
| `ts` | pointer to timespec to fill |
| **returns** | 0 on success, negative errno on failure |

### capture_clock

```mach
pub fun capture_clock()
```

find the kernel's clock_gettime, once at entry after capture_envp

### error_message

```mach
pub fun error_message(code: i64) str
```

return a human-readable message for a negated errno code

| Parameter | |
| :--- | :--- |
| `code` | negated errno value (e.g., -2 for ENOENT) |
| **returns** | descriptive error message string |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](../shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](../shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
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
| `IoVector` | `rec` | [`std.system.os.shared.IoVector`](../shared.md#iovector) | one buffer of a gather write, laid out as struct iovec on linux and darwin and as wasi's ciovec |

