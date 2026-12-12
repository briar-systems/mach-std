[std](../../README.md) / [math](../README.md) / **ieee**

# std.math.ieee

ieee 754 binary interchange formats as data

every float conversion in std (std.text.parse and std.format) reads its width
from a Format row rather than from code: one exact decimal parse, one hex
parse, one shortest writer and one fixed-precision writer serve every row, so a
further binary format (bfloat16, binary128) is one more row. a value travels as
its bit pattern in the low end of a u128, wide enough for any row up to
binary128. everything rounding and the subnormal range need is derived from
the three fields here.

rows within binary64's precision and range convert first by unrounded scaling
(std.math.ieee.scale), which decides nearly every input with a few 64-bit
multiplies, and fall back to the exact conversions for the rest.

the exact conversions hold their intermediates in std.math.bignum.nat numbers
over storage the caller sizes from the row: bignum_limbs gives the limbs one
number of a row needs and max_sig_digits the digits a row can decide, so each
width pays only for its own need. an array length cannot call them, so a
row's sizes (F64_LIMBS and the like) spell the same arithmetic over the row's
fields, for storage declared on the stack.

The directory's root module is [`std.math.ieee`](../ieee.md).

| Module | |
| :--- | :--- |
| [`scale`](scale.md) | fast correctly rounded float conversions by unrounded scaling |

