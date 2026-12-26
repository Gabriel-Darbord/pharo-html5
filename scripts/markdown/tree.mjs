// The tree of a page, after the rules of README.md. Two pages are the same when
// their trees print the same lines.
import { createRequire } from 'node:module'
import { parse } from 'parse5'

const encode = createRequire(import.meta.resolve('commonmark'))('mdurl/encode')

const blockNames = new Set(('address article aside blockquote body center details dialog dir div dl dt dd fieldset figcaption figure footer form ' +
  'h1 h2 h3 h4 h5 h6 header hgroup hr html legend li listing main menu nav ol p plaintext pre search section summary table caption ' +
  'colgroup col thead tbody tfoot tr td th ul xmp').split(' '))
// Nothing of these is shown, so they are neither a text nor a block.
const hiddenNames = new Set('script style template title link meta base noframes'.split(' '))
const keepsSpace = new Set(['pre', 'textarea', 'listing', 'script', 'style', 'xmp', 'plaintext'])
const letsBreaksOut = new Set(['em', 'strong', 'del'])

const html = 'http://www.w3.org/1999/xhtml'
const isBlock = node => node.namespace === html && blockNames.has(node.name)
const isHidden = node => node.name === '#comment' || hiddenNames.has(node.name)
const collapse = value => value.replace(/[ \t\n\f\r]+/g, ' ')

const read = (node, inPre) => {
  if (node.nodeName === '#text') return { name: '#text', text: inPre ? node.value : collapse(node.value), inPre }
  if (node.nodeName === '#comment') return { name: '#comment', text: node.data }
  const attributes = Object.fromEntries((node.attrs ?? []).map(each => [each.prefix ? `${each.prefix}:${each.name}` : each.name, each.value]))
  // Rules 5 and 6.
  for (const name of ['alt', 'title']) if (name in attributes) attributes[name] = collapse(attributes[name]).trim()
  for (const name of ['href', 'src']) if (name in attributes) attributes[name] = encode(attributes[name])
  const keeps = inPre || keepsSpace.has(node.tagName)
  return {
    name: node.tagName,
    namespace: node.namespaceURI,
    attributes,
    children: (node.content ?? node).childNodes.map(child => read(child, keeps)),
  }
}

const merged = children => {
  const result = []
  for (const child of children) {
    const last = result.at(-1)
    if (child.name === '#text' && last?.name === '#text' && last.inPre === child.inPre) {
      last.text = child.inPre ? last.text + child.text : (last.text + child.text).replace(/ {2,}/g, ' ')
    } else if (child.name !== '#text' || child.text) result.push(child)
  }
  return result
}

// Rule 3: what is at the edges of an inline element goes out of it.
const lifted = node => {
  if (!node.children) return [node]
  node.children = merged(node.children.flatMap(lifted))
  if (isBlock(node) || isHidden(node) || keepsSpace.has(node.name) || node.namespace !== html) return [node]
  const blank = letsBreaksOut.has(node.name) ? /^[ \u00a0]+/ : /^ +/
  const blankEnd = letsBreaksOut.has(node.name) ? /[ \u00a0]+$/ : / +$/
  const before = []
  const after = []
  const take = (end, side, pattern, put) => {
    for (;;) {
      const child = end === 'first' ? node.children[0] : node.children.at(-1)
      if (child?.name === 'br' && letsBreaksOut.has(node.name)) {
        put(child)
      } else if (child?.name === '#text' && !child.inPre && pattern.test(child.text)) {
        put({ name: '#text', text: child.text.match(pattern)[0], inPre: false })
        child.text = child.text.replace(pattern, '')
        if (child.text) return
      } else return
      if (end === 'first') node.children.shift()
      else node.children.pop()
    }
  }
  take('first', before, blank, each => before.push(each))
  take('last', after, blankEnd, each => after.unshift(each))
  return [...before, node, ...after]
}

// Rules 2 and 4, for a list of nodes whose texts make lines.
const trimmed = node => {
  if (!node.children || node.namespace !== html || keepsSpace.has(node.name)) return
  // The words and breaks of each line, over the inline elements.
  const lines = [[]]
  const walk = parent => {
    for (const child of parent.children) {
      if (child.name === '#text') { if (!child.inPre) lines.at(-1).push(child); else lines.at(-1).push(child) }
      else if (child.name === '#comment' || isHidden(child)) continue
      else if (isBlock(child)) { lines.push([]); trimmed(child); lines.push([]) }
      else if (letsBreaksOut.has(child.name) && !child.children.length) continue
      else if (child.name === 'br') lines.at(-1).push(child)
      else if (child.children && child.namespace === html && !keepsSpace.has(child.name) && child.children.length) walk(child)
      else lines.at(-1).push(child)
    }
  }
  walk(node)
  for (const line of lines) {
    const clean = () => {
      let atStart = true
      let last = null
      for (const each of line) {
        if (each.gone) continue
        if (each.name === 'br') {
          if (last) last.text = last.text.replace(/ +$/, '')
          atStart = true
          last = null
        } else if (each.name === '#text' && !each.inPre) {
          if (atStart || last?.text?.endsWith(' ')) each.text = each.text.replace(/^ +/, '')
          if (each.text) { atStart = false; last = each }
        } else { atStart = false; last = null }
      }
      if (last) last.text = last.text.replace(/ +$/, '')
    }
    clean()
    for (;;) {
      const end = line.findLastIndex(each => !each.gone && !(each.name === '#text' && !each.text))
      if (end < 0 || line[end].name !== 'br') break
      line[end].gone = true
      clean()
    }
  }
  const sweep = parent => {
    parent.children = merged(parent.children.filter(child => !child.gone))
    for (const child of parent.children) if (child.children && !isBlock(child)) sweep(child)
  }
  sweep(node)
}

const hasBlocks = node => (node.children ?? []).some(child => isBlock(child) || hasBlocks(child))

// Rule 7.
const wrapped = body => {
  const result = []
  let open = null
  for (const child of body.children) {
    if (isBlock(child) || hasBlocks(child) || isHidden(child)) { open = null; result.push(child) }
    else if (open) open.children.push(child)
    else if (child.name !== '#text' || child.text.trim()) {
      open = { name: 'p', namespace: html, attributes: {}, children: [child] }
      result.push(open)
    }
  }
  body.children = result
}

const print = (node, depth, lines) => {
  const indent = '  '.repeat(depth)
  if (node.name === '#text') { lines.push(indent + JSON.stringify(node.text)); return }
  if (node.name === '#comment') { lines.push(indent + '<!--' + JSON.stringify(node.text) + '-->'); return }
  const attributes = Object.keys(node.attributes).sort().map(name => ` ${name}=${JSON.stringify(node.attributes[name])}`).join('')
  lines.push(`${indent}<${node.name}${attributes}>`)
  for (const child of node.children) print(child, depth + 1, lines)
}

const bodyOf = page => {
  const root = parse(page).childNodes.find(each => each.tagName === 'html')
  return read(root.childNodes.find(each => each.tagName === 'body'), false)
}

// Whether each item of a list has a p element in it.
const paragraphsOfItems = (node, list = []) => {
  for (const child of node.children ?? []) {
    if (child.name === 'li') list.push(child.children.some(each => each.name === 'p'))
    paragraphsOfItems(child, list)
  }
  return list
}

const withoutParagraphsOfItems = node => {
  if (!node.children) return
  if (node.name === 'li') node.children = node.children.flatMap(each => (each.name === 'p' ? each.children : [each]))
  node.children.forEach(withoutParagraphsOfItems)
}

const cleanBodyOf = page => {
  const body = bodyOf(page)
  body.children = merged(body.children.flatMap(lifted))
  wrapped(body)
  trimmed(body)
  return body
}

const linesOf = body => {
  const lines = []
  for (const child of body.children) print(child, 0, lines)
  return lines
}

export const treeOf = page => linesOf(cleanBodyOf(page))

// The same in two parts: the tree without the p elements directly in items, and
// which items have one.
export const treeAndItemsOf = page => {
  const body = cleanBodyOf(page)
  const items = paragraphsOfItems(body)
  withoutParagraphsOfItems(body)
  return { tree: linesOf(body), items }
}

const fieldNames = new Set(['select', 'textarea', 'input', 'iframe', 'object'])

// Whether there is something to see in a link.
const isSeen = (node, hasFields) => (node.name === '#text' ? /[^\s\u00a0“”]/.test(node.text) : !isHidden(node) && (hasFields || !fieldNames.has(node.name)) && (!['a', 'em', 'strong', 'del', 'code', 'span', 'br', 'wbr'].includes(node.name) ? node.name === 'img' || !node.children.length || node.children.some(each => isSeen(each, hasFields)) : node.children.some(each => isSeen(each, hasFields))))

const noCellNames = new Set('table ul ol li pre blockquote hr h1 h2 h3 h4 h5 h6'.split(' '))
const hasPartOfNoCell = node => (node.children ?? []).some(child => noCellNames.has(child.name) || hasPartOfNoCell(child))

// All words of a page without the spaces, and all addresses, in their order. The
// quotation marks that stand for a q element do not count. A box is a word.
// A link with blocks in it has its address once for each text between them, but not
// for a pre: Markdown has no link over blocks, and none in code. In a table
// that Markdown can say it has it once, as a cell is one line.
export const wordsOf = (page, hasFields = true) => {
  const words = []
  const addresses = []
  let link = null
  let isInCell = false
  const see = () => { if (link?.isDue) { addresses.push(link.address); link.isDue = false } }
  const walk = node => {
    if (link && (node.name === '#text' ? isSeen(node, hasFields) : node.name === 'img')) see()
    if (node.name === '#text') words.push(node.text.replace(/[\s\u00a0“”]+/g, ''))
    else if (!isHidden(node) && (hasFields || !fieldNames.has(node.name))) {
      const outer = link
      const wasInCell = isInCell
      if (node.name === 'table') isInCell = !hasPartOfNoCell(node)
      if (node.name === 'a' && 'href' in node.attributes && hasBlocks(node)) link = { address: node.attributes.href.trim(), isDue: true }
      else if (node.name === 'a' && 'href' in node.attributes && node.children.some(each => isSeen(each, hasFields))) addresses.push(node.attributes.href.trim())
      if (node.name === 'input' && node.attributes.type === 'checkbox') words.push('checked' in node.attributes ? '☑' : '☐')
      if (node.name === 'img' && !node.attributes.src) words.push((node.attributes.alt ?? '').replace(/\s+/g, ''))
      if (node.name === 'img' && node.attributes.src) addresses.push(node.attributes.src.trim(), node.attributes.alt ?? '')
      if (link && !isInCell && isBlock(node)) link.isDue = true
      if (node.name === 'pre') link = null
      node.children.forEach(walk)
      link = outer
      isInCell = wasInCell
      if (link && !isInCell && isBlock(node)) link.isDue = true
    }
  }
  walk(bodyOf(page))
  return { words: words.join(''), addresses: addresses.join('\n') }
}
