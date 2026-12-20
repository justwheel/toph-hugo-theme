"""Check the example site's Markdown and AsciiDoc output from the Pages build."""

import base64
import hashlib
import re
import sys
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlsplit


class HighlightedPage(HTMLParser):
    def __init__(self, path, block_class):
        super().__init__()
        self.block_class = block_class
        self.in_block = False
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
        stylesheets = [link for link in page.stylesheets
                       if urlsplit(link["href"]).hostname != "fonts.googleapis.com"]
        assert len(stylesheets) == 3, f"Unexpected stylesheet count for {slug}"
        assert any(
            Path(urlsplit(link["href"]).path).name == stylesheet.name and link.get("integrity") == integrity
            for link in stylesheets
        ), f"Missing or incorrect main stylesheet integrity for {slug}"
    print("Markdown and AsciiDoc use class-based highlighting and share the fingerprinted stylesheet.")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
