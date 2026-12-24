// Runs one page of the web platform tests in jsdom, and notes each selector
// that the page asks about, the tree that it asks about, and the answer.
//
//   node page.mjs <folder of the tests> <path of the page>
//
// It prints one JSON object. extract.mjs starts it for each page.
//
// An answer is kept only when the page itself judges it. To find out, the page
// runs again with that one answer made wrong: when the test of the page then
// fails, the test judges the answer, and the answer of the first run, with
// which the test passes, is the one that the page expects.
import Module, { createRequire } from 'node:module'
import { existsSync, readFileSync } from 'node:fs'
import { join } from 'node:path'

const require = createRequire(import.meta.url)

// jsdom 31.3.0 does not do some things that the pages ask for. Without them
// the tests of a page fail there, and a failed test says no answer. Whether a
// change here is right is for the pages to judge: their tests must pass.
const changes = {
  // Every well-formed language counts, not only those of the registry.
  'css/parse/language.js': text => `${text}
exports.parseLanguageTag = input => {
  const tag = strings.toLowerCase(input)
  return /^([*]|[a-z]{1,8})(-([*]|[a-z0-9]{1,8}))*$/.test(tag) ? tag : null
}
`,
  // The options of a disabled select element are disabled.
  'css/match/selector.js': text => {
    const start = 'function isDisabled(element) {'
    if (!text.includes(start)) throw new Error('jsdom has changed')
    return text.replace(start, `${start}
  if (nodeHelpers.isHTMLElement(element, "optgroup", "option")) {
    for (let parent = element.parentNode; parent; parent = parent.parentNode) {
      if (nodeHelpers.isHTMLElement(parent, "select")) {
        if (isDisabled(parent)) return true
        break
      }
    }
  }`)
  },
}
const load = Module._extensions['.js']
Module._extensions['.js'] = (module, file) => {
  const change = Object.keys(changes).find(name => file.replaceAll('\\', '/').endsWith('/jsdom/living/' + name))
  if (!change) return load(module, file)
  module._compile(changes[change](readFileSync(file, 'utf8')), file)
}

const inside = name => require('./node_modules/jsdom/lib/jsdom/living/' + name)
const { JSDOM, VirtualConsole, requestInterceptor } = require('jsdom')
const helpers = inside('css/helpers/selectors.js')
const matcher = inside('css/match/selector.js')
const { serializeSelector } = inside('css/utils/serialize-selectors.js')
const StyleSheet = inside('css/CSSStyleSheet-impl.js').implementation
const StyleRule = inside('css/CSSStyleRule-impl.js').implementation
const idl = require('./node_modules/jsdom/lib/generated/idl/webidl2js-api.js')
const { setAttributeValue } = inside('attributes.js')
const DOMException = require('./node_modules/jsdom/lib/generated/idl/DOMException.js')

const [wpt, page] = process.argv.slice(2)
const origin = 'http://web-platform.test'
const namespaces = {
  'http://www.w3.org/1999/xhtml': 'html',
  'http://www.w3.org/2000/svg': 'svg',
  'http://www.w3.org/1998/Math/MathML': 'mathml',
  'http://www.w3.org/1999/xlink': 'xlink',
  'http://www.w3.org/XML/1998/namespace': 'xml',
  'http://www.w3.org/2000/xmlns/': 'xmlns',
}
const short = address => namespaces[address] ?? address ?? ''
const long = name => Object.keys(namespaces).find(key => namespaces[key] === name) ?? (name || null)

// --- Trees

const children = node => {
  const found = []
  for (let child = node.firstChild; child; child = child.nextSibling) found.push(child)
  return found
}

function snapshotNode(node) {
  switch (node.nodeType) {
    case 1: {
      const made = [node._localName, short(node._namespaceURI)]
      made.push(node._attributeList.map(({ _namespace, _namespacePrefix, _localName, _value }) =>
        _namespace === null ? [_localName, _value]
          : [_namespacePrefix ? `${_namespacePrefix}:${_localName}` : _localName, _value, short(_namespace)]))
      // The text of a script is long and selects nothing: one letter stands for it.
      const text = ['script', 'style'].includes(node._localName) && node.textContent !== ''
      made.push(text ? ['x'] : children(node).map(snapshotNode).filter(child => child !== null))
      if (node._templateContents) made.push(children(node._templateContents).map(snapshotNode))
      return made
    }
    case 3: case 4: return node.data
    case 8: return { comment: node.data }
    case 7: return { comment: node.data }
    case 10: return { doctype: node.name }
    default: return null
  }
}

const snapshots = new WeakMap()
function snapshot(root) {
  const known = snapshots.get(root)
  if (known?.version === root._version) return known.text
  const kind = root.nodeType === 9 ? 'document' : root.nodeType === 11 ? (root._host ? 'shadow' : 'fragment') : 'element'
  const tree = { kind }
  if (kind === 'document' && root.compatMode === 'BackCompat') tree.quirks = true
  if (kind !== 'document' && root._ownerDocument.compatMode === 'BackCompat') tree.quirks = true
  tree.nodes = kind === 'element' ? [snapshotNode(root)] : children(root).map(snapshotNode)
  const text = JSON.stringify(tree)
  snapshots.set(root, { version: root._version, text })
  return text
}

function* elementsOf(root) {
  if (root.nodeType === 1) yield root
  let node = root
  while (node) {
    if (node.firstChild) node = node.firstChild
    else {
      while (node && node !== root && !node.nextSibling) node = node.parentNode
      if (!node || node === root) return
      node = node.nextSibling
    }
    if (node.nodeType === 1) yield node
  }
}

// The place of an element is its number in the order of the document; the root
// of the tree is 0 when it is no element.
function placeOf(node, root) {
  if (node === root && node.nodeType !== 1) return 0
  let place = 0
  for (const element of elementsOf(root)) {
    place++
    if (element === node) return place
  }
  return -1
}

const plain = new JSDOM('<!DOCTYPE html>').window.document
const quirky = new JSDOM('').window.document

function rebuild(text) {
  const { kind, quirks, nodes } = JSON.parse(text)
  const model = quirks ? quirky : plain
  const document = model.implementation.createHTMLDocument('')
  const owner = quirks ? new JSDOM('').window.document : document
  const build = made => {
    if (typeof made === 'string') return owner.createTextNode(made)
    if (made.comment !== undefined) return owner.createComment(made.comment)
    if (made.doctype !== undefined) return owner.implementation.createDocumentType(made.doctype, '', '')
    const [name, space, attributes, inner, content] = made
    const element = owner.createElementNS(long(space), name)
    for (const [key, value, address] of attributes) {
      if (address) element.setAttributeNS(long(address), key, value)
      else setAttributeValue(idl.implForWrapper(element), key, value)
    }
    for (const child of inner) element.appendChild(build(child))
    if (content) for (const child of content) element.content.appendChild(build(child))
    return element
  }
  if (kind === 'element') return build(nodes[0])
  const root = kind === 'document' ? owner : owner.createDocumentFragment()
  while (root.firstChild) root.firstChild.remove()
  for (const node of nodes) {
    if (kind === 'document' && typeof node === 'string') continue
    root.appendChild(build(node))
  }
  return root
}

// --- One run of the page

let run

// A page can ask before its tests start, and keep the answer for them.
const outside = '(before the tests)'

const original = { ...helpers }
const plainAnswer = (value, root) =>
  typeof value === 'boolean' ? value
    : value === null ? null
      : Array.isArray(value) ? value.map(each => placeOf(each, root))
        : placeOf(value, root)

function wrongAnswer(answer, kind, method, scope) {
  if (kind === 'throw') throw DOMException.create(scope._globalObject, ['Made wrong', 'SyntaxError'])
  const other = scope.nodeType === 1 ? scope : scope.firstElementChild ?? scope._ownerDocument?.documentElement ?? null
  if (answer.error) return method === 'matches' ? false : method === 'querySelectorAll' ? [] : null
  const { value } = answer
  if (typeof value === 'boolean') return !value
  if (Array.isArray(value)) {
    if (kind === 'reverse') return [...value].reverse()
    return value.length > 0 ? value.slice(0, -1) : other ? [other] : []
  }
  return value === null ? other : null
}

function ask(method, scope, selector, compute, extra) {
  if (!run || run.busy) return compute()
  const test = run.stack.at(-1) ?? run.promise ?? run.single ?? outside
  const index = run.counts.get(test) ?? 0
  run.counts.set(test, index + 1)
  let answer = {}
  run.busy = true
  try {
    try {
      answer.value = compute()
    } catch (error) {
      answer.error = error
    }
    const repaired = run.repair?.(test, index, method, answer, scope)
    if (repaired) answer = repaired
    if (run.calls) {
      const root = scope.getRootNode()
      run.calls.push({
        test, index, method, selector, ...extra,
        tree: snapshot(root),
        xml: root._ownerDocument?._parsingMode === 'xml' || root._parsingMode === 'xml',
        scope: placeOf(scope, root),
        answer: answer.error ? { error: true } : { value: plainAnswer(answer.value, root) },
        repaired: Boolean(repaired),
      })
    }
  } finally {
    run.busy = false
  }
  if (run.wrong && run.wrong.index === index && run.wrong.tests.has(test)) {
    const wrong = wrongAnswer(answer, run.wrong.kind, method, scope)
    return wrong
  }
  if (answer.error) throw answer.error
  return answer.value
}

helpers.matches = (element, source) => ask('matches', element, source, () => original.matches(element, source))
helpers.closest = (element, source) => ask('closest', element, source, () => original.closest(element, source))
helpers.query = (scope, source, first) =>
  ask(first ? 'querySelector' : 'querySelectorAll', scope, source, () => {
    const found = original.query(scope, source, first)
    return first ? (Array.isArray(found) ? found[0] ?? null : found) : [...found]
  })

// The style sheets of a page: which elements does a rule match?
const author = 3
const { matchElementAgainstSelectors } = matcher
matcher.matchElementAgainstSelectors = (element, selectors, context, options) => {
  const compute = () => matchElementAgainstSelectors(element, selectors, context, options)
  if (!run || run.busy || !options?.all || element.nodeType !== 1 || context?.origin !== author ||
    context.nesting || context.scopes || context.parts?.length > 0) return compute()
  const found = ask('style', element, serializeSelector(selectors), () => compute().length > 0, {
    namespaces: Object.fromEntries(context.namespaces),
    shadow: context.root !== element.getRootNode(),
    again: other => matchElementAgainstSelectors(other, selectors, { ...context, root: other.getRootNode() }, { all: true }).length > 0,
  })
  return found ? selectors : []
}

// The rules of a sheet: they say how a selector is written in its standard form.
const sources = new WeakMap()
const ended = /\s*\{[^{}]*\}\s*$/
const { insertRule } = StyleSheet.prototype
StyleSheet.prototype.insertRule = function (text, index) {
  if (!run || !ended.test(text)) return insertRule.call(this, text, index)
  const selector = text.replace(ended, '')
  const place = askText('parse', selector, () => insertRule.call(this, text, index), this)
  const rule = this._rules?.[index ?? 0] ?? this.cssRules?.item?.(index ?? 0)
  if (rule) sources.set(rule, selector)
  return place
}

// A page can also write the text of a style element and look at its rules.
const cssRules = Object.getOwnPropertyDescriptor(StyleSheet.prototype, 'cssRules')
Object.defineProperty(StyleSheet.prototype, 'cssRules', {
  ...cssRules,
  get() {
    const rules = cssRules.get.call(this)
    const text = this.ownerNode?.textContent ?? ''
    const parts = /^([^{}@]+)\{[^{}]*\}\s*$/.exec(text)
    if (!run || run.busy || !parts || (run.stack.length === 0 && !run.single)) return rules
    const count = rules.length
    if (count === 1) sources.set(this._rules[0], parts[1])
    let wrong = false
    run.wrongNow = false
    try {
      askText('parse', parts[1], () => {
        if (count === 0) throw new Error('No rule')
      }, this)
    } catch (error) {
      wrong = count === 1
    }
    if (wrong) return []
    return run.wrongNow ? [{ selectorText: 'x' }] : rules
  },
})

const selectorText = Object.getOwnPropertyDescriptor(StyleRule.prototype, 'selectorText')
Object.defineProperty(StyleRule.prototype, 'selectorText', {
  ...selectorText,
  get() {
    // A browser keeps the numbers of An+B in 32 bits.
    const text = () => selectorText.get.call(this).replace(/\d{10,}/g, number => Math.min(number, 2 ** 31 - 1))
    return sources.has(this) ? askText('print', sources.get(this), text, this) : text()
  },
  set(value) {
    if (sources.has(this)) sources.set(this, value)
    selectorText.set.call(this, value)
  },
})

function askText(method, selector, compute, owner) {
  const test = run?.stack.at(-1) ?? run?.single
  if (!run || run.busy || test === undefined) return compute()
  const index = run.counts.get(test) ?? 0
  run.counts.set(test, index + 1)
  let value, error
  try { value = compute() } catch (thrown) { error = thrown }
  const repaired = run.repair?.(test, index, method, { value, error }, owner)
  if (repaired) ({ value, error } = repaired)
  run.calls?.push({ test, index, method, selector, repaired: Boolean(repaired), answer: error ? { error: true } : { value: method === 'print' ? value : true } })
  if (run.wrong && run.wrong.index === index && run.wrong.tests.has(test)) {
    if (method === 'print') return value + 'x'
    if (error) {
      run.wrongNow = true
      return 0
    }
    throw DOMException.create(owner._globalObject, ['Made wrong', 'SyntaxError'])
  }
  if (error) throw error
  return value
}

const report = `
setup({ output: false })
add_result_callback(({ name, status, message }) => { if (window.__result) window.__result({ name, status, message }) })
add_completion_callback((tests, status) => {
  if (window.__done) window.__done(tests.map(({ name, status, message }) => ({ name, status, message })), status.status)
})`

function serve(path) {
  let file = join(wpt, decodeURIComponent(path))
  if (path === '/resources/testharnessreport.js') return report
  if (!existsSync(file)) return null
  let text = readFileSync(file)
  if (path === '/resources/testharness.js') {
    text = text.toString()
      .replace('tests.current_test = this;', 'tests.current_test = this; if (window.__enter) window.__enter(this.name, this._is_promise_test);')
      .replace(/assert\((same_value\(actual, expected\)|expected\.indexOf\(actual\) != -1), "assert_(equals|in_array)"/g,
        'if (!($1) && window.__missed) window.__missed(actual, expected); $&')
      .replace('this.current_test = null;', 'this.current_test = null; if (window.__leave) window.__leave();')
  }
  return text
}
const types = { js: 'text/javascript', css: 'text/css', html: 'text/html', htm: 'text/html', xht: 'application/xhtml+xml', xhtml: 'application/xhtml+xml', xml: 'application/xml', svg: 'image/svg+xml' }
const typeOf = path => types[path.split('.').pop()] ?? 'text/plain'

// A wrong answer can leave a page waiting: it gets little more time than the
// first run took.
let limit = 12000

function runPage({ record, wrong, repair }) {
  return new Promise(resolve => {
    run = { stack: [], counts: new Map(), calls: record ? [] : null, wrong, repair, missed: new Map(), busy: false }
    const mine = run
    let dom
    const finish = (tests, status) => {
      clearTimeout(timer)
      const time = Date.now() - start
      if (record && !repair) limit = 1000 + 3 * time
      if (run === mine) run = null
      setTimeout(() => { try { dom.window.close() } catch {} }, 0)
      resolve({ tests, status, time, calls: mine.calls, missed: mine.missed })
    }
    const done = []
    const start = Date.now()
    const timer = setTimeout(() => finish(done, 'timeout'), limit)
    const script = page.endsWith('.js')
    if (!script) {
      const text = readFileSync(join(wpt, page), 'utf8')
      if (text.includes('single_test: true')) mine.single = /<title>([^<]*)<\/title>/.exec(text)[1]
    }
    const text = script
      ? `<!DOCTYPE html><meta charset=utf-8><script src="/resources/testharness.js"></script><script src="/resources/testharnessreport.js"></script><div id=log></div><script src="/${page}"></script>`
      : readFileSync(join(wpt, page))
    dom = new JSDOM(text, {
      url: `${origin}/${script ? page.replace(/\.js$/, '.html') : page}`,
      contentType: script ? 'text/html' : typeOf(page),
      runScripts: 'dangerously',
      pretendToBeVisual: true,
      virtualConsole: new VirtualConsole(),
      beforeParse(window) {
        // jsdom has no layout: an element is as big as its style says, and
        // has no size when nothing shows it.
        const shown = element => {
          for (; element; element = element.parentElement) {
            if (window.getComputedStyle(element).display === 'none') return false
          }
          return true
        }
        const height = element => shown(element) ? parseFloat(window.getComputedStyle(element).height) || 0 : 0
        Object.defineProperty(window.HTMLElement.prototype, 'offsetWidth', {
          configurable: true,
          get() { return shown(this) ? parseFloat(window.getComputedStyle(this).width) || 0 : 0 },
        })
        Object.defineProperty(window.HTMLElement.prototype, 'offsetHeight', {
          configurable: true,
          get() {
            if (!shown(this)) return 0
            return parseFloat(window.getComputedStyle(this).height) ||
              [...this.children].reduce((sum, child) => sum + height(child), 0)
          },
        })
        window.Element.prototype.getBoundingClientRect = function () {
          const size = shown(this) ? 1 : 0
          return { x: 0, y: 0, left: 0, top: 0, width: size, height: size, right: size, bottom: size }
        }
        Object.defineProperty(window.HTMLElement.prototype, 'innerText', {
          configurable: true,
          get() { return this.textContent },
          set(text) { this.textContent = text },
        })
        if (window !== window.top) return
        window.__done = (tests, status) => finish(tests, status)
        window.__result = test => done.push(test)
        window.__missed = (actual, expected) => {
          const test = mine.stack.at(-1)
          if (typeof actual === 'string' && !mine.missed.has(test)) mine.missed.set(test, { actual, expected: [expected].flat()[0] })
        }
        window.__enter = (name, promise) => { mine.stack.push(name); if (promise) mine.promise = name }
        window.__leave = () => { mine.stack.pop() }
      },
      resources: {
        interceptors: [requestInterceptor(request => {
          const { pathname, origin: from } = new URL(request.url)
          const body = from === origin ? serve(pathname) : null
          return body === null ? new Response('', { status: 404 })
            : new Response(body, { headers: { 'Content-Type': typeOf(pathname) } })
        })],
      },
    })
  })
}

// --- The answers that the page judges

const PASS = 0
const first = await runPage({ record: true })
const status = new Map(first.tests.map(test => [test.name, test]))
const passed = new Set(first.tests.filter(test => test.status === PASS).map(test => test.name))
// A page that waits for something is not run again.
const calls = first.status === 0 && first.time < 8000 ? first.calls : []
const most = Math.max(0, ...calls.filter(call => passed.has(call.test)).map(call => call.index + 1))
const judged = calls.map(() => new Set())
let runs = 1

async function tryWrong(kind, wanted) {
  for (let index = 0; index < most; index++) {
    const asked = calls.map((call, at) => at)
      .filter(at => calls[at].index === index && passed.has(calls[at].test) && wanted(calls[at], at))
    if (asked.length === 0) continue
    const again = await runPage({ wrong: { index, kind, tests: new Set(asked.map(at => calls[at].test)) } })
    runs++
    const now = new Map(again.tests.map(test => [test.name, test.status]))
    for (const at of asked) if (now.get(calls[at].test) !== PASS) judged[at].add(kind)
  }
}
await tryWrong('flip', () => true)
await tryWrong('reverse', call => Array.isArray(call.answer.value) && call.answer.value.length > 1)
await tryWrong('throw', (call, at) => !judged[at].has('flip') && !call.answer.error && !['print', 'parse', 'style'].includes(call.method))

// An answer that another page with the same tree does not give depends on
// something that the tree does not hold.
const same = (one, two) => JSON.stringify(one) === JSON.stringify(two)
function again(call) {
  const root = rebuild(call.tree)
  const impl = idl.implForWrapper(root)
  const scope = call.scope === 0 ? impl : [...elementsOf(impl)][call.scope - 1]
  try {
    if (call.again) return { value: call.again(scope) }
    const value = call.method.startsWith('query')
      ? original.query(scope, call.selector, call.method === 'querySelector')
      : original[call.method](scope, call.selector)
    const one = call.method === 'querySelector' && Array.isArray(value) ? value[0] ?? null : value
    return { value: plainAnswer(call.method === 'querySelectorAll' ? [...one] : one, impl) }
  } catch {
    return { error: true }
  }
}

// What a page asks before its tests is tried only when they ask nothing.
if (judged.every(kinds => kinds.size === 0)) {
  for (const [at, call] of calls.entries()) {
    if (call.test !== outside || runs > 20) continue
    const again = await runPage({ wrong: { index: call.index, kind: 'flip', tests: new Set([outside]) } })
    runs++
    const now = new Map(again.tests.map(test => [test.name, test.status]))
    if ([...passed].some(name => now.get(name) !== PASS)) judged[at].add('flip')
  }
}

const cases = []
const out = []

// Where jsdom fails a test, another answer can make the test pass: then this
// one is the answer that the page expects. It must be the only such answer, so
// a list of elements is never mended: a test may look only at its length.
const failed = new Set(first.tests.filter(test => test.status !== PASS).map(test => test.name))
const mended = []
if (calls.length > 0 && failed.size > 0) {
  const throwing = scope => ({ error: DOMException.create(scope._globalObject, ['Mended', 'SyntaxError']) })
  const flipped = (method, answer, scope) => {
    if (method === 'print') return
    if (!answer.error && (Array.isArray(answer.value) || answer.value === null)) return
    if (method === 'parse') return answer.error ? undefined : throwing(scope)
    return { value: wrongAnswer(answer, 'flip', method, scope) }
  }
  const sure = [
    (test, index, method, answer, scope) => method === 'print' || answer.error ? undefined : throwing(scope),
    (test, index, method, answer) => {
      const missed = first.missed.get(test)
      return method === 'print' && missed?.actual === answer.value ? { value: missed.expected } : undefined
    },
  ]
  const guesses = [
    ...Array.from({ length: Math.min(12, Math.max(...calls.map(call => call.index + 1))) }, (_, at) =>
      (test, index, method, answer, scope) => index === at ? flipped(method, answer, scope) : undefined),
  ]
  const guessed = new Map()
  for (const mend of [...sure, ...guesses]) {
    if (failed.size === 0) break
    const again = await runPage({ record: true, repair: (test, ...rest) => failed.has(test) ? mend(test, ...rest) : undefined })
    runs++
    for (const { name, status } of again.tests) {
      if (!failed.has(name) || status !== PASS) continue
      const repaired = again.calls.filter(call => call.test === name && call.repaired)
      if (guesses.includes(mend)) {
        guessed.set(name, [...guessed.get(name) ?? [], repaired])
        continue
      }
      failed.delete(name)
      mended.push(...repaired)
    }
  }
  for (const found of guessed.values()) if (found.length === 1) mended.push(...found[0])
}
for (const call of mended) {
  const { test, selector, tree, scope, answer, namespaces } = call
  const method = call.method === 'style' ? 'matches' : call.method
  if (method === 'print' || method === 'parse') {
    cases.push({ test, method, selector, ...answer, mended: true })
  } else {
    cases.push({ test, method, selector, tree, scope, ...(namespaces && Object.keys(namespaces).length > 0 ? { namespaces } : {}), ...answer, mended: true })
  }
}
calls.forEach((call, at) => {
  if (judged[at].size === 0) return
  const { test, selector, tree, scope, answer, xml, namespaces } = call
  const method = call.method === 'style' ? 'matches' : call.method
  if (method === 'print' || method === 'parse') return cases.push({ test, method, selector, ...answer })
  const kept = { test, method, selector, tree, scope }
  if (namespaces && Object.keys(namespaces).length > 0) kept.namespaces = namespaces
  if (call.method === 'style') kept.style = true
  if (!judged[at].has('flip') && !judged[at].has('reverse')) return call.method === 'style' ? undefined : cases.push({ ...kept, valid: true })
  const other = again(call)
  if (same(other, answer)) return cases.push({ ...kept, ...answer })
  out.push({ test, method, selector, xml, shadow: call.shadow || JSON.parse(tree).kind === 'shadow', answer, other })
})
const used = new Set([...cases, ...out].map(each => each.test))
const rest = first.tests.filter(test => !used.has(test.name))
  .map(({ name, status, message }) => ({ test: name, passed: status === PASS, message, asked: calls.some(call => call.test === name) }))

process.stdout.write(JSON.stringify({ page, status: first.status, runs, tests: first.tests.length, cases, out, rest }), () => process.exit(0))
