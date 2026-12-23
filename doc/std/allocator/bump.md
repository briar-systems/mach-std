[std](../README.md) / [allocator](README.md) / **bump**

# std.allocator.bump

bump allocator over page mappings of its own

monotonically advances a pointer through chunks the state maps for itself, so
two states never share a byte. a chunk that runs out is left for a fresh one,
and what remains of the chunk with more room serves the requests after it. a
large request (128 KiB or more) gets a mapping of its own, except one aligned
past the page size, which is bumped like a small one since a mapping is only
page aligned. deallocate releases a mapping of its own and is a no-op for a
bumped block: the chunks are reclaimed only on program exit. use an arena
allocator for bulk-freeable allocation patterns, or a real heap allocator for
general-purpose use. the Allocator it makes sets retains, since bumped memory
is never reused.

Source: [`src/allocator/bump.mach`](../../../src/allocator/bump.mach)

Uses types from [`std.allocator`](../allocator.md).

| Type | | |
| :--- | :--- | :--- |
| [`BumpState`](#bumpstate) | `rec` | bump allocator tracking state, both zero before the first chunk |

| Functions | |
| :--- | :--- |
| [`make`](#make) | initialize a bump-backed Allocator and its BumpState |

---

## Types

### BumpState

```mach
pub rec BumpState {
    current: usize;
    end:     usize;
}
```

bump allocator tracking state, both zero before the first chunk

| Field | Type | |
| :--- | :--- | :--- |
| `current` | `usize` | first byte of the current chunk not yet handed out |
| `end` | `usize` | one past the current chunk's last byte |

## Functions

### make

```mach
pub fun make(a: *std.allocator.Allocator, state: *BumpState) err[std.allocator.Error]
```

initialize a bump-backed Allocator and its BumpState

| Parameter | |
| :--- | :--- |
| `a` | Allocator to initialize |
| `state` | BumpState to initialize (must outlive the Allocator) |
| **returns** | ok, or `invalid` when either pointer is nil |

