#!/usr/bin/env python3
# runs the foreground probe on a terminal of its own and checks who read each line
#
# usage: drive.py <probe>

import os
import pty
import select
import signal
import sys
import time

LIMIT = 20


def main():
    probe = sys.argv[1]
    pid, tty = pty.fork()
    if pid == 0:
        os.execv(probe, [probe])

    # each line waits in the terminal's queue for whichever process may read it
    os.write(tty, b"one\n")
    seen = b""
    sent = False
    deadline = time.monotonic() + LIMIT
    while time.monotonic() < deadline and b"parent:two" not in seen:
        if not sent and b"child:one" in seen:
            os.write(tty, b"two\n")
            sent = True
        if select.select([tty], [], [], 0.1)[0]:
            try:
                seen += os.read(tty, 4096)
            except OSError:
                break
    if b"child:one" not in seen or b"parent:two" not in seen:
        os.kill(pid, signal.SIGKILL)
        os.waitpid(pid, 0)
        sys.exit(f"FAIL: the terminal showed {seen!r}")

    code = os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1])
    if code != 0:
        sys.exit(f"FAIL: the probe ended with {code}")
    print("OK: the child read the terminal, and the parent after it")


main()
