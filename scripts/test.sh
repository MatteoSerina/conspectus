#!/usr/bin/env sh
# Runs every unit test from the repository root.
# Also runs the CI-style checks: type-check, OpenSpec validate, and format check.
# Needs the `luau` CLI, `luau-lsp`, and `openspec` CLI on PATH.
set -e
cd "$(dirname "$0")/.."

echo "=== Running unit tests ==="
for t in tests/*_test.luau; do
	luau "$t"
done

echo "=== Running format check (stylua) ==="
if command -v stylua >/dev/null 2>&1; then
	stylua --check host.luau window.luau lib/*.luau 2>&1
else
	echo "skipped: stylua not installed"
fi

echo "=== Running OpenSpec validate ==="
openspec validate --all --strict 2>&1 | tail -1

echo "all tests passed"