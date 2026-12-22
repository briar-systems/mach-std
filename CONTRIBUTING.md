# Contributing

Bug reports and feature requests are welcome as GitHub issues. To contribute code, fork the repository and open a pull request against `main`. Pull requests squash merge, so the pull request title is the conventional commit.

## Versioning

Releases follow [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html).

The public API is every public declaration in the shipped modules under `src`. That covers their signatures, the type layouts they expose, and their documented behaviour, ownership, lifetimes and error contracts on supported targets. Test-only modules and private implementation helpers are not part of it.

- An incompatible public API change increments the major version.
- A compatible addition or public API deprecation increments the minor version.
- A compatible bug fix increments the patch version.

A published version's source and tag are immutable, and a release tag must sit on `main` and match `mach.toml`. Each release documents the compiler and targets it supports. A change that invalidates an existing supported combination needs a major release. Version compatibility never silently moves an application's dependency pin.

## Naming

A record field that holds a function for callers to invoke is named `fn_<action>`: `Allocator.fn_allocate`, `Writer.fn_write`, `Hasher.fn_update`, `MapBy.fn_hash`. When the record also carries the context those functions take, that field is `ctx`, and a caller reaches the function as `w.fn_write(w.ctx, ...)`.

## Compiler and CI

CI installs a mach release `[project].mach` in `mach.toml` accepts and runs `mach fmt --check .`, a check that `doc/` is what `mach doc .` writes, and `mach test . --all` on linux. A release tag runs `.github/workflows/cd.yml`, which tests every host std ships to and publishes the release. std and compiler version numbers are independent.

`doc/std` is the API reference `mach doc .` writes, with the version of `mach.toml` in it. Regenerate it and commit it with every change to a public declaration, to its documentation or to the version.

## Tests

`mach test .` runs the tests of every module the library reaches. `mach test . -a tests` runs the rest, from the modules `src/lib/tests.mach` reaches. `mach test . --all` runs both. A new module that holds tests and that the library does not reach on some target goes in `src/lib/tests.mach`. `test/selections/verify.sh` fails until it does.

The suites under `test/` run locally, not in CI. `python3 test/run.py <mach>` runs every one the host can and lists what it skipped and why, and naming suites after the compiler runs only those. Run it before tagging a release, on each host at hand. A new suite takes a row in `test/run.py`, which fails until it has one.
