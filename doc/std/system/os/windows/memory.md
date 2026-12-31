[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **memory**

# std.system.os.windows.memory

pages: allocation, reservation, protection, locking and file mappings

Source: [`src/system/os/windows/memory.mach`](../../../../../src/system/os/windows/memory.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Functions | |
| :--- | :--- |
| [`allocate`](#allocate) | commit size bytes of fresh zero-filled read-write pages |
| [`allocate_aligned`](#allocate_aligned) | allocate pages aligned to align |
| [`deallocate`](#deallocate) | release pages allocate returned |
| [`grow`](#grow) | grow a mapping in place by committing its reservation past it, never moved |
| [`reserve`](#reserve) | reserve address space with nothing committed, for commit to make usable a piece at a time |
| [`commit`](#commit) | commit reserved pages read-write, charged against the commit limit |
| [`map_guarded`](#map_guarded) | map storage for secret-welded data: span bytes between two reserved, uncommitted guard pages, page aligned and zero-filled |
| [`map_secret`](#map_secret) | map_guarded with the span locked in memory |
| [`reallocate`](#reallocate) | move an allocation into fresh pages of a new size, copying what fits |
| [`heap_region_base`](#heap_region_base) | the current end of the heap region, reserving the region on first use |
| [`heap_region_extend`](#heap_region_extend) | commit the heap region up to addr |
| [`protect`](#protect) | change the protection of a range of pages |
| [`memory_status`](#memory_status) | read how much memory this process may use |
| [`lock`](#lock) | keep a range of pages resident with VirtualLock, growing the process working set when the default quota is reached |
| [`unlock`](#unlock) | release a range lock took |
| [`advise`](#advise) | accept a memory usage hint, which windows does not act on |
| [`page_size`](#page_size) | the page size, a fixed 4096 |
| [`map_alignment`](#map_alignment) | the alignment map_file requires of an offset, the 64 KiB allocation granularity MapViewOfFile demands |
| [`map_file`](#map_file) | map a file descriptor into memory via CreateFileMapping + MapViewOfFile |
| [`sync_file`](#sync_file) | flush a memory-mapped region to its backing file via FlushViewOfFile |
| [`unmap_file`](#unmap_file) | unmap a view map_file returned |

---

## Functions

### allocate

```mach
pub fun allocate(size: usize) ptr
```

commit size bytes of fresh zero-filled read-write pages

| Parameter | |
| :--- | :--- |
| `size` | the byte count, rounded up to whole pages by the system |
| **returns** | the pages, released with deallocate, or nil when size is 0 or the system refuses |

### allocate_aligned

```mach
pub fun allocate_aligned(size: usize, align: usize) ptr
```

allocate pages aligned to align. VirtualAlloc guarantees 64 KiB alignment,
so alignments past 65536 are refused because VirtualFree releases whole

| Parameter | |
| :--- | :--- |
| `size` | bytes to allocate, 0 returns nil |
| `align` | alignment in bytes, a power of two at most 65536 |
| **returns** | the aligned pages, released with deallocate, or nil on failure |

### deallocate

```mach
pub fun deallocate(p: ptr, size: usize) i64
```

release pages allocate returned

| Parameter | |
| :--- | :--- |
| `p` | the start allocate returned, or nil to do nothing |
| `size` | the size allocate was given, 0 to do nothing |
| **returns** | 0, or a negative native code |

### grow

```mach
pub fun grow(p: ptr, size: usize, new_size: usize, align: usize) ptr
```

grow a mapping in place by committing its reservation past it, never moved

the reservation allocate made has no record but the system's, so VirtualQuery
bounds it

| Parameter | |
| :--- | :--- |
| `p` | the mapping |
| `size` | its size, whole pages |
| `new_size` | the size wanted, whole pages and larger than size |
| `align` | the alignment a moved start would keep, unused |
| **returns** | p when grown, or nil with the mapping untouched |

### reserve

```mach
pub fun reserve(size: usize) ptr
```

reserve address space with nothing committed, for commit to make usable a
piece at a time

| Parameter | |
| :--- | :--- |
| `size` | the byte count, rounded up to whole pages by the system |
| **returns** | the reservation, released whole with deallocate, or nil when size is 0 or the system refuses |

### commit

```mach
pub fun commit(p: ptr, size: usize) i64
```

commit reserved pages read-write, charged against the commit limit

| Parameter | |
| :--- | :--- |
| `p` | page-aligned start inside a reservation |
| `size` | bytes to commit |
| **returns** | 0, or a negative native code |

### map_guarded

```mach
pub fun map_guarded(span: usize, page: usize, out: *ptr) i64
```

map storage for secret-welded data: span bytes between two reserved,
uncommitted guard pages, page aligned and zero-filled

| Parameter | |
| :--- | :--- |
| `span` | usable bytes, a nonzero multiple of page |
| `page` | the page size |
| `out` | receives the first usable byte, one page past the reservation's start |
| **returns** | 0, or the negated errno of the step that failed, with nothing mapped |

### map_secret

```mach
pub fun map_secret(span: usize, page: usize, out: *ptr, locking: *bool) i64
```

map_guarded with the span locked in memory

VirtualLock keeps the span resident within the process's minimum working
set, growing it when needed, and a refused lock is reported as one

| Parameter | |
| :--- | :--- |
| `span` | usable bytes, a nonzero multiple of page |
| `page` | the page size |
| `out` | receives the first usable byte, one page past the reservation's start |
| `locking` | set when the failure was the system refusing to lock the span |
| **returns** | 0, or the negated errno of the step that failed, with nothing mapped |

### reallocate

```mach
pub fun reallocate(p: ptr, old_size: usize, new_size: usize) ptr
```

move an allocation into fresh pages of a new size, copying what fits

| Parameter | |
| :--- | :--- |
| `p` | the allocation, or nil to allocate new_size bytes |
| `old_size` | its size |
| `new_size` | the size wanted, 0 to release p |
| **returns** | the new allocation, nil when new_size is 0 and p was released, or nil when the system refuses, leaving p allocated |

### heap_region_base

```mach
pub fun heap_region_base() usize
```

the current end of the heap region, reserving the region on first use

| Parameter | |
| :--- | :--- |
| **returns** | the end of the committed region, or 0 when the reservation is refused |

### heap_region_extend

```mach
pub fun heap_region_extend(addr: usize) usize
```

commit the heap region up to addr

| Parameter | |
| :--- | :--- |
| `addr` | the new end wanted |
| **returns** | the end after the call, unchanged when addr is not past it, lies beyond the reservation or cannot be committed, or 0 when there is no region |

### protect

```mach
pub fun protect(p: ptr, size: usize, prot: u32) i64
```

change the protection of a range of pages

| Parameter | |
| :--- | :--- |
| `p` | the first page |
| `size` | the byte count |
| `prot` | PROT_READ, PROT_WRITE and PROT_EXEC combined, or PROT_NONE |
| **returns** | 0, or a negative native code |

### memory_status

```mach
pub fun memory_status(out: *std.system.os.shared.MemoryStatus) i64
```

read how much memory this process may use

the machine's memory bounds it, and so does what the page files leave to commit,
since windows refuses an allocation it could not back. a job may bound its
processes further, as a container does. a job tells its limits and not what its
processes use, so against them only this process's own memory is counted

| Parameter | |
| :--- | :--- |
| `out` | filled with the limit and what is available under it |
| **returns** | 0, or a negative native code |

### lock

```mach
pub fun lock(p: ptr, size: usize) i64
```

keep a range of pages resident with VirtualLock, growing the process working
set when the default quota is reached

| Parameter | |
| :--- | :--- |
| `p` | the first byte of the range |
| `size` | bytes in the range |
| **returns** | 0, or a negative native code |

### unlock

```mach
pub fun unlock(p: ptr, size: usize) i64
```

release a range lock took

| Parameter | |
| :--- | :--- |
| `p` | the first byte of the range |
| `size` | bytes in the range |
| **returns** | 0, or a negative native code |

### advise

```mach
pub fun advise(p: ptr, size: usize, advice: u32) i64
```

accept a memory usage hint, which windows does not act on

| Parameter | |
| :--- | :--- |
| `p` | the first byte of the range |
| `size` | bytes in the range |
| `advice` | the hint, ignored |
| **returns** | always 0 |

### page_size

```mach
pub fun page_size() usize
```

the page size, a fixed 4096

| Parameter | |
| :--- | :--- |
| **returns** | the size in bytes |

### map_alignment

```mach
pub fun map_alignment() usize
```

the alignment map_file requires of an offset, the 64 KiB allocation granularity
MapViewOfFile demands

| Parameter | |
| :--- | :--- |
| **returns** | the alignment in bytes |

### map_file

```mach
pub fun map_file(fd: i32, offset: usize, size: usize, prot: u32, out: *ptr) i64
```

map a file descriptor into memory via CreateFileMapping + MapViewOfFile

| Parameter | |
| :--- | :--- |
| `fd` | file descriptor to map |
| `offset` | offset into the file, a multiple of map_alignment() |
| `size` | number of bytes to map |
| `prot` | protection flags (PROT_READ, PROT_WRITE, PROT_EXEC) |
| `out` | the mapped region, written only on success |
| **returns** | 0, or a negative native code, EINVAL for a size of 0 |

### sync_file

```mach
pub fun sync_file(p: ptr, size: usize) i64
```

flush a memory-mapped region to its backing file via FlushViewOfFile

| Parameter | |
| :--- | :--- |
| `p` | pointer to the mapped region |
| `size` | size of the region in bytes |
| **returns** | 0 on success, or negative errno |

### unmap_file

```mach
pub fun unmap_file(p: ptr, size: usize) i64
```

unmap a view map_file returned

| Parameter | |
| :--- | :--- |
| `p` | the view |
| `size` | its size, which must not be 0 |
| **returns** | 0, EINVAL for a nil view or a zero size, or a negative native code |

