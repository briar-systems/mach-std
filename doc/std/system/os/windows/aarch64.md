[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **aarch64**

# std.system.os.windows.aarch64

aarch64-specific windows OS primitives

windows has no architecture-specific OS code, all Win32 API calls are
arch-independent. this module exists only for ISA dispatch and forwards
everything from shared.mach.

Source: [`src/system/os/windows/aarch64.mach`](../../../../../src/system/os/windows/aarch64.mach)

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `stat_t` | `rec` | [`std.system.os.windows.shared.stat_t`](shared.md#stat_t) | kernel ABI types |
| `timespec` | `rec` | [`std.system.os.windows.shared.timespec`](shared.md#timespec) | a time as clock_gettime reports it |
| `DirectoryCursor` | `rec` | [`std.system.os.windows.shared.DirectoryCursor`](shared.md#directorycursor) | the current entry's units are kept, terminated, just past the native area, and its UTF-8 spelling past them |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](../shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `NativeEntry` | `rec` | [`std.system.os.shared.NativeEntry`](../shared.md#nativeentry) | a directory entry in native units, borrowed until the next cursor operation like a DirectoryEntry |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](../shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `separator` | `val` | [`std.system.os.windows.shared.separator`](shared.md#constants) | path |
| `STDIN_FD` | `val` | [`std.system.os.windows.shared.STDIN_FD`](shared.md#constants) | constants |
| `STDOUT_FD` | `val` | [`std.system.os.windows.shared.STDOUT_FD`](shared.md#constants) |  |
| `STDERR_FD` | `val` | [`std.system.os.windows.shared.STDERR_FD`](shared.md#constants) |  |
| `O_RDONLY` | `val` | [`std.system.os.windows.shared.O_RDONLY`](shared.md#constants) |  |
| `O_WRONLY` | `val` | [`std.system.os.windows.shared.O_WRONLY`](shared.md#constants) |  |
| `O_RDWR` | `val` | [`std.system.os.windows.shared.O_RDWR`](shared.md#constants) |  |
| `O_CREAT` | `val` | [`std.system.os.windows.shared.O_CREAT`](shared.md#constants) |  |
| `O_EXCL` | `val` | [`std.system.os.windows.shared.O_EXCL`](shared.md#constants) |  |
| `O_TRUNC` | `val` | [`std.system.os.windows.shared.O_TRUNC`](shared.md#constants) |  |
| `O_APPEND` | `val` | [`std.system.os.windows.shared.O_APPEND`](shared.md#constants) |  |
| `O_DIRECTORY` | `val` | [`std.system.os.windows.shared.O_DIRECTORY`](shared.md#constants) |  |
| `AT_FDCWD` | `val` | [`std.system.os.windows.shared.AT_FDCWD`](shared.md#constants) |  |
| `AT_SYMLINK_NOFOLLOW` | `val` | [`std.system.os.windows.shared.AT_SYMLINK_NOFOLLOW`](shared.md#constants) |  |
| `AT_REMOVEDIR` | `val` | [`std.system.os.windows.shared.AT_REMOVEDIR`](shared.md#constants) |  |
| `LOCK_SH` | `val` | [`std.system.os.windows.shared.LOCK_SH`](shared.md#constants) | advisory file-lock operations |
| `LOCK_EX` | `val` | [`std.system.os.windows.shared.LOCK_EX`](shared.md#constants) |  |
| `LOCK_NB` | `val` | [`std.system.os.windows.shared.LOCK_NB`](shared.md#constants) |  |
| `LOCK_UN` | `val` | [`std.system.os.windows.shared.LOCK_UN`](shared.md#constants) |  |
| `S_IFMT` | `val` | [`std.system.os.windows.shared.S_IFMT`](shared.md#constants) |  |
| `S_IFDIR` | `val` | [`std.system.os.windows.shared.S_IFDIR`](shared.md#constants) |  |
| `S_IFREG` | `val` | [`std.system.os.windows.shared.S_IFREG`](shared.md#constants) |  |
| `S_IFLNK` | `val` | [`std.system.os.windows.shared.S_IFLNK`](shared.md#constants) |  |
| `WNOHANG` | `val` | [`std.system.os.windows.shared.WNOHANG`](shared.md#constants) |  |
| `WUNTRACED` | `val` | [`std.system.os.windows.shared.WUNTRACED`](shared.md#constants) |  |
| `WCONTINUED` | `val` | [`std.system.os.windows.shared.WCONTINUED`](shared.md#constants) |  |
| `CLOCK_REALTIME` | `val` | [`std.system.os.windows.shared.CLOCK_REALTIME`](shared.md#constants) |  |
| `CLOCK_MONOTONIC` | `val` | [`std.system.os.windows.shared.CLOCK_MONOTONIC`](shared.md#constants) |  |
| `EPERM` | `val` | [`std.system.os.windows.shared.EPERM`](shared.md#constants) |  |
| `ENOENT` | `val` | [`std.system.os.windows.shared.ENOENT`](shared.md#constants) |  |
| `ESRCH` | `val` | [`std.system.os.windows.shared.ESRCH`](shared.md#constants) |  |
| `EINTR` | `val` | [`std.system.os.windows.shared.EINTR`](shared.md#constants) |  |
| `EIO` | `val` | [`std.system.os.windows.shared.EIO`](shared.md#constants) |  |
| `ENXIO` | `val` | [`std.system.os.windows.shared.ENXIO`](shared.md#constants) |  |
| `E2BIG` | `val` | [`std.system.os.windows.shared.E2BIG`](shared.md#constants) |  |
| `EBADF` | `val` | [`std.system.os.windows.shared.EBADF`](shared.md#constants) |  |
| `ECHILD` | `val` | [`std.system.os.windows.shared.ECHILD`](shared.md#constants) |  |
| `EAGAIN` | `val` | [`std.system.os.windows.shared.EAGAIN`](shared.md#constants) |  |
| `ENOMEM` | `val` | [`std.system.os.windows.shared.ENOMEM`](shared.md#constants) |  |
| `EACCES` | `val` | [`std.system.os.windows.shared.EACCES`](shared.md#constants) |  |
| `EFAULT` | `val` | [`std.system.os.windows.shared.EFAULT`](shared.md#constants) |  |
| `EBUSY` | `val` | [`std.system.os.windows.shared.EBUSY`](shared.md#constants) |  |
| `EEXIST` | `val` | [`std.system.os.windows.shared.EEXIST`](shared.md#constants) |  |
| `ENODEV` | `val` | [`std.system.os.windows.shared.ENODEV`](shared.md#constants) |  |
| `ENOTDIR` | `val` | [`std.system.os.windows.shared.ENOTDIR`](shared.md#constants) |  |
| `EISDIR` | `val` | [`std.system.os.windows.shared.EISDIR`](shared.md#constants) |  |
| `EINVAL` | `val` | [`std.system.os.windows.shared.EINVAL`](shared.md#constants) |  |
| `ENFILE` | `val` | [`std.system.os.windows.shared.ENFILE`](shared.md#constants) |  |
| `EMFILE` | `val` | [`std.system.os.windows.shared.EMFILE`](shared.md#constants) |  |
| `ETXTBSY` | `val` | [`std.system.os.windows.shared.ETXTBSY`](shared.md#constants) |  |
| `ENOSPC` | `val` | [`std.system.os.windows.shared.ENOSPC`](shared.md#constants) |  |
| `EROFS` | `val` | [`std.system.os.windows.shared.EROFS`](shared.md#constants) |  |
| `EPIPE` | `val` | [`std.system.os.windows.shared.EPIPE`](shared.md#constants) |  |
| `ENAMETOOLONG` | `val` | [`std.system.os.windows.shared.ENAMETOOLONG`](shared.md#constants) |  |
| `ERANGE` | `val` | [`std.system.os.windows.shared.ERANGE`](shared.md#constants) |  |
| `ENOTEMPTY` | `val` | [`std.system.os.windows.shared.ENOTEMPTY`](shared.md#constants) |  |
| `ELOOP` | `val` | [`std.system.os.windows.shared.ELOOP`](shared.md#constants) |  |
| `ENOTSUP` | `val` | [`std.system.os.windows.shared.ENOTSUP`](shared.md#constants) |  |
| `EINTR_MAX_RETRIES` | `val` | [`std.system.os.windows.shared.EINTR_MAX_RETRIES`](shared.md#constants) |  |
| `allocate` | `fun` | [`std.system.os.windows.shared.allocate`](shared.md#allocate) | memory |
| `deallocate` | `fun` | [`std.system.os.windows.shared.deallocate`](shared.md#deallocate) | release pages allocate returned |
| `reserve` | `fun` | [`std.system.os.windows.shared.reserve`](shared.md#reserve) | reserve address space with nothing committed, for commit to make usable a piece at a time |
| `commit` | `fun` | [`std.system.os.windows.shared.commit`](shared.md#commit) | commit reserved pages read-write, charged against the commit limit |
| `reallocate` | `fun` | [`std.system.os.windows.shared.reallocate`](shared.md#reallocate) | move an allocation into fresh pages of a new size, copying what fits |
| `grow` | `fun` | [`std.system.os.windows.shared.grow`](shared.md#grow) | grow a mapping in place by committing its reservation past it, never moved |
| `heap_region_base` | `fun` | [`std.system.os.windows.shared.heap_region_base`](shared.md#heap_region_base) | the current end of the heap region, reserving the region on first use |
| `heap_region_extend` | `fun` | [`std.system.os.windows.shared.heap_region_extend`](shared.md#heap_region_extend) | commit the heap region up to addr |
| `protect` | `fun` | [`std.system.os.windows.shared.protect`](shared.md#protect) | change the protection of a range of pages |
| `lock` | `fun` | [`std.system.os.windows.shared.lock`](shared.md#lock) | keep a range of pages resident with VirtualLock, growing the process working set when the default quota is reached |
| `unlock` | `fun` | [`std.system.os.windows.shared.unlock`](shared.md#unlock) | release a range lock took |
| `advise` | `fun` | [`std.system.os.windows.shared.advise`](shared.md#advise) | accept a memory usage hint, which windows does not act on |
| `page_size` | `fun` | [`std.system.os.windows.shared.page_size`](shared.md#page_size) | the page size, a fixed 4096 |
| `map_alignment` | `fun` | [`std.system.os.windows.shared.map_alignment`](shared.md#map_alignment) | the alignment map_file requires of an offset, the 64 KiB allocation granularity MapViewOfFile demands |
| `map_file` | `fun` | [`std.system.os.windows.shared.map_file`](shared.md#map_file) | map a file descriptor into memory via CreateFileMapping + MapViewOfFile |
| `sync_file` | `fun` | [`std.system.os.windows.shared.sync_file`](shared.md#sync_file) | flush a memory-mapped region to its backing file via FlushViewOfFile |
| `unmap_file` | `fun` | [`std.system.os.windows.shared.unmap_file`](shared.md#unmap_file) | unmap a view map_file returned |
| `read` | `fun` | [`std.system.os.windows.shared.read`](shared.md#read) | filesystem |
| `write` | `fun` | [`std.system.os.windows.shared.write`](shared.md#write) | write up to count bytes at the file pointer |
| `write_vector` | `fun` | [`std.system.os.windows.shared.write_vector`](shared.md#write_vector) | write several buffers in order: windows has no gather write for consoles and pipes, so the pieces are joined in a stack buffer and each full buffer is one write, a long piece taking as many as it fills |
| `read_at` | `fun` | [`std.system.os.windows.shared.read_at`](shared.md#read_at) | read at an offset without moving the descriptor's file pointer |
| `write_at` | `fun` | [`std.system.os.windows.shared.write_at`](shared.md#write_at) | write at an offset without moving the descriptor's file pointer |
| `open` | `fun` | [`std.system.os.windows.shared.open`](shared.md#open) | open_native for a UTF-8 path, converted once |
| `open_native` | `fun` | [`std.system.os.windows.shared.open_native`](shared.md#open_native) | open a nul-terminated UTF-16 path as given: the units reach the W APIs unchanged, so a name holding an unpaired surrogate opens what it names |
| `native_path` | `fun` | [`std.system.os.windows.shared.native_path`](shared.md#native_path) | convert a UTF-8 path once into an owned native path, as every UTF-8 primitive does, for a caller that walks the name itself |
| `native_path_release` | `fun` | [`std.system.os.windows.shared.native_path_release`](shared.md#native_path_release) | release what native_path or confined_path converted, leaving path empty |
| `native_spelling` | `fun` | [`std.system.os.windows.shared.native_spelling`](shared.md#native_spelling) | a name in UTF-16 units spelled in UTF-8 through the one converter, not terminated: the byte count written, or measured when out is nil, EINVAL for a name with no UTF-8 spelling, or ERANGE when out is too small |
| `confined_path` | `fun` | [`std.system.os.windows.shared.confined_path`](shared.md#confined_path) | a confined path, walked a component at a time, converted once: a path over the converter's limit is ENAMETOOLONG, as each of its components would be |
| `open_root_utf8` | `fun` | [`std.system.os.windows.shared.open_root_utf8`](shared.md#open_root_utf8) | open_root_native for a UTF-8 path, converted once |
| `open_root_native` | `fun` | [`std.system.os.windows.shared.open_root_native`](shared.md#open_root_native) | open a directory by a wide path, resolved by the W API |
| `open_relative_utf8` | `fun` | [`std.system.os.windows.shared.open_relative_utf8`](shared.md#open_relative_utf8) | open one utf-8 component from a pinned directory descriptor |
| `open_relative_native` | `fun` | [`std.system.os.windows.shared.open_relative_native`](shared.md#open_relative_native) | open one wide component from a pinned directory descriptor |
| `make_dir_utf8` | `fun` | [`std.system.os.windows.shared.make_dir_utf8`](shared.md#make_dir_utf8) | make a directory at a UTF-8 path with mode 0o777, which keeps the inherited access control |
| `remove_file_utf8` | `fun` | [`std.system.os.windows.shared.remove_file_utf8`](shared.md#remove_file_utf8) | delete the file a UTF-8 path names, through DeleteFileW |
| `remove_dir_utf8` | `fun` | [`std.system.os.windows.shared.remove_dir_utf8`](shared.md#remove_dir_utf8) | remove the empty directory a UTF-8 path names, through RemoveDirectoryW |
| `close` | `fun` | [`std.system.os.windows.shared.close`](shared.md#close) | close a descriptor and its handle |
| `sync_fd` | `fun` | [`std.system.os.windows.shared.sync_fd`](shared.md#sync_fd) | flush file data or ntfs directory metadata through the pinned object other windows filesystems cannot certify directory persistence and return enotsup |
| `stat` | `fun` | [`std.system.os.windows.shared.stat`](shared.md#stat) | read the metadata of the object fd holds |
| `set_mode` | `fun` | [`std.system.os.windows.shared.set_mode`](shared.md#set_mode) | an owner-only mode is enforced with a protected dacl granting only the current user, who also becomes the owner |
| `set_mode_at` | `fun` | [`std.system.os.windows.shared.set_mode_at`](shared.md#set_mode_at) | the same mapping as set_mode, for the object named relative to dirfd |
| `set_mode_at_native` | `fun` | [`std.system.os.windows.shared.set_mode_at_native`](shared.md#set_mode_at_native) | set_mode_at for a nul-terminated UTF-16 name, the units unchanged |
| `file_identity` | `fun` | [`std.system.os.windows.shared.file_identity`](shared.md#file_identity) | the identity of the object fd holds, as handle_identity takes it |
| `identity_at` | `fun` | [`std.system.os.windows.shared.identity_at`](shared.md#identity_at) | identity_at_native for a UTF-8 path, converted once |
| `identity_at_native` | `fun` | [`std.system.os.windows.shared.identity_at_native`](shared.md#identity_at_native) | identity_at for a nul-terminated UTF-16 name, the units unchanged |
| `retain_identity_at` | `fun` | [`std.system.os.windows.shared.retain_identity_at`](shared.md#retain_identity_at) | retain_identity_at_native for a UTF-8 path, converted once |
| `retain_identity_at_native` | `fun` | [`std.system.os.windows.shared.retain_identity_at_native`](shared.md#retain_identity_at_native) | retain_identity_at for a nul-terminated UTF-16 name, the units unchanged |
| `publication_capabilities` | `fun` | [`std.system.os.windows.shared.publication_capabilities`](shared.md#publication_capabilities) | the publication guarantees the volume holding fd gives: all three on a local ntfs volume with posix unlink and rename, claims alone on another local ntfs or refs volume, and none on a remote or other volume |
| `stat_path` | `fun` | [`std.system.os.windows.shared.stat_path`](shared.md#stat_path) | stat_path_native for a UTF-8 path, converted once |
| `stat_path_native` | `fun` | [`std.system.os.windows.shared.stat_path_native`](shared.md#stat_path_native) | stat_path for a nul-terminated UTF-16 name, the units unchanged |
| `stat_mode` | `fun` | [`std.system.os.windows.shared.stat_mode`](shared.md#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| `stat_birth` | `fun` | [`std.system.os.windows.shared.stat_birth`](shared.md#stat_birth) | the birth time of a stat record, which stat fills from ftCreationTime |
| `unlink` | `fun` | [`std.system.os.windows.shared.unlink`](shared.md#unlink) | unlink_native for a UTF-8 path, converted once |
| `unlink_native` | `fun` | [`std.system.os.windows.shared.unlink_native`](shared.md#unlink_native) | remove a nul-terminated UTF-16 path as given, the units unchanged |
| `unlink_force` | `fun` | [`std.system.os.windows.shared.unlink_force`](shared.md#unlink_force) | unlink a UTF-8 path relative to a directory descriptor, overriding the read-only attribute where the volume has posix delete semantics |
| `unlink_force_native` | `fun` | [`std.system.os.windows.shared.unlink_force_native`](shared.md#unlink_force_native) | unlink_force for a nul-terminated UTF-16 name, the units unchanged |
| `rename` | `fun` | [`std.system.os.windows.shared.rename`](shared.md#rename) | rename_native for UTF-8 paths, each converted once |
| `rename_native` | `fun` | [`std.system.os.windows.shared.rename_native`](shared.md#rename_native) | rename for nul-terminated UTF-16 names, the units unchanged |
| `rename_relative_utf8` | `fun` | [`std.system.os.windows.shared.rename_relative_utf8`](shared.md#rename_relative_utf8) | rename_relative_native for UTF-8 components, each converted once |
| `rename_relative_native` | `fun` | [`std.system.os.windows.shared.rename_relative_native`](shared.md#rename_relative_native) | rename one wide component to another between pinned directory descriptors |
| `symlink` | `fun` | [`std.system.os.windows.shared.symlink`](shared.md#symlink) | relative targets remain relative, with native separators in the reparse data |
| `symlink_native` | `fun` | [`std.system.os.windows.shared.symlink_native`](shared.md#symlink_native) | symlink for nul-terminated UTF-16 names, the units unchanged |
| `make_dir` | `fun` | [`std.system.os.windows.shared.make_dir`](shared.md#make_dir) | make_dir_native for a UTF-8 path, converted once |
| `make_dir_native` | `fun` | [`std.system.os.windows.shared.make_dir_native`](shared.md#make_dir_native) | make_dir for a nul-terminated UTF-16 name, the units unchanged |
| `directory_init` | `fun` | [`std.system.os.windows.shared.directory_init`](shared.md#directory_init) | fd and its aliases lend exclusive enumeration and seek access until close |
| `directory_next` | `fun` | [`std.system.os.windows.shared.directory_next`](shared.md#directory_next) | the next entry spelled in UTF-8, converted once from the native entry |
| `directory_next_native` | `fun` | [`std.system.os.windows.shared.directory_next_native`](shared.md#directory_next_native) | the next entry in UTF-16 units as the kernel gives it, so a name holding an unpaired surrogate is yielded like any other |
| `directory_refused_native` | `fun` | [`std.system.os.windows.shared.directory_refused_native`](shared.md#directory_refused_native) | the entry the last directory_next refused for having no UTF-8 spelling, in native units and borrowed like an entry: 1 with out filled, or 0 when the last call refused nothing |
| `directory_dnit` | `fun` | [`std.system.os.windows.shared.directory_dnit`](shared.md#directory_dnit) | consumes the owner, including when native release reports failure |
| `access` | `fun` | [`std.system.os.windows.shared.access`](shared.md#access) | check a UTF-8 path relative to dirfd by reading it as stat_path does |
| `access_native` | `fun` | [`std.system.os.windows.shared.access_native`](shared.md#access_native) | access for a nul-terminated UTF-16 name, the units unchanged |
| `seek` | `fun` | [`std.system.os.windows.shared.seek`](shared.md#seek) | move a descriptor's file pointer, or rewind a directory's listing |
| `lock_fd` | `fun` | [`std.system.os.windows.shared.lock_fd`](shared.md#lock_fd) | lock_fd: take or release an advisory whole-file lock on an open descriptor |
| `terminate` | `fun` | [`std.system.os.windows.shared.terminate`](shared.md#terminate) | process |
| `abort` | `fun` | [`std.system.os.windows.shared.abort`](shared.md#abort) | end the process with exit code 255, never returning |
| `terminate_child` | `fun` | [`std.system.os.windows.shared.terminate_child`](shared.md#terminate_child) | forcefully stop a spawned child without reaping it |
| `terminate_group` | `fun` | [`std.system.os.windows.shared.terminate_group`](shared.md#terminate_group) | terminate every process in a group's job without reaping its child |
| `probe_group` | `fun` | [`std.system.os.windows.shared.probe_group`](shared.md#probe_group) | whether any process is left in a group's job |
| `process_watch` | `fun` | [`std.system.os.windows.shared.process_watch`](shared.md#process_watch) | make the end of the tracked child `pid` a completion on `queue`, so the queue's wait returns once the child ends: a wait completion packet associated with the child's handle (windows 8 and later) carries `context` as its overlapped pointer |
| `process_unwatch` | `fun` | [`std.system.os.windows.shared.process_unwatch`](shared.md#process_unwatch) | release a watch process_watch made, whether or not it fired, removing a completion it queued and nobody took |
| `spawn` | `fun` | [`std.system.os.windows.shared.spawn`](shared.md#spawn) | create a child process running the given program |
| `spawn_grouped` | `fun` | [`std.system.os.windows.shared.spawn_grouped`](shared.md#spawn_grouped) | create a child process running the given program, placed in its own new job object (see spawn_redirected_in_grouped) |
| `spawn_in` | `fun` | [`std.system.os.windows.shared.spawn_in`](shared.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_redirected` | `fun` | [`std.system.os.windows.shared.spawn_redirected`](shared.md#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors (-1 inherits the parent's stream) |
| `spawn_redirected_grouped` | `fun` | [`std.system.os.windows.shared.spawn_redirected_grouped`](shared.md#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed in its own new job object (see spawn_redirected_in_grouped) |
| `spawn_redirected_in` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in`](shared.md#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| `spawn_redirected_in_grouped` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in_grouped`](shared.md#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object (process group) |
| `spawn_redirected_in_detached` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in_detached`](shared.md#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object with no console |
| `spawn_native` | `fun` | [`std.system.os.windows.shared.spawn_native`](shared.md#spawn_native) | spawn as spawn does, from an executable and arguments in UTF-16 |
| `spawn_in_native` | `fun` | [`std.system.os.windows.shared.spawn_in_native`](shared.md#spawn_in_native) | spawn as spawn_in does, from an executable, arguments and directory in UTF-16 |
| `spawn_redirected_native` | `fun` | [`std.system.os.windows.shared.spawn_redirected_native`](shared.md#spawn_redirected_native) | spawn as spawn_redirected does, from an executable and arguments in UTF-16 |
| `spawn_redirected_in_native` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in_native`](shared.md#spawn_redirected_in_native) | spawn as spawn_redirected_in does, from nul-terminated UTF-16 given as is |
| `spawn_redirected_in_grouped_native` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in_grouped_native`](shared.md#spawn_redirected_in_grouped_native) | spawn as spawn_redirected_in_grouped does, from nul-terminated UTF-16 given as is |
| `spawn_redirected_in_detached_native` | `fun` | [`std.system.os.windows.shared.spawn_redirected_in_detached_native`](shared.md#spawn_redirected_in_detached_native) | spawn as spawn_redirected_in_detached does, from nul-terminated UTF-16 given as is |
| `spawn_command_line` | `fun` | [`std.system.os.windows.shared.spawn_command_line`](shared.md#spawn_command_line) | spawn a program from a verbatim native command line, inheriting the streams |
| `getpid` | `fun` | [`std.system.os.windows.shared.getpid`](shared.md#getpid) | return the current process ID |
| `pipe` | `fun` | [`std.system.os.windows.shared.pipe`](shared.md#pipe) | create a unidirectional pipe |
| `ignore_sigpipe` | `fun` | [`std.system.os.windows.shared.ignore_sigpipe`](shared.md#ignore_sigpipe) | ignore SIGPIPE for this process |
| `sleep` | `fun` | [`std.system.os.windows.shared.sleep`](shared.md#sleep) | suspend execution for the given number of nanoseconds |
| `cpu_count` | `fun` | [`std.system.os.windows.shared.cpu_count`](shared.md#cpu_count) | the number of CPUs available to this process |
| `cpu_features` | `fun` | [`std.system.os.windows.shared.cpu_features`](shared.md#cpu_features) | the running processor's instruction-set extensions |
| `cpu_dit` | `fun` | [`std.system.os.windows.shared.cpu_dit`](shared.md#cpu_dit) | windows offers no way to set the data-independent-timing mode |
| `thread_affinity` | `fun` | [`std.system.os.windows.shared.thread_affinity`](shared.md#thread_affinity) | read the calling thread's CPU affinity, as global CPU indices |
| `set_thread_affinity` | `fun` | [`std.system.os.windows.shared.set_thread_affinity`](shared.md#set_thread_affinity) | pin the calling thread to the CPUs set in words |
| `thread_priority` | `fun` | [`std.system.os.windows.shared.thread_priority`](shared.md#thread_priority) | the calling thread's priority level |
| `set_thread_priority` | `fun` | [`std.system.os.windows.shared.set_thread_priority`](shared.md#set_thread_priority) | move the calling thread to a priority level by its thread priority |
| `getcwd` | `fun` | [`std.system.os.windows.shared.getcwd`](shared.md#getcwd) | get the current working directory |
| `getcwd_native` | `fun` | [`std.system.os.windows.shared.getcwd_native`](shared.md#getcwd_native) | getcwd in UTF-16 units, as the W API gives the path: a directory whose path holds an unpaired surrogate is reported as it is |
| `executable_path_native` | `fun` | [`std.system.os.windows.shared.executable_path_native`](shared.md#executable_path_native) | get the absolute path of the running executable in UTF-16 units, as GetModuleFileNameW gives it: a path that holds an unpaired surrogate is reported as it is |
| `getenv` | `fun` | [`std.system.os.windows.shared.getenv`](shared.md#getenv) | look up an environment variable by name |
| `executable_path` | `fun` | [`std.system.os.windows.shared.executable_path`](shared.md#executable_path) | get the absolute path of the running executable in UTF-8 |
| `known_folder` | `fun` | [`std.system.os.windows.shared.known_folder`](shared.md#known_folder) | a known folder's path in UTF-8, as SHGetKnownFolderPath gives it for the current user |
| `getenv_native` | `fun` | [`std.system.os.windows.shared.getenv_native`](shared.md#getenv_native) | getenv in UTF-16 units: the value is read with GetEnvironmentVariableW and not converted, so one holding an unpaired surrogate reads as it is |
| `temp_dir` | `fun` | [`std.system.os.windows.shared.temp_dir`](shared.md#temp_dir) | resolve the directory designated for temporary files |
| `temp_dir_native` | `fun` | [`std.system.os.windows.shared.temp_dir_native`](shared.md#temp_dir_native) | temp_dir in UTF-16 units, under the same truncation contract with cap in units |
| `environ_native` | `fun` | [`std.system.os.windows.shared.environ_native`](shared.md#environ_native) | captures the block once as UTF-16 entries, unconverted, and skips hidden drive-current-directory names |
| `wait` | `fun` | [`std.system.os.windows.shared.wait`](shared.md#wait) | wait for a tracked child to end and reap it |
| `wait_pid` | `fun` | [`std.system.os.windows.shared.wait_pid`](shared.md#wait_pid) | wait with no resource usage |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](../shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](../shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](../shared.md#memorylimit) | the locked-memory limit in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](../shared.md#constants) | a limit with no bound |
| `open_file_limit` | `fun` | [`std.system.os.windows.shared.open_file_limit`](shared.md#open_file_limit) | windows has no settable per-process descriptor limit: handles are bounded by kernel memory, so neither query nor set has a faithful answer |
| `set_open_file_limit` | `fun` | [`std.system.os.windows.shared.set_open_file_limit`](shared.md#set_open_file_limit) | windows has no settable descriptor limit |
| `locked_memory_limit` | `fun` | [`std.system.os.windows.shared.locked_memory_limit`](shared.md#locked_memory_limit) | windows bounds VirtualLock by process working set rather than a fixed rlimit |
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
| `AF_INET` | `val` | [`std.system.os.windows.shared.AF_INET`](shared.md#constants) | sockets |
| `SOCK_STREAM` | `val` | [`std.system.os.windows.shared.SOCK_STREAM`](shared.md#constants) |  |
| `SOCK_DGRAM` | `val` | [`std.system.os.windows.shared.SOCK_DGRAM`](shared.md#constants) |  |
| `SOL_SOCKET` | `val` | [`std.system.os.windows.shared.SOL_SOCKET`](shared.md#constants) |  |
| `SO_UNSUPPORTED` | `val` | [`std.system.os.windows.shared.SO_UNSUPPORTED`](shared.md#constants) |  |
| `SO_REUSEADDR` | `val` | [`std.system.os.windows.shared.SO_REUSEADDR`](shared.md#constants) |  |
| `SO_REUSEPORT` | `val` | [`std.system.os.windows.shared.SO_REUSEPORT`](shared.md#constants) |  |
| `SO_EXCLUSIVEADDRUSE` | `val` | [`std.system.os.windows.shared.SO_EXCLUSIVEADDRUSE`](shared.md#constants) |  |
| `SO_KEEPALIVE` | `val` | [`std.system.os.windows.shared.SO_KEEPALIVE`](shared.md#constants) |  |
| `SO_SNDBUF` | `val` | [`std.system.os.windows.shared.SO_SNDBUF`](shared.md#constants) |  |
| `SO_RCVBUF` | `val` | [`std.system.os.windows.shared.SO_RCVBUF`](shared.md#constants) |  |
| `SO_LINGER` | `val` | [`std.system.os.windows.shared.SO_LINGER`](shared.md#constants) |  |
| `SO_RCVTIMEO` | `val` | [`std.system.os.windows.shared.SO_RCVTIMEO`](shared.md#constants) |  |
| `IPPROTO_IP` | `val` | [`std.system.os.windows.shared.IPPROTO_IP`](shared.md#constants) |  |
| `IPPROTO_TCP` | `val` | [`std.system.os.windows.shared.IPPROTO_TCP`](shared.md#constants) |  |
| `IPPROTO_IPV6` | `val` | [`std.system.os.windows.shared.IPPROTO_IPV6`](shared.md#constants) |  |
| `IP_TOS` | `val` | [`std.system.os.windows.shared.IP_TOS`](shared.md#constants) |  |
| `IPV6_V6ONLY` | `val` | [`std.system.os.windows.shared.IPV6_V6ONLY`](shared.md#constants) |  |
| `IPV6_TCLASS` | `val` | [`std.system.os.windows.shared.IPV6_TCLASS`](shared.md#constants) |  |
| `TCP_NODELAY` | `val` | [`std.system.os.windows.shared.TCP_NODELAY`](shared.md#constants) |  |
| `TCP_KEEPIDLE` | `val` | [`std.system.os.windows.shared.TCP_KEEPIDLE`](shared.md#constants) |  |
| `TCP_KEEPINTVL` | `val` | [`std.system.os.windows.shared.TCP_KEEPINTVL`](shared.md#constants) |  |
| `TCP_KEEPCNT` | `val` | [`std.system.os.windows.shared.TCP_KEEPCNT`](shared.md#constants) |  |
| `TCP_FASTOPEN` | `val` | [`std.system.os.windows.shared.TCP_FASTOPEN`](shared.md#constants) |  |
| `SHUT_RD` | `val` | [`std.system.os.windows.shared.SHUT_RD`](shared.md#constants) |  |
| `SHUT_WR` | `val` | [`std.system.os.windows.shared.SHUT_WR`](shared.md#constants) |  |
| `SHUT_RDWR` | `val` | [`std.system.os.windows.shared.SHUT_RDWR`](shared.md#constants) |  |
| `SOCKADDR_IN_SIZE` | `val` | [`std.system.os.windows.shared.SOCKADDR_IN_SIZE`](shared.md#constants) |  |
| `sock_send` | `fun` | [`std.system.os.windows.shared.sock_send`](shared.md#sock_send) | send up to len bytes on a connected socket |
| `sock_recv` | `fun` | [`std.system.os.windows.shared.sock_recv`](shared.md#sock_recv) | receive up to len bytes from a connected socket |
| `sock_close` | `fun` | [`std.system.os.windows.shared.sock_close`](shared.md#sock_close) | close a socket |
| `sock_create` | `fun` | [`std.system.os.windows.shared.sock_create`](shared.md#sock_create) | sock_create_flags for a blocking, non-inheritable socket |
| `sock_create_flags` | `fun` | [`std.system.os.windows.shared.sock_create_flags`](shared.md#sock_create_flags) | create an overlapped socket |
| `sock_bind` | `fun` | [`std.system.os.windows.shared.sock_bind`](shared.md#sock_bind) | bind a socket to an address |
| `sock_listen` | `fun` | [`std.system.os.windows.shared.sock_listen`](shared.md#sock_listen) | mark a bound socket as listening |
| `sock_accept` | `fun` | [`std.system.os.windows.shared.sock_accept`](shared.md#sock_accept) | sock_accept_flags for a blocking, non-inheritable socket |
| `sock_accept_flags` | `fun` | [`std.system.os.windows.shared.sock_accept_flags`](shared.md#sock_accept_flags) | accept a connection on a listening socket |
| `sock_connect` | `fun` | [`std.system.os.windows.shared.sock_connect`](shared.md#sock_connect) | connect a socket to an address |
| `sock_sendto` | `fun` | [`std.system.os.windows.shared.sock_sendto`](shared.md#sock_sendto) | send a datagram to an address |
| `sock_recvfrom` | `fun` | [`std.system.os.windows.shared.sock_recvfrom`](shared.md#sock_recvfrom) | receive a datagram and its sender's address |
| `sock_shutdown` | `fun` | [`std.system.os.windows.shared.sock_shutdown`](shared.md#sock_shutdown) | shut down one or both directions of a socket |
| `sock_setopt` | `fun` | [`std.system.os.windows.shared.sock_setopt`](shared.md#sock_setopt) | set a socket option |
| `sock_getopt` | `fun` | [`std.system.os.windows.shared.sock_getopt`](shared.md#sock_getopt) | read a socket option |
| `sock_local_addr` | `fun` | [`std.system.os.windows.shared.sock_local_addr`](shared.md#sock_local_addr) | the address a socket is bound to |
| `sock_remote_addr` | `fun` | [`std.system.os.windows.shared.sock_remote_addr`](shared.md#sock_remote_addr) | the address of a socket's peer |
| `sock_inheritable` | `fun` | [`std.system.os.windows.shared.sock_inheritable`](shared.md#sock_inheritable) | whether child processes inherit a socket |
| `sock_set_nonblocking` | `fun` | [`std.system.os.windows.shared.sock_set_nonblocking`](shared.md#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| `sock_connect_begin` | `fun` | [`std.system.os.windows.shared.sock_connect_begin`](shared.md#sock_connect_begin) | start a connect on a nonblocking socket |
| `sock_connect_poll` | `fun` | [`std.system.os.windows.shared.sock_connect_poll`](shared.md#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| `CONNECT_PENDING` | `val` | [`std.system.os.windows.shared.CONNECT_PENDING`](shared.md#constants) | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `local_endpoint_identity` | `fun` | [`std.system.os.windows.shared.local_endpoint_identity`](shared.md#local_endpoint_identity) | the volume and file index of the AF_UNIX socket a UTF-8 path names |
| `local_endpoint_path` | `fun` | [`std.system.os.windows.shared.local_endpoint_path`](shared.md#local_endpoint_path) | the sun_path bytes of a nul-terminated UTF-16 socket path, converted once |
| `IO_EVENT_READ` | `val` | [`std.system.os.windows.shared.IO_EVENT_READ`](shared.md#constants) |  |
| `IO_EVENT_WRITE` | `val` | [`std.system.os.windows.shared.IO_EVENT_WRITE`](shared.md#constants) |  |
| `IO_EVENT_ERROR` | `val` | [`std.system.os.windows.shared.IO_EVENT_ERROR`](shared.md#constants) |  |
| `IO_EVENT_HANGUP` | `val` | [`std.system.os.windows.shared.IO_EVENT_HANGUP`](shared.md#constants) |  |
| `IO_EVENT_WAKE` | `val` | [`std.system.os.windows.shared.IO_EVENT_WAKE`](shared.md#constants) |  |
| `IoCompletion` | `rec` | [`std.system.os.windows.shared.IoCompletion`](shared.md#iocompletion) | source: the id of the source that registered the context, 0 for a wake |
| `io_queue_create` | `fun` | [`std.system.os.windows.shared.io_queue_create`](shared.md#io_queue_create) | create an io completion port for queue |
| `io_queue_attach` | `fun` | [`std.system.os.windows.shared.io_queue_attach`](shared.md#io_queue_attach) | every completion for resource reports source |
| `io_queue_detach` | `fun` | [`std.system.os.windows.shared.io_queue_detach`](shared.md#io_queue_detach) | resource leaves the completion port it is attached to, so another queue can attach it |
| `io_queue_poll` | `fun` | [`std.system.os.windows.shared.io_queue_poll`](shared.md#io_queue_poll) | context is the stable OVERLAPPED address, flags carries transferred bytes and source comes from the completion key |
| `io_queue_restore` | `fun` | [`std.system.os.windows.shared.io_queue_restore`](shared.md#io_queue_restore) | move one dequeued packet to the tail without changing its portable status |
| `io_queue_wait` | `fun` | [`std.system.os.windows.shared.io_queue_wait`](shared.md#io_queue_wait) | take one completion and discard it |
| `io_queue_wake` | `fun` | [`std.system.os.windows.shared.io_queue_wake`](shared.md#io_queue_wake) | nil is invalid use and a closed queue is EBADF on every platform |
| `io_queue_close` | `fun` | [`std.system.os.windows.shared.io_queue_close`](shared.md#io_queue_close) | close a queue's port |
| `WatchPort` | `rec` | [`std.system.os.windows.shared.WatchPort`](shared.md#watchport) | a watcher: an event every finished read signals and the slots reading, held by its caller at a fixed address from watch_open to watch_close |
| `WatchSlot` | `rec` | [`std.system.os.windows.shared.WatchSlot`](shared.md#watchslot) | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| `watch_open` | `fun` | [`std.system.os.windows.shared.watch_open`](shared.md#watch_open) | open a watcher with no watches |
| `watch_close` | `fun` | [`std.system.os.windows.shared.watch_close`](shared.md#watch_close) | close a watcher, ending every watch added to it and leaving the queue it attends |
| `watch_waitable` | `fun` | [`std.system.os.windows.shared.watch_waitable`](shared.md#watch_waitable) | what a wait can watch beside others: signalled once a notice can be read |
| `watch_attend` | `fun` | [`std.system.os.windows.shared.watch_attend`](shared.md#watch_attend) | have queue's wait return once the watcher has a notice to read: a wait completion packet (windows 8 and later) makes the watcher's event a completion on the queue's port |
| `watch_leave` | `fun` | [`std.system.os.windows.shared.watch_leave`](shared.md#watch_leave) | take the watcher off a queue watch_attend put it on |
| `watch_add` | `fun` | [`std.system.os.windows.shared.watch_add`](shared.md#watch_add) | watch_add_native for a UTF-8 path, converted once |
| `watch_drop` | `fun` | [`std.system.os.windows.shared.watch_drop`](shared.md#watch_drop) | end a watch, whose slot its caller may then release |
| `watch_read` | `fun` | [`std.system.os.windows.shared.watch_read`](shared.md#watch_read) | read the notices waiting, without waiting for one |
| `watch_add_native` | `fun` | [`std.system.os.windows.shared.watch_add_native`](shared.md#watch_add_native) | watch what a native name names against dirfd, as kind says |
| `io_queue_cancel` | `fun` | [`std.system.os.windows.shared.io_queue_cancel`](shared.md#io_queue_cancel) | cancel one outstanding request on resource |
| `sock_async_accept` | `fun` | [`std.system.os.windows.shared.sock_async_accept`](shared.md#sock_async_accept) | start an overlapped AcceptEx on listener into accepted |
| `sock_async_connect` | `fun` | [`std.system.os.windows.shared.sock_async_connect`](shared.md#sock_async_connect) | start an overlapped ConnectEx to address on a bound socket |
| `sock_async_receive` | `fun` | [`std.system.os.windows.shared.sock_async_receive`](shared.md#sock_async_receive) | start an overlapped WSARecv into count WSABUFs |
| `sock_async_send` | `fun` | [`std.system.os.windows.shared.sock_async_send`](shared.md#sock_async_send) | start an overlapped WSASend from count WSABUFs |
| `sock_async_receive_message` | `fun` | [`std.system.os.windows.shared.sock_async_receive_message`](shared.md#sock_async_receive_message) | start an overlapped WSARecvMsg into a WSAMSG |
| `sock_pending_bytes` | `fun` | [`std.system.os.windows.shared.sock_pending_bytes`](shared.md#sock_pending_bytes) | the bytes queued for reading on a socket |
| `sock_receive_message_ready` | `fun` | [`std.system.os.windows.shared.sock_receive_message_ready`](shared.md#sock_receive_message_ready) | receive one message now, without an overlapped operation |
| `sock_async_send_message` | `fun` | [`std.system.os.windows.shared.sock_async_send_message`](shared.md#sock_async_send_message) | start an overlapped WSASendMsg from a WSAMSG |
| `sock_async_result` | `fun` | [`std.system.os.windows.shared.sock_async_result`](shared.md#sock_async_result) | the outcome of an overlapped socket request |
| `sock_accept_context` | `fun` | [`std.system.os.windows.shared.sock_accept_context`](shared.md#sock_accept_context) | give a socket AcceptEx accepted its listener's context |
| `sock_connect_context` | `fun` | [`std.system.os.windows.shared.sock_connect_context`](shared.md#sock_connect_context) | update a socket ConnectEx connected to its connected context |
| `sock_set_rcvtimeo` | `fun` | [`std.system.os.windows.shared.sock_set_rcvtimeo`](shared.md#sock_set_rcvtimeo) | set the receive timeout on a socket |
| `DNS_HOSTS_PATH` | `val` | [`std.system.os.windows.shared.DNS_HOSTS_PATH`](shared.md#constants) | dns |
| `random_fill` | `fun` | [`std.system.os.windows.shared.random_fill`](shared.md#random_fill) | random |
| `thread_spawn` | `fun` | [`std.system.os.windows.shared.thread_spawn`](shared.md#thread_spawn) | threads |
| `thread_join` | `fun` | [`std.system.os.windows.shared.thread_join`](shared.md#thread_join) | wait for a thread thread_spawn made to end and close its handle |
| `thread_detach` | `fun` | [`std.system.os.windows.shared.thread_detach`](shared.md#thread_detach) | close a spawned thread's handle and let it run on unjoined |
| `thread_current_id` | `fun` | [`std.system.os.windows.shared.thread_current_id`](shared.md#thread_current_id) | the calling thread's id |
| `thread_current_name` | `fun` | [`std.system.os.windows.shared.thread_current_name`](shared.md#thread_current_name) | the calling thread's description, which must be ASCII |
| `thread_wait` | `fun` | [`std.system.os.windows.shared.thread_wait`](shared.md#thread_wait) | block until the value at addr changes from expected |
| `thread_wait_until` | `fun` | [`std.system.os.windows.shared.thread_wait_until`](shared.md#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| `thread_wake` | `fun` | [`std.system.os.windows.shared.thread_wake`](shared.md#thread_wake) | wake one thread blocked on WaitOnAddress at addr |
| `thread_block` | `fun` | [`std.system.os.windows.shared.thread_block`](shared.md#thread_block) | the calling thread's block, read from its TEB without a system call |
| `thread_block_enter` | `fun` | [`std.system.os.windows.shared.thread_block_enter`](shared.md#thread_block_enter) | install block as the calling thread's |
| `thread_exit_arm` | `fun` | [`std.system.os.windows.shared.thread_exit_arm`](shared.md#thread_exit_arm) | run f(arg) when the calling thread ends, through a fiber-local callback |
| `thread_exit_wipe` | `fun` | [`std.system.os.windows.shared.thread_exit_wipe`](shared.md#thread_exit_wipe) | wipe the calling thread's thread-local block as the thread ends |
| `stack_bounds` | `fun` | [`std.system.os.windows.shared.stack_bounds`](shared.md#stack_bounds) | the calling thread's stack bounds, read from its TEB without a system call |
| `running_under_wine` | `fun` | [`std.system.os.windows.shared.running_under_wine`](shared.md#running_under_wine) | runtime environment |
| `clock_gettime` | `fun` | [`std.system.os.windows.shared.clock_gettime`](shared.md#clock_gettime) | time |
| `error_message` | `fun` | [`std.system.os.windows.shared.error_message`](shared.md#error_message) | errno |

