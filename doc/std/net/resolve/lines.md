[std](../../README.md) / [net](../README.md) / [resolve](README.md) / **lines**

# std.net.resolve.lines

bounded line iteration over resolver configuration files, and the tokens of
a line: blank separated, ending where the file's comments start

Source: [`src/net/resolve/lines.mach`](../../../../src/net/resolve/lines.mach)

Uses types from [`std.io.error`](../../io/error.md).

| Type | | |
| :--- | :--- | :--- |
| [`Reader`](#reader) | `rec` | a buffered reader yielding one nul-terminated line at a time |

| Functions | |
| :--- | :--- |
| [`ends_line`](#ends_line) | whether nothing more is read of a line from position |
| [`token_end`](#token_end) | one past the token at position, which a blank, a comment or the end closes |
| [`skip_blanks`](#skip_blanks) | the first position at or after position that is not a blank |
| [`token_is_caseless`](#token_is_caseless) | whether a token is word, ignoring ASCII case |
| [`decimal`](#decimal) | read a span of decimal digits |
| [`open`](#open) | open path for reading and reset the reader |
| [`close`](#close) | release the descriptor |
| [`next`](#next) | copy the next line into output without its LF or CRLF ending, nul-terminated |
| [`next_while`](#next_while) | next with a check before every read, even while skipping an overlong line |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `MAX_LINE` | `usize` | `512` | the bytes a configuration line buffer holds |

## Types

### Reader

```mach
pub rec Reader {
    fd:   usize;
    buf:  [1024]u8;
    len:  usize;
    pos:  usize;
    done: bool;
}
```

a buffered reader yielding one nul-terminated line at a time

| Field | Type | |
| :--- | :--- | :--- |
| `fd` | `usize` | open handle, or os.INVALID_HANDLE when closed |
| `buf` | `[1024]u8` | read-ahead storage |
| `len` | `usize` | valid bytes in buf |
| `pos` | `usize` | next unread byte in buf |
| `done` | `bool` | no more bytes will arrive from fd |

## Functions

### ends_line

```mach
pub fun ends_line(line: *u8, position: usize, comments: str) bool
```

whether nothing more is read of a line from position

| Parameter | |
| :--- | :--- |
| `line` | the nul-terminated line |
| `position` | a position in it |
| `comments` | the bytes that start a comment, empty for none |
| **returns** | true at the terminator or a comment |

### token_end

```mach
pub fun token_end(line: *u8, position: usize, comments: str) usize
```

one past the token at position, which a blank, a comment or the end closes

| Parameter | |
| :--- | :--- |
| `line` | the nul-terminated line |
| `position` | where the token starts |
| `comments` | the bytes that start a comment, empty for none |
| **returns** | the position after the token, position itself where there is none |

### skip_blanks

```mach
pub fun skip_blanks(line: *u8, position: usize) usize
```

the first position at or after position that is not a blank

| Parameter | |
| :--- | :--- |
| `line` | the nul-terminated line |
| `position` | a position in it |
| **returns** | the position of the next token, comment or terminator |

### token_is_caseless

```mach
pub fun token_is_caseless(line: *u8, start: usize, end: usize, word: str) bool
```

whether a token is word, ignoring ASCII case

| Parameter | |
| :--- | :--- |
| `line` | the line holding the token |
| `start` | the token's first byte |
| `end` | one past its last |
| `word` | the nul-terminated word |
| **returns** | true when the two are the same length and letters |

### decimal

```mach
pub fun decimal(text: *u8, start: usize, end: usize, maximum: u64, output: *u64) bool
```

read a span of decimal digits

| Parameter | |
| :--- | :--- |
| `text` | the line holding the digits |
| `start` | the first digit |
| `end` | one past the last |
| `maximum` | the largest value taken |
| `output` | receives the value, left untouched on refusal |
| **returns** | false for an empty span, a byte that is no digit or a value past maximum |

### open

```mach
pub fun open(reader: *Reader, path: str) err[std.io.error.Error]
```

open path for reading and reset the reader

a failed open leaves the reader untouched

| Parameter | |
| :--- | :--- |
| `reader` | the reader to open |
| `path` | the file, relative to the working directory when not absolute |
| **returns** | ok, or the open failure |

### close

```mach
pub fun close(reader: *Reader) err[std.io.error.Error]
```

release the descriptor. a reader that is already closed (its fd is
os.INVALID_HANDLE) closes as a success, a refused native close is the failure

| Parameter | |
| :--- | :--- |
| `reader` | the reader |
| **returns** | ok, or the close failure |

### next

```mach
pub fun next(reader: *Reader, output: *u8, capacity: usize) res[opt[usize], std.io.error.Error]
```

copy the next line into output without its LF or CRLF ending, nul-terminated

a line longer than capacity - 1 bytes is consumed whole but truncated in
output. the returned length is the untruncated length so the caller can
detect and skip it. the end of the file is absence, a read failure is the
error, and a zero capacity is invalid use.

| Parameter | |
| :--- | :--- |
| `reader` | the reader to advance |
| `output` | destination for the line bytes |
| `capacity` | size of output in bytes |
| **returns** | the untruncated line length, absent when exhausted, or the failure |

### next_while

```mach
pub fun next_while(reader: *Reader, output: *u8, capacity: usize, context: ptr, active: fun(ptr) bool) res[opt[usize], std.io.error.Error]
```

next with a check before every read, even while skipping an overlong line

| Parameter | |
| :--- | :--- |
| `reader` | the reader to advance |
| `output` | destination for the line bytes |
| `capacity` | size of output in bytes |
| `context` | passed to active |
| `active` | false to stop reading, nil to go on unconditionally |
| **returns** | as next, or CANCELLED when active stopped the reader |

