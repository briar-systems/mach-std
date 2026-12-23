[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **location**

# std.system.os.windows.location

the directories and files the system designates: the working and temporary
directories, the known folders and the running executable

Source: [`src/system/os/windows/location.mach`](../../../../../src/system/os/windows/location.mach)

| Functions | |
| :--- | :--- |
| [`SetCurrentDirectoryW`](#setcurrentdirectoryw) | change the working directory of the process |
| [`getcwd`](#getcwd) | get the current working directory |
| [`getcwd_native`](#getcwd_native) | getcwd in UTF-16 units, as the W API gives the path: a directory whose path holds an unpaired surrogate is reported as it is |
| [`known_folder`](#known_folder) | a known folder's path in UTF-8, as SHGetKnownFolderPath gives it for the current user |
| [`executable_path_native`](#executable_path_native) | get the absolute path of the running executable in UTF-16 units, as GetModuleFileNameW gives it: a path that holds an unpaired surrogate is reported as it is |
| [`executable_path`](#executable_path) | get the absolute path of the running executable in UTF-8 |
| [`temp_dir`](#temp_dir) | resolve the directory designated for temporary files |
| [`temp_dir_native`](#temp_dir_native) | temp_dir in UTF-16 units, under the same truncation contract with cap in units |

---

## Functions

### SetCurrentDirectoryW

```mach
#[library("kernel32")]
pub ext fun SetCurrentDirectoryW(p0: *u16) i32
```

change the working directory of the process

### getcwd

```mach
pub fun getcwd(buf: *u8, size: usize) i64
```

get the current working directory

GetCurrentDirectoryW overloads its return: on success it is the length
written, and when the destination is too small it is the size required
INCLUDING the terminator, with nothing written. Passing both through as a
success let a caller read an untouched buffer and believe it held a path, so
the too-small case is reported as ERANGE the way linux and darwin report it.

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the path, excluding the terminator, or negative errno |

### getcwd_native

```mach
pub fun getcwd_native(buf: *u16, size: usize) i64
```

getcwd in UTF-16 units, as the W API gives the path: a directory whose path
holds an unpaired surrogate is reported as it is. size counts units

| Parameter | |
| :--- | :--- |
| `buf` | receives the path |
| `size` | units buf holds |
| **returns** | the units written, or a negative native code |

### known_folder

```mach
pub fun known_folder(id: ptr, buf: *u8, size: usize) i64
```

a known folder's path in UTF-8, as SHGetKnownFolderPath gives it for the
current user

below size the path is copied with its terminator, otherwise nothing is
written and its full length is returned. a path with no UTF-8 spelling is
EINVAL

| Parameter | |
| :--- | :--- |
| `id` | the folder's KNOWNFOLDERID, 16 bytes in the GUID layout |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the path in bytes, excluding the terminator, or a negative native code: the mapped Win32 error, or the negative HRESULT of any other refusal |

### executable_path_native

```mach
pub fun executable_path_native(buf: *u16, size: usize) i64
```

get the absolute path of the running executable in UTF-16 units, as
GetModuleFileNameW gives it: a path that holds an unpaired surrogate is
reported as it is. GetModuleFileNameW truncates to the capacity and returns
it, so a path that fills the buffer is ERANGE, as getcwd_native reports one
that does not fit

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `size` | buffer capacity in units, including room for the terminator |
| **returns** | length of the path in units, excluding the terminator, or a negative native code |

### executable_path

```mach
pub fun executable_path(buf: *u8, size: usize) i64
```

get the absolute path of the running executable in UTF-8

reads the units into a buffer that doubles from MODULE_PATH_PROBE until the
path fits, then converts them once. a path with no UTF-8 spelling is EINVAL,
and one that does not fit `size` is ERANGE, as getcwd reports it

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `size` | buffer capacity in bytes, including room for the terminator |
| **returns** | length of the path, excluding the terminator, or a negative native code |

### temp_dir

```mach
pub fun temp_dir(buf: *u8, cap: usize) i64
```

resolve the directory designated for temporary files

GetTempPathW consults TMP, then TEMP, then USERPROFILE, then the windows
directory, returning the first as a path that ends with a separator. it
follows the getenv truncation contract: ret \< cap means the path was
copied and null-terminated. ret >= cap means the buffer was too small and
ret is the full path length.

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer for the path |
| `cap` | buffer capacity in bytes |
| **returns** | full length of the path, or negative errno |

### temp_dir_native

```mach
pub fun temp_dir_native(buf: *u16, cap: usize) i64
```

temp_dir in UTF-16 units, under the same truncation contract with cap in units

| Parameter | |
| :--- | :--- |
| `buf` | receives the path |
| `cap` | units buf holds |
| **returns** | the path's units, or a negative native code |

