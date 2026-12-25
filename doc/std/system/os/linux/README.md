[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / **linux**

# std.system.os.linux

linux OS interface

forwards the complete surface: threads and the thread pointer's block from
std.system.os.linux.thread, everything else from std.system.os.linux.shared.
consumers who need linux-specific functionality import this module
directly rather than going through std.system.os.

The directory's root module is [`std.system.os.linux`](../linux.md).

| Module | |
| :--- | :--- |
| [`aarch64`](aarch64.md) | aarch64-specific linux thread primitives |
| [`handoff`](handoff.md) | what a new linux thread is handed, and the gate it passes before it runs |
| [`hosted`](hosted.md) | thread creation in a loader-hosted process |
| [`memory`](memory.md) | how much memory this process may use, as linux tells it |
| [`riscv32`](riscv32.md) | riscv32-specific linux thread primitives |
| [`riscv64`](riscv64.md) | riscv64-specific linux thread primitives |
| [`shared`](shared.md) | code shared across all linux ISA implementations |
| [`thread`](thread.md) | thread creation, join and detach on linux, and the calling thread's block |
| [`vdso`](vdso.md) | the functions the linux kernel maps into every process, its vDSO |
| [`x86_64`](x86_64.md) | x86_64-specific linux thread primitives |

