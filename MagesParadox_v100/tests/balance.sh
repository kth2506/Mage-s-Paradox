#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export MAGE_TEST_DATA="$(mktemp -d)"
export XDG_DATA_HOME="$MAGE_TEST_DATA"
timeout 180 godot --headless --script res://tests/balance.gd >"$MAGE_TEST_DATA/results" 2>&1 || { head -30 "$MAGE_TEST_DATA/results"; exit 1; }
cat "$MAGE_TEST_DATA/results"
grep -q '^PASS balance' "$MAGE_TEST_DATA/results"
! grep -q ERROR "$MAGE_TEST_DATA/results"
