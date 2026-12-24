// Takes the inputs and the expected answers of the web platform tests about
// selectors out of their pages, and writes them to tests/wpt-selectors/.
//
//   node extract.mjs <folder of the tests>
//
// The folder is a checkout of https://github.com/web-platform-tests/wpt at the
// commit below, with at least the folders css/selectors, css/support,
// dom/nodes, common and resources.
//
// The pages take some minutes. What they answer is kept in the folder cache;
// delete it to run them again.
import { spawn } from 'node:child_process'
import { copyFileSync, existsSync, mkdirSync, readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'

const commit = '7b578f6372269ffbc590c59e89072c7aaacaf017'
const wpt = process.argv[2]
const here = fileURLToPath(new URL('.', import.meta.url))
const target = join(here, '../../tests/wpt-selectors')

const listing = folder => readdirSync(join(wpt, folder)).flatMap(name => {
  const path = `${folder}/${name}`
  return statSync(join(wpt, path)).isDirectory() ? listing(path) : [path]
}).sort()

const isPage = path => /\.(html|htm|xht|xhtml|xml|svg|window\.js)$/.test(path)
const about = /(querySelector|querySelectors|Element-matches|webkitMatchesSelector|Element-closest|query-target)/i
const groups = {
  'dom-nodes': listing('dom/nodes').filter(path => isPage(path) && about.test(path) && !path.slice(10).includes('/')),
  'css-selectors': listing('css/selectors').filter(path => isPage(path) && !path.startsWith('css/selectors/parsing/')),
  parsing: listing('css/selectors/parsing').filter(isPage),
}

const textOf = path => readFileSync(join(wpt, path), 'utf8')

// Why a page is not run, or undefined when it is run.
function reasonAgainst(path) {
  const text = textOf(path)
  if (/\.tentative\./.test(path)) return 'tentative: no standard says it yet'
  if (/-manual\./.test(path)) return 'a person must act'
  if (/rel=["']?(mis)?match/.test(text)) return 'a picture: it is compared with the picture of another page'
  if (/testdriver\.js/.test(text)) return 'a script that acts as the user does'
  if (path === 'css/selectors/invalidation/has-complexity.html') return 'a script: it makes trees of 10,000 elements to find a browser that takes too long'
  if (path.startsWith('css/selectors/media/')) return 'a state: a sound or a film that plays'
  if (/\/(focus|hover|active)-/.test(path)) return 'a state: where the user points or types'
  if (!/testharness\.js/.test(text) && !path.endsWith('.js')) {
    if (/crash/.test(path)) return 'it judges only that the browser does not crash'
    return 'no test: a part of another page, or what another page is compared with'
  }
  return undefined
}

function runPage(page) {
  return new Promise(resolve => {
    const child = spawn(process.execPath, [join(here, 'page.mjs'), wpt, page], { stdio: ['ignore', 'pipe', 'pipe'] })
    const parts = []
    let errors = ''
    child.stdout.on('data', part => parts.push(part))
    child.stderr.on('data', part => { errors += part })
    child.on('close', () => {
      try { resolve(JSON.parse(Buffer.concat(parts).toString())) } catch { resolve({ page, failed: errors.slice(0, 2000) }) }
    })
  })
}

const cache = join(here, 'cache')
const cached = join(cache, 'pages.json')
const results = new Map(existsSync(cached) ? JSON.parse(readFileSync(cached, 'utf8')) : [])
const pages = Object.values(groups).flat().filter(path => reasonAgainst(path) === undefined && !results.has(path))
const queue = [...pages]
await Promise.all([1, 2, 3].map(async () => {
  while (queue.length > 0) {
    const page = queue.shift()
    const start = Date.now()
    const result = await runPage(page)
    results.set(page, result)
    console.error(`${pages.length - queue.length}/${pages.length} ${page}: ${result.cases?.length} cases, ${result.runs} runs, ${Math.round((Date.now() - start) / 1000)} s`)
  }
}))
mkdirSync(cache, { recursive: true })
writeFileSync(cached, JSON.stringify([...results]))

const needsState = /:(hover|active|focus|focus-within|focus-visible|target|visited|checked|indeterminate|default|open|popover-open|modal|fullscreen|placeholder-shown|user-valid|user-invalid|valid|invalid|in-range|out-of-range|state|disabled|enabled|read-write|read-only|dir)\b/
const reasonOf = ({ selector, xml, shadow }) =>
  shadow || /:host|::slotted|::part/.test(selector) ? 'a shadow tree'
    : needsState.test(selector) ? 'a state that a script or the address of the page sets'
      : xml ? 'the rules of XML for names'
        : 'UNEXPLAINED'
// Why nothing of a whole test was kept.
function reasonOfTest(path, { test, passed, message }) {
  if (/supports? |no parameter$/.test(test)) return 'it asks only whether there is such a method, or gives it no text'
  if (/ in @media$/.test(test)) return 'the same question as without @media, which is in the data'
  if (/[{}]/.test(test) && /attribute-case\/syntax/.test(path)) return 'the brace ends the selector: it is about the style sheet around it'
  if (/pseudo-element|::(before|after|first-)/i.test(test)) return 'a pseudo-element: it is no element, so no search answers it'
  if (/hash-collision/.test(path)) return 'a style sheet that a script adds'
  if (/defined|state-in-has/.test(path)) return 'a script: it says which elements are defined, or gives them a state of its own'
  if (/css-nesting/.test(path)) return 'a style sheet with rules inside of rules'
  return passed ? 'no selector decides it: it passes even when any one answer is changed' : `jsdom fails it, so its answer is not to be had: ${message}`
}

// A string of Pharo has whole characters only.
const halfPair = text => /[\ud800-\udbff](?![\udc00-\udfff])|(?<![\ud800-\udbff])[\udc00-\udfff]/
  .test(text.replace(/\\u([0-9a-f]{4})/g, (_, code) => String.fromCharCode(parseInt(code, 16))))

const left = []
const counts = {}
mkdirSync(target, { recursive: true })
copyFileSync(join(wpt, 'LICENSE.md'), join(target, 'LICENSE.md'))
for (const [group, paths] of Object.entries(groups)) {
  const trees = new Map()
  const files = []
  for (const path of paths) {
    const reason = reasonAgainst(path)
    if (reason !== undefined) {
      left.push({ path, reason })
      continue
    }
    const result = results.get(path)
    if (result.failed !== undefined || result.status !== 0) {
      left.push({
        path,
        reason: result.failed !== undefined ? `UNEXPLAINED ${result.failed}`
          : result.status === 1 ? 'a script that jsdom does not run' : 'a script that waits for what jsdom does not do',
      })
      continue
    }
    const seen = new Set()
    const cases = []
    const mine = { path, cases: [] }
    for (const { tree, test, ...each } of result.cases) {
      const made = { ...each }
      if (halfPair(tree ?? '') || halfPair(JSON.stringify(each))) {
        mine.cases.push({ test, selector: each.selector, reason: 'half of a pair of surrogates: no text of Pharo can have it' })
        continue
      }
      if (tree !== undefined) {
        if (!trees.has(tree)) trees.set(tree, trees.size + 1)
        made.tree = trees.get(tree)
      }
      const key = JSON.stringify(made)
      if (seen.has(key)) continue
      seen.add(key)
      cases.push(made)
    }
    if (cases.length > 0) files.push({ path, cases })
    for (const each of result.out) mine.cases.push({ test: each.test, selector: each.selector, reason: reasonOf(each) })
    // When the page asked before its tests, these answers are those of its tests.
    const early = result.cases.some(each => each.test === '(before the tests)')
    for (const each of early ? [] : result.rest) mine.cases.push({ test: each.test, reason: reasonOfTest(path, each) })
    if (cases.length === 0) mine.none = true
    if (mine.cases.length > 0) left.push(mine)
  }
  counts[group] = { files: files.length, cases: files.reduce((sum, file) => sum + file.cases.length, 0) }
  const lines = list => list.map(each => typeof each === 'string' ? each : JSON.stringify(each)).join(',\n')
  // The pages name their authors with their addresses. No test asks for them.
  const withoutAddresses = text => text.replace(/mailto:[^"\\]+/g, 'mailto:').replace(/[\w.+-]+@[\w-]+(\.[\w-]+)*\.(com|org|io|ch)\b/g, 'author@example.org')
  writeFileSync(join(target, `${group}.json`),
    withoutAddresses(`{"commit":"${commit}",\n"trees":[\n${lines([...trees.keys()])}\n],\n"files":[\n` +
    files.map(({ path, cases }) => `{"path":${JSON.stringify(path)},"cases":[\n${lines(cases)}\n]}`).join(',\n') + '\n]}\n'))
}

// The list of all that is left out, for a reader.
const plural = (count, word) => `${count} ${word}${count === 1 ? '' : 's'}`
const code = text => {
  const line = text.replace(/\s+/g, ' ').trim()
  const short = line.length > 160 ? line.slice(0, 160) + '…' : line
  return short.includes('`') ? `\`\` ${short} \`\`` : `\`${short}\``
}
const byReason = new Map()
for (const { path, reason } of left.filter(each => each.reason)) byReason.set(reason, [...byReason.get(reason) ?? [], path])
const some = left.filter(each => each.cases)
writeFileSync(join(target, 'left-out.md'), [
  '# What is left out of the web platform tests',
  '',
  `This list is written by \`scripts/selectors/extract.mjs\`, with the tests at commit \`${commit}\`. It names each file and each case that is not in the data next to it, and says why.`,
  '',
  '## Files',
  '',
  ...[...byReason].sort(([a], [b]) => a < b ? -1 : 1).flatMap(([reason, paths]) =>
    [`### ${reason[0].toUpperCase()}${reason.slice(1)} (${plural(paths.length, 'file')})`, '', ...paths.map(path => `- \`${path}\``), '']),
  '## Cases',
  '',
  'The other cases of these files are in the data, except where the title says that there is none. A line has the name of the test, and the selector when only one of its questions is left out.',
  '',
  ...some.flatMap(({ path, cases, none }) => [
    `### ${path}${none ? ' (no case is left)' : ''}`, '',
    ...new Set(cases.map(({ test, selector, reason }) =>
      `- ${code(test)}${selector === undefined ? '' : `, ${code(selector)}`}: ${reason.replace(/\s+/g, ' ').slice(0, 200)}`)), '']),
].join('\n'))
console.log(counts)
