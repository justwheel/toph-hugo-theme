---
title: "Keyboard navigation in Toph"
date: 2026-12-30
categories: ["announcements"]
tags: ["toph", "accessibility"]
description: "Use the skip link, find keyboard focus, and orient yourself on paginated and missing pages."
---

Toph now offers a **Skip to content** link on every page.
It works without JavaScript and needs no site configuration.

## Try the keyboard controls

1. Reload this page and press Tab.
   The skip link appears at the top of the page.
2. Press Enter to move focus to the main content.
3. Press Tab again to continue through the article.
   When a heading permalink receives focus, its link icon and focus outline become visible.
   Press Enter to open a link to that heading.

Links, buttons, and disclosure controls show a focus outline as you move through the page with the keyboard.

## Find your place

On paginated lists, the numbered link for the current page exposes its current state to assistive technology.
If a page is missing, the error page has one heading and a link back to the homepage in the site's active language.

Try following the [link to the team page]({{< relref "/team" >}}) with the keyboard.

## Read team photo credits

Team cards now show photo credits below the images, where you can read them without hovering.
The adjacent name identifies the person, so screen readers can skip the decorative portrait.
If you maintain a Toph site, use `title_text` on the team member's page to supply the credit.
