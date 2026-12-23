[std](../README.md) / [types](README.md) / **path**

# std.types.path

path manipulation helpers

Path is a type alias for str. functions that return new paths allocate
through the caller-provided Allocator. functions that return views into
existing paths (filename, extension) return pointers into the input and
do not allocate.

separator contract: parsing accepts any platform separator. on windows
both '/' and '\\' separate components (matching the Win32 file APIs). on
posix only '/' separates ('\\' is a legal filename byte). construction
(join, separator) emits the platform-preferred separator, and stored
paths are never normalized.

windows roots: drive-letter roots ('C:\\', 'C:/') and UNC roots
('\\\\server\\share') are absolute, and filename/parent/is_root never split
inside them. two forms depend on process state and are NOT absolute, as in
Win32: a drive-relative 'C:' or 'C:foo' names a place under the current
directory on drive C, and a rooted '\\foo' names a place at the root of the
current drive. a bare drive 'C:' is still a root unit (its own parent, empty
filename). a UNC '\\\\server\\share' is one indivisible root unit (a bare
'\\\\server' is not a usable path and is likewise treated as a whole root).
join does no drive-relative special-casing: join("C:", "foo") inserts a
separator yielding "C:\\foo". resolve is the function that applies the
windows rules for combining a base with a drive-relative or rooted path.

nil contract: a nil Path means "no path". predicates other than is_empty
answer false for nil (is_empty answers true), views return nil, and
clone/stem propagate nil as ok(nil) rather than allocating an empty path.

Source: [`src/types/path.mach`](../../../src/types/path.mach)

Uses types from [`std.allocator`](../allocator.md), [`std.types.view`](view.md).

| Type | | |
| :--- | :--- | :--- |
| [`Path`](#path) | `def` | a null-terminated filesystem path |
| [`UriError`](#urierror) | `tag` | why a path and a file URI did not convert |

| Functions | |
| :--- | :--- |
| [`separator`](#separator) | platform path separator character, emitted by construction |
| [`is_separator`](#is_separator) | check whether c separates path components on the target |
| [`units_len`](#units_len) | count the units of a name before its terminator, for a caller that is itself generic over the unit |
| [`root`](#root) | borrow the indivisible root prefix without changing its spelling |
| [`has_separator`](#has_separator) | check whether p contains any path separator |
| [`is_empty`](#is_empty) | check whether a path is empty or nil |
| [`is_abs`](#is_abs) | check whether a path is absolute |
| [`posix_is_abs`](#posix_is_abs) | check whether a path is absolute by posix rules, whatever the target |
| [`windows_is_abs`](#windows_is_abs) | check whether a path is absolute by windows rules, whatever the target |
| [`is_root`](#is_root) | check whether a path is a root unit |
| [`seg_count`](#seg_count) | count the net directory depth of a path |
| [`filename`](#filename) | return the final component of a path |
| [`extension`](#extension) | return the file extension without the leading dot |
| [`stem`](#stem) | return the filename without its extension |
| [`clone`](#clone) | duplicate a path using the provided allocator |
| [`join`](#join) | join two path segments with the platform separator |
| [`parent`](#parent) | return the parent directory of a path |
| [`resolve`](#resolve) | resolve p against base, as the host resolves p from a current directory of base |
| [`clean`](#clean) | lexically normalize a path: collapse `.`, resolve safe `..`, and squash separator runs, without touching the filesystem (mach#2998, mach-lsp#141) |
| [`to_file_uri`](#to_file_uri) | convert an absolute path to a `file` URI by the host's rules (RFC 8089) |
| [`from_file_uri`](#from_file_uri) | convert a `file` URI to the path it names by the host's rules (RFC 8089) |
| [`native_len`](#native_len) | count the units of a native name before its terminator |
| [`native_is_empty`](#native_is_empty) | check whether a native name is nil or zero-length |
| [`native_is_root`](#native_is_root) | check whether a native name is exactly a root unit, the rule is_root applies |
| [`native_is_separator`](#native_is_separator) | check whether a native unit separates path components on the target |
| [`native_root_len`](#native_root_len) | the length of a native name's root prefix, the rule root applies |
| [`native_clone`](#native_clone) | duplicate a native name |
| [`native_free`](#native_free) | release a native name one of these calls allocated, or a copy of its exact size |
| [`unit_is_separator`](#unit_is_separator) | the separator rules for a caller that is itself generic over the unit |
| [`unit_separator`](#unit_separator) | the platform-preferred separator in unit T, emitted by construction |
| [`native_filename`](#native_filename) | return the final component of a native name, the rule filename applies |
| [`native_parent`](#native_parent) | return the parent of a native name, the rule parent applies |
| [`native_join`](#native_join) | join two native names with the platform separator, the rule join applies |

---

## Types

### Path

```mach
pub def Path: str
```

a null-terminated filesystem path

### UriError

```mach
pub tag UriError: u8 {
    alloc: std.allocator.Error;
    scheme;
    host;
    relative;
    device;
    escape;
    nul;
}
```

why a path and a file URI did not convert

the first case is the zero default, so a zero-initialized result reads as an
allocation refusal.

| Case | Payload | |
| :--- | :--- | :--- |
| `alloc` | `std.allocator.Error` | the allocator refused, with its reason |
| `scheme` |  | the URI's scheme is not `file` |
| `host` |  | a host the other form cannot express: a URI host where paths have no hosts, or a UNC path with no server |
| `relative` |  | the path, or the path the URI names on this host, is not absolute |
| `device` |  | a windows device path, which names no file a URI can |
| `escape` |  | a `%` not followed by two hex digits |
| `nul` |  | an escape decodes to NUL, which a Path cannot hold |

## Functions

### separator

```mach
pub fun separator() u8
```

platform path separator character, emitted by construction

| Parameter | |
| :--- | :--- |
| **returns** | the preferred separator byte for the target |

### is_separator

```mach
pub fun is_separator(c: u8) bool
```

check whether c separates path components on the target

windows accepts both '/' and '\\'. posix treats only '/' as a separator.

| Parameter | |
| :--- | :--- |
| `c` | byte to test |
| **returns** | true when c is a separator |

### units_len

```mach
pub fun units_len[T](p: *T) usize
```

count the units of a name before its terminator, for a caller that is itself
generic over the unit

| Parameter | |
| :--- | :--- |
| `p` | the nul-terminated name, not nil |
| **returns** | the length in units |

### root

```mach
pub fun root(p: Path) std.types.view.View
```

borrow the indivisible root prefix without changing its spelling

unanchored relative, empty and nil paths have zero length. drive-relative
paths expose their drive anchor, and separator-only paths expose one
separator rather than an empty UNC share

| Parameter | |
| :--- | :--- |
| `p` | the path, or nil |
| **returns** | a view into p |

### has_separator

```mach
pub fun has_separator(p: Path) bool
```

check whether p contains any path separator

| Parameter | |
| :--- | :--- |
| `p` | the path, or nil |
| **returns** | true when at least one byte of p separates components |

### is_empty

```mach
pub fun is_empty(p: Path) bool
```

check whether a path is empty or nil

| Parameter | |
| :--- | :--- |
| `p` | the path, or nil |
| **returns** | true if the path is nil or zero-length |

### is_abs

```mach
pub fun is_abs(p: Path) bool
```

check whether a path is absolute

an absolute path names one place whatever the process's current directory
is. on posix that is a path beginning with a separator. on windows it is a
drive root 'X:\\' / 'X:/' or a UNC root '\\\\server\\share' (any two leading
separators, so device paths '\\\\?\\' and '\\\\.\\' too). a rooted '\\foo'
depends on the current drive and a drive-relative 'C:' or 'C:foo' on that
drive's current directory, so neither is absolute there.

| Parameter | |
| :--- | :--- |
| `p` | the path, or nil |
| **returns** | true when p is absolute |

### posix_is_abs

```mach
pub fun posix_is_abs(p: Path) bool
```

check whether a path is absolute by posix rules, whatever the target

for a path that belongs to a posix host, such as one a posix rule names
while it is read elsewhere. is_abs is this on posix targets

| Parameter | |
| :--- | :--- |
| `p` | the path, or nil |
| **returns** | true when p begins with '/' |

### windows_is_abs

```mach
pub fun windows_is_abs(p: Path) bool
```

check whether a path is absolute by windows rules, whatever the target

for a path that belongs to a windows host. both '/' and '\\' separate, and
only a drive root or a UNC root is absolute, as is_abs describes. is_abs is
this on windows targets

| Parameter | |
| :--- | :--- |
| `p` | the path, or nil |
| **returns** | true when p is a drive root or UNC root path |

### is_root

```mach
pub fun is_root(p: Path) bool
```

check whether a path is a root unit

true when p is only separators, or (on windows) exactly a drive or UNC
root followed by any trailing separators.

| Parameter | |
| :--- | :--- |
| `p` | the path, or nil |
| **returns** | true when p is exactly a root unit |

### seg_count

```mach
pub fun seg_count(p: Path) usize
```

count the net directory depth of a path

walks p's is_separator-delimited segments: a real segment adds one level, a
'.' segment contributes nothing, and a '..' segment climbs one level, clamped
so the depth never falls below zero. empty runs (leading, trailing, or
repeated separators) contribute nothing. the result is how far p descends
below its anchor - the count of '..' needed to climb from p back to that
anchor - which is why '..' decrements and the floor holds a relative climb at
the root.

| Parameter | |
| :--- | :--- |
| `p` | path to measure |
| **returns** | the net segment depth, zero for a nil, empty, root, or fully-climbing path |

### filename

```mach
pub fun filename(p: Path) str
```

return the final component of a path

returns a pointer into p (no allocation). returns nil for empty paths
and empty string for paths ending in a separator.

| Parameter | |
| :--- | :--- |
| `p` | path to extract filename from |
| **returns** | pointer into p at the filename, or nil |

### extension

```mach
pub fun extension(p: Path) str
```

return the file extension without the leading dot

the extension follows the last dot that has a byte other than a dot somewhere
before it. returns a pointer into p (no allocation), or nil when no dot does,
as in a dotless name, ".hidden" or ".."

| Parameter | |
| :--- | :--- |
| `p` | path to extract extension from |
| **returns** | pointer into p at the extension, or nil |

### stem

```mach
pub fun stem(a: *std.allocator.Allocator, p: Path) res[Path, std.allocator.Error]
```

return the filename without its extension

"foo/bar.txt" gives "bar", "foo/.hidden" gives ".hidden", "foo/bar" gives
"bar", and ".." gives ".."

| Parameter | |
| :--- | :--- |
| `a` | allocator for the result |
| `p` | path to extract stem from |
| **returns** | the stem, or the allocator's refusal |

### clone

```mach
pub fun clone(a: *std.allocator.Allocator, p: Path) res[Path, std.allocator.Error]
```

duplicate a path using the provided allocator

| Parameter | |
| :--- | :--- |
| `a` | allocator for the new path |
| `p` | path to clone (nil returns nil) |
| **returns** | the cloned path, or the allocator's refusal |

### join

```mach
pub fun join(a: *std.allocator.Allocator, left: Path, right: Path) res[Path, std.allocator.Error]
```

join two path segments with the platform separator

| Parameter | |
| :--- | :--- |
| `a` | allocator for the resulting path |
| `left` | left path segment |
| `right` | right path segment |
| **returns** | the joined path, or the allocator's refusal |

### parent

```mach
pub fun parent(a: *std.allocator.Allocator, p: Path) res[Path, std.allocator.Error]
```

return the parent directory of a path

| Parameter | |
| :--- | :--- |
| `a` | allocator for the resulting path |
| `p` | path to get parent of |
| **returns** | the parent path, or the allocator's refusal |

### resolve

```mach
pub fun resolve(a: *std.allocator.Allocator, base: Path, p: Path) res[Path, std.allocator.Error]
```

resolve p against base, as the host resolves p from a current directory
of base

an absolute p is cloned verbatim, and a relative p is joined onto base. on
windows two more forms follow Win32's rules:
- a rooted p '\\x' lands at the root of base's drive or UNC share, so base
  'D:\\a' gives 'D:\\x' and base '\\\\srv\\share\\a' gives '\\\\srv\\share\\x'. a
  base with neither leaves p as it is
- a drive-relative p 'C:x' resolves from base when base is on drive C, so
  base 'C:\\a' gives 'C:\\a\\x'. from a base on any other drive it resolves at
  the root of C, giving 'C:\\x', because the current directory Win32 keeps
  per drive is process state this lexical function does not read
a base that is a bare drive 'C:' is the current directory on C, so a
relative p follows it with no separator: base 'C:' and p 'x' give 'C:x'.

| Parameter | |
| :--- | :--- |
| `a` | allocator for the result |
| `base` | base directory for a relative p |
| `p` | path to resolve |
| **returns** | the resolved path, or the allocator's refusal |

### clean

```mach
pub fun clean(a: *std.allocator.Allocator, p: Path) res[Path, std.allocator.Error]
```

lexically normalize a path: collapse `.`, resolve safe `..`, and squash
separator runs, without touching the filesystem (mach#2998, mach-lsp#141)

PURELY LEXICAL, and that is the contract rather than a limitation. No `stat`, no
symlink resolution, no current-directory lookup - two spellings that clean to the
same bytes name the same path *as written*, which is exactly the identity an editor
overlay needs: the compiler composes `<root>/./src/f.mach` from a manifest's
`src = "./src"` while the editor supplies `<root>/src/f.mach`, and the buffer is
missed unless those two compare equal. Resolving symlinks would be a different
(and I/O-bearing) question.

THE ROOT IS PRESERVED, NEVER CLIMBED THROUGH. `root_len` knows the windows roots,
a drive `C:\` and a UNC `\\server\share`, and a leading separator is taken as the
root everywhere else (a POSIX `/`), so a `..` that would escape one is dropped,
the way every real path resolver behaves. A RELATIVE path keeps its leading `..`
segments, because there is nothing above it to cancel them against yet.
`../a/../b` cleans to `../b`, not `b`.

SEPARATORS COME OUT NATIVE, and go in either way on windows. `is_separator` accepts
both `/` and `\` there, which is what lets a compiler-produced forward-slash
spelling and an editor's backslash one meet. the output uses `separator()` so the
result is one canonical spelling rather than whichever the caller happened to pass.

EMBEDDED NUL IS NOT REPRESENTABLE. `Path` is a null-terminated `str`, so a path ends
at its first NUL by construction and there is nothing to reject - stated here
because the question is a real one for a byte-oriented normalizer and the answer is
a property of the type rather than of this function.

An empty result is spelled `.`, so the return is always a usable path.

| Parameter | |
| :--- | :--- |
| `a` | allocator for the returned path |
| `p` | the path to normalize |
| **returns** | the cleaned path, or the allocator's refusal |

### to_file_uri

```mach
pub fun to_file_uri(a: *std.allocator.Allocator, p: Path) res[str, UriError]
```

convert an absolute path to a `file` URI by the host's rules (RFC 8089)

a posix path '/a b/c' gives 'file:///a%20b/c'. on windows a drive path
'C:\\a' gives 'file:///C:/a' and a UNC path '\\\\srv\\share\\a' gives
'file://srv/share/a'. a device path '\\\\?\\' or '\\\\.\\' that names a drive
or UNC path ('\\\\?\\C:\\a', '\\\\?\\UNC\\srv\\share\\a') gives that path's URI, and
any other device path is refused. separators become '/', a drive letter and
its ':' are written as they are, and every other byte outside RFC 3986's
unreserved set is percent-encoded with upper-case hex.

from_file_uri gives back exactly p for any posix path, and for a windows
path spelled with '\\' separators and no device prefix.

| Parameter | |
| :--- | :--- |
| `a` | allocator for the URI, released with str_free |
| `p` | the absolute path |
| **returns** | the owned URI, or why it was refused |

### from_file_uri

```mach
pub fun from_file_uri(a: *std.allocator.Allocator, uri: str) res[Path, UriError]
```

convert a `file` URI to the path it names by the host's rules (RFC 8089)

the scheme is matched without regard to case, and the path ends at a '?' or
'#', since a query or fragment is not part of the file it names. an empty
authority or 'localhost' names this machine. every percent escape is decoded.

on posix the URI's path is the path, and a URI naming another host is
refused. on windows any separator in the result is '\\': a path '/C:/a'
gives 'C:\\a' (and '/C:' gives 'C:\\'), a host gives a UNC path, so
'file://srv/share/a' gives '\\\\srv\\share\\a', and the form
'file:////srv/share/a' reads the same. a path with neither a drive nor a
host is refused as relative, since it names no one place on windows.

| Parameter | |
| :--- | :--- |
| `a` | allocator for the path, released with str_free |
| `uri` | the URI to read |
| **returns** | the owned path, or why it was refused |

### native_len

```mach
pub fun native_len(p: *Unit) usize
```

count the units of a native name before its terminator

| Parameter | |
| :--- | :--- |
| `p` | the native name, not nil |
| **returns** | the length in units |

### native_is_empty

```mach
pub fun native_is_empty(p: *Unit) bool
```

check whether a native name is nil or zero-length

| Parameter | |
| :--- | :--- |
| `p` | the native name |
| **returns** | true when p is nil or empty |

### native_is_root

```mach
pub fun native_is_root(p: *Unit) bool
```

check whether a native name is exactly a root unit, the rule is_root applies

| Parameter | |
| :--- | :--- |
| `p` | the native name |
| **returns** | true when p is only a root prefix and trailing separators |

### native_is_separator

```mach
pub fun native_is_separator(c: Unit) bool
```

check whether a native unit separates path components on the target

| Parameter | |
| :--- | :--- |
| `c` | the unit to test |
| **returns** | true when c is a separator |

### native_root_len

```mach
pub fun native_root_len(p: *Unit) usize
```

the length of a native name's root prefix, the rule root applies

| Parameter | |
| :--- | :--- |
| `p` | the native name, or nil |
| **returns** | the length in units |

### native_clone

```mach
pub fun native_clone(a: *std.allocator.Allocator, p: *Unit) res[*Unit, std.allocator.Error]
```

duplicate a native name

| Parameter | |
| :--- | :--- |
| `a` | allocator for the copy |
| `p` | the native name to copy (nil returns nil) |
| **returns** | the owned copy, or the allocator's refusal (invalid for a nil allocator) |

### native_free

```mach
pub fun native_free(a: *std.allocator.Allocator, p: *Unit) err[std.allocator.Error]
```

release a native name one of these calls allocated, or a copy of its exact size

| Parameter | |
| :--- | :--- |
| `a` | the allocator that owns the name |
| `p` | the native name (nil is ok) |
| **returns** | ok, or the allocator's refusal |

### unit_is_separator

```mach
pub fun unit_is_separator[T](c: T) bool
```

the separator rules for a caller that is itself generic over the unit

| Parameter | |
| :--- | :--- |
| `c` | the unit to test |
| **returns** | true when c is a separator |

### unit_separator

```mach
pub fun unit_separator[T]() T
```

the platform-preferred separator in unit T, emitted by construction

| Parameter | |
| :--- | :--- |
| **returns** | the separator unit |

### native_filename

```mach
pub fun native_filename(p: *Unit) *Unit
```

return the final component of a native name, the rule filename applies

| Parameter | |
| :--- | :--- |
| `p` | the native name |
| **returns** | pointer into p at the final component, empty after a trailing separator, or nil for a nil or empty name |

### native_parent

```mach
pub fun native_parent(a: *std.allocator.Allocator, p: *Unit) res[*Unit, std.allocator.Error]
```

return the parent of a native name, the rule parent applies

| Parameter | |
| :--- | :--- |
| `a` | allocator for the result |
| `p` | the native name |
| **returns** | the owned parent name (`.` for a bare or empty name), or the allocator's refusal |

### native_join

```mach
pub fun native_join(a: *std.allocator.Allocator, left: *Unit, right: *Unit) res[*Unit, std.allocator.Error]
```

join two native names with the platform separator, the rule join applies

| Parameter | |
| :--- | :--- |
| `a` | allocator for the result |
| `left` | left name segment |
| `right` | right name segment |
| **returns** | the owned joined name, or the allocator's refusal |

