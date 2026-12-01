# site_ceg — build source of the static mirror of guanabara.org.br

Jekyll source for a static mirror of **[guanabara.org.br](https://guanabara.org.br/)**,
the website of *Centro Excursionista Guanabara* (CEG), a mountaineering club based
in Lapa, Rio de Janeiro.

This repository contains **only what is needed to build the site and to keep
adding content**. The generated website is published from a separate repository:

* **Generated site (serve this):** <https://github.com/Alpistinho/static.guanabara.org>
* **Migration tooling** (WordPress importer/converter, original backup) is *not*
  part of this repository and is not needed to build or edit the site.

## Coverage

The mirror reproduces the whole published WordPress site:

| | |
| --- | --- |
| Pages | 50 |
| Posts | 162 |
| Category archives | 23 |
| Author archives | 5 |
| Paginated listings | 24 (`/page/2/` … `/page/24/`) |
| Media files | 756 (images, PDFs, bulletins) |

URLs follow the WordPress ones minus its `/index.php` front controller:
`/index.php/2026/11/28/slug/` → `/2026/11/28/slug/`, `/index.php/sobre/` → `/sobre/`.

## Quick start

```bash
bundle install          # or: gem install jekyll -v 4.4.1
make build              # -> _site/
make serve              # -> http://127.0.0.1:4000
```

Then open `_site/index.html` directly in a browser — the output works over
`file://`, no web server required.

If `bundle install` fails on native gems (`eventmachine`, `bigdecimal`), build
without Bundler:

```bash
make build JEKYLL="JEKYLL_NO_BUNDLER_REQUIRE=true jekyll"
```

## Repository layout

```
_config.yml        permalinks, post pagination, kramdown settings
Gemfile            jekyll 4.4.1
index.html         home page (hero + latest posts + menus)
_layouts/          default, home, page, post, archive
                   (category.html and author.html are thin wrappers around archive)
_includes/         head, header, nav-desktop, nav-mobile, mobile-drawer, footer,
                   post-list, post-card, entry-taxonomies, entry-meta,
                   embed, gallery, boletins, pagination
_data/             navigation.yml, categories.yml, sede.yml,
                   galleries/<slug>.yml and boletins.yml (generated)
_plugins/          relative_links.rb (file://-safe links), pagination.rb
paginas/           pages — 50 imported + 23 category + 5 author archives,
                   plus one hand-written example (localizacao-jekyll.md)
_posts/            162 posts, YYYY-MM-DD-slug.md
assets/            css/, js/, img/, media/, files/
templates/         copyable starting points for new content
Makefile           build / serve / clean
```

## Content model

Everything is plain Jekyll: a Markdown body plus YAML front matter.

* `_data/` holds values that repeat — see [`_data/sede.yml`](_data/sede.yml)
  (address, meeting schedule, map URL), [`_data/navigation.yml`](_data/navigation.yml)
  (menus) and [`_data/categories.yml`](_data/categories.yml) (category labels).
* `_includes/` holds repeated markup — [`_includes/embed.html`](_includes/embed.html)
  (responsive iframe), [`_includes/gallery.html`](_includes/gallery.html),
  [`_includes/boletins.html`](_includes/boletins.html).
* [`paginas/localizacao-jekyll.md`](paginas/localizacao-jekyll.md) is a compact
  reference: Markdown + Liquid, `site.data.sede`, `{% include embed.html %}`
  and `{% link %}` for cross-references.

### A new page

1. Create `paginas/<slug>.md` (or `.html` if you need raw markup):

   ```markdown
   ---
   layout: page
   title: Contato
   permalink: /contato/
   ---

   ## Reuniões

   Toda **quinta-feira**, a partir das **{{ site.data.sede.reunioes.horario }}**.

   {% include embed.html src=site.data.sede.mapa.embed title="Mapa da sede" %}
   ```

2. Optionally add it to a menu in `_data/navigation.yml`:

   ```yaml
   - title: Contato
     url: /contato/
   ```

3. `make build` → `_site/contato/index.html`.

Starters: [`templates/page.md`](templates/page.md), [`templates/page.html`](templates/page.html).

### A new post

Create `_posts/YYYY-MM-DD-<slug>.md` (the date prefix is mandatory):

```yaml
---
layout: post
title: Título do post
date: 2026-12-01 10:00:00 -0300
author: guanabara
author_slug: guanabara
categories:
- ceg
card_image: /assets/media/uploads/2026/12/capa-768x432.jpg
image_full: /assets/media/uploads/2026/12/capa.jpg
excerpt: Resumo curto para a listagem.
---

Primeiro parágrafo do post.
```

The URL comes from `permalink` in `_config.yml` (`/:year/:month/:day/:title/`).
The post appears automatically on the home grid, in its category archive, in its
author archive and in the paginated listings (`posts_per_page: 7`).

`card_image` and `image_full` are optional; without them the card renders without
a thumbnail. Starter: [`templates/post.md`](templates/post.md).

### A new category or author

The archive page is a normal page with a `category_slug` (or `author_slug`) in its
front matter — copy [`paginas/categoria-ceg.md`](paginas/categoria-ceg.md) and
adjust it, then add the label to `_data/categories.yml` if the menu shows it.

### Images and files

* Images → `assets/media/...`, PDFs/ZIPs → `assets/files/...`.
* Reference them with a **site-absolute** path (`/assets/media/uploads/2026/12/foto.jpg`).
  A post-write hook rewrites site-absolute `href`/`src` into paths relative to the
  current page and appends `index.html` to directory targets, so the output also
  works when opened with `file://`.
* The build prints `Broken link: <path>` for any site-absolute reference that does
  not resolve to a built file — useful to catch typos and missing uploads.

## Plugins

Two small local plugins in `_plugins/` (loaded because `safe: false`, the default):

* **`relative_links.rb`** — exposes the `relative_link` filter and rewrites links
  after write, so the generated tree is browsable offline. It also reports broken
  site-absolute links.
* **`pagination.rb`** — WordPress-style listing pagination: a generator creates
  `/page/2/` … `/page/24/` from `posts_per_page` and `posts_page_path`. Templates
  read `page.paginator`, not the bare `paginator` variable used by
  `jekyll-paginate`.

## Notes and known gaps

* 21 MP3 files, 12 image variants and the 13 `bwg_gallery` URLs were already dead
  or unmirrorable upstream; those links still exist in the content.
* NextGEN gallery chrome ("Image 1 of *n*") is intentionally dropped; the gallery
  markup is re-generated from `_data/galleries/*.yml`.
* Content is © Centro Excursionista Guanabara, reproduced here for the club's own
  static mirror.
