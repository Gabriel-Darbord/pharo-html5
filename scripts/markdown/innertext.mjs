// Takes the tests of innerText out of web-platform-tests, and writes them to
// tests/wpt-innertext/getter-tests.json.
//
//   node innertext.mjs [getter-tests.js]
//
// Without a file it downloads the one of the commit below. The file is a script
// that calls a function for each test: here these functions write the test
// down. No browser is needed, and no answer is computed here.
import { readFileSync, writeFileSync } from 'node:fs'
import { runInNewContext } from 'node:vm'

const commit = '7b578f6372269ffbc590c59e89072c7aaacaf017'
const address = `https://raw.githubusercontent.com/web-platform-tests/wpt/${commit}/html/dom/elements/the-innertext-and-outertext-properties/getter-tests.js`

const file = process.argv[2]
const text = file ? readFileSync(file, 'utf8') : await (await fetch(address)).text()

const tests = []
// What a browser answers as undefined is null here.
const add = inPicture => (html, expected, message) =>
  tests.push({ html, expected: expected ?? null, message: message ?? '', inPicture })
runInNewContext(text, {
  testText: add(false),
  testTextInSVG: add(true),
  CSS: { supports: () => true },
  document: { body: { attachShadow: true } },
}, { timeout: 10000 })

const lines = text.split('\n').filter(line => /^\s*testText/.test(line)).length
if (lines !== tests.length) throw new Error(`${lines} lines begin a test, but ${tests.length} tests ran`)
const target = new URL('../../tests/wpt-innertext/getter-tests.json', import.meta.url)
writeFileSync(target, '[\n' + tests.map(each => JSON.stringify(each)).join(',\n') + '\n]\n')
console.log(`${tests.length} tests, ${text.split('\n').filter(line => /^testText/.test(line)).length} of them at the start of a line`)
