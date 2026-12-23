[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **permissions**

# std.system.os.windows.permissions

the owner-only DACL a file mode is enforced with, access control living in
advapi32.dll

Source: [`src/system/os/windows/permissions.mach`](../../../../../src/system/os/windows/permissions.mach)

| Type | | |
| :--- | :--- | :--- |
| [`ACL_HEADER`](#acl_header) | `rec` | the header of an access control list |
| [`ACE_PREFIX`](#ace_prefix) | `rec` | an ace header followed by the access mask every allowed or denied ace carries |
| [`OwnerSecurity`](#ownersecurity) | `rec` | an owner-only descriptor and the buffers it points into |

| Functions | |
| :--- | :--- |
| [`GetSecurityDescriptorControl`](#getsecuritydescriptorcontrol) | read the control bits of a security descriptor |
| [`GetSecurityInfo`](#getsecurityinfo) | read the security information of an open object |
| [`EqualSid`](#equalsid) | whether two security identifiers are the same |
| [`owner_only`](#owner_only) | windows access control has no group or other split, so only a mode with no group or other bits maps faithfully: a protected dacl granting the owner alone |
| [`owner_mode_representable`](#owner_mode_representable) | a mode set_mode can enforce: owner-only permission bits and nothing else |
| [`current_user_sid`](#current_user_sid) | the sid of the user the calling thread acts as, stored in buffer |
| [`owner_security`](#owner_security) | a protected dacl with one ace granting the current user the owner bits of mode, and that user as owner |
| [`apply_owner_mode`](#apply_owner_mode) | replace the object's owner and dacl with the owner-only mapping of mode |
| [`enforced_owner_mode`](#enforced_owner_mode) | the owner bits a protected dacl enforces when it grants only the object's owner |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `SE_DACL_PROTECTED` | `u16` | `0x1000` | security descriptor control, object kind, information and ace kind |
| `SE_FILE_OBJECT` | `u32` | `1` |  |
| `OWNER_SECURITY_INFORMATION` | `u32` | `0x00000001` |  |
| `DACL_SECURITY_INFORMATION` | `u32` | `0x00000004` |  |
| `ACCESS_ALLOWED_ACE_TYPE` | `u8` | `0` |  |

## Types

### ACL_HEADER

```mach
pub rec ACL_HEADER {
    revision:  u8;
    sbz1:      u8;
    size:      u16;
    ace_count: u16;
    sbz2:      u16;
}
```

the header of an access control list

| Field | Type | |
| :--- | :--- | :--- |
| `revision` | `u8` | the ACL revision |
| `sbz1` | `u8` | zero |
| `size` | `u16` | the bytes of the list, header included |
| `ace_count` | `u16` | the aces that follow |
| `sbz2` | `u16` | zero |

### ACE_PREFIX

```mach
pub rec ACE_PREFIX {
    ace_type:  u8;
    ace_flags: u8;
    ace_size:  u16;
    mask:      u32;
}
```

an ace header followed by the access mask every allowed or denied ace carries

### OwnerSecurity

```mach
pub rec OwnerSecurity {
    user:       [16]u64;
    acl:        [16]u64;
    sid:        ptr;
    descriptor: SECURITY_DESCRIPTOR;
    attributes: SECURITY_ATTRIBUTES;
}
```

an owner-only descriptor and the buffers it points into. it is built in place
and must not be copied once built

## Functions

### GetSecurityDescriptorControl

```mach
#[library("advapi32")]
pub ext fun GetSecurityDescriptorControl(descriptor: ptr, control: *u16, revision: *u32) i32
```

read the control bits of a security descriptor

### GetSecurityInfo

```mach
#[library("advapi32")]
pub ext fun GetSecurityInfo(handle: isize, kind: u32, information: u32, owner: *ptr, group: *ptr, dacl: *ptr, sacl: *ptr, descriptor: *ptr) u32
```

read the security information of an open object

### EqualSid

```mach
#[library("advapi32")]
pub ext fun EqualSid(first: ptr, second: ptr) i32
```

whether two security identifiers are the same

### owner_only

```mach
pub fun owner_only(mode: i32) bool
```

windows access control has no group or other split, so only a mode with no
group or other bits maps faithfully: a protected dacl granting the owner alone

### owner_mode_representable

```mach
pub fun owner_mode_representable(mode: i32) bool
```

a mode set_mode can enforce: owner-only permission bits and nothing else

### current_user_sid

```mach
pub fun current_user_sid(buffer: *u8, capacity: u32, sid: *ptr) i64
```

the sid of the user the calling thread acts as, stored in buffer

### owner_security

```mach
pub fun owner_security(mode: i32, directory: bool, security: *OwnerSecurity) i64
```

a protected dacl with one ace granting the current user the owner bits of
mode, and that user as owner. a directory's ace is inherited by what is later
created inside it, because windows grants traversal past a directory's own
dacl by default

### apply_owner_mode

```mach
pub fun apply_owner_mode(handle: isize, mode: i32) i64
```

replace the object's owner and dacl with the owner-only mapping of mode

### enforced_owner_mode

```mach
pub fun enforced_owner_mode(handle: isize, mode: *u32) bool
```

the owner bits a protected dacl enforces when it grants only the object's
owner. false when the dacl is inherited, unreadable, or grants anyone else

