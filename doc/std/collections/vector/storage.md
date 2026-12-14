[std](../../README.md) / [collections](../README.md) / [vector](README.md) / **storage**

# std.collections.vector.storage

backing-array steps shared by the vector types

each step works in element counts of `usize`, the unit the allocator takes. a
vector converts its own length and capacity on the way in and holds its
capacity to a limit it can represent.

Source: [`src/collections/vector/storage.mach`](../../../../src/collections/vector/storage.mach)

Uses types from [`std.allocator`](../../allocator.md).

| Functions | |
| :--- | :--- |
| [`capacity_for`](#capacity_for) | the capacity a growth to at least required elements takes |
| [`regrow`](#regrow) | grow a backing array to new_cap elements, moving what it holds |
| [`refit`](#refit) | shrink a backing array to len elements, releasing it when len is 0 |
| [`own_offset`](#own_offset) | where a slice starts within a backing array, if it borrows from it |

---

## Functions

### capacity_for

```mach
pub fun capacity_for(cap: usize, required: usize, limit: usize) usize
```

the capacity a growth to at least required elements takes

the capacity doubles from cap, or from 8 when empty, until it holds required.
a doubling that wraps `usize` takes required instead, and one past limit
stops at limit, so a vector near its limit grows to the limit in one step.

| Parameter | |
| :--- | :--- |
| `cap` | the current capacity |
| `required` | the element count the growth must hold, more than cap and at most limit |
| `limit` | the largest capacity the vector can represent |
| **returns** | the new capacity, at least required and at most limit |

### regrow

```mach
pub fun regrow[T](a: *std.allocator.Allocator, data: *T, cap: usize, new_cap: usize) res[*T, std.allocator.Error]
```

grow a backing array to new_cap elements, moving what it holds

a first growth has nothing to move, so it is one direct allocation. a refused
growth leaves the old array as it was.

| Parameter | |
| :--- | :--- |
| `a` | the allocator the array came from |
| `data` | the backing array, nil when cap is 0 |
| `cap` | the array's capacity in elements |
| `new_cap` | the capacity to grow to, more than cap |
| **returns** | the grown array, or the allocator's refusal |

### refit

```mach
pub fun refit[T](a: *std.allocator.Allocator, data: *T, cap: usize, len: usize) res[*T, std.allocator.Error]
```

shrink a backing array to len elements, releasing it when len is 0

a refused shrink leaves the array as it was.

| Parameter | |
| :--- | :--- |
| `a` | the allocator the array came from |
| `data` | the backing array |
| `cap` | the array's capacity in elements, more than len |
| `len` | the elements to keep |
| **returns** | the shrunk array, nil when released, or the allocator's refusal |

### own_offset

```mach
pub fun own_offset[T](data: *T, cap: usize, items: Slice[T]) opt[usize]
```

where a slice starts within a backing array, if it borrows from it

a growth moves the array, so a slice into it must be re-read from the grown
array at this offset.

| Parameter | |
| :--- | :--- |
| `data` | the backing array |
| `cap` | the array's capacity in elements |
| `items` | the slice to locate |
| **returns** | the element offset of items within the array, or none when it lies outside it or T has no size |

