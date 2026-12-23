[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [linux](README.md) / **vdso**

# std.system.os.linux.vdso

the functions the linux kernel maps into every process, its vDSO

the kernel puts a small ELF image beside the program and names its address in
the auxiliary vector (AT_SYSINFO_EHDR). its functions answer in user space
what would otherwise take a system call. no loader binds them for a program
std starts, so this finds one by name, as a loader would

Source: [`src/system/os/linux/vdso.mach`](../../../../../src/system/os/linux/vdso.mach)

| Functions | |
| :--- | :--- |
| [`find`](#find) | where a function of the image is |

---

## Functions

### find

```mach
pub fun find(image: usize, name: str) usize
```

where a function of the image is

the records are ELF64's, so a 32-bit target finds nothing

| Parameter | |
| :--- | :--- |
| `image` | the image's address, as AT_SYSINFO_EHDR gives it, or 0 for none |
| `name` | the function's symbol |
| **returns** | its address, or 0 where the image does not define it |

