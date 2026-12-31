[std](../../README.md) / [net](../README.md) / [resolve](README.md) / **order**

# std.net.resolve.order

RFC 6724 destination address ordering

Source: [`src/net/resolve/order.mach`](../../../../src/net/resolve/order.mach)

Uses types from [`std.allocator`](../../allocator.md), [`std.net.ip`](../ip.md), [`std.net.resolve.types`](types.md), [`std.sync.cancel`](../../sync/cancel.md).

| Functions | |
| :--- | :--- |
| [`sort`](#sort) | stable in-place ordering of resolved destinations per RFC 6724 |
| [`sort_all`](#sort_all) | stable in-place ordering of any number of resolved destinations per RFC 6724 |
| [`sort_within`](#sort_within) | order the destinations of a lookup under its scope |

---

## Functions

### sort

```mach
pub fun sort(addrs: *std.net.ip.Addr, count: usize)
```

stable in-place ordering of resolved destinations per RFC 6724. a set larger
than MAX_SORT keeps its resolver order, which sort_all orders too

| Parameter | |
| :--- | :--- |
| `addrs` | the destinations |
| `count` | how many there are |

### sort_all

```mach
pub fun sort_all(addrs: *std.net.ip.Addr, count: usize, owner: *std.allocator.Allocator) err[std.allocator.Error]
```

stable in-place ordering of any number of resolved destinations per RFC 6724

each destination costs a socket the kernel is asked for a route with, and
only a set larger than MAX_SORT an allocation

| Parameter | |
| :--- | :--- |
| `addrs` | the destinations |
| `count` | how many there are |
| `owner` | the allocator the working storage comes from, given back before this returns |
| **returns** | ok, or the allocator refusal, with the order as it was |

### sort_within

```mach
pub fun sort_within(scope: *std.sync.cancel.Scope, addrs: *std.net.ip.Addr, count: usize, owner: *std.allocator.Allocator) std.net.resolve.types.Error
```

order the destinations of a lookup under its scope

| Parameter | |
| :--- | :--- |
| `scope` | bounds the work |
| `addrs` | destinations, to be discarded on failure |
| `count` | how many there are |
| `owner` | owns any working storage |
| **returns** | NO_ERROR, the scope's reason or the allocator refusal |

