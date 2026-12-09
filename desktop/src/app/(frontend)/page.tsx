import config from '@payload-config'
import { getPayload } from 'payload'
import FinGrowApp, {
  type FinGrowAccount,
  type FinGrowCard,
  type FinGrowPreferences,
  type FinGrowPlan,
  type FinGrowProfile,
  type FinGrowSplitGroup,
  type FinGrowDocument,
  type FinGrowTransaction,
} from './FinGrowApp'
import { appAuth } from '@/lib/app-auth'

const relationshipID = (value: any): string | number =>
  value && typeof value === 'object' ? value.id : value

export default async function HomePage() {
  if (!process.env.FIGMA_EID) {
    return (
      <iframe
        src="/desktop/index.html"
        style={{
          position: 'fixed',
          top: 0,
          left: 0,
          width: '100vw',
          height: '100vh',
          border: 'none',
          margin: 0,
          padding: 0,
          overflow: 'hidden',
          background: '#0a0f1d',
        }}
        title="FinGrow Local Workspace"
      />
    )
  }

  const user = await appAuth.currentUser()
  let profiles: FinGrowProfile[] = []
  let accounts: FinGrowAccount[] = []
  let cards: FinGrowCard[] = []
  let transactions: FinGrowTransaction[] = []
  let preferences: FinGrowPreferences | null = null
  let plans: FinGrowPlan[] = []
  let splitGroups: FinGrowSplitGroup[] = []
  let documents: FinGrowDocument[] = []

  if (user) {
    const payload = await getPayload({ config })

    const domainPayload = payload as any
    const [
      profileResult,
      accountResult,
      cardResult,
      transactionResult,
      preferenceResult,
      planResult,
      splitGroupResult,
      splitExpenseResult,
      documentResult,
    ] = await Promise.all([
      payload.find({
        collection: 'vault-profiles',
        depth: 0,
        pagination: false,
        overrideAccess: false,
        user,
        sort: 'createdAt',
      }),
      payload.find({
        collection: 'financial-accounts',
        depth: 0,
        pagination: false,
        overrideAccess: false,
        user,
        sort: 'createdAt',
        where: { archived: { not_equals: true } },
      }),
      domainPayload.find({
        collection: 'payment-cards',
        depth: 0,
        pagination: false,
        overrideAccess: false,
        user,
        sort: '-createdAt',
      }),
      domainPayload.find({
        collection: 'transactions',
        depth: 0,
        pagination: false,
        overrideAccess: false,
        user,
        sort: '-occurredAt',
      }),
      domainPayload.find({
        collection: 'user-preferences',
        depth: 0,
        limit: 1,
        overrideAccess: false,
        user,
      }),
      domainPayload.find({
        collection: 'financial-plans',
        depth: 0,
        pagination: false,
        overrideAccess: false,
        user,
        sort: '-createdAt',
      }),
      domainPayload.find({
        collection: 'split-groups',
        depth: 0,
        pagination: false,
        overrideAccess: false,
        user,
        sort: '-createdAt',
      }),
      domainPayload.find({
        collection: 'split-expenses',
        depth: 0,
        pagination: false,
        overrideAccess: false,
        user,
        sort: '-occurredAt',
      }),
      domainPayload.find({
        collection: 'financial-documents',
        depth: 1,
        pagination: false,
        overrideAccess: false,
        user,
        sort: '-createdAt',
      }),
    ])

    profiles = profileResult.docs.map((profile) => ({
      id: profile.id,
      name: profile.name,
      kind: profile.kind,
      baseCurrency: profile.baseCurrency,
      accent: profile.accent,
    }))
    accounts = accountResult.docs.map((account) => ({
      id: account.id,
      profile: relationshipID(account.profile),
      name: account.name,
      institution: account.institution,
      type: account.type,
      currency: account.currency,
      balanceMinor: account.balanceMinor,
      lastFour: account.lastFour,
    }))
    cards = cardResult.docs.map((card: any) => ({
      id: card.id,
      profile: relationshipID(card.profile),
      nickname: card.nickname,
      issuer: card.issuer,
      network: card.network,
      kind: card.kind,
      lastFour: card.lastFour,
      expiryMonth: card.expiryMonth,
      expiryYear: card.expiryYear,
      limitMinor: card.limitMinor || 0,
      outstandingMinor: card.outstandingMinor || 0,
      paymentDueAt: card.paymentDueAt,
    }))
    transactions = transactionResult.docs.map((transaction: any) => ({
      id: transaction.id,
      profile: relationshipID(transaction.profile),
      account: relationshipID(transaction.account),
      ...(transaction.destinationAccount
        ? { destinationAccount: relationshipID(transaction.destinationAccount) }
        : {}),
      type: transaction.type,
      amountMinor: transaction.amountMinor,
      category: transaction.category,
      note: transaction.note,
      occurredAt: transaction.occurredAt,
    }))
    const savedPreferences = preferenceResult.docs[0]
    if (savedPreferences) {
      preferences = {
        autoLockMinutes: savedPreferences.autoLockMinutes,
        privacyMode: savedPreferences.privacyMode,
        localAI: savedPreferences.localAI,
        notifications: savedPreferences.notifications,
        density: savedPreferences.density,
      }
    }
    plans = planResult.docs.map((plan: any) => ({
      id: plan.id,
      profile: relationshipID(plan.profile),
      name: plan.name,
      currentAge: plan.currentAge,
      retirementAge: plan.retirementAge,
      currentInvestmentMinor: plan.currentInvestmentMinor,
      monthlyInvestmentMinor: plan.monthlyInvestmentMinor,
      monthlyExpenseMinor: plan.monthlyExpenseMinor,
      annualReturnRate: plan.annualReturnRate,
      inflationRate: plan.inflationRate,
      withdrawalRate: plan.withdrawalRate,
    }))
    const expensesByGroup = new Map<string, any[]>()
    for (const expense of splitExpenseResult.docs as any[]) {
      const groupID = relationshipID(expense.group)
      const key = String(groupID)
      const current = expensesByGroup.get(key) ?? []
      current.push({
        id: expense.id,
        title: expense.description,
        amountMinor: expense.amountMinor,
        category: expense.category || 'other',
        paidBy: expense.paidBy,
        date: expense.occurredAt,
        settledAt: expense.settledAt ?? null,
      })
      expensesByGroup.set(key, current)
    }
    splitGroups = splitGroupResult.docs.map((group: any) => ({
      id: group.id,
      profile: relationshipID(group.profile),
      name: group.name,
      members: group.members.map((member: any) => ({
        name: member.name,
        email: member.email ?? null,
      })),
      expenses: expensesByGroup.get(String(group.id)) ?? [],
      createdAt: group.createdAt,
    }))
    documents = documentResult.docs.map((document: any) => ({
      id: document.id,
      profile: relationshipID(document.profile),
      title: document.title,
      category: document.category,
      createdAt: document.createdAt,
      updatedAt: document.updatedAt,
      renewalAt: document.renewalAt ?? null,
      fileName: typeof document.file === 'object' && document.file ? document.file.filename : null,
      fileUrl: document.file ? `/api/documents/${encodeURIComponent(String(document.id))}` : null,
      fileSize: typeof document.file === 'object' && document.file ? document.file.filesize : null,
      mimeType: typeof document.file === 'object' && document.file ? document.file.mimeType : null,
    }))
  }

  return (
    <FinGrowApp
      currentUser={
        user
          ? {
              id: user.id,
              email: user.email,
              fullName: user.fullName,
            }
          : null
      }
      profiles={profiles}
      accounts={accounts}
      cards={cards}
      transactions={transactions}
      preferences={preferences}
      plans={plans}
      splitGroups={splitGroups}
      documents={documents}
    />
  )
}
