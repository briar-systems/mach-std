[std](../README.md) / [terminal](README.md) / **size**

# std.terminal.size

the terminal's size in character cells, shared by std.terminal and its backends

lives in its own module so the outcome tags in std.terminal.error and the
per-os backends name one record without a circular import.

Source: [`src/terminal/size.mach`](../../../src/terminal/size.mach)

| Type | | |
| :--- | :--- | :--- |
| [`Size`](#size) | `rec` | a terminal's visible size in character cells |

---

## Types

### Size

```mach
pub rec Size {
    cols: u16;
    rows: u16;
}
```

a terminal's visible size in character cells

| Field | Type | |
| :--- | :--- | :--- |
| `cols` | `u16` | columns, cells across |
| `rows` | `u16` | rows, cells down |

