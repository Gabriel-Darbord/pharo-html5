// Compares what HTML5Comparison wrote in Pharo with parse5, for every page of a
// folder: the tree, the HTML and the name of the encoding.
//
//   node compare.mjs <folder> [charset] [explained.json]
//
// The charset is for the pages without a file that has what the server said.
// The last file names the pages with a difference that somebody looked at.
import { existsSync, readFileSync, readdirSync } from 'node:fs'
import { join } from 'node:path'
import sniff from 'html-encoding-sniffer'
import { parse, serialize } from 'parse5'
import { dump, hideInstructions } from './tree.mjs'

// Where the pinned standard is newer than parse5 8.1.1. A difference in a page
// with one of these is counted apart. docs/testing.md has the rules.
const newer = {
  'newer rules for select or search': /<(select|search)/i,
  'a processing instruction without an end': /<\?[^>]*$/,
}

const [folder, defaultCharset, explanations] = process.argv.slice(2)
const read = file => (existsSync(file) ? readFileSync(file, 'utf8') : undefined)
const explained = explanations ? JSON.parse(read(explanations)) : {}
const counts = { pages: 0, same: 0, different: 0, 'not decoded': 0 }
const notes = []

function firstDifference(ours, theirs) {
  const a = ours.split('\n')
  const b = theirs.split('\n')
  const line = a.findIndex((each, index) => each !== b[index])
  const index = line < 0 ? a.length : line
  const cut = text => (text === undefined ? 'nothing' : text.trim().slice(0, 100))
  return `line ${index + 1}: ${cut(a[index])} | parse5: ${cut(b[index])}`
}

for (const file of readdirSync(folder).sort()) {
  if (!file.endsWith('.html')) continue
  counts.pages++
  const name = join(folder, file.slice(0, -5))
  const encoding = read(name + '.encoding')
  if (encoding === undefined) {
    counts['not decoded']++
    notes.push(`${file}: ${read(name + '.error') ?? 'Pharo wrote nothing for it'}`)
    continue
  }
  const bytes = readFileSync(name + '.html')
  const charset = read(name + '.charset') ?? defaultCharset
  const sniffed = sniff(bytes, { transportLayerEncodingLabel: charset, defaultEncoding: 'windows-1252' })
  if (sniffed !== encoding) notes.push(`${file}: the encoding is ${encoding}, html-encoding-sniffer says ${sniffed}`)
  const text = new TextDecoder(encoding).decode(bytes)
  const document = parse(text)
  hideInstructions(document)
  const pairs = [
    ['tree', read(name + '.tree'), dump(document)],
    ['HTML', read(name + '.out'), serialize(document)],
  ]
  const pair = pairs.find(([, ours, theirs]) => ours !== theirs)
  if (!pair) {
    counts.same++
    continue
  }
  const reason = Object.keys(newer).find(key => newer[key].test(text)) ?? (explained[file] ? 'explained' : 'different')
  counts[reason] = (counts[reason] ?? 0) + 1
  notes.push(`${file}: ${explained[file] ?? reason}, ${pair[0]} ${firstDifference(pair[1], pair[2])}`)
}
for (const note of notes) console.log(note)
console.log(Object.entries(counts).map(([key, value]) => `${key}: ${value}`).join(', '))
process.exitCode = counts.pages > 0 && counts.different === 0 ? 0 : 1
