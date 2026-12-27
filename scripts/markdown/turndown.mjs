// Checks the list of the cases where our Markdown is not that of Turndown.
//
//   node turndown.mjs
//
// The Pharo test HTML5TurndownSuiteTest checks that the list is complete, and
// that its texts are ours. Here commonmark.js reads both texts: a case without
// a reason must give the same page with both, and one with a reason must not.
import { readFileSync } from 'node:fs'
import { parse } from 'parse5'
import { readCommonMark } from './readers.mjs'
import { treeOf } from './tree.mjs'

const folder = new URL('../../tests/turndown/', import.meta.url)
const differences = JSON.parse(readFileSync(new URL('differences.json', folder), 'utf8'))

const attribute = (node, name) => node.attrs?.find(each => each.name === name)?.value
const textOf = node => (node.nodeName === '#text' ? node.value : (node.childNodes ?? []).map(textOf).join(''))
const expected = new Map()
let count = 0
const walk = node => {
  const name = attribute(node, 'data-name')
  if (name !== undefined) {
    count += 1
    expected.set(name, textOf(node.childNodes.find(each => attribute(each, 'class') === 'expected')))
  } else node.childNodes?.forEach(walk)
}
walk(parse(readFileSync(new URL('index.html', folder), 'utf8')))

let wrong = 0
for (const { name, text, reason } of differences) {
  if (!expected.has(name)) throw new Error(`Turndown has no case ${name}`)
  const theirs = treeOf(readCommonMark(expected.get(name))).join('\n')
  const ours = treeOf(readCommonMark(text)).join('\n')
  if ((theirs === ours) === (reason === undefined)) continue
  wrong += 1
  console.log(`${name}: ${reason ? 'has a reason, but gives the same page' : 'gives another page'}\nTurndown:\n${theirs}\nours:\n${ours}`)
}
const same = differences.filter(each => each.reason === undefined).length
console.log(`${count} cases: ${count - differences.length} with the same text, ${same} with another text for the same page, ${differences.length - same} with a reason`)
process.exit(wrong ? 1 : 0)
