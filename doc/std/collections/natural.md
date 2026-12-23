[std](../README.md) / [collections](README.md) / **natural**

# std.collections.natural

the natural order, equality and hash of a type, resolved at compile time

every collection that orders or hashes its elements reads this module rather
than carrying its own notion, so `sort`, `Heap`, `Map` and `Set` agree on what
"less than" and "equal" mean for a `T`. each operation is a generic whose body
is decided per instantiation: an integer or float compares with the operator,
a `str` compares by content, and a record compares lexicographically over its
fields in declaration order, descending into nested records. nothing here is a
function value, so the compare a collection emits is the operator itself, not
a call through a pointer.

WHAT HAS A NATURAL ORDER. integers and floats (by `<`, so a NaN is unordered
and a sort over NaNs has an unspecified but bounded result), `str` (by
`str_compare`, and equality by `str_equals`), and records whose fields all
classify under `std.derive`'s contract: scalars and nested records. a record
is ordered by its first differing field, so a caller that wants "by priority,
then by id" declares the fields in that order. a union, a tag, an array, a
vector or a `^` secret field is refused at compile time with `derive.check`'s
message. any other pointer type is refused here: address order is a choice,
and a caller who wants it says so through a comparator.

`str` IS `*char`. the type comparison cannot tell them apart, so a `*char`
element is compared and hashed by the string it points at. a record field of
type `str` is a pointer field and falls to `derive.check`'s refusal, which is
the same rule `derive.eq` and `derive.hash` apply.

THE HASH. a scalar is encoded as all of its 64-bit words, low end first, so an
integer of up to 64 bits is one word and no bit of a wider one is dropped. one
word is spread by a wide multiply whose two halves are folded together, and
several are folded into one first; a string is folded sixteen bytes at a time by wyhash's wide
multiply; a record folds each scalar field's words in declaration order, so a
nested record contributes exactly what a flattened one would. two values that
are `eq` hash alike. the hash is not stable across std versions and is not a
cryptographic one.

THE KEYED HASH. `hash_keyed` runs the same encoding, the little-endian words
of each scalar and a string's bytes, through SipHash-2-4 under a caller's key
(`std.crypto.hash.siphash`). it is for keys an untrusted peer can choose,
where the unkeyed mixer lets the peer precompute collisions.

Source: [`src/collections/natural.mach`](../../../src/collections/natural.mach)

Uses types from [`std.crypto.hash.siphash`](../crypto/hash/siphash.md).

| Functions | |
| :--- | :--- |
| [`less`](#less) | the natural strict order of `T` |
| [`eq`](#eq) | the natural equality of `T` |
| [`hash`](#hash) | the natural hash of `T` |
| [`hash_keyed`](#hash_keyed) | the natural hash of `T` under a SipHash key |
| [`hash_str`](#hash_str) | hash a NUL-terminated string sixteen bytes at a time, in one pass |

---

## Functions

### less

```mach
#[inline("always")]
pub fun less[T](a: *T, b: *T) bool
```

the natural strict order of `T`

| Parameter | |
| :--- | :--- |
| `[T]` | the element type |
| `a` | left operand |
| `b` | right operand |
| **returns** | true when `a` sorts before `b` |

### eq

```mach
#[inline("always")]
pub fun eq[T](a: *T, b: *T) bool
```

the natural equality of `T`

| Parameter | |
| :--- | :--- |
| `[T]` | the element type |
| `a` | left operand |
| `b` | right operand |
| **returns** | true when `a` and `b` are equal |

### hash

```mach
#[inline("always")]
pub fun hash[T](v: *T) u64
```

the natural hash of `T`

| Parameter | |
| :--- | :--- |
| `[T]` | the element type |
| `v` | the value to hash |
| **returns** | a 64-bit hash, equal for values that are `eq` |

### hash_keyed

```mach
pub fun hash_keyed[T](key: std.crypto.hash.siphash.Key, v: *T) u64
```

the natural hash of `T` under a SipHash key

equal for values that are `eq` under one key, and unpredictable without it.

| Parameter | |
| :--- | :--- |
| `[T]` | the element type |
| `key` | the SipHash key |
| `v` | the value to hash |
| **returns** | a 64-bit hash |

### hash_str

```mach
pub fun hash_str(s: str) u64
```

hash a NUL-terminated string sixteen bytes at a time, in one pass

wyhash's shape: each sixteen bytes from the string's start are two
little-endian words folded into the state by one wide multiply, the bytes
after the last whole sixteen are two words zero above the terminator, and the
length folds into the final multiply, so `"a"` and a padded word are distinct.
the string is measured as it is read, a word at a time by `word_at`. a nil
string hashes as the empty one, matching `str_equals`.

| Parameter | |
| :--- | :--- |
| `s` | the string |
| **returns** | the hash |

