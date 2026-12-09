import fs from 'node:fs'
import path from 'node:path'
import crypto from 'node:crypto'

const rootDir = process.cwd()
const html = fs.readFileSync(path.resolve(rootDir, 'preview-executive-glass.html'), 'utf8')

const imgRegex = /<img[^>]*class="[^"]*portfolio-scene[^"]*"[^>]*data-scene="([^"]+)"[^>]*src="(data:image\/webp;base64,[^"]+)"/g
let match
const extracted = []

while ((match = imgRegex.exec(html)) !== null) {
  const scene = match[1]
  const b64 = match[2].replace(/^data:image\/webp;base64,/, '')
  const buf = Buffer.from(b64, 'base64')
  const hash = crypto.createHash('sha256').update(buf).digest('hex')
  extracted.push({ scene, len: buf.length, hash, buf })
}

console.log('Found scenes:', extracted.length)
const expected = {
  good: '61d4a062d7be1dc8973ed0fd601ff29366e1a7c802377fb5aeba40fdc258b5d3',
  neutral: '9d96893755c3e51926cfde760010d82b97640bfd9f30a6ce2141fce925f8f395',
  bad: '91016cf1be97bafdb65bf3bfb49c9fea6990612754640859000511b19f0c01d4',
}

const fileNames = {
  good: 'portfolio-art-strong.webp',
  neutral: 'portfolio-art-steady.webp',
  bad: 'portfolio-art-under-pressure.webp',
}

const publicDir = path.resolve(rootDir, 'public')
if (!fs.existsSync(publicDir)) {
  fs.mkdirSync(publicDir, { recursive: true })
}

for (const item of extracted) {
  console.log(`Scene: ${item.scene}, Size: ${item.len}, SHA256: ${item.hash}`)
  if (expected[item.scene] === item.hash) {
    console.log(`  -> Match verified for ${item.scene}!`)
  } else {
    console.error(`  -> MISMATCH! Expected ${expected[item.scene]}, got ${item.hash}`)
  }
  const destPath = path.resolve(publicDir, fileNames[item.scene])
  fs.writeFileSync(destPath, item.buf)
  console.log(`  -> Saved to ${destPath}`)
}
