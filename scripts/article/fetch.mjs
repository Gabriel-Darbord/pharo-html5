// Gets the test pages of Readability and the benchmark of article extraction,
// each at one commit, into cache/. Their texts belong to others: this
// repository does not have them.
//
//   node fetch.mjs [pages | benchmark | japanese]
//
// Without a name it gets the first two. The third are two pages in Shift_JIS, in
// the copies that the Wayback Machine made of them on one day.
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { existsSync, mkdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { setTimeout as wait } from 'node:timers/promises'

const sources = {
  pages: {
    folder: 'readability',
    address: 'https://github.com/mozilla/readability',
    commit: 'ab4027a8b37669745016869a37a504727992b2ba'
  },
  benchmark: {
    folder: 'benchmark',
    address: 'https://github.com/scrapinghub/article-extraction-benchmark',
    commit: '4a3bc979f76c0df73cb95fe272e2fc1b96f9f010'
  }
}

// The letters id_ in an address ask for the page as its server sent it.
const japanese = {
  aozora: {
    address: 'https://web.archive.org/web/20261207132657id_/https://www.aozora.gr.jp/cards/000148/files/789_14547.html',
    sha256: '6d6f183529b1c4d87941e5d8c44a8d012beeedaba1cbe0fb5e586fcf38bd46df'
  },
  kakaku: {
    address: 'https://web.archive.org/web/20261225040047id_/https://kakaku.com/',
    sha256: 'ce08b0b10d0c24f698cca83c0eb842f9b6f1f7856aad08de1d22aad6c2116f1e'
  }
}

async function getJapanese() {
  for (const [name, { address, sha256 }] of Object.entries(japanese)) {
    let response
    for (let left = 3; left > 0; left--) {
      response = await fetch(address, { signal: AbortSignal.timeout(60000) })
      // The archive answers 429 to somebody who asks too often.
      if (response.status !== 429 || left === 1) break
      await wait(30000)
    }
    if (!response.ok) throw new Error(`${address}: status ${response.status}`)
    const bytes = Buffer.from(await response.arrayBuffer())
    const found = createHash('sha256').update(bytes).digest('hex')
    if (found !== sha256) throw new Error(`${address} is another page: its SHA-256 is ${found}`)
    const target = join(import.meta.dirname, 'cache', 'japanese', name)
    mkdirSync(target, { recursive: true })
    writeFileSync(join(target, 'source.html'), bytes)
    console.log(`${name}: ${address}`)
  }
}

const wanted = process.argv[2] ? [process.argv[2]] : Object.keys(sources)
for (const name of wanted) {
  if (name === 'japanese') {
    await getJapanese()
    continue
  }
  const { folder, address, commit } = sources[name]
  const target = join(import.meta.dirname, 'cache', folder)
  if (!existsSync(target)) {
    mkdirSync(target, { recursive: true })
    execFileSync('git', ['init', '--quiet'], { cwd: target })
  }
  // The files must be the same on every system, byte for byte.
  const git = (...args) => execFileSync('git', ['-c', 'core.autocrlf=false', '-c', 'core.longpaths=true', ...args], { cwd: target, stdio: 'inherit' })
  git('fetch', '--quiet', '--depth', '1', address, commit)
  git('checkout', '--quiet', '--force', 'FETCH_HEAD')
  console.log(`${name}: ${address} at ${commit}`)
}
