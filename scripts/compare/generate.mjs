// Writes pages with broken tags. The same seed gives the same pages.
//
//   node generate.mjs <folder> <number of pages> [seed] [newer]
//
// Only with the word `newer` at the end do the pages have the elements `select`
// and `search`, for which parse5 8.1.1 follows older rules than the standard.
import { mkdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'

const [folder, count, seed = '1', newer] = process.argv.slice(2)

// mulberry32, a small generator of random numbers that is the same everywhere.
let state = Number(seed) >>> 0
function random() {
  state = (state + 0x6d2b79f5) | 0
  let t = Math.imul(state ^ (state >>> 15), 1 | state)
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296
}
const below = n => Math.floor(random() * n)
const pick = list => list[below(list.length)]
const chance = p => random() < p

const words = text => text.trim().split(/\s+/)
const formatting = words('a b big code em font i nobr s small strike strong tt u')
const blocks = words(`address article aside blockquote center details dialog dir div dl fieldset figcaption
  figure footer header hgroup main menu nav ol p section summary ul pre listing form h1 h2 h3 h6
  li dd dt button`)
if (newer) blocks.push('search')
const tables = words('table table table caption colgroup col tbody thead tfoot tr tr tr td td td th')
const voids = words('area br embed img keygen wbr input hr param source track image frame')
const heads = words('html head body title base link meta style script noscript template frameset')
const framesets = words('frameset frameset frame noframes html')
const texts = words('textarea xmp iframe noembed noframes plaintext')
const selects = words(newer ? 'select option optgroup' : 'option optgroup')
const others = words('span ruby rb rt rtc rp applet marquee object custom-a x video label isindex')
const foreign = words(`svg svg math math mi mo mn ms mtext mglyph malignmark annotation-xml foreignObject desc
  title path g lineargradient clippath`)
const groups = [formatting, formatting, blocks, blocks, tables, tables, voids, heads, framesets, selects, others, foreign]
const letters = 'abcxyz 019\t\n\r\f<>&"\'=/!-?;#`\0éß€字😀'
const references = words(`&amp; &amp &lt; &notit; &notin; &copy &copy= &nbsp; &#65; &#x41 &#0; &#x80; &#xD800;
  &#x110000; &#xFFFF; &# &#x &unknown; &; & &CounterClockwiseContourIntegral; &fjlig; &NotEqualTilde; &gt`)
const names = words(`id class href type align color size face encoding definitionurl viewbox xlink:href xml:lang
  xmlns xmlns:xlink action hidden selected multiple ID`)
const values = words(`a b x hidden text/html application/xhtml+xml HIDDEN 1 red #`)
const doctypes = [
  '<!DOCTYPE html>', '<!doctype HTML>', '<!DOCTYPE>', '<!DOCTYPE html SYSTEM "about:legacy-compat">',
  '<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 3.2 Final//EN">',
  '<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">',
  '<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Strict//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-strict.dtd">',
]
const oddities = [
  '<!-- c -->', '<!-->', '<!--->', '<!-- a -- b --!>', '<!-', '<![CDATA[ x ]]>', '<![CDATA[', '</>', '</ x>', '<>',
  '<3', '<?php a ?>', '<?', '<!x>', '<!', '</', '<', ']]>', '-->', '\0', '\r\n', '<br/>', '</br>', '</p>',
]

function attribute() {
  const name = pick(names)
  const value = chance(0.2) ? text() : pick(values)
  return pick([
    ` ${name}`, ` ${name}=${value}`, ` ${name}="${value}"`, ` ${name}='${value}'`, ` ${name}="${value}`,
    ` ${name} = ${value}`, `${name}=${value}`, ` ${name}=`, ` =${name}`, `/${name}`,
  ])
}

function text() {
  const parts = []
  for (let i = below(4); i >= 0; i--) {
    parts.push(chance(0.3) ? pick(references) : chance(0.3) ? pick([...letters]) : pick(['x', 'one two', ' ', '\n']))
  }
  return parts.join('')
}

function startTag(name) {
  let result = '<' + (chance(0.05) ? name.toUpperCase() : name)
  while (chance(0.25)) result += attribute()
  return result + (chance(0.05) ? '/>' : chance(0.02) ? '' : '>')
}

function page() {
  const open = []
  // Each page prefers a few groups, so that their rules meet more often.
  const preferred = [pick(groups), pick(groups), pick(groups)]
  let result = chance(0.5) ? pick(doctypes) : ''
  for (let i = 5 + below(60); i > 0; i--) {
    const kind = random()
    if (kind < 0.45) {
      const name = chance(0.02) ? pick(texts) : pick(chance(0.7) ? pick(preferred) : pick(groups))
      result += startTag(name)
      open.push(name)
    } else if (kind < 0.7) {
      const name = open.length > 0 && chance(0.8) ? open[Math.max(0, open.length - 1 - below(4))] : pick(pick(groups))
      result += `</${name}${chance(0.03) ? attribute() : ''}>`
      const index = open.lastIndexOf(name)
      if (index >= 0) open.splice(index, 1)
    } else if (kind < 0.93) result += text()
    else result += pick(oddities)
  }
  // Break the text itself: take away, double or change a few characters.
  if (chance(0.5)) {
    const characters = [...result]
    for (let i = below(6); i > 0; i--) {
      const at = below(characters.length)
      characters.splice(at, chance(0.7) ? 1 + below(3) : 0, ...(chance(0.5) ? [pick([...letters])] : []))
    }
    result = characters.join('')
  }
  return result
}

mkdirSync(folder, { recursive: true })
for (let i = 1; i <= Number(count); i++) {
  writeFileSync(join(folder, String(i).padStart(6, '0') + '.html'), page())
}
