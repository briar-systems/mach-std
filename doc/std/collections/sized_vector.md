[std](../README.md) / [collections](README.md) / **sized_vector**

# std.collections.sized_vector

resizable dynamic array with a length and capacity of a chosen integer type

`SizedVector[T, S]` is `Vector[T]` with its length and capacity held as `S`,
any unsigned integer type from `u8` to `u512`. the functions have the names,
arguments and outcomes of `vector`'s, so switching between the two is a
change of type. a narrow `S` makes the record smaller: over 64-bit pointers
`SizedVector[i32, u32]` is 24 bytes against `Vector[i32]`'s 32, which counts
where many small vectors are walked together.

a length, capacity or count of the vector, taken or returned, is `S`. an
index is `usize`, as in a `Slice`: it is compared with the length by value,
so it needs no cast and none can truncate it. a slice's size stays `usize`.

the capacity never passes the largest value `S` holds, nor the largest
`usize`, the unit the allocator counts in. a growth past that limit is
refused with `A.Error.overflow`, the refusal `Vector` gives when its length
would wrap, and leaves the vector exactly as it was.

Source: [`src/collections/sized_vector.mach`](../../../src/collections/sized_vector.mach)

Uses types from [`std.allocator`](../allocator.md).

| Type | | |
| :--- | :--- | :--- |
| [`SizedVector`](#sizedvector) | `rec` | resizable vector backed by an Allocator, counting in S |

| Functions | |
| :--- | :--- |
| [`init`](#init) | create an empty vector using the provided allocator |
| [`dnit`](#dnit) | free the backing buffer and reset the vector fields |
| [`is_empty`](#is_empty) | check if the vector is empty |
| [`clear`](#clear) | clear the vector contents but keep allocated capacity |
| [`reserve`](#reserve) | reserve space for additional elements, growing the backing array if necessary |
| [`ensure`](#ensure) | ensure the vector has at least the given capacity, growing if necessary |
| [`push`](#push) | append a value to the vector |
| [`pop`](#pop) | remove and return the last element |
| [`get`](#get) | get a pointer to the element at the given index |
| [`length`](#length) | return the number of elements in the vector |
| [`capacity`](#capacity) | return the number of elements the backing array holds without growing |
| [`truncate`](#truncate) | shorten the vector to its first len elements, keeping the capacity |
| [`set`](#set) | replace the element at the given index |
| [`insert`](#insert) | insert a value at the given index, shifting later elements up by one |
| [`remove`](#remove) | remove and return the element at the given index, shifting later elements down by one |
| [`swap_remove`](#swap_remove) | remove and return the element at the given index, moving the last element into its place |
| [`extend`](#extend) | append a copy of every element of a slice |
| [`items`](#items) | borrow the elements as a slice |
| [`spare`](#spare) | borrow the unused capacity past the last element as a slice |
| [`commit`](#commit) | take the first count slots of the spare capacity in as elements |
| [`shrink`](#shrink) | release the capacity past the last element |

---

## Types

### SizedVector

```mach
pub rec SizedVector[T, S] {
    a:    *std.allocator.Allocator;
    data: *T;
    len:  S;
    cap:  S;
}
```

resizable vector backed by an Allocator, counting in S

| Field | Type | |
| :--- | :--- | :--- |
| `[T]` |  | element type |
| `[S]` |  | unsigned integer type of the length and capacity |
| `a` | `*std.allocator.Allocator` | allocator to use for allocations |
| `data` | `*T` | pointer to the backing array |
| `len` | `S` | number of elements in the vector |
| `cap` | `S` | allocated capacity of the backing array |

## Functions

### init

```mach
pub fun init[T, S](a: *std.allocator.Allocator) SizedVector[T, S]
```

create an empty vector using the provided allocator

an empty vector owns nothing, so the value is relocatable until the first
growth and never fails to construct.

| Parameter | |
| :--- | :--- |
| `a` | allocator to use for allocations |
| **returns** | a new empty SizedVector[T, S] |

### dnit

```mach
pub fun dnit[T, S](vec: *SizedVector[T, S]) err[std.allocator.Error]
```

free the backing buffer and reset the vector fields

the elements are not visited: an element that owns storage is the caller's
to release before this runs.

| Parameter | |
| :--- | :--- |
| `vec` | vector to deinitialize |
| **returns** | ok when the backing buffer was released (or there was none), or the allocator's refusal, in which case the vector is left as it was |

### is_empty

```mach
pub fun is_empty[T, S](vec: *SizedVector[T, S]) bool
```

check if the vector is empty

| Parameter | |
| :--- | :--- |
| **returns** | true if the vector has no elements |

### clear

```mach
pub fun clear[T, S](vec: *SizedVector[T, S])
```

clear the vector contents but keep allocated capacity

| Parameter | |
| :--- | :--- |
| `vec` | vector to clear |

### reserve

```mach
pub fun reserve[T, S](vec: *SizedVector[T, S], additional: S) res[S, std.allocator.Error]
```

reserve space for additional elements, growing the backing array if necessary

a refused growth leaves the vector exactly as it was: the old buffer, length
and capacity stay valid and nothing was moved.

| Parameter | |
| :--- | :--- |
| `vec` | vector to reserve space in |
| `additional` | number of extra elements to reserve space for |
| **returns** | the new capacity, overflow when the length would pass the limit of S or usize, or the allocator's refusal |

### ensure

```mach
pub fun ensure[T, S](vec: *SizedVector[T, S], cap: S) res[S, std.allocator.Error]
```

ensure the vector has at least the given capacity, growing if necessary

| Parameter | |
| :--- | :--- |
| `vec` | vector to ensure capacity for |
| `cap` | minimum capacity to ensure |
| **returns** | the new capacity, overflow past the limit, or the allocator's refusal |

### push

```mach
pub fun push[T, S](vec: *SizedVector[T, S], value: T) res[S, std.allocator.Error]
```

append a value to the vector

the value is copied into the vector's storage. a refused push leaves the
vector unchanged and the value still the caller's.

| Parameter | |
| :--- | :--- |
| `value` | value to append |
| **returns** | the new length, overflow when the vector is at its limit, or the allocator's refusal |

### pop

```mach
pub fun pop[T, S](vec: *SizedVector[T, S]) opt[T]
```

remove and return the last element

the element is copied out and the slot is released; an element that owns
storage is now the caller's to release.

| Parameter | |
| :--- | :--- |
| **returns** | the value, or none when the vector is empty |

### get

```mach
pub fun get[T, S](vec: *SizedVector[T, S], index: usize) opt[*T]
```

get a pointer to the element at the given index

the pointer is into the vector's storage and is invalidated by any growth.

| Parameter | |
| :--- | :--- |
| `index` | element index |
| **returns** | pointer to the element, or none when the index is out of range |

### length

```mach
pub fun length[T, S](vec: *SizedVector[T, S]) S
```

return the number of elements in the vector

| Parameter | |
| :--- | :--- |
| **returns** | number of elements |

### capacity

```mach
pub fun capacity[T, S](vec: *SizedVector[T, S]) S
```

return the number of elements the backing array holds without growing

| Parameter | |
| :--- | :--- |
| **returns** | allocated capacity in elements |

### truncate

```mach
pub fun truncate[T, S](vec: *SizedVector[T, S], len: S) err[VectorError]
```

shorten the vector to its first len elements, keeping the capacity

truncate never grows the vector. the elements past len are not visited: one
that owns storage is the caller's to release, through get or items, before
this runs.

| Parameter | |
| :--- | :--- |
| `len` | the new length, at most the current length |
| **returns** | ok, or bounds when len is past the current length, which changes nothing |

### set

```mach
pub fun set[T, S](vec: *SizedVector[T, S], index: usize, value: T) opt[T]
```

replace the element at the given index

the replaced element is copied out; one that owns storage is now the
caller's to release.

| Parameter | |
| :--- | :--- |
| `index` | element index |
| `value` | value to store |
| **returns** | the replaced element, or none when the index is out of range, in which case nothing was stored and the value is still the caller's |

### insert

```mach
pub fun insert[T, S](vec: *SizedVector[T, S], index: usize, value: T) res[S, VectorError]
```

insert a value at the given index, shifting later elements up by one

an index equal to the length appends. a refused insert leaves the vector
unchanged and the value still the caller's.

| Parameter | |
| :--- | :--- |
| `index` | position the value takes, at most the current length |
| `value` | value to insert |
| **returns** | the new length, bounds when the index is past the length, or alloc when the growth was refused, with overflow at the limit |

### remove

```mach
pub fun remove[T, S](vec: *SizedVector[T, S], index: usize) opt[T]
```

remove and return the element at the given index, shifting later elements
down by one

the element is copied out; one that owns storage is now the caller's to
release.

| Parameter | |
| :--- | :--- |
| `index` | element index |
| **returns** | the removed element, or none when the index is out of range |

### swap_remove

```mach
pub fun swap_remove[T, S](vec: *SizedVector[T, S], index: usize) opt[T]
```

remove and return the element at the given index, moving the last element
into its place

constant time, but the order of the remaining elements is not kept. the
element is copied out; one that owns storage is now the caller's to release.

| Parameter | |
| :--- | :--- |
| `index` | element index |
| **returns** | the removed element, or none when the index is out of range |

### extend

```mach
pub fun extend[T, S](vec: *SizedVector[T, S], items: Slice[T]) res[S, std.allocator.Error]
```

append a copy of every element of a slice

the elements are copied, so an element that owns storage is then held by
both the slice and the vector. the slice may borrow from this vector itself:
it is re-read from the grown buffer. a refused extend leaves the vector
unchanged.

| Parameter | |
| :--- | :--- |
| `items` | elements to append |
| **returns** | the new length, overflow when it would pass the limit, or the allocator's refusal |

### items

```mach
pub fun items[T, S](vec: *SizedVector[T, S]) Slice[T]
```

borrow the elements as a slice

the slice points into the vector's storage and is invalidated by any growth,
shrink, insert or removal.

| Parameter | |
| :--- | :--- |
| **returns** | a slice over the vector's elements |

### spare

```mach
pub fun spare[T, S](vec: *SizedVector[T, S]) Slice[T]
```

borrow the unused capacity past the last element as a slice

its contents are unspecified. writing into it does not change the length:
commit takes the written slots in. the slice is invalidated by any growth,
shrink or insert.

| Parameter | |
| :--- | :--- |
| **returns** | a slice over the slots between the length and the capacity |

### commit

```mach
pub fun commit[T, S](vec: *SizedVector[T, S], count: S) res[S, VectorError]
```

take the first count slots of the spare capacity in as elements

the caller has written those slots, through spare, before this runs.

| Parameter | |
| :--- | :--- |
| `count` | number of spare slots written, at most the spare capacity |
| **returns** | the new length, or bounds when count is past the spare capacity, which changes nothing |

### shrink

```mach
pub fun shrink[T, S](vec: *SizedVector[T, S]) res[S, std.allocator.Error]
```

release the capacity past the last element

over an allocator that never reclaims what it is given back, the capacity is
kept, since releasing it there would only cost fresh bytes on the next
growth. a refused shrink leaves the vector exactly as it was.

| Parameter | |
| :--- | :--- |
| **returns** | the capacity now held, or the allocator's refusal |

