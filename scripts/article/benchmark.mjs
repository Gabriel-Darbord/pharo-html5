// Compares this library with Readability on article-extraction-benchmark, with
// the evaluate.py of the benchmark itself.
//
//   node benchmark.mjs [python]
//
// First run HTML5ArticlePages>>writeBenchmark in Pharo. The program then runs
// @mozilla/readability on the same pages, and fails when the F1 of this library
// is lower. The pages are a check only: no rule was changed after looking at them.
import { execFileSync } from 'node:child_process'
import { copyFileSync, mkdirSync, readFileSync, rmSync } from 'node:fs'
import { join } from 'node:path'

const cache = join(import.meta.dirname, 'cache')
const python = process.argv[2] ?? 'python3'
// evaluate.py reads each result in output/. The benchmark brings those of
// other programs, so the evaluation has a folder of its own.
const folder = join(cache, 'evaluation')
rmSync(folder, { recursive: true, force: true })
mkdirSync(join(folder, 'output'), { recursive: true })
for (const name of ['evaluate.py', 'ground-truth.json']) copyFileSync(join(cache, 'benchmark', name), join(folder, name))
copyFileSync(join(cache, 'pharo-benchmark.json'), join(folder, 'output', 'pharo-html5.json'))
execFileSync(process.execPath, [join(import.meta.dirname, 'readability.mjs'), 'benchmark', join(folder, 'output', 'readability.json')], { stdio: 'inherit' })

console.log(execFileSync(python, ['-I', '-X', 'utf8', 'evaluate.py', '--output', 'result.json'], { cwd: folder, encoding: 'utf8' }))

const result = JSON.parse(readFileSync(join(folder, 'result.json'), 'utf8'))
const ours = result['pharo-html5'].f1
const theirs = result.readability.f1
const { version } = JSON.parse(readFileSync(join(import.meta.dirname, 'node_modules', '@mozilla', 'readability', 'package.json'), 'utf8'))
console.log(`F1 of this library: ${ours.toFixed(4)}. F1 of @mozilla/readability ${version}: ${theirs.toFixed(4)}.`)
if (ours < theirs) process.exit(1)
