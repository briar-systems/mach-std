[std](../README.md) / **memory**

# std.memory

low-level memory operations for raw and typed buffers

The directory's root module is [`std.memory`](../memory.md).

| Module | |
| :--- | :--- |
| [`buffers`](buffers.md) | on-demand buffers with caller-declared size classes, byte budgets and wake-ups |
| [`linear`](linear.md) | the pages of a wasm linear memory, which only grows |
| [`secret`](secret.md) | secret-welded storage: allocation and borrows |
| [`table`](table.md) | chunked element storage whose live elements never move |
| [`weld`](weld.md) | untyped storage retyped as any T, a T holding a secret included |

