[std](../README.md) / [memory](README.md) / **weld**

# std.memory.weld

untyped storage retyped as any T, a T holding a secret included

a `::` cast refuses to give a pointer the secret qualifier, so storage that
arrives untyped reaches a secret-holding T only through this move, which the
compiler does not see as a cast. std.system.os.secret welds fresh secret
mappings with it and std.allocator.stack its blocks.

Source: [`src/memory/weld.mach`](../../../src/memory/weld.mach)

| Functions | |
| :--- | :--- |
| [`weld`](#weld) | storage at data, as a *T |

---

## Functions

### weld

```mach
pub fun weld[T](data: ptr) *T
```

storage at data, as a *T

call it on storage that holds nothing of T's yet, so no secret ever passes
through the untyped pointer

| Parameter | |
| :--- | :--- |
| `[T]` | the type the storage is welded to |
| `data` | the storage |
| **returns** | data as a *T |

