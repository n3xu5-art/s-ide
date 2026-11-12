# S.I.D.E. gate. Run from the repo root: `just check`.
#
# Stdlib only. Nothing here installs packages, touches the network, starts a
# server or the GUI, or needs root or a key. It writes only git-ignored files
# (__pycache__/, .nodegraph.json, logs/) and one file under .git/.

set shell := ["bash", "-euo", "pipefail", "-c"]

default: check

# The gate. Passes on the tree as it is today, and leaves `git status` and the
# tracked-file diff exactly as it found them (see `snapshot` and `unchanged`).
check: snapshot test self-check compile unchanged

# Record `git status` and the tracked-file diff before anything runs. Stored in
# .git/, so it does not show up in the tree.
snapshot:
    #!/usr/bin/env bash
    set -euo pipefail
    { git status --porcelain=v1 --untracked-files=all; git diff --no-ext-diff; } \
        | sha256sum | cut -d' ' -f1 > .git/sside-gate.before

# Unit tests, the same invocation CI and `self-check` use. No test fails today
# (141 run), so the exit code is the gate. If a failure has to be recorded as
# known, add a ratchet like littlebrother's: a baseline list of test names here,
# failing only on a name that is not on it.
test:
    python3 test/test_suite.py -q

# `self-check` runs the unit tests again, then parses the project and runs the
# doc audit. The doc audit reports missing, stale and empty READMEs; those are
# non-fatal in `self-check` and are not gated here. The gate requires exit 0 and
# the summary line.
self-check:
    #!/usr/bin/env bash
    set -euo pipefail
    out=$(python3 main.py self-check . 2>&1) || {
        echo "$out" | tail -40; echo "FAIL: self-check exited non-zero"; exit 1; }
    echo "$out" | tail -3
    echo "$out" | grep -q 'SUMMARY: ALL CHECKS PASSED' || {
        echo "FAIL: self-check did not report ALL CHECKS PASSED"; exit 1; }

# Byte-compile every tracked .py file (untracked files are not checked).
# py_compile writes __pycache__/ directories, which are git-ignored.
compile:
    #!/usr/bin/env bash
    set -euo pipefail
    git ls-files -z -- '*.py' | xargs -0 python3 -m py_compile

# Fail if the gate changed `git status` or the tracked-file diff. This does not
# restore anything: plans.graph.json has someone else's uncommitted work in it,
# so a gate that rewrote it would need to stop and report, not `git checkout`.
unchanged:
    #!/usr/bin/env bash
    set -euo pipefail
    now=$({ git status --porcelain=v1 --untracked-files=all; git diff --no-ext-diff; } \
        | sha256sum | cut -d' ' -f1)
    if [ "$now" != "$(cat .git/sside-gate.before)" ]; then
        echo "FAIL: the gate changed git status or the tracked diff:"
        git status --short
        exit 1
    fi
