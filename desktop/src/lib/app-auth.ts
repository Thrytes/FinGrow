import 'server-only'

import config from '@payload-config'
import { cookies } from 'next/headers'
import { createPayloadRequest, getPayload, logoutOperation } from 'payload'

const APP_SESSION_COOKIE = 'app-session'

async function getCurrentSession(collection: 'users') {
  const token = (await cookies()).get(APP_SESSION_COOKIE)?.value
  if (!token) return null

  try {
    const payload = await getPayload({ config })
    const authHeaders = new Headers({ Authorization: `JWT ${token}` })
    const { user } = await payload.auth({ headers: authHeaders })
    if (!user || user.collection !== collection) return null
    return { payload, token, user }
  } catch {
    return null
  }
}

export function createAppAuth(collection: 'users') {
  return {
    async currentUser() {
      return (await getCurrentSession(collection))?.user ?? null
    },

    async currentSession() {
      const session = await getCurrentSession(collection)
      if (!session) return null
      return { token: session.token, user: session.user }
    },

    async login(email: string, password: string, remember = false) {
      const payload = await getPayload({ config })
      const result = await payload.login({
        collection,
        data: { email, password },
      })
      if (!result.exp || !result.token || !result.user) {
        throw new Error('Unable to create a secure session.')
      }
      const cookieStore = await cookies()
      const cookieOptions: {
        httpOnly: true
        maxAge?: number
        path: '/'
        sameSite: 'lax'
        secure: boolean
      } = {
        httpOnly: true,
        sameSite: 'lax',
        secure: process.env.NODE_ENV === 'production',
        path: '/',
      }
      if (remember) {
        cookieOptions.maxAge = Math.max(1, result.exp - Math.floor(Date.now() / 1000))
      }
      cookieStore.set(APP_SESSION_COOKIE, result.token, cookieOptions)
      return result.user
    },

    async logout() {
      const cookieStore = await cookies()
      const session = await getCurrentSession(collection)
      try {
        if (session) {
          const req = await createPayloadRequest({
            payload: session.payload,
            user: session.user,
          })
          await logoutOperation({
            collection: session.payload.collections[collection],
            req,
          })
        }
      } finally {
        cookieStore.delete(APP_SESSION_COOKIE)
      }
    },
  }
}

export const appAuth = createAppAuth('users')
