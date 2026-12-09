import fs from 'node:fs'

const src = fs.readFileSync('src/app/(frontend)/FinGrowApp.tsx', 'utf8')
const startIdx = src.indexOf('const iconPaths')
const endIdx = src.indexOf('function Icon')
const pathsBlock = src.slice(startIdx, endIdx)

const knownIcons = new Set()
const keyMatches = pathsBlock.match(/^\s*['"]?([a-zA-Z0-9_-]+)['"]?\s*:/gm) || []
for (const k of keyMatches) {
  const name = k.replace(/[:'"\s]/g, '')
  knownIcons.add(name)
}
console.log('Known icons count:', knownIcons.size)

const usedIcons = new Set()
const usages = src.match(/<Icon\s+name=['"]([^'"]+)['"]/g) || []
for (const u of usages) {
  const m = u.match(/name=['"]([^'"]+)['"]/)
  if (m) usedIcons.add(m[1])
}
console.log('Used icons count:', usedIcons.size)

const missing = []
for (const u of usedIcons) {
  if (!knownIcons.has(u)) missing.push(u)
}
console.log('Missing icons:', missing)
