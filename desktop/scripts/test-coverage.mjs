
import fs from 'node:fs'
import path from 'node:path'
import { spawnSync } from 'node:child_process'

const root = process.cwd()
const coverageDir = path.join(root, 'coverage')
const v8Dir = path.join(coverageDir, '.v8')
const lcovPath = path.join(coverageDir, 'lcov.info')

fs.rmSync(coverageDir, { recursive: true, force: true })
fs.mkdirSync(v8Dir, { recursive: true })

const tests = [
  'scripts/tests/sync-protocol.test.mjs',
  'scripts/tests/portfolio-assessment.test.mjs',
]
const run = spawnSync(process.execPath, ['--test', ...tests], {
  cwd: root,
  env: { ...process.env, NODE_V8_COVERAGE: v8Dir },
  encoding: 'utf8',
})
process.stdout.write(run.stdout)
process.stderr.write(run.stderr)
if (run.status !== 0) process.exit(run.status ?? 1)

const lineHits = new Map()

for (const file of fs.readdirSync(v8Dir)) {
  if (!file.endsWith('.json') || file === 'index.json') continue
  let data
  try {
    data = JSON.parse(fs.readFileSync(path.join(v8Dir, file), 'utf8'))
  } catch {
    continue
  }
  for (const entry of data.result ?? []) {
    if (typeof entry.url !== 'string' || !entry.url.includes('/src/lib/')) continue
    const absolute = decodeURIComponent(entry.url.replace(/^file:\/\//, '')).replace(/^\/([A-Za-z]:)/, '$1')
    const source = fs.readFileSync(absolute, 'utf8')
    const normalized = absolute.replace(/\\/g, '/')
    const suffix = normalized.split('/src/lib/')[1]
    if (!suffix) continue
    const relativePath = `desktop/src/lib/${suffix}`
    if (!lineHits.has(relativePath)) lineHits.set(relativePath, new Map())
    const hits = lineHits.get(relativePath)

    const lineStarts = [0]
    for (let i = 0; i < source.length; i += 1) {
      if (source[i] === '\n') lineStarts.push(i + 1)
    }
    const linesInRange = (range) => {
      const lines = []
      for (let line = 0; line < lineStarts.length; line += 1) {
        const start = lineStarts[line]
        const end = line + 1 < lineStarts.length ? lineStarts[line + 1] - 1 : source.length
        if (range.startOffset <= end && range.endOffset >= start) lines.push(line + 1)
      }
      return lines
    }

    for (const fn of entry.functions ?? []) {

      if (!fn.functionName || fn.isBlockCoverage === false) continue
      for (const range of fn.ranges ?? []) {
        const lines = linesInRange(range)
        if (range.count > 0) {
          for (const line of lines) hits.set(line, Math.max(hits.get(line) ?? 0, range.count))
        } else {
          for (const line of lines) if (!hits.has(line)) hits.set(line, 0)
        }
      }
    }
  }
}

let lcov = ''
for (const [relativePath, hits] of lineHits) {
  let found = 0
  let hit = 0
  lcov += `SF:${relativePath}\n`
  for (const [line, count] of [...hits.entries()].sort((a, b) => a[0] - b[0])) {
    lcov += `DA:${line},${count}\n`
    found += 1
    if (count > 0) hit += 1
  }
  lcov += `LF:${found}\nLH:${hit}\nend_of_record\n`
}
fs.writeFileSync(lcovPath, lcov)
console.log(`[coverage] Wrote ${lcovPath} (${lineHits.size} source files)`)
