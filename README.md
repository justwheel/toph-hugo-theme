toph
====

<!--
    Style rule: one sentence per line please!
    This makes git diffs easier to read. :)
-->

[![License: MPL 2.0](https://img.shields.io/badge/License-MPL_2.0-brightgreen.svg)](https://opensource.org/licenses/MPL-2.0)

Toph: a lightweight, responsive theme for a biography site, for use with [Hugo](https://gohugo.io/) static site generator.

> **Hugo 0.166.0 or later is required.**
> Toph uses Hugo's contextual [`.Render`](https://gohugo.io/methods/page/render/) content views, [`resources.Publish`](https://gohugo.io/functions/resources/publish/), and [`css.Build`](https://gohugo.io/functions/css/build/) with [`vars`](https://gohugo.io/functions/css/build/#vars).
> Older Hugo versions will fail to build.
>
> Use the Hugo version pinned in the [Hugo build action](.github/actions/setup-hugo-build/action.yml) for local development.
> Toph contains no Sass; `css.Build` needs no transpiler, so [Dart Sass](https://gohugo.io/functions/css/sass/#installation-overview) is only required if you add Sass of your own.


## Features

- Built with Bootstrap 5
- Responsive-ready
- Template-driven layout system
  - [Project profiles](#project-profiles)
  - [Team profiles](#team-profiles)
  - [Dynamic footer badges](#dynamic-footer-badges)
  - [Blogging](#blogging)
- [Shortcodes](#shortcodes) for rich content embeds (PDF download, [tweet archive](#tweet-archive))
- [Modular CSS architecture](#css-architecture) with customizable color palette
- [Light and dark mode](#light-and-dark-mode) following the OS preference, with a navbar toggle
- Navbar brand with site title (responsive, centered on mobile)
- RSS feeds at `/rss/` with site name in titles and autodiscovery in `<head>`
- [Multilingual support](#internationalization) (English, Spanish, Arabic with RTL, Hindi)
- First-class support for both Markdown and AsciiDoc content
- [Search engine optimization](#search-engine-optimization): meta description, canonical URL, hreflang, structured data (WebSite, Person, Article, BreadcrumbList JSON-LD)
- Opt-in [forms](#forms) (newsletter, contact, anything) that submit as a plain POST to a URL you choose, with a honeypot and per-language text
- Opt-in [machine-readable index and source files](#machine-readable-index-and-source-files): `/llms.txt` plus unmodified copies of every published Markdown and AsciiDoc file
- 404 page with localized "Return to homepage" link
- [Print-friendly output](#print-stylesheet) with page numbering
- [Easy customization of colors and fonts in Hugo configuration](#custom-colors-and-fonts)


## Examples

* [Official theme example website – Septima Poinsette Clark](https://justwheel.github.io/toph-hugo-theme/)
* [Justin Wheeler](https://jwheel.org)


## Installation

The recommended installation method for an existing Hugo site is with a [git submodule](https://git-scm.com/docs/git-submodule).
Use the commands below to add the theme to an existing Hugo site:

```bash
cd /path/to/hugo-site/
mkdir themes/
git submodule add git@github.com:justwheel/toph-hugo-theme.git themes/toph
git commit --signoff --message="Add Toph theme as a git submodule"
git push
```

### Update a submodule to latest upstream

Sometimes you will want to update the git submodule with new changes added upstream to this repository.
To pull newer upstream changes into your pre-existing git submodule, run the following from your Hugo project root directory:

```bash
git submodule update --remote --rebase
```

## Feature notes

### Editorial layout

Set `params.layouts.editorial: true` to opt into editorial navigation, page widths, team and blog lists, simple category and tag indexes, and the branded footer.
The default layout remains available without this setting.
Use `menu.nav` entries with `pageRef` for internal navigation, and use `parent` to group secondary links beneath a top-level link.
The mobile menu and its nested links remain available without JavaScript.

Set `layout: biography` on the homepage and add `editorial_home` to use the split hero and optional homepage sections.
The hero headline uses `params.biography.tagline`, falling back to the homepage title.

```yaml
layout: biography
editorial_home:
  intro: A short introduction to the project.
  actions:
    - label: Meet the project
      page: /about
  artwork:
    src: pages/hero.svg
    width: 600
    height: 500
  band:
    id: our-name
    title: Our name
    body: A short explanation of the project's name.
  cards:
    - title: How we started
      page: /about
      fragment: founding-story
      label: Read the founding story
  recent_posts: 3
  hide_team_grid: true
```

Action and card `page` values resolve against the current language site.
The first action gets the primary style, and optional `fragment` values target headings or other element IDs.
The band and card `body` fields use the homepage's Markdown or AsciiDoc format.
A card without a body uses the linked page's description, when available.
The full homepage body follows the cards.
Recent writing appears only when eligible blog posts exist; set `recent_posts: 0` to omit it.
The team grid appears by default when team profiles exist.

For hero artwork and optional `editorial_image` at the end of an interior page, set `src` to a path under `assets/`.
Add `alt` for informative images and leave it empty for decorative artwork.
Supply `width` and `height` for SVGs so the browser can reserve space before they load.

In `data/style.yaml`, use the `editorial.light` and `editorial.dark` groups to override `surface`, `focus`, `visited`, `action-bg`, `action-text`, `footer-bg`, and `footer-text`.
The footer text color doubles as its keyboard focus outline; check contrast against the footer background in both modes.
Use `params.colors.dark.primary_text` and `params.colors.dark.accent_text` if dark mode needs lighter foreground colors than the brand surfaces.

### Project profiles

Toph includes a project profile feature.
Project profiles are shown on pages using the biography layout along with an image or logo.
Use these project profiles to showcase the primary content about the person, organization, or whoever/whatever the biography site is for.
The name is projects, but it can cover any type of content you wish, but you must use the correct metadata.

#### How to use

1. Create a new "projects" section.
1. Create a new AsciiDoc or Markdown file for each project profile.
1. In each profile, add the following to the front matter:
    1. `title: ""` —
     Title or name for the profile.
     This is used as the header for each profile.
    1. `date: YYYY-MM-DD` —
     Projects must have a date.
     This is used for sequencing, i.e. how the projects are ordered on the index page.
     Give older projects a date further in the past, and newer projects a date closer to the present.
     Projects will be sorted in descending order.
    1. `slug: ""` —
     Determines the anchor of the title header.
     This is handy for quick links to a specific project on the page, e.g. `example.com#project-alpha`
    1. `icon: ""` —
     Corresponding image for the project.
     The image appears in two places:
     underneath the title header, and in a carousel of images at the top of the page, underneath the index page content but before the project profiles.
    1. `hide_sitemap: true` —
     Do not add the fully-qualified link for this page to the sitemap.
     Prevents search engines from indexing "hidden" pages that are already shown as part of the site index page content.
    1. `categories: ["projects"]` —
     Required to set all project profiles to the "projects" category for the template to work.
     If the category is unset or incorrect, project profiles will not display.
1. Rebuild the site.
   Pages using the biography layout now show the project profiles.

Example of a project profile, found in `content/projects/`:

```markdown
---
title: "Open@RIT"
date: 2020-09-09
slug: open-rit
icon: /img/rit.png
hide_sitemap: true
categories: ["projects"]

---

In September 2020, I [joined][1] the Open@RIT Advisory Board.
[Open@RIT][2] is a Key Research Center of the [Rochester Institute of Technology][3] and serves as the Open Source Programs Office for RIT.
Its goals are to discover and grow RIT's impact on all things Open including, but not limited to, Open Source Software, Open Data, Open Hardware, Open Educational Resources and Creative Commons-licensed efforts.
Otherwise what we like to refer to in aggregate as _Open Work_.


[1]: https://x.com/jflory7/status/1303783881582104577
[2]: https://www.rit.edu/research/open
[3]: https://www.rit.edu/
```

### Team profiles

Toph includes a team profile feature for displaying a group of people alongside the site's primary biography.
Team members appear in a responsive card grid on the homepage and on a dedicated `/team/` section page.
Photos are rendered as circular, grayscale images using Hugo image processing.

#### How to use

1. Create a new `content/team/` section.
1. Create a `_index.md` (or `_index.en.md`) file with a title and optional introductory text.
1. Create a new Markdown or AsciiDoc file for each team member with a numbered prefix for ordering (e.g., `1-first-person.en.md`).
1. In each team member file, add the following front matter:
    1. `title: ""` —
     Name of the team member.
    1. `date: YYYY-MM-DD` —
     Used for ordering.
     Members are sorted by date in descending order.
    1. `hide_sitemap: true` —
     Prevents the individual page from appearing in the sitemap.
    1. `categories: ["team"]` —
     Required for the template to identify team content.
    1. `link: ""` —
     Optional external biography URL.
     If set, the member's name links to this URL.
     If omitted, the name links to the member's Hugo page.
    1. `photo: ""` —
     Optional image path.
     Local asset paths (e.g., `pages/team/photo.jpg`) are processed by Hugo (square crop + WebP conversion).
     Remote URLs (`https://...`) and absolute paths (`/img/...`) are rendered as-is.
    1. `role: ""` —
     Short descriptor displayed under the name (e.g., "Lead Engineer").
    1. `title_text: ""` —
     Optional text for the image's `title` attribute (displayed on hover).
     Useful for photo attribution or captions.
    1. `years: ""` —
     Lifespan or active years, displayed as metadata.
1. Add `"team"` to `params.taxonomy_exclude` in your Hugo config.
1. Optionally set `params.team.page_title` to customize the section heading (default: "Team").
1. Rebuild the site.
   Pages using the biography layout now show the team grid, and `/team/` shows the full section page.

Example of a team member file, found in `content/team/`:

```markdown
---
title: "Ada Lovelace"
slug: ada-lovelace
date: 1852-11-27
hide_sitemap: true
categories: ["team"]
link: "https://en.wikipedia.org/wiki/Ada_Lovelace"
photo: "pages/team/ada-lovelace.jpg"
role: "Mathematician & Writer"
title_text: "Public domain portrait, 1840."
years: "1815 – 1852"
---

Ada Lovelace is widely regarded as the first computer programmer.
She wrote the first algorithm intended to be processed by a machine.
```

### Dynamic footer badges

Toph can show affiliation or supporter badges in the footer of the site.
The footer badges are images, meant to imply an endorsement or message of support to another website or organization.
Use these to note endorsements, sponsors, or some other badge to include in the site footer.

#### How to use

1. Create a new "footers" section.
1. Create a new AsciiDoc or Markdown file for each badge.
  1. In each badge, add `categories: ["footer"]` and `hide_sitemap: true` to the front matter.
  1. Add one and _only one_ image to the file.
     Images may be wrapped by an external hyperlink.
1. Rebuild the site.
   The footer now shows the footer badges.

Example of a dynamic footer badge, found in `content/footer/`:

```asciidoc
---
categories: ["footer"]
hide_sitemap: true

---

[link=https://sfconservancy.org/sustainer/]
image::https://sfconservancy.org/img/supporter-badge.png[Become a Conservancy Sustainer!]
```

#### Badge art requirements

The height and width of all badges is fixed.
Keep in mind these requirements when adding new footer badges.

* **DPI**:
  25.40 dpi
* **Height**:
  90 pixels
* **Width**:
  194 pixels
* **Style suggestions**:
  * Add a light-gray (RGBA: `#272b35ff`) border around the badge.

### Blogging

Toph includes a full-featured blogging system with taxonomy support, pagination, and content discovery.

#### Key features

- **Blog archive** — posts grouped by year and month in a collapsible accordion at `/blog/`
- **Categories** — magazine-style card grid with images, descriptions, and recent posts at `/categories/`
- **Tags** — visual word cloud with font-size/opacity scaling by post count at `/tags/`
- **Post metadata** — publication date, author, reading time, word count, and taxonomy badges
- **Post navigation** — previous/next links at the bottom of each post
- **Recent posts** — the 5 most recent posts displayed on the homepage
- **Cover images** — optional `images` front matter (Hugo's standard `.Params.images`) for a featured image and automatic OpenGraph/Twitter card previews
- **Image captions** — `![alt](src "caption")` renders as `<figure>/<figcaption>`
- **Heading anchors** — clickable 🔗 links on section headings for sharing direct URLs
- **Pagination** — configurable page size via `pagination.pagerSize` in config
- **Configurable date format** — set `params.date_format` to any [Go time format](https://gohugo.io/functions/time/format/) (default: `"2006 January 02"`)
- **Configurable footer license** — set `params.legal.license` with `name`, `url`, and `title` fields
- **RSS feed** — custom template with full post content, served at `/rss/` with autodiscovery `<link>` in `<head>`. Posts with cover images include the image as both an inline `<img>` and an RSS 2.0 `<enclosure>` element with file size and MIME type
- **AsciiDoc support** — all features work identically for both Markdown and AsciiDoc content

#### Creating a blog post

```bash
hugo new blog/my-first-post.md
```

This uses the `blog.md` archetype, which scaffolds `title`, `date`, `draft`, `categories`, `tags`, `author`, `description`, `images`, and `toc`.
For AsciiDoc, run `hugo new blog/my-first-post.adoc`.
The `blog.adoc` archetype carries the same fields except `toc`, because AsciiDoc uses the `:toc:` attribute instead.
Set `draft: false` when ready to publish.

#### Configuration

Add the following to your Hugo configuration to enable taxonomy filtering and pagination:

```yaml
taxonomies:
  category: categories
  tag: tags

pagination:
  pagerSize: 10

params:
  taxonomy_exclude: ["footer", "projects", "team"]
  layouts:
    categories:
      recent_posts: 3
      excerpt_length: 250
```

### Search engine optimization

Toph includes comprehensive SEO features that work automatically with minimal configuration.

#### Meta tags

- **Meta description** — uses the page's `description` front matter field, falling back to `params.description` in the site config. Google uses this as the primary source for search result snippets.
- **Canonical URL** — automatically set to each page's permalink. Prevents duplicate content issues, especially on multilingual sites.
- **hreflang alternate links** — automatically generated for translated pages so search engines know the relationship between language versions.
- **OpenGraph and Twitter Cards** — Hugo's built-in templates are included automatically.

#### Navbar brand

The site title (`site.Title`) appears in the navbar on every page.
On mobile, the brand is centered in the navbar bar.
On desktop, it flows inline as a standard Bootstrap `navbar-brand` element.
Long titles are protected with `max-width` and `text-overflow: ellipsis`.

#### Homepage title

The homepage `<title>` tag appends the biography tagline if configured:

```
Justin Wheeler — Building the human infrastructure of open source
```

Set `params.biography.tagline` in your Hugo config.
If no tagline is set, the title is just the site name.

#### Structured data (JSON-LD)

Toph generates Schema.org structured data as JSON-LD in the `<head>` of every page:

| Schema | Pages | Purpose |
|--------|-------|---------|
| **WebSite** | Homepage only | Identifies the site as a named entity with a URL and description |
| **Person** | All pages | Site owner identity with name, social profiles, expertise, and optional job title / employer |
| **Article** | Blog posts only | Headline, dates, author, publisher, description, and cover image for rich search results |
| **BreadcrumbList** | Non-home, non-404 pages | Navigation hierarchy (2 levels for top-level pages, 3 for section content) |

##### Optional Person schema fields

Add these to `params.biography` in your Hugo config to enrich the Person schema:

```yaml
params:
  biography:
    job_title: "Fedora Community Architect"
    employer: "Red Hat"
```

Both fields are optional and guarded with `{{ with }}` — they are omitted from the JSON-LD if not configured.

### Machine-readable index and source files

Toph can publish a `/llms.txt` index and an unmodified copy of the source file behind every published page.
This is **off by default and stays off** unless your site adds `data/llms.yaml` with `enabled: true`.
A theme upgrade alone can never switch it on, and deleting that one file removes every trace of the feature.

Toph ships no default data file, because a working default would mean a theme bump silently started publishing files for every downstream site.
`exampleSite/data/llms.yaml` carries a complete schema with the feature switched on: the demo site publishes a real `/llms.txt`, and that file is the one to copy.

#### What it publishes

Two things, both through `resources.FromString` and `.Publish` rather than through Hugo output formats.
That choice is what keeps the feature data-only: no site needs to edit `outputs`, add front matter to its homepage, or work around the `layout: biography` template lookup.

1. **Source copies** at `/<prefix>/<language>/<content-relative-path>`.
   For example `content/blog/2026/10/post.adoc` is published at `/source/en/blog/2026/10/post.adoc`, and its Arabic translation at `/source/ar/blog/2026/10/post.ar.adoc`.
   The bytes are read straight from the build checkout with `os.ReadFile`, so front matter, comments, shortcodes, and AsciiDoc attributes survive intact.
   `.RawContent` is deliberately not used: it drops front matter.

2. **`/llms.txt`**, in exactly one language, built from the sections you list.
   It is written once per build by whichever language matches `index.language`.

Every eligible page also gets two `<link>` relations in `<head>`:

```html
<link rel="describedby" type="text/plain" href="/llms.txt">
<link rel="alternate" type="text/markdown" href="/source/en/about-me.md">
```

The per-page relation carries the page's real type, so an AsciiDoc page is advertised as `text/asciidoc` and never as Markdown.

#### Which pages are eligible

A page's source is published when it has a backing `.md` or `.adoc` file, is not a draft, is inside its publish window, and has rendered output.
Drafts and future-dated posts stay private **even under `--buildDrafts` or `--buildFuture`**: previewing HTML is not permission to publish a source file.
A page whose effective `build.render` is `link` or `never`, whether set directly or inherited through `cascade`, has no rendered output and is skipped the same way.
`hide_sitemap` and `taxonomy_exclude` are not consulted, because they describe listing behavior; reusing them here would silently drop project pages, which are public.

Generated listing pages have no source file and are simply skipped in the index, which links to their HTML instead.

#### Configuration

```yaml
enabled: true

index:
  enabled: true
  language: en
  title: My Site
  summary: One line, rendered as a blockquote.
  intro: |
    A short paragraph of plain text.

sources:
  enabled: true
  prefix: source
  languages: all
  exclude_sections: []
  exclude_pages: []

sections:
  - title: Pages
    pages: [/]

  - title: Projects
    section: projects

  - title: Writing
    section: blog
    featured:
      - /blog/2024/02/favourite-post
    limit: 20

optional:
  - title: Sitemap
    url: sitemap.xml
```

`index.language` defaults to the site's default content language, read from the site's own configuration rather than from whichever language happens to render first.
`index.title` defaults to that language's site title.

Each entry in `sections` uses exactly one selector: `pages` for an ordered list of page paths, or `section` for a content section's published pages.
Section pages sort by date descending, with path ascending breaking equal dates; Hugo's `sort` is stable, so the tie order is reproducible.
`featured` is an ordered list of page paths inside the section that always lead it, and `limit` caps the chronological fill after duplicates are removed.
Featuring more pages than the limit keeps them all.

`optional` becomes the final `## Optional` section and accepts only `title` and `url`.
A relative `url` is resolved against the site base URL, so a deployment subpath survives; an absolute `url` is left alone.

`languages` accepts `all` or a list of language codes.
An empty list publishes no source files, and membership is exact: selecting `es` never matches `es-mx`.

The opt-in flag, the index language, an unsafe `prefix`, the source language list, a listed page path that does not exist, and a featured page outside its section are checked at build time; each fails or warns with a named diagnostic.
Everything else is used as written, so a malformed section or optional record surfaces as a template error or as missing output rather than a bespoke message.
`enabled` written as the string `"true"` is not the boolean opt-in; the build stays inert and warns.

#### What it does not do

- It does not convert AsciiDoc to Markdown.
  Both formats are published as they are, which is the point: no middle layer rewrites the author's text.
- It does not change any HTML permalink, the sitemap, the RSS feeds, or any existing metadata.
- It does not touch `robots.txt`, and it does not imply a crawling or training policy.
  Content licences still apply to the source copies.
- It does not fetch anything at build time.
- It does not promise a specific HTTP `Content-Type`.
  Hugo knows `text/markdown` and `text/asciidoc`, and the `<link>` elements advertise them, but the host decides the response header.
  GitHub Pages, for example, offers no per-repository MIME mapping. Verify what your host actually returns after deploying.

#### Limitations worth knowing

Published sources are the author's files, not a self-contained reproduction of the build.
Relative links still resolve against the original content location, AsciiDoc `include::` directives are not expanded, and images referenced by a page are not copied alongside it.
Front matter is published too, so review comments and metadata for anything you would not want read before enabling this.
When index generation is enabled, the generated `/llms.txt` replaces a site's own `static/llms.txt`.

#### Turning it off

Set `enabled: false`, or delete `data/llms.yaml`.
Neither removes files already written to an existing `public/` directory, so rebuild into a clean destination:

```bash
hugo --destination /tmp/site-check
```

#### Verifying a build

`.github/scripts/check_llms.py` inspects a finished build directory and needs only the Python standard library:

```bash
python3 .github/scripts/check_llms.py \
  --public public \
  --content content \
  --base-url https://example.org/ \
  --expect enabled
```

Pass `--expect enabled` in CI.
With the default `auto`, a build that lost the feature entirely would look like an intentional opt-out.
`--expect-index` and `--expect-sources` override the two halves independently, `--source-prefix` matches a configured prefix, and `--expect-source` / `--expect-no-source` assert that a specific language-scoped file was or was not published.

The checker validates the index structure, resolves every same-origin link and every rendered-page citation link, compares each published source file with its content original byte for byte, and — when a half of the feature is off — asserts that the build carries no index, no source tree, and no discovery links.
Discovery matching accepts quoted and minified-unquoted attributes, because a minified build writes `rel=describedby`.

`.github/scripts/llms_fixture.sh` runs the enabled checker against the artifact the workflow already built, then builds one small generated site through the disabled cases (absent configuration, `enabled: false`, `enabled: "true"`), exact language selection, and a `render: link` page that must stay out of both the index and the source export.
It never edits `exampleSite/data/llms.yaml`, and CI calls it on every push.

### Shortcodes

Toph provides shortcodes for embedding rich content in blog posts and pages.
Shortcodes work in both Markdown and AsciiDoc content.

#### PDF download

The `pdf-download` shortcode renders a styled download card for local PDF files.
The card displays a PDF icon, document title, optional description, auto-computed file size, and a download button.

##### Parameters

| Parameter     | Required | Description                                     |
|---------------|----------|-------------------------------------------------|
| `file`        | Yes      | Path to the PDF file in `static/` (e.g., `/docs/report.pdf`) |
| `title`       | Yes      | Display title for the document                  |
| `description` | No       | Brief summary of the PDF content                |

##### Usage

```markdown
{{< pdf-download file="/docs/report.pdf" title="Annual Report 2025" >}}
```

With an optional description:

```markdown
{{< pdf-download
    file="/docs/report.pdf"
    title="Annual Report 2025"
    description="Full financial and operational summary for fiscal year 2025." >}}
```

##### File size formatting

File size is computed at build time from the file in `static/` and displayed in SI units:

- Under 1 MB: integer KB (e.g., "54 KB")
- 1 MB to 999 MB: one decimal MB (e.g., "2.3 MB")
- 1 GB and above: one decimal GB (e.g., "1.5 GB")

#### Tweet archive

The `tweet-archive` shortcode embeds a self-hosted archived tweet as a styled card.
Each archived tweet is a Hugo page bundle with its own dedicated URL, images, and metadata — no external dependencies or JavaScript embeds from Twitter/X.

This is designed for preserving tweets from deleted or inaccessible accounts while maintaining full control over the content and SEO.

##### Features

- **Styled card** with author avatar, display name, handle, and "Archived" badge
- **Image grid** that adapts to the number of photos (1: full-width natural aspect ratio, 2: side-by-side, 3: one full-width + two side-by-side, 4: 2×2 grid)
- **Lightbox carousel** — clicking any image opens a full-screen Bootstrap modal carousel starting on the clicked photo
- **Linked @mentions and #hashtags** pointing to their canonical x.com URLs
- **Standalone pages** — each tweet has its own URL at `/tweets/<tweet-id>/` for direct linking
- **SEO-optimized** — tweet pages are indexed in sitemaps with titles containing "Archived Tweet" plus @mentions and #hashtags
- **Accessible** — semantic `<figure>`/`<blockquote>`/`<figcaption>` markup, keyboard-navigable image buttons with `:focus-visible`, descriptive `aria-label` attributes, and `prefers-reduced-motion` support

##### Content model

Each archived tweet lives in `content/tweets/<tweet-id>/` as a Hugo page bundle:

```
content/tweets/1223242916988096512/
  index.md      Front matter + tweet text as Markdown
  photo1.jpg    Attached images (if any)
  photo2.jpg
```

Front matter:

```yaml
---
title: "Archived Tweet — @mbbroberg #metrics"
date: 2020-01-31T13:53:32+00:00
tweet_id: "1223242916988096512"
author: "jflory7"
author_name: "Justin Wheeler"
categories: ["tweets"]
---
```

Tweet body uses standard Markdown.
@mentions are linked as `[@handle](https://x.com/handle)` and #hashtags as `[#tag](https://x.com/hashtag/tag)`.

##### Usage

```markdown
{{< tweet-archive id="1223242916988096512" >}}
```

The `id` parameter must match a content page's `tweet_id` front matter field.

##### Avatar fallback

The card displays the author's profile photo from the `avatar` front matter field.
If not set, it falls back to the site's default image (`params.images[0]`).

### Forms

Toph renders forms that submit to a URL you choose.
Toph stores nothing: the server behind that URL decides what to do with a submission, so it can be a serverless function, a hosted form backend, or a server of your own.
A site has no forms until it adds a `data/forms.yaml`, and a form appears only on a page where an author places it.

#### Define a form

Each top-level key in `data/forms.yaml` is one form.
The key is its name.

```yaml
newsletter:
  action: https://example.com/subscribe
  layout: inline
  title: { en: Get new posts by email, es: Recibe las nuevas entradas }
  submit: Subscribe
  fields:
    - name: email
      type: email
      required: true
      label: { en: Email address, es: Correo electrónico }
```

[`exampleSite/data/forms.yaml`](exampleSite/data/forms.yaml) defines two working forms; the full schema is below.

#### Place a form

```markdown
{{< form name="newsletter" >}}
```

Put the shortcode on a line of its own.
It works the same in Markdown and AsciiDoc.
From a layout, use `{{ partial "form.html" (dict "name" "newsletter" "page" .) }}`.
In an RSS feed the shortcode becomes a link back to the page, because a feed reader cannot submit a form.

#### Form options

| Option | Description |
|--------|-------------|
| `action` | **Required.** The URL to POST to. Must be `https://`; `http://` is accepted only for `localhost` |
| `fields` | **Required.** A list of fields |
| `title`, `description`, `note` | Heading, intro paragraph, and small print under the button |
| `submit` | Button text |
| `layout` | `stacked` (default) or `inline`, which puts the fields and the button on one row from the `md` breakpoint up |

#### Field options

| Option | Description |
|--------|-------------|
| `name` | **Required.** The submitted name. Letters, digits, `-`, `_` |
| `type` | `text` (default), `email`, `tel`, `url`, `number`, `textarea`, `select`, `checkbox` |
| `label` | **Required.** |
| `required` | `true` or `false` |
| `placeholder`, `help` | Placeholder, and a hint linked to the control for screen readers |
| `value`, `checked` | Initial value; for a single checkbox, start ticked |
| `autocomplete` | Defaults to `email`, `tel` or `url` for those types |
| `width` | 1 to 12. Column span from the `md` breakpoint up; full width on a phone |
| `options` | For `select`: a list of maps with `value` and `label` |
| `link` | For a single checkbox: `{ text, url }` appended to the label, e.g. a privacy policy |
| `rows`, `maxlength` | Passed to a `textarea` |

Text options accept a string or a map of language codes, and fall back to the site's default language when one is missing:

```yaml
label: { en: Email address, es: Correo electrónico }
```

#### What the server receives

The body is `application/x-www-form-urlencoded`, which keeps the request a CORS "simple request": no preflight, so the server needs no `OPTIONS` handler.
Besides your fields, every submission carries:

| Field | Meaning |
|-------|---------|
| `form` | The form's key, e.g. `newsletter`. Route on this; there is no need for a separate "list" field |
| `page` | Permalink of the page the form was on |
| `lang` | Language of that page |
| `hp_website` | The honeypot, rendered invisibly. A person never fills it in, so reject a non-empty value |

Do not name a field after one of these; the build fails if you do.

#### Security

Everything the browser sends, a script can send too, so **validation belongs on the server**.
`required`, `type: email`, and the honeypot are conveniences and cheap bot filters, not protection.

What Toph does on its side:

- The build fails for an `action` that is not HTTPS or has no host, and for a malformed field, so a bad definition never ships.
- Authored text and values are escaped by Hugo, and nothing in the form feature uses `safeHTML`, `safeJS` or `safeURL`.
- No third-party script or request is added to the page; the form is a plain `<form method="post">`.

If your site sets a Content Security Policy, allow the endpoint in `form-action`.
Toph has no CAPTCHA support yet.

#### Without JavaScript

The form is a plain `<form method="post">`, so JavaScript is not required for it to work, and Toph ships no form-submission script of its own.
The browser navigates to the server's reply, so the endpoint should answer with a page or a redirect.

#### Custom rendering

Two levels, from least to most work:

1. **CSS.** Styles live in `assets/css/components/_form.css`. Override them from your site's stylesheet using the classes `toph-form`, `toph-form__title`, `toph-form__field`, and `toph-form__submit`.
2. **Override the partial.** There is no per-field override hook; a site that needs different field markup overrides `layouts/partials/form.html` or `layouts/partials/form/field.html` directly, the normal Hugo way.
   `layouts/partials/form/field.html` is the reference implementation.
   Use `partial "form/text.html" .field.label` to resolve per-language text.

#### Accessibility

Every control has a real `<label>`, required fields are announced as "required", and hints are linked with `aria-describedby`.
The honeypot is hidden with `visually-hidden` and `aria-hidden`, and is removed from the tab order.
Forms are hidden in print.

### CSS architecture

Toph uses Hugo's `css.Build` function to bundle modular CSS files into a single stylesheet at build time.
The bundle is minified before fingerprinting so its URL stays consistent across checkout paths.
`hugo server` includes a linked source map for inspecting the original CSS files in the browser.
The generated syntax palettes are imported through `css.Build` into the same stylesheet.
The source CSS is organized under `assets/css/` in four directories:

```
assets/css/
  main.css                 @import entrypoint (no rules, only imports)
  base/                    Variables, global styles, navbar, main content area
  components/              Cover image, hero, blockquotes & verses, PDF download, forms, tweet archive, team card grid, post metadata, post nav, code blocks, footer
  taxonomy/                Sort controls, term excerpts, categories grid, tags word cloud
  blog/                    Recent posts, blog archive accordion
```

All neutral/utility colors (text, borders, backgrounds, shadows) are defined in `data/style.yaml`, which holds a parallel `light:` and `dark:` value for every key.
Brand colors (`--primary`, `--secondary`, `--accent-color`) and fonts come from Hugo config.
Both sets are injected as CSS custom properties at build time, so no CSS file contains a literal color.

To override a neutral value for your site, create a matching `data/style.yaml` in your site root — Hugo merges it over the theme's.
Keep the `light:`/`dark:` nesting; a flat key is silently ignored.

To add new CSS for a new component, create a new `_component-name.css` file in the appropriate directory and add an `@import` line to `main.css`.

### Syntax highlighting

Language-labelled Markdown fences use class-based Chroma highlighting automatically.
Code uses the Modus Operandi palette in light mode and Modus Vivendi in dark mode, including automatic mode without JavaScript.
Printed code uses the light palette.
Fences without a language stay plain with Hugo's default settings.
A site can replace Toph's behavior by providing its own code-block render hook in `layouts/_default/_markup/render-codeblock.html`.
The theme hook uses the theme palettes in place of `markup.highlight.style` and overrides `markup.highlight.noClasses` for the fences it renders.

For consistent highlighting with Hugo's [`highlight` shortcode](https://gohugo.io/shortcodes/highlight/) and [`transform.Highlight` function](https://gohugo.io/functions/transform/highlight/), set `markup.highlight.noClasses` to `false` in your site's Hugo configuration.
For AsciiDoc highlighting, install Asciidoctor and Rouge with `gem install asciidoctor rouge`.

The [example site](exampleSite/config.yaml) enables both:

```yaml
markup:
  asciidocExt:
    preserveTOC: true
    attributes:
      source-highlighter: rouge
      rouge-css: class
  highlight:
    noClasses: false
```

Merge the relevant settings into your site's existing `markup` configuration.
The `preserveTOC` setting controls AsciiDoc tables of contents independently of highlighting.
Once enabled, Rouge uses the same color palettes as Markdown.
Source blocks without a supported Rouge lexer remain readable as plain code.
If you enable Rouge without installing the gem, Asciidoctor warns and renders the source as plain code.
Sites that do not enable Rouge can continue to render AsciiDoc without it.

### Print stylesheet

Toph includes a print stylesheet that produces clean, readable output when a page is printed or saved as PDF.
No configuration is needed — the styles apply automatically via `@media print`.

When printing:
- The fixed navbar is hidden
- Interactive elements (carousels, lightbox modals, heading anchors, pagination, post navigation) are removed
- External link URLs are shown in parentheses after the link text
- Colors are simplified to black text on a white background
- Images and headings avoid breaking across page boundaries
- Page numbers ("Page X of Y") appear at the bottom of each page (Chromium-based browsers; Firefox users can enable page numbers via the print dialog)

### Homepage and layout setup

Toph provides modular layouts and intentionally does not ship a hardcoded homepage template (`layouts/index.html`).
This gives downstream site authors complete architectural freedom to design their own homepage experience.

To use the personal biography and portfolio layout for your homepage, declare `layout: biography` in your `_index.md` or `_index.adoc` front matter:

```yaml
---
layout: biography
---
```

The `biography` layout includes the hero section, optional hire-me banner, body content, recent blog posts, project profiles, and the team member grid.
This layout can also be applied to standalone pages (such as an `/about` page) by setting `layout: biography` in the page front matter.

### Custom colors and fonts

Toph supports quick and easy customization of colors and fonts in the Hugo config file.
The site features four colors and three fonts used across all layouts:

* **Colors**:
  * Primary:
    Dominant color used across all layouts in highly visible locations.
  * Secondary:
    Background or secondary color.
    Most notable use in background color of all pages.
  * Accent:
    Color to accent or emphasize content in contrast to the primary color.
  * Background:
    Page background.
    Defaults to the secondary color in light mode and `#121212` in dark mode.
* **Fonts**:
  * Default:
    Used as typeface for almost all content across the site.
  * Title:
    Used in page titles only.
  * Header:
    Used in all headers other than the page title.

#### How to use

Include the following in your Hugo configuration file:

**YAML**:

```yaml
params:
  colors:
    light:
      primary: darkorchid
      secondary: linen
      accent: darkslateblue
      background: linen
    dark:
      primary: "#9932CC"
      secondary: "#f5f0fa"
      accent: "#6D64A2"
      background: "#121212"
  fonts:
    default: Open Sans
    default_weight: 500
    title: Bungee Shade
    title_weight: 700
    header: Roboto Slab
    header_weight: 500
```

Font weights can be specified as numbers (e.g., `700`, `500`) or Google Fonts query syntax (e.g., `":wght@500"`).
Configured weights are applied directly to headings and body text via CSS custom properties.

**TOML**:

```toml
[params.colors.light]
primary = "darkorchid"
secondary = "linen"
accent = "darkslateblue"
background = "linen"

[params.colors.dark]
primary = "#9932CC"
secondary = "#f5f0fa"
accent = "#6D64A2"
background = "#121212"

[params.fonts]
default = "Open Sans"
title = "Bungee Shade"
header = "Roboto Slab"
```

The `colors.dark` block is optional: `primary`, `secondary`, and `accent` fall back to their `colors.light` counterparts, and `background` falls back to `#121212`.
Keep the `light:`/`dark:` nesting — a flat `colors.primary` key is silently ignored.

Each `fonts.*` family must be a [Google Fonts](https://fonts.google.com/) family name.
Toph downloads it **at build time** and republishes the font files from your own site, so visitors never contact Google — this keeps third-party connections off the critical render path.
Two consequences are worth knowing: your build machine (and CI) needs network access, and an unrecognized family name yields no web font at all.
If the fetch fails, Toph falls back to the Google Fonts CDN and prints a warning rather than failing the build.
Omit a `fonts.*` key entirely to use the browser's default for that role.

### Hero section

The hero section displays a profile photo or brand logo, tagline, social media links, and an optional about link.
Configure the image shape via `params.hero.shape`:

```yaml
params:
  hero:
    shape: circle  # "circle" (default), "square", or "none"
```

Use `"circle"` for personal portrait headshots and `"square"` (or `"none"`) for uncropped organizational logos, brand marks, and rectangular vector artwork.

### Light and dark mode

Toph ships both modes.
Set `params.color_mode` to choose the site's behavior:

| Value | Behavior |
|-------|----------|
| `auto` (default) | Follow the visitor's operating system preference, with a navbar toggle to override it |
| `light` | Light mode only; no toggle, no dark CSS emitted |
| `dark` | Dark mode only |

```yaml
params:
  color_mode: auto
```

The toggle stores its choice in `localStorage`, so a visitor's override persists across pages and visits.
When JavaScript is unavailable, `auto` still honors the OS preference through a `prefers-color-scheme` fallback.

Neutral colors — text, borders, and surfaces — are not configurable per site.
They live in the theme's `data/style.yaml`, tuned to meet WCAG AA contrast in both modes.

### Internationalization

Toph supports multilingual sites with built-in translations for four languages:

| Language | Code | Notes |
|----------|------|-------|
| English  | `en` | Default |
| Arabic   | `ar` | Right-to-left (RTL) layout |
| Hindi    | `hi` | |
| Spanish  | `es` | |

Translation strings are stored in `i18n/{en,es,ar,hi}.yaml`.
All navigation labels, footer text, 404 page messages, and UI strings are localized.

To enable multiple languages, configure the `languages` section in your Hugo config.
See the [Hugo multilingual documentation](https://gohugo.io/content-management/multilingual/) for details.


## Contributing

There are a few ways to contribute to this theme.

### Share feedback

[Open a new issue to report bugs and request new features.](https://github.com/justwheel/toph-hugo-theme/issues/new)

### Contribute code

Fork and clone this repository.
Then, open a Pull Request when you have changes to propose.


## Legal

Licensed under the [Mozilla Public License 2.0](https://www.mozilla.org/en-US/MPL/ "About the Mozilla Public License") (MPL-2.0).
From [_choosealicense.com_](https://choosealicense.com/licenses/mpl-2.0/):

> Permissions of this weak copyleft license are conditioned on making available source code of licensed files and modifications of those files under the same license (or in certain cases, one of the GNU licenses).
> Copyright and license notices must be preserved.
> Contributors provide an express grant of patent rights.
> However, a larger work using the licensed work may be distributed under different terms and without source code for files added in the larger work.
