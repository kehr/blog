#!/usr/bin/env ruby
# frozen_string_literal: true

# Exits non-zero unless Ruby and Bundler are new enough for the Gemfile:
# jekyll-theme-chirpy 7.x needs Ruby 3.1+, and `platforms :windows` needs
# Bundler 2+. The macOS system pair (Ruby 2.6, Bundler 1.17) fails on both
# with errors that never mention a version.

require "open3"
require "rbconfig"

MIN_RUBY = Gem::Version.new("3.1")
MIN_BUNDLER = Gem::Version.new("2")

# Only stdout is read: an error such as "Could not find 'bundler' (4.0.23)"
# names a version without reporting one.
def bundler_version(bundle)
  stdout, status = Open3.capture2(bundle, "--version", err: File::NULL)
  return nil unless status&.success?

  stdout[/\d+\.\d+\.\d+/]
rescue SystemCallError
  nil
end

bundle = ARGV[0] || "bundle"
found = []
if Gem::Version.new(RUBY_VERSION) < MIN_RUBY
  found << "Found Ruby #{RUBY_VERSION} at #{RbConfig.ruby}"
end
version = bundler_version(bundle)
if version.nil?
  found << "Found no usable Bundler at #{bundle}"
elsif Gem::Version.new(version) < MIN_BUNDLER
  found << "Found Bundler #{version} at #{bundle}"
end

unless found.empty?
  abort(
    [
      "Ruby #{MIN_RUBY}+ with Bundler #{MIN_BUNDLER}+ is required to build this site; " \
      'see "Local Development" in README.md.',
      *found
    ].join("\n")
  )
end
