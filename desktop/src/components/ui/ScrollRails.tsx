'use client'

import { useEffect, useRef, useState } from 'react'
import { createPortal } from 'react-dom'

type Rail = { element: HTMLElement; left: number; top: number; height: number; progress: number }

export function ScrollRails() {
  const [rails, setRails] = useState<Rail[]>([])
  const drag = useRef<{ element: HTMLElement; startY: number; startScroll: number; travel: number } | null>(null)
  useEffect(() => {
    document.documentElement.classList.add('fg-custom-scrollbars')
    let frame = 0
    const refresh = () => {
      frame = 0
      const next: Rail[] = []
      const root = document.scrollingElement as HTMLElement | null
      const modal = document.querySelector<HTMLElement>('[aria-modal="true"]')
      for (const el of [root, ...document.querySelectorAll<HTMLElement>('.fg-theme-root *')]) {
        if (!el || el.closest('.fg-scroll-rails')) continue
        if (modal && !modal.contains(el) && el !== modal) continue
        const isRoot = el === root
        if (!isRoot && !/(auto|scroll)/.test(getComputedStyle(el).overflowY)) continue
        if (el.scrollHeight <= el.clientHeight + 2 || el.clientHeight < 40) continue
        const r = isRoot ? { left: 0, right: innerWidth, top: 0, bottom: innerHeight, height: innerHeight, width: innerWidth } : el.getBoundingClientRect()
        if (!r.width || r.bottom < 0 || r.top > innerHeight) continue
        const top = Math.max(6, r.top + 6)
        const bottom = Math.min(innerHeight - 6, r.bottom - 6)
        if (bottom - top < 32) continue
        next.push({ element: el, left: Math.min(innerWidth - 12, r.right - 12), top, height: bottom - top, progress: el.scrollTop / (el.scrollHeight - el.clientHeight) })
      }
      setRails(next)
    }
    const schedule = () => { if (!frame) frame = requestAnimationFrame(refresh) }
    const observer = new MutationObserver((changes) => {
      if (changes.some(c => !(c.target instanceof Element && c.target.closest('.fg-scroll-rails')))) schedule()
    })
    observer.observe(document.body, { childList: true, subtree: true, attributes: true })
    const resize = new ResizeObserver(schedule)
    const root = document.querySelector('.fg-theme-root')
    if (root) resize.observe(root)
    const move = (event: PointerEvent) => {
      const active = drag.current
      if (!active) return
      active.element.scrollTop = active.startScroll + (event.clientY - active.startY) / active.travel * (active.element.scrollHeight - active.element.clientHeight)
      schedule()
    }
    const stop = () => { drag.current = null }
    document.addEventListener('scroll', schedule, true)
    window.addEventListener('resize', schedule)
    window.addEventListener('pointermove', move)
    window.addEventListener('pointerup', stop)
    window.addEventListener('pointercancel', stop)
    refresh()
    return () => {
      document.documentElement.classList.remove('fg-custom-scrollbars')
      observer.disconnect()
      resize.disconnect()
      cancelAnimationFrame(frame)
      document.removeEventListener('scroll', schedule, true)
      window.removeEventListener('resize', schedule)
      window.removeEventListener('pointermove', move)
      window.removeEventListener('pointerup', stop)
      window.removeEventListener('pointercancel', stop)
    }
  }, [])
  if (typeof document === 'undefined') return null
  const host = document.querySelector('.fg-theme-root') || document.body
  return createPortal(
    <div className="fg-scroll-rails">
      {rails.map((rail, index) => (
        <div
          key={index}
          className="fg-scroll-rail"
          role="scrollbar"
          aria-label="Scroll content"
          aria-orientation="vertical"
          aria-valuemin={0}
          aria-valuemax={100}
          aria-valuenow={Math.round(rail.progress * 100)}
          tabIndex={0}
          style={{ left: rail.left, top: rail.top, height: rail.height }}
          onKeyDown={(event) => {
            const el = rail.element
            const deltas: Record<string, number> = { ArrowDown: 40, ArrowUp: -40, PageDown: el.clientHeight * .9, PageUp: -el.clientHeight * .9 }
            if (event.key in deltas) { event.preventDefault(); el.scrollTop += deltas[event.key] }
            if (event.key === 'Home') { event.preventDefault(); el.scrollTop = 0 }
            if (event.key === 'End') { event.preventDefault(); el.scrollTop = el.scrollHeight }
          }}
          onPointerDown={(event) => {
            event.preventDefault()
            const travel = Math.max(1, rail.height - 12)
            if (event.target === event.currentTarget) {
              rail.element.scrollTop = Math.max(0, Math.min(1, (event.clientY - rail.top - 6) / travel)) * (rail.element.scrollHeight - rail.element.clientHeight)
            }
            drag.current = { element: rail.element, startY: event.clientY, startScroll: rail.element.scrollTop, travel }
            event.currentTarget.setPointerCapture(event.pointerId)
          }}
        >
          <span className="fg-scroll-dot" style={{ top: rail.progress * (rail.height - 12) }} />
        </div>
      ))}
    </div>, host,
  )
}
