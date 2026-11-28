#!/usr/bin/env bash
# Exercise Toph's forms feature: the theme ships none, a site opts in, and a
# bad definition fails the build instead of shipping.
#
# Runs from the theme root. Takes the build from FORMS_PUBLIC (default
# exampleSite/public).
set -euo pipefail

theme_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$theme_root"
public="${FORMS_PUBLIC:-exampleSite/public}"
workdir="$(mktemp -d "${RUNNER_TEMP:-/tmp}/toph-forms-XXXXXX")"
trap 'rm -rf "$workdir"' EXIT
site="$workdir/site"
mkdir -p "$workdir/themes"
ln -s "$theme_root" "$workdir/themes/toph"
failures=0
pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1" >&2; failures=$((failures + 1)); }

[ -e data/forms.yaml ] && fail "data/forms.yaml exists at the theme root" || pass "no data/forms.yaml at the theme root"

for f in "$public/blog/forms/index.html" "$public/es/blog/forms/index.html" "$public/ar/blog/forms/index.html" "$public/hi/blog/forms/index.html"; do
  if [ -f "$f" ] && grep -q 'class=toph-form\b\|class="toph-form"' "$f"; then pass "built page contains form markup: $f"; else fail "built page is missing form markup: $f"; fi
done

feed="$public/rss/blog/index.xml"
if [ -f "$feed" ]; then
  grep -q "<form\|&lt;form" "$feed" && fail "RSS feed contains a form" || pass "RSS feed carries a link, not a form"
else
  fail "RSS feed not found: $feed"
fi

build() { # build <data yaml or ""> <content body>
  rm -rf "$site"; mkdir -p "$site/content" "$site/data"
  printf 'baseURL: https://x.test/\ntheme: toph\ndisableKinds: [taxonomy, term, sitemap, RSS]\n' > "$site/hugo.yaml"
  printf -- '---\ntitle: p\n---\n%s\n' "$2" > "$site/content/_index.md"
  [ -n "$1" ] && printf '%s\n' "$1" > "$site/data/forms.yaml"
  (cd "$site" && hugo --themesDir "$workdir/themes" --destination out >"$workdir/log" 2>&1)
}
expect_ok() { if build "$2" "$3"; then pass "$1"; else fail "$1 (build failed)"; sed 's/^/  /' "$workdir/log" >&2; fi; }
expect_fail() { # expect_fail <label> <yaml> <body> <message fragment>
  if build "$2" "$3"; then fail "$1 (build succeeded)"
  elif grep -qF -- "$4" "$workdir/log"; then pass "$1"
  else fail "$1 (wrong error)"; sed 's/^/  /' "$workdir/log" >&2; fi
}
ok_form='a:
  action: https://h.test/x
  fields: [{name: e, type: email, label: E}]'

expect_ok "no data file, no shortcode: builds clean" "" "plain page"
expect_fail "unknown form name fails" "$ok_form" '{{< form b >}}' "is not defined"
expect_fail "http action fails" 'a:
  action: http://h.test/x
  fields: [{name: e, label: E}]' '{{< form a >}}' "must use https://"
expect_fail "missing label fails" 'a:
  action: https://h.test/x
  fields: [{name: e}]' '{{< form a >}}' '`label` is required'
expect_fail "reserved field name fails" 'a:
  action: https://h.test/x
  fields: [{name: form, label: F}]' '{{< form a >}}' "is reserved"
expect_fail "non-numeric width fails" 'a:
  action: https://h.test/x
  fields: [{name: e, label: E, width: wide}]' '{{< form a >}}' "must be a whole number from 1 to 12"
expect_fail "select option without a label fails" 'a:
  action: https://h.test/x
  fields: [{name: e, type: select, label: E, options: [{value: x}]}]' '{{< form a >}}' "must be a map with"

expect_ok "hostile text builds" 'a:
  action: https://h.test/x
  title: "<script>alert(1)</script>"
  fields: [{name: e, label: "\"><img src=x onerror=alert(1)>", value: "\"><script>x</script>"}]' '{{< form a >}}'
if ! grep -q "hp_website" "$site/out/index.html"; then
  fail "hostile text check: form did not render"
elif grep -q "<script>alert\|<img src=x" "$site/out/index.html"; then
  fail "hostile text reached the page unescaped"
else
  pass "hostile text is escaped"
fi

[ "$failures" -eq 0 ] && { echo "== ok: forms are opt-in, validated, and escaped =="; exit 0; }
echo "== $failures failure(s) ==" >&2; exit 1
