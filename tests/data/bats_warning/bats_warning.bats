#!/usr/bin/env bats
load bats-extra

@test "command not found triggers BW01" {
    run bash bats_warning.sh
    assert_success
    assert_output "Hello, World!"
}

@test "second test still runs" {
    run true
    assert_success
}
