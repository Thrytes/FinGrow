'use client'

import React from 'react'

export interface TabItem {
  id: string
  label: string
  count?: number | string
  icon?: React.ReactNode
}

export function SegmentedTabs({
  tabs,
  activeId,
  onChange,
  className = '',
}: {
  tabs: TabItem[]
  activeId: string
  onChange: (id: string) => void
  className?: string
}) {
  return (
    <div
      role="tablist"
      aria-label="Sub-navigation tabs"
      className={`inline-flex items-center gap-1 rounded-xl bg-slate-200/50 p-1 border border-slate-300/40 backdrop-blur-sm ${className}`}
    >
      {tabs.map((tab) => {
        const isActive = tab.id === activeId
        return (
          <button
            key={tab.id}
            role="tab"
            type="button"
            aria-selected={isActive}
            tabIndex={isActive ? 0 : -1}
            onClick={() => onChange(tab.id)}
            className={`inline-flex items-center gap-2 rounded-lg px-3.5 py-1.5 text-xs font-semibold transition-all duration-150 cursor-pointer select-none ${
              isActive
                ? 'bg-white text-[var(--primary-action,#000080)] shadow-xs font-bold'
                : 'text-slate-600 hover:text-slate-900 hover:bg-white/40'
            }`}
          >
            {tab.icon && <span className="shrink-0">{tab.icon}</span>}
            <span>{tab.label}</span>
            {tab.count !== undefined && (
              <span
                className={`rounded-full px-1.5 py-0.2 text-[10px] font-bold tabular-nums ${
                  isActive
                    ? 'bg-slate-100 text-[var(--primary-action,#000080)]'
                    : 'bg-slate-200/70 text-slate-500'
                }`}
              >
                {tab.count}
              </span>
            )}
          </button>
        )
      })}
    </div>
  )
}
