[std](../README.md) / [collections](README.md) / **ordered_map**

# std.collections.ordered_map

a list of entries found by key, kept in the order they were added

the entries are a `Vector` and an `Index` over it finds one by its key, under
the natural hash and equality of `K` as `Map` does. a walk is a walk of the
list, so output that follows one is the same every run, and an entry can be
named by its position.

WHICH TO USE. `Map` where nothing depends on order and entries come and go: a
removal here either breaks the order (`swap_remove`) or undoes the newest
entries (`truncate`). an `Index` over a list of the caller's own where the
key is not a stored value, several entries share one, or the hash is the
caller's or a peer chooses the keys.

Source: [`src/collections/ordered_map.mach`](../../../src/collections/ordered_map.mach)

Uses types from [`std.allocator`](../allocator.md), [`std.collections.index`](index.md), [`std.collections.vector`](vector.md).

| Type | | |
| :--- | :--- | :--- |
| [`Entry`](#entry) | `rec` | one entry, held in the map's list |
| [`OrderedMap`](#orderedmap) | `rec` | a map that keeps its entries in the order they were added |

| Functions | |
| :--- | :--- |
| [`init`](#init) | create an empty map |
| [`dnit`](#dnit) | free the entries and the index |
| [`length`](#length) | return the number of entries |
| [`is_empty`](#is_empty) | check if the map has no entries |
| [`clear`](#clear) | remove all entries but keep allocated capacity |
| [`reserve`](#reserve) | make room for further entries |
| [`find`](#find) | the position of a key's entry |
| [`get`](#get) | get a pointer to the value associated with a key |
| [`contains`](#contains) | check if the map contains a key |
| [`insert`](#insert) | insert or update a key-value pair |
| [`items`](#items) | the entries in the order they were added |
| [`truncate`](#truncate) | drop the newest entries, down to a length, keeping the capacity |
| [`swap_remove`](#swap_remove) | remove a key's entry, moving the last entry into its place |
| [`clone`](#clone) | a copy of the map on another allocator, without rehashing |

---

## Types

### Entry

```mach
pub rec Entry[K, V] {
    key:   K;
    value: V;
}
```

one entry, held in the map's list

a key changed in place is no longer found by either value.

| Field | Type | |
| :--- | :--- | :--- |
| `key` | `K` | the entry's key |
| `value` | `V` | the entry's value |

### OrderedMap

```mach
pub rec OrderedMap[K, V] {
    entries: std.collections.vector.Vector[Entry[K, V]];
    index:   std.collections.index.Index;
}
```

a map that keeps its entries in the order they were added

| Field | Type | |
| :--- | :--- | :--- |
| `entries` | `std.collections.vector.Vector[Entry[K, V]]` | the entries, each key held once |
| `index` | `std.collections.index.Index` | the hash of each entry's key, by position |

## Functions

### init

```mach
pub fun init[K, V](alloc: *std.allocator.Allocator) OrderedMap[K, V]
```

create an empty map

an empty map owns nothing until the first insert.

| Parameter | |
| :--- | :--- |
| `alloc` | allocator to use for the entries and the index |
| **returns** | a new empty OrderedMap[K, V] |

### dnit

```mach
pub fun dnit[K, V](m: *OrderedMap[K, V]) err[std.allocator.Error]
```

free the entries and the index

entries are not visited: a key or value that owns storage is the caller's to
release before this runs. both are released even when one release fails.

| Parameter | |
| :--- | :--- |
| `m` | the map |
| **returns** | ok when both were released (or there were none), or the first refusal |

### length

```mach
pub fun length[K, V](m: *OrderedMap[K, V]) usize
```

return the number of entries

| Parameter | |
| :--- | :--- |
| `m` | the map |
| **returns** | number of entries |

### is_empty

```mach
pub fun is_empty[K, V](m: *OrderedMap[K, V]) bool
```

check if the map has no entries

| Parameter | |
| :--- | :--- |
| `m` | the map |
| **returns** | true if the map has no entries |

### clear

```mach
pub fun clear[K, V](m: *OrderedMap[K, V])
```

remove all entries but keep allocated capacity

| Parameter | |
| :--- | :--- |
| `m` | the map |

### reserve

```mach
pub fun reserve[K, V](m: *OrderedMap[K, V], additional: usize) err[std.allocator.Error]
```

make room for further entries

after it the next `additional` inserts cannot be refused.

| Parameter | |
| :--- | :--- |
| `m` | the map |
| `additional` | number of entries to make room for |
| **returns** | ok, or the allocator's refusal, which leaves the entries as they were |

### find

```mach
pub fun find[K, V](m: *OrderedMap[K, V], key: *K) opt[usize]
```

the position of a key's entry

it stands until an entry is removed, and names the entry in `items`.

| Parameter | |
| :--- | :--- |
| `m` | the map |
| `key` | pointer to the key to look up |
| **returns** | the position, or none when the key is absent |

### get

```mach
pub fun get[K, V](m: *OrderedMap[K, V], key: *K) opt[*V]
```

get a pointer to the value associated with a key

the pointer is into the map's storage and is invalidated by any growth.

| Parameter | |
| :--- | :--- |
| `m` | the map |
| `key` | pointer to the key to look up |
| **returns** | pointer to the value, or none when the key is absent |

### contains

```mach
pub fun contains[K, V](m: *OrderedMap[K, V], key: *K) bool
```

check if the map contains a key

| Parameter | |
| :--- | :--- |
| `m` | the map |
| `key` | pointer to the key to check |
| **returns** | true if the key exists |

### insert

```mach
pub fun insert[K, V](m: *OrderedMap[K, V], key: K, value: V) res[bool, std.allocator.Error]
```

insert or update a key-value pair

a new key's entry goes last. an existing key keeps its position and its
stored key, and has its value overwritten: a value that owns storage must be
read back with `get` and released by the caller first. a refused growth
leaves the map unchanged.

| Parameter | |
| :--- | :--- |
| `m` | the map |
| `key` | key to insert |
| `value` | value to associate |
| **returns** | true if a new entry was added, false if an existing entry was updated, or the allocator's refusal |

### items

```mach
pub fun items[K, V](m: *OrderedMap[K, V]) Slice[Entry[K, V]]
```

the entries in the order they were added

the slice is of the map's storage and is invalidated by any growth.

| Parameter | |
| :--- | :--- |
| `m` | the map |
| **returns** | the entries |

### truncate

```mach
pub fun truncate[K, V](m: *OrderedMap[K, V], len: usize) bool
```

drop the newest entries, down to a length, keeping the capacity

the entries dropped are not visited: a key or value that owns storage is the
caller's to release, through `items`, before this runs.

| Parameter | |
| :--- | :--- |
| `m` | the map |
| `len` | the new length, at most the current length |
| **returns** | false when `len` is past the current length, which changes nothing |

### swap_remove

```mach
pub fun swap_remove[K, V](m: *OrderedMap[K, V], key: *K) bool
```

remove a key's entry, moving the last entry into its place

the order of the rest is not kept, and the moved entry changes position. a
key or value that owns storage must be read back and released by the caller
first.

| Parameter | |
| :--- | :--- |
| `m` | the map |
| `key` | pointer to the key to remove, which may be the stored one |
| **returns** | true if removed, false if the key was not found |

### clone

```mach
pub fun clone[K, V](m: *OrderedMap[K, V], alloc: *std.allocator.Allocator) res[OrderedMap[K, V], std.allocator.Error]
```

a copy of the map on another allocator, without rehashing

keys and values are copied as they are, in the same order. a refusal leaves
nothing allocated.

| Parameter | |
| :--- | :--- |
| `m` | the map |
| `alloc` | allocator for the copy |
| **returns** | the copy, or the allocator's refusal |

