import { spawn } from 'node:child_process'
import fs from 'node:fs'
import http from 'node:http'

const [, , url, exprArg, outPath, scale, widthArg, heightArg] = process.argv
const expr = exprArg?.startsWith('@') ? fs.readFileSync(exprArg.slice(1), 'utf8') : exprArg
const CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe'
const PORT = 9400 + Math.floor(Math.random() * 200)

const chrome = spawn(CHROME, [
  `--remote-debugging-port=${PORT}`,
  '--headless=new',
  '--hide-scrollbars',
  '--window-size=1440,900',
  '--no-first-run',
  '--user-data-dir=' + fs.mkdtempSync('C:/Users/ssggi/AppData/Local/Temp/cdp-'),
  'about:blank',
])

const get = (path_) =>
  new Promise((resolve, reject) => {
    http
      .get({ host: '127.0.0.1', port: PORT, path: path_ }, (res) => {
        let body = ''
        res.on('data', (c) => (body += c))
        res.on('end', () => resolve(JSON.parse(body)))
      })
      .on('error', reject)
  })

for (let i = 0; i < 100; i += 1) {
  try {
    await get('/json/version')
    break
  } catch {
    await new Promise((r) => setTimeout(r, 200))
  }
}

const targets = await get('/json/list')
const page = targets.find((t) => t.type === 'page')
const ws = new WebSocket(page.webSocketDebuggerUrl)
let id = 0
const pending = new Map()
const runtimeErrors = []

ws.addEventListener('message', (event) => {
  const data = JSON.parse(event.data)
  if (data.method === 'Runtime.exceptionThrown') {
    runtimeErrors.push(data.params.exceptionDetails?.text || 'uncaught exception')
  }
  if (data.method === 'Log.entryAdded' && data.params.entry.level === 'error') {
    runtimeErrors.push(data.params.entry.text)
  }
  if (data.method === 'Network.responseReceived' && data.params.response.status >= 400) {
    runtimeErrors.push(`${data.params.response.status} ${data.params.response.url}`)
  }
  if (data.id && pending.has(data.id)) {
    pending.get(data.id)(data.result)
    pending.delete(data.id)
  }
})

const send = (method, params = {}) =>
  new Promise((resolve) => {
    id += 1
    pending.set(id, resolve)
    ws.send(JSON.stringify({ id, method, params }))
  })

await new Promise((r) => ws.addEventListener('open', r))
await send('Page.enable')
await send('Runtime.enable')
await send('Log.enable')
await send('Network.enable')
await send('Emulation.setDeviceMetricsOverride', {
  width: Number(widthArg ?? 1440),
  height: Number(heightArg ?? 900),
  deviceScaleFactor: Number(scale ?? 1),
  mobile: false,
})
await send('Page.navigate', { url })
await new Promise((r) => setTimeout(r, 2500))

if (expr) {
  const res = await send('Runtime.evaluate', { expression: expr, awaitPromise: true, returnByValue: true })
  if (res?.result?.value !== undefined) console.log(JSON.stringify(res.result.value))
  await new Promise((r) => setTimeout(r, 1600))
}

if (outPath) {
  const shot = await send('Page.captureScreenshot', { format: 'png' })
  fs.writeFileSync(outPath, Buffer.from(shot.data, 'base64'))
  console.log(`shot -> ${outPath}`)
}

if (runtimeErrors.length) console.log('runtime errors: ' + JSON.stringify(runtimeErrors))

ws.close()
chrome.kill()
process.exit(0)
