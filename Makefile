# Convenience targets.
#
#   make build     build the site into _site/
#   make serve     preview at http://127.0.0.1:4000
#   make clean     drop _site/ and caches
#
# `JEKYLL` can be overridden, e.g. `make build JEKYLL="bundle exec jekyll"`.
# The default skips Bundler for machines where `bundle install` cannot build the
# native gems in Gemfile.lock (eventmachine, bigdecimal); plain `jekyll` still
# reads the Gemfile unless JEKYLL_NO_BUNDLER_REQUIRE is set.
JEKYLL ?= JEKYLL_NO_BUNDLER_REQUIRE=true jekyll

.PHONY: build serve clean

build:
	$(JEKYLL) build

serve:
	$(JEKYLL) serve

clean:
	rm -rf _site .jekyll-cache .jekyll-metadata
