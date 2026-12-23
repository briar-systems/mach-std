[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **link**

# std.system.os.windows.link

reparse points: symlinks, junctions and the identity of a local socket's file

Source: [`src/system/os/windows/link.mach`](../../../../../src/system/os/windows/link.mach)

| Functions | |
| :--- | :--- |
| [`read_link_native`](#read_link_native) | read the target the symlink or directory junction at path holds, in UTF-16 units |
| [`read_link`](#read_link) | read_link_native for a UTF-8 path, the target spelled in UTF-8 |
| [`local_endpoint_identity`](#local_endpoint_identity) | the volume and file index of the AF_UNIX socket a UTF-8 path names |
| [`symlink`](#symlink) | relative targets remain relative, with native separators in the reparse data |
| [`symlink_native`](#symlink_native) | symlink for nul-terminated UTF-16 names, the units unchanged |

---

## Functions

### read_link_native

```mach
pub fun read_link_native(path: *u16, buf: *u16, size: usize) i64
```

read the target the symlink or directory junction at path holds, in UTF-16 units

a relative target is as it was stored. an absolute one is stored under the
object manager's \\??\\, which no win32 path has, so it is given as a drive or
UNC path, or under \\\\?\\ where it names a volume by neither

| Parameter | |
| :--- | :--- |
| `path` | path of the link |
| `buf` | receives the target and its terminator |
| `size` | units buf holds, including room for the terminator |
| **returns** | length of the target in units, excluding the terminator, or a negative native code, EINVAL when path names no link and ERANGE when it does not fit |

### read_link

```mach
pub fun read_link(path: *u8, buf: *u8, size: usize) i64
```

read_link_native for a UTF-8 path, the target spelled in UTF-8

| Parameter | |
| :--- | :--- |
| `path` | path of the link |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the target in bytes, excluding the terminator, or a negative native code, EINVAL when path names no link, ENOTSUP when its target has no UTF-8 spelling, and ERANGE when it does not fit |

### local_endpoint_identity

```mach
pub fun local_endpoint_identity(path: *u8, device: *u64, file: *u64) i64
```

the volume and file index of the AF_UNIX socket a UTF-8 path names

| Parameter | |
| :--- | :--- |
| `path` | the path, nul-terminated UTF-8 |
| `device` | receives the volume serial number |
| `file` | receives the file index |
| **returns** | 0, ENOTSUP when the path is not an AF_UNIX reparse point, or a negative native code |

### symlink

```mach
pub fun symlink(target: *u8, linkpath: *u8) i64
```

relative targets remain relative, with native separators in the reparse data

| Parameter | |
| :--- | :--- |
| `target` | what the link names |
| `linkpath` | the link to make |
| **returns** | 0, or a negative native code |

### symlink_native

```mach
pub fun symlink_native(target: *u16, linkpath: *u16) i64
```

symlink for nul-terminated UTF-16 names, the units unchanged. the target is
copied, since its separators are made native in the copy

| Parameter | |
| :--- | :--- |
| `target` | what the link names |
| `linkpath` | the link to make |
| **returns** | 0, or a negative native code |

