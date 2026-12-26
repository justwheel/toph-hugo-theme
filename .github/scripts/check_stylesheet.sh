#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

check_stylesheet() {
  local -a stylesheets=("$1"/css/main.*.css)
  local -a maps=("$1"/css/main*.css.map)
  if (( ${#stylesheets[@]} != 1 || ${#maps[@]} != 0 )); then
    echo "::error::Expected one fingerprinted main stylesheet and no main source map in $1" >&2
    return 1
  fi
  local stylesheet=${stylesheets[0]}
  if grep --quiet --fixed-strings \
      --regexp='ns-hugo-imp:' --regexp='sourceMappingURL=' \
      --regexp="$2" "$stylesheet"; then
    echo "::error file=layouts/partials/head.html::Production main.css embeds build paths or a source map" >&2
    return 1
  fi
  printf '%s\n' "$stylesheet"
}

first_css=$(check_stylesheet exampleSite/public "$GITHUB_WORKSPACE")

scratch=$(mktemp --directory "$RUNNER_TEMP/toph-css.XXXXXX")
checkout="$scratch/different/depth/toph"
mkdir --parents "$(dirname "$checkout")"
git worktree add --detach "$checkout" HEAD
trap 'git worktree remove --force "$checkout"' EXIT
HUGO_CACHEDIR="$scratch/cache" hugo \
  --source "$checkout/exampleSite" \
  --destination "$scratch/public" \
  --baseURL "$PAGES_BASE_URL" \
  --minify --ignoreCache
second_css=$(check_stylesheet "$scratch/public" "$checkout")

printf 'Stylesheet fingerprints:\n\n- Pages build: `%s`\n- Alternate worktree: `%s`\n' \
  "${first_css##*/}" "${second_css##*/}" >> "$GITHUB_STEP_SUMMARY"
if [[ ${first_css##*/} != "${second_css##*/}" ]] \
  || ! cmp --silent "$first_css" "$second_css"; then
  echo "::error file=layouts/partials/head.html::main.css differs between checkout paths"
  exit 1
fi
