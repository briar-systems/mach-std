[std](../../README.md) / [system](../README.md) / [os](README.md) / **windows**

# std.system.os.windows

windows OS interface

forwards the complete surface from std.system.os.windows.shared, which serves
every architecture. consumers who need windows-specific functionality import
this module directly rather than going through std.system.os.

Source: [`src/system/os/windows.mach`](../../../../src/system/os/windows.mach)

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `stat_t` | `rec` | [`std.system.os.windows.metadata.stat_t`](windows/metadata.md#stat_t) | kernel ABI types |
| `timespec` | `rec` | [`std.system.os.windows.clock.timespec`](windows/clock.md#timespec) | a time as clock_gettime reports it |
| `DirectoryCursor` | `rec` | [`std.system.os.windows.directory.DirectoryCursor`](windows/directory.md#directorycursor) | an open enumeration of one directory descriptor's entries |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `NativeEntry` | `rec` | [`std.system.os.shared.NativeEntry`](shared.md#nativeentry) | a directory entry in native units, borrowed until the next cursor operation like a DirectoryEntry |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `separator` | `val` | [`std.system.os.windows.path.separator`](windows/path.md#constants) | path |
| `STDIN_FD` | `val` | [`std.system.os.windows.descriptor.STDIN_FD`](windows/descriptor.md#constants) | constants |
| `STDOUT_FD` | `val` | [`std.system.os.windows.descriptor.STDOUT_FD`](windows/descriptor.md#constants) |  |
| `STDERR_FD` | `val` | [`std.system.os.windows.descriptor.STDERR_FD`](windows/descriptor.md#constants) |  |
| `O_RDONLY` | `val` | [`std.system.os.windows.open.O_RDONLY`](windows/open.md#constants) | open flags |
| `O_WRONLY` | `val` | [`std.system.os.windows.open.O_WRONLY`](windows/open.md#constants) |  |
| `O_RDWR` | `val` | [`std.system.os.windows.open.O_RDWR`](windows/open.md#constants) |  |
| `O_CREAT` | `val` | [`std.system.os.windows.open.O_CREAT`](windows/open.md#constants) |  |
| `O_EXCL` | `val` | [`std.system.os.windows.open.O_EXCL`](windows/open.md#constants) |  |
| `O_TRUNC` | `val` | [`std.system.os.windows.open.O_TRUNC`](windows/open.md#constants) |  |
| `O_APPEND` | `val` | [`std.system.os.windows.open.O_APPEND`](windows/open.md#constants) |  |
| `O_DIRECTORY` | `val` | [`std.system.os.windows.open.O_DIRECTORY`](windows/open.md#constants) |  |
| `O_NOFOLLOW` | `val` | [`std.system.os.windows.open.O_NOFOLLOW`](windows/open.md#constants) | a last component that is a link is refused with ELOOP and not followed |
| `O_NONBLOCK` | `val` | [`std.system.os.windows.open.O_NONBLOCK`](windows/open.md#constants) | an open never waits here, so the flag that forbids it asks for nothing |
| `AT_FDCWD` | `val` | [`std.system.os.windows.open.AT_FDCWD`](windows/open.md#constants) | directory-relative operation flags |
| `AT_SYMLINK_NOFOLLOW` | `val` | [`std.system.os.windows.open.AT_SYMLINK_NOFOLLOW`](windows/open.md#constants) |  |
| `AT_REMOVEDIR` | `val` | [`std.system.os.windows.open.AT_REMOVEDIR`](windows/open.md#constants) |  |
| `X_OK` | `val` | [`std.system.os.windows.metadata.X_OK`](windows/metadata.md#constants) | the access mode that asks whether a file may be executed |
| `LOCK_SH` | `val` | [`std.system.os.windows.file.LOCK_SH`](windows/file.md#constants) | advisory file-lock operations |
| `LOCK_EX` | `val` | [`std.system.os.windows.file.LOCK_EX`](windows/file.md#constants) |  |
| `LOCK_NB` | `val` | [`std.system.os.windows.file.LOCK_NB`](windows/file.md#constants) |  |
| `LOCK_UN` | `val` | [`std.system.os.windows.file.LOCK_UN`](windows/file.md#constants) |  |
| `S_IFMT` | `val` | [`std.system.os.windows.metadata.S_IFMT`](windows/metadata.md#constants) | stat mode file types |
| `S_IFDIR` | `val` | [`std.system.os.windows.metadata.S_IFDIR`](windows/metadata.md#constants) |  |
| `S_IFREG` | `val` | [`std.system.os.windows.metadata.S_IFREG`](windows/metadata.md#constants) |  |
| `S_IFLNK` | `val` | [`std.system.os.windows.metadata.S_IFLNK`](windows/metadata.md#constants) |  |
| `WNOHANG` | `val` | [`std.system.os.windows.child.WNOHANG`](windows/child.md#constants) | wait options |
| `WUNTRACED` | `val` | [`std.system.os.windows.child.WUNTRACED`](windows/child.md#constants) |  |
| `WCONTINUED` | `val` | [`std.system.os.windows.child.WCONTINUED`](windows/child.md#constants) |  |
| `CLOCK_REALTIME` | `val` | [`std.system.os.windows.clock.CLOCK_REALTIME`](windows/clock.md#constants) | clock ids |
| `CLOCK_MONOTONIC` | `val` | [`std.system.os.windows.clock.CLOCK_MONOTONIC`](windows/clock.md#constants) |  |
| `EPERM` | `val` | [`std.system.os.windows.errors.EPERM`](windows/errors.md#constants) | the negated errno codes |
| `ENOENT` | `val` | [`std.system.os.windows.errors.ENOENT`](windows/errors.md#constants) |  |
| `ESRCH` | `val` | [`std.system.os.windows.errors.ESRCH`](windows/errors.md#constants) |  |
| `EINTR` | `val` | [`std.system.os.windows.errors.EINTR`](windows/errors.md#constants) |  |
| `EIO` | `val` | [`std.system.os.windows.errors.EIO`](windows/errors.md#constants) |  |
| `ENXIO` | `val` | [`std.system.os.windows.errors.ENXIO`](windows/errors.md#constants) |  |
| `E2BIG` | `val` | [`std.system.os.windows.errors.E2BIG`](windows/errors.md#constants) |  |
| `ENOEXEC` | `val` | [`std.system.os.windows.errors.ENOEXEC`](windows/errors.md#constants) |  |
| `EBADF` | `val` | [`std.system.os.windows.errors.EBADF`](windows/errors.md#constants) |  |
| `ECHILD` | `val` | [`std.system.os.windows.errors.ECHILD`](windows/errors.md#constants) |  |
| `EAGAIN` | `val` | [`std.system.os.windows.errors.EAGAIN`](windows/errors.md#constants) |  |
| `ENOMEM` | `val` | [`std.system.os.windows.errors.ENOMEM`](windows/errors.md#constants) |  |
| `EACCES` | `val` | [`std.system.os.windows.errors.EACCES`](windows/errors.md#constants) |  |
| `EFAULT` | `val` | [`std.system.os.windows.errors.EFAULT`](windows/errors.md#constants) |  |
| `EBUSY` | `val` | [`std.system.os.windows.errors.EBUSY`](windows/errors.md#constants) |  |
| `EEXIST` | `val` | [`std.system.os.windows.errors.EEXIST`](windows/errors.md#constants) |  |
| `EXDEV` | `val` | [`std.system.os.windows.errors.EXDEV`](windows/errors.md#constants) |  |
| `ENODEV` | `val` | [`std.system.os.windows.errors.ENODEV`](windows/errors.md#constants) |  |
| `ENOTDIR` | `val` | [`std.system.os.windows.errors.ENOTDIR`](windows/errors.md#constants) |  |
| `EISDIR` | `val` | [`std.system.os.windows.errors.EISDIR`](windows/errors.md#constants) |  |
| `EINVAL` | `val` | [`std.system.os.windows.errors.EINVAL`](windows/errors.md#constants) |  |
| `ENFILE` | `val` | [`std.system.os.windows.errors.ENFILE`](windows/errors.md#constants) |  |
| `EMFILE` | `val` | [`std.system.os.windows.errors.EMFILE`](windows/errors.md#constants) |  |
| `ETXTBSY` | `val` | [`std.system.os.windows.errors.ETXTBSY`](windows/errors.md#constants) |  |
| `ENOSPC` | `val` | [`std.system.os.windows.errors.ENOSPC`](windows/errors.md#constants) |  |
| `ESPIPE` | `val` | [`std.system.os.windows.errors.ESPIPE`](windows/errors.md#constants) |  |
| `EROFS` | `val` | [`std.system.os.windows.errors.EROFS`](windows/errors.md#constants) |  |
| `EPIPE` | `val` | [`std.system.os.windows.errors.EPIPE`](windows/errors.md#constants) |  |
| `ENAMETOOLONG` | `val` | [`std.system.os.windows.errors.ENAMETOOLONG`](windows/errors.md#constants) |  |
| `ERANGE` | `val` | [`std.system.os.windows.errors.ERANGE`](windows/errors.md#constants) |  |
| `ENOTEMPTY` | `val` | [`std.system.os.windows.errors.ENOTEMPTY`](windows/errors.md#constants) |  |
| `ELOOP` | `val` | [`std.system.os.windows.errors.ELOOP`](windows/errors.md#constants) |  |
| `ENOTSUP` | `val` | [`std.system.os.windows.errors.ENOTSUP`](windows/errors.md#constants) |  |
| `EADDRINUSE` | `val` | [`std.system.os.windows.errors.EADDRINUSE`](windows/errors.md#constants) |  |
| `ENETUNREACH` | `val` | [`std.system.os.windows.errors.ENETUNREACH`](windows/errors.md#constants) |  |
| `ECONNABORTED` | `val` | [`std.system.os.windows.errors.ECONNABORTED`](windows/errors.md#constants) |  |
| `ECONNRESET` | `val` | [`std.system.os.windows.errors.ECONNRESET`](windows/errors.md#constants) |  |
| `ENOTCONN` | `val` | [`std.system.os.windows.errors.ENOTCONN`](windows/errors.md#constants) |  |
| `ETIMEDOUT` | `val` | [`std.system.os.windows.errors.ETIMEDOUT`](windows/errors.md#constants) |  |
| `ECONNREFUSED` | `val` | [`std.system.os.windows.errors.ECONNREFUSED`](windows/errors.md#constants) | the socket and cancellation codes |
| `EHOSTUNREACH` | `val` | [`std.system.os.windows.errors.EHOSTUNREACH`](windows/errors.md#constants) |  |
| `ECANCELED` | `val` | [`std.system.os.windows.errors.ECANCELED`](windows/errors.md#constants) |  |
| `ENOTSOCK` | `val` | [`std.system.os.windows.errors.ENOTSOCK`](windows/errors.md#constants) |  |
| `EINTR_MAX_RETRIES` | `val` | [`std.system.os.windows.errors.EINTR_MAX_RETRIES`](windows/errors.md#constants) | how many times an interrupted call is retried |
| `allocate` | `fun` | [`std.system.os.windows.memory.allocate`](windows/memory.md#allocate) | memory |
| `deallocate` | `fun` | [`std.system.os.windows.memory.deallocate`](windows/memory.md#deallocate) | release pages allocate returned |
| `reserve` | `fun` | [`std.system.os.windows.memory.reserve`](windows/memory.md#reserve) | reserve address space with nothing committed, for commit to make usable a piece at a time |
| `commit` | `fun` | [`std.system.os.windows.memory.commit`](windows/memory.md#commit) | commit reserved pages read-write, charged against the commit limit |
| `reallocate` | `fun` | [`std.system.os.windows.memory.reallocate`](windows/memory.md#reallocate) | move an allocation into fresh pages of a new size, copying what fits |
| `grow` | `fun` | [`std.system.os.windows.memory.grow`](windows/memory.md#grow) | grow a mapping in place by committing its reservation past it, never moved |
| `heap_region_base` | `fun` | [`std.system.os.windows.memory.heap_region_base`](windows/memory.md#heap_region_base) | the current end of the heap region, reserving the region on first use |
| `heap_region_extend` | `fun` | [`std.system.os.windows.memory.heap_region_extend`](windows/memory.md#heap_region_extend) | commit the heap region up to addr |
| `protect` | `fun` | [`std.system.os.windows.memory.protect`](windows/memory.md#protect) | change the protection of a range of pages |
| `lock` | `fun` | [`std.system.os.windows.memory.lock`](windows/memory.md#lock) | keep a range of pages resident with VirtualLock, growing the process working set when the default quota is reached |
| `unlock` | `fun` | [`std.system.os.windows.memory.unlock`](windows/memory.md#unlock) | release a range lock took |
| `advise` | `fun` | [`std.system.os.windows.memory.advise`](windows/memory.md#advise) | accept a memory usage hint, which windows does not act on |
| `page_size` | `fun` | [`std.system.os.windows.memory.page_size`](windows/memory.md#page_size) | the page size, a fixed 4096 |
| `map_alignment` | `fun` | [`std.system.os.windows.memory.map_alignment`](windows/memory.md#map_alignment) | the alignment map_file requires of an offset, the 64 KiB allocation granularity MapViewOfFile demands |
| `map_file` | `fun` | [`std.system.os.windows.memory.map_file`](windows/memory.md#map_file) | map a file descriptor into memory via CreateFileMapping + MapViewOfFile |
| `sync_file` | `fun` | [`std.system.os.windows.memory.sync_file`](windows/memory.md#sync_file) | flush a memory-mapped region to its backing file via FlushViewOfFile |
| `unmap_file` | `fun` | [`std.system.os.windows.memory.unmap_file`](windows/memory.md#unmap_file) | unmap a view map_file returned |
| `read` | `fun` | [`std.system.os.windows.file.read`](windows/file.md#read) | filesystem |
| `write` | `fun` | [`std.system.os.windows.file.write`](windows/file.md#write) | write up to count bytes at the file pointer |
| `write_vector` | `fun` | [`std.system.os.windows.file.write_vector`](windows/file.md#write_vector) | write several buffers in order: windows has no gather write for consoles and pipes, so the pieces are joined in a stack buffer and each full buffer is one write, a long piece taking as many as it fills |
| `read_at` | `fun` | [`std.system.os.windows.file.read_at`](windows/file.md#read_at) | read at an offset without moving the descriptor's file pointer |
| `write_at` | `fun` | [`std.system.os.windows.file.write_at`](windows/file.md#write_at) | write at an offset without moving the descriptor's file pointer |
| `open` | `fun` | [`std.system.os.windows.open.open`](windows/open.md#open) | open_native for a UTF-8 path, converted once |
| `open_native` | `fun` | [`std.system.os.windows.open.open_native`](windows/open.md#open_native) | open a nul-terminated UTF-16 path as given: the units reach the W APIs unchanged, so a name holding an unpaired surrogate opens what it names |
| `native_path` | `fun` | [`std.system.os.windows.path.native_path`](windows/path.md#native_path) | convert a UTF-8 path once into an owned native path, as every UTF-8 primitive does, for a caller that walks the name itself |
| `native_path_release` | `fun` | [`std.system.os.windows.path.native_path_release`](windows/path.md#native_path_release) | release what native_path or confined_path converted, leaving path empty |
| `native_spelling` | `fun` | [`std.system.os.windows.utf16.native_spelling`](windows/utf16.md#native_spelling) | a name in UTF-16 units spelled in UTF-8 through the one converter, not terminated: the byte count written, or measured when out is nil, EINVAL for a name with no UTF-8 spelling, or ERANGE when out is too small |
| `confined_path` | `fun` | [`std.system.os.windows.path.confined_path`](windows/path.md#confined_path) | a confined path, walked a component at a time, converted once: a path over the converter's limit is ENAMETOOLONG, as each of its components would be |
| `open_root_utf8` | `fun` | [`std.system.os.windows.open.open_root_utf8`](windows/open.md#open_root_utf8) | open_root_native for a UTF-8 path, converted once |
| `open_root_native` | `fun` | [`std.system.os.windows.open.open_root_native`](windows/open.md#open_root_native) | open a directory by a wide path, resolved by the W API |
| `open_relative_utf8` | `fun` | [`std.system.os.windows.open.open_relative_utf8`](windows/open.md#open_relative_utf8) | open one utf-8 component from a pinned directory descriptor |
| `open_relative_native` | `fun` | [`std.system.os.windows.open.open_relative_native`](windows/open.md#open_relative_native) | open one wide component from a pinned directory descriptor |
| `make_dir_utf8` | `fun` | [`std.system.os.windows.entry.make_dir_utf8`](windows/entry.md#make_dir_utf8) | make a directory at a UTF-8 path with mode 0o777, which keeps the inherited access control |
| `remove_file_utf8` | `fun` | [`std.system.os.windows.entry.remove_file_utf8`](windows/entry.md#remove_file_utf8) | delete the file a UTF-8 path names, through DeleteFileW |
| `remove_dir_utf8` | `fun` | [`std.system.os.windows.entry.remove_dir_utf8`](windows/entry.md#remove_dir_utf8) | remove the empty directory a UTF-8 path names, through RemoveDirectoryW |
| `close` | `fun` | [`std.system.os.windows.descriptor.close`](windows/descriptor.md#close) | close a descriptor and its handle |
| `sync_fd` | `fun` | [`std.system.os.windows.file.sync_fd`](windows/file.md#sync_fd) | flush file data or ntfs directory metadata through the pinned object other windows filesystems cannot certify directory persistence and return enotsup |
| `stat` | `fun` | [`std.system.os.windows.metadata.stat`](windows/metadata.md#stat) | read the metadata of the object fd holds |
| `stat_identity` | `fun` | [`std.system.os.windows.identity.stat_identity`](windows/identity.md#stat_identity) | the metadata and the identity of the object a descriptor holds two queries, as the kernel's file ids are wider than what its metadata carries |
| `set_mode` | `fun` | [`std.system.os.windows.metadata.set_mode`](windows/metadata.md#set_mode) | an owner-only mode is enforced with a protected dacl granting only the current user, who also becomes the owner |
| `set_mode_at` | `fun` | [`std.system.os.windows.metadata.set_mode_at`](windows/metadata.md#set_mode_at) | the same mapping as set_mode, for the object named relative to dirfd |
| `set_mode_at_native` | `fun` | [`std.system.os.windows.metadata.set_mode_at_native`](windows/metadata.md#set_mode_at_native) | set_mode_at for a nul-terminated UTF-16 name, the units unchanged |
| `file_identity` | `fun` | [`std.system.os.windows.identity.file_identity`](windows/identity.md#file_identity) | the identity of the object fd holds, as handle_identity takes it |
| `handle_identity` | `fun` | [`std.system.os.windows.identity.handle_identity`](windows/identity.md#handle_identity) | the identity of the object a native handle holds |
| `identity_at` | `fun` | [`std.system.os.windows.identity.identity_at`](windows/identity.md#identity_at) | identity_at_native for a UTF-8 path, converted once |
| `identity_at_native` | `fun` | [`std.system.os.windows.identity.identity_at_native`](windows/identity.md#identity_at_native) | identity_at for a nul-terminated UTF-16 name, the units unchanged |
| `retain_identity_at` | `fun` | [`std.system.os.windows.identity.retain_identity_at`](windows/identity.md#retain_identity_at) | retain_identity_at_native for a UTF-8 path, converted once |
| `retain_identity_at_native` | `fun` | [`std.system.os.windows.identity.retain_identity_at_native`](windows/identity.md#retain_identity_at_native) | retain_identity_at for a nul-terminated UTF-16 name, the units unchanged |
| `publication_capabilities` | `fun` | [`std.system.os.windows.entry.publication_capabilities`](windows/entry.md#publication_capabilities) | the publication guarantees the volume holding fd gives: all three on a local ntfs volume with posix unlink and rename, claims alone on another local ntfs or refs volume, and none on a remote or other volume |
| `stat_path` | `fun` | [`std.system.os.windows.metadata.stat_path`](windows/metadata.md#stat_path) | stat_path_native for a UTF-8 path, converted once |
| `stat_path_native` | `fun` | [`std.system.os.windows.metadata.stat_path_native`](windows/metadata.md#stat_path_native) | stat_path for a nul-terminated UTF-16 name, the units unchanged |
| `stat_mode` | `fun` | [`std.system.os.windows.metadata.stat_mode`](windows/metadata.md#stat_mode) | read the type/permission bits from a filled stat buffer as a 32-bit word |
| `stat_birth` | `fun` | [`std.system.os.windows.metadata.stat_birth`](windows/metadata.md#stat_birth) | the birth time of a stat record, which stat fills from ftCreationTime |
| `unlink` | `fun` | [`std.system.os.windows.entry.unlink`](windows/entry.md#unlink) | unlink_native for a UTF-8 path, converted once |
| `unlink_native` | `fun` | [`std.system.os.windows.entry.unlink_native`](windows/entry.md#unlink_native) | remove a nul-terminated UTF-16 path as given, the units unchanged |
| `unlink_force` | `fun` | [`std.system.os.windows.entry.unlink_force`](windows/entry.md#unlink_force) | unlink a UTF-8 path relative to a directory descriptor, overriding the read-only attribute where the volume has posix delete semantics |
| `unlink_force_native` | `fun` | [`std.system.os.windows.entry.unlink_force_native`](windows/entry.md#unlink_force_native) | unlink_force for a nul-terminated UTF-16 name, the units unchanged |
| `rename` | `fun` | [`std.system.os.windows.entry.rename`](windows/entry.md#rename) | rename_native for UTF-8 paths, each converted once |
| `rename_native` | `fun` | [`std.system.os.windows.entry.rename_native`](windows/entry.md#rename_native) | rename for nul-terminated UTF-16 names, the units unchanged |
| `rename_relative_utf8` | `fun` | [`std.system.os.windows.entry.rename_relative_utf8`](windows/entry.md#rename_relative_utf8) | rename_relative_native for UTF-8 components, each converted once |
| `rename_relative_native` | `fun` | [`std.system.os.windows.entry.rename_relative_native`](windows/entry.md#rename_relative_native) | rename one wide component to another between pinned directory descriptors |
| `symlink` | `fun` | [`std.system.os.windows.link.symlink`](windows/link.md#symlink) | relative targets remain relative, with native separators in the reparse data |
| `symlink_native` | `fun` | [`std.system.os.windows.link.symlink_native`](windows/link.md#symlink_native) | symlink for nul-terminated UTF-16 names, the units unchanged |
| `read_link` | `fun` | [`std.system.os.windows.link.read_link`](windows/link.md#read_link) | read_link_native for a UTF-8 path, the target spelled in UTF-8 |
| `read_link_native` | `fun` | [`std.system.os.windows.link.read_link_native`](windows/link.md#read_link_native) | read the target the symlink or directory junction at path holds, in UTF-16 units |
| `make_dir` | `fun` | [`std.system.os.windows.entry.make_dir`](windows/entry.md#make_dir) | make_dir_native for a UTF-8 path, converted once |
| `make_dir_native` | `fun` | [`std.system.os.windows.entry.make_dir_native`](windows/entry.md#make_dir_native) | make_dir for a nul-terminated UTF-16 name, the units unchanged |
| `directory_init` | `fun` | [`std.system.os.windows.directory.directory_init`](windows/directory.md#directory_init) | start enumerating a directory from its first entry, whatever the descriptor's position, so entries made since it was opened are listed too |
| `directory_next` | `fun` | [`std.system.os.windows.directory.directory_next`](windows/directory.md#directory_next) | the next entry spelled in UTF-8, converted once from the native entry |
| `directory_next_native` | `fun` | [`std.system.os.windows.directory.directory_next_native`](windows/directory.md#directory_next_native) | the next entry in UTF-16 units as the kernel gives it, so a name holding an unpaired surrogate is yielded like any other |
| `directory_refused_native` | `fun` | [`std.system.os.windows.directory.directory_refused_native`](windows/directory.md#directory_refused_native) | the entry the last directory_next refused for having no UTF-8 spelling, in native units and borrowed like an entry: 1 with out filled, or 0 when the last call refused nothing |
| `directory_dnit` | `fun` | [`std.system.os.windows.directory.directory_dnit`](windows/directory.md#directory_dnit) | consumes the owner, including when native release reports failure |
| `access` | `fun` | [`std.system.os.windows.metadata.access`](windows/metadata.md#access) | check a UTF-8 path relative to dirfd by reading it as stat_path does |
| `access_native` | `fun` | [`std.system.os.windows.metadata.access_native`](windows/metadata.md#access_native) | access for a nul-terminated UTF-16 name, the units unchanged |
| `seek` | `fun` | [`std.system.os.windows.file.seek`](windows/file.md#seek) | move a descriptor's file pointer, or rewind a directory's listing |
| `lock_fd` | `fun` | [`std.system.os.windows.file.lock_fd`](windows/file.md#lock_fd) | lock_fd: take, convert or release a whole-file lock on an open descriptor |
| `terminate` | `fun` | [`std.system.os.windows.process.terminate`](windows/process.md#terminate) | process |
| `abort` | `fun` | [`std.system.os.windows.process.abort`](windows/process.md#abort) | end the process with exit code 255, never returning |
| `terminate_child` | `fun` | [`std.system.os.windows.child.terminate_child`](windows/child.md#terminate_child) | forcefully stop a spawned child without reaping it |
| `terminate_group` | `fun` | [`std.system.os.windows.child.terminate_group`](windows/child.md#terminate_group) | terminate every process in a group's job without reaping its child |
| `kill_group` | `fun` | [`std.system.os.windows.child.terminate_group`](windows/child.md#terminate_group) | ending the job is already forceful, so the forced stop is the stop itself |
| `release_group` | `fun` | [`std.system.os.windows.child.release_group`](windows/child.md#release_group) | let the processes in a group's job outlive its child |
| `probe_group` | `fun` | [`std.system.os.windows.child.probe_group`](windows/child.md#probe_group) | whether any process is left in a group's job |
| `duplicate_child_handle` | `fun` | [`std.system.os.windows.child.duplicate_child_handle`](windows/child.md#duplicate_child_handle) | duplicate a tracked child's process handle with wait and exit-code query rights so a background watcher can observe exit without racing child_close |
| `process_watch` | `fun` | [`std.system.os.windows.child.process_watch`](windows/child.md#process_watch) | make the end of the tracked child `pid` a completion on `queue`, so the queue's wait returns once the child ends: a wait completion packet associated with the child's handle (windows 8 and later) carries `context` as its overlapped pointer |
| `process_unwatch` | `fun` | [`std.system.os.windows.child.process_unwatch`](windows/child.md#process_unwatch) | release a watch process_watch made, whether or not it fired, removing a completion it queued and nobody took |
| `spawn` | `fun` | [`std.system.os.windows.spawn.spawn`](windows/spawn.md#spawn) | create a child process running the given program |
| `spawn_grouped` | `fun` | [`std.system.os.windows.spawn.spawn_grouped`](windows/spawn.md#spawn_grouped) | create a child process running the given program, placed in its own new job object (see spawn_redirected_in_grouped) |
| `spawn_in` | `fun` | [`std.system.os.windows.spawn.spawn_in`](windows/spawn.md#spawn_in) | create a child process running the given program from `cwd` |
| `spawn_redirected` | `fun` | [`std.system.os.windows.spawn.spawn_redirected`](windows/spawn.md#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors (-1 inherits the parent's stream) |
| `spawn_redirected_grouped` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_grouped`](windows/spawn.md#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed in its own new job object (see spawn_redirected_in_grouped) |
| `spawn_redirected_in` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in`](windows/spawn.md#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| `spawn_redirected_in_grouped` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_grouped`](windows/spawn.md#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object (process group) |
| `spawn_redirected_in_detached` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_detached`](windows/spawn.md#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object with no console |
| `spawn_redirected_in_foreground` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_grouped`](windows/spawn.md#spawn_redirected_in_grouped) | every group shares the console, so a grouped child can already read it |
| `terminal_reclaim` | `fun` | [`std.system.os.windows.spawn.terminal_reclaim`](windows/spawn.md#terminal_reclaim) | every group shares the console on windows, so there is nothing to take back |
| `spawn_native` | `fun` | [`std.system.os.windows.spawn.spawn_native`](windows/spawn.md#spawn_native) | spawn as spawn does, from an executable and arguments in UTF-16 |
| `spawn_in_native` | `fun` | [`std.system.os.windows.spawn.spawn_in_native`](windows/spawn.md#spawn_in_native) | spawn as spawn_in does, from an executable, arguments and directory in UTF-16 |
| `spawn_redirected_native` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_native`](windows/spawn.md#spawn_redirected_native) | spawn as spawn_redirected does, from an executable and arguments in UTF-16 |
| `spawn_redirected_in_native` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_native`](windows/spawn.md#spawn_redirected_in_native) | spawn as spawn_redirected_in does, from nul-terminated UTF-16 given as is |
| `spawn_redirected_in_grouped_native` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_grouped_native`](windows/spawn.md#spawn_redirected_in_grouped_native) | spawn as spawn_redirected_in_grouped does, from nul-terminated UTF-16 given as is |
| `spawn_redirected_in_detached_native` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_detached_native`](windows/spawn.md#spawn_redirected_in_detached_native) | spawn as spawn_redirected_in_detached does, from nul-terminated UTF-16 given as is |
| `spawn_redirected_in_foreground_native` | `fun` | [`std.system.os.windows.spawn.spawn_redirected_in_grouped_native`](windows/spawn.md#spawn_redirected_in_grouped_native) | spawn as spawn_redirected_in_grouped does, from nul-terminated UTF-16 given as is |
| `spawn_command_line` | `fun` | [`std.system.os.windows.spawn.spawn_command_line`](windows/spawn.md#spawn_command_line) | spawn a program from a verbatim native command line, inheriting the streams |
| `spawn_command_line_with` | `fun` | [`std.system.os.windows.spawn.spawn_command_line_with`](windows/spawn.md#spawn_command_line_with) | spawn a program from a verbatim native command line, with redirected streams and a placement |
| `spawn_with` | `fun` | [`std.system.os.windows.spawn.spawn_with`](windows/spawn.md#spawn_with) | spawn a child with redirected streams, working directory, and explicit placement |
| `spawn_native_with` | `fun` | [`std.system.os.windows.spawn.spawn_native_with`](windows/spawn.md#spawn_native_with) | spawn as spawn_with does, from nul-terminated UTF-16 given as is |
| `getpid` | `fun` | [`std.system.os.windows.process.getpid`](windows/process.md#getpid) | return the current process ID |
| `pipe` | `fun` | [`std.system.os.windows.descriptor.pipe`](windows/descriptor.md#pipe) | create a unidirectional pipe |
| `set_inheritable` | `fun` | [`std.system.os.windows.descriptor.set_inheritable`](windows/descriptor.md#set_inheritable) | choose whether child processes inherit a handle |
| `ignore_sigpipe` | `fun` | [`std.system.os.windows.process.ignore_sigpipe`](windows/process.md#ignore_sigpipe) | ignore SIGPIPE for this process |
| `SignalAction` | `rec` | [`std.system.os.windows.process.SignalAction`](windows/process.md#signalaction) | a signal's disposition, which windows has none of |
| `signal_install` | `fun` | [`std.system.os.windows.process.signal_install`](windows/process.md#signal_install) | windows delivers no signals |
| `signal_restore` | `fun` | [`std.system.os.windows.process.signal_restore`](windows/process.md#signal_restore) | windows delivers no signals |
| `signal_ignored` | `fun` | [`std.system.os.windows.process.signal_ignored`](windows/process.md#signal_ignored) | windows delivers no signals |
| `console_watch` | `fun` | [`std.system.os.windows.process.console_watch`](windows/process.md#console_watch) | have the console's control events call handler, which is asked before any installed earlier |
| `console_unwatch` | `fun` | [`std.system.os.windows.process.console_unwatch`](windows/process.md#console_unwatch) | stop the console's control events from calling a handler console_watch took |
| `sleep` | `fun` | [`std.system.os.windows.clock.sleep`](windows/clock.md#sleep-1) | suspend execution for the given number of nanoseconds |
| `cpu_count` | `fun` | [`std.system.os.windows.processor.cpu_count`](windows/processor.md#cpu_count) | the number of CPUs available to this process |
| `cpu_extensions` | `fun` | [`std.system.os.windows.processor.cpu_extensions`](windows/processor.md#cpu_extensions) | whether the processor has each extension std can ask about |
| `cpu_features` | `fun` | [`std.system.os.windows.processor.cpu_features`](windows/processor.md#cpu_features) | the running processor's instruction-set extensions |
| `cpu_dit` | `fun` | [`std.system.os.windows.processor.cpu_dit`](windows/processor.md#cpu_dit) | windows offers no way to set the data-independent-timing mode |
| `thread_affinity` | `fun` | [`std.system.os.windows.processor.thread_affinity`](windows/processor.md#thread_affinity) | read the calling thread's CPU affinity, as global CPU indices |
| `set_thread_affinity` | `fun` | [`std.system.os.windows.processor.set_thread_affinity`](windows/processor.md#set_thread_affinity) | pin the calling thread to the CPUs set in words |
| `thread_priority` | `fun` | [`std.system.os.windows.thread.thread_priority`](windows/thread.md#thread_priority) | the calling thread's priority level |
| `set_thread_priority` | `fun` | [`std.system.os.windows.thread.set_thread_priority`](windows/thread.md#set_thread_priority) | move the calling thread to a priority level by its thread priority |
| `getcwd` | `fun` | [`std.system.os.windows.location.getcwd`](windows/location.md#getcwd) | get the current working directory |
| `getcwd_native` | `fun` | [`std.system.os.windows.location.getcwd_native`](windows/location.md#getcwd_native) | getcwd in UTF-16 units, as the W API gives the path: a directory whose path holds an unpaired surrogate is reported as it is |
| `executable_path` | `fun` | [`std.system.os.windows.location.executable_path`](windows/location.md#executable_path) | get the absolute path of the running executable in UTF-8 |
| `executable_path_native` | `fun` | [`std.system.os.windows.location.executable_path_native`](windows/location.md#executable_path_native) | get the absolute path of the running executable in UTF-16 units, as GetModuleFileNameW gives it: a path that holds an unpaired surrogate is reported as it is |
| `known_folder` | `fun` | [`std.system.os.windows.location.known_folder`](windows/location.md#known_folder) | a known folder's path in UTF-8, as SHGetKnownFolderPath gives it for the current user |
| `getenv` | `fun` | [`std.system.os.windows.environment.getenv`](windows/environment.md#getenv) | look up an environment variable by name |
| `getenv_native` | `fun` | [`std.system.os.windows.environment.getenv_native`](windows/environment.md#getenv_native) | getenv in UTF-16 units: the value is read with GetEnvironmentVariableW and not converted, so one holding an unpaired surrogate reads as it is |
| `environment_name_compare` | `fun` | [`std.system.os.windows.environment.environment_name_compare`](windows/environment.md#environment_name_compare) | compare complete UTF-8 names, each converted once and compared as environment_name_compare_native compares their units |
| `environment_name_compare_native` | `fun` | [`std.system.os.windows.environment.environment_name_compare_native`](windows/environment.md#environment_name_compare_native) | compare complete names in UTF-16 units as given, with the operating system's ordinal case table and no conversion, so unpaired surrogates compare as units |
| `last_error` | `fun` | [`std.system.os.windows.errors.last_error`](windows/errors.md#last_error) | the calling thread's last Win32 error as a negated POSIX errno, for a consumer that binds a kernel32 call of its own (std.terminal.windows) |
| `native_handle` | `fun` | [`std.system.os.windows.descriptor.native_handle`](windows/descriptor.md#native_handle) | the native handle behind one of std's descriptors, for a kernel32 call that takes a HANDLE, such as a console mode query on os.stdout() |
| `temp_dir` | `fun` | [`std.system.os.windows.location.temp_dir`](windows/location.md#temp_dir) | resolve the directory designated for temporary files |
| `temp_dir_native` | `fun` | [`std.system.os.windows.location.temp_dir_native`](windows/location.md#temp_dir_native) | temp_dir in UTF-16 units, under the same truncation contract with cap in units |
| `environ_native` | `fun` | [`std.system.os.windows.environment.environ_native`](windows/environment.md#environ_native) | captures the block once as UTF-16 entries, unconverted, and skips hidden drive-current-directory names |
| `wait` | `fun` | [`std.system.os.windows.child.wait`](windows/child.md#wait) | wait for a tracked child to end and reap it |
| `wait_pid` | `fun` | [`std.system.os.windows.child.wait_pid`](windows/child.md#wait_pid) | wait with no resource usage |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](shared.md#memorylimit) | the locked-memory limit in bytes |
| `MemoryStatus` | `rec` | [`std.system.os.shared.MemoryStatus`](shared.md#memorystatus) | how much memory a process may use, in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](shared.md#constants) | a limit with no bound |
| `open_file_limit` | `fun` | [`std.system.os.windows.process.open_file_limit`](windows/process.md#open_file_limit) | windows has no settable per-process descriptor limit: handles are bounded by kernel memory, so neither query nor set has a faithful answer |
| `set_open_file_limit` | `fun` | [`std.system.os.windows.process.set_open_file_limit`](windows/process.md#set_open_file_limit) | windows has no settable descriptor limit |
| `locked_memory_limit` | `fun` | [`std.system.os.windows.process.locked_memory_limit`](windows/process.md#locked_memory_limit) | windows bounds VirtualLock by process working set rather than a fixed rlimit |
| `memory_status` | `fun` | [`std.system.os.windows.memory.memory_status`](windows/memory.md#memory_status) | read how much memory this process may use |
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
| `AF_INET` | `val` | [`std.system.os.windows.socket.AF_INET`](windows/socket.md#constants) | sockets |
| `AF_INET6` | `val` | [`std.system.os.windows.socket.AF_INET6`](windows/socket.md#constants) |  |
| `SOCK_STREAM` | `val` | [`std.system.os.windows.socket.SOCK_STREAM`](windows/socket.md#constants) |  |
| `SOCK_DGRAM` | `val` | [`std.system.os.windows.socket.SOCK_DGRAM`](windows/socket.md#constants) |  |
| `SOL_SOCKET` | `val` | [`std.system.os.windows.socket.SOL_SOCKET`](windows/socket.md#constants) |  |
| `SO_UNSUPPORTED` | `val` | [`std.system.os.windows.socket.SO_UNSUPPORTED`](windows/socket.md#constants) |  |
| `SO_REUSEADDR` | `val` | [`std.system.os.windows.socket.SO_REUSEADDR`](windows/socket.md#constants) |  |
| `SO_REUSEPORT` | `val` | [`std.system.os.windows.socket.SO_REUSEPORT`](windows/socket.md#constants) |  |
| `SO_EXCLUSIVEADDRUSE` | `val` | [`std.system.os.windows.socket.SO_EXCLUSIVEADDRUSE`](windows/socket.md#constants) |  |
| `SO_KEEPALIVE` | `val` | [`std.system.os.windows.socket.SO_KEEPALIVE`](windows/socket.md#constants) |  |
| `SO_SNDBUF` | `val` | [`std.system.os.windows.socket.SO_SNDBUF`](windows/socket.md#constants) |  |
| `SO_RCVBUF` | `val` | [`std.system.os.windows.socket.SO_RCVBUF`](windows/socket.md#constants) |  |
| `SO_LINGER` | `val` | [`std.system.os.windows.socket.SO_LINGER`](windows/socket.md#constants) |  |
| `SO_RCVTIMEO` | `val` | [`std.system.os.windows.socket.SO_RCVTIMEO`](windows/socket.md#constants) |  |
| `IPPROTO_IP` | `val` | [`std.system.os.windows.socket.IPPROTO_IP`](windows/socket.md#constants) |  |
| `IPPROTO_TCP` | `val` | [`std.system.os.windows.socket.IPPROTO_TCP`](windows/socket.md#constants) |  |
| `IPPROTO_IPV6` | `val` | [`std.system.os.windows.socket.IPPROTO_IPV6`](windows/socket.md#constants) |  |
| `IP_TOS` | `val` | [`std.system.os.windows.socket.IP_TOS`](windows/socket.md#constants) |  |
| `IPV6_V6ONLY` | `val` | [`std.system.os.windows.socket.IPV6_V6ONLY`](windows/socket.md#constants) |  |
| `IPV6_TCLASS` | `val` | [`std.system.os.windows.socket.IPV6_TCLASS`](windows/socket.md#constants) |  |
| `TCP_NODELAY` | `val` | [`std.system.os.windows.socket.TCP_NODELAY`](windows/socket.md#constants) |  |
| `TCP_KEEPIDLE` | `val` | [`std.system.os.windows.socket.TCP_KEEPIDLE`](windows/socket.md#constants) |  |
| `TCP_KEEPINTVL` | `val` | [`std.system.os.windows.socket.TCP_KEEPINTVL`](windows/socket.md#constants) |  |
| `TCP_KEEPCNT` | `val` | [`std.system.os.windows.socket.TCP_KEEPCNT`](windows/socket.md#constants) |  |
| `TCP_FASTOPEN` | `val` | [`std.system.os.windows.socket.TCP_FASTOPEN`](windows/socket.md#constants) |  |
| `SHUT_RD` | `val` | [`std.system.os.windows.socket.SHUT_RD`](windows/socket.md#constants) |  |
| `SHUT_WR` | `val` | [`std.system.os.windows.socket.SHUT_WR`](windows/socket.md#constants) |  |
| `SHUT_RDWR` | `val` | [`std.system.os.windows.socket.SHUT_RDWR`](windows/socket.md#constants) |  |
| `SOCKADDR_IN_SIZE` | `val` | [`std.system.os.windows.socket.SOCKADDR_IN_SIZE`](windows/socket.md#constants) | socket address sizes |
| `SOCKADDR_IN6_SIZE` | `val` | [`std.system.os.windows.socket.SOCKADDR_IN6_SIZE`](windows/socket.md#constants) |  |
| `SOCKADDR_STORAGE_SIZE` | `val` | [`std.system.os.windows.socket.SOCKADDR_STORAGE_SIZE`](windows/socket.md#constants) |  |
| `sock_send` | `fun` | [`std.system.os.windows.socket.sock_send`](windows/socket.md#sock_send) | send up to len bytes on a connected socket |
| `sock_recv` | `fun` | [`std.system.os.windows.socket.sock_recv`](windows/socket.md#sock_recv) | receive up to len bytes from a connected socket |
| `sock_close` | `fun` | [`std.system.os.windows.socket.sock_close`](windows/socket.md#sock_close) | close a socket |
| `sock_create` | `fun` | [`std.system.os.windows.socket.sock_create`](windows/socket.md#sock_create) | sock_create_flags for a blocking, non-inheritable socket |
| `sock_create_flags` | `fun` | [`std.system.os.windows.socket.sock_create_flags`](windows/socket.md#sock_create_flags) | create an overlapped socket |
| `sock_bind` | `fun` | [`std.system.os.windows.socket.sock_bind`](windows/socket.md#sock_bind) | bind a socket to an address |
| `sock_listen` | `fun` | [`std.system.os.windows.socket.sock_listen`](windows/socket.md#sock_listen) | mark a bound socket as listening |
| `sock_accept` | `fun` | [`std.system.os.windows.socket.sock_accept`](windows/socket.md#sock_accept) | sock_accept_flags for a blocking, non-inheritable socket |
| `sock_accept_flags` | `fun` | [`std.system.os.windows.socket.sock_accept_flags`](windows/socket.md#sock_accept_flags) | accept a connection on a listening socket |
| `sock_connect` | `fun` | [`std.system.os.windows.socket.sock_connect`](windows/socket.md#sock_connect) | connect a socket to an address |
| `sock_sendto` | `fun` | [`std.system.os.windows.socket.sock_sendto`](windows/socket.md#sock_sendto) | send a datagram to an address |
| `sock_recvfrom` | `fun` | [`std.system.os.windows.socket.sock_recvfrom`](windows/socket.md#sock_recvfrom) | receive a datagram and its sender's address |
| `sock_shutdown` | `fun` | [`std.system.os.windows.socket.sock_shutdown`](windows/socket.md#sock_shutdown) | shut down one or both directions of a socket |
| `sock_setopt` | `fun` | [`std.system.os.windows.socket.sock_setopt`](windows/socket.md#sock_setopt) | set a socket option |
| `sock_getopt` | `fun` | [`std.system.os.windows.socket.sock_getopt`](windows/socket.md#sock_getopt) | read a socket option |
| `sock_unacknowledged` | `fun` | [`std.system.os.windows.socket.sock_unacknowledged`](windows/socket.md#sock_unacknowledged) | how many of the bytes a TCP socket has taken its peer has yet to acknowledge |
| `sock_local_addr` | `fun` | [`std.system.os.windows.socket.sock_local_addr`](windows/socket.md#sock_local_addr) | the address a socket is bound to |
| `sock_remote_addr` | `fun` | [`std.system.os.windows.socket.sock_remote_addr`](windows/socket.md#sock_remote_addr) | the address of a socket's peer |
| `sock_inheritable` | `fun` | [`std.system.os.windows.socket.sock_inheritable`](windows/socket.md#sock_inheritable) | whether child processes inherit a socket |
| `sock_set_nonblocking` | `fun` | [`std.system.os.windows.socket.sock_set_nonblocking`](windows/socket.md#sock_set_nonblocking) | switch a socket between blocking and nonblocking |
| `sock_connect_begin` | `fun` | [`std.system.os.windows.socket.sock_connect_begin`](windows/socket.md#sock_connect_begin) | start a connect on a nonblocking socket |
| `sock_connect_poll` | `fun` | [`std.system.os.windows.socket.sock_connect_poll`](windows/socket.md#sock_connect_poll) | ask whether a connect sock_connect_begin started has settled, without waiting |
| `CONNECT_PENDING` | `val` | [`std.system.os.windows.socket.CONNECT_PENDING`](windows/socket.md#constants) | what sock_connect_begin and sock_connect_poll return while the connect is in flight |
| `local_endpoint_identity` | `fun` | [`std.system.os.windows.link.local_endpoint_identity`](windows/link.md#local_endpoint_identity) | the volume and file index of the AF_UNIX socket a UTF-8 path names |
| `IO_EVENT_READ` | `val` | [`std.system.os.shared.IO_EVENT_READ`](shared.md#constants) | what a completion reports, as bits |
| `IO_EVENT_WRITE` | `val` | [`std.system.os.shared.IO_EVENT_WRITE`](shared.md#constants) |  |
| `IO_EVENT_ERROR` | `val` | [`std.system.os.shared.IO_EVENT_ERROR`](shared.md#constants) |  |
| `IO_EVENT_HANGUP` | `val` | [`std.system.os.shared.IO_EVENT_HANGUP`](shared.md#constants) |  |
| `IO_EVENT_WAKE` | `val` | [`std.system.os.shared.IO_EVENT_WAKE`](shared.md#constants) |  |
| `IoCompletion` | `rec` | [`std.system.os.shared.IoCompletion`](shared.md#iocompletion) | one completion a poll collected |
| `io_queue_create` | `fun` | [`std.system.os.windows.completion.io_queue_create`](windows/completion.md#io_queue_create) | create an io completion port for queue |
| `io_queue_attach` | `fun` | [`std.system.os.windows.completion.io_queue_attach`](windows/completion.md#io_queue_attach) | every completion for resource reports source |
| `io_queue_detach` | `fun` | [`std.system.os.windows.completion.io_queue_detach`](windows/completion.md#io_queue_detach) | resource leaves the completion port it is attached to, so another queue can attach it |
| `io_queue_poll` | `fun` | [`std.system.os.windows.completion.io_queue_poll`](windows/completion.md#io_queue_poll) | context is the stable OVERLAPPED address, flags carries transferred bytes and source comes from the completion key |
| `io_queue_restore` | `fun` | [`std.system.os.windows.completion.io_queue_restore`](windows/completion.md#io_queue_restore) | move one dequeued packet to the tail without changing its portable status |
| `io_queue_wait` | `fun` | [`std.system.os.windows.completion.io_queue_wait`](windows/completion.md#io_queue_wait) | take one completion and discard it |
| `io_queue_wake` | `fun` | [`std.system.os.windows.completion.io_queue_wake`](windows/completion.md#io_queue_wake) | wake a thread waiting on the queue |
| `io_queue_close` | `fun` | [`std.system.os.windows.completion.io_queue_close`](windows/completion.md#io_queue_close) | close a queue's port |
| `WatchPort` | `rec` | [`std.system.os.windows.watch.WatchPort`](windows/watch.md#watchport) | a watcher: an event every finished read signals and the slots reading, held by its caller at a fixed address from watch_open to watch_close |
| `WatchSlot` | `rec` | [`std.system.os.windows.watch.WatchSlot`](windows/watch.md#watchslot) | one watch, held by its caller at a fixed address from watch_add to watch_drop |
| `watch_open` | `fun` | [`std.system.os.windows.watch.watch_open`](windows/watch.md#watch_open) | open a watcher with no watches |
| `watch_close` | `fun` | [`std.system.os.windows.watch.watch_close`](windows/watch.md#watch_close) | close a watcher, ending every watch added to it and leaving the queue it attends |
| `watch_waitable` | `fun` | [`std.system.os.windows.watch.watch_waitable`](windows/watch.md#watch_waitable) | what a wait can watch beside others: signalled once a notice can be read |
| `watch_attend` | `fun` | [`std.system.os.windows.watch.watch_attend`](windows/watch.md#watch_attend) | have queue's wait return once the watcher has a notice to read: a wait completion packet (windows 8 and later) makes the watcher's event a completion on the queue's port |
| `watch_leave` | `fun` | [`std.system.os.windows.watch.watch_leave`](windows/watch.md#watch_leave) | take the watcher off a queue watch_attend put it on |
| `watch_add` | `fun` | [`std.system.os.windows.watch.watch_add`](windows/watch.md#watch_add) | watch_add_native for a UTF-8 path, converted once |
| `watch_drop` | `fun` | [`std.system.os.windows.watch.watch_drop`](windows/watch.md#watch_drop) | end a watch, whose slot its caller may then release |
| `watch_read` | `fun` | [`std.system.os.windows.watch.watch_read`](windows/watch.md#watch_read) | read the notices waiting, without waiting for one |
| `watch_add_native` | `fun` | [`std.system.os.windows.watch.watch_add_native`](windows/watch.md#watch_add_native) | watch what a native name names against dirfd, as kind says |
| `io_queue_cancel` | `fun` | [`std.system.os.windows.completion.io_queue_cancel`](windows/completion.md#io_queue_cancel) | cancel one outstanding request on resource |
| `sock_async_accept` | `fun` | [`std.system.os.windows.overlapped.sock_async_accept`](windows/overlapped.md#sock_async_accept) | start an overlapped AcceptEx on listener into accepted |
| `sock_async_connect` | `fun` | [`std.system.os.windows.overlapped.sock_async_connect`](windows/overlapped.md#sock_async_connect) | start an overlapped ConnectEx to address on a bound socket |
| `sock_async_receive` | `fun` | [`std.system.os.windows.overlapped.sock_async_receive`](windows/overlapped.md#sock_async_receive) | start an overlapped WSARecv into count WSABUFs |
| `sock_async_send` | `fun` | [`std.system.os.windows.overlapped.sock_async_send`](windows/overlapped.md#sock_async_send) | start an overlapped WSASend from count WSABUFs |
| `sock_async_send_file` | `fun` | [`std.system.os.windows.overlapped.sock_async_send_file`](windows/overlapped.md#sock_async_send_file) | start an overlapped TransmitFile of part of a file |
| `sock_send_file_end` | `fun` | [`std.system.os.windows.overlapped.sock_send_file_end`](windows/overlapped.md#sock_send_file_end) | let go of what a file send read through, once its request ended |
| `sock_async_receive_message` | `fun` | [`std.system.os.windows.overlapped.sock_async_receive_message`](windows/overlapped.md#sock_async_receive_message) | start an overlapped WSARecvMsg into a WSAMSG |
| `sock_pending_bytes` | `fun` | [`std.system.os.windows.overlapped.sock_pending_bytes`](windows/overlapped.md#sock_pending_bytes) | the bytes queued for reading on a socket |
| `sock_receive_message_ready` | `fun` | [`std.system.os.windows.overlapped.sock_receive_message_ready`](windows/overlapped.md#sock_receive_message_ready) | receive one message now, without an overlapped operation |
| `sock_async_send_message` | `fun` | [`std.system.os.windows.overlapped.sock_async_send_message`](windows/overlapped.md#sock_async_send_message) | start an overlapped WSASendMsg from a WSAMSG |
| `sock_async_result` | `fun` | [`std.system.os.windows.overlapped.sock_async_result`](windows/overlapped.md#sock_async_result) | the outcome of an overlapped socket request |
| `sock_accept_context` | `fun` | [`std.system.os.windows.overlapped.sock_accept_context`](windows/overlapped.md#sock_accept_context) | give a socket AcceptEx accepted its listener's context |
| `sock_connect_context` | `fun` | [`std.system.os.windows.overlapped.sock_connect_context`](windows/overlapped.md#sock_connect_context) | update a socket ConnectEx connected to its connected context |
| `sock_set_rcvtimeo` | `fun` | [`std.system.os.windows.socket.sock_set_rcvtimeo`](windows/socket.md#sock_set_rcvtimeo) | set the receive timeout on a socket |
| `sock_wait_readable` | `fun` | [`std.system.os.windows.socket.sock_wait_readable`](windows/socket.md#sock_wait_readable) | wait until a receive on a socket would not block, or the time passes |
| `DNS_HOSTS_PATH` | `val` | [`std.system.os.windows.socket.DNS_HOSTS_PATH`](windows/socket.md#constants) | dns |
| `random_fill` | `fun` | [`std.system.os.windows.entropy.random_fill`](windows/entropy.md#random_fill) | random |
| `thread_spawn` | `fun` | [`std.system.os.windows.thread.thread_spawn`](windows/thread.md#thread_spawn) | threads |
| `thread_join` | `fun` | [`std.system.os.windows.thread.thread_join`](windows/thread.md#thread_join) | wait for a thread thread_spawn made to end and close its handle |
| `thread_detach` | `fun` | [`std.system.os.windows.thread.thread_detach`](windows/thread.md#thread_detach) | close a spawned thread's handle and let it run on unjoined |
| `thread_current_id` | `fun` | [`std.system.os.windows.thread.thread_current_id`](windows/thread.md#thread_current_id) | the calling thread's id |
| `thread_current_name` | `fun` | [`std.system.os.windows.thread.thread_current_name`](windows/thread.md#thread_current_name) | the calling thread's description, which must be ASCII |
| `thread_wait` | `fun` | [`std.system.os.windows.thread.thread_wait`](windows/thread.md#thread_wait) | block until the value at addr changes from expected |
| `thread_wait_until` | `fun` | [`std.system.os.windows.thread.thread_wait_until`](windows/thread.md#thread_wait_until) | block until the word changes or an absolute monotonic deadline is reached |
| `thread_wake` | `fun` | [`std.system.os.windows.thread.thread_wake`](windows/thread.md#thread_wake) | wake one thread blocked on WaitOnAddress at addr |
| `thread_wake_all` | `fun` | [`std.system.os.windows.thread.thread_wake_all`](windows/thread.md#thread_wake_all) | wake every thread blocked on WaitOnAddress at addr |
| `thread_block` | `fun` | [`std.system.os.windows.thread.thread_block`](windows/thread.md#thread_block) | the calling thread's block, read from its TEB without a system call |
| `thread_block_enter` | `fun` | [`std.system.os.windows.thread.thread_block_enter`](windows/thread.md#thread_block_enter) | install block as the calling thread's |
| `thread_exit_arm` | `fun` | [`std.system.os.windows.thread.thread_exit_arm`](windows/thread.md#thread_exit_arm) | run f(arg) when the calling thread ends, through a fiber-local callback |
| `stack_bounds` | `fun` | [`std.system.os.windows.thread.stack_bounds`](windows/thread.md#stack_bounds) | the calling thread's stack bounds, read from its TEB without a system call |
| `running_under_wine` | `fun` | [`std.system.os.windows.process.running_under_wine`](windows/process.md#running_under_wine) | runtime environment |
| `clock_gettime` | `fun` | [`std.system.os.windows.clock.clock_gettime`](windows/clock.md#clock_gettime) | time |
| `error_kind` | `fun` | [`std.system.os.errors.error_kind`](errors.md#error_kind) | errno |
| `error_message` | `fun` | [`std.system.os.windows.errors.error_message`](windows/errors.md#error_message) | the text for a negated errno code, "unknown error" for one with none |

