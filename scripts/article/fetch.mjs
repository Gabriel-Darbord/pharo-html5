// Gets the test pages of Readability and the benchmark of article extraction,
// each at one commit, into cache/. Their texts belong to others: this
// repository does not have them.
//
//   node fetch.mjs [pages | benchmark]
import { execFileSync } from 'node:child_process'
import { existsSync, mkdirSync } from 'node:fs'
import { join } from 'node:path'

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

const wanted = process.argv[2] ? [process.argv[2]] : Object.keys(sources)
for (const name of wanted) {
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
