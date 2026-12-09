'use client'

import React from 'react'

export function GlassPanel({
  children,
  className = '',
  padding = 'default',
  elevated = false,
  as: Component = 'div',
  onClick,
  ...props
}: {
  children: React.ReactNode
  className?: string
  padding?: 'none' | 'sm' | 'default' | 'lg'
  elevated?: boolean
  as?: React.ElementType
  onClick?: React.MouseEventHandler
  [key: string]: any
}) {
  const paddingClasses = {
    none: 'p-0',
    sm: 'p-3 sm:p-4',
    default: 'p-5 sm:p-6',
    lg: 'p-6 sm:p-8',
  }[padding]

  return (
    <Component
      className={`panel fg-glass-panel relative rounded-[18px] border transition-all duration-300 ${paddingClasses} ${
        elevated ? 'shadow-lg shadow-black/5' : 'shadow-sm'
      } ${className}`}
      onClick={onClick}
      {...props}
    >
      {children}
    </Component>
  )
}
