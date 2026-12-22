#!/usr/bin/env bats
# Unit tests for write-env-file.sh. A fake az stands in for Azure, so no sign-in is needed.

SCRIPT="$BATS_TEST_DIRNAME/../../skills/3-gather-requirements/scripts/write-env-file.sh"

setup() {
  cd "$BATS_TEST_TMPDIR"
  # The fake az answers the script's two questions: how many subscriptions have this name, and the ID.
  mkdir -p bin
  cat > bin/az <<'FAKE'
#!/bin/bash
case "$*" in
  *length*) echo "${FAKE_COUNT:-1}" ;;
  *) echo "00000000-0000-0000-0000-00000000abcd" ;;
esac
FAKE
  chmod +x bin/az
  PATH="$BATS_TEST_TMPDIR/bin:$PATH"
  printf 'export LOCATION=\nexport ARM_SUBSCRIPTION_ID=\nexport BACKEND_RESOURCE_GROUP=\n' > env.example.sh
}

@test "writes the env file with the region and subscription" {
  run "$SCRIPT" dev uksouth "My dev"
  [ "$status" -eq 0 ]
  grep -qx 'export LOCATION=uksouth' env.dev.sh
  grep -qx 'export ARM_SUBSCRIPTION_ID=00000000-0000-0000-0000-00000000abcd' env.dev.sh
  grep -qx 'export BACKEND_RESOURCE_GROUP=' env.dev.sh
}

@test "never prints the subscription ID" {
  run "$SCRIPT" dev uksouth "My dev"
  [[ "$output" == *'"My dev"'* ]]
  [[ "$output" != *abcd* ]]
}

@test "leaves an existing env file as it is" {
  echo "mine" > env.dev.sh
  run "$SCRIPT" dev uksouth "My dev"
  [ "$status" -eq 0 ]
  [[ "$output" == "Left as it is"* ]]
  [ "$(cat env.dev.sh)" = "mine" ]
}

@test "stops on a name with an apostrophe" {
  run "$SCRIPT" dev uksouth "Rukaya's dev"
  [ "$status" -eq 1 ]
  [[ "$output" == *"aren't supported"* ]]
  [ ! -e env.dev.sh ]
}

@test "stops when no subscription has the name" {
  FAKE_COUNT=0 run "$SCRIPT" dev uksouth "Wrong name"
  [ "$status" -eq 1 ]
  [ ! -e env.dev.sh ]
}

@test "stops when two subscriptions have the name" {
  FAKE_COUNT=2 run "$SCRIPT" dev uksouth "My dev"
  [ "$status" -eq 1 ]
  [[ "$output" == *"Rename one"* ]]
  [ ! -e env.dev.sh ]
}

@test "stops when env.example.sh is missing" {
  rm env.example.sh
  run "$SCRIPT" dev uksouth "My dev"
  [ "$status" -eq 1 ]
  [[ "$output" == *"Run setup-project first"* ]]
}
