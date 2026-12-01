[std](../README.md) / [math](README.md) / **float**

# std.math.float

scalar floating-point math: roots, roundings, the sign, bounds and transcendentals

the square root, the integral roundings, the sign operations, the fused
multiply-add and the four bounds are mirl's own operations, declared as
`#[intrinsic("mirl", "ir", ...)]` for f32 and f64. a call is the operation
itself, the target's instruction where its selection has one and a short
sequence where it does not, and it folds on constants. each follows ieee 754,
rounding to nearest with ties to even where it rounds.

the transcendentals are portable algorithms over the scalar float operators.
their surface is single-precision (f32): each widens to f64, evaluates in
double precision and narrows the result, so the f32 answer is accurate to
well under one f32 ulp.

Source: [`src/math/float.mach`](../../../src/math/float.mach)

| Functions | |
| :--- | :--- |
| [`sqrt_f32`](#sqrt_f32) | the square root of a value |
| [`sqrt_f64`](#sqrt_f64) | the square root of a value |
| [`floor_f32`](#floor_f32) | the greatest integer not above a value |
| [`floor_f64`](#floor_f64) | the greatest integer not above a value |
| [`ceil_f32`](#ceil_f32) | the least integer not below a value |
| [`ceil_f64`](#ceil_f64) | the least integer not below a value |
| [`trunc_f32`](#trunc_f32) | a value with its fraction dropped |
| [`trunc_f64`](#trunc_f64) | a value with its fraction dropped |
| [`round_even_f32`](#round_even_f32) | the nearest integer to a value, ties to even |
| [`round_even_f64`](#round_even_f64) | the nearest integer to a value, ties to even |
| [`abs_f32`](#abs_f32) | the magnitude of a value |
| [`abs_f64`](#abs_f64) | the magnitude of a value |
| [`copysign_f32`](#copysign_f32) | a value with the sign of another |
| [`copysign_f64`](#copysign_f64) | a value with the sign of another |
| [`fma_f32`](#fma_f32) | a fused multiply-add |
| [`fma_f64`](#fma_f64) | a fused multiply-add |
| [`minimum_f32`](#minimum_f32) | the lesser of two values, ieee 754 minimum |
| [`minimum_f64`](#minimum_f64) | the lesser of two values, ieee 754 minimum |
| [`maximum_f32`](#maximum_f32) | the greater of two values, ieee 754 maximum |
| [`maximum_f64`](#maximum_f64) | the greater of two values, ieee 754 maximum |
| [`minimum_number_f32`](#minimum_number_f32) | the lesser of two values, ieee 754 minimumNumber |
| [`minimum_number_f64`](#minimum_number_f64) | the lesser of two values, ieee 754 minimumNumber |
| [`maximum_number_f32`](#maximum_number_f32) | the greater of two values, ieee 754 maximumNumber |
| [`maximum_number_f64`](#maximum_number_f64) | the greater of two values, ieee 754 maximumNumber |
| [`rsqrt_f32`](#rsqrt_f32) | reciprocal square root of a positive scalar |
| [`sin_f32`](#sin_f32) | sine of an angle in radians |
| [`cos_f32`](#cos_f32) | cosine of an angle in radians |
| [`asin_f32`](#asin_f32) | arcsine of a value in [-1, 1] |
| [`acos_f32`](#acos_f32) | arccosine of a value in [-1, 1] |

---

## Functions

### sqrt_f32

```mach
#[intrinsic("mirl", "ir", "fsqrt")]
pub fun sqrt_f32(x: f32) f32
```

the square root of a value

the square root of a negative value is a nan, and of -0 is -0.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | sqrt(x) |

### sqrt_f64

```mach
#[intrinsic("mirl", "ir", "fsqrt")]
pub fun sqrt_f64(x: f64) f64
```

the square root of a value

the square root of a negative value is a nan, and of -0 is -0.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | sqrt(x) |

### floor_f32

```mach
#[intrinsic("mirl", "ir", "ffloor")]
pub fun floor_f32(x: f32) f32
```

the greatest integer not above a value

a zero result keeps the sign of x, and an infinity is itself and a nan gives a nan.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward negative infinity |

### floor_f64

```mach
#[intrinsic("mirl", "ir", "ffloor")]
pub fun floor_f64(x: f64) f64
```

the greatest integer not above a value

a zero result keeps the sign of x, and an infinity is itself and a nan gives a nan.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward negative infinity |

### ceil_f32

```mach
#[intrinsic("mirl", "ir", "fceil")]
pub fun ceil_f32(x: f32) f32
```

the least integer not below a value

a zero result keeps the sign of x, so ceil of -0.5 is -0, and an infinity is itself and a nan gives a nan.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward positive infinity |

### ceil_f64

```mach
#[intrinsic("mirl", "ir", "fceil")]
pub fun ceil_f64(x: f64) f64
```

the least integer not below a value

a zero result keeps the sign of x, so ceil of -0.5 is -0, and an infinity is itself and a nan gives a nan.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward positive infinity |

### trunc_f32

```mach
#[intrinsic("mirl", "ir", "fint")]
pub fun trunc_f32(x: f32) f32
```

a value with its fraction dropped

a zero result keeps the sign of x, and an infinity is itself and a nan gives a nan.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward zero |

### trunc_f64

```mach
#[intrinsic("mirl", "ir", "fint")]
pub fun trunc_f64(x: f64) f64
```

a value with its fraction dropped

a zero result keeps the sign of x, and an infinity is itself and a nan gives a nan.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward zero |

### round_even_f32

```mach
#[intrinsic("mirl", "ir", "fnearest")]
pub fun round_even_f32(x: f32) f32
```

the nearest integer to a value, ties to even

2.5 rounds to 2 and 3.5 to 4. a zero result keeps the sign of x, and an infinity is itself and a nan gives a nan.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded to the nearest integer, ties to even |

### round_even_f64

```mach
#[intrinsic("mirl", "ir", "fnearest")]
pub fun round_even_f64(x: f64) f64
```

the nearest integer to a value, ties to even

2.5 rounds to 2 and 3.5 to 4. a zero result keeps the sign of x, and an infinity is itself and a nan gives a nan.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded to the nearest integer, ties to even |

### abs_f32

```mach
#[intrinsic("mirl", "ir", "fabs")]
pub fun abs_f32(x: f32) f32
```

the magnitude of a value

the sign bit cleared and every other bit kept, a nan's payload included.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | \|x\| |

### abs_f64

```mach
#[intrinsic("mirl", "ir", "fabs")]
pub fun abs_f64(x: f64) f64
```

the magnitude of a value

the sign bit cleared and every other bit kept, a nan's payload included.

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | \|x\| |

### copysign_f32

```mach
#[intrinsic("mirl", "ir", "fcopysign")]
pub fun copysign_f32(x: f32, y: f32) f32
```

a value with the sign of another

the sign bit of y on every other bit of x, a nan's payload included.

| Parameter | |
| :--- | :--- |
| `x` | the magnitude |
| `y` | the sign |
| **returns** | \|x\| with the sign of y |

### copysign_f64

```mach
#[intrinsic("mirl", "ir", "fcopysign")]
pub fun copysign_f64(x: f64, y: f64) f64
```

a value with the sign of another

the sign bit of y on every other bit of x, a nan's payload included.

| Parameter | |
| :--- | :--- |
| `x` | the magnitude |
| `y` | the sign |
| **returns** | \|x\| with the sign of y |

### fma_f32

```mach
#[intrinsic("mirl", "ir", "fma")]
pub fun fma_f32(x: f32, y: f32, z: f32) f32
```

a fused multiply-add

x times y plus z, rounded once.

| Parameter | |
| :--- | :--- |
| `x` | first factor |
| `y` | second factor |
| `z` | addend |
| **returns** | x * y + z with one rounding |

### fma_f64

```mach
#[intrinsic("mirl", "ir", "fma")]
pub fun fma_f64(x: f64, y: f64, z: f64) f64
```

a fused multiply-add

x times y plus z, rounded once.

| Parameter | |
| :--- | :--- |
| `x` | first factor |
| `y` | second factor |
| `z` | addend |
| **returns** | x * y + z with one rounding |

### minimum_f32

```mach
#[intrinsic("mirl", "ir", "fmin")]
pub fun minimum_f32(x: f32, y: f32) f32
```

the lesser of two values, ieee 754 minimum

a nan when either is a nan, and -0 below +0.

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the lesser of x and y |

### minimum_f64

```mach
#[intrinsic("mirl", "ir", "fmin")]
pub fun minimum_f64(x: f64, y: f64) f64
```

the lesser of two values, ieee 754 minimum

a nan when either is a nan, and -0 below +0.

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the lesser of x and y |

### maximum_f32

```mach
#[intrinsic("mirl", "ir", "fmax")]
pub fun maximum_f32(x: f32, y: f32) f32
```

the greater of two values, ieee 754 maximum

a nan when either is a nan, and +0 above -0.

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the greater of x and y |

### maximum_f64

```mach
#[intrinsic("mirl", "ir", "fmax")]
pub fun maximum_f64(x: f64, y: f64) f64
```

the greater of two values, ieee 754 maximum

a nan when either is a nan, and +0 above -0.

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the greater of x and y |

### minimum_number_f32

```mach
#[intrinsic("mirl", "ir", "fminnum")]
pub fun minimum_number_f32(x: f32, y: f32) f32
```

the lesser of two values, ieee 754 minimumNumber

the other value when exactly one is a nan, a nan only when both are, and -0 below +0.

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the lesser of x and y, preferring a number to a nan |

### minimum_number_f64

```mach
#[intrinsic("mirl", "ir", "fminnum")]
pub fun minimum_number_f64(x: f64, y: f64) f64
```

the lesser of two values, ieee 754 minimumNumber

the other value when exactly one is a nan, a nan only when both are, and -0 below +0.

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the lesser of x and y, preferring a number to a nan |

### maximum_number_f32

```mach
#[intrinsic("mirl", "ir", "fmaxnum")]
pub fun maximum_number_f32(x: f32, y: f32) f32
```

the greater of two values, ieee 754 maximumNumber

the other value when exactly one is a nan, a nan only when both are, and +0 above -0.

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the greater of x and y, preferring a number to a nan |

### maximum_number_f64

```mach
#[intrinsic("mirl", "ir", "fmaxnum")]
pub fun maximum_number_f64(x: f64, y: f64) f64
```

the greater of two values, ieee 754 maximumNumber

the other value when exactly one is a nan, a nan only when both are, and +0 above -0.

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the greater of x and y, preferring a number to a nan |

### rsqrt_f32

```mach
pub fun rsqrt_f32(x: f32) f32
```

reciprocal square root of a positive scalar

| Parameter | |
| :--- | :--- |
| `x` | positive value |
| **returns** | 1 / sqrt(x), rounded twice |

### sin_f32

```mach
pub fun sin_f32(x: f32) f32
```

sine of an angle in radians

| Parameter | |
| :--- | :--- |
| `x` | angle in radians |
| **returns** | sin(x), or nan for an infinite or nan x |

### cos_f32

```mach
pub fun cos_f32(x: f32) f32
```

cosine of an angle in radians

| Parameter | |
| :--- | :--- |
| `x` | angle in radians |
| **returns** | cos(x), or nan for an infinite or nan x |

### asin_f32

```mach
pub fun asin_f32(x: f32) f32
```

arcsine of a value in [-1, 1]

| Parameter | |
| :--- | :--- |
| `x` | value in [-1, 1] |
| **returns** | asin(x) in [-pi/2, pi/2] |

### acos_f32

```mach
pub fun acos_f32(x: f32) f32
```

arccosine of a value in [-1, 1]

| Parameter | |
| :--- | :--- |
| `x` | value in [-1, 1] |
| **returns** | acos(x) in [0, pi] |

