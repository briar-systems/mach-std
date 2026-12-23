[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **utf16**

# std.system.os.windows.utf16

conversion between std's UTF-8 and the UTF-16 windows takes, for file names
and for process strings

Source: [`src/system/os/windows/utf16.mach`](../../../../../src/system/os/windows/utf16.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Transcoded`](#transcoded) | `tag` | how a strict conversion between UTF-8 and UTF-16 ended |
| [`PROCESS_WIDE`](#process_wide) | `rec` | a process string in UTF-16 with its length, so it can hold embedded terminators |
| [`PROCESS_LIST`](#process_list) | `rec` | the UTF-16 strings of a nil-terminated UTF-8 array, each converted once |

| Functions | |
| :--- | :--- |
| [`utf8_to_utf16`](#utf8_to_utf16) | the one conversion from UTF-8 to UTF-16 in this backend |
| [`utf16_to_utf8`](#utf16_to_utf8) | the one conversion from UTF-16 to UTF-8 in this backend |
| [`name_conversion`](#name_conversion) | a file name's conversion outcome as a native code: too long is the caller's code, a refusal the converter's own error |
| [`units_allocate`](#units_allocate) | storage for one converted name |
| [`units_release`](#units_release) | release what units_allocate returned |
| [`native_spelling`](#native_spelling) | a name in UTF-16 units spelled in UTF-8 through the one converter, not terminated: the byte count written, or measured when out is nil, EINVAL for a name with no UTF-8 spelling, or ERANGE when out is too small |
| [`wide_len`](#wide_len) | the unit count of a nul-terminated wide name |
| [`zero_bytes`](#zero_bytes) | clear a run of bytes |
| [`process_wide`](#process_wide-1) | convert a process string to owned, terminated UTF-16 |
| [`process_wide_dnit`](#process_wide_dnit) | release the units a process string owns |
| [`process_utf8_read`](#process_utf8_read) | spell a process string in UTF-8 |
| [`process_list`](#process_list-1) | convert each string of a nil-terminated UTF-8 array to UTF-16 once |
| [`process_list_dnit`](#process_list_dnit) | release every string of a list and the array that holds them |

---

## Types

### Transcoded

```mach
pub tag Transcoded: u8 {
    malformed: u32;
    oversized;
    short: usize;
    done:  usize;
}
```

how a strict conversion between UTF-8 and UTF-16 ended. each caller maps
the outcomes to its own codes

| Case | Payload | |
| :--- | :--- | :--- |
| `malformed` | `u32` | the input is not valid in its encoding, with the native error |
| `oversized` |  | the input is longer than the system converter takes |
| `short` | `usize` | the output is too small, with the count it needs |
| `done` | `usize` | the count written, or measured when there is no output |

### PROCESS_WIDE

```mach
pub rec PROCESS_WIDE {
    data:  *u16;
    units: usize;
    size:  usize;
}
```

a process string in UTF-16 with its length, so it can hold embedded terminators

| Field | Type | |
| :--- | :--- | :--- |
| `data` | `*u16` | the units, or nil |
| `units` | `usize` | how many the string holds |
| `size` | `usize` | the bytes allocated for them |

### PROCESS_LIST

```mach
pub rec PROCESS_LIST {
    strings: *PROCESS_WIDE;
    units:   **u16;
    count:   usize;
}
```

the UTF-16 strings of a nil-terminated UTF-8 array, each converted once

| Field | Type | |
| :--- | :--- | :--- |
| `strings` | `*PROCESS_WIDE` | each string's owned units, count of them |
| `units` | `**u16` | the strings' units in order and a closing nil |
| `count` | `usize` | the number of strings |

## Functions

### utf8_to_utf16

```mach
pub fun utf8_to_utf16(input: *u8, length: usize, output: *u16, capacity: usize) Transcoded
```

the one conversion from UTF-8 to UTF-16 in this backend. malformed input
is refused rather than replaced, and an empty input is zero units

| Parameter | |
| :--- | :--- |
| `output` | destination for the units, or nil to measure only |

### utf16_to_utf8

```mach
pub fun utf16_to_utf8(input: *u16, units: usize, output: *u8, capacity: usize) Transcoded
```

the one conversion from UTF-16 to UTF-8 in this backend. an unpaired
surrogate is refused rather than replaced, and an empty input is zero bytes

| Parameter | |
| :--- | :--- |
| `output` | destination for the bytes, or nil to measure only |

### name_conversion

```mach
pub fun name_conversion(outcome: Transcoded, too_long: i64) i64
```

a file name's conversion outcome as a native code: too long is the
caller's code, a refusal the converter's own error

### units_allocate

```mach
pub fun units_allocate(size: usize) *u16
```

storage for one converted name. it comes from the process heap, as pages would
cost each path, argument and environment entry a reservation of its own

| Parameter | |
| :--- | :--- |
| `size` | the byte count, not zero |
| **returns** | the units, released with units_release, or nil |

### units_release

```mach
pub fun units_release(units: *u16)
```

release what units_allocate returned

| Parameter | |
| :--- | :--- |
| `units` | the units, or nil to do nothing |

### native_spelling

```mach
pub fun native_spelling(name: *u16, length: usize, out: *u8, capacity: usize) i64
```

a name in UTF-16 units spelled in UTF-8 through the one converter, not
terminated: the byte count written, or measured when out is nil, EINVAL for
a name with no UTF-8 spelling, or ERANGE when out is too small

| Parameter | |
| :--- | :--- |
| `name` | the name |
| `length` | its units |
| `out` | receives the spelling, or nil |
| `capacity` | bytes out holds |
| **returns** | the byte count, or a negative native code |

### wide_len

```mach
pub fun wide_len(name: *u16) usize
```

the unit count of a nul-terminated wide name

### zero_bytes

```mach
pub fun zero_bytes(p: *u8, n: usize)
```

clear a run of bytes

| Parameter | |
| :--- | :--- |
| `p` | its start |
| `n` | the byte count |

### process_wide

```mach
pub fun process_wide(input: *u8, length: usize, output: *PROCESS_WIDE) i64
```

convert a process string to owned, terminated UTF-16. it takes a length, so it
can be empty or hold embedded terminators, as an environment block does

| Parameter | |
| :--- | :--- |
| `input` | the UTF-8 bytes |
| `length` | how many |
| `output` | the owned string, released with process_wide_dnit, written only on success |
| **returns** | 0, EINVAL for malformed UTF-8, E2BIG for an oversized string, or ENOMEM |

### process_wide_dnit

```mach
pub fun process_wide_dnit(value: *PROCESS_WIDE)
```

release the units a process string owns

| Parameter | |
| :--- | :--- |
| `value` | the string |

### process_utf8_read

```mach
pub fun process_utf8_read(data: *u16, units: usize, buf: *u8, cap: usize) i64
```

spell a process string in UTF-8

| Parameter | |
| :--- | :--- |
| `data` | the units |
| `units` | how many |
| `buf` | receives the bytes and a terminator, only when both fit in cap |
| `cap` | bytes buf holds |
| **returns** | the full byte length whether or not it fit, EINVAL for an unpaired surrogate, or E2BIG for an oversized string |

### process_list

```mach
pub fun process_list(input: **u8, list: *PROCESS_LIST) i64
```

convert each string of a nil-terminated UTF-8 array to UTF-16 once. on
failure the list keeps what it converted, for process_list_dnit

| Parameter | |
| :--- | :--- |
| **returns** | 0, EINVAL for malformed UTF-8, E2BIG for an oversized string, or ENOMEM |

### process_list_dnit

```mach
pub fun process_list_dnit(list: *PROCESS_LIST)
```

release every string of a list and the array that holds them

| Parameter | |
| :--- | :--- |
| `list` | the list |

