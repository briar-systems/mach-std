[std](../../README.md) / [math](../README.md) / [ieee](README.md) / **scale**

# std.math.ieee.scale

fast correctly rounded float conversions by unrounded scaling

one primitive and one table decide a decimal parse of up to 19 digits, the
shortest round-trip digits and up to 18 fixed digits for every ieee.Format row
within binary64's precision and range, the rows covers accepts. the method is
Russ Cox's "Floating-Point Printing and Parsing Can Be Simple And Fast"
(https://research.swtch.com/fp): x * 2^e * 10^p is scaled once by a 128-bit
ceiling of 10^p, leaving the floor of the result with a half bit and an exact
sticky bit, an unrounded value that any rounding mode reads correctly.

a parse of a narrower row runs binary64's scaling and rounds the unrounded
result once more at the row's own lsb, which is exact because the sticky bit
is. the writers run the same scaling over the row's own interval. the tests
hold every path to the exact conversions, exhaustively for binary16 and
bfloat16 and at seeded random inputs for binary32 and binary64.
rows past binary64 and inputs the methods cannot decide go to the exact
bignum conversions in std.text.parse and std.format.

Source: [`src/math/ieee/scale.mach`](../../../../src/math/ieee/scale.mach)

Uses types from [`std.math.ieee`](../ieee.md).

| Type | | |
| :--- | :--- | :--- |
| [`Decimal`](#decimal) | `rec` | a decimal d * 10^p |

| Functions | |
| :--- | :--- |
| [`covers`](#covers) | whether the scaled conversions decide row f: binary64 or narrower in both precision and exponent range |
| [`parse`](#parse) | the nearest pattern of row f to d * 10^p, ties to even, sign excluded |
| [`shortest`](#shortest) | the shortest decimal that rounds back to sig * 2^lsb in row f, sig != 0 |
| [`fixed`](#fixed) | sig * 2^lsb rounded to n significant digits, ties to even, sig != 0 |
| [`decimals`](#decimals) | sig * 2^lsb rounded to `places` digits after the point, ties to even |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `POW10_MIN` | `i64` | `-348` | the least decimal exponent the table spans |
| `POW10_MAX` | `i64` | `347` | the greatest decimal exponent the table spans |
| `FIXED_MAX` | `i64` | `18` | the most digits fixed and decimals decide |

## Types

### Decimal

```mach
pub rec Decimal {
    d: u64;
    p: i64;
}
```

a decimal d * 10^p

| Field | Type | |
| :--- | :--- | :--- |
| `d` | `u64` | the digits as an integer |
| `p` | `i64` | the power of ten of d's last digit |

## Functions

### covers

```mach
pub fun covers(f: std.math.ieee.Format) bool
```

whether the scaled conversions decide row f: binary64 or narrower in both
precision and exponent range

### parse

```mach
pub fun parse(f: std.math.ieee.Format, d: u64, p: i64) u128
```

the nearest pattern of row f to d * 10^p, ties to even, sign excluded

binary64's scaling leaves the value unrounded at binary64's lsb, or its
subnormal floor, and one rounding at f's lsb finishes it, into f's subnormal
range and to inf.

| Parameter | |
| :--- | :--- |
| `f` | a row covers accepts |
| `d` | the decimal digits, at most 19 of them |
| `p` | the power of ten of d's last digit |
| **returns** | the correctly rounded pattern |

### shortest

```mach
pub fun shortest(f: std.math.ieee.Format, sig: u128, lsb: i64, out: *Decimal) bool
```

the shortest decimal that rounds back to sig * 2^lsb in row f, sig != 0

of the shortest, the nearest, ties to an even last digit. d carries no
trailing zeros. the rounding interval of the value is between one and ten
units of the decimal place p scales to, so it holds at most one multiple of
ten, the shortest candidate, unless it also crosses a power of ten and the
digits below that are as short. that happens only for a value of a few
significant bits, a deep subnormal or a row of a few bits of precision, and
is left undecided for the exact writer.

| Parameter | |
| :--- | :--- |
| `f` | a row covers accepts |
| `sig` | the significand, as ieee.value gives it |
| `lsb` | the exponent of sig's lowest bit |
| `out` | the digits and the power of ten of the last |
| **returns** | whether the result is decided |

### fixed

```mach
pub fun fixed(sig: u128, lsb: i64, n: i64) Decimal
```

sig * 2^lsb rounded to n significant digits, ties to even, sig != 0

| Parameter | |
| :--- | :--- |
| `sig` | the significand, as ieee.value gives it, binary64's precision or less |
| `lsb` | the exponent of sig's lowest bit, within binary64's range |
| `n` | significant digits, 1 to FIXED_MAX |
| **returns** | n digits exactly and the power of ten of the last |

### decimals

```mach
pub fun decimals(sig: u128, lsb: i64, places: usize, out: *Decimal) bool
```

sig * 2^lsb rounded to `places` digits after the point, ties to even

fails, leaving the exact path to it, when the result could need more than
FIXED_MAX digits.

| Parameter | |
| :--- | :--- |
| `sig` | the significand, as ieee.value gives it, binary64's precision or less |
| `lsb` | the exponent of sig's lowest bit, within binary64's range |
| `places` | digits after the point |
| `out` | the value rounded, its last digit at 10^-places, d possibly zero |
| **returns** | whether the result is decided |

