import config from '@payload-config'
import { getPayload } from 'payload'
import { appAuth } from '@/lib/app-auth'

const noStoreHeaders = {
  'Cache-Control': 'private, no-store, max-age=0',
  Expires: '0',
  Pragma: 'no-cache',
}

const errorResponse = (message: string, status: number) =>
  Response.json(
    { error: message },
    {
      status,
      headers: noStoreHeaders,
    },
  )

const getRelationshipID = (value: unknown): number | string | undefined => {
  if (typeof value === 'number' || typeof value === 'string') return value
  if (value && typeof value === 'object' && 'id' in value) {
    const id = (value as { id?: unknown }).id
    return typeof id === 'number' || typeof id === 'string' ? id : undefined
  }
  return undefined
}

const contentDisposition = (filename: string, download: boolean) => {
  const fallback =
    filename
      .replace(/[\r\n]/g, '')
      .replace(/[^\x20-\x7e]/g, '_')
      .replace(/["\\;]/g, '_')
      .slice(0, 180) || 'financial-document'
  const encoded = encodeURIComponent(filename).replace(
    /[!'()*]/g,
    (character) => `%${character.charCodeAt(0).toString(16).toUpperCase()}`,
  )
  return `${download ? 'attachment' : 'inline'}; filename="${fallback}"; filename*=UTF-8''${encoded}`
}

export async function GET(request: Request, context: { params: Promise<{ id: string }> }) {
  const session = await appAuth.currentSession()
  if (!session) return errorResponse('Authentication required.', 401)

  const { id } = await context.params
  if (!id || id.length > 200) return errorResponse('Document not found.', 404)

  try {
    const payload = await getPayload({ config })
    const document = await payload.findByID({
      collection: 'financial-documents',
      id,
      depth: 0,
      overrideAccess: false,
      user: session.user,
    })
    const fileID = getRelationshipID(document.file)
    if (fileID === undefined) return errorResponse('Document not found.', 404)

    const file = await payload.findByID({
      collection: 'financial-files',
      id: fileID,
      depth: 0,
      overrideAccess: false,
      user: session.user,
    })
    const allowedMimeTypes = ['application/pdf', 'image/jpeg', 'image/png']
    if (!file.url || !file.mimeType || !allowedMimeTypes.includes(file.mimeType)) {
      return errorResponse('Document file is unavailable.', 404)
    }

    const requestURL = new URL(request.url)
    const sourceURL = new URL(file.url, requestURL)
    const fileRoutePrefix = `${payload.config.routes.api}/financial-files/file/`.replace(
      /\/{2,}/g,
      '/',
    )
    if (
      sourceURL.protocol !== requestURL.protocol ||
      sourceURL.origin !== requestURL.origin ||
      !sourceURL.pathname.startsWith(fileRoutePrefix)
    ) {
      return errorResponse('Document file is unavailable.', 404)
    }

    const upstreamHeaders = new Headers({ Authorization: `JWT ${session.token}` })
    const range = request.headers.get('range')
    if (range) upstreamHeaders.set('Range', range)
    const upstream = await fetch(sourceURL, {
      cache: 'no-store',
      headers: upstreamHeaders,
      redirect: 'error',
    })
    if (!upstream.ok || !upstream.body) {
      return errorResponse('Document file is unavailable.', upstream.status === 404 ? 404 : 502)
    }

    const filename =
      file.filename ||
      `${document.title}.${file.mimeType === 'application/pdf' ? 'pdf' : file.mimeType === 'image/png' ? 'png' : 'jpg'}`
    const headers = new Headers(noStoreHeaders)
    headers.set('Content-Type', file.mimeType)
    headers.set(
      'Content-Disposition',
      contentDisposition(filename, requestURL.searchParams.get('download') === '1'),
    )
    headers.set('Content-Security-Policy', "default-src 'none'; sandbox")
    headers.set('Cross-Origin-Resource-Policy', 'same-origin')
    headers.set('Referrer-Policy', 'no-referrer')
    headers.set('X-Frame-Options', 'SAMEORIGIN')
    headers.set('X-Content-Type-Options', 'nosniff')
    for (const name of ['accept-ranges', 'content-length', 'content-range'] as const) {
      const value = upstream.headers.get(name)
      if (value) headers.set(name, value)
    }

    return new Response(upstream.body, {
      status: upstream.status,
      headers,
    })
  } catch {
    return errorResponse('Document not found.', 404)
  }
}
