

import type { DesktopVaultState } from '../desktop-store'

export type SyncOperationType =
  | 'create_transaction'
  | 'create_account'
  | 'update_account'
  | 'create_card'
  | 'update_card'
  | 'create_plan'
  | 'create_split_group'
  | 'add_group_expense'
  | 'settle_group'
  | 'record_valuation'
  | 'update_preferences'
  | 'upload_document_metadata'
  | 'delete_document'
  | 'delete_split_group'
  | 'delete_group_expense'

export type SyncOperation = {
  opId: string
  profileId: string | number
  type: SyncOperationType
  payload: Record<string, any>
  clientTimestamp: string
  retryCount?: number
}

export type SyncConflict = {
  id: string
  opId: string
  entityType: 'bill' | 'valuation' | 'account' | 'record'
  entityId: string | number
  field: string
  localValue: any
  remoteValue: any
  effectiveDate: string
  deviceOrRevision: string
  resolved: boolean
}

export type SyncRequest = {
  operations: SyncOperation[]
  profileId: string | number
  clientRevision?: number
  lastSyncedAt?: string
}

export type SyncResponse = {
  ok: boolean
  error?: string
  acknowledgedOpIds: string[]
  serverRevision: number
  serverTimestamp: string
  conflicts: SyncConflict[]
  remoteOperations?: SyncOperation[]
}

export type CloudLinkAccountInput = {
  cloudEmail: string
  profileMappings: Record<string | number, string | number>
  uploadDocuments: boolean
}

export type CloudLinkProgress = {
  phase: 'idle' | 'authenticating' | 'mapping' | 'uploading_records' | 'uploading_files' | 'verifying' | 'complete' | 'failed'
  percent: number
  message: string
  mappedProfilesCount: number
  transferredRecordsCount: number
  verifiedBalancesMatch: boolean
}

export type SyncRecord = Record<string, unknown> & { id: string | number }
export type SyncDataset = { formatVersion: 1; collections: Record<string, SyncRecord[]> }

const DESKTOP_COLLECTIONS = new Set([
  'users', 'profiles', 'accounts', 'cards', 'transactions', 'plans',
  'splitGroups', 'splitExpenses', 'documents', 'preferences',
  'investments', 'investmentTransactions', 'valuationSnapshots',
])

const TOMBSTONE_KEY = '__deleted'
const clone = <T>(value: T): T => (value === undefined ? value : JSON.parse(JSON.stringify(value)) as T)
const same = (left: unknown, right: unknown): boolean => {
  if (left === undefined && right === undefined) return true
  if (left === undefined || right === undefined) return false
  return stringifySorted(left) === stringifySorted(right)
}
const idOf = (record: SyncRecord) => String(record.id)
const isObject = (value: unknown): value is Record<string, unknown> =>
  Boolean(value) && typeof value === 'object' && !Array.isArray(value)

function stringifySorted(value: unknown): string {
  if (Array.isArray(value)) return `[${value.map(stringifySorted).join(',')}]`
  if (isObject(value)) {
    const keys = Object.keys(value).sort((a, b) => a.localeCompare(b))
    return `{${keys.map((key) => `${JSON.stringify(key)}:${stringifySorted(value[key])}`).join(',')}}`
  }
  return JSON.stringify(value) ?? 'null'
}

export function stableDataset(dataset: SyncDataset | null | undefined): string {
  if (!dataset) return ''
  const collections = Object.keys(dataset.collections).sort((a, b) => a.localeCompare(b))
  return stringifySorted({
    formatVersion: dataset.formatVersion,
    collections: Object.fromEntries(
      collections.map((name) => [name, [...dataset.collections[name]].sort((a, b) => idOf(a).localeCompare(idOf(b)))]),
    ),
  })
}

export function isTombstone(record: SyncRecord | undefined): boolean {
  return Boolean(record && record[TOMBSTONE_KEY] === true)
}

function tombstone(record: SyncRecord): SyncRecord {
  return { id: record.id, [TOMBSTONE_KEY]: true }
}

function withoutTombstones(records: SyncRecord[]): SyncRecord[] {
  return records.filter((record) => !isTombstone(record))
}

export function exportDesktopDataset(state: DesktopVaultState): SyncDataset {
  const collections: Record<string, SyncRecord[]> = {
    ...clone(state.syncPreservedCollections ?? {}),
    users: state.currentUser ? [{ ...state.currentUser }] : [],
    profiles: (state.profiles ?? []).map((item) => ({
      id: item.id,
      userId: state.currentUser?.id,
      name: item.name,
      kind: item.kind,
      currency: item.baseCurrency,
      accent: item.accent,
    })),
    accounts: (state.accounts ?? []).map((item) => ({
      ...item,
      type: item.type === 'credit-card' ? 'credit' : item.type,
      profileId: item.profile,
      profile: undefined,
    })),
    cards: (state.cards ?? []).map((item) => ({
      id: item.id,
      profileId: item.profile,
      name: item.nickname,
      issuer: item.issuer,
      network: item.network,
      kind: item.kind === 'prepaid' ? 'loyalty' : item.kind,
      lastFour: item.lastFour,
      expiryMonth: item.expiryMonth,
      expiryYear: item.expiryYear,
      limitMinor: item.limitMinor,
      outstandingMinor: item.outstandingMinor,
      paymentDueAt: item.paymentDueAt ?? null,
    })),
    transactions: (state.transactions ?? []).map((item) => ({
      ...item,
      profileId: item.profile,
      accountId: item.account,
      destinationAccountId: item.destinationAccount ?? null,
      notes: item.note ?? null,
    })),
    plans: (state.plans ?? []).map((item) => ({ ...item, profileId: item.profile })),
    splitGroups: (state.splitGroups ?? []).map((item) => ({
      id: item.id,
      profileId: item.profile,
      name: item.name,
      membersJson: JSON.stringify(item.members ?? []),
      createdAt: item.createdAt ?? new Date(0).toISOString(),
    })),
    splitExpenses: (state.splitGroups ?? []).flatMap((group) =>
      (group.expenses ?? []).map((expense) => ({
        id: expense.id,
        groupId: group.id,
        title: expense.title,
        amountMinor: expense.amountMinor,
        category: expense.category,
        paidByName: expense.paidBy,
        occurredAt: expense.date,
        settledAt: expense.settledAt ?? null,
      })),
    ),
    documents: (state.documents ?? []).map((doc) => ({
      id: doc.id,
      profileId: doc.profile,
      title: doc.title,
      category: doc.category,
      createdAt: doc.createdAt,
      updatedAt: doc.updatedAt,
      renewalAt: doc.renewalAt ?? null,
      fileName: doc.fileName,
      fileSize: doc.fileSize,
      mimeType: doc.mimeType,
      syncedAt: doc.syncedAt ?? null,
      localPruned: Boolean(doc.localPruned),
    })),
    preferences: state.preferences
      ? [{
          id: state.profiles[0]?.id ?? 'desktop-preferences',
          activeProfileId: state.profiles[0]?.id,
          currency: state.preferences.defaultCurrency ?? state.profiles[0]?.baseCurrency ?? 'INR',
          ...state.preferences,
          notificationsEnabled: state.preferences.notifications,
        }]
      : [],
    investments: state.investments ?? [],
    investmentTransactions: state.investmentTransactions ?? [],
    valuationSnapshots: (state.valuationSnapshots ?? []).map((snap) => ({
      id: snap.id,
      profileId: snap.profile,
      totalValueMinor: snap.totalValueMinor,
      totalCostMinor: snap.totalCostMinor,
      recordedAt: snap.recordedAt,
      note: snap.note ?? null,
    })),
  }

  for (const [collectionName, deletedIds] of Object.entries(state.syncState?.tombstones ?? {})) {
    const list = collections[collectionName] ?? []
    const existingIds = new Set(list.map((row) => idOf(row)))
    for (const delId of deletedIds) {
      if (!existingIds.has(String(delId))) {
        list.push({ id: delId, [TOMBSTONE_KEY]: true })
      }
    }
    collections[collectionName] = list
  }

  return { formatVersion: 1, collections }
}

export function importDesktopDataset(state: DesktopVaultState, dataset: SyncDataset): void {
  const collections = dataset.collections
  const accounts = withoutTombstones(collections.accounts ?? [])
  const cards = withoutTombstones(collections.cards ?? [])
  const transactions = withoutTombstones(collections.transactions ?? [])
  const plans = withoutTombstones(collections.plans ?? [])
  const documents = withoutTombstones(collections.documents ?? [])
  const groups = withoutTombstones(collections.splitGroups ?? [])
  const expenses = withoutTombstones(collections.splitExpenses ?? [])
  const investments = withoutTombstones(collections.investments ?? [])
  const investmentTransactions = withoutTombstones(collections.investmentTransactions ?? [])

  state.currentUser = (collections.users?.[0] as DesktopVaultState['currentUser']) ?? state.currentUser
  state.profiles = withoutTombstones(collections.profiles ?? []).map((row) => ({
    id: String(row.id),
    name: String(row.name ?? 'Personal'),
    kind: (['personal', 'household', 'business'].includes(String(row.kind)) ? row.kind : 'personal') as DesktopVaultState['profiles'][number]['kind'],
    baseCurrency: String(row.currency ?? row.baseCurrency ?? 'INR'),
    accent: (row.accent ?? 'blue') as DesktopVaultState['profiles'][number]['accent'],
  }))
  if (!state.profiles.length) {
    state.profiles = [{ id: crypto.randomUUID(), name: 'Personal', kind: 'personal', baseCurrency: 'INR', accent: 'blue' }]
  }

  state.accounts = accounts.map((row) => ({
    id: String(row.id),
    profile: String(row.profileId ?? row.profile),
    name: String(row.name ?? ''),
    institution: String(row.institution ?? ''),
    type: (row.type === 'credit' ? 'credit-card' : row.type) as DesktopVaultState['accounts'][number]['type'],
    currency: String(row.currency ?? 'INR'),
    balanceMinor: Number(row.balanceMinor ?? 0),
    lastFour: row.lastFour as string | null | undefined,
  })).filter((row) => state.profiles.some((profile) => String(profile.id) === String(row.profile)))

  state.cards = cards.map((row) => ({
    id: String(row.id),
    profile: String(row.profileId ?? row.profile),
    nickname: String(row.name ?? row.nickname ?? 'Card'),
    issuer: String(row.issuer ?? ''),
    network: (['visa', 'mastercard', 'rupay', 'amex', 'other'].includes(String(row.network ?? '').toLowerCase())
      ? String(row.network).toLowerCase()
      : 'other') as DesktopVaultState['cards'][number]['network'],
    kind: (row.kind === 'loyalty' ? 'prepaid' : row.kind ?? 'credit') as DesktopVaultState['cards'][number]['kind'],
    lastFour: String(row.lastFour ?? ''),
    expiryMonth: Number(row.expiryMonth ?? 0),
    expiryYear: Number(row.expiryYear ?? 0),
    limitMinor: Number(row.limitMinor ?? 0),
    outstandingMinor: Number(row.outstandingMinor ?? 0),
    paymentDueAt: row.paymentDueAt as string | null | undefined,
  }))

  state.transactions = transactions.map((row) => ({
    id: String(row.id),
    profile: String(row.profileId ?? row.profile),
    account: String(row.accountId ?? row.account),
    destinationAccount: (row.destinationAccountId ?? row.destinationAccount ?? null) as string | null,
    type: row.type as DesktopVaultState['transactions'][number]['type'],
    amountMinor: Number(row.amountMinor ?? 0),
    category: String(row.category ?? 'other'),
    note: (row.notes ?? row.note ?? null) as string | null,
    occurredAt: String(row.occurredAt ?? new Date().toISOString()),
    createdAt: typeof row.createdAt === 'string' ? row.createdAt : undefined,
  }))

  state.plans = plans.map((row) => ({
    id: String(row.id),
    profile: String(row.profileId ?? row.profile),
    name: String(row.name ?? 'Freedom Plan'),
    currentAge: Number(row.currentAge ?? 30),
    retirementAge: Number(row.retirementAge ?? 50),
    currentInvestmentMinor: Number(row.currentInvestmentMinor ?? 0),
    monthlyInvestmentMinor: Number(row.monthlyInvestmentMinor ?? 0),
    monthlyExpenseMinor: Number(row.monthlyExpenseMinor ?? 0),
    annualReturnRate: Number(row.annualReturnRate ?? 12),
    inflationRate: Number(row.inflationRate ?? 6),
    withdrawalRate: Number(row.withdrawalRate ?? 4),
  }))

  const expenseMap = new Map<string, DesktopVaultState['splitGroups'][number]['expenses']>()
  for (const row of expenses) {
    const groupId = String(row.groupId)
    const list = expenseMap.get(groupId) ?? []
    list.push({
      id: String(row.id),
      title: String(row.title ?? ''),
      amountMinor: Number(row.amountMinor ?? 0),
      category: row.category as DesktopVaultState['splitGroups'][number]['expenses'][number]['category'],
      paidBy: String(row.paidByName ?? row.paidBy ?? ''),
      date: String(row.occurredAt ?? row.date ?? new Date().toISOString()),
      settledAt: row.settledAt as string | null | undefined,
    })
    expenseMap.set(groupId, list)
  }
  state.splitGroups = groups.map((row) => {
    let members: Array<{ name: string; email?: string | null }> = []
    try { members = JSON.parse(String(row.membersJson ?? row.members ?? '[]')) as typeof members } catch {}
    return {
      id: String(row.id),
      profile: String(row.profileId ?? row.profile),
      name: String(row.name ?? 'Group'),
      members,
      expenses: expenseMap.get(String(row.id)) ?? [],
      createdAt: String(row.createdAt ?? new Date(0).toISOString()),
    }
  })

  const existingDocsById = new Map((state.documents ?? []).map((d) => [String(d.id), d]))
  state.documents = documents.map((row) => {
    const existing = existingDocsById.get(String(row.id))
    const incomingData = typeof row.fileData === 'string' && row.fileData.length > 0 ? row.fileData : ''
    return {
      id: String(row.id),
      profile: String(row.profileId ?? row.profile),
      title: String(row.title ?? ''),
      category: String(row.category ?? 'other'),
      createdAt: String(row.createdAt ?? new Date().toISOString()),
      fileName: String(row.fileName ?? ''),
      fileSize: Number(row.fileSize ?? 0),
      mimeType: String(row.mimeType ?? 'application/octet-stream'),
      renewalAt: row.renewalAt as string | null | undefined,
      updatedAt: String(row.updatedAt ?? new Date().toISOString()),
      fileData: incomingData || existing?.fileData || '',
      syncedAt: (row.syncedAt as string | null | undefined) ?? existing?.syncedAt ?? null,
      localPruned: Boolean(row.localPruned ?? existing?.localPruned ?? false),
    }
  })

  state.investments = investments as DesktopVaultState['investments']
  state.investmentTransactions = investmentTransactions as DesktopVaultState['investmentTransactions']
  const valuationSnapshots = withoutTombstones(collections.valuationSnapshots ?? [])
  state.valuationSnapshots = valuationSnapshots.map((row) => ({
    id: String(row.id),
    profile: String(row.profileId ?? row.profile),
    totalValueMinor: Number(row.totalValueMinor ?? 0),
    totalCostMinor: Number(row.totalCostMinor ?? 0),
    recordedAt: String(row.recordedAt ?? new Date().toISOString()),
    note: (row.note as string | null | undefined) ?? null,
  }))

  const preferences = withoutTombstones(collections.preferences ?? [])[0]
  if (preferences) {
    if (preferences.currency) {
      state.profiles = state.profiles.map((profile, index) => index === 0
        ? { ...profile, baseCurrency: String(preferences.currency) }
        : profile)
    }
    state.preferences = {
      autoLockMinutes: (['1', '3', '5', '10', '30'].includes(String(preferences.autoLockMinutes))
        ? String(preferences.autoLockMinutes)
        : '3') as DesktopVaultState['preferences']['autoLockMinutes'],
      privacyMode: Boolean(preferences.privacyMode ?? false),
      localAI: Boolean(preferences.localAI ?? false),
      notifications: Boolean(preferences.notificationsEnabled ?? preferences.notifications ?? true),
      density: (preferences.density ?? 'comfortable') as DesktopVaultState['preferences']['density'],
      defaultCurrency: /^[A-Z]{3}$/.test(String(preferences.currency ?? preferences.defaultCurrency ?? ''))
        ? String(preferences.currency ?? preferences.defaultCurrency)
        : state.preferences?.defaultCurrency,
    }
  }

  state.syncPreservedCollections = Object.fromEntries(
    Object.entries(collections).filter(([name]) => !DESKTOP_COLLECTIONS.has(name)),
  )
}

function mergeRecord(
  baseline: SyncRecord | undefined,
  local: SyncRecord,
  remote: SyncRecord,
): SyncRecord {
  const keys = new Set([
    ...Object.keys(baseline ?? {}),
    ...Object.keys(local),
    ...Object.keys(remote),
  ])
  const result: SyncRecord = { id: local.id }
  for (const key of keys) {
    if (key === 'id' || key === TOMBSTONE_KEY) continue
    const baseValue = baseline?.[key]
    const localValue = local[key]
    const remoteValue = remote[key]
    if (same(localValue, remoteValue)) {
      if (localValue !== undefined) result[key] = clone(localValue)
    } else if (same(localValue, baseValue)) {
      if (remoteValue !== undefined) result[key] = clone(remoteValue)
    } else if (same(remoteValue, baseValue)) {
      if (localValue !== undefined) result[key] = clone(localValue)
    } else if (
      (key === 'balanceMinor' || key === 'outstandingMinor') &&
      typeof baseValue === 'number' && typeof localValue === 'number' && typeof remoteValue === 'number'
    ) {
      result[key] = baseValue + (localValue - baseValue) + (remoteValue - baseValue)
    } else if (isObject(localValue) && isObject(remoteValue)) {
      result[key] = { ...remoteValue, ...localValue }
    } else {
      result[key] = clone(localValue)
    }
  }
  return result
}

export function mergeSyncDatasets(
  baseline: SyncDataset | null | undefined,
  local: SyncDataset,
  remote: SyncDataset | null | undefined,
): SyncDataset {
  const baseCollections = baseline?.collections ?? {}
  const remoteCollections = remote?.collections ?? {}
  const collectionNames = new Set([
    ...Object.keys(baseCollections),
    ...Object.keys(local.collections),
    ...Object.keys(remoteCollections),
  ])
  const collections: Record<string, SyncRecord[]> = {}

  for (const collection of collectionNames) {
    const base = new Map((baseCollections[collection] ?? []).map((item) => [idOf(item), item]))
    const mine = new Map((local.collections[collection] ?? []).map((item) => [idOf(item), item]))
    const theirs = new Map((remoteCollections[collection] ?? []).map((item) => [idOf(item), item]))
    const ids = new Set([...base.keys(), ...mine.keys(), ...theirs.keys()])
    const merged: SyncRecord[] = []

    for (const id of ids) {
      const before = base.get(id)
      const localItem = mine.get(id)
      const remoteItem = theirs.get(id)
      const localDeleted = isTombstone(localItem)
      const remoteDeleted = isTombstone(remoteItem)

      if (localDeleted && remoteDeleted) continue
      if (localDeleted && remoteItem) {

        merged.push(same(remoteItem, before) ? tombstone(remoteItem) : clone(remoteItem))
        continue
      }
      if (remoteDeleted && localItem) {

        if (!same(localItem, before)) merged.push(clone(localItem))
        continue
      }
      if (!localItem && remoteItem && before && same(remoteItem, before)) {

        merged.push(tombstone(remoteItem))
        continue
      }
      if (!localItem) {
        if (remoteItem) merged.push(clone(remoteItem))
        continue
      }
      if (!remoteItem) {
        merged.push(clone(localItem))
        continue
      }
      if (same(localItem, remoteItem)) {
        merged.push(clone(localItem))
        continue
      }
      if (same(localItem, before)) {
        merged.push(clone(remoteItem))
        continue
      }
      if (same(remoteItem, before)) {
        merged.push(clone(localItem))
        continue
      }
      merged.push(mergeRecord(before, localItem, remoteItem))
    }
    collections[collection] = merged
  }
  return { formatVersion: 1, collections }
}
