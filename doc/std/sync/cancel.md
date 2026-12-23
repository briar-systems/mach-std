[std](../README.md) / [sync](README.md) / **cancel**

# std.sync.cancel

caller-owned hierarchical cancellation

threading model
each scope's lock guards its state, its registrations and its children's
sibling links. attach and unregister take only their scope's lock, and
make_child, dnit and dnit_wait take the parent's (the last two then the
scope's own).
a cancel walks the subtree top-down, holding a parent's lock while it visits
that parent's children. locks are only ever taken parent before child.
finish, registration_wait and reason take no lock.

reclaiming storage
a cancel that claimed a registration reads it until its hooks have returned,
and holds the scope the registration was attached to until then. unregister
never waits for that and dnit answers busy, so both are safe in a callback or
under a lock a callback takes. registration_wait and dnit_wait block until the
cancel is done, so neither may be called there.

a shared scope serializes attach and unregister across every thread using
it, and a shared parent serializes make_child and dnit. servers should
give each worker its own root and each connection its own child scope. on a
ryzen 7 5800x3d at -O2, attach plus unregister totals about 3.8M/s on one
scope shared by 8 threads, against about 78M/s on 8 per-thread children

Source: [`src/sync/cancel.mach`](../../../src/sync/cancel.mach)

Uses types from [`std.chrono.time`](../chrono/time.md), [`std.sync.mutex`](mutex.md).

| Type | | |
| :--- | :--- | :--- |
| [`Reason`](#reason) | `tag` | why a scope is no longer active, or that it still is |
| [`StateError`](#stateerror) | `tag` | a refused scope or registration operation |
| [`Deadline`](#deadline) | `rec` | the effective absolute monotonic deadline of a scope |
| [`CancelFun`](#cancelfun) | `def` | a hook run on the cancelling thread, with the context it was attached with and why the scope ended |
| [`Transition`](#transition) | `def` | whether a call made the change it names, or why it was refused |
| [`Operation`](#operation) | `def` | nothing on success, or why the call was refused |
| [`DeadlineQuery`](#deadlinequery) | `def` | a scope's effective deadline, none without one, or why it cannot be read |
| [`Registration`](#registration) | `rec` | a caller-owned slot that ties a cancellation callback to a scope |
| [`Scope`](#scope) | `rec` | a caller-owned node in a cancellation tree, fixed in memory once made |

| Functions | |
| :--- | :--- |
| [`make_root`](#make_root) | scopes are fixed in memory and own no target handle or allocation callers stop starting new calls before reclaiming a destroyed scope |
| [`retain`](#retain) | keep a scope from being destroyed until release |
| [`release`](#release) | end one retain |
| [`make_child`](#make_child) | child deadlines inherit the earliest absolute monotonic ancestor deadline |
| [`registration_make`](#registration_make) | initialization is valid before first attachment or after terminal completion |
| [`attach`](#attach) | successful registration is the ownership linearization point |
| [`attach_with_completion`](#attach_with_completion) | completion publishes external work and must call finish under its lifetime lock |
| [`finish`](#finish) | this must be the completion hook's final registration operation |
| [`unregister`](#unregister) | completion wins only while the registration remains owned by its scope |
| [`registration_wait`](#registration_wait) | block until no cancel holds a registration |
| [`cancel`](#cancel) | cancel a scope and its whole subtree, running each claimed callback |
| [`timeout`](#timeout) | time a scope and its whole subtree out, running each claimed callback |
| [`expire`](#expire) | callers without a runtime may drive absolute deadlines explicitly |
| [`get_deadline`](#get_deadline) | returns the effective deadline and the ancestor that owns it |
| [`reason`](#reason-1) | read why a scope is no longer active, or that it still is |
| [`wait`](#wait) | block until a scope leaves active |
| [`waiter_count`](#waiter_count) | count the threads blocked in wait on a scope |
| [`dnit`](#dnit) | destroy a scope, refusing while anything still uses it |
| [`dnit_wait`](#dnit_wait) | destroy a scope once the calls and callbacks that still use it have returned |

---

## Types

### Reason

```mach
pub tag Reason: u8 { active; cancelled; timed_out; destroyed; invalid; }
```

why a scope is no longer active, or that it still is

| Case | Payload | |
| :--- | :--- | :--- |
| `active` |  | no cancellation has been requested |
| `cancelled` |  | cancelled explicitly through this scope or an ancestor |
| `timed_out` |  | an absolute deadline owned by this scope or an ancestor passed |
| `destroyed` |  | the scope was destroyed, or the call reached a destroyed scope |
| `invalid` |  | the call was refused (nil operands, a registration in use) |

### StateError

```mach
pub tag StateError: u8 { invalid; destroyed; busy; }
```

a refused scope or registration operation

| Case | Payload | |
| :--- | :--- | :--- |
| `invalid` |  | nil operands, a deadline outside the target range, a scope parented to itself, or a scope that was never made |
| `destroyed` |  | the scope (or the parent) has already been destroyed |
| `busy` |  | a scope refused destruction while children, registrations, waiters, its own running callbacks or in-flight callers remain, or a registration refused a wait while a scope still lists it |

### Deadline

```mach
pub rec Deadline {
    at:    std.chrono.time.Instant;
    owner: *Scope;
}
```

the effective absolute monotonic deadline of a scope

| Field | Type | |
| :--- | :--- | :--- |
| `at` | `std.chrono.time.Instant` | the earliest deadline along the ancestor chain |
| `owner` | `*Scope` | the scope that declared it, borrowed from the tree |

### CancelFun

```mach
pub def CancelFun: fun(ptr, Reason)
```

a hook run on the cancelling thread, with the context it was attached with
and why the scope ended

### Transition

```mach
pub def Transition: res[bool, StateError]
```

whether a call made the change it names, or why it was refused

### Operation

```mach
pub def Operation: err[StateError]
```

nothing on success, or why the call was refused

### DeadlineQuery

```mach
pub def DeadlineQuery: res[opt[Deadline], StateError]
```

a scope's effective deadline, none without one, or why it cannot be read

### Registration

```mach
pub rec Registration {
    root:       *Scope;
    scope:      *Scope;
    prev:       *Registration;
    next:       *Registration;
    callback:   CancelFun;
    completion: CancelFun;
    context:    ptr;
    reason:     u32;
    state:      u32;
}
```

a caller-owned slot that ties a cancellation callback to a scope

prepare it with registration_make, then attach it. the fields are internal.

the storage may be reclaimed or attached again once unregister returned true
or registration_wait returned ok. with a completion hook, the hook's own
finish says the same.

| Field | Type | |
| :--- | :--- | :--- |
| `root` | `*Scope` | root of the scope it is attached to, nil while unattached |
| `scope` | `*Scope` | scope it is attached to, nil while unattached or once its callback runs |
| `prev` | `*Registration` | previous registration on the scope's list |
| `next` | `*Registration` | next registration on the scope's list, or on a cancel's claim list |
| `callback` | `CancelFun` | hook run when the scope is cancelled or times out |
| `completion` | `CancelFun` | optional hook run after callback, nil when absent |
| `context` | `ptr` | caller pointer passed to both hooks |
| `reason` | `u32` | state the claiming cancel moved the scope to |
| `state` | `u32` | lifecycle state of the registration, changed atomically |

### Scope

```mach
pub rec Scope {
    root:               *Scope;
    parent:             *Scope;
    first_child:        *Scope;
    prev_sibling:       *Scope;
    next_sibling:       *Scope;
    first_registration: *Registration;
    deadline:           opt[std.chrono.time.Instant];
    deadline_owner:     *Scope;
    state:              u32;
    waiters:            u32;
    gate:               u32;
    lock:               std.sync.mutex.Mutex;
}
```

a caller-owned node in a cancellation tree, fixed in memory once made

prepare it with make_root or make_child and release it with dnit or
dnit_wait. the fields are internal.

| Field | Type | |
| :--- | :--- | :--- |
| `root` | `*Scope` | root of the tree, the scope itself for a root |
| `parent` | `*Scope` | parent scope, nil for a root |
| `first_child` | `*Scope` | head of the list of child scopes |
| `prev_sibling` | `*Scope` | previous child of the same parent |
| `next_sibling` | `*Scope` | next child of the same parent |
| `first_registration` | `*Registration` | head of the list of attached registrations |
| `deadline` | `opt[std.chrono.time.Instant]` | effective absolute monotonic deadline, none when absent |
| `deadline_owner` | `*Scope` | scope that declared the effective deadline |
| `state` | `u32` | active, cancelled, timed out or destroyed, changed atomically |
| `waiters` | `u32` | threads blocked in wait on this scope |
| `gate` | `u32` | in-flight callers plus registrations of this scope a cancel claimed and has not finished with, plus GATE_AWAITED while dnit_wait sleeps on it, or GATE_CLOSED once destroyed |
| `lock` | `std.sync.mutex.Mutex` | guards state, registrations and the children's sibling links |

## Functions

### make_root

```mach
pub fun make_root(scope: *Scope, deadline: opt[std.chrono.time.Instant]) Operation
```

scopes are fixed in memory and own no target handle or allocation
callers stop starting new calls before reclaiming a destroyed scope

a deadline is an absolute monotonic Instant, for example
`time.instant_add(time.instant().ok, timeout)`

| Parameter | |
| :--- | :--- |
| `scope` | storage to make into a root scope |
| `deadline` | absolute monotonic deadline, or none |
| **returns** | ok, or invalid for a nil scope or a malformed deadline |

### retain

```mach
pub fun retain(scope: *Scope) Operation
```

keep a scope from being destroyed until release

for a caller that found the scope through something only a lock pins, and
calls into it after dropping that lock. while held, dnit answers busy and
dnit_wait waits

| Parameter | |
| :--- | :--- |
| `scope` | live scope to hold |
| **returns** | ok once held, invalid for nil, destroyed once the scope is gone |

### release

```mach
pub fun release(scope: *Scope)
```

end one retain. the scope may be destroyed by its owner as soon as this runs

| Parameter | |
| :--- | :--- |
| `scope` | scope a retain answered ok for, once for each |

### make_child

```mach
pub fun make_child(scope: *Scope, parent: *Scope, deadline: opt[std.chrono.time.Instant]) Operation
```

child deadlines inherit the earliest absolute monotonic ancestor deadline

a deadline is an absolute monotonic Instant, for example
`time.instant_add(time.instant().ok, timeout)`
a child made under a parent that already left active starts in the same state

| Parameter | |
| :--- | :--- |
| `scope` | storage to make into a child scope |
| `parent` | live scope to attach the child under |
| `deadline` | absolute monotonic deadline of the child, or none |
| **returns** | ok, invalid for nil operands, scope equal to parent or a malformed deadline, destroyed when the parent has been destroyed |

### registration_make

```mach
pub fun registration_make(registration: *Registration) Operation
```

initialization is valid before first attachment or after terminal completion

| Parameter | |
| :--- | :--- |
| `registration` | storage to reset to the unused state |
| **returns** | ok, or invalid for nil |

### attach

```mach
pub fun attach(scope: *Scope, registration: *Registration, callback: CancelFun, context: ptr) Reason
```

successful registration is the ownership linearization point

| Parameter | |
| :--- | :--- |
| `scope` | scope to attach to |
| `registration` | unused or completed registration to attach |
| `callback` | hook run once if the scope is cancelled or times out |
| `context` | caller pointer passed to callback |
| **returns** | active once attached, the scope's reason when it already left active, destroyed for a destroyed scope, invalid for nil operands, a nil callback or a registration in use |

### attach_with_completion

```mach
pub fun attach_with_completion(scope: *Scope, registration: *Registration, callback: CancelFun, completion: CancelFun, context: ptr) Reason
```

completion publishes external work and must call finish under its lifetime lock

| Parameter | |
| :--- | :--- |
| `scope` | scope to attach to |
| `registration` | unused or completed registration to attach |
| `callback` | hook run once if the scope is cancelled or times out |
| `completion` | hook run right after callback, it must end with finish |
| `context` | caller pointer passed to both hooks |
| **returns** | as attach, and invalid for a nil completion |

### finish

```mach
pub fun finish(registration: *Registration) Transition
```

this must be the completion hook's final registration operation

| Parameter | |
| :--- | :--- |
| `registration` | registration whose completion hook is running |
| **returns** | true when this call completed a cancelled registration, false when the registration was not awaiting completion, invalid for nil |

### unregister

```mach
pub fun unregister(registration: *Registration) Transition
```

completion wins only while the registration remains owned by its scope

this never waits. on false a cancel may still run the callback and read the
registration and its context, so neither may be reclaimed until
registration_wait returns ok or, where there is one, the completion hook has
called finish

| Parameter | |
| :--- | :--- |
| `registration` | registration to detach from its scope |
| **returns** | true when this call detached the registration, false when cancellation already claimed it or it was not attached, invalid for nil |

### registration_wait

```mach
pub fun registration_wait(registration: *Registration) Operation
```

block until no cancel holds a registration

after an unregister that answered false, this returns once the claiming cancel
has run every hook and will not touch the registration or its context again.
one thread waits on a registration at a time. a hook of the same registration,
or a caller holding a lock such a hook takes, must not call it, since the hook
could then never return

| Parameter | |
| :--- | :--- |
| `registration` | registration to wait for |
| **returns** | ok once the storage may be reclaimed or attached again, busy while a scope still lists it (unregister it first), invalid for nil |

### cancel

```mach
pub fun cancel(scope: *Scope) Transition
```

cancel a scope and its whole subtree, running each claimed callback

| Parameter | |
| :--- | :--- |
| `scope` | scope to cancel |
| **returns** | true when this call cancelled the scope, false when it was already cancelled or timed out |

### timeout

```mach
pub fun timeout(scope: *Scope) Transition
```

time a scope and its whole subtree out, running each claimed callback

| Parameter | |
| :--- | :--- |
| `scope` | scope to time out |
| **returns** | true when this call timed the scope out, false when it was already cancelled or timed out |

### expire

```mach
pub fun expire(scope: *Scope, now: std.chrono.time.Instant) Transition
```

callers without a runtime may drive absolute deadlines explicitly

| Parameter | |
| :--- | :--- |
| `scope` | scope whose effective deadline is checked |
| `now` | current absolute monotonic instant |
| **returns** | true when now reached the effective deadline and this call timed its owner out, false when there is no deadline, it has not passed, or the owner had already left active |

### get_deadline

```mach
pub fun get_deadline(scope: *Scope) DeadlineQuery
```

returns the effective deadline and the ancestor that owns it

| Parameter | |
| :--- | :--- |
| `scope` | scope to query |
| **returns** | some{deadline} when the scope or an ancestor declared one, none when the scope has no deadline, destroyed once the scope is gone |

### reason

```mach
pub fun reason(scope: *Scope) Reason
```

read why a scope is no longer active, or that it still is

| Parameter | |
| :--- | :--- |
| `scope` | scope to read |
| **returns** | the scope's reason, destroyed for nil or a destroyed scope |

### wait

```mach
pub fun wait(scope: *Scope) Reason
```

block until a scope leaves active

| Parameter | |
| :--- | :--- |
| `scope` | scope to wait on |
| **returns** | the reason it left active, destroyed for nil or a destroyed scope |

### waiter_count

```mach
pub fun waiter_count(scope: *Scope) i64
```

count the threads blocked in wait on a scope

| Parameter | |
| :--- | :--- |
| `scope` | scope to read |
| **returns** | waiter count, 0 for nil or a destroyed scope |

### dnit

```mach
pub fun dnit(scope: *Scope) Operation
```

destroy a scope, refusing while anything still uses it

this never waits. a call that only just returned on another thread can still
count for a moment, a cancel of this scope above all, so an owner that has
ended every use but may race a cancel calls dnit_wait

| Parameter | |
| :--- | :--- |
| `scope` | scope to destroy |
| **returns** | ok once the scope is destroyed, invalid for a nil or never-made scope, destroyed when it already was, busy while children, registrations, waiters, its own running callbacks or in-flight callers remain, with the scope unchanged and still linked in its parent |

### dnit_wait

```mach
pub fun dnit_wait(scope: *Scope) Operation
```

destroy a scope once the calls and callbacks that still use it have returned

the owner destroys the scope's children and unregisters its registrations
first, and no thread starts another call on it. this then waits for every
callback a cancel claimed from the scope and every call in flight on it. a
blocked `wait` is such a call, so a scope that is still active and waited on is
cancelled first. a callback of the scope, or a caller holding a lock such a
callback takes, must not call it, since the callback could then never return

| Parameter | |
| :--- | :--- |
| `scope` | scope to destroy |
| **returns** | ok once the scope is destroyed, invalid for a nil or never-made scope, destroyed when it already was, busy while children or registrations remain, with the scope unchanged and still linked in its parent |

