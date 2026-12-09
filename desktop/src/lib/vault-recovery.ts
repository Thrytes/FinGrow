import { desktopStore } from './desktop-store'
import { decryptSyncSnapshot, deriveSyncKey, encryptSyncSnapshot, getBackendBaseUrl,
  getCloudSyncCredentials, getDesktopDeviceMeta, unwrapSecretWithRecoveryKey, wrapSecretWithRecoveryKey } from './backend-client'

type Method = 'email' | 'totp' | 'key'
type Pending = { ticket: string, operation: string, syncSecretWrap: string, recoveryKey?: string }
const slot = (email: string, kind: string) => `fingrow:recovery:v2:${email}:${kind}`

async function call(action: string, email: string, data: Record<string, unknown>, token?: string) {
  const res = await fetch(`${getBackendBaseUrl()}/v1/auth/vault-recovery/${action}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: 'Bearer ' + token } : {}) },
    body: JSON.stringify({ ...data, email, ...getDesktopDeviceMeta() }), signal: AbortSignal.timeout(15000),
  })
  const result = await res.json()
  if (!res.ok) throw new Error(result.error || 'Recovery request failed.')
  return result
}

export async function seal(password: string, email: string, purpose: string, value: unknown) {
  const salt = btoa(String.fromCharCode(...crypto.getRandomValues(new Uint8Array(16))))
  const envelope = await encryptSyncSnapshot(value, await deriveSyncKey(password, salt), purpose + ':' + email)
  return JSON.stringify({ salt, envelope })
}

async function open(password: string, email: string, purpose: string, wrapped: string) {
  const { salt, envelope } = JSON.parse(wrapped)
  return decryptSyncSnapshot(envelope, await deriveSyncKey(password, salt), purpose + ':' + email)
}

export async function syncSecret(email: string, password: string, wrap = localStorage.getItem(slot(email, 'sync'))) {
  return wrap ? (await open(password, email, 'credential', wrap)).secret as string : password
}

export function cacheSyncWrap(email: string, wrap?: string) {
  if (wrap) localStorage.setItem(slot(email, 'sync'), wrap)
  else localStorage.removeItem(slot(email, 'sync'))
}

export async function enrollRecovery(email: string, password: string, token: string, recoveryKey?: string) {
  const material = await call('enroll', email, { password }, token)
  cacheSyncWrap(email, material.syncSecretWrap)
  localStorage.setItem(slot(email, 'device'), await wrapSecretWithRecoveryKey(password, material.deviceKey, email))
  if (recoveryKey) {
    const wrapped = await wrapSecretWithRecoveryKey(JSON.stringify({ password, ticket: material.ticket }), recoveryKey, email)
    localStorage.setItem(slot(email, 'key'), wrapped)
  }
}

async function finish(email: string, password: string, pending: Pending) {
  const result = await call('commit', email, { ticket: pending.ticket, operation: pending.operation,
    syncSecretWrap: pending.syncSecretWrap, newPassword: password })
  localStorage.setItem(slot(email, 'device'), await wrapSecretWithRecoveryKey(password, result.deviceKey, email))
  if (pending.recoveryKey) {
    localStorage.setItem(slot(email, 'key'), await wrapSecretWithRecoveryKey(
      JSON.stringify({ password, ticket: result.ticket }), pending.recoveryKey, email))
  } else localStorage.removeItem(slot(email, 'key'))
  localStorage.setItem(slot(email, 'reauth'), '1')
  localStorage.removeItem(slot(email, 'pending'))
}

export function hasPendingRecovery(email: string): boolean {
  return Boolean(localStorage.getItem(slot(email, 'pending')))
}

export async function resumeRecovery(email: string, password: string) {
  const raw = localStorage.getItem(slot(email, 'pending'))
  if (raw) {
    const pending = await open(password, email, 'pending', raw) as Pending
    cacheSyncWrap(email, pending.syncSecretWrap)
    await finish(email, password, pending)
  }
  return Boolean(raw)
}

export async function resetVault(email: string, method: Method, code: string, challengeId: string, password: string) {
  if (password.length < 8 || password.length > 128) throw new Error('Use a password of 8 to 128 characters.')
  const wrapped = localStorage.getItem(slot(email, method === 'key' ? 'key' : 'device'))
  if (!wrapped) throw new Error('Use a device enrolled for this recovery method. Enable recovery in Settings after signing in.')
  let old: string, ticket: string
  if (method === 'key') {
    const backup = JSON.parse(await unwrapSecretWithRecoveryKey(wrapped, code, email))
    old = backup.password
    ticket = backup.ticket
  } else {
    const material = await call('verify', email, { code, challengeId, method })
    old = await unwrapSecretWithRecoveryKey(wrapped, material.deviceKey, email)
    ticket = material.ticket
  }
  if (old === password) throw new Error('Choose a different password.')
  await desktopStore.unlockVault({ email, password: old, remember: true, importLegacy: false })
  try {
    const secret = await syncSecret(email, old)
    const syncSecretWrap = await seal(password, email, 'credential', { secret })
    const pending: Pending = { operation: crypto.randomUUID(), ticket, syncSecretWrap,
      ...(method === 'key' ? { recoveryKey: code } : {}) }
    const record = await seal(password, email, 'pending', pending)
    localStorage.setItem(slot(email, 'pending'), record)
    await desktopStore.rekeyVault(old, password)
    cacheSyncWrap(email, syncSecretWrap)

    await finish(email, password, pending).catch(() => {})
  } finally { desktopStore.lock() }
}

export function markRecoveryReconnected(email: string) {
  localStorage.removeItem(slot(email, 'reauth'))
}

export function hasLocalRecoveryKey(email: string) {
  return Boolean(localStorage.getItem(slot(email.trim().toLowerCase(), 'key')))
}

export function clearRecoveryEnrollment(email: string) {
  for (const kind of ['key', 'device']) localStorage.removeItem(slot(email, kind))
}

export async function afterLocalUnlock(email: string, password: string) {
  const pending = localStorage.getItem(slot(email, 'pending'))
  if (pending) return resumeRecovery(email, password)
  if (localStorage.getItem(slot(email, 'reauth'))) return true
  else if (!localStorage.getItem(slot(email, 'device'))) {
    const creds = getCloudSyncCredentials()
    if (creds?.email === email) await enrollRecovery(email, password, creds.accessToken)
  }
}
