// Reads the Markdown that Pharo wrote, and compares the pages.
//
//   node compare.mjs <cases.json> <written.json> [--show n] [--only name]
import { readFileSync } from 'node:fs'
import { readCommonMark, readGitHub } from './readers.mjs'
import { treeAndItemsOf, treeOf, wordsOf } from './tree.mjs'

const [casesFile, writtenFile, ...options] = process.argv.slice(2)
const option = name => { const index = options.indexOf(name); return index < 0 ? undefined : options[index + 1] }
const show = Number(option('--show') ?? 5)
const only = option('--only')
const cases = JSON.parse(readFileSync(casesFile, 'utf8'))
const written = JSON.parse(readFileSync(writtenFile, 'utf8'))
if (written.length !== cases.length) throw new Error(`${cases.length} pages, but ${written.length} texts`)

const read = (each, markdown) => (each.github ? readGitHub : readCommonMark)(markdown)
const isSame = (one, other) => one.length === other.length && one.every((line, index) => line === other[index])

// micromark 4.0.3 puts a p in the items of a tight list in a quote when another
// list follows, and commonmark.js does not know the tables. When nothing else
// differs, it is enough that one of them reads an item as it was.
let undecided = 0
const isSameAsByOther = (each, markdown, html) => {
  if (!each.github) return false
  const expected = treeAndItemsOf(each.html)
  const found = treeAndItemsOf(html)
  if (!isSame(expected.tree, found.tree) || expected.items.length !== found.items.length) return false
  const other = treeAndItemsOf(readCommonMark(markdown)).items
  const isRight = expected.items.every((each, index) => each === found.items[index] || each === other[index])
  if (isRight) undecided += 1
  return isRight
}

const failures = { keepAllHTML: [], default: [], keepNoHTML: [] }
const faults = {}
const losses = new Map()
let inexact = 0
let markup = 0
cases.forEach((each, index) => {
  if (only && each.name !== only) return
  const texts = written[index]
  const expected = treeOf(each.html)
  const html = read(each, texts.keepAllHTML)
  if (/^[ >]*<\/?[a-z][a-z0-9]*[ >]/im.test(texts.keepAllHTML)) markup += 1
  if (texts.losses.length) {
    inexact += 1
    for (const loss of texts.losses) losses.set(loss, (losses.get(loss) ?? 0) + 1)
  } else if (!isSame(expected, treeOf(html)) && !isSameAsByOther(each, texts.keepAllHTML, html)) failures.keepAllHTML.push({ each, markdown: texts.keepAllHTML, html, expected, found: treeOf(html) })
  for (const mode of ['default', 'keepNoHTML']) {
    const html = read(each, texts[mode])
    const words = wordsOf(each.html, mode === 'default')
    const found = wordsOf(html, mode === 'default')
    if (words.words !== found.words || words.addresses !== found.addresses) {
      failures[mode].push({ each, markdown: texts[mode], html, expected: [words.words, words.addresses], found: [found.words, found.addresses] })
    }
  }
  for (const [name, markdown] of Object.entries(texts.faults ?? {})) {
    faults[name] ??= { changed: 0, found: 0 }
    if (markdown === texts.keepAllHTML) continue
    faults[name].changed += 1
    if (!isSame(expected, treeOf(read(each, markdown)))) faults[name].found += 1
  }
})

const report = (mode, list) => {
  // The smallest pages say most.
  list.sort((one, other) => one.each.html.length - other.each.html.length)
  for (const { each, markdown, html, expected, found } of list.slice(0, show)) {
    console.log(`--- ${mode}, ${each.name}, ${each.github ? 'GitHub' : 'CommonMark'}, ${JSON.stringify(each.styles)}`)
    console.log(`page:\n${each.html}\nMarkdown:\n${markdown}\nread as:\n${html}`)
    const line = expected.findIndex((text, index) => text !== found[index])
    const at = line < 0 ? expected.length : line
    console.log(`expected at ${at}: ${expected[at]}\nfound: ${found[at]}`)
  }
  console.log(`${mode}: ${cases.length - list.length} of ${cases.length} pages come back`)
}
for (const [mode, list] of Object.entries(failures)) report(mode, list)
console.log(`${inexact} pages have something that keepAllHTML reports as lost: ${[...losses].map(([name, times]) => `${name} ${times}`).join(', ') || 'nothing'}`)
console.log(`${undecided} pages have a tight list that only one of the two readers takes for a loose one`)
console.log(`${markup} of the texts with keepAllHTML have a line that starts with HTML`)
let isRight = Object.values(failures).every(list => list.length === 0)
const faultNames = ['lost escape', 'list that ends too early', 'fence that is too short']
for (const name of only ? [] : faultNames) {
  const { changed, found } = faults[name] ?? { changed: 0, found: 0 }
  console.log(`planted fault, ${name}: found in ${found} of the ${changed} texts it changes`)
  if (!found) isRight = false
}
process.exit(isRight ? 0 : 1)
