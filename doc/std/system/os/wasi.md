[std](../../README.md) / [system](../README.md) / [os](README.md) / **wasi**

# std.system.os.wasi

wasi OS interface with one implementation per preview

forwards the complete surface of the selected row. mach names one environment
of the wasi system, preview1, so one row is selected here, and a later preview
is its own module beside std.system.os.wasi.preview1 exporting this surface,
selected on this line and given its capability row in std.system.capability.

Source: [`src/system/os/wasi.mach`](../../../../src/system/os/wasi.mach)

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `stat_t` | `rec` | [`std.system.os.wasi.preview1.stat_t`](wasi/preview1.md#stat_t) | kernel ABI types |
| `timespec` | `rec` | [`std.system.os.wasi.preview1.timespec`](wasi/preview1.md#timespec) | time specification with seconds and nanoseconds |
| `DirectoryCursor` | `rec` | [`std.system.os.wasi.preview1.DirectoryCursor`](wasi/preview1.md#directorycursor) | an open enumeration of one directory descriptor's entries |
| `DirectoryEntry` | `rec` | [`std.system.os.shared.DirectoryEntry`](shared.md#directoryentry) | the name is borrowed until the next cursor operation, including eof or failure |
| `DirectoryInitResult` | `rec` | [`std.system.os.shared.DirectoryInitResult`](shared.md#directoryinitresult) | initialization failure and failed duplicate cleanup remain independent |
| `separator` | `val` | [`std.system.os.wasi.shared.separator`](wasi/shared.md#constants) | path |
| `STDIN_FD` | `val` | [`std.system.os.wasi.shared.STDIN_FD`](wasi/shared.md#constants) | constants |
| `STDOUT_FD` | `val` | [`std.system.os.wasi.shared.STDOUT_FD`](wasi/shared.md#constants) |  |
| `STDERR_FD` | `val` | [`std.system.os.wasi.shared.STDERR_FD`](wasi/shared.md#constants) |  |
| `O_RDONLY` | `val` | [`std.system.os.wasi.shared.O_RDONLY`](wasi/shared.md#constants) |  |
| `O_WRONLY` | `val` | [`std.system.os.wasi.shared.O_WRONLY`](wasi/shared.md#constants) |  |
| `O_RDWR` | `val` | [`std.system.os.wasi.shared.O_RDWR`](wasi/shared.md#constants) |  |
| `O_CREAT` | `val` | [`std.system.os.wasi.shared.O_CREAT`](wasi/shared.md#constants) |  |
| `O_EXCL` | `val` | [`std.system.os.wasi.shared.O_EXCL`](wasi/shared.md#constants) |  |
| `O_TRUNC` | `val` | [`std.system.os.wasi.shared.O_TRUNC`](wasi/shared.md#constants) |  |
| `O_APPEND` | `val` | [`std.system.os.wasi.shared.O_APPEND`](wasi/shared.md#constants) |  |
| `O_NONBLOCK` | `val` | [`std.system.os.wasi.shared.O_NONBLOCK`](wasi/shared.md#constants) |  |
| `O_DIRECTORY` | `val` | [`std.system.os.wasi.shared.O_DIRECTORY`](wasi/shared.md#constants) |  |
| `O_NOFOLLOW` | `val` | [`std.system.os.wasi.shared.O_NOFOLLOW`](wasi/shared.md#constants) |  |
| `AT_FDCWD` | `val` | [`std.system.os.wasi.shared.AT_FDCWD`](wasi/shared.md#constants) | the preview has no working directory, so this names the root the preopens hang off |
| `AT_SYMLINK_NOFOLLOW` | `val` | [`std.system.os.wasi.shared.AT_SYMLINK_NOFOLLOW`](wasi/shared.md#constants) |  |
| `AT_REMOVEDIR` | `val` | [`std.system.os.wasi.shared.AT_REMOVEDIR`](wasi/shared.md#constants) |  |
| `X_OK` | `val` | [`std.system.os.wasi.shared.X_OK`](wasi/shared.md#constants) | the access mode that asks whether a file may be executed |
| `LOCK_SH` | `val` | [`std.system.os.wasi.shared.LOCK_SH`](wasi/shared.md#constants) |  |
| `LOCK_EX` | `val` | [`std.system.os.wasi.shared.LOCK_EX`](wasi/shared.md#constants) |  |
| `LOCK_NB` | `val` | [`std.system.os.wasi.shared.LOCK_NB`](wasi/shared.md#constants) |  |
| `LOCK_UN` | `val` | [`std.system.os.wasi.shared.LOCK_UN`](wasi/shared.md#constants) |  |
| `S_IFMT` | `val` | [`std.system.os.wasi.shared.S_IFMT`](wasi/shared.md#constants) |  |
| `S_IFDIR` | `val` | [`std.system.os.wasi.shared.S_IFDIR`](wasi/shared.md#constants) |  |
| `S_IFREG` | `val` | [`std.system.os.wasi.shared.S_IFREG`](wasi/shared.md#constants) |  |
| `S_IFLNK` | `val` | [`std.system.os.wasi.shared.S_IFLNK`](wasi/shared.md#constants) |  |
| `WNOHANG` | `val` | [`std.system.os.wasi.shared.WNOHANG`](wasi/shared.md#constants) |  |
| `CLOCK_REALTIME` | `val` | [`std.system.os.wasi.shared.CLOCK_REALTIME`](wasi/shared.md#constants) |  |
| `CLOCK_MONOTONIC` | `val` | [`std.system.os.wasi.shared.CLOCK_MONOTONIC`](wasi/shared.md#constants) |  |
| `EPERM` | `val` | [`std.system.os.wasi.shared.EPERM`](wasi/shared.md#constants) |  |
| `ENOENT` | `val` | [`std.system.os.wasi.shared.ENOENT`](wasi/shared.md#constants) |  |
| `ESRCH` | `val` | [`std.system.os.wasi.shared.ESRCH`](wasi/shared.md#constants) |  |
| `EINTR` | `val` | [`std.system.os.wasi.shared.EINTR`](wasi/shared.md#constants) |  |
| `EIO` | `val` | [`std.system.os.wasi.shared.EIO`](wasi/shared.md#constants) |  |
| `ENXIO` | `val` | [`std.system.os.wasi.shared.ENXIO`](wasi/shared.md#constants) |  |
| `E2BIG` | `val` | [`std.system.os.wasi.shared.E2BIG`](wasi/shared.md#constants) |  |
| `EBADF` | `val` | [`std.system.os.wasi.shared.EBADF`](wasi/shared.md#constants) |  |
| `ECHILD` | `val` | [`std.system.os.wasi.shared.ECHILD`](wasi/shared.md#constants) |  |
| `EAGAIN` | `val` | [`std.system.os.wasi.shared.EAGAIN`](wasi/shared.md#constants) |  |
| `ENOMEM` | `val` | [`std.system.os.wasi.shared.ENOMEM`](wasi/shared.md#constants) |  |
| `EACCES` | `val` | [`std.system.os.wasi.shared.EACCES`](wasi/shared.md#constants) |  |
| `EFAULT` | `val` | [`std.system.os.wasi.shared.EFAULT`](wasi/shared.md#constants) |  |
| `EBUSY` | `val` | [`std.system.os.wasi.shared.EBUSY`](wasi/shared.md#constants) |  |
| `EEXIST` | `val` | [`std.system.os.wasi.shared.EEXIST`](wasi/shared.md#constants) |  |
| `ENODEV` | `val` | [`std.system.os.wasi.shared.ENODEV`](wasi/shared.md#constants) |  |
| `ENOTDIR` | `val` | [`std.system.os.wasi.shared.ENOTDIR`](wasi/shared.md#constants) |  |
| `EISDIR` | `val` | [`std.system.os.wasi.shared.EISDIR`](wasi/shared.md#constants) |  |
| `EINVAL` | `val` | [`std.system.os.wasi.shared.EINVAL`](wasi/shared.md#constants) |  |
| `ENFILE` | `val` | [`std.system.os.wasi.shared.ENFILE`](wasi/shared.md#constants) |  |
| `EMFILE` | `val` | [`std.system.os.wasi.shared.EMFILE`](wasi/shared.md#constants) |  |
| `ETXTBSY` | `val` | [`std.system.os.wasi.shared.ETXTBSY`](wasi/shared.md#constants) |  |
| `ENOSPC` | `val` | [`std.system.os.wasi.shared.ENOSPC`](wasi/shared.md#constants) |  |
| `EROFS` | `val` | [`std.system.os.wasi.shared.EROFS`](wasi/shared.md#constants) |  |
| `EPIPE` | `val` | [`std.system.os.wasi.shared.EPIPE`](wasi/shared.md#constants) |  |
| `ENAMETOOLONG` | `val` | [`std.system.os.wasi.shared.ENAMETOOLONG`](wasi/shared.md#constants) |  |
| `ERANGE` | `val` | [`std.system.os.wasi.shared.ERANGE`](wasi/shared.md#constants) |  |
| `ENOTEMPTY` | `val` | [`std.system.os.wasi.shared.ENOTEMPTY`](wasi/shared.md#constants) |  |
| `ELOOP` | `val` | [`std.system.os.wasi.shared.ELOOP`](wasi/shared.md#constants) |  |
| `ENOTSUP` | `val` | [`std.system.os.wasi.shared.ENOTSUP`](wasi/shared.md#constants) |  |
| `ETIMEDOUT` | `val` | [`std.system.os.wasi.shared.ETIMEDOUT`](wasi/shared.md#constants) |  |
| `allocate` | `fun` | [`std.memory.linear.allocate`](../../memory/linear.md#allocate) | memory |
| `allocate_aligned` | `fun` | [`std.system.os.wasi.shared.allocate_aligned`](wasi/shared.md#allocate_aligned) | allocate pages aligned to align |
| `deallocate` | `fun` | [`std.system.os.wasi.shared.deallocate`](wasi/shared.md#deallocate) | keep pages for the next allocate, merged with their neighbours |
| `reserve` | `fun` | [`std.system.os.wasi.shared.reserve`](wasi/shared.md#reserve) | linear memory has no reservation, so the whole range is taken zero filled now and commit has nothing left to do |
| `commit` | `fun` | [`std.system.os.wasi.shared.commit`](wasi/shared.md#commit) | every page reserve returned is already usable |
| `reallocate` | `fun` | [`std.memory.linear.reallocate`](../../memory/linear.md#reallocate) | resize a page allocation, in place when its pages still hold it |
| `grow` | `fun` | [`std.system.os.wasi.shared.grow`](wasi/shared.md#grow) | grow pages in place, since linear memory never moves a byte |
| `heap_region_base` | `fun` | [`std.memory.linear.heap_region_base`](../../memory/linear.md#heap_region_base) | the first address past what has been handed out |
| `heap_region_extend` | `fun` | [`std.memory.linear.heap_region_extend`](../../memory/linear.md#heap_region_extend) | move the region's end up to addr |
| `protect` | `fun` | [`std.system.os.wasi.shared.protect`](wasi/shared.md#protect) | linear memory has one protection, every page readable and writable |
| `lock` | `fun` | [`std.system.os.wasi.shared.lock`](wasi/shared.md#lock) | linear memory cannot be locked, so locking a region always fails |
| `unlock` | `fun` | [`std.system.os.wasi.shared.unlock`](wasi/shared.md#unlock) | linear memory cannot be locked, so unlocking a region always fails |
| `advise` | `fun` | [`std.system.os.wasi.shared.advise`](wasi/shared.md#advise) | linear memory takes no access advice, so advising always fails |
| `page_size` | `fun` | [`std.memory.linear.page_size`](../../memory/linear.md#page_size) | the wasm page size, 64 KiB, which every allocation here is counted in |
| `map_alignment` | `fun` | [`std.system.os.wasi.shared.map_alignment`](wasi/shared.md#map_alignment) | the alignment map_file requires of an offset, the wasm page size |
| `map_file` | `fun` | [`std.system.os.wasi.preview1.map_file`](wasi/preview1.md#map_file) | the preview cannot map files, so this always fails |
| `sync_file` | `fun` | [`std.system.os.wasi.preview1.sync_file`](wasi/preview1.md#sync_file) | the preview cannot map files, so there is no mapping to flush |
| `read` | `fun` | [`std.system.os.wasi.preview1.read`](wasi/preview1.md#read) | files |
| `write` | `fun` | [`std.system.os.wasi.preview1.write`](wasi/preview1.md#write) | write bytes to a file descriptor |
| `write_vector` | `fun` | [`std.system.os.wasi.preview1.write_vector`](wasi/preview1.md#write_vector) | write several buffers to a file descriptor in order, in one call |
| `read_at` | `fun` | [`std.system.os.wasi.preview1.read_at`](wasi/preview1.md#read_at) | read bytes at a file offset without moving the descriptor offset |
| `write_at` | `fun` | [`std.system.os.wasi.preview1.write_at`](wasi/preview1.md#write_at) | write bytes at a file offset without moving the descriptor offset |
| `open` | `fun` | [`std.system.os.wasi.preview1.open`](wasi/preview1.md#open) | open a path, the rights asked for cut to what its directory may pass on |
| `open_native` | `fun` | [`std.system.os.wasi.preview1.open`](wasi/preview1.md#open) | open a path, the rights asked for cut to what its directory may pass on |
| `close` | `fun` | [`std.system.os.wasi.preview1.close`](wasi/preview1.md#close) | close a file descriptor |
| `sync_fd` | `fun` | [`std.system.os.wasi.preview1.sync_fd`](wasi/preview1.md#sync_fd) | the preview syncs files, and a host may refuse a directory, which is the host not supporting it rather than a bad descriptor |
| `stat` | `fun` | [`std.system.os.wasi.preview1.stat`](wasi/preview1.md#stat) | get file status by file descriptor |
| `stat_identity` | `fun` | [`std.system.os.wasi.preview1.stat_identity`](wasi/preview1.md#stat_identity) | the metadata and the identity of the object a descriptor holds |
| `set_mode` | `fun` | [`std.system.os.wasi.preview1.set_mode`](wasi/preview1.md#set_mode) | the preview has no permission bits, so setting them always fails |
| `set_mode_at` | `fun` | [`std.system.os.wasi.preview1.set_mode_at`](wasi/preview1.md#set_mode_at) | the preview has no permission bits, so setting them always fails |
| `set_mode_at_native` | `fun` | [`std.system.os.wasi.preview1.set_mode_at`](wasi/preview1.md#set_mode_at) | the preview has no permission bits, so setting them always fails |
| `file_identity` | `fun` | [`std.system.os.wasi.preview1.file_identity`](wasi/preview1.md#file_identity) | the identity of the file a descriptor names, retaining nothing after the call |
| `identity_at` | `fun` | [`std.system.os.wasi.preview1.identity_at`](wasi/preview1.md#identity_at) | the identity of the entry path names, without following a final symlink |
| `identity_at_native` | `fun` | [`std.system.os.wasi.preview1.identity_at`](wasi/preview1.md#identity_at) | the identity of the entry path names, without following a final symlink |
| `retain_identity_at` | `fun` | [`std.system.os.wasi.preview1.retain_identity_at`](wasi/preview1.md#retain_identity_at) | a handle that only names a file does not exist here, so metadata alone is ENOTSUP |
| `retain_identity_at_native` | `fun` | [`std.system.os.wasi.preview1.retain_identity_at`](wasi/preview1.md#retain_identity_at) | a handle that only names a file does not exist here, so metadata alone is ENOTSUP |
| `publication_capabilities` | `fun` | [`std.system.os.wasi.preview1.publication_capabilities`](wasi/preview1.md#publication_capabilities) | no file claims without advisory locks |
| `stat_path` | `fun` | [`std.system.os.wasi.preview1.stat_path`](wasi/preview1.md#stat_path) | get file status of a path, an absolute or AT_FDCWD path resolved onto a preopen |
| `stat_path_native` | `fun` | [`std.system.os.wasi.preview1.stat_path`](wasi/preview1.md#stat_path) | get file status of a path, an absolute or AT_FDCWD path resolved onto a preopen |
| `stat_mode` | `fun` | [`std.system.os.wasi.preview1.stat_mode`](wasi/preview1.md#stat_mode) | read the mode word from a filled stat buffer, the file type alone here |
| `stat_birth` | `fun` | [`std.system.os.wasi.preview1.stat_birth`](wasi/preview1.md#stat_birth) | the birth time of a stat record, which preview1 filestat does not carry |
| `unlink` | `fun` | [`std.system.os.wasi.preview1.unlink`](wasi/preview1.md#unlink) | remove a file or directory, an absolute or AT_FDCWD path resolved onto a preopen |
| `unlink_native` | `fun` | [`std.system.os.wasi.preview1.unlink`](wasi/preview1.md#unlink) | remove a file or directory, an absolute or AT_FDCWD path resolved onto a preopen |
| `unlink_force` | `fun` | [`std.system.os.wasi.preview1.unlink_force`](wasi/preview1.md#unlink_force) | unlink, for a rooted entry whose attributes may protect it: no attribute protects an entry here, so it is unlink with the working directory refused |
| `unlink_force_native` | `fun` | [`std.system.os.wasi.preview1.unlink_force`](wasi/preview1.md#unlink_force) | unlink, for a rooted entry whose attributes may protect it: no attribute protects an entry here, so it is unlink with the working directory refused |
| `rename` | `fun` | [`std.system.os.wasi.preview1.rename`](wasi/preview1.md#rename) | rename a file, an absolute or AT_FDCWD path resolved onto a preopen |
| `rename_native` | `fun` | [`std.system.os.wasi.preview1.rename`](wasi/preview1.md#rename) | rename a file, an absolute or AT_FDCWD path resolved onto a preopen |
| `symlink` | `fun` | [`std.system.os.wasi.preview1.symlink`](wasi/preview1.md#symlink) | create a symbolic link at linkpath pointing to target |
| `symlink_native` | `fun` | [`std.system.os.wasi.preview1.symlink`](wasi/preview1.md#symlink) | create a symbolic link at linkpath pointing to target |
| `read_link` | `fun` | [`std.system.os.wasi.preview1.read_link`](wasi/preview1.md#read_link) | read the target a symbolic link holds, as it was stored and not resolved |
| `read_link_native` | `fun` | [`std.system.os.wasi.preview1.read_link`](wasi/preview1.md#read_link) | read the target a symbolic link holds, as it was stored and not resolved |
| `make_dir` | `fun` | [`std.system.os.wasi.preview1.make_dir`](wasi/preview1.md#make_dir) | create a directory, an absolute or AT_FDCWD path resolved onto a preopen |
| `make_dir_native` | `fun` | [`std.system.os.wasi.preview1.make_dir`](wasi/preview1.md#make_dir) | create a directory, an absolute or AT_FDCWD path resolved onto a preopen |
| `directory_init` | `fun` | [`std.system.os.wasi.preview1.directory_init`](wasi/preview1.md#directory_init) | start enumerating a directory descriptor |
| `directory_next` | `fun` | [`std.system.os.wasi.preview1.directory_next`](wasi/preview1.md#directory_next) | read the next entry of a directory |
| `directory_refused_native` | `fun` | [`std.system.os.wasi.preview1.directory_refused_native`](wasi/preview1.md#directory_refused_native) | the name the last directory_next refused, of which this system has none, since its names are UTF-8 |
| `directory_dnit` | `fun` | [`std.system.os.wasi.preview1.directory_dnit`](wasi/preview1.md#directory_dnit) | end an enumeration and release the cursor's buffer |
| `access` | `fun` | [`std.system.os.wasi.preview1.access`](wasi/preview1.md#access) | check that a path exists, as the preview has no permission bits to test mode against |
| `access_native` | `fun` | [`std.system.os.wasi.preview1.access`](wasi/preview1.md#access) | check that a path exists, as the preview has no permission bits to test mode against |
| `seek` | `fun` | [`std.system.os.wasi.preview1.seek`](wasi/preview1.md#seek) | a directory has no position here: each cursor reads from cookie zero, so rewinding one moves nothing and any other seek on it is unsupported |
| `lock_fd` | `fun` | [`std.system.os.wasi.preview1.lock_fd`](wasi/preview1.md#lock_fd) | the preview has no advisory locks, so locking always fails |
| `pipe` | `fun` | [`std.system.os.wasi.preview1.pipe`](wasi/preview1.md#pipe) | the preview cannot create pipes, so this always fails |
| `set_inheritable` | `fun` | [`std.system.os.wasi.preview1.set_inheritable`](wasi/preview1.md#set_inheritable) | the preview has no exec and so no inheritance to choose |
| `getcwd` | `fun` | [`std.system.os.wasi.preview1.getcwd`](wasi/preview1.md#getcwd) | the preview has one directory the program starts in, the root |
| `getcwd_native` | `fun` | [`std.system.os.wasi.preview1.getcwd`](wasi/preview1.md#getcwd) | the preview has one directory the program starts in, the root |
| `executable_path` | `fun` | [`std.system.os.wasi.preview1.executable_path`](wasi/preview1.md#executable_path) | the preview names no file the program was loaded from |
| `executable_path_native` | `fun` | [`std.system.os.wasi.preview1.executable_path`](wasi/preview1.md#executable_path) | the preview names no file the program was loaded from |
| `capture_process` | `fun` | [`std.system.os.wasi.preview1.capture_process`](wasi/preview1.md#capture_process) | process |
| `arguments` | `fun` | [`std.system.os.wasi.preview1.arguments`](wasi/preview1.md#arguments) | the program's arguments |
| `argument_total` | `fun` | [`std.system.os.wasi.preview1.argument_total`](wasi/preview1.md#argument_total) | how many arguments the program has |
| `terminate` | `fun` | [`std.system.os.wasi.preview1.terminate`](wasi/preview1.md#terminate) | exit the process with the given code |
| `abort` | `fun` | [`std.system.os.wasi.preview1.abort`](wasi/preview1.md#abort) | abort the process immediately with exit code 255 |
| `terminate_child` | `fun` | [`std.system.os.wasi.preview1.terminate_child`](wasi/preview1.md#terminate_child) | the preview has no child processes, so this always fails |
| `terminate_group` | `fun` | [`std.system.os.wasi.preview1.terminate_group`](wasi/preview1.md#terminate_group) | the preview has no process groups, so signalling one always fails |
| `kill_group` | `fun` | [`std.system.os.wasi.preview1.kill_group`](wasi/preview1.md#kill_group) | the preview has no process groups, so stopping one always fails |
| `release_group` | `fun` | [`std.system.os.wasi.preview1.release_group`](wasi/preview1.md#release_group) | the preview has no process groups, so letting go of one always fails |
| `probe_group` | `fun` | [`std.system.os.wasi.preview1.probe_group`](wasi/preview1.md#probe_group) | the preview has no process groups, so looking for one always fails |
| `spawn` | `fun` | [`std.system.os.wasi.preview1.spawn`](wasi/preview1.md#spawn) | the preview cannot start processes, so this always fails |
| `spawn_in` | `fun` | [`std.system.os.wasi.preview1.spawn_in`](wasi/preview1.md#spawn_in) | the preview cannot start processes, so this always fails |
| `spawn_redirected` | `fun` | [`std.system.os.wasi.preview1.spawn_redirected`](wasi/preview1.md#spawn_redirected) | the preview cannot start processes, so this always fails |
| `spawn_redirected_in` | `fun` | [`std.system.os.wasi.preview1.spawn_redirected_in`](wasi/preview1.md#spawn_redirected_in) | the preview cannot start processes, so this always fails |
| `spawn_redirected_in_grouped` | `fun` | [`std.system.os.wasi.preview1.spawn_redirected_in_grouped`](wasi/preview1.md#spawn_redirected_in_grouped) | the preview cannot start processes, so this always fails |
| `spawn_redirected_in_detached` | `fun` | [`std.system.os.wasi.preview1.spawn_redirected_in_detached`](wasi/preview1.md#spawn_redirected_in_detached) | the preview cannot start processes, so this always fails |
| `spawn_redirected_in_foreground` | `fun` | [`std.system.os.wasi.preview1.spawn_redirected_in_foreground`](wasi/preview1.md#spawn_redirected_in_foreground) | the preview cannot start processes, so this always fails |
| `spawn_with` | `fun` | [`std.system.os.wasi.preview1.spawn_with`](wasi/preview1.md#spawn_with) | the preview cannot start processes, so this always fails |
| `terminal_reclaim` | `fun` | [`std.system.os.wasi.preview1.terminal_reclaim`](wasi/preview1.md#terminal_reclaim) | the preview has no process groups, so taking a terminal from one always fails |
| `spawn_native` | `fun` | [`std.system.os.wasi.preview1.spawn`](wasi/preview1.md#spawn) | the preview cannot start processes, so this always fails |
| `spawn_in_native` | `fun` | [`std.system.os.wasi.preview1.spawn_in`](wasi/preview1.md#spawn_in) | the preview cannot start processes, so this always fails |
| `spawn_redirected_native` | `fun` | [`std.system.os.wasi.preview1.spawn_redirected`](wasi/preview1.md#spawn_redirected) | the preview cannot start processes, so this always fails |
| `spawn_redirected_in_native` | `fun` | [`std.system.os.wasi.preview1.spawn_redirected_in`](wasi/preview1.md#spawn_redirected_in) | the preview cannot start processes, so this always fails |
| `spawn_redirected_in_grouped_native` | `fun` | [`std.system.os.wasi.preview1.spawn_redirected_in_grouped`](wasi/preview1.md#spawn_redirected_in_grouped) | the preview cannot start processes, so this always fails |
| `spawn_redirected_in_detached_native` | `fun` | [`std.system.os.wasi.preview1.spawn_redirected_in_detached`](wasi/preview1.md#spawn_redirected_in_detached) | the preview cannot start processes, so this always fails |
| `spawn_redirected_in_foreground_native` | `fun` | [`std.system.os.wasi.preview1.spawn_redirected_in_foreground`](wasi/preview1.md#spawn_redirected_in_foreground) | the preview cannot start processes, so this always fails |
| `spawn_native_with` | `fun` | [`std.system.os.wasi.preview1.spawn_with`](wasi/preview1.md#spawn_with) | the preview cannot start processes, so this always fails |
| `spawn_command_line` | `fun` | [`std.system.os.wasi.preview1.spawn_command_line`](wasi/preview1.md#spawn_command_line) | the preview cannot start processes, so this always fails |
| `spawn_command_line_with` | `fun` | [`std.system.os.wasi.preview1.spawn_command_line_with`](wasi/preview1.md#spawn_command_line_with) | the preview cannot start processes, so this always fails |
| `getpid` | `fun` | [`std.system.os.wasi.preview1.getpid`](wasi/preview1.md#getpid) | the preview runs one process and knows no other |
| `ignore_sigpipe` | `fun` | [`std.system.os.wasi.preview1.ignore_sigpipe`](wasi/preview1.md#ignore_sigpipe) | the preview delivers no signals, so there is nothing to ignore |
| `SignalAction` | `rec` | [`std.system.os.wasi.preview1.SignalAction`](wasi/preview1.md#signalaction) | a signal's disposition, which wasi has none of |
| `signal_install` | `fun` | [`std.system.os.wasi.preview1.signal_install`](wasi/preview1.md#signal_install) | wasi delivers no signals |
| `signal_restore` | `fun` | [`std.system.os.wasi.preview1.signal_restore`](wasi/preview1.md#signal_restore) | wasi delivers no signals |
| `signal_ignored` | `fun` | [`std.system.os.wasi.preview1.signal_ignored`](wasi/preview1.md#signal_ignored) | wasi delivers no signals |
| `console_watch` | `fun` | [`std.system.os.wasi.preview1.console_watch`](wasi/preview1.md#console_watch) | wasi has no console events |
| `console_unwatch` | `fun` | [`std.system.os.wasi.preview1.console_unwatch`](wasi/preview1.md#console_unwatch) | wasi has no console events |
| `getenv` | `fun` | [`std.system.os.wasi.preview1.getenv`](wasi/preview1.md#getenv) | look up an environment variable by name |
| `environ` | `fun` | [`std.system.os.wasi.preview1.environ`](wasi/preview1.md#environ) | the program's environment |
| `getenv_native` | `fun` | [`std.system.os.wasi.preview1.getenv`](wasi/preview1.md#getenv) | look up an environment variable by name |
| `environ_native` | `fun` | [`std.system.os.wasi.preview1.environ`](wasi/preview1.md#environ) | the program's environment |
| `temp_dir` | `fun` | [`std.system.os.wasi.preview1.temp_dir`](wasi/preview1.md#temp_dir) | the directory designated for temporary files: $TMPDIR, else "/tmp" |
| `temp_dir_native` | `fun` | [`std.system.os.wasi.preview1.temp_dir`](wasi/preview1.md#temp_dir) | the directory designated for temporary files: $TMPDIR, else "/tmp" |
| `environment_name_compare` | `fun` | [`std.system.os.wasi.preview1.environment_name_compare`](wasi/preview1.md#environment_name_compare) | compare complete variable names, byte by byte |
| `environment_name_compare_native` | `fun` | [`std.system.os.wasi.preview1.environment_name_compare_native`](wasi/preview1.md#environment_name_compare_native) | environment_name_compare for names given by length, a name's bytes being its native units |
| `known_folder` | `fun` | [`std.system.os.wasi.preview1.known_folder`](wasi/preview1.md#known_folder) | this host registers no folders by id, so naming one always fails |
| `wait` | `fun` | [`std.system.os.wasi.preview1.wait`](wasi/preview1.md#wait) | the preview has no child processes, so waiting always fails |
| `wait_pid` | `fun` | [`std.system.os.wasi.preview1.wait_pid`](wasi/preview1.md#wait_pid) | the preview has no child processes, so waiting always fails |
| `ProcessStatus` | `rec` | [`std.system.os.shared.ProcessStatus`](shared.md#processstatus) | one observed change in a child's state |
| `FileLimit` | `rec` | [`std.system.os.shared.FileLimit`](shared.md#filelimit) | the open-file limit |
| `MemoryLimit` | `rec` | [`std.system.os.shared.MemoryLimit`](shared.md#memorylimit) | the locked-memory limit in bytes |
| `MemoryStatus` | `rec` | [`std.system.os.shared.MemoryStatus`](shared.md#memorystatus) | how much memory a process may use, in bytes |
| `LIMIT_UNLIMITED` | `val` | [`std.system.os.shared.LIMIT_UNLIMITED`](shared.md#constants) | a limit with no bound |
| `open_file_limit` | `fun` | [`std.system.os.wasi.preview1.open_file_limit`](wasi/preview1.md#open_file_limit) | the preview states no open-file limit, so reading it always fails |
| `set_open_file_limit` | `fun` | [`std.system.os.wasi.preview1.set_open_file_limit`](wasi/preview1.md#set_open_file_limit) | the preview states no open-file limit, so setting it always fails |
| `locked_memory_limit` | `fun` | [`std.system.os.wasi.preview1.locked_memory_limit`](wasi/preview1.md#locked_memory_limit) | the preview states no locked-memory limit, so reading it always fails |
| `memory_status` | `fun` | [`std.system.os.wasi.preview1.memory_status`](wasi/preview1.md#memory_status) | the preview tells nothing of the host's memory, so reading it always fails |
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
| `sleep` | `fun` | [`std.system.os.wasi.preview1.sleep`](wasi/preview1.md#sleep) | time and entropy |
| `clock_gettime` | `fun` | [`std.system.os.wasi.preview1.clock_gettime`](wasi/preview1.md#clock_gettime) | get time from a clock source |
| `random_fill` | `fun` | [`std.system.os.wasi.preview1.random_fill`](wasi/preview1.md#random_fill) | fill a buffer with cryptographic random bytes from the host |
| `stack_bounds` | `fun` | [`std.system.os.wasi.preview1.stack_bounds`](wasi/preview1.md#stack_bounds) | core |
| `error_kind` | `fun` | [`std.system.os.errors.error_kind`](errors.md#error_kind) | the portable kind of a native error code |
| `error_message` | `fun` | [`std.system.os.wasi.shared.error_message`](wasi/shared.md#error_message) | the native text for a negative code |

