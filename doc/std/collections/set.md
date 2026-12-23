[std](../README.md) / [collections](README.md) / **set**

# std.collections.set

hash set backed by Map

`Set[K]` keys by the natural hash and equality of `K`, `SetBy[K]` by stored
functions, and `SetKeyed[K]` by the natural equality of `K` and a hash under
a stored SipHash key, for keys a peer can choose. they behave exactly as
`Map`, `MapBy` and `MapKeyed` do, see `map` for the contract.

Source: [`src/collections/set.mach`](../../../src/collections/set.mach)

Uses types from [`std.allocator`](../allocator.md), [`std.collections.map`](map.md), [`std.crypto.hash.siphash`](../crypto/hash/siphash.md).

| Type | | |
| :--- | :--- | :--- |
| [`Set`](#set) | `rec` | hash set of unique keys by the natural hash and equality of `K` |
| [`SetBy`](#setby) | `rec` | hash set of unique keys by caller-supplied hash and equality functions |
| [`SetKeyed`](#setkeyed) | `rec` | hash set of unique keys by the natural equality of `K` and its natural encoding hashed with SipHash under a stored key |

| Functions | |
| :--- | :--- |
| [`init`](#init) | create an empty set |
| [`init_by`](#init_by) | create an empty set keyed by the given functions |
| [`init_keyed`](#init_keyed) | create an empty set hashed under a SipHash key |
| [`dnit`](#dnit) | free all backing storage and reset the set |
| [`dnit_by`](#dnit_by) | free all backing storage of a `SetBy`, see `dnit` |
| [`dnit_keyed`](#dnit_keyed) | free all backing storage of a `SetKeyed`, see `dnit` |
| [`is_empty`](#is_empty) | check if the set has no entries |
| [`is_empty_by`](#is_empty_by) | check if a `SetBy` has no entries, see `is_empty` |
| [`is_empty_keyed`](#is_empty_keyed) | check if a `SetKeyed` has no entries, see `is_empty` |
| [`length`](#length) | return the number of entries in the set |
| [`length_by`](#length_by) | return the number of entries in a `SetBy`, see `length` |
| [`length_keyed`](#length_keyed) | return the number of entries in a `SetKeyed`, see `length` |
| [`insert`](#insert) | add a key to the set |
| [`insert_by`](#insert_by) | add a key to a `SetBy`, see `insert` |
| [`insert_keyed`](#insert_keyed) | add a key to a `SetKeyed`, see `insert` |
| [`contains`](#contains) | check if the set contains a key |
| [`contains_by`](#contains_by) | check if a `SetBy` contains a key, see `contains` |
| [`contains_keyed`](#contains_keyed) | check if a `SetKeyed` contains a key, see `contains` |
| [`remove`](#remove) | remove a key from the set |
| [`remove_by`](#remove_by) | remove a key from a `SetBy`, see `remove` |
| [`remove_keyed`](#remove_keyed) | remove a key from a `SetKeyed`, see `remove` |
| [`clone`](#clone) | a copy of the set on another allocator, without rehashing, see `map.clone` |
| [`clone_by`](#clone_by) | a copy of a `SetBy` on another allocator, carrying its functions, see `clone` |
| [`clone_keyed`](#clone_keyed) | a copy of a `SetKeyed` on another allocator, under the same key, see `clone` |
| [`iter`](#iter) | begin a walk over the set's keys, see `map.iter` for the walk's rules |
| [`iter_by`](#iter_by) | begin a walk over a `SetBy`'s keys, see `iter` |
| [`iter_keyed`](#iter_keyed) | begin a walk over a `SetKeyed`'s keys, see `iter` |
| [`next`](#next) | advance to the next live key |
| [`next_by`](#next_by) | advance to the next live key of a `SetBy`, see `next` |
| [`next_keyed`](#next_keyed) | advance to the next live key of a `SetKeyed`, see `next` |
| [`clear`](#clear) | remove all entries but keep allocated capacity |
| [`clear_by`](#clear_by) | remove all entries of a `SetBy` but keep allocated capacity, see `clear` |
| [`clear_keyed`](#clear_keyed) | remove all entries of a `SetKeyed` but keep allocated capacity, see `clear` |

---

## Types

### Set

```mach
pub rec Set[K] {
    inner: std.collections.map.Map[K, u8];
}
```

hash set of unique keys by the natural hash and equality of `K`

| Field | Type | |
| :--- | :--- | :--- |
| `inner` | `std.collections.map.Map[K, u8]` | backing hash map with u8 dummy values |

### SetBy

```mach
pub rec SetBy[K] {
    inner: std.collections.map.MapBy[K, u8];
}
```

hash set of unique keys by caller-supplied hash and equality functions

| Field | Type | |
| :--- | :--- | :--- |
| `inner` | `std.collections.map.MapBy[K, u8]` | backing hash map with u8 dummy values |

### SetKeyed

```mach
pub rec SetKeyed[K] {
    inner: std.collections.map.MapKeyed[K, u8];
}
```

hash set of unique keys by the natural equality of `K` and its natural
encoding hashed with SipHash under a stored key

| Field | Type | |
| :--- | :--- | :--- |
| `inner` | `std.collections.map.MapKeyed[K, u8]` | backing hash map with u8 dummy values |

## Functions

### init

```mach
pub fun init[K](alloc: *std.allocator.Allocator) Set[K]
```

create an empty set

| Parameter | |
| :--- | :--- |
| `alloc` | allocator for backing storage |
| **returns** | a new empty Set[K] |

### init_by

```mach
pub fun init_by[K](alloc: *std.allocator.Allocator, hash_fn: fun(*K) u64, eq_fn: fun(*K, *K) bool) SetBy[K]
```

create an empty set keyed by the given functions

| Parameter | |
| :--- | :--- |
| `alloc` | allocator for backing storage |
| `hash_fn` | hash function over a key |
| `eq_fn` | equality function over two keys |
| **returns** | a new empty SetBy[K] |

### init_keyed

```mach
pub fun init_keyed[K](alloc: *std.allocator.Allocator, sip_key: std.crypto.hash.siphash.Key) SetKeyed[K]
```

create an empty set hashed under a SipHash key

draw the key with `siphash.random_key` for a set whose keys a peer can
choose, and keep it private, see `map.init_keyed`.

| Parameter | |
| :--- | :--- |
| `alloc` | allocator for backing storage |
| `sip_key` | the key every hash is taken under |
| **returns** | a new empty SetKeyed[K] |

### dnit

```mach
pub fun dnit[K](s: *Set[K]) err[std.allocator.Error]
```

free all backing storage and reset the set

| Parameter | |
| :--- | :--- |
| `s` | the set |
| **returns** | ok when the backing storage was released, or the first refusal |

### dnit_by

```mach
pub fun dnit_by[K](s: *SetBy[K]) err[std.allocator.Error]
```

free all backing storage of a `SetBy`, see `dnit`

### dnit_keyed

```mach
pub fun dnit_keyed[K](s: *SetKeyed[K]) err[std.allocator.Error]
```

free all backing storage of a `SetKeyed`, see `dnit`

### is_empty

```mach
pub fun is_empty[K](s: *Set[K]) bool
```

check if the set has no entries

| Parameter | |
| :--- | :--- |
| `s` | the set |
| **returns** | true if the set is empty |

### is_empty_by

```mach
pub fun is_empty_by[K](s: *SetBy[K]) bool
```

check if a `SetBy` has no entries, see `is_empty`

### is_empty_keyed

```mach
pub fun is_empty_keyed[K](s: *SetKeyed[K]) bool
```

check if a `SetKeyed` has no entries, see `is_empty`

### length

```mach
pub fun length[K](s: *Set[K]) usize
```

return the number of entries in the set

| Parameter | |
| :--- | :--- |
| `s` | the set |
| **returns** | number of entries |

### length_by

```mach
pub fun length_by[K](s: *SetBy[K]) usize
```

return the number of entries in a `SetBy`, see `length`

### length_keyed

```mach
pub fun length_keyed[K](s: *SetKeyed[K]) usize
```

return the number of entries in a `SetKeyed`, see `length`

### insert

```mach
pub fun insert[K](s: *Set[K], key: K) res[bool, std.allocator.Error]
```

add a key to the set

| Parameter | |
| :--- | :--- |
| `s` | the set |
| `key` | key to insert |
| **returns** | true if the key was new, false if it already existed, or the allocator's refusal |

### insert_by

```mach
pub fun insert_by[K](s: *SetBy[K], key: K) res[bool, std.allocator.Error]
```

add a key to a `SetBy`, see `insert`

### insert_keyed

```mach
pub fun insert_keyed[K](s: *SetKeyed[K], key: K) res[bool, std.allocator.Error]
```

add a key to a `SetKeyed`, see `insert`

### contains

```mach
pub fun contains[K](s: *Set[K], key: *K) bool
```

check if the set contains a key

| Parameter | |
| :--- | :--- |
| `s` | the set |
| `key` | pointer to the key to check |
| **returns** | true if the key exists |

### contains_by

```mach
pub fun contains_by[K](s: *SetBy[K], key: *K) bool
```

check if a `SetBy` contains a key, see `contains`

### contains_keyed

```mach
pub fun contains_keyed[K](s: *SetKeyed[K], key: *K) bool
```

check if a `SetKeyed` contains a key, see `contains`

### remove

```mach
pub fun remove[K](s: *Set[K], key: *K) bool
```

remove a key from the set

| Parameter | |
| :--- | :--- |
| `s` | the set |
| `key` | pointer to the key to remove |
| **returns** | true if removed, false if the key was not found |

### remove_by

```mach
pub fun remove_by[K](s: *SetBy[K], key: *K) bool
```

remove a key from a `SetBy`, see `remove`

### remove_keyed

```mach
pub fun remove_keyed[K](s: *SetKeyed[K], key: *K) bool
```

remove a key from a `SetKeyed`, see `remove`

### clone

```mach
pub fun clone[K](s: *Set[K], alloc: *std.allocator.Allocator) res[Set[K], std.allocator.Error]
```

a copy of the set on another allocator, without rehashing, see `map.clone`

| Parameter | |
| :--- | :--- |
| `s` | the set |
| `alloc` | allocator for the copy's backing storage |
| **returns** | the copy, or the allocator's refusal |

### clone_by

```mach
pub fun clone_by[K](s: *SetBy[K], alloc: *std.allocator.Allocator) res[SetBy[K], std.allocator.Error]
```

a copy of a `SetBy` on another allocator, carrying its functions, see `clone`

### clone_keyed

```mach
pub fun clone_keyed[K](s: *SetKeyed[K], alloc: *std.allocator.Allocator) res[SetKeyed[K], std.allocator.Error]
```

a copy of a `SetKeyed` on another allocator, under the same key, see `clone`

### iter

```mach
pub fun iter[K](s: *Set[K]) std.collections.map.Iter
```

begin a walk over the set's keys, see `map.iter` for the walk's rules

| Parameter | |
| :--- | :--- |
| `s` | the set |
| **returns** | a cursor at the first slot |

### iter_by

```mach
pub fun iter_by[K](s: *SetBy[K]) std.collections.map.Iter
```

begin a walk over a `SetBy`'s keys, see `iter`

### iter_keyed

```mach
pub fun iter_keyed[K](s: *SetKeyed[K]) std.collections.map.Iter
```

begin a walk over a `SetKeyed`'s keys, see `iter`

### next

```mach
pub fun next[K](s: *Set[K], it: *std.collections.map.Iter, out: **K) bool
```

advance to the next live key

| Parameter | |
| :--- | :--- |
| `s` | the set |
| `it` | the cursor, advanced past the key yielded |
| `out` | filled with a pointer to the key, into the set's storage |
| **returns** | true with `out` filled, or false when the walk is over |

### next_by

```mach
pub fun next_by[K](s: *SetBy[K], it: *std.collections.map.Iter, out: **K) bool
```

advance to the next live key of a `SetBy`, see `next`

### next_keyed

```mach
pub fun next_keyed[K](s: *SetKeyed[K], it: *std.collections.map.Iter, out: **K) bool
```

advance to the next live key of a `SetKeyed`, see `next`

### clear

```mach
pub fun clear[K](s: *Set[K])
```

remove all entries but keep allocated capacity

| Parameter | |
| :--- | :--- |
| `s` | the set |

### clear_by

```mach
pub fun clear_by[K](s: *SetBy[K])
```

remove all entries of a `SetBy` but keep allocated capacity, see `clear`

### clear_keyed

```mach
pub fun clear_keyed[K](s: *SetKeyed[K])
```

remove all entries of a `SetKeyed` but keep allocated capacity, see `clear`

