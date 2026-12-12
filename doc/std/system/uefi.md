[std](../README.md) / [system](README.md) / **uefi**

# std.system.uefi

the uefi firmware's tables, as a program finds them from the system table its entry is passed

Source: [`src/system/uefi.mach`](../../../src/system/uefi.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Status`](#status) | `def` | a service's result: zero is success, and an error has the high bit set |
| [`TableHeader`](#tableheader) | `rec` | EFI_TABLE_HEADER, which begins every table |
| [`Guid`](#guid) | `rec` | EFI_GUID |
| [`ConfigurationTable`](#configurationtable) | `rec` | EFI_CONFIGURATION_TABLE |
| [`SystemTable`](#systemtable) | `rec` | EFI_SYSTEM_TABLE, passed to the image's entry |
| [`InputKey`](#inputkey) | `rec` | EFI_INPUT_KEY |
| [`TextInputReset`](#textinputreset) | `def` | the services of SimpleTextInputProtocol, called by the firmware's convention, the platform's |
| [`TextInputReadKeyStroke`](#textinputreadkeystroke) | `def` |  |
| [`EventNotify`](#eventnotify) | `def` | an event's notify function, which the firmware calls |
| [`SimpleTextInputProtocol`](#simpletextinputprotocol) | `rec` | EFI_SIMPLE_TEXT_INPUT_PROTOCOL |
| [`SimpleTextOutputMode`](#simpletextoutputmode) | `rec` | SIMPLE_TEXT_OUTPUT_MODE |
| [`TextOutputReset`](#textoutputreset) | `def` | the services of SimpleTextOutputProtocol, called by the firmware's convention, the platform's |
| [`TextOutputOutputString`](#textoutputoutputstring) | `def` |  |
| [`TextOutputTestString`](#textoutputteststring) | `def` |  |
| [`TextOutputQueryMode`](#textoutputquerymode) | `def` |  |
| [`TextOutputSetMode`](#textoutputsetmode) | `def` |  |
| [`TextOutputSetAttribute`](#textoutputsetattribute) | `def` |  |
| [`TextOutputClearScreen`](#textoutputclearscreen) | `def` |  |
| [`TextOutputSetCursorPosition`](#textoutputsetcursorposition) | `def` |  |
| [`TextOutputEnableCursor`](#textoutputenablecursor) | `def` |  |
| [`SimpleTextOutputProtocol`](#simpletextoutputprotocol) | `rec` | EFI_SIMPLE_TEXT_OUTPUT_PROTOCOL |
| [`Time`](#time) | `rec` | EFI_TIME |
| [`TimeCapabilities`](#timecapabilities) | `rec` | EFI_TIME_CAPABILITIES |
| [`MemoryDescriptor`](#memorydescriptor) | `rec` | EFI_MEMORY_DESCRIPTOR |
| [`RuntimeGetTime`](#runtimegettime) | `def` | the services of RuntimeServices, called by the firmware's convention, the platform's |
| [`RuntimeSetTime`](#runtimesettime) | `def` |  |
| [`RuntimeGetWakeupTime`](#runtimegetwakeuptime) | `def` |  |
| [`RuntimeSetWakeupTime`](#runtimesetwakeuptime) | `def` |  |
| [`RuntimeSetVirtualAddressMap`](#runtimesetvirtualaddressmap) | `def` |  |
| [`RuntimeConvertPointer`](#runtimeconvertpointer) | `def` |  |
| [`RuntimeGetVariable`](#runtimegetvariable) | `def` |  |
| [`RuntimeGetNextVariableName`](#runtimegetnextvariablename) | `def` |  |
| [`RuntimeSetVariable`](#runtimesetvariable) | `def` |  |
| [`RuntimeGetNextHighMonotonicCount`](#runtimegetnexthighmonotoniccount) | `def` |  |
| [`RuntimeResetSystem`](#runtimeresetsystem) | `def` |  |
| [`RuntimeUpdateCapsule`](#runtimeupdatecapsule) | `def` |  |
| [`RuntimeQueryCapsuleCapabilities`](#runtimequerycapsulecapabilities) | `def` |  |
| [`RuntimeQueryVariableInfo`](#runtimequeryvariableinfo) | `def` |  |
| [`RuntimeServices`](#runtimeservices) | `rec` | EFI_RUNTIME_SERVICES |
| [`BootRaiseTpl`](#bootraisetpl) | `def` | the services of BootServices, called by the firmware's convention, the platform's |
| [`BootRestoreTpl`](#bootrestoretpl) | `def` |  |
| [`BootAllocatePages`](#bootallocatepages) | `def` |  |
| [`BootFreePages`](#bootfreepages) | `def` |  |
| [`BootGetMemoryMap`](#bootgetmemorymap) | `def` |  |
| [`BootAllocatePool`](#bootallocatepool) | `def` |  |
| [`BootFreePool`](#bootfreepool) | `def` |  |
| [`BootCreateEvent`](#bootcreateevent) | `def` |  |
| [`BootSetTimer`](#bootsettimer) | `def` |  |
| [`BootWaitForEvent`](#bootwaitforevent) | `def` |  |
| [`BootSignalEvent`](#bootsignalevent) | `def` |  |
| [`BootCloseEvent`](#bootcloseevent) | `def` |  |
| [`BootCheckEvent`](#bootcheckevent) | `def` |  |
| [`BootInstallProtocolInterface`](#bootinstallprotocolinterface) | `def` |  |
| [`BootReinstallProtocolInterface`](#bootreinstallprotocolinterface) | `def` |  |
| [`BootUninstallProtocolInterface`](#bootuninstallprotocolinterface) | `def` |  |
| [`BootHandleProtocol`](#boothandleprotocol) | `def` |  |
| [`BootRegisterProtocolNotify`](#bootregisterprotocolnotify) | `def` |  |
| [`BootLocateHandle`](#bootlocatehandle) | `def` |  |
| [`BootLocateDevicePath`](#bootlocatedevicepath) | `def` |  |
| [`BootInstallConfigurationTable`](#bootinstallconfigurationtable) | `def` |  |
| [`BootLoadImage`](#bootloadimage) | `def` |  |
| [`BootStartImage`](#bootstartimage) | `def` |  |
| [`BootExit`](#bootexit) | `def` |  |
| [`BootUnloadImage`](#bootunloadimage) | `def` |  |
| [`BootExitBootServices`](#bootexitbootservices) | `def` |  |
| [`BootGetNextMonotonicCount`](#bootgetnextmonotoniccount) | `def` |  |
| [`BootStall`](#bootstall) | `def` |  |
| [`BootSetWatchdogTimer`](#bootsetwatchdogtimer) | `def` |  |
| [`BootConnectController`](#bootconnectcontroller) | `def` |  |
| [`BootDisconnectController`](#bootdisconnectcontroller) | `def` |  |
| [`BootOpenProtocol`](#bootopenprotocol) | `def` |  |
| [`BootCloseProtocol`](#bootcloseprotocol) | `def` |  |
| [`BootOpenProtocolInformation`](#bootopenprotocolinformation) | `def` |  |
| [`BootProtocolsPerHandle`](#bootprotocolsperhandle) | `def` |  |
| [`BootLocateHandleBuffer`](#bootlocatehandlebuffer) | `def` |  |
| [`BootLocateProtocol`](#bootlocateprotocol) | `def` |  |
| [`BootCalculateCrc32`](#bootcalculatecrc32) | `def` |  |
| [`BootCopyMem`](#bootcopymem) | `def` |  |
| [`BootSetMem`](#bootsetmem) | `def` |  |
| [`BootCreateEventEx`](#bootcreateeventex) | `def` |  |
| [`BootServices`](#bootservices) | `rec` | EFI_BOOT_SERVICES |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `SUCCESS` | `Status` | `0` |  |
| `ERROR` | `Status` | `0x8000_0000_0000_0000` | the bit every error status carries |
| `ABORTED` | `Status` | `ERROR \| 21` | EFI_ABORTED, the operation was aborted |
| `RESET_COLD` | `u32` | `0` | EFI_RESET_TYPE, what RuntimeServices.reset_system does |
| `RESET_WARM` | `u32` | `1` |  |
| `RESET_SHUTDOWN` | `u32` | `2` |  |
| `RESET_PLATFORM_SPECIFIC` | `u32` | `3` |  |

## Types

### Status

```mach
pub def Status: u64
```

a service's result: zero is success, and an error has the high bit set

### TableHeader

```mach
pub rec TableHeader {
    signature:   u64;
    revision:    u32;
    header_size: u32;
    crc32:       u32;
    reserved:    u32;
}
```

EFI_TABLE_HEADER, which begins every table

### Guid

```mach
pub rec Guid {
    data1: u32;
    data2: u16;
    data3: u16;
    data4: [8]u8;
}
```

EFI_GUID

### ConfigurationTable

```mach
pub rec ConfigurationTable {
    vendor_guid:  Guid;
    vendor_table: ptr;
}
```

EFI_CONFIGURATION_TABLE

### SystemTable

```mach
pub rec SystemTable {
    hdr:                     TableHeader;
    firmware_vendor:         *u16;
    firmware_revision:       u32;
    console_in_handle:       ptr;
    con_in:                  *SimpleTextInputProtocol;
    console_out_handle:      ptr;
    con_out:                 *SimpleTextOutputProtocol;
    standard_error_handle:   ptr;
    std_err:                 *SimpleTextOutputProtocol;
    runtime_services:        *RuntimeServices;
    boot_services:           *BootServices;
    number_of_table_entries: usize;
    configuration_table:     *ConfigurationTable;
}
```

EFI_SYSTEM_TABLE, passed to the image's entry

### InputKey

```mach
pub rec InputKey {
    scan_code:    u16;
    unicode_char: u16;
}
```

EFI_INPUT_KEY

### TextInputReset

```mach
#[convention("platform")]
pub def TextInputReset:         fun(*SimpleTextInputProtocol, u8) Status
```

the services of SimpleTextInputProtocol, called by the firmware's convention, the platform's

### TextInputReadKeyStroke

```mach
#[convention("platform")]
pub def TextInputReadKeyStroke: fun(*SimpleTextInputProtocol, *InputKey) Status
```

### EventNotify

```mach
#[convention("platform")]
pub def EventNotify: fun(ptr, ptr)
```

an event's notify function, which the firmware calls

### SimpleTextInputProtocol

```mach
pub rec SimpleTextInputProtocol {
    reset:           TextInputReset;
    read_key_stroke: TextInputReadKeyStroke;
    wait_for_key:    ptr;
}
```

EFI_SIMPLE_TEXT_INPUT_PROTOCOL

### SimpleTextOutputMode

```mach
pub rec SimpleTextOutputMode {
    max_mode:       i32;
    mode:           i32;
    attribute:      i32;
    cursor_column:  i32;
    cursor_row:     i32;
    cursor_visible: u8;
}
```

SIMPLE_TEXT_OUTPUT_MODE

### TextOutputReset

```mach
#[convention("platform")]
pub def TextOutputReset:             fun(*SimpleTextOutputProtocol, u8) Status
```

the services of SimpleTextOutputProtocol, called by the firmware's convention, the platform's

### TextOutputOutputString

```mach
#[convention("platform")]
pub def TextOutputOutputString:      fun(*SimpleTextOutputProtocol, *u16) Status
```

### TextOutputTestString

```mach
#[convention("platform")]
pub def TextOutputTestString:        fun(*SimpleTextOutputProtocol, *u16) Status
```

### TextOutputQueryMode

```mach
#[convention("platform")]
pub def TextOutputQueryMode:         fun(*SimpleTextOutputProtocol, usize, *usize, *usize) Status
```

### TextOutputSetMode

```mach
#[convention("platform")]
pub def TextOutputSetMode:           fun(*SimpleTextOutputProtocol, usize) Status
```

### TextOutputSetAttribute

```mach
#[convention("platform")]
pub def TextOutputSetAttribute:      fun(*SimpleTextOutputProtocol, usize) Status
```

### TextOutputClearScreen

```mach
#[convention("platform")]
pub def TextOutputClearScreen:       fun(*SimpleTextOutputProtocol) Status
```

### TextOutputSetCursorPosition

```mach
#[convention("platform")]
pub def TextOutputSetCursorPosition: fun(*SimpleTextOutputProtocol, usize, usize) Status
```

### TextOutputEnableCursor

```mach
#[convention("platform")]
pub def TextOutputEnableCursor:      fun(*SimpleTextOutputProtocol, u8) Status
```

### SimpleTextOutputProtocol

```mach
pub rec SimpleTextOutputProtocol {
    reset:               TextOutputReset;
    output_string:       TextOutputOutputString;
    test_string:         TextOutputTestString;
    query_mode:          TextOutputQueryMode;
    set_mode:            TextOutputSetMode;
    set_attribute:       TextOutputSetAttribute;
    clear_screen:        TextOutputClearScreen;
    set_cursor_position: TextOutputSetCursorPosition;
    enable_cursor:       TextOutputEnableCursor;
    mode:                *SimpleTextOutputMode;
}
```

EFI_SIMPLE_TEXT_OUTPUT_PROTOCOL. a string is nul-terminated UCS-2

### Time

```mach
pub rec Time {
    year:       u16;
    month:      u8;
    day:        u8;
    hour:       u8;
    minute:     u8;
    second:     u8;
    pad1:       u8;
    nanosecond: u32;
    time_zone:  i16;
    daylight:   u8;
    pad2:       u8;
}
```

EFI_TIME

### TimeCapabilities

```mach
pub rec TimeCapabilities {
    resolution:   u32;
    accuracy:     u32;
    sets_to_zero: u8;
}
```

EFI_TIME_CAPABILITIES

### MemoryDescriptor

```mach
pub rec MemoryDescriptor {
    kind:            u32;
    physical_start:  u64;
    virtual_start:   u64;
    number_of_pages: u64;
    attribute:       u64;
}
```

EFI_MEMORY_DESCRIPTOR. a memory map's descriptors are DescriptorSize bytes apart, which may
exceed this record's size

### RuntimeGetTime

```mach
#[convention("platform")]
pub def RuntimeGetTime:                   fun(*Time, *TimeCapabilities) Status
```

the services of RuntimeServices, called by the firmware's convention, the platform's

### RuntimeSetTime

```mach
#[convention("platform")]
pub def RuntimeSetTime:                   fun(*Time) Status
```

### RuntimeGetWakeupTime

```mach
#[convention("platform")]
pub def RuntimeGetWakeupTime:             fun(*u8, *u8, *Time) Status
```

### RuntimeSetWakeupTime

```mach
#[convention("platform")]
pub def RuntimeSetWakeupTime:             fun(u8, *Time) Status
```

### RuntimeSetVirtualAddressMap

```mach
#[convention("platform")]
pub def RuntimeSetVirtualAddressMap:      fun(usize, usize, u32, *MemoryDescriptor) Status
```

### RuntimeConvertPointer

```mach
#[convention("platform")]
pub def RuntimeConvertPointer:            fun(usize, *ptr) Status
```

### RuntimeGetVariable

```mach
#[convention("platform")]
pub def RuntimeGetVariable:               fun(*u16, *Guid, *u32, *usize, ptr) Status
```

### RuntimeGetNextVariableName

```mach
#[convention("platform")]
pub def RuntimeGetNextVariableName:       fun(*usize, *u16, *Guid) Status
```

### RuntimeSetVariable

```mach
#[convention("platform")]
pub def RuntimeSetVariable:               fun(*u16, *Guid, u32, usize, ptr) Status
```

### RuntimeGetNextHighMonotonicCount

```mach
#[convention("platform")]
pub def RuntimeGetNextHighMonotonicCount: fun(*u32) Status
```

### RuntimeResetSystem

```mach
#[convention("platform")]
pub def RuntimeResetSystem:               fun(u32, Status, usize, ptr)
```

### RuntimeUpdateCapsule

```mach
#[convention("platform")]
pub def RuntimeUpdateCapsule:             fun(*ptr, usize, u64) Status
```

### RuntimeQueryCapsuleCapabilities

```mach
#[convention("platform")]
pub def RuntimeQueryCapsuleCapabilities:  fun(*ptr, usize, *u64, *u32) Status
```

### RuntimeQueryVariableInfo

```mach
#[convention("platform")]
pub def RuntimeQueryVariableInfo:         fun(u32, *u64, *u64, *u64) Status
```

### RuntimeServices

```mach
pub rec RuntimeServices {
    hdr:                           TableHeader;
    get_time:                      RuntimeGetTime;
    set_time:                      RuntimeSetTime;
    get_wakeup_time:               RuntimeGetWakeupTime;
    set_wakeup_time:               RuntimeSetWakeupTime;
    set_virtual_address_map:       RuntimeSetVirtualAddressMap;
    convert_pointer:               RuntimeConvertPointer;
    get_variable:                  RuntimeGetVariable;
    get_next_variable_name:        RuntimeGetNextVariableName;
    set_variable:                  RuntimeSetVariable;
    get_next_high_monotonic_count: RuntimeGetNextHighMonotonicCount;
    reset_system:                  RuntimeResetSystem;
    update_capsule:                RuntimeUpdateCapsule;
    query_capsule_capabilities:    RuntimeQueryCapsuleCapabilities;
    query_variable_info:           RuntimeQueryVariableInfo;
}
```

EFI_RUNTIME_SERVICES

### BootRaiseTpl

```mach
#[convention("platform")]
pub def BootRaiseTpl:                   fun(u64) u64
```

the services of BootServices, called by the firmware's convention, the platform's

### BootRestoreTpl

```mach
#[convention("platform")]
pub def BootRestoreTpl:                 fun(u64)
```

### BootAllocatePages

```mach
#[convention("platform")]
pub def BootAllocatePages:              fun(u32, u32, usize, *u64) Status
```

### BootFreePages

```mach
#[convention("platform")]
pub def BootFreePages:                  fun(u64, usize) Status
```

### BootGetMemoryMap

```mach
#[convention("platform")]
pub def BootGetMemoryMap:               fun(*usize, *MemoryDescriptor, *usize, *usize, *u32) Status
```

### BootAllocatePool

```mach
#[convention("platform")]
pub def BootAllocatePool:               fun(u32, usize, *ptr) Status
```

### BootFreePool

```mach
#[convention("platform")]
pub def BootFreePool:                   fun(ptr) Status
```

### BootCreateEvent

```mach
#[convention("platform")]
pub def BootCreateEvent:                fun(u32, u64, EventNotify, ptr, *ptr) Status
```

### BootSetTimer

```mach
#[convention("platform")]
pub def BootSetTimer:                   fun(ptr, u32, u64) Status
```

### BootWaitForEvent

```mach
#[convention("platform")]
pub def BootWaitForEvent:               fun(usize, *ptr, *usize) Status
```

### BootSignalEvent

```mach
#[convention("platform")]
pub def BootSignalEvent:                fun(ptr) Status
```

### BootCloseEvent

```mach
#[convention("platform")]
pub def BootCloseEvent:                 fun(ptr) Status
```

### BootCheckEvent

```mach
#[convention("platform")]
pub def BootCheckEvent:                 fun(ptr) Status
```

### BootInstallProtocolInterface

```mach
#[convention("platform")]
pub def BootInstallProtocolInterface:   fun(*ptr, *Guid, u32, ptr) Status
```

### BootReinstallProtocolInterface

```mach
#[convention("platform")]
pub def BootReinstallProtocolInterface: fun(ptr, *Guid, ptr, ptr) Status
```

### BootUninstallProtocolInterface

```mach
#[convention("platform")]
pub def BootUninstallProtocolInterface: fun(ptr, *Guid, ptr) Status
```

### BootHandleProtocol

```mach
#[convention("platform")]
pub def BootHandleProtocol:             fun(ptr, *Guid, *ptr) Status
```

### BootRegisterProtocolNotify

```mach
#[convention("platform")]
pub def BootRegisterProtocolNotify:     fun(*Guid, ptr, *ptr) Status
```

### BootLocateHandle

```mach
#[convention("platform")]
pub def BootLocateHandle:               fun(u32, *Guid, ptr, *usize, *ptr) Status
```

### BootLocateDevicePath

```mach
#[convention("platform")]
pub def BootLocateDevicePath:           fun(*Guid, *ptr, *ptr) Status
```

### BootInstallConfigurationTable

```mach
#[convention("platform")]
pub def BootInstallConfigurationTable:  fun(*Guid, ptr) Status
```

### BootLoadImage

```mach
#[convention("platform")]
pub def BootLoadImage:                  fun(u8, ptr, ptr, ptr, usize, *ptr) Status
```

### BootStartImage

```mach
#[convention("platform")]
pub def BootStartImage:                 fun(ptr, *usize, **u16) Status
```

### BootExit

```mach
#[convention("platform")]
pub def BootExit:                       fun(ptr, Status, usize, *u16) Status
```

### BootUnloadImage

```mach
#[convention("platform")]
pub def BootUnloadImage:                fun(ptr) Status
```

### BootExitBootServices

```mach
#[convention("platform")]
pub def BootExitBootServices:           fun(ptr, usize) Status
```

### BootGetNextMonotonicCount

```mach
#[convention("platform")]
pub def BootGetNextMonotonicCount:      fun(*u64) Status
```

### BootStall

```mach
#[convention("platform")]
pub def BootStall:                      fun(usize) Status
```

### BootSetWatchdogTimer

```mach
#[convention("platform")]
pub def BootSetWatchdogTimer:           fun(usize, u64, usize, *u16) Status
```

### BootConnectController

```mach
#[convention("platform")]
pub def BootConnectController:          fun(ptr, *ptr, ptr, u8) Status
```

### BootDisconnectController

```mach
#[convention("platform")]
pub def BootDisconnectController:       fun(ptr, ptr, ptr) Status
```

### BootOpenProtocol

```mach
#[convention("platform")]
pub def BootOpenProtocol:               fun(ptr, *Guid, *ptr, ptr, ptr, u32) Status
```

### BootCloseProtocol

```mach
#[convention("platform")]
pub def BootCloseProtocol:              fun(ptr, *Guid, ptr, ptr) Status
```

### BootOpenProtocolInformation

```mach
#[convention("platform")]
pub def BootOpenProtocolInformation:    fun(ptr, *Guid, *ptr, *usize) Status
```

### BootProtocolsPerHandle

```mach
#[convention("platform")]
pub def BootProtocolsPerHandle:         fun(ptr, ***Guid, *usize) Status
```

### BootLocateHandleBuffer

```mach
#[convention("platform")]
pub def BootLocateHandleBuffer:         fun(u32, *Guid, ptr, *usize, **ptr) Status
```

### BootLocateProtocol

```mach
#[convention("platform")]
pub def BootLocateProtocol:             fun(*Guid, ptr, *ptr) Status
```

### BootCalculateCrc32

```mach
#[convention("platform")]
pub def BootCalculateCrc32:             fun(ptr, usize, *u32) Status
```

### BootCopyMem

```mach
#[convention("platform")]
pub def BootCopyMem:                    fun(ptr, ptr, usize)
```

### BootSetMem

```mach
#[convention("platform")]
pub def BootSetMem:                     fun(ptr, usize, u8)
```

### BootCreateEventEx

```mach
#[convention("platform")]
pub def BootCreateEventEx:              fun(u32, u64, EventNotify, ptr, *Guid, *ptr) Status
```

### BootServices

```mach
pub rec BootServices {
    hdr:                                    TableHeader;
    raise_tpl:                              BootRaiseTpl;
    restore_tpl:                            BootRestoreTpl;
    allocate_pages:                         BootAllocatePages;
    free_pages:                             BootFreePages;
    get_memory_map:                         BootGetMemoryMap;
    allocate_pool:                          BootAllocatePool;
    free_pool:                              BootFreePool;
    create_event:                           BootCreateEvent;
    set_timer:                              BootSetTimer;
    wait_for_event:                         BootWaitForEvent;
    signal_event:                           BootSignalEvent;
    close_event:                            BootCloseEvent;
    check_event:                            BootCheckEvent;
    install_protocol_interface:             BootInstallProtocolInterface;
    reinstall_protocol_interface:           BootReinstallProtocolInterface;
    uninstall_protocol_interface:           BootUninstallProtocolInterface;
    handle_protocol:                        BootHandleProtocol;
    reserved:                               ptr;
    register_protocol_notify:               BootRegisterProtocolNotify;
    locate_handle:                          BootLocateHandle;
    locate_device_path:                     BootLocateDevicePath;
    install_configuration_table:            BootInstallConfigurationTable;
    load_image:                             BootLoadImage;
    start_image:                            BootStartImage;
    exit:                                   BootExit;
    unload_image:                           BootUnloadImage;
    exit_boot_services:                     BootExitBootServices;
    get_next_monotonic_count:               BootGetNextMonotonicCount;
    stall:                                  BootStall;
    set_watchdog_timer:                     BootSetWatchdogTimer;
    connect_controller:                     BootConnectController;
    disconnect_controller:                  BootDisconnectController;
    open_protocol:                          BootOpenProtocol;
    close_protocol:                         BootCloseProtocol;
    open_protocol_information:              BootOpenProtocolInformation;
    protocols_per_handle:                   BootProtocolsPerHandle;
    locate_handle_buffer:                   BootLocateHandleBuffer;
    locate_protocol:                        BootLocateProtocol;
    install_multiple_protocol_interfaces:   ptr;
    uninstall_multiple_protocol_interfaces: ptr;
    calculate_crc32:                        BootCalculateCrc32;
    copy_mem:                               BootCopyMem;
    set_mem:                                BootSetMem;
    create_event_ex:                        BootCreateEventEx;
}
```

EFI_BOOT_SERVICES. the two multiple-interface services take a variable argument list, which
a mach function pointer does not spell, so they are `ptr`

