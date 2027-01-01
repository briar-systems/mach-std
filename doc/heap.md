# Heap design

small requests are rounded up to a size class and carved from a span that
serves that one class. every span keeps its own free list, so a release is
a push and an acquire is a pop. a span that runs empty goes back to a cache
shared by all classes, which is what lets a class give memory back to
another class. requests above the largest class get a span of their own.

the backing memory comes from a `Source`, a two-call contract the core never
looks past. the native member maps and unmaps, and on wasi, whose linear memory
only grows, the OS layer keeps what is unmapped for the next map. a member that
cannot take memory back leaves `fn_release` nil and the core retains spans
instead of returning them. the core never assumes memory can come back.

a Heap is safe to share between threads. each thread allocates from class
spans of its own, through a record of the heap bound on its first request, up
to BOUND heaps at once: it takes and releases blocks there with plain stores,
and a block it releases to a span another thread holds is pushed onto that
span's remote list atomically, which the holder takes back when it runs short.
the heap's lock covers only what changes hands: a span a thread takes up or
gives back, blocks that own their span, and the statistics. a heap one thread
owns, as one per unit of work, takes the allocator `allocator_owned` wires,
which takes no lock and holds no record.

a thread gives its spans back as it ends (thread.arm_exit), when it binds more
heaps than it keeps records for, and when the heap is torn down. a span still
holding live blocks then waits for the next thread that needs its class. a
thread whose end std cannot see, a loader-hosted linux thread whose backend
arms nothing or any thread before the runtime's thread setup ran
(thread.locals_ready), holds no record and takes the lock every time. a
thread that ends without its routine running leaves its spans held: their
memory is not reused until dnit, and nothing in the heap is corrupted, since
only the thread that ended could have touched them. a block another thread
released counts as live until its holder takes it back, and a release is
checked against its span as it would be under the lock.

it satisfies the std.allocator interface, so it drops in wherever an Allocator
is taken:

var src: heap.Source;
var h:   heap.Heap;
var a:   allocator.Allocator;
heap.native_source(?src);
heap.init(?h, ?src, 0);
heap.allocator(?a, ?h);

requests up to MAX_SMALL (8 KiB) round to one of 32 classes carved from
64 KiB spans. a larger request gets a span of its own, from its size up to
that rounded to 64 KiB, the address range the span takes in any case.

a large block starts at one of 32 places a cache line apart in the first page
its alignment allows, each 9 lines on from the last, so equal blocks walked
together do not evict each other from a first-level cache. the place follows
from how many large blocks the heap handed out before, so a program that makes
the same requests in the same order gets the same places. a span is sized for
the furthest place. that costs nothing for a block a whole number of pages
long, whose header leaves the room, and at most one page more for any other,
or 64 KiB of memory where the source grants whole 64 KiB pages, as wasm linear
memory does. a request aligned at 2 KiB or more starts at one place and costs
nothing more. a block that grows without a copy keeps its place, whether or not
its mapping moves.

alignment is honoured for every request. a small request aligned beyond 16
bytes is served by the first class that is a multiple of it, and one aligned
beyond a span is placed by address in a span of its own. a resize stays in
place while the block still holds the request and uses at least half of it,
and otherwise moves to the right class and copies the overlap.

zallocate_raw skips zeroing for a block carved from a region the source
delivered zero-filled, and zeroes anything reused.

native_source maps through the platform, allocator_source draws spans from
another Allocator, and region_source carves them from one region of memory the
program states, which is the source on a target with no page mapper:

var r: heap.Region;
heap.region_source(?src, ?r, base, len);

on a wasm target, with a system or without one, linear_source grows the
module's linear memory a page at a time (std.memory.linear):

heap.linear_source(?src);

a program that makes one heap after another, each torn down whole, gives
them a Pool to share: pool_source draws spans from it and gives them back to
it, so the next heap is handed the spans the last one used. the program states
how many bytes the pool may hold:

var pool: heap.Pool;
heap.pool_init(?pool, ?src, budget);
heap.pool_source(?pooled, ?pool);
heap.init(?h, ?pooled, 0);

native_source is only on a target with the pages capability.

emptied spans of either kind are retained while the recent demand or the
budget covers them, and one retained within the last two epochs is kept in
any case, since a workload that repeats takes it up again. a retained large span serves the next request it holds,
whole while the block fills half of it, else cut to the request when the
source cuts, and a large block growing past its span takes in the retained
piece of its own grant that follows it, or else moves into a retained span
that holds it, before asking the source

a source that cannot release, or refuses to, keeps its spans until dnit

the span header, not the caller's arguments, decides a block's class. a size
larger than the block's class is refused. releasing a pointer this heap never
handed out is refused as allocator.Error.release(-22): the heap checks that
the address starts a block in a span it owns, so another heap's pointer, an
interior address or a span header is rejected without disturbing the heap. a
second release of a block, or a resize of a released one, is refused the same
way: a free small block carries a mark in its second eight bytes, and the span
of a large one counts no live block. this is detection, not a guarantee. a
pointer into an unrelated mapping, or into a span the source took back, can
fault when the heap probes for a span header, as with any allocator. a program
that writes to a released block can write over the mark, and a block released
twice after its storage was handed out again releases the newer block. check
walks every span and verifies the heap's own invariants.
