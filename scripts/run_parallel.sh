#!/usr/bin/env bash
# run_parallel.sh — Run the same suite on Android and iOS simultaneously.
# Requires both an Android emulator and iOS simulator already running.
# Usage: ./scripts/run_parallel.sh [suite] [environment]

set -euo pipefail

SUITE="${1:-smoke}"
ENVIRONMENT="${2:-qa}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Running $SUITE suite on both platforms in parallel..."

bash "$SCRIPT_DIR/run_tests.sh" "$SUITE" "$ENVIRONMENT" "android" &
ANDROID_PID=$!

bash "$SCRIPT_DIR/run_tests.sh" "$SUITE" "$ENVIRONMENT" "ios" &
IOS_PID=$!

ANDROID_EXIT=0
IOS_EXIT=0

wait "$ANDROID_PID" || ANDROID_EXIT=$?
wait "$IOS_PID"     || IOS_EXIT=$?

echo ""
echo "========================================"
echo "  Parallel Run Results"
echo "  Android: $([ $ANDROID_EXIT -eq 0 ] && echo PASSED || echo FAILED)"
echo "  iOS:     $([ $IOS_EXIT     -eq 0 ] && echo PASSED || echo FAILED)"
echo "========================================"

[ $ANDROID_EXIT -eq 0 ] && [ $IOS_EXIT -eq 0 ]
