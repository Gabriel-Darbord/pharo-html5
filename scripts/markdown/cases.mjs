// Makes the pages for the way there and back.
//
//   node cases.mjs <file> [count] [seed] [spec.json]
//
// The file gets the HTML of each example of the CommonMark specification, and
// then `count` random pages. The same seed gives the same pages.
import { createHash } from 'node:crypto'
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname } from 'node:path'

const [target, count = '5000', seed = '1', specFile] = process.argv.slice(2)
const address = 'https://spec.commonmark.org/0.31.2/spec.json'
const digest = 'd431b29d97b6f73e69d547109cf5081578fac931e72afe95639ebe766c1b2a20'

const spec = specFile ? readFileSync(specFile) : Buffer.from(await (await fetch(address)).arrayBuffer())
const found = createHash('sha256').update(spec).digest('hex')
if (found !== digest) throw new Error(`${address} has changed: ${found}`)

// Mulberry32: small, and the same everywhere.
let state = Number(seed) >>> 0
const random = () => {
  state = (state + 0x6d2b79f5) >>> 0
  let t = state
  t = Math.imul(t ^ (t >>> 15), t | 1)
  t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296
}
const chance = probability => random() < probability
const pick = values => values[Math.floor(random() * values.length)]
const times = (low, high, make) => Array.from({ length: low + Math.floor(random() * (high - low + 1)) }, make)

const words = ['a', 'word', 'two words', 'Pharo', 'x1', 'été', 'naïve', '中文', 'end.', '(so)', '"q"', "it's", '3', '€5', '£', 'a\u00a0b', '🙂', '—', '…']
// Text that a reader of Markdown could take for something else.
const signs = [
  '1. a', '1) a', '2. b', '12. c', '- d', '+ e', '* f', '-', '+', '*', '1.', '# g', '## h', '#', '#i', '####### j', 'k #', 'l ##', '> m', '>',
  '*b*', '**b**', '_b_', '__b__', '***', '---', '___', '* * *', '- - -', '===', '=', '--', '*', '**', '_', '__', 'a*b', 'a * b', 'snake_case_name', '_a', 'a_', '*a', 'a*', '**a', 'a**',
  '`c`', '``', '`', '```', '~~~', '~~s~~', '~s~', '~', '~~', '```js', '<d>', '</d>', '<div>', '<!-- e -->', '<', '>', '<?php', '<!X>', '<a@b.c>', '<http://a.b>', '< d >', '<pre',
  '&amp;', '&copy;', '&#35;', '&', '&;', '&nosuch;', '&copy', '&#x22;', '[e]', '[e](f)', '[e][f]', '[e]:', '[e]: f', '![e](f)', '!', '[', ']', '](', '](g)', '[ ]', '[x]', '[ ] h', '[x] h', '[^1]', '[^1]: a', '![',
  '\\', '\\\\', '\\*', '\\a', '\\[', 'a\\', '|', '| a | b |', '| - | - |', 'a | b', '--- | ---', ':-:', '-|-', '|---|', ':', '(', ')', '((', '{}', '=>', '1986. A year', '10) x', '0. y', '1234567890. z', 'www', '^', '$', '$x$',
]
const escaped = text => text.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/\u00a0/g, '&nbsp;')

const text = () => escaped(times(1, 3, () => (chance(0.45) ? pick(signs) : pick(words))).join(pick([' ', ' ', '', '  ', '\n'])))
const addresses = ['/a', 'https://example.org/', 'https://example.org/a?b=c&d=e#f', 'a b', 'a(b)', 'a(b', ')', '', '#g', 'mailto:a@b.c', 'x_y_z', 'a*b*', '<', 'a\\b', 'é', '%20', 'a"b', "a'b", '&copy;', 'a|b', '`', '[c]', 'a\\*']
const titles = ['t', 'two words', 'a "b"', "it's", '\\', '&amp;', '(x)', 'a|b', '*b*', '`', '\\"']
const attribute = (name, value) => ` ${name}="${escaped(value)}"`
const maybeTitle = () => (chance(0.25) ? attribute('title', pick(titles)) : '')
const maybeClass = () => (chance(0.04) ? attribute('class', 'c') : '')

const edge = () => (chance(0.12) ? pick([' ', '\n']) : '')
const code = () => `<code>${escaped(times(1, 3, () => pick([...signs, ...words])).join(pick([' ', '', '  '])))}</code>`
const inline = (depth, inLink, github) => {
  const kind = random()
  if (depth > 3 || kind < 0.5) return text()
  const inner = () => edge() + inlines(depth + 1, inLink, github) + edge()
  if (kind < 0.6) return `<em${maybeClass()}>${inner()}</em>`
  if (kind < 0.7) return `<strong${maybeClass()}>${inner()}</strong>`
  if (kind < 0.76) return code()
  if (kind < 0.84 && !inLink) {
    const href = pick(addresses)
    return `<a${attribute('href', href)}${maybeTitle()}${maybeClass()}>${chance(0.15) && href ? escaped(href) : inlines(depth + 1, true, github)}</a>`
  }
  if (kind < 0.87) return `<img${attribute('src', pick(addresses))}${attribute('alt', chance(0.5) ? pick(signs) : pick(words))}${maybeTitle()}>`
  if (kind < 0.9) return '<br>'
  if (kind < 0.93) return `<del>${inner()}</del>`
  if (kind < 0.97) { const name = pick(['sub', 'sup', 'kbd', 'i', 'b', 'span', 'mark', 'u', 'q', 's', 'cite']); return `<${name}>${inner()}</${name}>` }
  if (kind < 0.98) return `<!--${pick([' c ', 'c', ' two words '])}-->`
  if (kind < 0.99) return `<${pick(['em', 'strong', 'span', 'code'])}></${pick(['x'])}>`.replace(/<(\w+)><\/x>/, '<$1></$1>')
  return pick(['<input>', '<input type="text" value="*v*">', '<button>*b*</button>', '<iframe src="/f"></iframe>', '<select><option>_o_</option></select>', '<wbr>'])
}
const inlines = (depth, inLink, github) => times(1, depth ? 3 : 5, () => inline(depth, inLink, github)).join(pick(['', '', ' ']))

const codeLines = () => times(0, 4, () => pick(['', '  ', 'a', '    b', '\tc', '```', '````', '~~~', '`````', '- d', '> e', ' ```', '<f>', '&amp;', '*g*', '\\', 'x', 'y y'])).map(line => escaped(line) + '\n').join('')
const item = (depth, github, kind) => {
  if (chance(0.05)) return `<li></li>`
  const box = github && kind !== 'p' && chance(0.15) ? `<input type="checkbox" disabled=""${chance(0.5) ? ' checked=""' : ''}>` : ''
  // For GitHub, a box without a text after it is no task.
  const isBare = box && chance(0.3)
  const line = isBare ? box : (box && `${box} word `) + inlines(0, false, github)
  const first = kind === 'p' ? `<p>${inlines(0, false, github)}</p>` : line
  const more = depth < 4 && chance(0.4) ? times(1, 2, () => block(depth + 1, github, kind === 'p' ? 'any' : 'closed')).join('') : ''
  if (chance(0.08) && more) return `<li>${more}</li>`
  return `<li>${first}${more}</li>`
}
const list = (depth, github) => {
  const kind = pick(['p', 'text', 'text'])
  const items = times(1, 4, () => item(depth, github, chance(0.04) ? 'p' : kind)).join(chance(0.5) ? '\n' : '')
  if (chance(0.6)) return `<ul>${items}</ul>`
  return `<ol${chance(0.3) ? attribute('start', pick(['0', '2', '7', '42', '999999999', '-1'])) : ''}>${items}</ol>`
}
const table = () => {
  const columns = 1 + Math.floor(random() * 3)
  const aligned = Array.from({ length: columns }, () => (chance(0.4) ? attribute('align', pick(['left', 'center', 'right'])) : ''))
  const row = name => `<tr>${aligned.map(align => `<${name}${align}>${chance(0.1) ? '' : chance(0.02) ? inlineWithBlock() : inlines(1, false, true)}</${name}>`).join('')}</tr>`
  if (chance(0.1)) return `<table><tbody><tr><td colspan="2">${inlines(1, false, true)}</td></tr><tr><td>a</td><td>b</td></tr></tbody></table>`
  const rows = times(0, 3, () => row('td')).join('')
  return `<table><thead>${row('th')}</thead>${rows && `<tbody>${rows}</tbody>`}</table>`
}
// Nothing in these is shown, but an empty line in them can end a block of HTML.
const hidden = () => pick(['<script>a</script>', '<script>a\n*b*</script>', '<script>\n\n*a*</script>', '<style>a\n\n*b*</style>', '<!--a\nb-->', '<!--a\n \n*b*-->'])
// An inline element with a block in it. HTML allows that for a link, and browsers for all.
const inlineWithBlock = () => {
  const name = pick(['a', 'a', 'span', 'label', 'b', 'ins', 'button', 'object', 'em', 'code', 'del'])
  const space = () => pick(['', ' ', '\n', '\n', '\n\n', '\n  '])
  const part = () => pick([
    text, text, text,
    () => `<p>${space()}${text()}</p>`,
    () => `<div>${space()}${text()}${space()}</div>`,
    () => `<ul><li>${text()}</li></ul>`,
    () => `<h2>${text()}</h2>`,
    () => `<pre>${escaped(pick(signs))}\n\n${escaped(pick(signs))}</pre>`,
    () => `<i>${space()}${text()}</i>`,
    () => '<hr>',
    hidden,
  ])()
  return `<${name}${name === 'a' ? attribute('href', pick(addresses)) : ''}${maybeClass()}>${space()}${times(1, 3, part).join(space())}<p>${text()}</p>${space()}</${name}>`
}
const block = (depth, github, place = 'any') => {
  const kind = random()
  if (depth > 4) return `<p>${inlines(0, false, github)}</p>`
  if (place === 'closed') {
    // In an item without paragraphs.
    if (kind < 0.5) return list(depth, github)
    if (kind < 0.65) return `<pre><code>${codeLines()}</code></pre>`
    if (kind < 0.75) return `<h${1 + Math.floor(random() * 6)}>x</h3>`.replace(/<h(\d)>x<\/h3>/, (_, level) => `<h${level}>${inlines(0, false, github)}</h${level}>`)
    if (kind < 0.85) return `<blockquote>${blocks(depth + 1, github)}</blockquote>`
    return '<hr>'
  }
  if (kind < 0.03) return inlineWithBlock()
  if (kind < 0.04) return `<div>${times(1, 3, () => pick([inlineWithBlock, inlineWithBlock, () => hidden(), text])()).join(pick(['', '\n']))}</div>`
  if (kind < 0.4) return `<p${maybeClass()}>${inlines(0, false, github)}</p>`
  if (kind < 0.5) { const level = 1 + Math.floor(random() * 6); return `<h${level}>${chance(0.05) ? '' : inlines(0, false, github)}</h${level}>` }
  if (kind < 0.66) return list(depth, github)
  if (kind < 0.76) return `<blockquote>${chance(0.05) ? '' : blocks(depth + 1, github)}</blockquote>`
  if (kind < 0.84) return `<pre><code${chance(0.3) ? attribute('class', pick(['language-js', 'language-c++', 'x'])) : ''}>${codeLines()}</code></pre>`
  if (kind < 0.88) return '<hr>'
  if (kind < 0.93) return github ? table() : '<hr>'
  if (kind < 0.96) { const name = pick(['div', 'section', 'details']); return `<${name}${maybeClass()}>${blocks(depth + 1, github)}</${name}>` }
  if (kind < 0.97) return '<p></p>'
  if (kind < 0.98) return `<!--${pick([' c ', 'two\n\nlines'])}-->`
  if (kind < 0.99) return `<pre>${escaped(pick(signs))}\n\n  ${escaped(pick(signs))}</pre>`
  if (kind < 0.993) return '<pre><img src="/a" alt="word"></pre>'
  return `<div>${text()}<p>${text()}</p></div>`
}
const blocks = (depth, github) => times(1, depth ? 3 : 5, () => block(depth, github)).join(chance(0.5) ? '\n' : '')

const styles = () => ({
  headingStyle: pick(['atx', 'setext']),
  bullet: pick(['- ', '* ', '+ ', '*   ', '-  ']),
  numberMark: pick(['. ', ') ', '.  ']),
  codeStyle: pick(['fenced', 'fenced', 'indented']),
  fence: pick(['```', '~~~', '`````']),
  emphasisMark: pick(['*', '_']),
  strongMark: pick(['**', '__']),
  ruleMark: pick(['***', '---', '* * *', '___']),
  lineBreakStyle: pick(['backslash', 'spaces']),
  linkStyle: pick(['inline', 'inline', 'numbered', 'collapsed', 'shortcut']),
})

const cases = []
for (const example of JSON.parse(spec.toString('utf8'))) {
  for (const github of [false, true]) cases.push({ name: `example ${example.example}`, html: example.html, github, styles: {} })
}
const examples = cases.length
for (let index = 1; index <= Number(count); index++) {
  const github = index % 2 === 0
  cases.push({ name: `random ${index}`, html: blocks(0, github), github, styles: styles() })
}
mkdirSync(dirname(target), { recursive: true })
writeFileSync(target, '[\n' + cases.map(each => JSON.stringify(each)).join(',\n') + '\n]\n')
console.log(`${examples} pages from ${examples / 2} examples, each for both readers, and ${cases.length - examples} random pages with the seed ${seed}`)
