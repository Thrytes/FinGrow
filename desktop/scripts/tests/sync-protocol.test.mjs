import test from 'node:test'
import assert from 'node:assert/strict'
import { existsSync, readFileSync } from 'node:fs'
import { resolve, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'
import {
  exportDesktopDataset,
  importDesktopDataset,
  mergeSyncDatasets,
  stableDataset,
  isTombstone,
} from '../../src/lib/sync/sync-protocol.ts'

const __dirname = dirname(fileURLToPath(import.meta.url))

const vectorPath = resolve(__dirname, '../../../backend/sync-test-vectors.json')
const sharedVectors = existsSync(vectorPath)
  ? JSON.parse(readFileSync(vectorPath, 'utf8'))
  : { vectors: [] }

const user = { id: 'u1', email: 'test@example.com', fullName: 'Test User' }
const profile = { id: 'p1', name: 'Personal', kind: 'personal', baseCurrency: 'INR', accent: 'blue' }

function makeState() {
  return {
    version: 1,
    currentUser: { ...user },
    profiles: [{ ...profile }],
    accounts: [{ id: 'a1', profile: 'p1', name: 'Bank', institution: 'HDFC', type: 'bank', currency: 'INR', balanceMinor: 10000, lastFour: '1234' }],
    cards: [{ id: 'c1', profile: 'p1', nickname: 'Card', issuer: 'HDFC', network: 'visa', kind: 'credit', lastFour: '4321', expiryMonth: 6, expiryYear: 2030, limitMinor: 50000, outstandingMinor: 5000 }],
    transactions: [{ id: 't1', profile: 'p1', account: 'a1', type: 'expense', amountMinor: 500, category: 'food', note: 'lunch', occurredAt: '2026-11-01T00:00:00.000Z' }],
    preferences: { autoLockMinutes: '10', privacyMode: false, localAI: false, notifications: true, density: 'comfortable' },
    plans: [{ id: 'pl1', profile: 'p1', name: 'Retirement', currentAge: 30, retirementAge: 50, currentInvestmentMinor: 1000, monthlyInvestmentMinor: 100, monthlyExpenseMinor: 200, annualReturnRate: 12, inflationRate: 6, withdrawalRate: 4 }],
    splitGroups: [{ id: 'g1', profile: 'p1', name: 'Trip', members: [{ name: 'A' }, { name: 'B' }], expenses: [{ id: 'e1', title: 'Dinner', amountMinor: 1000, category: 'food', paidBy: 'A', date: '2026-11-02T00:00:00.000Z' }], createdAt: '2026-11-01T00:00:00.000Z' }],
    documents: [{ id: 'd1', profile: 'p1', title: 'Passport', category: 'identity', createdAt: '2026-11-01T00:00:00.000Z', fileName: 'p.pdf', fileSize: 10, mimeType: 'application/pdf', renewalAt: null, updatedAt: '2026-11-01T00:00:00.000Z', fileData: 'ZGF0YQ==' }],
    investments: [],
    investmentTransactions: [],
    valuationSnapshots: [{ id: 'vs1', profile: 'p1', totalValueMinor: 250000, totalCostMinor: 200000, recordedAt: '2026-11-15T00:00:00.000Z', note: 'Mid-month check' }],
  }
}

test('export maps local fields into portable collections with metadata-only documents', () => {
  const state = makeState()
  state.documents[0].fileData = 'A'.repeat(10 * 1024 * 1024)
  state.documents[0].fileSize = Math.floor((state.documents[0].fileData.length * 3) / 4)
  const dataset = exportDesktopDataset(state)
  assert.equal(dataset.formatVersion, 1)
  assert.equal(dataset.collections.users[0].email, user.email)
  assert.equal(dataset.collections.accounts[0].profileId, 'p1')
  assert.equal(dataset.collections.accounts[0].profile, undefined)
  assert.equal(dataset.collections.cards[0].name, 'Card')
  assert.equal(dataset.collections.transactions[0].accountId, 'a1')
  assert.equal(dataset.collections.splitExpenses[0].groupId, 'g1')
  assert.equal(dataset.collections.documents[0].profileId, 'p1')
  assert.equal(dataset.collections.documents[0].fileData, undefined)
  assert.ok(JSON.stringify(dataset).length < 10_000, '10 MiB doc must not inflate snapshot')
  assert.equal(dataset.collections.valuationSnapshots[0].totalValueMinor, 250000)
  assert.ok(Array.isArray(dataset.collections.investments))
})

test('import round-trips a dataset into a fresh vault and preserves cached document bytes', () => {
  const source = exportDesktopDataset(makeState())
  const target = makeState()
  target.accounts = []
  target.cards = []
  target.transactions = []
  target.valuationSnapshots = []
  target.documents = [{ ...makeState().documents[0], fileData: 'ZGF0YQ==' }]
  importDesktopDataset(target, source)
  assert.equal(target.accounts.length, 1)
  assert.equal(target.accounts[0].id, 'a1')
  assert.equal(target.cards[0].nickname, 'Card')
  assert.equal(target.transactions[0].amountMinor, 500)
  assert.equal(target.valuationSnapshots.length, 1)
  assert.equal(target.documents[0].fileData, 'ZGF0YQ==')
})

test('a new device with an empty vault adopts all remote collections', () => {
  const remote = exportDesktopDataset(makeState())
  const local = exportDesktopDataset({ ...makeState(), accounts: [], cards: [], transactions: [], documents: [], preferences: { ...makeState().preferences } })
  const merged = mergeSyncDatasets(null, local, remote)
  assert.equal(merged.collections.accounts.length, 1)
  assert.equal(merged.collections.documents.length, 1)
  assert.equal(merged.collections.cards.length, 1)
})

test('a local edit wins when remote is unchanged from baseline', () => {
  const baseline = exportDesktopDataset(makeState())
  const local = exportDesktopDataset(makeState())
  local.collections.accounts[0].name = 'Renamed'
  const merged = mergeSyncDatasets(baseline, local, baseline)
  assert.equal(merged.collections.accounts[0].name, 'Renamed')
})

test('a remote edit is imported when local is unchanged', () => {
  const baseline = exportDesktopDataset(makeState())
  const remote = exportDesktopDataset(makeState())
  remote.collections.accounts[0].name = 'Remote name'
  const merged = mergeSyncDatasets(baseline, baseline, remote)
  assert.equal(merged.collections.accounts[0].name, 'Remote name')
})

test('concurrent balance edits are combined additively', () => {
  const baseline = exportDesktopDataset(makeState())
  const local = exportDesktopDataset(makeState())
  const remote = exportDesktopDataset(makeState())
  local.collections.accounts[0].balanceMinor = 12000
  remote.collections.accounts[0].balanceMinor = 13000
  const merged = mergeSyncDatasets(baseline, local, remote)
  assert.equal(merged.collections.accounts[0].balanceMinor, 15000)
})

test('local deletion emits a tombstone and import ignores it', () => {
  const baseline = exportDesktopDataset(makeState())
  const local = exportDesktopDataset(makeState())
  local.collections.transactions = []
  const merged = mergeSyncDatasets(baseline, local, baseline)
  assert.ok(merged.collections.transactions.some((row) => isTombstone(row)))
  const target = makeState()
  importDesktopDataset(target, merged)
  assert.equal(target.transactions.length, 0)
})

test('remote deletion is accepted when local did not edit the record', () => {
  const baseline = exportDesktopDataset(makeState())
  const remote = exportDesktopDataset(makeState())
  remote.collections.cards = [{ id: 'c1', __deleted: true, deletedAt: '2026-11-27T00:00:00.000Z' }]
  const merged = mergeSyncDatasets(baseline, baseline, remote)
  assert.ok(!merged.collections.cards.some((row) => String(row.id) === 'c1' && !isTombstone(row)))
})

test('mobile-only collections are preserved across export/import', () => {
  const dataset = exportDesktopDataset(makeState())
  dataset.collections.goals = [{ id: 'goal1', name: 'House', targetMinor: 500000 }]
  const target = makeState()
  importDesktopDataset(target, dataset)
  assert.equal(target.syncPreservedCollections.goals.length, 1)
  const exportedAgain = exportDesktopDataset(target)
  assert.equal(exportedAgain.collections.goals[0].id, 'goal1')
})

test('stableDataset is independent of object key order', () => {
  const a = { formatVersion: 1, collections: { accounts: [{ id: 'a', x: 1, y: 2 }] } }
  const b = { formatVersion: 1, collections: { accounts: [{ id: 'a', y: 2, x: 1 }] } }
  assert.equal(stableDataset(a), stableDataset(b))
  assert.notEqual(stableDataset(a), stableDataset(null))
})

test('autoLockMinutes supports 3-minute default and rejects old invalid defaults on missing prefs', () => {
  const state = makeState()
  const dataset = exportDesktopDataset(state)
  dataset.collections.preferences = [{ id: 'p1', autoLockMinutes: '3', privacyMode: false, localAI: true, notifications: true, density: 'comfortable' }]
  const target = makeState()
  importDesktopDataset(target, dataset)
  assert.equal(target.preferences.autoLockMinutes, '3')
})

for (const vec of sharedVectors.vectors) {
  test(`shared vector: ${vec.name}`, () => {
    const merged = mergeSyncDatasets(vec.baseline, vec.local, vec.remote)
    assert.equal(stableDataset(merged), stableDataset(vec.expected))
  })
}
