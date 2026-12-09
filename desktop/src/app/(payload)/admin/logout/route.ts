import { redirect } from 'next/navigation'
import type { NextRequest } from 'next/server'

export function GET(_request: NextRequest) {

  const configuredOrigin = process.env.NEXT_PUBLIC_SITE_URL || process.env.FIGMA_PUBLIC_URL
  let logoutRedirect = '/'
  if (configuredOrigin) {
    try {
      logoutRedirect = new URL('/', configuredOrigin).toString()
    } catch {
      logoutRedirect = '/'
    }
  }

  redirect(`/api/admins/sso/logout?redirect=${encodeURIComponent(logoutRedirect)}`)
}
