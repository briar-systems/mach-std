[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **environment**

# std.system.os.windows.environment

the process environment

reading one variable, capturing the whole block, comparing names and building
the block a child is given

Source: [`src/system/os/windows/environment.mach`](../../../../../src/system/os/windows/environment.mach)

| Functions | |
| :--- | :--- |
| [`environment_name_compare`](#environment_name_compare) | compare complete UTF-8 names, each converted once and compared as environment_name_compare_native compares their units |
| [`environment_name_compare_native`](#environment_name_compare_native) | compare complete names in UTF-16 units as given, with the operating system's ordinal case table and no conversion, so unpaired surrogates compare as units |
| [`build_env_block`](#build_env_block) | the owned UTF-16 block of a native environment, sorted by native names, with both terminating nulls even when empty |
| [`process_spawn_environment`](#process_spawn_environment) | the native environment of a UTF-8 spawn |
| [`getenv`](#getenv) | look up an environment variable by name |
| [`getenv_native`](#getenv_native) | getenv in UTF-16 units: the value is read with GetEnvironmentVariableW and not converted, so one holding an unpaired surrogate reads as it is |
| [`environ_native`](#environ_native) | captures the block once as UTF-16 entries, unconverted, and skips hidden drive-current-directory names |

---

## Functions

### environment_name_compare

```mach
pub fun environment_name_compare(left: *u8, right: *u8, output: *i32) i64
```

compare complete UTF-8 names, each converted once and compared as
environment_name_compare_native compares their units

| Parameter | |
| :--- | :--- |
| `left` | one name |
| `right` | the other |
| `output` | receives below, at or above 0 as left sorts before, with or after right |
| **returns** | 0, or a negative native code |

### environment_name_compare_native

```mach
pub fun environment_name_compare_native(left: *u16, left_units: usize, right: *u16, right_units: usize, output: *i32) i64
```

compare complete names in UTF-16 units as given, with the operating system's
ordinal case table and no conversion, so unpaired surrogates compare as units

| Parameter | |
| :--- | :--- |
| `left` | the first name |
| `left_units` | its length in UTF-16 units |
| `right` | the second name |
| `right_units` | its length in UTF-16 units |
| `output` | -1, 0 or 1, written only on success |
| **returns** | 0, E2BIG for a length past the i32 CompareStringOrdinal takes, or EINVAL when it refuses |

### build_env_block

```mach
pub fun build_env_block(envp: **u16, out_size: *usize, out_error: *i64) ptr
```

the owned UTF-16 block of a native environment, sorted by native names, with
both terminating nulls even when empty. the one builder of the block

### process_spawn_environment

```mach
pub fun process_spawn_environment(envp: Environment, list: *PROCESS_LIST, out: *NativeEnvironment) i64
```

the native environment of a UTF-8 spawn. inherit passes through
unconverted, and a given environment converts each entry once

| Parameter | |
| :--- | :--- |
| `list` | the converted entries, kept on failure for process_list_dnit |
| `out` | the native environment, inherit or list's units |
| **returns** | 0, EINVAL for a nil given environment or malformed UTF-8, E2BIG, or ENOMEM |

### getenv

```mach
pub fun getenv(name: *u8, buf: *u8, cap: usize) i64
```

look up an environment variable by name

when the value fits (ret \< cap) it is copied and null-terminated.
always returns the full value length, so ret >= cap signals truncation
(buffer contents unspecified) and ret + 1 is the capacity to retry with.

| Parameter | |
| :--- | :--- |
| `name` | null-terminated variable name |
| `buf` | destination buffer for the value |
| `cap` | buffer capacity in bytes |
| **returns** | full length of the value, ENOENT when the variable is unset, or a negative native code |

### getenv_native

```mach
pub fun getenv_native(name: *u16, buf: *u16, cap: usize) i64
```

getenv in UTF-16 units: the value is read with GetEnvironmentVariableW and
not converted, so one holding an unpaired surrogate reads as it is. below
cap it is copied with its terminator, and the full length is always returned

| Parameter | |
| :--- | :--- |
| `name` | nul-terminated variable name |
| `buf` | destination for the value |
| `cap` | capacity in units |
| **returns** | full length of the value in units, ENOENT when the variable is unset, EINVAL for a nil name, or a negative native code |

### environ_native

```mach
pub fun environ_native() **u16
```

captures the block once as UTF-16 entries, unconverted, and skips hidden
drive-current-directory names

| Parameter | |
| :--- | :--- |
| **returns** | nil-terminated array of nul-terminated NAME=value entries, or nil when the block cannot be read or copied |

