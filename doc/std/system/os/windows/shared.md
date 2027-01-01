[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **shared**

# std.system.os.windows.shared

every windows OS primitive, for every architecture

the forwarding point of the backend's modules, one per group of primitives.
windows has no stable syscall interface, so they call the system's DLLs, and
`descriptor` bridges the POSIX-style fd interface onto windows handles

Source: [`src/system/os/windows/shared.mach`](../../../../../src/system/os/windows/shared.mach)

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](../shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `NativeEntry` | `rec` | [`std.system.os.shared.NativeEntry`](../shared.md#nativeentry) | a directory entry in native units, borrowed until the next cursor operation like a DirectoryEntry |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](../shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](../shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](../shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](../shared.md#memorylimit) | the locked-memory limit in bytes |
| `MemoryStatus` | `rec` | [`std.system.os.shared.MemoryStatus`](../shared.md#memorystatus) | how much memory a process may use, in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](../shared.md#constants) | a limit with no bound |
| `ProcessWaitError` | `rec` | [`std.system.os.shared.ProcessWaitError`](../shared.md#processwaiterror) | why a process wait or the release of a child's handle failed |
| `WaitResult` | `rec` | [`std.system.os.shared.WaitResult`](../shared.md#waitresult) | what a wait for a child came to |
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
| `IO_EVENT_READ` | `val` | [`std.system.os.shared.IO_EVENT_READ`](../shared.md#constants) | what a completion reports, as bits |
| `IO_EVENT_WRITE` | `val` | [`std.system.os.shared.IO_EVENT_WRITE`](../shared.md#constants) |  |
| `IO_EVENT_ERROR` | `val` | [`std.system.os.shared.IO_EVENT_ERROR`](../shared.md#constants) |  |
| `IO_EVENT_HANGUP` | `val` | [`std.system.os.shared.IO_EVENT_HANGUP`](../shared.md#constants) |  |
| `IO_EVENT_WAKE` | `val` | [`std.system.os.shared.IO_EVENT_WAKE`](../shared.md#constants) |  |
| `IoCompletion` | `rec` | [`std.system.os.shared.IoCompletion`](../shared.md#iocompletion) | one completion a poll collected |
| `WNOHANG` | `val` | [`std.system.os.windows.child.WNOHANG`](child.md#constants) | wait options |
| `WUNTRACED` | `val` | [`std.system.os.windows.child.WUNTRACED`](child.md#constants) |  |
| `WCONTINUED` | `val` | [`std.system.os.windows.child.WCONTINUED`](child.md#constants) |  |
| `terminate_child` | `fun` | [`std.system.os.windows.child.terminate_child`](child.md#terminate_child) | forcefully stop a spawned child without reaping it |
| `terminate_group` | `fun` | [`std.system.os.windows.child.terminate_group`](child.md#terminate_group) | terminate every process in a group's job without reaping its child |
| `release_group` | `fun` | [`std.system.os.windows.child.release_group`](child.md#release_group) | let the processes in a group's job outlive its child |
| `probe_group` | `fun` | [`std.system.os.windows.child.probe_group`](child.md#probe_group) | whether any process is left in a group's job |
| `duplicate_child_handle` | `fun` | [`std.system.os.windows.child.duplicate_child_handle`](child.md#duplicate_child_handle) | duplicate a tracked child's process handle with wait and exit-code query rights so a background watcher can observe exit without racing child_close |
| `process_watch` | `fun` | [`std.system.os.windows.child.process_watch`](child.md#process_watch) | make the end of the tracked child `pid` a completion on `queue`, so the queue's wait returns once the child ends: a wait completion packet associated with the child's handle (windows 8 and later) carries `context` as its overlapped pointer |
| `process_unwatch` | `fun` | [`std.system.os.windows.child.process_unwatch`](child.md#process_unwatch) | release a watch process_watch made, whether or not it fired, removing a completion it queued and nobody took |
| `wait` | `fun` | [`std.system.os.windows.child.wait`](child.md#wait) | wait for a tracked child to end and reap it |
| `wait_pid` | `fun` | [`std.system.os.windows.child.wait_pid`](child.md#wait_pid) | wait with no resource usage |
| `timespec` | `rec` | [`std.system.os.windows.clock.timespec`](clock.md#timespec) | a time as clock_gettime reports it |
| `CLOCK_REALTIME` | `val` | [`std.system.os.windows.clock.CLOCK_REALTIME`](clock.md#constants) | clock ids |
| `CLOCK_MONOTONIC` | `val` | [`std.system.os.windows.clock.CLOCK_MONOTONIC`](clock.md#constants) |  |
| `sleep` | `fun` | [`std.system.os.windows.clock.sleep`](clock.md#sleep-1) | suspend execution for the given number of nanoseconds |
| `clock_gettime` | `fun` | [`std.system.os.windows.clock.clock_gettime`](clock.md#clock_gettime) | read a clock |
| `io_queue_create` | `fun` | [`std.system.os.windows.completion.io_queue_create`](completion.md#io_queue_create) | create an io completion port for queue |
| `io_queue_attach` | `fun` | [`std.system.os.windows.completion.io_queue_attach`](completion.md#io_queue_attach) | every completion for resource reports source |
| `io_queue_detach` | `fun` | [`std.system.os.windows.completion.io_queue_detach`](completion.md#io_queue_detach) | resource leaves the completion port it is attached to, so another queue can attach it |
| `io_queue_poll` | `fun` | [`std.system.os.windows.completion.io_queue_poll`](completion.md#io_queue_poll) | context is the stable OVERLAPPED address, flags carries transferred bytes and source comes from the completion key |
| `io_queue_wait` | `fun` | [`std.system.os.windows.completion.io_queue_wait`](completion.md#io_queue_wait) | take one completion and discard it |
| `io_queue_wake` | `fun` | [`std.system.os.windows.completion.io_queue_wake`](completion.md#io_queue_wake) | wake a thread waiting on the queue |
| `io_queue_restore` | `fun` | [`std.system.os.windows.completion.io_queue_restore`](completion.md#io_queue_restore) | move one dequeued packet to the tail without changing its portable status |
| `io_queue_close` | `fun` | [`std.system.os.windows.completion.io_queue_close`](completion.md#io_queue_close) | close a queue's port |
| `io_queue_cancel` | `fun` | [`std.system.os.windows.completion.io_queue_cancel`](completion.md#io_queue_cancel) | cancel one outstanding request on resource |
| `STDIN_FD` | `val` | [`std.system.os.windows.descriptor.STDIN_FD`](descriptor.md#constants) | portable constants |
| `STDOUT_FD` | `val` | [`std.system.os.windows.descriptor.STDOUT_FD`](descriptor.md#constants) |  |
| `STDERR_FD` | `val` | [`std.system.os.windows.descriptor.STDERR_FD`](descriptor.md#constants) |  |
| `native_handle` | `fun` | [`std.system.os.windows.descriptor.native_handle`](descriptor.md#native_handle) | the native handle behind one of std's descriptors, for a kernel32 call that takes a HANDLE, such as a console mode query on os.stdout() |
| `close` | `fun` | [`std.system.os.windows.descriptor.close`](descriptor.md#close) | close a descriptor and its handle |
| `set_inheritable` | `fun` | [`std.system.os.windows.descriptor.set_inheritable`](descriptor.md#set_inheritable) | choose whether child processes inherit a handle |
| `pipe` | `fun` | [`std.system.os.windows.descriptor.pipe`](descriptor.md#pipe) | create a unidirectional pipe |
| `DirectoryCursor` | `rec` | [`std.system.os.windows.directory.DirectoryCursor`](directory.md#directorycursor) | an open enumeration of one directory descriptor's entries |
| `directory_init` | `fun` | [`std.system.os.windows.directory.directory_init`](directory.md#directory_init) | start enumerating a directory from its first entry, whatever the descriptor's position, so entries made since it was opened are listed too |
| `directory_next_native` | `fun` | [`std.system.os.windows.directory.directory_next_native`](directory.md#directory_next_native) | the next entry in UTF-16 units as the kernel gives it, so a name holding an unpaired surrogate is yielded like any other |
| `directory_next` | `fun` | [`std.system.os.windows.directory.directory_next`](directory.md#directory_next) | the next entry spelled in UTF-8, converted once from the native entry |
| `directory_refused_native` | `fun` | [`std.system.os.windows.directory.directory_refused_native`](directory.md#directory_refused_native) | the entry the last directory_next refused for having no UTF-8 spelling, in native units and borrowed like an entry: 1 with out filled, or 0 when the last call refused nothing |
| `directory_dnit` | `fun` | [`std.system.os.windows.directory.directory_dnit`](directory.md#directory_dnit) | consumes the owner, including when native release reports failure |
| `random_fill` | `fun` | [`std.system.os.windows.entropy.random_fill`](entropy.md#random_fill) | fill a buffer with cryptographic random bytes via BCryptGenRandom |
| `make_dir_utf8` | `fun` | [`std.system.os.windows.entry.make_dir_utf8`](entry.md#make_dir_utf8) | make a directory at a UTF-8 path with mode 0o777, which keeps the inherited access control |
| `remove_file_utf8` | `fun` | [`std.system.os.windows.entry.remove_file_utf8`](entry.md#remove_file_utf8) | delete the file a UTF-8 path names, through DeleteFileW |
| `remove_dir_utf8` | `fun` | [`std.system.os.windows.entry.remove_dir_utf8`](entry.md#remove_dir_utf8) | remove the empty directory a UTF-8 path names, through RemoveDirectoryW |
| `publication_capabilities` | `fun` | [`std.system.os.windows.entry.publication_capabilities`](entry.md#publication_capabilities) | the publication guarantees the volume holding fd gives: all three on a local ntfs volume with posix unlink and rename, claims alone on another local ntfs or refs volume, and none on a remote or other volume |
| `rename_relative_utf8` | `fun` | [`std.system.os.windows.entry.rename_relative_utf8`](entry.md#rename_relative_utf8) | rename_relative_native for UTF-8 components, each converted once |
| `rename_relative_native` | `fun` | [`std.system.os.windows.entry.rename_relative_native`](entry.md#rename_relative_native) | rename one wide component to another between pinned directory descriptors |
| `unlink_force` | `fun` | [`std.system.os.windows.entry.unlink_force`](entry.md#unlink_force) | unlink a UTF-8 path relative to a directory descriptor, overriding the read-only attribute where the volume has posix delete semantics |
| `unlink_force_native` | `fun` | [`std.system.os.windows.entry.unlink_force_native`](entry.md#unlink_force_native) | unlink_force for a nul-terminated UTF-16 name, the units unchanged |
| `unlink` | `fun` | [`std.system.os.windows.entry.unlink`](entry.md#unlink) | unlink_native for a UTF-8 path, converted once |
| `unlink_native` | `fun` | [`std.system.os.windows.entry.unlink_native`](entry.md#unlink_native) | remove a nul-terminated UTF-16 path as given, the units unchanged |
| `rename` | `fun` | [`std.system.os.windows.entry.rename`](entry.md#rename) | rename_native for UTF-8 paths, each converted once |
| `rename_native` | `fun` | [`std.system.os.windows.entry.rename_native`](entry.md#rename_native) | rename for nul-terminated UTF-16 names, the units unchanged |
| `make_dir` | `fun` | [`std.system.os.windows.entry.make_dir`](entry.md#make_dir) | make_dir_native for a UTF-8 path, converted once |
| `make_dir_native` | `fun` | [`std.system.os.windows.entry.make_dir_native`](entry.md#make_dir_native) | make_dir for a nul-terminated UTF-16 name, the units unchanged |
| `environment_name_compare` | `fun` | [`std.system.os.windows.environment.environment_name_compare`](environment.md#environment_name_compare) | compare complete UTF-8 names, each converted once and compared as environment_name_compare_native compares their units |
| `environment_name_compare_native` | `fun` | [`std.system.os.windows.environment.environment_name_compare_native`](environment.md#environment_name_compare_native) | compare complete names in UTF-16 units as given, with the operating system's ordinal case table and no conversion, so unpaired surrogates compare as units |
| `getenv` | `fun` | [`std.system.os.windows.environment.getenv`](environment.md#getenv) | look up an environment variable by name |
| `getenv_native` | `fun` | [`std.system.os.windows.environment.getenv_native`](environment.md#getenv_native) | getenv in UTF-16 units: the value is read with GetEnvironmentVariableW and not converted, so one holding an unpaired surrogate reads as it is |
| `environ_native` | `fun` | [`std.system.os.windows.environment.environ_native`](environment.md#environ_native) | captures the block once as UTF-16 entries, unconverted, and skips hidden drive-current-directory names |
| `ECONNREFUSED` | `val` | [`std.system.os.windows.errors.ECONNREFUSED`](errors.md#constants) | the socket and cancellation codes |
| `ETIMEDOUT` | `val` | [`std.system.os.windows.errors.ETIMEDOUT`](errors.md#constants) |  |
| `ECONNRESET` | `val` | [`std.system.os.windows.errors.ECONNRESET`](errors.md#constants) |  |
| `ECONNABORTED` | `val` | [`std.system.os.windows.errors.ECONNABORTED`](errors.md#constants) |  |
| `ENETUNREACH` | `val` | [`std.system.os.windows.errors.ENETUNREACH`](errors.md#constants) |  |
| `EADDRINUSE` | `val` | [`std.system.os.windows.errors.EADDRINUSE`](errors.md#constants) |  |
| `EHOSTUNREACH` | `val` | [`std.system.os.windows.errors.EHOSTUNREACH`](errors.md#constants) |  |
| `ENOTCONN` | `val` | [`std.system.os.windows.errors.ENOTCONN`](errors.md#constants) |  |
| `ENOTSOCK` | `val` | [`std.system.os.windows.errors.ENOTSOCK`](errors.md#constants) |  |
| `ECANCELED` | `val` | [`std.system.os.windows.errors.ECANCELED`](errors.md#constants) |  |
| `EPERM` | `val` | [`std.system.os.windows.errors.EPERM`](errors.md#constants) | the negated errno codes |
| `ENOENT` | `val` | [`std.system.os.windows.errors.ENOENT`](errors.md#constants) |  |
| `ESRCH` | `val` | [`std.system.os.windows.errors.ESRCH`](errors.md#constants) |  |
| `EINTR` | `val` | [`std.system.os.windows.errors.EINTR`](errors.md#constants) |  |
| `EIO` | `val` | [`std.system.os.windows.errors.EIO`](errors.md#constants) |  |
| `ENXIO` | `val` | [`std.system.os.windows.errors.ENXIO`](errors.md#constants) |  |
| `E2BIG` | `val` | [`std.system.os.windows.errors.E2BIG`](errors.md#constants) |  |
| `ENOEXEC` | `val` | [`std.system.os.windows.errors.ENOEXEC`](errors.md#constants) |  |
| `EBADF` | `val` | [`std.system.os.windows.errors.EBADF`](errors.md#constants) |  |
| `ECHILD` | `val` | [`std.system.os.windows.errors.ECHILD`](errors.md#constants) |  |
| `EAGAIN` | `val` | [`std.system.os.windows.errors.EAGAIN`](errors.md#constants) |  |
| `ENOMEM` | `val` | [`std.system.os.windows.errors.ENOMEM`](errors.md#constants) |  |
| `EACCES` | `val` | [`std.system.os.windows.errors.EACCES`](errors.md#constants) |  |
| `EFAULT` | `val` | [`std.system.os.windows.errors.EFAULT`](errors.md#constants) |  |
| `EBUSY` | `val` | [`std.system.os.windows.errors.EBUSY`](errors.md#constants) |  |
| `EEXIST` | `val` | [`std.system.os.windows.errors.EEXIST`](errors.md#constants) |  |
| `EXDEV` | `val` | [`std.system.os.windows.errors.EXDEV`](errors.md#constants) |  |
| `ENODEV` | `val` | [`std.system.os.windows.errors.ENODEV`](errors.md#constants) |  |
| `ENOTDIR` | `val` | [`std.system.os.windows.errors.ENOTDIR`](errors.md#constants) |  |
| `EISDIR` | `val` | [`std.system.os.windows.errors.EISDIR`](errors.md#constants) |  |
| `EINVAL` | `val` | [`std.system.os.windows.errors.EINVAL`](errors.md#constants) |  |
| `ENFILE` | `val` | [`std.system.os.windows.errors.ENFILE`](errors.md#constants) |  |
| `EMFILE` | `val` | [`std.system.os.windows.errors.EMFILE`](errors.md#constants) |  |
| `ETXTBSY` | `val` | [`std.system.os.windows.errors.ETXTBSY`](errors.md#constants) |  |
| `ENOSPC` | `val` | [`std.system.os.windows.errors.ENOSPC`](errors.md#constants) |  |
| `ESPIPE` | `val` | [`std.system.os.windows.errors.ESPIPE`](errors.md#constants) |  |
| `EROFS` | `val` | [`std.system.os.windows.errors.EROFS`](errors.md#constants) |  |
| `EPIPE` | `val` | [`std.system.os.windows.errors.EPIPE`](errors.md#constants) |  |
| `ENAMETOOLONG` | `val` | [`std.system.os.windows.errors.ENAMETOOLONG`](errors.md#constants) |  |
| `ENOTEMPTY` | `val` | [`std.system.os.windows.errors.ENOTEMPTY`](errors.md#constants) |  |
| `ELOOP` | `val` | [`std.system.os.windows.errors.ELOOP`](errors.md#constants) |  |
| `ENOTSUP` | `val` | [`std.system.os.windows.errors.ENOTSUP`](errors.md#constants) |  |
| `ENOSYS` | `val` | [`std.system.os.windows.errors.ENOSYS`](errors.md#constants) |  |
| `ERANGE` | `val` | [`std.system.os.windows.errors.ERANGE`](errors.md#constants) |  |
| `EINTR_MAX_RETRIES` | `val` | [`std.system.os.windows.errors.EINTR_MAX_RETRIES`](errors.md#constants) | how many times an interrupted call is retried |
| `last_error` | `fun` | [`std.system.os.windows.errors.last_error`](errors.md#last_error) | the calling thread's last Win32 error as a negated POSIX errno, for a consumer that binds a kernel32 call of its own (std.terminal.windows) |
| `error_message` | `fun` | [`std.system.os.windows.errors.error_message`](errors.md#error_message) | the text for a negated errno code, "unknown error" for one with none |
| `LOCK_SH` | `val` | [`std.system.os.windows.file.LOCK_SH`](file.md#constants) | advisory whole-file lock operations, passed to lock_fd |
| `LOCK_EX` | `val` | [`std.system.os.windows.file.LOCK_EX`](file.md#constants) |  |
| `LOCK_NB` | `val` | [`std.system.os.windows.file.LOCK_NB`](file.md#constants) |  |
| `LOCK_UN` | `val` | [`std.system.os.windows.file.LOCK_UN`](file.md#constants) |  |
| `positioned_begin` | `fun` | [`std.system.os.windows.file.positioned_begin`](file.md#positioned_begin) | pin a descriptor's handle and file pointer around one positioned transfer: the entry lock serializes position changes and `positioned_end` restores the pointer the transfer moved |
| `positioned_end` | `fun` | [`std.system.os.windows.file.positioned_end`](file.md#positioned_end) | restore the file pointer positioned_begin saved and release the entry lock |
| `read_at` | `fun` | [`std.system.os.windows.file.read_at`](file.md#read_at) | read at an offset without moving the descriptor's file pointer |
| `write_at` | `fun` | [`std.system.os.windows.file.write_at`](file.md#write_at) | write at an offset without moving the descriptor's file pointer |
| `read` | `fun` | [`std.system.os.windows.file.read`](file.md#read) | read up to count bytes at the file pointer |
| `write` | `fun` | [`std.system.os.windows.file.write`](file.md#write) | write up to count bytes at the file pointer |
| `write_vector` | `fun` | [`std.system.os.windows.file.write_vector`](file.md#write_vector) | write several buffers in order: windows has no gather write for consoles and pipes, so the pieces are joined in a stack buffer and each full buffer is one write, a long piece taking as many as it fills |
| `lock_fd` | `fun` | [`std.system.os.windows.file.lock_fd`](file.md#lock_fd) | lock_fd: take, convert or release a whole-file lock on an open descriptor |
| `sync_fd` | `fun` | [`std.system.os.windows.file.sync_fd`](file.md#sync_fd) | flush file data or ntfs directory metadata through the pinned object other windows filesystems cannot certify directory persistence and return enotsup |
| `seek` | `fun` | [`std.system.os.windows.file.seek`](file.md#seek) | move a descriptor's file pointer, or rewind a directory's listing |
| `handle_identity` | `fun` | [`std.system.os.windows.identity.handle_identity`](identity.md#handle_identity) | the identity of the object a native handle holds |
| `file_identity` | `fun` | [`std.system.os.windows.identity.file_identity`](identity.md#file_identity) | the identity of the object fd holds, as handle_identity takes it |
| `stat_identity` | `fun` | [`std.system.os.windows.identity.stat_identity`](identity.md#stat_identity) | the metadata and the identity of the object a descriptor holds two queries, as the kernel's file ids are wider than what its metadata carries |
| `retain_identity_at` | `fun` | [`std.system.os.windows.identity.retain_identity_at`](identity.md#retain_identity_at) | retain_identity_at_native for a UTF-8 path, converted once |
| `retain_identity_at_native` | `fun` | [`std.system.os.windows.identity.retain_identity_at_native`](identity.md#retain_identity_at_native) | retain_identity_at for a nul-terminated UTF-16 name, the units unchanged |
| `identity_at` | `fun` | [`std.system.os.windows.identity.identity_at`](identity.md#identity_at) | identity_at_native for a UTF-8 path, converted once |
| `identity_at_native` | `fun` | [`std.system.os.windows.identity.identity_at_native`](identity.md#identity_at_native) | identity_at for a nul-terminated UTF-16 name, the units unchanged |
| `read_link_native` | `fun` | [`std.system.os.windows.link.read_link_native`](link.md#read_link_native) | read the target the symlink or directory junction at path holds, in UTF-16 units |
| `read_link` | `fun` | [`std.system.os.windows.link.read_link`](link.md#read_link) | read_link_native for a UTF-8 path, the target spelled in UTF-8 |
| `local_endpoint_identity` | `fun` | [`std.system.os.windows.link.local_endpoint_identity`](link.md#local_endpoint_identity) | the volume and file index of the AF_UNIX socket a UTF-8 path names |
| `symlink` | `fun` | [`std.system.os.windows.link.symlink`](link.md#symlink) | relative targets remain relative, with native separators in the reparse data |
| `symlink_native` | `fun` | [`std.system.os.windows.link.symlink_native`](link.md#symlink_native) | symlink for nul-terminated UTF-16 names, the units unchanged |
| `getcwd` | `fun` | [`std.system.os.windows.location.getcwd`](location.md#getcwd) | get the current working directory |
| `getcwd_native` | `fun` | [`std.system.os.windows.location.getcwd_native`](location.md#getcwd_native) | getcwd in UTF-16 units, as the W API gives the path: a directory whose path holds an unpaired surrogate is reported as it is |
| `known_folder` | `fun` | [`std.system.os.windows.location.known_folder`](location.md#known_folder) | a known folder's path in UTF-8, as SHGetKnownFolderPath gives it for the current user |
| `executable_path_native` | `fun` | [`std.system.os.windows.location.executable_path_native`](location.md#executable_path_native) | get the absolute path of the running executable in UTF-16 units, as GetModuleFileNameW gives it: a path that holds an unpaired surrogate is reported as it is |
| `executable_path` | `fun` | [`std.system.os.windows.location.executable_path`](location.md#executable_path) | get the absolute path of the running executable in UTF-8 |
| `temp_dir` | `fun` | [`std.system.os.windows.location.temp_dir`](location.md#temp_dir) | resolve the directory designated for temporary files |
| `temp_dir_native` | `fun` | [`std.system.os.windows.location.temp_dir_native`](location.md#temp_dir_native) | temp_dir in UTF-16 units, under the same truncation contract with cap in units |
| `allocate` | `fun` | [`std.system.os.windows.memory.allocate`](memory.md#allocate) | commit size bytes of fresh zero-filled read-write pages |
| `deallocate` | `fun` | [`std.system.os.windows.memory.deallocate`](memory.md#deallocate) | release pages allocate returned |
| `grow` | `fun` | [`std.system.os.windows.memory.grow`](memory.md#grow) | grow a mapping in place by committing its reservation past it, never moved |
| `reserve` | `fun` | [`std.system.os.windows.memory.reserve`](memory.md#reserve) | reserve address space with nothing committed, for commit to make usable a piece at a time |
| `commit` | `fun` | [`std.system.os.windows.memory.commit`](memory.md#commit) | commit reserved pages read-write, charged against the commit limit |
| `map_guarded` | `fun` | [`std.system.os.windows.memory.map_guarded`](memory.md#map_guarded) | map storage for secret-welded data: span bytes between two reserved, uncommitted guard pages, page aligned and zero-filled |
| `map_secret` | `fun` | [`std.system.os.windows.memory.map_secret`](memory.md#map_secret) | map_guarded with the span locked in memory |
| `reallocate` | `fun` | [`std.system.os.windows.memory.reallocate`](memory.md#reallocate) | move an allocation into fresh pages of a new size, copying what fits |
| `heap_region_base` | `fun` | [`std.system.os.windows.memory.heap_region_base`](memory.md#heap_region_base) | the current end of the heap region, reserving the region on first use |
| `heap_region_extend` | `fun` | [`std.system.os.windows.memory.heap_region_extend`](memory.md#heap_region_extend) | commit the heap region up to addr |
| `protect` | `fun` | [`std.system.os.windows.memory.protect`](memory.md#protect) | change the protection of a range of pages |
| `lock` | `fun` | [`std.system.os.windows.memory.lock`](memory.md#lock) | keep a range of pages resident with VirtualLock, growing the process working set when the default quota is reached |
| `unlock` | `fun` | [`std.system.os.windows.memory.unlock`](memory.md#unlock) | release a range lock took |
| `advise` | `fun` | [`std.system.os.windows.memory.advise`](memory.md#advise) | accept a memory usage hint, which windows does not act on |
| `page_size` | `fun` | [`std.system.os.windows.memory.page_size`](memory.md#page_size) | the page size, a fixed 4096 |
| `map_alignment` | `fun` | [`std.system.os.windows.memory.map_alignment`](memory.md#map_alignment) | the alignment map_file requires of an offset, the 64 KiB allocation granularity MapViewOfFile demands |
| `map_file` | `fun` | [`std.system.os.windows.memory.map_file`](memory.md#map_file) | map a file descriptor into memory via CreateFileMapping + MapViewOfFile |
| `sync_file` | `fun` | [`std.system.os.windows.memory.sync_file`](memory.md#sync_file) | flush a memory-mapped region to its backing file via FlushViewOfFile |
| `unmap_file` | `fun` | [`std.system.os.windows.memory.unmap_file`](memory.md#unmap_file) | unmap a view map_file returned |
| `stat_t` | `rec` | [`std.system.os.windows.metadata.stat_t`](metadata.md#stat_t) | file metadata in the posix layout os.mach reads, filled from the windows file information by stat, stat_path and their native forms |
| `X_OK` | `val` | [`std.system.os.windows.metadata.X_OK`](metadata.md#constants) | the access mode that asks whether a file may be executed |
| `S_IFMT` | `val` | [`std.system.os.windows.metadata.S_IFMT`](metadata.md#constants) | stat mode file types |
| `S_IFDIR` | `val` | [`std.system.os.windows.metadata.S_IFDIR`](metadata.md#constants) |  |
| `S_IFREG` | `val` | [`std.system.os.windows.metadata.S_IFREG`](metadata.md#constants) |  |
| `S_IFLNK` | `val` | [`std.system.os.windows.metadata.S_IFLNK`](metadata.md#constants) |  |
| `set_mode` | `fun` | [`std.system.os.windows.metadata.set_mode`](metadata.md#set_mode) | an owner-only mode is enforced with a protected dacl granting only the current user, who also becomes the owner |
| `set_mode_at` | `fun` | [`std.system.os.windows.metadata.set_mode_at`](metadata.md#set_mode_at) | the same mapping as set_mode, for the object named relative to dirfd |
| `set_mode_at_native` | `fun` | [`std.system.os.windows.metadata.set_mode_at_native`](metadata.md#set_mode_at_native) | set_mode_at for a nul-terminated UTF-16 name, the units unchanged |
| `stat` | `fun` | [`std.system.os.windows.metadata.stat`](metadata.md#stat) | read the metadata of the object fd holds |
| `stat_mode` | `fun` | [`std.system.os.windows.metadata.stat_mode`](metadata.md#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| `stat_birth` | `fun` | [`std.system.os.windows.metadata.stat_birth`](metadata.md#stat_birth) | the birth time of a stat record, which stat fills from ftCreationTime |
| `stat_path` | `fun` | [`std.system.os.windows.metadata.stat_path`](metadata.md#stat_path) | stat_path_native for a UTF-8 path, converted once |
| `stat_path_native` | `fun` | [`std.system.os.windows.metadata.stat_path_native`](metadata.md#stat_path_native) | stat_path for a nul-terminated UTF-16 name, the units unchanged |
| `access` | `fun` | [`std.system.os.windows.metadata.access`](metadata.md#access) | check a UTF-8 path relative to dirfd by reading it as stat_path does |
| `access_native` | `fun` | [`std.system.os.windows.metadata.access_native`](metadata.md#access_native) | access for a nul-terminated UTF-16 name, the units unchanged |
| `O_RDONLY` | `val` | [`std.system.os.windows.open.O_RDONLY`](open.md#constants) | open flags |
| `O_WRONLY` | `val` | [`std.system.os.windows.open.O_WRONLY`](open.md#constants) |  |
| `O_RDWR` | `val` | [`std.system.os.windows.open.O_RDWR`](open.md#constants) |  |
| `O_CREAT` | `val` | [`std.system.os.windows.open.O_CREAT`](open.md#constants) |  |
| `O_EXCL` | `val` | [`std.system.os.windows.open.O_EXCL`](open.md#constants) |  |
| `O_TRUNC` | `val` | [`std.system.os.windows.open.O_TRUNC`](open.md#constants) |  |
| `O_APPEND` | `val` | [`std.system.os.windows.open.O_APPEND`](open.md#constants) |  |
| `O_DIRECTORY` | `val` | [`std.system.os.windows.open.O_DIRECTORY`](open.md#constants) |  |
| `O_NOFOLLOW` | `val` | [`std.system.os.windows.open.O_NOFOLLOW`](open.md#constants) | a last component that is a link is refused with ELOOP and not followed |
| `O_NONBLOCK` | `val` | [`std.system.os.windows.open.O_NONBLOCK`](open.md#constants) | an open never waits here, so the flag that forbids it asks for nothing |
| `AT_FDCWD` | `val` | [`std.system.os.windows.open.AT_FDCWD`](open.md#constants) | directory-relative operation flags |
| `AT_SYMLINK_NOFOLLOW` | `val` | [`std.system.os.windows.open.AT_SYMLINK_NOFOLLOW`](open.md#constants) |  |
| `AT_REMOVEDIR` | `val` | [`std.system.os.windows.open.AT_REMOVEDIR`](open.md#constants) |  |
| `open_root_utf8` | `fun` | [`std.system.os.windows.open.open_root_utf8`](open.md#open_root_utf8) | open_root_native for a UTF-8 path, converted once |
| `open_root_native` | `fun` | [`std.system.os.windows.open.open_root_native`](open.md#open_root_native) | open a directory by a wide path, resolved by the W API |
| `open_relative_utf8` | `fun` | [`std.system.os.windows.open.open_relative_utf8`](open.md#open_relative_utf8) | open one utf-8 component from a pinned directory descriptor |
| `open_relative_native` | `fun` | [`std.system.os.windows.open.open_relative_native`](open.md#open_relative_native) | open one wide component from a pinned directory descriptor |
| `open` | `fun` | [`std.system.os.windows.open.open`](open.md#open) | open_native for a UTF-8 path, converted once |
| `open_native` | `fun` | [`std.system.os.windows.open.open_native`](open.md#open_native) | open a nul-terminated UTF-16 path as given: the units reach the W APIs unchanged, so a name holding an unpaired surrogate opens what it names |
| `SOCKET_EXTENSION_ACCEPT` | `val` | [`std.system.os.windows.overlapped.SOCKET_EXTENSION_ACCEPT`](overlapped.md#constants) | the winsock extensions looked up at run time |
| `SOCKET_EXTENSION_CONNECT` | `val` | [`std.system.os.windows.overlapped.SOCKET_EXTENSION_CONNECT`](overlapped.md#constants) |  |
| `SOCKET_EXTENSION_RECEIVE_MESSAGE` | `val` | [`std.system.os.windows.overlapped.SOCKET_EXTENSION_RECEIVE_MESSAGE`](overlapped.md#constants) |  |
| `SOCKET_EXTENSION_SEND_MESSAGE` | `val` | [`std.system.os.windows.overlapped.SOCKET_EXTENSION_SEND_MESSAGE`](overlapped.md#constants) |  |
| `sock_async_accept` | `fun` | [`std.system.os.windows.overlapped.sock_async_accept`](overlapped.md#sock_async_accept) | start an overlapped AcceptEx on listener into accepted |
| `sock_async_connect` | `fun` | [`std.system.os.windows.overlapped.sock_async_connect`](overlapped.md#sock_async_connect) | start an overlapped ConnectEx to address on a bound socket |
| `sock_async_receive` | `fun` | [`std.system.os.windows.overlapped.sock_async_receive`](overlapped.md#sock_async_receive) | start an overlapped WSARecv into count WSABUFs |
| `sock_async_send` | `fun` | [`std.system.os.windows.overlapped.sock_async_send`](overlapped.md#sock_async_send) | start an overlapped WSASend from count WSABUFs |
| `sock_async_send_file` | `fun` | [`std.system.os.windows.overlapped.sock_async_send_file`](overlapped.md#sock_async_send_file) | start an overlapped TransmitFile of part of a file |
| `sock_send_file_end` | `fun` | [`std.system.os.windows.overlapped.sock_send_file_end`](overlapped.md#sock_send_file_end) | let go of what a file send read through, once its request ended |
| `sock_pending_bytes` | `fun` | [`std.system.os.windows.overlapped.sock_pending_bytes`](overlapped.md#sock_pending_bytes) | the bytes queued for reading on a socket |
| `sock_async_receive_message` | `fun` | [`std.system.os.windows.overlapped.sock_async_receive_message`](overlapped.md#sock_async_receive_message) | start an overlapped WSARecvMsg into a WSAMSG |
| `sock_receive_message_ready` | `fun` | [`std.system.os.windows.overlapped.sock_receive_message_ready`](overlapped.md#sock_receive_message_ready) | receive one message now, without an overlapped operation |
| `sock_async_send_message` | `fun` | [`std.system.os.windows.overlapped.sock_async_send_message`](overlapped.md#sock_async_send_message) | start an overlapped WSASendMsg from a WSAMSG |
| `sock_async_result` | `fun` | [`std.system.os.windows.overlapped.sock_async_result`](overlapped.md#sock_async_result) | the outcome of an overlapped socket request |
| `sock_accept_context` | `fun` | [`std.system.os.windows.overlapped.sock_accept_context`](overlapped.md#sock_accept_context) | give a socket AcceptEx accepted its listener's context |
| `sock_connect_context` | `fun` | [`std.system.os.windows.overlapped.sock_connect_context`](overlapped.md#sock_connect_context) | update a socket ConnectEx connected to its connected context |
| `separator` | `val` | [`std.system.os.windows.path.separator`](path.md#constants) | the separator between the components of a path |
| `native_path` | `fun` | [`std.system.os.windows.path.native_path`](path.md#native_path) | convert a UTF-8 path once into an owned native path, as every UTF-8 primitive does, for a caller that walks the name itself |
| `confined_path` | `fun` | [`std.system.os.windows.path.confined_path`](path.md#confined_path) | a confined path, walked a component at a time, converted once: a path over the converter's limit is ENAMETOOLONG, as each of its components would be |
| `native_path_release` | `fun` | [`std.system.os.windows.path.native_path_release`](path.md#native_path_release) | release what native_path or confined_path converted, leaving path empty |
| `terminate` | `fun` | [`std.system.os.windows.process.terminate`](process.md#terminate) | end the process with the low 32 bits of code as its exit code, never returning |
| `abort` | `fun` | [`std.system.os.windows.process.abort`](process.md#abort) | end the process with exit code 255, never returning |
| `getpid` | `fun` | [`std.system.os.windows.process.getpid`](process.md#getpid) | return the current process ID |
| `open_file_limit` | `fun` | [`std.system.os.windows.process.open_file_limit`](process.md#open_file_limit) | windows has no settable per-process descriptor limit: handles are bounded by kernel memory, so neither query nor set has a faithful answer |
| `set_open_file_limit` | `fun` | [`std.system.os.windows.process.set_open_file_limit`](process.md#set_open_file_limit) | windows has no settable descriptor limit |
| `locked_memory_limit` | `fun` | [`std.system.os.windows.process.locked_memory_limit`](process.md#locked_memory_limit) | windows bounds VirtualLock by process working set rather than a fixed rlimit |
| `memory_status` | `fun` | [`std.system.os.windows.memory.memory_status`](memory.md#memory_status) | read how much memory this process may use |
| `SignalAction` | `rec` | [`std.system.os.windows.process.SignalAction`](process.md#signalaction) | a signal's disposition, which windows has none of |
| `signal_install` | `fun` | [`std.system.os.windows.process.signal_install`](process.md#signal_install) | windows delivers no signals |
| `signal_restore` | `fun` | [`std.system.os.windows.process.signal_restore`](process.md#signal_restore) | windows delivers no signals |
| `signal_ignored` | `fun` | [`std.system.os.windows.process.signal_ignored`](process.md#signal_ignored) | windows delivers no signals |
| `console_watch` | `fun` | [`std.system.os.windows.process.console_watch`](process.md#console_watch) | have the console's control events call handler, which is asked before any installed earlier |
| `console_unwatch` | `fun` | [`std.system.os.windows.process.console_unwatch`](process.md#console_unwatch) | stop the console's control events from calling a handler console_watch took |
| `ignore_sigpipe` | `fun` | [`std.system.os.windows.process.ignore_sigpipe`](process.md#ignore_sigpipe) | ignore SIGPIPE for this process |
| `running_under_wine` | `fun` | [`std.system.os.windows.process.running_under_wine`](process.md#running_under_wine) | detect whether the process is running under the wine windows compatibility layer rather than on genuine windows |
| `cpu_count` | `fun` | [`std.system.os.windows.processor.cpu_count`](processor.md#cpu_count) | the number of CPUs available to this process |
| `cpu_extensions` | `fun` | [`std.system.os.windows.processor.cpu_extensions`](processor.md#cpu_extensions) | whether the processor has each extension std can ask about |
| `cpu_features` | `fun` | [`std.system.os.windows.processor.cpu_features`](processor.md#cpu_features) | the running processor's instruction-set extensions |
| `cpu_dit` | `fun` | [`std.system.os.windows.processor.cpu_dit`](processor.md#cpu_dit) | windows offers no way to set the data-independent-timing mode |
| `thread_affinity` | `fun` | [`std.system.os.windows.processor.thread_affinity`](processor.md#thread_affinity) | read the calling thread's CPU affinity, as global CPU indices |
| `set_thread_affinity` | `fun` | [`std.system.os.windows.processor.set_thread_affinity`](processor.md#set_thread_affinity) | pin the calling thread to the CPUs set in words |
| `AF_INET` | `val` | [`std.system.os.windows.socket.AF_INET`](socket.md#constants) | address families, socket types and options |
| `AF_INET6` | `val` | [`std.system.os.windows.socket.AF_INET6`](socket.md#constants) |  |
| `SOCK_STREAM` | `val` | [`std.system.os.windows.socket.SOCK_STREAM`](socket.md#constants) |  |
| `SOCK_DGRAM` | `val` | [`std.system.os.windows.socket.SOCK_DGRAM`](socket.md#constants) |  |
| `SOL_SOCKET` | `val` | [`std.system.os.windows.socket.SOL_SOCKET`](socket.md#constants) |  |
| `SO_UNSUPPORTED` | `val` | [`std.system.os.windows.socket.SO_UNSUPPORTED`](socket.md#constants) |  |
| `SO_REUSEADDR` | `val` | [`std.system.os.windows.socket.SO_REUSEADDR`](socket.md#constants) |  |
| `SO_REUSEPORT` | `val` | [`std.system.os.windows.socket.SO_REUSEPORT`](socket.md#constants) |  |
| `SO_EXCLUSIVEADDRUSE` | `val` | [`std.system.os.windows.socket.SO_EXCLUSIVEADDRUSE`](socket.md#constants) |  |
| `SO_KEEPALIVE` | `val` | [`std.system.os.windows.socket.SO_KEEPALIVE`](socket.md#constants) |  |
| `SO_SNDBUF` | `val` | [`std.system.os.windows.socket.SO_SNDBUF`](socket.md#constants) |  |
| `SO_RCVBUF` | `val` | [`std.system.os.windows.socket.SO_RCVBUF`](socket.md#constants) |  |
| `SO_LINGER` | `val` | [`std.system.os.windows.socket.SO_LINGER`](socket.md#constants) |  |
| `SO_RCVTIMEO` | `val` | [`std.system.os.windows.socket.SO_RCVTIMEO`](socket.md#constants) |  |
| `IPPROTO_IP` | `val` | [`std.system.os.windows.socket.IPPROTO_IP`](socket.md#constants) |  |
| `IPPROTO_TCP` | `val` | [`std.system.os.windows.socket.IPPROTO_TCP`](socket.md#constants) |  |
| `IPPROTO_IPV6` | `val` | [`std.system.os.windows.socket.IPPROTO_IPV6`](socket.md#constants) |  |
| `IP_TOS` | `val` | [`std.system.os.windows.socket.IP_TOS`](socket.md#constants) |  |
| `IPV6_V6ONLY` | `val` | [`std.system.os.windows.socket.IPV6_V6ONLY`](socket.md#constants) |  |
| `IPV6_TCLASS` | `val` | [`std.system.os.windows.socket.IPV6_TCLASS`](socket.md#constants) |  |
| `TCP_NODELAY` | `val` | [`std.system.os.windows.socket.TCP_NODELAY`](socket.md#constants) |  |
| `TCP_KEEPIDLE` | `val` | [`std.system.os.windows.socket.TCP_KEEPIDLE`](socket.md#constants) |  |
| `TCP_KEEPINTVL` | `val` | [`std.system.os.windows.socket.TCP_KEEPINTVL`](socket.md#constants) |  |
| `TCP_KEEPCNT` | `val` | [`std.system.os.windows.socket.TCP_KEEPCNT`](socket.md#constants) |  |
| `TCP_FASTOPEN` | `val` | [`std.system.os.windows.socket.TCP_FASTOPEN`](socket.md#constants) |  |
| `SHUT_RD` | `val` | [`std.system.os.windows.socket.SHUT_RD`](socket.md#constants) |  |
| `SHUT_WR` | `val` | [`std.system.os.windows.socket.SHUT_WR`](socket.md#constants) |  |
| `SHUT_RDWR` | `val` | [`std.system.os.windows.socket.SHUT_RDWR`](socket.md#constants) |  |
| `SOCKADDR_IN_SIZE` | `val` | [`std.system.os.windows.socket.SOCKADDR_IN_SIZE`](socket.md#constants) | socket address sizes |
| `SOCKADDR_IN6_SIZE` | `val` | [`std.system.os.windows.socket.SOCKADDR_IN6_SIZE`](socket.md#constants) |  |
| `SOCKADDR_STORAGE_SIZE` | `val` | [`std.system.os.windows.socket.SOCKADDR_STORAGE_SIZE`](socket.md#constants) |  |
| `sock_send` | `fun` | [`std.system.os.windows.socket.sock_send`](socket.md#sock_send) | send up to len bytes on a connected socket |
| `sock_recv` | `fun` | [`std.system.os.windows.socket.sock_recv`](socket.md#sock_recv) | receive up to len bytes from a connected socket |
| `sock_close` | `fun` | [`std.system.os.windows.socket.sock_close`](socket.md#sock_close) | close a socket |
| `sock_create` | `fun` | [`std.system.os.windows.socket.sock_create`](socket.md#sock_create) | sock_create_flags for a blocking, non-inheritable socket |
| `sock_create_flags` | `fun` | [`std.system.os.windows.socket.sock_create_flags`](socket.md#sock_create_flags) | create an overlapped socket |
| `sock_bind` | `fun` | [`std.system.os.windows.socket.sock_bind`](socket.md#sock_bind) | bind a socket to an address |
| `sock_listen` | `fun` | [`std.system.os.windows.socket.sock_listen`](socket.md#sock_listen) | mark a bound socket as listening |
| `sock_accept` | `fun` | [`std.system.os.windows.socket.sock_accept`](socket.md#sock_accept) | sock_accept_flags for a blocking, non-inheritable socket |
| `sock_accept_flags` | `fun` | [`std.system.os.windows.socket.sock_accept_flags`](socket.md#sock_accept_flags) | accept a connection on a listening socket |
| `sock_connect` | `fun` | [`std.system.os.windows.socket.sock_connect`](socket.md#sock_connect) | connect a socket to an address |
| `sock_sendto` | `fun` | [`std.system.os.windows.socket.sock_sendto`](socket.md#sock_sendto) | send a datagram to an address |
| `sock_recvfrom` | `fun` | [`std.system.os.windows.socket.sock_recvfrom`](socket.md#sock_recvfrom) | receive a datagram and its sender's address |
| `sock_shutdown` | `fun` | [`std.system.os.windows.socket.sock_shutdown`](socket.md#sock_shutdown) | shut down one or both directions of a socket |
| `sock_setopt` | `fun` | [`std.system.os.windows.socket.sock_setopt`](socket.md#sock_setopt) | set a socket option |
| `sock_getopt` | `fun` | [`std.system.os.windows.socket.sock_getopt`](socket.md#sock_getopt) | read a socket option |
| `sock_unacknowledged` | `fun` | [`std.system.os.windows.socket.sock_unacknowledged`](socket.md#sock_unacknowledged) | how many of the bytes a TCP socket has taken its peer has yet to acknowledge |
| `sock_local_addr` | `fun` | [`std.system.os.windows.socket.sock_local_addr`](socket.md#sock_local_addr) | the address a socket is bound to |
| `sock_remote_addr` | `fun` | [`std.system.os.windows.socket.sock_remote_addr`](socket.md#sock_remote_addr) | the address of a socket's peer |
| `CONNECT_PENDING` | `val` | [`std.system.os.windows.socket.CONNECT_PENDING`](socket.md#constants) | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `sock_set_nonblocking` | `fun` | [`std.system.os.windows.socket.sock_set_nonblocking`](socket.md#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| `sock_connect_begin` | `fun` | [`std.system.os.windows.socket.sock_connect_begin`](socket.md#sock_connect_begin) | start a connect on a nonblocking socket |
| `sock_connect_poll` | `fun` | [`std.system.os.windows.socket.sock_connect_poll`](socket.md#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| `sock_inheritable` | `fun` | [`std.system.os.windows.socket.sock_inheritable`](socket.md#sock_inheritable) | whether child processes inherit a socket |
| `sock_set_rcvtimeo` | `fun` | [`std.system.os.windows.socket.sock_set_rcvtimeo`](socket.md#sock_set_rcvtimeo) | set the receive timeout on a socket |
| `sock_wait_readable` | `fun` | [`std.system.os.windows.socket.sock_wait_readable`](socket.md#sock_wait_readable) | wait until a receive on a socket would not block, or the time passes |
| `DNS_HOSTS_PATH` | `val` | [`std.system.os.windows.socket.DNS_HOSTS_PATH`](socket.md#constants) | the system's hosts file |
| `spawn` | `fun` | [`std.system.os.windows.spawn.spawn`](spawn.md#spawn) | create a child process running the given program |
| `spawn_grouped` | `fun` | [`std.system.os.windows.spawn.spawn_grouped`](spawn.md#spawn_grouped) | create a child process running the given program, placed in its own new job object (see spawn_redirected_in_grouped) |
| `spawn_in` | `fun` | [`std.system.os.windows.spawn.spawn_in`](spawn.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_redirected` | `fun` | [`std.system.os.windows.spawn.spawn_redirected`](spawn.md#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors (-1 inherits the parent's stream) |
| `spawn_redirected_grouped` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_grouped`](spawn.md#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed in its own new job object (see spawn_redirected_in_grouped) |
| `spawn_redirected_in` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in`](spawn.md#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| `spawn_redirected_in_grouped` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_grouped`](spawn.md#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object (process group) |
| `spawn_native` | `fun` | [`std.system.os.windows.spawn.spawn_native`](spawn.md#spawn_native) | spawn as spawn does, from an executable and arguments in UTF-16 |
| `spawn_in_native` | `fun` | [`std.system.os.windows.spawn.spawn_in_native`](spawn.md#spawn_in_native) | spawn as spawn_in does, from an executable, arguments and directory in UTF-16 |
| `spawn_redirected_native` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_native`](spawn.md#spawn_redirected_native) | spawn as spawn_redirected does, from an executable and arguments in UTF-16 |
| `spawn_redirected_in_native` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_native`](spawn.md#spawn_redirected_in_native) | spawn as spawn_redirected_in does, from nul-terminated UTF-16 given as is |
| `spawn_redirected_in_grouped_native` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_grouped_native`](spawn.md#spawn_redirected_in_grouped_native) | spawn as spawn_redirected_in_grouped does, from nul-terminated UTF-16 given as is |
| `spawn_redirected_in_detached` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_detached`](spawn.md#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object with no console |
| `spawn_redirected_in_detached_native` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_detached_native`](spawn.md#spawn_redirected_in_detached_native) | spawn as spawn_redirected_in_detached does, from nul-terminated UTF-16 given as is |
| `spawn_command_line` | `fun` | [`std.system.os.windows.spawn.spawn_command_line`](spawn.md#spawn_command_line) | spawn a program from a verbatim native command line, inheriting the streams |
| `spawn_command_line_with` | `fun` | [`std.system.os.windows.spawn.spawn_command_line_with`](spawn.md#spawn_command_line_with) | spawn a program from a verbatim native command line, with redirected streams and a placement |
| `spawn_with` | `fun` | [`std.system.os.windows.spawn.spawn_with`](spawn.md#spawn_with) | spawn a child with redirected streams, working directory, and explicit placement |
| `spawn_native_with` | `fun` | [`std.system.os.windows.spawn.spawn_native_with`](spawn.md#spawn_native_with) | spawn as spawn_with does, from nul-terminated UTF-16 given as is |
| `terminal_reclaim` | `fun` | [`std.system.os.windows.spawn.terminal_reclaim`](spawn.md#terminal_reclaim) | every group shares the console on windows, so there is nothing to take back |
| `thread_priority` | `fun` | [`std.system.os.windows.thread.thread_priority`](thread.md#thread_priority) | the calling thread's priority level |
| `set_thread_priority` | `fun` | [`std.system.os.windows.thread.set_thread_priority`](thread.md#set_thread_priority) | move the calling thread to a priority level by its thread priority |
| `thread_block_enter` | `fun` | [`std.system.os.windows.thread.thread_block_enter`](thread.md#thread_block_enter) | install block as the calling thread's |
| `thread_exit_arm` | `fun` | [`std.system.os.windows.thread.thread_exit_arm`](thread.md#thread_exit_arm) | run f(arg) when the calling thread ends, through a fiber-local callback |
| `thread_block` | `fun` | [`std.system.os.windows.thread.thread_block`](thread.md#thread_block) | the calling thread's block, read from its TEB without a system call |
| `stack_bounds` | `fun` | [`std.system.os.windows.thread.stack_bounds`](thread.md#stack_bounds) | the calling thread's stack bounds, read from its TEB without a system call |
| `thread_exit_wipe` | `fun` | [`std.system.os.windows.thread.thread_exit_wipe`](thread.md#thread_exit_wipe) | wipe the calling thread's thread-local block as the thread ends |
| `thread_spawn` | `fun` | [`std.system.os.windows.thread.thread_spawn`](thread.md#thread_spawn) | create a thread with a retained native handle |
| `thread_join` | `fun` | [`std.system.os.windows.thread.thread_join`](thread.md#thread_join) | wait for a thread thread_spawn made to end and close its handle |
| `thread_detach` | `fun` | [`std.system.os.windows.thread.thread_detach`](thread.md#thread_detach) | close a spawned thread's handle and let it run on unjoined |
| `thread_current_id` | `fun` | [`std.system.os.windows.thread.thread_current_id`](thread.md#thread_current_id) | the calling thread's id |
| `thread_current_name` | `fun` | [`std.system.os.windows.thread.thread_current_name`](thread.md#thread_current_name) | the calling thread's description, which must be ASCII |
| `thread_wait` | `fun` | [`std.system.os.windows.thread.thread_wait`](thread.md#thread_wait) | block until the value at addr changes from expected |
| `thread_wait_until` | `fun` | [`std.system.os.windows.thread.thread_wait_until`](thread.md#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| `thread_wake` | `fun` | [`std.system.os.windows.thread.thread_wake`](thread.md#thread_wake) | wake one thread blocked on WaitOnAddress at addr |
| `thread_wake_all` | `fun` | [`std.system.os.windows.thread.thread_wake_all`](thread.md#thread_wake_all) | wake every thread blocked on WaitOnAddress at addr |
| `native_spelling` | `fun` | [`std.system.os.windows.utf16.native_spelling`](utf16.md#native_spelling) | a name in UTF-16 units spelled in UTF-8 through the one converter, not terminated: the byte count written, or measured when out is nil, EINVAL for a name with no UTF-8 spelling, or ERANGE when out is too small |
| `WatchSlot` | `rec` | [`std.system.os.windows.watch.WatchSlot`](watch.md#watchslot) | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| `WatchPort` | `rec` | [`std.system.os.windows.watch.WatchPort`](watch.md#watchport) | a watcher: an event every finished read signals and the slots reading, held by its caller at a fixed address from watch_open to watch_close |
| `watch_open` | `fun` | [`std.system.os.windows.watch.watch_open`](watch.md#watch_open) | open a watcher with no watches |
| `watch_leave` | `fun` | [`std.system.os.windows.watch.watch_leave`](watch.md#watch_leave) | take the watcher off a queue watch_attend put it on |
| `watch_close` | `fun` | [`std.system.os.windows.watch.watch_close`](watch.md#watch_close) | close a watcher, ending every watch added to it and leaving the queue it attends |
| `watch_waitable` | `fun` | [`std.system.os.windows.watch.watch_waitable`](watch.md#watch_waitable) | what a wait can watch beside others: signalled once a notice can be read |
| `watch_attend` | `fun` | [`std.system.os.windows.watch.watch_attend`](watch.md#watch_attend) | have queue's wait return once the watcher has a notice to read: a wait completion packet (windows 8 and later) makes the watcher's event a completion on the queue's port |
| `watch_add_native` | `fun` | [`std.system.os.windows.watch.watch_add_native`](watch.md#watch_add_native) | watch what a native name names against dirfd, as kind says |
| `watch_add` | `fun` | [`std.system.os.windows.watch.watch_add`](watch.md#watch_add) | watch_add_native for a UTF-8 path, converted once |
| `watch_drop` | `fun` | [`std.system.os.windows.watch.watch_drop`](watch.md#watch_drop) | end a watch, whose slot its caller may then release |
| `watch_read` | `fun` | [`std.system.os.windows.watch.watch_read`](watch.md#watch_read) | read the notices waiting, without waiting for one |

