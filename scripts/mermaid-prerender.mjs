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

// Pull an edge endpoint inward along its last segment, so the line (and the
// arrowhead riding on it) stops short of the node border instead of touching
// it. The whole line recedes together — no stub of line is left exposed.
const EDGE_GAP = 2

function shortenEdgePoints(pointsAttr, shrinkStart, shrinkEnd) {
  const pts = pointsAttr.trim().split(/\s+/).map(p => p.split(',').map(Number))
  if (pts.length < 2) return pointsAttr

  if (shrinkStart > 0) {
    const [x0, y0] = pts[0]
    const [x1, y1] = pts[1]
    const d = Math.hypot(x1 - x0, y1 - y0)
    if (d > shrinkStart + 1) {
      pts[0] = [x0 + ((x1 - x0) / d) * shrinkStart, y0 + ((y1 - y0) / d) * shrinkStart]
    }
  }
  if (shrinkEnd > 0) {
    const n = pts.length
    const [xa, ya] = pts[n - 2]
    const [xb, yb] = pts[n - 1]
    const d = Math.hypot(xb - xa, yb - ya)
    if (d > shrinkEnd + 1) {
      pts[n - 1] = [xb - ((xb - xa) / d) * shrinkEnd, yb - ((yb - ya) / d) * shrinkEnd]
    }
  }
  return pts.map(p => p.join(',')).join(' ')
}

function shrinkArrowedEdges(svg) {
  return svg.replace(/<polyline class="edge"[^>]*>/g, tag => {
    const hasStart = tag.includes('marker-start=')
    const hasEnd = tag.includes('marker-end=')
    if (!hasStart && !hasEnd) return tag
    const points = tag.match(/points="([^"]*)"/)[1]
    const next = shortenEdgePoints(points, hasStart ? EDGE_GAP : 0, hasEnd ? EDGE_GAP : 0)
    return tag.replace(/points="([^"]*)"/, `points="${next}"`)
  })
}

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
    svg = shrinkArrowedEdges(svg)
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
