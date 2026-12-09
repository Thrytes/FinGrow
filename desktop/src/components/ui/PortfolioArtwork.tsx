'use client'

import React, { useState, useRef } from 'react'
import { usePortfolioTheme } from '../../lib/theme/portfolio-theme'
import { Dialog } from './Dialog'

export function PortfolioArtwork({
  className = '',
  showViewerButton = true,
}: {
  className?: string
  showViewerButton?: boolean
}) {
  const { assessment, visualTheme, isPrivate, reducedMotion } = usePortfolioTheme()
  const [viewerOpen, setViewerOpen] = useState(false)
  const viewerButtonRef = useRef<HTMLButtonElement>(null)

  if (isPrivate) {
    return (
      <div
        className={`portfolio-artwork-concealed relative overflow-hidden rounded-xl bg-slate-900/10 backdrop-blur-md flex items-center justify-center p-6 ${className}`}
        aria-label="Portfolio artwork hidden for privacy"
      >
        <span className="text-xs font-semibold tracking-wider uppercase text-white/50 select-none">
          Artwork Concealed
        </span>
      </div>
    )
  }

  const activeScene = visualTheme
  const artworkTitle =
    visualTheme === 'good' ? 'Intact Emerald' : visualTheme === 'bad' ? 'Shattered Ruby' : 'Cracked Sapphire'
  const artworkAlt =
    visualTheme === 'good'
      ? 'Intact emerald-green glass sculpture reflecting balanced financial health'
      : visualTheme === 'bad'
        ? 'Shattered ruby-red glass sculpture reflecting acute financial pressure'
        : 'Cracked sapphire-blue glass sculpture reflecting steady financial health'

  const fullSceneSrc =
    visualTheme === 'good'
      ? '/portfolio-art-strong.webp'
      : visualTheme === 'bad'
        ? '/portfolio-art-under-pressure.webp'
        : '/portfolio-art-steady.webp'

  return (
    <>
      <div
        className={`portfolio-scenes pointer-events-none relative overflow-hidden ${className}`}
        aria-hidden="true"
      >
        <img
          className="portfolio-scene"
          data-scene="neutral"
          src="/portfolio-art-steady.webp"
          alt=""
          width={1200}
          height={800}
          style={{
            opacity: activeScene === 'neutral' ? 1 : 0,
            transition: reducedMotion ? 'none' : 'opacity 550ms ease-in-out',
          }}
        />
        <img
          className="portfolio-scene"
          data-scene="good"
          src="/portfolio-art-strong.webp"
          alt=""
          width={1200}
          height={800}
          style={{
            opacity: activeScene === 'good' ? 1 : 0,
            transition: reducedMotion ? 'none' : 'opacity 550ms ease-in-out',
          }}
        />
        <img
          className="portfolio-scene"
          data-scene="bad"
          src="/portfolio-art-under-pressure.webp"
          alt=""
          width={1200}
          height={800}
          style={{
            opacity: activeScene === 'bad' ? 1 : 0,
            transition: reducedMotion ? 'none' : 'opacity 550ms ease-in-out',
          }}
        />
      </div>

      {showViewerButton && (
        <button
          ref={viewerButtonRef}
          type="button"
          onClick={() => setViewerOpen(true)}
          className="glass-status"
          aria-label="View enlarged portfolio artwork"
          title="View full artwork"
        >
          <span>{assessment?.artworkTitle || artworkTitle}</span>
          <svg
            width="12"
            height="12"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2.2"
            strokeLinecap="round"
            strokeLinejoin="round"
          >
            <path d="M7 17L17 7M17 7H7M17 7V17" />
          </svg>
        </button>
      )}

      <Dialog
        open={viewerOpen}
        onClose={() => {
          setViewerOpen(false)
          viewerButtonRef.current?.focus()
        }}
        maxWidth="max-w-4xl"
        eyebrow="PORTFOLIO ARTWORK"
        title={`${assessment?.displayStatus || 'Executive'} Artwork`}
      >
        <div className="flex flex-col items-center">
          <div className="w-full overflow-hidden rounded-xl border border-white/20 bg-slate-950 shadow-inner">
            <img
              src={fullSceneSrc}
              alt={artworkAlt}
              width={1200}
              height={800}
              className="w-full h-auto object-cover aspect-[1200/800]"
            />
          </div>
          <div className="mt-3.5 flex w-full items-center justify-between text-xs text-slate-600">
            <span className="font-semibold text-slate-900">{artworkTitle}</span>
            <span className="max-w-md text-right text-slate-500">{artworkAlt}</span>
          </div>
        </div>
      </Dialog>
    </>
  )
}
