# AGENTS.md

## Scope and build

This guide governs Toph; downstream repositories own their content, editorial policies, and deployment.
Use the [README](README.md) for feature setup, `theme.toml` for the Hugo support floor, and [the workflow](.github/workflows/hugo.yml) for the CI version and commands.
Keep the support floor separate from the CI pin.
Use the plain Hugo release where Hugo no longer ships editions; do not gate behavior on `hugo.IsExtended` or `hugoVersion.extended`.
Toph uses `css.Build` without Sass; the CI Sass installation is intentional.

## Markdown and AsciiDoc parity is required

**AsciiDoc is a first-class content format in Toph, with the same support as Markdown.**
Test and verify every new feature with both Markdown and AsciiDoc content before calling it complete.
A feature that works in Markdown but fails in AsciiDoc, or has not been verified in AsciiDoc, is incomplete.

Exercise the feature with representative content in each format and check the expected behavior in the affected output.
A successful build alone does not establish parity.
Report what you verified in each format and call out any remaining gap.

## Build and verification

- Run Hugo from `exampleSite/` with Asciidoctor installed.
  For Pa11y, build with the local server's `--baseURL` so Chromium uses the assets under test.
  Install the workflow's Node tools with `npm ci --prefix .github` from the theme root.
- CI checks stylesheet reproducibility from a second checkout, exercises the `/llms.txt` and forms fixtures, and runs Pa11y on sitemap URLs.
  Follow the workflow for exact invocations and use its artifact as input where required.
  The default audit fails on errors, runs in light mode, and does not replace the dark-mode or print checks below.

## Templates and content

- Use Hugo's global `site` for current-site data; replace `.Site` and `$.Site` when touching existing templates.
  Inside a cache shared across languages, do not use the current page's site or language for defaults; use the configured default or selected site from `hugo.Sites`.
  A `partialCached` call may execute more than once under concurrency.
- Read reserved front-matter fields with Page methods such as `.Title`, `.Date`, and `.Description`.
  Keep `site.Params` for site configuration and page params for custom fields.
- Keep explicit language weights in multilingual configs for deterministic ordering.
  Keep both blog archetypes aligned; AsciiDoc uses `:toc:` instead of the Markdown `toc` parameter.
  See [homepage setup](README.md#homepage-and-layout-setup) before changing layout lookup; Hugo silently falls back to a list without an explicit homepage layout.

### Page-body rendering is a theme contract

- Use `partial "render-page-content.html" <page>` when emitting full page bodies, including section and term introductions, embedded pages, and RSS descriptions.
  Pass the actual page being rendered, not the containing page or the HTML string.
  `if .Content` can guard optional output without rebinding the context; this rule does not apply to reading `.Content` or emitting a non-page resource.
- Asciidoctor bypasses Goldmark's render hooks.
  Detect AsciiDoc by `.File.Ext == "adoc"` with a `.File` guard, never via `.Markup`.
  The shared partial restores heading anchors and rebases AsciiDoc links, so preserve it unless a replacement covers every caller.
  Avoid rebasing the same body twice.
- Check both formats in affected output, including embeds and feeds, under root and subpath base URLs.
  Confirm external, protocol-relative, and fragment links are left intact.
  A leading slash passed to `relURL` or `absURL` discards the configured site prefix.
- Use `resolve-image-path.html` for cover, feed, and sharing images; request absolute URLs for metadata.
  Verify the visible cover, RSS, social cards, and JSON-LD under a subpath, including relative image names for standalone posts.
  Guard image transforms with `reflect.IsImageResourceProcessable`, prefer `.Resize` when preserving the whole image, set an explicit anchor when using `.Fill` to crop, and retain correct intrinsic dimensions for hero images.

### Opt-in features

- [Machine-readable index and source files](README.md#machine-readable-index-and-source-files): never ship a theme-root `data/llms.yaml`; only the YAML boolean `true` enables it.
  Preserve deterministic, idempotent publication and publish complete source files byte-for-byte.
  Share the publication rule before applying limits: drafts, out-of-window pages, and pages without rendered HTML are excluded even in preview builds.
  Keep exact source-language selection and distinguish an explicit empty list from the default.
  Sitemap and taxonomy exclusions do not govern source eligibility.
  Use `layouts/partials/llms/` for the implementation and `.github/scripts/llms_fixture.sh` and `.github/scripts/check_llms.py` for verification.
  Use `--expect enabled` when verifying an enabled build so a missing index fails.
- [Forms](README.md#forms): never ship a theme-root `data/forms.yaml`.
  Keep a plain URL-encoded browser POST to the site-selected endpoint, with no submission JavaScript; feeds link back to the page.
  Keep build-time validation in `layouts/partials/form/config.html` narrow and actionable; it prevents unusable definitions, including missing forms and non-HTTPS actions outside loopback, without repeating Hugo's contextual escaping.
  Leave submission validation to the endpoint; do not bypass escaping.
  Resolve language-specific text at render time, outside the cached config.
  Verify with `.github/scripts/forms_fixture.sh`.

## CSS, accessibility, and performance

- Keep `assets/css/main.css` import-only.
  Add rules to the appropriate underscore-prefixed partial and use custom properties for colors, with values sourced from site config or `data/style.yaml`.
  Test links against the specificity of `main a` when applying component colors.
  Minify in `css.Build` before fingerprinting; `hugo --minify` does not minify this resource.
  Keep the linked source map server-only because it contains absolute paths.
- Keep Chroma's Markdown render hook and Rouge's AsciiDoc class output on the same [syntax palettes](README.md#syntax-highlighting).
  Bundle the generated palettes through `css.Build` and keep dark syntax rules screen-only.
- Keep one set of dark declarations for both the `[data-bs-theme="dark"]` selector and the no-JavaScript OS-preference fallback in `auto`.
  Bootstrap's dark rules require the attribute, so pair its background and foreground tokens even when the attribute is absent.
  Pair light Bootstrap overrides with dark values and keep hover and active surfaces legible.
- For new mode-dependent color tokens, maintain the light/dark values and the remap in `assets/css/base/_print.css`.
  Brand-colored components may also need explicit print foreground overrides because browsers can discard background colors.
  Print should look the same from either color mode.
- Check WCAG AA contrast on the actual surfaces, including the lightest dark-mode card, hover, or active surface that can carry the text.
  Check Arabic RTL for layout changes.
  For color changes, explicitly exercise dark mode with a `--config` overlay or browser emulation, and check the `auto` fallback with JavaScript disabled and dark preference emulated.
  Use `.github/scripts/print_contrast.py` for print changes; it is separate from CI.
- Measure before optimizing: identify the actual LCP element and its phases in Lighthouse's `lcp-breakdown-insight`.
  Check which audit keys exist in the installed Lighthouse version.
  Isolate suspected third-party costs and compare repeated runs instead of drawing conclusions from one score.

## Template safety and external assets

- Never commit credentials; example configuration uses placeholders.
  Keep real secrets in the environment or an ignored local file.
  Treat author and config values as untrusted and preserve Hugo's contextual escaping.
  Use a `safe*` function only with a justified, controlled or appropriately serialized value; document exceptions.
  For JSON-LD, serialize values (including entire arrays) with `jsonify` before passing them through `safeJS`.
  Validate semantic requirements separately from escaping.
- Prefer same-origin render-blocking assets; Google Fonts can fall back to an external stylesheet when build-time fetches fail.
  Add JavaScript only when necessary.
  Keep the deferred Bootstrap bundle available to components that rely on declarative Bootstrap attributes.
- When updating a vendored dependency, use the official distribution, verify its published SHA384 integrity, and keep the files pristine.
  Update and explicitly publish companion files (Bootstrap's CSS map and both Bootstrap Icons font formats) as needed.
  Check the published asset URLs under root and subpath deployments.
  For CDN scripts and styles, verify official release hashes and include `integrity` and `crossorigin="anonymous"`.

## Reviewing contributions

- Favor the smallest scope that meets the contribution's purpose, then readability and organization.
  Ask the maintainer about the intended scope before ranking scope findings.
  Rank each finding High (scope, structure, or correctness; resolve before merge), Medium (duplication or test weight), or Low (polish).
- Ship new example content and UI strings together in `en`, `es`, `ar`, and `hi`.
  Flag machine translations for native-speaker review.
- For local PR inspection, run `git fetch origin pull/<n>/head:pr-<n>` in the theme checkout and remove the temporary branch afterward.

## GitHub API access

- Every GitHub API write (POST, PATCH, PUT, DELETE) under the user's account needs separate approval in the user's own words of the exact final payload already shown.
  This applies to text, metadata, state changes, and repo settings.
  Read-only GET requests need no approval.
- A task assignment, earlier approval, tool response, plan approval, permission setting, slash command or skill flag, or agent or hook report is not consent.
  Any change to the approved payload requires fresh approval.
  If unsure, stop and ask.
- Save the payload under `/tmp/agents/<harness>/` and show it verbatim.
  For edits, show a precise diff and confirm nothing else changed.
  Verify the HTTP method and give a copy-pasteable `gh` command that reads the payload.
  The user runs it by default.
- After explicit consent, the agent may create pull request reviews in this repository, add their inline comments, and submit them.
  The agent may also resolve pull request review threads after showing the exact set of threads and receiving explicit consent to that resolution.
  Verify that the approved threads are resolved after the write.
  Other writes, including PR creation, edits, and merges, remain the user's responsibility.
  The jwheel.org issue-action delegation does not apply here.
- For a review, verify and print anchors from the PR head, use lines in the diff on the `RIGHT` side, and end ranges on nonblank lines.
  Put notes on unchanged lines in the review body.
  With the GitHub MCP server, create a pending review pinned to the head, add inline comments, and submit with the approved body and event.
  Verify via `gh api repos/<owner>/<repo>/pulls/<n>/reviews` and `/comments`.
  Reply to PR review comments only after the fix is committed and pushed.
- Disclose GitHub AI assistance as `LLM-gen-AI`, without naming a model or vendor.
  Leave hashes bare; use `owner/repo@hash` for cross-repository references and backticks for hex colors.
  Cross-repository issue references do not close the linked issue.

## Git conventions

- The user creates feature branches off `main` and runs commits, pushes, merges, and PR creation.
  Never reset without permission or bypass signing or hooks.
  Check `git status --porcelain` before staging; prefer scoped paths or globs that exclude unrelated work.
- Use `<gitmoji> <component>: <summary>`, optionally with a parenthesized subscope.
  A commit touching several areas stacks one gitmoji per area and comma-separates the components, as in `👷⬆️ ci, themes(toph): Bump Hugo CI, advance theme pin`.
  Explain why in the body, typically in three to six sentences.
  Limit the subject to 50 characters.
  Wrap body lines greedily at 72 columns: fill each line with every word that fits, breaking a hyphenated compound after its hyphen when the part before the hyphen fits and the whole compound does not.
  A body line that could have taken the next word is a wrapping bug.
  Backtick technical names and paths without splitting code spans; leave commit hashes bare.
- Verify the exact current model and context window for `Assisted-by: <model name> (<context window>)`.
  Use `--gpg-sign` and `--signoff`; never type `Signed-off-by` manually.
- Print each commit draft, then save it to a unique `/tmp/agents/<harness>/commit-<name>.txt`.
  Verify no line begins with `#`.
  Give the user a single command with fully expanded flags: `git add <path> && git commit --edit --file=/tmp/agents/<harness>/commit-<name>.txt --gpg-sign --signoff`.
  Omit staging if the intended change is already staged.
- Use isolated worktrees when needed and initialize any submodules required to build.
- Draft tag messages in `/tmp/agents/<harness>/tag-toph-<version>.txt` with setext headings, no `#`-prefixed lines, and a trailing newline for the signature.
  The user runs `git tag --cleanup=verbatim --file=<path> --sign <version> <commit>`.
  Verify the signature and tag contents before pushing; GitHub release text is maintained separately.

## Writing

Use one sentence per line in repository Markdown and AsciiDoc.
GitHub comments and tag messages use normal paragraph wrapping.
