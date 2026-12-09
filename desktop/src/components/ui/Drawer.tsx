'use client'

import React, { useEffect, useRef } from 'react'
import { createPortal } from 'react-dom'
import { IconButton } from './IconButton'

export function Drawer({
  open,
  onClose,
  title,
  eyebrow,
  children,
  position = 'right',
  width = 'max-w-md',
  className = '',
}: {
  open: boolean
  onClose: () => void
  title: React.ReactNode
  eyebrow?: string
  children: React.ReactNode
  position?: 'right' | 'left'
  width?: string
  className?: string
}) {
  const drawerRef = useRef<HTMLDivElement>(null)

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

  const positionClasses = position === 'right' ? 'right-0 top-0 bottom-0' : 'left-0 top-0 bottom-0'

  const content = (
    <div className="fixed inset-0 z-50 overflow-hidden" role="presentation">

      <div
        className="fixed inset-0 bg-slate-900/35 backdrop-blur-xs transition-opacity duration-250"
        onClick={onClose}
        aria-hidden="true"
      />

      <div
        ref={drawerRef}
        role="dialog"
        aria-modal="true"
        aria-label={typeof title === 'string' ? title : eyebrow || 'Drawer'}
        tabIndex={-1}
        className={`fixed ${positionClasses} w-full ${width} bg-white/95 border-l border-white/50 p-6 shadow-2xl shadow-slate-900/25 backdrop-blur-2xl flex flex-col focus:outline-none transition-transform duration-300 ease-out ${className}`}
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
            label="Close drawer"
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
