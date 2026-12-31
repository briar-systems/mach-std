[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [wasi](README.md) / **shared**

# std.system.os.wasi.shared

what every wasi row shares: the contract's constants, the native codes and
the pages of linear memory, which std.memory.linear keeps

a wasi errno crosses the contract negated, as an errno does on linux and
darwin. the numbers are the ones the interface states, so a native code is the
host's own value. two of them have no contract meaning of their own and read
as the code that does: nosys as ENOTSUP, and notcapable, a path the host holds
outside what the program was given, as EACCES.

Source: [`src/system/os/wasi/shared.mach`](../../../../../src/system/os/wasi/shared.mach)

| Functions | |
| :--- | :--- |
| [`code`](#code) | the contract's code for what the host returned |
| [`error_message`](#error_message) | the native text for a negative code |
| [`allocate_aligned`](#allocate_aligned) | allocate pages aligned to align |
| [`grow`](#grow) | grow pages in place, since linear memory never moves a byte |
| [`deallocate`](#deallocate) | keep pages for the next allocate, merged with their neighbours |
| [`reserve`](#reserve) | linear memory has no reservation, so the whole range is taken zero filled now and commit has nothing left to do |
| [`commit`](#commit) | every page reserve returned is already usable |
| [`map_alignment`](#map_alignment) | the alignment map_file requires of an offset, the wasm page size |
| [`map_guarded`](#map_guarded) | storage for span bytes between two pages, which cannot be guarded here |
| [`map_secret`](#map_secret) | linear memory cannot be locked, so mapping a locked span always fails |
| [`protect`](#protect) | linear memory has one protection, every page readable and writable |
| [`lock`](#lock) | linear memory cannot be locked, so locking a region always fails |
| [`unlock`](#unlock) | linear memory cannot be locked, so unlocking a region always fails |
| [`advise`](#advise) | linear memory takes no access advice, so advising always fails |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `separator` | `u8` | `'/'` |  |
| `STDIN_FD` | `i32` | `0` |  |
| `STDOUT_FD` | `i32` | `1` |  |
| `STDERR_FD` | `i32` | `2` |  |
| `O_RDONLY` | `i32` | `0` |  |
| `O_WRONLY` | `i32` | `1` |  |
| `O_RDWR` | `i32` | `2` |  |
| `O_CREAT` | `i32` | `64` |  |
| `O_EXCL` | `i32` | `128` |  |
| `O_TRUNC` | `i32` | `512` |  |
| `O_APPEND` | `i32` | `1024` |  |
| `O_NONBLOCK` | `i32` | `0o4000` |  |
| `O_DIRECTORY` | `i32` | `0o200000` |  |
| `O_NOFOLLOW` | `i32` | `0o400000` |  |
| `AT_FDCWD` | `i32` | `-100` | the preview has no working directory, so this names the root the preopens hang off |
| `AT_SYMLINK_NOFOLLOW` | `i32` | `0x100` |  |
| `AT_REMOVEDIR` | `i32` | `0x200` |  |
| `X_OK` | `i32` | `1` | the access mode that asks whether a file may be executed |
| `LOCK_SH` | `i32` | `1` |  |
| `LOCK_EX` | `i32` | `2` |  |
| `LOCK_NB` | `i32` | `4` |  |
| `LOCK_UN` | `i32` | `8` |  |
| `S_IFMT` | `u32` | `0o170000` |  |
| `S_IFDIR` | `u32` | `0o040000` |  |
| `S_IFREG` | `u32` | `0o100000` |  |
| `S_IFLNK` | `u32` | `0o120000` |  |
| `WNOHANG` | `i32` | `1` |  |
| `WUNTRACED` | `i32` | `2` |  |
| `WCONTINUED` | `i32` | `8` |  |
| `CLOCK_REALTIME` | `i32` | `0` |  |
| `CLOCK_MONOTONIC` | `i32` | `1` |  |
| `E2BIG` | `i64` | `-1` |  |
| `EACCES` | `i64` | `-2` |  |
| `EADDRINUSE` | `i64` | `-3` |  |
| `EAGAIN` | `i64` | `-6` |  |
| `EBADF` | `i64` | `-8` |  |
| `EBUSY` | `i64` | `-10` |  |
| `ECANCELED` | `i64` | `-11` |  |
| `ECHILD` | `i64` | `-12` |  |
| `ECONNABORTED` | `i64` | `-13` |  |
| `ECONNREFUSED` | `i64` | `-14` |  |
| `ECONNRESET` | `i64` | `-15` |  |
| `EEXIST` | `i64` | `-20` |  |
| `EFAULT` | `i64` | `-21` |  |
| `EHOSTUNREACH` | `i64` | `-23` |  |
| `EINTR` | `i64` | `-27` |  |
| `EINVAL` | `i64` | `-28` |  |
| `EIO` | `i64` | `-29` |  |
| `EISDIR` | `i64` | `-31` |  |
| `ELOOP` | `i64` | `-32` |  |
| `EMFILE` | `i64` | `-33` |  |
| `ENAMETOOLONG` | `i64` | `-37` |  |
| `ENETUNREACH` | `i64` | `-40` |  |
| `ENFILE` | `i64` | `-41` |  |
| `ENODEV` | `i64` | `-43` |  |
| `ENOENT` | `i64` | `-44` |  |
| `ENOMEM` | `i64` | `-48` |  |
| `ENOSPC` | `i64` | `-51` |  |
| `ENOSYS` | `i64` | `-52` |  |
| `ENOTCONN` | `i64` | `-53` |  |
| `ENOTDIR` | `i64` | `-54` |  |
| `ENOTEMPTY` | `i64` | `-55` |  |
| `ENOTSUP` | `i64` | `-58` |  |
| `ENXIO` | `i64` | `-60` |  |
| `EPERM` | `i64` | `-63` |  |
| `EPIPE` | `i64` | `-64` |  |
| `ERANGE` | `i64` | `-68` |  |
| `EROFS` | `i64` | `-69` |  |
| `ESRCH` | `i64` | `-71` |  |
| `ETIMEDOUT` | `i64` | `-73` |  |
| `ETXTBSY` | `i64` | `-74` |  |
| `ENOTCAPABLE` | `i64` | `-76` |  |

## Functions

### code

```mach
pub fun code(errno: i32) i64
```

the contract's code for what the host returned

| Parameter | |
| :--- | :--- |
| `errno` | the host's errno, zero for success |
| **returns** | zero, or the negative native code |

### error_message

```mach
pub fun error_message(code: i64) str
```

the native text for a negative code

### allocate_aligned

```mach
pub fun allocate_aligned(size: usize, align: usize) ptr
```

allocate pages aligned to align. linear memory pages are already 64 KiB
aligned, so alignments past the wasm page size are refused

| Parameter | |
| :--- | :--- |
| `size` | bytes wanted, 0 returns nil |
| `align` | alignment in bytes, a power of two at most page_size() |
| **returns** | the aligned pages, released with deallocate, or nil on failure |

### grow

```mach
pub fun grow(p: ptr, size: usize, new_size: usize, align: usize) ptr
```

grow pages in place, since linear memory never moves a byte

| Parameter | |
| :--- | :--- |
| `p` | the pages |
| `size` | their size |
| `new_size` | the size wanted |
| `align` | the alignment a moved start would keep, unused |
| **returns** | p when grown, or nil with the pages untouched |

### deallocate

```mach
pub fun deallocate(p: ptr, size: usize) i64
```

keep pages for the next allocate, merged with their neighbours

| Parameter | |
| :--- | :--- |
| `p` | the pages, on a page boundary |
| `size` | their size in bytes |
| **returns** | 0, or EINVAL for an address off a page |

### reserve

```mach
pub fun reserve(size: usize) ptr
```

linear memory has no reservation, so the whole range is taken zero filled
now and commit has nothing left to do

| Parameter | |
| :--- | :--- |
| `size` | bytes wanted |
| **returns** | the pages, released with deallocate, or nil when memory is exhausted |

### commit

```mach
pub fun commit(p: ptr, size: usize) i64
```

every page reserve returned is already usable

| Parameter | |
| :--- | :--- |
| **returns** | always 0 |

### map_alignment

```mach
pub fun map_alignment() usize
```

the alignment map_file requires of an offset, the wasm page size

### map_guarded

```mach
pub fun map_guarded(span: usize, page: usize, data: *ptr) i64
```

storage for span bytes between two pages, which cannot be guarded here. the
storage comes from allocate, so it is zero filled and has no typed
alias: std.system.os.secret welds it to its type as every host's mapping is

| Parameter | |
| :--- | :--- |
| `span` | usable bytes, whole pages of the caller's |
| `page` | the caller's page, which divides the wasm page |
| `data` | receives the usable bytes, one page past the start |
| **returns** | 0, or ENOMEM |

### map_secret

```mach
pub fun map_secret(span: usize, page: usize, data: *ptr, locking: *bool) i64
```

linear memory cannot be locked, so mapping a locked span always fails

| Parameter | |
| :--- | :--- |
| `span` | usable bytes |
| `page` | the caller's page |
| `data` | left as it was |
| `locking` | set, since the lock is what fails |
| **returns** | ENOTSUP |

### protect

```mach
pub fun protect(p: ptr, size: usize, prot: u32) i64
```

linear memory has one protection, every page readable and writable

### lock

```mach
pub fun lock(p: ptr, size: usize) i64
```

linear memory cannot be locked, so locking a region always fails

| Parameter | |
| :--- | :--- |
| **returns** | ENOTSUP |

### unlock

```mach
pub fun unlock(p: ptr, size: usize) i64
```

linear memory cannot be locked, so unlocking a region always fails

| Parameter | |
| :--- | :--- |
| **returns** | ENOTSUP |

### advise

```mach
pub fun advise(p: ptr, size: usize, advice: u32) i64
```

linear memory takes no access advice, so advising always fails

| Parameter | |
| :--- | :--- |
| **returns** | ENOTSUP |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `allocate` | `fun` | [`std.memory.linear.allocate`](../../../memory/linear.md#allocate) | whole zero-filled pages, kept ones first |
| `reallocate` | `fun` | [`std.memory.linear.reallocate`](../../../memory/linear.md#reallocate) | resize a page allocation, in place when its pages still hold it |
| `page_size` | `fun` | [`std.memory.linear.page_size`](../../../memory/linear.md#page_size) | the wasm page size, 64 KiB, which every allocation here is counted in |
| `heap_region_base` | `fun` | [`std.memory.linear.heap_region_base`](../../../memory/linear.md#heap_region_base) | the first address past what has been handed out |
| `heap_region_extend` | `fun` | [`std.memory.linear.heap_region_extend`](../../../memory/linear.md#heap_region_extend) | move the region's end up to addr |

