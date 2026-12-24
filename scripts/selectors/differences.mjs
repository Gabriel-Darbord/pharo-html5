// Where jsdom 31.3.0 and css-select 7.0.0 do not find the same elements, the
// standard decides. Each rule here has a sentence of the standard, and does
// what the sentence says in the place of css-select.
//
// A difference counts as explained when css-select finds the same as jsdom
// after such rules did their part. So a rule is never only a guess: with it,
// two programs must agree on the elements and on their order.
import { parse } from 'css-what'
import { selectAll, is } from 'css-select'

const html = 'http://www.w3.org/1999/xhtml'
const selectors4 = 'https://drafts.csswg.org/selectors-4/'
const forms = 'https://html.spec.whatwg.org/multipage/'

const childrenOf = element => element.children.filter(each => each.attribs)
const parentOf = element => (element.parent?.attribs ? element.parent : null)
const siblingsOf = element => (element.parent?.children ?? [element]).filter(each => each.attribs)
const isHtml = element => element.namespace === html
const named = (element, ...names) => isHtml(element) && names.includes(element.name)
const has = (element, name) => element.attribs[name] !== undefined
const lower = text => text.replace(/[A-Z]/g, letter => letter.toLowerCase())
const ancestors = element => (parentOf(element) ? [parentOf(element), ...ancestors(parentOf(element))] : [])

// The states of a page that nobody has touched.
const typeOf = element => {
  const type = lower(element.attribs.type ?? '')
  return ['checkbox', 'radio', 'submit', 'hidden', 'number', 'email'].includes(type) ? type : 'text'
}
function isDisabled(element) {
  if (named(element, 'optgroup', 'option')) {
    if (has(element, 'disabled')) return true
    const around = ancestors(element)
    if (named(element, 'option') && around.some((each, index) => named(each, 'optgroup') && has(each, 'disabled') &&
      !around.slice(0, index).some(inner => named(inner, 'select', 'option', 'datalist', 'hr', 'optgroup')))) return true
    const select = around.find(each => named(each, 'select'))
    return select !== undefined && isDisabled(select)
  }
  if (!named(element, 'button', 'input', 'select', 'textarea', 'fieldset')) return false
  if (has(element, 'disabled')) return true
  const path = [element, ...ancestors(element)]
  return path.some((each, index) => index > 0 && named(each, 'fieldset') && has(each, 'disabled') &&
    childrenOf(each).find(child => named(child, 'legend')) !== path[index - 1])
}
const takesText = element => named(element, 'textarea') || (named(element, 'input') && ['text', 'number', 'email'].includes(typeOf(element)))
const canBeRequired = element => named(element, 'select', 'textarea') || (named(element, 'input') && !['hidden', 'submit'].includes(typeOf(element)))
const isWritable = element => takesText(element) && !has(element, 'readonly') && !isDisabled(element)
const textIn = element => element.children.map(each => each.data ?? '').join('')
const valueOf = element => {
  if (named(element, 'textarea')) return textIn(element)
  const value = element.attribs.value ?? ''
  return typeOf(element) === 'number' && !/^-?\d+(\.\d+)?$/.test(value) ? '' : value
}

const inside = each => [each, ...childrenOf(each).flatMap(inside)]
// Of the options of a select element that is not multiple, only one is
// selected; of the radio buttons with one name, only the last checked one is.
function isChecked(element) {
  if (named(element, 'option')) {
    const select = ancestors(element).find(each => named(each, 'select'))
    if (!select || has(select, 'multiple')) return has(element, 'selected')
    const options = inside(select).filter(each => named(each, 'option'))
    const selected = options.filter(each => has(each, 'selected'))
    return element === (selected.at(-1) ?? options.find(each => !isDisabled(each) || (!has(each, 'disabled') && !ancestors(each).some(outer => named(outer, 'optgroup') && has(outer, 'disabled')))))
  }
  if (!named(element, 'input') || !has(element, 'checked')) return false
  if (typeOf(element) === 'checkbox') return true
  if (typeOf(element) !== 'radio') return false
  if (!element.attribs.name) return true
  const top = [element, ...ancestors(element)].at(-1)
  return inside(top).filter(each => named(each, 'input') && typeOf(each) === 'radio' && has(each, 'checked') && each.attribs.name === element.attribs.name).at(-1) === element
}

const states = {
  checked: isChecked,
  disabled: isDisabled,
  enabled: element => named(element, 'button', 'input', 'select', 'textarea', 'optgroup', 'option', 'fieldset') && !isDisabled(element),
  required: element => canBeRequired(element) && has(element, 'required'),
  optional: element => canBeRequired(element) && !has(element, 'required'),
  'read-write': isWritable,
  'read-only': element => isHtml(element) && !isWritable(element),
  'placeholder-shown': element => takesText(element) && has(element, 'placeholder') && valueOf(element) === '',
}

const insensitive = new Set('dir disabled lang readonly type checked'.split(' '))
function attributeMatches(element, { name, action, value, ignoreCase }, quirks) {
  const folded = isHtml(element) ? lower(name) : name
  let actual = element.attribs[folded]
  if (actual === undefined) return false
  let wanted = value
  if (ignoreCase === true || (ignoreCase === 'quirks' && quirks) || (ignoreCase === null && isHtml(element) && insensitive.has(folded))) {
    actual = lower(actual)
    wanted = lower(wanted)
  }
  switch (action) {
    case 'exists': return true
    case 'equals': return actual === wanted
    case 'element': return wanted !== '' && actual.split(/[ \t\n\r\f]+/).includes(wanted)
    case 'hyphen': return actual === wanted || actual.startsWith(wanted + '-')
    case 'start': return wanted !== '' && actual.startsWith(wanted)
    case 'end': return wanted !== '' && actual.endsWith(wanted)
    case 'any': return wanted !== '' && actual.includes(wanted)
  }
  throw new Error(action)
}

function strong(text) {
  for (const letter of text) {
    if (/\p{Script=Hebrew}/u.test(letter)) return 'rtl'
    if (/\p{L}/u.test(letter)) return 'ltr'
  }
}
function textFor(element) {
  return element.children.map(each => {
    if (!each.attribs) return each.type === 'text' ? each.data : ''
    return named(each, 'textarea', 'script', 'style', 'input') || ['ltr', 'rtl', 'auto'].includes(lower(each.attribs.dir ?? '')) ? '' : textFor(each)
  }).join('')
}
function directionOf(element) {
  const dir = isHtml(element) ? lower(element.attribs.dir ?? '') : ''
  if (dir === 'ltr' || dir === 'rtl') return dir
  if (dir === 'auto') {
    if (takesText(element) && typeOf(element) !== 'number') return strong(valueOf(element)) ?? 'ltr'
    if (named(element, 'input') && typeOf(element) === 'submit') return strong(valueOf(element)) ?? 'ltr'
    return strong(named(element, 'textarea') ? textIn(element) : textFor(element)) ?? 'ltr'
  }
  const parent = parentOf(element)
  return parent ? directionOf(parent) : 'ltr'
}

// Each rule: the pseudo-class or the kind of part that it takes over.
export const rules = {
  comments: {
    where: 'a comment next to white space',
    standard: 'CSS Syntax 3, 4.3.2: "If the next two input code point are U+002F SOLIDUS (/) followed by a U+002A ASTERISK (*), consume them and all following code points up to and including the first U+002A ASTERISK (*) followed by a U+002F SOLIDUS (/)"',
    link: 'https://drafts.csswg.org/css-syntax-3/#consume-comment',
    right: 'jsdom',
  },
  names: {
    where: 'the names of elements that are not HTML, such as linearGradient',
    standard: 'HTML, 4.16.2: "The same selector when compared to other elements must be compared according to its original case."',
    link: forms + 'semantics-other.html#case-sensitivity-of-selectors',
    right: 'jsdom',
  },
  attributes: {
    where: 'the names of attributes of such elements, and [name~=""]',
    standard: 'HTML, 4.16.2: "The same selector when compared to other attributes must be compared according to its original case." Selectors 4, 6.1: "If "val" contains whitespace, it will never represent anything (since the words are separated by spaces). Also if "val" is the empty string, it will never represent anything."',
    link: forms + 'semantics-other.html#case-sensitivity-of-selectors',
    right: 'jsdom',
  },
  nth: {
    where: 'the places among siblings: of the root element, and with escapes after "of"',
    standard: 'Selectors 4, 13.3: "As there was no reason to exclude them from matching elements without parents, or with non-element parents, they have been rephrased to refer to an element\'s relative index amongst its siblings."',
    link: selectors4 + '#child-index',
    right: 'jsdom',
  },
  empty: {
    where: ':empty on an element with white space only',
    standard: 'Selectors 4, 13.2, says "an element that has no children except, optionally, document white space characters". No browser does so: the web platform tests keep the rule of Selectors 3, 6.6.5.4, "an element that has no children at all" (dom/nodes/ParentNode-querySelector-All.html, "#pseudo-empty p:empty"). These tests decide here.',
    link: selectors4 + '#the-empty-pseudo',
    right: 'jsdom',
  },
  has: {
    where: ':has() with the combinators + and ~',
    standard: 'Selectors 4, 4.5: "it represents an element if any of the relative selectors would match at least one element when anchored against this element."',
    link: selectors4 + '#relational',
    right: 'jsdom',
  },
  nested: {
    where: ':has() inside of :has(), which css-select allows',
    standard: 'Selectors 4, 4.5: "The :has() pseudo-class cannot be nested; :has() is not valid within :has()."',
    link: selectors4 + '#relational',
    right: 'jsdom',
  },
  states: {
    where: 'the states of a form: :disabled, :enabled, :checked, :required, :optional, :read-only, :read-write, and :placeholder-shown, which css-select does not know',
    standard: 'HTML, 4.16.3: "The :read-only pseudo-class must match all other HTML elements.", "option elements whose selectedness is true", "The :disabled pseudo-class must match any element that is actually disabled.", "input elements to which the required attribute applies that are not required"',
    link: forms + 'semantics-other.html#pseudo-classes',
    right: 'jsdom',
  },
  svg: {
    where: ':read-only on elements that are not HTML, where jsdom is wrong',
    standard: 'HTML, 4.16.3: "The :read-only pseudo-class must match all other HTML elements."',
    link: forms + 'semantics-other.html#selector-read-only',
    right: 'css-select, with the rule for states',
    jsdom: selector => selector.replaceAll(':read-only', ':is(:read-only:not(svg, svg *))'),
  },
  options: {
    where: ':disabled and :enabled on the options of a disabled select element, where jsdom is wrong',
    standard: 'HTML, 4.15: "an option element that is disabled or whose nearest ancestor select is disabled"',
    link: forms + 'semantics-other.html#concept-element-disabled',
    right: 'css-select, with the rule for states',
    jsdom: selector => selector
      .replaceAll(':enabled', ':is(:enabled:not(select:disabled *))')
      .replace(/(?<!select):disabled/g, ':is(:disabled, select:disabled :is(option, optgroup))'),
  },
  dir: {
    where: ':dir(), which css-select does not know',
    standard: 'HTML, 4.16.3: "The :dir(rtl) pseudo-class must match all elements whose directionality is \'rtl\'."',
    link: forms + 'semantics-other.html#selector-ltr',
    right: 'jsdom',
  },
}

const nth = text => {
  const plain = lower(text).replace(/\s+/g, '')
  if (plain === 'odd') return [2, 1]
  if (plain === 'even') return [2, 0]
  if (!plain.includes('n')) return [0, Number(plain)]
  const [step, offset] = plain.split('n')
  return [step === '' || step === '+' ? 1 : step === '-' ? -1 : Number(step), Number(offset || 0)]
}
const isPlace = ([step, offset], place) => (step === 0 ? place === offset : (place - offset) / step >= 0 && Number.isInteger((place - offset) / step))

// css-select reads the escapes after "of" twice. This letter stands for \: there.
const colon = '\u02d0'

// Runs css-select, with the named rules in its place.
export function runWith(names, { selector, scope, quirks }, tree, elements) {
  const using = new Set(names)
  const root = scope ? elements[scope - 1] : tree
  const parts = []
  const anchors = []
  const own = (name, action) => {
    parts.push(action)
    return { type: 'pseudo', name, data: String(parts.length - 1) }
  }
  const run = (element, data) => parts[Number(data)](element)
  const options = {
    relativeSelector: false,
    cacheResults: false,
    quirksMode: quirks,
    pseudos: { part: run },
    ...(scope ? { context: root } : {}),
  }
  const part = action => own('part', action)
  const matcher = list => {
    const changed = change(list)
    return element => changed.some(each => is(element, structuredClone([each]), options))
  }
  const change = list => list.map(complex => complex.map(given => {
    const token = given.type === 'attribute' ? { ...given, value: given.value.replaceAll(colon, ':') } : given
    if (token.type === 'tag' && using.has('names')) return part(element => element.name === (isHtml(element) ? lower(token.name) : token.name))
    if (token.type === 'attribute' && using.has('attributes')) return part(element => attributeMatches(element, token, quirks))
    if (token.type !== 'pseudo') return token
    if (/^nth-/.test(token.name) && using.has('nth')) {
      const [, formula, of] = /^\s*(.*?)(?:\s+of\s+(.*))?\s*$/is.exec(token.data)
      const wanted = nth(formula)
      const matches = of ? matcher(parse(of)) : () => true
      return part(element => {
        if (!matches(element)) return false
        const counted = siblingsOf(element).filter(each => (token.name.endsWith('type') ? each.name === element.name && each.namespace === element.namespace : matches(each)))
        if (token.name.includes('last')) counted.reverse()
        return isPlace(wanted, counted.indexOf(element) + 1)
      })
    }
    if (token.name === 'has' && using.has('has')) {
      const relatives = token.data.map(each => {
        const by = ['child', 'adjacent', 'sibling'].includes(each[0].type) ? each[0].type : 'descendant'
        const rest = each[0].type === by ? each.slice(1) : each
        const anchor = part(element => element === anchors.at(-1))
        const [changed] = change([[anchor, { type: by }, ...rest]])
        return element => is(element, structuredClone([changed]), options)
      })
      return part(element => {
        const siblings = siblingsOf(element)
        const later = siblings.slice(siblings.indexOf(element) + 1)
        anchors.push(element)
        const found = [...childrenOf(element), ...later].flatMap(inside).some(each => relatives.some(matches => matches(each)))
        anchors.pop()
        return found
      })
    }
    if (states[token.name] && using.has('states')) return part(states[token.name])
    if (token.name === 'empty' && using.has('empty')) return part(element => element.children.every(each => !each.attribs && !(each.type === 'text' && each.data !== '')))
    if (token.name === 'dir' && using.has('dir')) return part(element => directionOf(element) === lower(token.data.trim()))
    return Array.isArray(token.data) ? { ...token, data: change(token.data) } : token
  }))
  const text = (using.has('comments') ? selector.replace(/\s*\/\* a \*\/\s*/g, ' ') : selector)
    .replaceAll(using.has('nth') ? '\\:' : '\0', colon)
  return selectAll(change(parse(text)), root.children, options).map(each => elements.indexOf(each) + 1)
}

const hasInHas = (list, inside) => list.flat().some(({ name, data }) =>
  (name === 'has' && inside) || (Array.isArray(data) && hasInHas(data, inside || name === 'has')))

// Answer { names, value } or undefined. The names are those of the rules that
// are needed: without one of them, the two still differ.
export function decide(pair, tree, elements, inJsdom) {
  if (hasInHas(parse(pair.selector), false)) return typeof inJsdom(pair.selector) === 'string' ? { names: ['nested'], value: inJsdom(pair.selector) } : undefined
  const attempt = names => {
    try {
      const value = inJsdom(names.reduce((text, name) => rules[name].jsdom?.(text) ?? text, pair.selector))
      return typeof value !== 'string' && String(runWith(names, pair, tree, elements)) === String(value) ? value : undefined
    } catch {
      return undefined
    }
  }
  let names = Object.keys(rules).filter(each => each !== 'nested')
  const value = attempt(names)
  if (value === undefined) return undefined
  for (const name of [...names]) {
    const fewer = names.filter(each => each !== name)
    if (String(attempt(fewer)) === String(value)) names = fewer
  }
  return { names, value }
}
