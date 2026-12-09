'use client'

import React from 'react'

export function FormField({
  id,
  label,
  error,
  hint,
  required = false,
  optional = false,
  children,
  className = '',
}: {
  id?: string
  label?: string
  error?: string
  hint?: string
  required?: boolean
  optional?: boolean
  children: React.ReactNode
  className?: string
}) {
  return (
    <div className={`fg-form-field flex flex-col gap-1.5 ${className}`}>
      {label && (
        <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-slate-700">
          <label htmlFor={id} className="cursor-pointer">
            {label}
            {required && <span className="ml-0.5 text-rose-500">*</span>}
          </label>
          {optional && <span className="text-[11px] font-normal text-slate-600">Optional</span>}
        </div>
      )}
      {children}
      {hint && !error && <p className="text-[12px] text-slate-500 leading-normal">{hint}</p>}
      {error && (
        <p className="text-[12px] font-medium text-rose-600 flex items-center gap-1" role="alert">
          <svg className="size-3.5 shrink-0" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
            <path
              fillRule="evenodd"
              d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-8-5a.75.75 0 01.75.75v4.5a.75.75 0 01-1.5 0v-4.5A.75.75 0 0110 5zm0 10a1 1 0 100-2 1 1 0 000 2z"
              clipRule="evenodd"
            />
          </svg>
          <span>{error}</span>
        </p>
      )}
    </div>
  )
}
