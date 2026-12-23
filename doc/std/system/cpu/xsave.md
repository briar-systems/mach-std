[std](../../README.md) / [system](../README.md) / [cpu](README.md) / **xsave**

# std.system.cpu.xsave

the x86-64 extended vector state, turned on for code that runs with no operating system

an instruction that reads a ymm or zmm register faults until CR4.OSXSAVE is set and XCR0
enables the state behind it (Intel SDM volume 1, 13.3 and 14.2). an operating system does
both. on bare metal and under uefi firmware the program does, in std.runtime's entry for
the core that enters it and here for every other core the program starts.

the state enabled is what the build selects: ymm for avx, which every wider extension
implies, and the opmask and zmm registers for avx512f. a build that selects neither
changes nothing. state std and the compiler never use, such as the amx tiles, is left to
the program that does.

Source: [`src/system/cpu/xsave.mach`](../../../../src/system/cpu/xsave.mach)

| Functions | |
| :--- | :--- |
| [`enable`](#enable) | enable the vector state the build selects on the calling core |

---

## Functions

### enable

```mach
#[naked]
#[symbol("_std_xsave_enable")]
pub fun enable()
```

enable the vector state the build selects on the calling core

needs ring 0 and a processor with the selected extensions, as either write faults
otherwise. state already enabled stays so. it is asm throughout, so an entry may call it
before any mach code can run, and it uses rax, rcx and rdx alone

