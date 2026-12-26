[std](../../README.md) / [process](../README.md) / **pty**

# std.process.pty

portable pseudo-terminal (PTY) process spawning and control

spawns a child process attached to a new pseudo-terminal: a session leader
with a controlling terminal (/dev/ptmx + TIOCSCTTY on linux, posix_openpt +
TIOCSCTTY on darwin, ConPTY CreatePseudoConsole on windows). also supports
lending a bare PTY pair (lend + release) so an external program such as a
debugger can open the slave device path while output streams through the
master.

I/O on the master side is non-blocking: read returns ok{0} at end-of-file
once the slave closes and all buffered output drains, or Error.io with
WOULD_BLOCK when nothing is queued yet. wait_read waits with a timeout until
bytes or EOF are ready, and waitable exposes the underlying os.Waitable for
multiplexing alongside other handles.

lifecycle: spawn (or lend), drive I/O and control calls, wait or try_wait for
the child's ExitStatus, and always close(?p) (e.g. `fin { pty.close(?p); }`)
to release all handles and reap any unfinished child.

The directory's root module is [`std.process.pty`](../pty.md).

| Module | |
| :--- | :--- |
| [`darwin`](darwin.md) | darwin pseudo-terminal backend (posix_openpt + grantpt + unlockpt + ptsname_r) |
| [`linux`](linux.md) | linux pseudo-terminal backend (/dev/ptmx + TIOCGPTPEER / TIOCGPTN) |
| [`posix`](posix.md) | shared POSIX pseudo-terminal logic for linux and darwin |
| [`types`](types.md) | shared types and outcomes for std.process.pty |
| [`windows`](windows.md) | windows ConPTY pseudo-terminal backend |

