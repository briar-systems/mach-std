[std](../README.md) / [collections](README.md) / **index**

# std.collections.index

hashes over the positions of a list the caller owns

an index of length n covers positions 0 to n - 1 of the list, and the caller
changes the two together: push to both, truncate both, swap_remove from both.
it never sees a key. a lookup hands back each position whose hash matches,
and the caller compares the entry there with what it looks for, so a key may
be stored in the entry, computed from it or live somewhere else entirely:

    var it: index.Cursor = index.find(?ix, hash);
    var at: usize        = 0;
    for (index.next(?ix, ?it, ?at)) {
        if (same(?list.data[at], wanted)) { ret opt[usize].some{at}; }
    }

WHICH TO USE. `Map` finds a value by its key and removes in any order.
`OrderedMap` is a list of entries found by key, for a walk in insertion order
or an entry named by its position. an `Index` is for the list an `OrderedMap`
does not fit: a key that is not a stored value of its own, several entries
under one key, or a hash or equality of the caller's.

NEWEST FIRST. positions with equal hashes are found from the highest down, so
an entry pushed over an older one of the same key hides it, and a truncate
past the newer one finds the older again.

THE TABLE. one buffer of `cap` slots, a power of two. a slot serves two
unrelated ends: slot `i` holds the hash of position `i` and the next lower
position of the same chain, and the head of chain `i`. every chain runs from
its highest position down, so the last position is always the head of its
chain, which is what makes a truncate a store for each position dropped.

Source: [`src/collections/index.mach`](../../../src/collections/index.mach)

Uses types from [`std.allocator`](../allocator.md).

| Type | | |
| :--- | :--- | :--- |
| [`Index`](#index) | `rec` | hashes over the positions of a list |
| [`Cursor`](#cursor) | `rec` | a walk over the positions whose hash matches one |

| Functions | |
| :--- | :--- |
| [`init`](#init) | create an empty index |
| [`dnit`](#dnit) | free the table and reset the index |
| [`length`](#length) | return the number of positions indexed |
| [`is_empty`](#is_empty) | check if the index covers no position |
| [`clear`](#clear) | forget every position but keep the table |
| [`reserve`](#reserve) | make room for further positions |
| [`push`](#push) | index the next position, the one at the index's length |
| [`find`](#find) | begin a walk over the positions a hash may be at |
| [`next`](#next) | advance to the next position the hash may be at |
| [`truncate`](#truncate) | forget every position from `len` on, keeping the table |
| [`swap_remove`](#swap_remove) | forget one position, the last one taking its number |
| [`clone`](#clone) | a copy of the index on another allocator, without rehashing |

---

## Types

### Index

```mach
pub rec Index {
    alloc: *std.allocator.Allocator;
    slots: *Slot;
    len:   usize;
    cap:   usize;
}
```

hashes over the positions of a list

| Field | Type | |
| :--- | :--- | :--- |
| `alloc` | `*std.allocator.Allocator` | allocator for the table |
| `slots` | `*Slot` | the table |
| `len` | `usize` | number of positions indexed |
| `cap` | `usize` | number of slots, a power of two or zero |

### Cursor

```mach
pub rec Cursor {
    hash: u32;
    at:   u32;
}
```

a walk over the positions whose hash matches one

| Field | Type | |
| :--- | :--- | :--- |
| `hash` | `u32` | the hash looked for, as the table keeps it |
| `at` | `u32` | the next position to look at, or `NONE` |

## Functions

### init

```mach
pub fun init(alloc: *std.allocator.Allocator) Index
```

create an empty index

an empty index owns nothing until the first growth.

| Parameter | |
| :--- | :--- |
| `alloc` | allocator to use for the table |
| **returns** | a new empty Index |

### dnit

```mach
pub fun dnit(ix: *Index) err[std.allocator.Error]
```

free the table and reset the index

| Parameter | |
| :--- | :--- |
| `ix` | the index |
| **returns** | ok when the table was released (or there was none), or the allocator's refusal, in which case the index is left as it was |

### length

```mach
pub fun length(ix: *Index) usize
```

return the number of positions indexed

| Parameter | |
| :--- | :--- |
| `ix` | the index |
| **returns** | number of positions |

### is_empty

```mach
pub fun is_empty(ix: *Index) bool
```

check if the index covers no position

| Parameter | |
| :--- | :--- |
| `ix` | the index |
| **returns** | true if the index is empty |

### clear

```mach
pub fun clear(ix: *Index)
```

forget every position but keep the table

| Parameter | |
| :--- | :--- |
| `ix` | the index |

### reserve

```mach
pub fun reserve(ix: *Index, additional: usize) res[usize, std.allocator.Error]
```

make room for further positions

after it the next `additional` pushes cannot be refused. a refusal leaves
the index unchanged.

| Parameter | |
| :--- | :--- |
| `ix` | the index |
| `additional` | number of positions to make room for |
| **returns** | the capacity, the allocator's refusal, or overflow past 2^31 positions |

### push

```mach
pub fun push(ix: *Index, hash: u64) res[usize, std.allocator.Error]
```

index the next position, the one at the index's length

nothing is replaced: earlier positions of the same hash stay, and are found
after this one. push the entry to the list first and the hash second, and a
refusal here leaves an entry to take back off the list. or `reserve` first.

| Parameter | |
| :--- | :--- |
| `ix` | the index |
| `hash` | the hash of the entry at that position, which need not be well spread |
| **returns** | the new length, or a refusal as `reserve` gives it, which leaves the index unchanged |

### find

```mach
#[inline("always")]
pub fun find(ix: *Index, hash: u64) Cursor
```

begin a walk over the positions a hash may be at

any change to the index ends the walk.

| Parameter | |
| :--- | :--- |
| `ix` | the index |
| `hash` | the hash to look for, computed as the one pushed was |
| **returns** | a cursor before the highest matching position |

### next

```mach
#[inline("always")]
pub fun next(ix: *Index, it: *Cursor, out: *usize) bool
```

advance to the next position the hash may be at

every position pushed with the hash is yielded. another may be too, since
part of the hash is kept, so the caller always compares the entry.

| Parameter | |
| :--- | :--- |
| `ix` | the index |
| `it` | the cursor, advanced past the position yielded |
| `out` | set to the position |
| **returns** | true with `out` set, or false when the walk is over |

### truncate

```mach
pub fun truncate(ix: *Index, len: usize) bool
```

forget every position from `len` on, keeping the table

costs a step for each position dropped, and hashes and compares nothing.

| Parameter | |
| :--- | :--- |
| `ix` | the index |
| `len` | the new length, at most the current length |
| **returns** | false when `len` is past the current length, which changes nothing |

### swap_remove

```mach
pub fun swap_remove(ix: *Index, at: usize) bool
```

forget one position, the last one taking its number

what `vector.swap_remove` does to the list, which the caller does with it.
the moved position is found in the order of its new number.

| Parameter | |
| :--- | :--- |
| `ix` | the index |
| `at` | the position to forget |
| **returns** | false when `at` is not indexed, which changes nothing |

### clone

```mach
pub fun clone(ix: *Index, alloc: *std.allocator.Allocator) res[Index, std.allocator.Error]
```

a copy of the index on another allocator, without rehashing

| Parameter | |
| :--- | :--- |
| `ix` | the index |
| `alloc` | allocator for the copy's table |
| **returns** | the copy, or the allocator's refusal |

