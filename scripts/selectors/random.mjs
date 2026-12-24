// Writes random pairs of a page and a selector, with the elements that the
// selector finds: in jsdom, and in css-select on the tree of parse5. The same
// seed gives the same pairs. HTML5SelectorCases reads the file in Pharo.
//
//   node random.mjs <file> [number of pairs] [seed]
//
// Where the two packages differ, a rule of differences.mjs says which one
// follows the standard. The program fails when no rule does. In the file, such
// a pair has the names of its rules in "why", and "rules" has their sentences.
import { writeFileSync, mkdirSync } from 'node:fs'
import { dirname } from 'node:path'
import { JSDOM } from 'jsdom'
import { parse } from 'parse5'
import { adapter } from 'parse5-htmlparser2-tree-adapter'
import { selectAll } from 'css-select'
import { randomPage, randomSelector, startAt } from './pairs.mjs'
import { decide, rules, runWith } from './differences.mjs'

const [file, count = '5000', seed = '1'] = process.argv.slice(2)
const trees = []
const cases = []
const counts = { pairs: 0, 'with elements': 0, 'in one element': 0, same: 0, 'the same, but not as the standard says': 0 }
const reasons = new Map()
let undecided = 0
let explained = 0
startAt(Number(seed))

// All elements in the order of the document, without the content of templates.
function elementsOf(document) {
  const all = []
  const walk = node => {
    for (const child of node.children ?? []) {
      if (child.type === 'root') continue
      if (child.attribs) all.push(child)
      walk(child)
    }
  }
  walk(document)
  return all
}

function attempt(action) {
  try {
    return action()
  } catch (error) {
    return 'error: ' + error.message.split('\n')[0]
  }
}

for (let index = 0; index < Number(count); index++) {
  const source = randomPage()
  const { window } = new JSDOM(source)
  const { document } = window
  const all = [...document.querySelectorAll('*')]
  const tree = parse(source, { treeAdapter: adapter })
  const others = elementsOf(tree)
  const quirks = document.compatMode === 'BackCompat'
  const names = all.map(each => each.localName)
  if (names.join() !== others.map(each => each.name).join()) throw new Error('two trees of ' + source)
  // Most selectors should find something, so an empty answer is taken only at
  // the fourth attempt.
  let selector, scope, inJsdom, why
  const search = text => attempt(() => [...(scope ? all[scope - 1] : document).querySelectorAll(text)].map(each => all.indexOf(each) + 1))
  for (let left = 4; left > 0; left = inJsdom.length > 0 ? 0 : left - 1) {
    ({ selector, scope } = randomSelector(all))
    inJsdom = search(selector)
  }
  const root = scope ? others[scope - 1] : tree
  const inCssSelect = attempt(() => selectAll(selector, root.children, { relativeSelector: false, quirksMode: quirks, ...(scope ? { context: root } : {}) }).map(each => others.indexOf(each) + 1))

  // The rules are tried also when the two agree: both can be wrong.
  const same = String(inJsdom) === String(inCssSelect)
  const decision = decide({ selector, scope, quirks }, tree, others, search)
  const value = decision?.value ?? inJsdom
  if (same) counts.same++
  if (!decision) {
    undecided++
    const byRules = attempt(() => runWith(Object.keys(rules), { selector, scope, quirks }, tree, others))
    console.log(`${selector.replace(/\s+/g, ' ')}\n  in ${scope || 'the document'} of ${JSON.stringify(source)}\n  jsdom ${inJsdom}\n  css-select ${inCssSelect}\n  css-select, with the rules ${byRules}`)
  } else if (!same || String(value) !== String(inJsdom)) {
    if (same) counts['the same, but not as the standard says']++
    explained++
    why = decision.names
    for (const name of decision.names) reasons.set(name, (reasons.get(name) ?? 0) + 1)
  }
  counts.pairs++
  if (typeof value !== 'string' && value.length > 0) counts['with elements']++
  if (scope) counts['in one element']++
  trees.push({ kind: 'page', source, names })
  cases.push({ method: 'querySelectorAll', selector, tree: trees.length, scope, ...(typeof value === 'string' ? { error: true } : { value }), why })
  window.close()
  // jsdom frees the memory of a page only when the program waits.
  if (index % 50 === 0) await new Promise(resolve => setTimeout(resolve))
}

mkdirSync(dirname(file), { recursive: true })
writeFileSync(file, JSON.stringify({ seed: Number(seed), rules, trees, files: [{ path: 'random pairs', cases }] }))
console.log(Object.entries(counts).map(([key, value]) => `${key}: ${value}`).join(', '))
console.log(`${explained} pairs needed a rule, some by more than one rule:`)
for (const [name, number] of [...reasons].sort((a, b) => b[1] - a[1])) {
  console.log(`  ${number}: ${rules[name].where}. Right is ${rules[name].right}.\n    ${rules[name].standard}`)
}
console.log(`${undecided} pairs without a reason`)
process.exitCode = undecided === 0 ? 0 : 1
