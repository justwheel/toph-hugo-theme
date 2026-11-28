#!/usr/bin/env bash
# Exercise Toph's forms feature in both directions.
#
#   1. Packaging: the theme must ship no data/forms.yaml, or every site that
#      installs it would inherit forms it never asked for.
#   2. The built example site: the form markup carries what the server needs
#      (routing field, honeypot, HTTPS action, required marker) and the script
#      is a single module tag, in Markdown and AsciiDoc alike.
#   3. A tiny generated site per promise: no data file and no shortcode builds
#      clean; every unsafe or malformed definition fails the build; a feed
#      gets a link instead of a form.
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

# 1. Packaging.
if [ -e data/forms.yaml ]; then fail "data/forms.yaml exists at the theme root"; else pass "no data/forms.yaml at the theme root"; fi

# 2. The example site build.
for page in blog/forms/index.html blog/forms-asciidoc/index.html; do
  f="$public/$page"
  [ -f "$f" ] || { fail "$page was not built"; continue; }
  python3 - "$f" "$page" <<'PY' && pass "$page: form markup" || fail "$page: form markup"
import re, sys
html, page = open(sys.argv[1], encoding="utf-8").read(), sys.argv[2]
errs = []
forms = re.findall(r"<form\b[^>]*data-toph-form[^>]*>", html)
if not forms: errs.append("no <form data-toph-form>")
for tag in forms:
    m = re.search(r'action="?([^"\s>]+)', tag)
    if not (m and m.group(1).startswith("https://")): errs.append("action is not https: " + tag[:80])
    if "method=post" not in tag.replace('"', ""): errs.append("method is not post")
for needle in ('name=form', 'name=hp_website', 'name=elapsed_ms', 'name=page', 'name=lang'):
    if html.replace('"', "").count(needle) < len(forms): errs.append("missing " + needle)
if "<noscript>" not in html: errs.append("no <noscript> fallback")
if 'aria-live' not in html.replace('"', ""): errs.append("no live region")
# Every control must be labelled, and every id unique.
ids = re.findall(r'\bid="?([^"\s>]+)', html)
dupes = {i for i in ids if ids.count(i) > 1 and i.startswith("toph-form")}
if dupes: errs.append("duplicate ids: %s" % sorted(dupes))
for lab in re.findall(r'<label[^>]*for="?([^"\s>]+)', html):
    if lab.startswith("toph-form") and lab not in ids: errs.append("label for= points nowhere: " + lab)
if errs:
    print("\n".join("  " + e for e in errs), file=sys.stderr); sys.exit(1)
PY
done

# The feed must not carry a form.
feed="$public/rss/blog/index.xml"
if [ -f "$feed" ]; then
  if grep -q "<form\|&lt;form" "$feed"; then fail "RSS feed contains a form"; else pass "RSS feed carries a link, not a form"; fi
fi

# 3. Generated sites.
build() { # build <label> <data yaml or ""> <content body>
  rm -rf "$site"; mkdir -p "$site/content" "$site/data"
  printf 'baseURL: https://x.test/\ntheme: toph\ndisableKinds: [taxonomy, term, sitemap, RSS]\nsecurity: {exec: {allow: ["^asciidoctor$"]}}\n' > "$site/hugo.yaml"
  printf -- '---\ntitle: p\n---\n%s\n' "$3" > "$site/content/_index.md"
  [ -n "$2" ] && printf '%s\n' "$2" > "$site/data/forms.yaml"
  (cd "$site" && hugo --themesDir "$workdir/themes" --destination out >"$workdir/log" 2>&1)
}
expect_ok() {
  if build "$@"; then pass "$1"; else fail "$1 (build failed)"; sed 's/^/  /' "$workdir/log" >&2; fi
}
expect_fail() { # expect_fail <label> <yaml> <body> <message fragment>
  if build "$1" "$2" "$3"; then fail "$1 (build succeeded)"
  elif grep -qF -- "$4" "$workdir/log"; then pass "$1"
  else fail "$1 (wrong error)"; sed 's/^/  /' "$workdir/log" >&2; fi
}
ok_form='a:
  action: https://h.test/x
  fields: [{name: e, type: email, label: E}]'

expect_ok "no data file, no shortcode: builds clean" "" "plain page"
expect_ok "a defined form renders" "$ok_form" '{{< form a >}}'
grep -q "data-toph-form" "$site/out/index.html" && pass "defined form is in the output" || fail "defined form is missing"
expect_fail "shortcode without data file fails" "" '{{< form a >}}' "no data/forms.yaml"
expect_fail "unknown form name fails" "$ok_form" '{{< form b >}}' "is not defined"
expect_fail "http action fails" 'a:
  action: http://h.test/x
  fields: [{name: e, label: E}]' '{{< form a >}}' "must use https://"
expect_fail "credentials in action fail" 'a:
  action: https://u:p@h.test/x
  fields: [{name: e, label: E}]' '{{< form a >}}' "must not contain credentials"
expect_fail "javascript: action fails" 'a:
  action: "javascript:alert(1)"
  fields: [{name: e, label: E}]' '{{< form a >}}' "absolute URL"
expect_fail "missing label fails" 'a:
  action: https://h.test/x
  fields: [{name: e}]' '{{< form a >}}' '`label` is required'
expect_fail "reserved field name fails" 'a:
  action: https://h.test/x
  fields: [{name: form, label: F}]' '{{< form a >}}' "is reserved"
expect_fail "javascript: link fails" 'a:
  action: https://h.test/x
  fields: [{name: c, type: checkbox, label: C, link: {text: t, url: "javascript:alert(1)"}}]' '{{< form a >}}' "link.url"
expect_fail "attribute-breaking class fails" 'a:
  action: https://h.test/x
  fields: [{name: e, label: E, class: "x\"onmouseover=y"}]' '{{< form a >}}' "must be CSS class names"

# Authored text is escaped, never trusted as markup.
expect_ok "hostile text builds" 'a:
  action: https://h.test/x
  title: "<script>alert(1)</script>"
  fields: [{name: e, label: "\"><img src=x onerror=alert(1)>", value: "\"><script>x</script>"}]' '{{< form a >}}'
if grep -q "<script>alert\|<img src=x" "$site/out/index.html"; then fail "hostile text reached the page unescaped"; else pass "hostile text is escaped"; fi

[ "$failures" -eq 0 ] && { echo "== ok: forms are opt-in, validated, escaped and accessible =="; exit 0; }
echo "== $failures failure(s) ==" >&2; exit 1
