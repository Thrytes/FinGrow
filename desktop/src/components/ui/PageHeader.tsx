'use client'

import React from 'react'

export function PageHeader({
  title,
  eyebrow,
  description,
  actions,
  className = '',
}: {
  title: React.ReactNode
  eyebrow?: string
  description?: React.ReactNode
  actions?: React.ReactNode
  className?: string
}) {
  return (
    <header className={`fg-page-header flex flex-col md:flex-row md:items-center justify-between gap-4 pb-6 pt-2 ${className}`}>
      <div className="min-w-0">
        {eyebrow && (
          <p className="eyebrow text-[11px] font-bold tracking-[0.18em] uppercase text-slate-500 mb-1.5">
            {eyebrow}
          </p>
        )}
        <h1 className="font-serif text-3xl sm:text-4xl lg:text-[42px] font-normal tracking-tight text-slate-900 leading-tight">
          {title}
        </h1>
        {description && (
          <p className="text-sm text-slate-600 mt-1.5 max-w-2xl leading-relaxed">
            {description}
          </p>
        )}
      </div>
      {actions && (
        <div className="flex items-center gap-2.5 flex-wrap flex-none mt-2 md:mt-0">
          {actions}
        </div>
      )}
    </header>
  )
}
