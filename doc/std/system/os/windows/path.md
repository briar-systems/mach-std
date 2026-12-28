[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **path**

# std.system.os.windows.path

the wide paths the W APIs take: converted once from UTF-8, checked a component
at a time and read for their shape

Source: [`src/system/os/windows/path.mach`](../../../../../src/system/os/windows/path.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Type | | |
| :--- | :--- | :--- |
| [`WIDE_PATH`](#wide_path) | `rec` | a path in UTF-16, owned until wide_path_dnit |

| Functions | |
| :--- | :--- |
| [`utf8_path`](#utf8_path) | convert a whole nul-terminated UTF-8 path into an owned wide path, once, for a primitive to run its wide form |
| [`wide_path_dnit`](#wide_path_dnit) | release the units a path owns, leaving it empty |
| [`native_path`](#native_path) | convert a UTF-8 path once into an owned native path, as every UTF-8 primitive does, for a caller that walks the name itself |
| [`confined_path`](#confined_path) | a confined path, walked a component at a time, converted once: a path over the converter's limit is ENAMETOOLONG, as each of its components would be |
| [`native_path_release`](#native_path_release) | release what native_path or confined_path converted, leaving path empty |
| [`wide_named`](#wide_named) | a native name the W APIs take: present and not empty, as utf8_path requires |
| [`utf8_component`](#utf8_component) | convert one UTF-8 component into a caller buffer of MAX_COMPONENT_UNITS units |
| [`wide_dots`](#wide_dots) | which dot entry a component is |
| [`wide_ends_in_dots`](#wide_ends_in_dots) | whether a path ends in a dot entry, and so names a directory by no name of its own |
| [`wide_component`](#wide_component) | a single wide component names one entry: not empty, not a dot entry, and free of nul, separators and the stream delimiter |
| [`wide_separator`](#wide_separator) | whether a unit separates path components |
| [`wide_absolute`](#wide_absolute) | an absolute path names its object without any directory handle, as on posix: drive-rooted (C:\\x), root-relative (\\x, on the current drive), UNC (\\\\server\\share\\x), verbatim (\\\\?\\ or \\??\\) and device (\\\\.\\) |
| [`wide_verbatim`](#wide_verbatim) | a verbatim path reaches the object manager unparsed, so only \\ separates it |
| [`wide_root`](#wide_root) | the units of an absolute path that name its root: the drive, the share, or what follows \\\\?\\, \\??\\ and \\\\.\\, without the separator after it, and none for a path at the root of the current drive |
| [`call_path`](#call_path) | the path to give a W API for path, made next to the call |
| [`verbatim_dots_resolve`](#verbatim_dots_resolve) | resolve the dot entries of what was joined onto a verbatim path, in place |
| [`rooted_separator`](#rooted_separator) | whether a unit separates the components of an absolute path |
| [`path_is_abs`](#path_is_abs) | whether a path starts at a root or a drive |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `PATH_UNITS` | `usize` | `260` | the units a W API takes in a path that is not verbatim, its terminator included |
| `DIRECTORY_PATH_UNITS` | `usize` | `248` |  |
| `separator` | `u8` | `'\\'` | the separator between the components of a path |

## Types

### WIDE_PATH

```mach
pub rec WIDE_PATH {
    data: *u16;
    size: usize;
}
```

a path in UTF-16, owned until wide_path_dnit

| Field | Type | |
| :--- | :--- | :--- |
| `data` | `*u16` | the nul-terminated units, or nil |
| `size` | `usize` | the bytes allocated for them |

## Functions

### utf8_path

```mach
pub fun utf8_path(input: *u8, output: *WIDE_PATH) i64
```

convert a whole nul-terminated UTF-8 path into an owned wide path, once,
for a primitive to run its wide form

### wide_path_dnit

```mach
pub fun wide_path_dnit(path: *WIDE_PATH)
```

release the units a path owns, leaving it empty

| Parameter | |
| :--- | :--- |
| `path` | the path |

### native_path

```mach
pub fun native_path(path: *u8, out: *std.system.os.shared.NativePath) i64
```

convert a UTF-8 path once into an owned native path, as every UTF-8
primitive does, for a caller that walks the name itself

| Parameter | |
| :--- | :--- |
| `path` | the path |
| `out` | receives the result |
| **returns** | 0, or a negative native code |

### confined_path

```mach
pub fun confined_path(path: *u8, out: *std.system.os.shared.NativePath) i64
```

a confined path, walked a component at a time, converted once: a path over
the converter's limit is ENAMETOOLONG, as each of its components would be

| Parameter | |
| :--- | :--- |
| `path` | the path |
| `out` | receives the result |
| **returns** | 0, or a negative native code |

### native_path_release

```mach
pub fun native_path_release(path: *std.system.os.shared.NativePath)
```

release what native_path or confined_path converted, leaving path empty

| Parameter | |
| :--- | :--- |
| `path` | the path |

### wide_named

```mach
pub fun wide_named(name: *u16) bool
```

a native name the W APIs take: present and not empty, as utf8_path requires

### utf8_component

```mach
pub fun utf8_component(input: *u8, input_length: usize, output: *u16, output_length: *usize) i64
```

convert one UTF-8 component into a caller buffer of MAX_COMPONENT_UNITS units

### wide_dots

```mach
pub fun wide_dots(name: *u16, length: usize) usize
```

which dot entry a component is

| Parameter | |
| :--- | :--- |
| **returns** | 1 for ".", 2 for "..", 0 for any other name |

### wide_ends_in_dots

```mach
pub fun wide_ends_in_dots(path: *u16) bool
```

whether a path ends in a dot entry, and so names a directory by no name of its own

### wide_component

```mach
pub fun wide_component(name: *u16, length: usize) i64
```

a single wide component names one entry: not empty, not a dot entry, and
free of nul, separators and the stream delimiter

### wide_separator

```mach
pub fun wide_separator(unit: u16) bool
```

whether a unit separates path components

| Parameter | |
| :--- | :--- |
| `unit` | the unit |
| **returns** | true for '\\\\' and '/' |

### wide_absolute

```mach
pub fun wide_absolute(path: *u16) bool
```

an absolute path names its object without any directory handle, as on
posix: drive-rooted (C:\\x), root-relative (\\x, on the current drive), UNC
(\\\\server\\share\\x), verbatim (\\\\?\\ or \\??\\) and device (\\\\.\\)

### wide_verbatim

```mach
pub fun wide_verbatim(path: *u16) bool
```

a verbatim path reaches the object manager unparsed, so only \\ separates it. it
starts with \\\\?\\, or with \\??\\, the object manager's own name for the same place

### wide_root

```mach
pub fun wide_root(path: *u16) usize
```

the units of an absolute path that name its root: the drive, the share, or
what follows \\\\?\\, \\??\\ and \\\\.\\, without the separator after it, and none for a
path at the root of the current drive

### call_path

```mach
pub fun call_path(path: *u16, limit: usize, out: *std.system.os.shared.NativePath) i64
```

the path to give a W API for path, made next to the call

the path itself wherever it fits the call once absolute. a longer one goes
verbatim, which holds up to 32767 units, and since a verbatim path is not
parsed it is made absolute and normal first, as the call does with any other.
a long path under \\??\\ goes under \\\\?\\, since CreateDirectoryW holds only that
one to no limit. a path the system cannot make absolute is left for the call to
refuse

| Parameter | |
| :--- | :--- |
| `path` | the nul-terminated path, which outlives out |
| `limit` | the units the call takes, PATH_UNITS or DIRECTORY_PATH_UNITS |
| `out` | receives the path, borrowed or owned, released with native_path_release |
| **returns** | 0, or ENOMEM, which leaves nothing to release |

### verbatim_dots_resolve

```mach
pub fun verbatim_dots_resolve(path: *u16, from: usize)
```

resolve the dot entries of what was joined onto a verbatim path, in place

win32 parses no verbatim path, so a dot entry in one is a name like any other.
what was joined on is resolved here, and the names before it stay as they are
unless a ".." drops them. the root is never dropped

| Parameter | |
| :--- | :--- |
| `path` | the nul-terminated verbatim path, only '\\\\' between its components |
| `from` | the unit the joined part starts at, just past a separator |

### rooted_separator

```mach
pub fun rooted_separator(unit: u16, verbatim: bool) bool
```

whether a unit separates the components of an absolute path

| Parameter | |
| :--- | :--- |
| `unit` | the unit |
| `verbatim` | whether the path is verbatim, where only '\\\\' separates |
| **returns** | true when it does |

### path_is_abs

```mach
pub fun path_is_abs(p: *u16) bool
```

whether a path starts at a root or a drive

| Parameter | |
| :--- | :--- |
| `p` | the nul-terminated path |
| **returns** | true when it does |

