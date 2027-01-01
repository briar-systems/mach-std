[std](../../README.md) / [runtime](../README.md) / **require**

# std.runtime.require

the check, ahead of everything else a program runs, that the processor has what the build
selects

a build emits the extensions its target selects anywhere, std's own start-up included, so
a processor without one of them stops at whatever instruction comes first. the entry calls
the check before it does anything else, and a program whose processor lacks something says
what on stderr and ends with status 126, which a shell gives a file it cannot run.

the check itself must run on the processor it turns away. it is asm throughout, from the
entry to the exit, so the compiler emits nothing into it, and its text holds no `$if`, so a
build of the system's floor assembles the same instructions and refuses any that the floor
lacks. what the build needs reaches it as data, the rows of std.system.cpu.extension.

only a build that selects an extension with a row past its system's floor carries it. every
x86_64 is asked with cpuid. on aarch64 and riscv64 the system is, by its words on linux
and by name on darwin, and what it does not know is not checked. windows on aarch64 tells of
what a processor has and not of what it lacks, so there nothing is checked. riscv32 has no
check either.

the check lies in the entry, so a program without std.runtime and a shared library have
none, and what a loader runs ahead of the entry, such as the initializers of a shared
library, runs before it.

The directory's root module is [`std.runtime.require`](../require.md).

| Module | |
| :--- | :--- |
| [`names`](names.md) | the part of std.runtime.require that asks darwin about an aarch64 processor |
| [`words`](words.md) | the part of std.runtime.require that reads linux's words on an aarch64 or riscv64 processor |
| [`x86_64`](x86_64.md) | the part of std.runtime.require that asks an x86-64 processor |

