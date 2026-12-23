# std 10.x to 11.0.0

std 11.0.0 builds with mach 8.23.0 or later. Nothing here is rewritten by `mach migrate`. The compiler refuses every old form below except those under "changes the compiler does not report", so read that section first.

## changes the compiler does not report

| 10.x | 11.0.0 |
| --- | --- |
| files std opens, and handles from `std.system.os.open` and `pipe`, are inherited across `exec` | they are not. Call `std.system.os.set_inheritable` on a handle a child must keep |
| `socket.BindOptions{reuse_address: a, reuse_port: b}` | the record has a new first field `flags`, and a literal that omits it asks for a blocking socket that children inherit. Start from `socket.bind_options()` and set fields |
| `std.net.async.listen_with` and `bind_datagram_with` take blocking from the caller | they always ask for a nonblocking socket. `non_inheritable` is the caller's to set |
| `std.net.ip.ipv4_format`, and `addr_format` of an IPv4 address, return the bytes written to a short buffer | they return the length of the full text. Test `n >= cap` before using it as a length |
| `std.filesystem.read_bytes` reports a refused allocation as `FsError.read{ReadError.alloc}` | `FsError.alloc`, as `read_string` does |
| `os.error_kind` of a process that is gone is `OTHER` | `NOT_FOUND` |
| an `Allocator` or `SecretSource` record built by hand | set the new fields `Allocator.fn_zallocate` and `SecretSource.fn_ready`. `fn_zallocate` stays nil for a backend that cannot tell which of its memory is already zero |

## the open file is std.io.stream's

`File`, `STDIN`, `STDOUT`, `STDERR`, `IoVector`, `SEEK_SET`, `SEEK_CUR`, `SEEK_END`, `close`, `sync`, `read`, `write`, `write_vector`, `seek`, `reader` and `writer` moved from `std.filesystem` to `std.io.stream`. `std.filesystem` keeps what works by path, and its `open`, `create` and `open_append` return a `std.io.stream.File`.

```mach
# before
val r: res[filesystem.File, io_error.Error] = filesystem.open(path);
filesystem.close(?f);
# after
val r: res[stream.File, io_error.Error] = filesystem.open(path);
stream.close(?f);
```

## collection queries take a pointer

`is_empty`, `length` and `capacity`, with their `_by` and `_keyed` forms, in `std.collections.map`, `set`, `deque` and `heap`, and `is_empty`, `get` and `set` in `std.collections.slice`, take a pointer to the collection.

| 10.x | 11.0.0 |
| --- | --- |
| `map.length[K, V](m)` | `map.length[K, V](?m)` |
| `map.length[K, V](@p)` | `map.length[K, V](p)` |

## failures say what failed

A native failure is a `std.io.error.Error`, with a `kind`, a `code` and an `operation`, where it was a bare `i64`. A failure that a later close or removal followed keeps both.

| 10.x | 11.0.0 |
| --- | --- |
| `EnvError.native`, `DirError.native`, `ThreadError.native`, `WaitStatus.failed`, `std.allocator.Error.release` hold an `i64` | an `io_error.Error`. The old number is `e.native.code` |
| `os.error_message(e.native)`, `os.error_kind(e.native)` | `os.message(e.native)`, `e.native.kind` |
| `EnvError.native{code}` | `EnvError.native{os.error(code, io_error.OP_READ)}`, naming the operation that failed |
| `FsError`'s `e.alloc`, `e.read`, `e.write` | `e.alloc.error`, `e.read.error`, `e.write.error`. `cleanup_code` beside `error` is a close or removal that failed afterwards, 0 for none |
| `DirError.native{ENOTSUP}` on a host with no user folders | `DirError.unsupported` |
| `exec.Error.unsupported` | removed, as nothing returned it |
| `exec.error_message`, `filesystem.transaction.error_message` | `exec.message`, `filesystem.transaction.message` |
| `std.encoding.hex.encode`, `encode_upper` and `decode` return a count, 0 for every failure | `res[usize, hex.Error]`, `hex.Error` being `full`, `odd` or `digit`. Empty input is `ok{0}` |
| `std.io.file.transfer` fails with an `io_error.Error` | `TransferError{bytes, error}`, so `r.err` becomes `r.err.error` |
| `val p: ptr = os.map_file(h, off, n, prot);` with nil for a failure | `var p: ptr = nil;` and `os.map_file(h, off, n, prot, ?p)`, which returns 0 or a negative code |

## teardown and allocator backends return their failure

`filesystem.entries_dnit`, `listed_dnit` and `native_names_dnit`, `process.env.environ_dnit` and `io.writer.memory_dnit` return `err[std.allocator.Error]` where they returned nothing. `memory.buffers.dnit` and `memory.table.init` return it where they returned a `bool`.

| 10.x, in an allocator backend | 11.0.0 |
| --- | --- |
| `fn_deallocate` and `heap.Source.fn_release` return `i64` | `err[std.allocator.Error]` |
| `ret 0;` | `ret err[A.Error].ok{};` |
| `ret code;` for a failed system call | `ret err[A.Error].err{A.Error.release{os.error(code, io_error.OP_RELEASE)}};` |
| a code of its own for a block it does not hold | `ret err[A.Error].err{A.Error.invalid{}};` |
| `if (a.fn_deallocate(..) == 0)` | `if (sel freed.ok)` on the result |

`std.allocator.heap` and `std.allocator.testing` answer `invalid` for a foreign or already freed pointer, where they answered `release`.

## wait words are u32

`os.thread_wait`, `thread_wait_until` and `thread_wake` take a `*u32` and a `u32`, and `os.thread_spawn` and `thread_join` take `reclaimable: *u32`. The word a thread sleeps on becomes a `u32`, read and written by the new `atomic.load_u32`, `store_u32`, `cas_u32`, `exchange_u32`, `fetch_add_u32` and `fetch_sub_u32`. `std.sync.mutex.Mutex`, `std.sync.once.Once.state` and the `once` values `PENDING`, `RUNNING`, `COMPLETE` and `FAILED` are `u32`, which code that only calls their functions does not notice.

## std.net

| 10.x | 11.0.0 |
| --- | --- |
| `tcp.listen_with_flags(ep, backlog, flags)`, `tcp.listen_with_options(ep, options, flags)` | `options.bind.flags = flags;` and `tcp.listen_with(ep, options)` |
| `udp.bind_with_flags(ep, flags)`, `udp.bind_with_options(ep, options, flags)` | `options.flags = flags;` and `udp.bind_with(ep, options)` |
| `udp.socket_set_recv_timeout`, `udp.local_endpoint`, `udp.remote_endpoint` | `udp.socket_set_read_timeout`, `udp.socket_local_endpoint`, `udp.socket_remote_endpoint` |
| `driver.runtime`, `source`, `backend`, `slots`, `slot_live`, `backend_destroyed`, `lock` of either async `Driver` | the same names under `driver.core` |
| `Driver.allocator`, `net.async.local.Driver.cleanup_code` | `driver.core.runtime.allocator`, `driver.core.teardown` |
| `std.net.async.retired` | `std.io.opening` |
| `net.local.unix` and `net.local.windows` `listen`, `connect`, `accept`, `bind` | the same names in `std.net.local` |
| their `start_listener`, `write`, `shutdown_write`, `close_stream`, `close_listener`, and `windows.read` | `net.local.listener_start`, `stream_write`, `stream_shutdown_write`, `stream_close`, `listener_close`, `stream_read` |
| their `create_stream(value, async, out)`, `connect_start` and `connect_begin` | `net.local.raw.create_stream(async, out)`, `connect_start` and `connect_begin` |
| their `peer_identity(handle, server_side, out)` | `peer_identity(handle, out)` |

## other moved and removed names

| 10.x | 11.0.0 |
| --- | --- |
| `types.string.str_copy(a, s)` | `text.string.str_dup(a, s)`, whose failure is the `std.allocator.Error` itself |
| `encoding.binary.Cursor`, `cursor(data, len, order)` | `Decoder`, `decoder(data, len, order)` |
| `filesystem.transaction.recover(alloc, held, leaf)`, `recover_native` | the same without `alloc` |
| `std.filesystem.native` | `std.system.os`, same names |
| `io.runtime.NativeEvent` | `system.os.IoCompletion`, same fields |
| `std.runtime.windows.x86_64`, `aarch64` | `std.runtime`, or `std.runtime.windows.start` |

## operating system modules

Code that uses `std.system.os` alone is touched only by `map_file` and the wait and thread calls above.

| 10.x | 11.0.0 |
| --- | --- |
| `system.os.darwin.x86_64`, `darwin.aarch64`, `windows.x86_64`, `windows.aarch64` | `system.os.darwin` or `system.os.windows`, with `_envp` and `thread_exit_wipe` in their `shared` module |
| `thread_spawn`, `thread_block`, `thread_block_enter`, `main_thread_block`, `thread_exit_wipe`, `stack_bounds` in a linux architecture module | `system.os.linux.thread` |
| any other name of a linux architecture module but `TLS_LAYOUT`, `thread_pointer`, `thread_pointer_set`, `thread_clone` and `thread_leave` | `system.os.linux` or `system.os.linux.shared` |
| `linux.shared.page_size_unpublished` | `page_size` |
| `linux.hosted.thread_spawn` with seven thread parameters | one `*std.system.os.linux.handoff.Task` |
| `darwin.libsystem.signal` | `system.os.signal_install(signal, handler, 0, false, nil)` |
| `windows.local_endpoint_path` | `system.os.native_spelling`, or `net.local.endpoint.filesystem_native` for an endpoint |
| windows `spawn_grouped`, `spawn_redirected_grouped` and the grouped and detached `spawn_redirected_in` forms with `job_out` | the same without it. The returned pid names the group for `terminate_group` and `probe_group` |

An operating system module of your own exports the new shapes of `map_file` and the wait and thread calls, and these new members:

- files: `O_NOFOLLOW`, `O_NONBLOCK`, `X_OK`, `stat_mode`, `stat_birth`, `set_inheritable`, and `unlink_force`, `temp_dir` and `read_link`, each with its `_native` form
- processes: `terminate_group`, `kill_group`, `probe_group`, `spawn_command_line`, `terminal_reclaim`, `known_folder`, `environment_name_compare`, `process_watch`, `process_unwatch`, and `spawn_redirected_in_grouped`, `spawn_redirected_in_detached` and `spawn_redirected_in_foreground`, the last three and `environment_name_compare` with their `_native` forms
- signals and the console: `SignalAction`, `signal_install`, `signal_restore`, `signal_raise`, `signal_ignored`, `console_watch`, `console_unwatch`
- threads and events: `thread_wake_all`, `IoCompletion`, `io_queue_poll` and the `IO_EVENT_*` values

# std 9.x to 10.0.0

std 10.0.0 pairs with mach 7.

## secret storage split by capability

`std.memory.secret` held allocation, the entropy fill and positioned file transfers in one module, so importing it for an allocator demanded the entropy, files and pages capabilities. Each part now sits where its capability lives, and a caller needs only the capabilities of what it calls. The old names are gone, with no forwarding.

| 9.x | 10.0.0 | needs |
| --- | --- | --- |
| `std.memory.secret.allocate`, `deallocate`, `allocate_typed`, `deallocate_typed`, `typed_aligned`, `accept_unlocked`, `ALIGN`, `Borrow` and `borrow_*` | unchanged, in `std.memory.secret` | pages |
| `std.memory.secret.random_fill(data, len)` | `std.crypto.rand.fill_secret(data, len)` | entropy |
| `std.memory.secret.read_at(file: usize, data, len, file_offset)` | `std.io.file.secret.read_at(file: io.handle.FileHandle, data, len, file_offset)` | files |
| none | `std.io.file.secret.write_at`, the direct write the read never had | files |
| `std.memory.secret.borrow_read_at(file: usize, borrow, ...)`, `borrow_write_at` | `std.io.file.secret.borrow_read_at(file: io.handle.FileHandle, borrow, ...)`, `borrow_write_at` | files and pages |

The file transfers take the `FileHandle` (`f.handle` of a `filesystem.File`) where they took its raw value, and refuse an invalid handle as `INVALID` before the kernel is called. `std.memory.secret.borrow_span`, which resolves a span of a live borrow, is public. `filesystem.read_secret`, `read_secret_of` and `read_secret_native` need pages beside files, no longer entropy. On wasi the typed forms take a `T` with public bytes: secret storage there is fresh heap pages welded to its type, as on every other host, in place of a 16 MiB `^u8` region, and `std.system.os.wasi.welded` is gone.

## bool is u1 (#1005)

`std.types.bool.bool` is now `def bool: u1`, and `true` and `false` are `u1`. A `u1` is one byte holding 0 or 1, which comparisons, `&&`, `||`, `!` and `sel` produce and a condition requires. It has `&`, `|`, `^`, `==` and ordering, and no arithmetic. std builds with mach b039331 or later. `mach migrate` rewrites the alias and every `asm` head, and the compiler warns of the two forms below while the family moves. `[project] mach` is `^7`.

| 9.x | 10.0.0 |
| --- | --- |
| `if (flags & 1)` | `if ((flags & 1) != 0)`, or hold the value in a `bool` |
| `val n: u8 = a == b;` | `val n: u8 = (a == b)::u8;`, or declare `n` as a `bool` |
| `total + ok` with `ok: bool` | `total + ok::usize` |
| `v::bool` keeps the low byte of `v` | `v::bool` asks whether `v` is non-zero |
| a `bool` field in a record an OS reads or writes | the platform's width: `i32` for windows `BOOL`, `u8` for NT `BOOLEAN` |
| `asm x86_64`, `asm aarch64`, `asm riscv64`, `asm riscv32` | `asm x86-64`, `asm armv8-a`, `asm rv64i`, `asm rv32i` |

`std.format` renders a `u1` as `0` or `1`, as it rendered a `bool` before, and `std.derive` takes a `u1` field. `std.crypto.ct`'s flags stay `^u8`: `eq`, `lt`, `gt`, `is_zero` and the `mask_*` and `select_*` over them read and write the same values. A comparison of secrets written directly is a `^u1`, so a flag taken from one is cast, as `(a == b)::^u8`.

## one wipe path, $zeroize (#1019)

`memory.zero[T]` wipes every `T` with a secret byte through `$zeroize`, so a wipe of a type mixing public and secret bytes now survives optimization as a wipe of a wholly secret type does. `ct.zeroize`, `ct.zeroize_plain` and the typed release in `std.memory.secret` sit on the same intrinsic, in place of the per-architecture assembly kernel. Their signatures do not change. Code holding a `*T` of any `T` can call `$zeroize(p, count)` itself, with no cast.

## constant-time functions switch the timing mode themselves (#1137)

std no longer turns PSTATE.DIT on at start or on each thread it spawns, and no longer reads the linker's `__mach_dit_required` cell. A `#[constant_time("soft")]` function now sets the mode on entry and clears it on return where it set it. std publishes `__mach_timing_available` before main, 1 when the processor provides DIT and the process may switch it, and the function runs without the mode where it is 0. Code that relied on DIT being on for a whole thread outside constant-time functions calls `std.crypto.ct.begin` or `std.system.dit.enable` on that thread.

| 9.x | 10.0.0 |
| --- | --- |
| none | `std.system.timing.mode()`, answering `AVAILABLE` or `UNAVAILABLE` from the processor alone |
| `dit.required()`, `dit.decide`, `dit.init`, `dit.enter_thread`, `dit.SKIP`, `dit.ENABLE`, `dit.REFUSE`, `dit.REFUSAL` | removed. `dit.publish` sets the availability byte, `dit.available()` reads it |
| `dit.enable()`, `dit.read()`, `dit.DIT_BIT` | kept, and `dit.disable()`, `dit.engage()` and `dit.PROVIDED` are new |

## thread-locals and wide integers (#1109, #1110)

`#[thread] var` works on every host: each thread gets its own copy of the template, and the whole block is wiped when a thread std runs ends. On aarch64 and riscv64 linux the thread's block now sits just below the thread pointer, so `thread_block()` there no longer returns the raw thread pointer. `vformat` renders `u256`, `i256`, `u512` and `i512`, and `std.text.parse` gains `parse_u128` through `parse_i512` with `_exact` forms. std builds with mach 9fc6a4ad or later, which reads the v7 decorator spellings.

## std.args, a plain argument parser (#1021, #1150)

`std.args` is new in 10.0.0: 9.x has no argument parser. It parses arguments against a description and judges only the user's input. A root `args.Command` has `args.Command`s nested under it to any depth, each with a slice of `*args.Flag`, so `mach dep add` is `dep` with `add` nested under it. Nothing validates the description, and a wrong description is the program's bug. std.args injects no `--help`, `-h`, `--version` or `help` command, reserves no short spelling and defines no exit codes. A program declares its own.

A flag has a long spelling without its dashes, an optional short byte, a value placeholder when it takes a value, `repeat`, `negatable` for `--no-name`, and optional help text. Every flag may occur any number of times. A single read answers the last occurrence and `values` walks them all. A flag is read while a command that lists it is the one matched, so a flag shared by several commands is listed by each, by the same address. `parse(?ROOT, args.of(argc, argv))` reads from argument 1. While the command matched so far has nested commands, a word in the operand place names one of them. It refuses only an unknown flag, a missing value, an unknown command and an operand count outside the matched command's bounds, and `args.describe` writes the message.

The development branch carried an earlier engine (#1113) with a `CommandSet` of `CommandSpec`s and `ActionSpec`s, `FlagSpec` rows, relations, removed spellings, exit notes and generated help. It was never released. For code written against it:

| development branch before #1150 | 10.0.0 |
| --- | --- |
| `args.FlagSpec{name: "--out", value: "path", arity: args.ARITY_VALUE, doc: d, ...}` and an alias row `-o` | `args.Flag{long: "out", short: 'o', value: "path", repeat: false, negatable: false, help: d}` |
| `args.ARITY_FLAG`, `args.ARITY_VALUE`, `args.ARITY_ATTACHED` | a nil or empty `value` takes no value, any other takes one. An optional attached value has no form |
| `args.Occurs.once`, `collect`, `override` | `repeat`, which help marks. No occurrence is refused, and a single read answers the last |
| `args.TableRef` lists, `accepted` and `docs` | `flags`, a `Slice[*args.Flag]` from `std.collections.slice`, on each command |
| `args.CommandSet` with `program`, `version`, `title`, `footer`, `common`, `relations`, `removed` | the root `args.Command`, its `name` the program name. Shared flags are listed on each command that reads them |
| `args.CommandSpec` and `args.ActionSpec` | `args.Command{name, aliases, help, usage, flags, commands, operand_min, operand_max, passthrough}`. `id` is gone, so dispatch on the command's address |
| `summary`, `effect`, `grammar`, `exits`, `terminator`, `refused`, `refusal`, `constraints`, `examples` | `help` and `usage`, both optional. The rest is the program's own text |
| `truncate_at_sep` | `passthrough`, with the arguments after `--` read by `args.rest(?p)` as a `Slice[str]` |
| `args.Relation`, `args.Removed`, `args.Exit`, `args.PASSTHROUGH` | removed. The program checks its own combinations and names its removed spellings in its own refusal |
| `args.HELP`, `HELP_SHORT`, `VERSION`, `BUILTIN`, `HELP_COMMAND`, `RESERVED` | removed. Declare `--help` and `--version` flags, or a `help` command, and test them after `parse` |
| `args.EXIT_OK`, `EXIT_USER`, `EXIT_INTERNAL`, `EXIT_ENVIRONMENT`, `EXITS`, `exit_of` | removed. A program defines its own codes |
| `args.request`, `args.Request`, `args.Page`, `args_help.answer` | removed. Read `p.refusal`, then the program's own help and version flags, then dispatch on `p.command` |
| `args.parse(?SET, a, 1)`, `args.parse_command(?SET, ?C, a, 2)` | `args.parse(?ROOT, a)`. For a page of another command, parse the operands that name it, as `args.parse(?ROOT, args.of(argc - 1, ?argv[1]))` for `prog help <command>...` |
| `args.Invocation`, `inv.command`, `inv.action` | `args.Parsed`, `p.command` the last command matched, `p.depth`, and `args.command_at(?p, d)` for the path |
| `args.Refusal` cases `malformed`, `unknown_action`, `missing_action`, `unknown`, `inapplicable`, `removed`, `repeated`, `relation` | `unknown_flag`, `missing_value`, `unknown_command`, `operands`. A missing nested command is an operand count the program bounds |
| `args.on`, `value`, `latest` as `res[_, args.Misread]` | `args.on(?p, ?F)` a `bool`, `args.value(?p, ?F)` a `str`, `args.latest(?p, ?F)` an `opt[args.Hit]`. `Misread` is gone |
| `args.given` with implications, `args.values` as a `res` | `args.given(?p, ?F)` for an occurrence, `args.values(?p, ?F)` the walk itself |
| `args.operand(?inv, n)` as an index | `args.operand(?p, n)` as the `opt[str]` given |
| `Hit.flag` the canonical row and `Hit.spelled` | `Hit.flag`, the one flag either spelling names |
| `args_help.render(?SET, ?w, page, width)` and `args_help.HelpError` | `args_help.render(?p, ?w, width)`: the usage line, help text, nested commands and flag table of the matched command, failing only on the write |

A program's dispatch reduces to this:

```mach
var p: args.Parsed = args.parse(?ROOT, args.of(argc, argv));
if (sel p.refusal.some) {
    # write args.describe(?p, ?diag) and exit with the program's own code
}
if (args.given(?p, ?HELP)) {
    # write args_help.render(?p, ?out, args_help.terminal_width())
}
# run p.command
```

## a heap over a backing that never reclaims keeps its spans (#883)

`heap.allocator_source` reads the backing's `retains` flag once, when the source is built. Over a backing that does not reclaim, such as `allocator.fixed`, `allocator.arena` or `allocator.bump`, the source can no longer release, so the heap keeps every span it obtained and reuses it. Growing past the `init` budget again takes nothing more from the backing, where before each span handed back was lost to it. Over a reclaiming backing nothing changes.

The visible difference is teardown. `dnit` on such a heap leaves `mapped_bytes` at what the heap held, because the backing never took the spans back. Code that expected `mapped_bytes(h) == 0` after `dnit` there should reclaim through the backing instead, for example by resetting the fixed buffer. Set the backing's `retains` before calling `allocator_source`.

## filesystem.transaction takes its digest from the caller (#1003)

`prepare` and `prepare_bytes` no longer compute a sha-256. Their `want_digest: bool` parameter becomes `digest: *hasher.Hasher`, a caller-owned running digest the transaction feeds every byte written, or `nil` for none. `transaction_has_digest`, `transaction_digest` and the `Transaction` fields `digest` and `has_digest` are removed. The transaction never finishes or stores a digest, so any hash fits, whatever its output size.

`std.crypto.hash.hasher.Hasher` is `{ctx: ptr, fn_update: fun(ptr, *u8, usize)}`. The caller creates the hash state, passes a `Hasher` over it, and finishes it after `prepare` returns ok.

| 9.x | 10.0.0 |
| --- | --- |
| `prepare_bytes(..., mode, false, options)` | `prepare_bytes(..., mode, nil, options)` |
| `prepare_bytes(..., mode, true, options)` then `transaction_digest(t, ?out)` | `prepare_bytes(..., mode, ?hasher, options)` then finish the caller's own state |

```mach
# after
fun feed(ctx: ptr, data: *u8, len: usize) { sha256.update(ctx::*sha256.State, data, len); }

var state:  sha256.State = sha256.make();
var hasher: hasher.Hasher = hasher.Hasher{ctx: (?state)::ptr, fn_update: feed};
prepare_bytes(?t, ?alloc, claim, data, len, 0o644, ?hasher, options);
sha256.final(?state, ?digest[0]);
```

## filesystem.read_dir lists every entry (#1054)

`read_dir` returns `res[Vector[Listed], FsError]` in place of `res[Vector[str], FsError]`. `Listed` is `tag Listed: u8 { name: str; unspellable: NativeName; }`, with `NativeName` from `std.runtime.native.view`, one per entry, in directory order. A windows directory can hold a name with an unpaired surrogate, which has no UTF-8 spelling. Before, such a name failed the whole listing with EINVAL. Now it is listed in sequence as `unspellable`, with its name in native units, so the native forms can reach it, and the listing goes on. Only a fault of the directory itself fails the listing. On linux and darwin every entry is a `name`.

Release a listing with `listed_dnit(?entries)`, which frees every name of either kind and then the vector, in place of freeing each `str` and then `vector.dnit`. `read_dir_native(a, p)` lists a directory named in native units as `Vector[NativeName]`, released with `native_names_dnit`.

| 9.x | 10.0.0 |
| --- | --- |
| `val names: Vector[str] = read_dir(a, p).ok` | `val entries: Vector[Listed] = read_dir(a, p).ok` |
| `names.data[i]` | `val entry: Listed = entries.data[i]` then `if (sel entry.name) { ... entry.name ... }`, with `entry.unspellable` for a name with no UTF-8 spelling |
| `str_free(a, names.data[i])` for each, then `vector.dnit[str](?names)` | `listed_dnit(?entries)` |

## the environment reads in native units and passes on only by the inherit form (#1065)

Every spawn and exec, in `std.process.exec` and `std.system.os` alike, takes the child's environment as a tag in place of `envp: **u8`: `Environment` for the UTF-8 spawns and `NativeEnvironment` for the native ones. `Environment.inherit{}` hands the child this process's own environment, the native environment with no conversion: windows gives `CreateProcessW` a NULL environment and linux and darwin the envp the kernel gave the process, so a variable with no UTF-8 spelling reaches the child as it is. `Environment.given{envp}` hands it exactly the entries of a nil-terminated array, and a nil array is refused with `EINVAL`. A nil envp used to inherit on windows only, while linux and darwin handed the kernel a nil envp.

`std.process.env.environ()` returning `**u8` becomes `environ(a)` returning `res[Vector[Listed], EnvError]`, the UTF-8 listing for reading and editing variables. `Listed` is `tag Listed: u8 { variable: str; unspellable: NativeName; }`, one per entry in the order the environment holds them. A windows entry with no UTF-8 spelling, which before made the whole listing nil, is listed in place as `unspellable` with its variable name in native units, which `get_native` reads. On linux and darwin every entry is a `variable`. The vector and every entry are the caller's, released with `environ_dnit(?entries)`. `EnvError` gains `unavailable` for an environment that cannot be read. `environ_native()` is the environment in native units, kept for the life of the process.

`std.system.os.environ` and `std.system.os.windows.environ` are removed. `os.environ_native()` is the one capture and `os.getenv_native` reads one value in native units. `std.system.os.linux.environ` and `std.system.os.darwin.environ` remain.

| 9.x | 10.0.0 |
| --- | --- |
| `exec.run(path, argv, nil)` | `exec.run(path, argv, exec.Environment.inherit{})` |
| `exec.run(path, argv, env.environ())` to pass the environment on | `exec.run(path, argv, exec.Environment.inherit{})` |
| `exec.run(path, argv, (?envp[0])::**u8)` | `exec.run(path, argv, exec.Environment.given{(?envp[0])::**u8})` |
| none | `exec.run_native(path, argv, exec.NativeEnvironment.given{envp})`, or `.inherit{}`, which spawns from native units |
| `os.spawn(path, argv, envp)` | `os.spawn(path, argv, os.Environment.given{envp})`, or `os.Environment.inherit{}` |
| `val e: **u8 = env.environ()` then `e[i]` | `val entries: Vector[env.Listed] = env.environ(a).ok` then `if (sel entries.data[i].variable) { ... }`, with `.unspellable` for an entry with no UTF-8 spelling |
| `os.environ()` | `os.environ_native()`, or `env.environ(a)` for UTF-8 |

## `types.semver` is removed (#1085)

`std.types.semver` is removed, with `SemverError`, `semver_parse`, the predicates and `semver_compare`. Version handling is owned by mach, in its manifest version contract (`src/manifest/version.mach`), which parses build metadata, refuses empty identifiers and leading zeros per SemVer 2.0.0, and compares numeric prerelease identifiers by length. std keeps no replacement, so code that parsed or compared versions through std should use mach's version handling or carry its own parser.

| 9.x | 10.0.0 |
| --- | --- |
| `use std.types.semver.semver_parse;`, `semver_parse(s, a)` | removed; version handling lives in mach |
| `use std.types.semver.semver_compare;`, `semver_is_stable`, `semver_is_prerelease`, `semver_has_build` | removed; version handling lives in mach |

## `data.json` and `data.toml` move to packages (#1004)

`std.data.json` and `std.data.toml` are removed. JSON reading and writing is the mach-json package and TOML reading is the mach-toml package, each with the same public names, types and behaviour the std module had. Declare the package under its key and import each module by its source path in the package, so a name is qualified by the module that declares it instead of by `json` or `toml`.

```toml
[dep.json]
git = "https://github.com/briar-systems/mach-json"
version = "^0.1.1"

[dep.toml]
git = "https://github.com/briar-systems/mach-toml"
version = "^0.1.0"
```

| 9.x | 10.0.0 |
| --- | --- |
| `json.parse`, `json.MAX_DEPTH` | `use json.parse;` |
| `json.Value`, `json.Kind`, the kind constants, `json.dnit`, the `json.value_*` accessors | `use json.value;` |
| `json.value_string_decode` | `use json.decode;` |
| `json.emit`, `json.write_value` | `use json.write;` |
| `json.Object`, `json.Array`, the `object_*`, `array_*` and `field_*` writers, `json.value_f64`, `json.write_json_string` | `use json.ndjson;` |
| `json.JsonError` | `use json.error;`, or `use json.error.JsonError;` |
| `toml.parse`, `toml.parse_bytes` | `use toml.parse;` |
| `toml.get`, the `toml.get_*` readers, `toml.table_*`, `toml.array_*` | `use toml.lookup;` |
| `toml.Value`, `toml.Array`, `toml.Table`, `toml.Span`, the `TYPE_*` constants | `use toml.value;` |
| `toml.dnit` | `use toml.tree;` |
| `toml.escape`, `toml.datetime_literal`, `toml.DATETIME_LITERAL_MAX` | `use toml.write;` |
| `toml.MAX_VALUE_DEPTH` | `use toml.expr;` |
| `toml.TomlError` | `use toml.error;`, or `use toml.error.TomlError;` |

## the cryptographic hashes, checksums and compression move to packages (#1004)

The SHA-2 and Keccak hashes leave std for the mach-crypto package, and the checksums and compression leave for the mach-deflate package. Each package module has the same types and behaviour the std module had (mach-crypto's `sha512` also has a public SHA-384 `State384`, made by `make384`, which 9.x did not), and the same public names except its constructors and teardowns, which take the lifecycle names (mach#4484) listed in the second table below. Declare the package under its key and import the module by its source path in the package.

```toml
[dep.crypto]
git = "https://github.com/briar-systems/mach-crypto"
version = "^0.30.1"

[dep.deflate]
git = "https://github.com/briar-systems/mach-deflate"
version = "^0.1.1"
```

| 9.x | 10.0.0 |
| --- | --- |
| `use std.crypto.hash.sha256;` | `use crypto.hash.sha256;` |
| `use std.crypto.hash.sha512;` | `use crypto.hash.sha512;` |
| `use std.crypto.hash.keccak;`, `sha3_256`, `sha3_512`, `shake128`, `shake256` | `use crypto.hash.keccak;` and the same module names under `crypto.hash` |
| `use std.crypto.hash.crc32;`, `use std.crypto.hash.adler32;` | `use deflate.crc32;`, `use deflate.adler32;` |
| `use std.compress.inflate;`, `deflate`, `zlib`, `gzip` | `use deflate.inflate;` and the same module names under `deflate` |
| `use std.compress.format;`, or the `compress_format` re-export | `use deflate.format;` |

| 9.x | 10.0.0 |
| --- | --- |
| `sha256.init` | `sha256.make` |
| `sha256.init_secret` | `sha256.secret_init` |
| `sha256.destroy_secret` | `sha256.secret_dnit` |
| `sha512.init` | `sha512.make` |
| `sha512.init_secret384`, `sha512.init_secret512` | `sha512.secret384_init`, `sha512.secret512_init` |
| `sha512.destroy_secret384`, `sha512.destroy_secret512` | `sha512.secret384_dnit`, `sha512.secret512_dnit` |
| `keccak.init`, `sha3_256.init`, `sha3_512.init`, `shake128.init`, `shake256.init` | `make` in the same module |
| `crc32.init`, `adler32.init` | `crc32.make`, `adler32.make` |

`std.crypto.ct`, `std.crypto.rand`, `std.crypto.hash.hasher`, `std.crypto.hash.fnv1a`, `std.crypto.hash.siphash` and `std.memory.secret` stay in std.

## float conversion work storage has published types (#1089)

`std.text.parse.parse_float`, `std.format.write_float` and `std.format.write_float_g` take their bignum work storage from the caller as `work: *u32`. Each row now has a published type for it, a `u32` array derived from std's own bignum counts, line slack and the row's limb and digit counts. Declare it on the stack and pass `?work[0]`. Code that hard-coded a size (4 or 5 bignums of `ieee.F64_LIMBS`, a 32-byte line) should declare the type instead, so the storage follows std when a count changes. The runtime functions `parse_float_work`, `write_float_work` and `write_float_g_work` stay for storage sized at runtime.

| conversion | f16 | f32 | f64 |
| --- | --- | --- | --- |
| `parse.parse_float` | `parse.F16ParseWork` | `parse.F32ParseWork` | `parse.F64ParseWork` |
| `format.write_float` | `format.F16WriteWork` | `format.F32WriteWork` | `format.F64WriteWork` |
| `format.write_float_g` (also serves `write_float`) | `format.F16WriteGWork` | `format.F32WriteGWork` | `format.F64WriteGWork` |

```mach
# before
var work: [5 * ieee.F64_LIMBS + (2 * ieee.F64_SIG_DIGITS + 32 + 3) / 4]u32;

# after
var work: format.F64WriteGWork;
format.write_float_g(?w, ieee.F64, bits, 17, ?work[0]);
```

## secret storage is locked and its allocation reports why it failed (#1115, #907)

Every allocation from `std.memory.secret` is now locked against paging, sits between two inaccessible guard pages and, on linux, is kept out of core dumps. A host that refuses the lock fails the allocation instead of handing out unlocked storage, so `allocate` and `allocate_typed` return an error and write the storage through an out parameter. A lock refusal carries `io_error.OP_LOCK` as its operation, with kind `RESOURCE_EXHAUSTED` (the `RLIMIT_MEMLOCK` or working-set limit) or `PERMISSION`. A zero size or count is still a successful nil.

| 9.x | 10.0.0 |
| --- | --- |
| `val data: *^u8 = secret.allocate(size)` then `if (data == nil)` | `var data: *^u8 = nil` then `secret.allocate(size, ?data)` returns `err[io_error.Error]` |
| `val data: *T = secret.allocate_typed[T](count)` | `var data: *T = nil` then `secret.allocate_typed[T](count, ?data)` |
| `os.allocate_secret(size)` returns `*^u8` | `os.allocate_secret(size, ?data)` returns `os.SecretStatus{code, lock}` |
| `os.allocate_secret_typed[T](total)` returns `*T` | `os.allocate_secret_typed[T](total, ?data)` returns `os.SecretStatus` |

`filesystem.read_secret` reports a refused allocation as `FsError.io` with that error, where it reported `FsError.alloc` before.

A long-running program that keeps many secrets may need a higher `RLIMIT_MEMLOCK` (linux, darwin) or a larger minimum working set (windows). A host that cannot lock at all (`os.SECRET_LOCKS` false) refuses secret storage until the program calls `secret.accept_unlocked()`. No current host is one.

`buffers` secret classes and requests accept an alignment up to `buffers.SECRET_ALIGN_MAX` (4096, the alignment welded storage guarantees on every host) and `make` refuses a secret class above it. Before, alignments up to 65536 were accepted and not honoured.

## lifecycle names (mach#4484)

`init` and `dnit` now name only the creation and teardown of a value that owns memory, and `make` the creation of one that owns nothing. A teardown that frees a whole owning value is `dnit`, one that frees a part of it is `<part>_dnit`, and a predicate that shares its word with a constructor is `is_<word>`. Signatures do not change. Every public rename:

| 9.x | 10.0.0 |
| --- | --- |
| `std.allocator.arena.make` | `std.allocator.arena.allocator` |
| `std.allocator.heap.make_owned` (development branch only) | `std.allocator.heap.allocator_owned` |
| `std.allocator.heap.make` | `std.allocator.heap.allocator` |
| `std.allocator.testing.make` | `std.allocator.testing.init` |
| `std.compat.sha1.init` (development branch only) | `std.compat.sha1.make` |
| `std.crypto.hash.siphash.init` | `std.crypto.hash.siphash.make` |
| `std.filesystem.listed_free` (development branch only) | `std.filesystem.listed_dnit` |
| `std.filesystem.native_names_free` (development branch only) | `std.filesystem.native_names_dnit` |
| `std.filesystem.transaction.ownership.root_destroy` | `std.filesystem.transaction.ownership.root_dnit` |
| `std.filesystem.transaction.release_claim` | `std.filesystem.transaction.claim_dnit` |
| `std.io.file.adapter.destroy` | `std.io.file.adapter.dnit` |
| `std.io.file.adapter.make` | `std.io.file.adapter.init` |
| `std.io.file.destroy` | `std.io.file.dnit` |
| `std.io.file.make` | `std.io.file.init` |
| `std.io.file.watch_close` | `std.io.file.watch_dnit` |
| `std.io.file.watch_open_native` (development branch only) | `std.io.file.watch_init_native` |
| `std.io.file.watch_open` | `std.io.file.watch_init` |
| `std.io.runtime.destroy` | `std.io.runtime.dnit` |
| `std.io.runtime.make` | `std.io.runtime.init` |
| `std.log.queued_destroy` | `std.log.queued_dnit` |
| `std.log.sink.queued_destroy` | `std.log.sink.queued_dnit` |
| `std.memory.buffers.close_account` | `std.memory.buffers.account_dnit` |
| `std.memory.buffers.destroy` | `std.memory.buffers.dnit` |
| `std.memory.buffers.make` | `std.memory.buffers.init` |
| `std.memory.buffers.open_account` | `std.memory.buffers.account_init` |
| `std.memory.buffers.secret_source_close_account` | `std.memory.buffers.secret_source_account_dnit` |
| `std.memory.buffers.secret_source_open_account` | `std.memory.buffers.secret_source_account_init` |
| `std.memory.buffers.source_close_account` | `std.memory.buffers.source_account_dnit` |
| `std.memory.buffers.source_open_account` | `std.memory.buffers.source_account_init` |
| `std.memory.secret.borrow_close` | `std.memory.secret.borrow_release` |
| `std.memory.secret.borrow_open` | `std.memory.secret.borrow_acquire` |
| `std.memory.table.destroy` | `std.memory.table.dnit` |
| `std.memory.table.make` | `std.memory.table.init` |
| `std.net.async.destroy` | `std.net.async.dnit` |
| `std.net.async.iocp.destroy` | `std.net.async.iocp.dnit` |
| `std.net.async.iocp.make` | `std.net.async.iocp.init` |
| `std.net.async.iocp.port.destroy` | `std.net.async.iocp.port.dnit` |
| `std.net.async.iocp.port.make` | `std.net.async.iocp.port.init` |
| `std.net.async.local.destroy` | `std.net.async.local.dnit` |
| `std.net.async.local.make` | `std.net.async.local.init` |
| `std.net.async.local.unix.make` | `std.net.async.local.unix.init` |
| `std.net.async.local.windows.make` | `std.net.async.local.windows.init` |
| `std.net.async.make` | `std.net.async.init` |
| `std.net.async.readiness.destroy` | `std.net.async.readiness.dnit` |
| `std.net.async.readiness.make` | `std.net.async.readiness.init` |
| `std.net.async.unix.make` | `std.net.async.unix.init` |
| `std.net.async.windows.make` | `std.net.async.windows.init` |
| `std.net.resolve.destroy` | `std.net.resolve.dnit` |
| `std.net.resolve.make_runtime_with_adapter` | `std.net.resolve.init_runtime_with_adapter` |
| `std.net.resolve.make_runtime` | `std.net.resolve.init_runtime` |
| `std.net.resolve.make_with_adapter` | `std.net.resolve.init_with_adapter` |
| `std.net.resolve.make` | `std.net.resolve.init` |
| `std.net.resolve.resolution_destroy` | `std.net.resolve.resolution_dnit` |
| `std.net.resolve.shared.destroy` | `std.net.resolve.shared.dnit` |
| `std.process.env.environ_free` (development branch only) | `std.process.env.environ_dnit` |
| `std.rand.init` | `std.rand.make` |
| `std.sync.cancel.destroy` | `std.sync.cancel.dnit` |
| `std.sync.cancel.init_registration` | `std.sync.cancel.registration_make` |
| `std.sync.channel.destroy` | `std.sync.channel.dnit` |
| `std.sync.semaphore.init` | `std.sync.semaphore.make` |
| `std.sync.worker_pool.destroy` | `std.sync.worker_pool.dnit` |
| `std.system.os.darwin.shared.directory_close` | `std.system.os.darwin.shared.directory_dnit` |
| `std.system.os.directory_close` | `std.system.os.directory_dnit` |
| `std.system.os.linux.shared.directory_close` | `std.system.os.linux.shared.directory_dnit` |
| `std.system.os.native_path_release` (development branch only) | `std.system.os.native_path_dnit` |
| `std.system.os.release_secret_typed` | `std.system.os.free_secret_typed` |
| `std.system.os.release_secret` | `std.system.os.free_secret` |
| `std.system.os.secret.release_typed` | `std.system.os.secret.free_typed` |
| `std.system.os.secret.release` | `std.system.os.secret.free` |
| `std.system.os.wasi.preview1.directory_close` (development branch only) | `std.system.os.wasi.preview1.directory_dnit` |
| `std.system.os.windows.shared.directory_close` | `std.system.os.windows.shared.directory_dnit` |
| `std.types.string.owned_release` | `std.types.string.owned_dnit` |
| `std.types.string.str_empty` | `std.types.string.str_is_empty` |

The modules that re-export these, `std.system.os.linux`, `std.system.os.darwin`, `std.system.os.windows` and their per-architecture modules, carry `directory_dnit` in place of `directory_close` as well.

## name lookups run under a cancellation scope

Every entry that performs a lookup takes a `*std.sync.cancel.Scope`, as `process.exec.wait_within` does, and holds one contract on every platform: when the scope ends, the call returns within 10 ms (`shared.POLL_MSEC`) with the scope's reason, and holds nothing of the caller's afterwards. What the system is still doing for an abandoned lookup is the implementation's business and never reaches the caller.

- linux asks its nameservers itself. Every wait, the UDP receives and the TCP retry's connect, send and receive alike, blocks for at most 10 ms before it asks the scope again. The TCP retry connects with the new `tcp.connect_within`.
- windows calls `GetAddrInfoExW` asynchronously into a request the library owns, waits for its completion under the scope, and on the scope's end asks `GetAddrInfoExCancel` to end it and returns. The completion frees the request whenever the system delivers it.
- darwin's `getaddrinfo` cannot be interrupted, so it runs on a helper thread that owns the request, strings and result included. The caller returns when the scope ends, and the helper frees everything when the system lets it finish. A lookup costs a thread, which may outlive the call by the system's own timeout.

`conf.Config.timeout_ms` stays: it is the resolver's own policy (`options timeout:` in resolv.conf), how long one request waits before the next server is tried, and it never outlasts the scope. A lookup the scope ends reports why: `lookup.Outcome` gains `ended: cancel.Reason`, which the adapters and `std.net.dns` report as `CANCELLED`, `TIMED_OUT`, or `INVALID` (native code 3 for a destroyed scope, 4 for a nil one). The asynchronous resolver hands its adapter a scope of the operation's own, which ends when the caller's scope, a token cancellation, the runtime or the deadline ends the operation, so its workers are held to the same bound. `std.net.dns` now needs the threads and clock capabilities as well as sockets.

`std.net.tcp.connect_within(ep, scope)` is new: a connect that never blocks, whose wait the scope ends within about a millisecond, on the OS contract's new `sock_connect_begin`, `sock_connect_poll` and `sock_set_nonblocking`. The readiness backends start and settle their connects on the same pair, and `std.system.os.<os>.sock_connect_status` is no longer exported.

| 9.x | 10.0.0 |
| --- | --- |
| `dns.query(hostname, addr)`, `dns.resolve(hostname, addr)` | `dns.query(scope, hostname, addr)`, `dns.resolve(scope, hostname, addr)` |
| `lookup.query_name(config, hostname, domain, v4, v6, answer)` | `lookup.query_name(config, scope, hostname, domain, v4, v6, answer)` |
| `lookup.resolve_name(config, hostname, v4, v6, answer)` | `lookup.resolve_name(config, scope, hostname, v4, v6, answer)` |
| `types.AdapterFun`: `fun(ptr, *Query, *Allocator, ResultLimits, *Resolution) Error` | `fun(ptr, *cancel.Scope, *Query, *Allocator, ResultLimits, *Resolution) Error` |
| `linux.resolve(query, ...)`, `darwin.resolve(query, ...)`, `windows.resolve(query, ...)` | `resolve(scope, query, ...)` |
| `linux.resolve_with_config(query, ..., config)` | `linux.resolve_with_config(scope, query, ..., config)` |

## chrono.format writes a chosen fraction and refuses invalid values

`std.chrono.format.rfc3339` takes a `fraction: Fraction` after the datetime, which states how the fraction of a second is written: `Fraction.shortest{}` writes the fewest digits that hold `nsec` exactly, `Fraction.digits{n}` exactly `n` digits, and `Fraction.digits_unless_whole{n}` `n` digits and none when they are all zero. 9.x wrote nine digits when `nsec` was not zero and none otherwise, which `Fraction.digits_unless_whole{9}` reproduces.

`rfc3339` now returns 0 for a datetime `datetime_is_valid` refuses, a year outside [0, 9999], an offset that is not a whole number of minutes or a fraction of more than 9 digits, and `rfc3339_date` returns 0 for a date `date_is_valid` refuses or a year outside [0, 9999]. `Datetime` gains `offset_unknown`, and a datetime with it set is written with the offset `-00:00`. `rfc3339_time`, `rfc3339_local` and `read_rfc3339` are new, with `TimeOfDay` and `LocalDatetime` in `std.chrono.date`.

| 9.x | 10.0.0 |
| --- | --- |
| `format.rfc3339(dt, buf, len)` | `format.rfc3339(dt, format.Fraction.digits_unless_whole{9}, buf, len)` for the same output |

## callback fields are named fn_

Every std record field that holds a function for callers to invoke is named `fn_<action>`, as `Allocator`'s already were. The rule is in CONTRIBUTING.md. Signatures do not change.

| 9.x | 10.0.0 |
| --- | --- |
| `std.io.reader.Reader.f_read` | `std.io.reader.Reader.fn_read` |
| `std.io.writer.Writer.f_write` | `std.io.writer.Writer.fn_write` |
| `std.log.record.Clock.f_now` | `std.log.record.Clock.fn_now` |
| `std.log.sink.Sink.f_publish` | `std.log.sink.Sink.fn_publish` |
| `std.log.sink.Direct.f_write` | `std.log.sink.Direct.fn_write` |
| `std.collections.map.MapBy.hash_fn`, `eq_fn` | `std.collections.map.MapBy.fn_hash`, `fn_eq` |
| `std.sync.worker_pool.Task.run` | `std.sync.worker_pool.Task.fn_run` |
| `std.net.resolve.Resolver.adapter` | `std.net.resolve.Resolver.fn_adapter` |

`std.crypto.hash.hasher.Hasher`, new in 10.0.0, has `fn_update`.

## an allocator backend never sees a reallocation to size 0

`allocator.reallocate_raw` frees a block resized to 0 through `fn_deallocate` and returns nil, so `fn_reallocate` is never called with `new_size` 0, as `fn_allocate` is never called with size 0. The backends' own size-0 branches are gone. A backend written against 9.x may drop its branch. Code that calls a backend's `fn_reallocate` directly with `new_size` 0 calls `fn_deallocate` instead.

## linux stat_t is std's record, filled from statx

On linux `std.system.os.stat` and `stat_path` read through `statx` on every architecture, and `stat_t` is one std-owned record in place of each architecture's kernel layout. It keeps the `st_*` field names and gains `st_birthtime`, `st_birthtime_nsec` and `st_birthtime_known`, so `stat_birth` and `filesystem.Metadata.created` report a file's birth time where the filesystem records one. The padding fields `_pad1`, `_pad2`, `_unused4` and `_unused5` and x86_64's `pad0` and `_reserved*` are gone, and `st_nlink` and `st_blksize` are `u32` and `i32` on every architecture.

## other removed public names

Each of these is gone with nothing in its place, or with the replacement named.

| 9.x | 10.0.0 |
| --- | --- |
| `std.io.file.posix.rename_confined(root, source, destination)`, `std.io.file.windows.rename_confined` | `rename_confined_native` in the same module, which takes the names in native units |
| `std.io.file.posix.no_follow_flag()` | `O_NOFOLLOW` from `std.system.os.linux`, `std.system.os.darwin` or `std.system.os.wasi` |
| `std.io.runtime.DESTROYED` | removed. Nothing set it. `OPEN`, `CLOSING` and `CLOSED` remain |
| `std.net.async.discarded_reads`, `std.net.async.local.discarded_reads` | removed. They always reported 0 since a cancelled read no longer discards bytes |
| `std.system.os.shared.io_wake_posted` and `IoQueue.wakes_posted` | removed, with the other counters of internal steps |
| `std.memory.buffers.Pool.steps`, `Snapshot.steps`, `std.net.async.iocp.Core.steps`, `std.net.async.local.Driver.claim_steps`, `std.net.resolve.Resolver.steps`, `std.net.async.readiness.Backend.watches`, `rearms`, `unwatches` and `locates` | removed. They counted internal steps for tests that are gone |
| `std.allocator.testing.Testing.used` | removed. The live, peak and refusal counts have their own accessors |

# std 6.x to 7.0.0

std 7.0.0 makes the memory behind `io.runtime` reachable (#677). A runtime takes the allocator every one of its allocations comes from, and every driver registered on it draws from the same allocator.

## io.runtime.make takes an allocator (#677)

`io.runtime.make` gains a positional `*allocator.Allocator` parameter, in the position `memory.table.make` uses, and no longer builds a page allocator of its own. The runtime keeps a copy of the allocator, so its context must outlive the runtime, the same rule `memory.table` has. The runtime's tables and its native event batch come from it, and `net.async`, `net.async.local` and their backends take `runtime.allocator` instead of a private page allocator, so a program's whole I/O runtime is on one allocator the program chose.

| 6.x | 7.0.0 |
| --- | --- |
| `io_runtime.make(?runtime, initial)` | `io_runtime.make(?runtime, ?a, initial)` |

The direct replacement is a page allocator, which is what 6.x built internally:

```mach
# before
var runtime: io_runtime.Runtime;
if (sel io_runtime.make(?runtime, 16).err) { ... }

# after
var pa: allocator.Allocator;
page.make(?pa);
var runtime: io_runtime.Runtime;
if (sel io_runtime.make(?runtime, ?pa, 16).err) { ... }
```

Any allocator honoring the `Allocator` contract works. `std.allocator.testing` with `fail_at_ordinal` drives the runtime and every driver on it to a refused growth on purpose: the submission fails with `RESOURCE_EXHAUSTED` (`ENOMEM` inside a backend), nothing already live moves, and every operation still settles exactly once.

# std 5.x to 6.0.0

std 6.0.0 gives the collections one ordering contract (#655). A collection orders, compares and hashes its elements by the type's natural order, `std.collections.natural`, resolved at compile time, and the comparator-taking spelling of every entry point is its `_by` form. See the contract on #655.

## Sorting (#655)

`sort`, `is_sorted` and `binary_search` no longer take a comparator: they order by `natural.less[T]`. The comparator forms are `sort_by`, `is_sorted_by` and `binary_search_by`, with the comparator in its old position. `sort` is now pattern-defeating quicksort rather than Shell sort, and `sort_stable` / `sort_stable_by` (merge sort over a caller-supplied scratch buffer) are new.

| 5.x | 6.0.0 |
| --- | --- |
| `sort.sort[T](data, len, cmp)` | `sort.sort[T](data, len)` for a `T` with a natural order, else `sort.sort_by[T](data, len, cmp)` |
| `sort.is_sorted[T](data, len, cmp)` | `sort.is_sorted[T](data, len)` or `sort.is_sorted_by[T](data, len, cmp)` |
| `sort.binary_search[T](data, len, target, cmp)` | `sort.binary_search[T](data, len, target)` or `sort.binary_search_by[T](data, len, target, cmp)` |

A natural order exists for integers, floats, `str` (by content) and records of those (lexicographic in field declaration order, nested records descended). A comparator that only spells `<` on such a type is redundant and its `_by` call is the slower path, so drop it:

```mach
# before
fun cmp_i64(a: *i64, b: *i64) i64 { if (@a < @b) { ret -1; } if (@a > @b) { ret 1; } ret 0; }
sort.sort[i64](data, len, cmp_i64);
sort.sort[str](names, n, cmp_str);

# after
sort.sort[i64](data, len);
sort.sort[str](names, n);
```

A comparator that expresses an order the type does not carry (a subset of the fields, a different field order, address order, a union) keeps its function and moves to the `_by` name:

```mach
# before
sort.sort[Span](spans, n, span_compare);

# after
sort.sort_by[Span](spans, n, span_compare);
```

`binary_search` with equal elements present now reports the first of them as `found`.

## Heap (#659)

`Heap[T]` no longer stores a comparator. `Heap[T, D]` orders by the element's natural order with `D` naming the top: `heap.Min` or `heap.Max`. `init` loses its `cmp` argument. A comparator heap is `HeapBy[T]`, created with `init_by(alloc, cmp)`, whose operations carry the `_by` suffix (`push_by`, `pop_by`, `peek_by`, `dnit_by`, `is_empty_by`, `length_by`).

| 5.x | 6.0.0 |
| --- | --- |
| `heap.Heap[T]` with a `<` comparator | `heap.Heap[T, heap.Min]` |
| `heap.Heap[T]` with a `>` comparator | `heap.Heap[T, heap.Max]` |
| `heap.Heap[T]` with any other comparator | `heap.HeapBy[T]` |
| `heap.init[T](alloc, cmp)` | `heap.init[T, D](alloc)` or `heap.init_by[T](alloc, cmp)` |
| `heap.push[T](?h, v)`, `pop`, `peek`, `dnit`, `is_empty`, `length` | `heap.push[T, D](?h, v)` and so on, or the `_by` form on a `HeapBy` |

```mach
# before
var h: heap.Heap[i64] = heap.init[i64](?a, cmp_i64);
heap.push[i64](?h, 3);

# after
var h: heap.Heap[i64, heap.Min] = heap.init[i64, heap.Min](?a);
heap.push[i64, heap.Min](?h, 3);
```

A record element orders by its fields in declaration order, so "by priority, then by id" is `rec Task { prio: u8; id: u32; }` in a `Heap[Task, heap.Min]` with no comparator at all.

## Map and Set (#656)

`Map[K, V]` and `Set[K]` no longer take hash and equality functions: they key by the natural hash and equality of `K` (`natural.hash[K]`, `natural.eq[K]`), so `init` takes only the allocator. The `hash_fn`/`eq_fn` fields and the `ptr`-typed helpers `map.hash_str`, `eq_str`, `hash_i64`, `eq_i64`, `hash_u64`, `eq_u64`, `hash_u32`, `eq_u32` are gone. A key whose hash or equality the type does not carry (a union, a record with a pointer field, a key compared by something other than all its fields) goes in `MapBy[K, V]` / `SetBy[K]`, created with `init_by(alloc, hash_fn, eq_fn)` where the functions are typed (`fun(*K) u64`, `fun(*K, *K) bool`, no `ptr` casts), and whose operations carry the `_by` suffix.

| 5.x | 6.0.0 |
| --- | --- |
| `map.init[K, V](alloc, map.hash_u32, map.eq_u32)` (any of the `map.hash_*`/`eq_*` helpers) | `map.init[K, V](alloc)` |
| `map.init[K, V](alloc, my_hash, my_eq)` with `my_hash(p: ptr) u64`, `my_eq(a: ptr, b: ptr) bool` | `map.init_by[K, V](alloc, my_hash, my_eq)` with `my_hash(k: *K) u64`, `my_eq(a: *K, b: *K) bool` |
| `map.Map[K, V]` holding custom functions | `map.MapBy[K, V]` |
| `map.get/insert/contains/remove/clear/dnit/is_empty/length/capacity` on a custom-keyed map | the `_by` form of each |
| `set.init[K](alloc, hash, eq)` | `set.init[K](alloc)` or `set.init_by[K](alloc, hash, eq)` on a `set.SetBy[K]` |

```mach
# before
var seen: map.Map[u64, u32] = map.init[u64, u32](alloc, map.hash_u64, map.eq_u64);
var dedup: map.Map[Type, TypeId] = map.init[Type, TypeId](alloc, hash_type, eq_type);
fun hash_type(p: ptr) u64 { val t: *Type = p::*Type; ... }

# after
var seen: map.Map[u64, u32] = map.init[u64, u32](alloc);
var dedup: map.MapBy[Type, TypeId] = map.init_by[Type, TypeId](alloc, hash_type, eq_type);
fun hash_type(t: *Type) u64 { ... }
val g: opt[*TypeId] = map.get_by[Type, TypeId](?dedup, ?t);
```

A record key hashes and compares field by field, so a key such as `rec QueryKey { kind: u16; key: u64; }` needs no functions at all. The hash of a value is not stable across std versions.

## Constant-time comparisons (#839)

The width-named `ct.is_zero_*`, `eq_*`, `lt_*` and `gt_*` are gone; the four generics are the surface. Spell the width as the type argument:

| 5.x | 6.0.0 |
| --- | --- |
| `ct.is_zero_u8(a)` | `ct.is_zero[u8](a)` |
| `ct.eq_u32(a, b)` | `ct.eq[u32](a, b)` |
| `ct.lt_u64(a, b)` / `ct.lt_usize(a, b)` | `ct.lt[u64](a, b)` / `ct.lt[usize](a, b)` |
| `ct.gt_u16(a, b)` | `ct.gt[u16](a, b)` |

The lowering is unchanged: each instance emits the same instructions the removed function did, carries `#[oblivious]`, and is validated constant-time on its own.

## Buffers: budgets carry their count (#807)

`buffers.open_account`, `source_open_account` and `secret_source_open_account` take the per-lane budgets as a `buffers.Budgets` value instead of a `*usize` the pool read `lanes` entries from. `Budgets { lanes: usize; bytes: [8]usize; }` carries its own count, and `open_account` refuses as counted misuse (the trap fires) unless `budgets.lanes` equals the pool's lane count. A short array can no longer be read past its end (#804), and a count that disagrees with the pool is a loud refusal at open rather than lanes silently opened with budget 0. `Source.fn_open_account` and `SecretSource.fn_open_account` change to match: `fun(ptr, *Account, u64, Budgets, usize) Reason`.

| 5.x | 6.0.0 |
| --- | --- |
| `open_account(?pool, ?account, handle, ?budgets[0], reserve)` with `var budgets: [N]usize` | `open_account(?pool, ?account, handle, b, reserve)` with `var b: buffers.Budgets` whose `lanes` is `N` and `bytes[0..N)` filled |
| `source_open_account(s, ?account, handle, ?budgets[0], reserve)` | `source_open_account(s, ?account, handle, b, reserve)` with `b.lanes == source_lanes(s)` |
| a `Source` literal's `fn_open_account: fun(ptr, *Account, u64, *usize, usize) Reason` | `fn_open_account: fun(ptr, *Account, u64, Budgets, usize) Reason` |

```mach
# before
var budgets: [3]usize = [3]usize{1 << 20, 1 << 16, 1 << 16};
val r: buffers.Reason = buffers.source_open_account(s, ?account, handle, ?budgets[0], 0);

# after
var b: buffers.Budgets;
b.lanes    = 3;
b.bytes[0] = 1 << 20;
b.bytes[1] = 1 << 16;
b.bytes[2] = 1 << 16;
val r: buffers.Reason = buffers.source_open_account(s, ?account, handle, b, 0);
```

A composer that adds lanes of its own supplies their budgets too, and the total must equal `source_lanes`; the exact-match rule is the contract, not a limitation. `source_lanes` / `secret_source_lanes` stay, and are how a caller sizes `Budgets` for a source it did not build.

# std 4.x to 5.0.0

std 5.0.0 separates the two clocks (#752). `time.Time` is wall-clock (calendar) time only. It can jump when the system clock is set. Monotonic readings get their own type, `time.Instant`. The two types don't convert into each other, so the compiler now rejects a wall-clock `Time` passed as a deadline. Every deadline and timer in std takes an `Instant`. In the same release, a deadline scope costs the runtime one timer entry no matter how many operations it holds (#741). That change is internal and needs no caller changes.

std 5.0.0 requires mach 5.2.0 or later.

## Reading the clock

`time.monotonic()` is gone, with no forwarder. Use `time.instant()`, which returns `time.InstantClock` (`res[Instant, io.error.Error]`). The arithmetic has its own names:

| 4.x on a monotonic `Time` | 5.0.0 on an `Instant` |
| --- | --- |
| `time.monotonic()` | `time.instant()` |
| `time.Clock` (monotonic reading) | `time.InstantClock` |
| `time.time_add(t, d)` | `time.instant_add(i, d)` |
| `time.time_sub(a, b)` | `time.instant_sub(a, b)` |
| `time.time_before(a, b)` / `time_after` / `time_equal` | `time.instant_before` / `instant_after` / `instant_equal` |

```mach
# before
val started: time.Clock = time.monotonic();
val deadline: time.Time = time.time_add(started.ok, 5 * duration.SECOND);

# after
val started: time.InstantClock = time.instant();
val deadline: time.Instant = time.instant_add(started.ok, 5 * duration.SECOND);
```

`time.now()`, `time.since(t)` and `time.until(t)` stay, and they are wall-clock only. `since` and `until` measure against the calendar clock, so a clock change moves them. To measure elapsed time or the time left before a deadline, use the new monotonic forms:

```mach
# before: wall clock, wrong across a clock change
val start: time.Time = time.now().ok;
val took: time.Elapsed = time.since(start);

# after
val start: time.Instant = time.instant().ok;
val took: time.Elapsed = time.elapsed(start);
val left: time.Elapsed = time.remaining(deadline);
```

Keep a `Time` only for timestamps that people read, such as log records, certificate validity or HTTP dates. Anything that bounds a wait is an `Instant`.

## Cancellation scopes

`cancel.make_root` and `cancel.make_child` take the deadline as `opt[time.Instant]`. The `has_deadline` flag is gone, along with the dummy `Time{sec: 0, nsec: 0}` that went with it. `cancel.expire` takes the current `Instant`. `cancel.Deadline.at` is an `Instant`.

```mach
# before
cancel.make_root(?scope, false, time.Time{sec: 0, nsec: 0});
cancel.make_root(?scope, true, deadline);
cancel.make_child(?child, ?parent, false, none);
cancel.expire(?scope, time.monotonic().ok);

# after
cancel.make_root(?scope, opt[time.Instant].none{});
cancel.make_root(?scope, opt[time.Instant].some{deadline});
cancel.make_child(?child, ?parent, opt[time.Instant].none{});
cancel.expire(?scope, time.instant().ok);
```

A child still inherits the earlier of its own deadline and its parent's.

## Timers and timed waits

Every absolute deadline parameter is now an `Instant`:

- `io.runtime.submit_timer(runtime, deadline: time.Instant, context)`
- `io.runtime.submit_timer_scoped(runtime, scope, deadline: time.Instant, context)`
- `sync.condition.wait_until(c, m, deadline: time.Instant)`
- `sync.channel.send_until[T](channel, value, deadline: time.Instant)`
- `sync.channel.receive_until[T](channel, deadline: time.Instant)`
- `sync.worker_pool.submit_until(pool, task, deadline: time.Instant)`
- `net.resolve.wait_until(resolver, output, capacity, deadline: time.Instant)`

Relative timeouts (`timeout_ms` and similar) are unchanged. `test/deadline/verify.sh` checks that a wall-clock `Time` doesn't compile on any of these surfaces.

## Downstream sites

These are the known call sites to change in the family:

- hedge: 9 deadline sites and the variables that feed them.
  - `src/connection.mach:705`, `:1063`
  - `src/acme/origination.mach:379`
  - `src/protocol/secure.mach:420`
  - `src/protocol/h2.mach:701`
  - `src/protocol/h3/session.mach:1016`, `:2199`
  - Also audit its 14 `time.now` calls. Any that measures a duration or builds a deadline becomes `time.instant`.
- laurel: `src/context.mach:341` and `src/testing.mach:419`.
- mach-http: `src/core/exchange.mach:539`. The caller-supplied `now` it threads through becomes an `Instant`.
- mach-tls: `src/test/transport.mach:289`.
- bramble-hub: review its 2 `time.now` calls.

## `buffers.Source` gained members (#767)

`std.memory.buffers.Source` now covers the whole buffer lifecycle. It gained `fn_open_account`, `fn_close_account`, `fn_data`, `fn_retain`, `fn_settle`, `fn_in_flight` and `fn_ready`. Each takes `ctx` first and otherwise matches the `Pool` function of the same name.

- A custom source must fill all seven new members. A `Source` built with `source(pool)` needs no change.
- Consumers call the `source_*` functions (`source_open_account`, `source_acquire`, `source_data`, `source_ready`, ...) with a `*Source` instead of calling `s.fn_*(s.ctx, ...)` by hand.

## Secret chunks moved to `buffers.SecretSource` (#771)

`Source.fn_secret` returned `*^u8`, which welded `Source` and every record holding one, so those records could not pass through `ptr`. Secret chunks now have their own interface.

- `Source` lost `fn_secret`, and `source_secret` is gone. A custom `Source` drops that member.
- A `Source` serves plain chunks only. A request with `secret: true` is refused as `misuse`.
- Secret consumers take a `SecretSource`, built with `secret_source(pool)`, and call `secret_source_open_account`, `secret_source_close_account`, `secret_source_acquire` (with `secret: true`), `secret_source_release` and `secret_source_view`. A record holding a `SecretSource` is welded.

```mach
# before
val view: *^u8 = buffers.source_secret(?src, chunk);

# after
var secrets: buffers.SecretSource = buffers.secret_source(?pool);
val view:    *^u8                 = buffers.secret_source_view(?secrets, chunk);
```


# std 3.x to 4.0.0

std 4.0.0 finishes the OS layering in #697. `std.system.os` is now a small contract of primitives with one implementation per OS. Error translation lives in that layer, the logic built on top of it moved out, and descriptors cross it as pointer-width handles. This section lists every breaking change, with the code to write instead. The full detail is in the 4.0.0 changelog, and the contract itself is in `OS-CONTRACT.md`.

std 4.0.0 requires mach 5.2.0 or later.

## Errors (#688, #693)

### Building an error

`io.error.from_code` and `io.error.message` are gone, with no forwarder. `std.io.error` no longer depends on the OS layer.

- For a native code that a primitive returned, use `std.system.os.error(code, op)`.
- For an error with no native call behind it, use `io.error.make(kind, op)`, which sets `code` to 0. State the kind explicitly. Don't borrow an errno to get one.

```mach
# before
ret err[io_error.Error].err{io_error.from_code(n, io_error.OP_READ)};
ret err[io_error.Error].err{io_error.from_code(os.EINVAL, io_error.OP_SEND)};

# after
ret err[io_error.Error].err{os.error(n, io_error.OP_READ)};
ret err[io_error.Error].err{io_error.make(io_error.INVALID, io_error.OP_SEND)};
```

An adapter that reports a fault of its own, such as a transport adapter refusing work, builds the error with `io.error.make` and names the kind it means (`INVALID`, `CLOSED`, `IO`, ...). Callers match on that kind.

### Messages

- `io.error.message(e)` is now `std.system.os.message(e)`. It gives the native text when a native code is behind the error, and `io.error.kind_name(kind)` otherwise.
- `std.system.os.message(code)` is now `std.system.os.error_message(code)`.

### `code` is opaque, compare `kind`

`Error.code` is an implementation-defined native code, and 0 when std raised the error itself. Nothing outside the OS layer should compare it with an errno.

- Before, std borrowed errnos for its own refusals, such as `EBADF` for a closed handle or `EINVAL` for invalid use. Those refusals now have `code == 0` and a specific kind.
- Comparing two codes from the same error source is still fine, for example checking that two completions carry the same failure.

### Reclassification

Native codes now classify with the full kind set. A code that used to be `OTHER` has its own kind:

| native code | kind in 3.x | kind in 4.0.0 |
| --- | --- | --- |
| `EIO` (and every unmapped windows error) | `OTHER` | `IO` |
| `ENOENT` | `OTHER` | `NOT_FOUND` |
| `EEXIST` | `OTHER` | `EXISTS` |
| `ENOTDIR` | `OTHER` | `NOT_DIRECTORY` |
| `EISDIR` | `OTHER` | `IS_DIRECTORY` |
| `ENOTEMPTY` | `OTHER` | `NOT_EMPTY` |
| `ENAMETOOLONG` | `OTHER` | `NAME_TOO_LONG` |
| `EBUSY` | `OTHER` | `BUSY` |
| `ERANGE` | `OTHER` | `RANGE` |
| `ECHILD` | `OTHER` | `NO_CHILD` |
| `ELOOP` | `OTHER` | `LOOP` |

A test that pins one of these codes to `OTHER` must expect the new kind.

### No errno constants on the portable surface (#693)

The 38 `E*` constants are gone from `std.system.os`. The per-OS modules (`std.system.os.linux`, `.darwin`, `.windows`) keep theirs for code that is already OS-specific. To read a raw primitive return, ask the contract:

```mach
# before
val n: i64 = os.read(fd, buf, len);
if (n == os.EINTR) { continue; }

# after
val n: i64 = os.read(fd, buf, len);
if (n < 0 && os.error_kind(n) == io_error.INTERRUPTED) { continue; }
```

Other public results that changed:
- `std.filesystem.removal.Error` and `std.process.exec.Failure` gain a `kind`, and their `code` is 0 for their own refusals.
- `std.filesystem.transaction.ownership` functions return `err[removal.Error]` instead of an `i64`.
- `std.net.local.endpoint.to_sockaddr` and `from_sockaddr` return `err[io_error.Kind]`.
- `std.net.resolve` failures carry the resolver's kind (`NO_NAME` is `NOT_FOUND`, `TEMPORARY` is `WOULD_BLOCK`).
- `std.system.os.getenv` reports an unset variable as a code that `os.error_kind` reads as `NOT_FOUND`, not as `-1`.

### Terminal errors (E17)

`std.terminal.error.control_failure` and `read_failure` are now `std.terminal.control_failure` and `std.terminal.read_failure`. `std.terminal.error` holds only the outcome tags and `code`.

## Logic that left `std.system.os` (#692)

There are no forwarders. Change the call site:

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
| `os.NOT_FOUND` | `os.error_kind(n) == io_error.NOT_FOUND` |
| `os.spawn_shell(command, envp, cwd) i64` | `std.process.exec.spawn_shell(command, cwd, envp) res[Child, Error]` |
| `os.separator` | `std.types.path.separator()` |

`std.memory.secret` reports failures as `io.error` values, where the old functions returned a negative errno:

```mach
# before
if (os.secret_random_fill(key, 32) != 0) { ret fail(); }

# after
val filled: err[io_error.Error] = secret.random_fill(key, 32);
if (sel filled.err) { ret fail(); }
```

The contract keeps only the one-call secret primitives: `allocate_secret`, `release_secret`, `allocate_secret_typed`, `release_secret_typed`, `random_fill_secret`, `read_at_secret` and `write_at_secret`. They don't wipe or retry, which is `std.memory.secret`'s job.

`std.system.os.windows.spawn_command_line` spawns from a verbatim native command line. It is a Windows-only escape hatch outside the contract: the contract's argv spawns quote arguments the CRT way, and cmd.exe doesn't parse that quoting. `std.process.exec` uses it only to start the shell. Ordinary argv spawns never go through it.

## Pointer-width handles (#694)

Every descriptor that crosses the `std.system.os` contract is a `usize` handle. The per-OS modules keep their native `i32` shape, for code that genuinely needs a raw descriptor, such as passing it through `SCM_RIGHTS`.

- A primitive that creates a handle writes it through an out parameter and returns only an `i64` status:
  - `open(dir, path, flags, mode, out: *usize)`
  - `retain_identity_at(..., handle: *usize)`
  - `pipe(read_end: *usize, write_end: *usize)`
- "No handle" is `os.INVALID_HANDLE`. A `usize` compared with `< 0` is always false, so replace every `-1` check.
- `STDIN_FD`, `STDOUT_FD`, `STDERR_FD` and `AT_FDCWD` are gone. Use the functions `os.stdin()`, `os.stdout()`, `os.stderr()` and `os.working_dir()`.
- `os.terminate(code)` is gone. Use `os.exit(status: u32)`. The panic sink is `os.panic_sink(msg, len)`, formerly the per-OS `panic_os`.
- The descriptors std's own APIs hold are handles too:
  - `transaction.root_fd`/`root_home_fd`
  - the `transaction.ownership` roots, locks and borrows
  - `removal.tree`/`private_tree`
  - `filesystem.native.unlink_force`
  - the `process.exec.spawn_redirected*` family, where `os.INVALID_HANDLE` inherits the parent's stream
  - `memory.secret.borrow_read_at`/`borrow_write_at`
  - `net.resolve.lines.Reader.fd`

### Worked example: a transport over raw descriptors

This is the shape of mach-lsp's stdio transport and supervisor.

```mach
# before
fun read_some(fd: i32, buf: *u8, len: usize) i64 {
    var n: i64 = os.read(fd, buf, len);
    for (n == os.EINTR) { n = os.read(fd, buf, len); }
    ret n;
}

var pipes: [2]i32;
if (os.pipe(?pipes[0]) < 0) { ret fail(); }
val log: i64 = os.open(os.AT_FDCWD, path, os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o644);
val pid: i64 = os.spawn_redirected(program, argv, envp, pipes[0], os.STDOUT_FD, log::i32);
os.write(os.STDOUT_FD, reply, reply_len);

# after
fun read_some(handle: usize, buf: *u8, len: usize) i64 {
    var n: i64 = os.read(handle, buf, len);
    for (n < 0 && os.error_kind(n) == io_error.INTERRUPTED) { n = os.read(handle, buf, len); }
    ret n;
}

var to_child:   usize = os.INVALID_HANDLE;
var from_child: usize = os.INVALID_HANDLE;
if (os.pipe(?to_child, ?from_child) < 0) { ret fail(); }
var log:    usize = os.INVALID_HANDLE;
val opened: i64   = os.open(os.working_dir(), path, os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o644, ?log);
if (opened < 0) { ret fail(); }
val pid: i64 = os.spawn_redirected(program, argv, envp, to_child, os.stdout(), log);
os.write(os.stdout(), reply, reply_len);
```

A global that held a descriptor as `i64` and was cast with `::i32` at each use becomes a `usize` initialised to `os.INVALID_HANDLE`.

### Worked example: a directory listing in a test

This is the shape of hedge's runtime test.

```mach
# before
val raw: i64 = os.open(os.AT_FDCWD, path, os.O_RDONLY | os.O_DIRECTORY, 0);
if (raw < 0) { ret 1; }
var cursor: os.DirectoryCursor;
val init:   os.DirectoryInitResult = os.directory_init(?cursor, raw::i32);
if (init.code < 0) {
    os.close(raw::i32);
    ret 2;
}
# ... os.directory_next(?cursor, ...) ...
os.close(raw::i32);

# after
var dir:    usize = os.INVALID_HANDLE;
val opened: i64   = os.open(os.working_dir(), path, os.O_RDONLY | os.O_DIRECTORY, 0, ?dir);
if (opened < 0) { ret 1; }
var cursor: os.DirectoryCursor;
val init:   os.DirectoryInitResult = os.directory_init(?cursor, dir);
if (init.code < 0) {
    os.close(dir);
    ret 2;
}
# ... os.directory_next(?cursor, ...) ...
os.close(dir);
```

## `memory.table` takes an allocator (#689)

- `memory.table.make(table, a: *allocator.Allocator, element_size, initial)` takes the allocator that every chunk comes from and goes back to.
- `destroy` returns `err[allocator.Error]` instead of an `i64`. A refused release is reported as `release` with the backend's code, and the table is still emptied.
- `Table` holds a copy of the allocator in its new `allocator` field, so the allocator's context must outlive the table.
- Chunks are requested at `memory.table.ELEMENT_ALIGN` (16).

```mach
# before
if (!table.make(?t, $size_of(Entry), 64)) { ret fail(); }
if (table.destroy(?t) < 0) { ret fail(); }

# after
var pages: allocator.Allocator;
if (sel page.make(?pages).err) { ret fail(); }
if (!table.make(?t, ?pages, $size_of(Entry), 64)) { ret fail(); }
if (sel table.destroy(?t).err) { ret fail(); }
```

## Tracked sockets close through their driver (#716)

`io.handle.SocketHandle` carries an opening, a process-wide number stamped when the socket is created or accepted. The `net.async` backends key their state by native value and opening together.

Ownership rule: once a `net.async` driver has seen a socket, close it through the driver. Use `submit_stream_close`, `submit_datagram_close` or `submit_listener_close`, never `tcp.stream_close`, `udp.socket_close` or `tcp.listener_close` directly.

A socket closed some other way is detected on its next use:
- its pending work completes `CLOSED` with code 0
- a submission through the old handle is refused the same way
- whatever socket later reuses the native value keeps its own state and registration

Handle construction:
- Build accepted and connected streams with `net.async.stream(completion)`.
- Wrap any other native socket exactly once with `io.handle.socket(value)`, and pass that handle around. Two handles wrapped from one live socket look like two sockets, and the driver treats the older one as closed.

```mach
# before (hedge listener.close_connection)
tcp.stream_close(?connection.stream);

# after
val closing: res[io_runtime.Token, io_error.Error] =
    net_async.submit_stream_close(?driver, ?scope, ?connection.stream, lifecycle.ABORTIVE, context);
if (sel closing.err) { ret fail(closing.err); }
# wait for the close completion (context) before releasing the connection
```

`std.system.os.linux.io_queue_watch` now only registers. A descriptor that is already registered is refused with `EEXIST`, and the owner re-arms its registration with `io_queue_rearm`.

## Downstream checklist

These are the answers the dependent repositories gave to the std.system.os usage query in #697:

| repository | what to change |
| --- | --- |
| hedge | `from_code(os.E*)` and raw negative literals become `io_error.make(kind, op)`. `os.secret_random_fill` becomes `memory.secret.random_fill`. The runtime test's `os.open`/`close(raw::i32)`/directory cursor become handles. `os.ignore_sigpipe` is unchanged. Close tracked TCP streams and the QUIC socket through the driver, and the TCP listener with `submit_listener_close`. |
| mach-http | `from_code(os.EINVAL/EBUSY/EBADF/EIO/ETIMEDOUT/ECANCELED)` becomes `io_error.make(kind, op)`. `adapter_failure` (built from `from_code(os.EIO)`, and pinned by a test to `OTHER`) becomes `io_error.make` with the kind the adapter means. `EIO` now classifies as `IO`. |
| mach-quic | three `from_code(os.EBUSY/EINVAL/EBADF)` sites become `io_error.make`. `os.thread_current_id`, `os.allocate` and `os.deallocate` are unchanged. |
| mach-tls | `from_code(os.EINVAL)` and the test's `from_code(os.EIO)` become `io_error.make`. `os.SHUT_WR` and the thread primitives are unchanged. The `Error.code` equality between two completions still holds. |
| mach-acme | nothing: it uses only `thread_current_id`, `thread_wait`, `thread_wake` and `sleep`. |
| mach-crypto | `os.secret_*` becomes `std.memory.secret.*`. Results are `err[io.error.Error]` instead of `i64`, so the `!= 0` checks become `sel ... .err`. |
| mach-lsp | `== os.EINTR` becomes `os.error_kind(n) == io_error.INTERRUPTED`. `i32` descriptors become `usize` handles across transport, mirror, supervisor and trace (see the worked example). `STDIN_FD`, `STDOUT_FD` and `AT_FDCWD` become functions. |


### Removed `os.E*` constants and `os.separator`, by repository

A grep of the local checkouts of every family repository found these direct `std.system.os` errno uses. The mach compiler and ludus weren't part of the earlier query, so they appear here for the first time.

| repository | sites | constants |
| --- | --- | --- |
| **mach** (compiler, dev 4a2227c1e) | 30, in `src/cli/cmd/{build,doc,init,fmt,clean,help,dep}.mach` and `src/lang/{embed,output/remove,me/ir/printer,build/cache/store,driver/cache,driver/deps}.mach` | `ENOENT`, `EIO`, `EINVAL`, `ENOTDIR`, `ENAMETOOLONG`, `ENOMEM`, `EEXIST` |
| **ludus** (dev a4d9464) | 2: `src/engine/platform/settings/store.mach:72`, `src/game/world/telemetry/store.mach:66` | `ENOENT` |
| hedge | 16: `src/acme/origination.mach` (4), `src/connection.mach:457`, `src/protocol/secure.mach` | `EINVAL`, `EPIPE`, `EAGAIN`, `EIO`, `ETIMEDOUT`, `ECANCELED`, `EBADF`, `EBUSY` |
| mach-http | 8: `src/core/transport.mach:164-182`, `:1144` | `EINVAL`, `EBUSY`, `EBADF`, `EIO`, `ETIMEDOUT`, `ECANCELED`, `EAGAIN` |
| mach-lsp | 5: `src/transport.mach:224-234`, `:357` | `EINTR`, compared with raw returns |
| mach-quic | 3: `src/transport.mach:1248-1259` | `EBUSY`, `EINVAL`, `EBADF` |
| mach-tls | 2: `src/transport.mach:41`, `src/test/transport.mach:144` | `EINVAL`, `EIO` |

No family repository uses `os.separator`.

How each pattern changes:

```mach
# an error built from an errno constant, with no native call behind it
# before
ret err[io_error.Error].err{io_error.from_code(os.EINVAL, op)};
# after: name the kind
ret err[io_error.Error].err{io_error.make(io_error.INVALID, op)};

# an error built from a code a primitive returned
# before
ret err[io_error.Error].err{io_error.from_code(n, op)};
# after
ret err[io_error.Error].err{os.error(n, op)};

# a raw return compared with a constant
# before
if (n == os.EINTR) { ... }
# after
if (n < 0 && os.error_kind(n) == io_error.INTERRUPTED) { ... }

# "missing" detected by comparing with ENOENT
# before
if (code == os.ENOENT) { ret none; }
# after, with a raw code
if (os.error_kind(code) == io_error.NOT_FOUND) { ret none; }
# after, with an io.error.Error
if (failure.kind == io_error.NOT_FOUND) { ret none; }
```

The constants map to kinds as follows:
- `EINVAL` → `INVALID`
- `EIO` → `IO`
- `ENOENT` → `NOT_FOUND`
- `EEXIST` → `EXISTS`
- `ENOTDIR` → `NOT_DIRECTORY`
- `ENAMETOOLONG` → `NAME_TOO_LONG`
- `ENOMEM` → `RESOURCE_EXHAUSTED`
- `EBUSY` → `BUSY`
- `EBADF` and `EPIPE` → `CLOSED`
- `EAGAIN` → `WOULD_BLOCK`
- `ETIMEDOUT` → `TIMEOUT`
- `ECANCELED` → `CANCELLED`
- `EINTR` → `INTERRUPTED`

Code that is genuinely OS-specific can keep the constants by importing the per-OS module (`std.system.os.linux` and so on).

---

# std 2.0.0 migration inventory: v5 `res`, `opt` and `err`

This is the retained-surface inventory for mach-std #617 (representation) and
#618 (ownership), S1 of the Mach v5 program. It records, for every public
module and every outcome-bearing public API, the deliberate representation
the API has or will have in std 2.0.0, which lane executes it, and which
signatures are frozen now so that S2 to S8 can start against them. It lives at
the repository root because `doc/` is the gitignored output of `mach doc`.

The per-function ledger is the S0 census in the compiler repository,
`doc/design/std-outcome-inventory.md` with `std-outcome-census.json`, taken at
std `ad7add30`. This document does not repeat those 1,806 rows. It fixes what
S1 executed, where S1's executed form corrects a census row and why, and what
each later lane owes against the frozen foundations. The language contract is
mach `doc/design/tagged-values.md`; the compiler pin is
`doc/design/migration-compiler-3218.md`.

## Pins

| | |
| --- | --- |
| migration compiler | mach `dev` `b4ab85122e30bb24d733a024d549a9a05ef1a2c2`, built by the 4.30.0 seed (generation A `a881f3c2`) or through std's own bootstrap chain (fixpoint `b1fe8a87`) |
| std base | `origin/dev` `c373e56` (std 1.0.2) |
| bootstrap chain | `.github/actions/setup-mach/bootstrap.py`: published 4.26.5, bridge `878a8f66` single, audited `b65afb97` fixpoint, v5 `8464568d` fixpoint (std pin `168a9f76` at every stage). `8464568d` is `9a15ac3a6` plus the seeding removal (mach PR #3278: the compiler no longer seeds `res`, `opt` and `err` and no longer refuses a module that declares them); `9a15ac3a6` is `b4ab85122` plus the darwin build fix (mach PR #3277, the pinned std does not forward `O_NONBLOCK` on darwin) and is language-identical |
| suite at this phase | 1269 passed, 0 failed under the v5 stage compiler (mach `2a2918b23`) on linux-x86_64 after C5c (1300 after S7 on S6, the 31 tests of `types.result` and `types.option` removed with their modules; 1286 after S6 on S4b, 1278 after S4b on S4a and S8, 1266 after S4a on S8, 1259 after S8 on S3c, 1256 after S3c on S2, 1241 after S2, 1216 after S3b, 1199 after S3a, 1208 after the two `feat/618` filesystem producer fixes landed, 1185 at S1 phase 2, 1182 at S1 phase 1 under `9a15ac3a6`, 1157 on the base under both the 4.30.0 seed and the v5 compiler) |

## Compiler facts every lane must know

- **The declarations of `res`, `opt` and `err` are std's; the compiler has
  none.** mach `8464568d` (PR #3278, mach #3226) seeds nothing and no longer
  refuses a module that declares the three names. `std.types.result`
  (`res[T, E]`), `std.types.option` (`opt[T]`) and `std.types.error`
  (`err[E]`) declare them `pub` exactly as the contract spells them, one
  module per tag, and pin the shapes by test; every consuming module has
  `use std.types.result.res;`, `use std.types.option.opt;` and
  `use std.types.error.err;` as it needs them, alias-free. (The three were
  one module, `std.types.canonical`, until the owner's 2026-09-12 ruling
  split it; the module names deliberately reuse the names C5c deleted and
  nothing else in them is called `Result` or `Option`.) A module that names
  a canonical tag without
  the `use` fails to compile with `unresolved type name`, and a local binding
  named `res`, `opt` or `err` now shadows the tag in type position, which the
  seeded compiler hid.
- **The compiler consumes nothing of `std.types.result` or
  `std.types.option`.** At mach `33d60001e` (C5a, mach #3226) the compiler
  source has zero uses of `std.types.result`, `std.types.option`, `Void`,
  `ok_void` and `void_of`; C5c (std #617) deleted both modules, and the
  compiler at that pin builds and passes its suite against a std that has
  no legacy modules (the paired-pin proof is on the C5c PR). `err` and the
  other helper names are free: `std.data.toml` and `std.net.resolve`, which
  once imported the `std.types.result.err` helper and spelled the tag
  `canonical.err[E]`, spell the bare `err[E]` like every other module.
- **A user generic instantiates over a canonical tag like over any other
  declared type.** `Vector[res[T, E]]`, `Map[K, opt[V]]`, `Holder[opt[T]]`
  and the like build and behave (the mangler defect noted on mach #3218 had
  a nil owner module because the tags were seeded; declared in std they have
  one). Tests pin it: `vector: elements of canonical tag type round-trip`,
  `map: values of canonical tag type round-trip` and
  `std.types.result.res: user generics instantiate over the canonical tag`
  and its `option.opt` and `error.err` siblings.
  Nesting the canonical tags in each other works (`res[opt[T], E]`,
  `opt[res[T, E]]`), and a record field of canonical type works.
- Guards are lexical (contract "Payload places and guards"). The forms that
  bite during migration: an `or` arm is never guarded by the `if` arm's test,
  so `if (sel r.err) {...} or { r.ok }` is rejected, write
  `if (sel r.ok) { r.ok } or {...}`; `||` opens no guard; after an exiting
  chain the tested place is guarded for the rest of the block and **cannot be
  whole-assigned**, so a `var r` reused across a loop of pops must become a
  fresh `val` per iteration.
- `$is_tag` is comptime-only (a `$if` gate), and `$if` cannot appear inside a
  runtime `if` body.
- `sel` takes a place, never a call: `if (sel make(?r).err)` does not parse.
  Bind the outcome (`val made: err[E] = make(?r);`) or, in a test that only
  wants the yes/no, pass the value to a one-line predicate
  (`fun ok_err(r: err[E]) bool { ret sel r.ok; }`), which S3a does in
  `io.runtime`, `io.file.tests` and the runtime consumers. `||` opens no guard,
  so `if (sel r.err || r.ok != 1) { ret 1; }` is rejected even though every
  arm exits; split it into one `if` per term.

## Representation rules

The contract and the S0 census fix the rules; this phase applied them to the
foundations. Later lanes apply the same rules to their modules.

| outcome | representation |
| --- | --- |
| fallible operation with a value | `res[T, E]`, `E` a closed domain tag, never `str` |
| fallible operation with no value (unit success, "optional error" today) | `err[E]` |
| genuine absence (empty container, no match, no element at an index, unset variable) | `opt[T]` |
| closed set of alternatives that are not failures | a named `tag` (`SearchPosition`) |
| an answer that is a real yes/no (predicate, changed/unchanged, inserted/updated) | `bool`, or `res[bool, E]` when the question can also fail |
| combinable flags, native constants, foreign status integers at a native boundary | unchanged integer or nominal scalar |
| owners | explicit manual ownership: the caller releases what it received; a container never destroys elements; a refused growth leaves the container as it was |
| address-bound owners (allocator state, cancellation scopes, lifecycle attachments, queued sinks, runtime registrations) | in-place `init(*T, ...) err[E]` into caller-owned final storage; never returned by value inside `res` |
| owned text whose extent may exceed its length | `std.types.string.OwnedString` |

A nil receiver pointer (`*Vector`, `*Map`, `*Allocator` inside a container) is
a contract violation of the same class as any nil dereference and is not an
outcome. The one place std reports it is the allocator interface itself
(`allocator.Error.invalid`), because that is the boundary every owner passes
through.

## S1 corrections to the S0 census

Each row was executed as written here. The census proposal is quoted so the
owner can rule; converting any row back to the census form is mechanical.

| census row | census target | executed | why |
| --- | --- | --- | --- |
| `allocator.zallocate` | `res[*T, *u8]` | `res[*T, allocator.Error]` | census slip, `allocate` in the same row set is `res[*T, allocator.Error]` |
| `allocator.deallocate_raw` | `err[allocator.Error]` | `err[allocator.Error]` | as proposed, with a nil pointer as ok and the backend status as `release` |
| collection growth (`vector.reserve/ensure/push`, `deque.push_*`, `heap.push`, `map.insert`, `set.insert`) | `res[usize\|bool, str]` | `res[usize\|bool, allocator.Error]` | the only failures are allocation and extent overflow, both cases of `allocator.Error`; a message string is the erasure the census prose forbids |
| `vector.pop`, `deque.pop_*`, `map.get` | `res[opt[T], str]` (invalid owner kept) | `opt[T]`, `opt[*V]` | a nil receiver is invalid use under the raw-memory rules, not an outcome; `heap.pop` in the same census is already `opt` for the same operation |
| `vector.get`, `deque.get`, `slice.get` | `res[*T, str]` (bounds failure kept) | `opt[*T]` | no element at an index is absence, the same class as an empty pop |
| `slice.set` | `err[str]` | `bool` | stored or out of range is the one condition and a real yes/no |
| `map.remove`, `set.remove` | `res[bool, str]` | `bool` | removal never allocates; the only error was the nil receiver |
| `bitset.init` | `res[Bitset, str]` | `res[Bitset, allocator.Error]` | by value as proposed (a Bitset is relocatable, not address-bound); the error is typed |
| `types.string` constructors | `res[str, str]` | `res[str, StrError]` with `StrError { alloc: allocator.Error; bounds; }` | a slice outside its string is distinct from the allocator's refusal |
| `types.path` constructors | `res[Path, str]` | `res[Path, allocator.Error]` | allocation is the only failure |
| `types.semver.semver_parse` | `res[Semver, str]` | `res[Semver, SemverError]` with `SemverError { empty; syntax: usize; alloc: allocator.Error; }` | the census prose asks parsers to keep invalid syntax, overflow and allocation distinct; `syntax` carries the byte offset |
| `collections.sort.binary_search` | `tag SearchPosition { found; insertion }` | `tag SearchPosition { insertion: usize; found: usize; }` | `insertion` is declared first so a zero-initialized position reads as absent at index zero, not as a match at zero |
| `text.string.str_free` | `err[allocator.Error]` | `err[allocator.Error]` | as proposed; `str_dup` returns `res[str, allocator.Error]` (the census says `res[str, str]`, the same erasure correction) |
| `OwnedString` | "S1 provides" | `std.types.string.OwnedString` with `owned_adopt`, `owned_dup`, `owned_release` | placed beside `str` and `StrError` in the S1 types module rather than in S2's `text.string` |

S3a executed its rows as tabled with these corrections:

| table row | table target | executed | why |
| --- | --- | --- | --- |
| `io.file.root_open` | `res[Root, io_error.Error]` | `root_open(root: *Root, path: Path) err[io_error.Error]` | a `Root` is address-bound: watches borrow `*Root` and admitted handle-relative work waits on its condition, so it is initialized in place like every other address-bound owner in the rules table |
| `io.reader.read` at the end of the stream | "EOF distinct" | `err{ReadError.eof{0}}`, never `ok{0}` for a nonzero request | a source still reports the end as zero bytes (the POSIX shape); `read` classifies it once, so no consumer branches on `ok{0}` |
| `io.writer.write` when the sink accepts nothing | not tabled | `err{WriteError.stalled{0}}` | the same classification for sinks; `write_all` no longer has to special-case a zero count |
| `io.runtime.destroy` refusals | "retained facts in the error" | `EINVAL` when the runtime is not closed or already destroyed, `EBUSY` when live operations, queued completions, a native controller or a registered source remain | the two refusals were both `EINVAL`; a caller that must drain before destroying can now tell them apart |
| `io.file.watch_close` | `err[io_error.Error]` | as tabled (was `bool`) | a never-opened watch is `EINVAL` on `OP_CLOSE` |

S3b executed its rows as tabled with these corrections:

| table row | table target | executed | why |
| --- | --- | --- | --- |
| `filesystem.create_dir`, `remove_file`, `remove_dir`, `rename`, `symlink`, `temp_close`, `temp_remove`, `temp_close_and_remove` | `err[FsError]` | `err[io_error.Error]` | one native effect has one cause; wrapping it in the composite tag adds a layer no caller can use (the `types.path` constructors set the precedent: allocation is the only failure, so `allocator.Error` is the type). `temp_close_and_remove` runs both effects and reports the close failure with the removal's code in `cleanup_code` |
| `filesystem.metadata`, `metadata_link`, `stat_of` | `res[T, io_error.Error\|FsError]` | `res[Metadata, io_error.Error]` | nothing allocates; `stat_of_error`, the typed twin of `stat_of`, is removed rather than kept as a second spelling |
| `filesystem.exists`, `is_file`, `is_dir`, `is_symlink` | `res[bool, io_error.Error]` | as tabled, with `ENOTDIR` a successful false beside `ENOENT` | a path through a regular file names nothing, which is the question asked; `EACCES` and `ELOOP` are refusals |
| `filesystem.Metadata.created` | not tabled | `opt[Time]` | the record's absence field is spelled canonically with the module |
| `filesystem.read_dir`, `read_string`, `read_bytes`, `write_bytes` after a complete transfer | not tabled | a close failure is the outcome (`io` on `OP_CLOSE`) and owns nothing | the bytes are not known to have reached the file; before, `write_bytes` and `read_bytes` discarded it |
| `filesystem.create_dir_all` | "cannot create directory" | the last creation's `io_error.Error` | the refusal exists and was being erased |
| `filesystem.transaction.prepare` `write_cb` | `R.Result[R.Void, str]` | `fun(*W, *m_writer.Writer) err[WriteError]` | a producer writes through the writer and its outcome is the writer's frozen tag (`format` and `derive` produce the same, S2); the transaction folds any error into `REJECTED` and reads the sink's own native code first, exactly as before |
| `filesystem.transaction.validate` `validator` | `R.Result[bool, str]` | `fun(*V, *u8, usize) bool` | false or an error were both `REJECTED`; the answer is a real yes/no |
| `filesystem.transaction.BackupOutcome.failure`, `cleanup_failure` | not tabled | `err[Error]` fields | the report's two independent outcomes, spelled as the module's unit outcome |
| `filesystem.transaction.ownership.initialize_claims` | unchanged `i64` | `err[removal.Error]` | `feat/618` `dac63cd` typed it (cursor and cleanup failures are two facts); landed as the canonical spelling. The other ownership operations stay native `i64` |
| `io.error.Error` | unchanged record | gains `cleanup_code: i64` | `feat/618` `dac63cd`: the first cleanup failure observed beside a primary refusal, zero when none; every existing construction stays valid and S3a's frozen consumers are untouched |

S2 executed its rows as tabled with these corrections:

| table or census row | tabled target | executed | why |
| --- | --- | --- | --- |
| `format.vformat`, `format.format` | `res[usize, WriteError]` | `res[usize, FormatError]` with `FormatError { syntax: usize; few_holes: usize; many_holes: usize; write: WriteError; alloc: A.Error; }` | a malformed format string and an argument-count mismatch are the format's own failures, distinct from the sink's; the sink's outcome nests as `write` with its persisted prefix. `write_*` and `write_value` take no format string and stay `res[usize, WriteError]` |
| `format.sprint` | `res[OwnedString\|str, FormatError]` | `res[str, FormatError]` (extent `str_len + 1`, released with `text.string.str_free`) | the result is measured exactly before it is allocated, so there is no spare extent to keep; `alloc` is the tag's own case, not a shim |
| `format.capacity_exhausted` | listed as a translation shim | retained as the span sink's native `ENOSPC` `WriteError` | it is the bounded sink reporting its own refusal through the frozen `WriteError`, not a message spelled over a typed outcome; `ERR_SHORT_WRITE` and `write_error_text` are gone |
| `print.printf`, `eprintf`, `printlnf`, `eprintlnf` | `res[usize, WriteError]` | `res[usize, FormatError]` | they format, so they can fail the way `format` does; `print`, `println`, `eprint`, `eprintln`, `u64`, `eu64` are `res[usize, WriteError]` as tabled |
| `input.read_line`, `read_line_from` | `res[usize, ReadError]` | `res[usize, InputError]` with `InputError { read: ReadError; too_long: usize; }` | a line that does not fit the buffer is not a reader failure; it carries the bytes buffered, the overflowing byte is consumed and dropped, and the next call continues. `read{eof{0}}` is the end of input with nothing buffered, distinct from an empty line `ok{0}` |
| `text.parse.ParseError` | "invalid syntax and overflow distinct" | `ParseError { empty; syntax: usize; overflow: usize; base: u8; }` | an empty input and a base outside 2..36 are distinct from a bad byte; `syntax` and `overflow` carry the byte offset |
| `data.json.dnit` | not tabled | `err[allocator.Error]` (every child released, first refusal reported) | allocator-release, the same shape as every container `dnit` |
| `data.json.value_get`, `value_find` | not tabled (census `opt[*Value]`) | `opt[*Value]` | no child at an index and no entry with a key are absence; the pointer borrows the tree |
| `data.json.value_key` | not tabled (census `opt[str]`) | `opt[str]` (`value_key_len` unchanged) | the same absence |
| `data.toml.get`, `get_table`, `get_array`, `array_get`, `table_value` | not tabled (census `opt[*T]`) | `opt[*Value]`, `opt[*Table]`, `opt[*Array]` | absence and wrong shape were a nil pointer, the last pointer-as-option in the module; nil receivers are contract violations and no longer special-cased (`table_len`, `array_len` included) |
| `data.toml.get_str`, `table_key` | not tabled (census `opt[str]`) | `opt[str]` | the same absence |
| `data.toml.TomlError` | "positioned syntax distinct" | `TomlError { syntax: usize; overflow: usize; depth: usize; conflict: usize; alloc: Error; }` | an integer that does not fit, nesting past the bound and a key colliding with a value of another shape each carry their offset |
| `encoding.binary.EncodeError` | "alloc and invalid-encoder distinct" | `EncodeError { alloc: A.Error; overflow; invalid; full: usize; alignment: usize; reserved; bounds; inactive; stale; busy; }` | the builder and reservation refusals were each a distinct message; each is a case now |
| `encoding.binary.DecodeError` | "short input distinct from malformed" | `DecodeError { short: usize; invalid; alignment: usize; bounds; unterminated; }` | `short` carries the bytes remaining; the malformed cases are named |
| `compress.*.finish` (inflate, zlib) | `res[Progress, InflateError]` | `err[InflateError]` | a completed stream has no value; `truncated{0, 0}` when the stream did not reach its end, `closed` after `dnit`. `gzip.finish` keeps `res[Progress, InflateError]` because it drains output |
| `compress.*` nil arguments | `"inflater is nil"`, `"gzip input is nil"` | no check | a nil decoder, or a nil buffer with a nonzero length, is a contract violation under the raw-memory rules, not an outcome |
| `io.reader.advance`, `io.writer.advance` | private | `pub` | a composite consumer (`input`, `format`, `data.json`) rebases a prefix the same way the reader and writer do; additive, no frozen row changes |

S3c executed its rows as tabled with these corrections:

| table row | table target | executed | why |
| --- | --- | --- | --- |
| `process.env.current_dir` | native and allocation failure distinct | `EnvError.changed` as a third case, shared with `value` | the platform reports only `ERANGE` for a directory longer than the probe; a directory that grew again between the probe and the exact read is the same bounded race `value` reports, not a native failure |
| `process.exec.wait`, `try_wait`, `wait_within` on a zero pid | not tabled | `Error.native{EINVAL, PROCESS_OP_WAIT}`, no wait is issued | a `Child` with no pid is invalid use, not "no child exited": a kernel `waitpid(0)` would reap an arbitrary group member |
| `process.exec.output` when the drain fails | "secondary wait failure" inside `Error` | `Error.output{OutputFailure{read: ReadError; child: Child; wait: opt[os.ProcessWaitError]}}` | the drain's failure keeps the reader's typed outcome (bytes delivered, native cause) beside the wait that followed it; a wait that reaped the child leaves `child` at pid zero, a wait that failed leaves the child retained and its native failure in `wait` |
| `process.exec.resolve`, `resolve_in` | `res[T, Error]` | `res[str, Error]` with `alloc: A.Error` and `env: EnvError` as their own cases; a refused copy releases the joined candidate before reporting | the PATH read and the candidate copy are the two acquisition sites, and both refusals were `str` messages |
| `process.events.notify_service_stop` | not tabled | `err[io_error.Error]` | the same unit-success shape as `make` and `close` |
| `process.exec.resolve_in` when a candidate cannot be examined | not tabled (S3b left `file_exists`, reading a refused `is_file` query as absent) | the search continues past the refused query, a later hit still wins, and a search that finds nothing reports the last refusal as `Error.query{io_error.Error}` instead of `not_found` | `execvp`'s rule: an unreadable PATH entry does not hide a program further along, and a name found nowhere is not "not found" when a directory could not be looked at |
| `net.resolve.lines.next` with a zero capacity | not tabled | `EINVAL` on `OP_READ` | a line cannot be delivered into no storage; before, a zero capacity read as an empty line |
| `net.resolve.conf.load`, `net.resolve.hosts.collect` | "config loading surfaces read/close failure" | `load` `err[io_error.Error]`, `collect` `res[usize, io_error.Error]`; a missing file is the defaults (`load`) or zero entries (`collect`), every other open, read or close failure is reported | `ENOENT` is the documented absent-configuration case; a permission or read failure used to fall through to the defaults silently |
| `net.resolve.shared` allocation failures | `alloc: allocator.Error` distinct | `types.Error{kind: OUT_OF_MEMORY, native_code: ENOMEM}` for a refused acquisition, `{SYSTEM_FAILURE, status}` for a refused release | `types.Error` is the retained resolver record: the adapter boundary (`types.AdapterFun`) returns it by value and the completion queue stores it, so it cannot become a tag nesting `allocator.Error` without changing the adapter contract; the two allocator cases stay distinct through the existing kinds |
| `net.resolve.lookup.Outcome` | "becomes a tag" | `pub tag Outcome: u8 { found; no_name; temporary; failed; }` | `found` first so a zero-initialized answer reads as found only when `resolve_name` wrote it; the adapters map the three failures onto `types.NO_NAME`, `TEMPORARY` and `SYSTEM_FAILURE` |

## S4a corrections to the S0 census

| census row | census target | executed | why |
| --- | --- | --- | --- |
| `sync.thread.join_result` | `err[ThreadError]` beside `join` | removed, `join` is the checked operation | two names for one operation once both are checked |
| `sync.once.run` | `err[InitError]` | `res[bool, InitError]` | the S1 table's form; the real "this call initialized" boolean is kept |
| `sync.once.InitFun` | (not in the census) | `fun(ptr) err[i64]` | the census prose requires the initializer's actual failure retained, which a bool cannot carry |
| `sync.cancel.finish`, `unregister` | `res[bool, StateError]` | as proposed, `ok{false}` meaning the completion hook owns the registration | the S1 table listed them under `err[StateError]`; the census row is the one with the real boolean |
| `sync.cancel.expire` | `res[bool, StateError]` | as proposed; a `destroyed` scope is the error, a scope with no deadline or a deadline not yet reached is `ok{false}` | |
| `sync.channel.Status` | a closed tag | `Status[T]`, generic over the element | the received element rides on the `received` case |
| `sync.worker_pool.Status` | a closed tag | as proposed, `spawn_failed` and `join_failed` carry the `ThreadError` | the census prose asks the pool to preserve native refusals; `last_thread_error` still returns the `i64` code, 0 when none |
| `sync.condition.WaitStatus` | a closed tag | `{ invalid; failed: i64; timed_out; notified; }` | a refused native wait keeps its code instead of collapsing into one failure case |
| `chrono.time.now`, `monotonic` | `res[Time, io_error.Error]` | as proposed, spelled `time.Clock`; the error is `from_code(code, OP_READ)` | |

## S4b corrections to the S0 census

| census row | census target | executed | why |
| --- | --- | --- | --- |
| `log.sink.WriteReport.error` | `WriteReport` retained "with failure" | `error: str` removed; `WriteStatus` is a closed tag whose `partial`, `failed` and `rejected` cases carry the `SinkError`, and `cause(report)` answers `opt[SinkError]` | the failure had to become typed to remove the `report_write` shim, and a status-plus-optional-error pair lets a report claim `persisted` with an error or `failed` without one (three of the eighteen rows of the old report matrix tested exactly those lies); with the cause riding on the case they cannot be spelled |
| `log.sink.queued_close_abort` | `err[SinkError]` with the `rejected_len` output pointer | `res[usize, SinkError]` (`Aborted`), the output pointer removed | the transferred count is the operation's value; a refused abort (storage too small) is `invalid` and leaves every record queued |
| `log.sink.queued_close_drain` | `err[SinkError]` | as tabled; close is idempotent, the "already closed" boolean is not reported | a second drain changes nothing and refuses nothing; `queued_join` is the call whose state matters |
| `log.sink.queued_join` | `err[SinkError]` "preserving thread failure" | as tabled; a failed native join is recorded as `thread: ThreadError` and replayed to every later joiner instead of re-joining the worker | the old code re-entered `thread.join` after a failure, which is invalid on a joined-or-failed handle; `queued_thread_error` still answers the `i64` code (0 when none, `ERROR_INVALID` for a sink never made) |
| `log.sink.queued_destroy` refusals | `err[SinkError]` | `unjoined` before a completed join, `busy` while joiners wait, `queue: channel.StateError` when the channel refuses | three refusals were one `false` |
| `log.record.NowFun`, `clock_now` | "unchanged values" (S4a left the question to S4b) | `NowFun` returns `time.Clock`; `clock_now` returns `Sample` = `res[Time, ClockError]` with `invalid` for a malformed clock and `read: io_error.Error` for a source that refused; `log.write` and the global `log_msg` fail the write with `SinkError.clock` and publish nothing | a failed clock is never zero time (the S4a clock rule); a record is never given a timestamp it did not have. `write_at` takes a caller timestamp and needs no clock |
| `log.record.Encoded.error` | `EncodeStatus` a closed tag | `error: str` removed with the four `ERR_*` messages; `EncodeStatus` is `{ encoded; truncated; rejected; failed: EncodeError }` and `EncodeError` is `{ invalid; buffer: usize; limit; }` | `rejected` is the reject policy's outcome, not a failure; the failure cases nest so `SinkError.encode` can carry them without carrying the success cases |
| `log.sink.SinkError.contract` | one `invalid` | `invalid` (nil, uninitialized or malformed argument) kept apart from `contract` (inconsistent delivery parameters) and `malformed` (an adapter's report broke the delivery contract) | the three are different programs' faults: the caller's argument, the caller's contract, the adapter |
| `log.sink` direct report validation | (not in the census) | a `write` cause must agree with the report about the persisted prefix (`writer.persisted(e) == report.persisted`) or the report is `malformed` | the prefix now lives in two places; the validator refuses the disagreement |
| `terminal.TermError` | "nesting the native cause" | `pub tag TermError: u8 { native: io_error.Error; }` in `std.terminal.error`, `OP_OPTION` for the mode and queue controls, `OP_READ` for a poll; the Windows backend decodes `GetLastError` through the OS layer's `last_error` (made `pub` and forwarded by `std.system.os.windows`) instead of a fixed message | one case today, a place to grow (a not-a-terminal classification would need per-backend decoding and is not attempted) |

## Frozen core signatures

"Frozen" means S2 to S8 code against exactly this and C1 pins the compiler's
consumers to it. Anything not in this table is a lane's to shape within the
rules above.

### `std.allocator`

| API | signature | frozen |
| --- | --- | --- |
| `Error` | `pub tag Error: u8 { exhausted; overflow; invalid; release: i64; }` | yes |
| `Allocator` | `rec { ctx: ptr; fn_allocate: fun(ptr, usize, usize) opt[ptr]; fn_reallocate: fun(ptr, ptr, usize, usize, usize) opt[ptr]; fn_deallocate: fun(ptr, ptr, usize, usize) i64; }` | yes |
| `allocate_raw` | `fun(a: *Allocator, size: usize, align: usize) res[ptr, Error]` | yes |
| `reallocate_raw` | `fun(a: *Allocator, p: ptr, old_size: usize, new_size: usize, align: usize) res[ptr, Error]` | yes |
| `deallocate_raw` | `fun(a: *Allocator, p: ptr, size: usize, align: usize) err[Error]` | yes |
| `allocate[T]`, `zallocate[T]` | `fun(a: *Allocator, count: usize) res[*T, Error]` | yes |
| `reallocate[T]` | `fun(a: *Allocator, p: *T, old_count: usize, new_count: usize) res[*T, Error]` | yes |
| `deallocate[T]` | `fun(a: *Allocator, p: *T, count: usize) err[Error]` | yes |

Contract: zero-size success is `ok{nil}` and asks no backend; a byte count that
does not fit `usize` is `overflow` before the backend is asked; a nil allocator
or an alignment that is zero or not a power of two is `invalid`; a refused
request is `exhausted` and changes nothing; a refused resize leaves the old
allocation owned by the caller; a release the backend refuses carries the
backend's negative status in `release`. The callbacks are the backend's
`some{ptr}` or `none{}`; the portable producer turns them into `Error`.

### Allocator backends

| API | signature | frozen |
| --- | --- | --- |
| `arena.init` | `fun(ar: *Arena, backing: *Allocator, cap: usize) err[allocator.Error]` | yes |
| `arena.make` | `fun(a: *Allocator, ar: *Arena) err[allocator.Error]` | yes |
| `arena.dnit` | `fun(ar: *Arena) err[allocator.Error]` (every chunk released, first refusal reported) | yes |
| `arena.reset` | unchanged | yes |
| `bump.make` | `fun(a: *Allocator, state: *BumpState) err[A.Error]` | yes |
| `fixed.make` | `fun(a: *Allocator, state: *FixedState, buf: *u8, cap: usize) err[A.Error]` | yes |
| `fixed.reset`, `fixed.remaining` | unchanged | yes |
| `page.make` | `fun(a: *Allocator) err[allocator.Error]` | yes |
| `testing.make` | `fun(t: *Testing) err[allocator.Error]` | yes |
| `testing.dnit`, counters, `fail_at_ordinal`, `clear_failure`, `leaked`, `tracking_exhausted` | unchanged (`dnit` returns the reclaimed count) | yes |

All backend initializers are in-place into caller-owned storage: the arena,
bump and fixed states are address-bound (the interface points at them).

### Collections

| API | signature | frozen |
| --- | --- | --- |
| `vector.init[T]` | `fun(a: *A.Allocator) Vector[T]` | yes |
| `vector.dnit[T]` | `fun(vec: *Vector[T]) err[A.Error]` | yes |
| `vector.reserve[T]`, `ensure[T]` | `fun(vec: *Vector[T], n: usize) res[usize, A.Error]` | yes |
| `vector.push[T]` | `fun(vec: *Vector[T], value: T) res[usize, A.Error]` | yes |
| `vector.pop[T]` | `fun(vec: *Vector[T]) opt[T]` | yes |
| `vector.get[T]` | `fun(vec: *Vector[T], index: usize) opt[*T]` | yes |
| `vector.is_empty[T]`, `clear[T]` | unchanged | yes |
| `map.init[K, V]` | unchanged | yes |
| `map.dnit[K, V]` | `fun(m: *Map[K, V]) err[allocator.Error]` (all three buffers released, first refusal reported) | yes |
| `map.insert[K, V]` | `fun(m: *Map[K, V], key: K, value: V) res[bool, allocator.Error]` (true inserted, false updated in place) | yes |
| `map.get[K, V]` | `fun(m: *Map[K, V], key: *K) opt[*V]` | yes |
| `map.remove[K, V]` | `fun(m: *Map[K, V], key: *K) bool` | yes |
| `map.contains`, `is_empty`, `length`, `capacity`, `clear`, hash and eq functions | unchanged | yes |
| `set.*` | mirrors `map`: `dnit` `err[allocator.Error]`, `insert` `res[bool, allocator.Error]`, `remove` `bool` | yes |
| `deque.dnit[T]` | `fun(dq: *Deque[T]) err[allocator.Error]` | yes |
| `deque.push_back[T]`, `push_front[T]` | `fun(dq: *Deque[T], value: T) res[usize, allocator.Error]` | yes |
| `deque.pop_back[T]`, `pop_front[T]` | `fun(dq: *Deque[T]) opt[T]` | yes |
| `deque.get[T]` | `fun(dq: *Deque[T], index: usize) opt[*T]` | yes |
| `heap.dnit[T]` | `fun(h: *Heap[T]) err[allocator.Error]` | yes |
| `heap.push[T]` | `fun(h: *Heap[T], value: T) res[usize, allocator.Error]` | yes |
| `heap.pop[T]` | `fun(h: *Heap[T]) opt[T]` | yes |
| `heap.peek[T]` | `fun(h: *Heap[T]) opt[*T]` | yes |
| `bitset.init` | `fun(alloc: *allocator.Allocator, nbits: usize) res[Bitset, allocator.Error]` | yes |
| `bitset.dnit` | `fun(bs: *Bitset) err[allocator.Error]` | yes |
| `bitset.set/clear/get/toggle/count/clear_all/set_all` | unchanged | yes |
| `slice.get[T]` | `fun(s: Slice[T], index: usize) opt[*T]` | yes |
| `slice.set[T]` | `fun(s: Slice[T], index: usize, value: T) bool` | yes |
| `sort.SearchPosition` | `pub tag SearchPosition: u8 { insertion: usize; found: usize; }` | yes |
| `sort.binary_search[T]` | `fun(data: *T, len: usize, target: *T, cmp: fun(*T, *T) i64) SearchPosition` | yes |
| `sort.swap/reverse/sort/is_sorted` | unchanged | yes |

Ownership: a pushed value is copied in and stays the caller's on refusal; a
popped value is copied out and its storage (if it owns any) is the caller's to
release; `get` borrows container storage and expires on growth, removal or
`dnit`; `dnit` releases the container's buffers only and never visits
elements; replacing an owning value in a map is `get`, release the old owner,
`insert`. A refused growth leaves the container exactly as it was, and a map
growth that is refused part way releases the buffers it acquired.

### Types

| API | signature | frozen |
| --- | --- | --- |
| `types.string.StrError` | `pub tag StrError: u8 { alloc: A.Error; bounds; }` | yes |
| `types.string.OwnedString` | `pub rec OwnedString { data: str; len: usize; extent: usize; a: *A.Allocator; }` | yes |
| `types.string.owned_adopt` | `fun(a: *A.Allocator, data: str, len: usize, extent: usize) OwnedString` | yes |
| `types.string.owned_dup` | `fun(a: *A.Allocator, s: str) res[OwnedString, A.Error]` | yes |
| `types.string.owned_release` | `fun(o: *OwnedString) err[A.Error]` (record owns nothing afterwards; a refused release leaves it owning) | yes |
| `str_copy`, `str_join`, `str_trim`, `str_trim_left`, `str_trim_right`, `str_to_lower`, `str_to_upper`, `str_repeat`, `str_replace` | `... res[str, StrError]` (extent is `str_len + 1`, released with `text.string.str_free`) | yes |
| `str_copy_slice` | `fun(a, s, start, len) res[str, StrError]` (`bounds` when the slice is outside `s`) | yes |
| `str_index_of`, `str_index_of_from`, `str_last_index_of`, `str_index_char`, `str_last_index_char` | `... opt[usize]` | yes |
| `str_find`, `str_find_last`, `str_find_char`, `str_find_last_char` | `... opt[str]` | yes |
| `str_len`, `str_empty`, `str_equals`, `str_region_equals`, `str_compare`, `str_starts_with`, `str_ends_with`, `str_contains`, `str_contains_char` | unchanged | yes |
| `types.view.view_index_char` | `fun(v: View, c: char) opt[usize]` | yes |
| `types.view.view`, `view_eq_str`, `view_contains_char` | unchanged | yes |
| `types.path.stem/clone/join/parent/resolve/clean` | `... res[Path, allocator.Error]` (extent is `str_len + 1`; `clean` shrinks to that extent and releases the working buffer on a refused shrink) | yes |
| `types.path` predicates and views (`separator`, `is_separator`, `root`, `has_separator`, `is_empty`, `is_abs`, `is_root`, `seg_count`, `filename`, `extension`) | unchanged | yes |
| `types.semver.SemverError` | `pub tag SemverError: u8 { empty; syntax: usize; alloc: allocator.Error; }` | yes |
| `types.semver.semver_parse` | `fun(input: str, a: *allocator.Allocator) res[Semver, SemverError]` (a prerelease copied before a refused build copy is released) | yes |
| `types.semver` predicates and `semver_compare` | unchanged | yes |
| `types.char`, `types.bool`, `types.size` | unchanged | yes |
| `text.string.str_dup`, `str_dup_range` | `... res[str, allocator.Error]` | yes |
| `text.string.str_free` | `fun(a: *Allocator, s: str) err[allocator.Error]` | yes |
| `memory.*` | unchanged (predicates and infallible effects) | yes |
| `types.result` (`res[T, E]`), `types.option` (`opt[T]`), `types.error` (`err[E]`) | the three canonical declarations, one module per tag (split from `types.canonical` on the 2026-09-12 ruling); shapes pinned by test per module | yes |
| `types.result`, `types.option` (`Result`, `Option`, `Void`, `ok`, `err`, `ok_void`, `void_of`, `some`, `none`, `is_*`, `unwrap*`) | removed (C5c, std 2.0.0): both modules and their `libstd` forwards deleted after S2 to S8 and mach #3226; the compiler at mach `33d60001e` consumed nothing of them | removed |

### Text, encoding, data and compression (S2)

| API | signature | frozen |
| --- | --- | --- |
| `text.parse.ParseError` | `pub tag ParseError: u8 { empty; syntax: usize; overflow: usize; base: u8; }` | yes |
| `text.parse.parse_u64`, `parse_u64_exact`, `parse_i64`, `parse_i64_exact` | `fun(s: str, base: u8) res[u64\|i64, ParseError]` | yes |
| `text.parse.parse_f64`, `parse_f64_exact` | `fun(s: str) res[f64, ParseError]`; `parse_f64_len` `fun(s: str, len: usize) res[f64, ParseError]` | yes |
| `format.FormatError` | `pub tag FormatError: u8 { syntax: usize; few_holes: usize; many_holes: usize; write: WriteError; alloc: A.Error; }` | yes |
| `format.write_bytes`, `write_str`, `write_byte`, `write_newline`, `write_u64`, `write_i64`, `write_hex_u64`, `write_ptr`, `write_f64`, `write_value` | `... res[usize, WriteError]` (the payload is the persisted prefix) | yes |
| `format.vformat`, `format` | `fun(w: *writer.Writer, fmt: str, va: ...) res[usize, FormatError]` | yes |
| `format.sprint` | `fun(a: *A.Allocator, fmt: str, va: ...) res[str, FormatError]` (extent `str_len + 1`, released with `text.string.str_free`; a format failure is reported before any allocation) | yes |
| `print.print`, `println`, `eprint`, `eprintln`, `u64`, `eu64` | `... res[usize, WriteError]` | yes |
| `print.printf`, `eprintf`, `printlnf`, `eprintlnf` | `... res[usize, FormatError]` | yes |
| `input.InputError` | `pub tag InputError: u8 { read: ReadError; too_long: usize; }` | yes |
| `input.read_line_from` | `fun(r: *reader.Reader, buf: *u8, cap: usize) res[usize, InputError]`; `read_line` `fun(buf: *u8, cap: usize) res[usize, InputError]` | yes |
| `encoding.binary.EncodeError` | `pub tag EncodeError: u8 { alloc: A.Error; overflow; invalid; full: usize; alignment: usize; reserved; bounds; inactive; stale; busy; }` | yes |
| `encoding.binary.DecodeError` | `pub tag DecodeError: u8 { short: usize; invalid; alignment: usize; bounds; unterminated; }` | yes |
| `encoding.binary.encoder_dnit` | `fun(e: *Encoder) err[A.Error]` | yes |
| `encoding.binary.reserve`, `write_*`, `patch_*`, `align`, `builder_write_*`, `builder_patch_*`, `builder_align`, `builder_rollback`, `builder_commit`, `reservation_rollback` | `... res[usize, EncodeError]`; `builder_checkpoint` `res[Checkpoint, EncodeError]`; `builder_reserve` `res[Reservation, EncodeError]` | yes |
| `encoding.binary.read_u8/u16/u32/u64` | `... res[uN, DecodeError]`; `read_bytes` `res[*u8, DecodeError]`; `read_str` `res[str, DecodeError]`; `skip`, `align_read`, `cursor_rollback` `res[usize, DecodeError]`; `read_subview` `res[Cursor, DecodeError]`; `cursor_checkpoint` `res[Checkpoint, DecodeError]` | yes |
| `encoding.base64`, `encoding.hex`, `text.utf8` | unchanged | yes |
| `data.json.JsonError` | `pub tag JsonError: u8 { syntax: usize; depth: usize; alloc: allocator.Error; }` | yes |
| `data.json.parse` | `fun(src: *u8, src_len: usize, alloc: *allocator.Allocator) res[Value, JsonError]` (a partial parse releases what it acquired before reporting) | yes |
| `data.json.dnit` | `fun(alloc: *allocator.Allocator, v: *Value) err[allocator.Error]` | yes |
| `data.json.value_string_decode` | `fun(v: *Value, buf: *u8, len: usize) res[usize, JsonError]` | yes |
| `data.json.value_get`, `value_find` | `... opt[*Value]`; `value_key` `opt[str]` (borrow the tree; `value_key_len`, `value_count`, predicates and numbers unchanged) | yes |
| `data.json.write_value`, `object_begin`, `object_end`, `object_end_value`, `field_*`, `array_*`, `value_f64`, `write_json_string` | `... err[WriteError]` (the payload is the emitted prefix) | yes |
| `data.toml.TomlError` | `pub tag TomlError: u8 { syntax: usize; overflow: usize; depth: usize; conflict: usize; alloc: Error; }` | yes |
| `data.toml.parse` | `fun(a: *Allocator, src: str) res[Table, TomlError]` (nothing a failed parse built survives) | yes |
| `data.toml.dnit` | `fun(a: *Allocator, t: *Table) err[Error]` | yes |
| `data.toml.get`, `array_get`, `table_value` | `... opt[*Value]`; `get_table` `opt[*Table]`; `get_array` `opt[*Array]`; `get_str`, `table_key` `opt[str]`; `get_int` `opt[i64]`; `get_float` `opt[f64]`; `get_bool` `opt[bool]` (absence or wrong shape is `none`) | yes |
| `derive.fmt[T]` | `fun(w: *writer.Writer, v: *T) res[usize, WriteError]`; `eq`, `hash`, `clone`, `check` unchanged | yes |
| `compress.inflate.Defect` | `pub tag Defect: u8 { block_type; stored_length; code_count; length_code_set; length_code; repeat_no_previous; repeat_overrun; oversubscribed_literals; incomplete_literals; oversubscribed_distances; incomplete_distances; literal_code; distance_code; distance_range; method; window; header_check; dictionary; magic; flags; header_checksum; checksum; length; }` (the deflate cases are inflate's, the framing cases the wrappers'; one tag describes a whole stream) | yes |
| `compress.inflate.Committed`, `Fault` | `pub rec Committed { consumed: usize; written: usize; }`, `pub rec Fault { defect: Defect; consumed: usize; written: usize; }` | yes |
| `compress.inflate.InflateError` | `pub tag InflateError: u8 { alloc: A.Error; malformed: Fault; truncated: Committed; full: Committed; closed; finished; invalid; }` (re-exported by `zlib` and `gzip`) | yes |
| `compress.inflate.advance`, `settled`, `malformed`, `truncated` | `fun(e: InflateError, consumed: usize, written: usize) InflateError`, `fun(e: InflateError) InflateError`, `fun(defect: Defect, consumed: usize, written: usize) InflateError`, `fun(consumed: usize, written: usize) InflateError` | yes |
| `compress.{inflate,zlib,gzip}.init` | `fun(a: *A.Allocator) res[Inflater\|Decompressor, InflateError]` (`alloc` is the only failure; a decoder is relocatable, not address-bound) | yes |
| `compress.{inflate,zlib,gzip}.dnit` | `fun(z: *T) err[A.Error]` (a decoder holding no window is already released; a refused release leaves it owning) | yes |
| `compress.{inflate,zlib,gzip}.decompress` | `fun(z: *T, src: *u8, src_len: usize, dst: *u8, dst_len: usize) res[Progress, InflateError]` (a failure carries the counts this call committed; `closed` after `dnit`) | yes |
| `compress.{inflate,zlib}.finish` | `fun(z: *T) err[InflateError]`; `compress.gzip.finish` `fun(z: *Decompressor, dst: *u8, dst_len: usize) res[Progress, InflateError]` (`finished` on input after it) | yes |
| `compress.{inflate,zlib,gzip}.decompress_into` | `fun(a, src, src_len, dst, dst_len) res[usize, InflateError]` (`malformed`, `truncated` and `full` carry the counts over the whole call) | yes |
| `compress.{inflate,zlib,gzip}.decompress_alloc` | `fun(a, src, src_len) res[Vector[u8], InflateError]` (on failure the vector is already released) | yes |
| `compress.*.is_done`, `reset`, `Progress`, status constants, `WINDOW` | unchanged | yes |
| `math.mat4.mat4_inverse` | `fun(m: Mat4) opt[Mat4]` | yes |
| `io.reader.advance`, `io.writer.advance` | `pub fun(error: ReadError\|WriteError, delivered\|written: usize) ReadError\|WriteError` (additive) | yes |

Contract: a composite operation's error payload is the whole prefix the call
committed, never the whole stream's (a gzip call that fails in its second
member reports that call's consumed and written; the sticky failure it stores
is re-reported `settled`, with nothing committed). Every parser releases what
it acquired before reporting `alloc`; every emitter's `WriteError` payload is
the prefix persisted.

### I/O (S3a)

| API | signature | frozen |
| --- | --- | --- |
| `io.reader.ReadFailure` | `pub rec ReadFailure { delivered: usize; error: io_error.Error; }` | yes |
| `io.reader.ReadError` | `pub tag ReadError: u8 { eof: usize; would_block: usize; native: ReadFailure; alloc: A.Error; }` (every payload but `alloc` is the bytes delivered before the outcome) | yes |
| `io.reader.ReadFun` | `fun(ptr, *u8, usize) res[usize, ReadError]` (a source returns the bytes it delivered, `ok{0}` at the end of the stream, or its native failure; `read` classifies) | yes |
| `io.reader.read` | `fun(r: *Reader, buf: *u8, len: usize) res[usize, ReadError]` (`ok{0}` only for `len == 0`; the end of the stream is `eof{0}`; a native `WOULD_BLOCK` is `would_block{0}`) | yes |
| `io.reader.read_exact` | `fun(r: *Reader, buf: *u8, len: usize) err[ReadError]` (the payload carries the bytes delivered before the outcome) | yes |
| `io.reader.read_all` | `fun(a: *A.Allocator, r: *Reader) res[Vector[u8], ReadError]` (the caller owns the vector; on failure it is already released) | yes |
| `io.reader.read_str` | `fun(a: *A.Allocator, r: *Reader) res[OwnedString, ReadError]` (extent is the buffer's capacity, released whole by `owned_release`) | yes |
| `io.reader.native_failure` | `fun(delivered: usize, error: io_error.Error) ReadError` | yes |
| `io.writer.WriteFailure` | `pub rec WriteFailure { written: usize; error: io_error.Error; }` | yes |
| `io.writer.WriteError` | `pub tag WriteError: u8 { stalled: usize; would_block: usize; native: WriteFailure; }` (every payload is the persisted prefix) | yes |
| `io.writer.WriteFun` | `fun(ptr, *u8, usize) res[usize, WriteError]` (a sink returns the bytes it accepted, `ok{0}` when it accepts nothing, or its native failure; `write` classifies) | yes |
| `io.writer.write` | `fun(w: *Writer, buf: *u8, len: usize) res[usize, WriteError]` (`ok{0}` only for `len == 0`; nothing accepted is `stalled{0}`; a native `WOULD_BLOCK` is `would_block{0}`) | yes |
| `io.writer.write_all`, `write_str` | `... err[WriteError]` (the payload carries the persisted prefix) | yes |
| `io.writer.persisted` | `fun(error: WriteError) usize` | yes |
| `io.writer.native_failure` | `fun(written: usize, error: io_error.Error) WriteError` | yes |
| `io.lifecycle.StateError` | `pub tag StateError: u8 { invalid; closed; exhausted; active; inactive; stale; busy; }` (the state-machine domain tag: `sync.channel`, `sync.worker_pool`, `net.resolve.cancel` and `log.sink` import it; a lane needing a new fact appends a case) | yes |
| `io.lifecycle.make` | `fun(lifecycle: *Lifecycle) err[StateError]` (in place) | yes |
| `io.lifecycle.attach` | `fun(lifecycle: *Lifecycle, attachment: *Attachment) err[StateError]` (in place; `active` when already attached, `closed` past OPEN, `exhausted` at the counter's limit) | yes |
| `io.lifecycle.settle` | `fun(attachment: *Attachment) res[bool, StateError]` (true when this settlement completed the owner's close; `inactive`, `stale`) | yes |
| `io.lifecycle.settle_closed_child` | `fun(attachment: *Attachment, child: *Lifecycle) res[bool, StateError]` (`busy` while the child is not CLOSED) | yes |
| `io.lifecycle.begin_close`, `begin_process_drain`, `fail`, `snapshot` | unchanged | yes |
| `io.handle` | unchanged predicates | yes |
| `io.runtime.make`, `release_source`, `unregister_source`, `complete`, `complete_copy`, `complete_batch`, `fail`, `complete_cancellation`, `cancel_timer`, `begin_native_control`, `wake`, `destroy` | `... err[io_error.Error]` | yes |
| `io.runtime.retire_source`, `close` | `... res[bool, io_error.Error]` (already retired, already closed) | yes |
| `io.runtime.register_source` | `... res[SourceToken, io_error.Error]`; `submit*`, `submit_timer*` `... res[Token, io_error.Error]`; `poll`, `wait` `... res[usize, io_error.Error]`; `prepare_wait` `res[WaitPlan, io_error.Error]`; `begin_close` `res[lifecycle.CloseResult, io_error.Error]` | yes |
| `io.file.root_open` | `fun(root: *Root, path: Path) err[io_error.Error]` (in place) | yes |
| `io.file.root_close`, `replace_confined`, `mapping_sync`, `mapping_close`, `watch_close` | `... err[io_error.Error]` | yes |
| `io.file.open_confined`, `read_at`, `write_at`, `map`, `transfer`, `watch_open`, `watch_scan` | `... res[T, io_error.Error]` (`watch_open` answers whether the path exists) | yes |
| `io.file.adapter.make`, `destroy` | `... err[io_error.Error]` (in place; `destroy` is `EBUSY` with active requests) | yes |
| `io.file.adapter.submit_read`, `submit_write` | `... res[io_runtime.Token, io_error.Error]`; `shutdown_drain` `res[bool, io_error.Error]`; `shutdown_abort` `res[usize, io_error.Error]` | yes |
| `io.file.adapter.attach_secret_scratch` | `fun(adapter: *Adapter, scratch: *^u8, scratch_length: usize) err[io_error.Error]` (S7; in place, the storage stays the caller's until `destroy`) | yes |
| `io.file.adapter.submit_secret_read`, `submit_secret_write` | `fun(adapter, scope, file, buffer: *^u8, length: usize, offset: u64, context: usize) res[io_runtime.Token, io_error.Error]` (S7) | yes |
| `system.os.secret.Borrow` | `pub rec Borrow { index: u32; generation: u32; }` (S7; `os.SecretBorrow`) | yes |
| `system.os.secret.borrow_*` | `borrow_open(data: *^u8, size, out: *Borrow) i64`, `borrow_close`, `borrow_size`, `borrow_wipe`, `borrow_fill`, `borrow_drain`, `borrow_copy`, `borrow_read_at(descriptor: i32, borrow, offset, len, file_offset: u64) i64`, `borrow_write_at` (S7; native `i64` boundary, forwarded as `os.secret_borrow_*`) | yes |
| `io.error.Error` | `pub rec Error { kind: Kind; code: i64; operation: Operation; cleanup_code: i64; }` (`cleanup_code` added by S3b from `feat/618`, zero when no cleanup failed) | yes |

Contract: a reader source or writer sink never spells `eof`, `stalled` or
`would_block` itself unless it wants to; it hands over bytes or a native
failure and `read`/`write` classify. A composite operation's error payload is
the whole prefix (`read_exact` after two partial reads reports the sum).
`read_all` releases its vector before reporting; `read_str` adopts the vector's
buffer whole. `WriteError` and `ReadError` are the domain tags the S2 and S4
consumers (`format`, `print`, `input`, `terminal`, `log`, `data.json`) import;
their shapes are frozen by this phase.

### Filesystem (S3b)

| API | signature | frozen |
| --- | --- | --- |
| `filesystem.FsError` | `pub tag FsError: u8 { io: io_error.Error; alloc: A.Error; read: ReadError; write: WriteError; removal: removal.Error; exhausted; published: io_error.Error; }` | yes |
| `filesystem.Metadata` | `pub rec Metadata { kind: Kind; size: usize; mode: u32; modified: Time; accessed: Time; created: opt[Time]; }` | yes |
| `filesystem.open`, `create` | `... res[File, io_error.Error]` | yes |
| `filesystem.close` | `fun(f: *File) err[io_error.Error]` (the handle is invalid afterwards whatever the outcome; a closed handle is `EBADF`) | yes |
| `filesystem.sync` | `fun(f: File) err[io_error.Error]` | yes |
| `filesystem.read`, `write` | `... res[usize, io_error.Error]`; `seek` `res[i64, io_error.Error]` | yes |
| `filesystem.identity_of`, `identity_link` | `... res[Identity, io_error.Error]`; `stat_of`, `metadata`, `metadata_link` `res[Metadata, io_error.Error]` | yes |
| `filesystem.exists`, `is_file`, `is_dir`, `is_symlink` | `fun(p: Path) res[bool, io_error.Error]` (`ENOENT` and `ENOTDIR` are `ok{false}`) | yes |
| `filesystem.create_dir`, `remove_file`, `remove_dir`, `rename`, `symlink` | `... err[io_error.Error]` | yes |
| `filesystem.read_bytes` | `fun(a, p) res[Vector[u8], FsError]`; `read_string` `res[str, FsError]` (extent `size + 1`; a shrunk file is `read{eof{delivered}}`) | yes |
| `filesystem.read_dir` | `fun(a, p) res[Vector[Listed], FsError]` (entries owned by the caller and released with `listed_free`, released whole on failure, an entry with no UTF-8 spelling listed as `unspellable`) | yes |
| `filesystem.write_bytes` | `fun(p, data, len, mode) err[FsError]` (`write` carries the persisted prefix) | yes |
| `filesystem.replace_bytes_atomic` | `fun(a, p, data, len, file_mode, dir_mode) err[FsError]` (`published{flush}` after the rename, every other case before it with the destination untouched) | yes |
| `filesystem.create_dir_all`, `remove_all` | `... err[FsError]` (`remove_all` refuses roots and dot names as `removal` with `containment`) | yes |
| `filesystem.temp_create` | `fun(a, prefix) res[TempFile, FsError]` (`exhausted` after `TEMP_MAX_ATTEMPTS`) | yes |
| `filesystem.temp_close`, `temp_remove`, `temp_close_and_remove` | `... err[io_error.Error]` (`temp_close_and_remove` runs both, close first, the removal's code in `cleanup_code`) | yes |
| `filesystem.reader`, `writer`, `temp_path`, `meta_*`, `identity_equal` | unchanged | yes |
| `filesystem.removal.Error` | `pub rec Error { code: i64; containment: bool; cleanup_code: i64; }` | yes |
| `filesystem.removal.tree`, `private_tree` | `fun(dirfd: i32, name: str, removed: *usize, max_depth: usize) err[Error]`; `with_cleanup` `fun(result: err[Error], code: i64) err[Error]` | yes |
| `filesystem.transaction.Error` | unchanged record (`kind`, `op`, `code`, `cleanup_code`) | yes |
| `filesystem.transaction` unit effects (`root_open`, `root_open_child`, `root_dnit`, `entry_rename`, `entry_rename_alias`, `entry_unlink`, `entry_rmdir_if_empty`, `lock`, `unlock`, `borrow_worker`, `release_worker`, `claim`, `release_claim`, `inventory_push`, `prepare*`, `validate`, `abort`, `descent_dnit`) | `... err[Error]` (owners initialized in place, as before) | yes |
| `filesystem.transaction` producers (`root_identity`, `entry_probe`, `root_remove_tree`, `entry_make_dir`, `transaction_staged_identity`, `transaction_staged_child_identity`, `commit`, `commit_replacing_owned`, `recover`, `descend`) | `... res[T, Error]` | yes |
| `filesystem.transaction.entry_identity` | `res[opt[Identity], Error]`; `entry_read_all` `res[opt[usize], Error]` | yes |
| `filesystem.transaction.inventory_dnit` | `fun(inv: *Inventory) err[allocator.Error]` | yes |
| `filesystem.transaction.prepare[W]` | `write_cb: fun(*W, *m_writer.Writer) err[WriteError]`; `validate[V]` `validator: fun(*V, *u8, usize) bool` | yes |
| `filesystem.transaction.BackupOutcome` | `failure: err[Error]; cleanup_failure: err[Error]` (other fields unchanged) | yes |
| `filesystem.transaction.commit_with_backup` | unchanged (`BackupOutcome` by value) | yes |
| `filesystem.transaction.ownership.initialize_claims` | `fun(held: *Lock) err[removal.Error]`; every other ownership operation native `i64` | yes |

Contract: a composite filesystem operation names the step that refused and
owns nothing on failure; a single native effect reports the native refusal
with its operation. A cleanup failure never replaces the primary refusal: it
rides in `io_error.Error.cleanup_code` (or `removal.Error.cleanup_code`) and
becomes the outcome only when nothing else failed. The transaction's lifetime
contracts (address-bound roots, locks, claims and workers; consumption of
every valid prepared transaction by commit or abort; recovery only under the
coordinator lock with no live claims) are unchanged; only the spelling of the
outcomes moved.

### Process and network (S3c)

| API | signature | frozen |
| --- | --- | --- |
| `process.env.EnvError` | `pub tag EnvError: u8 { native: i64; alloc: A.Error; changed; }` | yes |
| `process.env.get` | `fun(name: str, buf: *u8, cap: usize) res[opt[usize], EnvError]` (the full length excluding the terminator; `>= cap` is truncation; unset is `none`) | yes |
| `process.env.value` | `fun(a: *A.Allocator, name: str) res[opt[OwnedString], EnvError]` (one probe, one exact read; unset or longer at the second read is `changed`) | yes |
| `process.env.current_dir` | `fun(a: *A.Allocator) res[OwnedString, EnvError]` | yes |
| `process.env.compare_names` | `fun(left: str, right: str) res[i32, EnvError]` | yes |
| `process.env.environ` | unchanged | yes |
| `os.ProcessStatus` | `pub rec ProcessStatus { kind: u8; code: u32; signal: i32; core_dumped: bool; }` with `PROCESS_EXITED`, `PROCESS_SIGNALED`, `PROCESS_STOPPED`, `PROCESS_CONTINUED`; `code` is the full 32-bit Windows exit code | yes |
| `os.ProcessWaitError` | `pub rec ProcessWaitError { code: i64; native_code: u32; operation: u8; }` (`PROCESS_OP_WAIT`, `STATUS`, `CLOSE`, `SPAWN`, `READ`, `PIPE`, `TERMINATE`) | yes |
| `process.exec.ExitStatus` | `fwd ExitStatus: os.ProcessStatus`; `exited`, `code`, `signaled`, `signal` unchanged predicates and projections | yes |
| `process.exec.Failure` | `pub rec Failure { code: i64; native_code: u32; operation: u8; child: Child; }` | yes |
| `process.exec.OutputFailure` | `pub rec OutputFailure { read: ReadError; child: Child; wait: opt[os.ProcessWaitError]; }` | yes |
| `process.exec.Error` | `pub tag Error: u8 { native: Failure; output: OutputFailure; alloc: A.Error; env: env.EnvError; empty_name; unset; not_found; ungrouped; unsupported; query: io_error.Error; }` | yes |
| `process.exec.retained` | `fun(error: Error) Child` (the child an error still owns, pid zero for none; an error owning a child is waited for or terminated before it is dropped) | yes |
| `process.exec.run`, `run_shell`, `wait` | `... res[ExitStatus, Error]` | yes |
| `process.exec.output` | `fun(a: *A.Allocator, pathname: str, argv: **u8, envp: **u8) res[Output, Error]` (the vector is released before an error is reported) | yes |
| `process.exec.spawn*` | `... res[Child, Error]` | yes |
| `process.exec.try_wait` | `fun(child: Child) res[opt[ExitStatus], Error]` (still running is `none`) | yes |
| `process.exec.wait_any` | `fun() res[Reaped, Error]` | yes |
| `process.exec.wait_within` | `fun(child: Child, scope: *cancel.Scope) res[Supervised, Error]` | yes |
| `process.exec.terminate_child`, `terminate_group` | `fun(child: Child) err[Error]` | yes |
| `process.exec.resolve`, `resolve_in` | `... res[str, Error]` (extent is `str_len + 1`, released with `text.string.str_free`) | yes |
| `process.events.make`, `make_runtime`, `notify_service_stop`, `close` | `... err[io_error.Error]` (in place) | yes |
| `process.events.next` | `fun(source: *Source) res[opt[Event], io_error.Error]` | yes |
| `process.events.wait` | `fun(source: *Source, timeout_ms: i32) res[bool, io_error.Error]` | yes |
| `net.ip.ParseError` | `pub tag ParseError: u8 { syntax; empty; bracket; zone; port; }` | yes |
| `net.ip.ipv4_parse`, `ipv6_parse`, `addr_parse`, `endpoint_parse` | `... res[IPv4\|IPv6\|Addr\|Endpoint, ParseError]`; formatting and predicates unchanged | yes |
| `net.socket`, `net.tcp`, `net.udp`, `net.local`, `net.local.endpoint`, `net.async`, `net.async.local` | unit successes `err[io_error.Error]`; handle, endpoint, count and token results `res[T, io_error.Error]`; `submit_*` `res[io_runtime.Token, io_error.Error]`; `wait` `res[usize, io_error.Error]` | yes |
| `net.resolve.make*` | `... err[types.Error]` (in place) | yes |
| `net.resolve.submit`, `submit_runtime` | `... res[types.Token\|io_runtime.Token, types.Error]` | yes |
| `net.resolve.cancel` | `fun(resolver: *Resolver, token: types.Token) res[bool, StateError]` (true when it set the reason) | yes |
| `net.resolve.close`, `destroy`, `resolution_destroy` | `... err[types.Error]` (a refused release keeps the storage owned) | yes |
| `net.resolve.shared.destroy`, `allocate_endpoints`, `set_canonical`, `append_unique`, `deduplicate` | `... err[types.Error]` (an allocator refusal is `OUT_OF_MEMORY`; a refused release is `SYSTEM_FAILURE` with the backend status in `native_code`) | yes |
| `net.resolve.lines.open`, `close` | `fun(reader: *Reader, ...) err[io_error.Error]` | yes |
| `net.resolve.lines.next` | `fun(reader: *Reader, output: *u8, capacity: usize) res[opt[usize], io_error.Error]` (end of input is `none`; the full line length, `>= capacity` when truncated) | yes |
| `net.resolve.service.lookup` | `fun(service: str, socket_kind: types.SocketKind) res[opt[u16], types.Error]` | yes |
| `net.resolve.conf.load` | `fun(config: *Config) err[io_error.Error]`; `net.resolve.hosts.collect` `fun(lookup: *Lookup) res[usize, io_error.Error]` | yes |
| `net.resolve.lookup.Outcome` | `pub tag Outcome: u8 { found; no_name; temporary; failed; }`; `resolve_name` returns it | yes |
| `net.dns.lookup_hosts`, `query`, `resolve` | `fun(hostname: str, addr: *ip.IPv4) res[bool, types.Error]` (false is no such name, the error is a system failure) | yes |
| `net.resolve.wire`, the native resolver and socket backends | unchanged | yes |

Contract: an `exec.Error` that retains a child (`retained(error).pid > 0`)
transfers that child's ownership to the caller, who waits for it or terminates
it before dropping the error. `ExitStatus` is an observation, so `wait` only
returns exited or signaled observations and `try_wait` reports a still-running
child as `none`. Resolver storage refused on release stays owned by the
resolution, never leaked and never freed twice.

### Synchronization and clocks (S4a)

| API | signature | frozen |
| --- | --- | --- |
| `sync.thread.ThreadError` | `pub tag ThreadError: u8 { invalid; exhausted; unsupported; native: i64; }` | yes |
| `sync.thread.code` | `fun(e: ThreadError) i64` (`ERROR_INVALID`, `ERROR_NO_MEMORY`, `ERROR_UNSUPPORTED` or the native code) | yes |
| `sync.thread.spawn*`, `join`, `detach` | `... err[ThreadError]` (`Operation`) | yes |
| `sync.cancel.Reason` | `pub tag Reason: u8 { active; cancelled; timed_out; destroyed; invalid; }` | yes |
| `sync.cancel.StateError` | `pub tag StateError: u8 { invalid; destroyed; busy; }` | yes |
| `sync.cancel.Deadline` | `pub rec Deadline { at: time.Time; owner: *Scope; }` | yes |
| `sync.cancel.make_root`, `make_child`, `init_registration`, `destroy` | `... err[StateError]` (`Operation`) in place | yes |
| `sync.cancel.finish`, `unregister`, `cancel`, `timeout`, `expire` | `... res[bool, StateError]` (`Transition`, true when this call made the change) | yes |
| `sync.cancel.get_deadline` | `fun(scope: *Scope) res[opt[Deadline], StateError]` (`DeadlineQuery`) | yes |
| `sync.channel.Status[T]` | `pub tag Status[T]: u8 { invalid; sent; received: T; full; empty; closed; timed_out; cancelled; aborted; }` | yes |
| `sync.channel.StateError` | `pub tag StateError: u8 { invalid; destroyed; open; busy; }` | yes |
| `sync.channel.make[T]`, `destroy[T]` | `... err[StateError]` (`Operation`) in place | yes |
| `sync.channel.close[T]` | `fun(channel: *Channel[T]) res[bool, StateError]` (`Transition`) | yes |
| `sync.channel.try_receive[T]`, `receive[T]`, `receive_until[T]`, `receive_scoped[T]` | `fun(channel: *Channel[T], ...) Status[T]` (no output pointer) | yes |
| `sync.worker_pool.Status` | `pub tag Status: u8 { invalid; accepted; queue_full; pool_closed; timed_out; cancelled; spawn_failed: thread.ThreadError; draining; aborting; joined; join_failed: thread.ThreadError; joining; }` | yes |
| `sync.worker_pool.StateError` | `pub tag StateError: u8 { invalid; unjoined; busy; queue: channel.StateError; }` | yes |
| `sync.worker_pool.destroy` | `fun(pool: *Pool) err[StateError]` (`Operation`) | yes |
| `sync.condition.WaitStatus` | `pub tag WaitStatus: u8 { invalid; failed: i64; timed_out; notified; }` | yes |
| `sync.once.InitFun`, `InitError`, `run` | `pub def InitFun: fun(ptr) err[i64];` `pub tag InitError: u8 { invalid; failed: i64; }` `fun(o: *Once, ctx: ptr, init: InitFun) res[bool, InitError]` (`Outcome`) | yes |
| `sync.semaphore.StateError`, `init`, `release` | `pub tag StateError: u8 { invalid; overflow; }` `... err[StateError]` (`Operation`) | yes |
| `chrono.time.Clock`, `now`, `monotonic` | `pub def Clock: res[Time, io_error.Error];` `fun() Clock` | yes |
| `chrono.time.Elapsed`, `since`, `until` | `pub def Elapsed: res[Duration, io_error.Error];` `fun(t: Time) Elapsed` | yes |
| `crypto.rand.fill` | `fun(buf: *u8, len: usize) err[io_error.Error]` | yes |
| `EnvError` | owed by the lane that migrates `process.env` (the S3 table); S4a did not touch `process.env` | owed |

Every state-bound object (scope, registration, channel, pool, semaphore) is
initialized in place into caller-owned storage and never returned by value;
the operation's outcome is the only return. A refused transition leaves the
object exactly as it was, and the change/no-change boolean of a transition is
carried in `res[bool, E]` with the invalid-state refusals kept apart in `E`.

### Terminal and logging (S4b)

| API | signature | frozen |
| --- | --- | --- |
| `terminal.error.TermError` | `pub tag TermError: u8 { native: io_error.Error; }` (re-exported by `std.terminal`) | yes |
| `terminal.error.Operation`, `Poll` | `pub def Operation: err[TermError];` `pub def Poll: res[opt[key.Key], TermError];` | yes |
| `terminal.error.control_failure`, `read_failure`, `code` | `fun(code: i64) TermError` (`OP_OPTION`, `OP_READ`); `fun(e: TermError) i64` | yes |
| `terminal.enable_raw`, `disable_raw`, `flush_input` (every backend) | `fun() Operation` (a refused enable leaves raw mode inactive, a refused disable leaves it active) | yes |
| `terminal.poll_key`, `poll_key_decoded` (every backend) | `fun() Poll` (`ok{none}` when nothing is waiting) | yes |
| `terminal.is_raw`, `terminal.key` | unchanged | yes |
| `log.record.EncodeError` | `pub tag EncodeError: u8 { invalid; buffer: usize; limit; }` | yes |
| `log.record.EncodeStatus`, `Encoded` | `pub tag EncodeStatus: u8 { encoded; truncated; rejected; failed: EncodeError; }` `pub rec Encoded { status: EncodeStatus; len: usize; required: usize; }` | yes |
| `log.record.ClockError`, `NowFun`, `Sample`, `clock_now` | `pub tag ClockError: u8 { invalid; read: io_error.Error; }` `pub def NowFun: fun(ptr) time.Clock;` `pub def Sample: res[Time, ClockError];` `fun(c: *Clock) Sample` | yes |
| `log.sink.SinkError` | `pub tag SinkError: u8 { invalid; contract; malformed; clock: record.ClockError; encode: record.EncodeError; too_large: usize; write: WriteError; queue_full; queue_closed; open; unjoined; busy; queue: channel.StateError; thread: thread.ThreadError; }` | yes |
| `log.sink.WriteStatus`, `WriteReport` | `pub tag WriteStatus: u8 { persisted; partial: SinkError; failed: SinkError; rejected: SinkError; dropped; enqueued; suppressed; }` `pub rec WriteReport { status: WriteStatus; offered: usize; persisted: usize; truncated: bool; }` | yes |
| `log.sink.report`, `persisted`, `partial`, `failed`, `rejected`, `dropped`, `enqueued`, `suppressed`, `cause`, `report_write` | `report(status, offered, persisted, truncated)`; `partial`/`failed(offered, persisted, e)`; `rejected(offered, e)`; `cause(r) opt[SinkError]`; `report_write(len, res[usize, WriteError]) WriteReport` | yes |
| `log.sink.Created`, `Operation`, `Aborted` | `pub def Created: res[Sink, SinkError];` `pub def Operation: err[SinkError];` `pub def Aborted: res[usize, SinkError];` | yes |
| `log.sink.make`, `custom`, `from_writer`, `console`, `file`, `pipe`, `queued`, `queued_with_config` | `... Created` (`Direct` and `Queued` initialized in place; a refused `queued*` leaves `Queued` uninitialized with its channel released) | yes |
| `log.sink.direct_contract`, `queued_contract` | `... res[Contract, SinkError]` | yes |
| `log.sink.queued_close_drain`, `queued_join`, `queued_destroy` | `fun(queued: *Queued) Operation` | yes |
| `log.sink.queued_close_abort` | `fun(queued: *Queued, rejected: *QueuedRecord, capacity: usize) Aborted` | yes |
| `log.sink.publish`, `PublishFun`, `queued_stats`, `queued_thread_error`, `contract_valid`, `pipe_target_atomic_limit` | unchanged shapes over the new `WriteReport` | yes |
| `log.Made`, `log.logger` | `pub def Made: res[Logger, sink.SinkError];` `fun(output: *sink.Sink, clock: record.Clock, min_level: record.Level) Made` | yes |
| `log.emit`, `write`, `write_at`, `*_report`, `set_writer`, `set_level` | unchanged shapes over the new `WriteReport` (`write` fails with `SinkError.clock` when the clock refuses) | yes |

An adapter reports its own failure as a `WriteError` (`writer.native_failure`
for a native cause, `stalled{prefix}` for a short accept); the sink validates
that the cause and the report agree about the persisted prefix. Neither
domain allocates, so neither tag nests `allocator.Error`.

## Domain inventory

Lanes are the roadmap's: S2 value/text/codec, S3 I/O, filesystem, process,
network, S4 crypto/random, sync, clocks, terminal, runtime/OS, S5 to S8 the
Darwin, ancillary-rights, welded-secret-I/O and gzip programs. "S0 rule" names
the census rule that fixes the per-function target. "translation shim" marks a
call site where this phase converted a foundation refusal into the module's
legacy string (`"out of memory"`); the owning lane removes every one when it
migrates the module's own return types.

### Allocator (S1, done)

`allocator`, `allocator.arena`, `allocator.bump`, `allocator.fixed`,
`allocator.page`, `allocator.testing`: frozen above. Tests exercise both cases,
empty success, overflow before the backend, invalid use (nil allocator, bad
alignment), transfer by reallocate, replacement of an owning map value, a
failed release carrying the backend status, and cleanup (`leaked` after the
last release).

### Collections (S1, done)

`collections.vector`, `map`, `set`, `deque`, `heap`, `bitset`, `slice`,
`sort`: frozen above. Partial initialization is covered by the map growth test
(each of the three acquisitions refused in turn, nothing leaked, map unchanged)
and the bitset refusal test.

### Types (S1, done)

`types.string`, `view`, `path`, `semver`, `char`, `bool`, `size`,
`result`, `option`, `error` (the canonical tags, one module each), plus
`text.string` (owned `str` helpers) and `memory`: frozen above. The legacy
`types.result` and `types.option` (`Result`, `Option`) are removed (C5c)
and the module names are reused for the tags; the last consumers
were the manual darwin probes under `test/vm-darwin` and `test/socket-darwin`,
which now spell `res` and `err` against the current allocator and `net.local`
signatures.

### Text and encoding (S2, done)

| module | outcome-bearing APIs | representation | S0 rule |
| --- | --- | --- | --- |
| `text.parse` | `parse_u64`, `parse_u64_exact`, `parse_i64`, `parse_i64_exact`, `parse_f64`, `parse_f64_len`, `parse_f64_exact` | done (S2): `res[T, ParseError]` with `empty`, `syntax`, `overflow` and `base` distinct; no allocation | result-payload |
| `text.utf8` | `validate`, `is_continuation`, decoders | unchanged predicates and values | value-or-effect |
| `format` | `write_*`, `write_value` | done (S2): `res[usize, WriteError]` carrying committed bytes and the writer cause (shared with `io.writer`, S3 owns the writer error type) | result-payload |
| `format` | `vformat`, `format` | done (S2): `res[usize, FormatError]` (correction above: the format string's own failures are distinct from the sink's, which nests as `write`) | result-payload |
| `format.sprint` | | done (S2): `res[str, FormatError]` with `alloc: allocator.Error`; the shim at the `A.allocate` site is gone | result-payload |
| `print` | `print`, `println`, `eprint*`, `u64`, `eu64` | done (S2): `res[usize, WriteError]` (checked printing stays checked) | result-payload |
| `print` | `printf` family | done (S2): `res[usize, FormatError]` (correction above) | result-payload |
| `input` | `read_line`, `read_line_from` | done (S2): `res[usize, InputError]` with `read: ReadError` (EOF distinct inside it) and `too_long` (correction above); `ERR_EOF` and `read_error_text` are gone | result-payload |
| `encoding.binary` | `reserve`, `write_*`, `patch_*`, `align`, builder and reservation operations | done (S2): `res[usize, EncodeError]` with `alloc: allocator.Error` and `invalid` distinct; the shim at the `A.reallocate` site is gone | result-payload |
| `encoding.binary` | `read_*`, `skip`, `align_read`, `read_subview`, checkpoints and rollbacks | done (S2): `res[T, DecodeError]` with `short` distinct from the malformed cases | result-payload |
| `encoding.binary.encoder_dnit` | | done (S2): `err[allocator.Error]` | allocator-release |
| `encoding.base64`, `encoding.hex` | | unchanged (values and lengths) | value-or-effect |
| `data.json` | `parse`, `value_string_decode`, children/keys growth | done (S2): `res[Value, JsonError]` with `alloc: allocator.Error`, `syntax` with position and `depth` distinct; `value_*` predicates and numbers unchanged; a partial parse releases what it acquired; the two growth shims are gone; `dnit` `err[allocator.Error]` | result-payload |
| `data.json` | `value_get`, `value_key`, `value_find` | done (S2): `opt[*Value]`, `opt[str]`, `opt[*Value]` (census rows, correction above) | optional-value |
| `data.json` streaming writer helpers | | done (S2): `err[WriteError]` with the emitted prefix and writer cause | streaming-output |
| `data.toml` | `parse`, key and array growth, string decoding | done (S2): `res[Table, TomlError]` with `alloc: allocator.Error` and positioned `syntax`, `overflow`, `depth` and `conflict` distinct; the eight growth and decode shims are gone; `get_int`, `get_float`, `get_bool` `opt[T]` as absence-or-type-mismatch; `dnit` `err[allocator.Error]` | result-payload, optional-value, allocator-release |
| `data.toml` | `get`, `get_str`, `get_table`, `get_array`, `array_get`, `table_key`, `table_value` | done (S2): `opt[*Value]`, `opt[str]`, `opt[*Table]`, `opt[*Array]`, `opt[*Value]`, `opt[str]`, `opt[*Value]` (census rows, correction above) | optional-value |
| `derive` | `eq[T]` unchanged; `fmt[T]` | done (S2): `res[usize, WriteError]` | result-payload |

### Compression (S2 types, S8 lifecycle, done)

| module | outcome-bearing APIs | representation | S0 rule |
| --- | --- | --- | --- |
| `compress.inflate`, `zlib`, `gzip` | `init` | done (S2): `res[Inflater\|Decompressor, InflateError]` with `alloc` the only case raised (the window is the only acquisition; the shim at the window allocation is gone) | result-payload |
| | `dnit` | done (S2): `err[allocator.Error]` | allocator-release |
| | `decompress`, `finish`, `decompress_into`, `decompress_alloc` | done (S2, accepted S8): `res[Progress, InflateError]` where a failure after progress carries the committed input and output counts; `finish` is `err[InflateError]` on inflate and zlib (correction above); concatenated members, explicit EOF, sticky failure (`opt[InflateError]`, re-reported `settled`), truncation and CRC verdicts are preserved on the frozen forms with the acceptance below; the `V.ensure` growth shims are gone | result-payload |
| | `is_done` | unchanged predicate | predicate-or-transition |

S8 is the acceptance pass for std #418 (complete gzip-stream lifecycle) on
the forms S2 froze. No signature changed. Each bullet of the issue is
demonstrated by a named test in `src/compress/gzip.mach`, run under the v5
compiler; the fixtures are the ones already in the tree (Python `gzip` at
levels 6 and 9, the `gzip` CLI with a stored filename, the procedural 12000
byte member, the 276 byte streaming member, the empty member, the FHCRC
member and the six negative members), and no new compressed stream was
generated.

| #418 bullet | test | what it pins |
| --- | --- | --- |
| concatenated members, every split point | `gzip: all member split points preserve output and independent framing` | four members (level 6, empty, CLI, FHCRC; 242 bytes to 152) at every two-chunk split with 1, 17 and 4096 byte output, then the whole stream through `decompress_into` |
| explicit EOF | `gzip: EOF completion failure reset and destruction have explicit states` | a verified member boundary is `NEED_INPUT` until `finish`; `finish` is `DONE` and idempotent with zero counts; `decompress` after it is `finished`; `finish` on an empty stream is `truncated`; the split sweep additionally refuses `DONE` before EOF and `NEED_INPUT` after it (`t_split` exits 4 and 5) |
| draining after EOF | `gzip: finishing drains buffered matches through output backpressure` | one byte of output per call: `finish` returns `OUTPUT_FULL` with zero consumed at least twice before `DONE`, and every cut of the input drains what was buffered before the `truncated` verdict |
| sticky failure re-reported `settled` on every later call | `gzip: a stored failure is re-reported settled by every later call` | after a `truncated` finish and after a `malformed` (checksum) second member, two rounds of `decompress` with fresh valid input and `finish` each re-report the same case and defect with `consumed` and `written` zero; `reset` clears it and the decoder decodes again |
| committed input and output counts on failure after progress | `gzip: a failure after progress carries the committed counts across members` | whole-call `decompress_into` reports `malformed{checksum, 125, 85}` over both members; the streaming call that fails reports only its own `{54, 34}`; the re-report is `{0, 0}` |
| truncation and CRC verdicts distinct | `gzip: later corruption truncation and trailing junk never return prefix success` (with `gzip: corrupt crc32 trailer is rejected`, `gzip: member cut before its trailer is rejected`) | a corrupt second-member crc32 is `malformed.checksum`, a corrupt length `malformed.length`, bad magic, reserved flag and FHCRC each their own defect; every cut of the second member (72 to 126 bytes), a one-byte junk tail and an empty input are `truncated` with every byte consumed |
| partial-output cleanup after a failed `decompress_alloc` | `gzip: a malformed later member releases allocated prefix output`, `gzip: a truncated later member releases allocated prefix output`, `gzip: allocation refusal frees the window and cumulative output` | the caller owns nothing: the tracking allocator has zero live blocks and zero double frees after a malformed second member, a truncated second member (verdict `truncated{827, >= 12000}`) and a refusal at every acquisition ordinal (the window, then each vector growth up to 24000 bytes) |
| first-member regression control | `gzip: all member split points preserve output and independent framing` (mutation, not a test) | restoring member-boundary completion in `pump` (`G_BETWEEN` sets `G_DONE` without consulting `eof` or remaining input) fails this test at exit 1 and eight others (later corruption, EOF states, drain, refusal, prefix cleanup, committed counts, sticky re-report, truncated cleanup); 16 of 25 pass, so a runtime failure and not a compiler refusal is the evidence |
| `init` and `dnit` under a refusing allocator | `gzip: init and dnit under a refusing allocator` | the window is the only acquisition: `init`, `decompress_into` and `decompress_alloc` report `alloc.exhausted` with zero live blocks when it is refused; a refused release is `release{-16}` from the backend, the decoder keeps its window and still decodes a stream, an accepted release and a second one are ok, and a released decoder is `closed` from `decompress` and `finish` |

Mutation control for the sticky re-report: dropping the
`if (sel z.failure.some)` re-report from `decompress` and `finish` fails
`gzip: a stored failure is re-reported settled by every later call` at exit
5 (a `decompress` after a `truncated` finish answers `finished` instead of
the settled `truncated{0, 0}`) and `gzip: EOF completion failure reset and
destruction have explicit states` at exit 8; the other 23 pass. The
`malformed` half of the sticky test is not discriminating on its own,
because the decoder's state does not advance past a failed trailer check and
would re-derive the same defect, which is why the truncated case is the one
the control rests on.

### Crypto and random (S4a, done)

| module | representation |
| --- | --- |
| `crypto.hash.*` (sha256, sha512, sha3, keccak, shake, crc32, adler32, fnv1a) | unchanged (S4a, not touched): values, states and digests |
| `crypto.ct` | unchanged (S4a, not touched): constant-time predicates and values; `begin` stays a bool meaning a hardware mode was engaged |
| `crypto.rand.fill` | done (S4a): `err[io_error.Error]` in place of the negative errno (`OP_READ`, the native code kept); the bytes written before the refusal stay in the buffer |
| `rand` | unchanged (S4a, not touched) values |

### Filesystem and I/O (S3)

| module | outcome-bearing APIs | representation | S0 rule |
| --- | --- | --- | --- |
| `io.error` | `Error { kind; code; operation }` | unchanged record (done, S3a) | retained |
| `io.reader` | `read` | done (S3a): `res[usize, ReadError]` with EOF, would-block and native failure distinct | result-payload |
| | `read_exact` | done (S3a): `err[ReadError]` reporting the delivered count | optional-error |
| | `read_all`, `read_str` | done (S3a): `res[Vector[u8]\|OwnedString, ReadError]` with `alloc: allocator.Error`; the two `vector.reserve` shims are gone | result-payload |
| `io.writer` | `write` | done (S3a): `res[usize, WriteError]`; `write_all`, `write_str` `err[WriteError]` carrying the persisted prefix | result-payload, optional-error |
| `io.handle`, `io.lifecycle` | predicates unchanged; `make`, `attach`, `settle`, `settle_closed_child` | done (S3a): `err[StateError]` or `res[bool, StateError]` per the state-transition rule, address-bound attachments initialized in place | state-operation |
| `io.file` | `root_open`, `open_confined`, `map`, `transfer`, `watch_*`, `read_at`, `write_at` | done (S3a): `res[T, io_error.Error]` and `err[io_error.Error]` for unit successes; `root_open` in place (correction above); `watch_close` `err[io_error.Error]` | result-payload |
| `io.file.adapter`, `io.runtime` | every `Result[bool, io_error.Error]` | done (S3a): `err[io_error.Error]`; token-returning submits `res[Token, io_error.Error]`; `close`, `destroy` keep retained-descriptor and queued-completion facts in the error (`EINVAL` versus `EBUSY`) | result-payload |
| `io.file.posix`, `io.file.windows` | native `i64` | unchanged native boundary (done, S3a) | native-boundary |
| `io.file.adapter` secret lane | `attach_secret_scratch`, `submit_secret_read`, `submit_secret_write` | done (S7): `err[io_error.Error]` and `res[Token, io_error.Error]` on the frozen public shapes, `*^u8` plus length; the borrow table and positioned transfers in `system.os.secret` are native `i64` | result-payload, native-boundary |
| `filesystem` | `open`, `create`, `read`, `write`, `seek`, `identity_of`, `identity_link`, `stat_of` | done (S3b): `res[T, io_error.Error]` (`stat_of_error` removed, correction above) | result-payload |
| | `close`, `sync` | done (S3b): `err[io_error.Error]` | optional-error |
| | `read_bytes`, `read_string`, `read_dir`, `temp_create` | done (S3b): `res[T, FsError]` with `alloc: allocator.Error` distinct; `stat_of`, `metadata`, `metadata_link` `res[Metadata, io_error.Error]` (correction above); the 16 translation shims are gone | result-payload |
| | `write_bytes`, `replace_bytes_atomic`, `create_dir_all`, `remove_all` | done (S3b): `err[FsError]`; a failure after publication is `published` (the directory flush after the rename is the separate effect) | optional-error |
| | `create_dir`, `remove_file`, `remove_dir`, `rename`, `symlink`, `temp_close`, `temp_remove`, `temp_close_and_remove` | done (S3b): `err[io_error.Error]` (correction above) | optional-error |
| | `exists`, `is_file`, `is_dir`, `is_symlink` | done (S3b): `res[bool, io_error.Error]`: a path that names nothing (`ENOENT`, `ENOTDIR`) is a successful false, a native failure is the error | filesystem-query |
| `filesystem.removal` | `tree`, `private_tree` | done (S3b): `err[Error]`; `with_cleanup` folds a cleanup failure beside the primary | optional-error |
| `filesystem.transaction` | every `O.Option[Error]` | done (S3b): `err[Error]`; `root_identity`, `entry_probe`, `commit`, `commit_replacing_owned`, `recover`, `root_remove_tree`, `descend`, `entry_make_dir`, the staged identities `res[T, Error]`; `entry_identity`, `entry_read_all` `res[opt[T], Error]`; `inventory_dnit` `err[allocator.Error]`; the writer callback `err[WriteError]` and the validator `bool` (corrections above); Roots, Locks, Claims, Workers keep their stronger lifetime contracts; the two translation shims are gone | result-payload, optional-error |
| `filesystem.transaction.ownership` | native `i64` | done (S3b): unchanged except `initialize_claims` `err[removal.Error]` (correction above) | native-boundary |

### Process and network (S3)

| module | outcome-bearing APIs | representation | S0 rule |
| --- | --- | --- | --- |
| `process.env` | `get` | done (S3c): `res[opt[usize], EnvError]`, missing is `none`, the length excludes the terminator | environment-buffer |
| | `value` | done (S3c): `res[opt[OwnedString], EnvError]` with the read-again race bounded and reported (`changed`) and the owned extent preserved; the `A.allocate` and `str_copy` shims are gone | environment-owned |
| | `current_dir` | done (S3c): `res[OwnedString, EnvError]` with native, allocation and `changed` distinct (correction above) | environment-owned |
| | `compare_names` | done (S3c): `res[i32, EnvError]` keeping native Unicode comparison failure | environment-order |
| `process.exec` | `run`, `run_shell`, `output`, `spawn*`, `wait`, `wait_any`, `wait_within`, `resolve`, `resolve_in` | done (S3c): `res[T, Error]` with `feat/618`'s `9dd151d` landed on the frozen signatures (unreaped child, native code, operation, the drain's `ReadError` beside the secondary wait failure); `try_wait` `res[opt[ExitStatus], Error]`; `terminate_child`, `terminate_group` `err[Error]`; `ExitStatus` keeps the full 32-bit Windows code and POSIX exit/signal/stop/continue distinctions; the `str_copy`, `str_join`, `str_copy_slice`, `path.join` and `read_error_text` shims are gone | result-payload, process-poll |
| `process.events` | `next` | done (S3c): `res[opt[Event], io_error.Error]`; `wait` `res[bool, io_error.Error]`; `make`, `make_runtime`, `notify_service_stop`, `close` `err[io_error.Error]` | event-poll, event-ready |
| `net.ip` | `ipv4_parse`, `ipv6_parse`, `addr_parse`, `endpoint_parse` | done (S3c): `res[T, ParseError]`; predicates unchanged | result-payload |
| `net.socket`, `net.tcp`, `net.udp`, `net.local`, `net.local.endpoint`, `net.async`, `net.async.local` | every `Result[bool, io_error.Error]` | done (S3c): `err[io_error.Error]`; value results `res[T, io_error.Error]`; completion lifetimes and retained descriptors survive in the error; the `runtime_ok_*` predicates and re-wrapped runtime results are gone | result-payload |
| `net.async.linux`, `darwin`, `windows`, `net.async.local.unix`, `net.async.local.windows`, `net.local.unix`, `net.local.windows` | native `i64` | unchanged native boundary (done, S3c) | native-boundary |
| `net.local.stream_read`, `net.async.local` reads, `net.local.unix.read`, `os.linux.local_stream_recv`, `os.linux.sock_recv_close_rights` | bytes only under unwanted `SCM_RIGHTS` | done (S6): the platform mechanisms under "Local byte reception under unwanted rights" below; no signature changed, Linux closes every attached right, Darwin refuses before installing any (S3b landing of `a230488`), Windows has none; the generic `net.async.linux` backend refuses non-internet handles before registration like Darwin's | native-boundary |
| `os.io_queue_wake` on a closed queue | `EBADF` on Linux, Darwin and Windows | done (S6): nil is `EINVAL` (`66e7e3d7`), closed is `EBADF` decided by the queue's own state on Linux and Windows rather than by what the native call happens to report (Windows reported `EINVAL` through `ERROR_INVALID_HANDLE`); repeated close stays `0` | native-boundary |
| `net.resolve` | `make*` | done (S3c): `err[types.Error]`; `submit`, `submit_runtime` `res[Token, types.Error]`; `cancel` `res[bool, StateError]` (whether it changed the reason); `close`, `destroy`, `resolution_destroy` `err[types.Error]` keeping live resolution storage on failure | resolver-operation |
| `net.resolve.shared` | `destroy`, `allocate_endpoints`, `set_canonical`, `append_unique`, `deduplicate` | done (S3c): `err[types.Error]` with the allocator's refusal carried as `OUT_OF_MEMORY` (correction above); `error` still constructs an error value; `valid`, `within_limits`, `canonical_fits` unchanged predicates | resolver-operation |
| `net.resolve.lines` | `open` `err[io_error.Error]`; `next` `res[opt[usize], io_error.Error]` (EOF is `none`, the full line length on success); `close` surfaces cleanup failure | done (S3c) as tabled; a zero capacity is `EINVAL` (correction above) | resolver-lines |
| `net.resolve.service.lookup` | `res[opt[u16], types.Error]`, output pointer removed; `numeric`, `scan_line` unchanged | done (S3c) as tabled | service-lookup |
| `net.dns` | `lookup_hosts`, `query`, `resolve` | done (S3c): `res[bool, types.Error]` with the existing output pointer | resolver-query |
| `net.resolve.conf`, `hosts`, `linux`, `darwin`, `windows`, `wire`, `lookup`, `order` | | done (S3c): `Outcome` is a tag, wire parsing stays a predicate with `Parsed` status, `conf.load` and `hosts.collect` surface open, read and close failure (corrections above) | closed-value, retained |

### Synchronization (S4a, done)

| module | outcome-bearing APIs | representation | S0 rule |
| --- | --- | --- | --- |
| `sync.atomic` | `load`, `store`, `cas`, `fetch_add`, `fetch_sub`, `exchange`, `fence`, `spin_hint` | done (S4a): unchanged values; the eight `#[inline]` annotations landed (`ad7add3` cherry-picked); elimination proven below | atomic-inline |
| `sync.mutex` | `try_lock`, `is_locked` | done (S4a): unchanged predicates | predicate-or-transition |
| `sync.channel` | `Status[T]` | done (S4a): a closed tag generic over the element; `send*`/`receive*`/`close_abort` return it with the element on `received` and the output pointer removed; `make`, `destroy` `err[StateError]` in place; `close` `res[bool, StateError]` (true closed it now) | closed-value, state-transition |
| `sync.worker_pool` | `Status` | done (S4a): a closed tag; `make*`, `submit*`, `close_*`, `join`, `shutdown_*`, `state` return it, `spawn_failed` and `join_failed` carry the `ThreadError`; `destroy` `err[StateError]` nesting the queue's refusal; `last_thread_error` keeps the `i64` code (0 when none) | closed-value |
| `sync.cancel` | `Reason` | done (S4a): a closed tag; `make_root`, `make_child`, `init_registration`, `destroy` `err[StateError]` in place (scopes and registrations are address-bound); `finish`, `unregister`, `cancel`, `timeout`, `expire` `res[bool, StateError]` (the real changed boolean, `destroyed` kept apart); `get_deadline` `res[opt[Deadline], StateError]` with the output pointers removed | deadline-query, state-transition |
| `sync.condition` | `WaitStatus` | done (S4a): a closed tag, `failed` carries the native code | closed-value |
| `sync.once` | `run` | done (S4a): `res[bool, InitError]` (true ran the initializer, false already complete) retaining the initializer's failure code; `InitFun` returns `err[i64]` | state-transition |
| `sync.semaphore` | `init`, `release` | done (S4a): `err[StateError]` (`invalid`, `overflow`); `try_wait` unchanged predicate; counts unchanged | state-operation |
| `sync.thread` | `spawn*`, `join`, `detach` | done (S4a): `err[ThreadError]` decoding native errors without narrowing (`native: i64` keeps the code, `code()` round-trips it); `spawn`, `spawn_with` and `join` are checked, `join_result` is removed; `Thread.tid` still carries the failure code so a moved handle stays diagnosable; `diagnostic_id`, `is_done` unchanged | thread-operation |

### Clocks (S4a, done)

| module | representation |
| --- | --- |
| `chrono.time.now`, `monotonic` | done (S4a): `time.Clock` = `res[Time, io_error.Error]`; `since`, `until` `time.Elapsed` = `res[Duration, io_error.Error]`; a failed clock is never zero time. Consumers with an error channel propagate the clock's `io_error.Error`; a deadline pre-check with no channel skips the check on failure and leaves the deadline to the native timed wait |
| `chrono.time` comparisons and components, `chrono.duration`, `chrono.date`, `chrono.format` | done (S4a): unchanged values and predicates |

### Terminal (S4b, done)

| module | representation |
| --- | --- |
| `terminal`, `terminal.linux`, `terminal.darwin`, `terminal.windows` | done (S4b): `enable_raw`, `disable_raw`, `flush_input` `err[TermError]`; `poll_key`, `poll_key_decoded` `res[opt[Key], TermError]` (no key is absence, native read failure is the error); `is_raw` unchanged; `TermError` declared in `std.terminal.error` (correction above) and every backend compiled cross-target |
| `terminal.key` | done (S4b, not touched): unchanged predicates and `Key` |

### Logging (S4b, done)

| module | representation |
| --- | --- |
| `log`, `log.sink` | done (S4b): `WriteReport` retained with offered, persisted, truncation and a closed `WriteStatus` whose failing cases carry the `SinkError` (correction above); convenience functions return it; `logger`, `make`, `custom`, `from_writer`, `console`, `file`, `pipe`, `queued*` `res[Sink\|Logger, SinkError]` with `Direct` and `Queued` initialized in place (address-bound); `queued_close_drain`, `queued_join`, `queued_destroy` `err[SinkError]` preserving undelivered records and the thread failure, `queued_close_abort` `res[usize, SinkError]` (correction above); the `ERR_*` strings are gone |
| `log.record` | done (S4b): unchanged values; `EncodeStatus` is a closed tag with `EncodeError` on its `failed` case; `NowFun` reports the clock's refusal and `clock_now` answers `Sample` (correction above) |

### Runtime and OS (S4a portable done, S5 Darwin done)

| module | representation |
| --- | --- |
| `system.os`, `system.os.linux.*`, `system.os.darwin.*`, `system.os.windows.*`, `system.os.shared`, `system.os.secret`, `system.os.darwin.libsystem` | done (S4a, not touched): unchanged native boundary: foreign ABI widths, native constants, negative errno and raw calling conventions; the portable producers above decode them. `allocate`, `deallocate`, `reallocate`, `secret_allocate`, `secret_deallocate` keep nil and `i64`. done (S5): every darwin primitive is a libSystem call; no signature changed (the inventory below) |
| `system.file_identity` | done (S4a, not touched): unchanged predicates and values |
| `system.panic` | done (S4a, not touched): unchanged. done (S5): the darwin arm is `write(2)` + `_exit(2)` through locally declared libSystem imports, arch-free like the windows arm |
| `runtime`, `runtime.linux.*`, `runtime.darwin.*`, `runtime.windows.*` | done (S4a, not touched): unchanged native entry and relocation boundary. done (S5): both darwin entry points exit through `_rt_exit` -> `os.terminate` -> `_exit(2)`; the entry contracts (LC_MAIN on arm64, LC_UNIXTHREAD on x86_64) are unchanged |
| `system.os.tests` | done (S4a): in-tree census tests; no call site needed migration |

#### S5 Darwin remaining-call inventory (std #415)

Taken at std `73de413cd` (S1 to S4a and S8 merged), against every darwin arm
in `src/system/os/darwin*`, `src/process`, `src/runtime`, `src/net`,
`src/filesystem`, `src/terminal` and the secret OS boundary. A "raw site" is
an `svc 0x80` / `syscall` instruction or a `SYS_*` trap number reaching one.
The census method is the one the backends leg now runs: the emitted darwin
assembly of every std module (139 files per architecture) and the
disassembled cross-built Mach-O contain no `svc` or `syscall` instruction on
either architecture after S5; the pre-S5 image carried twelve.

Common notes that apply to every row below. **errno**: libSystem reports
failure through each function's documented sentinel (`-1`, `nil`) and leaves
the number in the thread-local cell `__error()` reaches; the darwin layer
reads it only after the sentinel fired (`ls.fail_errno`) and keeps its
outward "negative errno" contract, so nothing above `std.system.os.darwin`
changed. The pthread family returns its error directly and is negated
without `fail_errno`. **bootstrap**: every image is dyld-loaded with
`/usr/lib/libSystem.B.dylib` as its only `LC_LOAD_DYLIB` (spelled by install
path so it is the same dependency dyld links implicitly), and dyld runs
libSystem's initializers before `_start` on both entry conventions, so
libSystem is callable from the first instruction of the runtime.
**minimum platform**: every symbol S5 binds has been in libSystem since
10.0; the highest floor anywhere in the darwin layer is 10.12
(`clock_gettime`, `getentropy`, bound by earlier components); arm64 images carry
`LC_BUILD_VERSION macos 11.0`, x86_64 images carry no version command. No
floor moved in S5.

| raw site at `73de413cd` | trap | supported interface (S5) | notes |
| --- | --- | --- | --- |
| `darwin.shared.syscall0..6` | the wrappers themselves | deleted after the last caller migrated (`terminate`, `abort`); the `darwin.mach` and per-arch `fwd` lines with them | no consumer outside the darwin layer ever called them |
| `darwin.shared.fork` (hand-rolled two-register asm) | `SYS_FORK` 2 | `fork(2)` | libSystem's `fork` runs the atfork handlers libSystem registers (malloc, libpthread's per-thread state behind `__error()`), so the child is a process its own libSystem knows about; the raw trap left a child whose libSystem still believed it was the parent. **threading**: only the forking thread exists in the child; everything the child calls before `execve` is on the async-signal-safe list, except `getrlimit`, a lock-free trap wrapper |
| `darwin.shared.vfork` (asm) | `SYS_VFORK` 66 | `vfork(2)` | kept for surface parity with `system.os.linux`; std has no caller. The wrapper promises the fork contract only; parent suspension is the platform's business |
| `darwin.shared.exec` | `SYS_EXECVE` 59 | `execve(2)` | returns the negative errno only on failure |
| `darwin.shared.wait` | `SYS_WAIT4` 7 | `wait4(2)` | `EINTR` retried up to `EINTR_MAX_RETRIES`; status decoding (`posix_status`, the 0x13 continued encoding) unchanged |
| `darwin.shared.terminate_child` | `SYS_WAITID` 173 + `SYS_KILL` 37 | `waitid(2)` (`P_PID`, `WEXITED\|WNOHANG\|WNOWAIT`) + `kill(2)` | the ownership probe before the signal is unchanged; `siginfo_t` (104 bytes) is passed as opaque storage |
| `darwin.shared.setpgid`, `getpgid` | 82, 151 | `setpgid(2)`, `getpgid(2)` | `pid_t` is `i32`; the layer's `i64` pids narrow at the boundary |
| `darwin.shared.terminate_group`, `discard_spawn_child` | `SYS_KILL` 37 | `kill(2)` (negated pgid targets the group) | `ESRCH` on a reaped or absent target preserved |
| `darwin.shared.close_inherited_fds` | `SYS_GETRLIMIT` 194 + `SYS_CLOSE` 6 | `getrlimit(2)` (`RLIMIT_NOFILE`, `rlimit{u64,u64}`) + `close(2)` | runs in the child; the `RLIM_INFINITY`/`>i32` fallback to 10240 unchanged |
| `spawn_redirected_in_impl` child side | `SYS_SETPGID`, `SYS_DUP2` x3, `SYS_CHDIR`, `SYS_EXIT` x5 | `setpgid(2)`, `dup2(2)`, `chdir(2)`, `_exit(2)` | exit 126 for a failed redirect, group or chdir, 127 for a failed exec, unchanged; `_exit` so a failed child never runs the parent's handlers |
| `darwin.shared.getpid` | `SYS_GETPID` 20 | `getpid(2)` | cannot fail |
| `darwin.shared.terminate` | `SYS_EXIT` 1 | `_exit(2)` | not `exit(3)`: std registers no atexit handlers and the trap ran none; ends every thread, as linux's `exit_group` does. The `hlt`/`brk` after it remains an unreachable guard |
| `darwin.shared.abort` | `SYS_GETPID` + `SYS_KILL` | `getpid(2)` + `kill(2)` (`SIGABRT`) then `terminate(255)` | a signal death under the default disposition, observed as 128+6 by a shell |
| `runtime.darwin.aarch64._start` | `svc 0x80` (`x16 = 1`) after `bl main` | `bl _rt_exit` -> `os.terminate` -> `_exit(2)` | `x0` is main's return and `_rt_exit`'s argument; LC_MAIN register convention unchanged |
| `runtime.darwin.x86_64._start` (both the LC_MAIN and LC_UNIXTHREAD arms) | `syscall` `0x2000001` after `call main` | `call _rt_exit` -> `os.terminate` -> `_exit(2)` | `rsp` is back at the 16-aligned call boundary after `main` returns; the entry-selection by `$mach.build.pie` unchanged |
| `system.panic` darwin arm (x86_64 and aarch64 asm) | `syscall` `0x2000004` + `0x2000001` / `svc 0x80` 4 + 1 | `write(2)` + `_exit(2)`, declared in the arm | still dependency-free; both are lock-free trap wrappers, so a panic under a held malloc lock or in a signal context still terminates |

Domains that were already on libSystem at `73de413cd`, with the import that
proves each (all appear as `U` symbols in the cross-built images; the
backends leg asserts the S5 and directory ones by exact spelling):

| domain | imports | landed |
| --- | --- | --- |
| filesystem and descriptors | `openat` (variadic), `read`, `write`, `pread`, `pwrite`, `close`, `fsync`, `lseek`, `fstat`/`fstatat`/`fstatfs` (`$INODE64` on x86_64 only), `flock`, `unlinkat`, `renameat`, `symlink`, `mkdirat`, `faccessat`, `fcntl` (variadic), `fchmod`, `fchmodat`, `umask`, `getcwd`, `pipe` | #462 |
| directory | `fdopendir`, `readdir` (`$INODE64` on x86_64), `closedir`, `fcntl(F_DUPFD_CLOEXEC)`; errno is cleared before `readdir` because EOF is a nil return that leaves errno alone (S5 pins that with a stale-errno test) | #415 directory component |
| threads and the address-keyed wait | `pthread_create/join/detach/self/setname_np/getname_np/threadid_np`, `pthread_attr_*`, `pthread_mutex_*`, `pthread_cond_*` (a bucketed table replaces the private `__ulock_*`) | #415 thread component |
| clocks and sleep | `clock_gettime`, `nanosleep` | #415 time component |
| signals | `signal` (`ignore_sigpipe`), `sigaction` and `raise` (`process.events`) | #468, events component |
| virtual memory | `mmap`, `munmap`, `mprotect`, `mlock`, `munlock`, `madvise`, `msync` | `42a28bad` |
| ordinary entropy | `getentropy` (256-byte chunks) | `64d20f95` |
| CPU discovery | `sysctlbyname("hw.activecpu")` | `f12675ac` |
| completion queues | `kqueue`, `kevent` | `cd2d74c0` |
| sockets, vectors, messages | `socket`, `bind`, `listen`, `accept`, `connect`, `sendto`, `recvfrom`, `shutdown`, `setsockopt`, `getsockopt`, `getsockname`, `getpeername`, `writev`, `sendmsg`, `recvmsg`; `net.local.unix` binds `chmod` and `getpeereid` | `8af976d0` |
| terminal | `tcgetattr`, `tcsetattr`, `tcflush` | `8ca8f115` |
| secret OS | `calloc`, `free`, `getentropy`; the typed owners reach `calloc`/`free` through `#[naked]` trampolines (`b _calloc`, `jmp _free`) that branch to the import stub and are not traps. `getentropy` refuses above 256 bytes with `EIO`, which S5 pins as the provider's native failure path | secret component |
| environment | `environ`/`getenv` read the envp block the entry captured; no call | runtime |

Verification of S5 on this host is cross-build only: `mach build` and the
test dispatcher for `darwin-x86_64` and `darwin-aarch64`, `test/backends/
verify.sh` (with the new Mach-O inspection) and `test/darwin/verify.sh
--build-only`. Execution evidence is CI's two macos jobs, which run the
native suite (`--include-deps`, 1290 -> 1309 tests on either darwin target;
the linux count is unchanged at 1266 because every S5 test is
target-gated), the existing process and terminate-child legs, and the new
`test/darwin` probe. The suite counts in the pins above are linux counts.

### Math and SIMD (S2, done)

| module | representation |
| --- | --- |
| `math`, `math.bits`, `math.float`, `math.quat`, `math.bignum` | unchanged values and predicates |
| `math.mat4.mat4_inverse` | done (S2): `opt[Mat4]` (a singular matrix is mathematical absence) |
| `simd.select`, `reduce`, `shuffle`, `saturate`, `gather` | unchanged values |

## Translation shims left by this phase

Every site where a foundation refusal is turned into a module's legacy
message. The owning lane removes them when it migrates the module's own return
types; none is a final form. Counted by `"out of memory"` strings added in this
phase (33 sites over 15 modules):

| module | sites | lane |
| --- | ---: | --- |
| `filesystem` | 0 (16 removed by S3b) | S3 |
| `data.toml` | 0 (8 removed by S2) | S2 |
| `data.json` | 0 (4 removed by S2) | S2 |
| `compress.inflate` | 0 (3 removed by S2) | S2 |
| `process.exec` | 2 (removed, S3c) | S3 |
| `process.env` | 2 (removed, S3c) | S3 |
| `format` | 0 (2 removed by S2) | S2 |
| `filesystem.transaction` | 0 (2 removed by S3b), plus `sprint_text` around `format.sprint` (7 call sites, added by S2, removed by S3c) | S3 |
| `encoding.binary` | 0 (1 removed by S2) | S2 |
| `compress.zlib`, `compress.gzip` | 0 (1 each removed by S2) | S2 |
| `net.resolve`, `net.resolve.shared` | 0 (typed `types.Error` and `bool` already; the `bool` carriers are `err`/`res` since S3c) | S3 |

The `system.os.*` hits of that string are the OS layer's own native
messages, not shims.

S3a removed `io.reader`'s two and, because the reader, writer, lifecycle and
runtime signatures changed under their consumers, left typed-outcome shims of
the same class: each consumer keeps its legacy carrier and spells the typed
outcome as its old message or status. The owning lane removes them with the
module's own return types:

| module | shim | lane |
| --- | --- | --- |
| `filesystem`, `filesystem.transaction` | removed by S3b (`FsError.read`/`write` carry the reader and writer tags whole; the transaction's writer callback returns `err[WriteError]`) | done |
| `process.exec` | `file_exists` around `filesystem.is_file` (a query the platform cannot answer reads as absent) (removed, S3c: the search continues past a refused query and reports it as `Error.query` when nothing is found) | S3c |
| `process.exec` | `read_error_text` around `read_all` in `output` (removed, S3c: `Error.output` carries the `ReadError`) | S3c |
| `process.events`, `net.async`, `net.async.local`, `net.resolve` | `runtime_ok_*` predicates and `res`/`canonical.err` bindings at every `io_runtime` call; `net.async.wait` and `process.events.begin_runtime_drain` re-wrap the runtime's `res` in their `Result` (removed, S3c: the runtime's outcome is returned as is) | S3c |
| `input` | `ERR_EOF`, `read_error_text` in `read_line_from` | removed (S2): `InputError` nests the `ReadError` |
| `format` | `ERR_SHORT_WRITE`, `write_error_text` | removed (S2): `WriteError` is the outcome; `capacity_exhausted` stays as the span sink's native `ENOSPC` report (correction above) |
| `derive`, `data.json` | writer callbacks return the typed outcome; no message shim | done (S2) |
| `filesystem.transaction` | `sprint_text` spelling `format.sprint`'s `FormatError` as `R.Result[str, str]` (`"out of memory"`) at seven call sites, left by S2 after S3b (removed, S3c: `sprint_name` returns `res[str, Error]` with the allocator refusal as `MEMORY` on the caller's `Op`, `abs_of` and the tests read `format.sprint`'s `res` directly) | S3c |
| `log.sink`, `log` | `ERR_SHORT_WRITE`, `report_write` folding a `WriteError` into a `WriteReport` (removed, S4b: `report_write` keeps the `WriteError` whole as `SinkError.write` on the report's `partial` or `failed` case, and the global `log_msg` writes stderr through `filesystem.writer` so both paths fold the same way) | S4b |
| `io.runtime`, `net.resolve`, `net.async`, `net.async.local`, `io.file.tests`, the native and fault fixtures | `transitioned`/`transition_changed`/`scope_changed` folding a refused `cancel.Transition` into the old false, `scope_ok` folding a refused `cancel.Operation` (S4a, call-site translation; the runtime and resolver already report their own `io_error`/`types.Error`, so the fold loses nothing a caller could read before) | stays |
| `net.resolve` | `reason_code`/`reason_of` mirroring `cancellation.Reason` as the futex-waited integer word (not a carrier shim: the word is the native wait's representation) | stays |
| `log.record` | `system_now` keeps the zero time for an unreadable clock | S4b |

## Prepared branches

- `origin/feat/618` (four commits): `dac63cd` directory cursors across native
  backends and `a230488` byte-socket and directory-root ownership are landed
  by S3b on the frozen signatures (the directory batch test seeks before its
  first scan because btrfs hides entries created after the descriptor was
  opened until a seek; `a230488`'s changelog line for process waits belongs
  to `9dd151d` and was not taken). `9dd151d` process status and wait
  ownership (typed `exec.Error`, full Windows exit codes) is landed by S3c
  the same way (`process.exec.Error`, `os.ProcessStatus`, the
  `test/process-status` CI leg; `R.Result[ExitStatus, Error]` became
  `res[ExitStatus, Error]`, `O.Option[ExitStatus]` became `opt[ExitStatus]`).
  `66d545c` is superseded: std 1.0.2 on `dev` already declares both profiles
  (and `{artifact.suffix}` landed with mach #3222).
- `origin/feat/mach-3110` (`ad7add3` on top of feat/618): the eight
  `sync.atomic` inline annotations. Landed by S4a (cherry-picked onto `dev`,
  the feat/618 CHANGELOG line dropped); see "Atomic inlining" below.

## Atomic inlining (mach #3110, std half of phase 2)

Proof under the v5 compiler `8464568d` on linux-x86_64 with a program that
calls each of the eight wrappers once cross-module (`use std.sync.atomic;`,
`store`, `load`, `cas`, `fetch_add`, `fetch_sub`, `fence`, `exchange`,
`spin_hint`, then a checking `load`), built with `--emit-asm`:

| profile | `call` instructions in `main.s` | atomic instructions in `main.s`, in source order | exit |
| --- | ---: | --- | ---: |
| release (`-O2`) | 0 | `xchg` (store), `mov` load, `lock cmpxchg`, `lock xadd`, `neg` + `lock xadd`, `mfence`, `xchg` (exchange), `pause`, `mov` load | 0 |
| debug (`-O0`, control) | 9 (one per wrapper call, `std.sync.atomic.*`) | none in `main.s` (all inside the callees) | 0 |

The release stream keeps the wrappers' instruction sequences and their order,
`fence` stays an `mfence`, and the program's checks on the observed values
pass. The mach half (linking and running the wrappers on three native
targets) is the compiler repository's.

Control (same program, same compiler, mach 4.30.0): with all eight
annotations stripped from the copied `std.sync.atomic` the release `main.s`
also carries zero `call` instructions and the same atomic sequence. The
compiler's release policy (`doc/design/inline-acceptance-3110.md` in mach)
already flows every small cross-module body, and the wrappers clear its
25-instruction bar. The annotations therefore pin the decision rather than
create it: they are the wrappers' declared contract, independent of the size
heuristic and of any future growth of a wrapper body. `#[inline]` has no
effect at `-O0`, by that policy.

## Local byte reception under unwanted rights (S6, std #618 and #415)

`net.local.stream_read` and the local async backend's reads are a byte API. A
local peer can attach descriptor rights to the bytes, and a kernel that installs
those rights into the receiver's table on a path that does not report them is
the resource hole this section closes. The mechanism is per platform, because
the platforms' kernels disagree on what a receive does with rights.

### Linux: observe under close-on-exec, then close

Measured on this host (a C probe on a `socketpair` and on a bound listener,
kernel 7.2, before the design was fixed):

| receive | rights installed | reported |
| --- | ---: | --- |
| `read` (no control) | 0 | none, `MSG_CTRUNC` unobservable |
| `recvmsg` with zero-length control | 0 | `MSG_CTRUNC` |
| `recvmsg(MSG_PEEK)` with adequate control | all | all, and the record stays queued |
| `recvmsg` with room for two of three | 2 | 2, `MSG_CTRUNC`, the third dropped by the kernel |
| `recvmsg` with a bad `msg_name` from a bound peer | all | records written, then `-EFAULT`, message consumed |
| `sendmsg` with 254 rights | refused `EINVAL` | `SCM_MAX_FD` is 253 |

So on Linux a peek externalizes (Darwin's inspect-and-refuse would leak here),
a plain `read` happens to discard, and the kernel installs nothing it does not
report: `scm_detach_fds` writes each slot before `fd_install`, unwinds a slot it
could not write, and drops what does not fit under `MSG_CTRUNC`. The bound per
receive is `SCM_MAX_FD` (253): `sendmsg` refuses a larger set and a stream
receive returns at most one set (`unix_stream_read_generic` stops after the
record that carries it).

The mechanism (`std.system.os.linux.sock_recv_close_rights`, supplied with the
bound by `local_stream_recv`): `recvmsg(MSG_CMSG_CLOEXEC)` into control storage
of `LOCAL_CONTROL_CAPACITY` (1088 bytes: `CMSG_SPACE(253 * 4)` plus the
`SCM_CREDENTIALS` and `SCM_PIDFD` records `SO_PASSCRED` and `SO_PASSPIDFD` can
prepend, pinned by test), zero-filled before the call; then a walk over the
storage that closes every descriptor in every `SCM_RIGHTS` and `SCM_PIDFD`
record, ending at the first header that is not a record. The walk runs whether
or not the call succeeded, because a failure after externalization (the
`msg_name` row) leaves the records in our storage but never updates the
reported length; the zero fill is what makes the storage walkable then. The
byte count is the outcome: Linux `close` always releases a descriptor whatever
it reports, so there is no cleanup failure to carry beside the bytes.
`MSG_CTRUNC` is handled by the kernel invariant above rather than by a branch:
whatever was truncated was never installed, and everything installed is in the
storage we walk.

Why not a bigger buffer: the bound is the kernel's, not a guess, so "bigger"
has no meaning past `SCM_MAX_FD`; a buffer chosen without the bound would
only move the truncation point. Why not a process-wide descriptor scan: it
cannot tell a right the peer sent from a descriptor another thread opened
between the two scans, so it either closes the caller's unrelated descriptors
or misses the rights; it is also unbounded work per read. The tests inventory
`/proc/self/fd` because they own every descriptor in their process; production
never does.

Why not rely on the plain `read` discard: it is a property of `scm_recv`'s
nil-control path, not a contract a byte API can cite, it is unobservable (no
`MSG_CTRUNC`), and it cannot serve a caller that does ask for rights. The
storage-taking primitive is the one shape both callers share: a rights-receiving
API supplies its own storage and takes the records; the byte API supplies the
bound and closes them.

### Darwin: inspect, refuse before installing

Native runs on both Darwin architectures (std #415, runs 34164086025 and
34164821511) showed the kernel installing an unreported descriptor for a nil
control pointer, for a plain `read`, and for a 12-byte control buffer that
returned `MSG_CTRUNC`, while an adequate buffer reported it. Darwin has no
`MSG_CMSG_CLOEXEC`. Its mechanism, landed by S3b from `a230488`, is
`recvmsg(MSG_PEEK)` with one control header: any control length or
`MSG_TRUNC | MSG_CTRUNC` refuses with `ENOTSUP` (`UNSUPPORTED`) before anything
is consumed, otherwise `read` consumes exactly the peeked count. Its limits: a
peer that attaches rights makes the stream unreadable until the owner closes it
(the rights stay queued in the socket and close releases them, observed as pipe
EOF in `test/socket-darwin`); a concurrent consumer through an alias between the
peek and the read is a violation of the exclusive receive borrow, not a case the
mechanism covers; and the peek's non-externalization is XNU behavior proven by
the fixture's unchanged descriptor count, not a documented contract. Converting
Darwin to observe-and-close would need its own bound (XNU refuses more than
`UIPC_MAX_CMSG_FD` per record) and a native run this lane cannot execute; it is
left as is.

### Windows

Local sockets carry no descriptor rights. Reads are plain, and the byte
contract holds with no mechanism.

### Completion queue wake and close

Nil owner is `EINVAL` on all three platforms (`66e7e3d7`). Wake on a closed
queue is `EBADF` on all three: Darwin from `kevent` on its `-1` sentinel, Linux
and Windows now from an explicit check of their own sentinel (`-1` and `0`),
where Windows used to report `EINVAL` through `ERROR_INVALID_HANDLE`. Repeated
close is `0` everywhere. Recorded limit: a never-created (zero) `IoQueue` on
Linux names descriptor 0 for both fields and is not a state the contract
recognizes; create before use.

### Acceptance (Linux, this host, `mach test .` under the v5 compiler)

Tests in `src/net/local.mach` (`$if` linux), `src/net/async/local/unix.mach`,
`src/net/async/linux.mach` and `src/system/os.mach`, each counting its own
`/proc/self/fd` before and after: unwanted rights closed with an unrelated pipe
verified untouched (numbers and contents); undersized control storage (room for
two of three, and header-only) closing exactly what the kernel reported;
pressure (32 rounds of two 253-right messages, then a 100-message burst);
a hostile nonblocking peer attaching rights to every send of a 256 KiB stream,
checked byte for byte; a native failure after externalization (`EFAULT` on the
address destination from a bound peer) with the rights closed and the stream
still usable; queued async reads completing with the bytes before and after
the rights arrive; the generic backend refusing a local handle before claiming
a token. Controls: the close loop dropped fails all six rights tests at their
count assertions; the walk skipped on native failure fails only the
externalization test; the Windows `EBADF` check removed fails the queue
lifecycle test under wine at its wake-after-close step.

Apparatus limit: qemu-user (the riscv64 CI lane) hands the host twice the
guest's control length and reports back only what the guest's holds, and
drops the records when the address copy fails after the host installed the
descriptors, so under it the undersized-storage and externalization tests
observe a leak the guest cannot see (measured: one and three descriptors).
Both decline through `os.linux.running_under_user_emulation()`, which
compares the kernel's name for the process image (`/proc/self/comm`) with
the executable the command line names, the Linux counterpart of
`windows.running_under_wine`. Native x86_64 runs them (the close-loop
control fails both there); the production path never takes either shape.

## Welded secret buffers through native completion (S7, std #550 and #618)

A key held in `^`-welded storage can be persisted and reloaded through the
file completion adapter without becoming public anywhere in the process: not
in the caller, not in the library, and not in the runtime. The compiler's
contract (mach `doc/language/secrecy.md`, "Welded-storage pointers", verified
by N5 in `doc/design/secrecy-final-effects-3126.md` section 1) is what shapes
the design, so it is stated first.

### The constraint the compiler imposes

A `*^u8` cannot be erased to `ptr`, `usize` or `*u8`, and the check is deep:
a record with a `*^u8` field anywhere inside it cannot be erased either
(`std.io.file.adapter.Request`, `Adapter`, `io.runtime.Slot` all are, because
the worker pool takes a `ptr` task context, the runtime takes a `ptr` source
context and the cancellation registry takes a `ptr` callback context). So no
asynchronous mechanism in std can carry a welded pointer to the thread that
issues the native call, by construction, and no cast is accepted in its place
(std #550). A `*^u8` reaches native code through exactly two typed shapes,
the same two the secret OS boundary already uses for `random_fill`: an inline
asm operand (`mov rsi, {data}`) and an `ext fun` parameter declared `*^u8`.

### The canonical borrow

The canonical welded buffer in std is `*^u8` plus a length (`crypto.ct.zeroize`,
`os.secret_allocate`, `os.secret_random_fill`); there is no `SecretBytes`
record, and the welded arms of the adapter take the same shape:

```
attach_secret_scratch(adapter: *Adapter, scratch: *^u8, scratch_length: usize) err[io_error.Error]
submit_secret_write(adapter, scope, file, buffer: *^u8, length, offset, context) res[io_runtime.Token, io_error.Error]
submit_secret_read(adapter, scope, file, buffer: *^u8, length, offset, context)  res[io_runtime.Token, io_error.Error]
```

A write borrows the caller's storage only for the duration of the call: the
bytes are copied into the attached welded scratch before it returns, as the
public `submit_write` copies into the public scratch. A read borrows the
caller's storage from a successful submission until its completion is
dequeued, as the public `submit_read` does, and writes it exactly then with
exactly the delivered prefix. The completion is the ordinary
`io_runtime.Completion`: `bytes` is the delivered or persisted prefix,
`has_error` with `error` is the outcome, `end_of_stream` marks a read at the
end. The public entry points are unchanged in signature and behavior.

### The one place the native pointer escapes

`std.system.os.secret` now holds a **borrow table**: welded storage lent by
its owner to a public handle `Borrow { index: u32; generation: u32 }`. The
handle is not an address, cannot be dereferenced, cannot be turned into one,
and unlocks only secret-to-secret operations: `borrow_fill` (welded in),
`borrow_drain` (welded out), `borrow_copy` (handle to handle), `borrow_wipe`,
and the two positioned transfers `borrow_read_at` and `borrow_write_at`. Those
two are where the pointer leaves the process, as the `pread64`/`pwrite64`
syscall argument on Linux (inline asm, `{data}` operand), the libSystem
`pread`/`pwrite` parameter on Darwin (`ext fun` declared `*^u8`) and the
`ReadFile`/`WriteFile` buffer with an `OVERLAPPED` offset on Windows (`ext
fun` declared `*^u8`, the descriptor's handle and file pointer pinned by
`windows.shared.positioned_begin`/`positioned_end`, the discipline the public
`read_at` and `write_at` now share). Nothing in the boundary yields a `*u8`,
`ptr` or integer view of a borrow, the compiler's test corpus pins that the
compiler refuses one (`test/refuse/secret/` in the mach repository), and
`std.memory.secret`'s
`release__wipes_before_success_or_failure` test pins that the wipe precedes the
native release. The table is process-wide and typed
(its entries hold `*^u8`, so it lives in a `secret_allocate_typed` region and
grows by doubling under a spinlock), the way a kernel keeps the descriptor
table and user code keeps integers.

A handle is as capable as the welded pointer it registers, except that it
cannot be read in-process: code holding one can copy the bytes into welded
storage it owns or hand them to the kernel, which is what the pointer itself
allows. The registry does not weaken the type system; it is the typed shape
of "the operation record the completion queue hands to the kernel".

### How the adapter uses it

`attach_secret_scratch` lends caller-owned welded storage of at least
`request_capacity * max_transfer` bytes to the adapter (one span per request,
the public scratch's geometry) and records the handle in the adapter; the
adapter itself stores no welded pointer and stays a `ptr` context. A secret
request records its scratch span offset and, for a read, the borrow handle of
the caller's destination. The worker executes the transfer with
`os.secret_borrow_read_at`/`write_at` on the scratch span and publishes the
outcome with `io_runtime.complete` (no runtime copy: the runtime's
`Operation.buffer` is nil) or `io_runtime.fail`.

A secret request is retired by the later of two arrivals, its resolution on the
worker (or the abort or refusal path) and the runtime dequeuing its completion
(`source_release`, which the runtime calls before the caller sees it). The
dequeue is when a successful read's delivered prefix is copied handle-to-handle
from the scratch span into the caller's borrow. The retire is when the scratch
span is wiped and the read borrow ends. Every terminal path arrives exactly
twice (normal completion, native failure, cancellation before or after the
worker ran, runtime close, adapter abort, a refused pool submission), because
the runtime drains exactly one terminal completion per claimed slot; a request
whose completion never drained stays PUBLISHED and holds `active`, so `destroy`
reports `EBUSY` rather than freeing a borrow a late dequeue could still write.

### What the caller's storage holds, per outcome

| outcome | read destination | completion |
| --- | --- | --- |
| delivered `n > 0` bytes | bytes `0..n` are the file's, bytes `n..length` unchanged | `bytes = n`, no error |
| end of stream | unchanged | `bytes = 0`, `end_of_stream` |
| `length == 0` | unchanged | `bytes = 0` |
| native failure (`EBADF` and the rest) | unchanged | `bytes = 0`, `has_error`, the native kind and `OP_READ` |
| cancellation or deadline, before or after the transfer ran | unchanged | `bytes = 0`, `CANCELLED` or `TIMEOUT` |
| runtime close, adapter abort | unchanged | `bytes = 0`, `CLOSED` or `CANCELLED` |
| submission refused (`res.err`) | unchanged, never borrowed | none |

A write's source storage is never changed by the lane and is not borrowed past
the submit call; the persisted prefix is `bytes` (a native positioned write of
a regular file delivers the whole span or fails, and the boundary reports a
short native count as the prefix without retrying). Cleanup errors: on Windows
a failure to restore the pinned file pointer after a transfer that succeeded is
reported as the outcome with the transfer's effect standing, as the public
`read_at` and `write_at` report it; `borrow_close` cannot fail for a live
handle, so the adapter's retire carries no cleanup code of its own. A refused submission has
no effect: no runtime slot, no pool task, no scratch content (a write's scratch
copy made before a runtime refusal is wiped on that path), no borrow.

### Who wipes what, when

- The scratch span of a secret request is wiped by the adapter at retire, the
  later of the resolution and the dequeue. Both are after the native transfer
  returned: the worker resolves after its transfer, and the runtime publishes a
  cancellation of a running request only after the worker quiesced. Native
  code therefore never sees a span the adapter is wiping.
- The whole attached scratch is wiped and its borrow ended in `destroy`, after
  which the caller releases the storage (`os.secret_deallocate` or its own
  frame). The caller wipes nothing for the adapter and the adapter wipes
  nothing of the caller's: a read destination is written, never zeroed, and a
  write source is copied, never zeroed.
- The boundary's `borrow_close` neither wipes nor frees: a borrow was never
  owned. `os.secret_deallocate` keeps wiping before releasing, and the IR
  oracle keeps asserting the order.

The ordering caveat that follows from "later of two arrivals": a caller that
dequeues a completion may observe the scratch span not yet wiped for the
instant before the worker's own arrival. `shutdown_drain` joins the workers, so
after it (and before `destroy`) every span is wiped. Welded typing is a
secrecy-typing property of the process; it is not encryption at rest and not a
new durability mechanism: the bytes on disk are the bytes, protected by the
file's mode and the confined root exactly as a public write's are.

### Acceptance (Linux, this host, `mach test .` under the v5 compiler)

`std.system.os.secret` (six tests): the table's lend, drain, fill, wipe,
close, stale-handle and growth semantics; handle-to-handle copies; the
positioned layer retrying `EINTR` within the fill path's budget, giving up at
it, passing a native failure through, and never touching the span before,
during or after the provider (the scripted provider sees the pattern, the
storage keeps it); dead handles and bad spans refused before the kernel.
`std.io.file.tests` (eight tests): a 16-byte key from `secret_random_fill`
saved and reloaded byte-equal with no `:>` on key bytes anywhere in the test
(the only declassification is the one-bit equality verdict) and no public
copy (the public scratch is checked not to carry the key); every refusal
(unattached lane `UNSUPPORTED`, undersized or nil scratch, double attach
`EBUSY`, nil buffer `INVALID`, oversized `RESOURCE_EXHAUSTED`, invalid file,
cancelled scope `CANCELLED`, after shutdown `CLOSED`) leaving the storage,
the scratch, the runtime and the file untouched; a read of eight at offset
three of a six-byte file delivering exactly three with the rest of the
destination untouched, end of stream, and a zero-length read; a write of five
at offset two persisting exactly that span; cancellation of a queued read with
the borrow alive until settlement and the destination untouched; a native
fault after submission (descriptor 1000000, `EBADF`) on a write and on a read
with the storage intact and the error precise; secret and public requests in
one adapter with no crossing; the runtime closed under a queued secret read,
which settles `CLOSED` with the borrow alive until the dequeue and the
destination untouched. Negative alias: the compiler's test corpus refuses
`*^u8` to `*u8` at compile time, and `test/secret/verify.sh` censuses the
borrow API for any `pub fun` returning `*u8` or `ptr`.

Controls (each run under the v5 compiler, source restored after): the wipe
removed from `retire_secret_request` fails six of the eight lane tests at
their scratch checks, the native-fault test among them at the scratch left
holding the key after the refused write (the failure path); the drain-side
arrival dropped on a failed completion fails the cancellation, native-fault
and runtime-close tests, each waiting out the idle bound because the request
never retires; a read resolving `request.length` instead of the native count
("a partial read reports full length") fails the prefix test at `bytes`.

## What the lanes owe

- S2 to S4: migrate the modules in their domain tables to the representations
  recorded here and in the S0 census, remove the translation shims listed
  above, and declare the domain error tags named in the tables (`ParseError`,
  `WriteError`, `EncodeError`, `JsonError`, `TomlError`, `InflateError`,
  `FsError` (declared by S3b), `EnvError`, `StateError`, `ThreadError`,
  `SinkError`, `TermError`), each nesting `allocator.Error` where allocation
  is one of its causes. S4b is done: `TermError`, `SinkError`, `ClockError`
  and `log.record.EncodeError` are frozen above. S2 is done: `ParseError`, `FormatError`,
  `InputError`, `EncodeError`, `DecodeError`, `JsonError`, `TomlError`,
  `InflateError` and `Defect` are frozen above, and S8 accepted the
  compression lifecycle on those shapes (the per-bullet table under
  Compression).
- S3 owns the operation and error contracts S5 to S7 consume, and lands
  `feat/618`'s three producer fixes on the frozen foundations (two landed by
  S3b, `9dd151d` owed by S3c).
- S5 to S8: behavior programs on top of S3's contracts (Darwin boundaries,
  ancillary rights, welded secret I/O, gzip lifecycle); no foundation change.
  S8 is done: no signature changed, the acceptance is tabled per bullet. S6 is
  done: no signature changed, the mechanism per platform is under "Local byte
  reception under unwanted rights". S7 is done: the public shapes are
  unchanged and three additive entry points plus the boundary's borrow table
  are frozen above; the design is under "Welded secret buffers through native
  completion".
- C5: done. The compiler side is mach #3226 (`8464568d` seeds nothing;
  `33d60001e`, C5a, has zero uses of `std.types.result`, `std.types.option`,
  `Void`, `ok_void` and `void_of` in the compiler), std declares the three
  tags in `std.types.result`, `std.types.option` and `std.types.error`
  (declared in `std.types.canonical` at S1 phase 2 with the `use` sweep,
  split one module per tag on the 2026-09-12 ruling; std #617),
  and C5c deleted `std.types.result` and `std.types.option` (`Result`,
  `Option`, `Void`, `ok`, `err`, `ok_void`, `void_of`, `some`, `none`,
  `is_*`, `unwrap*`) with their `libstd` forwards, moved `mach.toml` to
  2.0.0 and recorded the breaking surface by domain in the CHANGELOG (this
  document holds the tables). The compiler at `33d60001e` builds and passes
  its suite against the std with no legacy modules. Generics over the
  canonical tags need no follow-up.
