#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export MAGE_TEST_DATA="$(mktemp -d)"
export XDG_DATA_HOME="$MAGE_TEST_DATA"
timeout 45 godot --headless --script res://tests/climb.gd >"$MAGE_TEST_DATA/test.log" 2>&1 || {
    cat "$MAGE_TEST_DATA/test.log"
    exit 1
}
cat "$MAGE_TEST_DATA/test.log"
grep -q '^PASS climb' "$MAGE_TEST_DATA/test.log"
! grep -q ERROR "$MAGE_TEST_DATA/test.log"
