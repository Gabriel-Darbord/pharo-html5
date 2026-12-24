// Writes a tree of parse5 as the class HTML5TreeDump of the tests writes one:
// a line for each node, with two spaces for each of its parents.
import { defaultTreeAdapter as adapter, html } from 'parse5'

const attributePrefixes = { [html.NS.XLINK]: 'xlink ', [html.NS.XML]: 'xml ', [html.NS.XMLNS]: 'xmlns ' }
const prefixes = { [html.NS.HTML]: '', [html.NS.SVG]: 'svg ', [html.NS.MATHML]: 'math ' }

// The order of the code points, not that of the UTF-16 code units.
function compare(a, b) {
  const left = Array.from(a, c => c.codePointAt(0))
  const right = Array.from(b, c => c.codePointAt(0))
  for (let i = 0; i < left.length && i < right.length; i++) {
    if (left[i] !== right[i]) return left[i] - right[i]
  }
  return left.length - right.length
}

function linesOf(node) {
  if (adapter.isTextNode(node)) return [`"${node.value}"`]
  if (adapter.isCommentNode(node)) return [`<!-- ${node.data} -->`]
  if (adapter.isDocumentTypeNode(node)) {
    const ids = node.publicId || node.systemId ? ` "${node.publicId}" "${node.systemId}"` : ''
    return [`<!DOCTYPE ${node.name}${ids}>`]
  }
  const attributes = node.attrs
    .map(each => [(attributePrefixes[each.namespace] ?? '') + each.name, each.value])
    .sort((a, b) => compare(a[0], b[0]))
  return [
    `<${prefixes[node.namespaceURI]}${node.tagName}>`,
    ...attributes.map(([name, value]) => `  ${name}="${value}"`),
  ]
}

export function dump(document) {
  const lines = []
  const waiting = document.childNodes.map(node => [node, 0]).reverse()
  const add = (nodes, level) => {
    for (let i = nodes.length - 1; i >= 0; i--) waiting.push([nodes[i], level])
  }
  while (waiting.length > 0) {
    const [node, level] = waiting.pop()
    const indent = '| ' + '  '.repeat(level)
    if (typeof node === 'string') {
      lines.push(indent + node)
      continue
    }
    for (const line of linesOf(node)) lines.push(indent + line)
    if (node.childNodes) add(node.childNodes, level + 1)
    if (node.content) {
      add(node.content.childNodes, level + 2)
      waiting.push(['content', level + 1])
    }
  }
  return lines.join('\n')
}

// The standard has processing instructions since 2026. parse5 8.1.1 makes
// comments of them, whose text starts with a question mark. Both sides of the
// comparison keep only that mark.
export function hideInstructions(node) {
  const waiting = [node]
  while (waiting.length > 0) {
    const next = waiting.pop()
    if (adapter.isCommentNode(next) && next.data.startsWith('?')) next.data = '?'
    if (next.childNodes) for (const child of next.childNodes) waiting.push(child)
    if (next.content) waiting.push(next.content)
  }
}
