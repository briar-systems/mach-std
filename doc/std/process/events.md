[std](../README.md) / [process](README.md) / **events**

# std.process.events

portable process lifecycle events

Source: [`src/process/events.mach`](../../../src/process/events.mach)

Uses types from [`std.io.error`](../io/error.md), [`std.io.lifecycle`](../io/lifecycle.md), [`std.io.runtime`](../io/runtime.md), [`std.system.os`](../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`Kind`](#kind) | `def` | what an event reports, one of the kinds below |
| [`Event`](#event) | `rec` | one lifecycle event, as next drains it |
| [`Capabilities`](#capabilities) | `rec` | which kinds of event the target can deliver |
| [`Source`](#source) | `rec` | the process's one event source, filled by make or make_runtime |

| Functions | |
| :--- | :--- |
| [`watch_resize`](#watch_resize) | deliver RESIZE when the terminal is resized, from now until close |
| [`waitable`](#waitable) | what a wait can watch beside its own objects to end when an event is pending: the source's wait queue, ready while it holds anything to take, an event's wake or anything else watched on it, which `wait(source, 0)` takes |
| [`make`](#make) | claim the process's event source with its own wait queue |
| [`make_runtime`](#make_runtime) | claim the process's event source on a runtime's wait queue |
| [`capabilities`](#capabilities-1) | which kinds of event this target delivers |
| [`notify_service_stop`](#notify_service_stop) | windows service handlers call this for stop, shutdown, or preshutdown control |
| [`next`](#next) | events are coalesced by kind and drained in service-to-resize priority order |
| [`begin_runtime_drain`](#begin_runtime_drain) | begin the graceful close of a runtime in answer to a termination event |
| [`wait`](#wait) | standalone sources may wait directly, runtime-attached sources use runtime wait |
| [`queue`](#queue) | the wait queue a standalone source waits on and every event wakes, so a caller can watch more on it (a child's end, std.process.exec.watch_exit) and have `wait` return for either |
| [`close`](#close) | release the process's event source: the native handlers are restored, the owned queue closed and the runtime registration released |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `SERVICE_STOP` | `Kind` | `0` | the service manager asked for a stop, which the program reports through notify_service_stop |
| `CONSOLE_CLOSE` | `Kind` | `1` | the console window closed, the user logged off or the system shuts down |
| `TERMINATE` | `Kind` | `2` | SIGTERM on posix, Ctrl-Break on windows |
| `INTERRUPT` | `Kind` | `3` | SIGINT on posix, Ctrl-C on windows |
| `RELOAD` | `Kind` | `4` | SIGHUP, on posix alone |
| `RESIZE` | `Kind` | `5` | the terminal was resized, delivered only once watch_resize asks for it |

## Types

### Kind

```mach
pub def Kind: u8
```

what an event reports, one of the kinds below

### Event

```mach
pub rec Event {
    kind: Kind;
}
```

one lifecycle event, as next drains it

| Field | Type | |
| :--- | :--- | :--- |
| `kind` | `Kind` | which event |

### Capabilities

```mach
pub rec Capabilities {
    terminate:     bool;
    interrupt:     bool;
    reload:        bool;
    console_close: bool;
    service_stop:  bool;
    resize:        bool;
}
```

which kinds of event the target can deliver

| Field | Type | |
| :--- | :--- | :--- |
| `terminate` | `bool` | TERMINATE is delivered |
| `interrupt` | `bool` | INTERRUPT is delivered |
| `reload` | `bool` | RELOAD is delivered |
| `console_close` | `bool` | CONSOLE_CLOSE is delivered |
| `service_stop` | `bool` | SERVICE_STOP is delivered |
| `resize` | `bool` | RESIZE is delivered once watch_resize asks for it |

### Source

```mach
pub rec Source {
    generation:   usize;
    owns_queue:   bool;
    runtime:      *std.io.runtime.Runtime;
    registration: std.io.runtime.SourceToken;
    registered:   bool;
}
```

the process's one event source, filled by make or make_runtime

| Field | Type | |
| :--- | :--- | :--- |
| `generation` | `usize` | which claim of the process this source holds |
| `owns_queue` | `bool` | the source made its own wait queue, so wait and queue work |
| `runtime` | `*std.io.runtime.Runtime` | the runtime the source is attached to, or nil |
| `registration` | `std.io.runtime.SourceToken` | the source's registration with that runtime |
| `registered` | `bool` | registration is live |

## Functions

### watch_resize

```mach
pub fun watch_resize(source: *Source) err[std.io.error.Error]
```

deliver RESIZE when the terminal is resized, from now until close. a source delivers it only
once asked, since a caller that ends on any event would otherwise end on a resize

| Parameter | |
| :--- | :--- |
| `source` | the open source |
| **returns** | ok, also when already watched. CLOSED for a source that is not the open owner, UNSUPPORTED where capabilities says resize is not delivered, or the native failure |

### waitable

```mach
pub fun waitable(source: *Source) res[std.system.os.Waitable, std.io.error.Error]
```

what a wait can watch beside its own objects to end when an event is pending: the source's
wait queue, ready while it holds anything to take, an event's wake or anything else watched
on it, which `wait(source, 0)` takes

| Parameter | |
| :--- | :--- |
| `source` | the open source |
| **returns** | the waitable, borrowed until close, or CLOSED for a source that is not the open owner |

### make

```mach
pub fun make(source: *Source) err[std.io.error.Error]
```

claim the process's event source with its own wait queue

a SIGINT or SIGHUP the process ignores when the source opens stays ignored, for it and
for the children it starts, so a program run under nohup or as a shell's background job
is not ended by its terminal

| Parameter | |
| :--- | :--- |
| `source` | the source to fill, which close releases |
| **returns** | BUSY when another source owns the process, or the native failure |

### make_runtime

```mach
pub fun make_runtime(source: *Source, runtime: *std.io.runtime.Runtime) err[std.io.error.Error]
```

claim the process's event source on a runtime's wait queue. the source must
close before the runtime whose queue it borrows

an ignored SIGINT or SIGHUP stays ignored, as make leaves it

an event that becomes pending ends the runtime's wait with zero completions,
as a caller wake does: the caller drains with next after every wait return,
the same as after the standalone wait

| Parameter | |
| :--- | :--- |
| `source` | the source to fill, which close releases |
| `runtime` | the open runtime to attach to |
| **returns** | BUSY when another source owns the process, CLOSED for a runtime that is not open, or the native failure |

### capabilities

```mach
pub fun capabilities() Capabilities
```

which kinds of event this target delivers

| Parameter | |
| :--- | :--- |
| **returns** | reload and resize on posix, console_close and service_stop on windows, terminate and interrupt on both. a windows console reports a resize in its own input, which a terminal wait ends on |

### notify_service_stop

```mach
pub fun notify_service_stop(source: *Source) err[std.io.error.Error]
```

windows service handlers call this for stop, shutdown, or preshutdown control

| Parameter | |
| :--- | :--- |
| `source` | the open source to deliver SERVICE_STOP through |
| **returns** | CLOSED for a source that is not the open owner, UNSUPPORTED off windows, or the native failure to wake the waiter |

### next

```mach
pub fun next(source: *Source) res[opt[Event], std.io.error.Error]
```

events are coalesced by kind and drained in service-to-resize priority order

| Parameter | |
| :--- | :--- |
| `source` | the open source |
| **returns** | the next pending event, absent when none is pending, or CLOSED for a source that is not the open owner |

### begin_runtime_drain

```mach
pub fun begin_runtime_drain(
    source: *Source,
    runtime: *std.io.runtime.Runtime,
    event: Event,
) res[std.io.lifecycle.CloseResult, std.io.error.Error]
```

begin the graceful close of a runtime in answer to a termination event

| Parameter | |
| :--- | :--- |
| `source` | the open source the event came from |
| `runtime` | the runtime to close |
| `event` | the event, any kind but RELOAD |
| **returns** | the runtime's close result, or INVALID for a source that is not the open owner, a nil runtime or a RELOAD event |

### wait

```mach
pub fun wait(source: *Source, timeout_ms: i32) res[bool, std.io.error.Error]
```

standalone sources may wait directly, runtime-attached sources use runtime wait.
the wait also returns when anything else watched on the source's queue is ready

| Parameter | |
| :--- | :--- |
| `source` | the open source, made by make |
| `timeout_ms` | how long to wait, 0 to only look and -1 without limit |
| **returns** | whether an event is pending after the wait, INVALID for a source that is not the open owner or is attached to a runtime, or the native failure |

### queue

```mach
pub fun queue(source: *Source) *std.system.os.IoQueue
```

the wait queue a standalone source waits on and every event wakes, so a caller
can watch more on it (a child's end, std.process.exec.watch_exit) and have
`wait` return for either

| Parameter | |
| :--- | :--- |
| `source` | the open source |
| **returns** | the queue, borrowed until close, or nil for a source that is not the open owner or is attached to a runtime |

### close

```mach
pub fun close(source: *Source) err[std.io.error.Error]
```

release the process's event source: the native handlers are restored, the
owned queue closed and the runtime registration released. the first
refusal is reported after every step has run

after CONSOLE_CLOSE the process is still ended by the system's time limit, so a
close leaves the program running to finish its cleanup

| Parameter | |
| :--- | :--- |
| `source` | the open source |
| **returns** | CLOSED for a source that is not the open owner, BUSY while another close runs, or the first refusal |

