'use client'

import React from 'react'
import { GlassPanel } from './GlassPanel'
import { SensitiveValue } from './SensitiveValue'

export function MetricCard({
  label,
  value,
  subtext,
  change,
  trend = 'neutral',
  icon,
  className = '',
}: {
  label: string
  value: React.ReactNode
  subtext?: React.ReactNode
  change?: string
  trend?: 'positive' | 'negative' | 'neutral'
  icon?: React.ReactNode
  className?: string
}) {
  const trendColor = {
    positive: 'text-emerald-700 bg-emerald-50 border-emerald-200/60',
    negative: 'text-rose-700 bg-rose-50 border-rose-200/60',
    neutral: 'text-slate-600 bg-slate-50 border-slate-200/60',
  }[trend]

  return (
    <GlassPanel className={`flex flex-col justify-between ${className}`}>
      <div className="flex items-start justify-between gap-3">
        <span className="text-[11px] font-bold uppercase tracking-[0.16em] text-slate-500">
          {label}
        </span>
        {icon && (
          <div className="flex size-7 shrink-0 items-center justify-center rounded-lg bg-slate-100/80 text-slate-600">
            {icon}
          </div>
        )}
      </div>

      <div className="mt-3">
        <div className="font-serif text-2xl sm:text-3xl font-medium tracking-tight text-slate-900">
          <SensitiveValue value={value} />
        </div>

        {(subtext || change) && (
          <div className="mt-2 flex items-center gap-2 flex-wrap text-xs">
            {change && (
              <span
                className={`inline-flex items-center gap-1 rounded-md border px-1.5 py-0.5 font-medium tabular-nums ${trendColor}`}
              >
                {change}
              </span>
            )}
            {subtext && <span className="text-slate-500">{subtext}</span>}
          </div>
        )}
      </div>
    </GlassPanel>
  )
}
