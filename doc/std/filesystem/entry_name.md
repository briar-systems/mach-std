[std](../README.md) / [filesystem](README.md) / **entry_name**

# std.filesystem.entry_name

the rules for single entry names shared by the filesystem, removal and
transaction modules

each rule takes the unit as a parameter, so a UTF-8 name and a name in
std.runtime.native units are judged by the same code

Source: [`src/filesystem/entry_name.mach`](../../../src/filesystem/entry_name.mach)

Uses types from [`std.allocator`](../allocator.md).

| Functions | |
| :--- | :--- |
| [`is_dot_span`](#is_dot_span) | check whether a name is "." or ".." |
| [`is_dot`](#is_dot) | check whether a nul-terminated name is "." or ".." |
| [`is_component`](#is_component) | check whether a name is one path component on every host |
| [`put_digits`](#put_digits) | spell random bytes in lowercase hex, without a terminator |
| [`temporary`](#temporary) | build the temporary name a tag and random bytes spell |
| [`is_temporary`](#is_temporary) | check whether a name is one temporary builds from a tag |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `RANDOM_BYTES` | `usize` | `8` | random bytes behind a temporary name |
| `RANDOM_DIGITS` | `usize` | `2 * RANDOM_BYTES` | hex digits a temporary name spells them in |

## Functions

### is_dot_span

```mach
pub fun is_dot_span[T](name: *T, length: usize) bool
```

check whether a name is "." or ".."

| Parameter | |
| :--- | :--- |
| `name` | the first unit of the name, which needs no terminator |
| `length` | its length in units |
| **returns** | true for either dot entry |

### is_dot

```mach
pub fun is_dot[T](name: *T) bool
```

check whether a nul-terminated name is "." or ".."

| Parameter | |
| :--- | :--- |
| `name` | the name, not nil |
| **returns** | true for either dot entry |

### is_component

```mach
pub fun is_component[T](name: *T) bool
```

check whether a name is one path component on every host

"." and ".." are refused because they do not name an entry of their
directory, and both separators are refused wherever the name is used, because
it is resolved against a directory handle and must not walk.

| Parameter | |
| :--- | :--- |
| `name` | the nul-terminated name, or nil |
| **returns** | true for a non-empty name with no separator that is not a dot entry |

### put_digits

```mach
pub fun put_digits[T](out: *T, rnd: *u8)
```

spell random bytes in lowercase hex, without a terminator

| Parameter | |
| :--- | :--- |
| `out` | receives RANDOM_DIGITS units |
| `rnd` | RANDOM_BYTES bytes |

### temporary

```mach
pub fun temporary[T](alloc: *std.allocator.Allocator, tag: str, rnd: *u8) res[*T, std.allocator.Error]
```

build the temporary name a tag and random bytes spell

its length depends on the tag alone, never on the entry the temporary stands
in for, so any name the filesystem takes can have one beside it.

| Parameter | |
| :--- | :--- |
| `alloc` | allocator for the name |
| `tag` | the ASCII text in front of the digits |
| `rnd` | RANDOM_BYTES bytes |
| **returns** | the nul-terminated name, or the allocator's refusal |

### is_temporary

```mach
pub fun is_temporary[T](name: *T, tag: str) bool
```

check whether a name is one temporary builds from a tag

| Parameter | |
| :--- | :--- |
| `name` | the nul-terminated name, not nil |
| `tag` | the text the temporary was built with |
| **returns** | true for the tag and exactly RANDOM_DIGITS lowercase hex digits |

