[std](../README.md) / [simd](README.md) / **floats**

# std.simd.floats

lanewise float math over the 128-bit float vector types, f32x4 and f64x2

each is the scalar operation of `std.math.float` on every lane: mirl's own
operation, declared as `#[intrinsic("mirl", "ir", ...)]`. a target whose
vector unit computes it packs it, and any other takes it lane by lane, which
each declaration expects. a `simd = "require"` build refuses that expansion,
so there each function exists only where `std.simd.unit` says it packs.

Source: [`src/simd/floats.mach`](../../../src/simd/floats.mach)

| Functions | |
| :--- | :--- |
| [`sqrt_f32x4`](#sqrt_f32x4) | the square root of each lane |
| [`sqrt_f64x2`](#sqrt_f64x2) | the square root of each lane |
| [`abs_f32x4`](#abs_f32x4) | the magnitude of each lane |
| [`abs_f64x2`](#abs_f64x2) | the magnitude of each lane |
| [`copysign_f32x4`](#copysign_f32x4) | each lane with the sign of another |
| [`copysign_f64x2`](#copysign_f64x2) | each lane with the sign of another |
| [`minimum_number_f32x4`](#minimum_number_f32x4) | the lesser of two lanes, ieee 754 minimumNumber |
| [`minimum_number_f64x2`](#minimum_number_f64x2) | the lesser of two lanes, ieee 754 minimumNumber |
| [`maximum_number_f32x4`](#maximum_number_f32x4) | the greater of two lanes, ieee 754 maximumNumber |
| [`maximum_number_f64x2`](#maximum_number_f64x2) | the greater of two lanes, ieee 754 maximumNumber |
| [`floor_f32x4`](#floor_f32x4) | the greatest integer not above each lane |
| [`floor_f64x2`](#floor_f64x2) | the greatest integer not above each lane |
| [`ceil_f32x4`](#ceil_f32x4) | the least integer not below each lane |
| [`ceil_f64x2`](#ceil_f64x2) | the least integer not below each lane |
| [`trunc_f32x4`](#trunc_f32x4) | each lane with its fraction dropped |
| [`trunc_f64x2`](#trunc_f64x2) | each lane with its fraction dropped |
| [`round_even_f32x4`](#round_even_f32x4) | the nearest integer to each lane, ties to even |
| [`round_even_f64x2`](#round_even_f64x2) | the nearest integer to each lane, ties to even |
| [`fma_f32x4`](#fma_f32x4) | a fused multiply-add |
| [`fma_f64x2`](#fma_f64x2) | a fused multiply-add |
| [`minimum_f32x4`](#minimum_f32x4) | the lesser of two lanes, ieee 754 minimum |
| [`minimum_f64x2`](#minimum_f64x2) | the lesser of two lanes, ieee 754 minimum |
| [`maximum_f32x4`](#maximum_f32x4) | the greater of two lanes, ieee 754 maximum |
| [`maximum_f64x2`](#maximum_f64x2) | the greater of two lanes, ieee 754 maximum |

---

## Functions

### sqrt_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.LANES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fsqrt")]
pub fun sqrt_f32x4(x: f32x4) f32x4
```

the square root of each lane

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | sqrt(x) |

### sqrt_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.LANES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fsqrt")]
pub fun sqrt_f64x2(x: f64x2) f64x2
```

the square root of each lane

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | sqrt(x) |

### abs_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.LANES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fabs")]
pub fun abs_f32x4(x: f32x4) f32x4
```

the magnitude of each lane

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | \|x\| |

### abs_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.LANES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fabs")]
pub fun abs_f64x2(x: f64x2) f64x2
```

the magnitude of each lane

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | \|x\| |

### copysign_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.LANES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fcopysign")]
pub fun copysign_f32x4(x: f32x4, y: f32x4) f32x4
```

each lane with the sign of another

| Parameter | |
| :--- | :--- |
| `x` | the magnitude |
| `y` | the sign |
| **returns** | \|x\| with the sign of y |

### copysign_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.LANES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fcopysign")]
pub fun copysign_f64x2(x: f64x2, y: f64x2) f64x2
```

each lane with the sign of another

| Parameter | |
| :--- | :--- |
| `x` | the magnitude |
| `y` | the sign |
| **returns** | \|x\| with the sign of y |

### minimum_number_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.LANES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fminnum")]
pub fun minimum_number_f32x4(x: f32x4, y: f32x4) f32x4
```

the lesser of two lanes, ieee 754 minimumNumber

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the lesser of x and y, preferring a number to a nan |

### minimum_number_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.LANES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fminnum")]
pub fun minimum_number_f64x2(x: f64x2, y: f64x2) f64x2
```

the lesser of two lanes, ieee 754 minimumNumber

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the lesser of x and y, preferring a number to a nan |

### maximum_number_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.LANES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fmaxnum")]
pub fun maximum_number_f32x4(x: f32x4, y: f32x4) f32x4
```

the greater of two lanes, ieee 754 maximumNumber

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the greater of x and y, preferring a number to a nan |

### maximum_number_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.LANES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fmaxnum")]
pub fun maximum_number_f64x2(x: f64x2, y: f64x2) f64x2
```

the greater of two lanes, ieee 754 maximumNumber

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the greater of x and y, preferring a number to a nan |

### floor_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ROUNDS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "ffloor")]
pub fun floor_f32x4(x: f32x4) f32x4
```

the greatest integer not above each lane

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward negative infinity |

### floor_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ROUNDS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "ffloor")]
pub fun floor_f64x2(x: f64x2) f64x2
```

the greatest integer not above each lane

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward negative infinity |

### ceil_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ROUNDS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fceil")]
pub fun ceil_f32x4(x: f32x4) f32x4
```

the least integer not below each lane

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward positive infinity |

### ceil_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ROUNDS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fceil")]
pub fun ceil_f64x2(x: f64x2) f64x2
```

the least integer not below each lane

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward positive infinity |

### trunc_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ROUNDS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fint")]
pub fun trunc_f32x4(x: f32x4) f32x4
```

each lane with its fraction dropped

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward zero |

### trunc_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ROUNDS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fint")]
pub fun trunc_f64x2(x: f64x2) f64x2
```

each lane with its fraction dropped

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded toward zero |

### round_even_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ROUNDS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fnearest")]
pub fun round_even_f32x4(x: f32x4) f32x4
```

the nearest integer to each lane, ties to even

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded to the nearest integer, ties to even |

### round_even_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ROUNDS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fnearest")]
pub fun round_even_f64x2(x: f64x2) f64x2
```

the nearest integer to each lane, ties to even

| Parameter | |
| :--- | :--- |
| `x` | value |
| **returns** | x rounded to the nearest integer, ties to even |

### fma_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.FUSES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fma")]
pub fun fma_f32x4(x: f32x4, y: f32x4, z: f32x4) f32x4
```

a fused multiply-add

| Parameter | |
| :--- | :--- |
| `x` | first factor |
| `y` | second factor |
| `z` | addend |
| **returns** | x * y + z with one rounding |

### fma_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.FUSES`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fma")]
pub fun fma_f64x2(x: f64x2, y: f64x2, z: f64x2) f64x2
```

a fused multiply-add

| Parameter | |
| :--- | :--- |
| `x` | first factor |
| `y` | second factor |
| `z` | addend |
| **returns** | x * y + z with one rounding |

### minimum_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ORDERS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fmin")]
pub fun minimum_f32x4(x: f32x4, y: f32x4) f32x4
```

the lesser of two lanes, ieee 754 minimum

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the lesser of x and y |

### minimum_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ORDERS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fmin")]
pub fun minimum_f64x2(x: f64x2, y: f64x2) f64x2
```

the lesser of two lanes, ieee 754 minimum

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the lesser of x and y |

### maximum_f32x4

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ORDERS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fmax")]
pub fun maximum_f32x4(x: f32x4, y: f32x4) f32x4
```

the greater of two lanes, ieee 754 maximum

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the greater of x and y |

### maximum_f64x2

Only where `$mach.build.simd == $mach.simd.scalarize || unit.ORDERS`.

```mach
#[expect("vector.scalarize")]
#[intrinsic("mirl", "ir", "fmax")]
pub fun maximum_f64x2(x: f64x2, y: f64x2) f64x2
```

the greater of two lanes, ieee 754 maximum

| Parameter | |
| :--- | :--- |
| `x` | first value |
| `y` | second value |
| **returns** | the greater of x and y |

