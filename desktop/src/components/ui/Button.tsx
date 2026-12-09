'use client'

import React from 'react'

export interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'primary' | 'secondary' | 'subtle' | 'destructive' | 'ghost'
  size?: 'sm' | 'md' | 'lg'
  loading?: boolean
  icon?: React.ReactNode
  iconPosition?: 'left' | 'right'
}

export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(function Button(
  {
    children,
    variant = 'secondary',
    size = 'md',
    loading = false,
    icon,
    iconPosition = 'left',
    disabled,
    className = '',
    type = 'button',
    ...props
  },
  ref,
) {
  const sizeClasses = {
    sm: 'h-8 px-3 text-xs gap-1.5 rounded-lg',
    md: 'h-10 px-4 text-sm gap-2 rounded-xl',
    lg: 'h-11 px-5 text-base gap-2.5 rounded-xl font-medium',
  }[size]

  const variantClasses = {
    primary:
      'bg-[var(--primary-action,#000080)] text-white shadow-sm hover:brightness-110 active:brightness-95 border border-white/20',
    secondary:
      'bg-white/80 hover:bg-white text-slate-800 border border-[var(--divider,rgba(98,126,155,0.22))] shadow-xs active:bg-slate-50',
    subtle:
      'bg-slate-100/70 hover:bg-slate-200/80 text-slate-700 border border-transparent active:bg-slate-200',
    destructive:
      'bg-rose-600 hover:bg-rose-700 text-white shadow-xs border border-rose-700/20 active:bg-rose-800',
    ghost:
      'bg-transparent hover:bg-slate-100/60 text-slate-700 border border-transparent active:bg-slate-200/60',
  }[variant]

  const isDisabled = disabled || loading

  return (
    <button
      ref={ref}
      type={type}
      disabled={isDisabled}
      aria-busy={loading ? 'true' : undefined}
      className={`inline-flex items-center justify-center font-medium transition-all duration-150 select-none cursor-pointer disabled:opacity-50 disabled:pointer-events-none focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[var(--focus-indicator,#326ac8)] focus-visible:ring-offset-2 ${sizeClasses} ${variantClasses} ${className}`}
      {...props}
    >
      {loading ? (
        <span
          className="size-4 animate-spin rounded-full border-2 border-current border-t-transparent"
          aria-hidden="true"
        />
      ) : (
        icon && iconPosition === 'left' && <span className="shrink-0">{icon}</span>
      )}
      <span>{children}</span>
      {!loading && icon && iconPosition === 'right' && (
        <span className="shrink-0">{icon}</span>
      )}
    </button>
  )
})
