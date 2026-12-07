#!/usr/bin/env bats

@test "say hello" {
  run bash shellcheck_warnings.sh
  [ "$status" -eq 0 ]
  [ "$output" == "Hello, World!" ]
}

@test "say hello to a name" {
  name=Alice
  run bash shellcheck_warnings.sh $name
  [ "$status" -eq 0 ]
  [ "$output" == "Hello, Alice!" ]
}
