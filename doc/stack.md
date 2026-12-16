# Stack allocation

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
