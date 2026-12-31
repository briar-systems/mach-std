[std](../../README.md) / [net](../README.md) / [resolve](README.md) / **shared**

# std.net.resolve.shared

target resolver result ownership helpers

Source: [`src/net/resolve/shared.mach`](../../../../src/net/resolve/shared.mach)

Uses types from [`std.allocator`](../../allocator.md), [`std.net.ip`](../ip.md), [`std.net.resolve.types`](types.md), [`std.sync.cancel`](../../sync/cancel.md).

| Type | | |
| :--- | :--- | :--- |
| [`Pending`](#pending) | `rec` | a system lookup its caller may stop waiting for |
| [`Seen`](#seen) | `rec` | an index of first occurrences in a growing array of addresses or endpoints |
| [`Gathered`](#gathered) | `rec` | the distinct addresses one lookup gathers, in the order it finds them |
| [`Host`](#host) | `tag` | what a query's host is before any name is looked up |

| Functions | |
| :--- | :--- |
| [`error`](#error) | build a resolver error |
| [`ended`](#ended) | the error for a scope that ended a lookup |
| [`scope_reason`](#scope_reason) | read why a lookup's scope ended, applying its deadline first |
| [`checkpoint`](#checkpoint) | check the lookup's scope at the start of each batch of in-memory work |
| [`pending_make`](#pending_make) | make a pending lookup running with both references held |
| [`pending_wait`](#pending_wait) | wait for the completion under a scope, asking the scope at least every POLL_MSEC |
| [`pending_done`](#pending_done) | publish that the completion has stored its result, waking a waiting caller |
| [`pending_release`](#pending_release) | let go of one reference |
| [`allocation_error`](#allocation_error) | the error for an allocator's refusal |
| [`clear`](#clear) | empty a resolution without freeing anything and give it an owner |
| [`dnit`](#dnit) | release the resolution's storage, attempting both buffers |
| [`allocate_endpoints`](#allocate_endpoints) | allocate endpoint storage for a resolution from its allocator |
| [`endpoint_equal`](#endpoint_equal) | whether two endpoints are one |
| [`collect_address`](#collect_address) | append an address to a fixed collection unless it is already held |
| [`seen_dnit`](#seen_dnit) | release the index, leaving the array it indexed alone |
| [`first`](#first) | index the next item if new |
| [`gathered_make`](#gathered_make) | make an empty collection |
| [`gathered_reserve`](#gathered_reserve) | make room for more addresses, as far as the limit leaves use for them |
| [`reserve_within`](#reserve_within) | gathered_reserve with a cancellable copy of the addresses already held |
| [`gathered_dnit`](#gathered_dnit) | give back the storage a collection took from its owner |
| [`valid`](#valid) | check a resolution's fields are consistent with each other |
| [`within_limits`](#within_limits) | check a valid resolution's storage stays within the caller's limits |
| [`deduplicate`](#deduplicate) | drop repeated endpoints, keeping each first occurrence in its order |
| [`deduplicate_within`](#deduplicate_within) | compact a resolution under the lookup's scope, indexing large answers |
| [`append_unique`](#append_unique) | append an endpoint unless the resolution holds it |
| [`append_indexed`](#append_indexed) | append distinct endpoints in system resolver order, using one index throughout |
| [`set_canonical`](#set_canonical) | copy name into newly allocated canonical name storage of the resolution |
| [`deliver`](#deliver) | fill a resolution with addresses the library found itself |
| [`deliver_distinct`](#deliver_distinct) | deliver a distinct collection without searching the preceding endpoints again |
| [`host_of`](#host_of) | read a query's host, the one place that decides whether it is numeric |
| [`pair`](#pair) | the addresses of a query's families from one of each, IPv6 first |
| [`deliver_host`](#deliver_host) | fill a resolution for a host that needs no lookup |
| [`is_localhost`](#is_localhost) | check for an RFC 6761 localhost name |
| [`canonical_fits`](#canonical_fits) | check name, terminator included, fits within max_bytes |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `POLL_MSEC` | `i64` | `10` | the longest a lookup waits before it asks its scope again, and so the bound on how long a lookup outlives the end of its scope |

## Types

### Pending

```mach
pub rec Pending {
    state: u32;
    refs:  i64;
}
```

a system lookup its caller may stop waiting for

the caller and whatever completes the lookup (a helper thread, or the
system's completion callback) each hold one of two references to the request
that embeds this, and the last to let go frees the request with its result.
so a caller whose scope ends returns at once and holds nothing of the lookup,
and the completion touches nothing of the caller's

| Field | Type | |
| :--- | :--- | :--- |
| `state` | `u32` | RUNNING until the completion has stored its result, then DONE. the word the caller waits on |
| `refs` | `i64` | the references still held, 2 when made |

### Seen

```mach
pub rec Seen {
    scope:  *std.sync.cancel.Scope;
    owner:  *std.allocator.Allocator;
    slots:  *usize;
    size:   usize;
    probes: usize;
}
```

an index of first occurrences in a growing array of addresses or endpoints

the first 32 need no allocation. the index holds positions, so moving the
array as it grows does not invalidate it. release it with seen_dnit

| Field | Type | |
| :--- | :--- | :--- |
| `scope` | `*std.sync.cancel.Scope` | bounds the work, or nil for an unscoped collection |
| `owner` | `*std.allocator.Allocator` | owns the index, or nil to search the array alone |
| `slots` | `*usize` | array position plus one, zero for a free slot, initially nil |
| `size` | `usize` | slots allocated, initially zero |
| `probes` | `usize` | comparisons across searches, initially zero |

### Gathered

```mach
pub rec Gathered {
    items:    *std.net.ip.Addr;
    capacity: usize;
    count:    usize;
    limit:    usize;
    owner:    *std.allocator.Allocator;
    is_grown: bool;
}
```

the distinct addresses one lookup gathers, in the order it finds them

they start in storage the lookup's own frame has, which an ordinary answer
fits, and move to the owner's once there are more. nothing is gathered further
past the limit than the one address that shows it is passed

| Field | Type | |
| :--- | :--- | :--- |
| `items` | `*std.net.ip.Addr` | the addresses |
| `capacity` | `usize` | slots in items |
| `count` | `usize` | addresses held |
| `limit` | `usize` | the most the lookup may report, which a count above it exceeds |
| `owner` | `*std.allocator.Allocator` | the allocator more storage comes from, or nil for a collection that keeps to its first slots and drops the rest |
| `is_grown` | `bool` | items is the owner's |

### Host

```mach
pub tag Host: u8 { name; refused; wildcard; address: std.net.ip.Endpoint; }
```

what a query's host is before any name is looked up

| Case | Payload | |
| :--- | :--- | :--- |
| `name` |  | a host name, for the hosts file and the nameservers |
| `refused` |  | an address of a family the query does not want, or a name where NUMERIC_HOST asks for an address: no such name, whatever the system knows |
| `wildcard` |  | no host, which a passive query answers with the unspecified addresses |
| `address` | `std.net.ip.Endpoint` | a numeric host, with its zone as the scope and port zero |

## Functions

### error

```mach
pub fun error(kind: std.net.resolve.types.ErrorKind, native_code: i64) std.net.resolve.types.Error
```

build a resolver error

| Parameter | |
| :--- | :--- |
| `kind` | the portable error kind |
| `native_code` | the backend's own status, 0 when there is none |
| **returns** | the error record |

### ended

```mach
pub fun ended(reason: std.sync.cancel.Reason) std.net.resolve.types.Error
```

the error for a scope that ended a lookup

| Parameter | |
| :--- | :--- |
| `reason` | why the scope ended |
| **returns** | CANCELLED, TIMED_OUT, or INVALID for a destroyed or refused scope, its native code 3 or 4 after its place among cancel.Reason's cases |

### scope_reason

```mach
pub fun scope_reason(scope: *std.sync.cancel.Scope) std.sync.cancel.Reason
```

read why a lookup's scope ended, applying its deadline first

| Parameter | |
| :--- | :--- |
| `scope` | the scope |
| **returns** | its reason, invalid for a nil scope |

### checkpoint

```mach
pub fun checkpoint(scope: *std.sync.cancel.Scope, index: usize) std.sync.cancel.Reason
```

check the lookup's scope at the start of each batch of in-memory work

| Parameter | |
| :--- | :--- |
| `scope` | the lookup's scope, or nil for work without one |
| `index` | steps already taken in this loop |
| **returns** | active to go on, or why the lookup ended |

### pending_make

```mach
pub fun pending_make(pending: *Pending)
```

make a pending lookup running with both references held

| Parameter | |
| :--- | :--- |
| `pending` | the pending state to initialise |

### pending_wait

```mach
pub fun pending_wait(pending: *Pending, scope: *std.sync.cancel.Scope) std.sync.cancel.Reason
```

wait for the completion under a scope, asking the scope at least every POLL_MSEC

| Parameter | |
| :--- | :--- |
| `pending` | the lookup waited for |
| `scope` | bounds the wait |
| **returns** | active once the completion has stored its result, or the reason the scope ended first, invalid for a nil scope |

### pending_done

```mach
pub fun pending_done(pending: *Pending)
```

publish that the completion has stored its result, waking a waiting caller

| Parameter | |
| :--- | :--- |
| `pending` | the completed lookup |

### pending_release

```mach
pub fun pending_release(pending: *Pending) bool
```

let go of one reference

| Parameter | |
| :--- | :--- |
| `pending` | the lookup, not to be used again by this holder |
| **returns** | true for the last, whose holder frees the request and any result in it |

### allocation_error

```mach
pub fun allocation_error(failure: std.allocator.Error) std.net.resolve.types.Error
```

the error for an allocator's refusal

| Parameter | |
| :--- | :--- |
| `failure` | the refusal |
| **returns** | OUT_OF_MEMORY, SYSTEM_FAILURE with the system's code for a refused release, or INVALID for a call the allocator does not take |

### clear

```mach
pub fun clear(output: *std.net.resolve.types.Resolution, owner: *std.allocator.Allocator)
```

empty a resolution without freeing anything and give it an owner

whatever storage the resolution held before is forgotten, not released

| Parameter | |
| :--- | :--- |
| `output` | the resolution to reset |
| `owner` | the allocator later storage is taken from and released to |

### dnit

```mach
pub fun dnit(output: *std.net.resolve.types.Resolution) err[std.net.resolve.types.Error]
```

release the resolution's storage, attempting both buffers

| Parameter | |
| :--- | :--- |
| `output` | the resolution |
| **returns** | ok, INVALID for nil or one without an owner, or the first refusal. a buffer whose release was refused stays owned by the resolution so the caller can retry |

### allocate_endpoints

```mach
pub fun allocate_endpoints(output: *std.net.resolve.types.Resolution, capacity: usize) err[std.net.resolve.types.Error]
```

allocate endpoint storage for a resolution from its allocator

the resolution's previous endpoint storage is not released

| Parameter | |
| :--- | :--- |
| `output` | the resolution, which owns the new storage |
| `capacity` | endpoints to allocate room for |
| **returns** | ok, INVALID for a nil resolution, nil allocator or zero capacity, or the allocator refusal |

### endpoint_equal

```mach
pub fun endpoint_equal(a: std.net.ip.Endpoint, b: std.net.ip.Endpoint, scope: bool) bool
```

whether two endpoints are one

| Parameter | |
| :--- | :--- |
| `a` | an endpoint |
| `b` | another |
| `scope` | compare the interface scopes too. a datagram's source does not say which interface the sender was named with |
| **returns** | true when the address, the port and, when asked, the scope agree |

### collect_address

```mach
pub fun collect_address(addrs: *std.net.ip.Addr, capacity: usize, count: usize, addr: std.net.ip.Addr) usize
```

append an address to a fixed collection unless it is already held

the first occurrence keeps its place, and an address past the last slot is
dropped

| Parameter | |
| :--- | :--- |
| `addrs` | the collection |
| `capacity` | slots in addrs |
| `count` | addresses already held |
| `addr` | the address to add |
| **returns** | addresses held afterwards |

### seen_dnit

```mach
pub fun seen_dnit(seen: *Seen) err[std.net.resolve.types.Error]
```

release the index, leaving the array it indexed alone

| Parameter | |
| :--- | :--- |
| `seen` | the index, or nil |
| **returns** | ok, or the allocator refusal with the index retained for a retry |

### first

```mach
pub fun first[T](seen: *Seen, items: *T, count: usize, item: T) res[bool, std.net.resolve.types.Error]
```

index the next item if new. the caller appends it exactly when this says true
and checks the scope between batches of items. this checks within searches

| Parameter | |
| :--- | :--- |
| `[T]` | ip.Addr or ip.Endpoint |
| `seen` | the index, used from the first item until a failure or the end |
| `items` | the distinct items so far, initially empty |
| `count` | how many there are |
| `item` | the next item |
| **returns** | true for its first occurrence, false for a duplicate, or the scope's reason or allocator refusal, after which only seen_dnit may follow |

### gathered_make

```mach
pub fun gathered_make(items: *std.net.ip.Addr, capacity: usize, limit: usize, owner: *std.allocator.Allocator) Gathered
```

make an empty collection

| Parameter | |
| :--- | :--- |
| `items` | its first storage, which outlives it |
| `capacity` | slots in items |
| `limit` | the most the lookup may report |
| `owner` | the allocator more storage comes from, or nil to keep to items |
| **returns** | the collection, which gathered_dnit ends |

### gathered_reserve

```mach
pub fun gathered_reserve(gathered: *Gathered, extra: usize) err[std.net.resolve.types.Error]
```

make room for more addresses, as far as the limit leaves use for them

| Parameter | |
| :--- | :--- |
| `gathered` | the collection |
| `extra` | how many addresses may follow |
| **returns** | ok, also when a collection without an owner has less room than that, or the allocator refusal, with the collection as it was |

### reserve_within

```mach
pub fun reserve_within(scope: *std.sync.cancel.Scope, gathered: *Gathered, extra: usize) err[std.net.resolve.types.Error]
```

gathered_reserve with a cancellable copy of the addresses already held

| Parameter | |
| :--- | :--- |
| `scope` | bounds the copy, or nil for no scope |
| `gathered` | the collection |
| `extra` | how many more addresses to make room for |
| **returns** | as gathered_reserve, or the scope's reason with the collection unchanged |

### gathered_dnit

```mach
pub fun gathered_dnit(gathered: *Gathered)
```

give back the storage a collection took from its owner

| Parameter | |
| :--- | :--- |
| `gathered` | the collection, not to be used again |

### valid

```mach
pub fun valid(output: *std.net.resolve.types.Resolution) bool
```

check a resolution's fields are consistent with each other

| Parameter | |
| :--- | :--- |
| `output` | the resolution to check |
| **returns** | true when it has an allocator, its length fits its endpoint storage and any canonical name is nul-terminated within its capacity |

### within_limits

```mach
pub fun within_limits(output: *std.net.resolve.types.Resolution, limits: std.net.resolve.types.ResultLimits) bool
```

check a valid resolution's storage stays within the caller's limits

| Parameter | |
| :--- | :--- |
| `output` | the resolution to check |
| `limits` | the endpoint and canonical name capacities allowed |
| **returns** | true when the resolution is valid and both capacities fit |

### deduplicate

```mach
pub fun deduplicate(output: *std.net.resolve.types.Resolution) err[std.net.resolve.types.Error]
```

drop repeated endpoints, keeping each first occurrence in its order

| Parameter | |
| :--- | :--- |
| `output` | the resolution |
| **returns** | ok, or INVALID for a resolution that is not valid |

### deduplicate_within

```mach
pub fun deduplicate_within(scope: *std.sync.cancel.Scope, output: *std.net.resolve.types.Resolution) err[std.net.resolve.types.Error]
```

compact a resolution under the lookup's scope, indexing large answers

| Parameter | |
| :--- | :--- |
| `scope` | bounds compaction, or nil for the allocation-free deduplicate |
| `output` | the resolution, still owned but to be discarded on failure |
| **returns** | ok, INVALID as for deduplicate, the scope's reason or an allocator refusal |

### append_unique

```mach
pub fun append_unique(output: *std.net.resolve.types.Resolution, endpoint: std.net.ip.Endpoint) err[std.net.resolve.types.Error]
```

append an endpoint unless the resolution holds it

the first occurrence wins, preserving the target resolver's policy order

| Parameter | |
| :--- | :--- |
| `output` | the resolution, with endpoint storage |
| `endpoint` | the endpoint to add |
| **returns** | ok, a duplicate storing nothing, INVALID without storage, or OVERLOADED when the storage is full |

### append_indexed

```mach
pub fun append_indexed(seen: *Seen, output: *std.net.resolve.types.Resolution, endpoint: std.net.ip.Endpoint) err[std.net.resolve.types.Error]
```

append distinct endpoints in system resolver order, using one index throughout

| Parameter | |
| :--- | :--- |
| `seen` | index used from the first endpoint, released by the caller at the end or after any refusal |
| `output` | the resolution, with endpoint storage |
| `endpoint` | the endpoint to add |
| **returns** | as append_unique, the scope's reason or an allocator refusal |

### set_canonical

```mach
pub fun set_canonical(output: *std.net.resolve.types.Resolution, name: str) err[std.net.resolve.types.Error]
```

copy name into newly allocated canonical name storage of the resolution

a canonical name the resolution held before is not released

| Parameter | |
| :--- | :--- |
| `output` | the resolution, which owns the copy |
| `name` | the nul-terminated canonical name |
| **returns** | ok, INVALID for a nil resolution, nil allocator or nil name, OVERLOADED when the length leaves no room for the terminator, or the allocator refusal |

### deliver

```mach
pub fun deliver(query: *std.net.resolve.types.Query, limits: std.net.resolve.types.ResultLimits, output: *std.net.resolve.types.Resolution,
    addrs: *std.net.ip.Addr, count: usize, port: u16, scope: u32, canonical: str) std.net.resolve.types.Error
```

fill a resolution with addresses the library found itself

| Parameter | |
| :--- | :--- |
| `query` | the query answered, whose CANONICAL_NAME flag asks for the name |
| `limits` | caps on the result, held against its distinct endpoints |
| `output` | the resolution to fill, empty and with an owner |
| `addrs` | the addresses in the order to report them |
| `count` | how many there are |
| `port` | the port of every endpoint |
| `scope` | the interface scope of every endpoint, zero for none |
| `canonical` | the canonical name, nil when there is none |
| **returns** | kind NO_ERROR, or NO_NAME for no address, OVERLOADED past a limit or the allocator's refusal, with nothing left in the resolution |

### deliver_distinct

```mach
pub fun deliver_distinct(scope: *std.sync.cancel.Scope, query: *std.net.resolve.types.Query, limits: std.net.resolve.types.ResultLimits, output: *std.net.resolve.types.Resolution,
    gathered: *Gathered, port: u16, canonical: str) std.net.resolve.types.Error
```

deliver a distinct collection without searching the preceding endpoints again

| Parameter | |
| :--- | :--- |
| `scope` | bounds the copy |
| `query` | the query answered |
| `limits` | caps on the result |
| `output` | the empty resolution to fill |
| `gathered` | distinct addresses in delivery order |
| `port` | common port |
| `canonical` | canonical name, or nil |
| **returns** | as deliver, or the scope's reason with nothing delivered |

### host_of

```mach
pub fun host_of(query: *std.net.resolve.types.Query) Host
```

read a query's host, the one place that decides whether it is numeric

| Parameter | |
| :--- | :--- |
| `query` | the query |
| **returns** | what the host is |

### pair

```mach
pub fun pair(query: *std.net.resolve.types.Query, v4: std.net.ip.IPv4, v6: std.net.ip.IPv6, addrs: *std.net.ip.Addr) usize
```

the addresses of a query's families from one of each, IPv6 first

| Parameter | |
| :--- | :--- |
| `query` | the query, whose family filters the two |
| `v4` | the IPv4 address |
| `v6` | the IPv6 address |
| `addrs` | receives up to two addresses |
| **returns** | how many were written |

### deliver_host

```mach
pub fun deliver_host(query: *std.net.resolve.types.Query, host: Host, limits: std.net.resolve.types.ResultLimits,
    output: *std.net.resolve.types.Resolution, port: u16) std.net.resolve.types.Error
```

fill a resolution for a host that needs no lookup

| Parameter | |
| :--- | :--- |
| `query` | the query answered |
| `host` | its host, as host_of read it |
| `limits` | caps on the result |
| `output` | the resolution to fill, empty and with an owner |
| `port` | the port of every endpoint |
| **returns** | as deliver, and NO_NAME for a refused host or a name |

### is_localhost

```mach
pub fun is_localhost(hostname: str) bool
```

check for an RFC 6761 localhost name

| Parameter | |
| :--- | :--- |
| `hostname` | the nul-terminated name |
| **returns** | true for `localhost` and any name under `.localhost`, whatever the case, with an optional trailing dot |

### canonical_fits

```mach
pub fun canonical_fits(name: str, max_bytes: usize) bool
```

check name, terminator included, fits within max_bytes

| Parameter | |
| :--- | :--- |
| `name` | the nul-terminated name, nil counting as fitting |
| `max_bytes` | the byte budget |
| **returns** | true when a terminator appears within the first max_bytes bytes |

