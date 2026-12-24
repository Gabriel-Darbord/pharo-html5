// Downloads the pages of pages.txt, each once, with the charset that its server
// gives. The pages belong to their sites and are not in this repository.
//
//   node fetch.mjs <folder>
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'

const folder = process.argv[2]
const addresses = readFileSync(new URL('pages.txt', import.meta.url), 'utf8')
  .split('\n').map(line => line.trim()).filter(line => line && !line.startsWith('#'))
mkdirSync(folder, { recursive: true })

async function get(address) {
  const response = await fetch(address, {
    signal: AbortSignal.timeout(30000),
    headers: { 'user-agent': 'Mozilla/5.0 (compatible; html-parser-test)', accept: 'text/html' },
  })
  const type = response.headers.get('content-type') ?? ''
  if (!response.ok) throw new Error(`status ${response.status}`)
  if (!/html/i.test(type)) throw new Error(`type ${type}`)
  const name = join(folder, address.replace(/^https?:\/\//, '').replace(/[^a-z0-9.-]+/gi, '_').slice(0, 60))
  const bytes = Buffer.from(await response.arrayBuffer())
  if (bytes.length === 0) throw new Error('no bytes')
  writeFileSync(name + '.html', bytes)
  const charset = /charset\s*=\s*["']?([^\s;"']+)/i.exec(type)
  if (charset) writeFileSync(name + '.charset', charset[1])
}

let count = 0
const waiting = [...addresses]
await Promise.all(Array.from({ length: 8 }, async () => {
  while (waiting.length > 0) {
    const address = waiting.shift()
    try {
      await get(address)
      count++
    } catch (error) {
      console.log(`${address}: ${error.cause?.code ?? error.message}`)
    }
  }
}))
console.log(`${count} of ${addresses.length} pages`)
