// Gets the test pages of Readability and the benchmark of article extraction,
// each at one commit, into cache/. Their texts belong to others: this
// repository does not have them.
//
//   node fetch.mjs [pages | benchmark | japanese | kakaku]
//
// Without a name it gets the first two. The others are the pages in Shift_JIS
// that japanese.mjs lists. A page that is not the one in the list is an error.
// When a server does not answer, or refuses for now, the program ends with the
// status 75, so that CI can tell this from an error.
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { existsSync, mkdirSync, readFileSync, rmSync } from 'node:fs'
import { join } from 'node:path'
import { sets } from './japanese.mjs'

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

// The Wayback Machine answers 429 to the fetch of Node, but not to curl. It also does
// so when too many ask from one address, and then curl tries again after a minute.
// A server may ask for a longer wait: curl does not start one that ends too late.
const curl = ['--silent', '--show-error', '--fail', '--location', '--compressed', '--max-time', '60', '--retry', '5', '--retry-delay', '60', '--retry-max-time', '600']

// The answers that curl tries again, and 000 when there was no answer.
const passing = ['000', '408', '429', '500', '502', '503', '504']

function download(address, file) {
  try {
    execFileSync('curl', [...curl, '--output', file, '--write-out', '%{http_code}', address], { stdio: ['ignore', 'pipe', 'inherit'] })
  } catch (error) {
    const code = String(error.stdout)
    // Curl ends with 28 when the time is over, which can be in the middle of a page.
    if (!passing.includes(code) && error.status !== 28) throw error
    console.error(`${address} is not available: curl ended with ${error.status}, and the HTTP status is ${code}`)
    process.exit(75)
  }
}

function getSet(set) {
  // No page and no result of an earlier run may take the place of a missing one.
  const cache = join(import.meta.dirname, 'cache')
  rmSync(join(cache, set), { recursive: true, force: true })
  rmSync(join(cache, `${set}.json`), { force: true })
  for (const [name, { address, sha256 }] of Object.entries(sets[set])) {
    const target = join(cache, set, name)
    mkdirSync(target, { recursive: true })
    const file = join(target, 'source.html')
    download(address, file)
    const found = createHash('sha256').update(readFileSync(file)).digest('hex')
    if (found !== sha256) throw new Error(`${address} is another page: its SHA-256 is ${found}`)
    console.log(`${name}: ${address}`)
  }
}

const wanted = process.argv[2] ? [process.argv[2]] : Object.keys(sources)
for (const name of wanted) {
  if (sets[name]) {
    getSet(name)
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
