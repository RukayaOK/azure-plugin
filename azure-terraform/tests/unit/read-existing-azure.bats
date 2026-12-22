# Tests for skills/2-read-existing-azure/scripts/read-existing-azure.sh
# A fake az that is never signed in stands in for the real one, so nothing touches Azure.

SCRIPT="$BATS_TEST_DIRNAME/../../skills/2-read-existing-azure/scripts/read-existing-azure.sh"

setup() {
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  printf '#!/bin/bash\necho "ERROR: Please run az login to setup account." >&2\nexit 1\n' > "$BATS_TEST_TMPDIR/bin/az"
  chmod +x "$BATS_TEST_TMPDIR/bin/az"
  PATH="$BATS_TEST_TMPDIR/bin:$PATH"
  OUT="$BATS_TEST_TMPDIR/existing.yaml"
}

@test "D5 signed out on a rerun: old file kept, fix shown, non-zero exit" {
  echo "estate: existing" > "$OUT"
  run bash "$SCRIPT" write "$OUT" "dev-sub-1"
  [ "$status" -ne 0 ]
  [ "$(cat "$OUT")" = "estate: existing" ]
  [[ "$output" == *"az login"* ]]
}
