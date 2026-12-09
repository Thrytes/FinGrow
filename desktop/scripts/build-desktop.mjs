import tailwindcss from '@tailwindcss/postcss'
import esbuild from 'esbuild'
import fs from 'node:fs'
import path from 'node:path'
import postcss from 'postcss'

const rootDir = process.cwd()
const outDir = path.resolve(rootDir, 'out')
const stagingDir = path.resolve(rootDir, '.out-staging')
const entryPoint = path.resolve(rootDir, 'src/desktop-entry.tsx')
const frontendApp = path.resolve(rootDir, 'src/app/(frontend)/FinGrowApp.tsx')
const desktopActions = path.resolve(rootDir, 'src/app/(frontend)/desktop-actions.ts')
const stylesPath = path.resolve(rootDir, 'src/app/(frontend)/styles.css')

fs.rmSync(stagingDir, { recursive: true, force: true })
fs.mkdirSync(stagingDir, { recursive: true })
fs.mkdirSync(outDir, { recursive: true })

console.log('[desktop-build] Bundling the local desktop application...')

const desktopActionsPlugin = {
  name: 'desktop-actions',
  setup(build) {
    build.onResolve({ filter: /^\.\/actions$/ }, (args) => {
      if (path.resolve(args.importer) !== frontendApp) return null
      return { path: desktopActions }
    })
  },
}

await esbuild.build({
  absWorkingDir: rootDir,
  entryPoints: [entryPoint],
  bundle: true,
  outfile: path.resolve(stagingDir, 'app.js'),
  minify: true,
  legalComments: 'none',
  format: 'iife',
  target: ['es2022', 'chrome105'],
  plugins: [desktopActionsPlugin],
  alias: {
    'next/navigation': path.resolve(rootDir, 'src/lib/router-shim.ts'),
  },
  define: {
    'process.env.NODE_ENV': '"production"',
    'process.env.FINGROW_BACKEND_URL': JSON.stringify(
      process.env.FINGROW_BACKEND_URL || 'https://fingrow-backend-thrytes.vercel.app',
    ),
    'process.env.NEXT_PUBLIC_FINGROW_BACKEND_URL': JSON.stringify(
      process.env.NEXT_PUBLIC_FINGROW_BACKEND_URL || 'https://fingrow-backend-thrytes.vercel.app',
    ),
  },
  loader: {
    '.png': 'file',
    '.svg': 'file',
    '.webp': 'file',
  },
})

console.log('[desktop-build] Compiling Tailwind CSS through PostCSS...')
let cssSource = fs.readFileSync(stylesPath, 'utf8')
cssSource = cssSource.replace(/^@import url\([^\r\n]+\);\r?\n?/, '')
cssSource = cssSource.replace(
  "@import 'tailwindcss';",
  "@import 'tailwindcss' source(none);\n@source './FinGrowApp.tsx';\n@source '../../desktop-entry.tsx';\n@source '../../components/**/*.{ts,tsx}';\n@source '../../lib/**/*.{ts,tsx}';",
)
const cssResult = await postcss([tailwindcss()]).process(cssSource, {
  from: stylesPath,
  to: path.resolve(stagingDir, 'app.css'),
})
let desktopCSS = cssResult.css.replace(
  /url\((['"]?)\/auth-bg-app\.png\1\)/g,
  "url('./auth-bg-app.png')",
)
desktopCSS = desktopCSS.replace(
  /url\((['"]?)\/(portfolio-art-[^.'"]+\.webp)\1\)/g,
  "url('./$2')",
)
desktopCSS = desktopCSS.replace(
  /url\((['"]?)\/fonts\//g,
  "url($1./fonts/",
)
fs.writeFileSync(path.resolve(stagingDir, 'app.css'), desktopCSS)

console.log('[desktop-build] Copying required local assets...')
const publicDir = path.resolve(rootDir, 'public')
function copyDirectoryFiltered(src, dest, excludeNames = new Set(['desktop'])) {
  if (!fs.existsSync(src)) return
  fs.mkdirSync(dest, { recursive: true })
  for (const item of fs.readdirSync(src)) {
    if (excludeNames.has(item)) continue
    const srcPath = path.resolve(src, item)
    const destPath = path.resolve(dest, item)
    const stat = fs.statSync(srcPath)
    if (stat.isDirectory()) {
      copyDirectoryFiltered(srcPath, destPath, excludeNames)
    } else {
      fs.copyFileSync(srcPath, destPath)
      console.log(`  -> Copied asset ${path.relative(publicDir, srcPath)} to out/`)
    }
  }
}
copyDirectoryFiltered(publicDir, stagingDir)

const html = `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <meta name="color-scheme" content="dark" />
  <title>FinGrow - Private Money Workspace</title>
  <link rel="icon" href="./brand/fingrow-logo.png" />
  <link rel="stylesheet" href="./app.css" />
  <style>
    * { box-sizing: border-box; }
    html, body, #root { width: 100%; min-width: 320px; min-height: 100%; margin: 0; }
    html, body { background: #0a0a0b; overflow-x: hidden; }
    body { font-family: Manrope, "Segoe UI", Roboto, sans-serif; color: #f4f4f5; }
  </style>
</head>
<body class="min-h-screen bg-[#0a0a0b] text-[#f4f4f5] antialiased">
  <div id="root"></div>
  <script src="./app.js"></script>
</body>
</html>`

fs.writeFileSync(path.resolve(stagingDir, 'index.html'), html)
fs.cpSync(stagingDir, outDir, { recursive: true, force: true })

const expectedEntries = new Set(fs.readdirSync(stagingDir))
for (const entry of fs.readdirSync(outDir)) {
  if (!expectedEntries.has(entry)) {
    fs.rmSync(path.resolve(outDir, entry), { recursive: true, force: true })
  }
}
fs.rmSync(stagingDir, { recursive: true, force: true })
console.log('[desktop-build] Standalone encrypted desktop bundle created in out/.')

const publicDesktopDir = path.resolve(rootDir, 'public/desktop')
fs.mkdirSync(publicDesktopDir, { recursive: true })
fs.cpSync(outDir, publicDesktopDir, { recursive: true, force: true })
console.log('[desktop-build] Mirrored standalone desktop bundle to public/desktop/.')
