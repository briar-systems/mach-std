[std](../README.md) / [encoding](README.md) / **hex**

# std.encoding.hex

hexadecimal encoding and decoding

Source: [`src/encoding/hex.mach`](../../../src/encoding/hex.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Error`](#error) | `tag` | every way a conversion can fail |

| Functions | |
| :--- | :--- |
| [`encoded_len`](#encoded_len) | return the buffer size required to encode src_len bytes (including null terminator) |
| [`decoded_len`](#decoded_len) | return the maximum number of decoded bytes for a hex string of src_len chars |
| [`encode`](#encode) | encode bytes as lowercase hexadecimal, null-terminated |
| [`encode_upper`](#encode_upper) | encode bytes as uppercase hexadecimal, null-terminated |
| [`decode`](#decode) | decode a hexadecimal string to bytes |

---

## Types

### Error

```mach
pub tag Error: u8 {
    full;
    odd;
    digit: usize;
}
```

every way a conversion can fail

| Case | Payload | |
| :--- | :--- | :--- |
| `full` |  | the destination is shorter than encoded_len or decoded_len asks for, or the encoded text and its terminator would not fit usize |
| `odd` |  | the hex string has an odd length |
| `digit` | `usize` | a character is not a hex digit. payload is its offset |

## Functions

### encoded_len

```mach
pub fun encoded_len(src_len: usize) opt[usize]
```

return the buffer size required to encode src_len bytes (including null terminator)

| Parameter | |
| :--- | :--- |
| `src_len` | number of source bytes |
| **returns** | required destination buffer size, none when it does not fit usize |

### decoded_len

```mach
pub fun decoded_len(src_len: usize) usize
```

return the maximum number of decoded bytes for a hex string of src_len chars

| Parameter | |
| :--- | :--- |
| `src_len` | length of the hex string |
| **returns** | maximum decoded byte count |

### encode

```mach
pub fun encode(src: *u8, src_len: usize, dst: *u8, dst_len: usize) res[usize, Error]
```

encode bytes as lowercase hexadecimal, null-terminated

| Parameter | |
| :--- | :--- |
| `src` | pointer to source bytes |
| `src_len` | number of source bytes |
| `dst` | pointer to destination buffer, untouched on failure |
| `dst_len` | size of destination buffer (must be >= encoded_len(src_len)) |
| **returns** | characters written, not counting the null terminator, or full |

### encode_upper

```mach
pub fun encode_upper(src: *u8, src_len: usize, dst: *u8, dst_len: usize) res[usize, Error]
```

encode bytes as uppercase hexadecimal, null-terminated

| Parameter | |
| :--- | :--- |
| `src` | pointer to source bytes |
| `src_len` | number of source bytes |
| `dst` | pointer to destination buffer, untouched on failure |
| `dst_len` | size of destination buffer (must be >= encoded_len(src_len)) |
| **returns** | characters written, not counting the null terminator, or full |

### decode

```mach
pub fun decode(src: *u8, src_len: usize, dst: *u8, dst_len: usize) res[usize, Error]
```

decode a hexadecimal string to bytes

accepts both uppercase and lowercase hex characters. an empty string decodes
to no bytes. a refused digit leaves the bytes decoded before it in dst, and
the other failures leave dst untouched.

| Parameter | |
| :--- | :--- |
| `src` | pointer to hex string |
| `src_len` | length of the hex string |
| `dst` | pointer to destination buffer |
| `dst_len` | size of destination buffer (must be >= decoded_len(src_len)) |
| **returns** | bytes written, or odd, full or digit |

