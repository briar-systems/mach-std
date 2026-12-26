[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **spawn**

# std.system.os.windows.spawn

creating child processes, with their streams, job objects and command lines

Source: [`src/system/os/windows/spawn.mach`](../../../../../src/system/os/windows/spawn.mach)

| Functions | |
| :--- | :--- |
| [`spawn`](#spawn) | create a child process running the given program |
| [`spawn_grouped`](#spawn_grouped) | create a child process running the given program, placed in its own new job object (see spawn_redirected_in_grouped) |
| [`spawn_in`](#spawn_in) | create a child process running the given program from `cwd` |
| [`spawn_redirected`](#spawn_redirected) | spawn a child with its standard streams bound to caller-supplied descriptors (-1 inherits the parent's stream) |
| [`spawn_redirected_grouped`](#spawn_redirected_grouped) | spawn a child with its standard streams bound to caller-supplied descriptors, placed in its own new job object (see spawn_redirected_in_grouped) |
| [`spawn_redirected_in`](#spawn_redirected_in) | spawn a child with redirected streams and an explicit working directory |
| [`spawn_redirected_in_grouped`](#spawn_redirected_in_grouped) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object (process group) |
| [`spawn_native`](#spawn_native) | spawn as spawn does, from an executable and arguments in UTF-16 |
| [`spawn_in_native`](#spawn_in_native) | spawn as spawn_in does, from an executable, arguments and directory in UTF-16 |
| [`spawn_redirected_native`](#spawn_redirected_native) | spawn as spawn_redirected does, from an executable and arguments in UTF-16 |
| [`spawn_redirected_in_native`](#spawn_redirected_in_native) | spawn as spawn_redirected_in does, from nul-terminated UTF-16 given as is |
| [`spawn_redirected_in_grouped_native`](#spawn_redirected_in_grouped_native) | spawn as spawn_redirected_in_grouped does, from nul-terminated UTF-16 given as is |
| [`spawn_redirected_in_detached`](#spawn_redirected_in_detached) | spawn a child with redirected streams and an explicit working directory, placed in its own new job object with no console |
| [`spawn_redirected_in_detached_native`](#spawn_redirected_in_detached_native) | spawn as spawn_redirected_in_detached does, from nul-terminated UTF-16 given as is |
| [`spawn_pty_in`](#spawn_pty_in) | spawn a child from UTF-8 strings attached to a ConPTY pseudo console |
| [`spawn_pty_in_native`](#spawn_pty_in_native) | spawn a child from native UTF-16 strings attached to a ConPTY pseudo console |
| [`spawn_pty_command_line`](#spawn_pty_command_line) | spawn a program from a verbatim command line attached to a ConPTY pseudo console |
| [`spawn_command_line`](#spawn_command_line) | spawn a program from a verbatim native command line, inheriting the streams |
| [`spawn_command_line_with`](#spawn_command_line_with) | spawn a program from a verbatim native command line, with redirected streams and a placement |
| [`terminal_reclaim`](#terminal_reclaim) | every group shares the console on windows, so there is nothing to take back |

---

## Functions

### spawn

```mach
pub fun spawn(pathname: *u8, argv: **u8, envp: Environment) i64
```

create a child process running the given program

collapses onto spawn_redirected with all three streams inherited.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| **returns** | child PID on success, or negative errno |

### spawn_grouped

```mach
pub fun spawn_grouped(pathname: *u8, argv: **u8, envp: Environment) i64
```

create a child process running the given program, placed in its own new
job object (see spawn_redirected_in_grouped)

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| **returns** | child PID on success, or negative errno |

### spawn_in

```mach
pub fun spawn_in(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8) i64
```

create a child process running the given program from `cwd`

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_redirected

```mach
pub fun spawn_redirected(pathname: *u8, argv: **u8, envp: Environment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with its standard streams bound to
caller-supplied descriptors (-1 inherits the parent's stream).

with no redirection the child inherits the parent's streams natively.
otherwise inheritance is scoped to exactly the child's std handles via
PROC_THREAD_ATTRIBUTE_HANDLE_LIST (see create_redirected). the child is
tracked for wait/wait_pid until it is reaped. envp maps to
the CreateProcess environment block, and inherit to its NULL block, the
parent's own. a nil given environment is refused with EINVAL. an argv
whose joined command line exceeds the 32 KiB windows limit fails with E2BIG.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_redirected_grouped

```mach
pub fun spawn_redirected_grouped(pathname: *u8, argv: **u8, envp: Environment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with its standard streams bound to caller-supplied
descriptors, placed in its own new job object (see
spawn_redirected_in_grouped)

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_redirected_in

```mach
pub fun spawn_redirected_in(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with redirected streams and an explicit working directory

`cwd` is the directory the child starts in, or nil to inherit the parent's.
passing it here rather than prefixing a `cd` onto a shell command keeps the
path out of the command line, where it would have to survive a quoting
convention the target program may not share (mach#2587).

the executable, each argument, the directory and each environment entry
are converted to UTF-16 once, refusing malformed UTF-8 with EINVAL, and
spawned by spawn_redirected_in_native

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_redirected_in_grouped

```mach
pub fun spawn_redirected_in_grouped(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with redirected streams and an explicit working directory,
placed in its own new job object (process group)

identical to spawn_redirected_in except the child is created CREATE_SUSPENDED
so it (and anything it might otherwise race to spawn before the group
exists) cannot run before AssignProcessToJobObject completes. see
register_child_grouped for the assign-then-resume sequence and its own
failure cleanup. the job carries JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_native

```mach
pub fun spawn_native(pathname: *u16, argv: **u16, envp: NativeEnvironment) i64
```

spawn as spawn does, from an executable and arguments in UTF-16

| Parameter | |
| :--- | :--- |
| `pathname` | the executable |
| `argv` | the arguments, ending in nil |
| `envp` | the environment |
| **returns** | the child's process id, or a negative native code |

### spawn_in_native

```mach
pub fun spawn_in_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16) i64
```

spawn as spawn_in does, from an executable, arguments and directory in UTF-16

| Parameter | |
| :--- | :--- |
| `pathname` | the executable |
| `argv` | the arguments, ending in nil |
| `envp` | the environment |
| `cwd` | the child's directory |
| **returns** | the child's process id, or a negative native code |

### spawn_redirected_native

```mach
pub fun spawn_redirected_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn as spawn_redirected does, from an executable and arguments in UTF-16

| Parameter | |
| :--- | :--- |
| `pathname` | the executable |
| `argv` | the arguments, ending in nil |
| `envp` | the environment |
| `stdin_fd` | the child's standard input |
| `stdout_fd` | the child's standard output |
| `stderr_fd` | the child's standard error |
| **returns** | the child's process id, or a negative native code |

### spawn_redirected_in_native

```mach
pub fun spawn_redirected_in_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn as spawn_redirected_in does, from nul-terminated UTF-16 given as is

the executable, the directory and each environment entry reach
CreateProcessW unchanged, and each argument enters the command line unit for
unit under the CRT quoting, so an unpaired surrogate launches, starts in or
reaches the child as it was given

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_redirected_in_grouped_native

```mach
pub fun spawn_redirected_in_grouped_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn as spawn_redirected_in_grouped does, from nul-terminated UTF-16 given as is

| Parameter | |
| :--- | :--- |
| `pathname` | the executable |
| `argv` | the arguments, ending in nil |
| `envp` | the environment |
| `cwd` | the child's directory |
| `stdin_fd` | the child's standard input |
| `stdout_fd` | the child's standard output |
| `stderr_fd` | the child's standard error |
| **returns** | the child's process id, or a negative native code |

### spawn_redirected_in_detached

```mach
pub fun spawn_redirected_in_detached(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn a child with redirected streams and an explicit working directory,
placed in its own new job object with no console

identical to spawn_redirected_in_grouped except the child is created with
DETACHED_PROCESS, so it has no console and an open of CONIN$ or CONOUT$ in it
fails. handles redirected to pipes, files or the null device work as
before. a stream left to inherit (-1) that is a console handle does not:
the child has no console for it to name, so redirect all three streams of a
detached child. a console program the child starts in turn has no console
to inherit and gets a new one of its own, in a window, unless the child
starts it with CREATE_NO_WINDOW or DETACHED_PROCESS.

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| **returns** | child PID on success, or negative errno |

### spawn_redirected_in_detached_native

```mach
pub fun spawn_redirected_in_detached_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32) i64
```

spawn as spawn_redirected_in_detached does, from nul-terminated UTF-16 given as is

| Parameter | |
| :--- | :--- |
| `pathname` | the executable |
| `argv` | the arguments, ending in nil |
| `envp` | the environment |
| `cwd` | the child's directory |
| `stdin_fd` | the child's standard input |
| `stdout_fd` | the child's standard output |
| `stderr_fd` | the child's standard error |
| **returns** | the child's process id, or a negative native code |

### spawn_pty_in

```mach
pub fun spawn_pty_in(pathname: *u8, argv: **u8, envp: Environment, cwd: *u8, pty_console: isize, out_proc_dup: *isize) i64
```

spawn a child from UTF-8 strings attached to a ConPTY pseudo console

| Parameter | |
| :--- | :--- |
| `pathname` | path to executable |
| `argv` | null-terminated argument array |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `pty_console` | the HPCON handle from CreatePseudoConsole |
| `out_proc_dup` | receives a duplicated child process handle |
| **returns** | child PID on success, or negative errno |

### spawn_pty_in_native

```mach
pub fun spawn_pty_in_native(pathname: *u16, argv: **u16, envp: NativeEnvironment, cwd: *u16, pty_console: isize, out_proc_dup: *isize) i64
```

spawn a child from native UTF-16 strings attached to a ConPTY pseudo console

| Parameter | |
| :--- | :--- |
| `pathname` | nul-terminated path to executable |
| `argv` | null-terminated array of nul-terminated arguments |
| `envp` | the child's environment, given native entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `pty_console` | the HPCON handle from CreatePseudoConsole |
| `out_proc_dup` | receives a duplicated child process handle |
| **returns** | child PID on success, or negative errno |

### spawn_pty_command_line

```mach
pub fun spawn_pty_command_line(application: *u8, command_line: *u8, envp: Environment, cwd: *u8, pty_console: isize, out_proc_dup: *isize) i64
```

spawn a program from a verbatim command line attached to a ConPTY pseudo console

| Parameter | |
| :--- | :--- |
| `application` | path to the executable |
| `command_line` | the complete native command line, program name included |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `pty_console` | the HPCON handle from CreatePseudoConsole |
| `out_proc_dup` | receives a duplicated child process handle |
| **returns** | child PID on success, or negative errno |

### spawn_command_line

```mach
pub fun spawn_command_line(application: *u8, command_line: *u8, envp: Environment, cwd: *u8) i64
```

spawn a program from a verbatim native command line, inheriting the streams

the argv spawns encode their arguments with the CRT convention. a program
that parses its command line another way, such as cmd.exe, needs the line
exactly as it will read it, and this is the only spawn that passes one
through untouched (see spawn_command_line_with)

| Parameter | |
| :--- | :--- |
| `application` | path to the executable |
| `command_line` | the complete native command line, program name included |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| **returns** | child PID on success, or a negative native code |

### spawn_command_line_with

```mach
pub fun spawn_command_line_with(application: *u8, command_line: *u8, envp: Environment, cwd: *u8, stdin_fd: i32, stdout_fd: i32, stderr_fd: i32, placement: SpawnPlacement) i64
```

spawn a program from a verbatim native command line, with redirected streams
and a placement

application is the resolved executable, so no PATH or current-directory
search happens. each string and environment entry is converted to UTF-16 once,
as the argv spawns convert theirs, and the rest is their shared tail, so the
streams and the placement behave as in spawn_redirected_in and its siblings.
std.process.exec starts the shell with it, and never an ordinary argv spawn

| Parameter | |
| :--- | :--- |
| `application` | path to the executable |
| `command_line` | the complete native command line, program name included |
| `envp` | the child's environment, given entries or inherited |
| `cwd` | working directory for the child, or nil to inherit |
| `stdin_fd` | descriptor to install as the child's stdin, or -1 to inherit |
| `stdout_fd` | descriptor to install as the child's stdout, or -1 to inherit |
| `stderr_fd` | descriptor to install as the child's stderr, or -1 to inherit |
| `placement` | whether the child leads its own job object, and has a console |
| **returns** | child PID on success, or a negative native code |

### terminal_reclaim

```mach
pub fun terminal_reclaim(group: i64) i64
```

every group shares the console on windows, so there is nothing to take back

| Parameter | |
| :--- | :--- |
| `group` | unused |
| **returns** | always 0 |

