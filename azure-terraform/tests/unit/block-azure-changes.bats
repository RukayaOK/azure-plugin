HOOK="$BATS_TEST_DIRNAME/../../hooks/block-azure-changes.sh"

@test "G1 blocks make terra-apply" {
  run bash "$HOOK" <<< '{"tool_name":"Bash","tool_input":{"command":"make terra-apply ENV=dev"}}'
  [ "$status" -eq 2 ]
}

@test "G2 blocks terraform apply" {
  run bash "$HOOK" <<< '{"tool_name":"Bash","tool_input":{"command":"cd infra && terraform apply"}}'
  [ "$status" -eq 2 ]
}

@test "G3 blocks az group create" {
  run bash "$HOOK" <<< '{"tool_name":"Bash","tool_input":{"command":"az group create -n test -l uksouth"}}'
  [ "$status" -eq 2 ]
}

@test "G4 allows az group list" {
  run bash "$HOOK" <<< '{"tool_name":"Bash","tool_input":{"command":"az group list"}}'
  [ "$status" -eq 0 ]
}

@test "G5 allows the read-existing-azure script" {
  run bash "$HOOK" <<< '{"tool_name":"Bash","tool_input":{"command":"bash scripts/read-existing-azure.sh accounts"}}'
  [ "$status" -eq 0 ]
}

@test "G6 allows make terra-plan" {
  run bash "$HOOK" <<< '{"tool_name":"Bash","tool_input":{"command":"make terra-plan ENV=dev"}}'
  [ "$status" -eq 0 ]
}