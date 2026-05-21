#!/usr/bin/env bash
# generate_report.sh — Convert JUnit XML reports to HTML.
# Requires: pip install junit2html
# Usage: ./scripts/generate_report.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAESTRO_ROOT="$(dirname "$SCRIPT_DIR")"
REPORT_DIR="$MAESTRO_ROOT/reports"

if ! command -v junit2html &>/dev/null; then
    echo "Installing junit2html..."
    pip install junit2html --quiet
fi

for xml_file in "$REPORT_DIR"/*.xml; do
    [ -f "$xml_file" ] || continue
    html_file="${xml_file%.xml}.html"
    junit2html "$xml_file" "$html_file"
    echo "Report: $html_file"
done

echo "All reports generated in $REPORT_DIR"
