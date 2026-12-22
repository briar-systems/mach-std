#!/usr/bin/env python3
# runs every suite under test/ that this host can and reports what it skipped
#
# usage: run.py <mach> [suite...]
#
# a suite is a directory beside this file with one row in SUITES. a directory
# without a row fails the run, so a new suite cannot be left out unnoticed.

import os
import platform
import shutil
import signal
import subprocess
import sys
import tomllib
from dataclasses import dataclass
from pathlib import Path

TEST = Path(__file__).resolve().parent
ROOT = TEST.parent
PROFILES = ("debug", "release")
LEG_TIMEOUT = 1800
# directories under test/ that hold no suite
SUPPORT = {"lib", "__pycache__"}


@dataclass(frozen=True)
class Host:
    sys: str
    arch: str

    @property
    def name(self):
        return f"{self.sys}-{self.arch}"

    # the manifest target names that build natively here
    @property
    def targets(self):
        return (self.name, "linux") if self.name == "linux-x86_64" else (self.name,)


@dataclass(frozen=True)
class Suite:
    """
    one suite and what a host needs to run it
    ---
    name: the directory under test/
    legs: the commands to run, built from the host, the compiler and the native target
    tools: the programs the suite calls, each needed on PATH
    hosts: the hosts it runs on, or empty to take them from the targets its mach.toml declares
    note: what a pass on this host leaves unproven, or None
    """
    name: str
    legs: object
    tools: tuple = ()
    hosts: tuple = ()
    note: object = None

    def target(self, host):
        manifest = TEST / self.name / "mach.toml"
        if not manifest.is_file():
            return None
        declared = tomllib.loads(manifest.read_text()).get("target", {})
        return next((target for target in host.targets if target in declared), None)


# a suite's verify.sh under the bash on PATH. it is resolved here because windows
# looks in System32 before PATH for a bare name
def script(name, *args):
    return [shutil.which("bash"), str(TEST / name / "verify.sh"), *args]


# verify.sh taking no argument, the compiler, or the compiler and a target
def bare(name, **needs):
    return Suite(name, lambda host, mach, target: [script(name)], **needs)


def with_mach(name, **needs):
    return Suite(name, lambda host, mach, target: [script(name, mach)], **needs)


def with_target(name, **needs):
    return Suite(name, lambda host, mach, target: [script(name, mach, target)], **needs)


# a native darwin fixture, once a profile
def fixture(name):
    def legs(host, mach, target):
        return [[sys.executable, str(TEST / name / "verify.py"), mach, target, profile] for profile in PROFILES]
    return Suite(name, legs, tools=("xcrun",))


def async_local_legs(host, mach, target):
    project = str(TEST / "async-local")
    profile = ["--profile", "windows-opt0"] if host.sys == "windows" else []
    return [[mach, "dep", "pull", project, "--quiet"], [mach, "test", project, *profile]]


# the darwin probe runs on darwin and only cross-builds anywhere else
def darwin_legs(host, mach, target):
    if host.sys == "darwin":
        return [script("darwin", mach, host.name)]
    return [script("darwin", mach, f"darwin-{arch}", "--build-only") for arch in ("aarch64", "x86_64")]


def darwin_note(host):
    return None if host.sys == "darwin" else "cross-built only, not executed"


LINUX = ("linux-x86_64", "linux-aarch64", "linux-riscv64")
POSIX = LINUX + ("darwin-x86_64", "darwin-aarch64")
ANY = POSIX + ("windows-x86_64", "windows-aarch64")

SUITES = (
    Suite("async-local", async_local_legs),
    with_mach("backends", tools=("llvm-nm", "llvm-readobj", "llvm-objdump"), hosts=POSIX),
    with_mach("bare-vector", hosts=("linux-x86_64",),
              tools=("qemu-system-riscv64", "qemu-system-riscv32", "qemu-system-x86_64", "as", "ld", "readelf")),
    fixture("cpu-darwin"),
    with_target("cpu-features"),
    Suite("darwin", darwin_legs, hosts=ANY, note=darwin_note),
    with_mach("deadline"),
    with_mach("derive"),
    fixture("directory-darwin"),
    with_target("dit"),
    fixture("entropy-darwin"),
    fixture("events-darwin"),
    with_target("foreground", tools=("python3",)),
    with_mach("freestanding", tools=("xargs", "nproc"), hosts=LINUX),
    with_mach("heap-cache"),
    with_target("process-status", tools=(os.environ.get("CC", "cc"),)),
    with_target("relro", tools=("python3",)),
    bare("secret", hosts=ANY),
    with_mach("selections", tools=("python3",), hosts=ANY),
    with_target("sigpipe"),
    fixture("socket-darwin"),
    with_target("stack-guard"),
    with_target("symlink"),
    fixture("terminal-darwin"),
    with_target("terminate-child"),
    with_target("thread-pointer", tools=(os.environ.get("CC", "cc"),)),
    with_target("thread-resources"),
    fixture("vm-darwin"),
)


def this_host():
    arches = {"x86_64": "x86_64", "amd64": "x86_64", "aarch64": "aarch64", "arm64": "aarch64", "riscv64": "riscv64"}
    machine = platform.machine().lower()
    return Host(platform.system().lower(), arches.get(machine, machine))


# why this host cannot run the suite, or None
def refusal(suite, host):
    if suite.hosts:
        if host.name not in suite.hosts:
            return f"does not run on {host.name}"
    elif suite.target(host) is None:
        return f"declares no target for {host.name}"
    missing = [tool for tool in ("bash", *suite.tools) if shutil.which(tool) is None]
    return f"needs {', '.join(missing)}" if missing else None


# run one leg in its own process group, so a timeout takes its children with it
def run_leg(command):
    print(f"$ {' '.join(command)}", flush=True)
    process = subprocess.Popen(command, cwd=ROOT, start_new_session=os.name == "posix")
    try:
        return process.wait(timeout=LEG_TIMEOUT)
    except subprocess.TimeoutExpired:
        print(f"FAIL: no answer after {LEG_TIMEOUT}s", flush=True)
        return None
    finally:
        if process.poll() is None:
            if os.name == "posix":
                os.killpg(process.pid, signal.SIGKILL)
            else:
                process.kill()
            process.wait()


def main(argv):
    if len(argv) < 2:
        print(f"usage: {argv[0]} <mach> [suite...]", file=sys.stderr)
        return 2
    # every suite changes directory, so the compiler is named by an absolute path
    found = shutil.which(argv[1])
    if found is None:
        print(f"FAIL: no compiler at {argv[1]}", file=sys.stderr)
        return 2
    mach = str(Path(found).resolve())

    rows = {suite.name: suite for suite in SUITES}
    present = {path.name for path in TEST.iterdir() if path.is_dir()} - SUPPORT
    if present != set(rows):
        print(f"FAIL: suites without a row: {sorted(present - set(rows))}, "
              f"rows without a suite: {sorted(set(rows) - present)}", file=sys.stderr)
        return 2
    unknown = [name for name in argv[2:] if name not in rows]
    if unknown:
        print(f"FAIL: no suite named {', '.join(unknown)}", file=sys.stderr)
        return 2

    # run each selected suite through all its legs
    host = this_host()
    passed, failed, skipped = [], [], []
    for name in argv[2:] or rows:
        suite = rows[name]
        reason = refusal(suite, host)
        if reason:
            skipped.append(f"{name}: {reason}")
            continue
        print(f"== {name}", flush=True)
        codes = [run_leg(command) for command in suite.legs(host, mach, suite.target(host))]
        note = suite.note(host) if suite.note else None
        if any(code != 0 for code in codes):
            failed.append(name)
        else:
            passed.append(f"{name}: {note}" if note else name)

    print(f"\n{len(passed)} passed, {len(failed)} failed, {len(skipped)} skipped on {host.name}")
    for label, names in (("pass", passed), ("FAIL", failed), ("skip", skipped)):
        for entry in names:
            print(f"  {label}  {entry}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
