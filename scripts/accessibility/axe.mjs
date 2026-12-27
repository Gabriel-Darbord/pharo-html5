// Asks axe-core about the cases of the ACT rules, or about real pages. It runs
// under jsdom, which has no layout, so only the rules that need none are asked.
//
//   node axe.mjs <file to write>                      the cases of tests/act
//   node axe.mjs <file to write> <folder> [<number>]  the pages of a folder
//
// scripts/compare/fetch.mjs downloads such a folder. The number says how many
// of its pages are taken, spread over the folder. The answer has, for each
// page, the elements in the order of the tree (with those of a shadow tree
// after their host), and for each one the role and the name that axe-core
// finds. It also has the elements where a rule of axe-core found a fault, no
// fault, or could not decide.
import { mkdirSync, readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads'

const cases = fileURLToPath(new URL('../../tests/act/cases.json', import.meta.url))
const largest = 300_000 // Bytes. axe-core takes minutes for a larger page.

function elementsOf(root) {
  const found = []
  const walk = node => {
    for (const each of node.children) {
      found.push(each)
      if (each.shadowRoot) walk(each.shadowRoot)
      walk(each)
    }
  }
  walk(root)
  return found
}

// jsdom does not read shadow trees that a page writes as templates.
function buildShadowTrees(node) {
  for (const template of node.querySelectorAll('template[shadowrootmode]')) {
    const shadow = template.parentNode.attachShadow({ mode: 'open' })
    shadow.append(template.content)
    template.remove()
    buildShadowTrees(shadow)
  }
}

async function judge({ key, html, file, type }, { JSDOM, VirtualConsole }, axe) {
  const contentType = { svg: 'image/svg+xml', xml: 'application/xml' }[type] ?? 'text/html'
  let charset = ''
  if (file) try { charset = `; charset=${readFileSync(file.replace(/\.html$/, '.charset'), 'utf8')}` } catch {}
  const dom = new JSDOM(file ? readFileSync(file) : html, { contentType: contentType + charset, url: 'https://example.org/', virtualConsole: new VirtualConsole() })
  const { window } = dom
  const { document } = window
  if (contentType === 'text/html') buildShadowTrees(document)
  const elements = elementsOf(document)
  const rules = axe.getRules().filter(each => each.actIds?.length > 0).map(each => each.ruleId)
  const result = await axe.run(document.documentElement, { runOnly: { type: 'rule', values: rules }, elementRef: true, iframes: false, preload: false })
  const places = new Map(elements.map((each, index) => [each, index + 1]))
  const answers = {}
  for (const [name, list] of [['fault', result.violations], ['pass', result.passes], ['unsure', result.incomplete]]) {
    for (const rule of list) {
      const found = rule.nodes.map(each => places.get(each.element)).filter(Boolean)
      if (found.length > 0) (answers[rule.id] ??= {})[name] = found
    }
  }
  axe.setup(document.documentElement)
  const { text, aria, dom: seen } = axe.commons
  const said = elements.map(each => {
    const node = axe.utils.getNodeFromTree(each)
    if (!node) return null
    try {
      return [aria.getRole(node) ?? '', text.accessibleTextVirtual(node), seen.isVisibleToScreenReaders(node) ? 1 : 0]
    } catch {
      return null // On a few pages axe-core has an error of its own.
    }
  })
  axe.teardown()
  window.close()
  return { key, tags: elements.map(each => each.localName), said, answers }
}

if (isMainThread) {
  const [target, folder, count = '60'] = process.argv.slice(2)
  let tasks
  if (folder) {
    const all = readdirSync(folder).filter(each => each.endsWith('.html') && statSync(join(folder, each)).size <= largest).sort()
    const step = Math.max(1, all.length / Number(count))
    tasks = Array.from({ length: Math.min(all.length, Number(count)) }, (_, index) => all[Math.floor(index * step)])
      .map(each => ({ key: each, file: join(folder, each) }))
  } else {
    tasks = JSON.parse(readFileSync(cases, 'utf8')).cases.map(each => ({ key: `${each.rule}/${each.id}`, html: each.built ?? each.text, type: each.type }))
  }
  const results = []
  let next = 0
  await Promise.all([1, 2, 3].map(() => new Promise((resolve, reject) => {
    const worker = new Worker(new URL(import.meta.url), { workerData: {} })
    const give = () => next < tasks.length ? worker.postMessage({ index: next, task: tasks[next++] }) : worker.terminate().then(resolve)
    worker.on('message', ({ index, result, failed }) => {
      if (failed) console.error(`${tasks[index].key}: ${failed}`)
      else results[index] = result
      give()
    })
    worker.on('error', reject)
    give()
  })))
  const require = createRequire(import.meta.url)
  const axe = require('axe-core')
  const rules = {}
  for (const each of axe.getRules()) for (const id of each.actIds ?? []) (rules[id] ??= []).push(each.ruleId)
  const found = results.filter(Boolean)
  mkdirSync(dirname(target), { recursive: true })
  writeFileSync(target, JSON.stringify({ version: axe.version, rules, pages: found }))
  console.log(`${found.length} of ${tasks.length} pages`)
} else {
  const require = createRequire(import.meta.url)
  const jsdom = require('jsdom')
  const axe = require('axe-core')
  parentPort.on('message', async ({ index, task }) => {
    try {
      parentPort.postMessage({ index, result: await judge(task, jsdom, axe) })
    } catch (error) {
      parentPort.postMessage({ index, failed: String(error.stack).slice(0, 600) })
    }
  })
}
