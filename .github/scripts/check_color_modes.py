"""Check automatic color modes and dark text parity without JavaScript."""

import os
from urllib.parse import urljoin

from playwright.sync_api import sync_playwright


VISIBLE_TEXT_COLORS = """
() => {
    const text = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
    const range = document.createRange();
    const samples = {};
    const probe = document.createElement("span");
    probe.hidden = true;
    document.head.append(probe);
    const colors = new Map();
    function normalize(color) {
        if (!colors.has(color)) {
            // Use the same serialization for rgb() and color(srgb ...).
            const relativeColor = `color(from ${color} srgb r g b / alpha)`;
            if (!CSS.supports("color", relativeColor)) throw new Error(`Cannot normalize ${color}`);
            probe.style.color = relativeColor;
            colors.set(color, getComputedStyle(probe).color);
        }
        return colors.get(color);
    }
    while (text.nextNode()) {
        const node = text.currentNode;
        const element = node.parentElement;
        const label = node.textContent.trim();
        if (!label || element.closest("#theme-toggle, script, style, noscript, template")) continue;

        range.selectNodeContents(node);
        const style = getComputedStyle(element);
        if (style.visibility !== "visible" ||
            !Array.from(range.getClientRects()).some(rect => rect.width && rect.height)) continue;

        const path = [];
        const backgrounds = [];
        const opacity = [];
        for (let current = element; current; current = current.parentElement) {
            const siblings = current.parentElement?.children ?? [current];
            const sameTag = Array.from(siblings).filter(sibling => sibling.localName === current.localName);
            path.unshift(`${current.localName}:nth-of-type(${sameTag.indexOf(current) + 1})`);
            const surface = getComputedStyle(current);
            if (surface.backgroundColor !== "rgba(0, 0, 0, 0)" || surface.backgroundImage !== "none") {
                backgrounds.push([normalize(surface.backgroundColor), surface.backgroundImage]);
            }
            if (surface.opacity !== "1") opacity.push(surface.opacity);
        }
        if (opacity.includes("0")) continue;

        const index = Array.from(element.childNodes).indexOf(node);
        samples[`${path.join(" > ")} [text ${index}]`] = {
            label,
            foreground: normalize(style.color),
            backgrounds,
            opacity,
            syntax: Boolean(element.closest("pre.chroma span.nt, pre.rouge span.nt")),
        };
    }
    probe.remove();
    return samples;
}
"""


def compare_dark_text(path, with_js, without_js):
    assert with_js and without_js, f"{path}: no visible text to compare"
    if path:
        assert any(sample["syntax"] for sample in with_js.values()), f"{path}: missing syntax tokens"
    differences = [
        f"{element}\n  with JavaScript: {with_js.get(element)}\n  without JavaScript: {without_js.get(element)}"
        for element in sorted(with_js.keys() | without_js.keys())
        if with_js.get(element) != without_js.get(element)
    ]
    assert not differences, (
        f"{path or '/'}: dark color mismatch in {len(differences)} text samples:\n"
        + "\n".join(differences[:10])
    )
    print(f"{path or '/'}: {len(with_js)} visible text samples match in dark mode")


def main():
    base_url = os.environ["AUDIT_URL"]
    paths = ("", "blog/hello-world/", "ar/blog/llms-txt/")
    dark_samples = {}
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch()
        for scheme, javascript in (("light", True), ("dark", True), ("dark", False)):
            with browser.new_context(
                color_scheme=scheme, java_script_enabled=javascript, reduced_motion="reduce"
            ) as context:
                page = context.new_page()
                for path in paths:
                    response = page.goto(urljoin(base_url, path))
                    assert response and response.ok, path
                    root = page.locator("html")
                    assert root.get_attribute("data-bs-theme") == (scheme if javascript else None), path
                    toggle = page.locator("#theme-toggle")
                    assert toggle.is_visible() == javascript, path
                    if javascript:
                        assert toggle.get_attribute("aria-pressed") == str(scheme == "dark").lower(), path
                    if scheme == "dark":
                        colors = page.evaluate(VISIBLE_TEXT_COLORS)
                        if javascript:
                            dark_samples[path] = colors
                        else:
                            compare_dark_text(path, dark_samples[path], colors)
                    print(f"{path or '/'}: automatic {scheme}, JavaScript {'on' if javascript else 'off'}")
        browser.close()


if __name__ == "__main__":
    main()
