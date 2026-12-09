'use client'

import React from 'react'

export interface IconButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  label: string
  icon: React.ReactNode
  variant?: 'ghost' | 'secondary' | 'subtle' | 'primary' | 'destructive'
  size?: 'sm' | 'md' | 'lg'
}

export const IconButton = React.forwardRef<HTMLButtonElement, IconButtonProps>(function IconButton(
  {
    label,
    icon,
    variant = 'ghost',
    size = 'md',
    disabled,
    className = '',
    type = 'button',
    ...props
  },
  ref,
) {
  const sizeClasses = {
    sm: 'size-7 rounded-lg text-xs',
    md: 'size-9 rounded-xl text-sm',
    lg: 'size-11 rounded-xl text-base',
  }[size]

  const variantClasses = {
    ghost:
      'bg-transparent hover:bg-slate-100/70 text-slate-600 hover:text-slate-900 border border-transparent active:bg-slate-200/60',
    secondary:
      'bg-white/80 hover:bg-white text-slate-700 border border-[var(--divider,rgba(98,126,155,0.22))] shadow-xs active:bg-slate-50',
    subtle:
      'bg-slate-100/70 hover:bg-slate-200/80 text-slate-700 border border-transparent active:bg-slate-200',
    primary:
      'bg-[var(--primary-action,#000080)] text-white shadow-xs hover:brightness-110 active:brightness-95 border border-white/20',
    destructive:
      'bg-rose-50 text-rose-600 hover:bg-rose-100 border border-rose-200/60 active:bg-rose-200',
  }[variant]

  return (
    <button
      ref={ref}
      type={type}
      aria-label={label}
      title={label}
      disabled={disabled}
      className={`inline-flex items-center justify-center shrink-0 transition-all duration-150 select-none cursor-pointer disabled:opacity-50 disabled:pointer-events-none focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[var(--focus-indicator,#326ac8)] focus-visible:ring-offset-2 ${sizeClasses} ${variantClasses} ${className}`}
      {...props}
    >
      {icon}
    </button>
  )
})
