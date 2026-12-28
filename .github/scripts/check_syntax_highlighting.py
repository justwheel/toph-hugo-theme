"""Check Pages highlighting and the Markdown render hook's independent defaults."""

import base64
import hashlib
import re
import subprocess
import sys
from html.parser import HTMLParser
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.parse import urlsplit


class HighlightedPage(HTMLParser):
    def __init__(self, path, block_class):
        super().__init__()
        self.block_class = block_class
        self.in_block = False
        self.highlighted_blocks = 0
        self.tokens = set()
        self.stylesheets = []
        self.feed(path.read_text(encoding="utf-8"))
        self.close()

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = attrs.get("class", "").split()
        if tag == "pre":
            self.in_block = self.block_class in classes
            if self.in_block:
                assert attrs.get("tabindex") == "0", f"{self.block_class} block must be keyboard-scrollable"
                self.highlighted_blocks += 1
        if self.in_block:
            assert not re.search(r"(?:^|;)\s*(?:color|background(?:-color)?)\s*:",
                                 attrs.get("style", ""), re.I), "Inline syntax colors"
            if tag == "span":
                self.tokens.update(classes)
        if tag == "link" and attrs.get("rel") == "stylesheet":
            self.stylesheets.append(attrs)

    def handle_endtag(self, tag):
        if tag == "pre":
            self.in_block = False


def main(public):
    stylesheets = list((public / "css").glob("main.*.css"))
    assert len(stylesheets) == 1, f"Expected one main stylesheet, found {stylesheets}"
    stylesheet, = stylesheets
    assert not list((public / "css").glob("*chroma*.css")), "Published an intermediate Chroma stylesheet"
    assert not (public / "css/syntax-highlighting.css").exists(), "Published the syntax stylesheet separately"

    css_bytes = stylesheet.read_bytes()
    css = css_bytes.decode("utf-8")
    scope = r":is\(\.chroma,\s*\.rouge\)"
    assert re.search(scope, css), "Missing shared Chroma/Rouge styling"
    assert re.search(r':root\[data-bs-theme=["\']?dark["\']?\]\s+' + scope, css), "Missing explicit dark palette"
    assert re.search(r"@media screen and\s*\(prefers-color-scheme:\s*dark\)\s*\{\s*"
                     r":root:not\(\[data-bs-theme\]\)\s+" + scope, css), "Missing no-JavaScript dark palette"
    assert "toph-chroma-dark" not in css, "Unreplaced placeholder selector"
    integrity = "sha256-" + base64.b64encode(hashlib.sha256(css_bytes).digest()).decode("ascii")

    for slug, block_class, string_token in (
        ("hello-world", "chroma", "s2"),
        ("llms-txt", "rouge", "s"),
    ):
        page = HighlightedPage(public / "blog" / slug / "index.html", block_class)
        assert string_token in page.tokens, f"Missing class-based string highlighting for {slug}"
        main_links = [
            link for link in page.stylesheets
            if Path(urlsplit(link.get("href", "")).path).name == stylesheet.name
        ]
        assert len(main_links) == 1, f"Expected one main stylesheet link for {slug}, found {len(main_links)}"
        assert main_links[0].get("integrity") == integrity, (
            f"Missing or incorrect main stylesheet integrity for {slug}"
        )
    print("Markdown and AsciiDoc use class-based highlighting and share the fingerprinted stylesheet.")


def check_fence_defaults():
    theme = Path(__file__).resolve().parents[2]
    with TemporaryDirectory(prefix="toph-highlight-") as temporary:
        site = Path(temporary)
        (site / "themes").mkdir()
        (site / "themes/toph").symlink_to(theme, target_is_directory=True)
        (site / "layouts").mkdir()
        (site / "layouts/home.html").write_text("{{ .Content }}", encoding="utf-8")
        (site / "content").mkdir()
        (site / "content/_index.md").write_text(
            '```bash\necho "default fence"\n```\n\n'
            '```bash {noClasses=true}\necho "inline requested"\n```\n\n'
            '```\nplain fence\n```\n',
            encoding="utf-8",
        )
        for name, markup in (
            ("default", ""),
            ("explicit-inline", "[markup.highlight]\nnoClasses = true\n"),
        ):
            (site / "hugo.toml").write_text(
                'theme = "toph"\nbaseURL = "https://example.org/"\n' + markup,
                encoding="utf-8",
            )
            subprocess.run(
                ["hugo", "--destination", name, "--cacheDir", str(site / "cache")],
                cwd=site, check=True,
            )
            output = site / name / "index.html"
            page = HighlightedPage(output, "chroma")
            assert page.highlighted_blocks == 2 and "s2" in page.tokens, (
                f"Expected both Markdown fences to use Chroma classes with {name} settings"
            )
            assert '<pre tabindex="0"><code>plain fence\n</code></pre>' in output.read_text(encoding="utf-8"), (
                f"Expected the unlabelled fence to remain plain with {name} settings"
            )
    print("Markdown fences use classes even without site configuration or when inline colors are requested.")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
    check_fence_defaults()
