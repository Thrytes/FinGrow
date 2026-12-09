'use client'

import React, { useEffect, useRef } from 'react'
import { createPortal } from 'react-dom'
import { IconButton } from './IconButton'

export function Dialog({
  open,
  onClose,
  title,
  eyebrow,
  children,
  maxWidth = 'max-w-lg',
  className = '',
}: {
  open: boolean
  onClose: () => void
  title: React.ReactNode
  eyebrow?: string
  children: React.ReactNode
  maxWidth?: string
  className?: string
}) {
  const dialogRef = useRef<HTMLDivElement>(null)
  const previousActiveElement = useRef<HTMLElement | null>(null)

  useEffect(() => {
    if (open) {
      previousActiveElement.current = document.activeElement as HTMLElement

      const timer = window.setTimeout(() => {
        dialogRef.current?.focus()
      }, 50)
      return () => window.clearTimeout(timer)
    } else {
      previousActiveElement.current?.focus?.()
    }
  }, [open])

  useEffect(() => {
    if (!open) return
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        e.stopPropagation()
        onClose()
      }
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [open, onClose])

  if (!open) return null

  const content = (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 sm:p-6"
      role="presentation"
    >

      <div
        className="fixed inset-0 bg-slate-900/40 backdrop-blur-xs transition-opacity duration-200"
        onClick={onClose}
        aria-hidden="true"
      />

      <div
        ref={dialogRef}
        role="dialog"
        aria-modal="true"
        aria-label={typeof title === 'string' ? title : eyebrow || 'Dialog'}
        tabIndex={-1}
        className={`relative w-full ${maxWidth} rounded-[22px] border border-white/40 bg-white/95 p-6 shadow-2xl shadow-slate-900/20 backdrop-blur-xl focus:outline-none max-h-[90vh] flex flex-col ${className}`}
      >
        <div className="flex items-start justify-between gap-4 pb-4 border-b border-slate-100 shrink-0">
          <div>
            {eyebrow && (
              <p className="text-[10px] font-bold tracking-[0.16em] uppercase text-slate-600 mb-1">
                {eyebrow}
              </p>
            )}
            <h2 className="font-serif text-2xl font-normal text-slate-900 tracking-tight">
              {title}
            </h2>
          </div>
          <IconButton
            label="Close dialog"
            size="sm"
            onClick={onClose}
            icon={
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round">
                <path d="M18 6 6 18M6 6l12 12" />
              </svg>
            }
          />
        </div>

        <div className="mt-4 overflow-y-auto flex-1 min-h-0 pr-1">{children}</div>
      </div>
    </div>
  )

  if (typeof document !== 'undefined') {
    const host = document.getElementById('fg-overlay-host') || document.body
    return createPortal(content, host)
  }

  return content
}
