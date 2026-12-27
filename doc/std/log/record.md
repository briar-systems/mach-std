[std](../README.md) / [log](README.md) / **record**

# std.log.record

typed structured log records, encoded deterministically as logfmt or JSON

Source: [`src/log/record.mach`](../../../src/log/record.mach)

Uses types from [`std.chrono.time`](../chrono/time.md), [`std.io.error`](../io/error.md).

| Type | | |
| :--- | :--- | :--- |
| [`Format`](#format) | `def` | how a record is written, always on one line |
| [`Level`](#level) | `def` | severity, OFF above every level a record logs at |
| [`Precision`](#precision) | `def` | how finely a timestamp is written |
| [`ClockOwnership`](#clockownership) | `def` | whether a clock holds a context |
| [`NowFun`](#nowfun) | `def` | a clock source samples the current time or reports why it could not |
| [`ClockError`](#clockerror) | `tag` | every way a sample can fail |
| [`Sample`](#sample) | `def` | the outcome of one sample, normalized to the clock's precision |
| [`Clock`](#clock) | `rec` | the clock context is borrowed and must outlive every logger using it |
| [`FieldKind`](#fieldkind) | `def` | which member of a field's value is set |
| [`Bytes`](#bytes) | `rec` | a borrowed run of bytes |
| [`Field`](#field) | `rec` | keys and borrowed string or byte values must outlive record encoding |
| [`Record`](#record) | `rec` | the timestamp is owned by value while message and fields are borrowed |
| [`OversizePolicy`](#oversizepolicy) | `def` | what encode does with a record past its limit |
| [`EncodeError`](#encodeerror) | `tag` | every way an encoding can fail; nothing is emitted on any of them |
| [`EncodeStatus`](#encodestatus) | `tag` | the outcome of one encoding |
| [`Encoded`](#encoded) | `rec` | len is the bytes emitted; required is the full record's size whenever the record was valid enough to measure, zero otherwise |

| Functions | |
| :--- | :--- |
| [`system_clock`](#system_clock) | a clock reading the system time, with no context |
| [`clock`](#clock-1) | a clock over a caller's source, borrowing its context |
| [`clock_valid`](#clock_valid) | tell whether a clock can be sampled |
| [`clock_now`](#clock_now) | sample the clock; a failed clock is never zero time |
| [`record_at`](#record_at) | build a record stamped with a given time, truncated to the precision |
| [`field_i64`](#field_i64) | a field carrying a signed integer |
| [`field_u64`](#field_u64) | a field carrying an unsigned integer |
| [`field_bool`](#field_bool) | a field carrying a boolean |
| [`field_bytes`](#field_bytes) | a field carrying raw bytes, rendered as hex |
| [`field_string`](#field_string) | a field carrying a terminated string, rendered quoted |
| [`field_text`](#field_text) | borrowed text with an explicit length, for a view that carries no terminator |
| [`field_error`](#field_error) | a field carrying an io error |
| [`level_name`](#level_name) | the name a level renders as in a logfmt record |
| [`encode`](#encode) | encode one record as logfmt into caller-owned storage, as encode_as does |
| [`min_truncated`](#min_truncated) | the least limit a record can be truncated to |
| [`encode_as`](#encode_as) | encode one record into caller-owned storage |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `MAX_RECORD_BYTES` | `usize` | `8192` | the longest line a logger writes with no memory given to it |
| `MIN_TRUNCATED_BYTES` | `usize` | `15` | the least line limit encode takes to truncate, for each format |
| `MIN_TRUNCATED_JSON_BYTES` | `usize` | `19` |  |
| `FORMAT_LOGFMT` | `Format` | `0` | pairs of `key=value` |
| `FORMAT_JSON` | `Format` | `1` | one object, with the level in lowercase and bytes that are not UTF-8 replaced |
| `DEBUG` | `Level` | `0` |  |
| `INFO` | `Level` | `1` |  |
| `WARN` | `Level` | `2` |  |
| `ERROR` | `Level` | `3` |  |
| `OFF` | `Level` | `4` |  |
| `PRECISION_SECONDS` | `Precision` | `0` |  |
| `PRECISION_MILLIS` | `Precision` | `1` |  |
| `PRECISION_MICROS` | `Precision` | `2` |  |
| `PRECISION_NANOS` | `Precision` | `3` |  |
| `CLOCK_CONTEXT_NONE` | `ClockOwnership` | `0` |  |
| `CLOCK_CONTEXT_BORROWED` | `ClockOwnership` | `1` |  |
| `FIELD_I64` | `FieldKind` | `0` |  |
| `FIELD_U64` | `FieldKind` | `1` |  |
| `FIELD_BOOL` | `FieldKind` | `2` |  |
| `FIELD_BYTES` | `FieldKind` | `3` |  |
| `FIELD_STRING` | `FieldKind` | `4` |  |
| `FIELD_ERROR` | `FieldKind` | `5` |  |
| `FIELD_TEXT` | `FieldKind` | `6` | length-delimited text, rendered and escaped like FIELD_STRING |
| `OVERSIZE_REJECT` | `OversizePolicy` | `0` |  |
| `OVERSIZE_TRUNCATE` | `OversizePolicy` | `1` |  |

## Types

### Format

```mach
pub def Format: u8
```

how a record is written, always on one line

### Level

```mach
pub def Level: u8
```

severity, OFF above every level a record logs at

### Precision

```mach
pub def Precision: u8
```

how finely a timestamp is written

### ClockOwnership

```mach
pub def ClockOwnership: u8
```

whether a clock holds a context

### NowFun

```mach
pub def NowFun: fun(ptr) std.chrono.time.Clock
```

a clock source samples the current time or reports why it could not

### ClockError

```mach
pub tag ClockError: u8 {
    invalid;
    read: std.io.error.Error;
}
```

every way a sample can fail

| Case | Payload | |
| :--- | :--- | :--- |
| `invalid` |  | the clock has no source, an unknown precision or an ownership that does not match its context |
| `read` | `std.io.error.Error` | the source refused; payload is its native failure |

### Sample

```mach
pub def Sample: res[Time, ClockError]
```

the outcome of one sample, normalized to the clock's precision

### Clock

```mach
pub rec Clock {
    ctx:       ptr;
    fn_now:    NowFun;
    precision: Precision;
    ownership: ClockOwnership;
}
```

the clock context is borrowed and must outlive every logger using it

| Field | Type | |
| :--- | :--- | :--- |
| `ctx` | `ptr` | caller context, borrowed or nil |
| `fn_now` | `NowFun` | reads the clock |
| `precision` | `Precision` | how finely it reads |
| `ownership` | `ClockOwnership` | whether ctx is borrowed |

### FieldKind

```mach
pub def FieldKind: u8
```

which member of a field's value is set

### Bytes

```mach
pub rec Bytes {
    data: *u8;
    len:  usize;
}
```

a borrowed run of bytes

| Field | Type | |
| :--- | :--- | :--- |
| `data` | `*u8` | the first byte, nil only when len is zero |
| `len` | `usize` | the byte count |

### Field

```mach
pub rec Field {
    key:   str;
    kind:  FieldKind;
    value: uni {
        i64_value: i64;
        u64_value: u64;
        bool_value: bool;
        bytes_value: Bytes;
        string_value: str;
        error_value: std.io.error.Error;
        text_value: Bytes;
    };
}
```

keys and borrowed string or byte values must outlive record encoding

| Field | Type | |
| :--- | :--- | :--- |
| `key` | `str` | the field key, borrowed |
| `kind` | `FieldKind` | which member of value holds it |
| `value` | `uni { i64_value: i64; u64_value: u64; bool_value: bool; bytes_value: Bytes; string_value: str; error_value: std.io.error.Error; text_value: Bytes; }` | the typed value |

### Record

```mach
pub rec Record {
    timestamp:   Time;
    precision:   Precision;
    level:       Level;
    message:     str;
    fields:      *Field;
    field_count: usize;
}
```

the timestamp is owned by value while message and fields are borrowed

| Field | Type | |
| :--- | :--- | :--- |
| `timestamp` | `Time` | when it was logged |
| `precision` | `Precision` | the timestamp's precision |
| `level` | `Level` | severity |
| `message` | `str` | the message, borrowed |
| `fields` | `*Field` | the fields, borrowed |
| `field_count` | `usize` | how many fields |

### OversizePolicy

```mach
pub def OversizePolicy: u8
```

what encode does with a record past its limit

### EncodeError

```mach
pub tag EncodeError: u8 {
    invalid;
    buffer: usize;
    limit;
}
```

every way an encoding can fail; nothing is emitted on any of them

| Case | Payload | |
| :--- | :--- | :--- |
| `invalid` |  | the record, policy, limit or buffer arguments are not encodable |
| `buffer` | `usize` | the caller's buffer cannot hold the encoding; payload is the bytes the full record needs |
| `limit` |  | the truncation limit is below the least its format takes |

### EncodeStatus

```mach
pub tag EncodeStatus: u8 {
    encoded;
    truncated;
    rejected;
    failed: EncodeError;
}
```

the outcome of one encoding

| Case | Payload | |
| :--- | :--- | :--- |
| `encoded` |  | the full record was emitted |
| `truncated` |  | whole leading tokens and a truncated=true marker were emitted |
| `rejected` |  | the record exceeds the limit under OVERSIZE_REJECT; nothing was emitted and Encoded.required carries its size |
| `failed` | `EncodeError` | the encoding could not proceed |

### Encoded

```mach
pub rec Encoded {
    status:   EncodeStatus;
    len:      usize;
    required: usize;
}
```

len is the bytes emitted; required is the full record's size whenever the
record was valid enough to measure, zero otherwise

| Field | Type | |
| :--- | :--- | :--- |
| `status` | `EncodeStatus` | what the encoding did |
| `len` | `usize` | bytes emitted |
| `required` | `usize` | size of the full record, zero when it could not be measured |

## Functions

### system_clock

Only where `capability.HAS_CLOCK`.

```mach
pub fun system_clock(precision: Precision) Clock
```

a clock reading the system time, with no context

| Parameter | |
| :--- | :--- |
| `precision` | the resolution samples are truncated to |
| **returns** | the clock |

### clock

```mach
pub fun clock(ctx: ptr, fn_now: NowFun, precision: Precision) Clock
```

a clock over a caller's source, borrowing its context

| Parameter | |
| :--- | :--- |
| `ctx` | the context passed to fn_now, which must outlive every logger using the clock |
| `fn_now` | the source sampled for the current time |
| `precision` | the resolution samples are truncated to |
| **returns** | the clock, not checked here (see clock_valid) |

### clock_valid

```mach
pub fun clock_valid(c: *Clock) bool
```

tell whether a clock can be sampled

| Parameter | |
| :--- | :--- |
| `c` | the clock to check |
| **returns** | true when c is not nil, has a source and a known precision, and its ownership matches its context |

### clock_now

```mach
pub fun clock_now(c: *Clock) Sample
```

sample the clock; a failed clock is never zero time

| Parameter | |
| :--- | :--- |
| `c` | the clock to read |
| **returns** | the sample, or that the clock failed |

### record_at

```mach
pub fun record_at(timestamp: Time, precision: Precision, level: Level, message: str, fields: *Field, field_count: usize) Record
```

build a record stamped with a given time, truncated to the precision

| Parameter | |
| :--- | :--- |
| `timestamp` | the record's time |
| `precision` | the resolution the time is truncated to and rendered at |
| `level` | the record's level |
| `message` | the message, borrowed until the record is encoded |
| `fields` | the fields, borrowed until the record is encoded |
| `field_count` | how many fields are at fields |
| **returns** | the record, not validated here (encode checks it) |

### field_i64

```mach
pub fun field_i64(key: str, value: i64) Field
```

a field carrying a signed integer

| Parameter | |
| :--- | :--- |
| `key` | the field key, borrowed until the record is encoded |
| `value` | the integer |
| **returns** | the field |

### field_u64

```mach
pub fun field_u64(key: str, value: u64) Field
```

a field carrying an unsigned integer

| Parameter | |
| :--- | :--- |
| `key` | the field key, borrowed until the record is encoded |
| `value` | the integer |
| **returns** | the field |

### field_bool

```mach
pub fun field_bool(key: str, value: bool) Field
```

a field carrying a boolean

| Parameter | |
| :--- | :--- |
| `key` | the field key, borrowed until the record is encoded |
| `value` | the boolean |
| **returns** | the field |

### field_bytes

```mach
pub fun field_bytes(key: str, data: *u8, len: usize) Field
```

a field carrying raw bytes, rendered as hex

| Parameter | |
| :--- | :--- |
| `key` | the field key, borrowed until the record is encoded |
| `data` | the bytes, borrowed until the record is encoded |
| `len` | the byte count |
| **returns** | the field |

### field_string

```mach
pub fun field_string(key: str, value: str) Field
```

a field carrying a terminated string, rendered quoted

| Parameter | |
| :--- | :--- |
| `key` | the field key, borrowed until the record is encoded |
| `value` | the string, borrowed until the record is encoded |
| **returns** | the field |

### field_text

```mach
pub fun field_text(key: str, data: *u8, len: usize) Field
```

borrowed text with an explicit length, for a view that carries no terminator

| Parameter | |
| :--- | :--- |
| `key` | the field key, borrowed until the record is encoded |
| `data` | the text, borrowed likewise |
| `len` | its length in bytes |
| **returns** | the field |

### field_error

```mach
pub fun field_error(key: str, value: std.io.error.Error) Field
```

a field carrying an io error

| Parameter | |
| :--- | :--- |
| `key` | the field key, borrowed until the record is encoded |
| `value` | the error, copied into the field |
| **returns** | the field, which encodes as \<key>.kind, \<key>.code, \<key>.operation and, where the host can translate the code, \<key>.message |

### level_name

```mach
pub fun level_name(level: Level) str
```

the name a level renders as in a logfmt record

| Parameter | |
| :--- | :--- |
| `level` | the level to name |
| **returns** | DEBUG, INFO, WARN, ERROR or OFF, or INVALID for any other value |

### encode

```mach
pub fun encode(record: *Record, data: *u8, cap: usize, limit: usize, policy: OversizePolicy) Encoded
```

encode one record as logfmt into caller-owned storage, as encode_as does

| Parameter | |
| :--- | :--- |
| `record` | the record to encode |
| `data` | receives the line |
| `cap` | capacity of data |
| `limit` | the most bytes a line may take |
| `policy` | what to do with a longer record |
| **returns** | the outcome, the bytes written and the size required |

### min_truncated

```mach
pub fun min_truncated(format: Format) usize
```

the least limit a record can be truncated to

| Parameter | |
| :--- | :--- |
| `format` | how the line is written |
| **returns** | the bytes a line of the truncated key alone takes |

### encode_as

```mach
pub fun encode_as(record: *Record, format: Format, data: *u8, cap: usize, limit: usize, policy: OversizePolicy) Encoded
```

encode one record into caller-owned storage

reject emits no bytes. truncate retains whole leading tokens and appends a
truncated key that is true, so the result remains a complete line.

| Parameter | |
| :--- | :--- |
| `record` | the record to encode |
| `format` | how the line is written |
| `data` | receives the line. past the bytes written its contents are unspecified, all of it when none are |
| `cap` | capacity of data |
| `limit` | the most bytes a line may take |
| `policy` | what to do with a longer record |
| **returns** | the outcome, the bytes written and the size required |

