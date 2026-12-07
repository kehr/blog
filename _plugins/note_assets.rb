require 'fileutils'

# Obsidian-style attachments: a note may keep its images in a sibling
# `<basename>.assets/` directory and reference them with relative paths.
# Jekyll never copies files out of the underscore directories, and Chirpy's
# refactor-content rewrites every content image src to a site-root absolute
# path (/media-url.html prefixes "/"), so this hook copies each note's
# assets to <site root>/<basename>.assets/ to match that rewrite.
#
# Works for both posts and drafts: serve-drafts merges drafts into the posts
# collection, so both share the same rewrite and destination rule. Copying
# is idempotent per rebuild, which makes the assets follow edits during
# `make serve` watch cycles.
Jekyll::Hooks.register :site, :post_write do |site|
  site.posts.docs.each do |post|
    base = File.basename(post.path, '.*').sub(%r{^\d{4}-\d{2}-\d{2}-}, '')
    src = File.join(File.dirname(post.path), "#{base}.assets")
    next unless File.directory?(src)

    dest = File.join(site.dest, "#{base}.assets")
    FileUtils.rm_r(dest) if File.exist?(dest)
    FileUtils.cp_r(src, dest)
    Jekyll.logger.debug 'Note assets:', "#{src} -> #{dest}"
  end
end
