[std](../../README.md) / [process](../README.md) / **pty**

# std.process.pty

portable pseudo-terminal (PTY) process spawning and control

spawns a child process attached to a new pseudo-terminal: a session leader
with a controlling terminal (/dev/ptmx + TIOCSCTTY on linux, posix_openpt +
TIOCSCTTY on darwin, ConPTY CreatePseudoConsole on windows). also supports
lending a bare PTY pair (lend + release) so an external program such as a
debugger can open the slave device path while output streams through Output.

spawn, spawn_native, spawn_shell, and lend return a Session containing two
independent handles: Pty (control, input, resize, interrupt, signal, wait,
close) and Output (read, try_read, wait_read, waitable, reader, close_output).
one thread can block in Output.read / wait_read while another drives Pty.write,
resize, interrupt, wait, or close without races or handle-closing hazards.

lifecycle: drive I/O and control calls, call wait or try_wait for ExitStatus
(which observes exit without reaping the leader so process-group signals remain
safe), and always close both handles (`close(?s.pty)` kills the child group or
job and reaps the leader; `close_ended(?s.pty)` reaps a leader that has ended and
spares the rest of its group; `close_output(?s.output)` drops the output side).

The directory's root module is [`std.process.pty`](../pty.md).

| Module | |
| :--- | :--- |
| [`darwin`](darwin.md) | darwin pseudo-terminal backend (posix_openpt + grantpt + unlockpt + ptsname_r + waitid WNOWAIT) |
| [`linux`](linux.md) | linux pseudo-terminal backend (/dev/ptmx + TIOCGPTPEER / TIOCGPTN + waitid WNOWAIT) |
| [`posix`](posix.md) | shared POSIX pseudo-terminal logic for linux and darwin |
| [`types`](types.md) | shared types and outcomes for std.process.pty |
| [`windows`](windows.md) | windows ConPTY pseudo-terminal backend |

