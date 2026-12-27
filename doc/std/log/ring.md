[std](../README.md) / [log](README.md) / **ring**

# std.log.ring

records of any length in a ring of bytes, first in first out

a record is stored as its length and its bytes, which go on from the start of
the ring where they reach its end. nothing here locks

Source: [`src/log/ring.mach`](../../../src/log/ring.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Ring`](#ring) | `rec` | a queue of records in caller-owned bytes, which must outlive it |

| Functions | |
| :--- | :--- |
| [`make`](#make) | an empty ring |
| [`fits`](#fits) | whether a record can be put |
| [`put`](#put) | add a record behind the others |
| [`front`](#front) | the length of the oldest record |
| [`take`](#take) | remove the oldest record |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `OVERHEAD` | `usize` | `$size_of(usize)` | bytes a record takes in a ring beside its own |

## Types

### Ring

```mach
pub rec Ring {
    data:  *u8;
    cap:   usize;
    head:  usize;
    used:  usize;
    count: usize;
}
```

a queue of records in caller-owned bytes, which must outlive it

| Field | Type | |
| :--- | :--- | :--- |
| `data` | `*u8` | the bytes records are stored in |
| `cap` | `usize` | how many there are |
| `head` | `usize` | where the oldest record starts |
| `used` | `usize` | bytes the records take, each with its OVERHEAD |
| `count` | `usize` | how many records there are |

## Functions

### make

```mach
pub fun make(data: *u8, cap: usize) Ring
```

an empty ring

| Parameter | |
| :--- | :--- |
| `data` | the bytes to store records in |
| `cap` | how many there are |
| **returns** | the ring |

### fits

```mach
pub fun fits(ring: *Ring, len: usize) bool
```

whether a record can be put

| Parameter | |
| :--- | :--- |
| `ring` | the ring |
| `len` | the record's bytes |
| **returns** | true when put may be called for it |

### put

```mach
pub fun put(ring: *Ring, data: *u8, len: usize)
```

add a record behind the others

| Parameter | |
| :--- | :--- |
| `ring` | the ring, which the record fits |
| `data` | the record's bytes, copied |
| `len` | how many |

### front

```mach
pub fun front(ring: *Ring) usize
```

the length of the oldest record

| Parameter | |
| :--- | :--- |
| `ring` | the ring, which is not empty |
| **returns** | the record's bytes |

### take

```mach
pub fun take(ring: *Ring, data: *u8)
```

remove the oldest record

| Parameter | |
| :--- | :--- |
| `ring` | the ring, which is not empty |
| `data` | receives the record's bytes, as many as front tells |

