#!/usr/bin/env bash
set -euo pipefail

reports="$RUNNER_TEMP/reports"
{
  echo '## Accessibility audit'
  echo
  echo "| Audit | Coverage and result |"
  echo "| --- | --- |"
  for mode in light dark; do
    details=$(jq -er '
      (if .passed_audit then "Passed" else "Failed" end) +
      " — \(.passed)/\(.scheduled) pages passed; \(.violations) accessibility errors; \(.execution_errors) URLs with execution errors"
    ' "$reports/accessibility-$mode/coverage.json" 2>/dev/null) \
      || details="No valid report; screen jobs: $SCREEN_RESULT"
    printf '| Pa11y %s | %s |\n' "$mode" "$details"
  done
  coverage=$(grep -E '^(MODE: |TOTAL unique: )' "$reports/accessibility-print/print.log" \
    | sed 's/^MODE: //; s/^TOTAL unique: //; s/  */ /g' \
    | paste -sd ';' - | sed 's/;/; /g') \
    || coverage="No coverage report"
  printf '| Print contrast, backgrounds on and off | %s — %s |\n' "${PRINT_RESULT:-not run}" "$coverage"
  printf '| Automatic mode and no-JavaScript fallback | %s — Markdown and AsciiDoc |\n' "${SMOKE_RESULT:-not run}"
  echo
  printf 'Local audit build: **%s**. Detailed reports are in this run’s `accessibility-*` artifacts.\n' "$BUILD_RESULT"
} >> "$GITHUB_STEP_SUMMARY"
