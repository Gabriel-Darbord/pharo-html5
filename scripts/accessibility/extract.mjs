// Takes the test cases of the ACT rules out of two checkouts, and writes them
// to tests/act/.
//
//   node extract.mjs <checkout of the cases> <checkout of the rules>
//
// The cases are the files that the W3C publishes. They come from
// https://github.com/w3c/wcag-act-rules at the first commit below. The rules
// are https://github.com/act-rules/act-rules.github.io at the second commit.
// The script looks for each case in the text of its rule there, and marks the
// cases of an older version of a rule: the W3C still publishes those.
//
// Some cases build a shadow tree with a script. This library runs no script,
// so the script runs here, in jsdom, and the page is written a second time as
// `built`: with the shadow tree in it, as a declarative shadow root.
import { execFileSync } from 'node:child_process'
import { mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { JSDOM } from 'jsdom'

const commits = {
  cases: '93c033bb89cb0f41168008c8bea9660d74930db3',
  rules: '9741a95ebe8921d568d1b69af73c1a2ed02532ef',
}
const [cases, rules] = process.argv.slice(2)
for (const [folder, commit] of [[cases, commits.cases], [rules, commits.rules]]) {
  const head = execFileSync('git', ['-C', folder, 'rev-parse', 'HEAD'], { encoding: 'utf8' }).trim()
  if (head !== commit) throw new Error(`${folder} is at ${head}, not at ${commit}`)
}
const root = join(cases, 'content-assets/wcag-act-rules')
const target = join(fileURLToPath(new URL('.', import.meta.url)), '../../tests/act')

// The examples of a rule, without white space, by what is expected of them.
const squeeze = text => text.replaceAll('/WAI/content-assets/wcag-act-rules/test-assets', '/test-assets').replace(/\s+/g, '')
const examples = new Map()
const names = new Map()
for (const name of readdirSync(join(rules, '_rules')).filter(each => each.endsWith('.md'))) {
  const text = readFileSync(join(rules, '_rules', name), 'utf8').replaceAll('\r\n', '\n')
  if (/^deprecated/m.test(text)) continue
  const id = text.match(/^id: (\S+)/m)[1]
  names.set(id, name)
  examples.set(id, [...`${text}\n#`.matchAll(/^#### (Passed|Failed|Inapplicable) [Ee]xample \d+\s*$(.*?)(?=^#)/gms)]
    .map(([, expected, body]) => ({ expected: expected.toLowerCase(), code: squeeze(body.match(/^```\w+[^\n]*\n(.*?)^```/ms)[1]) })))
}

// The page after its scripts, with its shadow trees.
function build(text) {
  const { document } = new JSDOM(text, { runScripts: 'dangerously' }).window
  for (const host of document.querySelectorAll('*')) {
    if (!host.shadowRoot) continue
    const template = document.createElement('template')
    template.setAttribute('shadowrootmode', 'open')
    template.innerHTML = host.shadowRoot.innerHTML
    host.prepend(template)
  }
  document.querySelectorAll('script').forEach(each => each.remove())
  return `<!DOCTYPE html>\n${document.documentElement.outerHTML}`
}

const published = JSON.parse(readFileSync(join(root, 'testcases.json'), 'utf8')).testcases
const written = published.map(each => {
  const text = readFileSync(join(root, each.relativePath), 'utf8').replaceAll('\r\n', '\n')
  const squeezed = squeeze(text)
  const isCurrent = examples.get(each.ruleId).some(({ expected, code }) => expected === each.expected && squeezed.includes(code))
  return {
    rule: each.ruleId,
    id: each.testcaseId,
    title: each.testcaseTitle,
    expected: each.expected,
    ...(isCurrent ? {} : { older: true }),
    type: each.relativePath.split('.').pop(),
    text,
    ...(/attachShadow/.test(text) ? { built: build(text) } : {}),
  }
}).sort((a, b) => a.rule.localeCompare(b.rule, 'en') || a.title.localeCompare(b.title, 'en', { numeric: true }) || a.id.localeCompare(b.id, 'en'))

const titles = Object.fromEntries([...new Map(published.map(each => [each.ruleId, each.ruleName]))].sort(([a], [b]) => a.localeCompare(b, 'en')))
mkdirSync(target, { recursive: true })
writeFileSync(join(target, 'cases.json'), `{
"commits": ${JSON.stringify(commits)},
"rules": ${JSON.stringify(titles, null, 1)},
"cases": [
${written.map(each => JSON.stringify(each)).join(',\n')}
]
}
`)
const licence = readFileSync(join(rules, 'pages/license.md'), 'utf8').replaceAll('\r\n', '\n').replace(/^---.*?---\n+/s, '')
writeFileSync(join(target, 'LICENSE.md'), licence)

const count = (list, key) => JSON.stringify(list.reduce((all, each) => ({ ...all, [each[key]]: (all[each[key]] ?? 0) + 1 }), {}))
console.log(`${written.length} cases of ${Object.keys(titles).length} rules: ${count(written, 'expected')}, ${count(written, 'type')}`)
console.log(`${written.filter(each => each.older).length} of an older version of their rule, ${written.filter(each => each.built).length} with a shadow tree that a script builds`)
