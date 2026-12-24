// Random pages and random selectors for random.mjs.

// mulberry32, a small generator of random numbers that is the same everywhere.
let state = 0
export const startAt = seed => { state = seed >>> 0 }
function random() {
  state = (state + 0x6d2b79f5) | 0
  let t = Math.imul(state ^ (state >>> 15), 1 | state)
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296
}
const below = n => Math.floor(random() * n)
const pick = list => list[below(list.length)]
const chance = p => random() < p
const words = text => text.trim().split(/\s+/)
const times = (n, action) => Array.from({ length: n }, action)

// The page. Few names, so that a selector often finds something.
const blocks = words('div div div section ul ol article h1 h2 h3 p')
const inlines = words('span span a a b em i')
const texts = ['a', 'some text', ' ', '\n', 'é', 'אב', '', '', '']
const classes = words('a b c new Big é x:y')
const ids = words('one two three Four')
const languages = words('en en-GB fr fr-CA de-Latn-CH de zh')
const kinds = words('text checkbox radio submit hidden number email TEXT')

function attributes(name) {
  const all = []
  const add = (key, value) => all.push(value === undefined ? key : `${key}="${value}"`)
  if (chance(0.45)) add(chance(0.1) ? 'CLASS' : 'class', times(1 + below(3), () => pick(classes)).join(pick([' ', ' ', '  ', '\n'])))
  if (chance(0.2)) add('id', pick(ids))
  if (chance(0.12)) add('lang', pick([...languages, '']))
  if (chance(0.08)) add('dir', pick(words('ltr rtl auto RTL no')))
  if (chance(0.15)) add('title', pick(['', 'a', 'a b', 'a-b', 'A', 'b a c', 'some \\ text']))
  if (chance(0.1)) add('data-x', pick(['1', '10', 'one two', 'é']))
  if (name === 'a' && chance(0.8)) add('href', pick(['/', '#one', 'https://a.b/c', 'https://a.b/d.pdf', 'HTTPS://a.b/']))
  return all
}

const tag = (name, list) => `<${[name, ...list].join(' ')}>`

function control() {
  const list = attributes('input')
  const add = (p, ...more) => { if (chance(p)) list.push(...more) }
  add(0.2, 'disabled')
  add(0.2, 'required')
  add(0.2, 'readonly')
  switch (below(6)) {
    case 0:
    case 1: {
      add(0.9, `type="${pick(kinds)}"`)
      add(0.4, `name="${pick(words('m n'))}"`)
      add(0.4, 'checked')
      add(0.3, `value="${pick(['', 'a', '3'])}"`)
      add(0.3, `placeholder="${pick(['', 'a'])}"`)
      return tag('input', list)
    }
    case 2: return tag('textarea', list) + pick(['', 'text']) + '</textarea>'
    case 3: return tag('button', list) + 'go</button>'
    case 4: {
      add(0.2, 'multiple')
      const option = () => tag('option', [...(chance(0.25) ? ['selected'] : []), ...(chance(0.2) ? ['disabled'] : []), ...(chance(0.3) ? ['value=""'] : [])]) + 'one</option>'
      const group = () => tag('optgroup', chance(0.4) ? ['disabled'] : []) + times(below(3), option).join('') + '</optgroup>'
      return tag('select', list) + times(below(4), () => (chance(0.25) ? group() : option())).join('') + '</select>'
    }
    default: return tag('fieldset', list) + (chance(0.6) ? `<legend>${chance(0.5) ? control() : 'a'}</legend>` : '') + times(1 + below(2), control).join('') + '</fieldset>'
  }
}

function drawing(depth) {
  const name = pick(words('g g path linearGradient a'))
  const inside = depth < 1 ? '' : times(below(3), () => drawing(depth - 1)).join('')
  return `${tag(name, attributes(name === 'a' ? 'a' : 'g'))}${inside}</${name}>`
}

function content(depth) {
  return times(below(depth > 2 ? 5 : 4), () => node(depth)).join('')
}

function node(depth) {
  const p = random()
  if (depth < 1 || p < 0.2) return pick(texts)
  if (p < 0.24) return '<!-- a -->'
  if (p < 0.33) return control()
  if (p < 0.36) return `<svg ${attributes('svg').join(' ')}>${times(1 + below(3), () => drawing(2)).join('')}</svg>`
  if (p < 0.38) return `<template>${content(depth - 1)}</template>`
  if (p < 0.41) return `<table><tr>${times(1 + below(3), () => `${tag('td', attributes('td'))}${content(depth - 2)}</td>`).join('')}</table>`
  if (p < 0.46) {
    const list = pick(words('ul ol'))
    return `<${list}>${times(1 + below(5), () => `${tag('li', attributes('li'))}${content(depth - 2)}</li>`).join('')}</${list}>`
  }
  if (p < 0.5) return tag(pick(words('br hr img')), attributes('img'))
  const name = p < 0.8 ? pick(blocks) : pick(inlines)
  return `${tag(name, attributes(name))}${content(depth - 1)}</${name}>`
}

export function randomPage() {
  const start = chance(0.85) ? '<!DOCTYPE html>' : ''
  const root = chance(0.3) ? tag('html', [`lang="${pick(languages)}"`]) : ''
  return `${start}${root}<title>a</title><body>${times(3 + below(4), () => node(4)).join('')}`
}

// The selector. It is made from an element of the page and from those around
// it; then some of its parts are changed.
const escape = text => text.replace(/[^\w\u0080-\uffff-]/g, '\\$&')
const quote = text => pick(['"', '"', "'"]).replace(/./, mark => mark + text.replace(/\\/g, '\\\\') + mark)
const steps = ['odd', 'even', '2n+1', '3n', 'n+2', '-n+3', '1', '2', '3', '-n+1', '2n', '3n - 1', '+n', '0', '-2n+5']
const nths = words('nth-child nth-child nth-last-child nth-last-child nth-of-type nth-last-of-type')
const plain = words('first-child last-child only-child first-of-type last-of-type only-of-type')
const others = words('empty root any-link link checked disabled enabled required optional read-only read-write placeholder-shown hover')

function attributeTest(element) {
  const own = element && element.attributes.length > 0 && chance(0.85) ? pick([...element.attributes]) : undefined
  const name = own ? own.localName : pick(words('class id title href lang type data-x'))
  const value = own ? own.value : pick(['a', 'b', 'en', '1'])
  const spelled = chance(0.1) ? name.toUpperCase() : name
  if (chance(0.25)) return `[${spelled}]`
  const start = below(value.length + 1)
  const part = value.slice(start, start + 1 + below(4))
  const [operator, wanted] = pick([
    ['=', value], ['=', value], ['~=', pick(value.split(/\s+/))], ['|=', value.split('-')[0]],
    ['^=', value.slice(0, 1 + below(5))], ['$=', value.slice(-1 - below(4))], ['*=', part],
  ])
  const cased = chance(0.15) ? wanted.toUpperCase() : wanted
  const flag = chance(0.15) ? pick([' i', ' s', 'i', ' I']) : ''
  // A line end in a string has to be escaped, so that one is left out.
  return /\n/.test(cased) ? `[${spelled}]` : `[${spelled}${operator}${quote(cased)}${flag}]`
}

// A selector in :has() may have no :has() of its own, so that is rare here.
let inHas = false

function pseudo(element, depth) {
  const p = random()
  const inner = () => (chance(0.6) ? compound(element, depth - 1) : list(element, depth - 1))
  if (p < 0.25) {
    const name = pick(nths)
    const of = name.endsWith('child') && depth > 0 && chance(0.35) ? ` of ${list(element, depth - 1)}` : ''
    return `:${name}(${pick(steps)}${of})`
  }
  if (p < 0.4 || depth < 1) return `:${pick(plain)}`
  if (p < 0.55) return `:not(${chance(0.7) ? compound(undefined, depth - 1) : list(undefined, depth - 1)})`
  if (p < 0.68) return `:${pick(words('is is where'))}(${inner()})`
  if (p < 0.82 && (!inHas || chance(0.05))) {
    const outer = inHas
    inHas = true
    const child = element && element.children.length > 0 ? pick([...element.children]) : undefined
    const next = element?.nextElementSibling ?? undefined
    const relative = () => {
      const by = pick(['', '', '> ', '+ ', '~ '])
      const start = by === '+ ' || by === '~ ' ? next : child
      return by + (chance(0.3) ? complex(start, depth - 1) : compound(start, depth - 1))
    }
    const text = `:has(${times(chance(0.2) ? 2 : 1, relative).join(', ')})`
    inHas = outer
    return text
  }
  if (p < 0.88) return `:lang(${times(chance(0.2) ? 2 : 1, () => pick(['en', 'fr', 'de-CH', 'de', '"*-CH"', 'EN', 'fr-CA'])).join(', ')})`
  if (p < 0.9) return `:dir(${pick(words('ltr rtl'))})`
  return `:${pick(others)}`
}

function compound(element, depth) {
  const parts = []
  const p = random()
  if (p < 0.5) parts.push(element ? pick([element.localName, element.localName, element.localName, element.localName.toUpperCase()]) : pick([...blocks, ...inlines, 'li', 'input']))
  else if (p < 0.6) parts.push('*')
  if (chance(0.35)) parts.push('.' + escape(element?.classList.length ? pick([...element.classList]) : pick(classes)))
  if (chance(0.08)) parts.push('#' + escape(element?.id || pick(ids)))
  if (chance(0.2)) parts.push(attributeTest(element))
  if (chance(0.3) || parts.length === 0) parts.push(pseudo(element, depth))
  if (chance(0.03)) parts.push(chance(0.5) ? ':scope' : ':root')
  return parts.join('')
}

const gap = by => (by === ' ' ? (chance(0.02) ? '/* a */ ' : pick([' ', ' ', '  '])) : pick([` ${by} `, by, `${by} `]))

function complex(element, depth) {
  let text = compound(element, depth)
  let current = element
  for (let left = pick([0, 0, 1, 1, 2, 3]); left > 0; left--) {
    const by = pick([' ', ' ', '>', '>', '+', '~'])
    if (by === '+' || by === '~') current = current?.previousElementSibling
    else {
      current = current?.parentElement
      while (by === ' ' && current?.parentElement && chance(0.4)) current = current.parentElement
    }
    text = compound(current ?? undefined, depth) + gap(by) + text
  }
  return text
}

function list(element, depth) {
  return times(pick([1, 1, 1, 2, 3]), index => complex(chance(0.8) ? element : undefined, depth)).join(pick([', ', ',', ' , ']))
}

export function randomSelector(all) {
  const body = all.slice(all.findIndex(each => each.localName === 'body') + 1)
  const element = pick(body.length ? body : all)
  let scope = 0
  if (chance(0.3)) {
    let around = element?.parentElement
    while (around?.parentElement && chance(0.5)) around = around.parentElement
    if (around) scope = all.indexOf(around) + 1
  }
  return { selector: list(element, 2), scope }
}
