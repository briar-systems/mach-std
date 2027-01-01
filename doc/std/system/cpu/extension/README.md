[std](../../../README.md) / [system](../../README.md) / [cpu](../README.md) / **extension**

# std.system.cpu.extension

which instruction-set extensions the running processor has, by the compiler's names

this is the processor's own answer for every extension std can ask about, whatever the build
selects. a program that picks a path at run time wants `std.system.cpu.features`, whose few
fields are cached and count what the build selects. this asks anew on every call, for a
program that reports on the processor or builds for it.

x86_64 reads cpuid and xcr0. aarch64 and riscv ask the operating system, which answers for
what it knows, so an older kernel leaves extensions unknown. linux and darwin answer for
most of them, windows for fewer. the rows and the extensions left out are in
std.system.cpu.extension.x86_64, aarch64 and riscv.

The directory's root module is [`std.system.cpu.extension`](../extension.md).

| Module | |
| :--- | :--- |
| [`aarch64`](aarch64.md) | the aarch64 extensions linux answers for, and where |
| [`riscv`](riscv.md) | the riscv extensions linux answers for, and where |
| [`table`](table.md) | the extensions std can ask the running processor about, on the build's architecture |
| [`x86_64`](x86_64.md) | the x86-64 extensions cpuid answers for, and where |

