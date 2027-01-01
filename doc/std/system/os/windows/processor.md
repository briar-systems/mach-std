[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **processor**

# std.system.os.windows.processor

the processors: their count, their instruction-set extensions and which of
them a thread may run on

Source: [`src/system/os/windows/processor.mach`](../../../../../src/system/os/windows/processor.mach)

Uses types from [`std.system.cpu.extension.table`](../../cpu/extension/table.md), [`std.system.cpu.features`](../../cpu/features.md).

| Functions | |
| :--- | :--- |
| [`cpu_count`](#cpu_count) | the number of CPUs available to this process |
| [`cpu_features`](#cpu_features) | the running processor's instruction-set extensions |
| [`cpu_extensions`](#cpu_extensions) | whether the processor has each extension std can ask about |
| [`cpu_dit`](#cpu_dit) | windows offers no way to set the data-independent-timing mode |
| [`thread_affinity`](#thread_affinity) | read the calling thread's CPU affinity, as global CPU indices |
| [`set_thread_affinity`](#set_thread_affinity) | pin the calling thread to the CPUs set in words |

---

## Functions

### cpu_count

```mach
pub fun cpu_count() i64
```

the number of CPUs available to this process

GetActiveProcessorCount over all processor groups, so machines with more
than 64 logical processors report fully. never returns less than 1.

| Parameter | |
| :--- | :--- |
| **returns** | usable CPU count (>= 1) |

### cpu_features

```mach
pub fun cpu_features(out: *std.system.cpu.features.Features) i64
```

the running processor's instruction-set extensions

x86_64 reads cpuid, which needs no OS. aarch64 asks the kernel, which reports
the armv8 crypto extensions as one feature

| Parameter | |
| :--- | :--- |
| `out` | filled with the extensions the processor has |
| **returns** | 0 |

### cpu_extensions

```mach
pub fun cpu_extensions(out: *std.system.cpu.extension.table.Answers) i64
```

whether the processor has each extension std can ask about

x86_64 reads cpuid and xcr0. aarch64 asks the kernel, whose no does not tell a processor
that lacks a feature from a windows that does not know it, so there an extension reads
present or unknown

| Parameter | |
| :--- | :--- |
| `out` | receives the answer for each, in the order of the rows |
| **returns** | 0 |

### cpu_dit

```mach
pub fun cpu_dit() i64
```

windows offers no way to set the data-independent-timing mode

| Parameter | |
| :--- | :--- |
| **returns** | ENOTSUP |

### thread_affinity

```mach
pub fun thread_affinity(words: *u64, capacity: usize, out_count: *usize) i64
```

read the calling thread's CPU affinity, as global CPU indices

CPU i is bit i % 64 of words[i / 64]. out_count covers every active
processor across all groups, and only the thread's own group has bits set.

| Parameter | |
| :--- | :--- |
| `words` | destination for the mask words |
| `capacity` | number of words the destination holds |
| `out_count` | words written, or words needed when capacity is too small |
| **returns** | 0, ERANGE when capacity is too small, or the native refusal |

### set_thread_affinity

```mach
pub fun set_thread_affinity(words: *u64, count: usize) i64
```

pin the calling thread to the CPUs set in words

every set CPU must lie in one processor group, since a thread's affinity is a
single group's mask. a set spanning groups is refused rather than truncated.

| Parameter | |
| :--- | :--- |
| `words` | mask words, CPU i is bit i % 64 of words[i / 64] |
| `count` | number of mask words |
| **returns** | 0, EINVAL for an empty set or an inactive CPU, ENOTSUP for a set spanning groups, or the native refusal |

