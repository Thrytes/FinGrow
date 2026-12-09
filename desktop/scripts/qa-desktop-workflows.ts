import * as a from '../src/app/(frontend)/desktop-actions'
import { desktopStore as store } from '../src/lib/desktop-store'

const results: { name: string; passed: boolean; error?: string }[] = []
const fd = (values: Record<string, string | File>) => {
  const data = new FormData()
  for (const [key, value] of Object.entries(values)) data.set(key, value)
  return data
}
const assert = (value: unknown, message = 'Assertion failed') => { if (!value) throw new Error(message) }
const ok = async (promise: Promise<{ ok: boolean; error?: string }>) => {
  const value = await promise
  assert(value.ok, value.error)
}
const test = async (name: string, fn: () => Promise<void> | void) => {
  try { await fn(); results.push({ name, passed: true }) }
  catch (error) { results.push({ name, passed: false, error: String(error) }) }
  document.body.textContent = JSON.stringify({ running: true, results }, null, 2)
}
async function run() {
  const email = 'audit-' + Date.now() + '@example.invalid'
  const password = crypto.randomUUID()
  await store.init()
  await test('Reject invalid signup', async () => assert(!(await a.signUpAction(fd({ fullName: 'A', email, password }))).ok))
  await test('Create encrypted vault', () => ok(a.signUpAction(fd({ fullName: 'Audit Profile', email, password, importLegacy: 'false', remember: 'false' }))))
  const profile = String(store.getProfiles()[0].id)
  await test('Reject duplicate signup', async () => assert(!(await a.signUpAction(fd({ fullName: 'Audit Profile', email, password }))).ok))
  await test('Create bank and investment accounts', async () => {
    for (const [name, type] of [['Checking', 'bank'], ['Savings', 'bank'], ['Portfolio', 'investment']]) await ok(a.createAccountAction(fd({ profile, name, type, institution: 'Audit Bank', balance: '1000' })))
    assert(store.getAccounts().length === 3)
  })
  const bank = String(store.getAccounts().find(x => x.name === 'Checking')!.id)
  const second = String(store.getAccounts().find(x => x.name === 'Savings')!.id)
  const investment = String(store.getAccounts().find(x => x.type === 'investment')!.id)
  await test('Reject invalid account without mutation', async () => {
    assert(!(await a.createAccountAction(fd({ profile, name: 'Invalid', type: 'bank', institution: 'Audit Bank', balance: 'NaN' }))).ok)
    assert(store.getAccounts().length === 3)
  })
  await test('Income increases account balance', async () => {
    await ok(a.createTransactionAction(fd({ profile, account: bank, type: 'income', category: 'income', amount: '100' })))
    assert(store.getAccounts().find(x => String(x.id) === bank)!.balanceMinor === 110000)
  })
  await test('Expense decreases balance', async () => {
    await ok(a.createTransactionAction(fd({ profile, account: bank, type: 'expense', category: 'food', amount: '25.50' })))
    assert(store.getAccounts().find(x => String(x.id) === bank)!.balanceMinor === 107450)
  })
  await test('Transfer conserves total money', async () => {
    const before = store.getAccounts().reduce((s, x) => s + x.balanceMinor, 0)
    await ok(a.createTransactionAction(fd({ profile, account: bank, destinationAccount: second, type: 'transfer', category: 'transfer', amount: '50' })))
    assert(store.getAccounts().reduce((s, x) => s + x.balanceMinor, 0) === before)
  })
  await test('Reject self transfer', async () => assert(!(await a.createTransactionAction(fd({ profile, account: bank, destinationAccount: bank, type: 'transfer', category: 'transfer', amount: '50' }))).ok))
  await test('Reject negative expense', async () => assert(!(await a.createTransactionAction(fd({ profile, account: bank, type: 'expense', category: 'food', amount: '-1' }))).ok))
  await test('Reject foreign profile transaction', async () => assert(!(await a.createTransactionAction(fd({ profile: 'missing', account: bank, type: 'expense', category: 'food', amount: '1' }))).ok))
  await test('Concurrent transactions preserve both updates', async () => {
    const before = store.getAccounts().find(x => String(x.id) === bank)!.balanceMinor
    await Promise.all([1, 2].map(() => ok(a.createTransactionAction(fd({ profile, account: bank, type: 'income', category: 'income', amount: '1' })))))
    assert(store.getAccounts().find(x => String(x.id) === bank)!.balanceMinor === before + 200)
  })
  await test('Create credit card', () => ok(a.createCardAction(fd({ profile, nickname: 'Audit Card', issuer: 'Audit Bank', network: 'visa', kind: 'credit', lastFour: '4242', expiryMonth: '12', expiryYear: String(new Date().getFullYear() + 2), limit: '5000', outstanding: '200' }))))
  await test('Reject expired card', async () => assert(!(await a.createCardAction(fd({ profile, nickname: 'Expired', issuer: 'Audit Bank', network: 'visa', kind: 'credit', lastFour: '4242', expiryMonth: '1', expiryYear: '2000', limit: '1' }))).ok))
  await test('Save preferences', async () => {
    await ok(a.updatePreferencesAction(fd({ autoLockMinutes: '5', density: 'compact', privacyMode: 'true', notifications: 'false', localAI: 'true' })))
    assert(store.getSnapshot()!.preferences.privacyMode)
  })
  await test('Reject invalid preferences', async () => assert(!(await a.updatePreferencesAction(fd({ autoLockMinutes: '0', density: 'invalid' }))).ok))
  const plan = { profile, name: 'Retirement', currentAge: '30', retirementAge: '60', currentInvestment: '1000', monthlyInvestment: '100', monthlyExpense: '100', annualReturnRate: '8', inflationRate: '5', withdrawalRate: '4' }
  await test('Create and update financial plan', async () => {
    await ok(a.createFinancialPlanAction(fd(plan)))
    const id = String(store.getSnapshot()!.plans[0].id)
    await ok(a.createFinancialPlanAction(fd({ ...plan, planId: id, name: 'Updated plan' })))
    assert(store.getSnapshot()!.plans.length === 1 && store.getSnapshot()!.plans[0].name === 'Updated plan')
  })
  await test('Reject retirement before current age', async () => assert(!(await a.createFinancialPlanAction(fd({ ...plan, retirementAge: '25' }))).ok))
  await test('Create group with unique members', async () => {
    await ok(a.createSplitGroupAction(fd({ profile, name: 'Audit Trip', members: 'Alex, Sam, alex' })))
    assert(store.getSnapshot()!.splitGroups[0].members.length === 2)
  })
  const groupId = String(store.getSnapshot()!.splitGroups[0].id)
  await test('Add group expense', () => ok(a.addGroupExpenseAction(fd({ groupId, title: 'Dinner', category: 'food', amount: '50', paidBy: 'Alex' }))))
  await test('Reject unknown payer', async () => assert(!(await a.addGroupExpenseAction(fd({ groupId, title: 'Dinner', category: 'food', amount: '50', paidBy: 'Unknown' }))).ok))
  await test('Settle group', async () => {
    await ok(a.settleGroupAction(fd({ groupId })))
    assert(store.getSnapshot()!.splitGroups[0].expenses.every(x => x.settledAt))
  })
  await test('Delete group expense and group', async () => {
    await ok(a.deleteGroupExpenseAction(store.getSnapshot()!.splitGroups[0].expenses[0].id))
    await ok(a.deleteSplitGroupAction(groupId))
    assert(store.getSnapshot()!.splitGroups.length === 0)
  })
  await test('Reject disguised document', async () => assert(!(await a.uploadFinancialDocumentAction(fd({ profile, title: 'Bad file', category: 'other', file: new File(['invalid'], 'bad.pdf', { type: 'application/pdf' }) }))).ok))
  await test('Upload and decrypt PDF', async () => {
    await ok(a.uploadFinancialDocumentAction(fd({ profile, title: 'Audit PDF', category: 'statement', file: new File(['%PDF-1.4\n%%EOF'], 'audit.pdf', { type: 'application/pdf' }) })))
    const id = store.getSnapshot()!.documents[0].id
    const result = await a.getDocumentAccessAction(id, 'preview')
    assert(result.ok && atob(result.dataUrl!.split(',')[1]).startsWith('%PDF-1.4'))
  })
  await test('Pin document', () => ok(a.toggleDocumentOfflinePinAction(store.getSnapshot()!.documents[0].id, true)))
  await test('Reject pin of missing document', async () => assert(!(await a.toggleDocumentOfflinePinAction('missing', true)).ok))
  await test('Record investment valuation', async () => {
    await ok(a.recordValuationAction(fd({ profile, account: investment, amount: '1500' })))
    assert(store.getAccounts().find(x => String(x.id) === investment)!.balanceMinor === 150000)
  })
  await test('Reject valuation of bank account', async () => assert(!(await a.recordValuationAction(fd({ profile, account: bank, amount: '1500' }))).ok))
  await test('Cloud linking must not claim unauthenticated success', async () => assert(!(await a.linkCloudAccountAction('audit@example.invalid', 'wrong-password')).ok))
  await test('Cloud sync must not acknowledge unsent operations', async () => assert(!(await a.syncProfileOperationsAction(profile, [{ opId: 'audit-op', type: 'test', payload: {}, clientTimestamp: new Date().toISOString() }])).ok))
  await test('Delete document', async () => {
    await ok(a.deleteDocumentAction(store.getSnapshot()!.documents[0].id))
    assert(store.getSnapshot()!.documents.length === 0)
  })
  const beforeLock = JSON.stringify(store.getSnapshot())
  await test('Lock removes decrypted snapshot', async () => { await a.logoutAction(); assert(store.getSnapshot() === null) })
  await test('Reject mutation while locked', async () => assert(!(await a.createProfileAction(fd({ name: 'Locked', kind: 'personal' }))).ok))
  await test('Wrong password rejected', async () => assert(!(await a.loginAction(fd({ email, password: 'incorrect' }))).ok))
  await test('Unlock restores all persisted data', async () => {
    await ok(a.loginAction(fd({ email, password })))
    assert(JSON.stringify(store.getSnapshot()) === beforeLock)
  })
  await a.logoutAction()
  document.body.textContent = JSON.stringify({ running: false, passed: results.filter(x => x.passed).length, failed: results.filter(x => !x.passed).length, results }, null, 2)
}
run().catch(error => { document.body.textContent = JSON.stringify({ fatal: String(error), results }) })
