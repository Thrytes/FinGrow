import { build } from 'esbuild'
import { writeFile } from 'node:fs/promises'
await build({ entryPoints: ['scripts/qa-desktop-workflows.ts'], bundle: true, platform: 'browser', format: 'iife', outfile: 'scripts/qa-desktop-workflows.js' })
await writeFile('scripts/qa-desktop-workflows.html', '<!doctype html><meta charset="utf-8"><title>Disposable local vault audit</title><body style="white-space:pre-wrap;font:14px monospace">Running…<script src="qa-desktop-workflows.js"></script>')
