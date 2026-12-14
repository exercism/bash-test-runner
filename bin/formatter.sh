#!/usr/bin/env bash
# A bats formatter that passes the "extended TAP" stream through unchanged.
#
# Unlike `bats --tap`, this stream has a "begin <number> <name>" line before
# each test, which lets run.sh tell apart a test's own output (written to
# file descriptor 3) from the diagnostics of the previous test.
#
# `--formatter "$(command -v cat)"` does not work: bats passes arguments to a
# custom formatter (`--dummy-flag` if it has none), and cat rejects them.
exec cat
