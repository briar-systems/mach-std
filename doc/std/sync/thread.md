[std](../README.md) / [sync](README.md) / **thread**

# std.sync.thread

thread creation and resource ownership

every spawned thread has one private owner record. the public handle may move
after spawn because target trampolines refer to that record, never the handle.
a joinable thread leaves the record for join. detach transfers it to the
exiting thread, which releases it after the user context has been destroyed.

where a thread comes from
a static linux executable has no loader, so std creates its threads itself
with clone. macOS and Windows threads always come from the system (pthread_create
through libSystem, and CreateThread). a loader-hosted linux process is one the
kernel started with an interpreter, or a shared library, which is loader-hosted
by construction. thread-locals and any C runtime's per-thread state exist there
only on threads the host creates, so std never clones one. spawn goes through
a backend the program installs, and with none installed it returns
ThreadError.unsupported and starts nothing.

a shared library, a dynamic executable or anything that links a C library on
linux therefore needs a backend before any std thread can start, including the
ones std.log, std.io.runtime and std.sync.worker_pool spawn. std names no libc
symbol, so a host-thread backend is a package of its own, and a program installs
it by depending on it and importing one of its modules, which is what puts its
definitions in the link. replacement is link time only, so a shared library that
carries std needs the backend in its own link, and no other image can supply
it. exactly one backend belongs in a link, and two fail it. the override is the
three symbols OS-CONTRACT.md specifies, and nothing checks their shapes.

Source: [`src/sync/thread.mach`](../../../src/sync/thread.mach)

Uses types from [`std.io.error`](../io/error.md), [`std.system.os`](../system/os.md).

| Type | | |
| :--- | :--- | :--- |
| [`ThreadError`](#threaderror) | `tag` | a refused thread operation |
| [`Operation`](#operation) | `def` |  |
| [`Priority`](#priority) | `tag` | how the scheduler weighs a thread against the others of its process |
| [`Config`](#config) | `rec` | portable thread creation policy |
| [`Thread`](#thread) | `rec` | handle to a spawned thread |
| [`Token`](#token) | `def` | the calling thread's identity, as current_token returns it |
| [`CpuSet`](#cpuset) | `rec` | a set of CPUs over words the caller owns |

| Functions | |
| :--- | :--- |
| [`code`](#code) | the portable status code of an error, for diagnostics that keep an i64 |
| [`message`](#message) | a static description of a refused thread operation |
| [`config_default`](#config_default) | initialize a thread configuration with portable defaults |
| [`at_exit`](#at_exit) | register a routine every thread std starts runs once its entry has returned and its context was destroyed, after the routines registered before it, for a module that keeps per-thread state to give it back |
| [`any_started`](#any_started) | whether std has started a thread in this process, without reading a thread-local |
| [`runs_at_exit`](#runs_at_exit) | whether the calling thread runs the routines at_exit registers when it ends, which only a thread std started does |
| [`capture_main`](#capture_main) | record the calling thread as the process's main thread |
| [`locals_ready`](#locals_ready) | whether the runtime's thread setup ran, so std may read the calling thread's thread-locals without asking whether std started it |
| [`arm_exit`](#arm_exit) | arrange for f(arg) to run once as the calling thread ends, for a module that keeps per-thread state to give it back |
| [`spawn_with_config`](#spawn_with_config) | spawn with borrowed caller context and explicit configuration |
| [`spawn_owned_with_config`](#spawn_owned_with_config) | spawn with owned caller context and explicit configuration |
| [`spawn_with`](#spawn_with) | spawn with borrowed caller context and default configuration |
| [`spawn_config`](#spawn_config) | spawn a zero-argument function with explicit configuration |
| [`spawn_owned`](#spawn_owned) | spawn with owned caller context and default configuration |
| [`spawn`](#spawn) | spawn a zero-argument function with default configuration |
| [`join`](#join) | join and release every library-owned resource |
| [`detach`](#detach) | transfer ownership to the running or completed thread |
| [`is_done`](#is_done) | check whether a joinable thread body has finished |
| [`diagnostic_id`](#diagnostic_id) | return the stable native diagnostic identifier captured at spawn |
| [`current_token`](#current_token) | the calling thread's identity, read without a system call |
| [`set_current_priority`](#set_current_priority) | move the calling thread to a priority, whether std started it or not |
| [`current_priority`](#current_priority) | the calling thread's priority |
| [`cpu_set`](#cpu_set) | an empty CPU set over caller-provided words |
| [`cpu_set_clear`](#cpu_set_clear) | remove every CPU from the set |
| [`cpu_set_add`](#cpu_set_add) | add a CPU to the set |
| [`cpu_set_contains`](#cpu_set_contains) | whether a CPU is in the set |
| [`cpu_set_size`](#cpu_set_size) | the number of CPUs in the set |
| [`cpu_set_nth`](#cpu_set_nth) | the n-th CPU in the set, counting from zero in ascending index order |
| [`current_affinity`](#current_affinity) | read the calling thread's CPU affinity into set |
| [`affinity_words`](#affinity_words) | the number of words a CPU set needs to hold the calling thread's affinity |
| [`set_current_affinity`](#set_current_affinity) | pin the calling thread to the CPUs in set |
| [`pin_current_to`](#pin_current_to) | pin the calling thread to one CPU |
| [`allowed_cpus`](#allowed_cpus) | list the CPUs the calling thread may run on, in ascending index order |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `ERROR_INVALID` | `i64` | `-22` |  |
| `ERROR_NO_MEMORY` | `i64` | `-12` |  |
| `ERROR_UNSUPPORTED` | `i64` | `-95` |  |
| `DEFAULT_STACK_RESERVE` | `usize` | `2097152` |  |
| `MIN_STACK_RESERVE` | `usize` | `65536` |  |
| `MAX_NAME_BYTES` | `usize` | `15` |  |

## Types

### ThreadError

```mach
pub tag ThreadError: u8 { invalid; exhausted; unsupported; native: std.io.error.Error; }
```

a refused thread operation

| Case | Payload | |
| :--- | :--- | :--- |
| `invalid` |  | a configuration outside the portable policy, or a handle that is not joinable (never spawned, already joined or detached) |
| `exhausted` |  | the owner record could not be allocated |
| `unsupported` |  | the target refused a policy it does not implement (stack commit), or a loader-hosted linux process has no thread backend installed |
| `native` | `std.io.error.Error` | the target refused, its operation being OP_CREATE for a spawn, OP_WAIT for a join and OP_CLOSE for a detach |

### Operation

```mach
pub def Operation: err[ThreadError]
```

### Priority

```mach
pub tag Priority: u8 { normal; background; }
```

how the scheduler weighs a thread against the others of its process

there is no level above normal, since linux grants one only to a privileged
process. a level is a hint: each system maps it to its own scheduling knob

| Case | Payload | |
| :--- | :--- | :--- |
| `normal` |  | the system's default for a thread nothing lowered |
| `background` |  | yields to every normal thread and still runs whenever a CPU would otherwise idle. linux nice 10, darwin qos utility, windows below normal |

### Config

```mach
pub rec Config {
    stack_reserve: usize;
    stack_commit:  usize;
    name:          str;
    priority:      Priority;
}
```

portable thread creation policy

| Field | Type | |
| :--- | :--- | :--- |
| `stack_reserve` | `usize` | virtual address space reserved for the stack, or 0 for default |
| `stack_commit` | `usize` | initial committed stack bytes, or 0 for the target default |
| `name` | `str` | nil or a portable ASCII diagnostic name of at most 15 bytes |
| `priority` | `Priority` | normal leaves the new thread where the system starts it, which on linux is the creating thread's nice and on darwin and windows the system default. background moves it there before f runs |

### Thread

```mach
pub rec Thread {
    tid:   i64;
    stack: usize;
    done:  i64;
}
```

handle to a spawned thread

| Field | Type | |
| :--- | :--- | :--- |
| `tid` | `i64` | stable native diagnostic identifier, or a negative spawn error |
| `stack` | `usize` | opaque resource-owner address, retained for source compatibility |
| `done` | `i64` | 0 while joinable, 1 after join, -1 after detach |

### Token

```mach
pub def Token: i64
```

the calling thread's identity, as current_token returns it

a token is positive and never 0, so a caller may keep 0 for "no thread". two
live threads never share one, and one thread reads the same token for its
whole life. a thread that has ended may leave its token to a later thread.

### CpuSet

```mach
pub rec CpuSet {
    words:    *u64;
    capacity: usize;
    count:    usize;
}
```

a set of CPUs over words the caller owns

CPU i is bit i % 64 of words[i / 64]. count is how many leading words are
meaningful, capacity how many the caller provided. nothing is allocated.

| Field | Type | |
| :--- | :--- | :--- |
| `words` | `*u64` | the mask words |
| `capacity` | `usize` | words available at words |
| `count` | `usize` | words in use, never more than capacity |

## Functions

### code

```mach
pub fun code(e: ThreadError) i64
```

the portable status code of an error, for diagnostics that keep an i64

| Parameter | |
| :--- | :--- |
| `e` | error to convert |
| **returns** | a negative code, the native code itself for ThreadError.native |

### message

```mach
pub fun message(e: ThreadError) str
```

a static description of a refused thread operation

| Parameter | |
| :--- | :--- |
| `e` | the error |
| **returns** | static text |

### config_default

```mach
pub fun config_default(c: *Config)
```

initialize a thread configuration with portable defaults

| Parameter | |
| :--- | :--- |
| `c` | configuration to fill with the default reserve, no commit, no name and normal priority |

### at_exit

```mach
pub fun at_exit(f: fun()) bool
```

register a routine every thread std starts runs once its entry has returned and its context was
destroyed, after the routines registered before it, for a module that keeps per-thread state to
give it back. they run before the routine arm_exit gave the thread. a thread std did not start
never runs them (runs_at_exit), and arm_exit is the way to reach one. nothing takes one back

| Parameter | |
| :--- | :--- |
| `f` | the routine, run on the ending thread |
| **returns** | false when EXIT_ROUTINES are registered already and f is not |

### any_started

```mach
pub fun any_started() bool
```

whether std has started a thread in this process, without reading a thread-local

until it holds, no thread std started exists, so a program that never spawns,
or whose spawns all failed, has none of them to run at_exit's routines

### runs_at_exit

```mach
pub fun runs_at_exit() bool
```

whether the calling thread runs the routines at_exit registers when it ends, which only a thread
std started does. it reads a thread-local only once any_started holds

### capture_main

```mach
pub fun capture_main()
```

record the calling thread as the process's main thread

std.runtime's thread setup calls it before main, once thread-locals are in
place, and nothing else should. a program whose own mach_thread_setup leaves it
out keeps every thread off the paths that read thread-locals of std's

### locals_ready

```mach
#[inline("always")]
pub fun locals_ready() bool
```

whether the runtime's thread setup ran, so std may read the calling thread's
thread-locals without asking whether std started it. false under a replaced
mach_thread_setup that leaves capture_main out, and in a shared library, which
has no runtime of std's to run it

### arm_exit

```mach
pub fun arm_exit(f: std.system.os.ExitRoutine, arg: ptr) bool
```

arrange for f(arg) to run once as the calling thread ends, for a module that
keeps per-thread state to give it back

a thread std started runs it after its entry returns, its context was
destroyed and the routines at_exit registered ran, before its thread-locals
are wiped. any other thread but
the main one has it run by the system or the loader-hosted backend
(os.thread_exit_arm), which may run it after the thread-locals are gone, so f
reaches its state through arg alone. the main thread's end ends the process, so
it is armed with nothing to run. one routine per thread: a second call replaces
the first, and every call in a process passes the same f, which a system may
keep from its first call

| Parameter | |
| :--- | :--- |
| `f` | the routine, run on the ending thread |
| `arg` | its argument |
| **returns** | true when f will run as the thread ends or the thread is the main one, false where std cannot see the thread end: before locals_ready holds, or on a loader-hosted linux thread whose backend arms nothing |

### spawn_with_config

```mach
pub fun spawn_with_config(f: fun(*u8), arg: *u8, c: *Config, t: *Thread) Operation
```

spawn with borrowed caller context and explicit configuration

arg must remain valid until the entry returns. ownership stays with the caller.

| Parameter | |
| :--- | :--- |
| `f` | entry function run on the new thread with arg |
| `arg` | borrowed context passed to f |
| `c` | creation policy, validated before anything is allocated |
| `t` | handle filled in, its tid holding the failure code on refusal |
| **returns** | ok, invalid for a config outside the policy, exhausted, unsupported, or the native refusal |

### spawn_owned_with_config

```mach
pub fun spawn_owned_with_config(f: fun(*u8), arg: *u8, destroy: fun(*u8), c: *Config, t: *Thread) Operation
```

spawn with owned caller context and explicit configuration

destroy runs exactly once after the entry returns, including an early return.
if spawning fails, destroy runs before this call returns.

| Parameter | |
| :--- | :--- |
| `f` | entry function run on the new thread with arg |
| `arg` | owned context passed to f and then to destroy |
| `destroy` | releases arg |
| `c` | creation policy, validated before anything is allocated |
| `t` | handle filled in, its tid holding the failure code on refusal |
| **returns** | as spawn_with_config |

### spawn_with

```mach
pub fun spawn_with(f: fun(*u8), arg: *u8, t: *Thread) Operation
```

spawn with borrowed caller context and default configuration

| Parameter | |
| :--- | :--- |
| `f` | entry function run on the new thread with arg |
| `arg` | borrowed context passed to f, valid until f returns |
| `t` | handle filled in |
| **returns** | as spawn_with_config |

### spawn_config

```mach
pub fun spawn_config(f: fun(), c: *Config, t: *Thread) Operation
```

spawn a zero-argument function with explicit configuration

| Parameter | |
| :--- | :--- |
| `f` | entry function run on the new thread |
| `c` | creation policy |
| `t` | handle filled in |
| **returns** | as spawn_with_config |

### spawn_owned

```mach
pub fun spawn_owned(f: fun(*u8), arg: *u8, destroy: fun(*u8), t: *Thread) Operation
```

spawn with owned caller context and default configuration

| Parameter | |
| :--- | :--- |
| `f` | entry function run on the new thread with arg |
| `arg` | owned context passed to f and then to destroy |
| `destroy` | releases arg, run once after f returns or before a refusal returns |
| `t` | handle filled in |
| **returns** | as spawn_with_config |

### spawn

```mach
pub fun spawn(f: fun(), t: *Thread) Operation
```

spawn a zero-argument function with default configuration

| Parameter | |
| :--- | :--- |
| `f` | entry function run on the new thread |
| `t` | handle filled in |
| **returns** | as spawn_with_config |

### join

```mach
pub fun join(t: *Thread) Operation
```

join and release every library-owned resource

| Parameter | |
| :--- | :--- |
| `t` | handle of a joinable thread |
| **returns** | ok once joined and released, invalid for a handle that is not joinable, or the target's refusal with the handle still joinable |

### detach

```mach
pub fun detach(t: *Thread) Operation
```

transfer ownership to the running or completed thread

| Parameter | |
| :--- | :--- |
| `t` | handle of a joinable thread |
| **returns** | ok once the thread owns its record, invalid for a handle that is not joinable, or the target's refusal with the handle still joinable |

### is_done

```mach
pub fun is_done(t: *Thread) bool
```

check whether a joinable thread body has finished

| Parameter | |
| :--- | :--- |
| `t` | thread handle |
| **returns** | true once the body finished or the handle was joined, false after detach |

### diagnostic_id

```mach
pub fun diagnostic_id(t: *Thread) i64
```

return the stable native diagnostic identifier captured at spawn

| Parameter | |
| :--- | :--- |
| `t` | thread handle |
| **returns** | its tid, negative when the spawn failed |

### current_token

```mach
pub fun current_token() Token
```

the calling thread's identity, read without a system call

the token is the address os.thread_block reads. on linux that is the thread
pointer, whoever owns it: std's block on the main thread of a static image and
on every thread std spawns, and the C runtime's on the main thread under a
loader and on a thread C code created. each thread has its own, so the token
is distinct and costs no system call on all of them. a raw clone without
CLONE_SETTLS inherits its parent's thread pointer and so its parent's token,
and must not call into std. on darwin and windows a thread std did not create
has no block, and its token falls back to its thread id. no freestanding
target has threads, so this is not built there.

### set_current_priority

```mach
pub fun set_current_priority(p: Priority) err[std.io.error.Error]
```

move the calling thread to a priority, whether std started it or not

a thread already at p is left as it is. going back to normal from background
raises the thread, which linux refuses with PERMISSION unless
RLIMIT_NICE or CAP_SYS_NICE allows it

| Parameter | |
| :--- | :--- |
| `p` | the priority to run at |
| **returns** | ok, or the refusal |

### current_priority

```mach
pub fun current_priority() res[Priority, std.io.error.Error]
```

the calling thread's priority

a thread something else lowered reads as background once it is at or below
the level background sets: linux nice 10 or more, darwin qos utility or
lower, windows below normal or lower

| Parameter | |
| :--- | :--- |
| **returns** | the priority, or the refusal |

### cpu_set

```mach
pub fun cpu_set(words: *u64, capacity: usize) CpuSet
```

an empty CPU set over caller-provided words

| Parameter | |
| :--- | :--- |
| `words` | storage for the mask words |
| `capacity` | number of words at words |
| **returns** | the set, with every word cleared |

### cpu_set_clear

```mach
pub fun cpu_set_clear(set: *CpuSet)
```

remove every CPU from the set

| Parameter | |
| :--- | :--- |
| `set` | set whose capacity words are all cleared |

### cpu_set_add

```mach
pub fun cpu_set_add(set: *CpuSet, cpu: usize) bool
```

add a CPU to the set

| Parameter | |
| :--- | :--- |
| `set` | set to add to |
| `cpu` | global CPU index |
| **returns** | false when the CPU does not fit the set's words |

### cpu_set_contains

```mach
pub fun cpu_set_contains(set: *CpuSet, cpu: usize) bool
```

whether a CPU is in the set

| Parameter | |
| :--- | :--- |
| `set` | set to read |
| `cpu` | global CPU index |
| **returns** | true when cpu is in the set |

### cpu_set_size

```mach
pub fun cpu_set_size(set: *CpuSet) usize
```

the number of CPUs in the set

| Parameter | |
| :--- | :--- |
| `set` | set to read |
| **returns** | count of set bits over the words in use |

### cpu_set_nth

```mach
pub fun cpu_set_nth(set: *CpuSet, n: usize) opt[usize]
```

the n-th CPU in the set, counting from zero in ascending index order

| Parameter | |
| :--- | :--- |
| `set` | set to read |
| `n` | zero-based position among the CPUs in the set |
| **returns** | the CPU index, or none when the set holds n CPUs or fewer |

### current_affinity

```mach
pub fun current_affinity(set: *CpuSet) err[std.io.error.Error]
```

read the calling thread's CPU affinity into set

a set too small for the platform's mask is refused with RANGE; size it with
affinity_words first. darwin has no CPU affinity and refuses with UNSUPPORTED.

| Parameter | |
| :--- | :--- |
| `set` | set whose words receive the mask |
| **returns** | ok with set.count updated, or the refusal |

### affinity_words

```mach
pub fun affinity_words() res[usize, std.io.error.Error]
```

the number of words a CPU set needs to hold the calling thread's affinity

| Parameter | |
| :--- | :--- |
| **returns** | the word count, or the refusal |

### set_current_affinity

```mach
pub fun set_current_affinity(set: *CpuSet) err[std.io.error.Error]
```

pin the calling thread to the CPUs in set

| Parameter | |
| :--- | :--- |
| `set` | CPUs to allow |
| **returns** | ok, INVALID for an empty set or CPUs the process may not use, UNSUPPORTED where the platform cannot express the set, or the refusal |

### pin_current_to

```mach
pub fun pin_current_to(cpu: usize) err[std.io.error.Error]
```

pin the calling thread to one CPU

| Parameter | |
| :--- | :--- |
| `cpu` | global CPU index, as allowed_cpus reports it |
| **returns** | ok, INVALID for a CPU the process may not use, or the refusal |

### allowed_cpus

```mach
pub fun allowed_cpus(out: *usize, capacity: usize, out_count: *usize) err[std.io.error.Error]
```

list the CPUs the calling thread may run on, in ascending index order

a consumer that runs one worker per CPU pins worker i to out[i].

| Parameter | |
| :--- | :--- |
| `out` | destination for global CPU indices |
| `capacity` | entries available at out |
| `out_count` | CPUs listed, or CPUs available when capacity is too small |
| **returns** | ok, RANGE when capacity is too small, or the refusal |

