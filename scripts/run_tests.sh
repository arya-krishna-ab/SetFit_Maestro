#!/usr/bin/env bash
# run_tests.sh — Run Maestro tests locally or in CI.
# Usage: ./scripts/run_tests.sh [suite] [environment] [platform]
#   suite:       smoke | sanity | regression (default: smoke)
#   environment: qa | uat | prod             (default: qa)
#   platform:    android | ios               (default: android)
#
# Examples:
#   ./scripts/run_tests.sh
#   ./scripts/run_tests.sh regression qa android
#   ./scripts/run_tests.sh smoke uat ios

set -euo pipefail

SUITE="${1:-smoke}"
ENVIRONMENT="${2:-qa}"
PLATFORM="${3:-android}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAESTRO_ROOT="$(dirname "$SCRIPT_DIR")"
ENV_FILE="$MAESTRO_ROOT/.env.${ENVIRONMENT}"
REPORT_DIR="$MAESTRO_ROOT/reports"
SCREENSHOT_DIR="$MAESTRO_ROOT/screenshots"

# ── Validate inputs ──────────────────────────────────────────────────────────
if [[ ! "$SUITE" =~ ^(smoke|sanity|regression)$ ]]; then
    echo "ERROR: suite must be smoke|sanity|regression" >&2; exit 1
fi
if [[ ! "$ENVIRONMENT" =~ ^(qa|uat|prod)$ ]]; then
    echo "ERROR: environment must be qa|uat|prod" >&2; exit 1
fi
if [[ ! "$PLATFORM" =~ ^(android|ios)$ ]]; then
    echo "ERROR: platform must be android|ios" >&2; exit 1
fi
if [[ "$ENVIRONMENT" == "prod" && "$SUITE" == "regression" ]]; then
    echo "ERROR: regression suite is not permitted in prod environment" >&2; exit 1
fi

# ── Load environment variables ───────────────────────────────────────────────
if [[ -f "$ENV_FILE" ]]; then
    echo "Loading env: $ENV_FILE"
    set -o allexport
    # shellcheck disable=SC1090
    source "$ENV_FILE"
    set +o allexport
else
    echo "WARNING: $ENV_FILE not found. Relying on shell environment variables."
fi

# ── Resolve APP_ID for platform ──────────────────────────────────────────────
if [[ "$PLATFORM" == "android" ]]; then
    APP_ID="${ANDROID_APP_ID:?'ANDROID_APP_ID must be set'}"
else
    APP_ID="${IOS_APP_ID:?'IOS_APP_ID must be set'}"
fi
export APP_ID

# ── Ensure directories exist ─────────────────────────────────────────────────
mkdir -p "$REPORT_DIR" "$SCREENSHOT_DIR" "$MAESTRO_ROOT/logs"

# ── Run tests ────────────────────────────────────────────────────────────────
echo "========================================"
echo "  SetFit Maestro E2E Runner"
echo "  Suite      : $SUITE"
echo "  Environment: $ENVIRONMENT"
echo "  Platform   : $PLATFORM"
echo "  App ID     : $APP_ID"
echo "========================================"

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_FILE="$REPORT_DIR/${PLATFORM}_${SUITE}_${TIMESTAMP}.xml"

cd "$MAESTRO_ROOT"

maestro test \
    --format junit \
    --output "$REPORT_FILE" \
    --env APP_ID="$APP_ID" \
    --env VALID_PHONE="${VALID_PHONE:?'VALID_PHONE must be set'}" \
    --env VALID_OTP="${VALID_OTP:?'VALID_OTP must be set'}" \
    "flows/auth/suites/${SUITE}.yaml"

echo "Report saved: $REPORT_FILE"
echo "Screenshots : $SCREENSHOT_DIR"
