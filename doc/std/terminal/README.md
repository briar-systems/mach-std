[std](../README.md) / **terminal**

# std.terminal

terminal control: raw mode, single-key polling, and the byte stream a
full-screen program draws with

raw mode turns off line buffering and local echo so keystrokes arrive one
byte at a time without waiting for enter; poll_key / poll_key_decoded then
read at most one key per call without blocking, suiting a per-frame loop.
plain press-enter line input is not a terminal concern and lives in
std.input (it needs no tty and works over pipes and redirects).

a full-screen program takes the same contract on every os: bytes in, bytes
out, size by query. enable_raw_full makes every key arrive as its bytes,
enable_vt_output lets escape sequences through, wait_input waits for input
with a timeout (so a lone ESC can be told from the start of a sequence),
read_input reads what is waiting as utf-8 with VT escape sequences,
write_output writes utf-8 and escape sequences, and size asks for the cell
grid. decoding the keys and drawing the screen are the program's own. on
windows the console's utf-16 is converted both ways, so the bytes are the
ones a unix terminal would carry.

lifecycle: enable_raw (or enable_raw_full) once, poll each frame, disable_raw
on exit, and likewise enable_vt_output with disable_vt_output. always pair
them -- e.g. `fin { terminal.disable_raw(); }` -- so the terminal is
restored even on an early return. raw-mode state is a single process-global
toggle: not thread-safe, not reentrant. all i/o targets the stdin fd.

outcomes: the mode and queue controls return err[TermError] and a poll
returns res[opt[Key], TermError], where an empty queue is absence and a
native read failure is the error. a size query returns Measured, a wait
Ready and a read or write Transfer. TermError nests the native io failure
with its operation.

the Key type, its kinds, and the special-key constants come from
std.terminal.key and the outcome tags from std.terminal.error; both are
re-exported here.

The directory's root module is [`std.terminal`](../terminal.md).

| Module | |
| :--- | :--- |
| [`darwin`](darwin.md) | darwin terminal keyboard input through public libsystem termios functions |
| [`error`](error.md) | terminal outcomes shared by std.terminal and its per-os backends |
| [`key`](key.md) | decoded keyboard key shared by std.terminal and its per-os backends |
| [`linux`](linux.md) | linux terminal keyboard input backend (see ../terminal.mach) |
| [`size`](size.md) | the terminal's size in character cells, shared by std.terminal and its backends |
| [`wide`](wide.md) | utf-16 code units to utf-8 bytes and back, for the windows console backend |
| [`windows`](windows.md) | windows terminal keyboard input backend (see ../terminal.mach) |

