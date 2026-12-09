[std](../README.md) / [terminal](README.md) / **key**

# std.terminal.key

decoded keyboard key shared by std.terminal and its per-os backends

a Key is one of three variants tagged by `kind`: nothing was waiting, an
ordinary byte, or a special (non-textual) key such as an arrow. the tag keeps
a raw byte from ever being confused with a sentinel, unlike a single shared
int space. lives in its own module so both the parent (std.terminal) and the
backends can reference it without a circular import.

Source: [`src/terminal/key.mach`](../../../src/terminal/key.mach)

| Type | | |
| :--- | :--- | :--- |
| [`KeyKind`](#keykind) | `def` | which variant a Key holds |
| [`Special`](#special) | `def` | a special (non-byte) key |
| [`Key`](#key) | `rec` | a single decoded key event |

| Functions | |
| :--- | :--- |
| [`key_none`](#key_none) | a Key meaning nothing was waiting |
| [`key_byte`](#key_byte) | a Key holding an ordinary byte |
| [`key_special`](#key_special) | a Key holding a special (non-byte) key |
| [`is_none`](#is_none) | whether no key was waiting |
| [`is_byte`](#is_byte) | whether the key is an ordinary byte |
| [`is_special`](#is_special) | whether the key is a special (non-byte) key |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `KIND_NONE` | `KeyKind` | `0` | nothing was waiting |
| `KIND_BYTE` | `KeyKind` | `1` | an ordinary byte, in `byte` |
| `KIND_SPECIAL` | `KeyKind` | `2` | a special key, in `special` |
| `KEY_UP` | `Special` | `0` |  |
| `KEY_DOWN` | `Special` | `1` |  |
| `KEY_LEFT` | `Special` | `2` |  |
| `KEY_RIGHT` | `Special` | `3` |  |

## Types

### KeyKind

```mach
pub def KeyKind: u8
```

which variant a Key holds

### Special

```mach
pub def Special: u8
```

a special (non-byte) key

### Key

```mach
pub rec Key {
    kind:    KeyKind;
    byte:    u8;
    special: Special;
}
```

a single decoded key event

| Field | Type | |
| :--- | :--- | :--- |
| `kind` | `KeyKind` | which field is meaningful |
| `byte` | `u8` | the byte value when kind == KIND_BYTE |
| `special` | `Special` | the special key when kind == KIND_SPECIAL |

## Functions

### key_none

```mach
pub fun key_none() Key
```

a Key meaning nothing was waiting

### key_byte

```mach
pub fun key_byte(b: u8) Key
```

a Key holding an ordinary byte

### key_special

```mach
pub fun key_special(s: Special) Key
```

a Key holding a special (non-byte) key

### is_none

```mach
pub fun is_none(k: Key) bool
```

whether no key was waiting

### is_byte

```mach
pub fun is_byte(k: Key) bool
```

whether the key is an ordinary byte

### is_special

```mach
pub fun is_special(k: Key) bool
```

whether the key is a special (non-byte) key

