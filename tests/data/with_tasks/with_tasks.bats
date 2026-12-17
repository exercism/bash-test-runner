#!/usr/bin/env bats
load bats-extra

# bats test_tags=task:1
say_one() { # @test
  [[ $BATS_RUN_SKIPPED == "true" ]] || skip
  run bash with_tasks.sh one
  assert_success
  assert_output "one"
}

# bats test_tags=task:1
say_two() { # @test
  [[ $BATS_RUN_SKIPPED == "true" ]] || skip
  run bash with_tasks.sh two
  assert_success
  assert_output "two"
}

# bats test_tags=task:2
say_three() { # @test
  [[ $BATS_RUN_SKIPPED == "true" ]] || skip
  run bash with_tasks.sh three
  assert_success
  assert_output "three"
}

# no tags
say_four() { # @test
  run bash with_tasks.sh two
  assert_output "two"
}
