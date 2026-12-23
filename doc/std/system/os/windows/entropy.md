[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / [windows](README.md) / **entropy**

# std.system.os.windows.entropy

cryptographic random bytes from the system, which lives in bcrypt.dll

Source: [`src/system/os/windows/entropy.mach`](../../../../../src/system/os/windows/entropy.mach)

| Functions | |
| :--- | :--- |
| [`random_fill`](#random_fill) | fill a buffer with cryptographic random bytes via BCryptGenRandom |

---

## Functions

### random_fill

```mach
pub fun random_fill(buf: *u8, len: usize) i64
```

fill a buffer with cryptographic random bytes via BCryptGenRandom

| Parameter | |
| :--- | :--- |
| `buf` | destination buffer |
| `len` | number of bytes to fill |
| **returns** | 0 on success, or negative errno |

