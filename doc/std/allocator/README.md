[std](../README.md) / **allocator**

# std.allocator

generic allocator interface and utilities

this is intended to be the glue between platform memory primitives and higher
level containers/types

teardown follows one rule across std. a dnit that releases something which can
be refused returns err and reports the first refusal, one that cannot fail
returns nothing, and a nil or zeroed value is ok to tear down

The directory's root module is [`std.allocator`](../allocator.md).

| Module | |
| :--- | :--- |
| [`arena`](arena.md) | arena allocator implementation |
| [`bump`](bump.md) | bump allocator over page mappings of its own |
| [`fixed`](fixed.md) | fixed-buffer bump allocator |
| [`heap`](heap.md) | general-purpose size-class heap |
| [`page`](page.md) | page allocator adapter |
| [`stack`](stack.md) | stack allocation with mark and release scopes |
| [`testing`](testing.md) | an allocator built to make memory bugs fail loudly in tests |

