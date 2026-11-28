---
title: "النماذج في Toph: النشرة والتواصل"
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
description: "عرّف نموذجًا في ملف بيانات، وضعه بواسطة shortcode، ودع خادمك يقرر ما يفعله بالإرسال."
---

يستطيع Toph عرض نماذج ترسل إلى عنوان تختاره.
لا يملك الموقع نماذج حتى يضيف `data/forms.yaml`، ولا يظهر النموذج إلا حيث يضعه الكاتب.

## مربع النشرة الإخبارية

{{< form name="newsletter" >}}

## نموذج تواصل

{{< form name="contact" >}}

## كيف يعمل

كل نموذج هو نموذج HTML عادي، لذلك يعمل دون JavaScript.
عند توفر JavaScript يتم الإرسال داخل الصفحة ويُعلَن الناتج لقارئات الشاشة.
لا يخزّن Toph شيئًا: الخادم خلف العنوان يقرر ما يفعله بالبيانات.
