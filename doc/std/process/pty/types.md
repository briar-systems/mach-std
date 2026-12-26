[std](../../README.md) / [process](../README.md) / [pty](README.md) / **types**

# std.process.pty.types

shared types and outcomes for std.process.pty

Source: [`src/process/pty/types.mach`](../../../../src/process/pty/types.mach)

Uses types from [`std.io.error`](../../io/error.md), [`std.process.exec`](../exec.md).

| Type | | |
| :--- | :--- | :--- |
| [`Options`](#options) | `rec` | configuration for spawning a child on a pseudo-terminal |
| [`NativeOptions`](#nativeoptions) | `rec` | native configuration for spawn_native, with the working directory in std.runtime.native units |
| [`Error`](#error) | `tag` | why a pseudo-terminal operation failed |

| Functions | |
| :--- | :--- |
| [`options`](#options-1) | default pseudo-terminal options: inherit working directory, 24 rows by 80 columns |
| [`native_options`](#native_options) | default native pseudo-terminal options: inherit working directory, 24 rows by 80 columns |
| [`message`](#message) | a static description of a pseudo-terminal failure |
| [`normalize_rows`](#normalize_rows) | normalize zero row count to DEFAULT_ROWS |
| [`normalize_cols`](#normalize_cols) | normalize zero column count to DEFAULT_COLS |
| [`io_err`](#io_err) | build an io Error from a portable kind and operation |
| [`native_io_err`](#native_io_err) | build an io Error from a negative native errno code and operation |
| [`exec_err`](#exec_err) | wrap an exec.Error |
| [`spawn_err`](#spawn_err) | build an exec Failure from a negative native errno code during spawn |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `DEFAULT_ROWS` | `u16` | `24` | default terminal grid dimensions when an Options literal leaves them zero |
| `DEFAULT_COLS` | `u16` | `80` |  |
| `SLAVE_PATH_CAP` | `usize` | `128` | maximum byte capacity of a lent slave device path, including its terminator |

## Types

### Options

```mach
pub rec Options {
    cwd:  str;
    rows: u16;
    cols: u16;
}
```

configuration for spawning a child on a pseudo-terminal

| Field | Type | |
| :--- | :--- | :--- |
| `cwd` | `str` | working directory for the child, or empty/nil to inherit this process's |
| `rows` | `u16` | initial terminal height in character cells (0 uses DEFAULT_ROWS) |
| `cols` | `u16` | initial terminal width in character cells (0 uses DEFAULT_COLS) |

### NativeOptions

```mach
pub rec NativeOptions {
    cwd:  *Unit;
    rows: u16;
    cols: u16;
}
```

native configuration for spawn_native, with the working directory in
std.runtime.native units

| Field | Type | |
| :--- | :--- | :--- |
| `cwd` | `*Unit` | nul-terminated directory for the child, or nil/empty to inherit |
| `rows` | `u16` | initial terminal height in character cells (0 uses DEFAULT_ROWS) |
| `cols` | `u16` | initial terminal width in character cells (0 uses DEFAULT_COLS) |

### Error

```mach
pub tag Error: u8 {
    io:   std.io.error.Error;
    exec: std.process.exec.Error;
}
```

why a pseudo-terminal operation failed

| Case | Payload | |
| :--- | :--- | :--- |
| `io` | `std.io.error.Error` | the terminal pair, I/O, wait, resize, or close operation failed |
| `exec` | `std.process.exec.Error` | child spawn, signal, or wait failed |

## Functions

### options

```mach
pub fun options() Options
```

default pseudo-terminal options: inherit working directory, 24 rows by 80 columns

| Parameter | |
| :--- | :--- |
| **returns** | default Options |

### native_options

```mach
pub fun native_options() NativeOptions
```

default native pseudo-terminal options: inherit working directory, 24 rows by 80 columns

| Parameter | |
| :--- | :--- |
| **returns** | default NativeOptions |

### message

```mach
pub fun message(e: Error) str
```

a static description of a pseudo-terminal failure

| Parameter | |
| :--- | :--- |
| `e` | the error |
| **returns** | static text |

### normalize_rows

```mach
pub fun normalize_rows(rows: u16) u16
```

normalize zero row count to DEFAULT_ROWS

### normalize_cols

```mach
pub fun normalize_cols(cols: u16) u16
```

normalize zero column count to DEFAULT_COLS

### io_err

```mach
pub fun io_err(kind: std.io.error.Kind, op: std.io.error.Operation) Error
```

build an io Error from a portable kind and operation

### native_io_err

```mach
pub fun native_io_err(code: i64, op: std.io.error.Operation) Error
```

build an io Error from a negative native errno code and operation

### exec_err

```mach
pub fun exec_err(e: std.process.exec.Error) Error
```

wrap an exec.Error

### spawn_err

```mach
pub fun spawn_err(code: i64) Error
```

build an exec Failure from a negative native errno code during spawn

