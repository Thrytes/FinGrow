'use client'

import React from 'react'
import { usePortfolioTheme } from '../../lib/theme/portfolio-theme'

export function SensitiveValue({
  value,
  mask = '••••••',
  className = '',
  as: Component = 'span',
}: {
  value: React.ReactNode
  mask?: string
  className?: string
  as?: React.ElementType
}) {
  const { isPrivate } = usePortfolioTheme()

  if (isPrivate) {
    return (
      <Component
        className={`sensitive-masked select-none tracking-widest opacity-70 ${className}`}
        aria-label="Value hidden for privacy"
        title="Hidden for privacy"
      >
        {mask}
      </Component>
    )
  }

  return <Component className={`tabular-nums ${className}`}>{value}</Component>
}
