"""Check automatic light and dark rendering on Markdown and AsciiDoc pages."""

import os
from urllib.parse import urljoin

from playwright.sync_api import sync_playwright


def main():
    base_url = os.environ["AUDIT_URL"]
    paths = ("blog/hello-world/", "ar/blog/asciidoc-blogging/")
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch()
        for scheme, javascript in (("light", True), ("dark", True), ("dark", False)):
            with browser.new_context(color_scheme=scheme, java_script_enabled=javascript) as context:
                page = context.new_page()
                expected_background = "rgb(248, 249, 250)" if scheme == "light" else "rgb(18, 18, 18)"
                for path in paths:
                    response = page.goto(urljoin(base_url, path), wait_until="domcontentloaded")
                    assert response and response.ok, path
                    root = page.locator("html")
                    assert root.get_attribute("data-bs-theme") == (scheme if javascript else None), path
                    toggle = page.locator("#theme-toggle")
                    assert toggle.is_visible() == javascript, path
                    if javascript:
                        assert toggle.get_attribute("aria-pressed") == str(scheme == "dark").lower(), path
                    background = page.locator("body").evaluate("(body) => getComputedStyle(body).backgroundColor")
                    assert background == expected_background, (path, scheme, background)
                    print(f"{path}: {scheme}, JavaScript {'on' if javascript else 'off'}")
        browser.close()


if __name__ == "__main__":
    main()
