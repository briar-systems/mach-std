[std](../README.md) / [chrono](README.md) / **monotonic**

# std.chrono.monotonic

the monotonic clock as a program that schedules reads it, which a test can stop

a program that reads every deadline here and passes every wait through
`wait_ms` can be tested without waiting. a test calls `freeze` before anything
reads the clock, and time then passes only by `advance` and while `skip_waits`
lets it. the three exist for tests alone, those of dependent projects included.

only what reads this clock is frozen. std's own timers and timed waits read
`std.chrono.time.instant`, and so does any library that does, and they keep the
system's time. a frozen clock therefore starts a day ahead of the system's: a
deadline made on it lies a day away for them, so none comes due by itself
within a test.

Source: [`src/chrono/monotonic.mach`](../../../src/chrono/monotonic.mach)

Uses types from [`std.chrono.time`](time.md).

| Functions | |
| :--- | :--- |
| [`instant`](#instant) | return the current monotonic instant, or the frozen one |
| [`wait_ms`](#wait_ms) | the bound to give a wait that the program means to take |

---

## Functions

### instant

```mach
pub fun instant() std.chrono.time.InstantClock
```

return the current monotonic instant, or the frozen one

| Parameter | |
| :--- | :--- |
| **returns** | the current Instant, or the native refusal |

### wait_ms

```mach
pub fun wait_ms(timeout_ms: i32) i32
```

the bound to give a wait that the program means to take

the same bound, unless a test skips waits. the wait then passes on the frozen
clock at once and the real one must not block. an unbounded wait passes no time.

| Parameter | |
| :--- | :--- |
| `timeout_ms` | relative bound, 0 for no wait, negative for unbounded |
| **returns** | the bound to wait with |

