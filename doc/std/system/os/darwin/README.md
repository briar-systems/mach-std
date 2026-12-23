[std](../../../README.md) / [system](../../README.md) / [os](../README.md) / **darwin**

# std.system.os.darwin

darwin OS interface

forwards the complete surface from std.system.os.darwin.shared, which serves
every architecture. consumers who need darwin-specific functionality import
this module directly rather than going through std.system.os.

The directory's root module is [`std.system.os.darwin`](../darwin.md).

| Module | |
| :--- | :--- |
| [`libsystem`](libsystem.md) | libSystem imports for the darwin backend |
| [`shared`](shared.md) | every darwin OS primitive, for every architecture |

