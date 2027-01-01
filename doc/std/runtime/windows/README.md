[std](../../README.md) / [runtime](../README.md) / **windows**

# std.runtime.windows

windows program entrypoint, one for every architecture

The directory's root module is [`std.runtime.windows`](../windows.md).

| Module | |
| :--- | :--- |
| [`cmdline`](cmdline.md) | the windows command line split into arguments, as UTF-8 or as raw UTF-16, and joined back from UTF-16 arguments |
| [`start`](start.md) | windows program start, the same on every architecture |
| [`x86_64`](x86_64.md) | the check, ahead of everything else an x86_64 windows program runs, that the processor has what the build needs (std.runtime.require) |

