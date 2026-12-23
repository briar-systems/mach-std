[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [linux](README.md) / **handoff**

# std.system.os.linux.handoff

what a new linux thread is handed, and the gate it passes before it runs

both ways std makes a thread use this: the raw clone of
std.system.os.linux.thread and the backend of std.system.os.linux.hosted. the
creator fills a Task and a zeroed Gate where the new thread can read them. the
thread names itself, reports how that went and stops at the gate. the creator
then opens the gate, or refuses the thread, so thread_spawn answers for a
thread that is known to run.

Source: [`src/system/os/linux/handoff.mach`](../../../../../src/system/os/linux/handoff.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Task`](#task) | `rec` | a thread's work and the words its owner shares with it, as thread_spawn was given them |
| [`Gate`](#gate) | `rec` | the words the creator and the new thread wait on, zero to start with |

| Functions | |
| :--- | :--- |
| [`gate_pass`](#gate_pass) | set the calling thread up and wait at the gate, on the new thread |
| [`gate_settle`](#gate_settle) | wait for the new thread to be set up, and refuse it where that failed, on the creator |
| [`gate_open`](#gate_open) | let the thread gate_settle reported on run its task, on the creator |
| [`task_run`](#task_run) | run a task to its end and settle with its owner, on the new thread |

---

## Types

### Task

```mach
pub rec Task {
    f:           fun(*u8);
    arg:         *u8;
    state:       *i64;
    reclaimable: *u32;
    owner:       ptr;
    owner_size:  usize;
    name:        *u8;
}
```

a thread's work and the words its owner shares with it, as thread_spawn was
given them. the pointers into the owner's block hold until the thread is
joined, or releases the block itself once detached

| Field | Type | |
| :--- | :--- | :--- |
| `f` | `fun(*u8)` | the routine to run |
| `arg` | `*u8` | its argument |
| `state` | `*i64` | the join state, 0 until the thread ends or is detached |
| `reclaimable` | `*u32` | the word that becomes 1 once the thread needs nothing the owner holds |
| `owner` | `ptr` | the owner's block, which the thread unmaps when it ends detached |
| `owner_size` | `usize` | the block's size in bytes |
| `name` | `*u8` | the diagnostic name, empty for none |

### Gate

```mach
pub rec Gate {
    setup:       u32;
    run:         u32;
    setup_error: i64;
}
```

the words the creator and the new thread wait on, zero to start with

| Field | Type | |
| :--- | :--- | :--- |
| `setup` | `u32` | 1 once the thread is set up and setup_error is final |
| `run` | `u32` | the creator's answer, RUN_WAITING until it is given |
| `setup_error` | `i64` | 0, or the negative errno the thread's setup failed with |

## Functions

### gate_pass

```mach
pub fun gate_pass(g: *Gate, name: *u8) bool
```

set the calling thread up and wait at the gate, on the new thread

| Parameter | |
| :--- | :--- |
| `g` | the gate the creator waits at |
| `name` | the diagnostic name to take, empty for none |
| **returns** | whether the thread runs its task, false where the creator refused it |

### gate_settle

```mach
pub fun gate_settle(g: *Gate) i64
```

wait for the new thread to be set up, and refuse it where that failed, on the
creator

a refused thread ends without running its task, and the gate may be gone at
any time after

| Parameter | |
| :--- | :--- |
| `g` | the gate the new thread stops at |
| **returns** | 0 with the thread stopped at the gate, or the negative errno of its setup |

### gate_open

```mach
pub fun gate_open(g: *Gate)
```

let the thread gate_settle reported on run its task, on the creator

the gate may be gone at any time after

| Parameter | |
| :--- | :--- |
| `g` | the gate the new thread stops at |

### task_run

```mach
pub fun task_run(t: *Task) bool
```

run a task to its end and settle with its owner, on the new thread

| Parameter | |
| :--- | :--- |
| `t` | the task |
| **returns** | whether the thread was detached, so it releases the owner's block. it otherwise sets the reclaim word as the last thing it does |

