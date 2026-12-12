[std](../README.md) / [allocator](README.md) / **stack**

# std.allocator.stack

reserved, growable stack allocator with mark and release scopes

init reserves a contiguous range of address space once and commits pages as
the top grows, so nothing ever moves: a block stays valid until a release
passes below it, and the top block resizes in place up to the reservation.
mark captures the top and release returns everything allocated since, in
one store, whatever was allocated. released pages stay committed for reuse
until dnit. init_fixed runs the same stack over a caller's buffer, which is
the form a target with no pages capability has.

allocate[T] is the direct path, an inlinable bump with no dispatch. it is
also the only path that knows T, so when a release, a rollback or dnit
passes below a block of a type holding a secret, the freed bytes up to the
highest such block are wiped. a stack that never held a secret wipes
nothing, and bytes taken through the Allocator are never wiped. the
Allocator rolls back or resizes the top block and sets retains, since
freeing any other block reclaims nothing until a release.

a scoped workload, each round's nodes freed by one release:

    var s: stack.Stack;
    val err_init: err[allocator.Error] = stack.init(?s, 1024 * 1024 * 1024);
    if (sel err_init.err) { ret 1; }
    fin { stack.dnit(?s); }
    var round: usize = 0;
    for (round != rounds) {
        val m: stack.Mark = stack.mark(?s);
        fin { stack.release(?s, m); }
        val res_nodes: res[*Node, allocator.Error] = stack.allocate[Node](?s, count);
        if (sel res_nodes.err) { ret 2; }
        build(res_nodes.ok, count);
        round = round + 1;
    }

Source: [`src/allocator/stack.mach`](../../../src/allocator/stack.mach)

Uses types from [`std.allocator`](../allocator.md).

| Type | | |
| :--- | :--- | :--- |
| [`Stack`](#stack) | `rec` | a contiguous stack of allocations over reserved address space |
| [`Mark`](#mark) | `rec` | a point on a stack that release returns to |

| Functions | |
| :--- | :--- |
| [`init`](#init) | initialize a Stack over a fresh reservation of address space |
| [`init_fixed`](#init_fixed) | initialize a Stack over a caller's buffer, which it never grows past |
| [`dnit`](#dnit) | release everything, wipe what held a secret, and give the reservation back |
| [`allocator`](#allocator) | wire up an Allocator backed by this Stack |
| [`mark`](#mark-1) | the stack's top, for release to return to |
| [`release`](#release) | free every block allocated since m in one step |
| [`allocate`](#allocate) | allocate count uninitialized elements of T from the top |

---

## Types

### Stack

```mach
pub rec Stack {
    base:      ptr;
    top:       usize;
    committed: usize;
    reserved:  usize;
    secret:    usize;
    owned:     bool;
}
```

a contiguous stack of allocations over reserved address space

| Field | Type | |
| :--- | :--- | :--- |
| `base` | `ptr` | first byte of the range |
| `top` | `usize` | offset of the first free byte |
| `committed` | `usize` | bytes from base that are usable |
| `reserved` | `usize` | bytes from base that may ever be committed |
| `secret` | `usize` | offset past the highest live block whose type holds a secret |
| `owned` | `bool` | the range is a reservation dnit gives back, not a caller's buffer |

### Mark

```mach
pub rec Mark {
    top: usize;
}
```

a point on a stack that release returns to

| Field | Type | |
| :--- | :--- | :--- |
| `top` | `usize` | the stack's top when the mark was taken |

## Functions

### init

Only where `capability.HAS_PAGES`.

```mach
pub fun init(s: *Stack, reserve: usize) err[std.allocator.Error]
```

initialize a Stack over a fresh reservation of address space

nothing is committed until the first allocation, and reserving costs no
memory, so the reservation may be far larger than the stack ever holds.
it is the most the stack can hold, and on a 32-bit target it competes for
the address space. wasi cannot reserve, so there the whole reservation is
taken from linear memory at once

| Parameter | |
| :--- | :--- |
| `s` | Stack to initialize |
| `reserve` | bytes of address space, rounded up to whole pages |
| **returns** | ok, `invalid` for a nil stack or a zero reserve, `overflow` when the rounded reserve does not fit usize, or `exhausted` when the system refuses the reservation |

### init_fixed

```mach
pub fun init_fixed(s: *Stack, buf: ptr, size: usize) err[std.allocator.Error]
```

initialize a Stack over a caller's buffer, which it never grows past

| Parameter | |
| :--- | :--- |
| `s` | Stack to initialize |
| `buf` | the buffer, which must outlive the stack |
| `size` | its size in bytes |
| **returns** | ok, or `invalid` for a nil stack or buffer |

### dnit

```mach
pub fun dnit(s: *Stack) err[std.allocator.Error]
```

release everything, wipe what held a secret, and give the reservation back

a fixed stack's buffer stays with its caller

| Parameter | |
| :--- | :--- |
| `s` | Stack to destroy |
| **returns** | ok, or the system's negative code as `release` when the reservation was refused back |

### allocator

```mach
pub fun allocator(a: *std.allocator.Allocator, s: *Stack) err[std.allocator.Error]
```

wire up an Allocator backed by this Stack

| Parameter | |
| :--- | :--- |
| `a` | Allocator to initialize |
| `s` | initialized Stack (must outlive the Allocator) |
| **returns** | ok, or `invalid` when either pointer is nil |

### mark

```mach
#[inline("always")]
pub fun mark(s: *Stack) Mark
```

the stack's top, for release to return to

| Parameter | |
| :--- | :--- |
| `s` | the Stack |
| **returns** | a Mark at the current top |

### release

```mach
#[inline("always")]
pub fun release(s: *Stack, m: Mark)
```

free every block allocated since m in one step

blocks below m stay valid. a mark above the top, left by an outer release,
frees nothing

| Parameter | |
| :--- | :--- |
| `s` | the Stack |
| `m` | a mark taken on s |

### allocate

```mach
#[inline("always")]
pub fun allocate[T](s: *Stack, count: usize) res[*T, std.allocator.Error]
```

allocate count uninitialized elements of T from the top

| Parameter | |
| :--- | :--- |
| `s` | the Stack |
| `count` | number of elements (0 returns nil) |
| **returns** | the elements, or `invalid` for a nil stack, `overflow` when the byte count does not fit usize, or `exhausted` past the reservation or when the system refuses to commit |

