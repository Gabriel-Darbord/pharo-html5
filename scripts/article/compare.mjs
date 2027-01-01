// Compares the articles that Pharo found in the test pages of Readability with
// the expected ones, as test/test-readability.js of Readability does: both are
// put through js-beautify and jsdom, and then the two trees are walked together.
//
//   node compare.mjs [results.json] [--plant=<fault>] [--japanese | --kakaku]
//
// The results are those of HTML5ArticlePages>>writePages. With --japanese or
// --kakaku they are those of writeJapanesePagesOf:, for that set of japanese.mjs.
// explained.json has the pages that may differ, each with its reason and the
// differences that it has, word for word. The program fails when a page has
// another difference, or one less, and when fewer than 120 pages are the same. Of
// those in Shift_JIS, all must be the same.
//
// With --plant the program puts a fault into the result of each page first, those
// in explained.json too, and fails when it does not find it in every page. A page
// that is already wrong cannot show a fault, so it fails too. The faults are half,
// menu, author and lost; "all" takes each.
import { readFileSync, readdirSync } from 'node:fs'
import { join } from 'node:path'
import { JSDOM } from 'jsdom'
import beautify from 'js-beautify'
import { name as isXMLName } from 'xml-name-validator'
import { sets } from './japanese.mjs'

const here = import.meta.dirname
const args = process.argv.slice(2)
const set = Object.keys(sets).find(each => args.includes(`--${each}`))
const file = args.find(each => !each.startsWith('--')) ?? join(here, 'cache', `${set ?? 'pages'}.json`)
const fault = args.find(each => each.startsWith('--plant='))?.slice('--plant='.length)
const folder = set ? join(here, 'cache', set) : join(here, 'cache', 'readability', 'test', 'test-pages')
const names = set ? Object.keys(sets[set]) : readdirSync(folder)
const least = set ? names.length : 120

const read = path => readFileSync(path, 'utf8')
const oneSpace = text => text.replace(/\s+/g, ' ')

// The settings of test/utils.js of Readability.
const settings = {
  indent_size: 4,
  indent_char: ' ',
  indent_level: 0,
  indent_with_tabs: false,
  preserve_newlines: false,
  break_chained_methods: false,
  eval_code: false,
  unescape_strings: false,
  wrap_line_length: 0,
  wrap_attributes: 'auto',
  wrap_attributes_indent_size: 4
}

function treeOf(html) {
  const { document } = new JSDOM(beautify.html(html, settings), { url: 'http://fakehost/test/page.html' }).window
  const walker = document.createTreeWalker(document, 128 /* comments */)
  const comments = []
  while (walker.nextNode()) comments.push(walker.currentNode)
  comments.forEach(each => each.remove())
  return document
}

function nextNode(node) {
  if (node.firstChild) return node.firstChild
  while (node && !node.nextSibling) node = node.parentNode
  return node ? node.nextSibling : null
}

function nextFullNode(node) {
  do node = nextNode(node)
  while (node && node.nodeType === 3 && !node.textContent.trim())
  return node
}

function describe(node) {
  if (!node) return '(no node)'
  if (node.nodeType === 3) return `text "${oneSpace(node.textContent)}"`
  return `<${node.localName}${attributesOf(node).map(([name, value]) => ` ${name}="${value}"`).join('')}>`
}

const attributesOf = node =>
  [...node.attributes].filter(each => isXMLName(each.name)).map(each => [each.name, each.value]).sort(([a], [b]) => (a < b ? -1 : 1))

function pathOf(node) {
  const names = []
  for (let each = node; each?.parentNode; each = each.parentNode) names.unshift(each.localName ?? '#text')
  return names.slice(2).join(' > ')
}

// Answers where the two trees differ. The walk goes on after an element with
// other attributes and after another text, so that these hide nothing behind them.
// It ends where one tree has a node that the other does not have.
function treeDifferences(actual, expected) {
  const differences = []
  let one = actual.documentElement
  let other = expected.documentElement
  while (one || other) {
    if (describe(one) !== describe(other)) {
      differences.push(`tree at ${pathOf(one ?? other)}: ${describe(one)} in place of ${describe(other)}`)
      if (one?.nodeName !== other?.nodeName) return differences
    }
    one = nextFullNode(one)
    other = nextFullNode(other)
  }
  return differences
}

// A fact is one line for Pharo; Readability keeps the lines of the page in some.
const fold = fact => (typeof fact === 'string' ? oneSpace(fact).trim() : fact ?? null)

// Answers what differs in the facts. The first four, and whether the page has an
// article, are always compared; the others where the test page names them.
function factDifferences(actual, expected) {
  const always = ['title', 'byline', 'excerpt', 'siteName', 'readerable']
  const named = ['dir', 'lang', 'publishedTime'].filter(each => expected[each])
  return [...always, ...named]
    .filter(each => fold(actual[each]) !== fold(expected[each]))
    .map(each => `${each}: ${JSON.stringify(actual[each])} in place of ${JSON.stringify(expected[each])}`)
}

// Each fault changes one result.
const faults = {
  half(result) {
    const { document } = new JSDOM(result.content).window
    const walker = document.createTreeWalker(document.body, 4 /* texts */)
    const texts = []
    while (walker.nextNode()) if (walker.currentNode.textContent.trim()) texts.push(walker.currentNode)
    texts.slice(Math.floor(texts.length / 2)).forEach(each => each.remove())
    return { ...result, content: document.body.innerHTML }
  },
  menu(result) {
    const menu = '<ul><li><a href="http://fakehost/">Home</a></li><li><a href="http://fakehost/news">News</a></li></ul>'
    return { ...result, content: result.content.replace(/^<div[^>]*>/, tag => tag + menu) }
  },
  author(result) {
    return { ...result, byline: 'Somebody Else' }
  },
  lost() {
    return undefined
  }
}

function differencesOf(result, page) {
  if (!result) return ['no result']
  if (result.content == null) return ['no article']
  // The div around the article has no name in Pharo.
  const content = result.content.replace(/^<div[^>]*>/, '<div id="readability-page-1" class="page">')
  return [...treeDifferences(treeOf(content), page.tree), ...factDifferences(result, page.facts)]
}

// Answers whether these are the differences that explained.json has for the page.
function isExpected(differences, page) {
  return JSON.stringify(differences) === JSON.stringify(explained[page.name]?.differences ?? [])
}

const results = JSON.parse(read(file))
const explained = set ? {} : JSON.parse(read(join(here, 'explained.json')))
const pages = names.map(name => ({
  name,
  tree: treeOf(read(join(folder, name, 'expected.html')).trim()),
  facts: JSON.parse(read(join(folder, name, 'expected-metadata.json')))
}))

if (fault) {
  // Only a page that is as expected without the fault can show it.
  const right = pages.filter(page => isExpected(differencesOf(results[page.name], page), page))
  let missed = pages.length < least ? 1 : 0
  for (const name of fault === 'all' ? Object.keys(faults) : [fault]) {
    const found = right.filter(page => !isExpected(differencesOf(faults[name](results[page.name]), page), page))
    console.log(`The fault "${name}" was found in ${found.length} of ${pages.length} pages.`)
    if (found.length < pages.length) missed++
  }
  process.exit(missed ? 1 : 0)
}

let same = 0
let wrong = 0
for (const page of pages) {
  const differences = differencesOf(results[page.name], page)
  if (differences.length === 0) same++
  if (isExpected(differences, page)) {
    if (differences.length > 0) console.log(`${page.name}: explained: ${explained[page.name].reason}`)
  } else {
    wrong++
    console.log(`${page.name}: ${explained[page.name] ? 'NOT THE DIFFERENCES IN explained.json' : 'DIFFERENT'}`)
  }
  differences.slice(0, 10).forEach(each => console.log(`    ${each.slice(0, 500)}`))
  if (differences.length > 10) console.log(`    and ${differences.length - 10} more`)
}
for (const name of Object.keys(explained).filter(each => !pages.some(page => page.name === each))) {
  wrong++
  console.log(`${name}: is in explained.json, but is no page`)
}
console.log(`${same} of ${pages.length} pages are the same, ${pages.length - same} are different, and ${wrong} need a look.`)
if (wrong || same < least) process.exit(1)
