---
title: "Formularios en Toph: boletín y contacto"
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
description: "Define un formulario en un archivo de datos, colócalo con un shortcode y deja que tu propio servidor decida qué hacer con el envío."
---

Toph puede mostrar formularios que envían a una URL que tú eliges.
Un sitio no tiene formularios hasta que añade `data/forms.yaml`, y un formulario solo aparece donde un autor lo coloca.

## Un cuadro de boletín

{{< form name="newsletter" >}}

## Un formulario de contacto

{{< form name="contact" >}}

## Cómo funciona

Cada formulario es un formulario HTML normal, así que funciona sin JavaScript.
Cuando hay JavaScript, el envío ocurre en la página y el resultado se anuncia a los lectores de pantalla.
Toph no guarda nada: el servidor detrás de la URL decide qué hacer con los datos.
