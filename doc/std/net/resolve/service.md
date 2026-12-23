[std](../../README.md) / [net](../README.md) / [resolve](README.md) / **service**

# std.net.resolve.service

service name to port resolution

Source: [`src/net/resolve/service.mach`](../../../../src/net/resolve/service.mach)

Uses types from [`std.net.resolve.types`](types.md).

| Functions | |
| :--- | :--- |
| [`numeric`](#numeric) | parse a decimal port, rejecting overflow and empty or trailing garbage |
| [`scan_line`](#scan_line) | fold one services line into the search |
| [`lookup`](#lookup) | resolve a service name to a port via /etc/services |

---

## Functions

### numeric

```mach
pub fun numeric(service: str, port: *u16) bool
```

parse a decimal port, rejecting overflow and empty or trailing garbage

| Parameter | |
| :--- | :--- |
| `service` | the nul-terminated text, nil refused |
| `port` | receives the port, left untouched on refusal |
| **returns** | true for a number up to 65535 and nothing else |

### scan_line

```mach
pub fun scan_line(line: *u8, service: str, socket_kind: std.net.resolve.types.SocketKind, port: *u16) bool
```

fold one services line into the search. true when the line resolves it

| Parameter | |
| :--- | :--- |
| `line` | the nul-terminated line |
| `service` | the name or alias sought |
| `socket_kind` | the protocol it must be listed under |
| `port` | receives the port on a match |
| **returns** | true when the line resolves it |

### lookup

```mach
pub fun lookup(service: str, socket_kind: std.net.resolve.types.SocketKind) res[opt[u16], std.net.resolve.types.Error]
```

resolve a service name to a port via /etc/services

| Parameter | |
| :--- | :--- |
| **returns** | the port of the first matching entry, absent when no entry matches or the file is missing, or the open, read or close failure |

