---
layout: page
title: Título da página
permalink: /nome-da-pagina/
---

## Seção

Texto em **Markdown** (kramdown/GFM). Listas, tabelas e citações funcionam:

* item
* item

| Coluna | Outra |
| --- | --- |
| valor | valor |

## Dados reutilizáveis

Endereço da sede: {{ site.data.sede.endereco | join: " — " }}

## Include

{% include embed.html src="https://www.google.com/maps/embed?pb=..." title="Mapa" %}

## Links internos

Use o caminho do WordPress — o build converte para um caminho relativo seguro:

* [Associe-se](/associe-se/)
* [Associe-se via `{% raw %}{% link %}{% endraw %}`]({% link paginas/associe-se.md %})

## Imagem

Envie o arquivo para `assets/media/` e referencie com caminho absoluto:

`![Descrição](/assets/media/uploads/2026/12/foto.jpg)`
