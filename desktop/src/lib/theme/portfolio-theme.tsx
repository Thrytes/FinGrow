'use client'

import React, { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'
import type { PortfolioAssessment } from '../portfolio-assessment'

export type PortfolioVisualTheme = 'good' | 'neutral' | 'bad'

export type PortfolioThemeState = {
  profileId: string | number | null
  assessment: PortfolioAssessment | null
  visualTheme: PortfolioVisualTheme
  isPrivate: boolean
  ambientEnabled: boolean
  reducedMotion: boolean
  setIsPrivate: (val: boolean | ((prev: boolean) => boolean)) => void
  setAmbientEnabled: (val: boolean | ((prev: boolean) => boolean)) => void
  activeHealth: PortfolioVisualTheme
}

const PortfolioThemeContext = createContext<PortfolioThemeState | null>(null)

export function usePortfolioTheme(): PortfolioThemeState {
  const context = useContext(PortfolioThemeContext)
  if (!context) {

    return {
      profileId: null,
      assessment: null,
      visualTheme: 'neutral',
      isPrivate: false,
      ambientEnabled: true,
      reducedMotion: false,
      setIsPrivate: () => {},
      setAmbientEnabled: () => {},
      activeHealth: 'neutral',
    }
  }
  return context
}

export function PortfolioThemeProvider({
  profileId,
  assessment,
  isPrivate: initialIsPrivate = false,
  ambientEnabled: initialAmbientEnabled = true,
  children,
}: {
  profileId: string | number | null
  assessment: PortfolioAssessment | null
  isPrivate?: boolean
  ambientEnabled?: boolean
  children: ReactNode
}) {
  const [isPrivate, setIsPrivate] = useState<boolean>(initialIsPrivate)
  const [ambientEnabled, setAmbientEnabled] = useState<boolean>(initialAmbientEnabled)
  const [reducedMotion, setReducedMotion] = useState<boolean>(false)

  useEffect(() => {
    if (typeof window === 'undefined' || !window.matchMedia) return
    const mq = window.matchMedia('(prefers-reduced-motion: reduce)')
    setReducedMotion(mq.matches)
    const handler = (e: MediaQueryListEvent) => setReducedMotion(e.matches)
    mq.addEventListener?.('change', handler)
    return () => mq.removeEventListener?.('change', handler)
  }, [])

  useEffect(() => {
    if (typeof window === 'undefined') return
    try {
      localStorage.setItem('fingrow:ambient', ambientEnabled ? 'on' : 'off')
    } catch {

    }
  }, [ambientEnabled])

  const rawHealth: PortfolioVisualTheme = (assessment?.artworkState as PortfolioVisualTheme) || 'neutral'
  const visualTheme: PortfolioVisualTheme = isPrivate ? 'neutral' : rawHealth

  useEffect(() => {
    if (typeof document !== 'undefined') {
      document.documentElement.dataset.health = visualTheme
      document.documentElement.dataset.private = isPrivate ? 'true' : 'false'
      document.documentElement.dataset.ambient = ambientEnabled ? 'on' : 'off'
    }
  }, [visualTheme, isPrivate, ambientEnabled])

  const value = useMemo<PortfolioThemeState>(
    () => ({
      profileId,
      assessment,
      visualTheme,
      isPrivate,
      ambientEnabled,
      reducedMotion,
      setIsPrivate,
      setAmbientEnabled,
      activeHealth: rawHealth,
    }),
    [profileId, assessment, visualTheme, isPrivate, ambientEnabled, reducedMotion, rawHealth],
  )

  return (
    <PortfolioThemeContext.Provider value={value}>
      {children}
    </PortfolioThemeContext.Provider>
  )
}
