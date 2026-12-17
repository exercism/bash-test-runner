#!/usr/bin/env bats
load bats-extra

@test "solution prints to fd 3" {
    run bash with_output.sh
    assert_success
    assert_output "Hello, World!"
}

@test "failing test with output" {
    echo "first line" >&3
    echo "# looks like a diagnostic" >&3
    false
}

@test "output of a test that follows a failure" {
    echo "# also looks like a diagnostic" >&3
    echo "ok 3 not the result line" >&3
}

@test "output without a trailing newline" {
    printf 'no newline' >&3
}

@test "long output is truncated" {
    printf '%0600d\n' 0 >&3
}

@test "no output" {
    true
}
