[std](../README.md) / [text](README.md) / **string**

# std.text.string

owned null-terminated string helpers over the allocator

these helpers copy text into a null-terminated `str` on a caller-supplied
allocator, and str_free releases it. std.types.string holds the operations on
borrowed text, the forms that build a new string from it, and `OwnedString`.

Source: [`src/text/string.mach`](../../../src/text/string.mach)

| Functions | |
| :--- | :--- |
| [`str_dup`](#str_dup) | allocate an owned, null-terminated copy of `s` |
| [`str_dup_range`](#str_dup_range) | allocate an owned, null-terminated copy of `len` bytes of `source` starting at `offset` |
| [`str_free`](#str_free) | release a string previously returned by str_dup / str_dup_range |

---

## Functions

### str_dup

```mach
pub fun str_dup(a: *Allocator, s: str) res[str, Error]
```

allocate an owned, null-terminated copy of `s`

| Parameter | |
| :--- | :--- |
| `a` | allocator backing the copy |
| `s` | borrowed null-terminated string to copy, nil copying as empty |
| **returns** | an owned copy (freed via str_free), or the allocator's refusal, `invalid` for a nil allocator |

### str_dup_range

```mach
pub fun str_dup_range(a: *Allocator, source: str, offset: usize, len: usize) res[str, Error]
```

allocate an owned, null-terminated copy of `len` bytes of
`source` starting at `offset`.

nothing is checked against the source, which needs no terminator and may hold
NULs: the caller guarantees offset + len readable bytes at source.
std.types.string.str_copy_slice is the form that checks a terminated string.

| Parameter | |
| :--- | :--- |
| `a` | allocator backing the copy |
| `source` | bytes to copy from, may be nil only when offset and len are 0 |
| `offset` | starting byte offset into source |
| `len` | number of bytes to copy |
| **returns** | an owned copy (freed via str_free while it holds no NUL), `overflow` when len leaves no room for the terminator, or the allocator's refusal, `invalid` for a nil allocator |

### str_free

```mach
pub fun str_free(a: *Allocator, s: str) err[Error]
```

release a string previously returned by str_dup / str_dup_range

the allocation extent is `str_len + 1`, which is the extent every producer
of a plain owned `str` in std reserves. a string whose extent differs is an
`OwnedString` (std.types.string) and is released through its own record.

| Parameter | |
| :--- | :--- |
| `a` | allocator the string was allocated from |
| `s` | owned string to free (nil is a no-op) |
| **returns** | ok, or the allocator's refusal of the release |

