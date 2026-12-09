'use client'

import React from 'react'

export type StatusVariant = 'good' | 'neutral' | 'bad' | 'warning' | 'pending' | 'info'

export function StatusBadge({
  variant = 'neutral',
  label,
  icon,
  size = 'md',
  className = '',
}: {
  variant?: StatusVariant
  label: React.ReactNode
  icon?: React.ReactNode
  size?: 'sm' | 'md'
  className?: string
}) {
  const variantStyles = {
    good: 'bg-emerald-50 text-emerald-800 border-emerald-200/70',
    neutral: 'bg-slate-50 text-slate-700 border-slate-200/70',
    bad: 'bg-rose-50 text-rose-800 border-rose-200/70',
    warning: 'bg-amber-50 text-amber-800 border-amber-200/70',
    pending: 'bg-sky-50 text-sky-800 border-sky-200/70',
    info: 'bg-blue-50 text-blue-800 border-blue-200/70',
  }[variant]

  const sizeStyles = {
    sm: 'text-[10.5px] px-2 py-0.5 gap-1',
    md: 'text-xs px-2.5 py-1 gap-1.5',
  }[size]

  return (
    <span
      className={`inline-flex items-center font-medium rounded-full border shadow-2xs select-none ${sizeStyles} ${variantStyles} ${className}`}
    >
      {icon && <span className="shrink-0">{icon}</span>}
      <span>{label}</span>
    </span>
  )
}
