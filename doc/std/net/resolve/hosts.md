[std](../../README.md) / [net](../README.md) / [resolve](README.md) / **hosts**

# std.net.resolve.hosts

hosts-file name lookup

Source: [`src/net/resolve/hosts.mach`](../../../../src/net/resolve/hosts.mach)

Uses types from [`std.io.error`](../../io/error.md), [`std.net.ip`](../ip.md), [`std.net.resolve.shared`](shared.md), [`std.net.resolve.types`](types.md), [`std.sync.cancel`](../../sync/cancel.md).

| Type | | |
| :--- | :--- | :--- |
| [`Lookup`](#lookup) | `rec` | one in-progress hosts lookup accumulating matches in file order |

| Functions | |
| :--- | :--- |
| [`scan_line`](#scan_line) | fold one hosts line into the lookup |
| [`collect`](#collect) | collect every distinct hosts-file address for the lookup's hostname, in file order |
| [`gather`](#gather) | collect distinct hosts-file addresses in file order under a lookup's scope |

---

## Types

### Lookup

```mach
pub rec Lookup {
    hostname:           str;
    want_v4:            bool;
    want_v6:            bool;
    addrs:              *std.net.ip.Addr;
    capacity:           usize;
    count:              usize;
    canonical:          *u8;
    canonical_capacity: usize;
}
```

one in-progress hosts lookup accumulating matches in file order

| Field | Type | |
| :--- | :--- | :--- |
| `hostname` | `str` | name to match, case-insensitively |
| `want_v4` | `bool` | collect IPv4 addresses |
| `want_v6` | `bool` | collect IPv6 addresses |
| `addrs` | `*std.net.ip.Addr` | caller storage for matched addresses |
| `capacity` | `usize` | slots in addrs |
| `count` | `usize` | distinct matches written so far |
| `canonical` | `*u8` | first name of the first matching line, nul-terminated, and empty until a line matches. nil to skip collection |
| `canonical_capacity` | `usize` | bytes available at canonical |

## Functions

### scan_line

```mach
pub fun scan_line(lookup: *Lookup, line: *u8)
```

fold one hosts line into the lookup

a line that does not name the host, or whose address is malformed, already
held or of a family not wanted, adds nothing

| Parameter | |
| :--- | :--- |
| `lookup` | the lookup |
| `line` | the nul-terminated line |

### collect

```mach
pub fun collect(lookup: *Lookup) res[usize, std.io.error.Error]
```

collect every distinct hosts-file address for the lookup's hostname, in file order

a missing hosts file is zero matches. one that cannot be opened, read or
closed is the failure, with the matches collected before it kept in
lookup.addrs

| Parameter | |
| :--- | :--- |
| `lookup` | the lookup, whose count and canonical name start over |
| **returns** | number of addresses written to lookup.addrs, or the failure |

### gather

```mach
pub fun gather(scope: *std.sync.cancel.Scope, gathered: *std.net.resolve.shared.Gathered, hostname: str, want_v4: bool, want_v6: bool, canonical: *u8) err[std.net.resolve.types.Error]
```

collect distinct hosts-file addresses in file order under a lookup's scope

| Parameter | |
| :--- | :--- |
| `scope` | bounds the lookup |
| `gathered` | an empty collection, filled up to one beyond its limit |
| `hostname` | name to match |
| `want_v4` | collect IPv4 addresses |
| `want_v6` | collect IPv6 addresses |
| `canonical` | 254 bytes for the first matching name, or nil to skip it |
| **returns** | ok, the scope's reason, the hosts file failure or an allocator refusal |

