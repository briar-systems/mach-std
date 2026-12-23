[std](../../README.md) / [net](../README.md) / [resolve](README.md) / **linux**

# std.net.resolve.linux

linux native resolver adapter

resolution policy, in order: numeric addresses, RFC 6761 localhost names,
the hosts file, then DNS over the resolv.conf nameservers with search-domain
and ndots handling. results are ordered per RFC 6724. this speaks to the
kernel directly, with no libc involved, so nsswitch plugin modules do not
apply. systems routing resolution policy through a local stub resolver
(systemd-resolved and peers) keep that policy, since the stub sits behind
the nameserver interface.

Source: [`src/net/resolve/linux.mach`](../../../../src/net/resolve/linux.mach)

Uses types from [`std.allocator`](../../allocator.md), [`std.net.resolve.conf`](conf.md), [`std.net.resolve.types`](types.md), [`std.sync.cancel`](../../sync/cancel.md).

| Functions | |
| :--- | :--- |
| [`resolve_with_config`](#resolve_with_config) | resolve a query with a given policy instead of /etc/resolv.conf |
| [`resolve`](#resolve) | resolve a query with the policy loaded from /etc/resolv.conf |

---

## Functions

### resolve_with_config

```mach
pub fun resolve_with_config(scope: *std.sync.cancel.Scope, query: *std.net.resolve.types.Query, owner: *std.allocator.Allocator,
    limits: std.net.resolve.types.ResultLimits, output: *std.net.resolve.types.Resolution, config: *std.net.resolve.conf.Config) std.net.resolve.types.Error
```

resolve a query with a given policy instead of /etc/resolv.conf

| Parameter | |
| :--- | :--- |
| `scope` | bounds and cancels the lookup |
| `query` | what to resolve |
| `owner` | the allocator the result's storage comes from |
| `limits` | caps on the result |
| `output` | the resolution to fill, owned by the caller and released with shared.dnit |
| `config` | the resolver policy |
| **returns** | kind NO_ERROR on success, INVALID for a nil query, owner or output, or the lookup's failure |

### resolve

```mach
pub fun resolve(scope: *std.sync.cancel.Scope, query: *std.net.resolve.types.Query, owner: *std.allocator.Allocator, limits: std.net.resolve.types.ResultLimits,
    output: *std.net.resolve.types.Resolution) std.net.resolve.types.Error
```

resolve a query with the policy loaded from /etc/resolv.conf

| Parameter | |
| :--- | :--- |
| `scope` | bounds and cancels the lookup |
| `query` | what to resolve |
| `owner` | the allocator the result's storage comes from |
| `limits` | caps on the result |
| `output` | the resolution to fill, owned by the caller and released with shared.dnit |
| **returns** | kind NO_ERROR on success, SYSTEM_FAILURE when resolv.conf cannot be read, or the lookup's failure |

