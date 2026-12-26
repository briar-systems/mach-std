[std](../README.md) / [lib](README.md) / **libstd**

# std.lib.libstd

aggregate surface re-exporting every standard library module

a module whose capability a target lacks is left out here and refuses to build
where a program names it

Source: [`src/lib/libstd.mach`](../../../src/lib/libstd.mach)

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `bool` | `module` | [`std.types.bool`](../types/bool.md) |  |
| `result` | `module` | [`std.types.result`](../types/result.md) | the canonical result tag: res[T, E] |
| `option` | `module` | [`std.types.option`](../types/option.md) | the canonical option tag: opt[T] |
| `error` | `module` | [`std.types.error`](../types/error.md) | the canonical error tag: err[E] |
| `char` | `module` | [`std.types.char`](../types/char.md) | ascii character classification and case conversion over single bytes |
| `size` | `module` | [`std.types.size`](../types/size.md) | pointer-width-sized integer types |
| `string` | `module` | [`std.types.string`](../types/string.md) | null-terminated string queries and allocating constructors |
| `view` | `module` | [`std.types.view`](../types/view.md) | a length-counted view over a sub-range of a larger buffer, its comparisons, and the searches over byte spans |
| `path` | `module` | [`std.types.path`](../types/path.md) | path manipulation helpers |
| `slice` | `module` | [`std.collections.slice`](../collections/slice.md) | slice over a contiguous sequence of elements |
| `vector` | `module` | [`std.collections.vector`](../collections/vector.md) | resizable dynamic array backed by an allocator |
| `sized_vector` | `module` | [`std.collections.sized_vector`](../collections/sized_vector.md) | resizable dynamic array with a length and capacity of a chosen integer type |
| `map` | `module` | [`std.collections.map`](../collections/map.md) | open addressing over groups of eight control bytes |
| `ordered_map` | `module` | [`std.collections.ordered_map`](../collections/ordered_map.md) | a list of entries found by key, kept in the order they were added |
| `index` | `module` | [`std.collections.index`](../collections/index.md) | hashes over the positions of a list the caller owns |
| `natural` | `module` | [`std.collections.natural`](../collections/natural.md) | the natural order, equality and hash of a type, resolved at compile time |
| `sort` | `module` | [`std.collections.sort`](../collections/sort.md) | in-place sorting, searching, and array utilities |
| `set` | `module` | [`std.collections.set`](../collections/set.md) | hash set backed by Map |
| `bitset` | `module` | [`std.collections.bitset`](../collections/bitset.md) | dynamic bitset backed by allocator |
| `deque` | `module` | [`std.collections.deque`](../collections/deque.md) | double-ended queue (ring buffer) |
| `heap` | `module` | [`std.collections.heap`](../collections/heap.md) | binary heap (priority queue) |
| `allocator` | `module` | [`std.allocator`](../allocator.md) | generic allocator interface and utilities |
| `arena` | `module` | [`std.allocator.arena`](../allocator/arena.md) | arena allocator implementation |
| `bump` | `module` | [`std.allocator.bump`](../allocator/bump.md) | bump allocator over page mappings of its own |
| `fixed` | `module` | [`std.allocator.fixed`](../allocator/fixed.md) | fixed-buffer bump allocator |
| `allocator_heap` | `module` | [`std.allocator.heap`](../allocator/heap.md) | `heap` is taken by the binary heap in collections |
| `page` | `module` | [`std.allocator.page`](../allocator/page.md) | page allocator adapter |
| `allocator_stack` | `module` | [`std.allocator.stack`](../allocator/stack.md) | `stack` is taken by the stack bounds in runtime |
| `testing` | `module` | [`std.allocator.testing`](../allocator/testing.md) | an allocator built to make memory bugs fail loudly in tests |
| `memory` | `module` | [`std.memory`](../memory.md) | low-level memory operations for raw and typed buffers |
| `memory_table` | `module` | [`std.memory.table`](../memory/table.md) | chunked element storage whose live elements never move |
| `memory_buffers` | `module` | [`std.memory.buffers`](../memory/buffers.md) | on-demand buffers with caller-declared size classes, byte budgets and wake-ups |
| `writer` | `module` | [`std.io.writer`](../io/writer.md) | generic writer interface |
| `reader` | `module` | [`std.io.reader`](../io/reader.md) | generic reader interface |
| `handle` | `module` | [`std.io.handle`](../io/handle.md) | opaque native-width resource handles |
| `stream` | `module` | [`std.io.stream`](../io/stream.md) | open files and the standard streams |
| `io_error` | `module` | [`std.io.error`](../io/error.md) | normalized I/O errors with target detail and operation context |
| `file` | `module` | [`std.io.file`](../io/file.md) | bounded asynchronous and handle-relative file operations |
| `io_runtime` | `module` | [`std.io.runtime`](../io/runtime.md) | bounded portable operation-completion ownership |
| `io_lifecycle` | `module` | [`std.io.lifecycle`](../io/lifecycle.md) | shared resource close and drain state |
| `io_route` | `module` | [`std.io.route`](../io/route.md) | routing completions to whoever submitted the operation |
| `io_wake` | `module` | [`std.io.wake`](../io/wake.md) | waking the owners a thread runs |
| `filesystem` | `module` | [`std.filesystem`](../filesystem.md) | filesystem access over the platform namespace |
| `fs_transaction` | `module` | [`std.filesystem.transaction`](../filesystem/transaction.md) | cooperative filesystem publication with explicit session ownership |
| `fs_watch` | `module` | [`std.filesystem.watch`](../filesystem/watch.md) | notices that a directory's names or a file changed, without polling |
| `math` | `module` | [`std.math`](../math.md) | integer math utilities |
| `float` | `module` | [`std.math.float`](../math/float.md) | scalar floating-point math: roots, roundings, the sign, bounds and transcendentals |
| `bits` | `module` | [`std.math.bits`](../math/bits.md) | bit manipulation utilities |
| `bignum` | `module` | [`std.math.bignum`](../math/bignum.md) | fixed-capacity big integer |
| `nat` | `module` | [`std.math.bignum.nat`](../math/bignum/nat.md) | unsigned big integer over caller storage |
| `ieee` | `module` | [`std.math.ieee`](../math/ieee.md) | ieee 754 binary interchange formats as data |
| `scale` | `module` | [`std.math.ieee.scale`](../math/ieee/scale.md) | fast correctly rounded float conversions by unrounded scaling adapted from go's src/internal/strconv/uscale.go, bsd-3-clause, notice in scale.LICENSE method: russ cox, "floating-point printing and parsing can be simple and fast", https://research.swtch.com/fp |
| `select` | `module` | [`std.simd.select`](../simd/select.md) | lane-wise select / blend over the seeded 128-bit vector types |
| `reduce` | `module` | [`std.simd.reduce`](../simd/reduce.md) | horizontal reductions over the seeded 128-bit vector types |
| `shuffle` | `module` | [`std.simd.shuffle`](../simd/shuffle.md) | lane shuffles and broadcast over the seeded 128-bit vector types |
| `saturate` | `module` | [`std.simd.saturate`](../simd/saturate.md) | saturating (clamping) arithmetic over the seeded vector types |
| `gather` | `module` | [`std.simd.gather`](../simd/gather.md) | gather / scatter over the seeded 128-bit vector types |
| `matmul` | `module` | [`std.simd.matmul`](../simd/matmul.md) | widening integer dot products and matrix multiplication |
| `floats` | `module` | [`std.simd.floats`](../simd/floats.md) | lanewise float math over the 128-bit float vector types, f32x4 and f64x2 |
| `unit` | `module` | [`std.simd.unit`](../simd/unit.md) | what the build's vector unit computes over the 128-bit lane types |
| `format` | `module` | [`std.format`](../format.md) | formatting primitives |
| `derive` | `module` | [`std.derive`](../derive.md) | generic derive helpers over a record's fields |
| `print` | `module` | [`std.print`](../print.md) | formatted output to stdout/stderr |
| `args` | `module` | [`std.args`](../args.md) | command-line arguments as views, and a parser that reads them against declared commands |
| `args_help` | `module` | [`std.args.help`](../args/help.md) | a neutral help page rendered from the records std.args reads a command line against |
| `input` | `module` | [`std.input`](../input.md) | line input from stdin |
| `terminal` | `module` | [`std.terminal`](../terminal.md) | terminal control: raw mode, single-key polling, and the byte stream a full-screen program draws with |
| `runtime` | `module` | [`std.runtime`](../runtime.md) | program entrypoint contract |
| `native` | `module` | [`std.runtime.native`](../runtime/native.md) | the process arguments as the host passed them, before any conversion |
| `stack` | `module` | [`std.runtime.stack`](../runtime/stack.md) | the stack left on the calling thread |
| `parse` | `module` | [`std.text.parse`](../text/parse.md) | number parsing utilities |
| `utf8` | `module` | [`std.text.utf8`](../text/utf8.md) | UTF-8 encoding, decoding, and validation |
| `duration` | `module` | [`std.chrono.duration`](../chrono/duration.md) | elapsed time representation and conversion |
| `time` | `module` | [`std.chrono.time`](../chrono/time.md) | wall-clock time and monotonic instants with nanosecond precision |
| `date` | `module` | [`std.chrono.date`](../chrono/date.md) | calendar date and datetime types with civil date math |
| `chrono_format` | `module` | [`std.chrono.format`](../chrono/format.md) | date and time formatting and reading |
| `monotonic` | `module` | [`std.chrono.monotonic`](../chrono/monotonic.md) | the monotonic clock as a program that schedules reads it, which a test can stop |
| `hex` | `module` | [`std.encoding.hex`](../encoding/hex.md) | hexadecimal encoding and decoding |
| `leb128` | `module` | [`std.encoding.leb128`](../encoding/leb128.md) | little-endian base 128 variable-length integers |
| `binary` | `module` | [`std.encoding.binary`](../encoding/binary.md) | binary encoding with explicit byte order |
| `sha1` | `module` | [`std.compat.sha1`](../compat/sha1.md) | SHA-1, for interop with formats that name it |
| `ct` | `module` | [`std.crypto.ct`](../crypto/ct.md) | constant-time primitives over `^` secrets |
| `hasher` | `module` | [`std.crypto.hash.hasher`](../crypto/hash/hasher.md) | caller-supplied running digest |
| `siphash` | `module` | [`std.crypto.hash.siphash`](../crypto/hash/siphash.md) | keyed SipHash-2-4, a short-input pseudorandom function |
| `crypto_rand` | `module` | [`std.crypto.rand`](../crypto/rand.md) | cryptographic random number generation |
| `rand` | `module` | [`std.rand`](../rand.md) | pseudorandom number generation (xoshiro256**) |
| `env` | `module` | [`std.process.env`](../process/env.md) | environment variable access |
| `exec` | `module` | [`std.process.exec`](../process/exec.md) | process spawning and management |
| `pty` | `module` | [`std.process.pty`](../process/pty.md) | portable pseudo-terminal (PTY) process spawning and control |
| `events` | `module` | [`std.process.events`](../process/events.md) | portable process lifecycle events |
| `ip` | `module` | [`std.net.ip`](../net/ip.md) | IP address types and utilities |
| `socket` | `module` | [`std.net.socket`](../net/socket.md) | portable socket creation, options, and endpoint queries |
| `tcp` | `module` | [`std.net.tcp`](../net/tcp.md) | TCP socket operations |
| `udp` | `module` | [`std.net.udp`](../net/udp.md) | UDP socket operations |
| `dns` | `module` | [`std.net.dns`](../net/dns.md) | DNS hostname resolution |
| `resolve` | `module` | [`std.net.resolve`](../net/resolve.md) | bounded asynchronous system name resolution |
| `async` | `module` | [`std.net.async`](../net/async.md) | portable bounded asynchronous TCP and UDP |
| `local` | `module` | [`std.net.local`](../net/local.md) | portable local byte-stream descriptors and endpoint ownership |
| `async_local` | `module` | [`std.net.async.local`](../net/async/local.md) | portable bounded asynchronous local byte streams |
| `atomic` | `module` | [`std.sync.atomic`](../sync/atomic.md) | atomic operations for lock-free programming |
| `condition` | `module` | [`std.sync.condition`](../sync/condition.md) | condition variable over a generation word |
| `once` | `module` | [`std.sync.once`](../sync/once.md) | exactly-once initialization with sticky failure |
| `semaphore` | `module` | [`std.sync.semaphore`](../sync/semaphore.md) | bounded counting semaphore |
| `channel` | `module` | [`std.sync.channel`](../sync/channel.md) | bounded caller-owned multi-producer multi-consumer channel |
| `cancel` | `module` | [`std.sync.cancel`](../sync/cancel.md) | caller-owned hierarchical cancellation |
| `thread` | `module` | [`std.sync.thread`](../sync/thread.md) | thread creation and resource ownership |
| `worker_pool` | `module` | [`std.sync.worker_pool`](../sync/worker_pool.md) | bounded caller-owned worker pool |
| `mutex` | `module` | [`std.sync.mutex`](../sync/mutex.md) | sleeping mutual exclusion lock |
| `log` | `module` | [`std.log`](../log.md) | atomic structured logging with explicit record and sink contracts |

