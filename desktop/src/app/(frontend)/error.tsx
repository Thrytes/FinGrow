'use client'

import { useEffect } from 'react'

export default function FrontendError({ error, retry }: { error: unknown; retry: () => void }) {
  useEffect(() => {
    console.error('FinGrow frontend error', error)
  }, [error])

  return (
    <main className="grid min-h-screen place-items-center bg-slate-50 px-6 text-slate-950">
      <section className="w-full max-w-md rounded-3xl border border-slate-200 bg-white p-8 shadow-xl shadow-slate-900/5">
        <p className="text-xs font-bold tracking-[0.18em] text-blue-700">FINGROW</p>
        <h1 className="mt-3 text-2xl font-semibold tracking-tight">
          Your workspace could not load
        </h1>
        <p className="mt-3 text-sm leading-6 text-slate-600">
          No changes were made. Check your connection and try loading the workspace again.
        </p>
        <button
          type="button"
          className="mt-6 rounded-xl bg-blue-700 px-4 py-2.5 text-sm font-semibold text-white hover:bg-blue-800"
          onClick={retry}
        >
          Try again
        </button>
      </section>
    </main>
  )
}
