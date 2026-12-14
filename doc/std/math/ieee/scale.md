[std](../../README.md) / [math](../README.md) / [ieee](README.md) / **scale**

# std.math.ieee.scale

fast correctly rounded float conversions by unrounded scaling
adapted from go's src/internal/strconv/uscale.go, bsd-3-clause, notice in scale.LICENSE
method: russ cox, "floating-point printing and parsing can be simple and fast", https://research.swtch.com/fp

Source: [`src/math/ieee/scale.mach`](../../../../src/math/ieee/scale.mach)

Uses types from [`std.math.ieee`](../ieee.md).

| Type | | |
| :--- | :--- | :--- |
| [`Decimal`](#decimal) | `rec` | a decimal d * 10^p |

| Functions | |
| :--- | :--- |
| [`covers`](#covers) | whether the scaled conversions decide row f, binary64 or narrower in precision and range |
| [`parse`](#parse) | the nearest pattern of row f to d * 10^p, ties to even, sign excluded |
| [`shortest`](#shortest) | the nearest of the shortest decimals that round back to sig * 2^lsb in row f, sig != 0 |
| [`digits`](#digits) | the count of decimal digits in d, d != 0 |
| [`fixed`](#fixed) | sig * 2^lsb rounded to n significant digits, ties to even, sig != 0 |
| [`decimals`](#decimals) | sig * 2^lsb rounded to `places` digits after the point, ties to even |

---

## Constants

| Name | Type | Value | |
| :--- | :--- | :--- | :--- |
| `POW10_MIN` | `i64` | `-348` | the least decimal exponent the table spans |
| `POW10_MAX` | `i64` | `347` | the greatest decimal exponent the table spans |
| `POW10_U64` | `[20]u64` | `[20]u64{ 1, 10, 100, 1000, 10000, 100000, 1000000, 10000000, 100000000, 1000000000, 10000000000, 100000000000, 1000000000000, 10000000000000, 100000000000000, 1000000000000000, 10000000000000000, 100000000000000000, 1000000000000000000, 10000000000000000000 }` | 10^k for k up to 19 |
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

whether the scaled conversions decide row f, binary64 or narrower in precision and range

### parse

```mach
#[inline("always")]
pub fun parse(f: std.math.ieee.Format, d: u64, p: i64) u128
```

the nearest pattern of row f to d * 10^p, ties to even, sign excluded

in binary64, d up to 2^53 and p within 10^22 are both exact operands, so one f64
multiply or divide rounds the value once (Clinger). every other case, and every
other row, which that one rounding to f64 would round twice, is scaled.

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

the nearest of the shortest decimals that round back to sig * 2^lsb in row f, sig != 0

| Parameter | |
| :--- | :--- |
| `f` | a row covers accepts |
| `sig` | the significand, as ieee.value gives it |
| `lsb` | the exponent of sig's lowest bit |
| `out` | the digits, no trailing zeros, and the power of ten of the last |
| **returns** | whether decided, false when equally short digits sit across a power of ten |

### digits

```mach
#[inline("always")]
pub fun digits(d: u64) usize
```

the count of decimal digits in d, d != 0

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

| Parameter | |
| :--- | :--- |
| `sig` | the significand, as ieee.value gives it, binary64's precision or less |
| `lsb` | the exponent of sig's lowest bit, within binary64's range |
| `places` | digits after the point |
| `out` | the value rounded, its last digit at 10^-places, d possibly zero |
| **returns** | whether decided, false when it could need more than FIXED_MAX digits |

