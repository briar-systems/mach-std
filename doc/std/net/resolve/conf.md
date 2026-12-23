[std](../../README.md) / [net](../README.md) / [resolve](README.md) / **conf**

# std.net.resolve.conf

resolv.conf resolver policy

Source: [`src/net/resolve/conf.mach`](../../../../src/net/resolve/conf.mach)

Uses types from [`std.io.error`](../../io/error.md), [`std.net.ip`](../ip.md).

| Type | | |
| :--- | :--- | :--- |
| [`Config`](#config) | `rec` | parsed resolver policy with glibc-compatible defaults and caps |

| Functions | |
| :--- | :--- |
| [`defaults`](#defaults) | reset config to the default policy with no nameservers or search domains |
| [`search_domain`](#search_domain) | the search domain slot at index |
| [`parse_line`](#parse_line) | fold one configuration line into config, skipping comments and noise |
| [`finish`](#finish) | complete a parsed configuration |
| [`load`](#load) | load the target resolver policy from /etc/resolv.conf |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `DNS_PORT` | `u16` | `53` | the port nameservers are asked on |
| `MAX_NAMESERVERS` | `usize` | `3` | the most nameservers a configuration keeps |
| `MAX_SEARCH` | `usize` | `6` | the most search domains a configuration keeps |
| `MAX_NAME` | `usize` | `254` | bytes in a search domain slot, its terminator included |

## Types

### Config

```mach
pub rec Config {
    nameservers:      [3]std.net.ip.Endpoint;
    nameserver_count: usize;
    search:           [1524]u8;
    search_count:     usize;
    ndots:            u32;
    timeout_ms:       u64;
    attempts:         u32;
    rotate:           bool;
}
```

parsed resolver policy with glibc-compatible defaults and caps

| Field | Type | |
| :--- | :--- | :--- |
| `nameservers` | `[3]std.net.ip.Endpoint` | servers queried in order (rotated when rotate is set) |
| `nameserver_count` | `usize` | valid entries in nameservers |
| `search` | `[1524]u8` | MAX_SEARCH nul-terminated slots of MAX_NAME bytes each |
| `search_count` | `usize` | valid slots in search |
| `ndots` | `u32` | dot threshold selecting literal-first lookup order |
| `timeout_ms` | `u64` | per-request wait before the next server is tried, within the lookup's scope, 1000 to 60000 when read from a file |
| `attempts` | `u32` | full passes over the nameserver list, 1 to 10 when read from a file |
| `rotate` | `bool` | start each lookup at a different server |

## Functions

### defaults

```mach
pub fun defaults(config: *Config)
```

reset config to the default policy with no nameservers or search domains

| Parameter | |
| :--- | :--- |
| `config` | the configuration to reset |

### search_domain

```mach
pub fun search_domain(config: *Config, index: usize) *u8
```

the search domain slot at index

| Parameter | |
| :--- | :--- |
| `config` | the configuration holding the slots |
| `index` | the slot, below MAX_SEARCH, not checked |
| **returns** | the nul-terminated slot inside config |

### parse_line

```mach
pub fun parse_line(config: *Config, line: *u8)
```

fold one configuration line into config, skipping comments and noise

| Parameter | |
| :--- | :--- |
| `config` | the configuration to update |
| `line` | the nul-terminated line |

### finish

```mach
pub fun finish(config: *Config)
```

complete a parsed configuration

one with no reachable nameserver falls back to loopback, matching every
mainstream resolver's behavior

| Parameter | |
| :--- | :--- |
| `config` | the configuration to complete |

### load

```mach
pub fun load(config: *Config) err[std.io.error.Error]
```

load the target resolver policy from /etc/resolv.conf

| Parameter | |
| :--- | :--- |
| `config` | receives the policy, the defaults and whatever was parsed before a failure included |
| **returns** | ok, a missing file being the defaults, or the failure to open, read or close the file |

