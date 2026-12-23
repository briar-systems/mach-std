[std](../README.md) / [io](README.md) / **error**

# std.io.error

normalized I/O errors with target detail and operation context

this module is portable. translating a native code into an Error belongs to
the OS layer (std.system.os.error)

Source: [`src/io/error.mach`](../../../src/io/error.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Kind`](#kind) | `def` |  |
| [`Operation`](#operation) | `def` |  |
| [`Error`](#error) | `rec` | a normalized I/O error |

| Functions | |
| :--- | :--- |
| [`make`](#make) | an error std raised itself, with no native code behind it |
| [`kind_name`](#kind_name) | the name of a kind, for messages about an error with no native code |
| [`retryable`](#retryable) | whether retrying the failed operation may succeed |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `INTERRUPTED` | `Kind` | `0` |  |
| `WOULD_BLOCK` | `Kind` | `1` |  |
| `TIMEOUT` | `Kind` | `2` |  |
| `CANCELLED` | `Kind` | `3` |  |
| `REFUSED` | `Kind` | `4` |  |
| `RESET` | `Kind` | `5` |  |
| `ABORTED` | `Kind` | `6` |  |
| `CLOSED` | `Kind` | `7` |  |
| `ADDRESS_IN_USE` | `Kind` | `8` |  |
| `UNREACHABLE` | `Kind` | `9` |  |
| `PERMISSION` | `Kind` | `10` |  |
| `RESOURCE_EXHAUSTED` | `Kind` | `11` |  |
| `INVALID` | `Kind` | `12` |  |
| `UNSUPPORTED` | `Kind` | `13` |  |
| `OTHER` | `Kind` | `14` |  |
| `NOT_FOUND` | `Kind` | `15` |  |
| `EXISTS` | `Kind` | `16` |  |
| `NOT_DIRECTORY` | `Kind` | `17` |  |
| `IS_DIRECTORY` | `Kind` | `18` |  |
| `NOT_EMPTY` | `Kind` | `19` |  |
| `NAME_TOO_LONG` | `Kind` | `20` |  |
| `BUSY` | `Kind` | `21` |  |
| `IO` | `Kind` | `22` |  |
| `RANGE` | `Kind` | `23` |  |
| `NO_CHILD` | `Kind` | `24` |  |
| `LOOP` | `Kind` | `25` |  |
| `OP_UNKNOWN` | `Operation` | `0` |  |
| `OP_OPEN` | `Operation` | `1` |  |
| `OP_CLOSE` | `Operation` | `2` |  |
| `OP_READ` | `Operation` | `3` |  |
| `OP_WRITE` | `Operation` | `4` |  |
| `OP_CREATE` | `Operation` | `5` |  |
| `OP_BIND` | `Operation` | `6` |  |
| `OP_LISTEN` | `Operation` | `7` |  |
| `OP_ACCEPT` | `Operation` | `8` |  |
| `OP_CONNECT` | `Operation` | `9` |  |
| `OP_RECEIVE` | `Operation` | `10` |  |
| `OP_SEND` | `Operation` | `11` |  |
| `OP_SHUTDOWN` | `Operation` | `12` |  |
| `OP_OPTION` | `Operation` | `13` |  |
| `OP_SEEK` | `Operation` | `14` |  |
| `OP_SYNC` | `Operation` | `15` |  |
| `OP_SUBMIT` | `Operation` | `16` |  |
| `OP_WAIT` | `Operation` | `17` |  |
| `OP_WAKE` | `Operation` | `18` |  |
| `OP_LOCK` | `Operation` | `19` | pinning memory resident, refused when the host will not lock it |
| `OP_RELEASE` | `Operation` | `20` | giving memory back to the allocator or the system it came from |

## Types

### Kind

```mach
pub def Kind: u8
```

### Operation

```mach
pub def Operation: u8
```

### Error

```mach
pub rec Error {
    kind:      Kind;
    code:      i64;
    operation: Operation;
    # first secondary cleanup failure, zero when none was observed
    cleanup_code: i64;
}
```

a normalized I/O error

| Field | Type | |
| :--- | :--- | :--- |
| `kind` | `Kind` | the portable classification |
| `code` | `i64` | the native error code, 0 when std raised the error itself |
| `operation` | `Operation` | the operation that failed |
| `cleanup_code` | `i64` | first secondary cleanup failure, zero when none was observed |

## Functions

### make

```mach
pub fun make(kind: Kind, operation: Operation) Error
```

an error std raised itself, with no native code behind it

| Parameter | |
| :--- | :--- |
| `kind` | the portable classification |
| `operation` | the operation that failed |
| **returns** | the error, with code and cleanup_code 0 |

### kind_name

```mach
pub fun kind_name(kind: Kind) *char
```

the name of a kind, for messages about an error with no native code

the result is a str, spelled as the type it names: std.types.string allocates,
and the allocator's own error holds one of this module's

| Parameter | |
| :--- | :--- |
| `kind` | the kind |
| **returns** | static text |

### retryable

```mach
pub fun retryable(error: Error) bool
```

whether retrying the failed operation may succeed

| Parameter | |
| :--- | :--- |
| `error` | the error to classify |
| **returns** | true when the kind is INTERRUPTED or WOULD_BLOCK |

