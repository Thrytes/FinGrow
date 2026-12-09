import React from 'react'
import { createRoot } from 'react-dom/client'
import FinGrowApp from '../src/app/(frontend)/FinGrowApp'

;(window as any).__FINGROW_DESKTOP__ = true
;(window as any).__FINGROW_BACKEND_URL__ = 'https://fingrow-backend-thrytes.vercel.app'

const iso = (days: number) => new Date(Date.now() - days * 86400000).toISOString()
const profile = { id: 'prf_personal', name: "Jordan's Personal", kind: 'personal' as const, baseCurrency: 'INR', accent: 'amber' as const }
const authOnly = new URLSearchParams(location.search).has('auth')

const root = document.getElementById('root')
if (root) {
  createRoot(root).render(
    <FinGrowApp
      currentUser={authOnly ? null : { id: 1, email: 'jordan@example.com', fullName: 'Jordan Miles' }}
      profiles={authOnly ? [] : [profile]}
      accounts={[
        { id: 'acc1', profile: 'prf_personal', name: 'HDFC Savings', institution: 'HDFC Bank', type: 'bank', currency: 'INR', balanceMinor: 18452000, lastFour: '4021' },
      ] as any}
      cards={[
        { id: 'card1', profile: 'prf_personal', nickname: 'Everyday Gold', issuer: 'HDFC Bank', kind: 'credit', network: 'visa', lastFour: '4021', expiryMonth: 8, expiryYear: 2029, outstandingMinor: 842500, limitMinor: 5000000, monthlyLimitMinor: 2000000, rewardPointsPer100: 4, rewardPointValue: 0.25, rewardRateSummary: '4 reward points per ₹100', rewardRules: 'Fuel and groceries earn 10x points. Cap 2,000 points per statement cycle.' },
        { id: 'card2', profile: 'prf_personal', nickname: 'Travel Reserve', issuer: 'ICICI Bank', kind: 'credit', network: 'mastercard', lastFour: '8817', expiryMonth: 3, expiryYear: 2028, outstandingMinor: 0, limitMinor: 8000000, monthlyLimitMinor: 3000000, rewardPointsPer100: 6, rewardPointValue: 0.4, rewardRateSummary: '6 reward points per ₹100 on travel', rewardRules: 'Airline vouchers redeem at 0.4 paise per point.' },
        { id: 'card3', profile: 'prf_personal', nickname: 'Debit Prime', issuer: 'SBI', kind: 'debit', network: 'rupay', lastFour: '1190', expiryMonth: 11, expiryYear: 2030, outstandingMinor: 0, limitMinor: 0, linkedAccountId: 'acc1' },
      ] as any}
      transactions={[] as any}
      preferences={{ autoLockMinutes: '5', privacyMode: false, localAI: true, notifications: true, density: 'comfortable' } as any}
      documents={[] as any}
      investments={[] as any}
      desktopOverride
    />,
  )
}
