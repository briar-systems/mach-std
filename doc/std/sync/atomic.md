[std](../README.md) / [sync](README.md) / **atomic**

# std.sync.atomic

atomic operations for lock-free programming

every operation has sequential-consistency ordering and is mirl's own atomic
operation, declared as `#[intrinsic("mirl", "ir", ...)]`: a call is the
operation, the target's instruction or reservation loop where its selection
has one. wasm32 without threads has no second thread to order against, and
mirl lowers each to the plain access there.

riscv32's A extension is one word wide. with Zacas, whose amocas.d compares
and swaps two words, every 64-bit operation is a compare-and-exchange loop.
without it every 64-bit operation runs under one of a table of word
spinlocks, picked by the target's address and taken and released with word
atomics, which order the plain accesses between them.

the word operations (load_word and the rest, on usize) are one native
operation on every target, so they never take a lock. state a signal handler
touches must be word-sized and use them: a 64-bit operation that takes a lock
its own thread already holds would spin forever.

the 32-bit operations (load_u32 and the rest) are one native operation on every
target too. a u32 is what a thread sleeps on (thread_wait of std.system.os).

Source: [`src/sync/atomic.mach`](../../../src/sync/atomic.mach)

| Functions | |
| :--- | :--- |
| [`load`](#load) | atomic 64-bit load with sequential consistency |
| [`store`](#store) | atomic 64-bit store with sequential consistency |
| [`cas`](#cas) | atomic compare-and-swap if *ptr == *expected, stores desired and returns true |
| [`fetch_add`](#fetch_add) | atomic fetch-and-add |
| [`fetch_sub`](#fetch_sub) | atomic fetch-and-subtract |
| [`exchange`](#exchange) | atomic exchange |
| [`load_word`](#load_word) | atomic word load with sequential consistency |
| [`store_word`](#store_word) | atomic word store with sequential consistency |
| [`cas_word`](#cas_word) | atomic word compare-and-swap, as cas |
| [`fetch_add_word`](#fetch_add_word) | atomic word fetch-and-add, wrapping |
| [`fetch_sub_word`](#fetch_sub_word) | atomic word fetch-and-subtract, wrapping |
| [`exchange_word`](#exchange_word) | atomic word exchange |
| [`load_u32`](#load_u32) | atomic 32-bit load with sequential consistency |
| [`store_u32`](#store_u32) | atomic 32-bit store with sequential consistency |
| [`cas_u32`](#cas_u32) | atomic 32-bit compare-and-swap, as cas |
| [`fetch_add_u32`](#fetch_add_u32) | atomic 32-bit fetch-and-add, wrapping |
| [`fetch_sub_u32`](#fetch_sub_u32) | atomic 32-bit fetch-and-subtract, wrapping |
| [`exchange_u32`](#exchange_u32) | atomic 32-bit exchange |
| [`fence`](#fence) | full memory barrier |
| [`spin_hint`](#spin_hint) | cpu yield hint for spin loops |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `LOCK_FREE_64` | `bool` | `true` where `$mach.build.arch != $mach.arch.riscv32`; `true` where `$mach.build.ext.zacas == 1`; `false` otherwise | whether the 64-bit operations are lock-free |

## Functions

### load

```mach
#[inline("always")]
pub fun load(ptr: *i64) i64
```

atomic 64-bit load with sequential consistency

| Parameter | |
| :--- | :--- |
| `ptr` | address to load from |
| **returns** | loaded value |

### store

```mach
#[inline("always")]
pub fun store(ptr: *i64, v: i64)
```

atomic 64-bit store with sequential consistency

| Parameter | |
| :--- | :--- |
| `ptr` | address to store to |
| `v` | value to store |

### cas

```mach
#[inline("always")]
pub fun cas(ptr: *i64, expected: *i64, desired: i64) bool
```

atomic compare-and-swap
if *ptr == *expected, stores desired and returns true.
otherwise, writes actual value to *expected and returns false.

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic variable |
| `expected` | pointer to expected value (updated on failure) |
| `desired` | value to store on success |
| **returns** | true if the swap succeeded |

### fetch_add

```mach
#[inline("always")]
pub fun fetch_add(ptr: *i64, v: i64) i64
```

atomic fetch-and-add. returns the old value

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic variable |
| `v` | value to add |
| **returns** | previous value |

### fetch_sub

```mach
#[inline("always")]
pub fun fetch_sub(ptr: *i64, v: i64) i64
```

atomic fetch-and-subtract. returns the old value

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic variable |
| `v` | value to subtract |
| **returns** | previous value |

### exchange

```mach
#[inline("always")]
pub fun exchange(ptr: *i64, v: i64) i64
```

atomic exchange. returns the old value

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic variable |
| `v` | new value |
| **returns** | previous value |

### load_word

```mach
#[inline("always")]
pub fun load_word(ptr: *usize) usize
```

atomic word load with sequential consistency

| Parameter | |
| :--- | :--- |
| `ptr` | address to load from |
| **returns** | loaded value |

### store_word

```mach
#[inline("always")]
pub fun store_word(ptr: *usize, v: usize)
```

atomic word store with sequential consistency

| Parameter | |
| :--- | :--- |
| `ptr` | address to store to |
| `v` | value to store |

### cas_word

```mach
#[inline("always")]
pub fun cas_word(ptr: *usize, expected: *usize, desired: usize) bool
```

atomic word compare-and-swap, as cas

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic word |
| `expected` | pointer to expected value (updated on failure) |
| `desired` | value to store on success |
| **returns** | true if the swap succeeded |

### fetch_add_word

```mach
#[inline("always")]
pub fun fetch_add_word(ptr: *usize, v: usize) usize
```

atomic word fetch-and-add, wrapping. returns the old value

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic word |
| `v` | value to add |
| **returns** | previous value |

### fetch_sub_word

```mach
#[inline("always")]
pub fun fetch_sub_word(ptr: *usize, v: usize) usize
```

atomic word fetch-and-subtract, wrapping. returns the old value

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic word |
| `v` | value to subtract |
| **returns** | previous value |

### exchange_word

```mach
#[inline("always")]
pub fun exchange_word(ptr: *usize, v: usize) usize
```

atomic word exchange. returns the old value

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic word |
| `v` | new value |
| **returns** | previous value |

### load_u32

```mach
#[inline("always")]
pub fun load_u32(ptr: *u32) u32
```

atomic 32-bit load with sequential consistency

| Parameter | |
| :--- | :--- |
| `ptr` | address to load from |
| **returns** | loaded value |

### store_u32

```mach
#[inline("always")]
pub fun store_u32(ptr: *u32, v: u32)
```

atomic 32-bit store with sequential consistency

| Parameter | |
| :--- | :--- |
| `ptr` | address to store to |
| `v` | value to store |

### cas_u32

```mach
#[inline("always")]
pub fun cas_u32(ptr: *u32, expected: *u32, desired: u32) bool
```

atomic 32-bit compare-and-swap, as cas

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic 32-bit |
| `expected` | pointer to expected value (updated on failure) |
| `desired` | value to store on success |
| **returns** | true if the swap succeeded |

### fetch_add_u32

```mach
#[inline("always")]
pub fun fetch_add_u32(ptr: *u32, v: u32) u32
```

atomic 32-bit fetch-and-add, wrapping. returns the old value

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic 32-bit |
| `v` | value to add |
| **returns** | previous value |

### fetch_sub_u32

```mach
#[inline("always")]
pub fun fetch_sub_u32(ptr: *u32, v: u32) u32
```

atomic 32-bit fetch-and-subtract, wrapping. returns the old value

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic 32-bit |
| `v` | value to subtract |
| **returns** | previous value |

### exchange_u32

```mach
#[inline("always")]
pub fun exchange_u32(ptr: *u32, v: u32) u32
```

atomic 32-bit exchange. returns the old value

| Parameter | |
| :--- | :--- |
| `ptr` | address of the atomic 32-bit |
| `v` | new value |
| **returns** | previous value |

### fence

```mach
#[inline("always")]
pub fun fence()
```

full memory barrier

### spin_hint

```mach
#[inline("always")]
pub fun spin_hint()
```

cpu yield hint for spin loops

