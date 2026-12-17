[std](../../README.md) / [system](../README.md) / [os](README.md) / **windows**

# std.system.os.windows

windows OS interface with ISA dispatch

forwards the complete surface from the selected ISA backend.
consumers who need windows-specific functionality import this module
directly rather than going through std.system.os.

Source: [`src/system/os/windows.mach`](../../../../src/system/os/windows.mach)

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `stat_t` | `rec` | [`std.system.os.windows.shared.stat_t`](windows/shared.md#stat_t) | kernel ABI types |
| `timespec` | `rec` | [`std.system.os.windows.shared.timespec`](windows/shared.md#timespec) | a time as clock_gettime reports it |
| `DirectoryCursor` | `rec` | [`std.system.os.windows.shared.DirectoryCursor`](windows/shared.md#directorycursor) | the current entry's units are kept, terminated, just past the native area, and its UTF-8 spelling past them |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `NativeEntry` | `rec` | [`std.system.os.shared.NativeEntry`](shared.md#nativeentry) | a directory entry in native units, borrowed until the next cursor operation like a DirectoryEntry |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `separator` | `val` | [`std.system.os.windows.shared.separator`](windows/shared.md#constants) | path |
| `STDIN_FD` | `val` | [`std.system.os.windows.shared.STDIN_FD`](windows/shared.md#constants) | constants |
| `STDOUT_FD` | `val` | [`std.system.os.windows.shared.STDOUT_FD`](windows/shared.md#constants) |  |
| `STDERR_FD` | `val` | [`std.system.os.windows.shared.STDERR_FD`](windows/shared.md#constants) |  |
| `O_RDONLY` | `val` | [`std.system.os.windows.shared.O_RDONLY`](windows/shared.md#constants) |  |
| `O_WRONLY` | `val` | [`std.system.os.windows.shared.O_WRONLY`](windows/shared.md#constants) |  |
| `O_RDWR` | `val` | [`std.system.os.windows.shared.O_RDWR`](windows/shared.md#constants) |  |
| `O_CREAT` | `val` | [`std.system.os.windows.shared.O_CREAT`](windows/shared.md#constants) |  |
| `O_EXCL` | `val` | [`std.system.os.windows.shared.O_EXCL`](windows/shared.md#constants) |  |
| `O_TRUNC` | `val` | [`std.system.os.windows.shared.O_TRUNC`](windows/shared.md#constants) |  |
| `O_APPEND` | `val` | [`std.system.os.windows.shared.O_APPEND`](windows/shared.md#constants) |  |
| `O_DIRECTORY` | `val` | [`std.system.os.windows.shared.O_DIRECTORY`](windows/shared.md#constants) |  |
| `AT_FDCWD` | `val` | [`std.system.os.windows.shared.AT_FDCWD`](windows/shared.md#constants) |  |
| `AT_SYMLINK_NOFOLLOW` | `val` | [`std.system.os.windows.shared.AT_SYMLINK_NOFOLLOW`](windows/shared.md#constants) |  |
| `AT_REMOVEDIR` | `val` | [`std.system.os.windows.shared.AT_REMOVEDIR`](windows/shared.md#constants) |  |
| `LOCK_SH` | `val` | [`std.system.os.windows.shared.LOCK_SH`](windows/shared.md#constants) | advisory file-lock operations |
| `LOCK_EX` | `val` | [`std.system.os.windows.shared.LOCK_EX`](windows/shared.md#constants) |  |
| `LOCK_NB` | `val` | [`std.system.os.windows.shared.LOCK_NB`](windows/shared.md#constants) |  |
| `LOCK_UN` | `val` | [`std.system.os.windows.shared.LOCK_UN`](windows/shared.md#constants) |  |
| `S_IFMT` | `val` | [`std.system.os.windows.shared.S_IFMT`](windows/shared.md#constants) |  |
| `S_IFDIR` | `val` | [`std.system.os.windows.shared.S_IFDIR`](windows/shared.md#constants) |  |
| `S_IFREG` | `val` | [`std.system.os.windows.shared.S_IFREG`](windows/shared.md#constants) |  |
| `S_IFLNK` | `val` | [`std.system.os.windows.shared.S_IFLNK`](windows/shared.md#constants) |  |
| `WNOHANG` | `val` | [`std.system.os.windows.shared.WNOHANG`](windows/shared.md#constants) |  |
| `WUNTRACED` | `val` | [`std.system.os.windows.shared.WUNTRACED`](windows/shared.md#constants) |  |
| `WCONTINUED` | `val` | [`std.system.os.windows.shared.WCONTINUED`](windows/shared.md#constants) |  |
| `CLOCK_REALTIME` | `val` | [`std.system.os.windows.shared.CLOCK_REALTIME`](windows/shared.md#constants) |  |
| `CLOCK_MONOTONIC` | `val` | [`std.system.os.windows.shared.CLOCK_MONOTONIC`](windows/shared.md#constants) |  |
| `EPERM` | `val` | [`std.system.os.windows.shared.EPERM`](windows/shared.md#constants) |  |
| `ENOENT` | `val` | [`std.system.os.windows.shared.ENOENT`](windows/shared.md#constants) |  |
| `ESRCH` | `val` | [`std.system.os.windows.shared.ESRCH`](windows/shared.md#constants) |  |
| `EINTR` | `val` | [`std.system.os.windows.shared.EINTR`](windows/shared.md#constants) |  |
| `EIO` | `val` | [`std.system.os.windows.shared.EIO`](windows/shared.md#constants) |  |
| `ENXIO` | `val` | [`std.system.os.windows.shared.ENXIO`](windows/shared.md#constants) |  |
| `E2BIG` | `val` | [`std.system.os.windows.shared.E2BIG`](windows/shared.md#constants) |  |
| `EBADF` | `val` | [`std.system.os.windows.shared.EBADF`](windows/shared.md#constants) |  |
| `ECHILD` | `val` | [`std.system.os.windows.shared.ECHILD`](windows/shared.md#constants) |  |
| `EAGAIN` | `val` | [`std.system.os.windows.shared.EAGAIN`](windows/shared.md#constants) |  |
| `ENOMEM` | `val` | [`std.system.os.windows.shared.ENOMEM`](windows/shared.md#constants) |  |
| `EACCES` | `val` | [`std.system.os.windows.shared.EACCES`](windows/shared.md#constants) |  |
| `EFAULT` | `val` | [`std.system.os.windows.shared.EFAULT`](windows/shared.md#constants) |  |
| `EBUSY` | `val` | [`std.system.os.windows.shared.EBUSY`](windows/shared.md#constants) |  |
| `EEXIST` | `val` | [`std.system.os.windows.shared.EEXIST`](windows/shared.md#constants) |  |
| `ENODEV` | `val` | [`std.system.os.windows.shared.ENODEV`](windows/shared.md#constants) |  |
| `ENOTDIR` | `val` | [`std.system.os.windows.shared.ENOTDIR`](windows/shared.md#constants) |  |
| `EISDIR` | `val` | [`std.system.os.windows.shared.EISDIR`](windows/shared.md#constants) |  |
| `EINVAL` | `val` | [`std.system.os.windows.shared.EINVAL`](windows/shared.md#constants) |  |
| `ENFILE` | `val` | [`std.system.os.windows.shared.ENFILE`](windows/shared.md#constants) |  |
| `EMFILE` | `val` | [`std.system.os.windows.shared.EMFILE`](windows/shared.md#constants) |  |
| `ETXTBSY` | `val` | [`std.system.os.windows.shared.ETXTBSY`](windows/shared.md#constants) |  |
| `ENOSPC` | `val` | [`std.system.os.windows.shared.ENOSPC`](windows/shared.md#constants) |  |
| `EROFS` | `val` | [`std.system.os.windows.shared.EROFS`](windows/shared.md#constants) |  |
| `EPIPE` | `val` | [`std.system.os.windows.shared.EPIPE`](windows/shared.md#constants) |  |
| `ENAMETOOLONG` | `val` | [`std.system.os.windows.shared.ENAMETOOLONG`](windows/shared.md#constants) |  |
| `ERANGE` | `val` | [`std.system.os.windows.shared.ERANGE`](windows/shared.md#constants) |  |
| `ENOTEMPTY` | `val` | [`std.system.os.windows.shared.ENOTEMPTY`](windows/shared.md#constants) |  |
| `ELOOP` | `val` | [`std.system.os.windows.shared.ELOOP`](windows/shared.md#constants) |  |
| `ENOTSUP` | `val` | [`std.system.os.windows.shared.ENOTSUP`](windows/shared.md#constants) |  |
| `EADDRINUSE` | `val` | [`std.system.os.windows.shared.EADDRINUSE`](windows/shared.md#constants) |  |
| `ENETUNREACH` | `val` | [`std.system.os.windows.shared.ENETUNREACH`](windows/shared.md#constants) |  |
| `ECONNABORTED` | `val` | [`std.system.os.windows.shared.ECONNABORTED`](windows/shared.md#constants) |  |
| `ECONNRESET` | `val` | [`std.system.os.windows.shared.ECONNRESET`](windows/shared.md#constants) |  |
| `ENOTCONN` | `val` | [`std.system.os.windows.shared.ENOTCONN`](windows/shared.md#constants) |  |
| `ETIMEDOUT` | `val` | [`std.system.os.windows.shared.ETIMEDOUT`](windows/shared.md#constants) |  |
| `ECONNREFUSED` | `val` | [`std.system.os.windows.shared.ECONNREFUSED`](windows/shared.md#constants) |  |
| `EHOSTUNREACH` | `val` | [`std.system.os.windows.shared.EHOSTUNREACH`](windows/shared.md#constants) |  |
| `ECANCELED` | `val` | [`std.system.os.windows.shared.ECANCELED`](windows/shared.md#constants) |  |
| `ENOTSOCK` | `val` | [`std.system.os.windows.shared.ENOTSOCK`](windows/shared.md#constants) |  |
| `EINTR_MAX_RETRIES` | `val` | [`std.system.os.windows.shared.EINTR_MAX_RETRIES`](windows/shared.md#constants) |  |
| `allocate` | `fun` | [`std.system.os.windows.shared.allocate`](windows/shared.md#allocate) | memory |
| `deallocate` | `fun` | [`std.system.os.windows.shared.deallocate`](windows/shared.md#deallocate) | release pages allocate returned |
| `reserve` | `fun` | [`std.system.os.windows.shared.reserve`](windows/shared.md#reserve) | reserve address space with nothing committed, for commit to make usable a piece at a time |
| `commit` | `fun` | [`std.system.os.windows.shared.commit`](windows/shared.md#commit) | commit reserved pages read-write, charged against the commit limit |
| `reallocate` | `fun` | [`std.system.os.windows.shared.reallocate`](windows/shared.md#reallocate) | move an allocation into fresh pages of a new size, copying what fits |
| `grow` | `fun` | [`std.system.os.windows.shared.grow`](windows/shared.md#grow) | grow a mapping in place by committing its reservation past it, never moved |
| `heap_region_base` | `fun` | [`std.system.os.windows.shared.heap_region_base`](windows/shared.md#heap_region_base) | the current end of the heap region, reserving the region on first use |
| `heap_region_extend` | `fun` | [`std.system.os.windows.shared.heap_region_extend`](windows/shared.md#heap_region_extend) | commit the heap region up to addr |
| `protect` | `fun` | [`std.system.os.windows.shared.protect`](windows/shared.md#protect) | change the protection of a range of pages |
| `lock` | `fun` | [`std.system.os.windows.shared.lock`](windows/shared.md#lock) | keep a range of pages resident with VirtualLock, growing the process working set when the default quota is reached |
| `unlock` | `fun` | [`std.system.os.windows.shared.unlock`](windows/shared.md#unlock) | release a range lock took |
| `advise` | `fun` | [`std.system.os.windows.shared.advise`](windows/shared.md#advise) | accept a memory usage hint, which windows does not act on |
| `page_size` | `fun` | [`std.system.os.windows.shared.page_size`](windows/shared.md#page_size) | the page size, a fixed 4096 |
| `map_alignment` | `fun` | [`std.system.os.windows.shared.map_alignment`](windows/shared.md#map_alignment) | the alignment map_file requires of an offset, the 64 KiB allocation granularity MapViewOfFile demands |
| `map_file` | `fun` | [`std.system.os.windows.shared.map_file`](windows/shared.md#map_file) | map a file descriptor into memory via CreateFileMapping + MapViewOfFile |
| `sync_file` | `fun` | [`std.system.os.windows.shared.sync_file`](windows/shared.md#sync_file) | flush a memory-mapped region to its backing file via FlushViewOfFile |
| `unmap_file` | `fun` | [`std.system.os.windows.shared.unmap_file`](windows/shared.md#unmap_file) | unmap a view map_file returned |
| `read` | `fun` | [`std.system.os.windows.shared.read`](windows/shared.md#read) | filesystem |
| `write` | `fun` | [`std.system.os.windows.shared.write`](windows/shared.md#write) | write up to count bytes at the file pointer |
| `write_vector` | `fun` | [`std.system.os.windows.shared.write_vector`](windows/shared.md#write_vector) | write several buffers in order: windows has no gather write for consoles and pipes, so the pieces are joined in a stack buffer and each full buffer is one write, a long piece taking as many as it fills |
| `read_at` | `fun` | [`std.system.os.windows.shared.read_at`](windows/shared.md#read_at) | read at an offset without moving the descriptor's file pointer |
| `write_at` | `fun` | [`std.system.os.windows.shared.write_at`](windows/shared.md#write_at) | write at an offset without moving the descriptor's file pointer |
| `open` | `fun` | [`std.system.os.windows.shared.open`](windows/shared.md#open) | open_native for a UTF-8 path, converted once |
| `open_native` | `fun` | [`std.system.os.windows.shared.open_native`](windows/shared.md#open_native) | open a nul-terminated UTF-16 path as given: the units reach the W APIs unchanged, so a name holding an unpaired surrogate opens what it names |
| `native_path` | `fun` | [`std.system.os.windows.shared.native_path`](windows/shared.md#native_path) | convert a UTF-8 path once into an owned native path, as every UTF-8 primitive does, for a caller that walks the name itself |
| `native_path_release` | `fun` | [`std.system.os.windows.shared.native_path_release`](windows/shared.md#native_path_release) | release what native_path or confined_path converted, leaving path empty |
| `native_spelling` | `fun` | [`std.system.os.windows.shared.native_spelling`](windows/shared.md#native_spelling) | a name in UTF-16 units spelled in UTF-8 through the one converter, not terminated: the byte count written, or measured when out is nil, EINVAL for a name with no UTF-8 spelling, or ERANGE when out is too small |
| `confined_path` | `fun` | [`std.system.os.windows.shared.confined_path`](windows/shared.md#confined_path) | a confined path, walked a component at a time, converted once: a path over the converter's limit is ENAMETOOLONG, as each of its components would be |
| `open_root_utf8` | `fun` | [`std.system.os.windows.shared.open_root_utf8`](windows/shared.md#open_root_utf8) | open_root_native for a UTF-8 path, converted once |
| `open_root_native` | `fun` | [`std.system.os.windows.shared.open_root_native`](windows/shared.md#open_root_native) | open a directory by a wide path, resolved by the W API |
| `open_relative_utf8` | `fun` | [`std.system.os.windows.shared.open_relative_utf8`](windows/shared.md#open_relative_utf8) | open one utf-8 component from a pinned directory descriptor |
| `open_relative_native` | `fun` | [`std.system.os.windows.shared.open_relative_native`](windows/shared.md#open_relative_native) | open one wide component from a pinned directory descriptor |
| `make_dir_utf8` | `fun` | [`std.system.os.windows.shared.make_dir_utf8`](windows/shared.md#make_dir_utf8) | make a directory at a UTF-8 path with mode 0o777, which keeps the inherited access control |
| `remove_file_utf8` | `fun` | [`std.system.os.windows.shared.remove_file_utf8`](windows/shared.md#remove_file_utf8) | delete the file a UTF-8 path names, through DeleteFileW |
| `remove_dir_utf8` | `fun` | [`std.system.os.windows.shared.remove_dir_utf8`](windows/shared.md#remove_dir_utf8) | remove the empty directory a UTF-8 path names, through RemoveDirectoryW |
| `close` | `fun` | [`std.system.os.windows.shared.close`](windows/shared.md#close) | close a descriptor and its handle |
| `sync_fd` | `fun` | [`std.system.os.windows.shared.sync_fd`](windows/shared.md#sync_fd) | flush file data or ntfs directory metadata through the pinned object other windows filesystems cannot certify directory persistence and return enotsup |
| `stat` | `fun` | [`std.system.os.windows.shared.stat`](windows/shared.md#stat) | read the metadata of the object fd holds |
| `set_mode` | `fun` | [`std.system.os.windows.shared.set_mode`](windows/shared.md#set_mode) | an owner-only mode is enforced with a protected dacl granting only the current user, who also becomes the owner |
| `set_mode_at` | `fun` | [`std.system.os.windows.shared.set_mode_at`](windows/shared.md#set_mode_at) | the same mapping as set_mode, for the object named relative to dirfd |
| `set_mode_at_native` | `fun` | [`std.system.os.windows.shared.set_mode_at_native`](windows/shared.md#set_mode_at_native) | set_mode_at for a nul-terminated UTF-16 name, the units unchanged |
| `file_identity` | `fun` | [`std.system.os.windows.shared.file_identity`](windows/shared.md#file_identity) | the identity of the object fd holds, as handle_identity takes it |
| `handle_identity` | `fun` | [`std.system.os.windows.shared.handle_identity`](windows/shared.md#handle_identity) | the identity of the object a native handle holds |
| `identity_at` | `fun` | [`std.system.os.windows.shared.identity_at`](windows/shared.md#identity_at) | identity_at_native for a UTF-8 path, converted once |
| `identity_at_native` | `fun` | [`std.system.os.windows.shared.identity_at_native`](windows/shared.md#identity_at_native) | identity_at for a nul-terminated UTF-16 name, the units unchanged |
| `retain_identity_at` | `fun` | [`std.system.os.windows.shared.retain_identity_at`](windows/shared.md#retain_identity_at) | retain_identity_at_native for a UTF-8 path, converted once |
| `retain_identity_at_native` | `fun` | [`std.system.os.windows.shared.retain_identity_at_native`](windows/shared.md#retain_identity_at_native) | retain_identity_at for a nul-terminated UTF-16 name, the units unchanged |
| `publication_capabilities` | `fun` | [`std.system.os.windows.shared.publication_capabilities`](windows/shared.md#publication_capabilities) | the publication guarantees the volume holding fd gives: all three on a local ntfs volume with posix unlink and rename, claims alone on another local ntfs or refs volume, and none on a remote or other volume |
| `stat_path` | `fun` | [`std.system.os.windows.shared.stat_path`](windows/shared.md#stat_path) | stat_path_native for a UTF-8 path, converted once |
| `stat_path_native` | `fun` | [`std.system.os.windows.shared.stat_path_native`](windows/shared.md#stat_path_native) | stat_path for a nul-terminated UTF-16 name, the units unchanged |
| `stat_mode` | `fun` | [`std.system.os.windows.shared.stat_mode`](windows/shared.md#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| `stat_birth` | `fun` | [`std.system.os.windows.shared.stat_birth`](windows/shared.md#stat_birth) | the birth time of a stat record, which stat fills from ftCreationTime |
| `unlink` | `fun` | [`std.system.os.windows.shared.unlink`](windows/shared.md#unlink) | unlink_native for a UTF-8 path, converted once |
| `unlink_native` | `fun` | [`std.system.os.windows.shared.unlink_native`](windows/shared.md#unlink_native) | remove a nul-terminated UTF-16 path as given, the units unchanged |
| `unlink_force` | `fun` | [`std.system.os.windows.shared.unlink_force`](windows/shared.md#unlink_force) | unlink a UTF-8 path relative to a directory descriptor, overriding the read-only attribute where the volume has posix delete semantics |
| `unlink_force_native` | `fun` | [`std.system.os.windows.shared.unlink_force_native`](windows/shared.md#unlink_force_native) | unlink_force for a nul-terminated UTF-16 name, the units unchanged |
| `rename` | `fun` | [`std.system.os.windows.shared.rename`](windows/shared.md#rename) | rename_native for UTF-8 paths, each converted once |
| `rename_native` | `fun` | [`std.system.os.windows.shared.rename_native`](windows/shared.md#rename_native) | rename for nul-terminated UTF-16 names, the units unchanged |
| `rename_relative_utf8` | `fun` | [`std.system.os.windows.shared.rename_relative_utf8`](windows/shared.md#rename_relative_utf8) | rename_relative_native for UTF-8 components, each converted once |
| `rename_relative_native` | `fun` | [`std.system.os.windows.shared.rename_relative_native`](windows/shared.md#rename_relative_native) | rename one wide component to another between pinned directory descriptors |
| `symlink` | `fun` | [`std.system.os.windows.shared.symlink`](windows/shared.md#symlink) | relative targets remain relative, with native separators in the reparse data |
| `symlink_native` | `fun` | [`std.system.os.windows.shared.symlink_native`](windows/shared.md#symlink_native) | symlink for nul-terminated UTF-16 names, the units unchanged |
| `make_dir` | `fun` | [`std.system.os.windows.shared.make_dir`](windows/shared.md#make_dir) | make_dir_native for a UTF-8 path, converted once |
| `make_dir_native` | `fun` | [`std.system.os.windows.shared.make_dir_native`](windows/shared.md#make_dir_native) | make_dir for a nul-terminated UTF-16 name, the units unchanged |
| `directory_init` | `fun` | [`std.system.os.windows.shared.directory_init`](windows/shared.md#directory_init) | fd and its aliases lend exclusive enumeration and seek access until close |
| `directory_next` | `fun` | [`std.system.os.windows.shared.directory_next`](windows/shared.md#directory_next) | the next entry spelled in UTF-8, converted once from the native entry |
| `directory_next_native` | `fun` | [`std.system.os.windows.shared.directory_next_native`](windows/shared.md#directory_next_native) | the next entry in UTF-16 units as the kernel gives it, so a name holding an unpaired surrogate is yielded like any other |
| `directory_refused_native` | `fun` | [`std.system.os.windows.shared.directory_refused_native`](windows/shared.md#directory_refused_native) | the entry the last directory_next refused for having no UTF-8 spelling, in native units and borrowed like an entry: 1 with out filled, or 0 when the last call refused nothing |
| `directory_dnit` | `fun` | [`std.system.os.windows.shared.directory_dnit`](windows/shared.md#directory_dnit) | consumes the owner, including when native release reports failure |
| `access` | `fun` | [`std.system.os.windows.shared.access`](windows/shared.md#access) | check a UTF-8 path relative to dirfd by reading it as stat_path does |
| `access_native` | `fun` | [`std.system.os.windows.shared.access_native`](windows/shared.md#access_native) | access for a nul-terminated UTF-16 name, the units unchanged |
| `seek` | `fun` | [`std.system.os.windows.shared.seek`](windows/shared.md#seek) | move a descriptor's file pointer, or rewind a directory's listing |
| `lock_fd` | `fun` | [`std.system.os.windows.shared.lock_fd`](windows/shared.md#lock_fd) | lock_fd: take or release an advisory whole-file lock on an open descriptor |
| `terminate` | `fun` | [`std.system.os.windows.shared.terminate`](windows/shared.md#terminate) | process |
| `abort` | `fun` | [`std.system.os.windows.shared.abort`](windows/shared.md#abort) | end the process with exit code 255, never returning |
| `terminate_child` | `fun` | [`std.system.os.windows.shared.terminate_child`](windows/shared.md#terminate_child) | forcefully stop a spawned child without reaping it |
| `terminate_group` | `fun` | [`std.system.os.windows.shared.terminate_group`](windows/shared.md#terminate_group) | terminate every process in a group's job without reaping its child |
| `probe_group` | `fun` | [`std.system.os.windows.shared.probe_group`](windows/shared.md#probe_group) | whether any process is left in a group's job |
| `process_watch` | `fun` | [`std.system.os.windows.shared.process_watch`](windows/shared.md#process_watch) | make the end of the tracked child `pid` a completion on `queue`, so the queue's wait returns once the child ends: a wait completion packet associated with the child's handle (windows 8 and later) carries `context` as its overlapped pointer |
| `process_unwatch` | `fun` | [`std.system.os.windows.shared.process_unwatch`](windows/shared.md#process_unwatch) | release a watch process_watch made, whether or not it fired, removing a completion it queued and nobody took |
| `spawn` | `fun` | [`std.system.os.windows.shared.spawn`](windows/shared.md#spawn) | create a child process running the given program |
| `spawn_grouped` | `fun` | [`std.system.os.windows.shared.spawn_grouped`](windows/shared.md#spawn_grouped) | create a child process running the given program, placed in its own new job object (see spawn_redirected_in_grouped) |
| `spawn_in` | `fun` | [`std.system.os.windows.shared.spawn_in`](windows/shared.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_redirected` | `fun` | [`std.system.os.windows.shared.spawn_redirected`](windows/shared.md#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors (-1 inherits the parent's stream) |
| `spawn_redirected_grouped` | `fun` | [`std.system.os.windows.shared.spawn_redirected_grouped`](windows/shared.md#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed in its own new job object (see spawn_redirected_in_grouped) |
| `spawn_redirected_in` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in`](windows/shared.md#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| `spawn_redirected_in_grouped` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in_grouped`](windows/shared.md#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object (process group) |
| `spawn_redirected_in_detached` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in_detached`](windows/shared.md#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object with no console |
| `spawn_native` | `fun` | [`std.system.os.windows.shared.spawn_native`](windows/shared.md#spawn_native) | spawn as spawn does, from an executable and arguments in UTF-16 |
| `spawn_in_native` | `fun` | [`std.system.os.windows.shared.spawn_in_native`](windows/shared.md#spawn_in_native) | spawn as spawn_in does, from an executable, arguments and directory in UTF-16 |
| `spawn_redirected_native` | `fun` | [`std.system.os.windows.shared.spawn_redirected_native`](windows/shared.md#spawn_redirected_native) | spawn as spawn_redirected does, from an executable and arguments in UTF-16 |
| `spawn_redirected_in_native` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in_native`](windows/shared.md#spawn_redirected_in_native) | spawn as spawn_redirected_in does, from nul-terminated UTF-16 given as is |
| `spawn_redirected_in_grouped_native` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in_grouped_native`](windows/shared.md#spawn_redirected_in_grouped_native) | spawn as spawn_redirected_in_grouped does, from nul-terminated UTF-16 given as is |
| `spawn_redirected_in_detached_native` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in_detached_native`](windows/shared.md#spawn_redirected_in_detached_native) | spawn as spawn_redirected_in_detached does, from nul-terminated UTF-16 given as is |
| `spawn_command_line` | `fun` | [`std.system.os.windows.shared.spawn_command_line`](windows/shared.md#spawn_command_line) | spawn a program from a verbatim native command line, inheriting the streams |
| `getpid` | `fun` | [`std.system.os.windows.shared.getpid`](windows/shared.md#getpid) | return the current process ID |
| `pipe` | `fun` | [`std.system.os.windows.shared.pipe`](windows/shared.md#pipe) | create a unidirectional pipe |
| `ignore_sigpipe` | `fun` | [`std.system.os.windows.shared.ignore_sigpipe`](windows/shared.md#ignore_sigpipe) | ignore SIGPIPE for this process |
| `sleep` | `fun` | [`std.system.os.windows.shared.sleep`](windows/shared.md#sleep) | suspend execution for the given number of nanoseconds |
| `cpu_count` | `fun` | [`std.system.os.windows.shared.cpu_count`](windows/shared.md#cpu_count) | the number of CPUs available to this process |
| `cpu_features` | `fun` | [`std.system.os.windows.shared.cpu_features`](windows/shared.md#cpu_features) | the running processor's instruction-set extensions |
| `cpu_dit` | `fun` | [`std.system.os.windows.shared.cpu_dit`](windows/shared.md#cpu_dit) | windows offers no way to set the data-independent-timing mode |
| `thread_affinity` | `fun` | [`std.system.os.windows.shared.thread_affinity`](windows/shared.md#thread_affinity) | read the calling thread's CPU affinity, as global CPU indices |
| `set_thread_affinity` | `fun` | [`std.system.os.windows.shared.set_thread_affinity`](windows/shared.md#set_thread_affinity) | pin the calling thread to the CPUs set in words |
| `thread_priority` | `fun` | [`std.system.os.windows.shared.thread_priority`](windows/shared.md#thread_priority) | the calling thread's priority level |
| `set_thread_priority` | `fun` | [`std.system.os.windows.shared.set_thread_priority`](windows/shared.md#set_thread_priority) | move the calling thread to a priority level by its thread priority |
| `getcwd` | `fun` | [`std.system.os.windows.shared.getcwd`](windows/shared.md#getcwd) | get the current working directory |
| `getcwd_native` | `fun` | [`std.system.os.windows.shared.getcwd_native`](windows/shared.md#getcwd_native) | getcwd in UTF-16 units, as the W API gives the path: a directory whose path holds an unpaired surrogate is reported as it is |
| `executable_path` | `fun` | [`std.system.os.windows.shared.executable_path`](windows/shared.md#executable_path) | get the absolute path of the running executable in UTF-8 |
| `executable_path_native` | `fun` | [`std.system.os.windows.shared.executable_path_native`](windows/shared.md#executable_path_native) | get the absolute path of the running executable in UTF-16 units, as GetModuleFileNameW gives it: a path that holds an unpaired surrogate is reported as it is |
| `known_folder` | `fun` | [`std.system.os.windows.shared.known_folder`](windows/shared.md#known_folder) | a known folder's path in UTF-8, as SHGetKnownFolderPath gives it for the current user |
| `getenv` | `fun` | [`std.system.os.windows.shared.getenv`](windows/shared.md#getenv) | look up an environment variable by name |
| `getenv_native` | `fun` | [`std.system.os.windows.shared.getenv_native`](windows/shared.md#getenv_native) | getenv in UTF-16 units: the value is read with GetEnvironmentVariableW and not converted, so one holding an unpaired surrogate reads as it is |
| `environment_name_compare` | `fun` | [`std.system.os.windows.shared.environment_name_compare`](windows/shared.md#environment_name_compare) | compare complete UTF-8 names, each converted once and compared as environment_name_compare_native compares their units |
| `environment_name_compare_native` | `fun` | [`std.system.os.windows.shared.environment_name_compare_native`](windows/shared.md#environment_name_compare_native) | compare complete names in UTF-16 units as given, with the operating system's ordinal case table and no conversion, so unpaired surrogates compare as units |
| `last_error` | `fun` | [`std.system.os.windows.shared.last_error`](windows/shared.md#last_error) | the calling thread's last Win32 error as a negated POSIX errno, for a consumer that binds a kernel32 call of its own (std.terminal.windows) |
| `native_handle` | `fun` | [`std.system.os.windows.shared.native_handle`](windows/shared.md#native_handle) | the native handle behind one of std's descriptors, for a kernel32 call that takes a HANDLE, such as a console mode query on os.stdout() |
| `temp_dir` | `fun` | [`std.system.os.windows.shared.temp_dir`](windows/shared.md#temp_dir) | resolve the directory designated for temporary files |
| `temp_dir_native` | `fun` | [`std.system.os.windows.shared.temp_dir_native`](windows/shared.md#temp_dir_native) | temp_dir in UTF-16 units, under the same truncation contract with cap in units |
| `environ_native` | `fun` | [`std.system.os.windows.shared.environ_native`](windows/shared.md#environ_native) | captures the block once as UTF-16 entries, unconverted, and skips hidden drive-current-directory names |
| `wait` | `fun` | [`std.system.os.windows.shared.wait`](windows/shared.md#wait) | wait for a tracked child to end and reap it |
| `wait_pid` | `fun` | [`std.system.os.windows.shared.wait_pid`](windows/shared.md#wait_pid) | wait with no resource usage |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](shared.md#memorylimit) | the locked-memory limit in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](shared.md#constants) | a limit with no bound |
| `open_file_limit` | `fun` | [`std.system.os.windows.shared.open_file_limit`](windows/shared.md#open_file_limit) | windows has no settable per-process descriptor limit: handles are bounded by kernel memory, so neither query nor set has a faithful answer |
| `set_open_file_limit` | `fun` | [`std.system.os.windows.shared.set_open_file_limit`](windows/shared.md#set_open_file_limit) | windows has no settable descriptor limit |
| `locked_memory_limit` | `fun` | [`std.system.os.windows.shared.locked_memory_limit`](windows/shared.md#locked_memory_limit) | windows bounds VirtualLock by process working set rather than a fixed rlimit |
| `ProcessWaitError` | `rec` | [`std.system.os.shared.ProcessWaitError`](shared.md#processwaiterror) | why a process wait or the release of a child's handle failed |
| `WaitResult` | `rec` | [`std.system.os.shared.WaitResult`](shared.md#waitresult) | pid is positive for an observation, zero for no event or an error |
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
| `AF_INET` | `val` | [`std.system.os.windows.shared.AF_INET`](windows/shared.md#constants) | sockets |
| `AF_INET6` | `val` | [`std.system.os.windows.shared.AF_INET6`](windows/shared.md#constants) |  |
| `SOCK_STREAM` | `val` | [`std.system.os.windows.shared.SOCK_STREAM`](windows/shared.md#constants) |  |
| `SOCK_DGRAM` | `val` | [`std.system.os.windows.shared.SOCK_DGRAM`](windows/shared.md#constants) |  |
| `SOL_SOCKET` | `val` | [`std.system.os.windows.shared.SOL_SOCKET`](windows/shared.md#constants) |  |
| `SO_UNSUPPORTED` | `val` | [`std.system.os.windows.shared.SO_UNSUPPORTED`](windows/shared.md#constants) |  |
| `SO_REUSEADDR` | `val` | [`std.system.os.windows.shared.SO_REUSEADDR`](windows/shared.md#constants) |  |
| `SO_REUSEPORT` | `val` | [`std.system.os.windows.shared.SO_REUSEPORT`](windows/shared.md#constants) |  |
| `SO_EXCLUSIVEADDRUSE` | `val` | [`std.system.os.windows.shared.SO_EXCLUSIVEADDRUSE`](windows/shared.md#constants) |  |
| `SO_KEEPALIVE` | `val` | [`std.system.os.windows.shared.SO_KEEPALIVE`](windows/shared.md#constants) |  |
| `SO_SNDBUF` | `val` | [`std.system.os.windows.shared.SO_SNDBUF`](windows/shared.md#constants) |  |
| `SO_RCVBUF` | `val` | [`std.system.os.windows.shared.SO_RCVBUF`](windows/shared.md#constants) |  |
| `SO_LINGER` | `val` | [`std.system.os.windows.shared.SO_LINGER`](windows/shared.md#constants) |  |
| `SO_RCVTIMEO` | `val` | [`std.system.os.windows.shared.SO_RCVTIMEO`](windows/shared.md#constants) |  |
| `IPPROTO_IP` | `val` | [`std.system.os.windows.shared.IPPROTO_IP`](windows/shared.md#constants) |  |
| `IPPROTO_TCP` | `val` | [`std.system.os.windows.shared.IPPROTO_TCP`](windows/shared.md#constants) |  |
| `IPPROTO_IPV6` | `val` | [`std.system.os.windows.shared.IPPROTO_IPV6`](windows/shared.md#constants) |  |
| `IP_TOS` | `val` | [`std.system.os.windows.shared.IP_TOS`](windows/shared.md#constants) |  |
| `IPV6_V6ONLY` | `val` | [`std.system.os.windows.shared.IPV6_V6ONLY`](windows/shared.md#constants) |  |
| `IPV6_TCLASS` | `val` | [`std.system.os.windows.shared.IPV6_TCLASS`](windows/shared.md#constants) |  |
| `TCP_NODELAY` | `val` | [`std.system.os.windows.shared.TCP_NODELAY`](windows/shared.md#constants) |  |
| `TCP_KEEPIDLE` | `val` | [`std.system.os.windows.shared.TCP_KEEPIDLE`](windows/shared.md#constants) |  |
| `TCP_KEEPINTVL` | `val` | [`std.system.os.windows.shared.TCP_KEEPINTVL`](windows/shared.md#constants) |  |
| `TCP_KEEPCNT` | `val` | [`std.system.os.windows.shared.TCP_KEEPCNT`](windows/shared.md#constants) |  |
| `TCP_FASTOPEN` | `val` | [`std.system.os.windows.shared.TCP_FASTOPEN`](windows/shared.md#constants) |  |
| `SHUT_RD` | `val` | [`std.system.os.windows.shared.SHUT_RD`](windows/shared.md#constants) |  |
| `SHUT_WR` | `val` | [`std.system.os.windows.shared.SHUT_WR`](windows/shared.md#constants) |  |
| `SHUT_RDWR` | `val` | [`std.system.os.windows.shared.SHUT_RDWR`](windows/shared.md#constants) |  |
| `SOCKADDR_IN_SIZE` | `val` | [`std.system.os.windows.shared.SOCKADDR_IN_SIZE`](windows/shared.md#constants) |  |
| `SOCKADDR_IN6_SIZE` | `val` | [`std.system.os.windows.shared.SOCKADDR_IN6_SIZE`](windows/shared.md#constants) |  |
| `SOCKADDR_STORAGE_SIZE` | `val` | [`std.system.os.windows.shared.SOCKADDR_STORAGE_SIZE`](windows/shared.md#constants) |  |
| `sock_send` | `fun` | [`std.system.os.windows.shared.sock_send`](windows/shared.md#sock_send) | send up to len bytes on a connected socket |
| `sock_recv` | `fun` | [`std.system.os.windows.shared.sock_recv`](windows/shared.md#sock_recv) | receive up to len bytes from a connected socket |
| `sock_close` | `fun` | [`std.system.os.windows.shared.sock_close`](windows/shared.md#sock_close) | close a socket |
| `sock_create` | `fun` | [`std.system.os.windows.shared.sock_create`](windows/shared.md#sock_create) | sock_create_flags for a blocking, non-inheritable socket |
| `sock_create_flags` | `fun` | [`std.system.os.windows.shared.sock_create_flags`](windows/shared.md#sock_create_flags) | create an overlapped socket |
| `sock_bind` | `fun` | [`std.system.os.windows.shared.sock_bind`](windows/shared.md#sock_bind) | bind a socket to an address |
| `sock_listen` | `fun` | [`std.system.os.windows.shared.sock_listen`](windows/shared.md#sock_listen) | mark a bound socket as listening |
| `sock_accept` | `fun` | [`std.system.os.windows.shared.sock_accept`](windows/shared.md#sock_accept) | sock_accept_flags for a blocking, non-inheritable socket |
| `sock_accept_flags` | `fun` | [`std.system.os.windows.shared.sock_accept_flags`](windows/shared.md#sock_accept_flags) | accept a connection on a listening socket |
| `sock_connect` | `fun` | [`std.system.os.windows.shared.sock_connect`](windows/shared.md#sock_connect) | connect a socket to an address |
| `sock_sendto` | `fun` | [`std.system.os.windows.shared.sock_sendto`](windows/shared.md#sock_sendto) | send a datagram to an address |
| `sock_recvfrom` | `fun` | [`std.system.os.windows.shared.sock_recvfrom`](windows/shared.md#sock_recvfrom) | receive a datagram and its sender's address |
| `sock_shutdown` | `fun` | [`std.system.os.windows.shared.sock_shutdown`](windows/shared.md#sock_shutdown) | shut down one or both directions of a socket |
| `sock_setopt` | `fun` | [`std.system.os.windows.shared.sock_setopt`](windows/shared.md#sock_setopt) | set a socket option |
| `sock_getopt` | `fun` | [`std.system.os.windows.shared.sock_getopt`](windows/shared.md#sock_getopt) | read a socket option |
| `sock_local_addr` | `fun` | [`std.system.os.windows.shared.sock_local_addr`](windows/shared.md#sock_local_addr) | the address a socket is bound to |
| `sock_remote_addr` | `fun` | [`std.system.os.windows.shared.sock_remote_addr`](windows/shared.md#sock_remote_addr) | the address of a socket's peer |
| `sock_inheritable` | `fun` | [`std.system.os.windows.shared.sock_inheritable`](windows/shared.md#sock_inheritable) | whether child processes inherit a socket |
| `sock_set_nonblocking` | `fun` | [`std.system.os.windows.shared.sock_set_nonblocking`](windows/shared.md#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| `sock_connect_begin` | `fun` | [`std.system.os.windows.shared.sock_connect_begin`](windows/shared.md#sock_connect_begin) | start a connect on a nonblocking socket |
| `sock_connect_poll` | `fun` | [`std.system.os.windows.shared.sock_connect_poll`](windows/shared.md#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| `CONNECT_PENDING` | `val` | [`std.system.os.windows.shared.CONNECT_PENDING`](windows/shared.md#constants) | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `local_endpoint_identity` | `fun` | [`std.system.os.windows.shared.local_endpoint_identity`](windows/shared.md#local_endpoint_identity) | the volume and file index of the AF_UNIX socket a UTF-8 path names |
| `local_endpoint_path` | `fun` | [`std.system.os.windows.shared.local_endpoint_path`](windows/shared.md#local_endpoint_path) | the sun_path bytes of a nul-terminated UTF-16 socket path, converted once |
| `IO_EVENT_READ` | `val` | [`std.system.os.windows.shared.IO_EVENT_READ`](windows/shared.md#constants) |  |
| `IO_EVENT_WRITE` | `val` | [`std.system.os.windows.shared.IO_EVENT_WRITE`](windows/shared.md#constants) |  |
| `IO_EVENT_ERROR` | `val` | [`std.system.os.windows.shared.IO_EVENT_ERROR`](windows/shared.md#constants) |  |
| `IO_EVENT_HANGUP` | `val` | [`std.system.os.windows.shared.IO_EVENT_HANGUP`](windows/shared.md#constants) |  |
| `IO_EVENT_WAKE` | `val` | [`std.system.os.windows.shared.IO_EVENT_WAKE`](windows/shared.md#constants) |  |
| `IoCompletion` | `rec` | [`std.system.os.windows.shared.IoCompletion`](windows/shared.md#iocompletion) | source: the id of the source that registered the context, 0 for a wake |
| `io_queue_create` | `fun` | [`std.system.os.windows.shared.io_queue_create`](windows/shared.md#io_queue_create) | create an io completion port for queue |
| `io_queue_attach` | `fun` | [`std.system.os.windows.shared.io_queue_attach`](windows/shared.md#io_queue_attach) | every completion for resource reports source |
| `io_queue_detach` | `fun` | [`std.system.os.windows.shared.io_queue_detach`](windows/shared.md#io_queue_detach) | resource leaves the completion port it is attached to, so another queue can attach it |
| `io_queue_poll` | `fun` | [`std.system.os.windows.shared.io_queue_poll`](windows/shared.md#io_queue_poll) | context is the stable OVERLAPPED address, flags carries transferred bytes and source comes from the completion key |
| `io_queue_restore` | `fun` | [`std.system.os.windows.shared.io_queue_restore`](windows/shared.md#io_queue_restore) | move one dequeued packet to the tail without changing its portable status |
| `io_queue_wait` | `fun` | [`std.system.os.windows.shared.io_queue_wait`](windows/shared.md#io_queue_wait) | take one completion and discard it |
| `io_queue_wake` | `fun` | [`std.system.os.windows.shared.io_queue_wake`](windows/shared.md#io_queue_wake) | nil is invalid use and a closed queue is EBADF on every platform |
| `io_queue_close` | `fun` | [`std.system.os.windows.shared.io_queue_close`](windows/shared.md#io_queue_close) | close a queue's port |
| `WatchPort` | `rec` | [`std.system.os.windows.shared.WatchPort`](windows/shared.md#watchport) | a watcher: an event every finished read signals and the slots reading, held by its caller at a fixed address from watch_open to watch_close |
| `WatchSlot` | `rec` | [`std.system.os.windows.shared.WatchSlot`](windows/shared.md#watchslot) | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| `watch_open` | `fun` | [`std.system.os.windows.shared.watch_open`](windows/shared.md#watch_open) | open a watcher with no watches |
| `watch_close` | `fun` | [`std.system.os.windows.shared.watch_close`](windows/shared.md#watch_close) | close a watcher, ending every watch added to it and leaving the queue it attends |
| `watch_waitable` | `fun` | [`std.system.os.windows.shared.watch_waitable`](windows/shared.md#watch_waitable) | what a wait can watch beside others: signalled once a notice can be read |
| `watch_attend` | `fun` | [`std.system.os.windows.shared.watch_attend`](windows/shared.md#watch_attend) | have queue's wait return once the watcher has a notice to read: a wait completion packet (windows 8 and later) makes the watcher's event a completion on the queue's port |
| `watch_leave` | `fun` | [`std.system.os.windows.shared.watch_leave`](windows/shared.md#watch_leave) | take the watcher off a queue watch_attend put it on |
| `watch_add` | `fun` | [`std.system.os.windows.shared.watch_add`](windows/shared.md#watch_add) | watch_add_native for a UTF-8 path, converted once |
| `watch_drop` | `fun` | [`std.system.os.windows.shared.watch_drop`](windows/shared.md#watch_drop) | end a watch, whose slot its caller may then release |
| `watch_read` | `fun` | [`std.system.os.windows.shared.watch_read`](windows/shared.md#watch_read) | read the notices waiting, without waiting for one |
| `watch_add_native` | `fun` | [`std.system.os.windows.shared.watch_add_native`](windows/shared.md#watch_add_native) | watch what a native name names against dirfd, as kind says |
| `io_queue_cancel` | `fun` | [`std.system.os.windows.shared.io_queue_cancel`](windows/shared.md#io_queue_cancel) | cancel one outstanding request on resource |
| `sock_async_accept` | `fun` | [`std.system.os.windows.shared.sock_async_accept`](windows/shared.md#sock_async_accept) | start an overlapped AcceptEx on listener into accepted |
| `sock_async_connect` | `fun` | [`std.system.os.windows.shared.sock_async_connect`](windows/shared.md#sock_async_connect) | start an overlapped ConnectEx to address on a bound socket |
| `sock_async_receive` | `fun` | [`std.system.os.windows.shared.sock_async_receive`](windows/shared.md#sock_async_receive) | start an overlapped WSARecv into count WSABUFs |
| `sock_async_send` | `fun` | [`std.system.os.windows.shared.sock_async_send`](windows/shared.md#sock_async_send) | start an overlapped WSASend from count WSABUFs |
| `sock_async_receive_message` | `fun` | [`std.system.os.windows.shared.sock_async_receive_message`](windows/shared.md#sock_async_receive_message) | start an overlapped WSARecvMsg into a WSAMSG |
| `sock_pending_bytes` | `fun` | [`std.system.os.windows.shared.sock_pending_bytes`](windows/shared.md#sock_pending_bytes) | the bytes queued for reading on a socket |
| `sock_receive_message_ready` | `fun` | [`std.system.os.windows.shared.sock_receive_message_ready`](windows/shared.md#sock_receive_message_ready) | receive one message now, without an overlapped operation |
| `sock_async_send_message` | `fun` | [`std.system.os.windows.shared.sock_async_send_message`](windows/shared.md#sock_async_send_message) | start an overlapped WSASendMsg from a WSAMSG |
| `sock_async_result` | `fun` | [`std.system.os.windows.shared.sock_async_result`](windows/shared.md#sock_async_result) | the outcome of an overlapped socket request |
| `sock_accept_context` | `fun` | [`std.system.os.windows.shared.sock_accept_context`](windows/shared.md#sock_accept_context) | give a socket AcceptEx accepted its listener's context |
| `sock_connect_context` | `fun` | [`std.system.os.windows.shared.sock_connect_context`](windows/shared.md#sock_connect_context) | update a socket ConnectEx connected to its connected context |
| `sock_set_rcvtimeo` | `fun` | [`std.system.os.windows.shared.sock_set_rcvtimeo`](windows/shared.md#sock_set_rcvtimeo) | set the receive timeout on a socket |
| `DNS_HOSTS_PATH` | `val` | [`std.system.os.windows.shared.DNS_HOSTS_PATH`](windows/shared.md#constants) | dns |
| `random_fill` | `fun` | [`std.system.os.windows.shared.random_fill`](windows/shared.md#random_fill) | random |
| `thread_spawn` | `fun` | [`std.system.os.windows.shared.thread_spawn`](windows/shared.md#thread_spawn) | threads |
| `thread_join` | `fun` | [`std.system.os.windows.shared.thread_join`](windows/shared.md#thread_join) | wait for a thread thread_spawn made to end and close its handle |
| `thread_detach` | `fun` | [`std.system.os.windows.shared.thread_detach`](windows/shared.md#thread_detach) | close a spawned thread's handle and let it run on unjoined |
| `thread_current_id` | `fun` | [`std.system.os.windows.shared.thread_current_id`](windows/shared.md#thread_current_id) | the calling thread's id |
| `thread_current_name` | `fun` | [`std.system.os.windows.shared.thread_current_name`](windows/shared.md#thread_current_name) | the calling thread's description, which must be ASCII |
| `thread_wait` | `fun` | [`std.system.os.windows.shared.thread_wait`](windows/shared.md#thread_wait) | block until the value at addr changes from expected |
| `thread_wait_until` | `fun` | [`std.system.os.windows.shared.thread_wait_until`](windows/shared.md#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| `thread_wake` | `fun` | [`std.system.os.windows.shared.thread_wake`](windows/shared.md#thread_wake) | wake one thread blocked on WaitOnAddress at addr |
| `thread_block` | `fun` | [`std.system.os.windows.shared.thread_block`](windows/shared.md#thread_block) | the calling thread's block, read from its TEB without a system call |
| `thread_block_enter` | `fun` | [`std.system.os.windows.shared.thread_block_enter`](windows/shared.md#thread_block_enter) | install block as the calling thread's |
| `thread_exit_arm` | `fun` | [`std.system.os.windows.shared.thread_exit_arm`](windows/shared.md#thread_exit_arm) | run f(arg) when the calling thread ends, through a fiber-local callback |
| `stack_bounds` | `fun` | [`std.system.os.windows.shared.stack_bounds`](windows/shared.md#stack_bounds) | the calling thread's stack bounds, read from its TEB without a system call |
| `running_under_wine` | `fun` | [`std.system.os.windows.shared.running_under_wine`](windows/shared.md#running_under_wine) | runtime environment |
| `clock_gettime` | `fun` | [`std.system.os.windows.shared.clock_gettime`](windows/shared.md#clock_gettime) | time |
| `error_kind` | `fun` | [`std.system.os.errors.error_kind`](errors.md#error_kind) | errno |
| `error_message` | `fun` | [`std.system.os.windows.shared.error_message`](windows/shared.md#error_message) | the text for a negated errno code, "unknown error" for one with none |

