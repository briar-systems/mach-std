[std](../README.md) / **runtime**

# std.runtime

program entrypoint contract

The directory's root module is [`std.runtime`](../runtime.md).

| Module | |
| :--- | :--- |
| [`darwin`](darwin.md) | darwin program entrypoint, dispatched by architecture |
| [`freestanding`](freestanding.md) | freestanding program entrypoint, dispatched by architecture |
| [`linux`](linux.md) | linux program entrypoint, dispatched by architecture |
| [`native`](native.md) | the process arguments as the host passed them, before any conversion |
| [`require`](require.md) | the check, ahead of everything else a program runs, that the processor has what the build selects |
| [`stack`](stack.md) | the stack left on the calling thread |
| [`uefi`](uefi.md) | uefi program entrypoint |
| [`wasi`](wasi.md) | wasi program entrypoint |
| [`windows`](windows.md) | windows program entrypoint, one for every architecture |

| Directory | |
| :--- | :--- |
| [`darwin/`](darwin/README.md) | darwin program entrypoint, dispatched by architecture |
| [`freestanding/`](freestanding/README.md) | freestanding program entrypoint, dispatched by architecture |
| [`linux/`](linux/README.md) | linux program entrypoint, dispatched by architecture |
| [`native/`](native/README.md) | the process arguments as the host passed them, before any conversion |
| [`require/`](require/README.md) | the check, ahead of everything else a program runs, that the processor has what the build selects |
| [`stack/`](stack/README.md) | the stack left on the calling thread |
| [`windows/`](windows/README.md) | windows program entrypoint, one for every architecture |

