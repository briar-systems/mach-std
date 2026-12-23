[std](../README.md) / [types](README.md) / **view**

# std.types.view

a length-counted view over a sub-range of a larger buffer, its comparisons, and the searches over byte spans

a View borrows the bytes it points into and owns nothing: constructing and
comparing never allocate or mutate. it names text that ends mid-buffer,
where a null-terminated str cannot exist without copying (a span of source
text, the head of a dotted path, a literal with its quotes stripped).
std.types.string.str_view makes one of a whole str.

comparisons go by unsigned byte, not by letter case or locale. the forms
ending in _str take a null-terminated string and read it only up to the first
byte that differs, so no length is counted first.

the span_ searches take a pointer, the offset to start at and the span's
length, so a scan resumes past its last hit without a new view, and the
view_ searches run them over a whole View. they read only the bytes below the
length, which may hold zero bytes. where the build's vector unit packs lanes
they test 16 bytes at a time, and on x86_64 a long span takes 32 bytes at a
time when the processor has avx2. a build without a vector unit reads
machine words.

Source: [`src/types/view.mach`](../../../src/types/view.mach)

| Type | | |
| :--- | :--- | :--- |
| [`View`](#view) | `rec` | a borrowed view over len chars starting at data |

| Functions | |
| :--- | :--- |
| [`view`](#view-1) | construct a View over `len` chars starting at `data` |
| [`view_eq`](#view_eq) | whether two views cover the same bytes |
| [`view_eq_str`](#view_eq_str) | whether a view covers exactly the bytes of a null-terminated string |
| [`view_compare`](#view_compare) | order two views by their bytes, as str_compare orders strings |
| [`view_starts_with`](#view_starts_with) | whether a view begins with the bytes of another |
| [`view_starts_with_str`](#view_starts_with_str) | whether a view begins with a null-terminated string |
| [`view_index_char`](#view_index_char) | find the first occurrence of a character within the view |
| [`view_last_index_char`](#view_last_index_char) | find the last occurrence of a character within the view |
| [`view_contains_char`](#view_contains_char) | check whether the view contains a character |
| [`view_index_of`](#view_index_of) | find the first occurrence of a pattern within the view |
| [`view_last_index_of`](#view_last_index_of) | find the last occurrence of a pattern within the view |
| [`view_count_char`](#view_count_char) | count the occurrences of a character within the view |
| [`span_index_char`](#span_index_char) | find the first occurrence of a character in a span |
| [`span_last_index_char`](#span_last_index_char) | find the last occurrence of a character in a span |
| [`span_index_of`](#span_index_of) | find the first occurrence of a pattern in a span |
| [`span_last_index_of`](#span_last_index_of) | find the last occurrence of a pattern in a span |
| [`span_count_char`](#span_count_char) | count the occurrences of a character in a span |

---

## Types

### View

```mach
pub rec View {
    data: *char;
    len:  usize;
}
```

a borrowed view over len chars starting at data

| Field | Type | |
| :--- | :--- | :--- |
| `data` | `*char` | pointer to the first character (not owned) |
| `len` | `usize` | number of characters in the view |

## Functions

### view

```mach
pub fun view(data: *char, len: usize) View
```

construct a View over `len` chars starting at `data`

| Parameter | |
| :--- | :--- |
| `data` | pointer to the first character |
| `len` | number of characters |
| **returns** | the view |

### view_eq

```mach
pub fun view_eq(a: View, b: View) bool
```

whether two views cover the same bytes

| Parameter | |
| :--- | :--- |
| `a` | the one view |
| `b` | the other view |
| **returns** | true iff both have the same length and every byte matches |

### view_eq_str

```mach
pub fun view_eq_str(v: View, s: *char) bool
```

whether a view covers exactly the bytes of a null-terminated string

| Parameter | |
| :--- | :--- |
| `v` | the view |
| `s` | the string to compare against, nil reading as the empty one |
| **returns** | true iff `s` has exactly `v.len` bytes and every byte matches |

### view_compare

```mach
pub fun view_compare(a: View, b: View) i64
```

order two views by their bytes, as str_compare orders strings

the first byte that differs decides, and a view that is the head of the other
orders before it

| Parameter | |
| :--- | :--- |
| `a` | the one view |
| `b` | the other view |
| **returns** | -1 if a orders before b, 0 if they are equal, 1 if a orders after b |

### view_starts_with

```mach
pub fun view_starts_with(v: View, prefix: View) bool
```

whether a view begins with the bytes of another

| Parameter | |
| :--- | :--- |
| `v` | the view |
| `prefix` | the view it may begin with |
| **returns** | true iff `v` is at least as long and its head matches, so always for an empty prefix |

### view_starts_with_str

```mach
pub fun view_starts_with_str(v: View, prefix: *char) bool
```

whether a view begins with a null-terminated string

| Parameter | |
| :--- | :--- |
| `v` | the view |
| `prefix` | the string it may begin with, nil reading as the empty one |
| **returns** | true iff `v` is at least as long and its head matches, so always for an empty prefix |

### view_index_char

```mach
pub fun view_index_char(v: View, c: char) opt[usize]
```

find the first occurrence of a character within the view

| Parameter | |
| :--- | :--- |
| `v` | the view to search |
| `c` | character to find |
| **returns** | the index of the first occurrence, or none |

### view_last_index_char

```mach
pub fun view_last_index_char(v: View, c: char) opt[usize]
```

find the last occurrence of a character within the view

| Parameter | |
| :--- | :--- |
| `v` | the view to search |
| `c` | character to find |
| **returns** | the index of the last occurrence, or none |

### view_contains_char

```mach
pub fun view_contains_char(v: View, c: char) bool
```

check whether the view contains a character

| Parameter | |
| :--- | :--- |
| `v` | the view to search |
| `c` | character to find |
| **returns** | true if c appears within v |

### view_index_of

```mach
pub fun view_index_of(v: View, sub: View) opt[usize]
```

find the first occurrence of a pattern within the view

| Parameter | |
| :--- | :--- |
| `v` | the view to search |
| `sub` | the pattern to find |
| **returns** | the index of the first occurrence, or none. an empty sub matches at 0 |

### view_last_index_of

```mach
pub fun view_last_index_of(v: View, sub: View) opt[usize]
```

find the last occurrence of a pattern within the view

| Parameter | |
| :--- | :--- |
| `v` | the view to search |
| `sub` | the pattern to find |
| **returns** | the index of the last occurrence, or none. an empty sub matches at the length of v |

### view_count_char

```mach
pub fun view_count_char(v: View, c: char) usize
```

count the occurrences of a character within the view

| Parameter | |
| :--- | :--- |
| `v` | the view to search |
| `c` | character to count |
| **returns** | how many characters of v are c |

### span_index_char

```mach
pub fun span_index_char(data: *char, from: usize, len: usize, c: char) opt[usize]
```

find the first occurrence of a character in a span

| Parameter | |
| :--- | :--- |
| `data` | pointer to the span's first character, read only below len |
| `from` | offset to begin searching at |
| `len` | number of characters in the span |
| `c` | character to find |
| **returns** | the index of the first c at or after from, or none |

### span_last_index_char

```mach
pub fun span_last_index_char(data: *char, from: usize, len: usize, c: char) opt[usize]
```

find the last occurrence of a character in a span

| Parameter | |
| :--- | :--- |
| `data` | pointer to the span's first character, read only below len |
| `from` | offset of the first character searched |
| `len` | number of characters in the span |
| `c` | character to find |
| **returns** | the index of the last c at or after from, or none |

### span_index_of

```mach
pub fun span_index_of(data: *char, from: usize, len: usize, pattern: *char, pattern_len: usize) opt[usize]
```

find the first occurrence of a pattern in a span

the pattern's two rarest characters, by a fixed ranking of how common each
byte is, are compared at a block of positions at once, and only positions
matching both are compared in full.

| Parameter | |
| :--- | :--- |
| `data` | pointer to the span's first character, read only below len |
| `from` | offset of the first position a match may start at |
| `len` | number of characters in the span |
| `pattern` | pointer to the pattern's first character |
| `pattern_len` | number of characters in the pattern |
| **returns** | the index of the first match starting at or after from, or none. an empty pattern matches at from when from is at most len |

### span_last_index_of

```mach
pub fun span_last_index_of(data: *char, from: usize, len: usize, pattern: *char, pattern_len: usize) opt[usize]
```

find the last occurrence of a pattern in a span

| Parameter | |
| :--- | :--- |
| `data` | pointer to the span's first character, read only below len |
| `from` | offset of the first position a match may start at |
| `len` | number of characters in the span |
| `pattern` | pointer to the pattern's first character |
| `pattern_len` | number of characters in the pattern |
| **returns** | the index of the last match starting at or after from, or none. an empty pattern matches at len when from is at most len |

### span_count_char

```mach
pub fun span_count_char(data: *char, from: usize, len: usize, c: char) usize
```

count the occurrences of a character in a span

| Parameter | |
| :--- | :--- |
| `data` | pointer to the span's first character, read only below len |
| `from` | offset of the first character counted |
| `len` | number of characters in the span |
| `c` | character to count |
| **returns** | how many characters at or after from are c |

