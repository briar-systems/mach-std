[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [linux](README.md) / **hosted**

# std.system.os.linux.hosted

thread creation in a loader-hosted process

a thread there has to carry the initial-exec thread-locals of every module and
the C runtime's per-thread state, and only the host's own thread creation
builds those. std names no host symbol, so it reaches that creation through
three link-time defaults, which a backend package replaces with strong
definitions of the same names. the pairing is unchecked: a replacement takes
exactly these shapes. all three or none, as a handle only means something to
the backend that made it. a fourth default, independent of the three, runs a
routine when a thread the host created ends, and a backend that leaves it in
place leaves such threads without one. replacement is link time only, so each image that
carries std and spawns has the backend in its own link. a secret never crosses
this seam.

Source: [`src/system/os/linux/hosted.mach`](../../../../../src/system/os/linux/hosted.mach)

Uses types from [`std.system.os.linux.handoff`](handoff.md), [`std.system.os.shared`](../shared.md).

| Type | | |
| :--- | :--- | :--- |
| [`Entry`](#entry) | `def` | what a backend starts: the thread runs entry(arg) and exits with its result |

| Functions | |
| :--- | :--- |
| [`thread_spawn`](#thread_spawn) | create a thread through the backend, or refuse with its answer |
| [`thread_join`](#thread_join) | wait for a thread thread_spawn made to end |
| [`thread_detach`](#thread_detach) | give up the handle of a thread thread_spawn made |
| [`thread_exit_arm`](#thread_exit_arm) | run f(arg) when the calling thread, one the host created, ends |

---

## Types

### Entry

```mach
#[convention("platform")]
pub def Entry: fun(*u8) *u8
```

what a backend starts: the thread runs entry(arg) and exits with its result. a backend may be C, so it is called by
the platform's convention

## Functions

### thread_spawn

```mach
pub fun thread_spawn(wipe: fun(), task: *std.system.os.linux.handoff.Task, stack_reserve: usize, stack_commit: usize, native: *usize) i64
```

create a thread through the backend, or refuse with its answer

with no backend installed that answer is ENOTSUP, before anything starts. the
thread gets no std block, so its stack bounds are unknown, as on any thread
the host created

| Parameter | |
| :--- | :--- |
| `wipe` | wipes the calling thread's thread-local block as the thread ends |
| `task` | the work and its owner, copied |
| `stack_reserve` | the usable stack in bytes, a multiple of the page size |
| `stack_commit` | the bytes to commit up front, or 0 for the host's default |
| `native` | receives the backend's handle |
| **returns** | thread ID on success, or negative errno on failure |

### thread_join

```mach
pub fun thread_join(native: usize) i64
```

wait for a thread thread_spawn made to end

| Parameter | |
| :--- | :--- |
| `native` | the handle thread_spawn stored |
| **returns** | 0, or the backend's negative errno |

### thread_detach

```mach
pub fun thread_detach(native: usize) i64
```

give up the handle of a thread thread_spawn made

| Parameter | |
| :--- | :--- |
| `native` | the handle thread_spawn stored |
| **returns** | 0, or the backend's negative errno |

### thread_exit_arm

```mach
pub fun thread_exit_arm(f: std.system.os.shared.ExitRoutine, arg: ptr) i64
```

run f(arg) when the calling thread, one the host created, ends

| Parameter | |
| :--- | :--- |
| `f` | the routine to run |
| `arg` | its argument |
| **returns** | 0 once armed, or the backend's negative errno |

