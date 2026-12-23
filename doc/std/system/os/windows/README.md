[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / **windows**

# std.system.os.windows

windows OS interface

forwards the complete surface from std.system.os.windows.shared, which serves
every architecture. consumers who need windows-specific functionality import
this module directly rather than going through std.system.os.

The directory's root module is [`std.system.os.windows`](../windows.md).

| Module | |
| :--- | :--- |
| [`child`](child.md) | the table of spawned children: waiting for, watching, terminating and reaping them |
| [`clock`](clock.md) | the realtime and monotonic clocks, sleeping and the FILETIME conversion |
| [`completion`](completion.md) | the native completion queue, an I/O completion port and the packets read from it |
| [`descriptor`](descriptor.md) | std's descriptors over native handles |
| [`directory`](directory.md) | enumeration of a directory's entries through NtQueryDirectoryFile |
| [`entropy`](entropy.md) | cryptographic random bytes from the system, which lives in bcrypt.dll |
| [`entry`](entry.md) | creating, removing and renaming directory entries, and the publication guarantees a volume gives for them |
| [`environment`](environment.md) | the process environment |
| [`errors`](errors.md) | the negated errno codes the windows backend answers with, and the one mapping to them from a Win32, Winsock or NTSTATUS error |
| [`file`](file.md) | transfers on an open descriptor, its file pointer, its advisory lock and flushing it to disk |
| [`identity`](identity.md) | the identity of the object a handle or a path names, and retaining it |
| [`link`](link.md) | reparse points: symlinks, junctions and the identity of a local socket's file |
| [`location`](location.md) | the directories and files the system designates: the working and temporary directories, the known folders and the running executable |
| [`memory`](memory.md) | pages: allocation, reservation, protection, locking and file mappings |
| [`metadata`](metadata.md) | reading an object's stat record, checking access to it and setting its mode |
| [`open`](open.md) | opening a path as a descriptor, resolved against a directory as openat does |
| [`overlapped`](overlapped.md) | the overlapped socket operations, whose results arrive on a completion queue |
| [`path`](path.md) | the wide paths the W APIs take: converted once from UTF-8, checked a component at a time and read for their shape |
| [`permissions`](permissions.md) | the owner-only DACL a file mode is enforced with, access control living in advapi32.dll |
| [`process`](process.md) | this process: ending it, its id and limits, console control events and signals |
| [`processor`](processor.md) | the processors: their count, their instruction-set extensions and which of them a thread may run on |
| [`shared`](shared.md) | every windows OS primitive, for every architecture |
| [`socket`](socket.md) | Winsock sockets: creation, connection, transfer, options and addresses |
| [`spawn`](spawn.md) | creating child processes, with their streams, job objects and command lines |
| [`tests`](tests.md) | tests of the windows backend that reach across its modules |
| [`thread`](thread.md) | threads: the TLS block, exit routines, stack bounds, creation, priority and wait-on-address |
| [`utf16`](utf16.md) | conversion between std's UTF-8 and the UTF-16 windows takes, for file names and for process strings |
| [`watch`](watch.md) | notices of changes to a directory's names or to a file, read without polling |
| [`win32`](win32.md) | the Win32 ABI more than one module of the windows backend uses |

