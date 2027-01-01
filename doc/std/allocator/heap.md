[std](../README.md) / [allocator](README.md) / **heap**

# std.allocator.heap

general-purpose size-class heap

Source: [`src/allocator/heap.mach`](../../../src/allocator/heap.mach)

Uses types from [`std.allocator`](../allocator.md), [`std.sync.mutex`](../sync/mutex.md).

| Type | | |
| :--- | :--- | :--- |
| [`Source`](#source) | `rec` | where a heap's backing memory comes from |
| [`Grant`](#grant) | `rec` | a span a source granted |
| [`Heap`](#heap) | `rec` | size-class heap state |
| [`Region`](#region) | `rec` | the state of a region source: the part of the region not yet handed out |
| [`Pool`](#pool) | `rec` | spans kept between heaps |

| Functions | |
| :--- | :--- |
| [`init`](#init) | initialize a Heap over a span source |
| [`allocator`](#allocator) | wire up an Allocator backed by this Heap |
| [`allocator_owned`](#allocator_owned) | wire up an Allocator backed by this Heap for one owner, taking no lock, so only one thread at a time may call it or anything else on the heap |
| [`dnit`](#dnit) | release every span back to the source and zero the heap state |
| [`trim`](#trim) | release retained spans past the budget and restart the demand from what is in use |
| [`zallocate_raw`](#zallocate_raw) | allocate `size` bytes of zeroed memory at `align` |
| [`live_bytes`](#live_bytes) | bytes in live blocks, counted as the class size or payload capacity charged for each one rather than the size requested |
| [`mapped_bytes`](#mapped_bytes) | bytes of the spans obtained from the source and not yet returned, each counted at the size the heap asked for, never at a larger grant |
| [`peak_mapped_bytes`](#peak_mapped_bytes) | high water mark of mapped_bytes over the heap's life |
| [`live_blocks`](#live_blocks) | live block count, a snapshot as live_bytes is |
| [`allocated_blocks`](#allocated_blocks) | blocks handed out over the heap's life, never decremented |
| [`allocated_bytes`](#allocated_bytes) | bytes handed out over the heap's life, counted as the class size or payload capacity charged for each block as live_bytes counts it, never decremented |
| [`check`](#check) | verify the heap's own invariants |
| [`native_source`](#native_source) | fill in a Source backed by the host's page mapper |
| [`linear_source`](#linear_source) | fill in a Source over the module's linear memory |
| [`allocator_source`](#allocator_source) | fill in a Source backed by another allocator |
| [`region_source`](#region_source) | fill in a Source that carves spans from one region of memory |
| [`pool_init`](#pool_init) | initialize a Pool over a span source |
| [`pool_dnit`](#pool_dnit) | give every held span back to the source |
| [`pool_source`](#pool_source) | fill in a Source that draws spans from a pool and gives them back to it |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `CLASS_COUNT` | `usize` | `32` | number of small size classes |
| `MAX_SMALL` | `usize` | `8192` | largest request served from a size class |
| `SPAN_SIZE` | `usize` | `65536` | span size for size-class spans |
| `SPAN_ALIGN` | `usize` | `65536` | the address granularity of every span |
| `DEFAULT_CACHE` | `usize` | `4194304` | default bytes of retained spans a heap keeps whatever its recent demand |
| `PAGE_FLOOR` | `usize` | `4096` | the granule a span's size rounds to on a target with no host page size |

## Types

### Source

```mach
pub rec Source {
    ctx:        ptr;
    fn_obtain:  fun(ptr, usize, usize) opt[Grant];
    fn_release: fun(ptr, ptr, usize) err[std.allocator.Error];
    fn_grow:    fun(ptr, ptr, usize, usize, usize) opt[Grant];
    stale:      bool;
    cuts:       bool;
}
```

where a heap's backing memory comes from

fn_obtain(ctx, least, most) returns a span of `least` to `most` bytes at an
address that is a multiple of SPAN_ALIGN, zero-filled unless the source is
`stale`, and the size it granted. every granted byte is the holder's to use.
`least` and `most` are always multiples of the host page size, or of
PAGE_FLOOR on a target with no pages, and `least` is never above `most`.

fn_release(ctx, span, size) returns a span obtained earlier, at the size it
was granted, or says why the span was refused. it is nil for a
source that cannot return memory; the core then retains every span for reuse
and never calls it. a source that `cuts` also takes a granted span back in
pieces cut at multiples of SPAN_ALIGN from its base, each piece on its own, and
adjacent pieces of one grant joined again as one.

fn_grow(ctx, span, size, least, most) regrants a span without copying, or gives none and leaves it.
from a source that cuts, the span may be such a piece.

| Field | Type | |
| :--- | :--- | :--- |
| `ctx` | `ptr` | opaque context passed to the callbacks |
| `fn_obtain` | `fun(ptr, usize, usize) opt[Grant]` | acquire a span, or none when the source is exhausted |
| `fn_release` | `fun(ptr, ptr, usize) err[std.allocator.Error]` | return a span, or nil when the source cannot reclaim |
| `fn_grow` | `fun(ptr, ptr, usize, usize, usize) opt[Grant]` | grow a span in place or to another SPAN_ALIGN start, nil when it cannot |
| `stale` | `bool` | a span it gives may hold what was written to it before |
| `cuts` | `bool` | a span it gives may come back in pieces |

### Grant

```mach
pub rec Grant {
    base: ptr;
    size: usize;
}
```

a span a source granted

| Field | Type | |
| :--- | :--- | :--- |
| `base` | `ptr` | its first byte, a multiple of SPAN_ALIGN |
| `size` | `usize` | the bytes it holds, from the least to the most asked for |

### Heap

```mach
pub rec Heap {
    src:  Source;
    lock: std.sync.mutex.Mutex;

    shared:  Local;
    orphans: [32]*Span;

    spans: Queue;
    cache: Queue;
    sizes: *Span;
    large: *Span;
    huge:  *Span;

    held:   usize;
    cached: usize;
    budget: usize;
    demand: usize;
    prior:  usize;
    moved:  usize;

    mapped:  usize;
    peak:    usize;
    origins: usize;
    clock:   usize;
    since:   usize;
    horizon: usize;

    taken: [32]usize;
    given: [32]usize;

    large_taken: usize;
    large_given: usize;
    large_live:  usize;
    large_total: usize;

    idx_small: [64]u8;
    idx_mid:   [64]u8;

    id:     usize;
    locals: *Local;
}
```

size-class heap state

a thread that may hold spans of its own does so through a record of its own,
bound on its first request. every other thread, and every request a record
does not serve, uses the core under `lock`: the heap's own record, spans
changing hands, spans no record holds and blocks that own their span.

| Field | Type | |
| :--- | :--- | :--- |
| `src` | `Source` | span source |
| `lock` | `std.sync.mutex.Mutex` | covers the core |
| `shared` | `Local` | the record of every thread that holds none, used under `lock` |
| `orphans` | `[32]*Span` | per class, spans no record holds that still have live blocks |
| `spans` | `Queue` | empty class spans held for reuse, the latest retained first |
| `cache` | `Queue` | freed large spans held for reuse, the latest retained first |
| `sizes` | `*Span` | root of the tree of the spans in `cache`, ranked by size |
| `large` | `*Span` | live spans holding one block reachable by address masking |
| `huge` | `*Span` | live spans holding one block aligned at or past SPAN_ALIGN |
| `held` | `usize` | bytes in `spans` and `cache` |
| `cached` | `usize` | bytes in `cache` |
| `budget` | `usize` | retained bytes kept whatever the recent demand |
| `demand` | `usize` | high water of span bytes in use this epoch, `mapped` less `held` |
| `prior` | `usize` | `demand` of the epoch before |
| `moved` | `usize` | span bytes of either kind handed out of the core this epoch |
| `mapped` | `usize` | bytes of the spans obtained from the source and not yet released, each counted at the size the heap uses |
| `peak` | `usize` | high water mark of `mapped` |
| `origins` | `usize` | grants obtained, the identity the next one takes |
| `clock` | `usize` | spans retained, the stamp the next one takes |
| `since` | `usize` | `clock` when this epoch began |
| `horizon` | `usize` | `clock` when the epoch before began, the stamp a retained span stays below once it went unused for a whole epoch, or 0 once shed found none below it |
| `taken` | `[32]usize` | per class, blocks handed out through records since given back |
| `given` | `[32]usize` | per class, blocks released through records since given back |
| `large_taken` | `usize` | blocks that owned their span, handed out. the count places the next one in its page |
| `large_given` | `usize` | blocks that owned their span, released |
| `large_live` | `usize` | payload bytes of live blocks that own their span |
| `large_total` | `usize` | payload bytes of every block that owned its span, never decremented |
| `idx_small` | `[64]u8` | class index for each 16 byte step of a size up to 1024 |
| `idx_mid` | `[64]u8` | class index for each 128 byte step of a size up to MAX_SMALL |
| `id` | `usize` | the heap's identity, never shared with another heap of the process |
| `locals` | `*Local` | the records bound to threads |

### Region

```mach
pub rec Region {
    next: usize;
    stop: usize;
}
```

the state of a region source: the part of the region not yet handed out

| Field | Type | |
| :--- | :--- | :--- |
| `next` | `usize` | first byte not yet handed out |
| `stop` | `usize` | one past the region's last byte |

### Pool

```mach
pub rec Pool {
    src:    Source;
    lock:   std.sync.mutex.Mutex;
    bins:   [POOL_BINS]*Held;
    newest: *Held;
    oldest: *Held;
    held:   usize;
    budget: usize;
}
```

spans kept between heaps

a heap gives its spans back to its source when it is torn down or runs past
its budget. over the host mapper that unmaps them, and the next heap maps and
faults the same memory in again. a pool stands between heaps and their real
source: a span given back is held at the size it was granted and granted
again, whole, to the next request whose range takes it, the smallest such
span and of those the last given back. a heap uses only the least of a
grant, so which span a heap is handed, which depends on what other heaps
gave back, never changes what the heap does or counts. nothing is rounded, so no byte of a
span lies past what its holder was granted. when no held span is in range and
the source cuts, the smallest span past the range is cut: its first bytes,
the request rounded to SPAN_ALIGN when the range takes that, are granted and
the rest stays held, so a pool holding large spans serves a smaller request
without going to its source. when a span given back would
take the held bytes past the budget, the spans held longest go back to the
source first, since the next requests take the last given back. a request no
held span fits goes to the source as it is, and so does a span past the
largest bin. a held span keeps what was written to it, so a pool's source is
stale.

| Field | Type | |
| :--- | :--- | :--- |
| `src` | `Source` | where spans come from and go back to |
| `lock` | `std.sync.mutex.Mutex` | covers every field below |
| `bins` | `[POOL_BINS]*Held` | held spans by size, latest given back first |
| `newest` | `*Held` | the span given back last |
| `oldest` | `*Held` | the span held longest |
| `held` | `usize` | bytes in the bins |
| `budget` | `usize` | byte ceiling for `held`, past which the oldest spans go back to the source |

## Functions

### init

```mach
pub fun init(h: *Heap, src: *Source, budget: usize) err[std.allocator.Error]
```

initialize a Heap over a span source

the source is copied into the heap, so the caller's Source may be discarded;
whatever the source's ctx points at must outlive the heap.

| Parameter | |
| :--- | :--- |
| `h` | Heap to initialize |
| `src` | span source the heap draws from |
| `budget` | retained bytes kept whatever the recent demand, 0 for the default |
| **returns** | ok, or `invalid` for a nil heap, a nil source, or a source with no obtain callback |

### allocator

```mach
pub fun allocator(a: *std.allocator.Allocator, h: *Heap) err[std.allocator.Error]
```

wire up an Allocator backed by this Heap

| Parameter | |
| :--- | :--- |
| `a` | Allocator to initialize |
| `h` | initialized Heap (must outlive the Allocator) |
| **returns** | ok, or `invalid` when either pointer is nil |

### allocator_owned

```mach
pub fun allocator_owned(a: *std.allocator.Allocator, h: *Heap) err[std.allocator.Error]
```

wire up an Allocator backed by this Heap for one owner, taking no lock, so
only one thread at a time may call it or anything else on the heap

| Parameter | |
| :--- | :--- |
| `a` | Allocator to initialize |
| `h` | initialized Heap (must outlive the Allocator) |
| **returns** | ok, or `invalid` when either pointer is nil |

### dnit

```mach
pub fun dnit(h: *Heap) err[std.allocator.Error]
```

release every span back to the source and zero the heap state

live blocks are abandoned, so this is a teardown of the whole heap and not a
way to free one allocation. every span is attempted even when one release
fails, and the first failure is what is reported. no thread may be using the
heap meanwhile.

| Parameter | |
| :--- | :--- |
| `h` | Heap to destroy |
| **returns** | ok, or the first refusal of the source |

### trim

```mach
pub fun trim(h: *Heap)
```

release retained spans past the budget and restart the demand from what is in use

| Parameter | |
| :--- | :--- |
| `h` | Heap to trim |

### zallocate_raw

```mach
pub fun zallocate_raw(h: *Heap, size: usize, align: usize) res[ptr, std.allocator.Error]
```

allocate `size` bytes of zeroed memory at `align`

a block carved from a region the source delivered zeroed is returned as is,
so a fresh span costs no write. anything reused is zeroed explicitly.

| Parameter | |
| :--- | :--- |
| `h` | Heap to allocate from |
| `size` | number of bytes (0 returns nil) |
| `align` | alignment in bytes, a power of two |
| **returns** | ptr to zeroed memory, or the refusal |

### live_bytes

```mach
pub fun live_bytes(h: *Heap) usize
```

bytes in live blocks, counted as the class size or payload capacity charged
for each one rather than the size requested. while other threads use the heap
it is a snapshot that may be off by what they move meanwhile

| Parameter | |
| :--- | :--- |
| `h` | Heap to read |
| **returns** | the bytes |

### mapped_bytes

```mach
pub fun mapped_bytes(h: *Heap) usize
```

bytes of the spans obtained from the source and not yet returned, each
counted at the size the heap asked for, never at a larger grant

| Parameter | |
| :--- | :--- |
| `h` | Heap to read |
| **returns** | the bytes |

### peak_mapped_bytes

```mach
pub fun peak_mapped_bytes(h: *Heap) usize
```

high water mark of mapped_bytes over the heap's life

| Parameter | |
| :--- | :--- |
| `h` | Heap to read |
| **returns** | the bytes |

### live_blocks

```mach
pub fun live_blocks(h: *Heap) usize
```

live block count, a snapshot as live_bytes is

| Parameter | |
| :--- | :--- |
| `h` | Heap to read |
| **returns** | the count |

### allocated_blocks

```mach
pub fun allocated_blocks(h: *Heap) usize
```

blocks handed out over the heap's life, never decremented

| Parameter | |
| :--- | :--- |
| `h` | Heap to read |
| **returns** | the count |

### allocated_bytes

```mach
pub fun allocated_bytes(h: *Heap) usize
```

bytes handed out over the heap's life, counted as the class size or payload
capacity charged for each block as live_bytes counts it, never decremented

| Parameter | |
| :--- | :--- |
| `h` | Heap to read |
| **returns** | the bytes |

### check

```mach
pub fun check(h: *Heap) bool
```

verify the heap's own invariants

walks every span the heap holds and checks its header, its position, its
free lists and the accounting totals against what the spans say. intended
for tests and for a caller that suspects heap corruption, while no other
thread uses the heap.

| Parameter | |
| :--- | :--- |
| `h` | Heap to check |
| **returns** | true when every invariant holds |

### native_source

Only where `capability.HAS_PAGES`.

```mach
pub fun native_source(s: *Source)
```

fill in a Source backed by the host's page mapper

spans come from the platform mapper over-mapped and trimmed to SPAN_ALIGN,
and are returned to it whole.

| Parameter | |
| :--- | :--- |
| `s` | Source to initialize |

### linear_source

Only where `$mach.build.arch == $mach.arch.wasm32`.

```mach
pub fun linear_source(s: *Source)
```

fill in a Source over the module's linear memory

spans are whole 64 KiB pages, a multiple of SPAN_ALIGN, grown past the
memory's end with memory.grow and kept for the next span when given back,
since linear memory never shrinks. it reaches no system, so it is a heap's
source on a freestanding module as on wasi

| Parameter | |
| :--- | :--- |
| `s` | Source to initialize |

### allocator_source

```mach
pub fun allocator_source(s: *Source, backing: *std.allocator.Allocator)
```

fill in a Source backed by another allocator

spans are requested at SPAN_ALIGN and zeroed on the way out, so any backing
allocator that honors alignment can host a heap: a fixed buffer, an arena,
the page allocator, or the testing allocator for span-level accounting. a
backing that hands back a span off the SPAN_ALIGN grid gets it straight back
and the request is refused.

over a backing that does not reclaim (`allocator.reclaims` is false), giving
a span back would only spend the backing, so the source cannot release: the
heap keeps its spans, reuses them for any class, and growing past the budget
again takes nothing more from the backing. the backing's retains flag is read
here, so it must be settled before this call.

| Parameter | |
| :--- | :--- |
| `s` | Source to initialize |
| `backing` | allocator spans are drawn from (must outlive the heap) |

### region_source

```mach
pub fun region_source(s: *Source, r: *Region, base: ptr, len: usize)
```

fill in a Source that carves spans from one region of memory

the program states the region, such as a RAM range on bare metal that its
manifest leaves free, and every span comes from it in address order at
SPAN_ALIGN. a span is zeroed on the way out, since the region holds whatever
was there before. the region cannot take a span back, so fn_release is nil
and the heap keeps every span it obtained and reuses it, the way it does over
a backing that does not reclaim. a request the rest of the region cannot
hold is refused.

| Parameter | |
| :--- | :--- |
| `s` | Source to initialize |
| `r` | region state the source keeps (must outlive the heap) |
| `base` | first byte of the region |
| `len` | region length in bytes |

### pool_init

```mach
pub fun pool_init(p: *Pool, src: *Source, budget: usize) err[std.allocator.Error]
```

initialize a Pool over a span source

the source is copied into the pool, and whatever its ctx points at must
outlive the pool. a pool over a source that cannot release holds every span
given back to it, whatever the budget.

| Parameter | |
| :--- | :--- |
| `p` | Pool to initialize |
| `src` | span source the pool draws from |
| `budget` | byte ceiling for held spans, 0 for no ceiling |
| **returns** | ok, or `invalid` for a nil pool, a nil source, or a source with no obtain callback |

### pool_dnit

```mach
pub fun pool_dnit(p: *Pool) err[std.allocator.Error]
```

give every held span back to the source. every heap drawing from the pool
must be torn down first

| Parameter | |
| :--- | :--- |
| `p` | Pool to tear down |
| **returns** | ok, or the first refusal of the source |

### pool_source

```mach
pub fun pool_source(s: *Source, p: *Pool)
```

fill in a Source that draws spans from a pool and gives them back to it

| Parameter | |
| :--- | :--- |
| `s` | Source to initialize |
| `p` | pool the spans are drawn from (must outlive the heap) |

