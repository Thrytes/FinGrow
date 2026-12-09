

import { desktopStore, type DesktopVaultState } from './desktop-store'
import {
  exportDesktopDataset,
  importDesktopDataset,
  mergeSyncDatasets,
  stableDataset,
  type SyncDataset,
} from './sync/sync-protocol'

export const DEFAULT_BACKEND_URL = 'https://fingrow-backend-thrytes.vercel.app'
const ALLOWED_BACKEND_ORIGINS = new Set([
  'https://fingrow-backend-thrytes.vercel.app',
])

if (typeof window !== 'undefined') {
  window.addEventListener('fingrow:vault-locked', () => clearCloudSyncCredentials())
}

export type BackendHealthStatus = {
  ok: boolean
  service?: string
  storage?: string
  smtpConfigured?: boolean
  url: string
  error?: string
}

export type LinkedCloudAccount = {
  linked: boolean
  email: string
  backendUrl: string
  accessToken?: string
  linkedAt: string
}

export type CloudSyncCredentials = {
  accessToken: string
  userId: string
  email: string
  profileId: string
  syncSalt: string
  revision: number

  baseline?: SyncDataset | null
}

export type EncryptedSnapshotEnvelope = {
  formatVersion: 1
  iv: string
  ciphertext: string
}

export function getBackendBaseUrl(): string {
  if (typeof window !== 'undefined') {
    const runtime = window as unknown as { __FINGROW_BACKEND_URL__?: string }
    const configured = runtime.__FINGROW_BACKEND_URL__?.trim()
    if (configured) {
      const safe = sanitizeBaseUrl(configured, false)
      if (safe) return safe
    }
    try {
      const saved = localStorage.getItem('fingrow_backend_url')?.trim()
      if (saved) {
        const safe = sanitizeBaseUrl(saved, false)
        if (safe) return safe
      }
    } catch {

    }
  }

  if (typeof process !== 'undefined') {
    const envUrl = process.env.FINGROW_BACKEND_URL || process.env.NEXT_PUBLIC_FINGROW_BACKEND_URL
    if (envUrl?.trim()) {

      const safe = sanitizeBaseUrl(envUrl.trim(), true)
      if (safe) return safe
    }
  }

  return DEFAULT_BACKEND_URL
}

function sanitizeBaseUrl(url: string, allowConfiguredHttpsOrigin: boolean): string | null {
  try {
    const parsed = new URL(url)
    const host = parsed.hostname.toLowerCase()
    const isLoopback = host === 'localhost' || host === '127.0.0.1' || host === '[::1]'
    if (parsed.protocol !== 'https:' && !(parsed.protocol === 'http:' && isLoopback)) return null
    if (!isLoopback && !allowConfiguredHttpsOrigin && !ALLOWED_BACKEND_ORIGINS.has(parsed.origin)) return null
    let path = parsed.pathname
    while (path.endsWith('/')) path = path.slice(0, -1)
    return `${parsed.origin}${path === '/' ? '' : path}`
  } catch {
    return null
  }
}

export async function checkBackendHealth(): Promise<BackendHealthStatus> {
  const url = getBackendBaseUrl()
  try {
    const response = await fetch(`${url}/health`, {
      method: 'GET',
      headers: { Accept: 'application/json' },
      cache: 'no-store',
    })
    if (!response.ok) {
      return {
        ok: false,
        url,
        error: `Backend responded with HTTP ${response.status}`,
      }
    }
    const data = await response.json().catch(() => ({}))
    return {
      ok: Boolean(data.ok),
      service: typeof data.service === 'string' ? data.service : 'fingrow-backend',
      storage: typeof data.storage === 'string' ? data.storage : 'connected',
      smtpConfigured: Boolean(data.smtpConfigured),
      url,
    }
  } catch (error) {
    return {
      ok: false,
      url,
      error: error instanceof Error ? error.message : 'Failed to connect to backend',
    }
  }
}

export function getLinkedCloudAccount(): LinkedCloudAccount | null {
  if (typeof localStorage === 'undefined') return null
  try {
    const raw = localStorage.getItem('fingrow_cloud_sync')
    if (!raw) return null
    return JSON.parse(raw) as LinkedCloudAccount
  } catch {
    return null
  }
}

export function setLinkedCloudAccount(account: LinkedCloudAccount): void {
  if (typeof localStorage === 'undefined') return
  try {
    const { accessToken: _omitted, ...safeMetadata } = account
    localStorage.setItem('fingrow_cloud_sync', JSON.stringify(safeMetadata))
  } catch {

  }
}

let volatileCloudCredentials: CloudSyncCredentials | null = null

export function clearCloudSyncCredentials(): void {
  volatileCloudCredentials = null
  clearVolatileSyncKeys()
  if (typeof localStorage === 'undefined') return
  try {

    localStorage.removeItem('fingrow_cloud_credentials')
    localStorage.removeItem('fingrow_backend_url')
  } catch {

  }
}

export type SyncStatusState = {
  state: 'idle' | 'syncing' | 'ok' | 'error'
  message?: string
  revision?: number
  syncedAt?: string
}

let currentSyncStatus: SyncStatusState = { state: 'idle' }

export function getSyncStatus(): SyncStatusState {
  return { ...currentSyncStatus }
}

function emitSyncStatus(next: SyncStatusState): void {
  currentSyncStatus = { ...next }
  if (typeof window !== 'undefined') {
    window.dispatchEvent(new CustomEvent('fingrow:sync-status', { detail: currentSyncStatus }))
  }
}

export function getDesktopDeviceMeta(): {
  deviceId: string
  deviceName: string
  platform: 'desktop'
} {
  let deviceId = 'desktop-local'
  if (typeof localStorage !== 'undefined') {
    try {
      const existing = localStorage.getItem('fingrow_device_id')?.trim()
      if (existing) {
        deviceId = existing
      } else {
        deviceId = typeof crypto !== 'undefined' && crypto.randomUUID
          ? crypto.randomUUID()
          : `desk-${Date.now()}`
        localStorage.setItem('fingrow_device_id', deviceId)
      }
    } catch {

    }
  }
  const platformName = typeof navigator !== 'undefined' && navigator.platform
    ? navigator.platform
    : 'Desktop'
  return {
    deviceId,
    deviceName: `FinGrow Desktop (${platformName})`,
    platform: 'desktop',
  }
}

export function clearLinkedCloudAccount(): void {
  clearCloudSyncCredentials()
  if (desktopStore.isUnlocked()) {
    void desktopStore.mutate((draft) => {
      draft.cloudSession = null
      draft.syncState = undefined
    }).catch(() => {})
  }
  if (typeof localStorage === 'undefined') return
  try {
    localStorage.removeItem('fingrow_cloud_sync')
  } catch {

  }
}

export function saveCloudSyncCredentials(creds: CloudSyncCredentials): void {
  volatileCloudCredentials = { ...creds }
  if (desktopStore.isUnlocked()) {
    void desktopStore.mutate((draft) => {
      draft.cloudSession = {
        accessToken: creds.accessToken,
        userId: creds.userId,
        email: creds.email,
        profileId: creds.profileId,
        syncSalt: creds.syncSalt,
        deviceId: getDesktopDeviceMeta().deviceId,
      }
      if (creds.baseline !== undefined) {
        draft.syncState = {
          ...(draft.syncState ?? {}),
          baseline: creds.baseline,
          revision: creds.revision,
        }
      }
    }).catch(() => {})
  }
  if (typeof localStorage !== 'undefined') {
    try { localStorage.removeItem('fingrow_cloud_credentials') } catch {  }
  }
}

export function getCloudSyncCredentials(): CloudSyncCredentials | null {
  if (volatileCloudCredentials) return volatileCloudCredentials
  const unlocked = desktopStore.getUnlockedState()
  if (unlocked?.cloudSession?.accessToken && unlocked.cloudSession.profileId) {
    volatileCloudCredentials = {
      accessToken: unlocked.cloudSession.accessToken,
      userId: unlocked.cloudSession.userId,
      email: unlocked.cloudSession.email,
      profileId: unlocked.cloudSession.profileId,
      syncSalt: unlocked.cloudSession.syncSalt,
      revision: Number(unlocked.syncState?.revision ?? 0),
      baseline: (unlocked.syncState?.baseline as SyncDataset | null | undefined) ?? null,
    }
    return volatileCloudCredentials
  }
  if (typeof localStorage === 'undefined') return null
  try {
    const raw = localStorage.getItem('fingrow_cloud_credentials')
    if (!raw) return null

    localStorage.removeItem('fingrow_cloud_credentials')
    const parsed = JSON.parse(raw) as CloudSyncCredentials & { password?: string }
    if (!parsed?.accessToken || !parsed?.profileId || !parsed?.syncSalt) return null
    const { password: _legacyPassword, ...safe } = parsed
    volatileCloudCredentials = { ...safe, baseline: null }
    return volatileCloudCredentials
  } catch {
    return null
  }
}

function bufferToBase64(bytes: Uint8Array): string {
  let binary = ''
  for (let i = 0; i < bytes.length; i++) {
    binary += String.fromCharCode(bytes[i])
  }
  return btoa(binary)
}

function base64ToBuffer(base64: string): Uint8Array {
  const binary = atob(base64)
  const bytes = new Uint8Array(binary.length)
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i)
  }
  return bytes
}

export async function deriveSyncKey(password: string, syncSaltBase64: string): Promise<CryptoKey> {
  const salt = base64ToBuffer(syncSaltBase64)
  const baseKey = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(password),
    'PBKDF2',
    false,
    ['deriveKey'],
  )
  return crypto.subtle.deriveKey(
    { name: 'PBKDF2', salt: salt as BufferSource, iterations: 600_000, hash: 'SHA-256' },
    baseKey,
    { name: 'AES-GCM', length: 256 },
    false,
    ['encrypt', 'decrypt'],
  )
}

export async function encryptSyncSnapshot(
  dataset: unknown,
  syncKey: CryptoKey,
  profileId: string,
): Promise<EncryptedSnapshotEnvelope> {
  const iv = crypto.getRandomValues(new Uint8Array(12))
  const aad = new TextEncoder().encode(`FinGrow:sync:v1:${profileId}`)
  const plaintext = new TextEncoder().encode(JSON.stringify(dataset))
  const encrypted = await crypto.subtle.encrypt(
    { name: 'AES-GCM', iv, additionalData: aad },
    syncKey,
    plaintext,
  )
  return {
    formatVersion: 1,
    iv: bufferToBase64(iv),
    ciphertext: bufferToBase64(new Uint8Array(encrypted)),
  }
}

export async function decryptSyncSnapshot(
  envelope: EncryptedSnapshotEnvelope,
  syncKey: CryptoKey,
  profileId: string,
): Promise<any> {
  if (envelope.formatVersion !== 1) {
    throw new Error('Unsupported envelope version')
  }
  const iv = base64ToBuffer(envelope.iv)
  const ciphertext = base64ToBuffer(envelope.ciphertext)
  const aad = new TextEncoder().encode(`FinGrow:sync:v1:${profileId}`)
  const decrypted = await crypto.subtle.decrypt(
    { name: 'AES-GCM', iv: iv as BufferSource, additionalData: aad as BufferSource },
    syncKey,
    ciphertext as BufferSource,
  )
  return JSON.parse(new TextDecoder().decode(decrypted))
}

let syncInProgress = false
const volatileSyncKeys = new Map<string, CryptoKey>()
let syncKeyGeneration = 0

export async function unlockSyncKey(
  password: string,
  syncSalt: string,
  profileId: string,
): Promise<void> {
  if (!password || !syncSalt || !profileId) return
  const generation = syncKeyGeneration
  const key = await deriveSyncKey(password, syncSalt)
  if (generation === syncKeyGeneration) volatileSyncKeys.set(profileId, key)
}

export function clearVolatileSyncKeys(): void {
  syncKeyGeneration++
  volatileSyncKeys.clear()
}

export function vaultStateToSyncDataset(state: DesktopVaultState): SyncDataset {
  return exportDesktopDataset(state)
}

function timeoutSignal(ms: number): AbortSignal | undefined {
  return typeof AbortSignal !== 'undefined' && typeof AbortSignal.timeout === 'function'
    ? AbortSignal.timeout(ms)
    : undefined
}

function cloneDataset(dataset: SyncDataset): SyncDataset {
  return JSON.parse(JSON.stringify(dataset)) as SyncDataset
}

export async function triggerAutoSync(): Promise<boolean> {
  if (syncInProgress) return false
  if (typeof navigator !== 'undefined' && !navigator.onLine) {
    emitSyncStatus({ state: 'idle', message: 'Offline — changes stored encrypted locally.' })
    return false
  }

  let creds = getCloudSyncCredentials()
  if (!creds?.accessToken || !creds.profileId || !creds.syncSalt) return false
  const syncKey = volatileSyncKeys.get(creds.profileId)
  if (!syncKey) return false

  syncInProgress = true
  emitSyncStatus({ state: 'syncing', revision: creds.revision, message: 'Syncing encrypted vault…' })
  try {
    const snapshotUrl = `${getBackendBaseUrl()}/v1/profiles/${encodeURIComponent(creds.profileId)}/snapshot`
    const unlockedSnapshot = desktopStore.getUnlockedState()
    let baseline: SyncDataset | null =
      (unlockedSnapshot?.syncState?.baseline as SyncDataset | null | undefined) ??
      creds.baseline ??
      null
    let refreshedOnce = false

    for (let attempt = 0; attempt < 4; attempt += 1) {
      const getHeaders = { Authorization: `Bearer ${creds.accessToken}`, Accept: 'application/json' }
      const getRes = await fetch(snapshotUrl, {
        method: 'GET', headers: getHeaders, cache: 'no-store', signal: timeoutSignal(15_000),
      })
      if (getRes.status === 401 || getRes.status === 403) {
        if (!refreshedOnce) {
          refreshedOnce = true
          const refreshed = await refreshTokenOnBackend()
          if (refreshed.ok) {
            creds = getCloudSyncCredentials() ?? creds
            continue
          }
        }
        emitSyncStatus({ state: 'error', message: 'Cloud session expired. Sign in again to resume sync.' })
        clearCloudSyncCredentials()
        return false
      }
      if (!getRes.ok) {
        emitSyncStatus({ state: 'error', message: `Sync server returned HTTP ${getRes.status}.` })
        return false
      }

      const remoteInfo = await getRes.json()
      const revision = Number(remoteInfo.revision || 0)
      let remoteDataset: SyncDataset | null = null
      if (remoteInfo.envelope && typeof remoteInfo.envelope === 'object') {
        try {
          remoteDataset = await decryptSyncSnapshot(remoteInfo.envelope, syncKey, creds.profileId) as SyncDataset
        } catch (error) {
          console.error('[FinGrow Sync] Remote snapshot decryption failed. Sync halted to prevent data loss.', error)
          emitSyncStatus({ state: 'error', message: 'Could not decrypt remote snapshot. Check master password.' })
          return false
        }
        if (!remoteDataset || typeof remoteDataset !== 'object' || !remoteDataset.collections) {
          console.error('[FinGrow Sync] Remote snapshot has an invalid dataset shape. Sync halted.')
          emitSyncStatus({ state: 'error', message: 'Remote snapshot format is invalid.' })
          return false
        }
        const remoteUser = remoteDataset.collections.users?.[0]
        if (remoteUser && String(remoteUser.email ?? '').toLowerCase() !== creds.email.toLowerCase()) {
          console.error('[FinGrow Sync] Remote snapshot belongs to a different account. Sync halted.')
          emitSyncStatus({ state: 'error', message: 'Remote snapshot belongs to a different account.' })
          return false
        }
      }

      const localState = desktopStore.getUnlockedState()
      if (!localState) return false
      const localDataset = exportDesktopDataset(localState)
      const merged = mergeSyncDatasets(baseline, localDataset, remoteDataset)

      const nowIso = new Date().toISOString()
      const persistSyncMeta = async (rev: number, base: SyncDataset) => {
        await desktopStore.mutate((draft) => {
          draft.syncState = {
            baseline: cloneDataset(base),
            revision: rev,
            tombstones: {},
            lastSyncedAt: nowIso,
            lastError: null,
          }
          if (draft.cloudSession) {
            draft.cloudSession.accessToken = creds!.accessToken
          }
        })
      }

      if (stableDataset(merged) !== stableDataset(localDataset)) {
        await desktopStore.mutate((draft) => {
          importDesktopDataset(draft, merged)
        })
      }

      const currentState = desktopStore.getUnlockedState()
      if (!currentState) return false
      const datasetToUpload = exportDesktopDataset(currentState)

      if (remoteDataset && stableDataset(datasetToUpload) === stableDataset(remoteDataset)) {
        creds.revision = revision
        creds.baseline = cloneDataset(datasetToUpload)
        await persistSyncMeta(revision, datasetToUpload)
        await syncOutOfSnapshotDocuments(creds, syncKey)
        emitSyncStatus({ state: 'ok', revision, syncedAt: nowIso })
        return true
      }

      const envelope = await encryptSyncSnapshot(datasetToUpload, syncKey, creds.profileId)
      const putRes = await fetch(snapshotUrl, {
        method: 'PUT',
        headers: { Authorization: `Bearer ${creds.accessToken}`, 'Content-Type': 'application/json' },
        body: JSON.stringify({ expectedRevision: revision, envelope }),
        signal: timeoutSignal(20_000),
      })
      if (putRes.ok) {
        const saved = await putRes.json().catch(() => ({}))
        const nextRev = Number(saved.revision ?? revision + 1)
        creds.revision = nextRev
        creds.baseline = cloneDataset(datasetToUpload)
        await persistSyncMeta(nextRev, datasetToUpload)
        await syncOutOfSnapshotDocuments(creds, syncKey)
        emitSyncStatus({ state: 'ok', revision: nextRev, syncedAt: nowIso })
        return true
      }
      if (putRes.status === 401 || putRes.status === 403) {
        emitSyncStatus({ state: 'error', message: 'Cloud session rejected the upload. Sign in again.' })
        clearCloudSyncCredentials()
        return false
      }
      if (putRes.status !== 409) {
        emitSyncStatus({ state: 'error', message: `Snapshot upload failed (HTTP ${putRes.status}).` })
        return false
      }
      baseline = creds.baseline ?? baseline
    }
    emitSyncStatus({ state: 'error', message: 'Sync conflict persisted after 4 retries. Will retry automatically.' })
    return false
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Sync network error.'
    emitSyncStatus({ state: 'error', message: msg })
    return false
  } finally {
    syncInProgress = false
  }
}

async function syncOutOfSnapshotDocuments(
  creds: CloudSyncCredentials,
  syncKey: CryptoKey,
): Promise<void> {
  const current = desktopStore.getUnlockedState()
  if (!current) return

  for (const doc of current.documents) {
    if (!doc.fileData || doc.syncedAt || String(doc.profile) !== creds.profileId) continue
    try {
      const docEnvelope = await encryptSyncSnapshot(
        {
          id: doc.id,
          title: doc.title,
          category: doc.category,
          fileName: doc.fileName,
          mimeType: doc.mimeType,
          fileSize: doc.fileSize,
          renewalAt: doc.renewalAt ?? null,
          fileData: doc.fileData,
        },
        syncKey,
        creds.profileId,
      )
      const res = await fetch(
        `${getBackendBaseUrl()}/v1/profiles/${encodeURIComponent(creds.profileId)}/documents`,
        {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${creds.accessToken}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            id: doc.id,
            title: doc.title,
            category: doc.category,
            fileName: doc.fileName,
            mimeType: doc.mimeType,
            fileSize: doc.fileSize,
            encryptedEnvelope: docEnvelope,
          }),
          signal: timeoutSignal(20_000),
        },
      )
      if (res.ok) {
        const syncedNow = new Date().toISOString()
        await desktopStore.mutate((draft) => {
          const match = draft.documents.find((d) => String(d.id) === String(doc.id))
          if (match) match.syncedAt = syncedNow
        })
      }
    } catch {

    }
  }

  try {
    const remoteList = await listProfileDocumentsOnBackend(creds.profileId)
    if (!remoteList.ok || !remoteList.documents?.length) return
    const remoteIds = new Set(remoteList.documents.map((d) => String(d.id)))
    const latest = desktopStore.getUnlockedState()
    if (!latest) return
    for (const doc of latest.documents) {
      if (doc.fileData || doc.localPruned || !remoteIds.has(String(doc.id))) continue
      const dl = await downloadProfileDocumentOnBackend(creds.profileId, String(doc.id))
      if (!dl.ok) continue
      let fileData = ''
      if (dl.encryptedEnvelope) {
        const decrypted = await decryptSyncSnapshot(dl.encryptedEnvelope, syncKey, creds.profileId)
        fileData = typeof decrypted?.fileData === 'string' ? decrypted.fileData : ''
      } else if (typeof dl.base64Content === 'string') {
        fileData = dl.base64Content
      }
      if (fileData) {
        await desktopStore.mutate((draft) => {
          const match = draft.documents.find((d) => String(d.id) === String(doc.id))
          if (match) {
            match.fileData = fileData
            match.syncedAt = match.syncedAt ?? new Date().toISOString()
          }
        })
      }
    }
  } catch {

  }
}
export type AiInsightItem = {
  title: string
  summary: string
  tone: 'positive' | 'neutral' | 'warning'
}

function bytesToBase64(bytes: Uint8Array): string {
  const chunkSize = 0x8000
  let binary = ''
  for (let i = 0; i < bytes.length; i += chunkSize) {
    binary += String.fromCharCode(...bytes.subarray(i, i + chunkSize))
  }
  return btoa(binary)
}

export async function scanDocumentOnBackend(input: {
  fileName: string
  mimeType: string
  bytes: Uint8Array
  extractReceipt?: boolean
}): Promise<{ ok: boolean; safe?: boolean; sha256?: string; error?: string }> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) {
    return { ok: false, error: 'Sign in with a cloud-synced account to scan and upload documents.' }
  }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/documents/scan`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${creds.accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        fileName: input.fileName,
        mimeType: input.mimeType,
        sizeBytes: input.bytes.byteLength,
        base64Content: bytesToBase64(input.bytes),
        extractReceipt: Boolean(input.extractReceipt),
      }),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok || !data?.safe) {
      return {
        ok: false,
        safe: false,
        error: typeof data?.error === 'string' ? data.error : 'Document failed security scan.',
      }
    }
    return { ok: true, safe: true, sha256: data.sha256 }
  } catch {
    return { ok: false, error: 'Backend scan unavailable while offline.' }
  }
}

export async function fetchAiInsightsFromBackend(metrics: {
  currency: string
  totalBalanceMinor: number
  monthlyIncomeMinor: number
  monthlyExpenseMinor: number
  overdueMinor: number
  accountCount: number
  cardCount: number
  topCategories: Array<{ category: string; amountMinor: number }>
}): Promise<{ ok: boolean; source?: string; insights?: AiInsightItem[]; error?: string }> {
  const creds = getCloudSyncCredentials()
  try {
    const headers: Record<string, string> = { 'Content-Type': 'application/json' }
    if (creds?.accessToken) headers.Authorization = `Bearer ${creds.accessToken}`
    const res = await fetch(`${getBackendBaseUrl()}/v1/insights/ai`, {
      method: 'POST',
      headers,
      body: JSON.stringify(metrics),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return {
        ok: false,
        error: typeof data?.error === 'string' ? data.error : 'Unable to generate AI insights.',
      }
    }
    return { ok: true, source: data.source, insights: data.insights || [] }
  } catch {
    return { ok: false, error: 'AI insights require an active internet connection.' }
  }
}

export type MarketSearchResult = {
  symbol: string
  name: string
  assetType: 'stock' | 'mf' | 'etf' | 'gold' | 'silver' | 'crypto' | 'reit' | 'bond' | 'cash'
  exchange: string
  marketRegion?: string
  currency: string
  schemeCode?: string
}

export type MarketQuoteResult = {
  symbol: string
  priceMinor: number
  previousCloseMinor: number
  changePct: number
  currency: string
  quoteType: 'live' | 'eod'
  effectiveAt: string
  source: string
}

export async function searchMarketOnBackend(
  query: string,
  kind: 'all' | 'stock' | 'mf' | 'etf' | 'gold' | 'silver' | 'crypto' | 'reit' | 'bond' | 'cash' = 'all',
  market: 'all' | 'india' | 'us' = 'all',
): Promise<{ ok: boolean; results?: MarketSearchResult[]; error?: string }> {
  const creds = getCloudSyncCredentials()
  try {
    const headers: Record<string, string> = {}
    if (creds?.accessToken) headers.Authorization = `Bearer ${creds.accessToken}`
    const res = await fetch(
      `${getBackendBaseUrl()}/v1/market/search?q=${encodeURIComponent(query)}&kind=${encodeURIComponent(kind)}&market=${encodeURIComponent(market)}`,
      { headers },
    )
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return { ok: false, error: data?.error || 'Market search failed.' }
    }
    return { ok: true, results: data.results || [] }
  } catch {
    return { ok: false, error: 'Market search requires an active internet connection.' }
  }
}

export async function fetchMarketQuotesFromBackend(
  instruments: Array<{
    symbol: string
    exchange?: string
    assetType?: string
    schemeCode?: string
  }>,
): Promise<{
  ok: boolean
  fetchedAt?: string
  fxRates?: Record<string, number>
  metals?: { gold24kPer10gMinor: number; gold22kPer10gMinor: number; silverPer10gMinor: number }
  quotes?: Record<string, MarketQuoteResult>
  error?: string
}> {
  const creds = getCloudSyncCredentials()
  try {
    const headers: Record<string, string> = { 'Content-Type': 'application/json' }
    if (creds?.accessToken) headers.Authorization = `Bearer ${creds.accessToken}`
    const res = await fetch(`${getBackendBaseUrl()}/v1/market/quotes`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ instruments }),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return { ok: false, error: data?.error || 'Quote refresh failed.' }
    }
    return {
      ok: true,
      fetchedAt: data.fetchedAt,
      fxRates: data.fxRates,
      metals: data.metals,
      quotes: data.quotes || {},
    }
  } catch {
    return { ok: false, error: 'Live quote refresh requires an active internet connection.' }
  }
}

export type CardUrlAnalysisResult = {
  ok: boolean
  cardImageUrl?: string | null
  analysis?: {
    nickname?: string
    issuer?: string
    network?: 'visa' | 'mastercard' | 'rupay' | 'amex' | 'other'
    monthlyLimitInr?: number | null
    rewardRateSummary?: string
    rewardPointsPer100?: number | null
    rewardPointValue?: number | null
    rewardRules?: string
  }
  error?: string
}

export async function analyzeCardUrlOnBackend(input: {
  url: string
  nickname?: string
  issuer?: string
}): Promise<CardUrlAnalysisResult> {
  try {
    const creds = getCloudSyncCredentials()
    const headers: Record<string, string> = { 'Content-Type': 'application/json' }
    if (creds?.accessToken) {
      headers.Authorization = `Bearer ${creds.accessToken}`
    }
    const res = await fetch(`${getBackendBaseUrl()}/v1/cards/analyze-url`, {
      method: 'POST',
      headers,
      body: JSON.stringify(input),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return {
        ok: false,
        cardImageUrl: data?.cardImageUrl || null,
        error: data?.error || 'Unable to analyze card URL.',
      }
    }
    return {
      ok: true,
      cardImageUrl: data.cardImageUrl || null,
      analysis: data.analysis,
    }
  } catch {
    return { ok: false, error: 'Card URL analysis requires an active internet connection.' }
  }
}

export async function getTwoFactorStatusOnBackend(): Promise<{
  ok: boolean
  enabled?: boolean
  totpEnabled?: boolean
  emailOtpEnabled?: boolean
  remainingBackupCodes?: number
  error?: string
}> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in with a cloud-synced account first.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/2fa/status`, {
      headers: { Authorization: `Bearer ${creds.accessToken}` },
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) return { ok: false, error: data?.error || 'Unable to load 2FA status.' }
    return data
  } catch {
    return { ok: false, error: 'Unable to reach FinGrow backend.' }
  }
}

export async function setupTwoFactorOnBackend(): Promise<{
  ok: boolean
  secret?: string
  otpauthUri?: string
  backupCodes?: string[]
  error?: string
}> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in with a cloud-synced account first.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/2fa/setup`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${creds.accessToken}`, 'Content-Type': 'application/json' },
      body: '{}',
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) return { ok: false, error: data?.error || 'Unable to initialize 2FA setup.' }
    return data
  } catch {
    return { ok: false, error: 'Unable to reach FinGrow backend.' }
  }
}

export async function enableTwoFactorOnBackend(input: {
  secret?: string
  totpCode?: string
  emailOtpEnabled: boolean
  backupCodes: string[]
}): Promise<{ ok: boolean; enabled?: boolean; remainingBackupCodes?: number; error?: string }> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in with a cloud-synced account first.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/2fa/enable`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${creds.accessToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(input),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) return { ok: false, error: data?.error || 'Unable to enable 2FA.' }
    return data
  } catch {
    return { ok: false, error: 'Unable to reach FinGrow backend.' }
  }
}

export async function disableTwoFactorOnBackend(input: {
  twoFactorCode: string
  twoFactorChallengeId?: string
}): Promise<{ ok: boolean; error?: string }> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in with a cloud-synced account first.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/2fa/disable`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${creds.accessToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(input),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) return { ok: false, error: data?.error || 'Unable to disable 2FA.' }
    return data
  } catch {
    return { ok: false, error: 'Unable to reach FinGrow backend.' }
  }
}

export async function sendTwoFactorEmailOtpOnBackend(): Promise<{
  ok: boolean
  challengeId?: string
  error?: string
}> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in with a cloud-synced account first.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/2fa/send-email-otp`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${creds.accessToken}`, 'Content-Type': 'application/json' },
      body: '{}',
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) return { ok: false, error: data?.error || 'Unable to send 2FA Email OTP.' }
    return data
  } catch {
    return { ok: false, error: 'Unable to reach FinGrow backend.' }
  }
}

export async function regenerateBackupCodesOnBackend(input: {
  twoFactorCode: string
  twoFactorChallengeId?: string
}): Promise<{ ok: boolean; backupCodes?: string[]; error?: string }> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in with a cloud-synced account first.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/2fa/regenerate-backup-codes`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${creds.accessToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(input),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) return { ok: false, error: data?.error || 'Unable to regenerate backup codes.' }
    return data
  } catch {
    return { ok: false, error: 'Unable to reach FinGrow backend.' }
  }
}

export async function changePasswordOnBackend(input: {
  syncSecretWrap?: string
  currentPassword: string
  newPassword: string
  twoFactorCode?: string
  twoFactorChallengeId?: string
}): Promise<{ ok: boolean; twoFactorRequired?: boolean; error?: string }> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: true }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/password/change`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${creds.accessToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(input),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return {
        ok: false,
        twoFactorRequired: Boolean(data?.twoFactorRequired),
        error: data?.error || 'Unable to update password on backend.',
      }
    }
    return { ok: true }
  } catch {
    return { ok: false, error: 'Connect to the internet to update your synced account password.' }
  }
}

export async function importInvestmentReportOnBackend(input: {
  fileName: string
  mimeType: string
  reportType: 'cas' | 'broker' | 'holdings'
  bytes: Uint8Array
}): Promise<{
  ok: boolean
  holdings?: Array<Record<string, any>>
  transactions?: Array<Record<string, any>>
  warnings?: string[]
  error?: string
}> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) {
    return { ok: false, error: 'Sign in with a cloud-synced account to scan and import reports.' }
  }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/investments/import-report`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${creds.accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        fileName: input.fileName,
        mimeType: input.mimeType,
        reportType: input.reportType,
        base64Content: bytesToBase64(input.bytes),
      }),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return { ok: false, error: data?.error || 'Investment report import failed.' }
    }
    return {
      ok: true,
      holdings: data.holdings || [],
      transactions: data.transactions || [],
      warnings: data.warnings || [],
    }
  } catch {
    return { ok: false, error: 'Report upload & scanning requires an active internet connection.' }
  }
}

export type ChatAttachmentPayload = {
  id?: string
  title: string
  category?: string
  mimeType: string
  base64Content?: string
  summary?: string
}

export async function uploadProfileDocumentToBackend(input: {
  id: string
  profileId: string
  title: string
  category: string
  fileName: string
  mimeType: string
  bytes: Uint8Array
  extractedSummary?: string
}): Promise<{ ok: boolean; id?: string; error?: string }> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Not signed in to cloud sync.' }
  const targetProfile = creds.profileId || input.profileId
  try {
    const res = await fetch(
      `${getBackendBaseUrl()}/v1/profiles/${encodeURIComponent(targetProfile)}/documents`,
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${creds.accessToken}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          id: input.id,
          title: input.title,
          category: input.category,
          fileName: input.fileName,
          mimeType: input.mimeType,
          extractedSummary: input.extractedSummary || '',
          base64Content: bytesToBase64(input.bytes),
        }),
      },
    )
    const data = await res.json().catch(() => ({}))
    return res.ok && data?.ok ? { ok: true, id: data.id } : { ok: false, error: data?.error }
  } catch {
    return { ok: false, error: 'Unable to store document on backend.' }
  }
}

export async function deleteProfileDocumentOnBackend(profileId: string, docId: string): Promise<void> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return
  const targetProfile = creds.profileId || profileId
  try {
    await fetch(
      `${getBackendBaseUrl()}/v1/profiles/${encodeURIComponent(targetProfile)}/documents/${encodeURIComponent(docId)}`,
      {
        method: 'DELETE',
        headers: { Authorization: `Bearer ${creds.accessToken}` },
      },
    )
  } catch {}
}

export async function askAiInsightsOnBackend(input: {
  question: string
  history: Array<{ role: 'user' | 'assistant'; text: string }>
  summary: Record<string, any>
  attachedDocumentIds?: string[]
  attachedDocuments?: ChatAttachmentPayload[]
}): Promise<{ ok: boolean; reply?: string; source?: string; error?: string }> {
  const creds = getCloudSyncCredentials()
  try {
    const headers: Record<string, string> = { 'Content-Type': 'application/json' }
    if (creds?.accessToken) headers.Authorization = `Bearer ${creds.accessToken}`
    const res = await fetch(`${getBackendBaseUrl()}/v1/insights/chat`, {
      method: 'POST',
      headers,
      body: JSON.stringify(input),
      signal: AbortSignal.timeout(240000),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return { ok: false, error: data?.error || 'AI chat request failed.' }
    }
    return { ok: true, reply: data.reply, source: data.source }
  } catch {
    return { ok: false, error: 'FinGrow AI chat requires an active internet connection.' }
  }
}

export type DocumentAnalysisResult = {
  ok: boolean
  safe?: boolean
  modelUsed?: string
  detectedKind?: string
  accounts?: Array<Record<string, any>>
  transactions?: Array<Record<string, any>>
  holdings?: Array<Record<string, any>>
  investmentTransactions?: Array<Record<string, any>>
  error?: string
}

export async function analyzeDocumentOnBackend(input: {
  fileName: string
  mimeType: string
  docKind: string
  bytes: Uint8Array
}): Promise<DocumentAnalysisResult> {
  const creds = getCloudSyncCredentials()
  try {
    const headers: Record<string, string> = { 'Content-Type': 'application/json' }
    if (creds?.accessToken) headers.Authorization = `Bearer ${creds.accessToken}`
    const res = await fetch(`${getBackendBaseUrl()}/v1/documents/analyze`, {
      method: 'POST',
      headers,
      body: JSON.stringify({
        fileName: input.fileName,
        mimeType: input.mimeType,
        docKind: input.docKind,
        base64Content: bytesToBase64(input.bytes),
      }),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok || !data?.safe) {
      return {
        ok: false,
        safe: false,
        error: typeof data?.error === 'string' ? data.error : 'Document analysis failed.',
      }
    }
    return {
      ok: true,
      safe: true,
      modelUsed: data.modelUsed,
      detectedKind: data.detectedKind,
      accounts: data.accounts || [],
      transactions: data.transactions || [],
      holdings: data.holdings || [],
      investmentTransactions: data.investmentTransactions || [],
    }
  } catch {
    return { ok: false, error: 'Document analysis requires an active internet connection.' }
  }
}

export type BackendSessionInfo = {
  id: string
  deviceId: string | null
  deviceName: string
  platform: string
  createdAt: string
  lastUsedAt: string
  expiresAt: string
  current: boolean
}

export async function refreshTokenOnBackend(): Promise<{ ok: boolean; accessToken?: string; error?: string }> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Not signed in.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/refresh`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${creds.accessToken}` },
      signal: timeoutSignal(8_000),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || typeof data?.accessToken !== 'string') {
      return { ok: false, error: data?.error || 'Session refresh failed.' }
    }
    saveCloudSyncCredentials({ ...creds, accessToken: data.accessToken })
    return { ok: true, accessToken: data.accessToken }
  } catch {
    return { ok: false, error: 'Could not reach server to refresh session.' }
  }
}

export async function listSessionsOnBackend(): Promise<{
  ok: boolean
  sessions?: BackendSessionInfo[]
  error?: string
}> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in with a cloud account to view sessions.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/sessions?deviceId=${encodeURIComponent(getDesktopDeviceMeta().deviceId)}`, {
      headers: { Authorization: `Bearer ${creds.accessToken}`, Accept: 'application/json' },
      signal: timeoutSignal(8_000),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return { ok: false, error: data?.error || 'Could not load active sessions.' }
    }
    return { ok: true, sessions: Array.isArray(data.sessions) ? data.sessions : [] }
  } catch {
    return { ok: false, error: 'Internet connection required to view active sessions.' }
  }
}

export async function revokeSessionOnBackend(sessionId: string): Promise<{ ok: boolean; error?: string }> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in to revoke sessions.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/sessions/${encodeURIComponent(sessionId)}`, {
      method: 'DELETE',
      headers: { Authorization: `Bearer ${creds.accessToken}` },
      signal: timeoutSignal(8_000),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return { ok: false, error: data?.error || 'Unable to revoke session.' }
    }
    return { ok: true }
  } catch {
    return { ok: false, error: 'Internet connection required to revoke session.' }
  }
}

export function generateRecoveryKey(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(32))
  const hex = Array.from(bytes, (b) => b.toString(16).padStart(2, '0').toUpperCase()).join('')
  return hex.match(/.{1,4}/g)?.join('-') ?? hex
}

function normalizeRecoveryKeyBytes(recoveryKey: string): Uint8Array {
  const hex = recoveryKey.replace(/[^0-9a-fA-F]/g, '')
  if (hex.length !== 64) {
    throw new Error('Recovery key must contain 64 hex characters.')
  }
  const bytes = new Uint8Array(32)
  for (let i = 0; i < 32; i += 1) {
    bytes[i] = Number.parseInt(hex.slice(i * 2, i * 2 + 2), 16)
  }
  return bytes
}

export async function wrapSecretWithRecoveryKey(
  secret: string,
  recoveryKey: string,
  email: string,
): Promise<string> {
  const keyBytes = normalizeRecoveryKeyBytes(recoveryKey)
  const cryptoKey = await crypto.subtle.importKey('raw', keyBytes as BufferSource, 'AES-GCM', false, ['encrypt'])
  const iv = crypto.getRandomValues(new Uint8Array(12))
  const aad = new TextEncoder().encode(`FinGrow:recovery:v1:${email.trim().toLowerCase()}`)
  const encrypted = await crypto.subtle.encrypt(
    { name: 'AES-GCM', iv, additionalData: aad },
    cryptoKey,
    new TextEncoder().encode(JSON.stringify({ secret, createdAt: new Date().toISOString() })),
  )
  return JSON.stringify({
    formatVersion: 1,
    iv: bufferToBase64(iv),
    ciphertext: bufferToBase64(new Uint8Array(encrypted)),
  })
}

export async function unwrapSecretWithRecoveryKey(
  wrappedJson: string,
  recoveryKey: string,
  email: string,
): Promise<string> {
  const parsed = JSON.parse(wrappedJson) as EncryptedSnapshotEnvelope
  if (!parsed || parsed.formatVersion !== 1 || !parsed.iv || !parsed.ciphertext) {
    throw new Error('Invalid wrapped recovery payload.')
  }
  const keyBytes = normalizeRecoveryKeyBytes(recoveryKey)
  const cryptoKey = await crypto.subtle.importKey('raw', keyBytes as BufferSource, 'AES-GCM', false, ['decrypt'])
  const aad = new TextEncoder().encode(`FinGrow:recovery:v1:${email.trim().toLowerCase()}`)
  const decrypted = await crypto.subtle.decrypt(
    {
      name: 'AES-GCM',
      iv: base64ToBuffer(parsed.iv) as BufferSource,
      additionalData: aad as BufferSource,
    },
    cryptoKey,
    base64ToBuffer(parsed.ciphertext) as BufferSource,
  )
  const data = JSON.parse(new TextDecoder().decode(decrypted)) as { secret?: string }
  if (!data?.secret) throw new Error('Recovered secret is empty.')
  return data.secret
}

export async function getRecoveryKeyOnBackend(): Promise<{
  ok: boolean
  hasRecoveryKey?: boolean
  recoveryWrappedKey?: string | null
  error?: string
}> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in to check recovery key status.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/recovery-key`, {
      headers: { Authorization: `Bearer ${creds.accessToken}`, Accept: 'application/json' },
      signal: timeoutSignal(8_000),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return { ok: false, error: data?.error || 'Could not check recovery key status.' }
    }
    return {
      ok: true,
      hasRecoveryKey: Boolean(data.hasRecoveryKey),
      recoveryWrappedKey: data.recoveryWrappedKey || null,
    }
  } catch {
    return { ok: false, error: 'Connect to the internet to check recovery key status.' }
  }
}

export async function saveRecoveryKeyOnBackend(recoveryWrappedKey: string): Promise<{ ok: boolean; error?: string }> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in with a cloud account to store recovery key backup.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/recovery-key`, {
      method: 'PUT',
      headers: {
        Authorization: `Bearer ${creds.accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ recoveryWrappedKey }),
      signal: timeoutSignal(8_000),
    })
    const data = await res.json().catch(() => ({}))
    return res.ok && data?.ok ? { ok: true } : { ok: false, error: data?.error || 'Unable to save recovery key.' }
  } catch {
    return { ok: false, error: 'Connect to the internet to back up your recovery key.' }
  }
}

export async function requestRecoveryOtpOnBackend(email: string): Promise<{
  ok: boolean
  challengeId?: string
  error?: string
}> {
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/otp/request`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: email.trim().toLowerCase(), purpose: 'recovery' }),
      signal: timeoutSignal(10_000),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.challengeId) {
      return { ok: false, error: data?.error || 'Unable to send recovery OTP.' }
    }
    return { ok: true, challengeId: data.challengeId }
  } catch {
    return { ok: false, error: 'Connect to the internet to request a recovery OTP.' }
  }
}

export async function verifyRecoveryOtpOnBackend(input: {
  challengeId: string
  code: string
  newPassword: string
  twoFactorCode?: string
  twoFactorChallengeId?: string
  recoveryWrappedKey?: string
}): Promise<{
  ok: boolean
  twoFactorRequired?: boolean
  accessToken?: string
  user?: { id: string; email: string; fullName: string }
  profiles?: Array<{ id: string; name: string; kind: string; currency: string; syncSalt: string }>
  recoveryWrappedKey?: string | null
  error?: string
}> {
  try {
    const device = getDesktopDeviceMeta()
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/otp/verify`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        challengeId: input.challengeId,
        code: input.code,
        password: input.newPassword,
        twoFactorCode: input.twoFactorCode,
        twoFactorChallengeId: input.twoFactorChallengeId,
        recoveryWrappedKey: input.recoveryWrappedKey,
        ...device,
      }),
      signal: timeoutSignal(12_000),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || typeof data?.accessToken !== 'string') {
      return {
        ok: false,
        twoFactorRequired: Boolean(data?.twoFactorRequired),
        error: data?.error || 'Recovery verification failed.',
      }
    }
    return {
      ok: true,
      accessToken: data.accessToken,
      user: data.user,
      profiles: data.profiles || [],
      recoveryWrappedKey: data.recoveryWrappedKey || null,
    }
  } catch {
    return { ok: false, error: 'Connect to the internet to complete account recovery.' }
  }
}

export async function exportAccountDataOnBackend(): Promise<{
  ok: boolean
  exportData?: Record<string, unknown>
  error?: string
}> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Sign in with a cloud account to export cloud metadata.' }
  try {
    const res = await fetch(`${getBackendBaseUrl()}/v1/auth/export`, {
      headers: { Authorization: `Bearer ${creds.accessToken}`, Accept: 'application/json' },
      signal: timeoutSignal(10_000),
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok) return { ok: false, error: data?.error || 'Cloud export failed.' }
    return { ok: true, exportData: data }
  } catch {
    return { ok: false, error: 'Connect to the internet to export cloud account metadata.' }
  }
}

export async function listProfileDocumentsOnBackend(profileId: string): Promise<{
  ok: boolean
  documents?: Array<{
    id: string
    title: string
    category: string
    fileName: string
    mimeType: string
    sizeBytes: number
    hasEncryptedEnvelope?: boolean
    createdAt: string
  }>
  error?: string
}> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Not signed in.' }
  const target = creds.profileId || profileId
  try {
    const res = await fetch(
      `${getBackendBaseUrl()}/v1/profiles/${encodeURIComponent(target)}/documents`,
      {
        headers: { Authorization: `Bearer ${creds.accessToken}`, Accept: 'application/json' },
        signal: timeoutSignal(10_000),
      },
    )
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok) {
      return { ok: false, error: data?.error || 'Could not list profile documents.' }
    }
    return { ok: true, documents: Array.isArray(data.documents) ? data.documents : [] }
  } catch {
    return { ok: false, error: 'Unable to fetch cloud document list.' }
  }
}

export async function downloadProfileDocumentOnBackend(
  profileId: string,
  docId: string,
): Promise<{
  ok: boolean
  encryptedEnvelope?: EncryptedSnapshotEnvelope | null
  base64Content?: string | null
  mimeType?: string
  fileName?: string
  error?: string
}> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken) return { ok: false, error: 'Not signed in.' }
  const target = creds.profileId || profileId
  try {
    const res = await fetch(
      `${getBackendBaseUrl()}/v1/profiles/${encodeURIComponent(target)}/documents/${encodeURIComponent(docId)}`,
      {
        headers: { Authorization: `Bearer ${creds.accessToken}`, Accept: 'application/json' },
        signal: timeoutSignal(20_000),
      },
    )
    const data = await res.json().catch(() => ({}))
    if (!res.ok || !data?.ok || !data?.document) {
      return { ok: false, error: data?.error || 'Could not download document.' }
    }
    return {
      ok: true,
      encryptedEnvelope: data.document.encryptedEnvelope || null,
      base64Content: data.document.base64Content || null,
      mimeType: data.document.mimeType,
      fileName: data.document.fileName,
    }
  } catch {
    return { ok: false, error: 'Unable to download document.' }
  }
}

export async function decryptAndHydrateDocument(docId: string): Promise<{ ok: boolean; fileData?: string; error?: string }> {
  const creds = getCloudSyncCredentials()
  if (!creds?.accessToken || !creds.profileId) return { ok: false, error: 'Sign in to download cloud document.' }
  const syncKey = volatileSyncKeys.get(creds.profileId)
  if (!syncKey) return { ok: false, error: 'Unlock sync key to decrypt cloud document.' }
  const dl = await downloadProfileDocumentOnBackend(creds.profileId, docId)
  if (!dl.ok) return { ok: false, error: dl.error || 'Download failed.' }
  let fileData = ''
  if (dl.encryptedEnvelope) {
    const decrypted = await decryptSyncSnapshot(dl.encryptedEnvelope, syncKey, creds.profileId)
    fileData = typeof decrypted?.fileData === 'string' ? decrypted.fileData : ''
  } else if (typeof dl.base64Content === 'string') {
    fileData = dl.base64Content
  }
  if (!fileData) return { ok: false, error: 'Downloaded document had empty payload.' }
  await desktopStore.mutate((draft) => {
    const match = draft.documents.find((d) => String(d.id) === String(docId))
    if (match) {
      match.fileData = fileData
      match.syncedAt = match.syncedAt ?? new Date().toISOString()
      match.localPruned = false
    }
  })
  return { ok: true, fileData }
}
