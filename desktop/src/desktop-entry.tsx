if (typeof window !== 'undefined') {
  ;(window as any).__FINGROW_DESKTOP__ = true
  ;(window as any).__FINGROW_BACKEND_URL__ =
    process.env.FINGROW_BACKEND_URL ||
    process.env.NEXT_PUBLIC_FINGROW_BACKEND_URL ||
    'https://fingrow-backend-thrytes.vercel.app'
}

import React, { useEffect, useState } from 'react'
import { createRoot } from 'react-dom/client'
import FinGrowApp, { Intro, WindowBar } from './app/(frontend)/FinGrowApp'
import { desktopStore } from './lib/desktop-store'
import { triggerAutoSync } from './lib/backend-client'

interface ErrorBoundaryProps {
  children: React.ReactNode
}

interface ErrorBoundaryState {
  hasError: boolean
  error: Error | null
}

class DesktopErrorBoundary extends React.Component<ErrorBoundaryProps, ErrorBoundaryState> {
  constructor(props: ErrorBoundaryProps) {
    super(props)
    this.state = { hasError: false, error: null }
  }

  static getDerivedStateFromError(error: Error): ErrorBoundaryState {
    return { hasError: true, error }
  }

  componentDidCatch(error: Error, errorInfo: React.ErrorInfo) {
    console.error('[Desktop Fatal Error]', error, errorInfo)
  }

  render() {
    if (this.state.hasError) {
      return (
        <div className="fg-window-shell fg-theme-root light is-desktop flex flex-col min-h-screen bg-[#ecf2f6]" data-health="neutral">
          <WindowBar theme="light" health="neutral" />
          <main className="grid min-h-0 flex-1 place-items-center px-6 py-12 text-slate-900">
            <section className="w-full max-w-lg rounded-3xl border border-slate-300/70 bg-white/90 p-8 text-center shadow-2xl shadow-slate-900/10 backdrop-blur-xl">
              <div className="mx-auto grid size-12 place-items-center rounded-2xl bg-rose-50 text-rose-600 border border-rose-200/80">
                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                  <circle cx="12" cy="12" r="10" />
                  <line x1="12" y1="8" x2="12" y2="12" />
                  <line x1="12" y1="16" x2="12.01" y2="16" />
                </svg>
              </div>
              <p className="mt-5 text-[11px] font-bold tracking-[0.2em] uppercase text-rose-700">
                Application Incident
              </p>
              <h1 className="mt-2 text-2xl font-serif font-normal tracking-tight text-slate-900">
                Something interrupted FinGrow
              </h1>
              <p className="mt-2 text-xs leading-relaxed text-slate-600 max-h-32 overflow-y-auto font-mono bg-slate-50 p-3 rounded-xl border border-slate-200/60 text-left">
                {this.state.error?.message || 'An unexpected runtime error occurred.'}
              </p>
              <div className="mt-6 flex items-center justify-center gap-3">
                <button
                  type="button"
                  className="rounded-xl bg-[var(--primary-action,#000080)] px-5 py-2.5 text-xs font-semibold text-white shadow-xs hover:brightness-110 cursor-pointer"
                  onClick={() => window.location.reload()}
                >
                  Reload FinGrow
                </button>
              </div>
            </section>
          </main>
        </div>
      )
    }
    return this.props.children
  }
}

function DesktopLoading() {
  return (
    <div className="fg-window-shell fg-theme-root light is-desktop flex flex-col min-h-screen bg-[#fbfdff]" data-health="neutral">
      <WindowBar theme="light" health="neutral" />
    </div>
  )
}

function DesktopLoadError({ message }: { message: string }) {
  return (
    <div className="fg-window-shell fg-theme-root light is-desktop flex flex-col min-h-screen bg-[#ecf2f6]" data-health="neutral">
      <WindowBar theme="light" health="neutral" />
      <main className="grid min-h-0 flex-1 place-items-center px-6 text-slate-900">
        <section className="w-full max-w-md rounded-3xl border border-rose-200 bg-white/95 p-9 shadow-2xl shadow-slate-900/10 text-center">
          <p className="text-[10px] font-bold tracking-[0.2em] text-rose-700 uppercase">LOCAL STORAGE ERROR</p>
          <h1 className="mt-2 text-xl font-serif font-medium text-slate-900">FinGrow could not open securely</h1>
          <p className="mt-2 text-xs leading-relaxed text-slate-600">{message}</p>
          <button
            type="button"
            className="mt-6 rounded-xl bg-blue-600 px-5 py-2.5 text-xs font-semibold text-white hover:bg-blue-700 cursor-pointer shadow-xs"
            onClick={() => window.location.reload()}
          >
            Try again
          </button>
        </section>
      </main>
    </div>
  )
}

export function DesktopApp() {
  const [ready, setReady] = useState(false)
  const [error, setError] = useState('')
  const [, setRevision] = useState(0)

  useEffect(() => {
    let active = true
    const handleSync = () => {
      if (active) setRevision((revision) => revision + 1)
      if (typeof navigator !== 'undefined' && navigator.onLine) {
        triggerAutoSync().catch(() => {})
      }
    }
    window.addEventListener('fingrow:sync', handleSync)

    const handleOnline = () => {
      triggerAutoSync().catch(() => {})
    }
    window.addEventListener('online', handleOnline)

    const syncInterval = setInterval(() => {
      if (typeof navigator !== 'undefined' && navigator.onLine) {
        triggerAutoSync().catch(() => {})
      }
    }, 60_000)

    desktopStore.init().then(
      () => {
        if (active) {
          setReady(true)
          if (typeof navigator !== 'undefined' && navigator.onLine) {
            triggerAutoSync().catch(() => {})
          }
        }
      },
      (reason: unknown) => {
        if (!active) return
        setError(
          reason instanceof Error ? reason.message : 'Encrypted local storage is unavailable.',
        )
      },
    )
    return () => {
      active = false
      window.removeEventListener('fingrow:sync', handleSync)
      window.removeEventListener('online', handleOnline)
      clearInterval(syncInterval)
    }
  }, [])

  if (error) return <DesktopLoadError message={error} />
  if (!ready) return <DesktopLoading />

  const snapshot = desktopStore.getSnapshot()
  return (
    <FinGrowApp
      currentUser={snapshot?.currentUser ?? null}
      profiles={snapshot?.profiles ?? []}
      accounts={snapshot?.accounts ?? []}
      cards={snapshot?.cards ?? []}
      transactions={snapshot?.transactions ?? []}
      preferences={snapshot?.preferences ?? null}
      plans={snapshot?.plans ?? []}
      splitGroups={snapshot?.splitGroups ?? []}
      documents={snapshot?.documents ?? []}
      investments={snapshot?.investments ?? []}
      investmentTransactions={snapshot?.investmentTransactions ?? []}
      valuationSnapshots={snapshot?.valuationSnapshots ?? []}
      recurringRules={snapshot?.recurringRules ?? []}
      categoryBudgets={snapshot?.categoryBudgets ?? []}
      goalBuckets={snapshot?.goalBuckets ?? []}
      desktopOverride
    />
  )
}

const rootElement = document.getElementById('root')
if (rootElement) {
  createRoot(rootElement).render(
    <DesktopErrorBoundary>
      <DesktopApp />
    </DesktopErrorBoundary>,
  )
}
