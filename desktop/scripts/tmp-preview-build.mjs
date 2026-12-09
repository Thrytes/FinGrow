import esbuild from 'esbuild'
import fs from 'node:fs'
import path from 'node:path'

await esbuild.build({
  entryPoints: ['scripts/tmp-preview.tsx'],
  bundle: true,
  outfile: 'out/__preview.js',
  platform: 'browser',
  format: 'iife',
  target: 'es2020',
  jsx: 'automatic',
  loader: { '.tsx': 'tsx', '.ts': 'ts', '.css': 'text' },
  define: { 'process.env.NODE_ENV': '"production"' },
  logLevel: 'error',
  alias: {
    'next/navigation': path.resolve('src/lib/router-shim.ts'),
  },
  plugins: [
    {
      name: 'actions-shim',
      setup(build) {
        build.onResolve({ filter: /^\.\/actions$/ }, () => ({
          path: path.resolve('src/app/(frontend)/desktop-actions.ts'),
        }))
      },
    },
  ],
})

const html = `<!doctype html>
<html lang="en" data-health="neutral">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>FinGrow</title>
    <link rel="icon" href="/favicon.svg" type="image/svg+xml" />
    <link rel="stylesheet" href="/app.css" />
  </head>
  <body class="fg-desktop-body">
    <div id="root"></div>
    <script>
      sessionStorage.setItem('fingrow:intro_shown','1');
      localStorage.setItem('fingrow_consents_accepted:jordan@example.com','1');
      const p = new URLSearchParams(location.search);
      if (p.has('unlock')) {
        localStorage.setItem('fingrow_remembered_user', JSON.stringify({ name: 'guhа', email: 'g@example.com' }));
        localStorage.setItem('fingrow_consents_accepted:g@example.com', JSON.stringify({ version: '2026.11-v1', consents: { transactionalSms: true, encryptedCloudSync: true, localVault: true }, email: 'g@example.com' }));
      }
    </script>
    <script src="/__preview.js"></script>
  </body>
</html>`

fs.writeFileSync('out/__preview.html', html)
console.log('preview built')
