[std](../README.md) / [system](README.md) / **file_identity**

# std.system.file_identity

observational identity within one host and its current mounted namespace

Source: [`src/system/file_identity.mach`](../../../src/system/file_identity.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Access`](#access) | `def` | maximum access authorized while retaining identity, never a required upgrade |
| [`Identity`](#identity) | `rec` | opaque to filesystem callers, native producers initialize every byte |

| Functions | |
| :--- | :--- |
| [`equal`](#equal) | compare two identities byte for byte |
| [`lasting`](#lasting) | whether an identity names its file for as long as the file exists |
| [`encode`](#encode) | write an identity as 82 lowercase hex digits and a terminating nul |
| [`decode`](#decode) | only the complete current representation is accepted |
| [`native`](#native) | build an identity from a backend's volume and file numbers |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `METADATA_ONLY` | `Access` | `0` | the file is opened for its metadata alone |
| `READ_AUTHORIZED` | `Access` | `1` | the file may be opened for reading |
| `LINUX_LOCAL` | `u8` | `1` | the backend in byte 0 of an identity: a linux file |
| `DARWIN_LOCAL` | `u8` | `2` | a darwin file |
| `WINDOWS_LOCAL` | `u8` | `3` | a windows file with a stable file id |
| `WASI_LOCAL` | `u8` | `4` | a wasi file |
| `WINDOWS_ENTRY` | `u8` | `5` | a windows volume with no stable file id, such as fat or exfat: the volume serial and the 64-bit file index, which names the file's directory entry |
| `TEXT_CAPACITY` | `usize` | `83` | the buffer encode needs: 82 hex digits and a terminating nul |

## Types

### Access

```mach
pub def Access: u8
```

maximum access authorized while retaining identity, never a required upgrade

### Identity

```mach
pub rec Identity {
    representation: [41]u8;
}
```

opaque to filesystem callers, native producers initialize every byte

byte 0 is the backend, bytes 1 to 16 are zero, bytes 17 to 24 hold the
volume and 25 to 32 the file number, little-endian. bytes 33 to 40 are zero
except for WINDOWS_LOCAL, whose file id is 128 bits

| Field | Type | |
| :--- | :--- | :--- |
| `representation` | `[41]u8` | the 41 identity bytes |

## Functions

### equal

```mach
pub fun equal(a: Identity, b: Identity) bool
```

compare two identities byte for byte

| Parameter | |
| :--- | :--- |
| `a` | first identity |
| `b` | second identity |
| **returns** | true when both are well formed and identical |

### lasting

```mach
pub fun lasting(value: Identity) bool
```

whether an identity names its file for as long as the file exists

a WINDOWS_ENTRY identity names a directory entry: two entries that exist at
once differ, but a file's entry can move when the file is renamed or its
directory is reorganized, and a freed entry is reused by the next file made
there. it compares soundly only between observations taken while the file
stays open and unrenamed, never across a close or once stored for later

| Parameter | |
| :--- | :--- |
| `value` | a well-formed identity |
| **returns** | false for WINDOWS_ENTRY, true for every other backend |

### encode

```mach
pub fun encode(value: Identity, out: *u8, capacity: usize) bool
```

write an identity as 82 lowercase hex digits and a terminating nul

failure leaves the output untouched

| Parameter | |
| :--- | :--- |
| `value` | identity to encode |
| `out` | destination buffer |
| `capacity` | bytes at out, at least TEXT_CAPACITY |
| **returns** | false for a nil out, a short buffer or a malformed identity |

### decode

```mach
pub fun decode(text: str, out: *Identity) bool
```

only the complete current representation is accepted

| Parameter | |
| :--- | :--- |
| `text` | 82 hex digits as encode writes them |
| `out` | receives the identity, untouched on failure |
| **returns** | false for nil operands, a wrong length, bad digits or a malformed identity |

### native

```mach
pub fun native(backend: u8, volume: u64, file: u64) Identity
```

build an identity from a backend's volume and file numbers

| Parameter | |
| :--- | :--- |
| `backend` | one of the *_LOCAL backend bytes |
| `volume` | volume or device number |
| `file` | file number within the volume |
| **returns** | the identity, every other byte zero |

