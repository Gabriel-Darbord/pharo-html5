// Gets the pages of web-platform-tests in the encodings of Japan, Korea and
// Taiwan, at one commit, into cache/. Each page comes with the charset that its
// server gives, and with the test that says what is expected of it. This
// repository does not have them, because they are large.
//
//   node fetch.mjs
import { existsSync, mkdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { setTimeout as wait } from 'node:timers/promises'

const commit = '9af3c02fff5c848c059e5377c911b5480f4da2b1'
const address = `https://raw.githubusercontent.com/web-platform-tests/wpt/${commit}/encoding`

// For each folder, the names of its pages. There are more, for other tests: those
// with a script, and those that only write with the encoding.
const pages = {
  'legacy-mb-japanese/euc-jp': names('eucjp', ['cseucpkdfmtjapanese', 'x-euc-jp']),
  'legacy-mb-japanese/iso-2022-jp': names('iso2022jp', ['csiso2022jp']),
  'legacy-mb-japanese/shift_jis': names('sjis', ['csshiftjis', 'ms932', 'ms_kanji', 'shift-jis', 'sjis', 'windows-31j', 'x-sjis']),
  'legacy-mb-korean/euc-kr': names('euckr', ['cseuckr', 'csksc56011987', 'iso-ir-149', 'korean', 'ks_c_5601-1987', 'ks_c_5601-1989', 'ksc5601', 'ksc_5601', 'windows-949']),
  'legacy-mb-tchinese/big5': [...names('big5', ['big5-hkscs', 'cn-big5', 'csbig5', 'x-x-big5']), 'big5_chars_extra']
}

function names(encoding, labels) {
  return [`${encoding}_chars`, ...labels.map(label => `${encoding}_chars-${label}`), `${encoding}_errors`]
}

const cache = join(import.meta.dirname, 'cache')

// These are more than 70 requests, and now and then the server refuses one or does
// not answer. Such a request is made again, after 2, 4, 8 and 16 seconds. A page
// that is not there fails at once.
async function get(path, pause = 2000) {
  let problem
  try {
    const response = await fetch(`${address}/${path}`, { signal: AbortSignal.timeout(30000) })
    if (response.ok) return Buffer.from(await response.arrayBuffer())
    problem = new Error(`${path}: status ${response.status}`)
    if (response.status < 500 && response.status !== 429) pause = Infinity
  } catch (error) {
    problem = new Error(`${path}: ${error.message}`, { cause: error })
  }
  if (pause > 16000) throw problem
  console.log(`${problem.message}. Again in ${pause / 1000} s`)
  await wait(pause)
  return get(path, pause * 2)
}

async function getPage(folder, name) {
  const target = join(cache, name)
  if (existsSync(target + '.html')) return
  const type = (await get(`${folder}/${name}.html.headers`)).toString()
  const charset = /charset=([^\s;]+)/i.exec(type)
  if (!charset) throw new Error(`${name}: its server gives no charset`)
  writeFileSync(target + '.charset', charset[1])
  if (name.endsWith('_errors')) {
    writeFileSync(target + '.expected', await get(`${folder}/${name.replace('_errors', '-decode-errors')}.html`))
  }
  writeFileSync(target + '.html', await get(`${folder}/${name}.html`))
}

mkdirSync(cache, { recursive: true })
const waiting = Object.entries(pages).flatMap(([folder, all]) => all.map(name => [folder, name]))
const count = waiting.length
await Promise.all(Array.from({ length: 8 }, async () => {
  while (waiting.length > 0) await getPage(...waiting.shift())
}))
console.log(`${count} pages of web-platform-tests at ${commit}`)
