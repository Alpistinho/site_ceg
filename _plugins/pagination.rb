# frozen_string_literal: true

# Minimal, dependency-free replacement for jekyll-paginate: turns the post list
# into WordPress-style archives at /page/2/, /page/3/, ... (the first page is the
# regular index.html). `home.html` renders `paginator` when it is present.
module CegStatic
  class PaginationPage < Jekyll::PageWithoutAFile
    def initialize(site, page_number, posts, total_pages)
      super(site, site.source, "", "index.html")
      data["layout"] = "home"
      data["permalink"] = site.config.fetch("posts_page_path", "/page/:num/").gsub(":num", page_number.to_s)
      data["paginator"] = {
        "posts"       => posts,
        "page"        => page_number,
        "per_page"    => site.config.fetch("posts_per_page", 7),
        "total_pages" => total_pages,
      }
    end
  end

  class PaginationGenerator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      per_page = site.config.fetch("posts_per_page", 7).to_i
      return if per_page < 1

      posts = site.posts.docs.sort_by { |doc| doc.date }.reverse
      total_pages = [(posts.length.to_f / per_page).ceil, 1].max

      (2..total_pages).each do |number|
        slice = posts[(number - 1) * per_page, per_page] || []
        site.pages << PaginationPage.new(site, number, slice, total_pages)
      end
    end
  end
end
