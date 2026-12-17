#!/usr/bin/env bash
#
# "skip" lines should not be included in the test body

load bats-extra

@test "say one" {
  #[[ $BATS_RUN_SKIPPED == "true" ]] || skip
  run bash middle_fails.sh one
  assert_success
  assert_output "one"
}

@test "say two" {
  [[ $BATS_RUN_SKIPPED == "true" ]] || skip
  run bash middle_fails.sh two
  assert_success
  assert_output "two"
}

@test "say three" {
  [[ $BATS_RUN_SKIPPED == "true" ]] || skip
  run bash middle_fails.sh three
  assert_success
  assert_output "three"
}
