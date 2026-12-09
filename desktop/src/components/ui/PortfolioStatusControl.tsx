'use client'

import React, { useState } from 'react'
import { usePortfolioTheme } from '../../lib/theme/portfolio-theme'
import { Dialog } from './Dialog'

export function PortfolioStatusControl({ className = '' }: { className?: string }) {
  const { assessment, visualTheme, isPrivate } = usePortfolioTheme()
  const [explainOpen, setExplainOpen] = useState(false)

  if (!assessment) return null

  if (isPrivate) {
    return (
      <div
        className={`inline-flex items-center gap-2 rounded-xl border border-slate-200/80 bg-white/70 px-2.5 py-1 text-xs text-slate-500 shadow-2xs select-none ${className}`}
        title="Portfolio health concealed for privacy"
      >
        <span className="size-2 rounded-full bg-slate-400" />
        <span className="font-medium tracking-wide">Protected</span>
      </div>
    )
  }

  const dotColor = {
    good: 'bg-emerald-500 ring-2 ring-emerald-300/40',
    neutral: 'bg-blue-500 ring-2 ring-blue-300/40',
    bad: 'bg-rose-500 ring-2 ring-rose-300/40',
  }[visualTheme]

  const badgeColor = {
    good: 'border-emerald-200/80 bg-emerald-50/80 text-emerald-900 hover:bg-emerald-100/80',
    neutral: 'border-blue-200/80 bg-blue-50/80 text-blue-900 hover:bg-blue-100/80',
    bad: 'border-rose-200/80 bg-rose-50/80 text-rose-900 hover:bg-rose-100/80',
  }[visualTheme]

  return (
    <>
      <button
        type="button"
        onClick={() => setExplainOpen(true)}
        aria-haspopup="dialog"
        title="View portfolio health assessment and explanation"
        className={`fg-portfolio-status inline-flex items-center gap-2 rounded-xl border px-3 py-1.5 text-xs font-medium transition-all duration-150 cursor-pointer shadow-2xs backdrop-blur-xs select-none ${badgeColor} ${className}`}
      >
        <span className={`size-2 rounded-full ${dotColor}`} />
        <span className="font-semibold">{assessment.displayStatus}</span>
        <span className="opacity-40">|</span>
        <span className="tabular-nums font-bold">
          {assessment.score !== null ? `${assessment.score}/100` : 'Building'}
        </span>
      </button>

      <Dialog
        open={explainOpen}
        onClose={() => setExplainOpen(false)}
        eyebrow="PORTFOLIO HEALTH ASSESSMENT"
        title="Why this status?"
      >
        <div className="flex flex-col gap-4 text-slate-800">
          <div className="flex items-center justify-between p-3.5 rounded-xl border border-slate-200 bg-slate-50/80">
            <div className="flex items-center gap-2.5">
              <span className={`size-2.5 rounded-full ${dotColor}`} />
              <span className="font-bold text-sm">{assessment.displayStatus}</span>
              <span className="text-xs text-slate-500">90-day assessment</span>
            </div>
            <strong className="font-serif text-xl tabular-nums">
              {assessment.score !== null ? `${assessment.score} / 100` : 'Building history'}
            </strong>
          </div>

          {assessment.overdueShortfall && (
            <div className="p-3.5 rounded-xl border border-rose-300 bg-rose-50 text-rose-900 text-xs leading-relaxed">
              <p className="font-bold text-sm mb-1">Overdue Safeguard Triggered</p>
              <p>
                ₹{Math.round(assessment.overdueShortfall.overdueAmountMinor / 100).toLocaleString('en-IN')}{' '}
                is verified overdue while ₹
                {Math.round(assessment.overdueShortfall.accessibleCashMinor / 100).toLocaleString('en-IN')}{' '}
                is accessible in liquid cash, leaving a shortfall of ₹
                {Math.round(assessment.overdueShortfall.shortfallMinor / 100).toLocaleString('en-IN')}.
              </p>
              <p className="mt-1.5 text-[11px] opacity-80">
                This verified overdue shortfall overrides normal score calculation until cleared.
              </p>
            </div>
          )}

          {assessment.band === 'insufficient-history' && (
            <div className="p-3.5 rounded-xl border border-blue-200 bg-blue-50 text-blue-900 text-xs leading-relaxed">
              <p className="font-bold text-sm mb-1">Building Portfolio History</p>
              <p>
                At least 30 days of transaction ledger coverage, accessible balances, and 55 eligible
                points are required before computing an ordinary health verdict.
              </p>
            </div>
          )}

          {assessment.explanations && assessment.explanations.length > 0 && (
            <div className="mt-1">
              <p className="text-[11px] font-bold uppercase tracking-wider text-slate-600 mb-2">
                Assessment Explanations
              </p>
              <div className="space-y-2">
                {assessment.explanations.map((exp, idx) => (
                  <div
                    key={idx}
                    className="p-3 rounded-lg border border-slate-200/70 bg-white/70 text-xs text-slate-700 leading-relaxed"
                  >
                    {exp}
                  </div>
                ))}
              </div>
            </div>
          )}

          {assessment.components && (
            <div className="mt-1">
              <p className="text-[11px] font-bold uppercase tracking-wider text-slate-600 mb-2">
                Assessment Components
              </p>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 text-xs">
                {Object.entries(assessment.components).map(([key, comp]) => (
                  <div
                    key={key}
                    className="p-2.5 rounded-lg border border-slate-200/70 bg-white/70"
                  >
                    <div className="flex items-center justify-between font-semibold text-slate-900 mb-0.5">
                      <span className="capitalize">{key.replace(/([A-Z])/g, ' $1')}</span>
                      <span className="tabular-nums font-mono text-[11px]">
                        {comp.available ? `${comp.earned}/${comp.max} pts` : 'N/A'}
                      </span>
                    </div>
                    <p className="text-[11px] text-slate-600 leading-normal">
                      {comp.available ? `${comp.earned} out of ${comp.max} points earned` : 'Data not yet available'}
                    </p>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      </Dialog>
    </>
  )
}
