[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **child**

# std.system.os.windows.child

the table of spawned children: waiting for, watching, terminating and reaping
them

Source: [`src/system/os/windows/child.mach`](../../../../../src/system/os/windows/child.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Type | | |
| :--- | :--- | :--- |
| [`Child`](#child) | `rec` | a child this process spawned and has yet to reap, in a node of its own so any number can be held |

| Functions | |
| :--- | :--- |
| [`child_spin_lock`](#child_spin_lock) | take the lock that guards the child table |
| [`child_spin_unlock`](#child_spin_unlock) | release the lock child_spin_lock took |
| [`child_make`](#child_make) | make the node a spawn commits its child in |
| [`child_free`](#child_free) | free a node no child is committed in |
| [`child_commit`](#child_commit) | bind a node to a spawned process and make it waitable |
| [`child_locked`](#child_locked) | the committed child with a pid, or nil |
| [`child_handle`](#child_handle) | the process handle of the child with a pid, or INVALID_HANDLE_VALUE |
| [`duplicate_child_handle`](#duplicate_child_handle) | duplicate a tracked child's process handle with wait and exit-code query rights so a background watcher can observe exit without racing child_close |
| [`terminate_child`](#terminate_child) | forcefully stop a spawned child without reaping it |
| [`terminate_group`](#terminate_group) | terminate every process in a group's job without reaping its child |
| [`release_group`](#release_group) | let the processes in a group's job outlive its child |
| [`probe_group`](#probe_group) | whether any process is left in a group's job |
| [`process_watch`](#process_watch) | make the end of the tracked child `pid` a completion on `queue`, so the queue's wait returns once the child ends: a wait completion packet associated with the child's handle (windows 8 and later) carries `context` as its overlapped pointer |
| [`process_unwatch`](#process_unwatch) | release a watch process_watch made, whether or not it fired, removing a completion it queued and nobody took |
| [`wait`](#wait) | wait for a tracked child to end and reap it |
| [`wait_pid`](#wait_pid) | wait with no resource usage |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `TERMINATE_CHILD_EXIT_CODE` | `u32` | `137` | the exit code of a child std stops, as a shell reports a killed process |
| `WNOHANG` | `i32` | `1` | wait options |
| `WUNTRACED` | `i32` | `2` |  |
| `WCONTINUED` | `i32` | `8` |  |

## Types

### Child

```mach
pub rec Child {
    next:      *Child;
    prev:      *Child;
    handle:    isize;
    job:       isize;
    ended:     isize;
    pid:       u32;
    code:      u32;
    grouped:   bool;
    completed: bool;
}
```

a child this process spawned and has yet to reap, in a node of its own so any
number can be held

| Field | Type | |
| :--- | :--- | :--- |
| `next` | `*Child` | the child spawned after this one |
| `prev` | `*Child` | the child spawned before it |
| `handle` | `isize` | the process handle, which pins the pid until it closes |
| `job` | `isize` | the job object of a grouped child's group, or 0 |
| `ended` | `isize` | the thread pool's wait on handle that wait_any started, or 0 |
| `pid` | `u32` | the process id |
| `code` | `u32` | the exit code, once completed |
| `grouped` | `bool` | it was spawned into a group of its own |
| `completed` | `bool` | a wait read its exit code, and only closing its handles is left |

## Functions

### child_spin_lock

```mach
pub fun child_spin_lock()
```

take the lock that guards the child table

### child_spin_unlock

```mach
pub fun child_spin_unlock()
```

release the lock child_spin_lock took

### child_make

```mach
pub fun child_make() *Child
```

make the node a spawn commits its child in

made before the process, so a refusal comes while there is no child to lose

| Parameter | |
| :--- | :--- |
| **returns** | the node, or nil when there is no memory |

### child_free

```mach
pub fun child_free(child: *Child)
```

free a node no child is committed in

### child_commit

```mach
pub fun child_commit(child: *Child, pid: u32, handle: isize)
```

bind a node to a spawned process and make it waitable

| Parameter | |
| :--- | :--- |
| `child` | the node, its group already set for a grouped child |
| `pid` | the process id |
| `handle` | the process handle, which the node owns from here |

### child_locked

```mach
pub fun child_locked(pid: u32) *Child
```

the committed child with a pid, or nil. the caller holds the lock

### child_handle

```mach
pub fun child_handle(pid: u32) isize
```

the process handle of the child with a pid, or INVALID_HANDLE_VALUE

### duplicate_child_handle

```mach
pub fun duplicate_child_handle(pid: i64) isize
```

duplicate a tracked child's process handle with wait and exit-code query
rights so a background watcher can observe exit without racing child_close

| Parameter | |
| :--- | :--- |
| `pid` | child process ID returned by spawn |
| **returns** | duplicated handle (caller owns and closes), or INVALID_HANDLE_VALUE |

### terminate_child

```mach
pub fun terminate_child(pid: i64) i64
```

forcefully stop a spawned child without reaping it

the retained process handle identifies the exact child even if Windows has
reused its numeric PID. the handle stays registered and open after
TerminateProcess, so wait_pid remains responsible for collecting the exit
status and closing it.
for parity with POSIX, callers must serialize termination and reaping of the
same child. concurrent waits on one child are not supported.

| Parameter | |
| :--- | :--- |
| `pid` | child process ID returned by spawn |
| **returns** | 0 on success, or negative errno |

### terminate_group

```mach
pub fun terminate_group(group: i64) i64
```

terminate every process in a group's job without reaping its child

the group token is the child pid, pinned until its retained process handle
closes. reaping the child closes its job and ends every process left in it,
so a group whose child is gone has no process left: ESRCH, as kill gives for
an empty group on posix.

| Parameter | |
| :--- | :--- |
| `group` | the group token from a grouped spawn |
| **returns** | 0, also for a group already empty, ESRCH once its child is reaped, or another negative errno |

### release_group

```mach
pub fun release_group(group: i64) i64
```

let the processes in a group's job outlive its child

the job loses its kill-on-close limit, so reaping the child, which closes the
job, ends none of them. until then the group can still be terminated.

| Parameter | |
| :--- | :--- |
| `group` | the group token from a grouped spawn |
| **returns** | 0, ESRCH once its child is reaped, or another negative errno |

### probe_group

```mach
pub fun probe_group(group: i64) i64
```

whether any process is left in a group's job

reaping the group's child closes its job, and the job's kill-on-close limit
ends every process left in it, so a group whose child is gone has none left
that can be found here, those release_group let go on included.

| Parameter | |
| :--- | :--- |
| `group` | the group token from a grouped spawn |
| **returns** | 0 while a process is left, ESRCH once none is, or another negative errno |

### process_watch

```mach
pub fun process_watch(queue: *std.system.os.shared.IoQueue, pid: i64, context: u64) i64
```

make the end of the tracked child `pid` a completion on `queue`, so the
queue's wait returns once the child ends: a wait completion packet
associated with the child's handle (windows 8 and later) carries `context`
as its overlapped pointer

| Parameter | |
| :--- | :--- |
| `queue` | the queue |
| `pid` | the child |
| `context` | the nonzero context the completion carries |
| **returns** | the watch, the packet's handle, which process_unwatch releases, or negative errno (ECHILD for a pid this process does not track) |

### process_unwatch

```mach
pub fun process_unwatch(queue: *std.system.os.shared.IoQueue, watch: i64) i64
```

release a watch process_watch made, whether or not it fired, removing a
completion it queued and nobody took

| Parameter | |
| :--- | :--- |
| `queue` | the queue the watch was made on |
| `watch` | the watch process_watch returned |
| **returns** | 0, or the negative errno |

### wait

```mach
pub fun wait(pid: i64, status: *std.system.os.shared.ProcessStatus, options: i32, rusage: *u8) std.system.os.shared.WaitResult
```

wait for a tracked child to end and reap it

| Parameter | |
| :--- | :--- |
| `pid` | a child's pid, or -1 for any tracked child |
| `status` | receives how the child ended, or nil |
| `options` | WNOHANG or 0. anything else is ENOTSUP |
| `rusage` | must be nil, anything else is ENOTSUP |
| **returns** | the reaped pid, a zero pid when WNOHANG found none ended, or the error, ECHILD when no such child is tracked |

### wait_pid

```mach
pub fun wait_pid(pid: i64, status: *std.system.os.shared.ProcessStatus, options: i32) std.system.os.shared.WaitResult
```

wait with no resource usage

| Parameter | |
| :--- | :--- |
| `pid` | the child |
| `status` | receives the child's status |
| `options` | WNOHANG and the other wait flags |
| **returns** | the child and its error, or neither when there is no event |

