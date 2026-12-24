[std](README.md) / **filesystem**

# std.filesystem

filesystem access over the platform namespace

two layers over the open File of std.io.stream: whole-file convenience
composing std.io (a File adapts to a Reader/Writer, so content flows through
io.read_all/read_exact/write_all rather than hand-rolled loops), and
namespace operations on a Path, opening a File among them.

a file std opens here is not inherited across exec. a caller that passes one
to a program asks with std.system.os.set_inheritable. on linux and darwin one
that takes the number of a closed standard stream is inherited as that stream.

outcomes are the canonical tags. a single native
namespace effect report io_error.Error. a composite operation reports
FsError, which names the step that refused. the existence queries answer
res[bool, io_error.Error], where a missing path is a successful false.

a Path is UTF-8. the *_native calls take a name in std.runtime.native units
instead, UTF-16 on windows and bytes on linux and darwin, such as an
argument from std.runtime.native, and hand it to the OS unchanged. on
windows a name that is not valid UTF-8, one holding an unpaired surrogate,
is reached only through them. a Path is already the native name on linux
and darwin, and on windows it is converted once and then takes the native
call's path to the kernel.

Source: [`src/filesystem.mach`](../../src/filesystem.mach)

Uses types from [`std.allocator`](allocator.md), [`std.filesystem.removal`](filesystem/removal.md), [`std.io.error`](io/error.md).

| Type | | |
| :--- | :--- | :--- |
| [`WithCleanup`](#withcleanup) | `rec` | a failure whose own type has no cleanup slot, with the cleanup that failed after it |
| [`FsError`](#fserror) | `tag` | why a composite filesystem operation refused |
| [`Kind`](#kind) | `def` | what a path resolves to |
| [`Metadata`](#metadata) | `rec` | portable file metadata |
| [`Observation`](#observation) | `rec` | what one look at an open file tells |
| [`SecretBytes`](#secretbytes) | `rec` | a file's bytes in secret-welded storage |
| [`Listed`](#listed) | `tag` | one read_dir entry: its name in UTF-8, or, for an entry with no UTF-8 spelling, which only a windows directory can hold, its name in native units (std.runtime.native.view.NativeName) so the native forms can reach it |
| [`Entry`](#entry) | `rec` | one read_dir_entries entry: what read_dir lists for it, beside the kind the directory itself reports, read without following a symlink |
| [`TempFile`](#tempfile) | `rec` | a created temporary file and its path |
| [`NativeTempFile`](#nativetempfile) | `rec` | a created temporary file named in native units |

| Functions | |
| :--- | :--- |
| [`message`](#message) | a static description of a filesystem failure |
| [`open`](#open) | open a file for reading |
| [`open_native`](#open_native) | open a file for reading by a name in native units |
| [`create`](#create) | create or truncate a file for writing |
| [`create_native`](#create_native) | create or truncate a file for writing by a name in native units |
| [`open_append`](#open_append) | open a file for writing at its end, creating it when missing |
| [`open_append_native`](#open_append_native) | open_append for a name in native units |
| [`read_bytes`](#read_bytes) | read an entire file into an allocated byte buffer |
| [`read_bytes_native`](#read_bytes_native) | read_bytes for a name in native units |
| [`read_string`](#read_string) | read an entire file into an allocated, null-terminated string |
| [`read_string_native`](#read_string_native) | read_string for a name in native units |
| [`read_secret_of`](#read_secret_of) | read an entire open file straight into secret-welded storage |
| [`read_secret`](#read_secret) | read an entire file by path straight into secret-welded storage |
| [`read_secret_native`](#read_secret_native) | read_secret for a name in native units |
| [`write_bytes`](#write_bytes) | write bytes to a file, creating or truncating it |
| [`write_bytes_native`](#write_bytes_native) | write_bytes for a name in native units |
| [`write_bytes_sparse`](#write_bytes_sparse) | write_bytes, leaving each long run of zeros as a hole |
| [`write_bytes_sparse_native`](#write_bytes_sparse_native) | write_bytes_sparse for a name in native units |
| [`append_bytes`](#append_bytes) | append bytes to the end of a file, creating it when missing |
| [`append_bytes_native`](#append_bytes_native) | append_bytes for a name in native units |
| [`replace_bytes_atomic`](#replace_bytes_atomic) | replace a file with complete bytes through a durable sibling temporary |
| [`replace_bytes_atomic_sparse`](#replace_bytes_atomic_sparse) | replace_bytes_atomic, leaving each long run of zeros as a hole, as write_bytes_sparse does |
| [`replace_bytes_atomic_native`](#replace_bytes_atomic_native) | replace_bytes_atomic for a name in native units |
| [`replace_bytes_atomic_sparse_native`](#replace_bytes_atomic_sparse_native) | replace_bytes_atomic_sparse for a name in native units |
| [`identity_equal`](#identity_equal) | check whether two identity observations name the same file |
| [`identity_lasting`](#identity_lasting) | whether an identity names its file for as long as the file exists, false where the volume identifies only a directory entry (fat and exfat on windows), which holds only while the file stays open and unrenamed |
| [`identity_of`](#identity_of) | observations do not retain an object or imply unchanged contents |
| [`identity_link`](#identity_link) | the final symlink itself is observed and unsupported domains remain explicit |
| [`identity_link_native`](#identity_link_native) | identity_link for a name in native units |
| [`metadata_link_at_native`](#metadata_link_at_native) | metadata_link for a name in native units, resolved from an open directory without opening what it names, so a pipe or an unreadable file answers too |
| [`identity_link_at_native`](#identity_link_at_native) | identity_link for a name in native units, resolved from an open directory |
| [`stat_of`](#stat_of) | metadata for an open file |
| [`observe`](#observe) | metadata and identity for an open file, for the cost of one of them where the host answers both at once |
| [`metadata`](#metadata-1) | metadata for a path, following a final symbolic link |
| [`metadata_native`](#metadata_native) | metadata for a name in native units, following a final symbolic link |
| [`metadata_link`](#metadata_link) | metadata for a path without following a final symbolic link |
| [`metadata_link_native`](#metadata_link_native) | metadata_link for a name in native units |
| [`meta_is_dir`](#meta_is_dir) | check whether metadata describes a directory |
| [`meta_is_file`](#meta_is_file) | check whether metadata describes a regular file |
| [`meta_is_symlink`](#meta_is_symlink) | check whether metadata describes a symbolic link |
| [`exists`](#exists) | check whether a path exists (as any entry, including a broken symlink) |
| [`exists_native`](#exists_native) | exists for a name in native units |
| [`is_file`](#is_file) | check whether a path is an existing regular file (following symlinks) |
| [`is_file_native`](#is_file_native) | is_file for a name in native units |
| [`is_dir`](#is_dir) | check whether a path is an existing directory (following symlinks) |
| [`is_dir_native`](#is_dir_native) | is_dir for a name in native units |
| [`is_symlink`](#is_symlink) | check whether a path is a symbolic link (not following it) |
| [`is_symlink_native`](#is_symlink_native) | is_symlink for a name in native units |
| [`create_dir`](#create_dir) | create a single directory |
| [`create_dir_native`](#create_dir_native) | create a single directory by a name in native units |
| [`remove_file`](#remove_file) | remove a single file or symbolic link |
| [`remove_file_native`](#remove_file_native) | remove a single file or symbolic link by a name in native units |
| [`remove_dir`](#remove_dir) | remove an empty directory |
| [`remove_dir_native`](#remove_dir_native) | remove an empty directory by a name in native units |
| [`rename`](#rename) | rename or move a file or directory |
| [`rename_native`](#rename_native) | rename or move by names in native units, as rename does |
| [`symlink`](#symlink) | create a symbolic link at linkpath pointing to target |
| [`symlink_native`](#symlink_native) | create a symbolic link by names in native units, as symlink does |
| [`resolve_link`](#resolve_link) | follow a symbolic link to the name its chain ends at |
| [`read_dir`](#read_dir) | list the entries of a directory, excluding "." and ".." |
| [`read_dir_entries`](#read_dir_entries) | list the entries of a directory with the kind of each, excluding "." and ".." |
| [`read_dir_native`](#read_dir_native) | read_dir for a directory named in native units, every entry named in them |
| [`listed_dnit`](#listed_dnit) | release a read_dir result: every name, then the vector |
| [`entries_dnit`](#entries_dnit) | release a read_dir_entries result: every name, then the vector |
| [`native_names_dnit`](#native_names_dnit) | release a read_dir_native result: every name, then the vector |
| [`create_dir_all`](#create_dir_all) | create a directory and every missing parent (mkdir -p) |
| [`create_dir_all_native`](#create_dir_all_native) | create_dir_all for a name in native units, its parents walked in the same units |
| [`remove_all`](#remove_all) | recursively remove a file, directory tree, or symbolic link (rm -rf) |
| [`remove_all_native`](#remove_all_native) | remove_all for a name in native units |
| [`temp_create`](#temp_create) | create a uniquely named temporary file under the OS temp directory |
| [`temp_create_native`](#temp_create_native) | create a uniquely named temporary file under the OS temp directory, named in native units from temp_dir_native, so a temp directory whose path has no UTF-8 spelling still holds it |
| [`temp_remove_native`](#temp_remove_native) | remove a native temporary file from disk |
| [`temp_close_and_remove_native`](#temp_close_and_remove_native) | close and remove a native temporary file, as temp_close_and_remove does |
| [`temp_path`](#temp_path) | the path of a temporary file |
| [`temp_close`](#temp_close) | close a temporary file without removing it |
| [`temp_remove`](#temp_remove) | remove a temporary file from disk |
| [`temp_close_and_remove`](#temp_close_and_remove) | close and remove a temporary file |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `KIND_OTHER` | `Kind` | `0` | anything the other kinds do not name |
| `KIND_FILE` | `Kind` | `1` | a regular file |
| `KIND_DIR` | `Kind` | `2` | a directory |
| `KIND_SYMLINK` | `Kind` | `3` | a symbolic link |

## Types

### WithCleanup

```mach
pub rec WithCleanup[E] {
    error:        E;
    cleanup_code: i64;
}
```

a failure whose own type has no cleanup slot, with the cleanup that failed after it

| Field | Type | |
| :--- | :--- | :--- |
| `[E]` |  | the failure's type |
| `error` | `E` | the primary failure |
| `cleanup_code` | `i64` | first secondary cleanup failure, zero when none was observed |

### FsError

```mach
pub tag FsError: u8 {
    io:      std.io.error.Error;
    alloc:   WithCleanup[std.allocator.Error];
    read:    WithCleanup[ReadError];
    write:   WithCleanup[WriteError];
    removal: std.filesystem.removal.Error;
    exhausted;
    published: std.io.error.Error;
}
```

why a composite filesystem operation refused

whatever refused first is the outcome. a close or removal that failed after it
is the payload's cleanup_code

| Case | Payload | |
| :--- | :--- | :--- |
| `io` | `std.io.error.Error` | a native refusal, with its operation |
| `alloc` | `WithCleanup[std.allocator.Error]` | the allocator refused |
| `read` | `WithCleanup[ReadError]` | the content read failed. a refused allocation is alloc instead |
| `write` | `WithCleanup[WriteError]` | the content write failed. the error holds the persisted prefix |
| `removal` | `std.filesystem.removal.Error` | a recursive removal refused, by containment or natively |
| `exhausted` |  | every candidate temporary name was taken |
| `published` | `std.io.error.Error` | the replacement is visible, but the directory flush after it failed |

### Kind

```mach
pub def Kind: u8
```

what a path resolves to

### Metadata

```mach
pub rec Metadata {
    kind:     Kind;
    size:     usize;
    mode:     u32;
    modified: Time;
    accessed: Time;
    created:  opt[Time];
}
```

portable file metadata

| Field | Type | |
| :--- | :--- | :--- |
| `kind` | `Kind` | file, directory, symlink, or other |
| `size` | `usize` | size in bytes |
| `mode` | `u32` | raw type and permission bits (POSIX, synthesized on windows), the type alone where capability.HAS_FILE_MODES is false |
| `modified` | `Time` | last modification time |
| `accessed` | `Time` | last access time |
| `created` | `opt[Time]` | birth time when the platform and filesystem record one, else none |

### Observation

```mach
pub rec Observation {
    metadata: Metadata;
    identity: Identity;
}
```

what one look at an open file tells

| Field | Type | |
| :--- | :--- | :--- |
| `metadata` | `Metadata` | as stat_of gives it |
| `identity` | `Identity` | as identity_of gives it |

### SecretBytes

Only where `capability.HAS_PAGES`.

```mach
pub rec SecretBytes {
    data: *^u8;
    size: usize;
}
```

a file's bytes in secret-welded storage

| Field | Type | |
| :--- | :--- | :--- |
| `data` | `*^u8` | allocation from std.memory.secret, nil for an empty file |
| `size` | `usize` | byte count, and the size to release with secret.deallocate |

### Listed

```mach
pub tag Listed: u8 {
    name:        str;
    unspellable: NativeName;
}
```

one read_dir entry: its name in UTF-8, or, for an entry with no UTF-8
spelling, which only a windows directory can hold, its name in native units
(std.runtime.native.view.NativeName) so the native forms can reach it. each
is owned by the caller's allocator

| Case | Payload | |
| :--- | :--- | :--- |
| `name` | `str` | the name in UTF-8 |
| `unspellable` | `NativeName` | the name in native units |

### Entry

```mach
pub rec Entry {
    listed: Listed;
    kind:   opt[Kind];
}
```

one read_dir_entries entry: what read_dir lists for it, beside the kind the
directory itself reports, read without following a symlink. on windows every
reparse point is a symlink, as metadata_link classifies it there

| Field | Type | |
| :--- | :--- | :--- |
| `listed` | `Listed` | the entry's name, owned by the caller's allocator as in read_dir |
| `kind` | `opt[Kind]` | the entry's kind, none where the filesystem reports no type for it (DT_UNKNOWN), which metadata_link then answers |

### TempFile

```mach
pub rec TempFile {
    file: File;
    path: Path;
}
```

a created temporary file and its path

| Field | Type | |
| :--- | :--- | :--- |
| `file` | `File` | the open handle |
| `path` | `Path` | the allocated path (freed with the caller's allocator) |

### NativeTempFile

```mach
pub rec NativeTempFile {
    file: File;
    name: *Unit;
}
```

a created temporary file named in native units

| Field | Type | |
| :--- | :--- | :--- |
| `file` | `File` | the open handle |
| `name` | `*Unit` | the allocated nul-terminated name, freed with the caller's allocator with path.native_free |

## Functions

### message

```mach
pub fun message(e: FsError) str
```

a static description of a filesystem failure

| Parameter | |
| :--- | :--- |
| `e` | the error |
| **returns** | static text |

### open

```mach
pub fun open(p: Path) res[File, std.io.error.Error]
```

open a file for reading

| Parameter | |
| :--- | :--- |
| `p` | file path |
| **returns** | the open file, or the native refusal |

### open_native

```mach
pub fun open_native(name: *Unit) res[File, std.io.error.Error]
```

open a file for reading by a name in native units

| Parameter | |
| :--- | :--- |
| `name` | nul-terminated name, as std.runtime.native gives an argument |
| **returns** | the open file, or the native refusal |

### create

```mach
pub fun create(p: Path, mode: i32) res[File, std.io.error.Error]
```

create or truncate a file for writing

| Parameter | |
| :--- | :--- |
| `p` | file path |
| `mode` | permission bits for a newly created file |
| **returns** | the open file, or the native refusal |

### create_native

```mach
pub fun create_native(name: *Unit, mode: i32) res[File, std.io.error.Error]
```

create or truncate a file for writing by a name in native units

| Parameter | |
| :--- | :--- |
| `name` | nul-terminated name in native units |
| `mode` | permission bits for a newly created file |
| **returns** | the open file, or the native refusal |

### open_append

```mach
pub fun open_append(p: Path, mode: i32) res[File, std.io.error.Error]
```

open a file for writing at its end, creating it when missing

every write lands at the file's end at the moment of the write, whatever
other writers did since

| Parameter | |
| :--- | :--- |
| `p` | file path |
| `mode` | permission bits for a newly created file |
| **returns** | the open file, or the native refusal |

### open_append_native

```mach
pub fun open_append_native(name: *Unit, mode: i32) res[File, std.io.error.Error]
```

open_append for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| `mode` | permission bits for a created file |
| **returns** | the file positioned to append, or the failure |

### read_bytes

```mach
pub fun read_bytes(a: *std.allocator.Allocator, p: Path) res[Vector[u8], FsError]
```

read an entire file into an allocated byte buffer

the content is everything read up to the end of the file, embedded NUL bytes
included. a regular file's stat'ed size only sizes the first buffer, so a
file of that size takes one allocation, one that holds fewer bytes (sysfs
reports a page, or a file shrinks under the read) yields what it holds, and
one that holds more grows the buffer. anything else (pipes, special files,
files that report no size) grows as it reads. a refused allocation is alloc.
the caller owns the returned vector. on failure nothing is owned.

| Parameter | |
| :--- | :--- |
| `a` | allocator for the result |
| `p` | file path |
| **returns** | the file contents, or why they could not be read |

### read_bytes_native

```mach
pub fun read_bytes_native(a: *std.allocator.Allocator, name: *Unit) res[Vector[u8], FsError]
```

read_bytes for a name in native units

| Parameter | |
| :--- | :--- |
| `a` | allocator that owns the result |
| `name` | the name in native units |
| **returns** | the content, or why it could not be read |

### read_string

```mach
pub fun read_string(a: *std.allocator.Allocator, p: Path) res[str, FsError]
```

read an entire file into an allocated, null-terminated string

the content is everything read up to the end of the file, as read_bytes reads
it, in a buffer of exactly the content and its terminator. a regular file of
its stat'ed size is allocated once. it is for text, since binary content with
embedded NUL bytes loses its length to the first NUL when read through
str_len. a refused allocation is alloc.

| Parameter | |
| :--- | :--- |
| `a` | allocator for the result |
| `p` | file path |
| **returns** | the file contents, or why they could not be read |

### read_string_native

```mach
pub fun read_string_native(a: *std.allocator.Allocator, name: *Unit) res[str, FsError]
```

read_string for a name in native units

| Parameter | |
| :--- | :--- |
| `a` | allocator that owns the result |
| `name` | the name in native units |
| **returns** | the content as a terminated string, or why it could not be read |

### read_secret_of

Only where `capability.HAS_PAGES`.

```mach
pub fun read_secret_of(f: File) res[SecretBytes, FsError]
```

read an entire open file straight into secret-welded storage

has the kernel read into welded storage through std.io.file.secret.read_at,
so the bytes never pass through public memory. reads are positioned from
offset zero, so the handle's position neither matters nor moves, and the
handle stays open for the caller to close. a caller that checks the file
before trusting it checks and reads this one handle.

only a regular file is read, anything else is io UNSUPPORTED. a nonzero
stat'ed size is allocated once and read up to that size, so bytes appended
after the stat are not read, and a file holding fewer (sysfs reports a
page) yields what it holds. a file that reports no size, as procfs files
do, is read to its end into storage that grows, so an empty file also needs
storage the host can lock. the caller owns the result and releases it with
std.memory.secret.deallocate(data, size). the storage is wiped and
released before any error returns.

| Parameter | |
| :--- | :--- |
| `f` | open file to read |
| **returns** | the file contents in welded storage, or why they could not be read |

### read_secret

Only where `capability.HAS_PAGES`.

```mach
pub fun read_secret(p: Path) res[SecretBytes, FsError]
```

read an entire file by path straight into secret-welded storage

opens the path, reads it through read_secret_of and closes it. a refusal
carries any close failure beside it, and a close failure after a
complete read releases the storage and is reported as io.

| Parameter | |
| :--- | :--- |
| `p` | file path |
| **returns** | the file contents in welded storage, or why they could not be read |

### read_secret_native

Only where `capability.HAS_PAGES`.

```mach
pub fun read_secret_native(name: *Unit) res[SecretBytes, FsError]
```

read_secret for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| **returns** | the file contents in welded storage, or why they could not be read |

### write_bytes

```mach
pub fun write_bytes(p: Path, data: *u8, len: usize, mode: i32) err[FsError]
```

write bytes to a file, creating or truncating it

composes io.write_all over the file's Writer. a write failure carries the
persisted prefix. a close failure after a complete write is reported as io,
because the bytes are not known to have reached the file.

| Parameter | |
| :--- | :--- |
| `p` | file path |
| `data` | bytes to write |
| `len` | number of bytes |
| `mode` | permission bits for a newly created file |
| **returns** | ok, or why the bytes are not all in the file |

### write_bytes_native

```mach
pub fun write_bytes_native(name: *Unit, data: *u8, len: usize, mode: i32) err[FsError]
```

write_bytes for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| `data` | the bytes to write |
| `len` | the number of bytes |
| `mode` | permission bits for a created file |
| **returns** | nothing, or why the write failed |

### write_bytes_sparse

```mach
pub fun write_bytes_sparse(p: Path, data: *u8, len: usize, mode: i32) err[FsError]
```

write_bytes, leaving each long run of zeros as a hole

the file reads the same either way. where std.system.capability.HAS_FILE_HOLES
reads true and the filesystem keeps holes, a hole takes no storage, so storage
that runs out later refuses a write into it. a path that is no regular file is
written whole.

| Parameter | |
| :--- | :--- |
| `p` | file path |
| `data` | bytes to write |
| `len` | number of bytes |
| `mode` | permission bits for a newly created file |
| **returns** | ok, or why the bytes are not all in the file |

### write_bytes_sparse_native

```mach
pub fun write_bytes_sparse_native(name: *Unit, data: *u8, len: usize, mode: i32) err[FsError]
```

write_bytes_sparse for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| `data` | the bytes to write |
| `len` | the number of bytes |
| `mode` | permission bits for a created file |
| **returns** | nothing, or why the write failed |

### append_bytes

```mach
pub fun append_bytes(p: Path, data: *u8, len: usize, mode: i32) err[FsError]
```

append bytes to the end of a file, creating it when missing

composes io.write_all over the file's Writer, as write_bytes does. a write
failure carries the persisted prefix. a close failure after a complete write
is reported as io.

| Parameter | |
| :--- | :--- |
| `p` | file path |
| `data` | bytes to append |
| `len` | number of bytes |
| `mode` | permission bits for a newly created file |
| **returns** | ok, or why the bytes are not all in the file |

### append_bytes_native

```mach
pub fun append_bytes_native(name: *Unit, data: *u8, len: usize, mode: i32) err[FsError]
```

append_bytes for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| `data` | the bytes to append |
| `len` | the number of bytes |
| `mode` | permission bits for a created file |
| **returns** | nothing, or why the append failed |

### replace_bytes_atomic

```mach
pub fun replace_bytes_atomic(a: *std.allocator.Allocator, p: Path, data: *u8, len: usize, file_mode: i32, dir_mode: i32) err[FsError]
```

replace a file with complete bytes through a durable sibling temporary

missing parent directories are created before the temporary. the temporary is
created beside the destination with O_EXCL, flushed, and closed before rename,
so readers see either the old file or the complete replacement and a
cross-device rename cannot occur. after rename, the parent directory is
flushed through the platform durability contract. if that final flush
fails, the replacement is already visible: the outcome is `published` with
the flush failure, distinct from every refusal before the rename, after
which the destination is untouched and the temporary is removed.

| Parameter | |
| :--- | :--- |
| `a` | allocator for temporary paths |
| `p` | destination path |
| `data` | bytes to write |
| `len` | number of bytes |
| `file_mode` | permission bits for the replacement file |
| `dir_mode` | permission bits for newly created parent directories |
| **returns** | ok, or why the replacement is not complete and durable |

### replace_bytes_atomic_sparse

```mach
pub fun replace_bytes_atomic_sparse(a: *std.allocator.Allocator, p: Path, data: *u8, len: usize, file_mode: i32, dir_mode: i32) err[FsError]
```

replace_bytes_atomic, leaving each long run of zeros as a hole, as
write_bytes_sparse does

| Parameter | |
| :--- | :--- |
| `a` | allocator for temporary paths |
| `p` | destination path |
| `data` | bytes to write |
| `len` | number of bytes |
| `file_mode` | permission bits for the replacement file |
| `dir_mode` | permission bits for newly created parent directories |
| **returns** | ok, or why the replacement is not complete and durable |

### replace_bytes_atomic_native

```mach
pub fun replace_bytes_atomic_native(a: *std.allocator.Allocator, name: *Unit, data: *u8, len: usize, file_mode: i32, dir_mode: i32) err[FsError]
```

replace_bytes_atomic for a name in native units. the parent walk and the
sibling temporary are in the same units, so the temporary sits beside a
destination whose name has no UTF-8 spelling

| Parameter | |
| :--- | :--- |
| `a` | allocator for the working names, released before returning |
| `name` | nul-terminated destination name in native units |
| `data` | the bytes to write |
| `len` | the number of bytes |
| `file_mode` | permission bits for the new file |
| `dir_mode` | permission bits for created parent directories |
| **returns** | nothing, or why the replacement failed |

### replace_bytes_atomic_sparse_native

```mach
pub fun replace_bytes_atomic_sparse_native(a: *std.allocator.Allocator, name: *Unit, data: *u8, len: usize, file_mode: i32, dir_mode: i32) err[FsError]
```

replace_bytes_atomic_sparse for a name in native units

| Parameter | |
| :--- | :--- |
| `a` | allocator for the working names, released before returning |
| `name` | nul-terminated destination name in native units |
| `data` | the bytes to write |
| `len` | the number of bytes |
| `file_mode` | permission bits for the new file |
| `dir_mode` | permission bits for created parent directories |
| **returns** | nothing, or why the replacement failed |

### identity_equal

```mach
pub fun identity_equal(a: Identity, b: Identity) bool
```

check whether two identity observations name the same file

| Parameter | |
| :--- | :--- |
| `a` | first identity |
| `b` | second identity |
| **returns** | true when both identities are well formed and every byte matches |

### identity_lasting

```mach
pub fun identity_lasting(value: Identity) bool
```

whether an identity names its file for as long as the file exists, false
where the volume identifies only a directory entry (fat and exfat on
windows), which holds only while the file stays open and unrenamed

| Parameter | |
| :--- | :--- |
| `value` | the identity |
| **returns** | true when it outlives the observation that took it |

### identity_of

```mach
pub fun identity_of(f: File) res[Identity, std.io.error.Error]
```

observations do not retain an object or imply unchanged contents

| Parameter | |
| :--- | :--- |
| `f` | an open file |
| **returns** | its identity, or the native refusal |

### identity_link

```mach
pub fun identity_link(p: Path) res[Identity, std.io.error.Error]
```

the final symlink itself is observed and unsupported domains remain explicit

| Parameter | |
| :--- | :--- |
| `p` | path to observe |
| **returns** | the identity, or the native refusal |

### identity_link_native

```mach
pub fun identity_link_native(name: *Unit) res[Identity, std.io.error.Error]
```

identity_link for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| **returns** | the identity, or the native refusal |

### metadata_link_at_native

```mach
pub fun metadata_link_at_native(dir: File, name: *Unit) res[Metadata, std.io.error.Error]
```

metadata_link for a name in native units, resolved from an open directory
without opening what it names, so a pipe or an unreadable file answers too

| Parameter | |
| :--- | :--- |
| `dir` | the open directory a relative name starts from |
| `name` | the name in native units |
| **returns** | the metadata (a symlink reports itself), or the native refusal |

### identity_link_at_native

```mach
pub fun identity_link_at_native(dir: File, name: *Unit) res[Identity, std.io.error.Error]
```

identity_link for a name in native units, resolved from an open directory

| Parameter | |
| :--- | :--- |
| `dir` | the open directory a relative name starts from |
| `name` | the name in native units |
| **returns** | the identity (a symlink reports itself), or the native refusal |

### stat_of

```mach
pub fun stat_of(f: File) res[Metadata, std.io.error.Error]
```

metadata for an open file

| Parameter | |
| :--- | :--- |
| `f` | an open file |
| **returns** | the metadata, or the native refusal |

### observe

```mach
pub fun observe(f: File) res[Observation, std.io.error.Error]
```

metadata and identity for an open file, for the cost of one of them where the
host answers both at once

| Parameter | |
| :--- | :--- |
| `f` | an open file |
| **returns** | both, or the native refusal |

### metadata

```mach
pub fun metadata(p: Path) res[Metadata, std.io.error.Error]
```

metadata for a path, following a final symbolic link

| Parameter | |
| :--- | :--- |
| `p` | path to query |
| **returns** | the metadata, or the native refusal |

### metadata_native

```mach
pub fun metadata_native(name: *Unit) res[Metadata, std.io.error.Error]
```

metadata for a name in native units, following a final symbolic link

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| **returns** | the metadata, or the native refusal |

### metadata_link

```mach
pub fun metadata_link(p: Path) res[Metadata, std.io.error.Error]
```

metadata for a path without following a final symbolic link

| Parameter | |
| :--- | :--- |
| `p` | path to query |
| **returns** | the metadata (a symlink reports itself), or the native refusal |

### metadata_link_native

```mach
pub fun metadata_link_native(name: *Unit) res[Metadata, std.io.error.Error]
```

metadata_link for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| **returns** | the metadata, or the native refusal |

### meta_is_dir

```mach
pub fun meta_is_dir(m: *Metadata) bool
```

check whether metadata describes a directory

| Parameter | |
| :--- | :--- |
| `m` | metadata to check |
| **returns** | true when it describes a directory |

### meta_is_file

```mach
pub fun meta_is_file(m: *Metadata) bool
```

check whether metadata describes a regular file

| Parameter | |
| :--- | :--- |
| `m` | metadata to check |
| **returns** | true when it describes a regular file |

### meta_is_symlink

```mach
pub fun meta_is_symlink(m: *Metadata) bool
```

check whether metadata describes a symbolic link

| Parameter | |
| :--- | :--- |
| `m` | metadata to check |
| **returns** | true when it describes a symbolic link |

### exists

```mach
pub fun exists(p: Path) res[bool, std.io.error.Error]
```

check whether a path exists (as any entry, including a broken symlink)

| Parameter | |
| :--- | :--- |
| `p` | path to query |
| **returns** | true or false when the question could be answered, or the native refusal (permission denied, a symlink loop) when it could not |

### exists_native

```mach
pub fun exists_native(name: *Unit) res[bool, std.io.error.Error]
```

exists for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| **returns** | whether the name exists, or the native refusal |

### is_file

```mach
pub fun is_file(p: Path) res[bool, std.io.error.Error]
```

check whether a path is an existing regular file (following symlinks)

| Parameter | |
| :--- | :--- |
| `p` | path to query |
| **returns** | whether it is, or the native refusal |

### is_file_native

```mach
pub fun is_file_native(name: *Unit) res[bool, std.io.error.Error]
```

is_file for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| **returns** | whether it is, or the native refusal |

### is_dir

```mach
pub fun is_dir(p: Path) res[bool, std.io.error.Error]
```

check whether a path is an existing directory (following symlinks)

| Parameter | |
| :--- | :--- |
| `p` | path to query |
| **returns** | whether it is, or the native refusal |

### is_dir_native

```mach
pub fun is_dir_native(name: *Unit) res[bool, std.io.error.Error]
```

is_dir for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| **returns** | whether it is, or the native refusal |

### is_symlink

```mach
pub fun is_symlink(p: Path) res[bool, std.io.error.Error]
```

check whether a path is a symbolic link (not following it)

| Parameter | |
| :--- | :--- |
| `p` | path to query |
| **returns** | whether it is, or the native refusal |

### is_symlink_native

```mach
pub fun is_symlink_native(name: *Unit) res[bool, std.io.error.Error]
```

is_symlink for a name in native units

| Parameter | |
| :--- | :--- |
| `name` | the name in native units |
| **returns** | whether it is, or the native refusal |

### create_dir

```mach
pub fun create_dir(p: Path, mode: i32) err[std.io.error.Error]
```

create a single directory

| Parameter | |
| :--- | :--- |
| `p` | directory path |
| `mode` | permission bits |
| **returns** | ok, or the native refusal |

### create_dir_native

```mach
pub fun create_dir_native(name: *Unit, mode: i32) err[std.io.error.Error]
```

create a single directory by a name in native units

| Parameter | |
| :--- | :--- |
| `name` | nul-terminated name in native units |
| `mode` | permission bits |
| **returns** | ok, or the native refusal |

### remove_file

```mach
pub fun remove_file(p: Path) err[std.io.error.Error]
```

remove a single file or symbolic link

| Parameter | |
| :--- | :--- |
| `p` | path to remove |
| **returns** | ok, or the native refusal |

### remove_file_native

```mach
pub fun remove_file_native(name: *Unit) err[std.io.error.Error]
```

remove a single file or symbolic link by a name in native units

| Parameter | |
| :--- | :--- |
| `name` | nul-terminated name in native units |
| **returns** | ok, or the native refusal |

### remove_dir

```mach
pub fun remove_dir(p: Path) err[std.io.error.Error]
```

remove an empty directory

| Parameter | |
| :--- | :--- |
| `p` | directory path to remove |
| **returns** | ok, or the native refusal |

### remove_dir_native

```mach
pub fun remove_dir_native(name: *Unit) err[std.io.error.Error]
```

remove an empty directory by a name in native units

| Parameter | |
| :--- | :--- |
| `name` | nul-terminated name in native units |
| **returns** | ok, or the native refusal |

### rename

```mach
pub fun rename(from: Path, to: Path) err[std.io.error.Error]
```

rename or move a file or directory

An existing destination file is replaced, as POSIX rename does. Replacing an
existing *directory* is not portable: POSIX allows it when the destination is
an empty directory and windows refuses it outright, so callers should not rely
on it.
windows retains open destination handles on supporting local filesystems,
while smb refuses replacement until destination handles close.

| Parameter | |
| :--- | :--- |
| `from` | source path |
| `to` | destination path |
| **returns** | ok, or the native refusal |

### rename_native

```mach
pub fun rename_native(from: *Unit, to: *Unit) err[std.io.error.Error]
```

rename or move by names in native units, as rename does

| Parameter | |
| :--- | :--- |
| `from` | nul-terminated source name in native units |
| `to` | nul-terminated destination name in native units |
| **returns** | ok, or the native refusal |

### symlink

```mach
pub fun symlink(target: Path, linkpath: Path) err[std.io.error.Error]
```

create a symbolic link at linkpath pointing to target

| Parameter | |
| :--- | :--- |
| `target` | path the link points to (stored verbatim) |
| `linkpath` | path of the link to create |
| **returns** | ok, or the native refusal |

### symlink_native

```mach
pub fun symlink_native(target: *Unit, linkpath: *Unit) err[std.io.error.Error]
```

create a symbolic link by names in native units, as symlink does

| Parameter | |
| :--- | :--- |
| `target` | nul-terminated target in native units (stored verbatim) |
| `linkpath` | nul-terminated name of the link in native units |
| **returns** | ok, or the native refusal |

### resolve_link

```mach
pub fun resolve_link(a: *std.allocator.Allocator, p: Path) res[str, FsError]
```

follow a symbolic link to the name its chain ends at

only p itself is followed. a link among the directories it is reached through stays
in the result, which names the same entry either way. the chain ends at the first name
that is no link, whether or not anything exists there, so a dangling link gives the
name a write through it would create. a caller that replaces a file by renaming over it
resolves the name first, so the file changes and the link stays

| Parameter | |
| :--- | :--- |
| `a` | allocator that owns the result |
| `p` | the path, a link or not |
| **returns** | the final name, a copy of p when p is no link, released with str_free, or why it could not be found, LOOP for a chain past 40 links |

### read_dir

```mach
pub fun read_dir(a: *std.allocator.Allocator, p: Path) res[Vector[Listed], FsError]
```

list the entries of a directory, excluding "." and ".."

every entry is listed in directory order. an entry with no UTF-8 spelling
is listed in sequence as unspellable, with its native name, and the listing
goes on. only a fault of the directory itself fails the listing. the vector
and every name are owned by the caller and released with listed_dnit, or
with the whole arena. a failure releases every partial result and reports
the first refusal, with a cursor or descriptor cleanup failure kept beside it.

| Parameter | |
| :--- | :--- |
| `a` | allocator for the vector and each name |
| `p` | directory path |
| **returns** | the child entries, or why they could not be listed |

### read_dir_entries

```mach
pub fun read_dir_entries(a: *std.allocator.Allocator, p: Path) res[Vector[Entry], FsError]
```

list the entries of a directory with the kind of each, excluding "." and ".."

the entries, their order, their ownership and every failure are read_dir's.
the kinds come from the directory listing itself, so a walk asks
metadata_link only for an entry whose kind is none

| Parameter | |
| :--- | :--- |
| `a` | allocator for the vector and each name |
| `p` | directory path |
| **returns** | the child entries, released with entries_dnit, or why they could not be listed |

### read_dir_native

```mach
pub fun read_dir_native(a: *std.allocator.Allocator, p: *Unit) res[Vector[NativeName], FsError]
```

read_dir for a directory named in native units, every entry named in them

| Parameter | |
| :--- | :--- |
| `a` | allocator that owns the result |
| `p` | the directory in native units |
| **returns** | the child names, released with native_names_dnit |

### listed_dnit

```mach
pub fun listed_dnit(entries: *Vector[Listed]) err[std.allocator.Error]
```

release a read_dir result: every name, then the vector

| Parameter | |
| :--- | :--- |
| `entries` | a read_dir result |
| **returns** | ok, or the first refusal the allocator reported, with the listing emptied either way |

### entries_dnit

```mach
pub fun entries_dnit(entries: *Vector[Entry]) err[std.allocator.Error]
```

release a read_dir_entries result: every name, then the vector

| Parameter | |
| :--- | :--- |
| `entries` | a read_dir_entries result |
| **returns** | ok, or the first refusal the allocator reported, with the listing emptied either way |

### native_names_dnit

```mach
pub fun native_names_dnit(names: *Vector[NativeName]) err[std.allocator.Error]
```

release a read_dir_native result: every name, then the vector

| Parameter | |
| :--- | :--- |
| `names` | a read_dir_native result |
| **returns** | ok, or the first refusal the allocator reported, with the listing emptied either way |

### create_dir_all

```mach
pub fun create_dir_all(a: *std.allocator.Allocator, p: Path, mode: i32) err[FsError]
```

create a directory and every missing parent (mkdir -p)

a directory that already exists is success. when the final creation fails
and the path is still not a directory, the creation's refusal is reported.

| Parameter | |
| :--- | :--- |
| `a` | allocator for transient parent paths |
| `p` | directory path |
| `mode` | permission bits for created directories |
| **returns** | ok, or why the directory does not exist |

### create_dir_all_native

```mach
pub fun create_dir_all_native(a: *std.allocator.Allocator, name: *Unit, mode: i32) err[FsError]
```

create_dir_all for a name in native units, its parents walked in the same units

| Parameter | |
| :--- | :--- |
| `a` | allocator for the working names, released before returning |
| `name` | nul-terminated directory name in native units |
| `mode` | permission bits for created directories |
| **returns** | nothing, or why a directory could not be created |

### remove_all

```mach
pub fun remove_all(a: *std.allocator.Allocator, p: Path) err[FsError]
```

recursively remove a file, directory tree, or symbolic link (rm -rf)

directories are removed depth-first. symbolic links are removed as links and
never followed, so a link pointing outside the tree leaves its target intact.
a missing path succeeds, making the operation idempotent.
windows force deletion preserves alias attributes and reports unsupported
for read-only entries on filesystems without native posix deletion.
roots and dot entries are refused before mutation, as a removal containment
refusal.

| Parameter | |
| :--- | :--- |
| `a` | allocator for the owned input and parent paths |
| `p` | path naming the child entry to remove |
| **returns** | ok, or why the entry may still exist |

### remove_all_native

```mach
pub fun remove_all_native(a: *std.allocator.Allocator, name: *Unit) err[FsError]
```

remove_all for a name in native units. the parent walk and every name below
the entry are handled in native units, so a tree holding names with no UTF-8
spelling is removed whole

| Parameter | |
| :--- | :--- |
| `a` | allocator for the walk, released before returning |
| `name` | nul-terminated name in native units of the child entry to remove |
| **returns** | nothing, or why the tree was not removed |

### temp_create

```mach
pub fun temp_create(a: *std.allocator.Allocator, prefix: str) res[TempFile, FsError]
```

create a uniquely named temporary file under the OS temp directory

the file is opened O_CREAT|O_EXCL, so the returned path is exclusively owned.

| Parameter | |
| :--- | :--- |
| `a` | allocator for the path |
| `prefix` | name prefix (e.g. "build" -> "\<tmp>/build_\<hex>") |
| **returns** | the created temporary file, or why none could be created |

### temp_create_native

```mach
pub fun temp_create_native(a: *std.allocator.Allocator, prefix: str) res[NativeTempFile, FsError]
```

create a uniquely named temporary file under the OS temp directory, named in
native units from temp_dir_native, so a temp directory whose path has no
UTF-8 spelling still holds it. the file is opened O_CREAT|O_EXCL

| Parameter | |
| :--- | :--- |
| `a` | allocator for the name |
| `prefix` | name prefix (e.g. "build" -> "\<tmp>/build_\<hex>") |
| **returns** | the created temporary file, or why none could be created |

### temp_remove_native

```mach
pub fun temp_remove_native(tf: *NativeTempFile) err[std.io.error.Error]
```

remove a native temporary file from disk

| Parameter | |
| :--- | :--- |
| `tf` | the temporary file |
| **returns** | nothing, or the removal failure |

### temp_close_and_remove_native

```mach
pub fun temp_close_and_remove_native(tf: *NativeTempFile) err[std.io.error.Error]
```

close and remove a native temporary file, as temp_close_and_remove does

| Parameter | |
| :--- | :--- |
| `tf` | the temporary file |
| **returns** | nothing, or the failure |

### temp_path

```mach
pub fun temp_path(tf: *TempFile) Path
```

the path of a temporary file

| Parameter | |
| :--- | :--- |
| `tf` | the temporary file |
| **returns** | its path, borrowed from tf |

### temp_close

```mach
pub fun temp_close(tf: *TempFile) err[std.io.error.Error]
```

close a temporary file without removing it

| Parameter | |
| :--- | :--- |
| `tf` | the temporary file |
| **returns** | nothing, or the close failure |

### temp_remove

```mach
pub fun temp_remove(tf: *TempFile) err[std.io.error.Error]
```

remove a temporary file from disk

| Parameter | |
| :--- | :--- |
| `tf` | the temporary file |
| **returns** | nothing, or the removal failure |

### temp_close_and_remove

```mach
pub fun temp_close_and_remove(tf: *TempFile) err[std.io.error.Error]
```

close and remove a temporary file. both effects run, and a close failure is
reported first with the removal's refusal beside it

| Parameter | |
| :--- | :--- |
| `tf` | the temporary file |
| **returns** | nothing, or the failure |

## Forwards

| Name | Kind | From | |
| :--- | :--- | :--- | :--- |
| `Identity` | `rec` | [`std.system.file_identity.Identity`](system/file_identity.md#identity) | opaque to filesystem callers, native producers initialize every byte |

