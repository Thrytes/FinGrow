import { currencyDecimalDigits } from '@/lib/currencies'
import { afterLocalUnlock, cacheSyncWrap, clearRecoveryEnrollment, enrollRecovery, hasPendingRecovery, markRecoveryReconnected, resetVault, seal, syncSecret } from '@/lib/vault-recovery'
import {
  DesktopStoreError,
  MAX_DOCUMENT_BYTES,
  desktopStore,
  encodeDocumentBytes,
  type DesktopStoredDocument,
  type DesktopVaultState,
} from '../../lib/desktop-store'
import {
  analyzeDocumentOnBackend,
  changePasswordOnBackend,
  clearCloudSyncCredentials,
  clearLinkedCloudAccount,
  decryptAndHydrateDocument,
  deleteProfileDocumentOnBackend,
  exportAccountDataOnBackend,
  getBackendBaseUrl,
  getCloudSyncCredentials,
  getDesktopDeviceMeta,
  importInvestmentReportOnBackend,
  saveCloudSyncCredentials,
  fetchMarketQuotesFromBackend,
  setLinkedCloudAccount,
  triggerAutoSync,
  unlockSyncKey,
  uploadProfileDocumentToBackend,
  type ChatAttachmentPayload,
} from '../../lib/backend-client'
import type {
  FinGrowAccount,
  FinGrowCard,
  FinGrowPlan,
  FinGrowProfile,
  FinGrowSplitExpense,
  FinGrowTransaction,
} from './FinGrowApp'

export type AuthActionResult = {
  ok: boolean
  error?: string
  challengeId?: string
  twoFactorRequired?: boolean
  twoFactorChallengeId?: string
  emailOtpEnabled?: boolean
  docId?: string
  title?: string
  category?: string
  fileName?: string
  mimeType?: string
  docKind?: string
  metals?: {
    gold24kPer10gMinor: number
    gold22kPer10gMinor: number
    silverPer10gMinor: number
  }
  fxRates?: Record<string, number>
}

export type DocumentAccessActionResult = AuthActionResult & {
  dataUrl?: string
  downloadUrl?: string
  fileName?: string
  mimeType?: string
  mode?: 'preview' | 'download'
  previewUrl?: string
}

const validEmail = (email: string): boolean => {
  if (!email || email.length > 254 || /\s/.test(email)) return false
  const at = email.indexOf('@')
  if (at <= 0 || at !== email.lastIndexOf('@')) return false
  const domain = email.slice(at + 1)
  const dot = domain.indexOf('.')
  return dot > 0 && dot < domain.length - 1 && !domain.includes('..')
}
const moneyPattern = /^\d{1,13}(?:\.\d{1,2})?$/
const signedMoneyPattern = /^-?\d{1,13}(?:\.\d{1,2})?$/
const datePattern = /^\d{4}-\d{2}-\d{2}$/
const transactionTypes = ['expense', 'income', 'transfer'] as const
const transactionCategories = [
  'food',
  'transport',
  'groceries',
  'shopping',
  'housing',
  'health',
  'education',
  'entertainment',
  'utilities',
  'investment',
  'income',
  'transfer',
  'other',
] as const
const splitCategories = ['hotel', 'food', 'travel', 'shopping', 'entertainment', 'other'] as const
const documentCategories = [
  'insurance',
  'statement',
  'investment',
  'receipts',
  'receipt',
  'tax',
  'other',
] as const
const documentTypes = ['application/pdf', 'image/jpeg', 'image/png'] as const

const text = (value: FormDataEntryValue | null) => (typeof value === 'string' ? value.trim() : '')
const rawText = (value: FormDataEntryValue | null) => (typeof value === 'string' ? value : '')

class ActionValidationError extends Error {}

const invalid = (message: string): never => {
  throw new ActionValidationError(message)
}

function actionError(error: unknown, fallback: string): AuthActionResult {
  if (error instanceof ActionValidationError) return { ok: false, error: error.message }
  if (error instanceof DesktopStoreError) {
    if (error.code === 'VAULT_LOCKED' || error.code === 'NOT_INITIALIZED') {
      return { ok: false, error: 'Unlock the workspace before making changes.' }
    }
    if (error.code === 'ALREADY_EXISTS' || error.code === 'INVALID_CREDENTIALS') {
      return { ok: false, error: error.message }
    }
  }
  return { ok: false, error: fallback }
}

async function persistMutation(
  fallback: string,
  mutation: (draft: DesktopVaultState) => void | Promise<void>,
): Promise<AuthActionResult> {
  try {
    await desktopStore.mutate(mutation)
    return { ok: true }
  } catch (error) {
    return actionError(error, fallback)
  }
}

function booleanChoice(formData: FormData, names: string[], fallback: boolean): boolean {
  for (const name of names) {
    if (!formData.has(name)) continue
    return ['1', 'on', 'true', 'yes'].includes(text(formData.get(name)).toLowerCase())
  }
  return fallback
}

function rememberChoice(formData: FormData, email: string, fallback: boolean): boolean {
  if (formData.has('remember') || formData.has('rememberMe')) {
    return booleanChoice(formData, ['remember', 'rememberMe'], false)
  }
  return desktopStore.getRememberedUser()?.email === email || fallback
}

function importLegacyChoice(formData: FormData): boolean {
  return booleanChoice(formData, ['importLegacy'], true)
}

async function createLocalVault(
  formData: FormData,
  rememberByDefault: boolean,
): Promise<AuthActionResult> {
  const fullName = text(formData.get('fullName')).slice(0, 100)
  const email = text(formData.get('email')).toLowerCase()
  const password = rawText(formData.get('password'))
  if (fullName.length < 2) return { ok: false, error: 'Enter your full name.' }
  if (!validEmail(email)) return { ok: false, error: 'Enter a valid email address.' }
  if (password.length < 8 || password.length > 128) {
    return { ok: false, error: 'Use 8 to 128 characters for your password.' }
  }

  try {
    await desktopStore.createVault({
      fullName,
      email,
      password,
      remember: rememberChoice(formData, email, rememberByDefault),
      importLegacy: importLegacyChoice(formData),
    })
    return { ok: true }
  } catch (error) {
    return actionError(error, 'Unable to create the encrypted local vault.')
  }
}

export async function signUpAction(formData: FormData): Promise<AuthActionResult> {
  return requestSignUpOTPAction(formData)
}

export async function requestSignUpOTPAction(formData: FormData): Promise<AuthActionResult> {
  const fullName = text(formData.get('fullName')).slice(0, 100)
  const email = text(formData.get('email')).toLowerCase()
  const password = rawText(formData.get('password'))

  if (fullName.length < 2) return { ok: false, error: 'Enter your full name.' }
  if (!validEmail(email)) return { ok: false, error: 'Enter a valid email address.' }
  if (password.length < 8 || password.length > 128) {
    return { ok: false, error: 'Use 8 to 128 characters for your password.' }
  }

  const backendUrl = getBackendBaseUrl()
  try {
    const response = await fetch(`${backendUrl}/v1/auth/otp/request`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        email,
        fullName,
        purpose: 'account',
        currency: 'INR',
      }),
    })
    const data = await response.json().catch(() => ({}))
    if (!response.ok) {
      return {
        ok: false,
        error: typeof data.error === 'string' ? data.error : 'Unable to send a verification email.',
      }
    }
    return {
      ok: true,
      challengeId: data.challengeId,
    }
  } catch {
    return {
      ok: false,
      error: `Could not reach FinGrow server at ${backendUrl}. Connect to the internet and try again.`,
    }
  }
}

export async function resendSignUpOTPAction(
  email: string,
  fullName: string,
): Promise<AuthActionResult> {
  const cleanEmail = email.trim().toLowerCase()
  if (!validEmail(cleanEmail)) return { ok: false, error: 'Enter a valid email address.' }

  const backendUrl = getBackendBaseUrl()
  try {
    const response = await fetch(`${backendUrl}/v1/auth/otp/request`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        email: cleanEmail,
        fullName: fullName.trim() || cleanEmail.split('@')[0],
        purpose: 'account',
        currency: 'INR',
      }),
    })
    const data = await response.json().catch(() => ({}))
    if (!response.ok) {
      return {
        ok: false,
        error: typeof data.error === 'string' ? data.error : 'Unable to resend verification email.',
      }
    }
    return {
      ok: true,
      challengeId: data.challengeId,
    }
  } catch {
    return {
      ok: false,
      error: `Could not reach FinGrow server at ${backendUrl}. Connect to the internet and try again.`,
    }
  }
}

export async function verifySignUpOTPAction(
  challengeId: string,
  code: string,
  email: string,
  fullName: string,
  password: string,
): Promise<AuthActionResult> {
  const cleanEmail = email.trim().toLowerCase()
  const cleanCode = code.trim()
  if (!challengeId || cleanCode.length < 6) {
    return { ok: false, error: 'Enter the full 6-digit verification code.' }
  }

  const backendUrl = getBackendBaseUrl()
  let sessionData: any
  try {
    const response = await fetch(`${backendUrl}/v1/auth/otp/verify`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        challengeId,
        email: cleanEmail,
        code: cleanCode,
        password: password || undefined,
        fullName: fullName || undefined,
        ...getDesktopDeviceMeta(),
      }),
    })
    sessionData = await response.json().catch(() => ({}))
    if (!response.ok) {
      return {
        ok: false,
        error:
          typeof sessionData.error === 'string'
            ? sessionData.error
            : 'Invalid or expired verification code.',
      }
    }
  } catch {
    return {
      ok: false,
      error: `Could not reach FinGrow server at ${backendUrl}. Check your internet connection.`,
    }
  }

  try {
    await desktopStore.createVault({
      email: cleanEmail,
      fullName: sessionData.user?.fullName || fullName || cleanEmail.split('@')[0],
      password,
      remember: true,
      importLegacy: false,
      overwrite: false,
    })

    const activeProfile = sessionData.profiles?.[0]
    setLinkedCloudAccount({
      linked: true,
      email: cleanEmail,
      backendUrl,
      linkedAt: new Date().toISOString(),
    })

    if (sessionData.accessToken && activeProfile) {
      saveCloudSyncCredentials({
        accessToken: sessionData.accessToken,
        userId: sessionData.user?.id || '',
        email: cleanEmail,
        profileId: activeProfile.id,
        syncSalt: activeProfile.syncSalt,
        revision: 0,
      })
      void enrollRecovery(cleanEmail, password, sessionData.accessToken).catch(() => {})
      await unlockSyncKey(password, activeProfile.syncSalt, activeProfile.id)
    }

    return { ok: true }
  } catch (error) {
    return {
      ok: false,
      error: error instanceof Error ? error.message : 'Unable to create the encrypted local vault.',
    }
  }
}

export async function recordConsentAction(
  consents: {
    transactionalSms: boolean
    encryptedCloudSync: boolean
    localVault: boolean
    thirdPartyAI?: boolean
  },
  email?: string,
): Promise<AuthActionResult> {
  const backendUrl = getBackendBaseUrl()
  const syncCreds = getCloudSyncCredentials()
  const resolvedEmail = (email || syncCreds?.email || '').trim().toLowerCase()
  const consentRecord = {
    ...(resolvedEmail ? { email: resolvedEmail } : {}),
    version: '2026.11-v1',
    consents,
    consentedAt: new Date().toISOString(),
  }

  if (syncCreds?.accessToken) {
    try {
      const res = await fetch(`${backendUrl}/v1/auth/consent`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${syncCreds.accessToken}`,
        },
        body: JSON.stringify({
          version: '2026.11-v1',
          consents: { ...consents, thirdPartyAI: Boolean(consents.thirdPartyAI) },
        }),
        signal: typeof AbortSignal !== 'undefined' && AbortSignal.timeout ? AbortSignal.timeout(8000) : undefined,
      })
      if (!res.ok) {
        const data = await res.json().catch(() => ({}))
        return { ok: false, error: typeof data.error === 'string' ? data.error : 'Consent could not be saved on the server.' }
      }
    } catch {
      return { ok: false, error: 'Connect to the internet to record your consent.' }
    }
  }

  try {
    localStorage.setItem('fingrow_consents_accepted', JSON.stringify(consentRecord))
    if (resolvedEmail) {
      localStorage.setItem(`fingrow_consents_accepted:${resolvedEmail}`, JSON.stringify(consentRecord))
    }
  } catch {}

  return { ok: true }
}

export async function withdrawConsentAction(): Promise<AuthActionResult> {
  const backendUrl = getBackendBaseUrl()
  const syncCreds = getCloudSyncCredentials()
  const resolvedEmail = (syncCreds?.email || desktopStore.getRememberedUser()?.email || '').trim().toLowerCase()
  try {
    localStorage.removeItem('fingrow_consents_accepted')
    if (resolvedEmail) {
      localStorage.removeItem(`fingrow_consents_accepted:${resolvedEmail}`)
    }
  } catch {}

  if (syncCreds?.accessToken) {
    try {
      const res = await fetch(`${backendUrl}/v1/auth/consent/withdraw`, {
        method: 'POST',
        headers: { Authorization: `Bearer ${syncCreds.accessToken}` },
        signal: typeof AbortSignal !== 'undefined' && AbortSignal.timeout ? AbortSignal.timeout(8000) : undefined,
      })
      if (!res.ok) {
        const data = await res.json().catch(() => ({}))
        return { ok: false, error: typeof data.error === 'string' ? data.error : 'Consent could not be withdrawn on the server.' }
      }
    } catch {
      return { ok: false, error: 'Connect to the internet to withdraw cloud consent.' }
    }
  }
  clearLinkedCloudAccount()
  return { ok: true }
}

export async function deleteAccountPermanentlyAction(): Promise<AuthActionResult> {
  const backendUrl = getBackendBaseUrl()
  const syncCreds = getCloudSyncCredentials()

  if (syncCreds?.accessToken) {
    try {
      const res = await fetch(`${backendUrl}/v1/auth/me`, {
        method: 'DELETE',
        headers: { Authorization: `Bearer ${syncCreds.accessToken}` },
        signal: typeof AbortSignal !== 'undefined' && AbortSignal.timeout ? AbortSignal.timeout(8000) : undefined,
      })
      if (!res.ok) {
        return { ok: false, error: 'The cloud account could not be erased. Try again while online.' }
      }
    } catch {
      return { ok: false, error: 'Connect to the internet to erase your cloud account.' }
    }
  }

  clearLinkedCloudAccount()
  try {
    localStorage.removeItem('fingrow_remembered_user')
    localStorage.removeItem('fingrow_consents_accepted')
    for (let i = localStorage.length - 1; i >= 0; i -= 1) {
      const k = localStorage.key(i)
      if (k?.startsWith('fingrow_consents_accepted:')) localStorage.removeItem(k)
    }
  } catch {}

  try {
    await desktopStore.clearVault()
  } catch (error) {
    return { ok: false, error: error instanceof Error ? error.message : 'The local vault could not be deleted.' }
  }
  return { ok: true }
}

export async function exportVaultDataAction(): Promise<{ ok: boolean; data?: string; error?: string }> {
  try {
    const unlocked = desktopStore.getUnlockedState()
    if (!unlocked) {
      return { ok: false, error: 'Vault must be unlocked to export financial data.' }
    }
    const cloudExport =
      typeof navigator !== 'undefined' && navigator.onLine
        ? await exportAccountDataOnBackend().catch(() => ({ ok: false as const, exportData: undefined }))
        : { ok: false as const, exportData: undefined }
    const exportPayload = {
      exportFormat: 'FinGrow Private Financial Vault Export',
      version: '1.0',
      exportedAt: new Date().toISOString(),
      compliance: 'Indian DPDP Act 2023 / GDPR Right to Data Portability',
      accounts: unlocked.accounts,
      cards: unlocked.cards,
      transactions: unlocked.transactions,
      plans: unlocked.plans,
      splitGroups: unlocked.splitGroups,
      investments: unlocked.investments ?? [],
      investmentTransactions: unlocked.investmentTransactions ?? [],
      valuationSnapshots: unlocked.valuationSnapshots ?? [],
      documents: unlocked.documents.map((d) => ({
        id: d.id,
        title: d.title,
        category: d.category,
        fileName: d.fileName,
        fileSize: d.fileSize,
        createdAt: d.createdAt,
      })),
      cloudAccountMetadata: cloudExport.ok ? cloudExport.exportData : undefined,
    }
    return { ok: true, data: JSON.stringify(exportPayload, null, 2) }
  } catch (error) {
    return { ok: false, error: error instanceof Error ? error.message : 'Unable to export vault data.' }
  }
}

export async function setupRecoveryKeyAction(
  password: string,
  recoveryKey: string,
): Promise<AuthActionResult> {
  const creds = getCloudSyncCredentials()
  const email = (creds?.email || desktopStore.getCurrentUser()?.email || '').trim().toLowerCase()
  if (!email) return { ok: false, error: 'Unlock your vault first.' }
  if (!password) return { ok: false, error: 'Enter your current master password to wrap the recovery key.' }
  try {
    if (!creds?.accessToken) throw new Error('Sign in online to enroll this recovery key.')
    await enrollRecovery(email, password, creds.accessToken, recoveryKey)
    return { ok: true }
  } catch (error) {
    return { ok: false, error: error instanceof Error ? error.message : 'Could not prepare recovery key.' }
  }
}

export async function recoverAccountWithOtpAction(input: {
  email: string, method: 'email' | 'totp' | 'key', challengeId: string, code: string, newPassword: string,
}): Promise<AuthActionResult> {
  try {
    await resetVault(input.email.trim().toLowerCase(), input.method, input.code.trim(), input.challengeId, input.newPassword)
    return { ok: true }
  } catch (e) {
    return { ok: false, error: e instanceof Error ? e.message : 'Recovery failed.' }
  }
}

export async function loginAction(formData: FormData): Promise<AuthActionResult> {
  const email = text(formData.get('email')).toLowerCase()
  const password = rawText(formData.get('password'))
  const twoFactorCode = text(formData.get('twoFactorCode'))
  const twoFactorChallengeId = text(formData.get('twoFactorChallengeId'))
  const requestEmailOtp = text(formData.get('requestEmailOtp')) === 'true'
  if (!validEmail(email) || !password) {
    return { ok: false, error: 'Enter your email and password.' }
  }

  const isOnline = typeof navigator !== 'undefined' && navigator.onLine
  if (formData.get('localUnlock') === 'true') {
    try {
      await desktopStore.unlockVault({ email, password, remember: true, importLegacy: false })
      const generation = desktopStore.currentUnlockGeneration()
      const stillUnlocked = () => desktopStore.isUnlocked() && desktopStore.currentUnlockGeneration() === generation
      const reconnect = async () => {
        if (!stillUnlocked()) return
        const committed = await afterLocalUnlock(email, password)
        if (committed && stillUnlocked()) {
          const result = await fetch(getBackendBaseUrl() + '/v1/auth/login', {
            method: 'POST', headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ email, password, ...getDesktopDeviceMeta() }), signal: AbortSignal.timeout(5000),
          })
          const data = await result.json()
          const active = data.profiles?.[0]
          if (result.ok && active && stillUnlocked()) {
            saveCloudSyncCredentials({ accessToken: data.accessToken, email, userId: data.user.id,
              profileId: active.id, syncSalt: active.syncSalt, revision: 0 })
            markRecoveryReconnected(email)
          }
          if (!result.ok) return
        }
        const creds = getCloudSyncCredentials()
        if (creds?.email === email && stillUnlocked()) {
          await unlockSyncKey(await syncSecret(email, password), creds.syncSalt, creds.profileId)
          if (desktopStore.isUnlocked()) await triggerAutoSync()
        }
      }
      const tryReconnect = (remaining = 12) => {
        if (!stillUnlocked()) return
        if (!navigator.onLine) {
          if (remaining > 0 || hasPendingRecovery(email)) setTimeout(() => tryReconnect(remaining - 1), remaining > 0 ? 10_000 : 60_000)
          return
        }
        void reconnect().catch(() => {
          if (remaining > 0 || hasPendingRecovery(email)) setTimeout(() => tryReconnect(remaining - 1), remaining > 0 ? 10_000 : 60_000)
        })
      }
      tryReconnect()
      return { ok: true }
    } catch { return { ok: false, error: 'That password did not unlock this vault.' } }
  }
  if (isOnline) {
    try {
      const backendUrl = getBackendBaseUrl()
      const res = await fetch(`${backendUrl}/v1/auth/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          email,
          password,
          twoFactorCode: twoFactorCode || undefined,
          twoFactorChallengeId: twoFactorChallengeId || undefined,
          requestEmailOtp: requestEmailOtp || undefined,
          ...getDesktopDeviceMeta(),
        }),
        signal: typeof AbortSignal !== 'undefined' && AbortSignal.timeout ? AbortSignal.timeout(4500) : undefined,
      })
      const data = await res.json().catch(() => ({}))
      if (res.status === 401 || res.status === 403) {
        return {
          ok: false,
          twoFactorRequired: Boolean(data.twoFactorRequired),
          twoFactorChallengeId: typeof data.twoFactorChallengeId === 'string' ? data.twoFactorChallengeId : undefined,
          emailOtpEnabled: Boolean(data.emailOtpEnabled),
          error: data.error || 'Password or email is incorrect.',
        }
      }
      if (res.ok && data.accessToken) {
        const activeProfile = data.profiles?.[0]
        setLinkedCloudAccount({
          linked: true,
          email,
          backendUrl,
          linkedAt: new Date().toISOString(),
        })
        if (activeProfile) {
          saveCloudSyncCredentials({
            accessToken: data.accessToken,
            userId: data.user?.id || '',
            email,
            profileId: activeProfile.id,
            syncSalt: activeProfile.syncSalt,
            revision: 0,
          })
        }
        try {
          await desktopStore.unlockVault({
            email,
            password,
            remember: rememberChoice(formData, email, false),
            importLegacy: importLegacyChoice(formData),
          })
        } catch (vaultErr) {
          if (vaultErr instanceof DesktopStoreError && vaultErr.code === 'CORRUPT_VAULT') {
            return { ok: false, error: 'This local vault is damaged and cannot be opened.' }
          }
          await desktopStore.createVault({
            email,
            fullName: data.user?.fullName || email.split('@')[0],
            password,
            remember: rememberChoice(formData, email, true),
            importLegacy: false,
            overwrite: false,
          })
        }
        cacheSyncWrap(email, data.syncSecretWrap)
        markRecoveryReconnected(email)
        void enrollRecovery(email, password, data.accessToken).catch(() => {})
        if (activeProfile) {

          void (async () => {
            try {
              await unlockSyncKey(await syncSecret(email, password), activeProfile.syncSalt, activeProfile.id)
              await triggerAutoSync()
            } catch {}
          })()
        }
        return { ok: true }
      }
    } catch {

    }
  }

  try {
    await desktopStore.unlockVault({
      email,
      password,
      remember: rememberChoice(formData, email, false),
      importLegacy: importLegacyChoice(formData),
    })

    const syncCreds = getCloudSyncCredentials()
    if (syncCreds && syncCreds.email.toLowerCase() === email && syncCreds.syncSalt && syncCreds.profileId) {

      void (async () => {
        try {
          await unlockSyncKey(password, syncCreds.syncSalt, syncCreds.profileId)
          if (isOnline) await triggerAutoSync()
        } catch {}
      })()
    }

    return { ok: true }
  } catch (error) {
    if (error instanceof DesktopStoreError && error.code === 'CORRUPT_VAULT') {
      return { ok: false, error: 'This local vault is damaged and cannot be opened.' }
    }
    return { ok: false, error: 'Password or email is incorrect.' }
  }
}

export async function logoutAction(): Promise<AuthActionResult> {
  clearCloudSyncCredentials()
  desktopStore.lock()
  return { ok: true }
}

export async function signOutAction(): Promise<AuthActionResult> {
  const backendUrl = getBackendBaseUrl()
  const syncCreds = getCloudSyncCredentials()
  if (syncCreds?.accessToken && typeof navigator !== 'undefined' && navigator.onLine) {
    try {
      await fetch(`${backendUrl}/v1/auth/logout`, {
        method: 'POST',
        headers: { Authorization: `Bearer ${syncCreds.accessToken}` },
        signal: typeof AbortSignal !== 'undefined' && AbortSignal.timeout ? AbortSignal.timeout(3000) : undefined,
      })
    } catch {}
  }
  clearLinkedCloudAccount()
  try {
    localStorage.removeItem('fingrow_remembered_user')
  } catch {}
  desktopStore.lock()
  return { ok: true }
}

const profileExists = (state: DesktopVaultState, id: string) =>
  state.profiles.some((profile) => String(profile.id) === id)

export async function createProfileAction(formData: FormData): Promise<AuthActionResult> {
  const name = text(formData.get('name')).slice(0, 60)
  const kind = text(formData.get('kind'))
  const allowedKinds = ['personal', 'household', 'business'] as const
  if (name.length < 2) return { ok: false, error: 'Enter a profile name.' }
  if (!allowedKinds.includes(kind as (typeof allowedKinds)[number])) {
    return { ok: false, error: 'Choose a valid profile type.' }
  }

  return persistMutation('Unable to create that profile.', (state) => {
    state.profiles.push({
      id: crypto.randomUUID(),
      name,
      kind: kind as FinGrowProfile['kind'],
      baseCurrency: 'INR',
      accent: kind === 'household' ? 'teal' : kind === 'business' ? 'violet' : 'blue',
    })
  })
}

function accountAmountMinor(value: string, currency: string): number {
  if (!/^-?\d{1,13}(?:\.\d{1,4})?$/.test(value)) invalid('Enter a valid amount.')
  const digits = currencyDecimalDigits(currency)
  const negative = value.startsWith('-')
  const [whole, fraction = ''] = value.replace(/^-/, '').split('.')
  if (/[1-9]/.test(fraction.slice(digits))) invalid('Amount has too many decimal places for ' + currency + '.')
  const minor = Number(whole + fraction.slice(0, digits).padEnd(digits, '0'))
  if (!Number.isSafeInteger(minor)) invalid('Amount is outside the supported range.')
  return negative ? -minor : minor
}

export async function createAccountAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const name = text(formData.get('name')).slice(0, 80)
  const institution = text(formData.get('institution')).slice(0, 80)
  const type = text(formData.get('type'))
  const balanceText = text(formData.get('balance')) || '0'
  const accountNumber = text(formData.get('accountNumber')).replace(/\s+/g, '').slice(0, 34)
  const explicitLastFour = text(formData.get('lastFour')).replace(/\D/g, '')
  const derivedLastFour = accountNumber ? accountNumber.replace(/\D/g, '').slice(-4) : ''
  const lastFour = explicitLastFour || derivedLastFour
  const ifscCode = text(formData.get('ifscCode')).toUpperCase().slice(0, 16)
  const branchName = text(formData.get('branchName')).slice(0, 80)
  const holderName = text(formData.get('holderName')).slice(0, 80)
  const linkedMobile = text(formData.get('linkedMobile')).slice(0, 20)
  const kycEmail = text(formData.get('kycEmail')).slice(0, 120)
  const upiId = text(formData.get('upiId')).slice(0, 80)
  const accountTypes = ['bank', 'credit-card', 'cash', 'investment'] as const
  if (!profile || name.length < 2 || institution.length < 2) {
    return { ok: false, error: 'Complete the account name and institution.' }
  }
  if (
    !accountTypes.includes(type as (typeof accountTypes)[number]) ||
    (lastFour && !/^\d{4}$/.test(lastFour))
  ) {
    return { ok: false, error: 'Check the account type and opening balance.' }
  }

  return persistMutation('Unable to add that account to this profile.', (state) => {
    if (!profileExists(state, profile)) invalid('Choose a valid profile.')
    const currency = state.preferences.defaultCurrency || state.profiles.find((item) => String(item.id) === profile)?.baseCurrency || 'INR'
    const balanceMinor = accountAmountMinor(balanceText, currency)
    state.accounts.unshift({
      id: crypto.randomUUID(),
      profile,
      name,
      institution,
      type: type as FinGrowAccount['type'],
      currency,
      balanceMinor,
      lastFour: lastFour || null,
      accountNumber: accountNumber || null,
      ifscCode: ifscCode || null,
      branchName: branchName || null,
      holderName: holderName || null,
      linkedMobile: linkedMobile || null,
      kycEmail: kycEmail || null,
      upiId: upiId || null,
    })
  })
}

export async function updateAccountAction(formData: FormData): Promise<AuthActionResult> {
  const accountId = text(formData.get('accountId'))
  const name = text(formData.get('name')).slice(0, 80)
  const institution = text(formData.get('institution')).slice(0, 80)
  const type = text(formData.get('type'))
  const balanceText = text(formData.get('balance')) || '0'
  const accountNumber = text(formData.get('accountNumber')).replace(/\s+/g, '').slice(0, 34)
  const explicitLastFour = text(formData.get('lastFour')).replace(/\D/g, '')
  const derivedLastFour = accountNumber ? accountNumber.replace(/\D/g, '').slice(-4) : ''
  const lastFour = explicitLastFour || derivedLastFour
  const ifscCode = text(formData.get('ifscCode')).toUpperCase().slice(0, 16)
  const branchName = text(formData.get('branchName')).slice(0, 80)
  const holderName = text(formData.get('holderName')).slice(0, 80)
  const linkedMobile = text(formData.get('linkedMobile')).slice(0, 20)
  const kycEmail = text(formData.get('kycEmail')).slice(0, 120)
  const upiId = text(formData.get('upiId')).slice(0, 80)
  const accountTypes = ['bank', 'credit-card', 'cash', 'investment'] as const
  if (!accountId || name.length < 2 || institution.length < 2) {
    return { ok: false, error: 'Complete the account name and institution.' }
  }
  if (
    !accountTypes.includes(type as (typeof accountTypes)[number]) ||
    (lastFour && !/^\d{4}$/.test(lastFour))
  ) {
    return { ok: false, error: 'Check the account type and balance.' }
  }

  return persistMutation('Unable to update this account.', (state) => {
    const existing = state.accounts.find((a) => String(a.id) === String(accountId))
    if (!existing) throw new DesktopStoreError('Account not found.', 'NOT_FOUND')
    existing.name = name
    existing.institution = institution
    existing.type = type as FinGrowAccount['type']
    existing.balanceMinor = accountAmountMinor(balanceText, existing.currency)
    existing.lastFour = lastFour || null
    existing.accountNumber = accountNumber || null
    existing.ifscCode = ifscCode || null
    existing.branchName = branchName || null
    existing.holderName = holderName || null
    existing.linkedMobile = linkedMobile || null
    existing.kycEmail = kycEmail || null
    existing.upiId = upiId || null
  })
}

export async function createTransactionAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const account = text(formData.get('account'))
  const destinationAccount = text(formData.get('destinationAccount'))
  const type = text(formData.get('type')).toLowerCase()
  const amount = text(formData.get('amount'))
  const category = text(formData.get('category')).toLowerCase()
  const note = text(formData.get('note')).slice(0, 160)
  if (!profile || !account || !amount || Number(amount) <= 0) {
    return { ok: false, error: 'Enter a valid amount and select an account.' }
  }
  if (
    !transactionTypes.includes(type as (typeof transactionTypes)[number]) ||
    !transactionCategories.includes(category as (typeof transactionCategories)[number]) ||
    (type === 'income' && category !== 'income') ||
    (type === 'transfer' && category !== 'transfer') ||
    (type === 'expense' && (category === 'income' || category === 'transfer'))
  ) {
    return { ok: false, error: 'Choose a valid transaction type and category.' }
  }
  if (type === 'transfer' && (!destinationAccount || destinationAccount === account)) {
    return { ok: false, error: 'Choose a different destination account for the transfer.' }
  }

  return persistMutation('Unable to save this transaction.', (state) => {
    if (!profileExists(state, profile)) invalid('Choose a valid profile.')
    const source = state.accounts.find((item) => String(item.id) === account)
    if (!source || String(source.profile) !== profile) {
      throw new ActionValidationError('Choose a valid account.')
    }
    const destination = destinationAccount
      ? state.accounts.find((item) => String(item.id) === destinationAccount)
      : undefined
    if (type === 'transfer' && (!destination || String(destination.profile) !== profile)) {
      invalid('Choose a valid destination account.')
    }
    if (type === 'transfer' && destination && destination.currency !== source.currency) {
      invalid('Transfers require accounts in the same currency.')
    }

    const amountMinor = accountAmountMinor(amount, source.currency)
    if (amountMinor <= 0) invalid('Enter an amount greater than zero.')
    const nextSourceBalance = source.balanceMinor + (type === 'income' ? amountMinor : -amountMinor)
    const nextDestinationBalance = destination ? destination.balanceMinor + amountMinor : null
    if (
      !Number.isSafeInteger(nextSourceBalance) ||
      (nextDestinationBalance !== null && !Number.isSafeInteger(nextDestinationBalance))
    ) {
      invalid('The resulting account balance is outside the supported range.')
    }
    source.balanceMinor = nextSourceBalance
    if (type === 'transfer' && destination && nextDestinationBalance !== null) {
      destination.balanceMinor = nextDestinationBalance
    }
    state.transactions.unshift({
      id: crypto.randomUUID(),
      profile,
      account,
      ...(type === 'transfer' ? { destinationAccount } : {}),
      type: type as FinGrowTransaction['type'],
      amountMinor,
      category,
      note: note || null,
      createdAt: new Date().toISOString(),
      occurredAt: new Date().toISOString(),
    })
  })
}

function validDate(value: string): boolean {
  if (!datePattern.test(value)) return false
  const parsed = new Date(`${value}T00:00:00Z`)
  return !Number.isNaN(parsed.getTime()) && parsed.toISOString().slice(0, 10) === value
}

export async function createCardAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const nickname = text(formData.get('nickname')).slice(0, 60)
  const issuer = text(formData.get('issuer')).slice(0, 60)
  const network = text(formData.get('network')).toLowerCase()
  const kind = text(formData.get('kind')).toLowerCase()
  const lastFour = text(formData.get('lastFour')).replace(/\D/g, '')
  const expiryMonth = Number(text(formData.get('expiryMonth')))
  const expiryYear = Number(text(formData.get('expiryYear')))
  const limit = text(formData.get('limit')) || '0'
  const monthlyLimit = text(formData.get('monthlyLimit'))
  const outstanding = text(formData.get('outstanding')) || '0'
  const paymentDueAt = text(formData.get('paymentDueAt'))
  const linkedAccountId = text(formData.get('linkedAccountId'))
  const cardUrl = text(formData.get('cardUrl')).slice(0, 500)
  const cardImageUrl = text(formData.get('cardImageUrl')).slice(0, 500)
  const rewardRateSummary = text(formData.get('rewardRateSummary')).slice(0, 220)
  const rewardPointsPer100Raw = text(formData.get('rewardPointsPer100'))
  const rewardPointValueRaw = text(formData.get('rewardPointValue'))
  const rewardRules = text(formData.get('rewardRules')).slice(0, 1200)
  const networks = ['visa', 'mastercard', 'rupay', 'amex', 'other'] as const
  const kinds = ['credit', 'debit', 'prepaid'] as const
  const now = new Date()
  if (!profile || nickname.length < 2 || issuer.length < 2 || !/^\d{4}$/.test(lastFour)) {
    return { ok: false, error: 'Complete the card name, issuer, and final four digits.' }
  }
  if (
    !networks.includes(network as (typeof networks)[number]) ||
    !kinds.includes(kind as (typeof kinds)[number]) ||
    !Number.isInteger(expiryMonth) ||
    expiryMonth < 1 ||
    expiryMonth > 12 ||
    !Number.isInteger(expiryYear) ||
    expiryYear < now.getFullYear() ||
    (expiryYear === now.getFullYear() && expiryMonth < now.getMonth() + 1) ||
    !moneyPattern.test(limit) ||
    (monthlyLimit && !moneyPattern.test(monthlyLimit)) ||
    !moneyPattern.test(outstanding) ||
    (paymentDueAt && !validDate(paymentDueAt))
  ) {
    return { ok: false, error: 'Check the network, expiry date, limit, and amount due.' }
  }

  const rewardPointsPer100 =
    rewardPointsPer100Raw && Number.isFinite(Number(rewardPointsPer100Raw))
      ? Number(rewardPointsPer100Raw)
      : null
  const rewardPointValue =
    rewardPointValueRaw && Number.isFinite(Number(rewardPointValueRaw))
      ? Number(rewardPointValueRaw)
      : null

  return persistMutation('Unable to save this card.', (state) => {
    if (!profileExists(state, profile)) invalid('Choose a valid profile.')
    state.cards.unshift({
      id: crypto.randomUUID(),
      profile,
      nickname,
      issuer,
      network: network as FinGrowCard['network'],
      kind: kind as FinGrowCard['kind'],
      lastFour,
      expiryMonth,
      expiryYear,
      limitMinor: Math.round(Number(limit) * 100),
      monthlyLimitMinor: monthlyLimit ? Math.round(Number(monthlyLimit) * 100) : null,
      outstandingMinor: Math.round(Number(outstanding) * 100),
      paymentDueAt: paymentDueAt || null,
      linkedAccountId: linkedAccountId || null,
      cardUrl: cardUrl || null,
      cardImageUrl: cardImageUrl || null,
      rewardRateSummary: rewardRateSummary || null,
      rewardPointsPer100,
      rewardPointValue,
      rewardRules: rewardRules || null,
    })
  })
}

export async function updateCardAction(formData: FormData): Promise<AuthActionResult> {
  const cardId = text(formData.get('cardId'))
  const nickname = text(formData.get('nickname')).slice(0, 60)
  const issuer = text(formData.get('issuer')).slice(0, 60)
  const network = text(formData.get('network')).toLowerCase()
  const kind = text(formData.get('kind')).toLowerCase()
  const lastFour = text(formData.get('lastFour')).replace(/\D/g, '')
  const expiryMonth = Number(text(formData.get('expiryMonth')))
  const expiryYear = Number(text(formData.get('expiryYear')))
  const limit = text(formData.get('limit')) || '0'
  const monthlyLimit = text(formData.get('monthlyLimit'))
  const outstanding = text(formData.get('outstanding')) || '0'
  const paymentDueAt = text(formData.get('paymentDueAt'))
  const linkedAccountId = text(formData.get('linkedAccountId'))
  const cardUrl = text(formData.get('cardUrl')).slice(0, 500)
  const cardImageUrl = text(formData.get('cardImageUrl')).slice(0, 500)
  const rewardRateSummary = text(formData.get('rewardRateSummary')).slice(0, 220)
  const rewardPointsPer100Raw = text(formData.get('rewardPointsPer100'))
  const rewardPointValueRaw = text(formData.get('rewardPointValue'))
  const rewardRules = text(formData.get('rewardRules')).slice(0, 1200)
  const networks = ['visa', 'mastercard', 'rupay', 'amex', 'other'] as const
  const kinds = ['credit', 'debit', 'prepaid'] as const
  if (!cardId || nickname.length < 2 || issuer.length < 2 || !/^\d{4}$/.test(lastFour)) {
    return { ok: false, error: 'Complete the card name, issuer, and final four digits.' }
  }
  if (
    !networks.includes(network as (typeof networks)[number]) ||
    !kinds.includes(kind as (typeof kinds)[number]) ||
    !Number.isInteger(expiryMonth) ||
    expiryMonth < 1 ||
    expiryMonth > 12 ||
    !Number.isInteger(expiryYear) ||
    expiryYear < 2020 ||
    !moneyPattern.test(limit) ||
    (monthlyLimit && !moneyPattern.test(monthlyLimit)) ||
    !moneyPattern.test(outstanding) ||
    (paymentDueAt && !validDate(paymentDueAt))
  ) {
    return { ok: false, error: 'Check the network, expiry date, limit, and amount due.' }
  }
  const rewardPointsPer100 =
    rewardPointsPer100Raw && Number.isFinite(Number(rewardPointsPer100Raw))
      ? Number(rewardPointsPer100Raw)
      : null
  const rewardPointValue =
    rewardPointValueRaw && Number.isFinite(Number(rewardPointValueRaw))
      ? Number(rewardPointValueRaw)
      : null

  return persistMutation('Unable to update this card.', (state) => {
    const existing = state.cards.find((c) => String(c.id) === String(cardId))
    if (!existing) throw new DesktopStoreError('Card not found.', 'NOT_FOUND')
    existing.nickname = nickname
    existing.issuer = issuer
    existing.network = network as FinGrowCard['network']
    existing.kind = kind as FinGrowCard['kind']
    existing.lastFour = lastFour
    existing.expiryMonth = expiryMonth
    existing.expiryYear = expiryYear
    existing.limitMinor = Math.round(Number(limit) * 100)
    existing.monthlyLimitMinor = monthlyLimit ? Math.round(Number(monthlyLimit) * 100) : null
    existing.outstandingMinor = Math.round(Number(outstanding) * 100)
    existing.paymentDueAt = paymentDueAt || null
    existing.linkedAccountId = linkedAccountId || null
    existing.cardUrl = cardUrl || null
    existing.cardImageUrl = cardImageUrl || null
    existing.rewardRateSummary = rewardRateSummary || null
    existing.rewardPointsPer100 = rewardPointsPer100
    existing.rewardPointValue = rewardPointValue
    existing.rewardRules = rewardRules || null
  })
}

export async function updatePreferencesAction(formData: FormData): Promise<AuthActionResult> {
  const autoLockMinutes = text(formData.get('autoLockMinutes'))
  const density = text(formData.get('density'))
  const defaultCurrency = text(formData.get('defaultCurrency')) || 'INR'
  const defaultMarket = text(formData.get('defaultMarket')) || 'india'
  const quoteRefreshInterval = text(formData.get('quoteRefreshInterval')) || 'manual'
  const billReminderDays = Number(text(formData.get('billReminderDays')) || '3')
  if (
    !['1', '3', '5', '10', '30'].includes(autoLockMinutes) ||
    !['comfortable', 'compact'].includes(density)
  ) {
    return { ok: false, error: 'Choose valid preference values.' }
  }
  return persistMutation('Unable to save preferences.', (state) => {
    state.preferences = {
      autoLockMinutes: autoLockMinutes as '1' | '3' | '5' | '10' | '30',
      privacyMode: text(formData.get('privacyMode')) === 'true',
      localAI: text(formData.get('localAI')) === 'true',
      notifications: text(formData.get('notifications')) === 'true',
      density: density as 'comfortable' | 'compact',
      defaultCurrency: /^[A-Z]{3}$/.test(defaultCurrency) ? defaultCurrency : 'INR',
      defaultMarket: ['india', 'us', 'all'].includes(defaultMarket) ? (defaultMarket as 'india' | 'us' | 'all') : 'india',
      quoteRefreshInterval: ['manual', '5m', 'launch'].includes(quoteRefreshInterval)
        ? (quoteRefreshInterval as 'manual' | '5m' | 'launch')
        : 'manual',
      billReminderDays: Number.isFinite(billReminderDays) && billReminderDays >= 1 && billReminderDays <= 15 ? billReminderDays : 3,
      sipReminders: text(formData.get('sipReminders')) !== 'false',
      budgetAlerts: text(formData.get('budgetAlerts')) !== 'false',
    }
  })
}

export async function changeVaultPasswordAction(formData: FormData): Promise<AuthActionResult & { twoFactorRequired?: boolean }> {
  const currentPassword = rawText(formData.get('currentPassword'))
  const newPassword = rawText(formData.get('newPassword'))
  const twoFactorCode = text(formData.get('twoFactorCode'))
  const twoFactorChallengeId = text(formData.get('twoFactorChallengeId'))
  if (!currentPassword || newPassword.length < 8) {
    return { ok: false, error: 'Enter your current password and a new password (8+ characters).' }
  }

  const email = desktopStore.getCurrentUser()?.email
  if (!email) return { ok: false, error: 'Unlock your vault first.' }
  let secret: string
  let syncSecretWrap: string
  try {
    secret = await syncSecret(email, currentPassword)
    syncSecretWrap = await seal(newPassword, email, 'credential', { secret })
  } catch { return { ok: false, error: 'Current password could not unlock cloud encryption.' } }

  const backendRes = await changePasswordOnBackend({
    currentPassword,
    newPassword,
    syncSecretWrap,
    twoFactorCode: twoFactorCode || undefined,
    twoFactorChallengeId: twoFactorChallengeId || undefined,
  })
  if (!backendRes.ok) {
    return {
      ok: false,
      twoFactorRequired: backendRes.twoFactorRequired,
      error: backendRes.error || 'Unable to change password.',
    }
  }

  try {
    await desktopStore.rekeyVault(currentPassword, newPassword)
    cacheSyncWrap(email, syncSecretWrap)
    clearRecoveryEnrollment(email)
    const syncCreds = getCloudSyncCredentials()
    if (syncCreds?.accessToken) void enrollRecovery(email, newPassword, syncCreds.accessToken).catch(() => {})
    if (syncCreds?.syncSalt && syncCreds?.profileId) {
      await unlockSyncKey(secret, syncCreds.syncSalt, syncCreds.profileId)
      if (typeof navigator !== 'undefined' && navigator.onLine) {
        triggerAutoSync().catch(() => {})
      }
    }
    return { ok: true }
  } catch (error) {
    return {
      ok: false,
      error: error instanceof DesktopStoreError ? error.message : 'Unable to re-encrypt local vault.',
    }
  }
}

export async function restoreVaultBackupAction(rawJson: string): Promise<AuthActionResult> {
  try {
    await desktopStore.restoreVaultBackup(rawJson)
    if (typeof navigator !== 'undefined' && navigator.onLine) {
      triggerAutoSync().catch(() => {})
    }
    return { ok: true }
  } catch (error) {
    return {
      ok: false,
      error: error instanceof DesktopStoreError ? error.message : 'Unable to restore backup file.',
    }
  }
}

export async function createRecurringRuleAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const title = text(formData.get('title')).slice(0, 80)
  const kind = text(formData.get('kind')) || 'expense'
  const accountId = text(formData.get('accountId'))
  const category = text(formData.get('category')) || 'other'
  const amount = Number(text(formData.get('amount')))
  const frequency = text(formData.get('frequency')) || 'monthly'
  const dayOfMonth = Number(text(formData.get('dayOfMonth')) || '5')
  if (!profile || title.length < 2 || !accountId || !Number.isFinite(amount) || amount <= 0) {
    return { ok: false, error: 'Enter a valid title, account, and amount.' }
  }
  const now = new Date()
  const nextRun = new Date(now.getFullYear(), now.getMonth(), Math.min(Math.max(1, dayOfMonth), 28))
  if (nextRun.getTime() < now.getTime()) {
    nextRun.setMonth(nextRun.getMonth() + 1)
  }
  return persistMutation('Unable to save recurring rule.', (state) => {
    state.recurringRules = state.recurringRules ?? []
    state.recurringRules.unshift({
      id: crypto.randomUUID(),
      profile,
      title,
      kind,
      accountId,
      category,
      amountMinor: Math.round(amount * 100),
      frequency,
      dayOfMonth: Math.min(Math.max(1, dayOfMonth), 28),
      nextRunAt: nextRun.toISOString().slice(0, 10),
      active: true,
    })
  })
}

export async function processRecurringRulesAction(profile: string | number): Promise<AuthActionResult & { postedCount?: number }> {
  let postedCount = 0
  const today = new Date().toISOString().slice(0, 10)
  const res = await persistMutation('Unable to process recurring rules.', (state) => {
    state.recurringRules = state.recurringRules ?? []
    for (const rule of state.recurringRules) {
      if (String(rule.profile) !== String(profile) || !rule.active) continue
      if (String(rule.nextRunAt || '') > today) continue
      const acc = state.accounts.find((a) => String(a.id) === String(rule.accountId))
      if (!acc) continue
      const delta = rule.kind === 'income' ? Number(rule.amountMinor) : -Number(rule.amountMinor)
      acc.balanceMinor += delta
      state.transactions.unshift({
        id: crypto.randomUUID(),
        profile,
        account: acc.id,
        type: rule.kind === 'income' ? 'income' : 'expense',
        amountMinor: Number(rule.amountMinor),
        category: String(rule.category || 'other'),
        note: `${rule.title} (Auto-Ledger)`,
        createdAt: new Date().toISOString(),
      occurredAt: new Date().toISOString(),
      })
      const next = new Date(String(rule.nextRunAt || today))
      if (rule.frequency === 'weekly') next.setDate(next.getDate() + 7)
      else if (rule.frequency === 'yearly') next.setFullYear(next.getFullYear() + 1)
      else next.setMonth(next.getMonth() + 1)
      rule.nextRunAt = next.toISOString().slice(0, 10)
      postedCount += 1
    }

    state.investments = state.investments ?? []
    state.investmentTransactions = state.investmentTransactions ?? []
    const currentMonthKey = today.slice(0, 7)
    const currentDay = new Date().getDate()
    for (const h of state.investments) {
      if (String(h.profile) !== String(profile) || !h.sipAmountMinor || !h.sipDay) continue
      if (currentDay < h.sipDay) continue
      const alreadyThisMonth = state.investmentTransactions.some(
        (tx) =>
          String(tx.holdingId) === String(h.id) &&
          tx.action === 'sip' &&
          tx.source === 'sip-auto' &&
          String(tx.occurredAt).startsWith(currentMonthKey),
      )
      if (alreadyThisMonth) continue
      const unitPrice = h.currentPriceMinor || h.avgPriceMinor || 10000
      const units = Number((h.sipAmountMinor / unitPrice).toFixed(4))
      if (units <= 0) continue
      h.quantity = Number((h.quantity + units).toFixed(4))
      state.investmentTransactions.unshift({
        id: crypto.randomUUID(),
        profile,
        holdingId: h.id,
        symbol: h.symbol,
        assetType: h.assetType,
        action: 'sip',
        quantity: units,
        priceMinor: unitPrice,
        currency: h.currency || 'INR',
        occurredAt: new Date().toISOString(),
        note: 'Monthly SIP Auto-Ledger',
        source: 'sip-auto',
      })
      postedCount += 1
    }
  })
  if (!res.ok) return res
  return { ok: true, postedCount }
}

export async function deleteRecurringRuleAction(ruleId: string): Promise<AuthActionResult> {
  return persistMutation('Unable to delete recurring rule.', (state) => {
    state.recurringRules = (state.recurringRules ?? []).filter((r) => String(r.id) !== String(ruleId))
    desktopStore.recordDeletion(state, 'recurringRules', ruleId)
  })
}

export async function upsertCategoryBudgetAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const category = text(formData.get('category')).toLowerCase()
  const limit = Number(text(formData.get('monthlyLimit')))
  if (!profile || !category || !Number.isFinite(limit) || limit <= 0) {
    return { ok: false, error: 'Select a category and enter a positive monthly cap.' }
  }
  return persistMutation('Unable to save budget cap.', (state) => {
    state.categoryBudgets = state.categoryBudgets ?? []
    const existing = state.categoryBudgets.find(
      (b) => String(b.profile) === String(profile) && b.category === category,
    )
    if (existing) {
      existing.monthlyLimitMinor = Math.round(limit * 100)
    } else {
      state.categoryBudgets.push({
        id: crypto.randomUUID(),
        profile,
        category,
        monthlyLimitMinor: Math.round(limit * 100),
      })
    }
  })
}

export async function deleteCategoryBudgetAction(budgetId: string): Promise<AuthActionResult> {
  return persistMutation('Unable to remove budget cap.', (state) => {
    state.categoryBudgets = (state.categoryBudgets ?? []).filter((b) => String(b.id) !== String(budgetId))
    desktopStore.recordDeletion(state, 'categoryBudgets', budgetId)
  })
}

export async function linkGoalBucketAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const title = text(formData.get('title')).slice(0, 80)
  const targetAmount = Number(text(formData.get('targetAmount')))
  const linkedAccountId = text(formData.get('linkedAccountId'))
  const linkedHoldingId = text(formData.get('linkedHoldingId'))
  if (!profile || title.length < 2 || !Number.isFinite(targetAmount) || targetAmount <= 0) {
    return { ok: false, error: 'Enter a goal name and positive target amount.' }
  }
  return persistMutation('Unable to save goal bucket.', (state) => {
    state.goalBuckets = state.goalBuckets ?? []
    state.goalBuckets.unshift({
      id: crypto.randomUUID(),
      profile,
      title,
      targetMinor: Math.round(targetAmount * 100),
      linkedAccountId: linkedAccountId || null,
      linkedHoldingId: linkedHoldingId || null,
    })
  })
}

const boundedNumber = (formData: FormData, name: string, minimum: number, maximum: number) => {
  const value = Number(text(formData.get(name)))
  return Number.isFinite(value) && value >= minimum && value <= maximum ? value : null
}

export async function createFinancialPlanAction(formData: FormData): Promise<AuthActionResult> {
  const planId = text(formData.get('planId'))
  const profile = text(formData.get('profile'))
  const name = text(formData.get('name')).slice(0, 80)
  const currentAge = boundedNumber(formData, 'currentAge', 18, 90)
  const retirementAge = boundedNumber(formData, 'retirementAge', 25, 100)
  const currentInvestment = text(formData.get('currentInvestment'))
  const monthlyInvestment = text(formData.get('monthlyInvestment'))
  const monthlyExpense = text(formData.get('monthlyExpense'))
  const annualReturnRate = boundedNumber(formData, 'annualReturnRate', 0, 40)
  const inflationRate = boundedNumber(formData, 'inflationRate', 0, 20)
  const withdrawalRate = boundedNumber(formData, 'withdrawalRate', 1, 10)
  if (
    !profile ||
    name.length < 2 ||
    currentAge === null ||
    retirementAge === null ||
    retirementAge <= currentAge ||
    !moneyPattern.test(currentInvestment) ||
    !moneyPattern.test(monthlyInvestment) ||
    !moneyPattern.test(monthlyExpense) ||
    annualReturnRate === null ||
    inflationRate === null ||
    withdrawalRate === null
  ) {
    return { ok: false, error: 'Check every planning assumption and retirement age.' }
  }

  return persistMutation('Unable to save this plan.', (state) => {
    if (!profileExists(state, profile)) invalid('Choose a valid profile.')
    const plan: FinGrowPlan = {
      id: planId || crypto.randomUUID(),
      profile,
      name,
      currentAge,
      retirementAge,
      currentInvestmentMinor: Math.round(Number(currentInvestment) * 100),
      monthlyInvestmentMinor: Math.round(Number(monthlyInvestment) * 100),
      monthlyExpenseMinor: Math.round(Number(monthlyExpense) * 100),
      annualReturnRate,
      inflationRate,
      withdrawalRate,
    }
    if (planId) {
      const index = state.plans.findIndex((item) => String(item.id) === planId)
      if (index < 0 || String(state.plans[index].profile) !== profile) invalid('Plan not found.')
      state.plans[index] = plan
    } else {
      state.plans.unshift(plan)
    }
  })
}

export async function createSplitGroupAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const name = text(formData.get('name')).slice(0, 80)
  const seen = new Set<string>()
  const members = text(formData.get('members'))
    .split(',')
    .map((member) => member.trim().slice(0, 80))
    .filter((member) => {
      const key = member.toLowerCase()
      if (!member || seen.has(key)) return false
      seen.add(key)
      return true
    })
    .slice(0, 30)
    .map((member) => ({ name: member }))
  if (!profile || name.length < 2 || !members.length) {
    return { ok: false, error: 'Enter a group name and at least one member.' }
  }

  return persistMutation('Unable to create this split group.', (state) => {
    if (!profileExists(state, profile)) invalid('Choose a valid profile.')
    state.splitGroups.unshift({
      id: crypto.randomUUID(),
      profile,
      name,
      members,
      expenses: [],
      createdAt: new Date().toISOString(),
    })
  })
}

export async function addGroupExpenseAction(formData: FormData): Promise<AuthActionResult> {
  const groupId = text(formData.get('groupId'))
  const title = text(formData.get('title')).slice(0, 120)
  const amount = text(formData.get('amount'))
  const category = text(formData.get('category')).toLowerCase()
  const paidBy = text(formData.get('paidBy')).slice(0, 80)
  if (!groupId || title.length < 2 || !moneyPattern.test(amount) || Number(amount) <= 0) {
    return { ok: false, error: 'Enter a valid expense description and amount.' }
  }
  if (!splitCategories.includes(category as (typeof splitCategories)[number])) {
    return { ok: false, error: 'Choose a valid expense category.' }
  }

  return persistMutation('Unable to add this group expense.', (state) => {
    const group = state.splitGroups.find((item) => String(item.id) === groupId)
    if (!group) throw new ActionValidationError('Group not found.')
    if (!group.members.some((member) => member.name === paidBy)) {
      invalid('Choose a group member who paid this expense.')
    }
    group.expenses.unshift({
      id: crypto.randomUUID(),
      title,
      amountMinor: Math.round(Number(amount) * 100),
      category: category as FinGrowSplitExpense['category'],
      paidBy,
      date: new Date().toISOString(),
      settledAt: null,
    })
  })
}

export async function settleGroupAction(formData: FormData): Promise<AuthActionResult> {
  const groupId = text(formData.get('groupId'))
  if (!groupId) return { ok: false, error: 'Group not found.' }
  return persistMutation('Unable to settle this group.', (state) => {
    const group = state.splitGroups.find((item) => String(item.id) === groupId)
    if (!group) throw new ActionValidationError('Group not found.')
    const settledAt = new Date().toISOString()
    group.expenses = group.expenses.map((expense) =>
      expense.settledAt ? expense : { ...expense, settledAt },
    )
  })
}

export async function deleteGroupExpenseAction(
  expenseId: string | number,
): Promise<AuthActionResult> {
  return persistMutation('Unable to delete this group expense.', (state) => {
    const group = state.splitGroups.find((item) =>
      item.expenses.some((expense) => String(expense.id) === String(expenseId)),
    )
    if (!group) throw new ActionValidationError('Expense not found.')
    const next = group.expenses.filter((expense) => String(expense.id) !== String(expenseId))
    if (next.length === group.expenses.length) invalid('Expense not found.')
    group.expenses = next
    desktopStore.recordDeletion(state, 'splitExpenses', expenseId)
  })
}

export async function deleteSplitGroupAction(id: string | number): Promise<AuthActionResult> {
  return persistMutation('Unable to delete this split group.', (state) => {
    const group = state.splitGroups.find((g) => String(g.id) === String(id))
    const next = state.splitGroups.filter((group) => String(group.id) !== String(id))
    if (next.length === state.splitGroups.length) invalid('Group not found.')
    state.splitGroups = next
    desktopStore.recordDeletion(state, 'splitGroups', id)
    for (const exp of group?.expenses ?? []) {
      desktopStore.recordDeletion(state, 'splitExpenses', exp.id)
    }
  })
}

function matchesFileSignature(bytes: Uint8Array, mimeType: string): boolean {
  if (mimeType === 'application/pdf') {
    return bytes.length >= 5 && String.fromCharCode(...bytes.subarray(0, 5)) === '%PDF-'
  }
  if (mimeType === 'image/jpeg') {
    return bytes.length >= 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff
  }
  return (
    bytes.length >= 8 &&
    bytes[0] === 0x89 &&
    bytes[1] === 0x50 &&
    bytes[2] === 0x4e &&
    bytes[3] === 0x47 &&
    bytes[4] === 0x0d &&
    bytes[5] === 0x0a &&
    bytes[6] === 0x1a &&
    bytes[7] === 0x0a
  )
}

export async function uploadFinancialDocumentAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const title = text(formData.get('title')).slice(0, 120)
  const category = text(formData.get('category')).toLowerCase()
  const renewalAt = text(formData.get('renewalAt'))
  const docKind = text(formData.get('docKind')).toLowerCase() || 'auto'
  const upload = formData.get('file')
  const analysisMimeTypes = new Set([
    ...documentTypes,
    'text/csv',
    'text/plain',
    'application/json',
  ])
  const mimeType = upload instanceof File ? (upload.type || 'text/plain') : ''
  if (
    !profile ||
    title.length < 2 ||
    !documentCategories.includes(category as (typeof documentCategories)[number]) ||
    !(upload instanceof File) ||
    !analysisMimeTypes.has(mimeType) ||
    upload.size <= 0 ||
    upload.size > MAX_DOCUMENT_BYTES ||
    (renewalAt && !validDate(renewalAt))
  ) {
    return { ok: false, error: 'Choose a PDF, JPG, PNG, CSV, TXT, or JSON file under 10 MB.' }
  }

  try {
    if (typeof navigator !== 'undefined' && !navigator.onLine) {
      return { ok: false, error: 'Connect to the internet to upload and analyze documents.' }
    }
    const bytes = new Uint8Array(await upload.arrayBuffer())
    if (bytes.byteLength !== upload.size || bytes.byteLength > MAX_DOCUMENT_BYTES) {
      return { ok: false, error: 'File size exceeds the 10 MB limit.' }
    }
    if (documentTypes.includes(mimeType as (typeof documentTypes)[number]) && !matchesFileSignature(bytes, mimeType)) {
      return { ok: false, error: 'The selected file does not match its PDF, JPG, or PNG type.' }
    }

    const now = new Date().toISOString()
    const docId = crypto.randomUUID()
    const saveResult = await persistMutation('Unable to encrypt and save this document.', (state) => {
      if (!profileExists(state, profile)) invalid('Choose a valid profile.')
      const document: DesktopStoredDocument = {
        id: docId,
        profile,
        title,
        category,
        fileName: upload.name.slice(0, 255),
        fileSize: bytes.byteLength,
        mimeType,
        createdAt: now,
        updatedAt: now,
        renewalAt: renewalAt || null,
        fileData: encodeDocumentBytes(bytes),
      }
      state.documents.unshift(document)
    })
    if (!saveResult.ok) return saveResult
    return {
      ok: true,
      docId,
      title,
      category,
      fileName: upload.name.slice(0, 255),
      mimeType,
      docKind,
    }
  } catch (error) {
    return actionError(error, 'Unable to encrypt and save this document.')
  }
}

export async function runDocumentBackgroundAnalysisAction(input: {
  docId: string
  profile: string | number
  title: string
  category: string
  fileName: string
  mimeType: string
  docKind: string
}): Promise<{
  ok: boolean
  detectedKind?: string
  modelUsed?: string
  accounts?: Array<Record<string, any>>
  transactions?: Array<Record<string, any>>
  holdings?: Array<Record<string, any>>
  investmentTransactions?: Array<Record<string, any>>
  error?: string
}> {
  try {
    const file = desktopStore.getDocumentBytes(input.docId)
    let analysis: Awaited<ReturnType<typeof analyzeDocumentOnBackend>> | null = null
    if (input.docKind !== 'none') {
      analysis = await analyzeDocumentOnBackend({
        fileName: input.fileName,
        mimeType: input.mimeType,
        docKind: input.docKind,
        bytes: file.bytes,
      })
      if (!analysis.ok) {
        return { ok: false, error: analysis.error || 'Document failed backend analysis.' }
      }
    }

    if (getCloudSyncCredentials()?.accessToken) {
      const summaryText = analysis?.ok
        ? `Detected: ${analysis.detectedKind || input.docKind}. Accounts: ${analysis.accounts?.length || 0}, Transactions: ${analysis.transactions?.length || 0}, Holdings: ${analysis.holdings?.length || 0}.`
        : ''
      void uploadProfileDocumentToBackend({
        id: input.docId,
        profileId: String(input.profile),
        title: input.title,
        category: input.category,
        fileName: input.fileName,
        mimeType: input.mimeType,
        bytes: file.bytes,
        extractedSummary: summaryText,
      }).catch(() => {})
    }

    if (!analysis?.ok) {
      return { ok: true, detectedKind: 'stored', accounts: [], transactions: [], holdings: [], investmentTransactions: [] }
    }

    const snapshot = desktopStore.getSnapshot()
    const profileKey = String(input.profile)
    const existingAccounts = (snapshot?.accounts ?? []).filter((a) => String(a.profile) === profileKey)
    const existingTxs = (snapshot?.transactions ?? []).filter((t) => String(t.profile) === profileKey)
    const existingHoldings = (snapshot?.investments ?? []).filter((h) => String(h.profile) === profileKey)

    const accounts = (analysis.accounts ?? []).map((acc) => {
      const name = String(acc?.name || '').trim()
      const alreadyExists = existingAccounts.some(
        (a) =>
          a.name.toLowerCase() === name.toLowerCase() ||
          (acc.lastFour && a.lastFour === String(acc.lastFour)),
      )
      return { ...acc, alreadyExists }
    })

    const transactions = (analysis.transactions ?? []).map((tx) => {
      const amt = Math.round(Number(tx?.amountMinor) || 0)
      const txNote = String(tx?.note || '').toLowerCase()
      const alreadyExists = existingTxs.some(
        (t) => t.amountMinor === amt && (t.note || '').toLowerCase() === txNote,
      )
      return { ...tx, alreadyExists }
    })

    const holdings = (analysis.holdings ?? []).map((row) => {
      const sym = String(row?.symbol || '').toUpperCase()
      const alreadyExists = existingHoldings.some((h) => h.symbol.toUpperCase() === sym)
      return { ...row, alreadyExists }
    })

    return {
      ok: true,
      detectedKind: analysis.detectedKind,
      modelUsed: analysis.modelUsed,
      accounts,
      transactions,
      holdings,
      investmentTransactions: analysis.investmentTransactions ?? [],
    }
  } catch (error) {
    return {
      ok: false,
      error: error instanceof Error ? error.message : 'Unable to analyze document.',
    }
  }
}

export async function applyDocumentAnalysisAction(input: {
  profile: string | number
  title: string
  accounts: Array<Record<string, any>>
  transactions: Array<Record<string, any>>
  holdings: Array<Record<string, any>>
  investmentTransactions: Array<Record<string, any>>
}): Promise<AuthActionResult> {
  const profile = String(input.profile)
  const now = new Date().toISOString()
  return persistMutation('Unable to apply imported document items.', (state) => {
    if (!profileExists(state, profile)) invalid('Choose a valid profile.')

    for (const acc of input.accounts ?? []) {
      const accName = String(acc?.name || '').trim().slice(0, 80)
      const bal = Number(acc?.balanceMinor)
      if (!accName || !Number.isFinite(bal)) continue
      const existingAcc = state.accounts.find(
        (a) =>
          String(a.profile) === profile &&
          (a.name.toLowerCase() === accName.toLowerCase() ||
            (acc.lastFour && a.lastFour === String(acc.lastFour))),
      )
      if (existingAcc) {
        existingAcc.balanceMinor = Math.round(bal)
      } else {
        state.accounts.unshift({
          id: crypto.randomUUID(),
          profile,
          name: accName,
          institution: String(acc?.institution || 'Bank').slice(0, 80),
          type: ['bank', 'credit-card', 'cash', 'investment'].includes(acc?.type) ? acc.type : 'bank',
          currency: String(acc?.currency || 'INR').slice(0, 8),
          balanceMinor: Math.round(bal),
          lastFour: acc?.lastFour ? String(acc.lastFour).slice(0, 4) : null,
        })
      }
    }

    const defaultAccountId = state.accounts.find((a) => String(a.profile) === profile)?.id
    if (defaultAccountId) {
      for (const tx of input.transactions ?? []) {
        const amountMinor = Number(tx?.amountMinor)
        if (!Number.isFinite(amountMinor) || amountMinor <= 0) continue
        const matchedAcc = tx?.accountName
          ? state.accounts.find(
              (a) =>
                String(a.profile) === profile &&
                a.name.toLowerCase().includes(String(tx.accountName).toLowerCase()),
            )
          : null
        state.transactions.unshift({
          id: crypto.randomUUID(),
          profile,
          account: matchedAcc?.id ?? defaultAccountId,
          type: tx?.type === 'income' ? 'income' : 'expense',
          amountMinor: Math.round(amountMinor),
          category: String(tx?.category || 'General').slice(0, 40),
          note: String(tx?.note || input.title).slice(0, 140),
          createdAt: now,
        occurredAt: tx?.occurredAt || now,
        })
      }
    }

    state.investments = state.investments ?? []
    state.investmentTransactions = state.investmentTransactions ?? []
    for (const row of input.holdings ?? []) {
      const symbol = String(row?.symbol || '').toUpperCase().slice(0, 50)
      const qty = Number(row?.quantity)
      const avgMinor = Number(row?.avgPriceMinor)
      if (!symbol || !Number.isFinite(qty) || qty <= 0 || !Number.isFinite(avgMinor) || avgMinor <= 0) continue
      const curMinor =
        Number(row?.currentPriceMinor) > 0 ? Math.round(Number(row.currentPriceMinor)) : Math.round(avgMinor)
      const existing = state.investments.find((h) => String(h.profile) === profile && h.symbol === symbol)
      if (existing) {
        existing.quantity = qty
        existing.avgPriceMinor = Math.round(avgMinor)
        existing.currentPriceMinor = curMinor
        existing.priceSource = 'report-import'
        existing.updatedAt = now
      } else {
        state.investments.unshift({
          id: crypto.randomUUID(),
          profile,
          symbol,
          name: String(row?.name || symbol).slice(0, 120),
          assetType: ['stock', 'mf', 'etf', 'gold', 'bond'].includes(row?.assetType) ? row.assetType : 'stock',
          exchange: row?.assetType === 'mf' ? 'AMFI' : 'NSE',
          currency: 'INR',
          quantity: qty,
          avgPriceMinor: Math.round(avgMinor),
          currentPriceMinor: curMinor,
          priceSource: 'report-import',
          lastQuoteAt: now,
          hidden: false,
          createdAt: now,
          updatedAt: now,
        })
      }
    }

    for (const itx of input.investmentTransactions ?? []) {
      const symbol = String(itx?.symbol || '').toUpperCase().slice(0, 50)
      const qty = Number(itx?.quantity)
      const priceMinor = Number(itx?.priceMinor)
      if (!symbol || !Number.isFinite(qty) || qty <= 0 || !Number.isFinite(priceMinor) || priceMinor <= 0) continue
      state.investmentTransactions.unshift({
        id: crypto.randomUUID(),
        profile,
        symbol,
        assetType: ['stock', 'mf', 'etf', 'gold', 'bond'].includes(itx?.assetType) ? itx.assetType : 'stock',
        action: ['buy', 'sell', 'sip', 'dividend'].includes(itx?.action) ? itx.action : 'buy',
        quantity: qty,
        priceMinor: Math.round(priceMinor),
        currency: 'INR',
        occurredAt: itx?.occurredAt || now,
        source: 'report-import',
      })
    }
  })
}

export async function deleteDocumentAction(id: string | number): Promise<AuthActionResult> {
  const res = await persistMutation('Unable to delete this document.', (state) => {
    const next = state.documents.filter((document) => String(document.id) !== String(id))
    if (next.length === state.documents.length) invalid('Document not found.')
    state.documents = next
    desktopStore.recordDeletion(state, 'documents', id)
  })
  if (res.ok && getCloudSyncCredentials()?.accessToken) {
    await deleteProfileDocumentOnBackend(getCloudSyncCredentials()?.profileId || '', String(id)).catch(() => {})
  }
  return res
}

export async function prepareChatAttachmentsAction(
  docIds: Array<string | number>,
): Promise<ChatAttachmentPayload[]> {
  const snapshot = desktopStore.getSnapshot()
  if (!snapshot) return []
  const attachments: ChatAttachmentPayload[] = []
  for (const rawId of docIds.slice(0, 5)) {
    const meta = snapshot.documents.find((d) => String(d.id) === String(rawId))
    if (!meta) continue
    try {
      const file = desktopStore.getDocumentBytes(rawId)
      attachments.push({
        id: String(meta.id),
        title: meta.title,
        category: meta.category,
        mimeType: file.mimeType,
        base64Content: encodeDocumentBytes(file.bytes),
      })
    } catch {
      attachments.push({
        id: String(meta.id),
        title: meta.title,
        category: meta.category,
        mimeType: meta.mimeType,
      })
    }
  }
  return attachments
}

export async function getDocumentAccessAction(
  id: string | number,
  mode: 'preview' | 'download',
): Promise<DocumentAccessActionResult> {
  if (mode !== 'preview' && mode !== 'download') {
    return { ok: false, error: 'Choose a valid document access mode.' }
  }
  try {
    let document = desktopStore.getDocumentBytes(id)
    if (!document.hasLocalBytes) {
      const hydrated = await decryptAndHydrateDocument(String(id))
      if (!hydrated.ok) {
        return { ok: false, error: hydrated.error || 'Document bytes are stored in the cloud; connect to download.' }
      }
      document = desktopStore.getDocumentBytes(id)
    }
    const dataUrl = `data:${document.mimeType};base64,${encodeDocumentBytes(document.bytes)}`
    return {
      ok: true,
      dataUrl,
      previewUrl: dataUrl,
      downloadUrl: dataUrl,
      fileName: document.fileName,
      mimeType: document.mimeType,
      mode,
    }
  } catch (error) {
    return actionError(error, 'Unable to decrypt this document.')
  }
}

export async function recordValuationAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const account = text(formData.get('account'))
  const amount = text(formData.get('amount'))
  const note = text(formData.get('note')).slice(0, 140) || null
  if (!profile || !account || !moneyPattern.test(amount) || Number(amount) < 0) {
    return { ok: false, error: 'Enter a valid valuation amount and select an investment account.' }
  }
  const amountMinor = Math.round(Number(amount) * 100)
  return persistMutation('Unable to save this valuation.', (state) => {
    const target = state.accounts.find((item) => String(item.id) === account)
    if (!target || String(target.profile) !== profile || target.type !== 'investment') {
      throw new ActionValidationError('Choose a valid account belonging to this profile.')
    }
    target.balanceMinor = amountMinor
    state.valuationSnapshots = state.valuationSnapshots ?? []
    const totalHoldingsValue = (state.investments ?? [])
      .filter((h) => String(h.profile) === profile && !h.hidden)
      .reduce((sum, h) => sum + Math.round(h.quantity * h.currentPriceMinor), 0)
    const totalHoldingsCost = (state.investments ?? [])
      .filter((h) => String(h.profile) === profile && !h.hidden)
      .reduce((sum, h) => sum + Math.round(h.quantity * h.avgPriceMinor), 0)
    const totalInvAccounts = state.accounts
      .filter((a) => String(a.profile) === profile && a.type === 'investment')
      .reduce((sum, a) => sum + a.balanceMinor, 0)
    state.valuationSnapshots.push({
      id: crypto.randomUUID(),
      profile,
      totalValueMinor: totalHoldingsValue + totalInvAccounts,
      totalCostMinor: totalHoldingsCost + totalInvAccounts,
      recordedAt: new Date().toISOString(),
      note,
    })
  })
}

export async function toggleDocumentOfflinePinAction(
  id: string | number,
  pinned: boolean,
): Promise<AuthActionResult> {
  return persistMutation('Unable to update document offline pin.', (state) => {
    if (!state.documents.some((document) => String(document.id) === String(id))) {
      invalid('Document not found.')
    }
    const pins = new Set((state as any).pinnedDocumentIds?.map(String) || [])
    if (pinned) {
      pins.add(String(id))
    } else {
      pins.delete(String(id))
    }
    ;(state as any).pinnedDocumentIds = Array.from(pins)
  })
}

export async function linkCloudAccountAction(
  email: string,
  password: string,
): Promise<AuthActionResult> {
  const cleanEmail = email.trim().toLowerCase()
  if (!validEmail(cleanEmail)) {
    return { ok: false, error: 'Enter a valid email address.' }
  }
  if (!password) {
    return { ok: false, error: 'Enter your FinGrow account password to link this device.' }
  }

  const backendUrl = getBackendBaseUrl()
  clearCloudSyncCredentials()
  try {

    const res = await fetch(`${backendUrl}/v1/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: cleanEmail, password }),
      signal: typeof AbortSignal !== 'undefined' && AbortSignal.timeout ? AbortSignal.timeout(10000) : undefined,
    })
    const data = await res.json().catch(() => ({}))
    if (!res.ok || typeof data.accessToken !== 'string') {
      return {
        ok: false,
        error: typeof data.error === 'string' ? data.error : 'Cloud sign-in failed. Check your email and password.',
      }
    }
    const activeProfile = Array.isArray(data.profiles) ? data.profiles[0] : null
    if (!activeProfile?.id || !activeProfile.syncSalt) {
      return { ok: false, error: 'This account does not have a sync profile yet.' }
    }
    await unlockSyncKey(password, activeProfile.syncSalt, activeProfile.id)
    saveCloudSyncCredentials({
      accessToken: data.accessToken,
      userId: typeof data.user?.id === 'string' ? data.user.id : '',
      email: cleanEmail,
      profileId: activeProfile.id,
      syncSalt: activeProfile.syncSalt,
      revision: 0,
      baseline: null,
    })
    setLinkedCloudAccount({
      linked: true,
      email: cleanEmail,
      backendUrl,
      linkedAt: new Date().toISOString(),
    })
    return { ok: true }
  } catch {
    return { ok: false, error: `Could not reach FinGrow backend at ${backendUrl}. Check your connection.` }
  }
}

export async function syncProfileOperationsAction(
  _profileId: string | number,
  _operations: Array<{
    opId: string
    type: string
    payload: Record<string, any>
    clientTimestamp: string
  }>,
): Promise<{
  ok: boolean
  error?: string
  acknowledgedOpIds: string[]
  serverRevision: number
  serverTimestamp: string
}> {

  return {
    ok: false,
    error: 'Operation sync is unavailable. Use encrypted snapshot sync instead.',
    acknowledgedOpIds: [],
    serverRevision: 0,
    serverTimestamp: new Date().toISOString(),
  }
}

function investmentMinor(amount: number, currency: string): number {
  return Math.round(amount * 10 ** currencyDecimalDigits(currency))
}

export async function createInvestmentHoldingAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const symbol = text(formData.get('symbol')).toUpperCase().slice(0, 50)
  const name = text(formData.get('name')).slice(0, 120) || symbol
  const assetType = (text(formData.get('assetType')).toLowerCase() || 'stock') as
    | 'stock'
    | 'mf'
    | 'etf'
    | 'gold'
    | 'silver'
    | 'crypto'
    | 'reit'
    | 'bond'
    | 'cash'
  const exchange = text(formData.get('exchange')).toUpperCase().slice(0, 20) || (assetType === 'mf' ? 'AMFI' : 'NSE')
  const currency = text(formData.get('currency')).toUpperCase().slice(0, 8) || 'INR'
  const schemeCode = text(formData.get('schemeCode')).slice(0, 20)
  const quantity = Number(text(formData.get('quantity')))
  const avgPrice = Number(text(formData.get('avgPrice')))
  const currentPriceRaw = text(formData.get('currentPrice'))
  const currentPrice = currentPriceRaw ? Number(currentPriceRaw) : avgPrice
  const priceSourceRaw = text(formData.get('priceSource'))
  const priceSource = priceSourceRaw === 'backend-live' ? 'backend-live' : 'manual'
  const purchaseDate = text(formData.get('purchaseDate')) || null
  const folioNumber = text(formData.get('folioNumber')).slice(0, 40) || undefined
  const investmentMode = (text(formData.get('investmentMode')) || undefined) as 'onetime' | 'sip' | undefined
  const sipAmountRaw = text(formData.get('sipAmount'))
  const sipAmount = sipAmountRaw ? Number(sipAmountRaw) : 0
  const stepUpPctRaw = text(formData.get('stepUpPct'))
  const stepUpPct = stepUpPctRaw ? Number(stepUpPctRaw) : undefined
  const sipDayRaw = text(formData.get('sipDay'))
  const sipDay = sipDayRaw ? Number(sipDayRaw) : 0
  const sipStartDate = text(formData.get('sipStartDate')) || null
  const goldPurity = (text(formData.get('goldPurity')) || undefined) as '24k' | '22k' | undefined
  const couponRateRaw = text(formData.get('couponRatePct'))
  const couponRatePct = couponRateRaw ? Number(couponRateRaw) : undefined
  const maturityAt = text(formData.get('maturityAt')) || null
  const payoutMode = (text(formData.get('payoutMode')) || undefined) as
    | 'monthly'
    | 'quarterly'
    | 'half-yearly'
    | 'annual'
    | 'cumulative'
    | undefined

  if (!profile || !symbol || !Number.isFinite(quantity) || quantity <= 0 || !Number.isFinite(avgPrice) || avgPrice <= 0) {
    return { ok: false, error: 'Enter a valid symbol, quantity, and average buy price.' }
  }

  const avgPriceMinor = investmentMinor(avgPrice, currency)
  const currentPriceMinor = Number.isFinite(currentPrice) && currentPrice > 0 ? investmentMinor(currentPrice, currency) : avgPriceMinor
  const now = new Date().toISOString()
  const parsedPurchase = purchaseDate ? new Date(purchaseDate) : null
  const occurredAt = parsedPurchase && !Number.isNaN(parsedPurchase.getTime()) ? parsedPurchase.toISOString() : now

  return persistMutation('Unable to save investment holding.', (state) => {
    if (!profileExists(state, profile)) invalid('Choose a valid profile.')
    state.investments = state.investments ?? []
    state.investmentTransactions = state.investmentTransactions ?? []
    const holdingId = crypto.randomUUID()
    if (!Number.isSafeInteger(avgPriceMinor) || avgPriceMinor <= 0 || !Number.isSafeInteger(currentPriceMinor)) invalid('Enter a valid price for this currency.')
    state.investments.unshift({
      id: holdingId,
      profile,
      symbol,
      name,
      assetType,
      exchange,
      currency,
      schemeCode: schemeCode || undefined,
      quantity,
      avgPriceMinor,
      currentPriceMinor,
      priceSource,
      lastQuoteAt: now,
      purchaseDate,
      folioNumber,
      investmentMode,
      sipAmountMinor: Number.isFinite(sipAmount) && sipAmount > 0 ? investmentMinor(sipAmount, currency) : undefined,
      stepUpPct: Number.isFinite(stepUpPct) && stepUpPct! > 0 ? stepUpPct : undefined,
      sipDay: Number.isFinite(sipDay) && sipDay >= 1 && sipDay <= 28 ? sipDay : undefined,
      sipStartDate,
      goldPurity,
      couponRatePct,
      maturityAt,
      payoutMode,
      hidden: false,
      createdAt: now,
      updatedAt: now,
    })
    state.investmentTransactions.unshift({
      id: crypto.randomUUID(),
      profile,
      holdingId,
      symbol,
      assetType,
      action: investmentMode === 'sip' || sipAmount > 0 ? 'sip' : 'buy',
      quantity,
      priceMinor: avgPriceMinor,
      currency,
      occurredAt,
      note: `Initial ${assetType.toUpperCase()} position`,
      source: 'manual',
    })
  })
}

export async function recordInvestmentTransactionAction(formData: FormData): Promise<AuthActionResult> {
  const profile = text(formData.get('profile'))
  const holdingId = text(formData.get('holdingId'))
  const action = (text(formData.get('action')).toLowerCase() || 'buy') as 'buy' | 'sell' | 'sip' | 'dividend'
  const quantity = Number(text(formData.get('quantity')))
  const price = Number(text(formData.get('price')))
  const occurredAt = text(formData.get('occurredAt')) || new Date().toISOString()
  const note = text(formData.get('note')).slice(0, 140)

  if (!profile || !holdingId || !Number.isFinite(quantity) || quantity <= 0 || !Number.isFinite(price) || price <= 0) {
    return { ok: false, error: 'Enter a valid quantity and price.' }
  }
  const now = new Date().toISOString()

  return persistMutation('Unable to record investment transaction.', (state) => {
    state.investments = state.investments ?? []
    state.investmentTransactions = state.investmentTransactions ?? []
    const holding = state.investments.find((item) => String(item.id) === holdingId && String(item.profile) === profile)
    if (!holding) throw new DesktopStoreError('Investment holding not found.', 'NOT_FOUND')

    const priceMinor = investmentMinor(price, holding.currency)
    if (!Number.isSafeInteger(priceMinor) || priceMinor <= 0) invalid('Enter a valid price for this currency.')
    if (action === 'buy' || action === 'sip') {
      const prevCost = holding.quantity * holding.avgPriceMinor
      const newQty = holding.quantity + quantity
      holding.avgPriceMinor = Math.round((prevCost + quantity * priceMinor) / newQty)
      holding.quantity = Number(newQty.toFixed(6))
      holding.updatedAt = now
    } else if (action === 'sell') {
      if (quantity > holding.quantity) invalid('Sell quantity exceeds held units.')
      holding.quantity = Number((holding.quantity - quantity).toFixed(6))
      holding.updatedAt = now
    }

    state.investmentTransactions.unshift({
      id: crypto.randomUUID(),
      profile,
      holdingId: holding.id,
      symbol: holding.symbol,
      assetType: holding.assetType,
      action,
      quantity,
      priceMinor,
      currency: holding.currency,
      occurredAt,
      note: note || undefined,
      source: 'manual',
    })
  })
}

export async function updateInvestmentHoldingAction(formData: FormData): Promise<AuthActionResult> {
  const holdingId = text(formData.get('holdingId'))
  const symbol = text(formData.get('symbol')).toUpperCase().slice(0, 50)
  const name = text(formData.get('name')).slice(0, 120) || symbol
  const assetType = (text(formData.get('assetType')).toLowerCase() || 'stock') as
    | 'stock'
    | 'mf'
    | 'etf'
    | 'gold'
    | 'silver'
    | 'crypto'
    | 'reit'
    | 'bond'
    | 'cash'
  const exchange = text(formData.get('exchange')).toUpperCase().slice(0, 20) || 'NSE'
  const currency = text(formData.get('currency')).toUpperCase().slice(0, 8) || 'INR'
  const quantity = Number(text(formData.get('quantity')))
  const avgPrice = Number(text(formData.get('avgPrice')))
  const currentPriceRaw = text(formData.get('currentPrice'))
  const currentPrice = currentPriceRaw ? Number(currentPriceRaw) : avgPrice
  const purchaseDate = text(formData.get('purchaseDate')) || null
  const folioNumber = text(formData.get('folioNumber')).slice(0, 40) || undefined
  const investmentMode = (text(formData.get('investmentMode')) || undefined) as 'onetime' | 'sip' | undefined
  const sipAmountRaw = text(formData.get('sipAmount'))
  const sipAmount = sipAmountRaw ? Number(sipAmountRaw) : 0
  const stepUpPctRaw = text(formData.get('stepUpPct'))
  const stepUpPct = stepUpPctRaw ? Number(stepUpPctRaw) : undefined
  const sipDayRaw = text(formData.get('sipDay'))
  const sipDay = sipDayRaw ? Number(sipDayRaw) : 0
  const sipStartDate = text(formData.get('sipStartDate')) || null
  const goldPurity = (text(formData.get('goldPurity')) || undefined) as '24k' | '22k' | undefined
  const couponRateRaw = text(formData.get('couponRatePct'))
  const couponRatePct = couponRateRaw ? Number(couponRateRaw) : undefined
  const maturityAt = text(formData.get('maturityAt')) || null
  const payoutMode = (text(formData.get('payoutMode')) || undefined) as
    | 'monthly'
    | 'quarterly'
    | 'half-yearly'
    | 'annual'
    | 'cumulative'
    | undefined

  if (!holdingId || !symbol || !Number.isFinite(quantity) || quantity <= 0 || !Number.isFinite(avgPrice) || avgPrice <= 0) {
    return { ok: false, error: 'Enter a valid symbol, quantity, and average buy price.' }
  }

  return persistMutation('Unable to update investment holding.', (state) => {
    state.investments = state.investments ?? []
    const existing = state.investments.find((item) => String(item.id) === String(holdingId))
    if (!existing) throw new DesktopStoreError('Investment holding not found.', 'NOT_FOUND')
    existing.symbol = symbol
    existing.name = name
    existing.assetType = assetType
    existing.exchange = exchange
    existing.currency = currency
    existing.quantity = quantity
    existing.avgPriceMinor = investmentMinor(avgPrice, currency)
    existing.currentPriceMinor =
      Number.isFinite(currentPrice) && currentPrice > 0 ? investmentMinor(currentPrice, currency) : existing.avgPriceMinor
    existing.purchaseDate = purchaseDate
    existing.folioNumber = folioNumber
    existing.investmentMode = investmentMode
    existing.sipAmountMinor = Number.isFinite(sipAmount) && sipAmount > 0 ? investmentMinor(sipAmount, currency) : undefined
    existing.stepUpPct = Number.isFinite(stepUpPct) && stepUpPct! > 0 ? stepUpPct : undefined
    existing.sipDay = Number.isFinite(sipDay) && sipDay >= 1 && sipDay <= 28 ? sipDay : undefined
    existing.sipStartDate = sipStartDate
    existing.goldPurity = goldPurity
    existing.couponRatePct = couponRatePct
    existing.maturityAt = maturityAt
    existing.payoutMode = payoutMode
    existing.updatedAt = new Date().toISOString()
  })
}

export async function toggleInvestmentVisibilityAction(holdingId: string | number): Promise<AuthActionResult> {
  return persistMutation('Unable to update visibility.', (state) => {
    state.investments = state.investments ?? []
    const holding = state.investments.find((item) => String(item.id) === String(holdingId))
    if (!holding) throw new DesktopStoreError('Investment holding not found.', 'NOT_FOUND')
    holding.hidden = !holding.hidden
    holding.updatedAt = new Date().toISOString()
  })
}

export async function deleteInvestmentHoldingAction(holdingId: string | number): Promise<AuthActionResult> {
  return persistMutation('Unable to delete holding.', (state) => {
    state.investments = state.investments ?? []
    const idx = state.investments.findIndex((item) => String(item.id) === String(holdingId))
    if (idx < 0) invalid('Investment holding not found.')
    state.investments.splice(idx, 1)
    desktopStore.recordDeletion(state, 'investments', holdingId)
  })
}

export async function refreshInvestmentQuotesAction(profile: string | number): Promise<AuthActionResult> {
  if (typeof navigator !== 'undefined' && !navigator.onLine) {
    return { ok: false, error: 'Offline — connect to the internet to refresh live quotes via backend.' }
  }
  const snapshot = desktopStore.getSnapshot()
  const holdings = (snapshot?.investments ?? []).filter(
    (item) => String(item.profile) === String(profile) && item.assetType !== 'bond' && item.assetType !== 'cash',
  )

  const res = await fetchMarketQuotesFromBackend(
    holdings.map((h) => ({
      symbol: h.symbol,
      exchange: h.exchange,
      assetType: h.assetType,
      schemeCode: h.schemeCode,
    })),
  )
  if (!res.ok) {
    return { ok: false, error: res.error || 'Unable to refresh quotes from backend.' }
  }
  if (!holdings.length) {
    return { ok: true, metals: res.metals, fxRates: res.fxRates }
  }

  const saved = await persistMutation('Unable to save refreshed market quotes.', (state) => {
    state.investments = state.investments ?? []
    const now = res.fetchedAt || new Date().toISOString()
    for (const holding of state.investments) {
      if (String(holding.profile) !== String(profile)) continue
      const quote = res.quotes?.[holding.symbol]
      if (quote && Number.isFinite(quote.priceMinor) && quote.priceMinor > 0) {
        holding.currentPriceMinor = quote.priceMinor
        holding.priceSource = quote.quoteType === 'live' ? 'backend-live' : 'backend-eod'
        holding.lastQuoteAt = now
        holding.updatedAt = now
      }
    }
  })
  if (!saved.ok) return saved
  return { ...saved, metals: res.metals, fxRates: res.fxRates }
}

export async function importInvestmentReportAction(formData: FormData): Promise<AuthActionResult & { importedCount?: number; warnings?: string[] }> {
  if (typeof navigator !== 'undefined' && !navigator.onLine) {
    return { ok: false, error: 'Offline — connect to upload and scan CAS/broker reports.' }
  }
  const profile = text(formData.get('profile'))
  const reportType = (text(formData.get('reportType')).toLowerCase() || 'cas') as 'cas' | 'broker' | 'holdings'
  const upload = formData.get('file')
  if (!profile || !(upload instanceof File) || upload.size <= 0 || upload.size > MAX_DOCUMENT_BYTES) {
    return { ok: false, error: 'Select a valid CAS/broker report file (PDF, CSV, TXT, JSON, or image).' }
  }

  const bytes = new Uint8Array(await upload.arrayBuffer())
  const scanRes = await importInvestmentReportOnBackend({
    fileName: upload.name.slice(0, 255),
    mimeType: upload.type || 'text/plain',
    reportType,
    bytes,
  })
  if (!scanRes.ok) {
    return { ok: false, error: scanRes.error || 'Report scan failed.' }
  }

  const importedHoldings = scanRes.holdings ?? []
  const importedTxs = scanRes.transactions ?? []
  const now = new Date().toISOString()

  const persistRes = await persistMutation('Unable to save imported holdings.', (state) => {
    if (!profileExists(state, profile)) invalid('Choose a valid profile.')
    state.investments = state.investments ?? []
    state.investmentTransactions = state.investmentTransactions ?? []

    for (const row of importedHoldings) {
      const symbol = String(row.symbol || '').toUpperCase().slice(0, 50)
      const qty = Number(row.quantity)
      const avgMinor = Number(row.avgPriceMinor)
      if (!symbol || !Number.isFinite(qty) || qty <= 0 || !Number.isFinite(avgMinor) || avgMinor <= 0) continue

      const existing = state.investments.find(
        (h) => String(h.profile) === profile && h.symbol === symbol,
      )
      if (existing) {
        existing.quantity = qty
        existing.avgPriceMinor = Math.round(avgMinor)
        if (Number(row.currentPriceMinor) > 0) {
          existing.currentPriceMinor = Math.round(Number(row.currentPriceMinor))
        }
        existing.priceSource = 'report-import'
        existing.updatedAt = now
      } else {
        state.investments.unshift({
          id: crypto.randomUUID(),
          profile,
          symbol,
          name: String(row.name || symbol).slice(0, 120),
          assetType: row.assetType || 'stock',
          exchange: row.assetType === 'mf' ? 'AMFI' : 'NSE',
          currency: 'INR',
          quantity: qty,
          avgPriceMinor: Math.round(avgMinor),
          currentPriceMinor: Number(row.currentPriceMinor) > 0 ? Math.round(Number(row.currentPriceMinor)) : Math.round(avgMinor),
          priceSource: 'report-import',
          lastQuoteAt: now,
          hidden: false,
          createdAt: now,
          updatedAt: now,
        })
      }
    }

    for (const tx of importedTxs) {
      const symbol = String(tx.symbol || '').toUpperCase().slice(0, 50)
      const qty = Number(tx.quantity)
      const priceMinor = Number(tx.priceMinor)
      if (!symbol || !Number.isFinite(qty) || qty <= 0 || !Number.isFinite(priceMinor) || priceMinor <= 0) continue
      state.investmentTransactions.unshift({
        id: crypto.randomUUID(),
        profile,
        symbol,
        assetType: tx.assetType || 'stock',
        action: tx.action || 'buy',
        quantity: qty,
        priceMinor: Math.round(priceMinor),
        currency: 'INR',
        occurredAt: tx.occurredAt || now,
        source: 'report-import',
      })
    }
  })

  if (!persistRes.ok) return persistRes
  return {
    ok: true,
    importedCount: importedHoldings.length,
    warnings: scanRes.warnings,
  }
}
