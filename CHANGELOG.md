# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [11.21.0] - 2027-01-02

### Added

- `std.net.local` passes open descriptors between processes over a local stream, on linux and darwin (#1458). `stream_write_descriptors` sends up to 253 of them along with at least one byte, and `stream_read_descriptors` receives them as `Descriptor` values the caller owns and closes, or hands on with `descriptor_into_raw`. They arrive closed on exec. Where more arrive than the caller has room for, all are closed and the read is refused with `RANGE`. A byte stream keeps no message boundaries, so a protocol that passes descriptors needs its own framing. `capabilities().descriptor_passing` says whether a system has it, and elsewhere the calls answer `UNSUPPORTED`. `stream_read` and `std.net.async.local` still take bytes only. Thanks to @eppingtj.

## [11.20.0] - 2027-01-01

Needs mach 8.29.0.

### Changed

- On darwin and on x86_64 windows, a program built for extensions past its system's floor checks that the processor has them before its own start-up runs (#1459), as linux programs have since 11.19.0. Where one is missing it names it on stderr and ends with status 126. A build that selects nothing past the floor carries no check and is unchanged. Windows on aarch64 has no check, as it does not say what a processor lacks.
- The check asks only for what the system's floor does not already hold, read from `$mach.build.floor` (#1459). In `std.system.cpu.extension.x86_64`, `aarch64` and `riscv`, `SELECTED` is now `NEEDED` and the field `Row.selected` is `Row.needed`. `std.runtime.require.x86_64.lacks` takes the register state a system enables only on first use.

## [11.19.0] - 2027-01-01

### Added

- `std.system.cpu.extension` answers present, absent or unknown for each instruction-set extension there is a way to ask the running processor about, by the compiler's names (#1459). It asks on every call, where `std.system.cpu.features` keeps its few fields cached for a program that picks a path. An operating system of your own provides `os.cpu_extensions` for it.

### Changed

- On linux, a program built for extensions past the base of its architecture checks that the processor has them before anything else runs (#1459). Where one is missing it names it on stderr and ends with status 126, where it used to stop at the first such instruction. A build that selects `x86-64-v3` says `this program needs an x86-64-v3 processor, and this one lacks avx2, bmi2`. The check covers x86_64, aarch64 and riscv64 programs that use `std.runtime`, and not shared libraries. On aarch64 and riscv64 an extension the running kernel is too old to report is not checked. A program built for the base carries no check and is unchanged.

## [11.18.2] - 2027-01-01

### Changed

- A heap starts each large block at one of 32 places, a cache line apart, instead of always at the same offset (#1456). Equal large blocks no longer compete for the same cache sets: a float FFT over heap arrays takes about half the cycles. Equal blocks may now count up to 1984 bytes apart in `live_bytes` and `allocated_bytes`, as the capacity of one depends on its place.

## [11.18.1] - 2026-12-31

### Changed

- A pooled heap asks the system to extend a large span, as an unpooled one does, instead of copying it to a new span (#1450). Building the Mach compiler peaks at 6% less memory.

## [11.18.0] - 2026-12-30

### Added

- `std.net.resolve.order.sort_within` and `shared.deduplicate_within` take a cancellation scope. `hosts.gather` and `wire.parse_indexed` collect distinct addresses under the same scope (#1445).
- `std.net.resolve.lookup.resolve_all` gathers every address of a name into storage that grows, which `resolve_name` cannot in the 32 places of its `Answer` (#1443). It works on a `lookup.Found` over a `shared.Gathered`. `order.sort_all` orders any number of addresses, where `order.sort` leaves more than 32 as they were.

### Fixed

- A Linux lookup checks for cancellation and expiry while reading the hosts file, decoding DNS answers, ordering addresses and delivering endpoints. On Darwin and Windows it checks while collecting system results. A custom adapter's result can also be interrupted while repeated endpoints are removed (#1445).
- On freestanding targets, `std.chrono.monotonic`, `std.io.route`, `std.io.wake` and `std.process.pty` each name the capabilities they need instead of reporting errors in their dependencies (#1446).
- A lookup on Linux returns every address of a host, both kinds, up to the caller's `max_endpoints` (#1443). It kept 32 and dropped the rest without saying so, and the A and AAAA answers shared those places, so a host with 32 or more addresses of one kind lost all of the other. An answer over TCP may now be as long as DNS allows. One above 4 KiB, which is 255 A records, failed the lookup.
- The docs of `ResultLimits.max_endpoints` say that a host with more endpoints than that is refused as `OVERLOADED`, as it is on every platform (#1443).
- `filesystem.symlink` makes a link on windows whose relative target holds `..` and whose own path starts with `\\?\` (#1441). It was refused with `EINVAL`, because the target's dots went unresolved into a path win32 does not parse.

## [11.17.0] - 2026-12-28

### Added

- A path of 260 characters or more works on windows in every filesystem call, and as the executable of a spawn, with no manifest and no registry setting (#1431). It is given to Win32 in the `\\?\` form, once absolute and normal, and a shorter path is given as it was. A directory is made past 247 characters the same way. The working directory and the directory a child starts in keep the short limit, which windows applies in either form.
- `tcp.stream_wait_readable`, `udp.socket_wait_readable` and `socket.wait_readable` wait for a bounded time until a receive would not block, and leave the socket as it was (#1411). A read timeout does not on Windows, where Winsock documents a socket whose receive timed out as fit only to be closed, which the docs of `stream_set_read_timeout` and `socket_set_read_timeout` now say. A bring-your-own-OS implementation has to provide `os.sock_wait_readable`.

### Fixed

- `std.net.resolve.lookup` receives only from a socket that is readable (#1411). It received in slices of 10 ms by a read timeout and went on with the same socket after each that ran out, which Winsock does not support. Only a program that calls `lookup.query_name` or `lookup.resolve_name` itself ran this on Windows.

## [11.16.0] - 2026-12-27

### Added

- `sink.queued_bytes` makes a queued log sink over bytes the caller gives it, which holds each record at its own length and as many as fit (#1402). A queue over `QueuedRecord` slots takes 8 KiB for a record however short it is, so 2 MiB is 256 records there and about 6,800 of 300 bytes here. `Contract.queue_bytes` tells how many bytes such a queue holds.
- `sink.queued_abort` stops a queue and leaves the records it had not published in it, and `sink.queued_take` reads them one at a time (#1402).
- `log.logger_with_line` makes a logger for a sink that takes records longer than 8 KiB, which encodes them in a `log.Line` of the caller's (#1432).

### Changed

- A log record is as long as its sink's `max_record` allows (#1432). `record.encode_as` and a sink's contract refused a limit past `MAX_RECORD_BYTES`, which is now only the longest line a logger writes with no memory given to it. The global logger, which has no sink, keeps it as its limit.
- Senders that wait for room in a queue made with `OVERLOAD_BLOCK` are let in as they came (#1402). A long record could otherwise wait behind short ones for as long as they arrived.

### Deprecated

- `sink.queued`, `sink.queued_with_config` and `sink.queued_close_abort`, which take slots, for `sink.queued_bytes`, `sink.queued_abort` and `sink.queued_take` (#1402). They work as they did, and go in the next major release.

## [11.15.1] - 2026-12-26

### Fixed

- An accepted socket has the blocking and inheritance the caller asks for, and nothing of its listener's (#1433). On macOS a blocking socket accepted from a nonblocking listener was nonblocking, so a write that should have waited failed with `WOULD_BLOCK`. On Windows a socket asked to be inheritable was not.

## [11.15.0] - 2026-12-26

### Added

- `socket.acknowledged` tells how many of the bytes written to a TCP socket its peer has acknowledged, on Linux and macOS (#1428). A completed write says only that the host has taken the bytes, and Linux takes megabytes for a peer that reads slowly and is long silent about it, so a program that watches its writes cannot tell that peer from one that has stopped. Windows does not say and refuses with `UNSUPPORTED`. A bring-your-own-OS implementation has to provide `os.sock_unacknowledged`.

## [11.14.0] - 2026-12-26

### Added

- `pty.close_ended` closes a terminal whose child has ended and leaves what the child started running, such as a server a shell left in the background, where `close` ends it (#1423). It is refused with `BUSY` while the child runs.
- `exec.release_group`, and `os.release_group` under it, let the rest of a child's group outlive the child on Windows, where reaping the child ends it (#1423). A bring-your-own-OS implementation has to provide the `os` one.

### Fixed

- A child `std.process.pty` starts on Linux and macOS has the signals a terminal raises at their default (#1424). Where the program that started it ignored `SIGINT`, as one a script puts in the background does, Ctrl-C did nothing in the terminal.

## [11.13.0] - 2026-12-26

### Added

- `std.process.pty` runs a child on a pseudo-terminal on Linux, macOS and Windows (#1420). `spawn`, `spawn_native` and `spawn_shell` give a `Session` of two handles: `Pty` writes, resizes, interrupts, signals and waits, and `Output` reads, so one thread can block in a read while another drives the child. `close` ends every process left in the child's group. `lend` opens a pair with no child, for a program such as a debugger that opens the terminal by its path, and is refused on Windows, which has no such path.
- `os.SpawnPlacement` has a case `pty`, and `os.spawn_with`, `os.spawn_native_with` and the `_with_placement` spawns of `std.process.exec` take any placement (#1420). A bring-your-own-OS implementation has to provide the two `os` spawns.

### Fixed

- On macOS, `exec.terminate_group` and `exec.kill_group` succeed for a group whose leader has exited and is not reaped yet, as they do on Linux and Windows (#1420). They failed with `EPERM` when nothing else was left in it.

## [11.12.1] - 2026-12-25

### Fixed

- A TCP connect or accept that fails as it is started completes with its failure on Windows (#1417). It never completed, so a connect to a host without a route, or to an IPv6 address where there is no IPv6, lasted until its caller gave up.

## [11.12.0] - 2026-12-25

### Added

- `chrono.monotonic.advance` moves a frozen clock by a set amount and leaves waits as they are, for a test whose program waits on another thread (#1412).

## [11.11.0] - 2026-12-25

### Added

- `std.process.limits.memory` tells the most memory this process may use and how much of it is available now (#1408). It counts a container's limit and those around it, on Linux cgroups of both versions, an address space limit, and on Windows the commit limit and a job's. `os.memory_status` is the contract member behind it, which a bring-your-own-OS implementation has to provide.
- `buffers.set_budget` changes how many bytes a pool may hand out while it is in use, and `buffers.committed` tells the least it can be (#1408). Raising it wakes the accounts that wait.

## [11.10.0] - 2026-12-25

### Added

- `std.io.wake` is the queue of owners a thread has yet to run again, with the wakers a waiter keeps and a way to post a wake from another thread that ends the wait of the queue's runtime (#1405).
- `std.io.route` hands a completion to the owner that submitted its operation, so the thread that waits on a runtime need not know what each one was for (#1405).
- `std.chrono.monotonic` reads the monotonic clock as a program that schedules does, and lets a test freeze it and pass waits on it (#1405). Only what reads it there is frozen.
- `chrono.time.instant_to_nsec` and `instant_from_nsec` turn an instant into a plain count of nanoseconds and back (#1405).

### Fixed

- `chrono.time` arithmetic stops at the ends of its range instead of wrapping (#1405). An instant more than about 292 years ahead gave a wrong or negative duration from `instant_sub` and `remaining`, so a deadline meant as never could read as already past. `time_add`, `time_sub`, `since` and `until` had the same fault.

### Changed

- `std.memory.buffers` finds the class for a request from an order made with the pool, and no longer by looking at every class (#1403). The class it finds is the same. A release that leaves nothing to give back finds so in one look.

## [11.9.0] - 2026-12-24

### Added

- `sync.channel.receive_run_with` receives every value that is waiting, or as many as the callback has room for, under one lock (#1397).
- `sync.channel.gather` sleeps until a number of values are queued, a deadline passes or the channel closes, so a receiver is woken once for many values (#1397).
- `log.sink.Contract.batch` states how many bytes of whole records a queued sink may hand over in one publication (#1397). Zero, as a contract that does not name it has, keeps one record to a publication.

### Changed

- A queued sink over the console, a file or a pipe writes every record that is waiting in one write, up to what a pipe keeps whole: 4096 bytes, and 512 on macOS (#1397). On Windows, which states no such size, each record is still a write of its own. `QueueStats` counts each record for itself as before, and a batch written in part does not stop the records after the cut.
- A queued sink's worker that finds several records waiting lets the next ones gather for about half a millisecond, as finely as the host's timers allow, or until its queue is half full, before it writes them (#1397). Windows waits in whole milliseconds, rounded to the system timer. A record that comes alone is written at once.
- `queued_close_abort` hands back the records still queued. The ones the worker has taken are written, which is now up to a batch and not one (#1397).
- `std.log` encodes a record with fewer steps (#1399): text in quotes is looked at eight bytes at a time where the target loads a word at any address, and a single byte is stored and not copied. The output does not change.
- `std.math.log2` is one count of leading zeros instead of a search in steps, and `std.memory.table`, the sorts and the Linux huge page allocation use it in place of copies of their own (#1395).

## [11.8.0] - 2026-12-24

### Added

- `std.log` writes records as JSON (#1392). `logger_with_format` makes a logger that writes `FORMAT_JSON`, one object on a line with the keys logfmt has, typed values and the level in lowercase. `record.encode_as` encodes one record in either format. The output is valid JSON whatever bytes a message or field holds, and a record cut short is still a whole object. `record.min_truncated` gives the least limit a format can be cut to, and a logger is refused for a sink that cuts below it. `logger` and `encode` write logfmt as before.

## [11.7.0] - 2026-12-24

### Added

- `std.filesystem.observe` takes the metadata and the identity of an open file together, as an `Observation`. Where the host answers both at once (linux, darwin and wasi) that is one system call, and `stat_of` with `identity_of` is two. The OS contract gains `stat_identity` (#1389).

## [11.6.0] - 2026-12-24

### Added

- `std.system.cpu.features()` reports `vaes` and `vpclmulqdq` on x86-64, AES rounds and carry-less multiply on ymm registers. Both need the operating system to save ymm state, as `avx2` does (#1386).

### Changed

- `std.memory.buffers` packs secret chunks of one class into slabs of up to 64 KiB where it used 4 KiB, and classes of up to 32 KiB share slabs too, where those over 2 KiB took a mapping for each chunk. On linux 8000 chunks of 4 KiB take 1025 kernel mappings where they took 16061, and resident memory stays the same. A chunk that shares a slab has another chunk beside it and not a guard page. `std.memory.secret` still guards each allocation. On wasi slabs stay at 4 KiB (#1384).

## [11.5.0] - 2026-12-24

**If your program relies on secret storage staying out of swap, call `allocate_locked` or `allocate_typed_locked` from now on.** Nothing else has to change (#1382).

### Added

- `std.memory.secret.allocate_locked` and `allocate_typed_locked` allocate secret storage locked in memory, and fail with `OP_LOCK` where the host refuses the lock or cannot lock. `std.system.os` has `allocate_secret_locked` and `allocate_secret_locked_typed` under them (#1382).

### Changed

- Secret storage is no longer locked in memory. A process may lock 8 MiB by default on linux, so a server that holds keys for each connection ran out after a few hundred. `std.memory.secret.allocate` and `allocate_typed`, and with them `std.memory.buffers` and `std.filesystem.read_secret`, now give storage that can reach swap and is not held to that limit. It is still wiped on release, guarded, and kept out of core dumps on linux. They work on wasi without `accept_unlocked` (#1382).
- A log record is formatted once where it was formatted twice, and text that needs no escape is copied whole. A request line of 167 bytes takes 510 ns to encode where it took 1300, measured on a Ryzen 7 5800X3D. The bytes and outcomes are the same, but `record.encode` may now write to its storage before it refuses a record (#1380).

### Deprecated

- `std.memory.secret.accept_unlocked` does nothing. Drop the call (#1382).

## [11.4.0] - 2026-12-23

### Added

- `std.system.os.linux` has `sock_send_messages` and `sock_receive_messages`, which carry several messages in one system call, with `Message` and `MessageHeader` (#1375).

### Changed

- A batch of datagrams on linux goes to the kernel in one system call where it took one for each. Datagrams of one size to one peer, the last of which may be shorter, go as one message the kernel cuts up (`UDP_SEGMENT`). 40 datagrams of 1200 bytes over loopback cost 560 ns each where they cost 4290, measured on a Ryzen 7 5800X3D. A path that cannot cut messages up gets the datagrams as they are (#1375).

## [11.3.0] - 2026-12-23

### Added

- `std.net.async.submit_send_file(driver, scope, stream, file, offset, length, context)` sends part of a file without the bytes passing through your program, and `std.net.async.local` has the same. It goes out in order with the writes around it and completes as a `WRITE` with the bytes sent, which may be fewer than asked for. The file's own position is neither read nor moved, so many sends may share one open file. Where a file cannot be sent this way it completes `UNSUPPORTED` with nothing sent, so read it and write it instead. Windows does so for every local stream. On windows, cancelling a send that has begun, or cutting its file short under it, can end the connection, so close the stream after either. The second completes `ABORTED` (#1373).
- `std.system.os.io_queue_waitable(queue)` hands out a wait queue as something to wait on beside others. You need it only for a queue whose `exposed` you cleared (#1371).

### Changed

- Reading the clock on linux no longer enters the kernel where the kernel offers a way not to. A read takes 25 ns where it took 446, measured on a Ryzen 7 5800X3D. riscv32 and shared libraries still make the system call (#1370).
- An asynchronous read or write on linux and macOS makes fewer system calls. It no longer wakes a runtime no thread is waiting on, on any system, and it no longer retries and registers again what waits in the other direction. A write beside a pending read makes one call and the wait for it another, where the two took six (#1371, #1372).

## [11.2.0] - 2026-12-23

### Added

- `std.process.exec.spawn_shell_with_options(command, envp, options)` starts a command through the host's shell with the `SpawnOptions` of `spawn_with_options`: the directory, the three streams, `grouped`, `detached` and `foreground`. Use it to send a shell command's output to a file, or to stop it together with everything it started. Spawning `cmd.exe` yourself with `spawn_with_options` corrupts a command that holds quotes (#1367).
- `std.system.os.spawn_command_line_with` is `spawn_command_line` with the child's three streams and a `std.system.os.SpawnPlacement`, which says whether the child leads a group and has the terminal. Only windows starts a program from a command line, so every other host answers `UNSUPPORTED` (#1367).

### Fixed

- `std.process.exec.spawn_shell` and `run_shell` on windows take an empty `cwd` as this process's directory, as every other spawn does and as they do on linux and macOS. They handed the empty name to the system (#1367).

## [11.1.0] - 2026-12-23

### Added

- `std.collections.ordered_map.OrderedMap[K, V]` is a map that keeps its entries in the order they were added, in one list. `items` walks them, `find` gives an entry's position, `truncate` drops the newest and `swap_remove` removes one by moving the last into its place (#1357).
- `std.collections.index.Index` finds positions in a list you keep yourself, by hash. It never sees the keys, so they can live anywhere, and several entries may share one. Use it where an `OrderedMap` does not fit (#1357).

### Fixed

- `std.memory.table` and `std.memory.buffers` build again for a freestanding target. Both were refused for a page allocator that only their tests use (#1364).
- `std.net.local` and `std.runtime.windows`, on a target that cannot have them, are refused with the one diagnostic that says what they need (#1364).

## [11.0.2] - 2026-12-23

### Fixed

- On macOS a wait for a child process no longer sleeps for ever, now and then, after the child has ended. The system announces an end shortly before the child can be reaped, so `std.process.exec.try_wait` right after `watch_exit` fired could find it still running, with nothing left to wake the wait. `wait_within` waits this way, as does any wait with no deadline built on `watch_exit` (#1361).

## [11.0.1] - 2026-12-23

### Changed

- `std.collections.map.Map` is faster with integer keys. Building one takes 24% less time, looking up 18% less and walking 19% less, measured on 40000 random `u64` keys (#1355, #1356).
- An integer's hash (`std.collections.natural`) is one wide multiply with its halves folded, so a walk of a map or a set visits integer keys in another order. That order was never specified.
- `Map` grows at three quarters full, where it grew at seven eighths, so some sizes take more memory.
- `MapBy` spreads a caller's hash by the same step, so a hash whose bits differ only near the top no longer puts its keys in a few groups.

## [11.0.0] - 2026-12-22

std 11.0.0 comes out of a review of the whole library. It breaks the public API in the places listed first, and it changes some behaviour where no signature changes: opened files and pipes are no longer inherited by child programs, `wait_within` kills a process group that ignores the stop request, and several calls now refuse input they used to accept. `[project] mach` stays `^8.23.0`.

### Breaking

- The open file and its stream operations moved from `std.filesystem` to the new `std.io.stream`: `File`, `STDIN`, `STDOUT`, `STDERR`, `IoVector`, `SEEK_SET`, `SEEK_CUR`, `SEEK_END`, `close`, `sync`, `read`, `write`, `write_vector`, `seek`, `reader` and `writer`. Add `use std.io.stream;` and write `stream.X` for `filesystem.X`. `std.filesystem` keeps `open`, `create`, `open_append` and everything that works by path, which take and return `std.io.stream.File`, as `std.log.sink.file`, `std.log.sink.pipe` and `std.io.file` now do.
- `is_empty`, `length` and `capacity`, with their `_by` and `_keyed` forms, in `std.collections.map`, `set`, `deque` and `heap` take a pointer to the collection, as do `is_empty`, `get` and `set` in `std.collections.slice`. Write `map.length[K, V](?m)` for `map.length[K, V](m)`, and drop the `@` where you already hold a pointer.
- Teardowns that can fail to release memory now return the failure. `std.filesystem.entries_dnit`, `listed_dnit` and `native_names_dnit`, `std.process.env.environ_dnit` and `std.io.writer.memory_dnit` return `err[std.allocator.Error]` where they returned nothing. `std.memory.buffers.dnit` and `std.memory.table.init` return `err[std.allocator.Error]` where they returned `bool`, so test `sel r.ok` or `sel r.err`.
- Native failures are `std.io.error.Error` where they were a bare `i64`: `std.process.env.EnvError.native` and `DirError.native`, `std.sync.thread.ThreadError.native`, `std.sync.condition.WaitStatus.failed` and `std.allocator.Error.release`. Read the old number as `.code`, call `std.system.os.message(e.native)` where you called `os.error_message(e.native)`, and build a literal with `os.error(code, io_error.OP_*)`.
- `std.filesystem.FsError.alloc`, `read` and `write` hold `WithCleanup[E]{error, cleanup_code}`, so that a failed close or removal after the first failure is kept. Write `e.alloc.error`, `e.read.error` and `e.write.error` for `e.alloc`, `e.read` and `e.write`.
- An allocator backend's `fn_deallocate` and `std.allocator.heap.Source.fn_release` return `err[std.allocator.Error]` in place of `i64`. Return `err[Error].ok{}` for 0, `Error.release{os.error(code, io_error.OP_RELEASE)}` for a failed system call and `Error.invalid{}` for a block that is not the backend's. A foreign or already freed pointer given to `std.allocator.heap` or `std.allocator.testing` is now `invalid`.
- `std.allocator.Allocator` has a new field `fn_zallocate` and `std.memory.buffers.SecretSource` a new field `fn_ready`. Set them in a record you build by hand. Leave `fn_zallocate` nil for a backend that cannot tell which of its memory is already zero.
- `std.filesystem.read_bytes` and `read_bytes_native` report a refused allocation as `FsError.alloc`, as `read_string` does, in place of `FsError.read{ReadError.alloc}`.
- `std.filesystem.transaction.recover` and `recover_native` take `(held, leaf)`. Drop the leading allocator.
- `std.io.file.transfer` fails with `TransferError{bytes, error}`, where `bytes` is what the destination already holds. Write `r.err.error` for `r.err`.
- `std.encoding.hex.encode`, `encode_upper` and `decode` return `res[usize, hex.Error]` in place of a count that was 0 for every failure. Test `sel r.err`. Empty input succeeds with 0.
- `std.system.os.map_file` returns 0 or a negative native code and writes the mapping through a new last argument. Write `var p: ptr = nil` and then `os.map_file(handle, offset, size, prot, ?p)`, and test the result for `< 0`. `std.io.file.map` keeps its signature and now reports the system's kind and code.
- `thread_wait`, `thread_wait_until` and `thread_wake` in `std.system.os` take `*u32` and `u32`, and `thread_spawn` and `thread_join` take `reclaimable: *u32`. Make the word a thread sleeps on a `u32` and use the new `std.sync.atomic` `_u32` operations on it. `std.sync.mutex.Mutex` is a `u32`, as are `std.sync.once.Once.state` and its `PENDING`, `RUNNING`, `COMPLETE` and `FAILED` values.
- `std.net.socket.BindOptions` has a new first field `flags`. Start from `socket.bind_options()` and set the fields you need, since a literal that leaves `flags` out asks for a blocking socket that child processes inherit.
- `std.net.tcp.listen_with_flags` and `listen_with_options` and `std.net.udp.bind_with_flags` and `bind_with_options` are removed. Set `options.bind.flags` and call `tcp.listen_with`, or `options.flags` and call `udp.bind_with`.
- In `std.net.udp`, `socket_set_recv_timeout`, `local_endpoint` and `remote_endpoint` are now `socket_set_read_timeout`, `socket_local_endpoint` and `socket_remote_endpoint`.
- `std.net.async.listen_with` and `bind_datagram_with` always ask for a nonblocking socket. `non_inheritable` is now the caller's to set.
- `std.net.local.unix` and `std.net.local.windows` are now only the system layer under `std.net.local`. Call `std.net.local` for `listen`, `connect`, `accept`, `bind`, `listener_start`, `stream_read`, `stream_write`, `stream_shutdown_write`, `stream_close` and `listener_close`, and `std.net.local.raw` for `create_stream(async, out)`, `connect_start` and `connect_begin`. `peer_identity` takes `(handle, out)`. `unix.read` stays.
- `std.net.async.Driver` and `std.net.async.local.Driver` keep their shared state in `core`. Write `driver.core.runtime` for `driver.runtime`, and likewise for `source`, `backend`, `slots`, `slot_live`, `backend_destroyed` and `lock`. `Driver.allocator` is now `driver.core.runtime.allocator` and `cleanup_code` is `driver.core.teardown`.
- `std.net.async.retired` is removed. Use `std.io.opening`.
- `std.net.ip.ipv4_format`, and `addr_format` for an IPv4 address, return the length of the full text when the buffer is too short, where they returned the bytes written. Test `n >= cap` before using the result as a length.
- `std.process.exec.error_message` and `std.filesystem.transaction.error_message` are renamed `message`.
- `std.process.exec.Error.unsupported`, which nothing could return, is removed. `std.process.env.DirError` has a new case `unsupported` for a host with no user folders, which was `native{ENOTSUP}`.
- `std.types.string.str_copy` is removed. Use `std.text.string.str_dup`, whose failure is the `std.allocator.Error` itself.
- `std.encoding.binary.Cursor` and `cursor` are removed. Use `Decoder` and `decoder`.
- `std.io.runtime.NativeEvent` is now `std.system.os.IoCompletion`, with the same fields.
- `std.filesystem.native` is removed. Its names are in `std.system.os`.
- `std.system.os.darwin.libsystem.signal` is removed. Use `std.system.os.signal_install(signal, handler, 0, false, nil)`.
- `std.system.os.darwin.x86_64`, `darwin.aarch64`, `windows.x86_64` and `windows.aarch64` are removed. Import `std.system.os.darwin` or `std.system.os.windows`, or their `shared` module for `_envp` and `thread_exit_wipe`.
- The `std.system.os.linux` architecture modules now hold only `TLS_LAYOUT`, `thread_pointer`, `thread_pointer_set`, `thread_clone` and `thread_leave`. `thread_spawn`, `thread_block`, `thread_block_enter`, `main_thread_block`, `thread_exit_wipe` and `stack_bounds` are in `std.system.os.linux.thread`, and everything else is in `std.system.os.linux` or `std.system.os.linux.shared`. `linux.shared.page_size_unpublished` is private, so call `page_size`.
- `std.system.os.linux.hosted.thread_spawn` takes a `*std.system.os.linux.handoff.Task` in place of its seven thread parameters.
- `std.system.os.windows.local_endpoint_path` is removed. Use `std.system.os.native_spelling`, or `std.net.local.endpoint.filesystem_native` for an endpoint.
- `std.runtime.windows.x86_64` and `aarch64` are removed. Use `std.runtime`, or `std.runtime.windows.start`.
- On windows, the grouped and detached spawns in `std.system.os.windows` no longer take `job_out`. The returned pid names the group, so pass it to `terminate_group` and `probe_group`.
- A process that is gone reads as `io_error.NOT_FOUND` from `os.error_kind`, where it read as `OTHER`.
- `std.system.os.open` and `pipe` handles, and so the files std opens, are no longer inherited across `exec`. Call `std.system.os.set_inheritable` on a handle a child must keep.
- A user-supplied or forwarding OS module must export the new shapes of `map_file` and the wait and thread calls above, and these new members: `O_NOFOLLOW`, `O_NONBLOCK`, `X_OK`, `stat_mode`, `stat_birth`, `temp_dir`, `temp_dir_native`, `read_link`, `read_link_native`, `set_inheritable`, `unlink_force`, `unlink_force_native`, `terminate_group`, `kill_group`, `probe_group`, `spawn_redirected_in_grouped`, `spawn_redirected_in_detached` and `spawn_redirected_in_foreground` with their `_native` forms, `spawn_command_line`, `terminal_reclaim`, `environment_name_compare`, `environment_name_compare_native`, `known_folder`, `SignalAction`, `signal_install`, `signal_restore`, `signal_raise`, `signal_ignored`, `console_watch`, `console_unwatch`, `process_watch`, `process_unwatch`, `IoCompletion`, `io_queue_poll`, the `IO_EVENT_*` values and `thread_wake_all`.

### Added

- `std.types.string.str_view` views a whole `str`, and `std.types.view` has `view_eq`, `view_compare`, `view_starts_with` and `view_starts_with_str`.
- `std.collections.set.SetKeyed` is a set hashed under a SipHash key, for elements a peer chooses.
- `std.filesystem.resolve_link` follows a chain of symbolic links to the name it ends at.
- `std.filesystem.write_bytes_sparse` and `replace_bytes_atomic_sparse`, with their `_native` forms, leave long runs of zeros as holes where the filesystem supports it (`capability.HAS_FILE_HOLES`). `std.memory.raw_is_zero` tests a block for zeros.
- `std.filesystem.metadata_link_at_native` and `identity_link_at_native`.
- `SpawnOptions.foreground` gives a grouped child the terminal, so it can read it and receives Ctrl-C. The wait that reaps the child takes the terminal back, and `std.process.exec.reclaim_terminal` does so after `wait_any`.
- `std.sync.cancel.registration_wait` waits until a cancel has finished with a registration, so its storage can be reused. `cancel.dnit_wait` destroys a scope once the callbacks using it have returned, and `cancel.retain` and `release` hold a scope.
- `std.sync.channel` has `send_with`, `try_send_with` and `receive_with`, which work on the queued slot in place, and `remove`, which takes one queued value back. `std.sync.worker_pool.withdraw` returns a task no worker has started.
- `message(e)` gives the text of a failure in `std.allocator`, `std.filesystem`, `std.io.reader`, `std.io.writer`, `std.process.env` (with `dir_message`), `std.sync.thread`, `std.log.sink`, `std.format`, `std.input` and `std.terminal`.
- `std.allocator.page.release` and `std.io.error.OP_RELEASE`. Filesystem entry operations have their own operation codes and messages.
- `std.memory.buffers.secret_source_ready` drains the wake-ups of a `SecretSource`.
- `std.system.os.set_inheritable`, `std.system.capability.HAS_FILE_MAPPING` and `capability.UNALIGNED_ACCESS`.

### Changed

- `std.process.exec.wait_within` kills what is left of a grouped child's process group two seconds (`STOP_GRACE`) after asking it to stop. A child that ignores the request no longer outlives its deadline.
- `wait_within` sleeps until the child ends or the scope is cancelled, in place of polling every 2 ms, where the system can watch a process.
- A spawned child no longer starts with SIGPIPE ignored because the parent called `ignore_sigpipe`. An ignore the parent itself started with is still passed on.
- `std.process.events` leaves a SIGINT or SIGHUP that the process ignores ignored, so a program under `nohup` is no longer ended by its terminal.
- An abortive close drops pending writes on every system.
- `REMOVE_STALE_SOCKET` removes a socket file only when nothing answers at it, and reports `ADDRESS_IN_USE` when something does.
- Custom permissions on an abstract local endpoint are refused. They were accepted and ignored.
- `set_linger` on darwin refuses more than 327 seconds.
- `std.filesystem.read_bytes` and `read_string` read a file to its end rather than to its reported size, so `sysfs` attributes and files that shrink while being read now succeed.
- `std.filesystem.read_secret` refuses a source that is not a regular file as `UNSUPPORTED`, and reads a file that reports size 0 to its end.
- `std.args` reads to the end of the line after an unknown command, both in `parse` and in every query. Flags of the command matched so far are honoured and the words after the unknown one are skipped.
- `std.chrono` `rfc2822` refuses a datetime that names no instant, such as an unknown offset that is not zero or a leap second where none can fall.
- `hmin_f32x4` and `hmax_f32x4` follow IEEE 754 `minimumNumber` and `maximumNumber`, so the result no longer depends on the order of the lanes.
- `std.types.view.view_eq_str` reads a nil `str` as the empty string.
- Error log fields are written as `<key>.kind`, `<key>.code`, `<key>.operation` and `<key>.message` pairs.
- A windows process may hold any number of unreaped children. A spawn no longer returns `EAGAIN` past 64.
- Windows errors such as a file in use, a refused name or a rename across volumes are reported as themselves, where they were `EIO`.
- A windows file lock is converted in place when the handle already holds one, as `flock` does, and released by one unlock.
- Windows paths below a directory handle accept `./`, `..`, doubled and trailing separators and links as other hosts do.
- Faster: growth of a lazy arena, resizing the newest bump block, `deque` indexing, filling and comparing memory, fixed-width integer reads and writes in `std.encoding.binary`, large zeroed allocations from the heap and page allocators, `str_replace` with many matches, substring search, building a subtree publication with many entries, queued log records, waking several waiters, reallocation on darwin and windows, path conversion on windows and spawn on darwin.

### Fixed

- A second free of a heap block is refused.
- Two bump allocators no longer hand out the same memory, and a bump allocator no longer moves the program break under other users of it.
- An arena over a backing near its limit grows by the size requested when doubling is refused.
- `str_replace` and `str_dup_range` refuse a length that does not fit, and console input conversion on windows stays within its buffer.
- `std.collections` bitset keeps its storage when releasing it is refused.
- Hashing integers wider than 64 bits uses every bit.
- `asin_f32` and `acos_f32` are within their stated precision, and `sin_f32` keeps the sign of zero.
- The typed memory helpers accept a zero-sized type.
- `path.extension` and `path.stem` never split a name at its leading dots.
- Socket sends report a failure as an error and never raise SIGPIPE.
- A signal no longer ends a queue wait or a sleep early.
- Blocked socket writes and local connects no longer spin.
- An old socket handle is refused before it can reach a new socket that reuses its value, and closing an idle local socket no longer makes the next socket fail.
- A windows read after a shutdown that is still waiting on writes no longer fails.
- A received IPv4 packet can be sent back unchanged on darwin, and darwin's linger time is in seconds.
- DNS lookups handle truncated and repeated records and a `resolv.conf` timeout or attempt count of zero, duplicates no longer count against the endpoint limit, and `std.net.dns.resolve` answers a numeric address without a lookup. A scoped IPv6 literal and an absent passive host resolve under `NUMERIC_HOST`.
- Cancelling a scope with queued name lookups no longer blocks on a free worker or hangs.
- A closed or woken `buffers` account no longer leaves another waiter waiting, and secret slabs no longer drain a backing that cannot reclaim.
- `std.sync.cancel.dnit` no longer refuses a scope because a callback of another scope in its tree is running, and a lookup made at such a moment no longer leaves a destroyed scope linked in the caller's. A scope is held while the runtime times it out.
- An asynchronous source that completes its cancellation at once no longer panics the runtime.
- `close_abort` on a channel or worker pool always writes the count it returns.
- A second add of a watch is refused.
- Watching a file no longer opens it, so a named pipe does not block and a file without read permission can be watched. Linux change notices that follow a full read are no longer held back, and on windows starting one watch keeps another's finished read.
- A held directory is listed from its first entry, and `directory_refused_native` refuses a closed cursor on every system.
- `replace_bytes_atomic` accepts any destination name the host does, owned replacement removes a tree that denies its owner writing, and `root_remove_tree` succeeds below a missing directory.
- A spawn redirecting one standard stream to another takes each source before overwriting any.
- `exec.resolve` passes over a file it may not execute, and a `PATHEXT` search releases all its memory.
- `cpu_count` is correct on a kernel built for more than 1024 CPUs.
- Linux `thread_wait` reports a wait that ended early as success, as other hosts do.
- Writes before a thread's reclaim word are ordered on aarch64 and riscv64.
- `std.system.dit.read` no longer goes through a process-wide global.
- Growing wasm linear memory joins a free span at the end of memory.
- `std.io.file.map` reports `UNSUPPORTED` where files cannot be mapped, and `bounded_workers` follows `HAS_THREADS`.
- `sprint` releases exactly what it allocated when a hole writes a NUL.
- `error_message` has text for every classified code on darwin and windows.
- `wait_input` reports a hung-up terminal as `EIO` instead of ready forever.
- On windows, arrows and non-ASCII keys decode as on other hosts, a character split across two console writes is written whole, and closing the console waits for the program to act.
- On windows, opening a file for reading respects its sharing mode and its permissions in a process that holds the backup privilege. The open asked for backup access, which that privilege lets past both.
- On windows, unlink and rename through the working directory tell files from directories and refuse a `.` entry.
- The freestanding and uefi entries enable the vector state the target was built for, so an image built for RISC-V V or AVX no longer traps on its first vector instruction.
- A uefi panic after `ExitBootServices` goes to the installed sink instead of faulting.
- The windows entry point has unwind data, and thread and process entries are marked as never returning, so stack walks end correctly.
- A freestanding aarch64 image no longer makes unaligned accesses in the memory, string, hash and number parsing routines.

## [10.24.0] - 2026-12-22

std needs mach 8.23.0 or later, the first release with the `bf16` type.

### Added

- `bf16` (bfloat16) is supported wherever `f16` is (#1352):
  - `std.format` renders one in a `{}` hole and through `write_value` as the shortest decimal that rounds to it, and has `write_bf16`, `write_bf16_hex`, `write_bf16_g` and `write_bf16_f`, with the work storage types `BF16WriteWork` and `BF16WriteGWork`.
  - `std.text.parse` has `parse_bf16`, `parse_bf16_len`, `parse_bf16_exact`, `parse_bf16_hex`, `parse_bf16_hex_len` and `parse_bf16_hex_exact`, each rounding once at bf16's own precision, and `BF16ParseWork`.
  - `std.math.ieee` has the `BF16` format row, `BF16_SIG_DIGITS` and `BF16_LIMBS`.
  - `std.derive` takes a record with a `bf16` field.

## [10.23.0] - 2026-12-22

### Added

- `std.system.cpu.features()` reports `f16c` on x86-64, the conversions between `f16` and `f32` lanes, and only where the system saves the AVX state (briar-systems/mach#5502).

## [10.22.0] - 2026-12-21

### Added

- `std.filesystem.read_dir_entries` lists a directory like `read_dir`, with each entry's `Kind` as the directory listing reports it, so a walk no longer needs `metadata_link` for every entry. The kind is none where the filesystem reports no type (DT_UNKNOWN). On windows every reparse point is a symlink, as `metadata_link` classifies it there. Results are released with `entries_dnit` (#1345).

## [10.21.1] - 2026-12-18

10.21.0 was tagged but never published: two `std.filesystem.transaction` tests failed in CD on darwin-aarch64 and windows-aarch64, from a miscompile in mach 8.18.0 and 8.19.0. 10.21.1 is that release and needs mach 8.19.1, which fixes it.

### Fixed

- std needs mach 8.19.1 or later. On aarch64, mach 8.18.0 and 8.19.0 could return a failed `res`, `opt` or `err` as a success, which made `commit_replacing_owned` accept a replacement it should refuse.

## [10.21.0] - 2026-12-18

std needs mach 8.19.0 or later, the first release whose calls under `#[extension("avx2")]` keep 256-bit values intact, which the new search kernels rely on.

### Added

- `std.types.view` searches a span of bytes with vector loads: `span_index_char`, `span_last_index_char`, `span_index_of`, `span_last_index_of` and `span_count_char` over a pointer and length, with `View` forms `view_last_index_char`, `view_index_of`, `view_last_index_of` and `view_count_char`. A substring search filters on the pattern's two rarest bytes. x86_64 takes 32-byte AVX2 kernels when the CPU has them, and a target with no vector unit scans a machine word at a time. Finding a rare literal in 200 MB takes about 10 ms on one core (#1344).

### Changed

- `str_index_of`, `str_index_of_from`, `str_last_index_of`, `str_index_char`, `str_last_index_char`, `view_index_char`, and through them `str_find` and `str_contains`, run on the span searches. None compares at every offset any more (#1344).
- The API reference is regenerated with mach 8.19.0, which writes an aggregate constant's value as its type and `{...}`.

## [10.20.1] - 2026-12-17

10.20.0 was tagged but never published: its Windows tests failed in CD. 10.20.1 is that release, with the fix below.

### Added

- `std.types.path.posix_is_abs` and `windows_is_abs` judge a path by one host's rules on any target. `is_abs` picks the running target's (#1336).

### Fixed

- `std.process.env` judges each host's folder rules by that host's own absolute paths, not the running host's (#1336).

## [10.20.0] - 2026-12-17

### Added

- `std.process.env.state_dir` and `runtime_dir` find the user's state and runtime folders, the same way `config_dir` and `cache_dir` do.
  - State is `XDG_STATE_HOME` when set and absolute, then `~/.local/state` on Linux, `~/Library/Application Support` on macOS and the LocalAppData known folder on Windows.
  - Runtime is `XDG_RUNTIME_DIR`, then the user's temp folder: `TMPDIR` on macOS, and `TMP` then `TEMP` on Windows. Linux has no fallback, so an unset `XDG_RUNTIME_DIR` is reported as unset.
  - wasi reports `ENOTSUP` for both (#1336).
- `std.types.path.to_file_uri` and `from_file_uri` convert a path to a `file:` URI and back by RFC 8089 and the host's rules: drive letters as `file:///C:/a`, UNC shares as `file://server/share`, `\\?\` device paths as the path they name, and percent-encoding. A failure is a typed `UriError` (#1334).

### Fixed

- On Windows, `path.resolve` follows Windows' own rules. A rooted `\x` goes to the root of the base's drive or share, and a drive-relative `C:x` resolves from the base when it's on drive C, otherwise from C's root. `is_abs` is false for `\x`, which depends on the current drive (#1333).
- The generated reference is current again, without the design notes #1325 moved out of it.

## [10.19.0] - 2026-12-17

### Added

- `std.process.env.home_dir`, `config_dir` and `cache_dir` find the user's folders. Each takes `XDG_CONFIG_HOME` or `XDG_CACHE_HOME` when it is set and absolute on every system, then the platform's own place: `~/.config` and `~/.cache` on Linux, `~/Library/Application Support` and `~/Library/Caches` on macOS, and the RoamingAppData, LocalAppData and Profile known folders on Windows. A failure names the variable that was unset or relative, or the platform's error (#1330).

### Fixed

- A macOS thread that ends no longer faults in the exit wipe, which read its thread-local key with the descriptor offset in the high half (#1329).
- Taking a large block from a heap that retains many freed spans finds one by size in a balanced tree instead of walking every span, so a program that freed a lot no longer pays up to 22 ms for each later large allocation (#1327).

## [10.18.2] - 2026-12-16

### Changed

- The heap's entry points share one local span allocation and release path, span transitions are kept apart from local block updates, and an allocated block comes back with its zero state known. The stack allocator keeps its cursor aligned and grows its commits geometrically. Custom, keyed and wide record maps reuse the full hashes they hold in place of hashing again (#1324).

## [10.18.1] - 2026-12-15

### Changed

- Each amortised collection keeps its growth in a private `#[cold]` function, so the fast path of `push`, `insert`, `extend`, `ensure` and `reserve` holds only the capacity test. This covers Vector, SizedVector, Deque, the binary heap, Map, the binary encoder and the growing writer. LangArena HuffEncode takes 9% fewer instructions (#1321).

## [10.18.0] - 2026-12-14

mach 8.11.1 or newer is required, for `#[cold]`.

### Added

- `SpawnOptions.detached` starts a child with no controlling terminal, in a session and process group of its own on posix and with no console on windows. `terminate_group` ends it and everything it started (#1315).
- `std.system.cpu` reports `fma` on x86-64, detected at run time, so code built for a baseline target can choose a fused multiply-add path (#1317).

### Changed

- The error and failure paths of std are marked `#[cold]`, so they are laid out after the hot code and never inlined into it. `exit` and `terminate` are not marked (mach#5391).

## [10.17.0] - 2026-12-14

### Added

- `format.put_f64(dst, n) usize` and `format.put_f32(dst, n) usize` write a float's shortest round-trip text straight into storage and return its length, the shape `put_u64` and `put_i64` have. `format.FLOAT_MAX` (24) bytes hold any value. `write_f64` and `write_f32` write through them. LangArena Json::Generate through mach-json takes 16% fewer instructions (#1311).

### Changed

- `Map` probes groups of eight control bytes at once, keeps its load at 7/8, hashes `str` keys sixteen bytes a step, reduces tombstones and inlines lookup. LangArena Distance::NGram takes 22% fewer cycles, Compress::LZWEncode 8% and Etc::CacheSimulation 11%. The API is unchanged (#1300).
- The heap serves a small allocate and free on a fast path with no lock, binding scan or list move. A pair costs 159 instructions, down from 295. `allocate[T]` is inlined and bounds its count with one comparison. LangArena Binarytrees::Obj takes 40% fewer instructions and Calculator::Ast 25% (#1303).
- A block the heap grows every cycle moves into a span the last cycle retained before asking the system for memory, a resize that grows within its room stays in place, and a span retained within the last two epochs is not shed. Json::ParseDom page faults fall from 17.6K to 1.8K. `Heap` gains two fields, `since` and `horizon` (#1307).

### Fixed

- On windows, `process.events.waitable` is the source's queue, so a process event wakes a wait on an `os.IoQueue` (#1306).

## [10.16.0] - 2026-12-14

### Added

- `std.filesystem.watch`: a watcher that holds any number of watches and reports, without polling, which of them to read again. A watch's subject is a directory's names (`ENTRIES`) or a file by its path (`FILE`), and the path is followed across a save that renames a new file over the old. A notice is a hint, coalesced and nameless: `CHANGED`, `GONE` when the watched directory is removed or moved, or `LOST` when the host dropped notices. Nothing is allocated. `waitable` and `attend` put a watcher on an `os.IoQueue` beside other waits. Not recursive. Backed by inotify on linux, kqueue vnode filters on darwin and `ReadDirectoryChangesW` on windows, behind `capability.HAS_WATCH`, with a new `watch` group in `std.system.os` (#1297).

## [10.15.1] - 2026-12-14

### Fixed

- `scale.parse` and the float parsers built on it (`std.text.parse.parse_f64` and the binary32, binary16 and bfloat16 parsers) gave 0 for a decimal that misses the exact fast path and rounds up to a power of two, such as `18014398509481983` (2^54 - 1) and `1.2676506002282294e30`. The scaled path took the target binade from the value before rounding, which could sit one bit below the value's own lsb. The binade now comes from the rounded value. Reproduced on 10.14.2 and 10.15.0 (#1298).

## [10.15.0] - 2026-12-14

### Added

- `std.collections.sized_vector`: `SizedVector[T, S]`, a vector whose length and capacity are of the unsigned type `S` the author chooses, from `u8` to `u512`, with the same API as `Vector`. Lengths, capacities and counts are `S`, and indices stay `usize`. Capacity never passes `S`'s maximum, and growth past it is refused with `A.Error.overflow`, leaving the vector unchanged. `SizedVector[i32, u32]` is 24 bytes where `Vector[i32]` is 32. In an array of vectors, such as a graph's adjacency lists, that halves LangArena Graph::BFS's DRAM fills. `Vector` is unchanged (#1282).
- `std.collections.vector.storage`: the growth, reallocation, shrink and self-extend helpers `Vector` and `SizedVector` share (#1282).
- `Writer` takes two optional callbacks, `fn_lend` and `fn_commit`, with `Window`, `writer.lend` and `writer.commit`. A writer that holds a buffer lends `format` its free space, so literal runs and fields copy straight in, with one lend and one commit per call. `Memory`, `Buffered` and `sprint`'s span lend. `print` formats straight into its buffered writer. A writer without them works as before. LangArena Etc::CacheSimulation's format and writer cost per call falls from 641 to 564 instructions (#1281).

## [10.14.3] - 2026-12-13

### Changed

- `scale.parse` takes the exact binary64 step itself, so a caller that gathers its own digits gets #1279's fast path, and `parse_f64_len` feeds it. LangArena Json parsing takes 14.8% fewer instructions (#1288).
- `scan_length`, behind `str_len` and the string joins, tests 64-byte blocks by or-ing their compare words, which mach 8.8.1 compiles to `pmovmskb` on x86, `umaxp` on aarch64 and `vredor` on riscv V. It then finds the zero by scalar reads (#1289).

## [10.14.2] - 2026-12-13

### Changed

- `parse_f64_len` and `parse_f64_exact` try an exact binary64 fast path first. A short decimal costs about 210 instructions where it cost about 860, and LangArena's JSON parse tests run about 27% faster (#1279).
- Shortest `f64` output splits a binary64 at its constant widths and writes its digits straight into the line, two at a time. It no longer goes through a digit array, and trailing zeros are stripped eight, four, two and one at a time. About 717 fewer instructions per float, and LangArena's Json::Generate runs 13% faster (#1280).
- `format` stages literal runs as it scans and inlines the short put. A one-hole call costs about 640 instructions where it cost about 860 (#1281, in part).

### Fixed

- The heap keeps a freed large span for the next cycle. The large-span bound no longer counts retained class spans, a retained large span serves a smaller request by cutting it, and a growing block takes in the retained piece of its own grant that follows it before asking the source to grow. Retained spans of both kinds go back by one demand rule, oldest first, so mapping stays within the recent peak in use plus the budget. A buffer freed and rebuilt every iteration had been unmapped and faulted in again: LangArena's LZWDecode drops from 1.46 s to 0.71 s and 471k page faults to 1.4k, and BWTDecode from 0.77 s to 0.50 s, with peak memory unchanged (#1278).
- `doc/std/allocator.md` and `doc/std/allocator/fixed.md` are regenerated. They had been stale since #1273.

## [10.14.1] - 2026-12-13

### Changed

- The toolchain floor is mach `^8.7.1`. mach 8.7.0 miscompiled optimised linux-riscv64 and linux-riscv32 builds, failing 69 std tests on riscv64 and 75 on riscv32, and on linux-aarch64 it kept values in registers the kernel overwrites across thread system calls, failing four `std.sync.thread` tests. Every test passes on all three with 8.7.1. 10.14.0 was tagged against 8.7.0 and never published, so 10.14.1 is the first release of the 10.14 changes.
- CI runs the test suite on linux-riscv64 under qemu-user, in debug and release, and fails on any failed test or on a profile that ran none. A release is gated on it (#1275).

## [10.14.0] - 2026-12-13

### Changed

- std requires mach ^8.7.
- `allocate_raw`, `allocate` and `zallocate` promise a fresh result with `#[result("fresh")]`, so the optimiser holds an allocation apart from every other pointer until it escapes. The `Allocator` interface now states the contract every backend keeps: a block it hands out is reachable from no pointer the caller already holds, a buffer the allocator was given included. `reallocate` promises nothing, since it may return its argument (#1272).
- `str_join` keeps each argument's length from its first pass instead of measuring every argument twice (#1268).

### Fixed

- `std.simd` builds under `simd = "require"`. Operations that would scalarize on a target are gated on what the target packs, and riscv64 with V claims its packed roundings and IEEE min and max (#1261).
- `BootCalculateCrc32` is public like the other UEFI boot services (#1243).
- The allocator backends test fixture draws secret entropy, so windows builds bind `BCryptGenRandom` (#1241).

## [10.13.0] - 2026-12-12

### Added

- `std.allocator.stack`: a reserved, growable stack allocator. `init` reserves address space once and commits as the top grows, so blocks never move. `init_fixed` runs on a caller's buffer, freestanding included. `mark` and `release` free everything allocated since a mark, `allocate[T]` is an inlinable bump, and a secret-holding block is wiped when a release passes it. It also serves as an `Allocator`, where a free rolls back only the top block. `libstd` forwards it as `allocator_stack` (#1240).
- The OS pages group gains `reserve` and `commit`, and `grow`, on every host (#1240, #1262).
- `write_float_f` with `write_f64_f`, `write_f32_f` and `write_f16_f` print a float with a fixed number of decimals, the `%.Nf` form, matching glibc byte for byte (#1248).
- `std.math.ieee.scale`, the unrounded-scaling primitive behind float parsing and printing, adapted from Go's `uscale.go` with its BSD notice in `scale.LICENSE` (#1249, #1250).

### Changed

- Float parsing and shortest float output use unrounded scaling with one 11 KB table, for f16, bf16, f32 and f64, keeping the exact bignum path as the fallback. `parse_f64` is about 12x faster and `write_f64` about 7x, both within 2x of glibc. Parsing stays correctly rounded and shortest output round-trips. LangArena's CSV::Parse goes from 24.0 s to 2.2 s (#1249, #1250).
- `std.allocator.heap` grows a block that owns its span in place where the host allows: `mremap` on linux, the next range on darwin, a 4x reservation committed as it grows on windows, and the pages after it on wasm. Other sources still copy. Peak memory drops 5 to 11% on copy-heavy LangArena tests (#1262).

## [10.12.0] - 2026-12-12

### Added

- `std.allocator.heap.trim(h)` gives back the emptied spans the heap still retains, for a program that has stopped allocating (#1251).

### Changed

- `std.allocator.heap` keeps emptied small-block spans for reuse up to the program's recent demand, the high water of the last two epochs, instead of unmapping them past a fixed 4 MiB budget. A program that builds and frees a structure every cycle maps it once: LangArena's Binarytrees::Obj falls from 104k mmap and munmap calls to 2.1k with peak memory unchanged (#1251).
- `str_len` scans aligned 16-byte vector blocks on x86_64 and aarch64, never reading into a page past the terminator, and `str_join` measures its first eight arguments once instead of twice (#1252).
- `sort` orders integers and floats in their natural order with a branchless block partition (BlockQuicksort), about twice as fast on random input and about a third slower on input that is almost sorted. `sort_by` and other element types are unchanged (#1253).

## [10.11.0] - 2026-12-12

### Added

- `std.system.cpu.Features` on x86_64 reports `avx`, `avx2` and `avx512f`, each only when the processor has it and the OS saves its registers (OSXSAVE and the `xgetbv` state bits). darwin reads `hw.optional.avx512f`, since it enables AVX-512 state lazily (#1254).

## [10.10.0] - 2026-12-12

### Added

- `std.sync.thread.arm_exit(f, arg)` runs a routine once as the calling thread ends, on every host. A thread std started runs it itself after its `at_exit` routines, the main thread needs none, and any other thread asks the OS layer. `std.sync.thread.capture_main` and `locals_ready` record and report that the runtime's thread setup ran (#1233).
- The OS contract gains `thread_exit_arm` and its `ExitRoutine` type. darwin uses a pthread key destructor, windows a fiber-local callback, linux with no loader returns `ENOTSUP`, and loader-hosted linux asks a fourth backend symbol, `std_thread_backend_arm`. It is optional: its weak default returns `ENOTSUP`, so an existing backend keeps working unchanged and its foreign threads take the heap's lock (#1233).

### Changed

- `std.allocator.heap` gives each thread class spans of its own. An allocate or free on a span the thread holds takes no lock and no atomic read-modify-write, and a free into another thread's span is a lock-free push onto that span's remote list. A thread's spans go back as it ends through `arm_exit`. binary_trees falls from 444M to 246M instructions per call on linux-x86_64. The `Heap` record's internal fields changed with it, and its statistics are read through `live_bytes`, `live_blocks`, `allocated_blocks` and the other accessors as before. `thread.at_exit`, `any_started` and `runs_at_exit` are kept, though the heap no longer uses them (#1233).
- `std.format` renders an integer up to 64 bits by a constant radix without widening to u128, pads in the digit buffer, and stages a format's output so a line is one write to its writer. A write failure still reports the exact persisted prefix. mach-bench's text_format falls from 104.5M to 64.8M instructions per call (#1234).
- `str_equals` and `str_compare` compare a word at a time, never reading past a page that holds the string's bytes. Results are unchanged (#1235).
- `Map` and `Set` with `str` keys keep each slot's full hash, so a lookup compares hashes before keys and growth does not rehash. This costs 8 bytes a slot for pointer keys only (#1235).
- **`hash_str` values changed.** It now hashes a string in one pass a word at a time. As a result, **the iteration order of every `Map[str]` and `Set[str]` changes** when a consumer moves its std pin to this release. Output that depends on that order, goldens included, will move. The hash is documented as unstable across std versions, so this is not a breaking change, but code that relies on the order should sort its keys (#1235).

## [10.9.1] - 2026-12-11

### Fixed

- `io.runtime.init` no longer releases a deadline index it never made, which crashed on whatever the caller's memory held, and a refused init releases only the tables it made (#1228).

## [10.9.0] - 2026-12-11

### Changed

- The compiler range is `^8` (mach#5311).

## [10.8.3] - 2026-12-11

### Changed

- The compiler range admits mach 8: `mach = ">=7.17.0, <9"`.
- `std.sync.atomic` declares its operations as mirl intrinsics (`atomic.load`, `atomic.store`, `atomic.add`, `atomic.xchg`, `atomic.cmpxchg` and `fence`, at `seq_cst`) in place of per-architecture inline assembly. The public API is unchanged, and `cas` and `cas_word` still write the found value back through `expected` (#1224).

### Fixed

- The `std.crypto.ct` module header states where a secret multiply builds: anywhere but a `hard` function on a target that does not guarantee its timing (#1223).

## [10.8.2] - 2026-12-10

### Fixed

- On windows, an absolute path given to an at-function with a real directory handle was refused, or walked as a name under the directory. Every absolute form (drive-rooted, root-relative `\x`, UNC, `\\?\` and `\\.\`) now ignores the directory, as POSIX `openat` does on linux, darwin and wasi. OS-CONTRACT.md states the rule for every host (#1218).

## [10.8.1] - 2026-12-10

### Fixed

- The `executable_path` test read its path back after probing with too small a buffer, which on windows overwrote the path, so the test failed there. It now reads the path again after the probes. OS-CONTRACT.md states that a call refused with `ERANGE` leaves the buffer's contents within its size unspecified and writes nothing past it. No library code changed (#1216).

## [10.8.0] - 2026-12-10

### Added

- `std.process.env.executable_path` gives the running executable's absolute path as an owned UTF-8 string, read whole at any length. linux reads `/proc/self/exe` with no libc, darwin resolves `_NSGetExecutablePath` through `realpath`, windows uses `GetModuleFileNameW`, and wasi refuses with `ENOTSUP`. The OS contract gains `executable_path` and `executable_path_native` (#1194).

### Changed

- Every function C, the OS or firmware calls is marked `#[convention("platform")]`: thread entries, signal and console handlers, the ntdll and ws2_32 procedures, the GetAddrInfoExW completion and the UEFI service tables. OS-CONTRACT.md names the convention of every replaceable seam, so a replacement must state the same one. std now requires mach `^7.17`, the first release that accepts the attribute. Under 7.x it changes no code, and it keeps std correct under 8.0, which calls unmarked function types by mach's convention (#1213).

## [10.7.0] - 2026-12-10

### Added

- `std.chrono.duration.format_duration_figures` renders a `Duration` to three significant figures in the unit `format_duration` picks (`812ns`, `4.21us`, `75.3ms`, `1.24s`, `1.50m`), into a caller's buffer. Figures past the third truncate rather than round. Nanoseconds carry no fraction, from 1000 minutes up the text is whole minutes, and a 16-byte buffer holds every i64 duration (#1204).
- A format hole takes `>` as explicit right alignment, the default, so `{:>8}` renders like `{:8}` (#1208).

### Changed

- A format hole that does not parse, or a lone `}`, is written out as its own text and formatting goes on past it, where the line used to stop at it. The malformed hole consumes its argument, so later holes still get theirs, and the call still returns `FormatError.syntax` at the first malformed offset. `printlnf` and `eprintlnf` end the line unless the sink failed (#1208).

### Fixed

- `format_duration` renders a duration under a microsecond as `<1us`, where it read `<1ms` (#1203).

## [10.6.0] - 2026-12-08

### Added

- `std.terminal` has the primitives a full-screen program needs, on one contract across linux, darwin and windows: `stdin_is_terminal` and `stdout_is_terminal`, `size` (the cell grid of the terminal stdout writes to), `wait_input` (a wait for input with a millisecond timeout) and `wait_input_with` (which also ends on an `os.Waitable`, and on a windows console resize), `read_input` (the waiting input as utf-8 with VT escape sequences, without blocking), `write_output` (every byte to stdout, through `WriteConsoleW` on a windows console), `enable_raw_full` (raw mode in which signal, flow-control and literal-next keys arrive as bytes) and `enable_vt_output` and `disable_vt_output` (escape-sequence processing and the utf-8 code page on a windows console, a no-op on unix). `std.terminal.wide` holds the utf-16 conversions (#1198).
- `std.process.events` delivers a terminal resize once a caller asks with `watch_resize`, and `waitable` names what a wait can watch beside its own objects to end on a pending event, as `os.Waitable` (#1198).

### Fixed

- `is_terminal` on windows asks the console about the handle behind a descriptor, through the new `os.native_handle`, in place of std's descriptor index, which read every descriptor as not a terminal (#1198).

## [10.5.0] - 2026-12-01

### Added

- `std.sync.thread` has a portable `Priority` (`normal`, `background`), a `priority` field on `Config` that a started thread applies before its entry runs, and `set_current_priority` and `current_priority` for the calling thread, whoever started it. A background thread yields to every normal thread and still runs whenever a CPU would otherwise idle: linux nice 10 through `setpriority` on the thread's id, darwin qos utility and windows below normal. A zeroed or `config_default` config is `normal` and leaves the thread where the system starts it, so existing callers are unchanged. `worker_pool.make_with_config` passes the priority to every worker. The OS contract gains `thread_priority` and `set_thread_priority` (#1190).

## [10.4.0] - 2026-12-01

### Added

- `std.math.float` declares mirl's float operations for `f32` and `f64` as `#[intrinsic("mirl", "ir", ...)]`: `sqrt`, `floor`, `ceil`, `trunc`, `round_even` (to nearest, ties to even), `abs`, `copysign`, `fma` (one rounding), `minimum` and `maximum` (IEEE 754 minimum and maximum, a nan when either operand is one) and `minimum_number` and `maximum_number` (the other operand when exactly one is a nan), as `sqrt_f64`, `floor_f32` and so on. Each call is the target's instruction where it has one (#1186).
- `std.simd.floats` declares the same twelve lanewise on `f32x4` and `f64x2` (#1186).

### Changed

- **Breaking:** std requires mach 7.7 (`mach = "^7.7"`) and no longer builds with mach 7.3 through 7.6, since mach 7.7 is the first to admit the float operations as intrinsics (#1186).
- `sqrt_f32` is mirl's square root in place of a bit-seed estimate and five Newton steps, so it gives the IEEE square root, -0 for -0 and a nan for a negative argument. `rsqrt_f32` divides 1 by it, and `asin_f32` and `acos_f32` take the `f64` square root (#1186).

## [10.3.0] - 2026-11-28

### Changed

- **Breaking:** std requires mach 7.3 (`mach = "^7.3"`) and no longer builds with mach 7.0 through 7.2. `std.math.bits` `popcount`, `clz`, `ctz` and `byte_swap` are mirl's own operations, `#[intrinsic("mirl", "ir", ...)]`, which mach 7.3 is the first to compile. Each call is the target's instruction where it has one, as `popcnt`, `lzcnt`, `tzcnt` and `bswap` on x86_64 with those extensions, `cnt`, `clz`, `rbit` and `rev` on aarch64 and `cpop`, `clz`, `ctz` and `rev8` on riscv64 with `zbb`, and mirl's expansion where it has none. `clz(0)` and `ctz(0)` still answer 64 (#1170).
- `std.crypto.ct.copy_bytes` and `move_bytes` move 16-byte chunks on x86_64 and aarch64 under `#[constant_time("soft")]`, so `memory.copy` and `move` on `^` data run at the speed of the public kernel, about 15 times faster than the byte loop at 4 KiB. Every load and store stays at a public offset from a public base and every branch decides on the length or the two addresses, which the build proves. riscv64 and wasm32 keep the byte loop, and `std.memory.secret`'s own `copy_secret` folds into `ct.copy_bytes` (#1180).
- `std.format` and `std.print` refuse a `^` argument saying it has no rendering, since output is a public place, and to write `x:>T` at the argument to declassify it (#1182).

### Fixed

- `std.memory.secret`'s `borrow_copy` gives the right bytes when its two spans overlap, where its forward byte loop smeared an overlapping copy upward. It now moves through the overlap-safe `ct.move_bytes` (#1180).

## [10.2.0] - 2026-11-27

### Added

- `std.filesystem.open_append` and `open_append_native` open a file for appending, creating it where it does not exist, as `create` opens one for writing, and `append_bytes` and `append_bytes_native` write a buffer to its end, as `write_bytes` writes a whole file. Every target honours the append (#1166).
- `std.system.capability.HAS_TERMINAL` says whether the target has terminal control, false on wasi. `std.terminal` gates on it and names it in its refusal, so a consumer that gates its use of the module has a flag to gate on (#1175).
- `std.system.os.windows.handle_identity` takes the identity of a raw handle the caller opened itself, and `std.system.file_identity.lasting` and `std.filesystem.identity_lasting` tell whether an identity names its file for as long as the file exists (#1169).

### Changed

- `std.format` erases each argument where the pack unrolls, instanced once per argument type in place of once per pack shape, and `printf`, `eprintf`, `printlnf` and `eprintlnf` in `std.print` each make one pack instance in place of a chain of three. The public surface and the output of `std.format` and `std.print` are unchanged byte for byte, and a pack instance compiles to a fraction of its former code: a 12-argument `printlnf` goes from 3086 lines of optimized IR to 249, plus one eraser of under 20 lines for each distinct argument type, shared by every pack shape (#1171).

### Fixed

- On windows, a file on a volume with no stable file id, such as FAT or exFAT, has an identity, where taking it failed with an invalid argument. Its identity is the volume serial and 64-bit file index, of the new kind `WINDOWS_ENTRY`, which names a directory entry and is the one kind `lasting` answers false for. NTFS and ReFS keep the 128-bit `WINDOWS_LOCAL` form (#1169).
- On wasi, `std.system.os.wasi` reads the arguments and the environment on their first use, each once under a gate on `std.sync.atomic`'s word operations, where only `std.runtime`'s `_start` read them. A module its host calls through its exports has no `_start`, so its `getenv` answered `ENOENT` for every name and its argument count was 0. `_start` still reads both before `main` (#1167).

## [10.1.1] - 2026-11-24

### Fixed

- `std.memory.buffers` ensures slot table capacity for `slots_committed` on fresh acquires inside an account reservation (evicting a retained chunk if metadata allocation fails), preventing slot exhaustion and allocate/free spin loops when retained chunks fill the initial table (#1163).

## [10.1.0] - 2026-11-24

### Added

- `std.process.limits.MemoryLimit` and `std.process.limits.locked_memory()` backed by `std.system.os.locked_memory_limit` to read the process locked-memory limit (`RLIMIT_MEMLOCK` on Linux and Darwin, `ENOTSUP` on Windows and WASI) (#1160).

### Changed

- `std.memory.buffers` packs small secret buffer classes (`stride <= 2048`) into shared 4 KiB locked slabs instead of locking one page per chunk (#1159).

## [10.0.1] - 2026-11-23

### Fixed

- Windows `std.system.os.windows.shared.lock` and `map_secret` grow the process working set via `SetProcessWorkingSetSize` under synchronization when `VirtualLock` hits `ERROR_WORKING_SET_QUOTA`, allowing secret allocations past Windows' 200 KiB default minimum working set without falling back to unlocked memory, and `win32_error` maps `ERROR_WORKING_SET_QUOTA` and `ERROR_NO_SYSTEM_RESOURCES` to `ENOMEM` (#1157).

## [10.0.0] - 2026-11-23

### Added

- WASI Preview 1 (`wasi-wasm32`) runtime, entrypoint, `memory.grow` page allocation, plain single-threaded atomics, and capability-gated standard library surface (#1111).
- Windows ARM64 (`windows-aarch64`) runtime and main-thread TLS teardown (#1107).
- Linux RISC-V 32 (`linux-riscv32`) runtime and thread-local storage (#1105).
- Freestanding runtime startup taking stack bounds from `mink`, FP/SIMD/SSE initialization across `x86_64`, `aarch64`, and `riscv64`, and timing availability publication (#1100, #1126, #1137).
- Time of day, local date-time, and RFC 3339 reader support in `std.chrono`.
- Per-thread TLS allocation wiped on exit and lifetime allocation counters on `std.allocator.heap` (#1109, #1133).
- `std.terminal.is_terminal` (#899) and wide integer parsing/formatting for `u256`, `i256`, `u512`, and `i512` (#1110).

### Changed

- **Breaking:** Migrated the library manifest, target qualifiers, and source tree to Mach 7 (`#1005`). See `MIGRATION.md` for the full rename guide.
- **Breaking:** Moved cryptographic hashing, DEFLATE/zlib/gzip compression, TOML, and JSON out of `std` into standalone packages.
- **Breaking:** Unified lifecycle and cleanup names across modules and standardized callback fields with the `fn_` prefix.
- **Breaking:** Rewrote `std.args` as a plain argument parser with help, version, reserved short options, and structured exit codes (#1150).
- **Breaking:** Moved child process lifecycles to wait queues (requiring Linux 5.10 as the minimum kernel floor) and updated name resolution to take a cancellation scope.
- **Breaking:** Split secret memory management across focused modules backed by locked mappings, `$zeroize` wiping, and structured allocation errors (#1019, #1115).
- Span sources grant sizes within a requested range and heap pools track retained spans under a byte budget.
- Faster whole-file buffered reads (#988) and constant-time borrow entry allocation (#926).

### Fixed

- Windows `os.sleep` uses high-resolution waitable timers to avoid 15.6 ms system clock quantization.
- Fixed loader-hosted startup and page-size discovery (#916, #1145), naked entry/thread trampolines (#1104), Darwin Mach-O asm symbols (#1109), aarch64 SHA-256 byte-swap asm (#1141), and macOS/Windows hardware test compatibility.

## [9.5.0] - 2026-10-03

### Added

- DEFLATE compression (RFC 1951) in `std.compress.deflate`, with zlib
  (RFC 1950) and gzip (RFC 1952) framing (#990). It streams like the
  decompressors (`init(a, level, container)`, `compress`, `finish`, `reset`,
  `dnit`, the same `Progress` and status values) and allocates its scratch
  once at `init`. Levels 0 to 9 follow zlib's table: 0 stores, 1 to 3 are
  greedy and 4 to 9 lazy, and each block is written stored, fixed or dynamic,
  whichever is smallest. Output depends only on the input, level and
  container, however the input is fed, and is the same on every host. The
  gzip header carries mtime 0 and OS 255. `compress_into`, `compress_alloc`
  and `bound` give one-shot use, and `std.compress.zlib` and
  `std.compress.gzip` gain `compress_into`, `compress_alloc` and
  `compress_bound`. The RFC 1951 tables move to `std.compress.format`
  (re-exported as `compress_format`), shared by inflate and deflate.
- `std.encoding.leb128`: `unsigned_size`, `signed_size`, `put_unsigned`,
  `put_signed`, `get_unsigned` and `get_signed`, with `MAX_BYTES` and an
  `Error` of `short` or `overflow` (#992). Writers emit the shortest form,
  and readers accept a padded form up to ten bytes and refuse one whose bits
  do not fit 64.
- `std.format.put_u64` and `put_i64` write decimal into caller storage of
  `DECIMAL_MAX` bytes, beside `write_u64` and `write_i64`, which now use them
  (#992).
- `std.process.exec.SpawnOptions` and `spawn_with_options(pathname, argv,
  envp, options)`, one spawn carrying the working directory, the stdin,
  stdout and stderr redirections and whether the child leads its own process
  group (#993). `spawn_options()` gives the plain-spawn defaults. Every
  existing `spawn*` variant, `run`, `output` and the posix shell spawn now go
  through it, with behaviour unchanged.
- `std.crypto.hash.fnv1a.step_bytes(h, p, n)` folds a run of bytes into a
  running FNV-1a hash (#991).

### Fixed

- `std.memory.secret` documents that a refused `release_typed` or
  `deallocate` writes nothing and leaves the caller's storage live and
  unwiped, as the code always did, where the docs claimed a refusal wiped it
  (#976). Only a native release failure wipes.

## [9.4.1] - 2026-09-28

### Fixed

- On linux, a spawned thread's stack now has a 64 KiB inaccessible guard below
  it, so a thread that overflows its stack faults instead of writing silently
  into the mapping below (#977). The guard sits outside `stack_reserve`, so a
  thread still gets every usable byte it asked for, and `stack_bounds` and
  `std.runtime.stack.remaining` report only the usable range. darwin and
  windows already guarded their thread stacks.

## [9.4.0] - 2026-09-28

### Added

- `std.runtime.stack.remaining() opt[usize]` reports the stack left below the
  caller's frame on the calling thread (#867). The bounds are read once per
  thread, so a call makes no system call. It returns `none` where the bounds
  are unknown: under an unlimited `RLIMIT_STACK` on linux's main thread, and
  on a linux thread whose thread pointer a C runtime or loader owns. The count
  runs to the base of the reservation, guard pages included, so a caller keeps
  its own margin.
- `std.system.os.stack_bounds(low, high) bool`, a core-group member of the OS
  contract (#867). linux and darwin record the bounds in the thread block, and
  windows reads them from the TEB. `ThreadBlock` gains `stack_low` and
  `stack_high`.

### Fixed

- On windows, a read-only open of a directory succeeds as it does on posix, and
  a write open of one is still refused (#972).
- On windows, a listener no longer sets `SO_REUSEADDR`, which let a socket bind
  an address another socket held. A second listener on a bound address now
  fails with `ADDRESS_IN_USE` on every platform (#973). UDP sockets on windows
  no longer set it either.

## [9.3.0] - 2026-09-27

### Added

- `std.filesystem.read_secret_of(f: File)`, which reads an open file whole
  into secret-welded storage (#963). A caller can stat and check one handle and
  read that same handle. The handle stays open and its position is not used or
  moved. `read_secret(path)` is now open, `read_secret_of` and close, with its
  errors unchanged.
- A `{:b}` binary format spec for every integer width (#965).

### Changed

- An argument whose type has no rendering is a compile error in `vformat`,
  `format` and the print calls, as `write_value` already was, instead of a
  runtime syntax error at the hole that a caller could drop (#965).

### Fixed

- `u128` and `i128` arguments format in decimal, hex, binary, width and
  padding, where a 128-bit argument printed nothing and returned an error the
  caller could drop (#965). `i128` hex and binary render the full 128-bit
  two's-complement pattern. A value that fits a u64 does no 128-bit division.

## [9.2.0] - 2026-09-27

### Added

- `std.filesystem.read_secret`, which reads a whole file straight into
  secret-welded storage, so key material read from disk is never held in
  public memory (#959). It returns the new `SecretBytes { data, size }`, which
  the caller releases with `std.memory.secret.deallocate`. The file must
  support positioned reads, errors mirror `read_string`, and the storage is
  wiped and released before any error returns. It exists only on targets with
  the entropy and pages capabilities.
- `std.memory.secret.read_at`, a positioned read from a file into welded
  storage the caller owns (#959).

## [9.1.0] - 2026-09-27

### Added

- `std.crypto.hash.siphash`, keyed SipHash-2-4 for any table or shard choice
  whose keys an untrusted peer can influence (#955). It holds `Key`,
  `random_key()` from the OS entropy source with no fallback, a one-shot
  `bytes`, and an incremental `init`, `update`, `update_u64` and `final`.
  `random_key` exists only on targets with the entropy capability.
- `std.collections.map.MapKeyed[K, V]`, a map hashed with SipHash under a key
  it stores, with the `_keyed` surface that mirrors `MapBy` (#955). Its hash
  is the new `std.collections.natural.hash_keyed`. `Map`'s default hashing is
  unchanged.

### Fixed

- The sin64 x^11 coefficient is the double closest to -1/11!, where it was
  one ulp below it (#953).
- Inexact float literals in `std.math.float` and `std.math.quat` are spelled
  as the value stored, so std builds without inexact-literal warnings (#951).
  Every stored value is unchanged.

## [9.0.0] - 2026-09-26

### Breaking

- std requires mach 6 (`mach = "^6"`) and no longer builds with mach 5
  (#938, briar-systems/mach#3955).
- `str_index_of`, `str_contains` and `str_find` treat an empty or nil needle
  as a match (#946). `str_index_of("abc", "")` is `some(0)` where it was none,
  `str_contains(s, "")` is true, and `str_find(s, "")` yields `s`.
  `str_index_of_from`, `str_last_index_of` and `str_find_last` follow, the
  last two matching at the end of `s`.
- The internal backend modules `std.net.async.linux` and `.darwin` no longer
  expose `Backend` or the submit calls (#937). They were outside the semver
  promise. Use `std.net.async`.

### Added

- `std.system.os.errors` holds `error_kind` over the selected OS's codes
  (#937). `std.system.os.<os>.error_kind` and `os.error_kind` are unchanged.

### Changed

- The linux and darwin internet backends and the local unix backend share one
  readiness engine, `std.net.async.readiness`, and linux and darwin share one
  internet backend, `std.net.async.unix` (#937). Behaviour is unchanged,
  except that `destroy` now clears `source_id` for the internet backend too.
- Tests are named with identifiers (`test <identifier>`) and were pruned to
  the test policy, from 1727 to 993 (#938).

### Fixed

- The windows pipe handle leak test no longer depends on timing (#942).
- The darwin backend check expects the import GOT in `__DATA_CONST,__got`,
  where mach 5.13 and later put it.

### Removed

- The sha256 benchmark and the tests that asserted elapsed-time bounds (#938).

## [8.2.0] - 2026-09-25

### Added

- `std.system.cpu.Features` reports AES and carry-less multiply (#893):
  `aes` and `pclmul` on x86_64 from cpuid leaf 1 (ecx bits 25 and 1), and
  `aes` and `pmull` on aarch64 from the OS, linux `AT_HWCAP` (bits 3 and 4)
  and darwin sysctl (`hw.optional.arm.FEAT_AES`, `FEAT_PMULL`). The names are
  the compiler's extension names, so the x86_64 field is `pclmul`, not
  `pclmulqdq`. A processor without an extension reads false, never an error.
  A build that selects the extensions reports them without a probe on mach
  5.12.2 and later, the first release that knows them. On 5.12.0 and 5.12.1
  no build can select them, and the fields are what the probe finds. std
  still requires `^5.12`. Windows has no aarch64 target in std, so there is
  no `IsProcessorFeaturePresent` path.
- `io_runtime.pins_capacity(runtime, token)` says whether a live operation
  keeps capacity the runtime would otherwise give back (#928). The runtime
  releases a chunk of its slot table only once it and the chunk below it hold
  nothing live, so an operation submitted at a peak and left pending after the
  load leaves, such as an accept, keeps every chunk up to its own, and the
  timer, deadline and driver tables with them. It is true when the
  operation's slot lies above the slack chunk past where the live count would
  end if packed from index 0, and a chunk past that slack exists. A caller can
  cancel such an operation and submit it again, and the new submission takes
  the lowest free slot, which never pins. It is false for a stale token and
  over an allocator that never reclaims.

### Fixed

- A cancelled accept that had already accepted a connection no longer loses it
  (#927). `net.async` closed the accepted socket, and `net.async.local` leaked
  it, because `io_runtime.complete_opened` refused a completion that lost to a
  cancellation. On Windows the backend closed a socket that `AcceptEx` took
  before its abort landed. The accepted socket now rides on the cancelled
  completion, the way a cancelled read reports its bytes, and the caller owns
  it: `net_async.accepted` returns the stream an accept completion hands over,
  successful or cancelled, and `net.async.local`'s `accepted` does the same. A
  completion's `opening` is nonzero exactly when it hands a socket over. This
  changes documented behaviour: a caller that cancels accepts and ignores a
  cancelled completion's socket now leaks it, so take the stream from every
  accept completion and serve or close it.

### Changed

- Secret wipes no longer store one byte at a time (#924). `crypto.ct.zeroize`
  is an inline-asm kernel on every target, and every wipe in
  `memory.secret` goes through it: release, typed release, the fill-failure
  wipes and `borrow_wipe`, which `memory.buffers` uses for secret chunks. On
  x86_64 and aarch64 it stores 16 bytes at a time over a body aligned to 16,
  with overlapping stores for the unaligned head and tail. On riscv64 it
  stores doublewords between byte-wise head and tail. The stores stay in
  inline assembly, so no optimization can drop or reorder them, and branches
  read only the address and length. `zeroize` is now never inlined, so an
  `#[oblivious]` caller that still holds secrets in registers passes the
  constant-time check.

## [8.1.1] - 2026-09-25

### Changed

- `memory.raw_move` no longer copies one byte at a time, and `memory.raw_copy`
  no longer falls back to bytes when source and destination are not co-aligned
  (#900). On x86_64 and aarch64 both move 16-byte unaligned vectors through a
  body aligned to the destination, with both ends loaded before anything is
  stored. `raw_move` copies backward only when the destination lies inside the
  source range. On riscv64 they move machine words when source and destination
  share an alignment offset, and bytes otherwise. Results are byte-for-byte
  what they were. `memory.move` goes through `raw_move` and speeds up with it.

## [8.1.0] - 2026-09-25

### Fixed

- On linux, std no longer overwrites the thread pointer a loader set (#915).
  Since 7.5.0 (#894) the runtime installed std's block as the main thread's
  thread pointer at entry. In a dynamic image the loader has already set it to
  its C runtime's thread control block, so the next C call that read
  thread-local state faulted (signal 11 in `malloc` or `dlopen`), or on aarch64
  read the wrong memory without faulting. Whoever starts the process now owns
  the main thread's thread pointer. The runtime installs std's block only when
  `AT_BASE` in the auxiliary vector is 0, meaning the kernel started no
  interpreter. std still links no C runtime and assumes nothing about one.
  Threads std spawns keep their own block through `CLONE_SETTLS`.
- `sync.thread.current_token` is distinct and stable, with no system call, on
  the main thread under a loader and on a thread C code created that calls back
  into mach, on linux x86_64, aarch64 and riscv64 (#898). There the token is the
  C runtime's thread pointer. On x86_64 it is read through `fs:[0]`, which the
  psABI has point to the control block itself. A thread made by a raw `clone`
  without `CLONE_SETTLS` inherits its parent's token and must not call into
  std. An interpreter run by hand (`ld.so ./program`) still has `AT_BASE` 0 and
  is not supported. darwin and windows are unchanged: they keep the block in a
  pthread key and a TLS index and never write a thread register.

### Added

- `system.os.linux.x86_64`, `.aarch64` and `.riscv64` gain `loader_present`,
  which says from `AT_BASE` whether the kernel started a program interpreter.
  The runtime uses it to decide who owns the main thread's thread pointer.

## [8.0.0] - 2026-09-23

std now requires mach 5.12.0 (`mach = "^5.12"`) (#908). That drops mach 5.8
through 5.11, so this is a major release. The typed secret view
takes its type identity from `$type_id(T)`, which that release adds
(briar-systems/mach#3861). No source change is needed to build against it.

Rebuild everything that links std, do not just recompile against the new
sources. `buffers.SecretSource` grew by one word (`fn_bind`). Source that builds
the record still compiles unchanged, but an object file built against 7.5.x
that stores or passes one uses the old layout, still links, and reads a stray
word as the bind callback. A hand-written source that leaves `fn_bind` nil
refuses every typed view.

### Added

- `buffers.secret_typed[T]` views a held secret-class chunk as `count` records
  of `T`, with no cast in the caller, so a pool-accounted secret chunk can hold
  a record such as mach-crypto's `aes_gcm.Context` whose secret words sit in
  nested arrays beside public state (#905).
  `buffers.secret_source_view_typed[T]` reaches the same view through
  `SecretSource`, whose new `fn_bind` member carries it, and
  `buffers.secret_bind` with `buffers.Shape` is the pool side a wrapping source
  forwards to. A hold sees its chunk as bytes or as one type, fixed by its first
  view until release, so no byte is aliased under two secrecy shapes: `secret`
  refuses a typed hold and the typed view refuses a byte-viewed one or another
  type. The type is told by `$type_id(T)`, so two distinct types of the same
  size and layout are two types. The view is `nil` for a plain chunk, a stale
  ref, a zero count, a count whose bytes overflow or exceed the chunk, and a `T`
  aligned beyond what the class declares or the storage actually has. Release
  wipes the whole chunk as before, which covers every byte of the typed region.
- `memory.secret.typed_aligned[T]` is public. It tells whether a typed pointer
  sits on an alignment boundary without turning the address into an integer.

### Changed

- The tests of modules the library does not reach run under
  `mach test . --lib tests`. mach 5.12 tests only the selected artifact's
  closure (briar-systems/mach#3813), so `mach test .` alone no longer collects
  the capability conformance, DIT, process limit, IOCP and name resolution
  tests on every target. `[artifact.std]` is marked `default = true`, so
  `mach build .` and `--all-targets` still build the library alone, and
  `test/selections/verify.sh` fails when a test is collected by neither run
  (#908).

## [7.5.0] - 2026-09-23

### Added

- `net.async.local.detach` and `adopt` move an accepted or connected stream
  from one driver to another, which may run on another thread (#891,
  hedge#173). A server that accepts on one unix listener can hand each
  connection to another worker's driver. `detach` refuses the stream with
  `BUSY`, and changes nothing, until wait has returned the completion of
  every operation submitted on it. This is the idle rule mach-tls `destroy`
  uses. It returns a `Detached`, which owns the socket and holds nothing of
  any driver. A `Detached` that is never adopted is closed with
  `net.local.stream_close`. The old entry is freed under the stream table's
  generation floor, so the old token and every copy of it are refused by the
  old driver, also after its chunk is given back and grown again. Any other
  driver refuses it as well. `adopt` gives a fresh token owned by the
  adopting driver, and a second `adopt` of the same `Detached` is refused.
- `net.async.detach` and `adopt` do the same for TCP streams, with the same
  idle rule. The detached stream carries a new opening. The old driver keeps
  the old opening retired, so a copy of the old handle completes `CLOSED`
  there until a newer socket reuses the native value. The adopting driver
  records the new opening, so the old handle completes `CLOSED` there too.
  A driver that never saw the socket cannot tell the old handle apart, as
  for any TCP handle. The retired record costs the old driver one socket
  record until the value is reused or the driver is destroyed.
- `system.os.windows.io_queue_detach` takes a handle off its completion
  port with `NtSetInformationFile` (`FileReplaceCompletionInformation`), so
  another port can attach it. It needs Windows 8.1 or later. Wine does not
  implement it, so on Wine `detach` fails once a stream has had a read, a
  readiness wait or a write, which attach its socket to the port.
- `sync.thread.current_token` names the calling thread without a system call
  (#894, mach-quic#231). A `Token` is an `i64`, positive and never 0, distinct
  across live threads and stable for a thread's life. It is the address of
  the thread's block, which std now installs on the main thread at process
  entry and on every thread it spawns: linux sets the thread pointer
  (`CLONE_SETTLS`, and `arch_prctl` on x86_64, `tpidr_el0` on aarch64, `tp` on
  riscv64), darwin uses a pthread key and windows a TLS index read from the
  TEB. A thread std did not create falls back to its thread id with bit 62
  set, except on linux x86_64, where it must not ask. The OS contract's
  threads group gains `ThreadBlock`, `thread_block` and `thread_block_enter`.
  No freestanding target has threads, so none of this is built there.

## [7.4.0] - 2026-09-23

### Added

- `memory.table.pool_untouched`, `pool_oldest` and `pool_newest` (#886).
  `pool_untouched` says whether the pool has never handed an index out
  since its chunk was adopted, so a caller can initialise an element when
  it is first taken. `pool_oldest` and `pool_newest` give a chunk's oldest
  and newest free index, which `Pool.head` and `Pool.tail` no longer hold
  alone.

### Fixed

- The slots an account reserves in `memory.buffers` cost address space
  again, not resident memory (#886, hedge#235). Since 7.3.0 (#878) growing
  the slot table wrote every slot of the new chunk and linked it into the
  pool's free list, so an account made its whole reservation resident when
  it opened. A slot is now written first when a chunk takes it, as in
  7.2.0, and the #878 trim is unchanged. `memory.table.pool_adopt` writes
  nothing into the adopted chunk: each chunk keeps a frontier, its lowest
  index never handed out, which the pool hands out before any index given
  back, so the order indices are handed out in is unchanged. `Pool.head`
  and `Pool.tail` now hold only the indices given back, and `Pool` has a
  `frontier` field. A trim reads generations only below the frontier. A
  `buffers` ref naming a slot never taken is refused whatever its bytes
  hold. Measured with hedge's scale lane (hedge `52184ad`, release build on
  linux-x86_64, 1000 to 10000 held connections): 7.3.0 held 21,031 bytes
  per TCP connection and 30,365 per TLS connection, and this change holds
  13,166 and 22,501. 7.2.0 held 13,134 per TCP connection in hedge#235.

## [7.3.0] - 2026-09-23

### Added

- `memory.table.trim_backed` and `pool_trim_backed` trim like `trim` and
  `pool_trim` for a table that has promised capacity no element holds yet.
  The promised count stays backed as though it filled the lowest indices,
  with one empty chunk of slack above it (#878).
- `allocator.Allocator` has a `retains` field, and `allocator.reclaims`
  asks it (#880). An allocator that never reuses what it is given back sets
  `retains`. `allocator.fixed`, `allocator.bump` and `allocator.arena` set
  it. Its zero value means the allocator reclaims, so an allocator built
  field by field or from a literal reclaims unless it says otherwise. A
  wrapper over another allocator should forward its backing's `retains`.
  The field is added last, so the offsets of the other fields are unchanged,
  but the record grows from 32 to 40 bytes on 64-bit targets.

### Changed

- `memory.buffers` gives back the slot metadata a peak grew (#878,
  hedge#235). `Pool.slots` used to keep capacity for the peak count of held
  chunks, retained chunks and open reservations for the pool's life. It now
  shrinks under the #868 rule: a chunk of the table is released once it and
  the chunk below it hold no slot in use and no open reservation needs them.
  Reservations given up by `close_account` count toward that. Retained
  chunks left in the upper slots move down into free slots first, and their
  payloads stay where they were. Only empty chunks are released, so a held
  chunk's slot never moves, and a `Ref` from a released chunk stays refused
  after the table grows again. Measured with a counting allocator under a
  pool of 4 KiB and 17 KiB classes with a `high_water` of 4: after 1k, 10k
  and 100k accounts that each reserved and held one chunk and then released
  it and closed, 7.2.0 held 80,896, 1,063,936 and 8,403,968 bytes over idle,
  and this release holds 17,536, which is the four retained chunks and one
  empty 16-slot chunk of slack. With reservations alone, 7.2.0 held 64,512,
  1,047,552 and 8,387,584 bytes over idle, and this release holds 0. A slot
  grew by 8 bytes for the pool link. Slots are now taken lowest chunk first
  instead of most recently freed first, so which index a chunk's `Ref`
  carries can differ from 7.2.0. `Pool`'s `slot_top` and `empty_head`
  fields are gone, and `slot_pool` and `retained_in` take their place. Over
  an allocator that does not reclaim, such as an `allocator.fixed` arena,
  the slot table keeps its peak instead (#880).

### Fixed

- A table that sheds a peak no longer does so over an allocator that never
  reuses what it is given back (#880). Since 7.1.0 (#868) `io.runtime`,
  since 7.2.0 (#874) `net.async` and `net.async.local`, and with #878
  `memory.buffers` released a drained peak's trailing chunks. Over an
  `allocator.fixed` arena each released chunk was gone for good, so a peak
  that drained and came back took fresh arena bytes every time, until the
  arena was exhausted. A peak of 10k over an arena sized for one peak was
  refused on its second return in io.runtime, net.async and memory.buffers.
  `memory.table.shrink` now refuses over such an allocator and keeps the
  chunk, and `trim`, `trim_backed`, `pool_trim` and `pool_trim_backed`
  release nothing, so every trimmed table keeps its peak capacity there, as
  before 7.1.0. Over an allocator that reclaims nothing changes.
  `memory.buffers.arena_bytes` now bounds the slot metadata however often a
  peak returns. Its payload part still assumes every class's `high_water`
  covers its chunks.

## [7.2.0] - 2026-09-23

### Added

- `memory.table.Pool` hands out a table's free indices lowest chunk first,
  and oldest first within a chunk, so steady churn drains the high chunks.
  It links through a `usize` inside each free element, so it allocates
  nothing. `memory.table.trim` releases trailing chunks once a chunk and the
  chunk below it hold nothing live, keeping one empty chunk as slack. It also
  raises a generation floor so a handle from a released chunk never matches
  the regrown one. `pool_trim` does the same for a pooled table. This is the
  mechanism `io.runtime` built privately for #868, and `io.runtime` now uses
  it (#874).

### Changed

- `net.async` and `net.async.local` give back what a load peak grew (#874,
  hedge#235). The driver slot tables, the linux, darwin and local/unix
  backends' operation, resource and ready tables and resource map, the
  windows completion port's operation and completion tables, and its socket
  records and map all used to hold their peak capacity for the driver's
  life. They now shrink under the #868 rule. A chunk is released once it and
  the chunk below it are both empty, the ready and completion tables follow
  the operations down, and the maps are rehashed to the smaller tables. Only
  empty chunks are released, so nothing live moves. A token, wire context or
  stream or listener handle from a released chunk stays refused after the
  chunk is grown again. Measured with a counting allocator under
  `io.runtime.make(r, a, 64)` on linux: after 1k, 10k and 100k cancelled
  readiness waits on one stream, 7.1.0 held 291,840, 4,961,280 and
  39,826,432 bytes over idle, and this release holds 0. After 1k and 10k
  accepted connections that each waited and then closed, 7.1.0 held 360,960
  and 6,136,320 bytes over idle. This release holds 5,120 bytes, the empty
  resource chunk kept as slack above the live listener. Operations,
  resources, socket records, local streams and local listeners are now taken
  lowest chunk first instead of most recently freed first, so which index a
  submission gets can differ from 7.1.0. Some backend records grew by up to
  8 bytes for the pool link, and the `operation_slots`, `resource_slots`,
  `free_operation`, `free_resource`, `socket_slots`, `free_socket`,
  `slot_count`, `listener_count`, `stream_count`, `free_listener` and
  `free_stream` bookkeeping fields are gone.

## [7.1.0] - 2026-09-23

### Added

- `memory.table.shrink` returns a table's last chunk to its allocator and
  never the first. Everything below the new capacity stays where it was, and
  a refused release leaves the table as it was. `chunk_of`, `chunk_start`,
  `chunk_capacity` and `DIRECTORY` expose the chunk geometry a caller needs
  to know which elements a chunk holds. `Table`'s layout is unchanged (#868).

### Changed

- `io.runtime` gives back what a load peak grew (#868, hedge#235). The slot,
  timer, deadline record, deadline index, source and source id tables used
  to hold their peak capacity for the runtime's life. Now a slot chunk is
  released once it and the chunk below it are both empty, so one empty chunk
  stays as slack and a load crossing a chunk boundary back and forth does not
  reallocate. The timer heap, deadline records and deadline index follow the
  slot capacity down, and the source and source id tables follow the same
  rule. Only empty chunks are released, so nothing live moves, and a token
  or source token from a released chunk stays refused after the chunk is
  grown again. Measured with a counting allocator (`io.runtime.make(r, a,
  64)`, one scoped read per operation with its own deadline, completed and
  polled): at 1k, 10k and 100k operations 7.0.2 still held 499,200,
  8,486,400 and 68,124,160 bytes over idle after the drain, and this release
  holds 0. Slot indices are now taken lowest chunk first, and source ids
  lowest chunk first among the reusable ones, so which index or id a
  submission or registration gets differs from 7.0.2. `capacity` can now
  fall as well as rise.

## [7.0.2] - 2026-09-20

### Fixed

- `process.events`: a runtime-attached source (`make_runtime`) never ended
  `io.runtime.wait` (#863, hedge#182). The native handler published its bit
  and woke the runtime's queue, but the source consumed nothing, so a `-1`
  wait slept again and a process that waited on its runtime never saw
  SIGTERM. The source now ends the wait through a caller wake: a pending
  event returns the wait with zero completions and the caller drains with
  `next`, as after the standalone `wait`. The runtime test waits unbounded,
  so a timeout can no longer pass it.

## [7.0.1] - 2026-09-19

### Fixed

- `simd.matmul` kernels run as scalar loops (#858, mach#3736). The lane
  form of every `dot_*` and `matmul_*` measured 15x to 25x slower than the
  plain loop on x86-64: a vector literal built from memory lanes, a lane
  read and an `i32x4` or `i64x2` lane multiply each lower to a stack round
  trip on the SSE2 baseline. Signatures, results and the `TERMS_*` bounds are
  unchanged. The module header states when the lane form returns, and a
  performance test holds `dot_i16` within 3x of the reference loop.

## [7.0.0] - 2026-09-19

std 7.0.0 keeps `mach = "^5.8"`; nothing in it needs 5.9. Two things are
silent to the compiler and need a rebuild or a reading rather than a fix at
the call site:

- `data.toml.Value` grew by two `Span`s. Anything that links std and stores a
  `Value` or a `Table` across the boundary must be rebuilt against 7.0.0.
- `io.runtime.make` keeps a copy of the allocator it is handed, so that
  allocator's context must outlive the runtime. A stack-local allocator that
  goes out of scope before `io.runtime.destroy` is a use after free, not a
  refusal.

The one changed signature, `io.runtime.make(runtime, a, initial)`, is a
compile-time refusal at the caller, so a program that builds against 7.0.0
has already moved. Three changes can newly fail or differ at run time in code
that already compiles:

- A refusal from the runtime's allocator is now its only ceiling: a
  submission that used to grow a private page allocator fails with
  `RESOURCE_EXHAUSTED` (`ENOMEM` inside a backend) when `a` refuses, with
  nothing live moved and every operation still settling once.
- `allocator.page`, `allocator.testing` and `allocator.arena` honor `align`,
  so a block's address may differ from 6.x (only ever more aligned), and
  `page` maps wider than the request for an alignment above the page.
- `allocator.heap` refuses, as `exhausted`, a span whose base is not a
  multiple of `SPAN_ALIGN`, where 6.x carved it and then lost its small
  blocks. Only a `Source` outside the base contract reaches this.

### Added

- `data.toml.Span` and, on every parsed `Value`, `span` and `key`: the byte
  offset and length in the document handed to `parse` of the value's literal
  as written and of the key token that maps to it, so a consumer can report a
  semantic problem against the source without text-matching. A table a
  header defines is positioned at the header line, a table a dotted key or an
  inner header segment created at that segment, and each `[[header]]`
  element at its header. A value not produced by `parse` carries the zero
  span in both. `Value` grows, so anything that links std and stores a
  `Value` or a `Table` must be rebuilt (#811).

### Changed

- **Breaking**: `io.runtime.make(runtime, a, initial)` takes the allocator
  every one of the runtime's allocations comes from, as `memory.table.make`
  does, and keeps a copy of it, so `a`'s context must outlive the runtime.
  The runtime no longer builds a page allocator of its own; its tables and
  its native event batch come from `a`, and `net.async`, `net.async.local`
  and their backends draw from `runtime.allocator` instead of a private page
  allocator. A refusal from `a` is the runtime's only ceiling, so a test
  allocator reaches every refusal branch: the submission fails with
  `RESOURCE_EXHAUSTED` (`ENOMEM` inside a backend), nothing live moves, and
  every operation still settles once. See MIGRATION.md (#677).
- `allocator.heap` tests run every behavioural case against a member
  matrix: the host mapper, `allocator_source` over `fixed`, and a mapper at
  the weakest base the contract allows. A new `Source` member is one more
  row (#665). `allocator_source` over `page` and over `testing` are rows
  too (#851).

### Fixed

- `allocator.page`, `allocator.testing` and `allocator.arena` honor the
  `align` argument, as the `Allocator` contract states. `page` widens the
  mapping and places the block for an alignment above the page (posix trims
  the pages around it, windows stashes the raw base ahead of it), `testing`
  places the block as close to its guard as the alignment allows, with fewer
  than `align` bytes of slack when the size is not a multiple of it, and
  `arena` aligns the address rather than the offset into its chunk. Before
  this, `testing` returned addresses aligned to nothing, `page` to the page
  and `arena` to the chunk header (#851).
- `allocator.heap`: a span whose base is not a multiple of `SPAN_ALIGN` is
  handed back to the source and the request refused as `exhausted`, instead
  of being carved and then missed by the small-block lookup. The padding
  `take_large` added above `SPAN_ALIGN` is gone: the source's base contract
  already bounds the payload offset by the requested alignment (#665).

## [6.1.0] - 2026-09-19

### Added

- `map.clone[K, V](m, alloc)` / `clone_by` and `set.clone` / `clone_by`: a
  copy of a map or set on another allocator without rehashing. The control
  bytes, keys and values are copied as they are, the copy answers every
  lookup the original does, the two share no storage afterwards, and a
  refused acquisition leaves nothing allocated (#847).
- `map.Iter`, `map.Entry[K, V]`, `map.iter` / `iter_by` and `map.next` /
  `next_by`, with `set.iter` / `iter_by` / `next` / `next_by` yielding `*K`:
  a cursor over a map's live entries that hides the slot layout. A step
  skips empty and deleted slots, so a whole walk costs the capacity; the
  order is unspecified, the entry just yielded may be removed, and an insert
  may grow the table and end the walk (#847).

## [6.0.0] - 2026-09-19

std 6.0.0 keeps `mach = "^5.8"`; nothing in it needs 5.9. Every removed or
changed signature below is a compile-time refusal at the caller, so a
program that builds against 6.0.0 has already moved. Three changes can
newly fail or differ at run time in code that already compiles:

- `buffers.open_account` and the source forms refuse, as counted misuse
  with the trap fired, a `Budgets` whose `lanes` differs from the pool's.
- `sort.binary_search` reports the first of several equal elements, where
  5.x reported whichever the probe met.
- The hash of a `str`, an integer or a record key is a different value:
  `natural.hash` is not the 5.x `map.hash_*`, and hashes were never stable
  across std versions.

### Added

- `std.collections.natural`: the natural order, equality and hash of a type,
  resolved at compile time. `less[T]`, `eq[T]` and `hash[T]` use the operator
  on integers and floats, content on `str`, and a lexicographic walk over a
  record's fields in declaration order (nested records descended); a pointer,
  union, tag, array, vector or `^` secret is refused at compile time with a
  written message. Every collection that orders or hashes reads this module
  (#655).
- `sort.sort_stable[T](data, len, scratch)` and `sort_stable_by`: a stable
  merge sort over a caller-supplied scratch buffer of `len / 2` elements,
  with no allocation (#655).
- `sort.sort_by`, `sort.is_sorted_by`, `sort.binary_search_by`: the
  comparator-taking forms of the three, with the comparator called through
  its pointer per comparison (#655).
- `heap.HeapBy[T]` with `init_by(alloc, cmp)` and the `_by` operations: a
  heap ordered by a stored comparator, called through its pointer per
  comparison, the spelling for an order the element type does not carry
  (#659).
- `map.MapBy[K, V]` and `set.SetBy[K]` with `init_by(alloc, hash_fn, eq_fn)`
  and the `_by` operations: a map or set keyed by stored, typed functions
  (`fun(*K) u64`, `fun(*K, *K) bool`), called through their pointers per
  probe, the spelling for a key the type does not carry a hash or equality
  for (#656).
- `std.crypto.ct.is_zero[T]`, `eq[T]`, `lt[T]` and `gt[T]`: the four
  comparison families as one generic each over `^T`, each `#[oblivious]` and
  `#[inline]`. Every instance is validated constant-time on its own, and the
  release lowering of each width is unchanged instruction for instruction on
  x86_64 and aarch64 (#660).

### Changed

- **Breaking.** `sort.sort`, `sort.is_sorted` and `sort.binary_search` no
  longer take a comparator: they order by `natural.less[T]`, so the compare in
  the emitted loop is the operator on `T` and no call is made per comparison.
  A caller with a comparator moves to the `_by` form (MIGRATION.md) (#655).
- `sort.sort` is pattern-defeating quicksort instead of Shell sort: O(n log n)
  worst case, insertion sort below 24 elements, a bounded insertion pass that
  confirms an already sorted range, an equal-elements partition, and a
  heapsort fallback after log2(n) bad partitions. Every scan is bounded by
  the range, so a comparator that contradicts itself leaves a permutation and
  never reads out of bounds. Sorting one million random `i64` drops from
  1148 ms to 85 ms by the natural order and 112 ms through a comparator
  (#655).
- `sort.binary_search` reports the first of several equal elements as `found`
  (#655).
- **Breaking.** `heap.Heap[T]` is `heap.Heap[T, D]` with `D` one of
  `heap.Min` or `heap.Max`, ordered by `natural.less[T]`. The `cmp` field and
  `init`'s `cmp` argument are gone, and every operation takes `[T, D]`. The
  sift compares with the operator on `T` directly: `push` and `pop` on a
  `Heap[i64, Min]` contain no indirect call in release output. A comparator
  moves to `HeapBy[T]` (MIGRATION.md). Pushing and popping one million
  random `i64` drops from 223 ms to 171 ms, and one thousand from 49 ns to
  26 ns per operation (#659).
- **Breaking.** `map.Map[K, V]` and `set.Set[K]` key by the natural hash and
  equality of `K`: `init` takes only the allocator, the `hash_fn`/`eq_fn`
  fields are gone, and so are the `ptr`-typed helpers `map.hash_str`,
  `eq_str`, `hash_i64`, `eq_i64`, `hash_u64`, `eq_u64`, `hash_u32`, `eq_u32`.
  A custom key moves to `MapBy` / `SetBy` (MIGRATION.md) (#656).
- The map probes over control bytes and masks instead of dividing: capacity
  is a power of two, the slot for a hash and every probe step is a mask, and
  one control byte per slot holds emptiness, deletion, or seven bits of the
  key's hash, so a mismatch is rejected without touching the key buffer.
  `find_slot` for a `Map[u64, u64]` contains no divide and no call of any
  kind in release output. Strings hash eight bytes at a time. Looking up one
  hundred thousand `u64` keys drops from 29 ns to 19 ns per hit and from
  21 ns to 15 ns per miss, one million from 39 ns to 28 ns per hit (#656).
- **Breaking.** `buffers.open_account`, `source_open_account` and
  `secret_source_open_account` take the per-lane budgets as a
  `buffers.Budgets` value (`lanes` plus `[8]usize` bytes) instead of a
  `*usize` the pool read `lanes` entries from, and `Source.fn_open_account`
  / `SecretSource.fn_open_account` change to match. A `lanes` that differs
  from the pool's is refused as counted misuse with the trap fired, so a
  short budget array can no longer be read past its end (#804) and a count
  mismatch is a loud refusal at open rather than lanes silently opened with
  budget 0 (MIGRATION.md) (#807).

### Removed

- **Breaking.** The twenty width-named constant-time comparisons in
  `std.crypto.ct`, `is_zero_u8`/`u16`/`u32`/`u64`/`usize`, `eq_*`, `lt_*`
  and `gt_*`. #660 (above) made each the generic at one width; the generic
  is the surface: `ct.lt_u32(a, b)` becomes `ct.lt[u32](a, b)`, and
  likewise for the other nineteen. Every instance lowers, in release, to the
  same instructions the removed function did, on x86_64 and aarch64 (#839).

## [5.8.0] - 2026-09-19

std now requires mach 5.8.0 (`mach = "^5.8"`): every aarch64-linux and
aarch64-darwin link reads `__mach_dit_required`, the cell that release's
linker defines (briar-systems/mach#3508), and the runtime spells the DIT
enable sequence with the asm mnemonics it adds.

### Added

- The aarch64 data-independent-timing mode. When the linker's
  `__mach_dit_required` byte says the link admits a secret integer multiply,
  `_rt_init` on aarch64 linux and darwin turns PSTATE.DIT on before `main`, and
  every thread trampoline std owns turns it on for its thread. A processor or
  kernel without the mode (linux: HWCAP_DIT absent from AT_HWCAP, darwin:
  `hw.optional.arm.FEAT_DIT` 0 or unreadable) makes the program refuse to
  start through the panic sink with status 255 and the contract's one-line
  message, before any secret multiply could run. `std.system.dit` holds the
  policy (`decide`), the cell (`required`), the enable sequence and the
  refusal text. The `cpu` capability group gains `cpu_dit()`, the OS's answer
  on whether the mode is available, sharing the reader `cpu_features` uses.
  `test/dit` runs a secret-multiply program and a plain one on the aarch64
  legs, and under `qemu-aarch64 -cpu cortex-a57` shows the refusal (#831).

## [5.7.1] - 2026-09-19

std now requires mach 5.5.2 (`mach = "^5.5.2"`): the hardware SHA-256 bodies
carry `#[oblivious]`, which needs the constant-time checker's view of welded
pointers inside inline asm that mach#3640 added.

### Fixed

- `sha256.sha_ni_block` and `sha256.sha2_block` carry `#[oblivious]`, so the
  constant-time checker holds the timing argument for the secret SHA-256 path
  through hardware that 5.6.0 could only state in prose. `test/sha256/oblivious`
  pins that the checker sees an oblivious asm body over a welded pointer: a
  branch on a loaded secret word and an address that rides one are both
  refused (#829).

## [5.7.0] - 2026-09-18

Rebuild everything that links std, do not just recompile against the new
sources. `buffers.Source` and `buffers.SecretSource` each grew by one word
(`fn_measure`). Source that builds these records still compiles unchanged, but
an object file built against 5.6.x that stores or passes one uses the old
layout, still links, and reads a stray word as the measure callback.

### Added

- `buffers.measure`, `buffers.source_measure` and `buffers.secret_source_measure`
  report the bytes `acquire` would charge for a request without acquiring it:
  the smallest fitting class's size, or the request rounded up to its alignment
  when no class fits, through the same code path `acquire` charges by. 0 for a
  request `acquire` would refuse as misuse. `Source` and `SecretSource` gain an
  `fn_measure` member, set by `buffers.source` and `buffers.secret_source` (#825).
- `sha512.SecretState512` with `init_secret512`, `update_secret512`,
  `final_secret512` and `destroy_secret512`: SHA-512 over secret-typed data
  with the same engine, block layout and welding contract as the SHA-384 entry,
  a 64-byte digest to `*^u8` (#823).

## [5.6.0] - 2026-09-18

### Added
- Secret-typed SHA-256 and SHA-384. `sha256.SecretState` holds `^u32` words
  and a `[64]^u8` block, with `init_secret`, `update_secret(s, *^u8, len)`,
  `final_secret(s, *^u8)` and `destroy_secret`, which zeroizes the words and
  the block so a destroyed state is all zero. `sha512.SecretState384` is the
  same entry for SHA-384 (`init_secret384`, `update_secret384`,
  `final_secret384`, `destroy_secret384`). The contract is the welding: a
  record embedding a secret state is welded, `update_secret` takes `*^u8`
  only so public bytes are lifted at the call site, the digest goes to `*^u8`
  and declassifying is the caller's decision, and no cast joins a secret
  state to the public `State`. `test/sha256/refusals` pins each with a build
  that must fail. The secret SHA-256 path uses the same SHA-NI and ARMv8 SHA2
  dispatch as the public one through a generic instance of the same asm body,
  so an HMAC key schedule runs at hardware speed; the portable compressions
  are `#[oblivious]` at the secret instance. Design by mach-crypto's steward
  (briar-systems/mach-crypto#122), which lets crypto drop its own SHA-2
  (#819).

## [5.5.0] - 2026-09-18

std now requires mach 5.5.0 (`mach = "^5.5"`): the hardware SHA-256 paths use
the instruction-set extension rows that release added.

### Added
- `std.crypto.hash.sha256` compresses with SHA-NI on x86_64 and ARMv8 SHA2 on
  aarch64 when the processor has them, chosen once at run time and cached.
  `init`, `update`, `final` and `hash` are unchanged, and `sha256.accelerated()`
  says which backend is in use. Measured at -O2 over 4 MiB (`test/sha256`):
  x86_64-linux portable 22.8 ns/byte, SHA-NI 0.66 ns/byte, 34x. The aarch64
  numbers are in the CI logs of the aarch64-linux and aarch64-darwin legs.
  The hardware functions are outliers under `#[extensions(...)]`: the
  dispatcher's run-time check is what puts control in them, and calling one
  on a processor without the extensions faults (#730).
- `std.system.cpu.features()` reports the running processor's instruction-set
  extensions as a per-isa record whose field names are the compiler's own
  (`sha`, `ssse3`, `sse41` on x86_64, `sha2` on aarch64, the isa letters on
  riscv). Each field has a `SELECTED_*` value reading
  `$mach.build.extensions.<name>`, so the record fails to compile the moment
  the compiler drops or renames a row. x86_64 reads cpuid and needs no OS.
  aarch64 reads the OS: `std.system.os` gains the `cpu` capability group
  (`HAS_CPU_FEATURES`) with one primitive, `cpu_features`, which linux fills
  from the auxv `AT_HWCAP` and darwin from sysctl. `std.system.cpu` builds
  freestanding and is in the ratchet (#730).

### Changed
- The tag-triggered workflow is `.github/workflows/cd.yml`, the family's name
  for it, and it serializes runs per tag so a duplicate tag push waits and
  then finds the release already published (#812, #814).

## [5.4.0] - 2026-09-17

Rebuild everything that links std, do not just recompile against the new
sources. `buffers.Source` and `buffers.SecretSource` each grew by one word
(`fn_lanes`). Source that builds these records still compiles unchanged, but an
object file built against 5.3.x that stores or passes one uses the old layout,
still links, and misreads the lane count.

### Added
- `buffers.source_lanes`, `buffers.secret_source_lanes` and `buffers.lanes`
  report how many per-lane budgets a source reads at account open, 0 when it
  declares none. `Source` and `SecretSource` gain an `fn_lanes` member, set by
  `buffers.source` and `buffers.secret_source`. A caller with a fixed-size
  budget array should check the count and refuse a source whose count differs:
  opening an account reads exactly that many budgets from the pointer it is
  given, so a shorter array is read past its end and the stray words become
  budgets. A hand-written `Source` or `SecretSource` that leaves `fn_lanes` out
  still compiles and reports 0, and a wrapper should forward the member of the
  source it wraps (#804).

### Changed
- A std module that needs an OS capability the target lacks now refuses a
  freestanding build with exactly one diagnostic naming what it needs, for
  example `std.filesystem needs the files capability
  (std.system.capability.HAS_FILES)`, instead of hundreds of resolution errors.
  Each OS-bound module gates its OS-bound imports on the capability flags it
  uses directly. `std.system.os`, `std.system.panic` and `std.runtime` say they
  need a linux, darwin or windows target, and the per-OS runtime and terminal
  modules name their own target. `std.system.os.secret` no longer repeats
  `std.system.os`'s refusal. `test/freestanding/verify.sh` enforces the single
  diagnostic for every module that does not build (#695).

### Documentation
- The README states what the version number promises. The driver and library
  modules are covered. The seven `std.net.async` backend modules may change
  signatures in a minor release. Calling past a driver is expected, so a
  caller that does should check this file when upgrading (#799, #802).

## [5.3.0] - 2026-09-17

Rebuild everything that links std before running it on 5.3.0. The runtime's
operation records changed layout, and a build made against 5.2.x still links
with no compile error.

Correction to 5.2.0: its "Known divergence" note said Linux and Darwin never
lose bytes when a read is cancelled. That was wrong. Losing the bytes of a
cancelled read was a contract defect on every backend, which Windows hit far
more often. 5.3.0 fixes it everywhere: a cancelled completion now carries the
transfer that finished before the cancellation, and a caller that cancels a
read must consume `bytes` from the cancelled completion. Code that treats
every error completion as empty loses exactly what it lost before.

### Fixed
- A cancelled or timed-out completion dropped the bytes that had already
  landed in, or left, the caller's storage, on every backend (#793). On Linux
  and Darwin a read that finished while its cancel was underway lost its
  bytes: the runtime refused the completion that raced the cancel, and a cancel
  that found a read already finished but not yet published withdrew it. A
  `complete_copy` that raced a cancel lost its copy the same way. Windows hit
  this far more often, since every read or datagram receive whose data arrived
  before its cancel was discarded. The 5.2.0 note that Linux and Darwin never
  lose bytes on cancel was wrong.

### Added
- `io.runtime.complete_cancellation_transfer(runtime, token, bytes, items,
  end_of_stream)` publishes an asynchronous cancellation together with the
  transfer its request finished first. `complete_cancellation` is now the
  zero-transfer form of it (#793).

### Changed
- A cancelled, timed-out or closed completion still has `has_error` set and
  its reason in `error`, and now also reports in `bytes`, `items` and
  `end_of_stream` the transfer that finished before the cancellation took
  effect. A caller that cancels a read must consume `bytes` from the cancelled
  completion, since the stream will not return them again. A cancelled write
  reports the bytes it sent, and a cancelled datagram batch the datagrams it
  filled (#793).
- A `complete`, `complete_batch` or `complete_copy` that loses to a
  cancellation already underway now succeeds, and its transfer rides on the
  cancelled completion. `complete_opened` and `fail` are still refused with
  `CLOSED`, so a source keeps and closes a socket it could not hand over (#793).
- Backend signature change: `cancel` in `net.async.linux`, `net.async.darwin`,
  `net.async.local.unix` and `net.async.iocp.port` takes a third argument,
  `finished: *opt[types.NativeCompletion]`, through which the backend hands
  back an operation that had already finished, so the driver reports its
  transfer with the cancellation. These are backend modules driven by
  `net.async` and `net.async.local`, not the supported entry point. Code that
  uses the drivers needs no change. Code that calls a backend's `cancel`
  directly must pass the new argument, or `nil` to keep the old behavior (#793).

### Deprecated
- `net.async.discarded_reads` and `net.async.local.discarded_reads` always
  return 0 and set `*bytes` to 0, since a cancelled read no longer discards
  anything. They will be removed in 6.0 (#793).

## [5.2.0] - 2026-09-17

Rebuild everything that links std before running it on 5.2.0. The layout of
the Windows `net.async` and `net.async.local` backend records changed, and so
did their `Driver`. A build made against 5.1.x still links and runs without any
compile error, but it reads those records the old way, which is not safe. No
source change is needed. std now declares `mach = "^5.3"`, so it builds with
mach 5.3.0 or later within 5.x.

### Behavior changes
- On Windows, cancelling a `net.async` operation the kernel already holds no
  longer blocks. The cancel returns at once, and the operation completes as
  cancelled once the aborted request reports back. `destroy` refuses with
  `EBUSY` until it does, and `awaiting_cancellations(driver)` shows how many
  are outstanding (#744).
- On Windows, a write that finished before its cancel may have reached the
  peer although it completes as cancelled (#744).

### Known divergence, being changed
On Windows, a read or datagram receive whose data arrived before its cancel
completes as cancelled and its bytes are discarded, although the peer
considers them delivered. Linux and Darwin read only after readiness is
dispatched, so a cancel there never loses bytes. This is not settled
behavior: #793 changes it so that a cancelled completion carries the bytes it
received, planned for 5.3.0. Do not build on the discard. Until then, a caller
that cancels a read it still wants bytes from can lose them on Windows, even
where a higher layer promises to keep what the transport gave it, so use a
deadline and keep reading until the stream drains instead. 5.1.x lost the same
bytes without counting them. `discarded_reads(driver, bytes)` now counts the
reads and the bytes (#744, #793).

### Added
- `net.async.discarded_reads` and `net.async.awaiting_cancellations`, with the
  same pair on `net.async.local`. Both read 0 on Linux and Darwin (#744).
- `net.async.types.STATUS_CANCELLED`, the backend status of an operation whose
  asynchronous cancel has settled (#744).

### Changed
- The Windows `net.async` backends keep a record per socket, found through a
  hash of the socket value, with a ready list for controls and a queue of held
  reads per socket. A flush, a completion, a write and a shutdown cost 0, 2, 2
  and 1 steps at 1k, 10k and 100k live operations, where they cost 2, 7, 1 and
  2 steps per live operation. Both backends share one core
  (`net.async.iocp`), which makes the decisions and does no native I/O, and one
  Windows layer (`net.async.iocp.port`), which holds cancel and dispatch
  (#744).
- `os.io_queue_restore` is no longer used by `net.async`. It stays available
  (#744).
- A Windows `net.async` or `net.async.local` cancel no longer wakes the
  runtime's native waiter and waits for it to leave the native wait. The cancel
  only requests the abort, and the packet settles it through dispatch. Each
  backend declares `CANCEL_NEEDS_NATIVE_CONTROL`, which stays true on Linux and
  Darwin, where cancel ends native access synchronously (#787).
- The layout of the Windows `net.async` and `net.async.local` backend records,
  and so of their `Driver`, changed. Rebuild everything that links std (#744).

## [5.1.0] - 2026-09-17

Rebuild everything that links std before running it on 5.1.0. The layout of
`sync.cancel.Scope` changed: `callback_count` is now an atomic `i64` where it
was a `usize`. The size of the record is unchanged, so code built against 5.0.x
still links and runs without any compile error, but it reads and writes that
field the old way, which is not safe. `os.shared.IoQueue`,
`memory.buffers.Snapshot` and every platform's `IoCompletion` also gained
fields. No source change is needed in code that does not build those records
by hand.

### Behavior changes
Both of these are correct, and both can turn a program that worked on 5.0.x
into one that fails:
- A `net.async` backend's `destroy` panics if a native registration would
  outlive it, where 5.0.x left the registration behind silently. `destroy`
  still releases idle sockets itself, so the panic points to a defect in std's
  registration accounting, not to caller misuse. Report it with the backend
  and platform (#740).
- On Windows, a `net.async` backend's `destroy` refuses with `EBUSY` while the
  kernel still owns one of its operations. Poll until the backend is idle, then
  destroy it again (#740).

### Added
- `io.runtime.NativeEvent.source` (and `source` on every platform's
  `IoCompletion`): the id of the source a native event belongs to, 0 for a
  wake. epoll and kqueue read it from the top 16 bits of the registered
  context (`os.shared.IO_SOURCE_SHIFT`, `io_source_context`,
  `io_context_source`). IOCP reads it from the completion key, which
  `io_queue_attach` now takes (#739).
- `io.runtime.unrouted_events(runtime)` counts native events whose source id
  matched no registered source. A nonzero count is expected when a source is
  released between a batch harvest and its dispatch (#739).
- `memory.buffers.Snapshot.release_failures` counts backing releases the
  allocator or the secret store refused. The pool cannot recover that memory,
  so the count is the only signal it leaked (#779).

### Changed
- `io.runtime` sends each native event straight to the source its id names,
  instead of offering it to every source in turn. Per-event dispatch is one
  offer at 1, 10 and 100 sources, where it was 1, 10 and 100 offers. Wakes still reach
  every source (#739).
- `sync.cancel` locks per scope instead of per tree. attach and unregister
  take only their scope's lock, so threads registering on separate child
  scopes no longer contend. At 8 threads on per-thread children, attach plus
  unregister totals 78M/s, where it was 5.8M/s. Single-threaded use is
  slower: about 6% on attach and unregister, and about 12% on the full
  make_child, attach, unregister and destroy lifecycle, because destroy now
  takes the parent's lock and then the scope's. A scope shared by threads still
  serializes, and the module now documents per-worker roots and per-connection
  child scopes as the intended shape. `Scope.callback_count` is now an atomic
  `i64`, which leaves the size of `Scope` unchanged (#754).
- `io.runtime` recycles source ids, so a runtime has no lifetime limit on
  registrations. The limit was 65,535. A released id waits until every native
  collection that began before its release has ended, so an event harvested
  for the old source can never reach the new one. The wire id stays 16 bits,
  so at most 65,535 sources can be registered at once. The two invariants this
  rests on are enforced and tested: a source with a live operation cannot be
  released, and a backend's `destroy` removes every native registration and
  waits for the kernel (see Behavior changes) (#740).
- Native wakes are coalesced. `os.shared.IoQueue` gains `wake_pending`, so only
  the first wake request since the last poll posts a native wake (an eventfd
  write, a `NOTE_TRIGGER` kevent or an IOCP packet), and later requests post
  nothing until a poll takes it. The poll clears the flag after draining the
  wake and before the caller looks for work, so no request is lost. N
  operations completed between two waits now post 1 wake at 1k, 10k and 100k,
  where they posted N. `IoQueue.wakes_posted` counts posted wakes (#753).
- `net.resolve` keeps runtime-owned lookups waiting to publish on an intrusive
  list, finds an operation from its runtime token through a hash of the token
  index, remembers each queued completion's ring position, and claims slots
  from a free list. Runtime dispatch, cancel and release no longer scan every
  resolver slot. Each costs one step at 1k, 10k and 100k slots, where each
  cost R steps before. `Resolver` gains a `steps` counter used by the scaling
  test (#742).
- `net.async.local` claims stream and listener entries from free lists instead
  of scanning up to the high-water mark on every accept, connect and bind. A
  claim after churn costs one step at 1k, 10k and 100k streams, where it cost n
  steps before (#743).

### Fixed
- A registration that loses a race with runtime close no longer leaves a
  source slot stuck, which made `destroy` report busy forever. This defect is
  separate from id recycling, and was found while doing it.
- The `memory.buffers` `source_*` and `secret_source_*` wrappers refuse a nil
  source or a nil member as misuse, instead of calling through nil. Found in
  the #775 sweep (#778).
- `memory.buffers` no longer ignores a refused backing release. Plain and
  secret releases, and the cleanup after a failed secret borrow, count the
  failure in `release_failures`. Found in the #775 sweep (#779).
- On Windows, canceling a stream operation after its socket's close no longer
  panics the runtime with "source cancellation lost operation ownership". The
  close had already asked the kernel to abort the operation, and the cancel
  refused it with EBADF. It now waits for the aborted packet, as it does for an
  operation it aborts itself. The local-socket backend already did (#786).

## [5.0.1] - 2026-09-17

Requires mach 5.2.0 or later. Tested with mach 5.2.1, the family CI seed.

### Fixed
- `memory.buffers` no longer crashes when a fresh chunk is acquired after
  released chunks were retained. Retained chunks keep their slots, but the slot
  table's demand left them out, so the table could be full with no room for the
  new chunk, and the missing slot was written through nil. The demand now counts
  held, retained and reserved slots. A pool that still finds no slot refuses
  with `Reason.memory` and returns the backing it just allocated (#775).

## [5.0.0] - 2026-09-17

Requires mach 5.2.0 or later. Tested with mach 5.2.1, the family CI seed.
MIGRATION.md covers the breaking changes.

### Added
- `time.Instant`, a monotonic instant that is distinct from the wall-clock
  `time.Time` and never converts to or from it. Read it with `time.instant()`,
  which needs the clock capability. The arithmetic is `instant_add`,
  `instant_sub`, `instant_before`, `instant_after` and `instant_equal`, and it
  builds freestanding. `time.elapsed(start)` and `time.remaining(deadline)`
  measure against the monotonic clock (#752).

### Changed
- **Breaking:** every deadline is an `Instant`.
  - `cancel.make_root(scope, deadline: opt[Instant])` and
    `cancel.make_child(scope, parent, deadline: opt[Instant])` replace the
    `has_deadline` flag and its placeholder `Time`.
  - `cancel.expire` takes the current `Instant`, and `cancel.Deadline.at` is an
    `Instant`.
  - These now take an `Instant` deadline: `io.runtime.submit_timer`,
    `io.runtime.submit_timer_scoped`, `sync.condition.wait_until`,
    `sync.channel.send_until`, `sync.channel.receive_until`,
    `sync.worker_pool.submit_until` and `net.resolve.wait_until`.
  - A wall-clock `Time` passed as a deadline no longer compiles
    (`test/deadline`). MIGRATION.md has the before and after (#752).
- **Breaking:** `time.Time` is wall-clock only. `time.now`, `time.since` and
  `time.until` read the calendar clock, which can jump (#752).
- `io.runtime` keeps one refcounted deadline entry per (scope, deadline), not
  one per operation. N operations under one scope hold a single heap entry, and
  submission and completion cost stays flat from 1k to 100k operations. Expiry
  still ends every operation still registered in the scope (#741).
- The license copyright is held by Briar Systems LLC. The MIT terms are unchanged (#765).
- **Breaking:** `std.memory.buffers.Source` gained `fn_open_account`,
  `fn_close_account`, `fn_data`, `fn_retain`, `fn_settle`, `fn_in_flight` and
  `fn_ready`, so a consumer can drive a whole buffer lifecycle through the
  interface alone. `source(pool)` fills every member, and new `source_*` free
  functions call through a `*Source` without touching the function pointers (#767).
- **Breaking:** secret chunks moved from `buffers.Source` to a new
  `buffers.SecretSource`. `Source` no longer has `fn_secret`, and
  `source_secret` is gone. A plain `Source` holds nothing welded, so a record
  holding a `Source` or a `*Source` passes through `ptr` (io.runtime
  completions, thread args, cancel callbacks). `SecretSource` has open and
  close account, acquire, release and `fn_view`, and only its holder is welded.
  `secret_source(pool)` builds one, and the `secret_source_*` functions call
  through it. A `Source` refuses a secret request as misuse, and a
  `SecretSource` refuses a plain one (#771).

### Removed
- **Breaking:** `time.monotonic`. Use `time.instant` (#752).

## [4.2.0] - 2026-09-17

Requires mach 5.2.0 or later. Tested with mach 5.2.1, the family CI seed.

### Added
- `std.memory.buffers`: one shared on-demand buffer source (`Source`) and std's
  implementation (`Pool`).
  - Classes are caller-declared, and a request larger than every class takes an
    oversize path that is budgeted and returned to the backing at once.
  - Budgets are in bytes, per account lane plus a global budget. An account may
    reserve bytes, and its slot metadata is reserved at open.
  - A refusal is typed (budget, exhausted, memory, misuse). Exhausted and
    memory refusals register the account for a FIFO wake-up, drained with
    `ready` or reported through an optional `notify`.
  - `acquire_n` is all-or-nothing.
  - Secret classes hold welded `std.memory.secret` storage that is wiped in full
    on release. They need the pages capability.
  - `retain`, `settle` and `in_flight` track in-flight users.
  - Chunks are address-stable.
  - Use is serialized, enforced by an entrant check rather than a thread check.
  - `snapshot` reports counters, including `backing_allocations` per class and
    in total, so `high_water` can be sized for a steady state that never touches
    the backing. `arena_bytes` sizes an `allocator.fixed` arena.
  - Acquire, release and wake cost stays flat from 1k to 100k chunks. The module
    builds freestanding (#760).
- `std.memory.secret.borrow_data` returns the welded storage of a live borrow
  (#760).
- `net.async.submit_readable` and `net.async.local.submit_readable` wait until a
  stream is readable, at orderly end of stream, or failed, without holding a
  buffer, so an idle connection needs no read buffer. The completion has the new
  kind `io.runtime.READABLE` and zero bytes, with `end_of_stream` set at EOF.
  Nothing is read, and the wait queues in order with reads on the same stream.
  Linux and darwin settle readiness with a non-consuming peek, and windows posts
  a zero-byte overlapped receive and settles it with the queued byte count
  (#759).

## [4.1.0] - 2026-09-17

Requires mach 5.2.0 or later. Tested with mach 5.2.1, the family CI seed.

### Added
- `std.process.limits`: read and set the open-file limit. `open_files()` returns
  a `FileLimit` with the soft limit in force, the hard limit, and the highest
  soft limit this process may set (`ceiling`); `set_open_files(limit)` sets the
  soft and hard limits; `raise_open_files()` raises the soft limit to the
  ceiling. A soft limit above the hard one is `INVALID`, raising the hard limit
  without privilege is `PERMISSION`, and windows, which has no such limit,
  reports `UNSUPPORTED`. The OS contract's process group gains
  `open_file_limit` and `set_open_file_limit` (#746).


- `std.system.os.thread_affinity(words, capacity, out_count)` and
  `set_thread_affinity(words, count)` read and pin the calling thread's CPU
  affinity, in the threads capability group. The mask is caller-sized words with
  no fixed CPU limit, and a short buffer reports `RANGE` with the words needed.
  windows numbers CPUs across processor groups and refuses a set spanning groups
  as `UNSUPPORTED`; darwin has no hard affinity and returns `UNSUPPORTED`.
  `std.sync.thread` adds `CpuSet` over caller words (`cpu_set`, `cpu_set_add`,
  `cpu_set_contains`, `cpu_set_size`, `cpu_set_nth`, `cpu_set_clear`),
  `current_affinity`, `affinity_words`, `set_current_affinity`,
  `pin_current_to` and `allowed_cpus`, which lists the CPUs the thread may run on
  in ascending order so worker i can pin to the i-th (#755).
- Listeners and datagram sockets take options applied before bind, so a
  multi-core server can bind one `SO_REUSEPORT` socket per thread:
  `net.socket.BindOptions { reuse_address, reuse_port }` and
  `net.socket.bind_options()`; `net.tcp.ListenOptions { bind, backlog }`,
  `net.tcp.listen_options(backlog)`, `net.tcp.listen_with` and
  `net.tcp.listen_with_options`; `net.udp.bind_with` and
  `net.udp.bind_with_options`; `net.async.listen_with` and
  `net.async.bind_datagram_with`. The defaults match `listen` and `bind`
  exactly. `reuse_port` where the target has no `SO_REUSEPORT` (windows) is
  refused as `UNSUPPORTED` before any socket is created (#738).

### Changed
- The README is trimmed to what std is, how to add it, supported compilers and
  targets, and links. The versioning policy moved to CONTRIBUTING.md, and the
  API contract sections moved into their modules' doc comments (#756).
- `chrono.time` and `sync.cancel` document that deadlines are monotonic and must
  be built from `time.monotonic()`. `time.now`, `since` and `until` are documented
  as wall-clock only, and `make_root`/`make_child` warn that a wall-clock deadline
  never fires. This is documentation only, with no behaviour change (#750).
- Releases run through the family's shared release workflow (briar-systems/.github
  `mach-release.yml`): it verifies the tag, version and changelog section, runs
  the full CI, then publishes. The release-archive check that no test-only fault
  module ships now runs in CI on every x86_64-linux run (#735).

### Fixed
- On linux, darwin and local unix sockets, `net.async` keeps a socket registered
  from its first operation until it is closed through the driver. It used to
  unregister and forget the socket whenever its queue emptied, so every blocked
  operation paid an address lookup, a registration and an unregistration. Now
  only the first operation looks the socket up and registers it, and every
  later one rearms the existing registration. A datagram socket is configured
  once instead of on every receive. An idle socket costs one resource record
  until it is closed through the driver, and destroying a driver releases any
  idle ones (#737).
- The backends' socket map deletes by shifting the probe run back instead of
  leaving tombstones, so lookups no longer grow longer as a server opens and
  closes sockets. After heavy churn a miss used to scan the whole map, for
  example 262,145 probes at 100,000 sockets. It now stops at the first empty
  slot (#737).
- On linux, when a rearm finds that a socket's registration has vanished, the
  socket was closed outside the driver. The pending operation completes as
  closed, and the socket now behind that value is registered only when it is
  submitted with its own handle (#737).

## [4.0.1] - 2026-09-16

Requires mach 5.2.0 or later. Tested with mach 5.2.1, the family CI seed.

### Fixed
- On linux and darwin, a `net.async` datagram send batch with a packet whose
  `length` exceeds its `capacity`, whose buffer is missing, or whose peer family
  is unsupported is refused as a whole before any native call, as on windows:
  the send completes with an `INVALID` (or `UNSUPPORTED`) error and nothing
  from the batch is sent. They used to send the packets up to the bad one
  (#720).

## [4.0.0] - 2026-09-16

The OS layering from #697 is complete: `std.system.os` is a small contract of primitives, error translation lives in the OS layer, logic built on top of it moved out, and descriptors cross it as pointer-width handles. Every breaking change and its replacement is in MIGRATION.md. Requires mach 5.2.0 or later. Tested with mach 5.2.1, the family CI seed.

### Added
- `std.system.os.error(code, operation)` builds the `io.error.Error` for a
  native code a primitive returned, and `std.system.os.error_kind(code)` is the
  portable reading of such a code. A caller that checks a raw primitive return
  compares `os.error_kind(n)` with a kind, never the code with an errno.
  `std.system.os.error_message(code)` gives the native text (#688).
- `io.error.kind_name(kind)` names a kind, for an error with no native code
  behind it (#688).
- `ELOOP` on linux and windows, where windows maps
  `ERROR_CANT_RESOLVE_FILENAME` to it (#688).
- `std.filesystem.removal.Error` has a `kind`. `removal.from_native(code)`
  builds one for a native failure and `removal.contained()` for a component or
  depth removal refuses (#693).
- `std.process.exec.Failure` has a `kind`, the portable classification of the
  failure (#693).
- `std.memory.secret`: secret-welded storage built on the os contract's secret
  primitives. `allocate`, `deallocate`, `allocate_typed`, `deallocate_typed`,
  `random_fill`, `Borrow` and `borrow_open`, `borrow_close`, `borrow_size`,
  `borrow_wipe`, `borrow_fill`, `borrow_drain`, `borrow_copy`,
  `borrow_read_at` and `borrow_write_at`. Fallible calls return
  `err[io.error.Error]` (the positioned transfers return
  `res[usize, io.error.Error]`) instead of a negative errno (#692).
- The os contract's secret primitives, each one native call that keeps the
  welded pointer shape: `std.system.os.allocate_secret`, `release_secret`,
  `allocate_secret_typed`, `release_secret_typed`, `random_fill_secret`
  (at most `RANDOM_FILL_SECRET_MAX` bytes per call), `read_at_secret` and
  `write_at_secret`. They do not wipe or retry (#692).
- `std.net.ip.sockaddr_family(sa)` reads the family a sockaddr buffer carries
  (#692).
- `std.process.exec.stopped`, `stop_signal` and `continued` read stop and
  continuation observations (#692).
- `std.filesystem.native` holds `stat_mode`, `unlink_force` and `temp_dir`
  (#692).
- `std.process.exec.spawn_shell(command, cwd, envp)` starts a command through
  the host interpreter without waiting. `run_shell` is built on it. The
  interpreter choice is a per-OS table in `std.process.exec`: `/bin/sh -c`
  on posix, and on windows `%ComSpec%` (falling back to the System32
  `cmd.exe`) with the verbatim `"<shell>" /s /c "<command>"` line (#692).
- `std.system.os.windows.spawn_command_line(application, command_line, envp,
  cwd)` spawns from a verbatim native command line. It is a per-OS escape
  hatch outside the contract: the contract's argv spawns encode arguments with
  the CRT convention, which cmd.exe does not parse (#692).
- `std.system.os.INVALID_HANDLE`, the handle no resource has, and
  `os.stdin()`, `os.stdout()`, `os.stderr()` and `os.working_dir()`, the
  process's standard handles and the directory handle that resolves a path
  against the working directory. They are functions because a future
  implementation may only learn them at run time (#694).
- `std.system.os.exit(status: u32)` ends the process, and
  `std.system.os.panic_sink(msg, len)` writes to the error stream and ends the
  process. The per-OS panic arms in `std.system.panic` are these sinks (#694).

- `std.io.handle.socket(value)` wraps a native socket the process has just
  opened or accepted, stamping the handle with a process-wide opening. Every
  std socket constructor uses it (#716).
- `std.net.async.stream(completion)` turns a successful accept or connect
  completion into the stream the driver knows, opening included (#716).
- `io.runtime.Completion.opening` and `io.runtime.complete_opened`: a completion
  that hands over a socket carries its opening (#716).
- `std.system.os.linux.io_queue_rearm` and `std.system.os.darwin.io_queue_rearm`
  re-arm a registration the caller made, and `duplicate_to(from, to)` in the
  same modules replaces a descriptor number in one step (#716).

### Changed
- **Breaking.** `memory.table.make(table, a, element_size, initial)` takes the
  `allocator.Allocator` every chunk is taken from and returned to, and
  `memory.table.destroy` returns `err[allocator.Error]` instead of an `i64`. A
  refused release is reported as `release` with the backend's native code, and
  the table is still emptied. Chunks are requested at `memory.table.ELEMENT_ALIGN`
  (16), the largest alignment an element type may need. memory.table no longer
  depends on the OS layer and now builds freestanding (#689).
- **Breaking.** `memory.table.Table` has an `allocator` field holding a copy of
  the allocator passed to `make`, so the allocator's context must outlive the
  table (#689).
- `io.runtime.Runtime`, `net.async.Driver`, `net.async.local.Driver` and every
  `net.async` backend hold the allocator their tables use in an `allocator`
  field, which `make` sets to a page allocator (#689).
- The freestanding ratchet includes `std.memory.table` (#689).
- **Breaking.** Native codes classify with the full kind set. A code that used
  to be `OTHER` now gets its own kind: `EIO` is `IO`, `ENOENT` is `NOT_FOUND`,
  `EEXIST` is `EXISTS`, `ENOTDIR` is `NOT_DIRECTORY`, `EISDIR` is
  `IS_DIRECTORY`, `ENOTEMPTY` is `NOT_EMPTY`, `ENAMETOOLONG` is
  `NAME_TOO_LONG`, `EBUSY` is `BUSY`, `ERANGE` is `RANGE`, `ECHILD` is
  `NO_CHILD` and `ELOOP` is `LOOP`. On windows every unmapped native error was
  already `EIO`, so it now reads as `IO` (#688).
- **Breaking.** `std.system.os.message` takes an `io.error.Error`, not a code.
  It gives the native text when a native code is behind the error and the
  kind's name otherwise. The code form is `std.system.os.error_message` (#688).
- **Breaking.** An error std raises itself, with no native call behind it,
  now has `code` 0 and states its kind. Before, it borrowed an errno such as
  `EBADF` for a closed handle or `EINVAL` for invalid use, so a caller that
  compared `code` with those errnos must compare `kind` instead (#688).
- **Breaking.** `std.terminal.control_failure` and `read_failure` are defined
  in `std.terminal`. `std.terminal.error` holds only the outcome tags and
  `code` (#688).
- **Breaking.** Modules outside the OS layer compare kinds, never errno.
  A refusal std makes on its own carries a kind and code 0, a native failure
  keeps its code, and a raw primitive return is read with `os.error_kind`
  (#693). This changes what several public results hold:
  - `std.filesystem.removal.Error.code` is 0 for a refusal, and an entry name
    a native listing returns that is not a single component is a containment
    refusal, not `EIO`.
  - `std.filesystem.transaction.ownership` functions return
    `err[removal.Error]` instead of an `i64` code.
  - `std.filesystem.transaction` maps an ownership refusal to its own kinds:
    invalid use is `INVALID`, a held root lock is `LOCK_HELD`, an unsupported
    backend is `UNSUPPORTED`, and a claim that already exists or a claims
    entry that is not a directory is `CONFLICT`. A native `EINVAL` elsewhere
    in a publication is `IO` with its code.
  - `std.process.exec.Failure.code` is 0 when the refusal is the module's own,
    such as waiting on a child that was never spawned.
  - `std.io.file`, `std.io.file.adapter`, `std.filesystem`, `std.process.events`
    and `std.net.local` report their own refusals with `io.error.make`.
  - `std.net.local.endpoint.to_sockaddr` and `from_sockaddr` return
    `err[io_error.Kind]` instead of an `i64` code.
  - `std.net.resolve` completions that fail carry the resolver's kind directly
    (`NO_NAME` is `NOT_FOUND`, `TEMPORARY` is `WOULD_BLOCK`) and keep the
    resolver's native code when there is one.
  - `std.process.events` reports a failed windows console handler install or
    restore with its native error instead of `EINVAL`.
- **Breaking.** `std.system.os.getenv` reports an unset variable as a native
  code that `os.error_kind` reads as `NOT_FOUND` (`ENOENT`), not the `-1`
  sentinel, which shared the native code space with `EPERM` (#692).
- **Breaking.** The sockaddr layout is written once in `std.net.ip`.
  `to_sockaddr` and `from_sockaddr` no longer go through the OS layer (#692).
- **Breaking.** Every descriptor that crosses the `std.system.os` contract is
  a pointer-width handle (`usize`), not an `i32` (#694). A primitive that makes
  a handle writes it through an out parameter and returns only a status, so a
  handle value can never be read as a negative native code:
  - `read`, `write`, `close`, `sync_fd`, `stat`, `set_mode`, `file_identity`,
    `publication_capabilities`, `seek`, `lock_fd`, `map_file`,
    `directory_init`, `read_at_secret` and `write_at_secret` take
    `handle: usize`.
  - `set_mode_at`, `identity_at`, `stat_path`, `unlink`, `make_dir`, `access`
    and `rename` take `dir: usize` directory handles.
  - `open(dir, path, flags, mode, out: *usize) i64` returns 0 and writes the
    handle, where it used to return the descriptor.
  - `retain_identity_at(dir, path, access, out, handle: *usize) i64` does the
    same.
  - `pipe(read_end: *usize, write_end: *usize) i64` replaces `pipe(fds: *i32)`.
  - `spawn_redirected` and `spawn_redirected_in` take `usize` standard
    handles, and `INVALID_HANDLE` keeps the parent's, where `-1` did.
  - A missing handle is `INVALID_HANDLE`, never a negative value: a `usize`
    compared with `< 0` is always false.

  Worked example:

  ```mach
  # before
  val fd: i64 = os.open(os.AT_FDCWD, path, os.O_RDONLY, 0);
  if (fd < 0) { ret fail(fd); }
  val n: i64 = os.read(fd::i32, buf, len);
  os.close(fd::i32);

  # after
  var fd:     usize = os.INVALID_HANDLE;
  val opened: i64   = os.open(os.working_dir(), path, os.O_RDONLY, 0, ?fd);
  if (opened < 0) { ret fail(opened); }
  val n: i64 = os.read(fd, buf, len);
  os.close(fd);
  ```

  A pipe: `var r: usize; var w: usize; os.pipe(?r, ?w);` replaces
  `var fds: [2]i32; os.pipe(?fds[0]);`. Code that needs a raw native
  descriptor, for example to pass it through `SCM_RIGHTS`, uses the per-OS
  module (`std.system.os.linux` and friends), which keeps its native `i32`
  shape.
- **Breaking.** The descriptors std's own APIs hold or accept are handles too
  (#694):
  - `std.filesystem.transaction.root_fd` and `root_home_fd` return `usize`,
    and `INVALID_HANDLE` for an invalid root.
  - `std.filesystem.transaction.ownership`: `control_fd`, `root_init`,
    `root_init_with_home` and `root_set_home` use `usize`, and so do the `Root`,
    `Lock` and `Borrow` descriptor fields.
  - `std.filesystem.removal.tree` and `private_tree` take a `usize` directory
    handle.
  - `std.filesystem.native.unlink_force` takes `dir: usize`.
  - `std.process.exec.spawn_redirected`, `spawn_redirected_grouped`,
    `spawn_redirected_in` and `spawn_redirected_in_grouped` take `usize`
    handles, and `os.INVALID_HANDLE` inherits the parent's stream.
  - `std.memory.secret.borrow_read_at` and `borrow_write_at` take
    `file: usize`.
  - `std.net.resolve.lines.Reader.fd` is a `usize`.

- **Breaking.** A socket a `net.async` driver has seen is closed through the
  driver (`submit_stream_close`, `submit_datagram_close`). `io.handle.SocketHandle`
  gains an `opening`, and the linux, darwin and windows backends key their state
  by native value and opening together. A socket closed outside its driver is
  detected on the next submission through either handle:
  - its pending work completes `CLOSED` with code 0
  - a submission through the old handle is refused the same way
  - the socket that now holds the native value keeps its own state and
    registration

  Before, the backends keyed state by the native value alone, so a reused value
  inherited the old socket's pending operations, and a later cancel could
  unregister the new owner (#716).
- **Breaking.** `std.system.os.linux.io_queue_watch` only registers: a
  descriptor that is already registered is refused with `EEXIST` instead of
  being taken over, and a caller re-arms its own registration with
  `io_queue_rearm`. A backend resource unregisters only a registration it made
  (#716).
- **Migration.** Close a socket a driver knows through that driver. hedge's
  `listener.close_connection` (`tcp.stream_close` on a driver-tracked stream) is
  the known case. Build accepted and connected streams with
  `net.async.stream(completion)`, and wrap any other native socket once with
  `io.handle.socket` and pass that handle around: two handles wrapped from one
  live socket look like two sockets, and the driver treats the older one as
  closed (#716).

### Removed
- **Breaking.** `io.error.from_code` and `io.error.message`. Use
  `std.system.os.error` and `std.system.os.message`, or `io.error.make` for an
  error with no native code. `std.io.error` no longer depends on the OS layer
  and builds freestanding, and so does `std.terminal.error` (#688).
- **Breaking.** The 38 `E*` constants on `std.system.os` (`EPERM` through
  `ECANCELED`). Compare `std.system.os.error_kind(code)` with an `io.error`
  kind. The per-OS modules (`std.system.os.linux`, `.darwin`, `.windows`) keep
  their constants for code that is already OS-specific. `std.io.writer` no
  longer depends on the OS layer and builds freestanding (#693).
- **Breaking.** Logic built on the os primitives leaves `std.system.os`, with
  no forwarder (#692):

  | removed | use instead |
  | --- | --- |
  | `os.secret_allocate` | `std.memory.secret.allocate` |
  | `os.secret_deallocate` | `std.memory.secret.deallocate` |
  | `os.secret_allocate_typed` | `std.memory.secret.allocate_typed` |
  | `os.secret_deallocate_typed` | `std.memory.secret.deallocate_typed` |
  | `os.secret_random_fill` | `std.memory.secret.random_fill` |
  | `os.SecretBorrow` | `std.memory.secret.Borrow` |
  | `os.secret_borrow_*` | `std.memory.secret.borrow_*` |
  | `os.sock_addr_init`, `sock_addr6_init` | `std.net.ip.to_sockaddr` |
  | `os.sock_addr_read`, `sock_addr6_read` | `std.net.ip.from_sockaddr` |
  | `os.sock_addr_family` | `std.net.ip.sockaddr_family` |
  | `os.has_exited` | `std.process.exec.exited` |
  | `os.exit_code` | `std.process.exec.code` |
  | `os.was_signaled` | `std.process.exec.signaled` |
  | `os.term_signal` | `std.process.exec.signal` |
  | `os.was_stopped` | `std.process.exec.stopped` |
  | `os.stop_signal` | `std.process.exec.stop_signal` |
  | `os.was_continued` | `std.process.exec.continued` |
  | `os.stat_mode` | `std.filesystem.native.stat_mode` |
  | `os.unlink_force` | `std.filesystem.native.unlink_force` |
  | `os.temp_dir` | `std.filesystem.native.temp_dir` |
  | `os.NOT_FOUND` | `os.error_kind(n) == io.error.NOT_FOUND` |
  | `os.spawn_shell(command, envp, cwd) i64` | `std.process.exec.spawn_shell(command, cwd, envp) res[Child, Error]` |
  | `os.separator` | `std.types.path.separator()` |

  The sockaddr and status helpers, and `spawn_shell`, are also gone from the
  per-OS modules.

  What stays in the contract, on purpose: `ProcessStatus` with its
  `PROCESS_*` kind and stage values, since the native wait and spawn
  primitives produce them. `getenv` reports an unset variable as `ENOENT`
  rather than moving a sentinel to its caller. `stat_mode`, `unlink_force`
  and `temp_dir` sit in the leaf module `std.filesystem.native` because
  `std.filesystem`, its removal and transaction modules, and `std.net.local`
  all use them.
- **Breaking.** `std.system.os.STDIN_FD`, `STDOUT_FD`, `STDERR_FD` and
  `AT_FDCWD`. Use `os.stdin()`, `os.stdout()`, `os.stderr()` and
  `os.working_dir()`. The per-OS modules keep the native constants (#694).
- **Breaking.** `std.system.os.terminate`. Use `os.exit(status: u32)` (#694).

## [3.3.0] - 2026-09-16

Requires mach 5.2.0 or later: the capability gates need the compiler fix in briar-systems/mach#3469. Tested with mach 5.2.1, the family CI seed.

### Added
- `net.async.submit_listener_close(driver, scope, listener, context)` closes a
  TCP listener the driver knows about, so the backend unregisters it. Every
  accept still pending on it completes cancelled, and the listener's handle is
  invalidated. A listener that has had an accept submitted is closed this way,
  not with `tcp.listener_close`, the same as streams and datagram sockets
  close through `submit_stream_close` and `submit_datagram_close` (#724).
- `std.system.capability`: comptime flags for the OS capability groups a
  target provides, `HOSTED`, `HAS_PAGES`, `HAS_CLOCK`, `HAS_ENTROPY`,
  `HAS_THREADS`, `HAS_FILES`, `HAS_IO_QUEUE`, `HAS_SOCKETS` and `HAS_PROCESS`.
  A module gates on them with `$if`, which discards an OS-bound branch before
  resolution. The module imports nothing OS-bound and builds freestanding. Every
  flag is set on linux, darwin and windows, and none is set on any other target
  (#685).

### Changed
- Core modules keep their test-only code, and the test-only imports of
  `std.allocator.page`, `std.allocator.testing` and `std.system.os`, behind
  `std.system.capability.HOSTED`, so importing them no longer pulls in the OS
  layer. `io.error.from_code` and `io.error.message`, and
  `std.terminal.error`'s `control_failure` and `read_failure`, exist only where
  the OS layer does. Nothing changes on linux, darwin or windows. 57 modules
  now build for a freestanding target, up from 37: the collections, compress,
  `data.json`, `data.toml`, `derive`, `encoding.binary`, `format`, `io.error`,
  `io.reader`, `io.writer`, `terminal.error`, `types.semver` and
  `allocator.arena` (#686).
- `std.chrono.time`'s `Time` and its arithmetic no longer need the OS
  layer. `now`, `monotonic`, `since` and `until` exist only where the clock
  group does (`std.system.capability.HAS_CLOCK`). `std.types.path.separator`
  is a target constant rather than a read of `std.system.os`. In
  `std.log.record`, `system_clock` also requires the clock group, a record with
  a caller-supplied timestamp or clock works on every target, and an error
  field includes its native message only where the OS layer can translate the
  code. Nothing changes on linux, darwin or windows. `chrono.time`,
  `chrono.date`, `chrono.format`, `types.path` and `log.record` now build
  freestanding, 62 modules in all (#690).
- `OS-CONTRACT.md` documents the `std.system.os` contract: its
  capability groups, the members of each group as of 3.x, and the assumptions
  a user-supplied implementation can rely on. `std.system.capability.conformance`
  names every member of every group a target claims, so a missing member fails
  the build (#691).

### Fixed
- A spawned child whose redirected stream is the descriptor it already is, such
  as `stdout_fd = 1` or `stderr_fd = 2`, now runs. On linux aarch64 and riscv64
  the redirect used `dup3`, which refuses a descriptor onto itself, so the child
  exited 126 before exec. On every linux arch and on darwin, such a stream now
  also survives exec when it was close-on-exec: the redirect clears the flag
  instead of duplicating, where `dup2` onto itself used to leave it set. Windows
  hands handles to the child without duplicating them and was not affected
  (#722).

## [3.2.1] - 2026-09-16

Tested with mach 5.2.1, the family CI seed.

### Fixed
- A `net.resolve` resolver on an `io.runtime` no longer claims native events
  that belong to other sources. Its dispatch returned "claimed" whenever it
  published a result, and the runtime stops offering an event at the first
  claim, so a resolver registered before a `net.async` driver could swallow a
  socket's oneshot readiness. The socket was then never re-armed and its
  pending operation never completed. The resolver owns no native context and
  now never claims one, and `io.runtime.DispatchFun` documents the rule
  (#715).
- On windows, a pending `net.async` datagram receive batch completes as soon as
  a datagram is available and carries every datagram already queued, up to its
  count, as on linux and darwin. It used to wait until the whole batch had
  arrived, so a server that kept `receive_batch(16)` pending waited for sixteen
  datagrams under light traffic. After the first datagram the windows backend
  now takes only datagrams that are already queued, with a synchronous
  receive, and never posts a receive that could wait. The batch contract is
  documented on `submit_receive_batch` (#718).
- The `net.async` packet record documents `capacity` and `length`. A send
  refuses a length above the packet's capacity, which the windows backend
  already enforced (#711).
- `net.async` has regression coverage for a pending datagram receive under
  load: a flood past the receive buffer with one thread and with a submitting
  thread, and scoped batch-of-one sends with cancelled child scopes and table
  growth. The #711 stall report traced to the caller, not std, so no library
  behaviour changed for it (#711).

## [3.2.0] - 2026-09-16

### Added
- CI holds std's freestanding build to a checked-in list. `test/freestanding/verify.sh`
  builds every module for `freestanding-x86_64` and fails when a listed module
  stops building, when a module that builds is not listed, or when the list
  names a module that does not exist. The list starts at the 36 modules that
  build today (#684).
- `io.error.make(kind, operation)` builds an error std raised itself, with no
  native code behind it: `code` and `cleanup_code` are 0. A caller that needs a
  synthetic error states its kind here instead of borrowing an errno (#687).
- `io.error.Kind` gains `NOT_FOUND`, `EXISTS`, `NOT_DIRECTORY`,
  `IS_DIRECTORY`, `NOT_EMPTY`, `NAME_TOO_LONG`, `BUSY`, `IO`, `RANGE`,
  `NO_CHILD` and `LOOP`, numbered 15 to 25 after `OTHER`. Existing values keep
  their numbers. `from_code` does not produce the new kinds yet, so every code
  classifies exactly as before (#687).

### Changed
- CI follows the family contract in briar-systems/.github (briar-systems/mach#3447).
  One `ci.yml` calls the shared library pipeline and ends in a `gate` job. linux
  x86_64, windows x86_64 and darwin aarch64 run on every pull request into dev.
  arm64 linux, darwin x86_64, riscv64 under qemu and the cross-backend build run
  on pull requests into main, on a dispatch that names them, and on every
  release. Nothing runs on push. Each host's verifiers run from
  `.github/ci/verify.sh`, `mach fmt --check` now runs, and the compiler is the
  family's pinned mach release, 5.1.0 where CI used 5.0.0 (#699).
- `mach.toml` declares `windows-x86_64`, so std's own manifest builds its
  windows artifact. This needs mach 5.1.0 or later for the debug profile,
  which earlier releases refuse on windows (#699).
- The backend artifact checks call every libSystem import they name. mach 5.1.0
  binds only the imports a program can reach, so the darwin checks no longer
  saw `_fstat`, `_getentropy` and the process imports in a probe that never
  called them (#699).
- **Behaviour change.** A fixed-capacity sink in `std.format`, `std.derive`
  and `std.data.json` reports running out of room as
  `io.error.make(RESOURCE_EXHAUSTED, OP_WRITE)`. The kind is unchanged, but
  `code` is now 0 instead of the target's `ENOSPC` (#687).
- The allocator interface documents backend release failures as a negative
  backend native code rather than an errno (#687).

### Fixed
- **Security.** On Windows, an owner-only mode (no group or other bits, such as
  0600 or 0700) is now enforced. Files and directories created with such a
  mode, through `open`, `make_dir` and everything built on them
  (`filesystem.create`, `write_bytes`, `create_dir`, `replace_bytes_atomic`,
  transactions), get a protected DACL with one ACE granting only the current
  user, who is also made the owner. Before this, the mode was ignored and the
  object inherited its parent's default DACL, so other principals could read a
  0600 private key. A directory's ACE is inherited by what is later created in
  it, since Windows lets any principal traverse past a directory's own DACL by
  default (#703).
- **Security.** On Windows, `set_mode` and `set_mode_at` apply the same
  owner-only mapping instead of always returning `ENOTSUP`. Any other mode,
  including group or other bits and setuid, setgid or sticky bits, has no
  faithful Windows form, so it still returns `ENOTSUP` (kind `UNSUPPORTED`) and
  leaves the object unchanged. `set_mode_at` refuses a reparse point rather than
  following it (#703).
- On Windows, `stat` and `stat_path` report the mode an owner-only protected
  DACL enforces (for example `0600` or `0700`) instead of always reporting
  `0644` for files and `0755` for directories. Any other DACL still reports
  those defaults (#703).
- std now links `advapi32.dll` on Windows (#703).
- Transactional directory preparation widens an owner-denying directory to
  owner access while its children are built and restores the requested mode
  afterwards, on Windows as on other platforms. `filesystem.removal` likewise
  widens a private directory it has to descend into. Both steps used to be
  skipped on Windows, which would now leave a 0000 directory unbuildable (#703).

## [3.1.0] - 2026-09-16

### Added
- `std.simd.matmul`: exact widening integer dot products and matrix
  multiplication. `dot_i8`, `dot_u8`, `dot_i16`, `dot_u16` and `matmul_i8`,
  `matmul_u8`, `matmul_i16`, `matmul_u16` widen both operands to the
  accumulator's lanes before they multiply (i8 to i32x4, u8 to u32x4, i16 to
  i64x2, u16 to u64x2), since mach has no widening vector operator. A result is
  exact up to the `TERMS_*` bound for its element type, and a longer sum returns
  `Error.terms` instead of wrapping. Matrices are dense and row-major. i32 and
  u32 elements are not offered because no wider lane exists to accumulate them
  exactly (#390).
- `std.simd.reduce`: `dot_i32x4` and `dot_u32x4` (wrapping), and
  `hsum_i64x2` and `hsum_u64x2` (#390).
- `io.runtime.notify(runtime)`: wakes a blocked `wait` so it collects every
  source again without ending it. A source that queues completions off the
  native queue calls this instead of `wake`. `net.resolve` now does (#676).
- `io.runtime.WaitPlan.woken`: set when `prepare_wait` answers a caller's
  `wake`. Such a plan also has `wait` unset (#676).

### Changed
- **Behaviour change.** Only a caller's `io.runtime.wake` ends
  `io.runtime.wait` early. `wait` returns 0 only when its timeout has passed, a
  caller woke the runtime, or the runtime is closed with nothing left to
  return. The runtime's own wakes, such as the one a submission posts, no
  longer end a wait: it keeps waiting for the time that remains. This reverses
  the empty return #658 documented in 2.2.0. A return that carries completions
  also answers a pending wake. Callers that already loop on an empty return
  stay correct and now see fewer of them (#676).
- An external driver built on `io.runtime.prepare_wait` follows the same
  contract: a poll that comes back with nothing drained is not a reason to
  stop, so the driver prepares again with the time it has left and ends early
  only on a plan with `woken` set. `prepare_wait` consumes the caller wake it
  reports (#676).
- The `net.async`, `net.resolve` and `io.file` tests wait once where they used
  to retry an empty wait, so they exercise the contract directly (#676).

## [3.0.1] - 2026-09-16

### Fixed
- The native suite is green again on every platform, which is what failed the
  3.0.0 release workflow and left 3.0.0 unpublished. The local-socket and
  Windows accept tests still asserted that a third submission against a runtime
  or backend made at two is refused. #653 made that size initial, so the tests
  now assert that the submission grows the table and that every operation
  settles exactly once. The net.async accept, fairness and batching tests
  assumed that loopback bytes and handshakes are readable as soon as the send
  returns, and that a `wait` after a submission never comes back empty. darwin
  delivers loopback asynchronously, and a consumed submission wake ends a
  `wait`. The tests now tolerate both, and the fairness and batching tests
  still fail against the pre-#658 `wait` (#673). No library code changed.

## [3.0.0] - 2026-09-16

### Added
- `io.runtime.wait`'s batching is now covered by a test: one call may return a
  completion that was already queued together with one its own native collect
  produced, so a consumer must not act on a call carrying at most one completion
  per resource (#670). Nothing changed in the runtime; the behaviour was
  unasserted and a downstream consumer built on the opposite assumption.
- `memory.table`: chunked element storage whose live elements never move. A
  table appends a chunk to a fixed inline directory instead of reallocating, so
  an address handed out stays valid for the life of the table and only the
  index-to-address mapping has to be recomputed. `make`, `grow`, `reserve`,
  `at`, `index_of`, `destroy` and `aliases` (#653).
- `io.runtime.capacity(runtime)`: the slot table's current size, which is what
  the runtime has grown to rather than anything it was promised (#653).

### Changed
- **Breaking.** `io.runtime.make(runtime, initial)` takes an initial size, not
  a maximum. The slot, timer and source tables grow on demand and only memory
  bounds them, so a submission past the initial size grows the runtime instead
  of returning `RESOURCE_EXHAUSTED`. A server no longer has to know its peak
  concurrency at startup (#653).
- **Breaking.** `io.runtime.Runtime` no longer has a `capacity` field. Read the
  current size with `io.runtime.capacity(runtime)` and the size the runtime was
  made at with `runtime.initial`. `net.async.make` and `net.async.local.make`
  size themselves from `runtime.initial` and grow with the runtime (#653).
- Growth moves nothing a completion context or a caller holds a pointer to. The
  runtime's slots, timers and sources, the `net.async` drivers' slot, listener
  and stream tables, and every backend's operation, resource, completion and
  attachment tables are `memory.table`s: a growth appends a chunk and leaves
  every live element at the address it already had. A completion queued against
  a slot now lives in that slot and the queue links slots, so there is no second
  ring to size (#653).
- **Breaking.** The linux and unix backends' completion context is now a 16-bit
  source id, a 32-bit resource index and a 16-bit generation, in place of a
  16-bit source id, a 16-bit index and a 32-bit generation. The index no longer
  bounds the resource table at 65535 and `make` no longer refuses an initial
  size above `0xffff`. The narrower generation is what stale-completion
  detection costs: a resource index has to be recycled a multiple of 65535
  times between a context being orphaned and arriving for a stale completion to
  pass as live, where it was a multiple of 2^32. Generations are allocated
  inside the wire field, so the stored value and the encoded one are the same
  number and no comparison is made across a truncation (#653).
- The runtime and every backend harvest native readiness in fixed 256-entry
  batches and drain a full batch without blocking, rather than sizing the
  readiness buffer from the slot capacity. Source dispatch iterates registered
  sources rather than the whole slot capacity, and slot and operation claims
  take from a free list rather than scanning (#653).

## [2.2.0] - 2026-09-16

### Fixed
- `io.runtime.wait` collects native readiness without blocking on every call,
  before it returns ready completions, so a resource whose operations complete
  at submission no longer keeps `epoll_wait` from being reached and starves
  every other watched resource. A wake consumed by that collection still ends
  the call, so `wake` keeps interrupting the next `wait`. `io.runtime.prepare_wait`
  reports the same for an external driver: ready completions now yield a plan
  that polls with a zero timeout instead of one that declines to poll at all
  (#658).
### Added
- `std.allocator.heap`: a general-purpose size-class heap that reuses freed blocks and is safe to share between threads (#657). Small requests are carved from per-class spans with a free list per span, spans return to a cache every class draws from, and larger requests get a span of their own. Alignment is honored for every request, a resize stays in place while the block still fits and still uses half of it, and releasing a pointer the heap never handed out is refused with `-22` as `allocator.Error.release`. Backing memory comes from a `heap.Source`, with a native mapper member, an `Allocator`-backed member, and support for a grow-only source that can never return memory. No existing consumer's allocator changed.
- `io.writer.Buffered`, `io.writer.buffered`, `io.writer.flush` and `io.writer.pushed`: a writer that stages bytes in caller-owned storage and forwards full buffers to an inner writer, with an explicit flush, sticky failure and a request at or above the buffer's size passed straight through. `pushed` is the authoritative count of bytes the inner writer took, so a caller can report a true total after a staged pass (#654).
- `io.writer.reprefix`: the same `WriteError` with its persisted prefix replaced, for restating a failure against a count the caller measured itself (#654).
### Changed
- `format`: literal text between holes now reaches the writer as one call per maximal run rather than one per byte, and padding is written in chunks of up to 32 fill bytes rather than one byte at a time. Output is unchanged (#654).
- `print`: `printf`, `eprintf`, `printlnf`, `eprintlnf`, `println` and `eprintln` format into a 512-byte stack buffer and flush once before returning. A call whose output fits the buffer issues one write. Nothing is held across calls, so ordering and the interleaving of stdout and stderr are unchanged, and the reported byte count is the bytes that reached the fd (#654).

## [2.1.0] - 2026-09-13

### Added

- `log.record.field_text(key, data, len)`: a length-delimited text field rendered and escaped like `field_string`, for views that carry no terminator (#599).

## [2.0.0] - 2026-09-12

The breaking result, option and tag migration for Mach 5.0.0 (std #617,
#618). Every fallible or absent public outcome is spelled with the v5
canonical tags `res[T, E]`, `opt[T]` and `err[E]` declared in
`std.types.result`, `std.types.option` and `std.types.error`, with a closed
domain error tag per module in place
of strings, sentinels and optional-error returns. `MIGRATION.md` at the
repository root is the retained-surface inventory: the representation rules,
the frozen signatures per domain and the per-API tables. This changelog
names the surface by domain and does not repeat those tables. Compatible
additions after the v5 migration are assigned to std 2.1.0; 2.0.0 is the
breaking surface and the fixes that shipped with it. Compiler and std
version numbers are independent.

### Removed

- `std.types.result` and `std.types.option` (`Result`, `Option`, `Void`,
  `ok`, `err`, `ok_void`, `void_of`, `some`, `none`, `is_*`, `unwrap*`) and
  their `std` forwards. No compatibility export survives: the three canonical
  tags are the only outcome spelling, `sel place.case` is the test, the
  guarded payload place is the read and `Type.case{...}` is the construction.
  The compiler at mach `33d60001e` consumed nothing of the removed modules.

### Changed

- The canonical tags live in `std.types.result`, `std.types.option` and
  `std.types.error`, one module per tag; `std.types.canonical` is gone and
  a consumer spells `use std.types.result.res;`, `use std.types.option.opt;`
  or `use std.types.error.err;`. The module names reuse the names the
  removed legacy modules held; nothing in them is called `Result` or
  `Option`. `std.lib.libstd` forwards the three under their leaf names and
  `std.io.error` as `io_error` (std #617).
- **Breaking, by domain (Mach 5.0.0).** Each line names the domain and the
  `MIGRATION.md` section holding its frozen signatures and per-API table:
  - allocator, allocator backends and collections: `res[_, allocator.Error]`,
    `err[allocator.Error]`, `opt` for absence, `SearchPosition` for
    `binary_search`, backends and containers initialized in place
    ("Frozen core signatures": `std.allocator`, Allocator backends,
    Collections).
  - types and text foundations (`types.string`, `view`, `path`, `semver`,
    `text.string`): `StrError`, `SemverError`, `res`/`opt` constructors and
    searches ("Frozen core signatures": Types).
  - text, encoding, data and compression: `ParseError`, `FormatError`,
    `InputError`, `EncodeError`, `DecodeError`, `JsonError`, `TomlError`,
    `InflateError` with `Defect`, `Committed` and `Fault`; the gzip lifecycle
    settles a stored failure and refuses input after `finish` ("Text,
    encoding, data and compression (S2)", "Compression").
  - I/O: `ReadError`, `WriteError`, `StateError`; readers, writers, handles,
    the file adapter and the completion runtime return `res`/`err` over
    `io_error.Error` with retained descriptors and queued completions in the
    error ("I/O (S3a)").
  - filesystem: handle operations `res[T, io_error.Error]` or
    `err[io_error.Error]`, composite operations `res[T, FsError]` or
    `err[FsError]` with `published` for a replacement whose directory flush
    failed after the rename, `removal.Error` and `transaction.Error`
    ("Filesystem (S3b)").
  - process and network: `EnvError`, `exec.Error` with `retained` naming the
    unreaped child, `ip.ParseError`, the socket, local, async and resolver
    families over `io_error.Error` and `types.Error`, `lookup.Outcome` a tag
    ("Process and network (S3c)").
  - synchronization and clocks: `ThreadError`, `StateError`, `InitError`,
    `channel.Status[T]`, `worker_pool.Status`, `condition.WaitStatus` and
    `cancel.Reason` as tags, `time.Clock` `res[Time, io_error.Error]`
    ("Synchronization and clocks (S4a)").
  - crypto and random: `crypto.rand.fill` `err[io_error.Error]` with the
    completed prefix left in the buffer; hashes, `ct` and `rand` unchanged
    ("Crypto and random (S4a)").
  - terminal and logging: `TermError`, `SinkError`, `WriteStatus`,
    `EncodeStatus` and `ClockError` as tags, `WriteReport.error` and every
    `ERR_*` string gone, sinks initialized in place ("Terminal and logging
    (S4b)").
  - runtime and OS, math and SIMD: the native boundary (foreign ABI widths,
    native constants, negative errno, nil sentinels) is unchanged on purpose;
    `math.mat4.mat4_inverse` is `opt[Mat4]` ("Runtime and OS", "Math and
    SIMD").

- `std.types.result`, `std.types.option` and `std.types.error` declare
  `res[T, E]`, `opt[T]` and `err[E]` as ordinary std tags, one module per
  tag, and pin them to the language contract (case order, case codes, zero
  defaults, discriminator layout, reflection and nesting); the compiler
  seeds nothing (mach #3226, PR #3278).

- Linux local byte reads (`net.local.stream_read` and the local async backend)
  receive with `MSG_CMSG_CLOEXEC` and control storage sized for the kernel's
  descriptor bound, and close every right a peer attached, including after a
  native failure that followed installation. The generic Linux async backend
  refuses non-internet socket handles before registration, as Darwin's does.
  Completion queue wake on a closed queue is `EBADF` on Linux and Windows,
  matching Darwin. `std.system.os.linux.running_under_user_emulation` names
  a user-mode emulator the way `windows.running_under_wine` names wine.

- Directory root opening and descent preserve the primary failure and first
  cleanup error, consuming newly acquired descriptors on a failed advance.

- Process waits preserve complete Windows exit codes and explicit POSIX state
  observations. Typed wait failures retain native causes and unreaped child
  ownership. Windows cleanup retries keep process and group tokens valid.

- The eight `std.sync.atomic` wrappers (`load`, `store`, `cas`, `fetch_add`,
  `fetch_sub`, `exchange`, `fence`, `spin_hint`) are `#[inline]`: a release
  build folds each into its caller while retaining the instruction sequences
  and their memory-ordering effects (mach #3110, std #618).

- Linux and Darwin expose `O_NONBLOCK` through their file-open interfaces.

- Darwin local byte reads reject ancillary input before installing descriptor
  rights and retain socket ownership on refusal. Local async reads share that
  boundary. Generic Darwin async operations reject non-internet socket handles.

- Directory enumeration uses an explicitly owned cursor and borrowed entries on
  every backend. Darwin uses public fdopendir, readdir and closedir. Native record
  lengths govern delivery, with terminal errors and explicit cleanup. Filesystem
  directory collection and recursive removal retain primary and cleanup errors.

- Completion queue wake and close reject nil owners consistently on Linux, Windows
  and Darwin, preserving live wake and repeated-close behavior.

- Darwin completion queues use public kqueue and kevent with typed native storage,
  preserving event translation and descriptor cleanup. Wake and close reject nil queues.

- Gzip decodes complete concatenated streams. `finish` declares end-of-input and
  drains buffered output, with terminal completion only after every member verifies.
  Later corruption and trailing junk fail instead of returning prefix success.

- Darwin CPU discovery uses public sysctlbyname with hw.activecpu, returning the
  current active count instead of the boot maximum and retaining a minimum of one.

- Darwin ordinary entropy filling uses the public libSystem getentropy interface,
  preserving bounded chunks, immediate errors and the completed prefix on failure.

- Crypto and secret-storage tests use explicit typed declassification with the
  published Mach 4.30.0 compiler. The legacy spelling is removed from current source.

- Darwin virtual-memory primitives use typed public libSystem interfaces, preserving
  mapping ownership, native failure sentinels and heap publication ordering.

### Added

- A publication root can keep its transaction control files under a separate
  home (std #642, mach #3310): `filesystem.transaction.root_open_with_home`,
  `root_adopt_home` and `root_home_fd` place the lock sentinel, claims
  directory and backup container under the home instead of beside the
  destination, a child of a homed root is homed at `home/leaf`, and roots
  opened without a home are unchanged.
- Welded secret buffers persist and reload through the file completion
  adapter (std #550): `std.io.file.attach_secret_scratch`,
  `submit_secret_write` and `submit_secret_read` take `*^u8` plus a length on
  the public lane's requests, workers, cancellation settlement, partial
  progress and completions, with the read prefix landing in the caller's
  welded storage when its completion is dequeued and the scratch span wiped
  when the request retires. `std.system.os.secret` gains the borrow table
  (`Borrow`, `borrow_open`/`close`/`size`/`wipe`/`fill`/`drain`/`copy`,
  `borrow_read_at`/`borrow_write_at`, forwarded as `os.secret_borrow_*`): a
  welded pointer lent to an index-and-generation handle that is not an
  address, the one boundary where the pointer reaches the kernel. Design,
  per-outcome storage contents and wipe timing are in `MIGRATION.md`.

- `std.filesystem.FsError` (`io`, `alloc`, `read`, `write`, `removal`,
  `exhausted`, `published`), the domain tag of the composite filesystem
  operations, and `std.io.error.Error.cleanup_code`, the first cleanup failure
  observed beside a primary refusal.

- `std.types.string.OwnedString` with `owned_adopt`, `owned_dup` and
  `owned_release`: owned text that records its allocation extent, for producers
  whose buffer may be larger than the text it holds.

- `MIGRATION.md`, the std 2.0.0 retained-surface inventory: representation per
  public outcome-bearing API, the frozen foundation signatures, the corrections
  to the S0 census, the translation shims each later lane removes and what the
  lanes owe.

- The CI bootstrap chain gains the v5 migration compiler stage (mach
  `8464568d`, fixpoint) after the audited 4.30 stage, so std compiles v5
  syntax with a compiler it built from source.

## [1.0.2] - 2026-09-10

### Fixed

- The manifest declares explicit `debug` and `release` build profiles, so the
  Mach v5 compiler chain accepts the published 1.0.x line. Builds under the
  audited 4.30 compiler are unchanged.

## [1.0.1] - 2026-09-07

### Fixed

- CI rebuilds the audited compiler from published 4.26.5 and fixed source pins after withdrawal of the 4.30.0 release.

- Directory listing releases copied names and vector storage on enumeration or
  allocation failure, including a name awaiting vector growth. Its ownership
  documentation now requires callers to free each returned name before the vector.

## [1.0.0] - 2026-09-07

The audited standard library defines its stable public API under Semantic
Versioning 2.0.0. This major release includes the ownership and filesystem API
changes below. Mach 4.30.0 uses this API generation as its transition dependency.
The later breaking result/option/tag migration for Mach v5 will ship as std 2.0.0.

### Added

- Caller-journaled file commits retain originals under separately reserved backup
  claims and report partial rename effects, durability and cleanup errors without
  implicit rollback. Child roots and staged-child identity observations use held
  directory capabilities, including complete subtree staging for a new source root.

- Same-object preparation explicitly selects maximum prior access. Metadata-only
  remains the default. Read-authorized Darwin callers retain event-only references
  on supported local filesystems without reading content or changing permissions.

- Cooperative publication ownership primitives keep roots, locks and borrowers
  in final storage, reject copied owners, and exclude recovery while borrowers
  remain live. Fresh claim directories use native destination-name equivalence
  and admit work only after successful initialization. Sessions own stable
  destination claims before worker admission. Active transaction or mutation
  borrowers exclude simultaneous use without releasing the planned reservation
  (#583).

- Explicit filesystem identity observations preserve complete native identifiers
  and serialize one backend-qualified local representation. Windows identities
  retain the full 64-bit volume serial and 128-bit file ID without a pathname
  query, including while an unlinked object remains open. Unsupported
  identity domains remain distinct from presence and type observations.
  `filesystem.Metadata` no longer carries an implicit truncated identity.
  `identity_of` and `identity_link` query it explicitly, and portable watch
  scans retain the complete observation separately. Transaction entry probes
  report presence and type without identity queries, and explicit root, entry
  and staging identity APIs use the same complete representation. Rooted
  containment relies on nofollow opens instead of truncated identity checks
  between unretained observations (#583).


- `std.types.path.root` borrows an indivisible root prefix through the existing
  `std.types.view.View`, preserving native drive and UNC spelling without
  allocating or splitting the root (#608).

### Fixed

- Process tests use Darwin's installed `/usr/bin/true` and `/usr/bin/false`.
  Remove the five failure exceptions caused by the old nonexistent `/bin` paths.

- Windows file descriptors grow through stable pages instead of stopping at 256.
  Closed descriptors are reused, live wait addresses remain fixed during growth,
  and allocation failures preserve existing owners and report their actual error.

- Transaction preparation selects preconditions and durability before retaining
  any prior object or creating staging. Commit and abort consume final-storage
  transactions and release their active destination borrow on every path.
  Mutation helpers require the same planned Claim capabilities, recovery rejects
  live claims and workers, and failed recovery keeps admission closed (#583).
- Subtree preparation flushes file data through its original writable handles
  and completes directory modes and barriers in child-first order. Explicit
  directory modes apply even when files introduce their parents first. Private
  mode `000` trees remain abortable and recoverable without granting content-read
  access to files or changing public objects. Permissive durability reports every
  missing child barrier instead of allowing an outer directory flush to hide it
  (#612).


- Darwin grouped spawning gives the child sole authority to create its process
  group and waits for explicit readiness before exposing the PID. Concurrent
  launches no longer race two native group creators.

- Whole-file string reads reject unrepresentable sizes before allocation and
  release the exact buffer on read or close failure.

- The native Windows harness selects optimization level 0 without requesting
  unsupported COFF debug symbols. ELF and Mach-O debug runs retain symbols, and
  release ownership coverage remains at optimization level 2 (#615).

- Recursive removal shares a rooted nofollow walker with transaction cleanup.
  Windows force deletion removes read-only entries without changing surviving
  hardlink attributes on supporting filesystems. SMB read-only entries report
  unsupported, ordinary file removal remains strict, and root or dot removal
  requests are rejected before mutation (#613).

- Atomic byte replacement flushes the parent directory on Windows through the
  native NTFS durability backend. Unsupported directory persistence and flush
  failures remain errors after publication (#607).
- Windows rename atomically replaces destinations with open handles on
  supporting filesystems. Existing
  handles retain the old file while new opens see the replacement, through both
  public path operations and rooted filesystem publication. SMB retains its
  supported basic rename operation and refuses held destinations (#607).
- Path segment depth excludes Windows drive and UNC root units, including
  drive-relative paths and parent climbs below their anchor (#609).
- Windows process environments, executable names, arguments, working directories,
  and directory queries preserve UTF-8 through native UTF-16 APIs. Environment
  name comparison follows host identity and Windows blocks use native name order
  (#603).
- Filesystem transaction directory listing releases a copied entry name when
  vector growth fails, preserving exact allocation ownership under memory
  pressure (#605).
- Public filesystem Root opening and removal allocate each path component from
  its exact UTF-8 length and verify opened directory identities. Valid Unicode
  names are no longer rejected by a fixed byte buffer (#601).
- Subtree publication retains its held root after ancestor renames. Staged
  directories and files are created through directory descriptors, and staged
  symlinks cannot redirect inventory writes (#575). The subtree API and descent
  state no longer carry unused absolute path metadata.
- Filesystem transactions publish valid maximum-length destination names using
  short staging names and a persistent descriptor-relative backup directory.
  Recovery resolves only the requested destination, preserving other backups
  and malformed residue (#581).
- Publication rejects reserved journal and lock names with portable ASCII
  case-insensitive matching, preventing recovery from deleting published content
  under an internal name (#581).
- The OS boundary reports filename overflow as `ENAMETOOLONG` on every target,
  including Windows UTF-16 component validation (#581).
- Windows symbolic links preserve UTF-8 link names and relative targets through
  UTF-16 conversion. Target normalization and directory probing use the actual
  converted lengths instead of fixed byte buffers (#580).
- Windows filesystem transactions honor directory descriptors for publication,
  metadata, rename, directory creation, and removal. Operations use native
  handles and retain their root when its pathname is renamed or replaced
  (#574).
- Windows file creation, metadata, rename, and removal accept UTF-8 paths
  consistently with handle-based directory enumeration (#574).
- Windows directory enumeration remains attached to its open handle, preserves
  every entry across output-buffer boundaries, supports full Unicode component
  lengths, and supports rewind for
  transaction recovery and recursive cleanup (#574).
- Native Windows relative path components reject alternate-stream syntax and
  path separators. Metadata and deletion inspect reparse points without
  following their targets (#574).

## [0.37.2] - 2026-09-04

### Fixed

- TOML table cleanup stores the value in a local before taking its address,
  complying with Mach's refusal of addresses of call temporaries (#571).

## [0.37.1] - 2026-09-04

### Added

- `std.filesystem.transaction.root_remove_tree` removes a subtree through
  its root directory capability (#569).

## [0.37.0] - 2026-09-04

### Changed

- The producer callback passed to `std.filesystem.transaction.prepare` returns
  `Result[Void, str]`. Return an error to abort production. Callbacks returning
  `Result[bool, str]` must migrate to the new signature (#567).

## [0.36.1] - 2026-09-04

### Added

- `std.types.result.void_of[T, E]` discards a successful payload while
  preserving the error, adapting a result to `Result[Void, E]` (#565).

## [0.36.0] - 2026-09-03

### Added

- `std.types.result.Void` and `ok_void[E]` represent success without a
  payload (#563).

## [0.35.2] - 2026-09-02

### Fixed

- TOML parsing bounds nested values and reports excessive nesting rather
  than exhausting the stack (#561).

## [0.35.1] - 2026-09-02

### Fixed

- Darwin external imports explicitly name libSystem, whose exported manifest
  requirement uses `/usr/lib/libSystem.B.dylib` (#559).

## [0.35.0] - 2026-09-02

### Added

- Filesystem transactions provide staged publication, validation, commit,
  abort, recovery, root directory capabilities and contained entry operations
  (#557).
- Advisory whole-file locks support coordinating filesystem publishers (#557).
- The allocator fault harness can refuse a chosen allocation or reallocation
  to exercise failure cleanup (#557).
- Process supervision supports deadlines and reports spawn failures (#557).

### Fixed

- Process waits retry an interrupted wait instead of reporting failure (#557).

## [0.34.0] - 2026-09-01

### Added

#### system: deeply secret typed storage

- `std.system.os.secret_allocate_typed[T]` and `secret_deallocate_typed[T]`
  preserve the exact `*T` shape for records with deeply secret fields across
  allocation, complete typed-layout wiping, and native release (#553).
- Typed owners are zero-initialized and correctly aligned, including explicit
  over-alignment. Checked element and allocation geometry rejects overflow, and
  deallocation validates the original count before changing storage (#553).
- Native lifecycle and compile-refusal tests plus six-target debug and release
  IR and assembly gates cover Linux x86_64, aarch64, and riscv64, Darwin x86_64
  and aarch64, and Windows x86_64 (#553).

## [0.33.0] - 2026-08-28

### Added

#### system: secret-welded storage primitives

- `std.system.os.secret_allocate`, `secret_deallocate`, and
  `secret_random_fill` preserve `*^u8` from zero-initialized native allocation
  through failure-atomic entropy initialization and wipe-before-release without
  constructing a public pointer alias (#546).
- Linux uses direct native syscalls without libc, Darwin uses supported
  libSystem entry points, and Windows uses VirtualAlloc, VirtualFree, and
  BCryptGenRandom (#546).
- The existing Windows `std.system.os.random_fill` now uses checked,
  chunked BCryptGenRandom calls instead of a mismatched legacy BOOLEAN ABI
  declaration (#546).
- Native lifecycle tests, compile-time pointer-erasure refusals, and six-target
  debug and release IR and assembly gates cover the new boundary (#546).

## [0.32.0] - 2026-08-28

### Added

#### io: complete owned-region alias queries

- Maximum-address-safe public range validation, inclusive overlap comparison,
  and checked array-size calculation establish one fail-closed ownership
  vocabulary (#542).
- `std.io.runtime.aliases` covers the runtime descriptor and all completion,
  timer, source, and native-event allocations (#542).
- `std.net.async.aliases` and `std.net.async.local.aliases` cover driver state,
  every Linux, Darwin, Windows, and local backend allocation, and the borrowed
  runtime (#542).

### Changed

- Cross-backend probes now instantiate asynchronous network modules in debug
  and release with verified IR and emitted assembly (#542).
- Native CI runs ownership tests through the optimized pipeline on every
  supported architecture (#542).

## [0.31.0] - 2026-08-28

### Added

#### net: native DNS resolution on linux

- Native resolver modules under `std.net.resolve`: resolv.conf policy, hosts-file
  lookup, `/etc/services` names, an RFC 1035 wire codec with bounded
  decompression, RFC 6724 destination ordering, and nameserver transport with
  per-server timeouts, attempts, rotation, search-domain and ndots handling, and
  TCP fallback on truncation (#538).
- `udp.socket_set_recv_timeout` bounds blocking receives, matching the TCP
  stream surface (#538).

### Changed

- The linux resolver adapter composes numeric, RFC 6761 localhost, hosts-file,
  and DNS resolution natively; glibc `getaddrinfo` is no longer called, the
  linux libc link requirement is gone, and linux binaries are statically linked
  with no `PT_INTERP` (#538).
- `net.dns` reuses the resolver modules, gaining multi-nameserver retry and
  search-domain handling on its DNS path (#538).

### Removed

- The `[link.libc-*]` manifest entries, the CI libc sysroots and toolchain
  wrappers, and the `os.dns_nameserver` primitive on all targets (#538).

## [0.30.0] - 2026-08-28

### Added

#### process: whole-tree child termination

- `spawn_grouped` and `spawn_redirected_grouped` place a child in its own
  containment group at spawn; `Child.pgid` carries the group token and
  `terminate_group` signals the entire tree, so a child's own descendants no
  longer outlive its termination (#534).
- Unix backends use process groups: the child claims its group before exec, and
  the parent claims it again from its side, a double-set that also holds under
  emulators that downgrade vfork suspension. Darwin's real fork uses the same
  mitigation (#534).
- Windows uses a job object with kill-on-close, assigned while the child is
  created suspended and resumed only after assignment, so no grandchild can be
  spawned outside the job. The job handle closes exactly where the process
  handle closes, on reap (#534).

## [0.29.0] - 2026-08-27

### Added

#### io: a bounded production completion runtime

- Native resource handles and normalized I/O errors establish one ownership and
  failure contract across supported targets (#484).
- The operation-completion runtime provides bounded submission, completion
  dequeue, native source composition, monotonic timers, wakeups, hierarchical
  cancellation, and explicit close and drain behavior (#487, #488, #489, #495).
- Asynchronous file operations report transfer metadata and preserve buffer
  ownership through cancellation and teardown (#491).

#### net: transport-neutral asynchronous networking

- IP endpoints are dual-stack and transport-neutral, with atomic socket flags and
  production socket options (#485, #486).
- TCP and UDP use the shared completion runtime on Linux, Darwin, and Windows
  (#490).
- System name resolution is asynchronous, bounded, cancellable, and attached to
  runtime lifecycle ownership (#501).
- Local byte streams provide tagged filesystem and Linux abstract endpoints,
  managed listeners and streams, peer identity capabilities, owned path cleanup,
  and completion-driven operation across Linux, Darwin, and Windows (#502).

#### sync and process: reusable concurrent services

- Sleeping mutexes, conditions, semaphores, and once initialization avoid
  spin-based waiting (#492).
- Bounded channels and worker pools provide reusable backpressure and worker
  ownership contracts (#493).
- Portable process events expose termination and reload requests (#494).

#### encoding and output: transactional bounded writes

- Structured record output is atomic, so concurrent writers cannot publish
  partial records (#497).
- Bounded byte cursors and transactional builders preserve their position and
  output on failure (#498).

#### test and CI: deterministic native acceptance

- Deterministic I/O and allocation fault facilities exercise failure ownership in
  debug and optimized builds (#499).
- The complete runtime suite runs natively on supported Linux, Darwin, and Windows
  targets, with cross-riscv64 and cross-backend coverage (#500).

### Fixed

- Thread resources are reclaimed on every target, including process-local Windows
  rollback checks (#496, #520).
- Darwin asynchronous backend tests are completion-driven and close cancellation
  has deterministic ownership (#524, #527).
- The thread-resource fixture uses Mach's default project-local output path (#529).

## [0.28.2] - 2026-08-25

### Fixed

#### collections(vector): deinitialization clears released storage

`Vector.dnit` returned after releasing its allocation without clearing `data`,
`len`, or `cap`. A repeated call could therefore submit the same allocation for
deallocation again. Successful teardown now commits an empty descriptor, and a
regression test exercises repeated teardown.

## [0.28.1] - 2026-08-21

### Fixed

#### types(path): a cleaned path is freed to exactly nothing (#478)

`clean` worked in a buffer sized for its INPUT and returned it untrimmed, so a caller
freeing the result with `str_free` - which releases `str_len + 1` - returned less than
was taken and leaked the difference. Every other allocating function here reserves
exactly `str_len + 1`; cleaning cannot know its output length until it has produced
it, so the working buffer is now shrunk before it is handed back rather than making
this one return value the odd one out.

Caught by leak assertions one repo over (briar-systems/mach#3001), which is exactly
how far a size mismatch travels before anyone notices - so the new test asserts the
balance directly, through a counting allocator, on the inputs whose cleaned length
differs most from their input length.

## [0.28.0] - 2026-08-21

### Added

#### types(path): `clean` normalizes a path lexically (#472)

`path.clean(a, p)` collapses `.`, resolves safe `..`, squashes separator runs, and
emits the target's native separator - without touching the filesystem.

**Purely lexical is the contract, not a limitation.** Two spellings that clean to the
same bytes name the same path *as written*, which is the identity an editor overlay
needs: a compiler composes `<root>/./src/f.mach` from a manifest's `src = "./src"`
while the editor supplies `<root>/src/f.mach`, and the unsaved buffer is missed unless
those compare equal (briar-systems/mach#2998, briar-systems/mach-lsp#141). Resolving
symlinks is a different, I/O-bearing question.

The root is preserved and never climbed through - a POSIX `/`, a drive `C:\`, a UNC
`\\server\share` - so a `..` that would escape one is dropped. A **relative** path
keeps its leading `..`: there is nothing above it to cancel against, so `../a/../b`
cleans to `../b` rather than `b`.

Separators go in either way on Windows, where `/` and `\` both separate, and come out
native - which is what lets a compiler's forward-slash spelling and an editor's
backslash one meet at one canonical result.

An embedded NUL is not representable: `Path` is a null-terminated `str`, so a path
ends at its first NUL by construction and there is nothing to reject. Stated because
the question is a real one for a byte-oriented normalizer, and the answer is a
property of the type.

## [0.27.0] - 2026-08-20

### Added

#### data(toml): `dnit` releases a parsed table (#474)

`toml.parse` had no pairing. It allocates the table, its key copies, its string
values, and the backing arrays of every nested table and array, and nothing
returned any of it, so **every parse was a permanent allocation**. Invisible in a
one-shot process, unbounded in anything that parses twice: a retained compiler
session was growing ~7.4 MiB per manifest reload
(briar-systems/mach#3001), and the parsed table was 96% of it.

`dnit(a, t)` walks the tree once, releasing keys, value payloads, and both
parallel arrays, and resets the table to empty so a second call is a no-op rather
than a double free.

### Fixed

#### data(toml): table ownership is one rule instead of four (#474)

Three ownership defects sat behind the missing teardown, each of them a leak on
an ordinary successful parse.

**Growth stranded the buffer it replaced.** `table_set`, `array_push`, and
`keysegs_push` allocated a new array, copied into it, and reassigned the field
without releasing the old one, so every doubling leaked the previous array.

**Whether a key was adopted depended on the path taken.** `table_set` took
ownership of the caller's key when the key was new and stranded it on the
overwrite path; `table_ensure_subtable` stranded its key whenever the subtable
already existed. No caller could tell which had happened, so no caller could be
correct. **A table now stores a copy of its key**, which makes the rule sayable in
one sentence: the caller keeps and frees what it passed, always.

**The overwrite path stranded the value it displaced.** Setting an existing key
overwrote a `Value` that may own a string, a table, or an array, releasing none of
it.

`parse` and `parse_inline_table` are also restructured so the owned values live in
the caller and the walk below only reports failure. A parse that fails partway now
releases the partial tree on every error return rather than each new return having
to remember to - which matters for an editor, where a file being typed into is
invalid for most keystrokes.

The four new tests assert a **balance** rather than any particular call: parse and
tear down through a counting allocator and the allocator must end exactly where it
started, across repeated cycles, on a failed parse, and over a document that
overwrites the same key with each value kind.

### Added

#### process: spawned children can be force-stopped without being reaped (#470)

`std.process.exec.terminate_child()` forcefully stops one `Child` while leaving
its status available to `wait()` / `wait_any()`. The portable OS primitive uses
`SIGKILL` after a non-reaping child-ownership check on Linux and Darwin, and
`TerminateProcess` through the retained child handle on Windows. Unknown and
already-reaped children return `ECHILD` instead of falling through to a raw PID
operation that could affect a reused process ID. Termination and reaping of the
same child must be serialized; a concurrent wait could release that numeric ID
between POSIX's ownership check and signal delivery.

#### os: pipe writers can opt out of SIGPIPE termination (#468)

`std.system.os.ignore_sigpipe()` installs the process-wide ignored disposition
on Linux and Darwin, so subsequent broken-pipe writes from every thread return
`EPIPE` instead of terminating the process. Windows exposes the same portable
call as a successful no-op because its writes already report broken pipes as
ordinary errors.

## [0.26.1] - 2026-08-10

### Changed

#### log: lines carry an RFC 3339 timestamp, and the level loses its brackets

A log line was `[INFO] message`, which said when nothing about *when*. It is now `2026-08-10T14:03:21Z INFO message`: an RFC 3339 UTC timestamp from `std.chrono.time.now()`, then the bare level tag, then the message. The brackets are gone because the timestamp already gives the eye a fixed-width column to stop at, and two bracketed fields would fight it.

The timestamp is formatted through `std.chrono.format.rfc3339` rather than a private formatter, so the wire format tracks that one definition. If the clock read or the format call fails, the line still prints — level and message first, timestamp dropped — because a log line missing its timestamp is worth more than no log line.

## [0.26.0] - 2026-08-08

### Changed

#### darwin: the clocks and `sleep` go through libSystem (#415)

**darwin has no `clock_gettime` trap at all.** The backend called syscall 427 and read the result as a time; whatever that number is on current macOS, it is not one — `now()` came back *below the unix epoch*. The three `std.chrono.time` tests had been failing for as long as nothing was running them. `clock_gettime(3)` is public, has shipped since macOS 10.12, and is implemented in userspace over `mach_absolute_time()` and the commpage rather than as a trap, which is why hunting for a syscall number was never going to work. 10.12 is older than any macOS running on hardware these targets support, so this moves no deployment floor — unlike `os_sync_wait_on_address`, which is why the thread layer went a different way.

The `CLOCK_REALTIME` / `CLOCK_MONOTONIC` constants needed no change: they were always written against darwin's own `<time.h>` values, even while the call underneath did not exist.

**`sleep` moves to `nanosleep(3)`.** The note it carried — "darwin has no nanosleep syscall" — was true of the trap table and false of libSystem, so it went through `select` with a `timeval` timeout and lost sub-microsecond resolution on the way. It now also handles `EINTR` by resuming with the *remaining* time, so an interrupted sleep ends at about the requested moment instead of stretching towards double it. `rec timeval` and three more `SYS_*` constants go with it.

**A broken clock is not a clock that errors — it is one that returns a plausible-looking number**, so none of the seven new tests checks a return code. Each pins the clock against something independent: the epoch against a timestamp the *filesystem* just wrote (same kernel clock, completely different path), the unit against a measured 50ms sleep (which is what catches microseconds, milliseconds, or raw mach ticks), and `tv_nsec` against its documented range. Monotonicity is checked across 200 reads, and an unknown clock id is provoked for `EINVAL`.



#### darwin: threads are pthreads, not bsdthreads (#415)

`bsdthread_create` / `bsdthread_register` was never an ABI. `bsdthread_register` publishes a workqueue callback the kernel invokes, versioned against the libpthread that shipped with the OS — an internal kernel↔libpthread protocol this backend was impersonating. It is what #415 singles out as the most fragile code on the least stable part of the surface, and on current macOS it does not work: all three `std.sync.thread` tests were failing before this change, and had been failing unnoticed because nothing had ever run this suite on darwin.

**This had to come before the rest of the migration, not after it.** libSystem reaches errno through `__error()`, a thread-local resolved against the pthread structure libpthread installs for threads it created. A raw bsdthread never had one, because the start routine never performed libpthread's own `_pthread_set_self` handshake. Every libSystem call already migrated would therefore have carried an unvalidated errno path the moment it ran off the main thread. `pthread_create` makes every thread a real pthread and the question stops existing.

**pthread does not use errno, and that is the trap.** Every other libSystem entry point reports failure as `-1` and leaves the reason in errno. The pthread family returns the error number *directly* and leaves errno untouched, so the `if (rc < 0) { ret fail_errno(); }` shape used everywhere else is wrong twice over — the branch never fires, and if it did it would report an unrelated stale errno. The pthread wrappers negate `rc` itself and never call `fail_errno`.

**The OS-layer contract is unchanged; stack ownership moved.** `thread_spawn` still takes a caller-allocated region and a completion flag, and `thread_wait`/`thread_wake` are still address-keyed. The caller's region is now a *context block* only — pthread allocates and frees the real stack — which is exactly how the windows backend has always used it. The block is released by the new thread itself, so an unjoined thread still reclaims it, matching what `bsdthread_terminate` did. Threads are created **detached**, because joining waits on the completion flag rather than calling `pthread_join`, and a joinable pthread would leave its descriptor unreaped.

**The address-keyed wait is a table of condition variables.** darwin's futex equivalent, `__ulock_wait`, is as private as the bsdthread traps; the public replacement `os_sync_wait_on_address` is macOS 14.4+ and adopting it would quietly raise this library's deployment floor. So the wait is built from pthread condition variables in a fixed table hashed by address. Buckets are genuinely shared, and the consequences are handled rather than hoped away: `thread_wake` **broadcasts**, because a signal could hand the one wakeup to a waiter on an unrelated address; and the lost-wakeup race is closed by lock discipline, since the waiter re-reads the address under the bucket mutex that `pthread_cond_wait` releases atomically and that `thread_wake` must hold to broadcast.

Deleted with it: both hand-written `asm` trampolines (including the x86_64 stack-realignment fixup that existed only because the kernel *jumped* to the entry rather than calling it), the workqueue callback, and six `SYS_*` constants.



#### darwin: the filesystem layer calls libSystem instead of raw BSD traps (#415)

Apple does not guarantee syscall-number stability. `svc 0x80` / `syscall` works today and has been broken across macOS releases before, and libSystem is the only interface Apple supports. This moves the **filesystem and descriptor** primitives of the darwin backend onto it. Memory, time, process, sockets, threads, `read_dir`, and `terminal` still issue raw traps; see "what is deliberately left" below.

**The errno contract inverts, so every error path was re-derived rather than re-pointed.** A raw BSD trap sets the carry flag and returns the *positive* errno in the result register. libSystem returns `-1` (or `nil`) and leaves the errno in thread-local storage, reached through `__error()`. Two facts follow that the old code never had to encode:

- **errno is not cleared on success.** It may only be read once the return value has already reported failure. `fail_errno` is the single place the conversion happens and is only ever reached from inside a test of the documented sentinel.
- **the sentinel is per-function, not "negative".** `lseek` returns a file offset, and its failure value is exactly `-1`; testing the sign would be a different predicate that happens to agree today.

The layer's outward contract is unchanged — a count or descriptor on success, a negative errno on failure — so nothing above `std.system.os.darwin` moved.

**`open`, `fcntl`, and the apple arm64 variadic ABI.** `openat` and `fcntl` are C-variadic, and apple arm64 passes *every* variadic argument on the stack with no register phase. A fixed-arity declaration lowers `mode` into `x2` while libSystem reads it off the stack — which links, runs, and creates a file with the wrong permission bits. They are declared with mach's C-variadic `ext fun` form (briar-systems/mach#2575) and, where a call needs no tail, called with none: two-argument `openat` without `O_CREAT`, and `F_GETFD` / `F_GETFL`. Passing a dummy zero would not be an equivalent spelling on that target. Every tail this layer passes is an int, never a float, which keeps `AL` at zero on the SysV x86_64 leg.

**The stat family is arch-gated on `$INODE64`.** On x86_64 the plain `_fstat` is still the legacy 32-bit-`st_ino` struct and the 64-bit layout — the one `stat_t` describes — is reached through the `$INODE64` variant symbol. arm64 has only the plain name. Binding the plain name on x86_64 would link and run and quietly fill `stat_t` from a different field order, so the suffix is applied by an explicit gate and asserted in CI per architecture.

**Cancellation: the plain entry points, deliberately.** libSystem exports a `$NOCANCEL` twin for every cancellation point. std has no cancellation model, never calls `pthread_cancel`, and exposes no way to, so a cancellation point never acts and the plain entry point does exactly what its twin does — while remaining the public symbol. The decision is recorded in one place rather than left to whatever the linker resolves.

**Deletions.** `getcwd` was an `open(".")` + `fcntl(F_GETPATH)` dance with a `MAXPATHLEN` bounce buffer, because `F_GETPATH` carries no capacity and XNU writes up to `MAXPATHLEN` bytes whatever the caller sized its destination. `getcwd(3)` takes the capacity, so the scratch buffer, the copy loop, the `F_GETPATH` constant and `MAXPATHLEN` all go (#409, #413). The hand-written `pipe` asm in both arch modules — which existed only because the raw trap returns two descriptors in `x0`/`x1` and signals through the carry flag — collapses to one line, identical on both architectures. Fifteen `SYS_*` constants are gone.

### Added

#### CI runs the suite natively on both darwin architectures

There was no darwin execution anywhere in this repo's CI: `cross-backends` compiles the darwin backends from linux and runs nothing. The suite now runs natively on `macos-15` (arm64) and `macos-15-intel`, matching the reasoning already applied to the arm64 linux job — a psABI fact is exactly what an emulator or a cross-build can be wrong about.

The two rows are not interchangeable. The stack-passed variadic tail exists on apple arm64 and nowhere else, and the `$INODE64` suffix exists on x86_64 and nowhere else, so each divergence is invisible on the other row. CI additionally asserts that a linked darwin image names **exactly one** libSystem, at its install path — the implicit platform dependency plus a manifest entry spelled differently enough not to match it produces two `LC_LOAD_DYLIB` commands, which loads and runs and would otherwise go unnoticed.

Tests assert observable effects, not return codes: a file created with `O_CREAT` is stat'd back and its mode compared **exactly** (with the umask pinned to zero, so a dropped variadic argument cannot pass), `FD_CLOEXEC` is set and read back and cleared and read back, a pipe carries bytes end to end, `lseek` reports the size the writes produced, and the claimed error paths are provoked for their **specific** errno — `EEXIST`, `ENOENT`, `EBADF`.

### What is deliberately left, and why

This is a partial migration and the mixed state is intentional. `read_dir` needs `getdirentries64`, which is not public API on darwin; replacing it means an `opendir`/`readdir` redesign that changes the primitive's shape rather than just its callee. The thread layer's `bsdthread_create` / `__ulock_*` is the highest-value part of this issue and carries its own risk, and it interacts with everything else here — see the follow-up issue for the ordering question it raises.

## [0.25.1] - 2026-08-07

**Requires mach 4.14.0 or newer, and 4.13.0 will NOT build this.** `eq[f.type]` — the walk re-entering itself at a field's type — is a spelling mach did not accept before briar-systems/mach#2691, which landed on mach `dev` after 4.13.0 was tagged. On an older toolchain this is a **parse** error ("expected a module alias before `.`") reported against `src/derive.mach`, and because parsing precedes comptime evaluation the module's own `$mach.version` gate cannot fire ahead of it. That capability now exists: briar-systems/mach#2714 landed and shipped in mach 4.15.0, so `[project].mach` takes a semver minimum and is checked when the manifest is read, before any source is parsed.

**It is not adopted here yet, and the reason is the bootstrap.** The key is only understood by 4.15.0 and newer, so declaring it would move this library's floor to 4.15.0 in order to diagnose a 4.14.0 requirement, which trades a clear error on one old toolchain for a hard failure on a newer one. It becomes the right move once the floor rises to 4.15.0 for an unrelated reason. Until then the `$mach.version` gate states the requirement where `mach doc` finds it, and this note is what makes an old toolchain diagnosable.

### Changed

#### derive: the depth cap is gone, and the walk is recursion rather than a ladder (#449)

`std.derive` shipped as bounded structural descent four levels deep, with a comptime `$error` past the bound. That bound was never a design choice — mach could not re-enter a generic at a field's type, so the descent had to be a hand-written ladder, one nested `$each` per level per derive.

briar-systems/mach#2691 makes the recursive form spellable, and each of the five walks collapses to its own outermost level with the descent arm calling itself:

```mach
pub fun eq[T](a: *T, b: *T) bool {
    check[T]();
    $each f in $fields(T) {
        $if ($is_record(f.type)) {
            if (!eq[f.type](?a.[f], ?b.[f])) { ret false; }
        }
        $or (SCALARS) { if (a.[f] != b.[f]) { ret false; } }
        $or { }
    }
    ret true;
}
```

**This was a deletion, not a rewrite**, which is how the ladder was shaped: every level was the same arms over the same projection, so levels 2 through 4 came out of five functions and nothing else moved. `check[T]` recurses alongside the walk it guards.

**Behaviour is unchanged, and that is the evidence rather than the claim.** All 784 existing tests pass with **no edits**, including `fmt: four levels of nesting render every leaf` byte for byte. Four tests were added for six-level nesting, which was a comptime error before.

Two details preserve behaviour exactly:

- **`hash` threads its accumulator through the descent** (`fold_fields[T](h, v)`) rather than hashing each nested record on its own and combining. A nested field therefore contributes exactly the bytes a flattened one would, and the digest is identical to what the bounded walk produced. Hashing nested records separately would also have satisfied the eq/hash contract while silently changing every digest.
- **`fmt` splits the nested label from the nested value.** `write_label` writes `[, ]name=` and the recursive `fmt` call supplies `Type{...}`, which composes to the same `name=Type{...}` the per-level bracketing produced.

Termination is structural and needs no depth counter: a descent instantiates at a field's type, a record's fields are finite, and a record cannot contain itself by value. Note this does **not** extend to following references — `rec Grow[T] { p: *Grow[*T]; }` is legal and has unboundedly many instances reachable through its pointer, so a reference-following derive (briar-systems/mach#2693) needs a termination story this one gets for free.

### Fixed

#### derive: the module header described pre-4.13.0 behaviour (#449)

#450 corrected the four leaf `$error` messages for briar-systems/mach#2692 but not the prose above them, so the header still said the shape predicates strip `^`, still drew a contrast between type comparison and the predicates that no longer exists, and still described a `^`-wrapped record as "the one shape that escapes the classification" failing with a raw intrinsic error — which #450 had just made false. The header now states the rule once: **nothing strips `^`**, so `^u64` fails `f.type == u64` and `^Rec` fails `$is_record`, and both are refused by our own fallback.

#### os(windows): a symlink with a relative target was not traversable as a directory (#454)

`CreateSymbolicLink` stores the target verbatim as the reparse point's substitute name, and a **relative** substitute name is resolved by the kernel, which treats only `\` as a separator. Win32 path normalization, the layer that does accept `/`, never runs over reparse data. A `/`-separated relative target was therefore stored as one unresolvable component: creation reported success and every later read through the link failed, which is why `mach dep pull` looked fine and the next `mach build` did not. Paths are `/`-separated by contract above this layer, so `symlink` now rewrites the target to `\` at the syscall boundary. An over-long target is `ERANGE`, matching what this layer already does for a path too long.

The issue named a second candidate, the `SYMBOLIC_LINK_FLAG_DIRECTORY` flag going unset because the directory probe could not resolve a forward-slashed relative target. It is not live, and that is measured rather than argued: the rewrite reaches `CreateSymbolicLinkA` only, leaving the probe seeing the same `/`-separated target it always did, and the windows leg goes from failing to passing across exactly that change.

#### derive: the reference refusal blamed a compiler gap that has since closed

Three places said the walk stops at a reference because "mach has no `$pointee_of`". briar-systems/mach#2693 landed it, and mach 4.15.0 carries it. Checked against the release binary, `$pointee_of(f.type)` resolves inside a `$fields` walk. The refusal is unchanged and still correct, but the reason is now a semantic one and is stated as such: address semantics versus deep semantics is the caller's choice, and a deep walk allocates, so it needs an allocator argument and a failure mode these signatures do not have. Same for the note on the owning clone, which waits on a signature rather than on a capability.

Behaviour, refusal wording that `test/derive/verify.sh` pins, and the minimum toolchain are all unchanged.

### Tests

- `test/symlink` links a directory through a relative, `/`-separated target and reads a file **through** the link, and asserts `fs.is_dir` on the link. Creation succeeding is not the property: `fs.symlink` reported success on the bug, which is what made this look fine.
- A `windows-symlink` CI leg runs that probe on `windows-latest`. It is the first job in the family to create a symlink on a windows host, and every existing windows job is a cross-build hosted on linux, which is why this went unseen. Wine cannot stand in either: its filesystem is unix-backed, so it creates a genuine unix symlink and reports a false pass on precisely this bug.
- Six-level `eq` / `hash` / `clone` / `fmt` cases, each perturbing one leaf at a time at every depth, so a walk that stops short reports two different values equal.
- `test/derive/verify.sh` loses its depth-cap case, because the cap it pinned no longer exists, and its positive control now nests six deep rather than four. The other nine refusals are unchanged and still pass.

## [0.25.0] - 2026-08-07

**Requires mach 4.13.0 or newer.** `std.derive`'s recursive tier uses reflection primitives first shipped in 4.12.0, and its `^` handling tracks the shape-predicate change in 4.13.0 (briar-systems/mach#2692). The module checks `$mach.version` and says so, since `mach.lock` records dependency commits and cannot pin a toolchain.

### Added

#### `exec.resolve` / `exec.resolve_in` - one shared PATH lookup (#425)
No spawn entry point searches PATH: `execve` resolves nothing, and the windows layer passes a non-NULL `lpApplicationName`. Every caller spawning a program the *user* names had to hand-roll the same walk, and briar-systems/mach carried three copies of it.

`resolve` reads PATH; `resolve_in` takes the search list. The split keeps the policy pure, gives callers with their own list a way in, and makes the search testable at all - there is no way to set an environment variable in-process, so a test against the real PATH could only assert that some program somewhere resolved.

**The current directory is never searched.** An empty entry means cwd on both posix and windows and is skipped, which is the whole reason this is written rather than delegated to the OS: `CreateProcess` with a NULL `lpApplicationName` searches the working directory ahead of System32.

**Windows resolves a bare name through PATHEXT.** `git` is not a file, `git.exe` is, so a lookup that only joined the name would resolve nothing there.

- derive: **the walk descends into nested records** (#412). `eq`, `hash` and `fmt` used to refuse any field that was not a scalar numeric, so a record holding a `Vec3` could not be derived at all. They now walk a record-typed field's own fields, four levels deep, and `clone[T]` joins them. Requires mach 4.12.0, which first shipped `$fields(f.type)`, `$is_record` / `$is_union` / `$is_pointer`, and `$type_name`; the module checks `$mach.version` and says so, since `mach.lock` records dependency commits and cannot pin a toolchain.
- derive: **`check[T]` is the classification contract, written once and `pub`** (#412). Every derive calls it before its own ladder, so all four share one set of refusals and one set of messages, and a hand-written derive can hold itself to the same rule. Adding a derivable trait is now a ladder plus a leaf action, not a fresh set of refusals to get right.
- derive: **`clone[T](dst, src)`** (#412), a memberwise structural copy. The value of it over `dst = src` is the refusal rather than the copy: a field that a shallow copy would only alias does not classify, so `clone[T]` compiling is the proof that a structural copy is a whole copy.

### Changed
- derive: **`fmt` now prints the record's type name**, so `{x=1, y=2}` becomes `DV2{x=1, y=2}` and a nested field renders as `pos=Vec3{x=1, y=2, z=3}`. The spelling comes from `$type_name`, which is sema's own diagnostic authority, so a printed name and an error's name cannot drift.

### Known limits
- **This is bounded structural descent, not recursion, and the bound is four levels.** mach cannot re-enter a generic at a field's type — `eq[f.type]` does not parse, there is no inference from the argument, and `$type_of` is not a type operand — so each level of descent is a `$each` block someone wrote. Four is measured rather than rounded: across the 500 records in mach-std and the mach compiler the deepest by-value nesting is exactly four, reached only by `Loop` (`iv: InductionVar` → `init: Value` → `bytes: ValueBytes`) and `PcgWorker` (`sess: Session` → `registry: TargetRegistry` → `isa: IsaRegistry`); mach-std's own deepest is three. So the bound covers every record either codebase has, with the deepest sitting exactly on it. A deeper record is a comptime `$error` naming the bound and what to do about it. briar-systems/mach#2691 removes this, and lands as a deletion rather than a rewrite: each ladder collapses to its own outermost level with the descent arm calling itself.
- **Nothing here is secrecy-aware, and nothing can be**: the shape predicates strip `^` before answering, so no comptime surface can tell a walk that a field is secret (briar-systems/mach#2694). What keeps that from being silent is the scalar gate — type comparison does *not* strip `^`, so a `^u64` field fails `f.type == u64` and is refused at comptime rather than printed. A `^`-wrapped *record* field is the one shape the classification cannot catch: `$is_record` strips `^` and answers true, then `$fields` refuses the same operand (briar-systems/mach#2692). It still fails the build, so no secret is walked, but with mach's message rather than ours.
- **References are detected, never followed.** `$is_pointer` sees a reference but there is no `$pointee_of` (briar-systems/mach#2693), and address semantics versus deep semantics is the caller's choice, so a reference field is refused. `str` is `def str: *char`, so a `str` field is refused with the rest. An owning clone waits on the same capability.

### Tests

#### The library suite runs on riscv64 (#443)
No part of this suite had ever executed on riscv64: the leg ran a runtime smoke test and the RELRO contract only, and `mach.toml` declared no `linux-riscv64` target so `mach test .` could not target it. The compiler blocker (briar-systems/mach#2654) is fixed, and all tests now build and pass there.

qemu-user is real coverage for logic and a weak signal for ABI constants, and riscv64 has no native runner, so a riscv64-only result stays provisional. It would still have caught #436, whose defect was a wrong constant producing a hard `EINVAL`.

- `test/derive/verify.sh` — every refusal is a `$error` that fires during instantiation, so the evidence is a build that fails with a written message, which the in-process suite cannot express: a test binary that does not compile cannot run. Ten cases, one per shape and one per derive entry point, plus a positive control so the harness cannot pass on a project that never compiles. Wired into CI.
- The nesting tests perturb one field at a time at each of the four depths and assert the derive notices. That is the case that separates a real descent from a walk that stops at the first record and reports two different values equal, and each was confirmed to fail against a ladder with that level removed.

#### A `^` record is refused by our own leaf arm (#448)
mach 4.13.0 makes the shape predicates answer about the outermost constructor, so `$is_record(^SInner)` is false and a secret record field falls to `std.derive`'s leaf arm rather than classifying as a record and dying on `$fields`. The user-visible message is now our written explanation instead of a raw intrinsic error.

The refusal harness had deliberately pinned mach's raw message so exactly this change would be caught here rather than in a program's output. It was, on the first release carrying it.

## [0.24.2] - 2026-08-07

Corrects a regression in 0.24.1 that broke directory listing on aarch64.

### Fixed
- system: **arm swaps `O_DIRECTORY` and `O_DIRECT` relative to asm-generic, so aarch64 keeps `0o40000`** (#441). 0.24.1 unified the flag to `0o200000` on every linux arch on the strength of `asm-generic/fcntl.h`. That header defines both under `#ifndef` precisely so an arch can override, and arm does: `O_DIRECTORY` `0o40000` and `O_DIRECT` `0o200000`, the reverse of everyone else, inherited by aarch64. So the original arch gate was right about aarch64 and wrong only about riscv64. Both values are now stated with the reason, and the comment warns against unifying them again.

  Getting this backwards is not a compile error and not a wrong result: the open is refused `EINVAL`, so directory listing simply stops working on the arch that was guessed wrong. Both directions have now been observed on real hardware.

### Changed
- #439 is closed as a non-defect. `fs.read_dir` works on aarch64 with the correct constant, so the aarch64 gate 0.24.1 put on `read_dir:lists_children` is removed and the test runs on every arch again.

### Note
The native aarch64 CI leg added in 0.24.1 is what caught this, one release after it was introduced rather than silently. qemu-aarch64 had also been reporting it correctly all along; it was discounted because qemu-riscv64 disagreed, and both were right about their own arch.


## [0.24.1] - 2026-08-07

A wrong flag constant that made directory listing impossible on two of three linux arches, and the CI change that found it.

### Fixed
- system: **`O_DIRECTORY` is `0o200000` on every linux arch mach targets, not `0x4000`.** It was arch-gated, with aarch64 and riscv64 given `0x4000`, which is `O_DIRECT`'s value. Opening a directory with `O_DIRECT` is refused `EINVAL`, so `fs.read_dir` could not list anything on either. x86_64, aarch64 and riscv64 all take this flag from `asm-generic/fcntl.h`, so the gate was both wrong and unnecessary. Found when a riscv64 self-host build first enumerated a source tree for briar-systems/mach#2539 and reported `error: invalid argument` (#436).

### Changed
- ci: **the aarch64 leg runs natively on `ubuntu-24.04-arm` instead of under qemu-user** (#438). qemu-user does not faithfully model the kernel ABI here: its aarch64 target accepts `0x4000` as `O_DIRECTORY` and refuses `0o200000`, while its riscv64 target does the opposite and agrees with the kernel header. The two disagree with each other, so a qemu leg cannot be what decides whether the syscall surface is correct. mach's own int harness keeps its aarch64 leg native for the same class of reason (briar-systems/mach#1885).

### Tests
- `std.filesystem.read_dir:lists_children` — there was **no `read_dir` test at all**, which is the actual reason a broken directory listing on two of three linux arches survived. It asserts the children are listed and that `.` and `..` are not reported as children, so it checks the listing rather than that the call returned.

### Known broken
- **`fs.read_dir` does not work on aarch64** (#439). With the corrected flag the directory open is still refused `EINVAL` on real hardware, so the platform is broken independently of the constant. The new test carries an explicit aarch64 gate naming that issue; removing the gate is how the fix is verified. `os.read_dir`'s getdents64 handling is unverified on aarch64, since the open never succeeds and the loop has never executed there.


## [0.24.0] - 2026-08-07

Settles the OS-layer filesystem contracts that differed silently between backends. Every fix here is a case where the public docstring described one behaviour and at least one backend did another, and no caller in tree happened to notice.

### Fixed
- system: **`os.rename` on windows now replaces an existing destination.** It wrapped `MoveFileA`, which fails with `ERROR_ALREADY_EXISTS` whenever the destination exists, contradicting `fs.rename`'s own docstring and diverging from linux and darwin, which both call POSIX `rename(2)`. That broke the write-a-temp-then-rename-into-place pattern in exactly the case it is used in, and mach#2475 hit it across every writer that rebuilds an existing output. Now `MoveFileExA` with `MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH`. `MOVEFILE_COPY_ALLOWED` is deliberately not set, because POSIX `rename` fails across devices rather than silently copying and so should this. One divergence remains and is now documented rather than implied: `REPLACE_EXISTING` does not apply to a directory destination, so renaming a directory onto an existing empty directory still fails on windows where POSIX succeeds (#414).
- system: **`os.getcwd` on darwin no longer overruns a caller buffer.** It called `fcntl(F_GETPATH, buf)` and never looked at `size`. XNU receives no capacity for `F_GETPATH` and writes up to `MAXPATHLEN` bytes into the destination regardless, so any caller supplying a smaller buffer could be overrun even though the signature documents `size` as the capacity. The path is now read into a `MAXPATHLEN` scratch and copied out only when it fits, with a path too long for the destination reported as `ERANGE` the way linux reports it. `std.process.env.current_dir` supplies 4096 bytes, so nothing in tree was reaching it (#409).
- system: **`os.getcwd`'s return value meant two different things.** Linux passed the raw syscall's length through, which includes the terminator, while darwin and windows reported the string length. The docstring said "length of path" on all three. Linux now reports the path length, matching the other two and the wording. `current_dir` only tested `n <= 0 || n >= cap`, which is why an off-by-one in a documented length went unnoticed (#432).
- system: **`os.getcwd` on windows reported success for a call that wrote nothing.** `GetCurrentDirectoryA` overloads its return with the size *required* when the destination is too small, writing nothing, and the wrapper passed that through as a non-negative result. A caller that did not separately compare the result against its own capacity would read an untouched buffer and believe it held a path. It is now `ERANGE`, matching linux and darwin (#433).

### Changed
- `ERANGE` is now defined in the darwin and windows errno blocks, alongside linux's.
- `fs.rename`'s docstring states that an existing destination file is replaced, and that replacing an existing *directory* is not portable.

### Tests
- The `getcwd` capacity and length assertions are carried by **all three backends** rather than only the one they were written against. The os layer is target-gated, so each backend's tests run on its own CI leg; stating the same rule three times is what stops the three implementations diverging again, which is how every defect in this release arose.
- `fs.rename:replaces_existing_destination` asserts the destination carries the **source's** bytes rather than merely existing, so it cannot pass against a rename that quietly did nothing.

## [0.23.0] - 2026-08-07

Adds the shell-execution and working-directory half of the process surface, so a consumer never hand-assembles a shell invocation again, and fixes the darwin x86_64 entry under `--pie`.

### Added
- process: `std.process.exec.run_shell(command, cwd, envp)` — run a command through the host interpreter in a caller-supplied directory. **A command line's encoding is a property of the program being spawned**, so an argv-taking API has to pick a convention, and the CRT convention that `build_cmdline` picks is not the one `cmd.exe` implements: an embedded `"` becomes `\"` and cmd takes those bytes literally. Any caller assembling its own shell invocation therefore corrupts commands carrying quotes, which is how anyone writes a path containing a space. posix hands `sh -c <command>` straight to `execve`, so argv passes through with no encoding step to get wrong. windows resolves the interpreter from `%ComSpec%` and emits `"<comspec>" /s /c "<command verbatim>"`, where `/s` makes cmd strip exactly the first and last quote and keep everything between, so the caller escapes nothing (#424, PR #423).
- system: `os.spawn_in`, `os.spawn_redirected_in`, and `os.spawn_shell` on all three backends — spawn with an explicit child working directory. The chdir happens **in the child**, so the parent's cwd is untouched and the directory never enters the command line, which is what let a `cd <dir> &&` prefix corrupt it before. linux relies on `SPAWN_CLONE_FLAGS` omitting `CLONE_FS` so the child holds its own filesystem context; darwin forks, which copies it; windows passes `lpCurrentDirectory` (#422, PR #423).

### Fixed
- runtime: `std.runtime.darwin.x86_64` — the entry now selects its argument-block contract at compile time on `$mach.build.pie`, because **darwin x86_64 has two entry contracts and the image's load command picks which one is used**. A `--pie` image is emitted with `LC_MAIN`, which dyld CALLs like a C `main` (argc/argv/envp in `rdi`/`rsi`/`rdx`, `[rsp]` holding dyld's return address); a non-PIE image is still entered by the kernel with `LC_UNIXTHREAD` and the block on the stack. The entry only ever implemented the stack form, so under `--pie` it captured dyld's return address as `argc`, pointed `argv` one slot past it, and corrupted every `std.process.env` read. The selector is the same request bit the Mach-O writer gates `LC_MAIN` on, so the entry command in the image and the code at the entry cannot disagree. `aarch64` is untouched — arm64 darwin is always PIE and was already on the register convention (mach#2576, PR #421).
- README pointed at a `docs` directory that does not exist; the documentation lives in `doc` (external contribution, PR #413).

### Changed
- system: `std.system.os.darwin.shared.FCNTL_GETPATH` is now **`F_GETPATH`**, matching the name every other library uses for fcntl 50. A **breaking rename** for anything referencing the constant directly; `os.getcwd` is unaffected (external contribution, PR #413).
- The interpreter for `run_shell` is resolved explicitly and must stay that way. Passing the program through `lpCommandLine` with a NULL `lpApplicationName` would let `CreateProcess` search **the current directory before System32**, so a `cmd.exe` committed into a repository would win over the real one — binary planting via a hostile checkout, on tools whose job is building untrusted source. It would also make windows the only backend that searches at all, since `execve` resolves nothing. Callers needing a PATH lookup for a user-named program should do it explicitly and PATH-only (#425).

### CI
- The backend matrix now **cross-compiles the windows and darwin backends**, which were previously never built by CI — only linux was, so a target-gated module could break without any job going red. `test/backends/verify.sh` asserts the gated modules were genuinely compiled rather than silently skipped, so the job cannot pass vacuously (#426, PR #427).

### Verification
- 761/761 linux-x86_64 tests.
- CI green on build, cross-arm64, cross-riscv64, and the new cross-backends job.
- `run_shell` was **run**, not merely compiled, on windows: the child started in the requested directory, a quoted command round-tripped intact, and the parent's cwd was byte-identical after. Sabotaging the cwd path to pass `nil` fails the cwd test, and routing the identical quoted command through the CRT-convention encoder instead of `run_shell` fails where `run_shell` passes — a direct A/B on the defect.
- **Caveat:** that windows run was under **Wine 11.14, not real Windows**. A genuine-runner fixture is tracked on the mach side (mach#2587).
- The darwin entry fix was re-verified independently of its PR by building the backend smoke test both ways and reading the emitted image: `--pie` yields `cmd LC_MAIN` with a prologue that stores `rdi`/`rsi`/`rdx` RIP-relative, and no flags yields `cmd LC_UNIXTHREAD`. This release is the first in which CI compiled the darwin backends at all, via the new cross-backends job.
- **Caveat:** the non-PIE darwin x86_64 image is malformed in ways unrelated to this release — short `__PAGEZERO`, base one page low, and no section commands (mach#2599). The `--pie` path, which is what arm64 darwin and every `--pie` x86_64 build use, is unaffected.

## [0.22.0] - 2026-08-05

### Added
- compress: `std.compress.inflate` — DEFLATE decompression (RFC 1951) covering stored, fixed-huffman, and dynamic-huffman blocks. The decoder is a **resumable state machine** rather than a one-pass loop: every point at which it can run out of input or output is a state, so a huffman symbol, a match, or a code-length table may straddle a chunk boundary and resume on the next call. That is what lets a caller feed PNG IDAT chunks one at a time without concatenating them first. Back-references always resolve through a 32 KiB circular window rather than through the caller's output buffer, so output can be drained in pieces of any size; the window is the only allocation and comes from the caller's allocator. `decompress` drives the stream and reports `NEED_INPUT` / `OUTPUT_FULL` / `DONE` with bytes consumed and written; `finish` distinguishes a stream that ended from one that was cut short. `decompress_into` and `decompress_alloc` are one-shot conveniences over the same core (#416).
- compress: `std.compress.zlib` — RFC 1950 framing over the inflate core, validating the header and verifying the adler32 trailer. Preset dictionaries (`FDICT`) are rejected rather than silently ignored (#416).
- compress: `std.compress.gzip` — RFC 1952 framing over the inflate core, parsing the optional `FEXTRA` / `FNAME` / `FCOMMENT` / `FHCRC` header fields and verifying the header checksum when present, plus the crc32 and length trailer. One member is decoded; bytes after the first member's trailer are left unconsumed (#416).
- crypto: `std.crypto.hash.crc32` and `std.crypto.hash.adler32` — the checksums the wrappers need, both with a one-shot and an incremental surface. They sit beside `fnv1a` as non-cryptographic digests and are documented as error-detecting only. CRC-32 is a general module rather than a gzip-private helper because PNG chunk integrity needs it independently of gzip (#416).

Compression (deflate encoding) is deliberately not included.

## [0.21.0] - 2026-08-03

### Removed
- bmos: the `std.system.bmos` kernel API, `std.runtime.bmos` entry point, and the `std.system.panic` bmos arm (all added in 0.20.0). bmos support now lives in the external `mach-bmos` package, selected by the platform tag (`os=freestanding` + `platform="bmos"`, mach 4.4.0), so std no longer carries a parallel bmos arm. Unblocks removing `OS_BMOS` / `$mach.os.bmos` from the compiler (mach#2426).

## [0.20.2] - 2026-07-28

### Fixed
- system: `std.system.os.darwin.shared.getcwd` — replace the bogus `SYS___GETCWD` (304, which is actually `psynch_cvsignal` on XNU) with the correct libc-free approach: `open(".")` + `fcntl(F_GETPATH)` + `close()`. The previous implementation never worked on darwin; the buffer was never written to (#406, #2327).

## [0.20.1] - 2026-07-27

### Fixed
- system: `std.system.os.darwin.shared.getcwd` — return string length on success instead of 0 to match the cross-platform `os.getcwd` contract (#2327).

## [0.20.0] - 2026-07-26

Adds the `bmos` arm — support for [ReturnInfinity's BareMetal](https://github.com/ReturnInfinity/BareMetal) exokernel, whose compiler-side target shipped in mach 4.3.0.

### Added
- system: `std.system.bmos` — the BareMetal kernel API. BareMetal exposes no syscalls; its entire interface is a table of **fixed absolute addresses** called through indirectly (`b_output` at `0x100018`, and six siblings at an 8-byte stride). This module wraps all seven as named constants rather than raw bytes, which mach 4.3.0's `call [imm]` form (mach#2398) made expressible, plus the `b_system` sub-functions: `output`, `input`, `system`, `timecounter`, `shutdown`, `nvs_read`, `nvs_write`, `net_tx`, `net_rx`. The register moves follow `libBareMetal.c`; the convention is **not** SysV (PR #400, mach#2396).
- runtime: `std.runtime.bmos` — the `x86_64` entry point. BareMetal enters a program at the **first byte of a flat image** and expects it to `ret`, and it does two things a hosted loader would do that this kernel does not: it neither guarantees a 16-byte-aligned `RSP` nor zeroes `.bss`. `_start` is `#[naked]` (a compiler frame would sit between the alignment and the callee), parks the entry `RSP`, aligns it, calls `main(0, nil)`, restores and returns. The `.bss` half is handled in the compiler instead, by storing the flat image's zero-fill (mach#2402) (PR #400).
- panic: a `bmos` arm — writes the message through `b_output`, then enters a **halt loop**. Deliberately neither of the obvious alternatives: a plain `ret` would make this the only panic arm on any platform that *does not terminate*, returning into the failed program and looking to an operator exactly like a clean exit; `b_system`'s `SHUTDOWN` terminates but powers the machine off, taking the message with it. The loop rather than a bare `hlt` is required because interrupts are enabled and `hlt` resumes on the next timer tick (PR #400).

### Changed
- Both new modules gate their **declarations**, not merely their imports. `mach test` compiles every module on a linux build even where nothing imports them, so an ungated `_start` is a second definition of linux's — `multiple definition of '_start'`. darwin and windows avoid this only by spelling their entry `start` / `mainCRTStartup`; `bmos` shares linux's spelling (PR #400).

## [0.19.0] - 2026-07-25

Adds the constant-time crypto substrate, SHA-3, derive helpers, terminal/line input and the SIMD/float math follow-ups, and overhauls the string, io, filesystem, path and process surfaces. Panics now terminate deliberately on every supported OS instead of dying by trap.

### Added
- crypto: `std.crypto.ct` — constant-time primitives over `^` secrets, each `#[oblivious]`: `mask_*`/`select_*` masked branchless merge, `is_zero_*`/`eq_*`/`lt_*`/`gt_*` comparisons returning a secret 0/1 flag, `eq_bytes` whole-buffer compare with no early exit, `lookup_*` masked full-table scan replacing a secret index, `zeroize`, and `begin`/`end` for the hardware data-independent-timing mode. Comparisons use the language's own operators, which mach lowers branch-free on all three machine ISAs; the merges are masked arithmetic because no operator selects without branching. `begin` reports `false` on every target today — aarch64's `msr DIT` is not yet in mach's inline-asm surface (mach#2352), x86_64's DOITM is ring-0 only, and riscv64's Zkt has no mode bit (PR #391, mach-std#304, mach#1643).
- math: `std.math.float` — scalar floating-point roots and transcendentals in plain Mach: `sqrt_f32`/`rsqrt_f32` (Newton refinement) and `sin_f32`/`cos_f32`/`asin_f32`/`acos_f32` (range-reduced minimax/Taylor). Each public f32 entry evaluates in f64 and narrows, so the result is accurate to under one f32 ulp; no hardware sqrt/transcendental instruction is used, pending SIMD-capable inline-asm encoders (PR #389, mach-std#376).
- math: `quat_slerp` — true spherical linear interpolation over the shortest great-circle arc at constant angular velocity, on the new `acos_f32`/`sin_f32`; falls back to the normalized lerp for near-parallel inputs. `quat` now consumes the shared `std.math.float` roots instead of its private bit-seed `rsqrt` (PR #389, mach-std#376).
- simd: signed saturating add/sub — `adds_i8x16`/`subs_i8x16`/`adds_i16x8`/`subs_i16x8` in `std.simd.saturate` clamp to the type's `[MIN, MAX]`, detecting overflow in the mask domain and blending the saturated lanes with `select`. Adds `splat_i8x16`/`splat_i16x8` to `std.simd.shuffle` (PR #389, mach-std#376).
- derive: generic, macro-free derive helpers over `$fields` — `eq[T]` (structural equality), `hash[T]` (FNV-1a fold, `eq`-consistent), and `fmt[T]` (debug `{name=value, ...}`), each walking a record's fields at comptime via `$each`/`v.[f]`. Eligible fields are scalar numerics (integers of any width and floats, plus defs like `bool`/`char`); any other field type is rejected at comptime with a clear `$error` (PR #388, mach-std#285).
- terminal: raw single-key keyboard input for game loops — `enable_raw`/`disable_raw`/`is_raw`/`flush_input` mode control and `poll_key`/`poll_key_decoded` per-frame polling over a tagged `Key` type, with linux, darwin, and windows backends (PR #379).
- input: canonical stdin line input — `read_line`/`read_line_from` strip a trailing newline, null-terminate, and error on overflow rather than truncating silently (PR #379).
- crypto: SHA-3 family (FIPS 202) — Keccak-f[1600] permutation and byte-oriented sponge (`crypto/hash/keccak`), plus SHA3-256, SHA3-512, and the SHAKE128/SHAKE256 XOFs, each pinned to NIST known-answer vectors (PR #385).
- filesystem: the surface completed around the `std.io` reader/writer API, including `remove_dir` and a test suite (PR #380).
- format: `sprint` — an allocating formatter, which frees its buffer on a fill-pass error rather than leaking it (PR #380).
- encoding: an explicit-endianness binary encoder (PR #380).
- types: the `view` module (PR #380).
- path: `has_separator` and `seg_count` (PR #380).
- allocator: a fixed-buffer allocator (PR #380).
- net: TCP read timeout via `SO_RCVTIMEO` (PR #380).
- json: float members emitted through `field_f64` / `value_f64` (PR #380).

### Changed
- manifest: Re-touched the self-manifest to RFC-exact totality per mach#1964/mach#1979.
- **BREAKING** sync: thread userdata is threaded via `spawn_with`; callers passing userdata must move to the new entry point (PR #380).
- string: the module was overhauled for performance and a cleaner surface (PR #380).
- process: the env and exec layers are now allocating (PR #380).
- io: consumers realigned with the reader/writer API; the entry point moved to `src/lib/libstd.mach` and `io.buffer` was dropped (PR #380).
- memory: word-wide `raw_copy` / `raw_fill` / `raw_equal` (PR #380).

### Fixed
- panic: a panic terminated by executing `hlt`, a **privileged** instruction — in user mode that raises #GP, which the kernel delivers as SIGSEGV, so every internal error exited **139** and was indistinguishable from memory corruption at the shell. The three architectures did not even agree (aarch64 and riscv64 trapped to SIGTRAP, 133). Panics now `exit_group` with **255**, matching `std.system.os.abort()`, on linux x86_64 / aarch64 / riscv64 (PR #394, mach#2369).
- panic: `std.system.panic` dispatched as `$if linux { ... } $or { ...darwin... }`, so **"not linux" meant "darwin"** and a Windows build compiled darwin syscall numbers into the message write — a panic there printed nothing at all. The trailing terminator block was arch-gated with **no OS gate whatsoever**, applying `hlt`/`brk`/`ebreak` to every OS. Each OS now owns an explicit arm with a real Windows path over `GetStdHandle`/`WriteFile`/`ExitProcess`, and an unknown OS is refused at compile time instead of silently inheriting another platform's syscalls (PR #398, mach-std#397).
- os/darwin: the x86_64 `bsdthread` stack is aligned at the kernel entry point, establishing the stack-entry ABI contract (PR #377, mach#2104).
- string: `str_region_equals` no longer measures the haystack (PR #380).
- fs: `stat` mode width is normalized across platforms (PR #380).

## [0.18.0] - 2026-07-07

Overhauls the build manifest and test manifests to comply with the v2 build system schema.

### Changed
- manifest: Migrated self-manifest and test manifests to v2 schema (`[artifact.*]`).

## [0.17.0] - 2026-07-04

Harden no-libc `--pie` linux binaries with static-PIE self-relocation and fatal
`PT_GNU_RELRO` re-protection, add process-parallelism primitives, and grow a
unified JSON stack — streaming NDJSON emit, float parsing, and RFC 8259
escaping. Makes `[target.linux-arm64]` permanent behind a qemu CI lane, and
fixes the critical arm64 `--pie` startup crash and windows mixed-DLL link
correctness. Built with mach 2.14.1.

### Added

- chrono: `format_duration` — renders a `Duration` into a caller-supplied buffer
  as a human string (`0ms`, `<1ms`, `Nus`, `Nms`, `N.Ns`, `NmNs`; minutes is the
  top band, negatives carry a leading `-`), returning the null-terminated `str`
  aliasing the buffer or `nil` when capacity is short. A 24-byte buffer holds
  every i64 duration; ASCII-only, no allocation (mach#1774).
- format: `{:<N}` left-align spec flag — a `<` immediately after `:` writes the
  value then space-pads on the right; the zero flag is ignored for left-align.
  Right-align specs (`{:N}`, `{:0N}`, `{:08x}`) are byte-identical (mach#1774).
- runtime/linux: static-PIE self-relocation — a no-libc `mach build --pie` image
  applies its own ELF `R_*_RELATIVE` relocations before `main`. `_rt_relocate`
  recovers the load bias from the kernel auxv (`AT_PHDR` vs the link-time
  `PT_PHDR`) and slides every `.rela.dyn` entry; it is position-independent by
  construction, runs from `_rt_init`, and is gated on `$mach.build.pie` so a
  non-PIE build links none of it (mach#1727).
- runtime/linux: `PT_GNU_RELRO` re-protection — after applying the RELATIVE
  relocations, `_rt_relocate` `mprotect`s the linker's `PT_GNU_RELRO` region
  (relocated constants in `.rodata`, mapped writable for self-relocation) back to
  `PROT_READ`, so those constants are read-only before `main`. Page-exact and
  reloc-independent: it captures `AT_PAGESZ`, gates on the region being a whole
  number of runtime pages, and skips (leaving it writable) on a kernel page
  larger than the image's 4 KiB segment alignment (mach#1778).
- process: `exec.spawn_redirected` — spawn without waiting, with stdout and/or
  stderr bound to caller-supplied descriptors (stdin stays inherited); and
  `exec.wait_any` — block until any child exits, returning the reaped child's
  handle. POSIX `wait(-1)` semantics on every platform (the windows layer
  multi-waits across its tracked child handles) (#331).
- system: `os.cpu_count` — the number of CPUs available to the process; linux
  popcounts the `sched_getaffinity` mask (honouring taskset/cgroup cpusets),
  darwin reads `hw.ncpu` via `__sysctl`, windows uses
  `GetActiveProcessorCount(ALL_PROCESSOR_GROUPS)`. Never less than 1 (#331).
- data/json: streaming NDJSON emitter — `Object`/`Array` with `object_begin`/
  `object_end`, the nesting primitives `object_end_value`/`field_object_begin`/
  `field_array_begin`/`array_end`/`array_object_begin`, and the members
  `field_str`/`field_str_or_null`/`field_null`/`field_i64`/`field_bool` write
  one-object-per-line JSON (objects nest onto a single line) through a
  caller-owned `io.Writer`, plus `write_json_string` for a lone escaped string
  literal. `mach.cli.json` moves into std as the one JSON emission home; the
  tree `emit` and the streaming surface now share a single escape core
  (`escape_unit`) with an explicit policy: `ESCAPE_VERBATIM` (structural, UTF-8
  verbatim) for `emit`, and `ESCAPE_ENSURE_ASCII` (RFC 3629 decode to `\uXXXX`,
  astral surrogate pairs, U+FFFD on invalid input) for the stream. Both surfaces
  are byte-identical to their pre-unification output (#338).
- data/json: float number parsing — numbers now accept the full RFC 8259 grammar
  (`int frac? exp?`); a number carrying a fraction or exponent parses as a float
  (correctly rounded through `std.text.parse`'s bignum decimal→f64 machinery over
  the zero-copy source span), while integer-looking numbers still yield an `i64`
  on the byte-identical path. `Value` gains `value_is_float` and `value_float`
  (an integer widens to `f64`); `value_number` is unchanged, and `emit` writes
  floats in shortest round-trippable form (#349).
- data/json: `value_string_decode(v, buf, len) -> Result[usize, str]` — resolves a
  string value's raw on-wire escapes into logical bytes in a caller buffer, the
  inverse of the emit escaper. Handles `\" \\ \/ \b \f \n \r \t` and `\uXXXX` (a
  high+low surrogate pair combines into one astral code point via the validated
  `std.text.utf8` encoder), and errors on malformed escapes. The parser keeps its
  zero-copy raw-bytes representation; decoding is paid only at the consumption
  point, resolving the parse-vs-emit representation asymmetry (#340).
- build/ci: a permanent `[target.linux-arm64]` (aarch64/linux/aapcs64) makes std
  cross-buildable to aarch64 out of the box, and a `cross-arm64` CI lane
  cross-builds the unit suite and runs it under `qemu-aarch64` for an automatic
  aarch64 regression signal over the full suite (#280).

### Fixed

- runtime/linux: RELRO re-protection is now fatal on any failure. `_rt_relocate`'s
  `PT_GNU_RELRO` re-protection was best-effort — it skipped a region not congruent
  with the runtime page and ignored the `mprotect` result. Now that the ELF writer
  aligns every segment to the target's max page (≥ any supported kernel page,
  mach#1845), the region is always a whole number of runtime pages, so an absent
  `AT_PAGESZ`, a congruence mismatch, or a failed `mprotect` is a broken
  environment or a violated layout contract. The extracted `relro_reprotect`
  panics naming the violated invariant in each case — the glibc stance, matching
  `os.page_size`'s `AT_PAGESZ` precedent (#336) — so a `--pie` binary either runs
  fully hardened or dies loudly; no silent-unhardened path remains (#347).
- runtime/linux: `_rt_relocate` now re-protects the RELRO segment's actual mapped
  extent — taken from its backing `PT_LOAD` and rounded up to `AT_PAGESZ` — rather
  than the ELF writer's page-padded `p_memsz`. On a 4 KiB-page aarch64 kernel the
  padded `PT_GNU_RELRO` `p_memsz` (64 KiB, mach#1845) spanned an unmapped gap, so
  the `mprotect` failed with `ENOMEM` and, being fatal (#347), crashed every
  `--pie` binary at startup. Std half of the arm64 startup fix (mach#1885).
- system: `os.page_size` on linux now returns the runtime `AT_PAGESZ` the
  entrypoint captures from the auxiliary vector at startup, instead of a
  hardcoded 4096 — correct on aarch64 kernels configured for 16 KiB or 64 KiB
  pages. The runtime publishes the auxv page size into the OS layer
  (`capture_pagesz`) right after `_envp`, post-relocation, giving page_size() one
  source of truth; `std.runtime.linux.reloc` keeps its own pre-relocation read
  for the RELRO mprotect. `AT_PAGESZ` is mandatory on linux, so page_size()
  panics when it is unavailable rather than fabricating a default (#336).
- data/json: `emit` now escapes string values and object keys per RFC 8259 —
  `"` → `\"`, `\` → `\\`, control bytes (0x00–0x1F) via the short escapes
  `\b \t \n \f \r` or else `\u00xx`, all other bytes (including valid UTF-8)
  verbatim. Values or keys holding a quote, backslash, or control byte previously
  emitted invalid JSON (#337).
- system/os/windows: every `ext fun` (61 kernel32 imports plus the windows
  runtime entrypoint) now carries an explicit `#[library]` decorator naming its
  providing DLL. The unattributed imports previously relied on the COFF fallback
  binding them to dependency 0 — correct only while `kernel32.dll` sorted first —
  so the first mixed-DLL link (e.g. also linking `glfw3.dll`) mis-bound whole DLL
  sets and hit `STATUS_ENTRYPOINT_NOT_FOUND` at load. Purely additive (#334).

## [0.16.2] - 2026-06-28

Enter aarch64 darwin executables through the `LC_MAIN` register convention and
correct three darwin syscall numbers, so arm64-darwin binaries run. Built with
mach 2.9.0.

### Fixed

- runtime/darwin: enter the aarch64 `_start` through the PIE `LC_MAIN` register
  convention — capture argc/argv/envp from x0/x1/x2 as dyld hands them, instead
  of reading them off the stack. darwin arm64 executables are `LC_MAIN` images
  (#324).
- os/darwin: correct the `mkdirat` (475), `unlinkat` (472), and `faccessat`
  (466) syscall numbers; the prior 464/466/468 were wrong (464 is
  `openat_nocancel`), so directory and path operations hit the wrong trap once
  arm64-darwin binaries actually ran (#324).

## [0.16.1] - 2026-06-28

Rewrite the aarch64 darwin `_start` entry in mach's inline-asm dialect so
aarch64-darwin links. Built with mach 2.9.0.

### Fixed

- runtime/darwin: rewrite the aarch64 `_start` in mach's inline-asm dialect —
  bare immediates, an explicit `lsl`+`add` for the envp scale, and no explicit
  stack realignment (sp is 16-byte aligned on kernel entry). The prior standard
  ARM syntax used `#`-prefixed immediates (mach's comment char), a 4-operand
  shifted-register add, and a bitmask-immediate `and`, all of which mach's
  dialect rejects — so darwin-aarch64 could not link. Semantics are preserved
  (#320).

## [0.16.0] - 2026-06-28

Add a riscv64-linux target — runtime entry, syscall layer, and atomics — with a
qemu-backed CI lane, and fix the darwin entry so the darwin cross-build links and
encodes. Built with mach 2.9.0.

### Added

- runtime: riscv64-linux `_start` entry plus the linux syscall stubs and os
  module for riscv64 (#306).
- sync/atomic: riscv64 atomic arms built on the A extension (`.aqrl` AMOs,
  `lr.d`/`sc.d`, and FENCE barriers) (#308).
- ci: a cross-riscv64 qemu lane that exercises the riscv64-linux runtime end to
  end.

### Fixed

- runtime/darwin: export `_rt_argc` / `_rt_argv` / `_rt_envp` with `#[symbol]` so
  the darwin entry links instead of failing with `undefined symbol: _rt_argc`
  (#314).
- os/darwin: load the aarch64 syscall number and arguments with `ldr` instead of
  `mov`, which rejected the slot-bound operands at encode time (#315).
- doc: rework the linux `page_size` docstring so it no longer trips the doclint
  'documented component' warning (#310).

## [0.15.0] - 2026-06-25

Expose the FNV-1a seed as a `pub val FNV_INIT` constant and publish the offset
and prime, replacing the `init()` accessor. The compiler's type interners fold
from the constant seed directly. Built with mach 2.5.9.

### Changed

- crypto/hash: `fnv1a` exposes `pub val FNV_INIT` (and `pub` `FNV_OFFSET` /
  `FNV_PRIME`) instead of `pub fun init()`. Callers fold from the constant seed
  rather than a function that returned it (#1600 on briar-systems/mach).

### Removed

- crypto/hash: `fnv1a.init()` is removed in favour of `FNV_INIT` (breaking; no
  in-tree consumers).

## [0.14.1] - 2026-06-23

Restore linear-time `str_region_equals`, eliminating a whole-source scan that
made the compiler's parser quadratic and stalled stdlib-heavy front-end builds.
Built with mach 2.5.2.

### Fixed

- string: `str_region_equals` no longer calls `str_len` over the entire source
  buffer to bounds-check. The parser's keyword matcher (`at_kw`) calls it per
  keyword probe per token, so the whole-source scan made parsing O(file²) and
  caused multi-second pauses during the front-end of large builds. The scan is
  now bounded to the compared region with a NUL-terminator guard, restoring
  linear-time comparison (#301).

## [0.14.0] - 2026-06-19

Migrate all decorator syntax from backtick form to `#[attr]`. Built with mach 2.3.0.

### Changed

- all: migrate decorators to `#[attr]` syntax (`symbol`, `library`) across runtime
  entrypoints and system OS bindings.

## [0.13.0] - 2026-06-19

Process spawning no longer copies the parent's address space, so `mach test`
and other fork-heavy programs stay robust on swapless `vm.overcommit_memory=0`
hosts. Built with the mach 2.0.1 compiler.

### Fixed

- os: `spawn`/`spawn_redirected` (linux) now `clone(CLONE_VM|CLONE_VFORK|
  SIGCHLD)` the child onto a private stack and a pinned trampoline instead of
  `fork()`. Sharing the address space skips fork's copy-on-write commit
  accounting, so spawn no longer fails with `ENOMEM` on a swapless
  `vm.overcommit_memory=0` host (e.g. GitHub runners), and the fix benefits
  every fork-heavy mach program. Verified on x86_64 and aarch64 (mach#1487).

### Changed

- allocator: the generic `deallocate[T]` now returns `Result[bool, str]` —
  ok(true) on success (including the nil-pointer / count == 0 no-op), err on a
  non-zero status — aligning it with `allocate`/`reallocate`. `deallocate_raw`
  stays the raw i64 primitive; callers that inspected the status were updated
  (#291).

### Documented

- format: documented that `f32` widens to `f64` and prints as that value (no
  f32-specific shortest round-trip), with added tests for f32 widening, the
  smaller integer widths (i8/i16/i32, u16/u32), and negative signed hex (#293).

## [0.12.0] - 2026-06-19

The v1.7 collapse — every legacy comptime spelling is gone, replaced by the
new-only forms. Built with the mach v1.7.0 compiler.

### Changed

- comptime: migrated to the provenance-rooted build namespace — every
  `$mach.target.{os,arch,pointer_width}` read is now `$mach.build.*` (#283).

### Removed

- the legacy `$<sym>.symbol` / `$<sym>.library` setter directives, replaced by
  leading backtick `` `symbol("…")` `` / `` `library("…")` `` decorators (the
  `mach.toml [os.*] libs` link set is unchanged; the decorator only routes to it)
  (#283).

## [0.11.0] - 2026-06-19

Format and print are rebuilt on the v1.7 comptime variadic packs, which also
**re-enables variadic formatting on aarch64-linux** — the C-style `va_list`
machinery and its arch gates are gone, so `format`/`print` work on every target.
Float support is now complete: correctly-rounded parsing *and* shortest
round-trippable formatting. Built with the mach v1.7.0 compiler.

### Added

- format: `write_f64` — correctly-rounded shortest float formatting (dragon4),
  and a `{}` hole on an `f64` (#282).
- text: correctly-rounded `parse_f64` (round-trippable) via exact `std.math.bignum`
  (a fixed 128-limb big-int) (#287, #288).

### Changed

- format/print rewritten onto comptime variadic packs — `vformat`/`format`/
  `printf`/`eprintf`/`printlnf`/`eprintlnf` take a `va: ...` pack consumed by
  `$each` + `$type_of` dispatch, monomorphized per call. `{}` is type-directed
  (integers decimal; `str`, `ptr`, `f64`), with `{:c}` (byte→char), `{:x}`/`{:X}`
  hex, width and `0`-padding, and `{{`/`}}` escapes. Writes are `Result`-threaded,
  the returned count is the true bytes written, and hole/arg-count mismatches
  error both ways (`ERR_FEW_HOLES`/`ERR_MANY_HOLES`) (#282).
- **aarch64-linux variadic formatting re-enabled** — `format`/`print` are no
  longer arch-gated; they work on aarch64 under AAPCS64 (resolves #276) (#282).

### Removed

- the C-style `va_arg`/`va_start`/`va_list` machinery, replaced by comptime packs
  (#282).

## [0.10.0] - 2026-06-13

Filesystem symlink and recursive-removal primitives, giving the compiler's
dep machinery `symlink`/`remove_all` to replace its `ln -s`/`rm -rf`
shell-outs (cross-platform, including native windows).

### Added

- `std.filesystem.symlink(target, linkpath)` creates a symbolic link
  (`symlink(2)` on posix, `CreateSymbolicLinkA` on windows). Relative targets
  are preserved verbatim so links keep resolving after their containing tree
  is moved. The windows path requests unprivileged creation and reports a
  privilege refusal as "operation not permitted". This gives the compiler's
  dep machinery a primitive to replace its `ln -s` shell-out (#257).
- `std.filesystem.remove_all(a, path)` removes a file, directory, or symbolic
  link recursively, depth-first. Symbolic links are removed as links and never
  followed, so a link pointing outside the tree leaves its target untouched;
  removing a missing path succeeds. Replaces the dep machinery's `rm -rf`
  shell-out (#257).
- `std.filesystem.info_link(p)` is the `lstat` counterpart of `info_path`,
  reporting a symbolic link's own metadata without following it.
- `std.system.os.symlink(target, linkpath)` wires the new OS primitive through
  the linux, darwin, and windows layers.

## [0.9.0] - 2026-06-13

Native-windows temp-file support: the temp directory is resolved per-OS at
use time (GetTempPathA on windows, $TMPDIR with /tmp fallback on posix). With v0.8.0's
loader fixes this completes the std side of the compiler's native windows
CI lane (briar-systems/mach#1351); the exec-fixture half of #258 was already
fixed in v0.7.0's OS-gated tests and ships via the pin bump.

### Added

- `std.system.os.temp_dir(buf, cap)` resolves the OS temporary directory at
  use time under the `env.get` truncation contract. Lookup order is per-OS:
  posix consults `$TMPDIR` and falls back to `/tmp`; windows uses
  `GetTempPathA` (`TMP` → `TEMP` → `USERPROFILE` → the windows directory).
  `std.types.path.is_separator` is now public.

### Fixed

- `std.filesystem.temp_create` no longer hardcodes `/tmp`, which does not
  exist on native windows; it resolves the temp directory per call via
  `os.temp_dir`, fixing temp-file creation (and everything routed through it)
  on windows while preserving posix behavior (#258).

## [0.8.0] - 2026-06-12

Native-windows loader compliance: the wait-on-address family is pinned to its
real apiset DLL (mach exes previously failed to load on real windows), and the
path module understands drive-letter and UNC absolute roots. Unblocks the
compiler's native windows CI lane.

### Added

- `std.types.path` now recognizes windows absolute roots: drive-letter
  roots (`C:\`, `C:/`) and UNC roots (`\\server\share`) are absolute, and
  `is_root`/`filename`/`extension`/`stem`/`parent` never split inside them
  (`parent("C:\foo")` → `C:\`, `parent("\\server\share\foo")` →
  `\\server\share`, each root being its own parent). A bare drive reference
  `C:` is drive-relative — a root unit but not absolute, matching Win32.
  POSIX behavior is unchanged (#248).

### Fixed

- Windows `WaitOnAddress`/`WakeByAddressSingle` are now pinned to
  `api-ms-win-core-synch-l1-2-0.dll` (added to `[os.windows] libs`). Real
  windows' kernel32 does not export the wait-on-address family — only wine's
  does — so the unpinned imports bound to kernel32 and the native loader
  rejected every mach exe with `STATUS_ENTRYPOINT_NOT_FOUND` before main
  (#253).

## [0.7.0] - 2026-06-12

Windows-stabilization release: native process spawning (CreateProcess backend
with stdio redirection and capture), correct per-DLL import attribution
(ws2_32/advapi32), dual-separator path parsing, RFC 6761 localhost resolution,
and darwin fork/vfork child-indicator fixes. Requires mach v1.5.0 (per-symbol
DLL attribution).

### Added

- `std.process.exec.capture(pathname, argv, envp, buf, cap) Result[Capture, str]`
  — run a child and collect its stdout into `buf`, draining the pipe to EOF so a
  child outproducing the buffer never blocks; always reports the full output
  length, so `len > cap` signals truncation (raw bytes, no terminator slot — a
  `len == cap` capture is complete, unlike `env.get` whose boundary is
  `ret >= cap`). Backed by a new `std.system.os.spawn_redirected(pathname,
  argv, envp, stdin_fd, stdout_fd, stderr_fd)` stdio-redirection primitive
  (fork + per-stream dup2 + exec, -1 inheriting the parent's stream; child
  exits 126 on redirect failure, 127 on exec failure) on linux and darwin,
  onto which `spawn` now collapses (#188, capture half).
- Native windows exec backend: `spawn`/`spawn_redirected`/`run`/`capture`
  over `CreateProcessA` + `WaitForSingleObject` + `GetExitCodeProcess`, with
  argv joined per the windows command-line quoting rules (a joined line over
  the 32 KiB limit fails with `E2BIG` instead of truncating), `envp` mapped
  to a CreateProcess environment block (nil inherits), and stdio redirection
  via `STARTF_USESTDHANDLES` with inheritance scoped to exactly the child's
  std handles through `PROC_THREAD_ATTRIBUTE_HANDLE_LIST` (inherit flags are
  restored after the spawn, so concurrent spawns cannot leak pipe ends into
  unrelated children; a spawn with no redirection inherits the parent's
  streams natively). The read path treats a broken anonymous pipe as EOF so
  `capture` drains cleanly. `environ()` is now populated from
  `GetEnvironmentStrings` (hidden `=X:` drive-cwd entries excluded) rather
  than always nil (#221, #188 windows half). `os.WNOHANG` is now forwarded
  portably alongside `wait`/`wait_pid`.
- `std.system.os.windows.running_under_wine() bool` — detect the wine
  compatibility layer by probing ntdll for the wine-only `wine_get_version`
  export. The two `std.sync.thread` spawn/join tests use it to skip under
  wine, whose kernel32 lacks the `WaitOnAddress`/`WakeByAddressSingle`
  exports that real windows 8+ provides; the thread sync code is unchanged
  and correct on real windows (#244).

### Fixed

- Windows DLL import attribution: the winsock bindings (`WSAStartup`,
  `WSAGetLastError`, `socket`/`bind`/`listen`/`accept`/`connect`/`sendto`/
  `recvfrom`/`shutdown`/`setsockopt`/`send`/`recv`, `closesocket`) now import
  from `ws2_32.dll` and `SystemFunction036` (RtlGenRandom) from `advapi32.dll`
  via the compiler's per-symbol `$<sym>.library` attribution, instead of every
  import collapsing onto `kernel32.dll` and aborting at call time. `ws2_32.dll`
  and `advapi32.dll` are added to the windows link libraries, and the `SleepW`
  binding is renamed to its real export `Sleep` (#235, #241).
- `std.net.dns.resolve` now resolves `localhost` and any `.localhost`
  subdomain to `127.0.0.1` per RFC 6761, without consulting the hosts file or
  a nameserver, so loopback resolution is portable on platforms (e.g. windows)
  whose hosts file ships localhost commented out; `lookup_hosts` stays a pure
  hosts-file reader (#242).
- darwin `fork()` now reads the XNU child-indicator register (rdx on
  x86_64, x1 on aarch64) and returns 0 in the child instead of the child
  PID, so `spawn`/`spawn_redirected` take the exec path in the child rather
  than duplicating the parent program (#232).
- darwin `vfork()` reads the same XNU child-indicator register as `fork()` and
  returns 0 in the child instead of the child PID, fixing the identical
  child-indicator bug in the previously plain `syscall0` wrapper (#234).
- windows `spawn`/`spawn_redirected` now reserve a process-table slot before
  `CreateProcessA`, so an exhausted table fails with `EAGAIN` without launching
  a child that could never be waited on; a `WAIT_FAILED` in `wait`/`wait_pid`
  now purges the dead handle (best-effort close + slot freed) instead of
  leaking the slot — the wait-any path probes each snapshot handle, purges the
  unwaitable ones, and retries the multi-wait once so one poisoned handle
  cannot block reaping of healthy children (#238).
- `std.types.path` parsing (`is_abs`/`is_root`/`filename`/`extension`/`stem`/
  `parent` and `join`'s separator-already-present check) now accepts both `/`
  and `\` as component separators on windows, matching the Win32 file APIs,
  while construction still emits the platform separator and `parent` preserves
  the input's leading separator for root results; posix is unchanged (`\`
  stays a legal filename byte). Fixes 7 `/`-form path tests under windows
  (#243).

## [0.6.0] - 2026-06-12

Bug-clearing release: all three known-failing tests are fixed for real (thread
clone race, json key lookup, env PATH harness dependency), and the environment
vector is now accessible. The thread fix required a breaking `spawn` signature
change, hence the minor bump.

### Added

- `std.process.env.environ() **u8` — the captured environment vector (`_envp`),
  forwarded through every OS layer next to `getenv`; documented always-nil on
  windows until a windows environment-block reader exists (#188, accessor half).
- `std.data.json.value_key_len(v, index) usize` — byte length of an object key,
  parallel to `value_key` (#196).

### Changed

- **BREAKING**: `std.sync.thread.spawn(f: fun()) Thread` is now
  `spawn(f: fun(), t: *Thread)`. The handle is caller-owned and initialized in
  place: the child thread writes its completion flag through the handle, so the
  record must live at a stable address for the thread's lifetime — a by-value
  return handed the child the address of a dead frame and made `join` wait
  forever (#195).
- json object keys keep their byte lengths (`keys_len` parallel array);
  `value_find` compares length-bounded and key emission uses the stored length
  instead of assuming null termination. `value_key` is documented as
  non-null-terminated (#196).
- the `env: get PATH` test is harness-independent: it asserts termination and
  repeatability when PATH is inherited instead of requiring an inherited
  environment the test harness does not currently provide (#197).

### Fixed

- thread spawn/join no longer deadlocks: parent/child discrimination after
  `clone` happens entirely in registers (the child jumps straight to the
  trampoline), eliminating the shared-stack-slot race under `CLONE_VM` (#195).
- `json.value_find` matches keys again — lookups previously failed for every
  key because non-terminated key slices were compared null-terminated (#196).

## [0.5.0] - 2026-06-12

Manifest migrated to the v1.4.0 format and windows link requirements declared
once via the os overlay, plus the memory/string primitives added since 0.4.2.

### Added

- `std.memory.raw_equal(a, b: ptr, n: usize) bool` — allocation-free byte-wise memory
  comparison with documented nil contract (n==0 vacuously true; equal pointers trivially
  true; one-sided nil with n>0 is false) (#204).
- `std.memory.equal[T](a, b: *T, n: usize) bool` — typed wrapper over `raw_equal` (#204).
- `std.types.string.view_index_char(v: StrView, c: char) Result[usize, str]` — first
  occurrence of a character within a view (#204).
- `std.types.string.view_contains_char(v: StrView, c: char) bool` — membership test
  delegating to `view_index_char` (#204).
- `[os.windows] libs = ["kernel32.dll"]` os overlay — std's windows runtime link
  requirement, declared once and cascaded to every windows consumer build via the
  v1.4.0 manifest os-component overlay.

### Changed

- `mach.toml` converted to the v1.4.0 manifest schema: `dir_src`/`dir_out`/`dir_dep`
  become `src`/`dep` plus explicit `out`/`obj`/`ir`/`asm`/`tests` path templates;
  `[targets.linux]` becomes `[target.linux]`; the library `mode = "library"` /
  `entrypoint = "lib.mach"` pair becomes `[lib.std] entry = "lib.mach" kind = "static"`.
  v1.4.0 reads only this format.
- `data/toml`: internal `str_eq_n` removed; call site migrated to `memory.raw_equal`
  (behavioral match: both are byte-wise n-byte comparisons over `str = *char = *u8`) (#204).

## [0.4.3] - 2026-06-11

Patch release: process exit now terminates all threads on linux.

### Fixed

- `_start` (linux x86_64) and the linux OS-layer process-exit paths
  (`terminate`, backing `process.exec.exit`/`abort`/panic, and the spawn
  child's exec-failure exit) used `SYS_exit`, which ends only the calling
  thread — any program with a live non-main thread hung after `main`
  returned. All process exits now use `SYS_exit_group`; thread exits keep
  `SYS_exit`. darwin (`exit` ends the whole task) and windows
  (`ExitProcess`) were already correct (#205).

## [0.4.2] - 2026-06-10

Patch release: SysV stack-alignment fix in the program entrypoint.

### Fixed

- `_start` (linux and darwin x86_64) entered every callee with an 8-byte
  misaligned stack, violating the SysV call invariant — invisible to pure-Mach
  programs but a SIGSEGV for any C callee using aligned SSE accesses (#200).

## [0.4.1] - 2026-06-10

First tagged release carrying the 0.3.0 and 0.4.0 work (neither was tagged);
`main` advances from 0.2.5 straight to 0.4.1.

### Fixed
- Corrected the expected length in the `ip: ipv4_format` test — a single-octet
  address such as `127.0.0.1` formats to 9 bytes, not 7. The function was
  correct; only the test assertion was wrong.

### Known Issues
These tests fail or hang under `mach test` and are tracked for follow-up. All
three are gaps in modules added during the 0.4.x rework (after 0.2.5), not
regressions:
- `thread: spawn and join` / `thread: is_done after join` deadlock — the clone
  parent/child discrimination is a shared-memory race ([#195](https://github.com/briar-systems/mach-std/issues/195)).
- `json: value_find on object` never matches — object keys are stored as
  non-null-terminated source slices but compared with `str_equals` ([#196](https://github.com/briar-systems/mach-std/issues/196)).
- `env: get PATH returns positive length` — the std code is correct; `mach test`
  execs the test binary with an empty environment ([#197](https://github.com/briar-systems/mach-std/issues/197)).

## [0.4.0] - 2026-03-10

### Added
- Multi-target OS layer with darwin (x86_64, aarch64) and windows (x86_64) backends
- Socket primitives in the OS layer (sock_create, sock_bind, sock_listen, sock_accept, sock_connect, sock_sendto, sock_recvfrom, sock_shutdown, sock_setopt)
- OS-level random_fill primitive (getrandom on linux, getentropy on darwin, RtlGenRandom on windows)
- Thread primitives for darwin (bsdthread_create, ulock) and windows (CreateThread, WaitOnAddress)
- aarch64 atomic backend (ldaxr/stlxr)
- New modules: chrono, encoding (hex, base64), format, io (buffer, reader, writer), log, math, process (args, env, exec), rand (xoshiro256**)
- New collection types: bitset, deque, heap, set, sort
- Page allocator, char type, utf8 module, json parser, crypto/hash (sha256, sha512)
- Platform-specific runtime modules for linux, darwin, and windows

### Changed
- Restructured OS layer: extracted constants into per-ISA files, added shared.mach for cross-platform values, proper forwarding chains through ISA → OS → os.mach
- Removed non-portable symbols from os.mach surface (syscall wrappers, CLOCK_*, wait flags, EINTR_MAX_RETRIES, huge page sizes)
- Rewrote crypto/rand to use os.random_fill — eliminated OS-specific backend
- Rewrote net/tcp, net/udp, net/dns to use OS layer socket primitives — eliminated OS-specific backends
- Eliminated thread globals on all platforms (stack-based parameter passing on linux, lpParameter on windows)
- Updated core types, allocator, collections, memory, print, and filesystem modules

### Removed
- Legacy platform/ abstraction layer (replaced by system/os/)
- Superseded modules: fmt, stream, time, text/ascii, text/builder, text/buffer_writer, types/int, io/bytebuf

## [0.3.0] - 2025-11-18

### Added
- `std.collections` with new `Slice` type for safer array/slice handling
- Added `std.os` and `std.arch` modules and implementations for platform/architecture detection
- Introduced readonly pointers.

### Changed
- Complete rework of most modules to be up to date with latest Mach language features including readonly pointers, the removal of slices, and the new native `str` type.
- Complete rework of the fundamental structure of the standard library.
- Too many to reasonably count.

### Fixed
- Several bugs across all modules.

## [0.2.5] - 2025-11-17

### Fixed
- Corrected import and syntax errors in `semver.mach`
- Fixed `Path` cloning function to properly initialize `Path` struct from cloned `String`
  - NOTE: This fix addresses an issue where the previous implementation *correctly* cast a `String` to a `Path`. `Path` is an alias for `String`, so this should be allowed, but was causing sema errors. Patch for now.

## [0.2.4] - 2025-11-17

### Added
- Added `Semver` type and parsing functions in `src/types/semver.mach`

## [0.2.3] - 2025-11-17

### Changed
- Removed `list_new` function in favor of direct `List` initialization with error handling via `Option`.

## [0.2.2] - 2025-11-17

### Changed
- Migrated the dedicated compiler modules into the main `mach` repository for separation of concerns.

### Fixed
- Stabilized `List` initialization and deallocation to avoid dangling state during collection reuse.

## [0.2.1] - 2025-11-15

### Fixed
- Updated OS conditional checks to use '$mach.build.target.os' for platform-specific imports

## [0.2.0] - 2025-11-15

### Changed
- Moved runtime logic to new system/runtime.mach file and updated imports accordingly

## [0.1.1] - 2025-11-15

### Fixed
- Removed unnecessary dereference operator in realtime_timespec function for windows
- Added missing import for std.types.size and updated function signature for get_system_time_as_file_time for windows
- Standardized import formatting and added missing syscall constants for darwin

## [0.1.0] - 2025-11-15

### Added
- Initial release of mach-std as a standalone standard library
- Core type system with List, Option, Result, and String types
- Platform-specific runtime support for Linux, Darwin, and Windows
- System modules including memory management, time, and environment handling
- I/O modules for console, filesystem, and path operations
- Text processing utilities (ASCII, parsing)
- Data serialization support (JSON, TOML)
- Cryptographic hashing functionality
- Language tooling modules (lexer, parser, AST, compiler driver)
- Cross-platform system call abstractions
- Memory manipulation functions (memset, memcpy)
- Runtime entry points and panic mechanisms for all supported platforms

### Changed
- Migrated from main mach repository to dedicated mach-std repository
- Standardized string type usage to `String` across the codebase
- Refactored function naming for consistency (e.g., `length` to `len`)
- Updated to use instance method syntax for string formatting
- Improved error handling patterns with Result and Option types
- Enhanced platform-specific implementations for better consistency

### Fixed
- String handling in format functions with proper pointer dereferencing
- Environment variable retrieval to use direct file reading on Linux
- UTF-16 to UTF-8 conversion for Windows argument handling
- Conditional compilation directives for platform-specific code
