---
layout: page
title: Localização (Jekyll nativo)
permalink: /localizacao-jekyll/
---

## Nossa sede

{% for linha in site.data.sede.endereco %}{{ linha }}<br>{% endfor %}

As reuniões acontecem todas as **{{ site.data.sede.reunioes.dia }}s**, a partir das
**{{ site.data.sede.reunioes.horario }}**. Apareça para conhecer o clube, tirar
dúvidas e combinar as excursões do fim de semana.

{% include embed.html src=site.data.sede.mapa.embed title="Mapa da sede do CEG" height=450 %}

[Exibir mapa ampliado]({{ site.data.sede.mapa.link }})

## Contato

| Assunto | Como falar com o clube |
| --- | --- |
| Reuniões e excursões | Compareça a uma reunião, {{ site.data.sede.reunioes.dia }}s às {{ site.data.sede.reunioes.horario }} |
| Dúvidas por e-mail | <{{ site.data.sede.email }}> |
| Filiação | [Página Associe-se]({% link paginas/associe-se.md %}) |

> Esta página é uma versão de demonstração escrita em **Markdown + Liquid**,
> usando `_data/sede.yml` e o include `_includes/embed.html`. A página original,
> importada do WordPress, continua em [Localização](/localizacao/).
