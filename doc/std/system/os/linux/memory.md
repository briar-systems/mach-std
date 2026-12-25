[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [linux](README.md) / **memory**

# std.system.os.linux.memory

how much memory this process may use, as linux tells it

the machine, the cgroups the process is in and its address space limit each
bound it, and the answer is the least of them. a cgroup bounds everything below
it, so one of a process's parents may be the one that runs out first, and every
level up to the root of the hierarchy the process can see is read. a container
is a cgroup, and its limit is the only sign in it that the machine's memory is
not all its own

everything here is read from files the kernel writes, without an allocator.

Source: [`src/system/os/linux/memory.mach`](../../../../../src/system/os/linux/memory.mach)

Uses types from [`std.system.os.shared`](../shared.md).

| Functions | |
| :--- | :--- |
| [`memory_status`](#memory_status) | read how much memory this process may use |

---

## Functions

### memory_status

```mach
pub fun memory_status(out: *std.system.os.shared.MemoryStatus) i64
```

read how much memory this process may use

| Parameter | |
| :--- | :--- |
| `out` | filled with the limit and what is available under it |
| **returns** | 0, or a negative native code, ENOTSUP where the kernel tells no figure of what is available |

