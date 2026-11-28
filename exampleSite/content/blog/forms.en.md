---
title: "Forms in Toph: Newsletter and Contact"
date: 2026-11-28
draft: false
categories:
  - "announcements"
  - "features"
tags:
  - "toph"
  - "hugo"
  - "forms"
author: "Toph Development Team"
description: "Define a form in a data file, place it with a shortcode, and let your own server decide what to do with the submission."
---

Toph can render forms that submit to a URL you choose.
A site has no forms until it adds `data/forms.yaml`, and a form appears only where an author places it.

## A newsletter box

{{< form name="newsletter" >}}

## A contact form

{{< form name="contact" >}}

## How it works

Each form is a plain HTML form, so it works without JavaScript.
When JavaScript is available, the submission happens in the page and the result is announced to screen readers.
Toph stores nothing: the server behind the URL decides what to do with the data.
