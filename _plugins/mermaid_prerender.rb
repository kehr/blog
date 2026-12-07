require 'json'
require 'open3'
require 'cgi'

# Two-phase prerender for ```mermaid blocks.
#
#   :pre_render  — runs before layouts are applied, so it can still flip
#                  page.mermaid (js-selector reads it while rendering the
#                  layout). Renders every fenced block via the Node renderer
#                  and caches the results on the post.
#   :post_render — layouts are already rendered here; the hook can only edit
#                  the output HTML string, so it just consumes the cached
#                  results and swaps blocks for inline SVGs.
#
# Unsupported types / render errors keep the original ```mermaid block and
# fall back to Chirpy's runtime mermaid.js pipeline (page.mermaid stays true).

FENCED_MERMAID = /^```mermaid[^\n]*\n(.*?)^```[^\n]*$/m
MERMAID_CODE_BLOCK = %r{<pre><code class="language-mermaid">(.*?)</code></pre>}m
PRERENDER_RESULTS_KEY = 'mermaid_prerender_results'

def run_mermaid_renderer(site, blocks)
  payload = { blocks: blocks.each_with_index.map { |(src, i)| { id: i, code: CGI.unescapeHTML(src) } } }.to_json

  out, status = Open3.capture2(
    'node', File.join(site.source, 'scripts', 'mermaid-prerender.mjs'),
    stdin_data: payload,
    chdir: site.source
  )
  return nil unless status.success?

  JSON.parse(out)
rescue StandardError => e
  Jekyll.logger.warn 'Mermaid prerender:', "renderer unavailable (#{e.message.split("\n").first}); keeping official mermaid.js"
  nil
end

Jekyll::Hooks.register :posts, :pre_render do |post, _payload|
  blocks = post.content.scan(FENCED_MERMAID)
  next if blocks.empty?

  parsed = run_mermaid_renderer(post.site, blocks)
  next if parsed.nil?

  post.data[PRERENDER_RESULTS_KEY] = parsed['results']

  fallback = parsed['results'].count { |r| !r['ok'] }
  rendered = parsed['results'].count { |r| r['ok'] }
  Jekyll.logger.info 'Mermaid prerender:', "#{rendered} rendered, #{fallback} fallback (#{post.relative_path})"

  if post.data['mermaid'] == true && fallback.zero?
    post.data['mermaid'] = false
  end
end

Jekyll::Hooks.register :posts, :post_render do |post|
  results = post.data[PRERENDER_RESULTS_KEY]
  next if results.nil?

  html_blocks = post.output.scan(MERMAID_CODE_BLOCK)
  if html_blocks.size != results.size
    Jekyll.logger.warn 'Mermaid prerender:', "block count mismatch after markdown conversion (#{html_blocks.size} html vs #{results.size} source); keeping official mermaid.js"
    next
  end

  idx = 0
  post.output = post.output.gsub(MERMAID_CODE_BLOCK) do |full|
    r = results[idx]
    idx += 1
    next full unless r && r['ok']
    %(<div class="mermaid-diagram" role="img">#{r['svg']}</div>)
  end
end
