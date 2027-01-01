// Runs Readability on jsdom, and writes what it finds in the same form as
// HTML5ArticlePages does in Pharo.
//
//   node readability.mjs pages <file>       with Readability at the pinned commit
//   node readability.mjs benchmark <file>   with @mozilla/readability 0.6.0
//   node readability.mjs japanese           with Readability at the pinned commit
//   node readability.mjs kakaku             with Readability at the pinned commit
//
// The first is a check of compare.mjs. The second is what the benchmark
// compares this library with; it does what its extractors/readability_js does.
// The others write what is expected of the pages in Shift_JIS next to them, for
// compare.mjs. jsdom finds their encoding and decodes them.
import { createRequire } from 'node:module'
import { readFileSync, readdirSync, writeFileSync } from 'node:fs'
import { gunzipSync } from 'node:zlib'
import { join } from 'node:path'
import { JSDOM, VirtualConsole } from 'jsdom'
import * as released from '@mozilla/readability'
import { sets } from './japanese.mjs'

const [kind, file] = process.argv.slice(2)
const cache = join(import.meta.dirname, 'cache')
const results = {}

if (kind === 'pages' || sets[kind]) {
  const { Readability, isProbablyReaderable } = createRequire(import.meta.url)(join(cache, 'readability', 'index.js'))
  const folder = kind === 'pages' ? join(cache, 'readability', 'test', 'test-pages') : join(cache, kind)
  for (const name of readdirSync(folder)) {
    const bytes = readFileSync(join(folder, name, 'source.html'))
    const dom = new JSDOM(kind === 'pages' ? bytes.toString('utf8').trim() : bytes, { url: 'http://fakehost/test/page.html' })
    const { document } = dom.window
    const readerable = isProbablyReaderable(document)
    const walker = document.createTreeWalker(document, 128 /* comments */)
    const comments = []
    while (walker.nextNode()) comments.push(walker.currentNode)
    comments.forEach(each => each.remove())
    const result = new Readability(document, { classesToPreserve: ['caption'] }).parse()
    results[name] = { ...result, readerable }
    dom.window.close()
    if (sets[kind]) {
      const { title, byline, dir, lang, excerpt, siteName, publishedTime } = result
      const facts = { title, byline, dir, lang, excerpt, siteName, publishedTime, readerable }
      writeFileSync(join(folder, name, 'expected.html'), result.content)
      writeFileSync(join(folder, name, 'expected-metadata.json'), JSON.stringify(facts, (key, value) => value ?? null, 2))
    }
  }
} else {
  const { Readability } = released.default ?? released
  const folder = join(cache, 'benchmark', 'html')
  for (const name of readdirSync(folder)) {
    const html = gunzipSync(readFileSync(join(folder, name))).toString('utf8')
    const dom = new JSDOM(html, { url: 'https://fake-url.com', virtualConsole: new VirtualConsole() })
    const article = new Readability(dom.window.document).parse()
    results[name.split('.')[0]] = { articleBody: article?.textContent ?? '' }
    dom.window.close()
  }
}
if (file) writeFileSync(file, JSON.stringify(results))
console.log(`${Object.keys(results).length} pages`)
