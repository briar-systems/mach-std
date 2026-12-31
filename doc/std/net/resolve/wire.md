[std](../../README.md) / [net](../README.md) / [resolve](README.md) / **wire**

# std.net.resolve.wire

DNS message encoding and decoding (RFC 1035)

Source: [`src/net/resolve/wire.mach`](../../../../src/net/resolve/wire.mach)

Uses types from [`std.net.ip`](../ip.md), [`std.net.resolve.shared`](shared.md), [`std.net.resolve.types`](types.md).

| Type | | |
| :--- | :--- | :--- |
| [`Parsed`](#parsed) | `rec` | decoded response summary |

| Functions | |
| :--- | :--- |
| [`build_query`](#build_query) | build a recursion-desired question for hostname, optionally suffixed with a search domain |
| [`address_bound`](#address_bound) | the most addresses of a record type a message can hold, whatever its header says |
| [`parse`](#parse) | decode a response, collecting the distinct addresses of the wanted record type and the final CNAME target when the answer section carries a chain |
| [`parse_indexed`](#parse_indexed) | parse a response under a scope, indexing the distinct addresses as they arrive |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `TYPE_A` | `u16` | `1` | the record type of an IPv4 address |
| `TYPE_CNAME` | `u16` | `5` | the record type of an alias |
| `TYPE_AAAA` | `u16` | `28` | the record type of an IPv6 address |
| `CLASS_IN` | `u16` | `1` | the internet record class |
| `RCODE_OK` | `u8` | `0` | response code: the query was answered |
| `RCODE_FORMAT` | `u8` | `1` | response code: the server could not read the query |
| `RCODE_SERVFAIL` | `u8` | `2` | response code: the server failed |
| `RCODE_NXDOMAIN` | `u8` | `3` | response code: the name does not exist |
| `HEADER_LENGTH` | `usize` | `12` | bytes in a message header |
| `MAX_MESSAGE` | `usize` | `4096` | the most bytes of a message the resolver reads without an allocation |
| `MAX_NAME_TEXT` | `usize` | `254` | bytes for a decoded name, its terminator included |

## Types

### Parsed

```mach
pub rec Parsed {
    rcode:            u8;
    truncated:        bool;
    addr_count:       usize;
    canonical_length: usize;
}
```

decoded response summary

parse writes the addresses and the canonical name into caller storage

| Field | Type | |
| :--- | :--- | :--- |
| `rcode` | `u8` | server response code |
| `truncated` | `bool` | TC bit, the answer is incomplete and the caller should retry the query over TCP |
| `addr_count` | `usize` | distinct addresses of the wanted type written to the addrs array |
| `canonical_length` | `usize` | text length of the final CNAME target, 0 when none |

## Functions

### build_query

```mach
pub fun build_query(id: u16, hostname: str, domain: *u8, qtype: u16, buf: *u8, capacity: usize) usize
```

build a recursion-desired question for hostname, optionally suffixed with a
search domain

| Parameter | |
| :--- | :--- |
| `id` | the message id a response must repeat |
| `hostname` | the nul-terminated name. a single trailing dot marks it fully qualified and is stripped |
| `domain` | a search domain to append, or nil, which it must be for a fully qualified name |
| `qtype` | the record type asked for |
| `buf` | receives the message |
| `capacity` | bytes at buf |
| **returns** | message length, or 0 when the name does not encode |

### address_bound

```mach
pub fun address_bound(buf: *u8, length: usize, want_type: u16) usize
```

the most addresses of a record type a message can hold, whatever its header says

| Parameter | |
| :--- | :--- |
| `buf` | the message |
| `length` | the bytes received |
| `want_type` | TYPE_A or TYPE_AAAA |
| **returns** | the answers its header counts, or as many as its bytes have room for |

### parse

```mach
pub fun parse(buf: *u8, length: usize, id: u16, want_type: u16, addrs: *std.net.ip.Addr,
    addr_capacity: usize, canonical: *u8, canonical_capacity: usize, out: *Parsed) bool
```

decode a response, collecting the distinct addresses of the wanted record type
and the final CNAME target when the answer section carries a chain

a truncated message may stop inside a record its header still counts, so its
answer section is read as far as it goes and the records before the cut are
reported

| Parameter | |
| :--- | :--- |
| `buf` | the message |
| `length` | the bytes received |
| `id` | the id of the query the message must answer |
| `want_type` | the record type to collect, TYPE_A or TYPE_AAAA |
| `addrs` | receives the addresses |
| `addr_capacity` | slots in addrs, the addresses past them being dropped |
| `canonical` | receives the canonical name, nil to skip it |
| `canonical_capacity` | bytes at canonical |
| `out` | receives the summary |
| **returns** | true when the message parsed as a response to the given id. the header's status (rcode, truncation) is reported through out even when the answer section carries no usable records |

### parse_indexed

```mach
pub fun parse_indexed(seen: *std.net.resolve.shared.Seen, buf: *u8, length: usize, id: u16, want_type: u16, addrs: *std.net.ip.Addr,
    addr_capacity: usize, canonical: *u8, canonical_capacity: usize, out: *Parsed) res[bool, std.net.resolve.types.Error]
```

parse a response under a scope, indexing the distinct addresses as they arrive

| Parameter | |
| :--- | :--- |
| `seen` | an empty index for this message, released by the caller |
| `buf` | the message |
| `length` | the bytes received |
| `id` | the id of the query |
| `want_type` | TYPE_A or TYPE_AAAA |
| `addrs` | receives the distinct addresses |
| `addr_capacity` | slots in addrs |
| `canonical` | receives the final CNAME, nil to skip it |
| `canonical_capacity` | bytes at canonical |
| `out` | receives the summary |
| **returns** | as parse, or the scope's reason or allocator refusal |

