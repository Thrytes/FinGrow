import type {
  FinGrowAccount,
  FinGrowCard,
  FinGrowDocument,
  FinGrowInvestmentHolding,
  FinGrowInvestmentTransaction,
  FinGrowPlan,
  FinGrowPreferences,
  FinGrowProfile,
  FinGrowSplitExpense,
  FinGrowSplitGroup,
  FinGrowTransaction,
  FinGrowUser,
} from '../app/(frontend)/FinGrowApp'

const DATABASE_NAME = 'fingrow-desktop-vaults'
const DATABASE_VERSION = 1
const VAULT_STORE = 'vaults'
const VAULT_VERSION = 1
const PBKDF2_ITERATIONS = 600_000
const REMEMBERED_USER_KEY = 'fingrow_remembered_user'
const LEGACY_KEYS = [
  'fingrow_desktop_user',
  'fingrow_desktop_profiles',
  'fingrow_desktop_accounts',
  'fingrow_desktop_cards',
  'fingrow_desktop_transactions',
  'fingrow_desktop_preferences',
  'fingrow_desktop_plans',
  'fingrow_desktop_groups',
  'fingrow_desktop_documents',
] as const

export const MAX_DOCUMENT_BYTES = 10 * 1024 * 1024

const DEFAULT_PREFERENCES: FinGrowPreferences = {
  autoLockMinutes: '3',
  privacyMode: false,
  localAI: true,
  notifications: true,
  density: 'comfortable',
}

export type DesktopTransaction = FinGrowTransaction & {
  destinationAccount?: string | number | null
}

export type DesktopSplitExpense = FinGrowSplitExpense & {
  settledAt?: string | null
}

export type DesktopSplitGroup = Omit<FinGrowSplitGroup, 'expenses'> & {
  expenses: DesktopSplitExpense[]
}

export type DesktopDocumentSummary = FinGrowDocument & {
  fileName: string
  fileSize: number
  mimeType: string
  renewalAt?: string | null
  updatedAt: string
}

export type DesktopStoredDocument = DesktopDocumentSummary & {
  fileData: string
  syncedAt?: string | null
  localPruned?: boolean
}

export type DesktopValuationSnapshot = {
  id: string
  profile: string | number
  totalValueMinor: number
  totalCostMinor: number
  recordedAt: string
  note?: string | null
}

export type DesktopSyncState = {
  baseline?: unknown | null
  revision?: number
  tombstones?: Record<string, string[]>
  lastSyncedAt?: string | null
  lastError?: string | null
}

export type DesktopCloudSession = {
  accessToken: string
  userId: string
  email: string
  profileId: string
  syncSalt: string
  deviceId?: string
}

export type DesktopVaultState = {
  version: number
  currentUser: FinGrowUser
  profiles: FinGrowProfile[]
  accounts: FinGrowAccount[]
  cards: FinGrowCard[]
  transactions: DesktopTransaction[]
  preferences: FinGrowPreferences
  plans: FinGrowPlan[]
  splitGroups: DesktopSplitGroup[]
  documents: DesktopStoredDocument[]
  investments?: FinGrowInvestmentHolding[]
  investmentTransactions?: FinGrowInvestmentTransaction[]
  valuationSnapshots?: DesktopValuationSnapshot[]
  recurringRules?: Array<Record<string, any>>
  categoryBudgets?: Array<Record<string, any>>
  goalBuckets?: Array<Record<string, any>>
  syncState?: DesktopSyncState
  cloudSession?: DesktopCloudSession | null

  syncPreservedCollections?: Record<string, Array<Record<string, unknown> & { id: string | number }>>
  privateUiCache?: Record<string, unknown>
  legacyImportedAt?: string
}

export type DesktopVaultSnapshot = Omit<DesktopVaultState, 'documents' | 'legacyImportedAt'> & {
  documents: DesktopDocumentSummary[]
}

export type RememberedDesktopUser = {
  name: string
  email: string
}

type VaultRecord = {
  email: string
  format: number
  iterations: number
  salt: ArrayBuffer
  iv: ArrayBuffer
  ciphertext: ArrayBuffer
}

type CreateVaultInput = {
  email: string
  fullName: string
  password: string
  remember?: boolean
  importLegacy?: boolean
  overwrite?: boolean
}

type UnlockVaultInput = {
  email: string
  password: string
  remember?: boolean
  importLegacy?: boolean
}

export type DesktopStoreErrorCode =
  | 'ALREADY_EXISTS'
  | 'CORRUPT_VAULT'
  | 'INVALID_CREDENTIALS'
  | 'INVALID_STATE'
  | 'NOT_FOUND'
  | 'NOT_INITIALIZED'
  | 'STORAGE_UNAVAILABLE'
  | 'VAULT_LOCKED'

export class DesktopStoreError extends Error {
  constructor(
    message: string,
    readonly code: DesktopStoreErrorCode,
  ) {
    super(message)
    this.name = 'DesktopStoreError'
  }
}

const encoder = new TextEncoder()
const decoder = new TextDecoder('utf-8', { fatal: true })
const uuidPattern = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i
const isValidEmail = (email: string): boolean => {
  if (!email || email.length > 254 || /\s/.test(email)) return false
  const at = email.indexOf('@')
  if (at <= 0 || at !== email.lastIndexOf('@')) return false
  const domain = email.slice(at + 1)
  const dot = domain.indexOf('.')
  return dot > 0 && dot < domain.length - 1 && !domain.includes('..')
}
const emailPattern = { test: isValidEmail }

let databasePromise: Promise<IDBDatabase> | null = null
let initializationPromise: Promise<void> | null = null
let initialized = false
let unloadHandlerInstalled = false
let unlockedKey: CryptoKey | null = null
let unlockedEmail: string | null = null
let unlockedSalt: Uint8Array | null = null
let unlockedIterations = PBKDF2_ITERATIONS
let unlockedState: DesktopVaultState | null = null
let sessionGeneration = 0
let mutationQueue: Promise<unknown> = Promise.resolve()

const normalizeEmail = (email: string) => email.trim().toLowerCase()
const isObject = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value)
const asString = (value: unknown, maxLength = 200) =>
  typeof value === 'string' ? value.trim().slice(0, maxLength) : ''
const asFiniteNumber = (value: unknown) =>
  typeof value === 'number' && Number.isFinite(value) ? value : null
const asArray = (value: unknown) => (Array.isArray(value) ? value : [])
const newID = () => crypto.randomUUID()

function clone<T>(value: T): T {
  return structuredClone(value)
}

function clearUnlockedState(): void {
  unlockedKey = null
  unlockedEmail = null
  unlockedSalt = null
  unlockedIterations = PBKDF2_ITERATIONS
  unlockedState = null
  sessionGeneration += 1

  if (typeof localStorage !== 'undefined') {
    try {
      const stale: string[] = []
      for (let i = 0; i < localStorage.length; i += 1) {
        const key = localStorage.key(i)
        if (key?.startsWith('fingrow:ai_chats:')) stale.push(key)
      }
      for (const key of stale) localStorage.removeItem(key)
    } catch {}
  }
}

function notify(): void {
  if (typeof window !== 'undefined') {
    window.dispatchEvent(new CustomEvent('fingrow:sync'))
  }
}

function openDatabase(): Promise<IDBDatabase> {
  if (databasePromise) return databasePromise
  if (typeof indexedDB === 'undefined') {
    return Promise.reject(
      new DesktopStoreError('Encrypted desktop storage is unavailable.', 'STORAGE_UNAVAILABLE'),
    )
  }

  databasePromise = new Promise((resolve, reject) => {
    const request = indexedDB.open(DATABASE_NAME, DATABASE_VERSION)
    request.onupgradeneeded = () => {
      const database = request.result
      if (!database.objectStoreNames.contains(VAULT_STORE)) {
        database.createObjectStore(VAULT_STORE, { keyPath: 'email' })
      }
    }
    request.onerror = () => {
      databasePromise = null
      reject(
        new DesktopStoreError(
          'Encrypted desktop storage could not be opened.',
          'STORAGE_UNAVAILABLE',
        ),
      )
    }
    request.onblocked = () => {
      databasePromise = null
      reject(
        new DesktopStoreError(
          'Close other FinGrow windows before opening the encrypted vault.',
          'STORAGE_UNAVAILABLE',
        ),
      )
    }
    request.onsuccess = () => {
      const database = request.result
      database.onversionchange = () => database.close()
      resolve(database)
    }
  })

  return databasePromise
}

async function getVaultRecord(email: string): Promise<VaultRecord | undefined> {
  const database = await openDatabase()
  return new Promise((resolve, reject) => {
    const transaction = database.transaction(VAULT_STORE, 'readonly')
    const request = transaction.objectStore(VAULT_STORE).get(email)
    request.onsuccess = () => resolve(request.result as VaultRecord | undefined)
    request.onerror = () =>
      reject(new DesktopStoreError('The encrypted vault could not be read.', 'STORAGE_UNAVAILABLE'))
  })
}

async function putVaultRecord(record: VaultRecord): Promise<void> {
  const database = await openDatabase()
  await new Promise<void>((resolve, reject) => {
    const transaction = database.transaction(VAULT_STORE, 'readwrite')
    transaction.objectStore(VAULT_STORE).put(record)
    transaction.oncomplete = () => resolve()
    transaction.onerror = () =>
      reject(
        new DesktopStoreError('The encrypted vault could not be saved.', 'STORAGE_UNAVAILABLE'),
      )
    transaction.onabort = () =>
      reject(
        new DesktopStoreError('The encrypted vault save was cancelled.', 'STORAGE_UNAVAILABLE'),
      )
  })
}

async function deriveVaultKey(
  password: string,
  salt: Uint8Array,
  iterations: number,
): Promise<CryptoKey> {
  const keyMaterial = await crypto.subtle.importKey(
    'raw',
    encoder.encode(password),
    'PBKDF2',
    false,
    ['deriveKey'],
  )
  return crypto.subtle.deriveKey(
    { name: 'PBKDF2', hash: 'SHA-256', salt: new Uint8Array(salt).buffer, iterations },
    keyMaterial,
    { name: 'AES-GCM', length: 256 },
    false,
    ['encrypt', 'decrypt'],
  )
}

const additionalData = (email: string) => encoder.encode(`FinGrow:v${VAULT_VERSION}:${email}`)

async function encryptState(
  email: string,
  state: DesktopVaultState,
  key: CryptoKey,
  salt: Uint8Array,
  iterations: number,
): Promise<VaultRecord> {
  const iv = crypto.getRandomValues(new Uint8Array(12))
  const ciphertext = await crypto.subtle.encrypt(
    { name: 'AES-GCM', iv, additionalData: additionalData(email), tagLength: 128 },
    key,
    encoder.encode(JSON.stringify(state)),
  )
  return {
    email,
    format: VAULT_VERSION,
    iterations,
    salt: salt.slice().buffer,
    iv: iv.buffer,
    ciphertext,
  }
}

async function decryptState(record: VaultRecord, key: CryptoKey): Promise<DesktopVaultState> {
  try {
    const plaintext = await crypto.subtle.decrypt(
      {
        name: 'AES-GCM',
        iv: new Uint8Array(record.iv),
        additionalData: additionalData(record.email),
        tagLength: 128,
      },
      key,
      record.ciphertext,
    )
    return JSON.parse(decoder.decode(plaintext)) as DesktopVaultState
  } catch {
    throw new DesktopStoreError('Password or email is incorrect.', 'INVALID_CREDENTIALS')
  }
}

function base64ByteLength(value: string): number {
  if (!value) return 0
  const padding = value.endsWith('==') ? 2 : value.endsWith('=') ? 1 : 0
  return Math.floor((value.length * 3) / 4) - padding
}

export function encodeDocumentBytes(bytes: Uint8Array): string {
  let binary = ''
  const chunkSize = 32_768
  for (let offset = 0; offset < bytes.length; offset += chunkSize) {
    binary += String.fromCharCode(...bytes.subarray(offset, offset + chunkSize))
  }
  return btoa(binary)
}

function decodeDocumentBytes(value: string): Uint8Array {
  const binary = atob(value)
  const bytes = new Uint8Array(binary.length)
  for (let index = 0; index < binary.length; index += 1) {
    bytes[index] = binary.charCodeAt(index)
  }
  return bytes
}

function assertUniqueIDs(items: Array<{ id: string | number }>, label: string): void {
  const ids = new Set<string>()
  for (const item of items) {
    const id = String(item.id)
    if (!uuidPattern.test(id) || ids.has(id)) {
      throw new DesktopStoreError(`The ${label} data is invalid.`, 'INVALID_STATE')
    }
    ids.add(id)
  }
}

function assertVaultState(state: DesktopVaultState, email: string): void {
  if (
    !isObject(state) ||
    state.version !== VAULT_VERSION ||
    !isObject(state.currentUser) ||
    normalizeEmail(String(state.currentUser.email || '')) !== email ||
    !uuidPattern.test(String(state.currentUser.id)) ||
    !Array.isArray(state.profiles) ||
    !Array.isArray(state.accounts) ||
    !Array.isArray(state.cards) ||
    !Array.isArray(state.transactions) ||
    !isObject(state.preferences) ||
    !Array.isArray(state.plans) ||
    !Array.isArray(state.splitGroups) ||
    !Array.isArray(state.documents)
  ) {
    throw new DesktopStoreError('The encrypted vault is damaged or incompatible.', 'INVALID_STATE')
  }

  assertUniqueIDs(state.profiles, 'profile')
  assertUniqueIDs(state.accounts, 'account')
  assertUniqueIDs(state.cards, 'card')
  assertUniqueIDs(state.transactions, 'transaction')
  assertUniqueIDs(state.plans, 'plan')
  assertUniqueIDs(state.splitGroups, 'split group')
  assertUniqueIDs(state.documents, 'document')

  const profileIDs = new Set(state.profiles.map((profile) => String(profile.id)))
  const accountsByID = new Map(state.accounts.map((account) => [String(account.id), account]))
  const hasProfile = (value: string | number) => profileIDs.has(String(value))
  if (
    state.accounts.some((item) => !hasProfile(item.profile)) ||
    state.cards.some((item) => !hasProfile(item.profile)) ||
    state.transactions.some((item) => {
      const source = accountsByID.get(String(item.account))
      const destination =
        item.destinationAccount == null ? null : accountsByID.get(String(item.destinationAccount))
      return (
        !hasProfile(item.profile) ||
        !source ||
        String(source.profile) !== String(item.profile) ||
        (item.destinationAccount != null &&
          (!destination || String(destination.profile) !== String(item.profile)))
      )
    }) ||
    state.plans.some((item) => !hasProfile(item.profile)) ||
    state.splitGroups.some((item) => !hasProfile(item.profile)) ||
    state.documents.some((item) => !hasProfile(item.profile))
  ) {
    throw new DesktopStoreError(
      'The encrypted vault contains invalid relationships.',
      'INVALID_STATE',
    )
  }

  for (const group of state.splitGroups) {
    if (!Array.isArray(group.expenses)) {
      throw new DesktopStoreError('The split group data is invalid.', 'INVALID_STATE')
    }
    assertUniqueIDs(group.expenses, 'split expense')
  }

  for (const document of state.documents) {
    if (typeof document.fileData !== 'string') {
      throw new DesktopStoreError('The document data is invalid.', 'INVALID_STATE')
    }
    if (document.fileData.length > 0) {
      const byteLength = base64ByteLength(document.fileData)
      if (
        byteLength <= 0 ||
        byteLength > MAX_DOCUMENT_BYTES ||
        byteLength !== document.fileSize
      ) {
        throw new DesktopStoreError('The document data is invalid.', 'INVALID_STATE')
      }
    }
  }

  if (
    !['1', '3', '5', '10', '30'].includes(state.preferences.autoLockMinutes) ||
    !['comfortable', 'compact'].includes(state.preferences.density) ||
    typeof state.preferences.privacyMode !== 'boolean' ||
    typeof state.preferences.localAI !== 'boolean' ||
    typeof state.preferences.notifications !== 'boolean'
  ) {
    throw new DesktopStoreError('The preference data is invalid.', 'INVALID_STATE')
  }
}

function readRememberedUser(): RememberedDesktopUser | null {
  if (typeof localStorage === 'undefined') return null
  try {
    const raw = localStorage.getItem(REMEMBERED_USER_KEY)
    if (!raw) return null
    const value = JSON.parse(raw) as unknown
    if (!isObject(value)) return null
    const name = asString(value.name, 100)
    const email = normalizeEmail(asString(value.email, 254))
    return name && emailPattern.test(email) ? { name, email } : null
  } catch {
    return null
  }
}

function setRememberedUser(user: FinGrowUser, remember: boolean): void {
  if (typeof localStorage === 'undefined') return
  try {
    if (remember) {
      localStorage.setItem(
        REMEMBERED_USER_KEY,
        JSON.stringify({ name: user.fullName, email: normalizeEmail(user.email) }),
      )
    } else {
      localStorage.removeItem(REMEMBERED_USER_KEY)
    }
  } catch {

  }
}

function readLegacyJSON(key: (typeof LEGACY_KEYS)[number]): unknown {
  try {
    const raw = localStorage.getItem(key)
    return raw === null ? undefined : JSON.parse(raw)
  } catch {
    return undefined
  }
}

function hasLegacyData(): boolean {
  if (typeof localStorage === 'undefined') return false
  try {
    return LEGACY_KEYS.some((key) => localStorage.getItem(key) !== null)
  } catch {
    return false
  }
}

function hasLegacyDataFor(email: string): boolean {
  return readRememberedUser()?.email === normalizeEmail(email) && hasLegacyData()
}

function removeLegacyData(): void {
  try {
    for (const key of LEGACY_KEYS) localStorage.removeItem(key)
    sessionStorage.removeItem('fingrow_desktop_user')
  } catch {

  }
}

function clearObsoleteOTPData(): void {
  try {
    for (let index = localStorage.length - 1; index >= 0; index -= 1) {
      const key = localStorage.key(index)
      if (key?.startsWith('otp_')) localStorage.removeItem(key)
    }
  } catch {

  }
}

function importLegacyData(state: DesktopVaultState): DesktopVaultState {
  const next = clone(state)
  const profileMap = new Map<string, string>()
  const accountMap = new Map<string, string>()
  const importedProfiles: FinGrowProfile[] = []
  const profileKinds = ['personal', 'household', 'business'] as const
  const profileAccents = ['blue', 'teal', 'violet', 'amber'] as const

  asArray(readLegacyJSON('fingrow_desktop_profiles')).forEach((raw, index) => {
    if (!isObject(raw)) return
    const name = asString(raw.name, 60)
    const kind = asString(raw.kind) as FinGrowProfile['kind']
    const accent = asString(raw.accent) as FinGrowProfile['accent']
    if (!name || !profileKinds.includes(kind)) return
    const id = newID()
    profileMap.set(String(raw.id ?? index), id)
    importedProfiles.push({
      id,
      name,
      kind,
      baseCurrency: asString(raw.baseCurrency, 3) || 'INR',
      accent: profileAccents.includes(accent) ? accent : 'blue',
    })
  })
  const freshWorkspace =
    next.profiles.length === 1 &&
    next.accounts.length === 0 &&
    next.cards.length === 0 &&
    next.transactions.length === 0 &&
    next.plans.length === 0 &&
    next.splitGroups.length === 0 &&
    next.documents.length === 0
  if (importedProfiles.length) {
    next.profiles = freshWorkspace ? importedProfiles : [...next.profiles, ...importedProfiles]
  }

  const resolveProfile = (value: unknown) =>
    profileMap.get(String(value)) ||
    String(next.profiles.find((profile) => String(profile.id) === String(value))?.id || '') ||
    String(next.profiles[0]?.id || '')

  const accountTypes = ['bank', 'credit-card', 'cash', 'investment'] as const
  const accounts: FinGrowAccount[] = []
  asArray(readLegacyJSON('fingrow_desktop_accounts')).forEach((raw, index) => {
    if (!isObject(raw)) return
    const profile = resolveProfile(raw.profile)
    const name = asString(raw.name, 80)
    const institution = asString(raw.institution, 80)
    const type = asString(raw.type) as FinGrowAccount['type']
    const balanceMinor = asFiniteNumber(raw.balanceMinor)
    if (!profile || !name || !institution || !accountTypes.includes(type) || balanceMinor === null)
      return
    const id = newID()
    accountMap.set(String(raw.id ?? index), id)
    accounts.push({
      id,
      profile,
      name,
      institution,
      type,
      currency: asString(raw.currency, 3) || 'INR',
      balanceMinor: Math.round(balanceMinor),
      lastFour: /^\d{4}$/.test(asString(raw.lastFour)) ? asString(raw.lastFour) : null,
    })
  })
  next.accounts = [...next.accounts, ...accounts]

  const cardNetworks = ['visa', 'mastercard', 'rupay', 'amex', 'other'] as const
  const cardKinds = ['credit', 'debit', 'prepaid'] as const
  const cards = asArray(readLegacyJSON('fingrow_desktop_cards')).flatMap((raw) => {
    if (!isObject(raw)) return []
    const profile = resolveProfile(raw.profile)
    const network = asString(raw.network) as FinGrowCard['network']
    const kind = asString(raw.kind) as FinGrowCard['kind']
    const expiryMonth = asFiniteNumber(raw.expiryMonth)
    const expiryYear = asFiniteNumber(raw.expiryYear)
    const limitMinor = asFiniteNumber(raw.limitMinor)
    const outstandingMinor = asFiniteNumber(raw.outstandingMinor)
    if (
      !profile ||
      !cardNetworks.includes(network) ||
      !cardKinds.includes(kind) ||
      expiryMonth === null ||
      expiryYear === null ||
      limitMinor === null ||
      outstandingMinor === null ||
      !/^\d{4}$/.test(asString(raw.lastFour))
    )
      return []
    return [
      {
        id: newID(),
        profile,
        nickname: asString(raw.nickname, 60),
        issuer: asString(raw.issuer, 60),
        network,
        kind,
        lastFour: asString(raw.lastFour),
        expiryMonth: Math.round(expiryMonth),
        expiryYear: Math.round(expiryYear),
        limitMinor: Math.round(limitMinor),
        outstandingMinor: Math.round(outstandingMinor),
        paymentDueAt: asString(raw.paymentDueAt) || null,
      },
    ]
  })

  next.cards = [...next.cards, ...cards]

  const transactionTypes = ['expense', 'income', 'transfer'] as const
  const transactions = asArray(readLegacyJSON('fingrow_desktop_transactions')).flatMap((raw) => {
    if (!isObject(raw)) return []
    const profile = resolveProfile(raw.profile)
    const account = accountMap.get(String(raw.account))
    const type = asString(raw.type) as FinGrowTransaction['type']
    const amountMinor = asFiniteNumber(raw.amountMinor)
    if (!profile || !account || !transactionTypes.includes(type) || amountMinor === null) return []
    const destinationAccount = accountMap.get(String(raw.destinationAccount))
    return [
      {
        id: newID(),
        profile,
        account,
        ...(destinationAccount ? { destinationAccount } : {}),
        type,
        amountMinor: Math.round(amountMinor),
        category: asString(raw.category, 40) || 'other',
        note: asString(raw.note, 160) || null,
        occurredAt: asString(raw.occurredAt) || new Date().toISOString(),
      },
    ]
  })

  next.transactions = [...next.transactions, ...transactions]

  const plans = asArray(readLegacyJSON('fingrow_desktop_plans')).flatMap((raw) => {
    if (!isObject(raw)) return []
    const profile = resolveProfile(raw.profile)
    const values = [
      raw.currentAge,
      raw.retirementAge,
      raw.currentInvestmentMinor,
      raw.monthlyInvestmentMinor,
      raw.monthlyExpenseMinor,
      raw.annualReturnRate,
      raw.inflationRate,
      raw.withdrawalRate,
    ].map(asFiniteNumber)
    if (!profile || values.some((value) => value === null)) return []
    return [
      {
        id: newID(),
        profile,
        name: asString(raw.name, 80),
        currentAge: values[0]!,
        retirementAge: values[1]!,
        currentInvestmentMinor: Math.round(values[2]!),
        monthlyInvestmentMinor: Math.round(values[3]!),
        monthlyExpenseMinor: Math.round(values[4]!),
        annualReturnRate: values[5]!,
        inflationRate: values[6]!,
        withdrawalRate: values[7]!,
      },
    ]
  })

  next.plans = [...next.plans, ...plans]

  const splitCategories = ['hotel', 'food', 'travel', 'shopping', 'entertainment', 'other'] as const
  const splitGroups = asArray(readLegacyJSON('fingrow_desktop_groups')).flatMap((raw) => {
    if (!isObject(raw)) return []
    const profile = resolveProfile(raw.profile)
    const name = asString(raw.name, 80)
    const members = asArray(raw.members).flatMap((member) =>
      isObject(member) && asString(member.name, 80)
        ? [
            {
              name: asString(member.name, 80),
              ...(asString(member.email, 254) ? { email: asString(member.email, 254) } : {}),
            },
          ]
        : [],
    )
    if (!profile || !name || !members.length) return []
    const expenses: DesktopSplitExpense[] = asArray(raw.expenses).flatMap((expense) => {
      if (!isObject(expense)) return []
      const category = asString(expense.category) as DesktopSplitExpense['category']
      const amountMinor = asFiniteNumber(expense.amountMinor)
      const title = asString(expense.title, 120)
      const paidBy = asString(expense.paidBy, 80)
      if (!splitCategories.includes(category) || amountMinor === null || !title || !paidBy)
        return []
      return [
        {
          id: newID(),
          title,
          amountMinor: Math.round(amountMinor),
          category,
          paidBy,
          date: asString(expense.date) || new Date().toISOString(),
          settledAt: asString(expense.settledAt) || null,
        },
      ]
    })
    return [
      {
        id: newID(),
        profile,
        name,
        members,
        expenses,
        createdAt: asString(raw.createdAt) || new Date().toISOString(),
      },
    ]
  })

  next.splitGroups = [...next.splitGroups, ...splitGroups]

  const documents = asArray(readLegacyJSON('fingrow_desktop_documents')).flatMap((raw) => {
    if (!isObject(raw)) return []
    const profile = resolveProfile(raw.profile)
    const rawFileData = typeof raw.fileData === 'string' ? raw.fileData.trim() : ''
    if (
      !profile ||
      !rawFileData ||
      rawFileData.length > Math.ceil((MAX_DOCUMENT_BYTES * 4) / 3) + 4
    ) {
      return []
    }
    let bytes: Uint8Array
    try {
      bytes = decodeDocumentBytes(rawFileData)
    } catch {
      return []
    }
    if (bytes.byteLength <= 0 || bytes.byteLength > MAX_DOCUMENT_BYTES) return []
    const createdAt = asString(raw.createdAt) || new Date().toISOString()
    return [
      {
        id: newID(),
        profile,
        title: asString(raw.title, 120),
        category: asString(raw.category, 40) || 'other',
        createdAt,
        updatedAt: asString(raw.updatedAt) || createdAt,
        renewalAt: asString(raw.renewalAt) || null,
        fileName: asString(raw.fileName, 255) || 'document',
        fileSize: bytes.byteLength,
        mimeType: asString(raw.mimeType, 100) || 'application/octet-stream',
        fileData: encodeDocumentBytes(bytes),
      },
    ]
  })

  next.documents = [...next.documents, ...documents]

  const preferences = readLegacyJSON('fingrow_desktop_preferences')
  if (
    isObject(preferences) &&
    ['1', '3', '5', '10', '30'].includes(String(preferences.autoLockMinutes)) &&
    ['comfortable', 'compact'].includes(String(preferences.density)) &&
    typeof preferences.privacyMode === 'boolean' &&
    typeof preferences.localAI === 'boolean' &&
    typeof preferences.notifications === 'boolean'
  ) {
    next.preferences = {
      autoLockMinutes: String(preferences.autoLockMinutes) as FinGrowPreferences['autoLockMinutes'],
      privacyMode: preferences.privacyMode,
      localAI: preferences.localAI,
      notifications: preferences.notifications,
      density: String(preferences.density) as FinGrowPreferences['density'],
    }
  }

  next.legacyImportedAt = new Date().toISOString()
  return next
}

async function ensureInitialized(): Promise<void> {
  if (!initialized) {
    throw new DesktopStoreError('The desktop vault has not finished loading.', 'NOT_INITIALIZED')
  }
}

export const desktopStore = {
  async init(): Promise<void> {
    if (initialized) return
    if (initializationPromise) return initializationPromise
    initializationPromise = (async () => {
      await openDatabase()
      clearUnlockedState()
      clearObsoleteOTPData()
      if (!unloadHandlerInstalled && typeof window !== 'undefined') {
        window.addEventListener('pagehide', clearUnlockedState)
        unloadHandlerInstalled = true
      }
      initialized = true
    })()
    try {
      await initializationPromise
    } catch (error) {
      initializationPromise = null
      throw error
    }
  },

  async createVault({
    email: rawEmail,
    fullName: rawFullName,
    password,
    remember = false,
    importLegacy = true,
    overwrite = false,
  }: CreateVaultInput): Promise<void> {
    await ensureInitialized()
    const email = normalizeEmail(rawEmail)
    const fullName = rawFullName.trim().slice(0, 100)
    if (!emailPattern.test(email) || fullName.length < 2 || password.length < 8) {
      throw new DesktopStoreError('The account details are invalid.', 'INVALID_STATE')
    }
    if (!overwrite && (await getVaultRecord(email))) {
      throw new DesktopStoreError(
        'That email is already registered. Sign in instead.',
        'ALREADY_EXISTS',
      )
    }

    const salt = crypto.getRandomValues(new Uint8Array(16))
    const key = await deriveVaultKey(password, salt, PBKDF2_ITERATIONS)
    const user: FinGrowUser = { id: newID(), fullName, email }
    const firstName = fullName.split(/\s+/)[0]
    let state: DesktopVaultState = {
      version: VAULT_VERSION,
      currentUser: user,
      profiles: [
        {
          id: newID(),
          name: `${firstName}'s Personal`,
          kind: 'personal',
          baseCurrency: 'INR',
          accent: 'blue',
        },
      ],
      accounts: [],
      cards: [],
      transactions: [],
      preferences: clone(DEFAULT_PREFERENCES),
      plans: [],
      splitGroups: [],
      documents: [],
      investments: [],
      investmentTransactions: [],
    }
    const importedLegacy = importLegacy && hasLegacyDataFor(email)
    if (importedLegacy) state = importLegacyData(state)
    assertVaultState(state, email)
    await putVaultRecord(await encryptState(email, state, key, salt, PBKDF2_ITERATIONS))
    if (importedLegacy) removeLegacyData()

    clearUnlockedState()
    unlockedEmail = email
    unlockedKey = key
    unlockedSalt = salt
    unlockedIterations = PBKDF2_ITERATIONS
    unlockedState = state
    setRememberedUser(user, remember)
    notify()
  },

  async unlockVault({
    email: rawEmail,
    password,
    remember = false,
    importLegacy = true,
  }: UnlockVaultInput): Promise<void> {
    await ensureInitialized()
    const email = normalizeEmail(rawEmail)
    clearUnlockedState()
    if (!emailPattern.test(email) || !password) {
      throw new DesktopStoreError('Password or email is incorrect.', 'INVALID_CREDENTIALS')
    }
    const record = await getVaultRecord(email)
    if (
      !record ||
      record.format !== VAULT_VERSION ||
      !Number.isInteger(record.iterations) ||
      record.iterations < 100_000 ||
      record.iterations > 2_000_000 ||
      new Uint8Array(record.salt).byteLength !== 16 ||
      new Uint8Array(record.iv).byteLength !== 12
    ) {
      throw new DesktopStoreError('Password or email is incorrect.', 'INVALID_CREDENTIALS')
    }

    const salt = new Uint8Array(record.salt)
    const key = await deriveVaultKey(password, salt, record.iterations)
    let state = await decryptState(record, key)
    try {
      assertVaultState(state, email)
    } catch {
      throw new DesktopStoreError(
        'The encrypted vault is damaged or incompatible.',
        'CORRUPT_VAULT',
      )
    }

    const importedLegacy = importLegacy && !state.legacyImportedAt && hasLegacyDataFor(email)
    if (importedLegacy) {
      state = importLegacyData(state)
      assertVaultState(state, email)
      await putVaultRecord(await encryptState(email, state, key, salt, record.iterations))
      removeLegacyData()
    } else if (state.legacyImportedAt && hasLegacyDataFor(email)) {
      removeLegacyData()
    }

    unlockedEmail = email
    unlockedKey = key
    unlockedSalt = salt
    unlockedIterations = record.iterations
    unlockedState = state
    setRememberedUser(state.currentUser, remember)
    notify()
  },

  lock(): void {
    clearUnlockedState()
    notify()
    if (typeof window !== 'undefined') window.dispatchEvent(new Event('fingrow:vault-locked'))
  },

  isUnlocked(): boolean {
    return unlockedState !== null && unlockedKey !== null
  },

  getUnlockedState(): DesktopVaultState | null {
    return unlockedState ? clone(unlockedState) : null
  },

  async clearVault(): Promise<void> {
    clearUnlockedState()
    if (databasePromise) {
      try {
        const db = await databasePromise
        db.close()
      } catch {}
      databasePromise = null
    }
    if (typeof indexedDB !== 'undefined') {
      await new Promise<void>((resolve, reject) => {
        const req = indexedDB.deleteDatabase(DATABASE_NAME)
        req.onsuccess = () => resolve()
        req.onerror = () => reject(req.error ?? new Error('Could not delete the local vault.'))
        req.onblocked = () => reject(new Error('Close other FinGrow tabs before deleting the vault.'))
      })
    }
    if (typeof localStorage !== 'undefined') {
      try {
        for (const key of LEGACY_KEYS) localStorage.removeItem(key)
        localStorage.removeItem(REMEMBERED_USER_KEY)
        localStorage.removeItem('fingrow_cloud_sync')
        localStorage.removeItem('fingrow_cloud_credentials')
      } catch {}
    }
    notify()
    if (typeof window !== 'undefined') window.dispatchEvent(new Event('fingrow:vault-locked'))
  },

  getRememberedUser(): RememberedDesktopUser | null {
    return readRememberedUser()
  },

  getSnapshot(): DesktopVaultSnapshot | null {
    if (!unlockedState) return null
    const state = clone(unlockedState)
    const documents = state.documents.map(({ fileData: _fileData, ...document }) => document)
    const { legacyImportedAt: _legacyImportedAt, ...snapshot } = state
    return {
      ...snapshot,
      documents,
      investments: snapshot.investments ?? [],
      investmentTransactions: snapshot.investmentTransactions ?? [],
      valuationSnapshots: snapshot.valuationSnapshots ?? [],
      recurringRules: snapshot.recurringRules ?? [],
      categoryBudgets: snapshot.categoryBudgets ?? [],
      goalBuckets: snapshot.goalBuckets ?? [],
    }
  },

  getCurrentUser(): FinGrowUser | null {
    return unlockedState ? clone(unlockedState.currentUser) : null
  },

  getProfiles(): FinGrowProfile[] {
    return unlockedState ? clone(unlockedState.profiles) : []
  },

  getAccounts(): FinGrowAccount[] {
    return unlockedState ? clone(unlockedState.accounts) : []
  },

  getCards(): FinGrowCard[] {
    return unlockedState ? clone(unlockedState.cards) : []
  },

  getTransactions(): DesktopTransaction[] {
    return unlockedState ? clone(unlockedState.transactions) : []
  },

  getPreferences(): FinGrowPreferences {
    return clone(unlockedState?.preferences ?? DEFAULT_PREFERENCES)
  },

  getPlans(): FinGrowPlan[] {
    return unlockedState ? clone(unlockedState.plans) : []
  },

  getSplitGroups(): DesktopSplitGroup[] {
    return unlockedState ? clone(unlockedState.splitGroups) : []
  },

  getDocuments(): DesktopDocumentSummary[] {
    if (!unlockedState) return []
    return unlockedState.documents.map(({ fileData: _fileData, ...document }) => clone(document))
  },

  recordDeletion(draft: DesktopVaultState, collection: string, id: string | number): void {
    const strId = String(id)
    draft.syncState = draft.syncState ?? {}
    draft.syncState.tombstones = draft.syncState.tombstones ?? {}
    const list = new Set(draft.syncState.tombstones[collection] ?? [])
    list.add(strId)
    draft.syncState.tombstones[collection] = Array.from(list)
  },

  getDocumentBytes(id: string | number): {
    bytes: Uint8Array
    fileName: string
    mimeType: string
    hasLocalBytes: boolean
  } {
    if (!unlockedState || !unlockedKey) {
      throw new DesktopStoreError('Unlock the workspace to access documents.', 'VAULT_LOCKED')
    }
    const document = unlockedState.documents.find((item) => String(item.id) === String(id))
    if (!document) {
      throw new DesktopStoreError('Document not found.', 'NOT_FOUND')
    }
    const hasLocalBytes = typeof document.fileData === 'string' && document.fileData.length > 0
    return {
      bytes: hasLocalBytes ? decodeDocumentBytes(document.fileData) : new Uint8Array(0),
      fileName: document.fileName,
      mimeType: document.mimeType,
      hasLocalBytes,
    }
  },

  currentUnlockGeneration(): number {
    return sessionGeneration
  },

  getPrivateUiCache<T>(key: string): T | undefined {
    const value = unlockedState?.privateUiCache?.[key]
    return value === undefined ? undefined : clone(value) as T
  },

  async setPrivateUiCache<T>(key: string, value: T): Promise<void> {
    const generation = sessionGeneration
    await this.mutate((draft) => {
      if (generation !== sessionGeneration) throw new DesktopStoreError('The workspace was locked.', 'VAULT_LOCKED')
      draft.privateUiCache ??= {}
      draft.privateUiCache[key] = value
    })
  },

  async mutate<T>(mutation: (draft: DesktopVaultState) => T | Promise<T>): Promise<T> {
    await ensureInitialized()
    const operation = mutationQueue.then(async () => {
      if (!unlockedState || !unlockedKey || !unlockedEmail || !unlockedSalt) {
        throw new DesktopStoreError('Unlock the workspace before making changes.', 'VAULT_LOCKED')
      }
      const generation = sessionGeneration
      const email = unlockedEmail
      const key = unlockedKey
      const salt = unlockedSalt.slice()
      const iterations = unlockedIterations
      const draft = clone(unlockedState)
      const result = await mutation(draft)
      assertVaultState(draft, email)
      if (generation !== sessionGeneration) {
        throw new DesktopStoreError(
          'The workspace was locked before the change completed.',
          'VAULT_LOCKED',
        )
      }
      await putVaultRecord(await encryptState(email, draft, key, salt, iterations))
      if (generation !== sessionGeneration) {
        throw new DesktopStoreError(
          'The workspace was locked before the change completed.',
          'VAULT_LOCKED',
        )
      }
      unlockedState = draft
      notify()
      return result
    })
    mutationQueue = operation.then(
      () => undefined,
      () => undefined,
    )
    return operation
  },

  async rekeyVault(currentPassword: string, newPassword: string): Promise<void> {
    await ensureInitialized()
    if (!unlockedState || !unlockedEmail || !unlockedSalt) {
      throw new DesktopStoreError('Unlock the workspace before changing the password.', 'VAULT_LOCKED')
    }
    if (!currentPassword || newPassword.length < 8) {
      throw new DesktopStoreError('Enter your current password and a new password (8+ characters).', 'INVALID_CREDENTIALS')
    }
    const existingRecord = await getVaultRecord(unlockedEmail)
    if (!existingRecord) {
      throw new DesktopStoreError('Vault record not found.', 'NOT_FOUND')
    }
    const verifyKey = await deriveVaultKey(currentPassword, new Uint8Array(existingRecord.salt), existingRecord.iterations)
    await decryptState(existingRecord, verifyKey)

    const nextSalt = crypto.getRandomValues(new Uint8Array(16))
    const nextIterations = existingRecord.iterations || 600_000
    const nextKey = await deriveVaultKey(newPassword, nextSalt, nextIterations)
    const encrypted = await encryptState(unlockedEmail, unlockedState, nextKey, nextSalt, nextIterations)
    await putVaultRecord(encrypted)
    unlockedKey = nextKey
    unlockedSalt = nextSalt
    unlockedIterations = nextIterations
    notify()
  },

  async restoreVaultBackup(rawJson: string): Promise<void> {
    await ensureInitialized()
    if (!unlockedState || !unlockedKey || !unlockedEmail || !unlockedSalt) {
      throw new DesktopStoreError('Unlock the workspace before restoring a backup.', 'VAULT_LOCKED')
    }
    let parsed: any
    try {
      parsed = JSON.parse(rawJson)
    } catch {
      throw new DesktopStoreError('Invalid backup JSON file.', 'INVALID_STATE')
    }
    const payload = parsed?.snapshot ?? parsed
    if (!payload || !Array.isArray(payload.profiles) || !Array.isArray(payload.accounts)) {
      throw new DesktopStoreError('Backup file is missing required FinGrow vault sections.', 'INVALID_STATE')
    }
    await this.mutate((draft) => {
      draft.profiles = payload.profiles
      draft.accounts = payload.accounts
      draft.cards = Array.isArray(payload.cards) ? payload.cards : draft.cards
      draft.transactions = Array.isArray(payload.transactions) ? payload.transactions : draft.transactions
      draft.plans = Array.isArray(payload.plans) ? payload.plans : draft.plans
      draft.splitGroups = Array.isArray(payload.splitGroups) ? payload.splitGroups : draft.splitGroups
      draft.investments = Array.isArray(payload.investments) ? payload.investments : draft.investments
      draft.investmentTransactions = Array.isArray(payload.investmentTransactions)
        ? payload.investmentTransactions
        : draft.investmentTransactions
      draft.recurringRules = Array.isArray(payload.recurringRules) ? payload.recurringRules : draft.recurringRules
      draft.categoryBudgets = Array.isArray(payload.categoryBudgets) ? payload.categoryBudgets : draft.categoryBudgets
      draft.goalBuckets = Array.isArray(payload.goalBuckets) ? payload.goalBuckets : draft.goalBuckets
      if (payload.preferences && typeof payload.preferences === 'object') {
        draft.preferences = { ...draft.preferences, ...payload.preferences }
      }
    })
  },

  notify,
}
