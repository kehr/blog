import { renderMermaidSVG } from 'beautiful-mermaid'

const SUPPORTED = [
  /^(flowchart|graph)\s+(TB|TD|BT|RL|LR)\b/,
  /^stateDiagram-v2\b/,
  /^sequenceDiagram\b/,
  /^classDiagram\b/,
  /^erDiagram\b/,
  /^xychart-beta\b/,
]

function detectType(code) {
  const firstLine = code.trimStart().split('\n', 1)[0].trim()
  return SUPPORTED.some(re => re.test(firstLine))
}

// Names with spaces would break the SVG's quoted font-family, so stick to
// quote-free font names only.
const FONT = 'ui-monospace, Menlo, Consolas, monospace'

function renderOne(code) {
  if (!detectType(code)) {
    return { ok: false, reason: 'unsupported diagram type' }
  }
  try {
    let svg = renderMermaidSVG(code, {
      bg: 'var(--mermaid-bg)',
      fg: 'var(--mermaid-fg)',
      accent: 'var(--mermaid-accent)',
      transparent: true,
      font: FONT,
    })
    svg = svg.replace(/\s*@import url\([^)]*\);?/, '')
    // beautiful-mermaid 1.1.3 draws the start arrowhead pointing INTO the line:
    // its polygon already points left, and orient="auto-start-reverse" flips it
    // back to the right. Reverting to plain "auto" keeps the left-pointing
    // shape, so the start arrowhead points at the source node as intended.
    svg = svg.replace('orient="auto-start-reverse"', 'orient="auto"')
    // Arrowhead tips overshoot the path endpoints by 1 marker unit and pierce
    // the node border (endpoints sit on the border). Anchor each tip exactly
    // on the endpoint: zero gap, and the tip covers the line end instead of
    // leaving a stub of line poking out in front of the arrow.
    svg = svg.replace(
      'id="arrowhead" markerWidth="8" markerHeight="5" refX="7"',
      'id="arrowhead" markerWidth="8" markerHeight="5" refX="8"'
    )
    svg = svg.replace(
      'id="arrowhead-start" markerWidth="8" markerHeight="5" refX="1"',
      'id="arrowhead-start" markerWidth="8" markerHeight="5" refX="0"'
    )
    return { ok: true, svg }
  } catch (err) {
    return { ok: false, reason: String(err.message || err).split('\n')[0] }
  }
}

let raw = ''
process.stdin.on('data', chunk => { raw += chunk })
process.stdin.on('end', () => {
  try {
    const { blocks } = JSON.parse(raw)
    const results = blocks.map(b => ({ id: b.id, ...renderOne(b.code) }))
    process.stdout.write(JSON.stringify({ results }))
  } catch (err) {
    process.stderr.write(String(err.message || err))
    process.exit(1)
  }
})
