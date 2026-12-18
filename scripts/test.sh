#!/usr/bin/env sh
# Runs every unit test from the repository root. Needs the `luau` CLI on PATH.
set -e
cd "$(dirname "$0")/.."
for t in tests/*_test.luau; do
	luau "$t"
done
echo "all tests passed"
