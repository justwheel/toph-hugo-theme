#!/usr/bin/env bash
set -euo pipefail

report="$RUNNER_TEMP/report"
mkdir "$report"
.github/node_modules/.bin/serve --listen tcp://127.0.0.1:3000 \
  "$RUNNER_TEMP/audit-site" > "$report/server.log" 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT
for attempt in {1..20}; do
  curl --fail --silent "$AUDIT_URL" -o /dev/null && break
  sleep 0.5
done
curl --fail --silent --show-error "$AUDIT_URL" -o /dev/null

PYTHONPATH=.github/scripts python3 - > "$report/urls.json" <<'PY'
import json
import os
from urllib.parse import urljoin
from print_contrast import sitemap_paths

base_url = os.environ["AUDIT_URL"]
paths = sitemap_paths(base_url)
for prefix in ("/", "/ar/", "/es/", "/hi/"):
    if prefix not in paths:
        raise SystemExit(f"Missing example-site homepage in the sitemap: {prefix}")
print(json.dumps(sorted(urljoin(base_url, path.lstrip("/")) for path in paths)))
PY

# Request a dark OS preference for every fresh browser context.
# Both jobs verify it before auditing; the light job uses Toph's toggle.
# In light mode, let the 150 ms color transitions settle after the click.
chrome=$(command -v google-chrome-stable)
pa11y=.github/node_modules/.bin/pa11y-ci
jq -n --arg mode "$MODE" --arg chrome "$chrome" --arg output "$report/pa11y.json" \
  --slurpfile urls "$report/urls.json" '
  {
    defaults: {
      standard: "WCAG2AA",
      runners: ["htmlcs", "axe"],
      levelCapWhenNeedsReview: "notice",
      includeNotices: false,
      reporters: ["cli", ["json", {fileName: $output}]],
      wait: (if $mode == "light" then 250 else 0 end),
      useIncognitoBrowserContext: true,
      chromeLaunchConfig: {
        executablePath: $chrome,
        args: [
          "--no-sandbox", "--disable-setuid-sandbox", "--force-dark-mode",
          "--force-prefers-reduced-motion"
        ]
      },
      actions: ([
        "wait for element html[data-bs-theme=dark] to be added",
        "wait for element #theme-toggle[aria-pressed=true] to be visible"
      ] + if $mode == "light" then [
        "click element #theme-toggle",
        "wait for element html[data-bs-theme=light] to be added",
        "wait for element #theme-toggle[aria-pressed=false] to be visible"
      ] else [] end)
    },
    urls: $urls[0]
  }' > "$report/config.json"

{
  printf 'Pa11y CI %s — %s audit\n' "$("$pa11y" --version)" "$MODE"
  "$chrome" --version
  jq '{scheduled: (.urls | length), configuration: .defaults}' "$report/config.json"
} | tee "$report/pa11y.log"
status=0
"$pa11y" --config "$report/config.json" 2>&1 | tee -a "$report/pa11y.log" || status=$?
if [[ ! -s "$report/pa11y.json" ]]; then
  echo "::error::Pa11y produced no JSON report for $MODE (exit status $status). See accessibility-$MODE."
  exit 1
fi

jq -e --argjson status "$status" --slurpfile urls "$report/urls.json" '
  ($urls[0] | length) as $scheduled |
  {
    scheduled: $scheduled,
    passed: .passes,
    violations: .errors,
    execution_errors: ([.results[] | select(any(.[]; has("code") | not))] | length),
    passed_audit: (
      ($status == 0) and (.total == $scheduled) and ((.results | keys) == $urls[0]) and
      (.passes == $scheduled) and (.errors == 0) and all(.results[]; . == [])
    )
  }
' "$report/pa11y.json" | tee "$report/coverage.json"
if ! jq -e '.passed_audit' "$report/coverage.json" > /dev/null; then
  echo "::error::The $MODE audit reported violations or did not complete. See accessibility-$MODE."
  exit 1
fi
