[std](../README.md) / [terminal](README.md) / **wide**

# std.terminal.wide

utf-16 code units to utf-8 bytes and back, for the windows console backend

the windows console reads and writes utf-16, and std.terminal hands the
caller utf-8 everywhere. a console read can end between the two halves of a
surrogate pair, so to_utf8 carries a trailing high surrogate into the next
call. the module imports nothing OS-bound, so its tests run on every host.

Source: [`src/terminal/wide.mach`](../../../src/terminal/wide.mach)

| Functions | |
| :--- | :--- |
| [`utf8_room`](#utf8_room) | the bytes to_utf8 may write for n units: three a unit, and three more for the U+FFFD of a carried high surrogate the first unit does not complete |
| [`to_utf8`](#to_utf8) | convert utf-16 units to utf-8, carrying a trailing high surrogate |
| [`utf8_tail`](#utf8_tail) | the bytes at the end of a buffer that begin a utf-8 sequence without finishing it, as a writer that splits a character between two calls leaves them |
| [`from_utf8`](#from_utf8) | convert whole utf-8 sequences to utf-16 units until the bytes or the room run out |

---

## Functions

### utf8_room

```mach
pub fun utf8_room(n: usize) usize
```

the bytes to_utf8 may write for n units: three a unit, and three more for the
U+FFFD of a carried high surrogate the first unit does not complete

| Parameter | |
| :--- | :--- |
| `n` | how many units |
| **returns** | the room out needs |

### to_utf8

```mach
pub fun to_utf8(units: *u16, n: usize, carry: *u16, out: *u8) usize
```

convert utf-16 units to utf-8, carrying a trailing high surrogate

a lone surrogate becomes U+FFFD. a high surrogate at the end of the units is
kept in carry and joined with the first unit of the next call, and a carried
one the next call cannot complete becomes U+FFFD there.

| Parameter | |
| :--- | :--- |
| `units` | the code units |
| `n` | how many |
| `carry` | a high surrogate held from the call before, 0 for none, updated |
| `out` | receives the bytes, utf8_room(n) long |
| **returns** | the bytes written |

### utf8_tail

```mach
pub fun utf8_tail(bytes: *u8, n: usize) usize
```

the bytes at the end of a buffer that begin a utf-8 sequence without finishing
it, as a writer that splits a character between two calls leaves them. a
malformed tail is not one

| Parameter | |
| :--- | :--- |
| `bytes` | the utf-8 bytes |
| `n` | how many |
| **returns** | 0 to 3 |

### from_utf8

```mach
pub fun from_utf8(bytes: *u8, n: usize, out: *u16, cap: usize, used: *usize) usize
```

convert whole utf-8 sequences to utf-16 units until the bytes or the room run out

a malformed byte becomes U+FFFD and is consumed alone, so a sequence the
bytes cut short at their end is malformed too. a sequence is never split, so
a caller converting in chunks resumes at used.

| Parameter | |
| :--- | :--- |
| `bytes` | the utf-8 bytes |
| `n` | how many |
| `out` | receives the units |
| `cap` | the room in out, in units |
| `used` | receives how many bytes were converted |
| **returns** | the units written |

