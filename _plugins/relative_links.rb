# frozen_string_literal: true

require "pathname"

# Makes the generated site browsable straight from disk (file://):
#
# * `relative_link` (Liquid filter) turns a site-absolute path into a path
#   relative to the page being rendered.
# * A post-build hook rewrites the HTML so that site-absolute links authored in
#   content (`/assets/img/x.jpg`, `/index.php/sobre/`) become relative, and so
#   that directory targets include `index.html` — browsers do not serve an
#   index file for a file:// directory.
module CegStatic
  module RelativeLinkFilter
    ABSOLUTE_URL = %r{\A(?:[a-z][a-z0-9+.\-]*:|//|#)}i

    def relative_link(target)
      target = target.to_s
      return target if target.empty? || target.match?(ABSOLUTE_URL)

      page_url = @context.registers[:page]["url"].to_s
      segments = page_url.split("/").reject(&:empty?)
      depth = segments.length
      depth -= 1 unless page_url.end_with?("/")

      prefix = depth.positive? ? "../" * depth : "./"
      prefix + target.sub(%r{\A/}, "")
    end
  end

  module DirectoryLinkFixer
    ATTRIBUTE = /\b(href|src)=(["'])([^"']*)\2/i
    SKIP = %r{\A(?:[a-z][a-z0-9+.\-]*:|//|#)}i
    SAFE = %r{[A-Za-z0-9\-._~!$&'()*+,;=:@/]}

    module_function

    # `Estatuto%20aprovada...pdf` -> `Estatuto aprovada...pdf`
    def decode(value)
      value.gsub(/%([0-9A-Fa-f]{2})/) { [Regexp.last_match(1)].pack("H2") }.force_encoding("UTF-8")
    end

    # inverse of `decode`, for writing the attribute back out
    def encode(path)
      path.b.gsub(/./m) { |char| char.match?(SAFE) ? char : format("%%%02X", char.ord) }
          .force_encoding("UTF-8")
    end

    def rewrite(html, file, dest)
      html.gsub(ATTRIBUTE) do
        attr = Regexp.last_match(1)
        quote = Regexp.last_match(2)
        value = Regexp.last_match(3)
        "#{attr}=#{quote}#{expand(value, file, dest)}#{quote}"
      end
    end

    # Site-absolute references whose target is missing from the build. They are
    # almost always typos or forgotten uploads, so they are reported.
    def unresolved(html, file, dest)
      html.scan(ATTRIBUTE).filter_map do |_attr, _quote, value|
        next unless value.start_with?("/")
        next if value.start_with?("//")

        path = value.split(/[?#]/, 2).first
        next if path.nil? || path.empty?
        next if File.exist?(File.join(dest, decode(path).sub(%r{\A/}, "")))

        value
      end.uniq
    end

    def expand(value, file, dest)
      return value if value.empty? || value.match?(SKIP)

      path, suffix = value.split(/(?=[?#])/, 2)
      return value if path.nil? || path.empty?

      decoded = decode(path)
      resolved = if decoded.start_with?("/")
                   File.join(dest, decoded.sub(%r{\A/}, ""))
                 else
                   File.expand_path(decoded, File.dirname(file))
                 end
      return value unless File.exist?(resolved)

      if File.directory?(resolved)
        index = File.join(resolved, "index.html")
        return value unless File.exist?(index)

        resolved = index
      end

      relative = Pathname.new(resolved).relative_path_from(Pathname.new(File.dirname(file))).to_s
      relative = encode(relative)
      suffix ? relative + suffix : relative
    end
  end
end

Liquid::Template.register_filter(CegStatic::RelativeLinkFilter)

Jekyll::Hooks.register :site, :post_write do |site|
  Dir.glob(File.join(site.dest, "**", "*.html")).each do |file|
    original = File.read(file)
    CegStatic::DirectoryLinkFixer.unresolved(original, file, site.dest).each do |value|
      Jekyll.logger.warn "Broken link:", "#{file.sub(site.dest, "")} -> #{value}"
    end
    updated = CegStatic::DirectoryLinkFixer.rewrite(original, file, site.dest)
    File.write(file, updated) if updated != original
  end
end
