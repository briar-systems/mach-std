[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **win32**

# std.system.os.windows.win32

the Win32 ABI more than one module of the windows backend uses

constants, structures, imports and the run-time ntdll lookup. a family of
constants is kept whole here when any of it is shared. windows has no stable
syscall interface, so every import carries an explicit `#[library]` attribute
naming its providing DLL: without one it binds to the first dependency and
fails at load or at call time

Source: [`src/system/os/windows/win32.mach`](../../../../../src/system/os/windows/win32.mach)

| Type | | |
| :--- | :--- | :--- |
| [`JOBOBJECT_BASIC_LIMIT_INFORMATION`](#jobobject_basic_limit_information) | `rec` | JOBOBJECT_BASIC_LIMIT_INFORMATION: explicit padding pins the win64 layout (64 bytes) the same way spawn's STARTUPINFOW does |
| [`IO_COUNTERS`](#io_counters) | `rec` | IO_COUNTERS: unused (reserved) by every field we set, carried only because JOBOBJECT_EXTENDED_LIMIT_INFORMATION embeds it and its size affects the offset of the fields after it |
| [`JOBOBJECT_EXTENDED_LIMIT_INFORMATION`](#jobobject_extended_limit_information) | `rec` |  |
| [`NtVolumeInformationFun`](#ntvolumeinformationfun) | `def` | NtQueryVolumeInformationFile |
| [`NtSetInformationFileFun`](#ntsetinformationfilefun) | `def` | NtSetInformationFile |
| [`NtCreateWaitPacketFun`](#ntcreatewaitpacketfun) | `def` | NtCreateWaitCompletionPacket |
| [`NtAssociateWaitPacketFun`](#ntassociatewaitpacketfun) | `def` | NtAssociateWaitCompletionPacket |
| [`NtCancelWaitPacketFun`](#ntcancelwaitpacketfun) | `def` | NtCancelWaitCompletionPacket |
| [`FILETIME`](#filetime) | `rec` | a time in 100 ns ticks since 1601, in two halves |
| [`BY_HANDLE_FILE_INFORMATION`](#by_handle_file_information) | `rec` | what GetFileInformationByHandle reports of an open object |
| [`OVERLAPPED`](#overlapped) | `rec` | the OVERLAPPED block LockFileEx and UnlockFileEx require |
| [`UNICODE_STRING`](#unicode_string) | `rec` | a counted UTF-16 string as the NT calls take it |
| [`IO_STATUS_BLOCK`](#io_status_block) | `rec` | the outcome an NT I/O call writes |
| [`FILE_FS_DEVICE_INFORMATION`](#file_fs_device_information) | `rec` | the device a volume is on, as NtQueryVolumeInformationFile reports it |

| Functions | |
| :--- | :--- |
| [`SetInformationJobObject`](#setinformationjobobject) | set what a job holds of one information class |
| [`QueryInformationJobObject`](#queryinformationjobobject) | read what a job holds of one information class, the calling process's own job for 0 |
| [`GetLastError`](#getlasterror) | the calling thread's last Win32 error |
| [`SetLastError`](#setlasterror) | set the calling thread's last Win32 error |
| [`GetStdHandle`](#getstdhandle) | one of the standard stream handles |
| [`CloseHandle`](#closehandle) | close a kernel object handle |
| [`CancelIoEx`](#cancelioex) | cancel the pending I/O of a handle |
| [`GetModuleHandleA`](#getmodulehandlea) | the handle of a loaded module by name |
| [`GetProcAddress`](#getprocaddress) | the address of a procedure a module exports |
| [`GetProcessHeap`](#getprocessheap) | the process's default heap |
| [`HeapAlloc`](#heapalloc) | take a block from a heap |
| [`HeapFree`](#heapfree) | return a block to its heap |
| [`CreateFileW`](#createfilew) | open or create a file, directory or device by path |
| [`GetVolumeInformationByHandleW`](#getvolumeinformationbyhandlew) | the name, serial and flags of the volume holding an open object |
| [`GetFileInformationByHandle`](#getfileinformationbyhandle) | the attributes, times, size and index of an open object |
| [`GetFileInformationByHandleEx`](#getfileinformationbyhandleex) | one class of information about an open object |
| [`DeleteFileW`](#deletefilew) | delete a file by path |
| [`CreateDirectoryW`](#createdirectoryw) | create a directory by path |
| [`RemoveDirectoryW`](#removedirectoryw) | remove an empty directory by path |
| [`GetCurrentProcess`](#getcurrentprocess) | the pseudo handle of the calling process |
| [`DuplicateHandle`](#duplicatehandle) | duplicate a kernel object handle |
| [`GetCurrentThread`](#getcurrentthread) | the pseudo handle of the calling thread |
| [`LocalFree`](#localfree) | release memory the system allocated on the local heap |
| [`WaitOnAddress`](#waitonaddress) | WaitOnAddress / WakeByAddressSingle live in the synch apiset DLL, not kernel32 real windows' kernel32 does not export them (only wine's does), so without the `#[library]` attribute the import binds to kernel32 and the native loader rejects the exe with STATUS_ENTRYPOINT_NOT_FOUND |
| [`WakeByAddressSingle`](#wakebyaddresssingle) | wake one thread waiting on an address |
| [`WSAGetLastError`](#wsagetlasterror) | the calling thread's last Winsock error |
| [`ws2_ioctlsocket`](#ws2_ioctlsocket) | control the mode of a socket |
| [`TerminateProcess`](#terminateprocess) | end a process with an exit code |
| [`GetExitCodeProcess`](#getexitcodeprocess) | read the termination status of a process |
| [`WaitForSingleObject`](#waitforsingleobject) | wait until a handle is signalled or a timeout passes |
| [`GetHandleInformation`](#gethandleinformation) | read the inherit and protect flags of a handle |
| [`SetHandleInformation`](#sethandleinformation) | set the inherit and protect flags of a handle |
| [`GetEnvironmentVariableW`](#getenvironmentvariablew) | read one environment variable |
| [`CompareStringOrdinal`](#comparestringordinal) | compare two UTF-16 strings by unit, ignoring case where asked |
| [`ntdll_procedure`](#ntdll_procedure) | a procedure ntdll exports, looked up at run time |
| [`SetEnvironmentVariableW`](#setenvironmentvariablew) | set or remove one environment variable |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `GENERIC_READ` | `u32` | `0x80000000` | Win32 generic access rights |
| `GENERIC_WRITE` | `u32` | `0x40000000` |  |
| `GENERIC_EXECUTE` | `u32` | `0x20000000` |  |
| `GENERIC_ALL` | `u32` | `0x10000000` |  |
| `FILE_SHARE_READ` | `u32` | `1` | file share modes |
| `FILE_SHARE_WRITE` | `u32` | `2` |  |
| `FILE_SHARE_DELETE` | `u32` | `4` |  |
| `CREATE_NEW` | `u32` | `1` | creation disposition |
| `CREATE_ALWAYS` | `u32` | `2` |  |
| `OPEN_EXISTING` | `u32` | `3` |  |
| `OPEN_ALWAYS` | `u32` | `4` |  |
| `TRUNCATE_EXISTING` | `u32` | `5` |  |
| `FILE_ATTRIBUTE_NORMAL` | `u32` | `0x80` | file attributes |
| `FILE_ATTRIBUTE_DIRECTORY` | `u32` | `0x10` |  |
| `FILE_ATTRIBUTE_READONLY` | `u32` | `0x01` |  |
| `FILE_ATTRIBUTE_REPARSE_POINT` | `u32` | `0x400` |  |
| `FILE_FLAG_BACKUP_SEMANTICS` | `u32` | `0x02000000` |  |
| `FILE_FLAG_OPEN_REPARSE_POINT` | `u32` | `0x00200000` |  |
| `DELETE_ACCESS` | `u32` | `0x00010000` | access rights and open options more than one module asks for |
| `SYNCHRONIZE_ACCESS` | `u32` | `0x00100000` |  |
| `PROCESS_QUERY_LIMITED_INFORMATION` | `u32` | `0x00001000` |  |
| `FILE_READ_ATTRIBUTES` | `u32` | `0x00000080` |  |
| `FILE_SYNCHRONOUS_IO_NONALERT` | `u32` | `0x00000020` |  |
| `FILE_OPEN_FOR_BACKUP_INTENT` | `u32` | `0x00004000` |  |
| `FILE_OPEN_REPARSE_POINT` | `u32` | `0x00200000` |  |
| `FILE_FS_DEVICE_INFORMATION_CLASS` | `u32` | `4` |  |
| `FILE_REMOTE_DEVICE` | `u32` | `0x10` |  |
| `INVALID_HANDLE_VALUE` | `isize` | `-1` | invalid handle |
| `STD_INPUT_HANDLE` | `u32` | `(-10)::i32::u32` | standard handle IDs |
| `STD_OUTPUT_HANDLE` | `u32` | `(-11)::i32::u32` |  |
| `STD_ERROR_HANDLE` | `u32` | `(-12)::i32::u32` |  |
| `ERROR_SUCCESS` | `u32` | `0` | Win32 error codes |
| `ERROR_ACCESS_DENIED` | `u32` | `5` |  |
| `ERROR_INVALID_HANDLE` | `u32` | `6` |  |
| `ERROR_SHARING_VIOLATION` | `u32` | `32` |  |
| `ERROR_NO_UNICODE_TRANSLATION` | `u32` | `1113` |  |
| `ERROR_LOCK_VIOLATION` | `u32` | `33` |  |
| `ERROR_ENVVAR_NOT_FOUND` | `u32` | `203` |  |
| `ERROR_IO_PENDING` | `u32` | `997` |  |
| `ERROR_NOT_FOUND` | `u32` | `1168` |  |
| `ERROR_WORKING_SET_QUOTA` | `u32` | `1453` |  |
| `ERROR_NOT_A_REPARSE_POINT` | `u32` | `4390` |  |
| `WAIT_OBJECT_0` | `u32` | `0` | WaitForSingleObject |
| `WAIT_TIMEOUT` | `u32` | `258` |  |
| `WAIT_FAILED` | `u32` | `0xFFFFFFFF` |  |
| `INFINITE` | `u32` | `0xFFFFFFFF` |  |
| `HANDLE_FLAG_INHERIT` | `u32` | `0x00000001` | handle flags |
| `INVALID_SOCKET` | `usize` | `(-1)::isize::usize` | Winsock2 constants |
| `SOCKET_ERROR` | `i32` | `-1` |  |
| `JobObjectExtendedLimitInformation` | `u32` | `9` | the job object information class of a job's limits |
| `JOBOBJECT_EXTENDED_LIMIT_INFORMATION_SIZE` | `usize` | `144` |  |
| `HEAP_ZERO_MEMORY` | `u32` | `8` | HeapAlloc flags |
| `READ_CONTROL_ACCESS` | `u32` | `0x00020000` | access rights over the security of an object, and write access to its data |
| `WRITE_DAC_ACCESS` | `u32` | `0x00040000` |  |
| `WRITE_OWNER_ACCESS` | `u32` | `0x00080000` |  |
| `FILE_WRITE_DATA_ACCESS` | `u32` | `0x00000002` |  |

## Types

### JOBOBJECT_BASIC_LIMIT_INFORMATION

```mach
pub rec JOBOBJECT_BASIC_LIMIT_INFORMATION {
    PerProcessUserTimeLimit: i64;
    PerJobUserTimeLimit:     i64;
    LimitFlags:              u32;
    _pad0:                   u32;
    MinimumWorkingSetSize:   usize;
    MaximumWorkingSetSize:   usize;
    ActiveProcessLimit:      u32;
    _pad1:                   u32;
    Affinity:                usize;
    PriorityClass:           u32;
    SchedulingClass:         u32;
}
```

JOBOBJECT_BASIC_LIMIT_INFORMATION: explicit padding pins the win64 layout
(64 bytes) the same way spawn's STARTUPINFOW does.

### IO_COUNTERS

```mach
pub rec IO_COUNTERS {
    ReadOperationCount:  u64;
    WriteOperationCount: u64;
    OtherOperationCount: u64;
    ReadTransferCount:   u64;
    WriteTransferCount:  u64;
    OtherTransferCount:  u64;
}
```

IO_COUNTERS: unused (reserved) by every field we set, carried only because
JOBOBJECT_EXTENDED_LIMIT_INFORMATION embeds it and its size affects the
offset of the fields after it.

### JOBOBJECT_EXTENDED_LIMIT_INFORMATION

```mach
pub rec JOBOBJECT_EXTENDED_LIMIT_INFORMATION {
    BasicLimitInformation: JOBOBJECT_BASIC_LIMIT_INFORMATION;
    IoInfo:                IO_COUNTERS;
    ProcessMemoryLimit:    usize;
    JobMemoryLimit:        usize;
    PeakProcessMemoryUsed: usize;
    PeakJobMemoryUsed:     usize;
}
```

### NtVolumeInformationFun

```mach
#[convention("platform")]
pub def NtVolumeInformationFun: fun(isize, *IO_STATUS_BLOCK, ptr, u32, u32) i32
```

NtQueryVolumeInformationFile

### NtSetInformationFileFun

```mach
#[convention("platform")]
pub def NtSetInformationFileFun: fun(isize, *IO_STATUS_BLOCK, ptr, u32, u32) i32
```

NtSetInformationFile

### NtCreateWaitPacketFun

```mach
#[convention("platform")]
pub def NtCreateWaitPacketFun: fun(*isize, u32, ptr) i32
```

NtCreateWaitCompletionPacket

### NtAssociateWaitPacketFun

```mach
#[convention("platform")]
pub def NtAssociateWaitPacketFun: fun(isize, isize, isize, ptr, ptr, i32, usize, *u8) i32
```

NtAssociateWaitCompletionPacket

### NtCancelWaitPacketFun

```mach
#[convention("platform")]
pub def NtCancelWaitPacketFun: fun(isize, u8) i32
```

NtCancelWaitCompletionPacket

### FILETIME

```mach
pub rec FILETIME {
    dwLowDateTime:  u32;
    dwHighDateTime: u32;
}
```

a time in 100 ns ticks since 1601, in two halves

| Field | Type | |
| :--- | :--- | :--- |
| `dwLowDateTime` | `u32` | the low 32 bits |
| `dwHighDateTime` | `u32` | the high 32 bits |

### BY_HANDLE_FILE_INFORMATION

```mach
pub rec BY_HANDLE_FILE_INFORMATION {
    dwFileAttributes:     u32;
    ftCreationTime:       FILETIME;
    ftLastAccessTime:     FILETIME;
    ftLastWriteTime:      FILETIME;
    dwVolumeSerialNumber: u32;
    nFileSizeHigh:        u32;
    nFileSizeLow:         u32;
    nNumberOfLinks:       u32;
    nFileIndexHigh:       u32;
    nFileIndexLow:        u32;
}
```

what GetFileInformationByHandle reports of an open object

### OVERLAPPED

```mach
pub rec OVERLAPPED {
    internal:      usize;
    internal_high: usize;
    offset:        u32;
    offset_high:   u32;
    event:         isize;
}
```

the OVERLAPPED block LockFileEx and UnlockFileEx require. the lock range is
passed in the offset fields, and hEvent stays null because both calls are used
synchronously here.

### UNICODE_STRING

```mach
pub rec UNICODE_STRING {
    length:         u16;
    maximum_length: u16;
    _pad:           u32;
    buffer:         *u16;
}
```

a counted UTF-16 string as the NT calls take it

### IO_STATUS_BLOCK

```mach
pub rec IO_STATUS_BLOCK {
    status:      isize;
    information: usize;
}
```

the outcome an NT I/O call writes

### FILE_FS_DEVICE_INFORMATION

```mach
pub rec FILE_FS_DEVICE_INFORMATION {
    device_type:     u32;
    characteristics: u32;
}
```

the device a volume is on, as NtQueryVolumeInformationFile reports it

## Functions

### SetInformationJobObject

```mach
#[library("kernel32")]
pub ext fun SetInformationJobObject(p0: isize, p1: u32, p2: ptr, p3: u32) i32
```

set what a job holds of one information class

### QueryInformationJobObject

```mach
#[library("kernel32")]
pub ext fun QueryInformationJobObject(p0: isize, p1: u32, p2: ptr, p3: u32, p4: *u32) i32
```

read what a job holds of one information class, the calling process's own job for 0

### GetLastError

```mach
#[library("kernel32")]
pub ext fun GetLastError() u32
```

the calling thread's last Win32 error

### SetLastError

```mach
#[library("kernel32")]
pub ext fun SetLastError(p0: u32)
```

set the calling thread's last Win32 error

### GetStdHandle

```mach
#[library("kernel32")]
pub ext fun GetStdHandle(p0: u32) isize
```

one of the standard stream handles

### CloseHandle

```mach
#[library("kernel32")]
pub ext fun CloseHandle(p0: isize) i32
```

close a kernel object handle

### CancelIoEx

```mach
#[library("kernel32")]
pub ext fun CancelIoEx(p0: isize, p1: ptr) i32
```

cancel the pending I/O of a handle

### GetModuleHandleA

```mach
#[library("kernel32")]
pub ext fun GetModuleHandleA(p0: *u8) isize
```

the handle of a loaded module by name

### GetProcAddress

```mach
#[library("kernel32")]
pub ext fun GetProcAddress(p0: isize, p1: *u8) ptr
```

the address of a procedure a module exports

### GetProcessHeap

```mach
#[library("kernel32")]
pub ext fun GetProcessHeap() isize
```

the process's default heap

### HeapAlloc

```mach
#[library("kernel32")]
pub ext fun HeapAlloc(p0: isize, p1: u32, p2: usize) ptr
```

take a block from a heap

### HeapFree

```mach
#[library("kernel32")]
pub ext fun HeapFree(p0: isize, p1: u32, p2: ptr) i32
```

return a block to its heap

### CreateFileW

```mach
#[library("kernel32")]
pub ext fun CreateFileW(p0: *u16, p1: u32, p2: u32, p3: ptr, p4: u32, p5: u32, p6: isize) isize
```

open or create a file, directory or device by path

### GetVolumeInformationByHandleW

```mach
#[library("kernel32")]
pub ext fun GetVolumeInformationByHandleW(p0: isize, p1: *u16, p2: u32, p3: *u32, p4: *u32, p5: *u32, p6: *u16, p7: u32) i32
```

the name, serial and flags of the volume holding an open object

### GetFileInformationByHandle

```mach
#[library("kernel32")]
pub ext fun GetFileInformationByHandle(p0: isize, p1: *u8) i32
```

the attributes, times, size and index of an open object

### GetFileInformationByHandleEx

```mach
#[library("kernel32")]
pub ext fun GetFileInformationByHandleEx(handle: isize, kind: u32, data: ptr, size: u32) i32
```

one class of information about an open object

### DeleteFileW

```mach
#[library("kernel32")]
pub ext fun DeleteFileW(p0: *u16) i32
```

delete a file by path

### CreateDirectoryW

```mach
#[library("kernel32")]
pub ext fun CreateDirectoryW(p0: *u16, p1: ptr) i32
```

create a directory by path

### RemoveDirectoryW

```mach
#[library("kernel32")]
pub ext fun RemoveDirectoryW(p0: *u16) i32
```

remove an empty directory by path

### GetCurrentProcess

```mach
#[library("kernel32")]
pub ext fun GetCurrentProcess() isize
```

the pseudo handle of the calling process

### DuplicateHandle

```mach
#[library("kernel32")]
pub ext fun DuplicateHandle(source_process: isize, source: isize, target_process: isize,
    target: *isize, access: u32, inherit: i32, options: u32) i32
```

duplicate a kernel object handle

### GetCurrentThread

```mach
#[library("kernel32")]
pub ext fun GetCurrentThread() isize
```

the pseudo handle of the calling thread

### LocalFree

```mach
#[library("kernel32")]
pub ext fun LocalFree(p0: ptr) ptr
```

release memory the system allocated on the local heap

### WaitOnAddress

```mach
#[library("synch")]
pub ext fun WaitOnAddress(p0: ptr, p1: ptr, p2: usize, p3: u32) i32
```

WaitOnAddress / WakeByAddressSingle live in the synch apiset DLL, not kernel32
real windows' kernel32 does not export them (only wine's does), so without
the `#[library]` attribute the import binds to kernel32 and the native loader
rejects the exe with STATUS_ENTRYPOINT_NOT_FOUND. pin them to the canonical
apiset DLL. see issue #253.

### WakeByAddressSingle

```mach
#[library("synch")]
pub ext fun WakeByAddressSingle(p0: ptr)
```

wake one thread waiting on an address

### WSAGetLastError

```mach
#[library("ws2_32")]
pub ext fun WSAGetLastError() i32
```

the calling thread's last Winsock error

### ws2_ioctlsocket

```mach
#[library("ws2_32")]
#[symbol("ioctlsocket")]
pub ext fun ws2_ioctlsocket(p0: usize, p1: u32, p2: *u32) i32
```

control the mode of a socket

### TerminateProcess

```mach
#[library("kernel32")]
pub ext fun TerminateProcess(p0: isize, p1: u32) i32
```

end a process with an exit code

### GetExitCodeProcess

```mach
#[library("kernel32")]
pub ext fun GetExitCodeProcess(p0: isize, p1: *u32) i32
```

read the termination status of a process

### WaitForSingleObject

```mach
#[library("kernel32")]
pub ext fun WaitForSingleObject(p0: isize, p1: u32) u32
```

wait until a handle is signalled or a timeout passes

### GetHandleInformation

```mach
#[library("kernel32")]
pub ext fun GetHandleInformation(p0: isize, p1: *u32) i32
```

read the inherit and protect flags of a handle

### SetHandleInformation

```mach
#[library("kernel32")]
pub ext fun SetHandleInformation(p0: isize, p1: u32, p2: u32) i32
```

set the inherit and protect flags of a handle

### GetEnvironmentVariableW

```mach
#[library("kernel32")]
pub ext fun GetEnvironmentVariableW(p0: *u16, p1: *u16, p2: u32) u32
```

read one environment variable

### CompareStringOrdinal

```mach
#[library("kernel32")]
pub ext fun CompareStringOrdinal(p0: *u16, p1: i32, p2: *u16, p3: i32, p4: i32) i32
```

compare two UTF-16 strings by unit, ignoring case where asked

### ntdll_procedure

```mach
pub fun ntdll_procedure(name: *u8) ptr
```

a procedure ntdll exports, looked up at run time

| Parameter | |
| :--- | :--- |
| `name` | its nul-terminated name |
| **returns** | its address, or nil |

### SetEnvironmentVariableW

```mach
#[library("kernel32")]
pub ext fun SetEnvironmentVariableW(p0: *u16, p1: *u16) i32
```

set or remove one environment variable

