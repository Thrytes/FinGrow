'use client'

import { desktopStore } from '@/lib/desktop-store'
import { hasLocalRecoveryKey } from '@/lib/vault-recovery'
import { currencyCodes, currencyDecimalDigits } from '@/lib/currencies'
import { isWindowInBackground, notifySystem } from '@/lib/system-notifications'
import {
  Fragment,
  useEffect,
  useEffectEvent,
  useId,
  useMemo,
  useRef,
  useState,
  useTransition,
  type ReactNode,
} from 'react'
import { useRouter } from 'next/navigation'
import { createPortal } from 'react-dom'
import { ScrollRails } from '@/components/ui/ScrollRails'
import ReflectiveCard from '@/components/ui/ReflectiveCard'
import {
  addGroupExpenseAction,
  createAccountAction,
  updateAccountAction,
  createCardAction,
  updateCardAction,
  createFinancialPlanAction,
  createProfileAction,
  createSplitGroupAction,
  createTransactionAction,
  deleteGroupExpenseAction,
  deleteDocumentAction,
  deleteSplitGroupAction,
  getDocumentAccessAction,
  loginAction,
  logoutAction,
  signOutAction,
  recordConsentAction,
  withdrawConsentAction,
  deleteAccountPermanentlyAction,
  exportVaultDataAction,
  requestSignUpOTPAction,
  resendSignUpOTPAction,
  settleGroupAction,
  signUpAction,
  updatePreferencesAction,
  uploadFinancialDocumentAction,
  verifySignUpOTPAction,
  recordValuationAction,
  toggleDocumentOfflinePinAction,
  createInvestmentHoldingAction,
  updateInvestmentHoldingAction,
  recordInvestmentTransactionAction,
  toggleInvestmentVisibilityAction,
  deleteInvestmentHoldingAction,
  refreshInvestmentQuotesAction,
  importInvestmentReportAction,
  prepareChatAttachmentsAction,
  runDocumentBackgroundAnalysisAction,
  applyDocumentAnalysisAction,
  changeVaultPasswordAction,
  restoreVaultBackupAction,
  setupRecoveryKeyAction,
  recoverAccountWithOtpAction,
  createRecurringRuleAction,
  processRecurringRulesAction,
  deleteRecurringRuleAction,
  upsertCategoryBudgetAction,
  deleteCategoryBudgetAction,
  linkGoalBucketAction,
} from './actions'
import { assessPortfolio, type PortfolioAssessment } from '../../lib/portfolio-assessment'
import {
  analyzeCardUrlOnBackend,
  askAiInsightsOnBackend,
  disableTwoFactorOnBackend,
  enableTwoFactorOnBackend,
  fetchAiInsightsFromBackend,
  fetchMarketQuotesFromBackend,
  generateRecoveryKey,
  getBackendBaseUrl,
  getCloudSyncCredentials,
  getSyncStatus,
  getTwoFactorStatusOnBackend,
  listProfileDocumentsOnBackend,
  listSessionsOnBackend,
  refreshTokenOnBackend,
  regenerateBackupCodesOnBackend,
  requestRecoveryOtpOnBackend,
  revokeSessionOnBackend,
  searchMarketOnBackend,
  sendTwoFactorEmailOtpOnBackend,
  setupTwoFactorOnBackend,
  triggerAutoSync,
  type AiInsightItem,
  type BackendSessionInfo,
  type MarketSearchResult,
  type SyncStatusState,
} from '../../lib/backend-client'
import { PortfolioThemeProvider } from '../../lib/theme/portfolio-theme'

export type FinGrowProfile = {
  id: string | number
  name: string
  kind: 'personal' | 'household' | 'business'
  baseCurrency: string
  accent: 'blue' | 'teal' | 'violet' | 'amber'
}
export type InvestmentAssetType = 'stock' | 'mf' | 'etf' | 'gold' | 'silver' | 'crypto' | 'reit' | 'bond' | 'cash'
export type FinGrowInvestmentHolding = {
  id: string | number
  profile: string | number
  symbol: string
  name: string
  assetType: InvestmentAssetType
  exchange: string
  currency: string
  schemeCode?: string
  quantity: number
  avgPriceMinor: number
  currentPriceMinor: number
  priceSource: 'manual' | 'backend-live' | 'backend-eod' | 'report-import'
  lastQuoteAt?: string | null
  purchaseDate?: string | null
  folioNumber?: string
  investmentMode?: 'onetime' | 'sip'
  sipAmountMinor?: number
  stepUpPct?: number
  sipDay?: number
  sipStartDate?: string | null
  goldPurity?: '24k' | '22k'
  couponRatePct?: number
  maturityAt?: string | null
  payoutMode?: 'monthly' | 'quarterly' | 'half-yearly' | 'annual' | 'cumulative'
  hidden?: boolean
  createdAt: string
  updatedAt: string
}
export type FinGrowInvestmentTransaction = {
  id: string | number
  profile: string | number
  holdingId?: string | number | null
  symbol: string
  assetType: InvestmentAssetType
  action: 'buy' | 'sell' | 'sip' | 'dividend'
  quantity: number
  priceMinor: number
  currency: string
  occurredAt: string
  note?: string
  source: 'manual' | 'sip-auto' | 'report-import'
}
export type FinGrowAccount = {
  id: string | number
  profile: string | number
  name: string
  institution: string
  type: 'bank' | 'credit-card' | 'cash' | 'investment'
  currency: string
  balanceMinor: number
  lastFour?: string | null
  accountNumber?: string | null
  ifscCode?: string | null
  branchName?: string | null
  holderName?: string | null
  linkedMobile?: string | null
  kycEmail?: string | null
  upiId?: string | null
}
export type FinGrowCard = {
  id: string | number
  profile: string | number
  nickname: string
  issuer: string
  network: 'visa' | 'mastercard' | 'rupay' | 'amex' | 'other'
  kind: 'credit' | 'debit' | 'prepaid'
  lastFour: string
  expiryMonth: number
  expiryYear: number
  limitMinor: number
  monthlyLimitMinor?: number | null
  outstandingMinor: number
  paymentDueAt?: string | null
  linkedAccountId?: string | null
  cardUrl?: string | null
  cardImageUrl?: string | null
  rewardRateSummary?: string | null
  rewardPointsPer100?: number | null
  rewardPointValue?: number | null
  rewardRules?: string | null
}
export type FinGrowTransaction = {
  id: string | number
  profile: string | number
  account: string | number
  destinationAccount?: string | number | null
  type: 'expense' | 'income' | 'transfer'
  amountMinor: number
  category: string
  note?: string | null
  occurredAt: string
  createdAt?: string
}
export type FinGrowPreferences = {
  autoLockMinutes: '1' | '3' | '5' | '10' | '30'
  privacyMode: boolean
  localAI: boolean
  notifications: boolean
  density: 'comfortable' | 'compact'
  defaultCurrency?: string
  defaultMarket?: 'india' | 'us' | 'all'
  quoteRefreshInterval?: 'manual' | '5m' | 'launch'
  billReminderDays?: number
  sipReminders?: boolean
  budgetAlerts?: boolean
}
export type FinGrowPlan = {
  id: string | number
  profile: string | number
  name: string
  currentAge: number
  retirementAge: number
  currentInvestmentMinor: number
  monthlyInvestmentMinor: number
  monthlyExpenseMinor: number
  annualReturnRate: number
  inflationRate: number
  withdrawalRate: number
}
export type FinGrowSplitExpense = {
  id: string | number
  title: string
  amountMinor: number
  category: 'hotel' | 'food' | 'travel' | 'shopping' | 'entertainment' | 'other'
  paidBy: string
  date: string
  settledAt?: string | null
}

export type FinGrowSplitGroup = {
  id: string | number
  profile: string | number
  name: string
  members: Array<{ name: string; email?: string | null }>
  expenses?: FinGrowSplitExpense[]
  createdAt?: string
}
export type FinGrowDocument = {
  id: string | number
  profile: string | number
  title: string
  category: string
  createdAt: string
  fileName?: string | null
  fileUrl?: string | null
  fileSize?: number | null
  mimeType?: string | null
  renewalAt?: string | null
  updatedAt?: string | null
}
export type FinGrowUser = { id: string | number; email: string; fullName: string }
type IconName =
  | 'grid'
  | 'money'
  | 'card'
  | 'grow'
  | 'file'
  | 'spark'
  | 'settings'
  | 'lock'
  | 'eye'
  | 'eye-off'
  | 'bell'
  | 'plus'
  | 'arrow'
  | 'check'
  | 'users'
  | 'user'
  | 'trend'
  | 'shield'
  | 'cloud'
  | 'mail'
  | 'fingerprint'
  | 'camera'
  | 'wifi'
  | 'wifi-off'
  | 'refresh'
  | 'x'
  | 'download'
  | 'more'
  | 'calendar'
  | 'bolt'
  | 'scales'
  | 'hotel'
  | 'utensils'
  | 'car'
  | 'umbrella'
  | 'layers'
  | 'arrow-up-right'
  | 'sun'
  | 'link'
  | 'pin'

const iconPaths: Record<IconName, ReactNode> = {
  grid: (
    <>
      <rect x="3" y="3" width="7" height="7" rx="2" />
      <rect x="14" y="3" width="7" height="7" rx="2" />
      <rect x="3" y="14" width="7" height="7" rx="2" />
      <rect x="14" y="14" width="7" height="7" rx="2" />
    </>
  ),
  money: (
    <>
      <rect x="3" y="6" width="18" height="13" rx="3" />
      <path d="M16 11h5v4h-5a2 2 0 0 1 0-4Z" />
    </>
  ),
  card: (
    <>
      <rect x="2.5" y="5" width="19" height="14" rx="3" />
      <path d="M2.5 10h19M6 15h4" />
    </>
  ),
  grow: (
    <>
      <path d="M4 19V9m6 10V5m6 14v-7m4 7V3" />
      <path d="m3 12 6-5 5 4 7-8" />
    </>
  ),
  file: (
    <>
      <path d="M6 2h8l4 4v16H6z" />
      <path d="M14 2v5h5M9 12h6M9 16h6" />
    </>
  ),
  spark: (
    <>
      <path d="m12 3 1.4 4.6L18 9l-4.6 1.4L12 15l-1.4-4.6L6 9l4.6-1.4z" />
      <path d="m5 15 .7 2.3L8 18l-2.3.7L5 21l-.7-2.3L2 18l2.3-.7z" />
    </>
  ),
  settings: (
    <>
      <circle cx="12" cy="12" r="3" />
      <path d="M19 12a7 7 0 0 0-.1-1l2-1.5-2-3.5-2.5 1a7 7 0 0 0-1.7-1L14.4 3h-4.1L10 5.9a7 7 0 0 0-1.7 1L5.8 6l-2 3.5 2 1.5a7 7 0 0 0 0 2l-2 1.5 2 3.5 2.5-1a7 7 0 0 0 1.7 1l.3 2.9h4.1l.3-2.9a7 7 0 0 0 1.7-1l2.5 1 2-3.5-2-1.5a7 7 0 0 0 .1-1Z" />
    </>
  ),
  lock: (
    <>
      <rect x="5" y="10" width="14" height="11" rx="2" />
      <path d="M8 10V7a4 4 0 0 1 8 0v3" />
    </>
  ),
  eye: (
    <>
      <path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12Z" />
      <circle cx="12" cy="12" r="3" />
    </>
  ),
  'eye-off': (
    <>
      <path d="M9.88 9.88a3 3 0 1 0 4.24 4.24M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 10 7 10 7a13.16 13.16 0 0 1-1.67 2.68M6.61 6.61A13.526 13.526 0 0 0 2 12s3 7 10 7a9.74 9.74 0 0 0 5.39-1.61M2 2l20 20" />
    </>
  ),
  bell: (
    <>
      <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9" />
      <path d="M10 21h4" />
    </>
  ),
  plus: <path d="M12 5v14M5 12h14" />,
  arrow: <path d="m9 18 6-6-6-6" />,
  check: <path d="m5 12 4 4L19 6" />,
  users: (
    <>
      <circle cx="9" cy="8" r="3" />
      <circle cx="17" cy="9" r="2" />
      <path d="M3 20c0-4 2-6 6-6s6 2 6 6M15 15c4 0 6 2 6 5" />
    </>
  ),
  user: (
    <>
      <circle cx="12" cy="8" r="4" />
      <path d="M4 20c0-4 4-6 8-6s8 2 8 6" />
    </>
  ),
  shield: (
    <>
      <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
    </>
  ),
  cloud: (
    <>
      <path d="M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9Z" />
    </>
  ),
  mail: (
    <>
      <rect width="20" height="16" x="2" y="4" rx="2" />
      <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7" />
    </>
  ),
  fingerprint: (
    <>
      <path d="M12 10a2 2 0 0 0-2 2c0 1.02-.1 2.51-.26 4" />
      <path d="M14 13.12c0 2.38 0 6.38-1 8.88" />
      <path d="M17.29 21.02c.12-.6.43-2.3.5-3.02" />
      <path d="M2 12a10 10 0 0 1 18-6" />
      <path d="M2 16h.01" />
      <path d="M21.8 16c.2-2 .131-5.354 0-6" />
      <path d="M5 19.5C5.5 18 6 15 6 12a6 6 0 0 1 .34-2" />
      <path d="M8.65 22c.21-.66.45-1.32.57-2" />
      <path d="M9 6.8a6 6 0 0 1 9 5.2v2" />
    </>
  ),
  camera: (
    <>
      <path d="M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3l-2.5-3z" />
      <circle cx="12" cy="13" r="3" />
    </>
  ),
  wifi: (
    <>
      <path d="M5 13a10 10 0 0 1 14 0M8.5 16.5a5 5 0 0 1 7 0M12 20h.01" />
    </>
  ),
  'wifi-off': (
    <>
      <path d="M1 1l22 22M16.72 11.06A10.94 10.94 0 0 1 19 12.55M5 12.55a10.94 10.94 0 0 1 5.17-2.39M10.71 5.05A16 16 0 0 1 22.58 9M1.42 9a15.91 15.91 0 0 1 4.7-2.88M8.53 16.11a6 6 0 0 1 6.95 0M12 20h.01" />
    </>
  ),
  refresh: (
    <>
      <path d="M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8" />
      <path d="M21 3v5h-5" />
      <path d="M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16" />
      <path d="M8 16H3v5" />
    </>
  ),
  trend: (
    <>
      <path d="m3 17 6-6 4 4 8-9" />
      <path d="M15 6h6v6" />
    </>
  ),
  x: <path d="M6 6l12 12M18 6 6 18" />,
  download: (
    <>
      <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
      <polyline points="7 10 12 15 17 10" />
      <line x1="12" y1="15" x2="12" y2="3" />
    </>
  ),
  more: (
    <>
      <circle cx="12" cy="12" r="1.5" />
      <circle cx="12" cy="5" r="1.5" />
      <circle cx="12" cy="19" r="1.5" />
    </>
  ),
  calendar: (
    <>
      <rect x="3" y="4" width="18" height="18" rx="2" ry="2" />
      <line x1="16" y1="2" x2="16" y2="6" />
      <line x1="8" y1="2" x2="8" y2="6" />
      <line x1="3" y1="10" x2="21" y2="10" />
    </>
  ),
  bolt: <polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2" />,
  scales: (
    <>
      <path d="m16 16 3-8 3 8c-.87.65-1.92 1-3 1s-2.13-.35-3-1ZM2 16l3-8 3 8c-.87.65-1.92 1-3 1s-2.13-.35-3-1ZM7 21h10M12 3v18M3 7h18" />
    </>
  ),
  hotel: (
    <>
      <path d="M2 4v16M2 8h18a2 2 0 0 1 2 2v10M2 17h20M6 8v9" />
    </>
  ),
  utensils: (
    <>
      <path d="M18 2v6a3 3 0 0 1-3 3 3 3 0 0 1-3-3V2M15 11v11M5 2v8a2 2 0 0 0 2 2h0a2 2 0 0 0 2-2V2M7 12v10" />
    </>
  ),
  car: (
    <>
      <path d="M19 17h2c.6 0 1-.4 1-1v-3c0-.9-.7-1.7-1.5-1.9C18.7 10.6 16 10 16 10s-1.3-1.4-2.2-2.3c-.5-.4-1.1-.7-1.8-.7H5c-.6 0-1.1.4-1.4.9l-1.5 2.8C2.1 11 2 11.5 2 12v4c0 .6.4 1 1 1h2" />
      <circle cx="7" cy="17" r="2" />
      <circle cx="17" cy="17" r="2" />
    </>
  ),
  umbrella: (
    <>
      <path d="M22 12A10 10 0 0 0 2 12h20ZM12 12v6a2 2 0 0 0 4 0" />
    </>
  ),
  layers: (
    <>
      <path d="m12 2 9 4.9-9 4.9-9-4.9 9-4.9ZM3 11.8l9 4.9 9-4.9M3 16.7l9 4.9 9-4.9" />
    </>
  ),
  'arrow-up-right': (
    <>
      <path d="M7 17 17 7M7 7h10v10" />
    </>
  ),
  sun: (
    <>
      <circle cx="12" cy="12" r="4" />
      <path d="M12 2v2m0 16v2M4.93 4.93l1.41 1.41m11.32 11.32 1.41 1.41M2 12h2m16 0h2M6.34 17.66l-1.41 1.41m12.73-12.73 1.41-1.41" />
    </>
  ),
  link: (
    <>
      <path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71" />
      <path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71" />
    </>
  ),
  pin: (
    <>
      <line x1="12" y1="17" x2="12" y2="22" />
      <path d="M5 17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.89A2 2 0 0 1 15 10.77V5a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1v5.77a2 2 0 0 1-1.11 1.79l-1.78.89A2 2 0 0 0 5 15.24Z" />
    </>
  ),
}
function Icon({ name, size = 18 }: { name: IconName; size?: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.8"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden
    >
      {iconPaths[name]}
    </svg>
  )
}
function Logo({ compact = false }: { compact?: boolean }) {
  return (
    <div className={`fg-logo ${compact ? 'compact' : ''}`}>
      <span className="fg-mark">
        <i />
        <i />
        <i />
      </span>
      <b>FinGrow</b>
    </div>
  )
}
const profileCurrency = () =>
  desktopStore.getPreferences().defaultCurrency || 'INR'

const money = (minor: number) => {
  const currency = profileCurrency()
  return new Intl.NumberFormat(undefined, {
    style: 'currency',
    currency,
    maximumFractionDigits: 0,
  }).format(minor / 10 ** currencyDecimalDigits(currency))
}

const moneyWithDecimals = (minor: number, currency = profileCurrency()) => {
  const digits = currencyDecimalDigits(currency)
  return new Intl.NumberFormat(currency === 'INR' ? 'en-IN' : undefined, {
    style: 'currency',
    currency,
    minimumFractionDigits: digits,
    maximumFractionDigits: digits,
  }).format(minor / 10 ** digits)
}

const formatBytes = (bytes?: number | null) => {
  if (!bytes) return 'Size unavailable'
  if (bytes >= 1048576) return `${(bytes / 1048576).toFixed(1)} MB`
  if (bytes >= 1024) return `${Math.round(bytes / 1024)} KB`
  return `${bytes} B`
}

const isDesktopRuntime = () =>
  typeof window !== 'undefined' &&
  ('__TAURI_INTERNALS__' in (window as unknown as Record<string, unknown>) ||
    '__FINGROW_DESKTOP__' in (window as unknown as Record<string, unknown>))

const openExternalLink = async (url: string) => {
  if (isDesktopRuntime()) {
    try {
      const { invoke } = await import('@tauri-apps/api/core')
      await invoke('open_external_link', { url })
      return
    } catch {

    }
  }
  window.open(url, '_blank', 'noopener,noreferrer')
}

const formatLakhs = (minor: number) => {
  const currency = profileCurrency()
  const amount = Math.abs(minor) / 10 ** currencyDecimalDigits(currency)
  const sign = minor < 0 ? '-' : ''
  const symbol =
    new Intl.NumberFormat(undefined, { style: 'currency', currency, maximumFractionDigits: 0 })
      .formatToParts(0)
      .find((part) => part.type === 'currency')?.value || `${currency} `
  if (amount >= 10000000) {
    return `${sign}${symbol}${(amount / 10000000).toFixed(2)}Cr`
  }
  if (amount >= 100000) {
    return `${sign}${symbol}${(amount / 100000).toFixed(2)}L`
  }
  return money(minor)
}

export function AmbientCanvas({ desktop = false }: { desktop?: boolean }) {
  return (
    <>
    {!desktop && <ScrollRails />}
    <div className="atmosphere" aria-hidden="true">
      <i className="light-pool" />
      <i className="caustic" />
      <i className="caustic second" />
    </div>
    </>
  )
}

export function WindowBar({
  theme = 'light',
  health = 'neutral',
}: {
  theme?: 'light' | 'dark'
  health?: 'good' | 'neutral' | 'bad'
}) {
  const [isMaximized, setIsMaximized] = useState(false)

  const minimize = async (e: React.MouseEvent) => {
    e.preventDefault()
    e.stopPropagation()
    try {
      const { invoke } = await import('@tauri-apps/api/core')
      await invoke('app_minimize')
    } catch {

    }
  }

  const toggleMaximize = async (e?: React.MouseEvent) => {
    if (e) {
      e.preventDefault()
      e.stopPropagation()
    }
    try {
      const { invoke } = await import('@tauri-apps/api/core')
      await invoke('app_toggle_maximize')
      setIsMaximized((prev) => !prev)
    } catch {

    }
  }

  const close = async (e: React.MouseEvent) => {
    e.preventDefault()
    e.stopPropagation()
    try {
      const { invoke } = await import('@tauri-apps/api/core')
      await invoke('app_close')
    } catch {

    }
  }

  if (!isDesktopRuntime()) return null

  return (
    <header
      className={`fg-titlebar ${theme}`}
      data-health={health}
      data-tauri-drag-region
      onDoubleClick={toggleMaximize}
    >
      <div className="fg-titlebar-left" data-tauri-drag-region>
        <span className="fg-titlebar-dot" />
      </div>
      <div className="fg-titlebar-center" data-tauri-drag-region>
        <span>FinGrow</span>
      </div>
      <div className="fg-titlebar-right" data-tauri-drag-region="false">
        <button
          type="button"
          className="fg-win-btn minimize"
          onClick={minimize}
          onMouseDown={(e) => e.stopPropagation()}
          aria-label="Minimize"
          title="Minimize"
        >
          <svg width="10" height="10" viewBox="0 0 10 10">
            <line x1="1" y1="5" x2="9" y2="5" stroke="currentColor" strokeWidth="1.2" />
          </svg>
        </button>
        <button
          type="button"
          className="fg-win-btn maximize"
          onClick={toggleMaximize}
          onMouseDown={(e) => e.stopPropagation()}
          aria-label={isMaximized ? 'Restore' : 'Maximize'}
          title={isMaximized ? 'Restore' : 'Maximize'}
        >
          {isMaximized ? (
            <svg width="10" height="10" viewBox="0 0 10 10" fill="none">
              <rect x="2.5" y="0.5" width="6.5" height="6.5" stroke="currentColor" strokeWidth="1" />
              <rect x="0.5" y="2.5" width="6.5" height="6.5" stroke="currentColor" strokeWidth="1" />
            </svg>
          ) : (
            <svg width="10" height="10" viewBox="0 0 10 10" fill="none">
              <rect x="1" y="1" width="8" height="8" stroke="currentColor" strokeWidth="1.2" />
            </svg>
          )}
        </button>
        <button
          type="button"
          className="fg-win-btn close"
          onClick={close}
          onMouseDown={(e) => e.stopPropagation()}
          aria-label="Close"
          title="Close"
        >
          <svg width="10" height="10" viewBox="0 0 10 10">
            <line x1="2" y1="2" x2="8" y2="8" stroke="currentColor" strokeWidth="1.2" />
            <line x1="8" y1="2" x2="2" y2="8" stroke="currentColor" strokeWidth="1.2" />
          </svg>
        </button>
      </div>
    </header>
  )
}

export function Intro() {
  return (
    <div className="fg-intro">
      <div className="fg-orbit orbit-one" />
      <div className="fg-orbit orbit-two" />
      <div className="fg-intro-logo">
        <span className="fg-mark animated">
          <i />
          <i />
          <i />
        </span>
      </div>
      <b>FinGrow</b>
      <span>Personal finance workspace</span>
      <em />
    </div>
  )
}

function MinimalOTPVerification({
  challenge,
  onSuccess,
  onBack,
  onResend,
}: {
  challenge: {
    challengeId: string
    email: string
    fullName?: string
    password?: string
  }
  onSuccess: () => void
  onBack: () => void
  onResend: (newChallengeId: string) => void
}) {
  const [digits, setDigits] = useState<string[]>(['', '', '', '', '', ''])
  const [status, setStatus] = useState<'idle' | 'verifying' | 'success' | 'error'>('idle')
  const [errorMessage, setErrorMessage] = useState<string>('')
  const [lastTypedIndex, setLastTypedIndex] = useState<number | null>(null)
  const [cooldown, setCooldown] = useState<number>(45)
  const [isResending, setIsResending] = useState<boolean>(false)
  const inputRefs = useRef<Array<HTMLInputElement | null>>([])

  useEffect(() => {
    inputRefs.current[0]?.focus()
  }, [])

  useEffect(() => {
    if (cooldown <= 0) return
    const timer = setInterval(() => {
      setCooldown((prev) => (prev > 0 ? prev - 1 : 0))
    }, 1000)
    return () => clearInterval(timer)
  }, [cooldown])

  useEffect(() => {
    if (lastTypedIndex === null) return
    const timeout = setTimeout(() => {
      setLastTypedIndex(null)
    }, 250)
    return () => clearTimeout(timeout)
  }, [lastTypedIndex])

  const handleVerify = async (codeToVerify: string) => {
    if (status === 'verifying' || status === 'success') return
    setStatus('verifying')
    setErrorMessage('')

    try {
      const res = await verifySignUpOTPAction(
        challenge.challengeId,
        codeToVerify,
        challenge.email,
        challenge.fullName || '',
        challenge.password || '',
      )
      if (res.ok) {
        setStatus('success')
        setTimeout(() => {
          onSuccess()
        }, 1100)
      } else {
        setStatus('error')
        setErrorMessage(res.error || 'Wrong code')
        setTimeout(() => {
          inputRefs.current[5]?.focus()
        }, 50)
      }
    } catch (err: any) {
      setStatus('error')
      setErrorMessage(err?.message || 'Verification failed. Try again.')
    }
  }

  const handleDigitChange = (index: number, rawVal: string) => {
    const val = rawVal.replace(/\D/g, '')
    if (!val) {
      const next = [...digits]
      next[index] = ''
      setDigits(next)
      return
    }

    const char = val.slice(-1)
    const next = [...digits]
    next[index] = char
    setDigits(next)
    setLastTypedIndex(index)

    if (status === 'error') {
      setStatus('idle')
      setErrorMessage('')
    }

    if (index < 5) {
      inputRefs.current[index + 1]?.focus()
    }

    if (next.every((d) => d.length === 1)) {
      void handleVerify(next.join(''))
    }
  }

  const handleKeyDown = (index: number, e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Backspace') {
      if (digits[index]) {
        const next = [...digits]
        next[index] = ''
        setDigits(next)
      } else if (index > 0) {
        inputRefs.current[index - 1]?.focus()
        const next = [...digits]
        next[index - 1] = ''
        setDigits(next)
      }
    } else if (e.key === 'ArrowLeft' && index > 0) {
      inputRefs.current[index - 1]?.focus()
    } else if (e.key === 'ArrowRight' && index < 5) {
      inputRefs.current[index + 1]?.focus()
    } else if (e.key === 'Enter') {
      const code = digits.join('')
      if (code.length === 6) {
        void handleVerify(code)
      }
    }
  }

  const handlePaste = (e: React.ClipboardEvent) => {
    e.preventDefault()
    const pasted = e.clipboardData.getData('text').replace(/\D/g, '').slice(0, 6)
    if (!pasted) return

    const next = [...digits]
    for (let i = 0; i < 6; i++) {
      next[i] = pasted[i] || ''
    }
    setDigits(next)
    setLastTypedIndex(pasted.length - 1)

    if (status === 'error') {
      setStatus('idle')
      setErrorMessage('')
    }

    const focusTarget = Math.min(pasted.length, 5)
    inputRefs.current[focusTarget]?.focus()

    if (pasted.length === 6) {
      void handleVerify(pasted)
    }
  }

  const handleResend = async () => {
    if (cooldown > 0 || isResending) return
    setIsResending(true)
    setErrorMessage('')
    try {
      const res = await resendSignUpOTPAction(challenge.email, challenge.fullName || '')
      if (res.ok && res.challengeId) {
        onResend(res.challengeId)
        setCooldown(60)
        setDigits(['', '', '', '', '', ''])
        setStatus('idle')
        setTimeout(() => {
          inputRefs.current[0]?.focus()
        }, 50)
      } else {
        setErrorMessage(res.error || 'Unable to resend code.')
      }
    } catch {
      setErrorMessage('Could not resend code. Check your network.')
    } finally {
      setIsResending(false)
    }
  }

  return (
    <div className="fg-otp-minimal-card">
      <div className="fg-otp-minimal-header">
        <h2 className="fg-otp-minimal-title">Enter the code</h2>
        <p className="fg-otp-minimal-subtitle">
          Sent to {challenge.email}. Check your spam or junk folder if you don&apos;t see it.
        </p>
      </div>

      <div className="fg-otp-center-stage">
        {status === 'success' ? (
          <div className="fg-otp-tick-wrap">
            <svg className="fg-otp-tick-svg" viewBox="0 0 52 52" aria-hidden="true">
              <path
                className="fg-otp-tick-path"
                d="M14 27 L 23 36 L 38 18"
                fill="none"
                stroke="currentColor"
                strokeWidth="4"
                strokeLinecap="round"
                strokeLinejoin="round"
              />
            </svg>
            <p className="fg-otp-verified-label">Verified</p>
          </div>
        ) : status === 'verifying' ? (
          <div className="fg-otp-verifying-wrap">
            <div className="fg-otp-verifying-dot" />
          </div>
        ) : (
          <>
            <div
              className={`fg-otp-tiles-row ${status === 'error' ? 'has-error' : ''}`}
              onPaste={handlePaste}
            >
              {digits.map((digit, idx) => (
                <input
                  key={idx}
                  ref={(el) => {
                    inputRefs.current[idx] = el
                  }}
                  type="text"
                  inputMode="numeric"
                  autoComplete="one-time-code"
                  maxLength={1}
                  value={digit}
                  className={`fg-otp-tile ${digit ? 'filled' : ''} ${lastTypedIndex === idx ? 'just-typed' : ''}`}
                  onChange={(e) => handleDigitChange(idx, e.target.value)}
                  onKeyDown={(e) => handleKeyDown(idx, e)}
                  onPaste={handlePaste}
                  aria-label={`Digit ${idx + 1}`}
                />
              ))}
            </div>
            {errorMessage ? (
              <p className="fg-otp-error-text" role="alert">
                {errorMessage}
              </p>
            ) : null}
          </>
        )}
      </div>

      {status !== 'success' && status !== 'verifying' && (
        <div className="fg-otp-minimal-footer">
          <button
            type="button"
            className="fg-otp-resend-btn"
            disabled={cooldown > 0 || isResending}
            onClick={handleResend}
          >
            {isResending
              ? 'Sending…'
              : cooldown > 0
                ? `Didn't receive the code? Resend (0:${cooldown < 10 ? `0${cooldown}` : cooldown})`
                : `Didn't receive the code? Resend`}
          </button>
          <button type="button" className="fg-otp-back-link" onClick={onBack}>
            ← Back to Register
          </button>
        </div>
      )}
    </div>
  )
}

function hasValidConsentForEmail(email?: string | null): boolean {
  if (typeof window === 'undefined') return false
  const cleanEmail = (email || '').trim().toLowerCase()
  try {
    const keys = cleanEmail
      ? [`fingrow_consents_accepted:${cleanEmail}`, 'fingrow_consents_accepted']
      : ['fingrow_consents_accepted']
    for (const key of keys) {
      const raw = localStorage.getItem(key)
      if (!raw) continue
      const parsed = JSON.parse(raw)
      if (cleanEmail && parsed?.email && String(parsed.email).toLowerCase() !== cleanEmail) {
        continue
      }
      if (cleanEmail && key === 'fingrow_consents_accepted' && !parsed?.email) {
        continue
      }
      if (parsed?.consents?.encryptedCloudSync && parsed?.consents?.localVault) {
        return true
      }
    }
  } catch {}
  return false
}

function LegalConsentCard({
  user,
  onAccept,
  onDecline,
}: {
  user: { name: string; email: string }
  onAccept: (consents: {
    transactionalSms: boolean
    encryptedCloudSync: boolean
    localVault: boolean
    thirdPartyAI: boolean
  }) => Promise<{ ok?: boolean; error?: string } | void> | { ok?: boolean; error?: string } | void
  onDecline: () => void
}) {
  const [submitError, setSubmitError] = useState('')
  const [agreedTerms, setAgreedTerms] = useState(true)
  const [consentSms, setConsentSms] = useState(true)
  const [consentCloud, setConsentCloud] = useState(true)
  const [consentVault, setConsentVault] = useState(true)

  const [consentAI, setConsentAI] = useState(true)
  const [isSubmitting, setIsSubmitting] = useState(false)
  const [declinePrompt, setDeclinePrompt] = useState(false)

  const canProceed = agreedTerms && consentCloud && consentVault

  return (
    <>
      <div className="fg-consent-header">
        <div className="fg-consent-shield-icon">
          <Icon name="shield" size={26} />
        </div>
        <h2>Terms of Service &amp; Privacy Consents</h2>
        <p>
          Welcome, <b>{user.name}</b>. Before you begin using FinGrow, please review and grant your
          explicit consent as required by the Indian DPDP Act 2023, RBI financial guidelines, and GDPR.
        </p>
      </div>

      <div className="fg-consent-scroll-box">
        <div className="fg-consent-summary-card">
          <span className="fg-consent-badge">LEGAL CHARTER</span>
          <h4>Zero-Knowledge &amp; Local-First Guarantee</h4>
          <p>
            FinGrow stores your financial records locally on this device in an AES-256-GCM encrypted
            vault. Cloud backup is zero-knowledge: snapshots are client-encrypted before upload.
            FinGrow never sells your data and uses zero third-party advertising trackers.
          </p>
        </div>

        <div className="fg-consent-item-group">
          <label htmlFor="fg-consent-sms" className={`fg-consent-item ${consentSms ? 'selected' : ''}`}>
            <input
              id="fg-consent-sms"
              type="checkbox"
              aria-label="Financial Transaction SMS Processing (Local On-Device Only)"
              checked={consentSms}
              onChange={(e) => setConsentSms(e.target.checked)}
            />
            <div className="fg-consent-text">
              <b>Financial Transaction SMS Processing (Local On-Device Only)</b>
              <p>
                I consent to FinGrow reading financial transactional SMS alerts (bank credits, debits, UPI transfers, card statements) strictly on this device to organize my expenses. Personal texts, conversational SMS, and OTPs are never read, collected, or transmitted to any server.
              </p>
            </div>
          </label>

          <label htmlFor="fg-consent-cloud" className={`fg-consent-item ${consentCloud ? 'selected' : ''}`}>
            <input
              id="fg-consent-cloud"
              type="checkbox"
              aria-label="Encrypted Cloud Sync and Server Database Storage"
              checked={consentCloud}
              onChange={(e) => setConsentCloud(e.target.checked)}
            />
            <div className="fg-consent-text">
              <b>Encrypted Cloud Sync &amp; Server Database Storage (Required)</b>
              <p>
                I consent to FinGrow storing end-to-end encrypted backup snapshots of my financial records in the server database (Turso/libSQL) and syncing every 1 minute when online. Uploaded documents and scanned receipts are stored in your profile&apos;s backend storage for 30 days (1 month).
              </p>
            </div>
          </label>

          <label htmlFor="fg-consent-vault" className={`fg-consent-item ${consentVault ? 'selected' : ''}`}>
            <input
              id="fg-consent-vault"
              type="checkbox"
              aria-label="Local Encrypted Vault and Device Storage"
              checked={consentVault}
              onChange={(e) => setConsentVault(e.target.checked)}
            />
            <div className="fg-consent-text">
              <b>Local Encrypted Vault &amp; Device Storage (Required)</b>
              <p>
                I consent to FinGrow initializing an encrypted local database on this device using AES-GCM and PBKDF2 key derivation for offline availability. Local document files are automatically cleared after 7 days once backed up to the server and can be fetched on demand.
              </p>
            </div>
          </label>

          <label htmlFor="fg-consent-ai" className={`fg-consent-item ${consentAI ? 'selected' : ''}`}>
            <input
              id="fg-consent-ai"
              type="checkbox"
              aria-label="Optional third-party AI processing of documents and insights"
              checked={consentAI}
              onChange={(e) => setConsentAI(e.target.checked)}
            />
            <div className="fg-consent-text">
              <b>Self-Hosted AI Processing (Qwen 3VL)</b>
              <p>
                Enabled by default. FinGrow may send document text or images and anonymized
                financial totals to our self-hosted AI model (Qwen 3VL) to extract transactions
                and generate insights. Local-only processing is used when offline. You can turn this
                off at any time in Settings.
              </p>
            </div>
          </label>

          <label htmlFor="fg-consent-terms" className={`fg-consent-item fg-consent-terms-item ${agreedTerms ? 'selected' : ''}`}>
            <input
              id="fg-consent-terms"
              type="checkbox"
              aria-label="Agreement to Terms of Service and Privacy Policy"
              checked={agreedTerms}
              onChange={(e) => setAgreedTerms(e.target.checked)}
            />
            <div className="fg-consent-text">
              <b>Agreement to Terms of Service &amp; Privacy Policy (Required)</b>
              <p>
                I confirm that I am at least 18 years old, and I agree to the FinGrow Terms of Service, Privacy Policy, and Data Retention Charter. I understand I can revoke consents or delete my data anytime in Settings.
              </p>
            </div>
          </label>
        </div>
      </div>

      <div className="fg-consent-actions">
        {submitError && (
          <div className="fg-error-banner" role="alert">
            {submitError}
          </div>
        )}
        <button
          type="button"
          className="fg-primary-btn"
          disabled={!canProceed || isSubmitting}
          onClick={async (e) => {
            e.preventDefault()
            e.stopPropagation()
            setIsSubmitting(true)
            setSubmitError('')
            try {
              const consents = {
                transactionalSms: consentSms,
                encryptedCloudSync: consentCloud,
                localVault: consentVault,
                thirdPartyAI: consentAI,
              }
              const result = await onAccept(consents)
              if (result && result.ok === false) {
                setSubmitError(result.error || 'Consent could not be saved. Please try again.')
                return
              }

              try {
                const cleanEmail = (user.email || '').trim().toLowerCase()
                const record = JSON.stringify({
                  ...(cleanEmail ? { email: cleanEmail } : {}),
                  version: '2026.11-v1',
                  consents,
                  consentedAt: new Date().toISOString(),
                })
                localStorage.setItem('fingrow_consents_accepted', record)
                if (cleanEmail) {
                  localStorage.setItem(`fingrow_consents_accepted:${cleanEmail}`, record)
                }
              } catch {}
            } catch (err) {
              console.error('[FinGrow Consent Accept Error]', err)
              setSubmitError(err instanceof Error ? err.message : 'Consent could not be saved. Please try again.')
            } finally {
              setIsSubmitting(false)
            }
          }}
        >
          {isSubmitting ? <span>Recording Consent…</span> : <span>I Accept &amp; Enter Workspace →</span>}
        </button>

        <button
          type="button"
          className="fg-consent-decline-btn"
          onClick={() => {
            if (!declinePrompt) {
              setDeclinePrompt(true)
            } else {
              onDecline()
            }
          }}
        >
          {declinePrompt
            ? 'Confirm Decline & Exit (Access will not be granted)'
            : 'Decline & Exit'}
        </button>
      </div>
    </>
  )
}

function LegalConsentModal({
  user,
  onAccept,
  onDecline,
}: {
  user: { name: string; email: string }
  onAccept: (consents: {
    transactionalSms: boolean
    encryptedCloudSync: boolean
    localVault: boolean
  }) => Promise<{ ok?: boolean; error?: string } | void> | { ok?: boolean; error?: string } | void
  onDecline: () => void
}) {
  return (
    <div
      className="fg-window-shell fg-theme-root light is-desktop"
      data-health="neutral"
      style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column' }}
    >
      <AmbientCanvas desktop />
      <WindowBar theme="light" health="neutral" />
      <div className="fg-desktop-window">
        <div className="fg-auth-viewport">
          <section className="fg-auth-web-intro" aria-label="About FinGrow">
            <Logo />
            <p className="eyebrow">FINGROW DESKTOP</p>
            <h1>
              Your personal <b>finance workspace.</b>
            </h1>
            <p>
              Keep accounts, cards, plans, shared expenses and private documents together in one
              account-protected workspace.
            </p>
          </section>
          <section className="fg-auth-panel fg-auth-panel-consent">
            <LegalConsentCard user={user} onAccept={onAccept} onDecline={onDecline} />
          </section>
        </div>
      </div>
    </div>
  )
}

function AuthScreen({ onAuthenticated }: { onAuthenticated?: (user?: FinGrowUser) => void }) {
  const router = useRouter()
  const [isOnline, setIsOnline] = useState(true)
  const effectiveOnline = isOnline

  const [rememberedUser, setRememberedUser] = useState<{ name: string; email: string } | null>(null)
  const [pendingConsentUser, setPendingConsentUser] = useState<{ name: string; email: string } | null>(null)

  const [authMode, setAuthMode] = useState<'unlock' | 'signin' | 'register' | 'recovery'>('signin')
  const [rememberMe, setRememberMe] = useState(true)
  const [loginTwoFactor, setLoginTwoFactor] = useState<{
    email: string
    password: string
    challengeId?: string
    emailOtpEnabled?: boolean
    code: string
  } | null>(null)
  const [method, setMethod] = useState<'key' | 'email' | 'totp'>('key')
  const [recoveryFlow, setRecoveryFlow] = useState<{
    email: string
    challengeId: string
    code: string
    recoveryKey: string
    newPassword: string
    twoFactorCode: string
    twoFactorRequired: boolean
    step: 'email' | 'verify'
  }>({
    email: '',
    challengeId: '',
    code: '',
    recoveryKey: '',
    newPassword: '',
    twoFactorCode: '',
    twoFactorRequired: false,
    step: 'email',
  })
  const [otpChallenge, setOtpChallenge] = useState<{
    active: boolean
    challengeId: string
    email: string
    fullName?: string
    password?: string
    mode: 'signin' | 'register'
  } | null>(null)

  const [showPassword, setShowPassword] = useState(false)
  const [error, setError] = useState('')
  const [pending, startTransition] = useTransition()
  const [pendingTwoFactorSetup, setPendingTwoFactorSetup] = useState<{
    email: string
    name: string
    secret: string
    otpauthUri: string
    backupCodes: string[]
    totpCode: string
    emailOtpEnabled: boolean
    error: string
    busy: boolean
  } | null>(null)

  const [showOfflineNotice, setShowOfflineNotice] = useState(false)

  useEffect(() => {
    const online = typeof navigator !== 'undefined' ? navigator.onLine : true
    setIsOnline(online)

    const handleOnline = () => {
      setIsOnline(true)
    }
    const handleOffline = () => {
      setIsOnline(false)
    }
    window.addEventListener('online', handleOnline)
    window.addEventListener('offline', handleOffline)

    try {
      const savedUser = localStorage.getItem('fingrow_remembered_user')

      if (savedUser) {
        const parsed = JSON.parse(savedUser)
        if (parsed && (parsed.name || parsed.email)) {
          setRememberedUser(parsed)
          if (!hasValidConsentForEmail(parsed.email)) {
            setPendingConsentUser({
              name: parsed.name || parsed.email.split('@')[0],
              email: parsed.email,
            })
          } else {
            setAuthMode('unlock')
          }
        } else {
          setRememberedUser(null)
          setPendingConsentUser(null)
          setAuthMode('signin')
        }
      } else {
        setRememberedUser(null)
        setPendingConsentUser(null)
        setAuthMode('signin')
      }
    } catch {
      setRememberedUser(null)
      setPendingConsentUser(null)
      setAuthMode('signin')
    }

    return () => {
      window.removeEventListener('online', handleOnline)
      window.removeEventListener('offline', handleOffline)
    }
  }, [])

  useEffect(() => {
    if (!showOfflineNotice) return
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key !== 'Escape') return
      setShowOfflineNotice(false)
    }
    document.addEventListener('keydown', handleKeyDown)
    return () => document.removeEventListener('keydown', handleKeyDown)
  }, [showOfflineNotice])

  const submit = (formData: FormData) =>
    startTransition(async () => {
      setError('')

      if (authMode === 'unlock') {
        if (!formData.get('email') && rememberedUser) {
          formData.set('email', rememberedUser.email)
        }
        formData.set('localUnlock', 'true')
        const result = await loginAction(formData)
        if (!result.ok) {
          if (result.twoFactorRequired) {
            setLoginTwoFactor({
              email: (formData.get('email') as string) || rememberedUser?.email || '',
              password: (formData.get('password') as string) || '',
              challengeId: result.twoFactorChallengeId,
              emailOtpEnabled: result.emailOtpEnabled,
              code: '',
            })
            return
          }
          return setError(result.error || 'Incorrect master password.')
        }

        const email = (formData.get('email') as string) || rememberedUser?.email || ''
        if (!hasValidConsentForEmail(email)) {
          setPendingConsentUser({
            name: rememberedUser?.name || (email || 'User').split('@')[0],
            email: email || 'User',
          })
          return
        }

        const userToAuth: FinGrowUser = {
          id: (rememberedUser as any)?.id || 'usr_local_vault',
          email: (formData.get('email') as string) || rememberedUser?.email || '',
          fullName: rememberedUser?.name || 'User',
        }
        onAuthenticated?.(userToAuth)
        return router.refresh()
      }

      if (authMode === 'signin') {
        const enteredEmail = (formData.get('email') as string)?.trim()?.toLowerCase() || ''
        const enteredPassword = (formData.get('password') as string) || ''
        if (!enteredEmail) return setError('Enter your email address.')
        if (!enteredPassword) return setError('Enter your password.')

        const result = await loginAction(formData)
        if (!result.ok) {
          if (result.twoFactorRequired) {
            setLoginTwoFactor({
              email: enteredEmail,
              password: enteredPassword,
              challengeId: result.twoFactorChallengeId,
              emailOtpEnabled: result.emailOtpEnabled,
              code: '',
            })
            return
          }
          return setError(result.error || 'Unable to sign in.')
        }
        const updated = {
          name: enteredEmail.split('@')[0],
          email: enteredEmail,
          savedAt: Date.now(),
        }
        if (rememberMe) {
          setRememberedUser(updated)
          try {
            localStorage.setItem('fingrow_remembered_user', JSON.stringify(updated))
          } catch {}
        } else {
          setRememberedUser(null)
          try {
            localStorage.removeItem('fingrow_remembered_user')
          } catch {}
        }

        if (!hasValidConsentForEmail(enteredEmail)) {
          setPendingConsentUser({
            name: enteredEmail.split('@')[0],
            email: enteredEmail,
          })
          return
        }

        const userToAuth: FinGrowUser = {
          id: (updated as any)?.id || 'usr_local_vault',
          email: enteredEmail,
          fullName: updated.name,
        }
        onAuthenticated?.(userToAuth)
        return router.refresh()
      }

      const enteredFullName = (formData.get('fullName') as string)?.trim() || ''
      const enteredEmail = (formData.get('email') as string)?.trim()?.toLowerCase() || ''
      const enteredPassword = (formData.get('password') as string) || ''

      if (effectiveOnline) {
        const otpRes = await requestSignUpOTPAction(formData)
        if (otpRes.ok) {
          if (!otpRes.challengeId) return setError('Unable to start email verification.')
          setOtpChallenge({
            active: true,
            challengeId: otpRes.challengeId,
            email: enteredEmail,
            fullName: enteredFullName,
            password: enteredPassword,
            mode: 'register',
          })
          return
        }
        return setError(otpRes.error || 'Unable to send a verification email.')
      }

      return setError('Connect to the internet to verify your email and create an account.')
    })

  return (
    <div className="fg-desktop-window">
      <div className="fg-auth-viewport">
        {(
          <section className="fg-auth-web-intro" aria-label="About FinGrow">
            <Logo />
            <p className="eyebrow">FINGROW DESKTOP</p>
            <h1>
              Your personal <b>finance workspace.</b>
            </h1>
            <p>
              Keep accounts, cards, plans, shared expenses and private documents together in one
              account-protected workspace.
            </p>
          </section>
        )}

        <section
          className={`fg-auth-panel ${
            otpChallenge?.active
              ? 'fg-auth-panel-otp'
              : pendingConsentUser
                ? 'fg-auth-panel-consent'
                : ''
          }`}
        >
          {otpChallenge?.active ? (
            <MinimalOTPVerification
              challenge={otpChallenge}
              onSuccess={async () => {
                const saved = {
                  name: otpChallenge.fullName || otpChallenge.email.split('@')[0],
                  email: otpChallenge.email,
                  savedAt: Date.now(),
                }
                setRememberedUser(saved)
                try {
                  localStorage.setItem('fingrow_remembered_user', JSON.stringify(saved))
                } catch {}
                setOtpChallenge(null)

                if (otpChallenge.mode === 'register' && effectiveOnline) {
                  const setup = await setupTwoFactorOnBackend().catch(() => null)
                  if (setup?.ok && setup.secret && setup.backupCodes?.length) {
                    setPendingTwoFactorSetup({
                      email: saved.email,
                      name: saved.name,
                      secret: setup.secret,
                      otpauthUri: setup.otpauthUri || '',
                      backupCodes: setup.backupCodes,
                      totpCode: '',
                      emailOtpEnabled: true,
                      error: '',
                      busy: false,
                    })
                    return
                  }
                }

                if (hasValidConsentForEmail(otpChallenge.email)) {
                  onAuthenticated?.({
                    id: 'usr_local_vault',
                    email: saved.email,
                    fullName: saved.name,
                  })
                  router.refresh()
                } else {
                  setPendingConsentUser(saved)
                }
              }}
              onBack={() => {
                setOtpChallenge(null)
                setError('')
              }}
              onResend={(newChallengeId) => {
                setOtpChallenge((prev) => (prev ? { ...prev, challengeId: newChallengeId } : null))
              }}
            />
          ) : pendingTwoFactorSetup ? (
            <div className="fg-card-form" style={{ gap: '12px' }}>
              <div className="fg-card-header" style={{ marginBottom: '4px' }}>
                <p className="fg-card-eyebrow">OPTIONAL SECURITY</p>
                <h2 className="fg-card-title">Protect with 2-Step Verification</h2>
                <p className="fg-card-desc">
                  Enable Google Authenticator + Email OTP for major changes (like master password
                  reset). Save your 10 compulsory backup codes before continuing.
                </p>
              </div>
              <div style={{ background: '#1c1c1f', padding: '10px 12px', borderRadius: '10px', fontSize: '12px' }}>
                <b>Authenticator Secret (Base32):</b>
                <code style={{ display: 'block', marginTop: '4px', wordBreak: 'break-all', fontSize: '11px' }}>
                  {pendingTwoFactorSetup.secret}
                </code>
              </div>
              <div style={{ background: '#1c1c1f', padding: '10px 12px', borderRadius: '10px', fontSize: '12px' }}>
                <b>10 Compulsory Backup Codes (save these safely):</b>
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '4px 12px', marginTop: '6px', fontFamily: 'monospace' }}>
                  {pendingTwoFactorSetup.backupCodes.map((c) => (
                    <span key={c}>{c}</span>
                  ))}
                </div>
              </div>
              <label className="fg-input-group">
                <span className="fg-input-label">AUTHENTICATOR 6-DIGIT CODE (OPTIONAL IF USING EMAIL OTP)</span>
                <div className="fg-input-box">
                  <input
                    value={pendingTwoFactorSetup.totpCode}
                    onChange={(e) =>
                      setPendingTwoFactorSetup({ ...pendingTwoFactorSetup, totpCode: e.target.value })
                    }
                    placeholder="123456"
                    inputMode="numeric"
                    maxLength={6}
                  />
                </div>
              </label>
              <label style={{ display: 'flex', alignItems: 'center', gap: '8px', fontSize: '12px' }}>
                <input
                  type="checkbox"
                  checked={pendingTwoFactorSetup.emailOtpEnabled}
                  onChange={(e) =>
                    setPendingTwoFactorSetup({
                      ...pendingTwoFactorSetup,
                      emailOtpEnabled: e.target.checked,
                    })
                  }
                />
                <span>Also allow Email OTP for 2FA verification</span>
              </label>
              {pendingTwoFactorSetup.error && (
                <p className="fg-error" style={{ margin: 0 }}>
                  {pendingTwoFactorSetup.error}
                </p>
              )}
              <div style={{ display: 'flex', gap: '8px', marginTop: '4px' }}>
                <button
                  type="button"
                  className="fg-primary"
                  style={{ flex: 1 }}
                  disabled={pendingTwoFactorSetup.busy}
                  onClick={async () => {
                    setPendingTwoFactorSetup((prev) => (prev ? { ...prev, busy: true, error: '' } : null))
                    const res = await enableTwoFactorOnBackend({
                      secret: pendingTwoFactorSetup.secret,
                      totpCode: pendingTwoFactorSetup.totpCode.trim() || undefined,
                      emailOtpEnabled: pendingTwoFactorSetup.emailOtpEnabled,
                      backupCodes: pendingTwoFactorSetup.backupCodes,
                    })
                    if (!res.ok) {
                      setPendingTwoFactorSetup((prev) =>
                        prev ? { ...prev, busy: false, error: res.error || 'Could not enable 2FA.' } : null,
                      )
                      return
                    }
                    const { email, name } = pendingTwoFactorSetup
                    setPendingTwoFactorSetup(null)
                    if (hasValidConsentForEmail(email)) {
                      onAuthenticated?.({ id: 'usr_local_vault', email, fullName: name })
                      router.refresh()
                    } else {
                      setPendingConsentUser({ email, name })
                    }
                  }}
                >
                  {pendingTwoFactorSetup.busy ? 'Enabling…' : 'Enable 2FA & Continue'}
                </button>
                <button
                  type="button"
                  className="fg-ghost-btn"
                  disabled={pendingTwoFactorSetup.busy}
                  onClick={() => {
                    const { email, name } = pendingTwoFactorSetup
                    setPendingTwoFactorSetup(null)
                    if (hasValidConsentForEmail(email)) {
                      onAuthenticated?.({ id: 'usr_local_vault', email, fullName: name })
                      router.refresh()
                    } else {
                      setPendingConsentUser({ email, name })
                    }
                  }}
                >
                  Skip for now
                </button>
              </div>
            </div>
          ) : pendingConsentUser ? (
            <LegalConsentCard
              user={pendingConsentUser}
              onAccept={async (consents) => {
                const effectiveEmail = pendingConsentUser.email || rememberedUser?.email || 'user@local.vault'
                const effectiveName =
                  pendingConsentUser.name && pendingConsentUser.name !== 'User'
                    ? pendingConsentUser.name
                    : rememberedUser?.name || effectiveEmail.split('@')[0]
                const consentResult = await recordConsentAction(consents, effectiveEmail)
                if (consentResult && consentResult.ok === false) return consentResult
                const userToAuth: FinGrowUser = {
                  id: (pendingConsentUser as any)?.id || (rememberedUser as any)?.id || 'usr_local_vault',
                  email: effectiveEmail,
                  fullName: effectiveName,
                }
                const saved = {
                  name: effectiveName,
                  email: effectiveEmail,
                  savedAt: Date.now(),
                }
                try {
                  localStorage.setItem('fingrow_remembered_user', JSON.stringify(saved))
                } catch {}
                setRememberedUser(saved)
                onAuthenticated?.(userToAuth)
                setPendingConsentUser(null)
                if (typeof window !== 'undefined') {
                  window.dispatchEvent(new CustomEvent('fingrow:sync'))
                }
                return consentResult
              }}
              onDecline={async () => {
                try {
                  localStorage.removeItem('fingrow_remembered_user')
                  localStorage.removeItem('fingrow_consents_accepted')
                  if (pendingConsentUser.email) {
                    localStorage.removeItem(`fingrow_consents_accepted:${pendingConsentUser.email.toLowerCase()}`)
                  }
                  await signOutAction()
                } catch {}
                setRememberedUser(null)
                setPendingConsentUser(null)
                setAuthMode('signin')
                setError(
                  'Terms of Service and required privacy consents were declined. FinGrow cannot grant access without essential storage and privacy consents.'
                )
              }}
            />
          ) : authMode === 'recovery' ? (
            <div className="fg-card-form fg-recovery-form">
              <div className="fg-card-header" style={{ marginBottom: 0 }}>
                <p className="fg-card-eyebrow">ACCOUNT RECOVERY</p>
                <h2 className="fg-card-title">Reset your password</h2>
                <p className="fg-recovery-desc">
                  Choose how to verify this workspace, then set a new master password.
                </p>
              </div>
              <label className="fg-input-group">
                <span className="fg-input-label">RECOVERY METHOD</span>
                <select
                  aria-label="Recovery method"
                  value={method}
                  onChange={(e) => {
                    setMethod(e.target.value as typeof method)
                    setRecoveryFlow({ ...recoveryFlow, challengeId: '', code: '' })
                    setError('')
                  }}
                >
                  <option value="key">Recovery key (offline)</option>
                  <option value="email">Email OTP</option>
                  <option value="totp">Google Authenticator</option>
                </select>
              </label>
              <label className="fg-input-group">
                <span className="fg-input-label">ACCOUNT EMAIL</span>
                <div className="fg-input-box">
                  <Icon name="mail" size={16} />
                  <input
                    aria-label="Account email"
                    type="email"
                    autoComplete="email"
                    placeholder="name@example.com"
                    value={recoveryFlow.email}
                    onChange={(e) => setRecoveryFlow({ ...recoveryFlow, email: e.target.value, challengeId: '' })}
                    required
                  />
                </div>
              </label>
              {method === 'email' && !recoveryFlow.challengeId ? (
                <button
                  type="button"
                  className="fg-primary-btn"
                  disabled={pending || !recoveryFlow.email.trim()}
                  onClick={() =>
                    startTransition(async () => {
                      setError('')
                      const res = await requestRecoveryOtpOnBackend(recoveryFlow.email.trim())
                      if (!res.challengeId) return setError(res.error || 'Unable to send code.')
                      setRecoveryFlow({ ...recoveryFlow, challengeId: res.challengeId })
                    })
                  }
                >
                  {pending ? 'Sending code…' : 'Send email code'}
                </button>
              ) : (
                <>
                  <label className="fg-input-group">
                    <span className="fg-input-label">
                      {method === 'key' ? 'RECOVERY KEY' : 'VERIFICATION CODE'}
                    </span>
                    <div className="fg-input-box">
                      <span className="fg-input-icon-lock">
                        <Icon name="lock" size={17} />
                      </span>
                      <input
                        aria-label="Recovery code"
                        type={method === 'key' && !showPassword ? 'password' : 'text'}
                        autoComplete="off"
                        spellCheck={false}
                        placeholder={method === 'key' ? 'Your recovery key' : '6-digit code'}
                        value={recoveryFlow.code}
                        onChange={(e) => setRecoveryFlow({ ...recoveryFlow, code: e.target.value })}
                        required
                      />
                    </div>
                  </label>
                  <label className="fg-input-group">
                    <span className="fg-input-label">NEW MASTER PASSWORD</span>
                    <div className="fg-input-box master-pass">
                      <span className="fg-input-icon-lock">
                        <Icon name="lock" size={17} />
                      </span>
                      <input
                        type={showPassword ? 'text' : 'password'}
                        autoComplete="new-password"
                        minLength={8}
                        placeholder="Enter a new master password"
                        value={recoveryFlow.newPassword}
                        onChange={(e) => setRecoveryFlow({ ...recoveryFlow, newPassword: e.target.value })}
                        required
                      />
                      <button
                        type="button"
                        className="fg-pass-toggle"
                        onClick={() => setShowPassword(!showPassword)}
                        aria-label={showPassword ? 'Hide password' : 'Show password'}
                      >
                        <Icon name={showPassword ? 'eye-off' : 'eye'} size={17} />
                      </button>
                    </div>
                  </label>
                  <button
                    className="fg-primary-btn"
                    disabled={pending}
                    onClick={() =>
                      startTransition(async () => {
                        setError('')
                        const result = await recoverAccountWithOtpAction({ ...recoveryFlow, method })
                        if (!result.ok) return setError(result.error || 'Recovery failed.')
                        setRecoveryFlow((prev) => ({ ...prev, newPassword: '', recoveryKey: '', code: '', challengeId: '' }))
                        setAuthMode(rememberedUser ? 'unlock' : 'signin')
                        setError('')
                      })
                    }
                  >
                    {pending ? 'Resetting…' : 'Reset password'}
                  </button>
                </>
              )}
              {error && (
                <div className="fg-error-banner" role="alert">
                  {error}
                </div>
              )}
              <button
                type="button"
                className="fg-subtle-switch"
                onClick={() => {
                  setAuthMode(rememberedUser ? 'unlock' : 'signin')
                  setError('')
                }}
              >
                ← Back to sign in
              </button>
            </div>
          ) : loginTwoFactor ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
              <div className="fg-card-header" style={{ marginBottom: 0 }}>
                <p className="fg-card-eyebrow">2-STEP VERIFICATION</p>
                <h2 className="fg-card-title">Enter verification code</h2>
                <p className="fg-card-desc">
                  Enter the 6-digit code from your authenticator app, backup code, or email OTP for {loginTwoFactor.email}.
                </p>
              </div>
              <input
                value={loginTwoFactor.code}
                onChange={(e) => setLoginTwoFactor({ ...loginTwoFactor, code: e.target.value })}
                placeholder="6-digit 2FA or backup code"
              />
              {error && <div className="fg-error-banner" role="alert">{error}</div>}
              <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
                <button
                  type="button"
                  className="fg-primary-btn"
                  disabled={pending}
                  onClick={() =>
                    startTransition(async () => {
                      setError('')
                      const fd = new FormData()
                      fd.set('email', loginTwoFactor.email)
                      fd.set('password', loginTwoFactor.password)
                      fd.set('twoFactorCode', loginTwoFactor.code.trim())
                      if (loginTwoFactor.challengeId) fd.set('twoFactorChallengeId', loginTwoFactor.challengeId)
                      const res = await loginAction(fd)
                      if (!res.ok) {
                        setError(res.error || '2FA verification failed.')
                        return
                      }
                      const email = loginTwoFactor.email
                      setLoginTwoFactor(null)
                      if (!hasValidConsentForEmail(email)) {
                        setPendingConsentUser({ name: email.split('@')[0], email })
                        return
                      }
                      onAuthenticated?.({ id: 'usr_local_vault', email, fullName: email.split('@')[0] })
                      router.refresh()
                    })
                  }
                >
                  {pending ? 'Verifying…' : 'Verify & Sign in'}
                </button>
                {loginTwoFactor.emailOtpEnabled && (
                  <button
                    type="button"
                    className="fg-subtle-switch"
                    disabled={pending}
                    onClick={() =>
                      startTransition(async () => {
                        setError('')
                        const fd = new FormData()
                        fd.set('email', loginTwoFactor.email)
                        fd.set('password', loginTwoFactor.password)
                        fd.set('requestEmailOtp', 'true')
                        const res = await loginAction(fd)
                        if (res.twoFactorChallengeId) {
                          setLoginTwoFactor((prev) => (prev ? { ...prev, challengeId: res.twoFactorChallengeId } : null))
                        }
                        if (res.error) setError(res.error)
                      })
                    }
                  >
                    Send Email OTP instead
                  </button>
                )}
              </div>
              <button
                type="button"
                className="fg-subtle-switch"
                onClick={() => {
                  setLoginTwoFactor(null)
                  setError('')
                }}
              >
                Cancel
              </button>
            </div>
          ) : (
            <>

              <div className="fg-card-top-row">
                <div className="fg-card-brand-mark">
                  <span className="fg-mark medium">
                    <i />
                    <i />
                    <i />
                  </span>
                </div>
              </div>

              <div className="fg-card-header">
                <p className="fg-card-eyebrow">
                  {authMode === 'register' ? 'GET STARTED' : 'Welcome back'}
                </p>
                <h2 className="fg-card-title">
                  {authMode === 'register'
                    ? 'Create your account'
                    : authMode === 'unlock'
                      ? 'Unlock FinGrow'
                      : 'Sign in to FinGrow'}
                </h2>
                <p
                  className={`fg-card-desc ${authMode === 'unlock' ? 'fg-card-desc-username' : ''}`}
                >
                  {authMode === 'register'
                    ? 'Enter your details to create your secure workspace.'
                    : authMode === 'unlock'
                      ? rememberedUser?.name || 'Your workspace'
                      : 'Access your private money workspace with your email and password.'}
                </p>
              </div>

              <form
                key={authMode}
                className="fg-card-form"
                onSubmit={(event) => {
                  event.preventDefault()
                  submit(new FormData(event.currentTarget))
                }}
              >
                {authMode === 'register' && (
                <label className="fg-input-group">
                  <span className="fg-input-label">FULL NAME</span>
                  <div className="fg-input-box">
                    <Icon name="user" size={16} />
                    <input
                      name="fullName"
                      autoComplete="name"
                      placeholder="Enter your full name"
                      required
                    />
                  </div>
                </label>
              )}

              {authMode !== 'unlock' && (
                <label className="fg-input-group">
                  <span className="fg-input-label">EMAIL</span>
                  <div className="fg-input-box">
                    <Icon name="mail" size={16} />
                    <input
                      name="email"
                      type="email"
                      autoComplete="email"
                      placeholder="name@example.com"
                      defaultValue={
                        authMode === 'signin' && rememberedUser ? rememberedUser.email : ''
                      }
                      required
                    />
                  </div>
                </label>
              )}

              {authMode === 'unlock' && (
                <>
                  <input type="hidden" name="email" value={rememberedUser?.email || ''} />
                  <input type="hidden" name="remember" value="true" />
                </>
              )}

              <label className="fg-input-group">
                <span className="fg-input-label">
                  {authMode === 'unlock' ? 'MASTER PASSWORD' : 'PASSWORD'}
                </span>
                <div className="fg-input-box master-pass">
                  <span className="fg-input-icon-lock">
                    <Icon name="lock" size={17} />
                  </span>
                  <input
                    name="password"
                    type={showPassword ? 'text' : 'password'}
                    minLength={8}
                    placeholder={
                      authMode === 'unlock' ? 'Enter your master password' : 'Enter your password'
                    }
                    autoComplete={authMode === 'register' ? 'new-password' : 'current-password'}
                    autoCorrect="off"
                    spellCheck={false}
                    required
                  />
                  <button
                    type="button"
                    className="fg-pass-toggle"
                    onClick={() => setShowPassword(!showPassword)}
                    aria-label={showPassword ? 'Hide password' : 'Show password'}
                  >
                    <Icon name={showPassword ? 'eye-off' : 'eye'} size={17} />
                  </button>
                </div>
              </label>

              {authMode === 'signin' && (
                <div className="fg-form-options">
                  <label className="fg-checkbox-label">
                    <input
                      name="remember"
                      type="checkbox"
                      value="true"
                      checked={rememberMe}
                      onChange={(e) => setRememberMe(e.target.checked)}
                    />
                    <span>Remember this workspace on this device</span>
                  </label>
                </div>
              )}

              {error && (
                <div className="fg-error-banner" role="alert">
                  {error}
                </div>
              )}

              <button className="fg-primary-btn" disabled={pending} type="submit">
                {pending ? (
                  <span>Please wait…</span>
                ) : authMode === 'unlock' ? (
                  <>
                    <Icon name="lock" size={16} />
                    <span>Unlock</span>
                  </>
                ) : authMode === 'signin' ? (
                  <span>Sign in to FinGrow →</span>
                ) : (
                  <span>Create account →</span>
                )}
              </button>
            </form>
          </>
        )}

          {!otpChallenge?.active && authMode !== 'recovery' && !loginTwoFactor && (
            <div className="fg-card-footer-switch">
              {(authMode === 'signin' || authMode === 'unlock') && (
                <button
                  type="button"
                  className="fg-subtle-switch"
                  onClick={() => {
                    setRecoveryFlow({
                      email: rememberedUser?.email || '',
                      challengeId: '',
                      code: '',
                      recoveryKey: '',
                      newPassword: '',
                      twoFactorCode: '',
                      twoFactorRequired: false,
                      step: 'email',
                    })
                    setAuthMode('recovery')
                    setError('')
                  }}
                >
                  Forgot password?
                </button>
              )}
              {authMode === 'unlock' ? (
                <>
                  <button
                    type="button"
                    className="fg-footer-link"
                    onClick={() => {
                      if (!effectiveOnline) {
                        setShowOfflineNotice(true)
                      } else {
                        setAuthMode('register')
                        setError('')
                      }
                    }}
                  >
                    New to FinGrow? <b>Create account</b>
                  </button>
                  {effectiveOnline && (
                    <button
                      type="button"
                      className="fg-subtle-switch"
                      onClick={() => {
                        setAuthMode('signin')
                        setError('')
                      }}
                    >
                      Sign in with another account
                    </button>
                  )}
                </>
              ) : authMode === 'signin' ? (
                <>
                  <button
                    type="button"
                    className="fg-footer-link"
                    onClick={() => {
                      if (!effectiveOnline) {
                        setShowOfflineNotice(true)
                      } else {
                        setAuthMode('register')
                        setError('')
                      }
                    }}
                  >
                    New to FinGrow? <b>Create account</b>
                  </button>
                  {rememberedUser && (
                    <button
                      type="button"
                      className="fg-subtle-switch"
                      onClick={() => {
                        setAuthMode('unlock')
                        setError('')
                      }}
                    >
                      Quick unlock workspace as {rememberedUser.name}
                    </button>
                  )}
                </>
              ) : (
                <button
                  type="button"
                  className="fg-footer-link"
                  onClick={() => {
                    setAuthMode(rememberedUser ? 'unlock' : 'signin')
                    setError('')
                  }}
                >
                  Already have an account? <b>{rememberedUser ? 'Unlock workspace' : 'Sign in'}</b>
                </button>
              )}
              <div className="fg-credit fg-credit-auth">
                <span className="fg-credit-label">Made by</span>
                <a
                  className="fg-credit-logo-link"
                  href="https://github.com/Thrytes"
                  target="_blank"
                  rel="noopener noreferrer"
                  aria-label="THRYTES on GitHub (opens in a new tab)"
                  onClick={(event) => {
                    event.preventDefault()
                    void openExternalLink('https://github.com/Thrytes')
                  }}
                >
                  <img className="fg-credit-logo" src="/brand/thrytes.svg" alt="THRYTES" />
                </a>
              </div>
              {!isDesktopRuntime() && (
                <div className="fg-dev-banner">
                  <p>
                    Local development?{' '}
                    <a href="/desktop/">Open Local Encrypted Vault →</a>
                  </p>
                </div>
              )}
            </div>
          )}
        </section>
      </div>

      {showOfflineNotice && (
        <div
          className="fg-modal-layer"
          role="presentation"
          onMouseDown={(event) => {
            if (event.target === event.currentTarget) setShowOfflineNotice(false)
          }}
        >
          <div
            className="fg-modal fg-notice-modal"
            role="dialog"
            aria-modal="true"
            aria-labelledby="offline-notice-title"
          >
            <header>
              <div>
                <p className="eyebrow">INTERNET REQUIRED</p>
                <h2 id="offline-notice-title">Online Registration Only</h2>
              </div>
              <button
                type="button"
                onClick={() => setShowOfflineNotice(false)}
                aria-label="Close dialog"
              >
                <Icon name="x" />
              </button>
            </header>
            <div className="fg-notice-body">
              <div className="fg-notice-icon-box">
                <Icon name="wifi-off" size={32} />
              </div>
              <p>
                Creating a new FinGrow account requires an active internet connection to deliver
                your one-time verification code (OTP) and register your secure credentials.
              </p>
              <p className="fg-notice-sub">
                Please connect this device to Wi-Fi or the internet, or unlock your existing offline
                workspace with your master password.
              </p>
            </div>
            <footer className="fg-modal-actions">
              <button
                type="button"
                className="fg-primary"
                onClick={() => setShowOfflineNotice(false)}
              >
                Got it
              </button>
            </footer>
          </div>
        </div>
      )}
    </div>
  )
}

function Modal({
  title,
  eyebrow,
  onClose,
  children,
}: {
  title: string
  eyebrow: string
  onClose: () => void
  children: ReactNode
}) {
  const titleId = useId()
  const panelRef = useRef<HTMLDivElement>(null)
  const closeDialog = useEffectEvent(onClose)

  useEffect(() => {
    const previousFocus =
      document.activeElement instanceof HTMLElement ? document.activeElement : null
    const previousOverflow = document.body.style.overflow
    document.body.style.overflow = 'hidden'
    const panel = panelRef.current
    const firstFocusable = panel?.querySelector<HTMLElement>(
      'button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [href], [tabindex]:not([tabindex="-1"])',
    )
    firstFocusable?.focus()

    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        event.preventDefault()
        closeDialog()
        return
      }
      if (event.key !== 'Tab' || !panel) return
      const focusable = Array.from(
        panel.querySelectorAll<HTMLElement>(
          'button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [href], [tabindex]:not([tabindex="-1"])',
        ),
      )
      if (!focusable.length) return
      const first = focusable[0]
      const last = focusable[focusable.length - 1]
      if (event.shiftKey && document.activeElement === first) {
        event.preventDefault()
        last.focus()
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault()
        first.focus()
      }
    }

    document.addEventListener('keydown', handleKeyDown)
    return () => {
      document.removeEventListener('keydown', handleKeyDown)
      document.body.style.overflow = previousOverflow
      previousFocus?.focus()
    }
  }, [])

  const content = (
    <div
      className="fg-modal-layer"
      role="presentation"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose()
      }}
    >
      <div
        ref={panelRef}
        className="fg-modal"
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        tabIndex={-1}
      >
        <header>
          <div>
            <p className="eyebrow">{eyebrow}</p>
            <h2 id={titleId}>{title}</h2>
          </div>
          <button type="button" onClick={onClose} aria-label="Close dialog">
            <Icon name="x" />
          </button>
        </header>
        {children}
      </div>
    </div>
  )
  if (typeof document !== 'undefined') {
    const host = document.getElementById('fg-overlay-host') ||
      document.querySelector('.fg-theme-root') || document.body
    return createPortal(content, host)
  }
  return content
}
function ActionForm({
  action,
  onDone,
  children,
  submitLabel,
}: {
  action: (data: FormData) => Promise<{ ok: boolean; error?: string; [key: string]: any }>
  onDone: (result?: any) => void
  children: ReactNode
  submitLabel: string
}) {
  const router = useRouter()
  const [error, setError] = useState('')
  const [pending, startTransition] = useTransition()
  return (
    <form
      onSubmit={(event) => {
        event.preventDefault()
        const data = new FormData(event.currentTarget)
        startTransition(async () => {
          setError('')
          try {
            const result = await action(data)
            if (!result.ok) return setError(result.error || 'Unable to save.')
            onDone(result)
            router.refresh()
          } catch {
            setError('The request could not be completed. Check your connection and try again.')
          }
        })
      }}
      className="fg-form"
    >
      {children}
      {error && (
        <div className="fg-error" role="alert">
          {error}
        </div>
      )}
      <button className="fg-primary" disabled={pending} type="submit">
        {pending ? 'Saving…' : submitLabel}
      </button>
    </form>
  )
}

function FullArtworkModal({
  open,
  onClose,
  assessment,
}: {
  open: boolean
  onClose: () => void
  assessment: PortfolioAssessment
}) {
  if (!open) return null
  const sceneSrc =
    assessment.artworkState === 'good'
      ? '/portfolio-art-strong.webp'
      : assessment.artworkState === 'bad'
        ? '/portfolio-art-under-pressure.webp'
        : '/portfolio-art-steady.webp'

  return (
    <Modal
      eyebrow="PORTFOLIO ARTWORK"
      title={`${assessment.displayStatus} portfolio artwork`}
      onClose={onClose}
    >
      <div className="artwork-dialog-body" style={{ textAlign: 'center' }}>
        <div
          style={{
            borderRadius: '12px',
            overflow: 'hidden',
            border: '1px solid var(--line, rgba(255,255,255,0.15))',
            marginBottom: '14px',
            background: '#0a0a0b',
          }}
        >
          <img
            src={sceneSrc}
            alt={assessment.artworkAlt}
            width={1200}
            height={800}
            className="full-artwork"
            style={{
              width: '100%',
              height: 'auto',
              display: 'block',
              aspectRatio: '1200 / 800',
              objectFit: 'cover',
            }}
          />
        </div>
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            fontSize: '13px',
            color: 'var(--text-sub, #a1a1aa)',
          }}
        >
          <span className="health-pill" style={{ marginLeft: 0 }}>
            {assessment.artworkTitle}
          </span>
          <span style={{ maxWidth: '75%', textAlign: 'right' }}>{assessment.artworkAlt}</span>
        </div>
      </div>
    </Modal>
  )
}

function WhyStatusModal({
  open,
  onClose,
  assessment,
}: {
  open: boolean
  onClose: () => void
  assessment: PortfolioAssessment
}) {
  if (!open) return null

  return (
    <Modal eyebrow="PORTFOLIO HEALTH ASSESSMENT" title="Why this status?" onClose={onClose}>
      <div
        className="why-status-modal-content"
        style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}
      >
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '12px 16px',
            background: 'var(--panel-wash, #1c1c1f)',
            borderRadius: '10px',
            border: '1px solid var(--line, #27272a)',
          }}
        >
          <div>
            <span className="health-pill" style={{ marginLeft: 0 }}>
              {assessment.displayStatus}
            </span>
            <span style={{ marginLeft: '10px', fontSize: '13px', color: 'var(--text-sub, #a1a1aa)' }}>
              90-day assessment
            </span>
          </div>
          <strong style={{ fontSize: '20px', fontFamily: 'var(--serif)' }}>
            {assessment.score !== null ? `${assessment.score} / 100` : 'Building history'}
          </strong>
        </div>

        {assessment.overdueShortfall && (
          <div
            style={{
              padding: '12px 16px',
              background: 'rgba(205, 28, 24, 0.08)',
              border: '1px solid rgba(205, 28, 24, 0.3)',
              borderRadius: '10px',
              color: '#f87171',
            }}
          >
            <div
              style={{
                display: 'flex',
                alignItems: 'center',
                gap: '8px',
                fontWeight: '700',
                marginBottom: '4px',
              }}
            >
              <Icon name="bell" size={16} />
              <span>Overdue Safeguard Triggered</span>
            </div>
            <p style={{ margin: '4px 0', fontSize: '13px' }}>
              ₹
              {Math.round(
                assessment.overdueShortfall.overdueAmountMinor / 100,
              ).toLocaleString('en-IN')}{' '}
              is verified overdue while ₹
              {Math.round(
                assessment.overdueShortfall.accessibleCashMinor / 100,
              ).toLocaleString('en-IN')}{' '}
              is accessible in liquid cash, leaving a shortfall of ₹
              {Math.round(
                assessment.overdueShortfall.shortfallMinor / 100,
              ).toLocaleString('en-IN')}
              .
            </p>
            <small style={{ fontSize: '11px', opacity: 0.9 }}>
              This verified overdue shortfall overrides normal score calculation until cleared.
            </small>
          </div>
        )}

        {assessment.band === 'insufficient-history' && (
          <div
            style={{
              padding: '12px 16px',
              background: 'rgba(0, 102, 204, 0.08)',
              border: '1px solid rgba(0, 102, 204, 0.25)',
              borderRadius: '10px',
              color: '#d4af37',
            }}
          >
            <div
              style={{
                display: 'flex',
                alignItems: 'center',
                gap: '8px',
                fontWeight: '700',
                marginBottom: '4px',
              }}
            >
              <Icon name="calendar" size={16} />
              <span>Building Portfolio History</span>
            </div>
            <p style={{ margin: '4px 0', fontSize: '13px' }}>
              At least 30 days of transaction ledger coverage, accessible balances, and 55
              eligible points are required before computing an ordinary health verdict.
            </p>
            {assessment.missingRequirements && assessment.missingRequirements.length > 0 && (
              <ul style={{ margin: '6px 0 0 16px', padding: 0, fontSize: '12px' }}>
                {assessment.missingRequirements.map((req, idx) => (
                  <li key={idx}>{req}</li>
                ))}
              </ul>
            )}
          </div>
        )}

        <div>
          <h4
            style={{
              margin: '0 0 8px 0',
              fontSize: '13px',
              fontWeight: '700',
              letterSpacing: '0.04em',
              textTransform: 'uppercase',
              color: 'var(--text-sub, #a1a1aa)',
            }}
          >
            Primary Drivers
          </h4>
          <ul style={{ margin: 0, paddingLeft: '18px', fontSize: '13.5px', lineHeight: 1.6 }}>
            {assessment.explanations.map((exp, idx) => (
              <li key={idx} style={{ marginBottom: '4px' }}>
                {exp}
              </li>
            ))}
          </ul>
        </div>

        <div>
          <h4
            style={{
              margin: '0 0 8px 0',
              fontSize: '13px',
              fontWeight: '700',
              letterSpacing: '0.04em',
              textTransform: 'uppercase',
              color: 'var(--text-sub, #a1a1aa)',
            }}
          >
            Component Points Breakdown
          </h4>
          <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '12.5px' }}>
            <thead>
              <tr
                style={{
                  borderBottom: '1px solid var(--line, #27272a)',
                  textAlign: 'left',
                  color: 'var(--text-sub, #a1a1aa)',
                }}
              >
                <th style={{ padding: '6px 4px' }}>Component</th>
                <th style={{ padding: '6px 4px', textAlign: 'right' }}>Points</th>
                <th style={{ padding: '6px 4px', textAlign: 'right' }}>Max</th>
                <th style={{ padding: '6px 4px', textAlign: 'right' }}>Status</th>
              </tr>
            </thead>
            <tbody>
              <tr style={{ borderBottom: '1px solid var(--line, #1c1c1f)' }}>
                <td style={{ padding: '6px 4px' }}>Cash Flow &amp; Savings Rate</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  <b>
                    {assessment.components.cashFlow.available
                      ? assessment.components.cashFlow.earned
                      : '—'}
                  </b>
                </td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>30</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  {assessment.components.cashFlow.available ? 'Evaluated' : 'Insufficient data'}
                </td>
              </tr>
              <tr style={{ borderBottom: '1px solid var(--line, #1c1c1f)' }}>
                <td style={{ padding: '6px 4px' }}>Accessible Reserves</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  <b>
                    {assessment.components.reserves.available
                      ? assessment.components.reserves.earned
                      : '—'}
                  </b>
                </td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>20</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  {assessment.components.reserves.available ? 'Evaluated' : 'Insufficient data'}
                </td>
              </tr>
              <tr style={{ borderBottom: '1px solid var(--line, #1c1c1f)' }}>
                <td style={{ padding: '6px 4px' }}>Net Worth Buffer</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  <b>
                    {assessment.components.netWorth.available
                      ? assessment.components.netWorth.earned
                      : '—'}
                  </b>
                </td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>5</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  {assessment.components.netWorth.available ? 'Evaluated' : 'Insufficient data'}
                </td>
              </tr>
              <tr style={{ borderBottom: '1px solid var(--line, #1c1c1f)' }}>
                <td style={{ padding: '6px 4px' }}>Credit Card Utilization</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  <b>
                    {assessment.components.creditUtilization.available
                      ? assessment.components.creditUtilization.earned
                      : '—'}
                  </b>
                </td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>15</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  {assessment.components.creditUtilization.available ? 'Evaluated' : 'Unknown limit'}
                </td>
              </tr>
              <tr style={{ borderBottom: '1px solid var(--line, #1c1c1f)' }}>
                <td style={{ padding: '6px 4px' }}>30-Day Payment Coverage</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  <b>
                    {assessment.components.paymentCoverage.available
                      ? assessment.components.paymentCoverage.earned
                      : '—'}
                  </b>
                </td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>10</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  {assessment.components.paymentCoverage.available
                    ? 'Evaluated'
                    : 'Insufficient data'}
                </td>
              </tr>
              <tr style={{ borderBottom: '1px solid var(--line, #1c1c1f)' }}>
                <td style={{ padding: '6px 4px' }}>Investment 90-Day Return</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  <b>
                    {assessment.components.investmentReturn.available
                      ? assessment.components.investmentReturn.earned
                      : '—'}
                  </b>
                </td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>12</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  {assessment.components.investmentReturn.available ? 'Evaluated' : 'No holdings'}
                </td>
              </tr>
              <tr style={{ borderBottom: '1px solid var(--line, #1c1c1f)' }}>
                <td style={{ padding: '6px 4px' }}>Investment Drawdown</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  <b>
                    {assessment.components.investmentDrawdown.available
                      ? assessment.components.investmentDrawdown.earned
                      : '—'}
                  </b>
                </td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>8</td>
                <td style={{ padding: '6px 4px', textAlign: 'right' }}>
                  {assessment.components.investmentDrawdown.available ? 'Evaluated' : 'No holdings'}
                </td>
              </tr>
            </tbody>
            <tfoot>
              <tr style={{ fontWeight: '700', borderTop: '2px solid var(--line, #3f3f46)' }}>
                <td style={{ padding: '8px 4px' }}>Total Points</td>
                <td style={{ padding: '8px 4px', textAlign: 'right' }}>
                  {assessment.earnedPoints}
                </td>
                <td style={{ padding: '8px 4px', textAlign: 'right' }}>
                  {assessment.eligibleMaximum}
                </td>
                <td style={{ padding: '8px 4px', textAlign: 'right' }}>
                  {assessment.score !== null ? `${assessment.score}/100` : '—'}
                </td>
              </tr>
            </tfoot>
          </table>
        </div>
      </div>
    </Modal>
  )
}

function ValuationModal({
  open,
  onClose,
  profile,
  accounts,
}: {
  open: boolean
  onClose: () => void
  profile: string | number
  accounts: FinGrowAccount[]
}) {
  const [pending, startTransition] = useTransition()
  const [error, setError] = useState('')
  const router = useRouter()
  const investmentAccounts = accounts.filter((a) => a.type === 'investment')

  if (!open) return null

  const handleSubmit = (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault()
    const form = e.currentTarget
    const data = new FormData(form)
    startTransition(async () => {
      const result = await recordValuationAction(data)
      if (!result.ok) {
        setError(result.error || 'Failed to record valuation.')
      } else {
        onClose()
        router.refresh()
      }
    })
  }

  return (
    <Modal eyebrow="PORTFOLIO VALUATION" title="Record investment value" onClose={onClose}>
      <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
        <input type="hidden" name="profile" value={String(profile)} />
        <label>
          <span>INVESTMENT ACCOUNT</span>
          <select name="account" required>
            {investmentAccounts.map((a) => (
              <option key={a.id} value={String(a.id)}>
                {a.name} ({a.institution})
              </option>
            ))}
          </select>
        </label>
        <label>
          <span>CURRENT VALUATION (₹)</span>
          <input
            type="number"
            name="amount"
            step="0.01"
            min="0"
            placeholder="e.g. 2815420.00"
            required
          />
        </label>
        <label>
          <span>EFFECTIVE DATE</span>
          <input
            type="date"
            name="effectiveDate"
            defaultValue={new Date().toISOString().split('T')[0]}
            required
          />
        </label>
        {error && (
          <div className="fg-error" role="alert">
            {error}
          </div>
        )}
        <button className="fg-primary" type="submit" disabled={pending}>
          {pending ? 'Saving…' : 'Save valuation'}
        </button>
      </form>
    </Modal>
  )
}

function Dashboard({
  user,
  profile: _profile,
  assessment,
  hidden,
  accounts,
  transactions,
  cards,
  onAdd,
  onNavigate,
}: {
  user: FinGrowUser
  profile?: FinGrowProfile
  assessment: PortfolioAssessment
  hidden: boolean
  accounts: FinGrowAccount[]
  transactions: FinGrowTransaction[]
  cards: FinGrowCard[]
  onAdd: () => void
  onNavigate?: (page: string) => void
}) {
  const [timeframe, setTimeframe] = useState<'1M' | '3M' | '6M' | '1Y' | 'ALL'>('6M')
  const [selectedCashMonth, setSelectedCashMonth] = useState(5)
  const [artworkModal, setArtworkModal] = useState(false)
  const [whyStatusModal, setWhyStatusModal] = useState(false)
  const artworkButtonRef = useRef<HTMLButtonElement>(null)

  const now = new Date()
  const monthStart = new Date(now.getFullYear(), now.getMonth(), 1).getTime()
  const previousMonthStart = new Date(now.getFullYear(), now.getMonth() - 1, 1).getTime()
  const currentMonthTransactions = transactions.filter(
    (item) => new Date(item.occurredAt).getTime() >= monthStart,
  )
  const previousMonthTransactions = transactions.filter((item) => {
    const occurredAt = new Date(item.occurredAt).getTime()
    return occurredAt >= previousMonthStart && occurredAt < monthStart
  })
  const assets = accounts.reduce((sum, account) => sum + account.balanceMinor, 0)
  const totalInvested = accounts
    .filter((account) => account.type === 'investment')
    .reduce((sum, account) => sum + account.balanceMinor, 0)
  const income = currentMonthTransactions
    .filter((item) => item.type === 'income')
    .reduce((sum, item) => sum + item.amountMinor, 0)
  const spend = currentMonthTransactions
    .filter((item) => item.type === 'expense')
    .reduce((sum, item) => sum + item.amountMinor, 0)
  const savingsRate = income > 0 ? Math.max(0, ((income - spend) / income) * 100) : 0
  const retained = Math.max(0, income - spend)
  const hasCurrentCashFlow = currentMonthTransactions.some(
    (item) => item.type === 'income' || item.type === 'expense',
  )
  const previousSpend = previousMonthTransactions
    .filter((item) => item.type === 'expense')
    .reduce((sum, item) => sum + item.amountMinor, 0)
  const spendingChange = previousSpend > 0 ? ((spend - previousSpend) / previousSpend) * 100 : null

  const creditCards = cards.filter((card) => card.kind === 'credit')
  const cardLiabilities = creditCards.reduce((sum, card) => sum + card.outstandingMinor, 0)
  const cardLimits = creditCards.reduce((sum, card) => sum + card.limitMinor, 0)
  const utilization = cardLimits > 0 ? cardLiabilities / cardLimits : 0
  const upcomingDuesCount = cards.filter((card) => {
    if (!card.paymentDueAt || card.outstandingMinor <= 0) return false
    const dueAt = new Date(card.paymentDueAt).getTime()
    return dueAt >= now.getTime() - 90 * 86400000 && dueAt <= now.getTime() + 30 * 86400000
  }).length

  const liquidAssets = accounts
    .filter((a) => a.type === 'bank' || a.type === 'cash')
    .reduce((sum, a) => sum + a.balanceMinor, 0)
  const safeToSpendMonthly = Math.max(0, liquidAssets - cardLiabilities)
  const safeToSpendDaily = Math.round(safeToSpendMonthly / 30)

  const hasFinancialData = accounts.length > 0 || transactions.length > 0 || cards.length > 0
  const activeHealth = hidden ? 'neutral' : assessment.artworkState

  const hour = new Date().getHours()
  const greetingTime = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening'
  const rawName = user.fullName || ''
  const cleanName = rawName.includes('@') ? rawName.split('@')[0] : rawName.split(' ')[0]
  const displayName = cleanName ? cleanName.charAt(0).toUpperCase() + cleanName.slice(1) : 'there'

  const dateString = new Intl.DateTimeFormat('en-US', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
  })
    .format(new Date())
    .toUpperCase()

  const getAccountSub = (acc: FinGrowAccount) => {
    const suffix = acc.lastFour ? ` · ${acc.lastFour}` : ''
    if (acc.type === 'cash') return acc.institution || 'Cash on hand'
    const label = acc.type === 'investment' ? 'Investment account' : acc.type === 'credit-card' ? 'Credit card' : 'Bank account'
    return `${acc.institution || label}${suffix}`
  }

  const rangeDays = { '1M': 30, '3M': 90, '6M': 180, '1Y': 365, ALL: Infinity }[timeframe]
  const rangeStart = Number.isFinite(rangeDays)
    ? now.getTime() - rangeDays * 86400000
    : Number.NEGATIVE_INFINITY
  const rangeTransactions = transactions
    .filter((item) => new Date(item.occurredAt).getTime() >= rangeStart)
    .sort((left, right) => +new Date(left.occurredAt) - +new Date(right.occurredAt))
  const periodNetChange = rangeTransactions.reduce(
    (sum, item) =>
      sum +
      (item.type === 'income' ? item.amountMinor : item.type === 'expense' ? -item.amountMinor : 0),
    0,
  )
  const openingBalance = assets - periodNetChange
  const series = [openingBalance]
  const bucketCount = Math.min(8, Math.max(1, rangeTransactions.length))
  for (let bucket = 0; bucket < bucketCount; bucket += 1) {
    const start = Math.floor((bucket * rangeTransactions.length) / bucketCount)
    const end = Math.floor(((bucket + 1) * rangeTransactions.length) / bucketCount)
    const change = rangeTransactions
      .slice(start, end)
      .reduce(
        (sum, item) =>
          sum +
          (item.type === 'income'
            ? item.amountMinor
            : item.type === 'expense'
              ? -item.amountMinor
              : 0),
        0,
      )
    series.push(series[series.length - 1] + change)
  }
  if (series.length === 1) series.push(assets)
  const seriesMin = Math.min(...series)
  const seriesMax = Math.max(...series)
  const seriesRange = Math.max(1, seriesMax - seriesMin)
  const chartPoints = series.map((value, index) => ({
    x: series.length === 1 ? 0 : (index / (series.length - 1)) * 760,
    y: 110 - ((value - seriesMin) / seriesRange) * 80,
  }))
  const chartLine = chartPoints
    .map((point, index) => `${index ? 'L' : 'M'}${point.x.toFixed(1)} ${point.y.toFixed(1)}`)
    .join(' ')
  const chartArea = `${chartLine} L760 130 L0 130 Z`
  const spendingSummary =
    spendingChange === null
      ? 'There is not enough prior-month history for a comparison yet.'
      : spendingChange <= 0
        ? `Recorded spending is ${Math.abs(spendingChange).toFixed(1)}% lower than last month.`
        : `Recorded spending is ${spendingChange.toFixed(1)}% higher than last month.`
  const cashFlowMonths = Array.from({ length: 6 }, (_, index) => {
    const start = new Date(now.getFullYear(), now.getMonth() - (5 - index), 1)
    const end = new Date(start.getFullYear(), start.getMonth() + 1, 1)
    const monthTransactions = transactions.filter((item) => {
      const occurredAt = new Date(item.occurredAt).getTime()
      return occurredAt >= start.getTime() && occurredAt < end.getTime()
    })
    return {
      label: new Intl.DateTimeFormat('en-US', { month: 'short' }).format(start),
      date: new Intl.DateTimeFormat('en-US', { month: 'long', year: 'numeric' }).format(start),
      income: monthTransactions.filter((item) => item.type === 'income').reduce((sum, item) => sum + item.amountMinor, 0),
      expense: monthTransactions.filter((item) => item.type === 'expense').reduce((sum, item) => sum + item.amountMinor, 0),
    }
  })
  const selectedCashFlow = cashFlowMonths[selectedCashMonth]
  const cashFlowMax = Math.max(1, ...cashFlowMonths.flatMap((month) => [month.income, month.expense]))
  const netWorthMinor = assets - cardLiabilities
  const [animatedNetWorth, setAnimatedNetWorth] = useState(0)

  useEffect(() => {
    const prefersReducedMotion =
      typeof window !== 'undefined' &&
      window.matchMedia?.('(prefers-reduced-motion: reduce)').matches
    if (prefersReducedMotion || netWorthMinor === 0) {
      setAnimatedNetWorth(netWorthMinor)
      return
    }
    let frameId = 0
    const durationMs = 500
    const startTime = performance.now()
    const tick = (nowTime: number) => {
      const progress = Math.min(1, (nowTime - startTime) / durationMs)
      const eased = 1 - Math.pow(1 - progress, 3)
      setAnimatedNetWorth(Math.round(netWorthMinor * eased))
      if (progress < 1) {
        frameId = window.requestAnimationFrame(tick)
      }
    }
    frameId = window.requestAnimationFrame(tick)
    return () => window.cancelAnimationFrame(frameId)
  }, [netWorthMinor])

  return (
    <>
      <div className="fg-page-title">
        <div>
          <p className="welcome">
            <span className="short-rule" />
            <span id="intro">
              {greetingTime}, {displayName}
            </span>
          </p>
          <h1 id="page-title">
            Portfolio <em>overview</em>
          </h1>
        </div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
          <button type="button" className={`fg-add-tx-btn ${activeHealth}`} onClick={onAdd}>
            <span className="fg-add-tx-plus">+</span>
            <span>Add transaction</span>
            <kbd className="fg-add-tx-kbd">N</kbd>
          </button>
        </div>
      </div>

      <div className="fg-overview-lead">

      <section
        className="wealth"
        id="wealth"
        aria-label={
          hidden
            ? 'Protected portfolio'
            : `${assessment.displayStatus} portfolio, net worth ${money(assets - cardLiabilities)}`
        }
      >
        <div className="portfolio-scenes" aria-hidden="true">
          <img
            className="portfolio-scene"
            data-scene="neutral"
            width={1200}
            height={800}
            src="/portfolio-art-steady.webp"
            alt=""
          />
          <img
            className="portfolio-scene"
            data-scene="good"
            width={1200}
            height={800}
            src="/portfolio-art-strong.webp"
            alt=""
          />
          <img
            className="portfolio-scene"
            data-scene="bad"
            width={1200}
            height={800}
            src="/portfolio-art-under-pressure.webp"
            alt=""
          />
        </div>
        <div className="wealth-shade" />
        <div className="glass-light" />
        <div className="wealth-content">
          <div className="wealth-label">
            <span className="wealth-symbol">
              <Icon name="layers" size={16} />
            </span>
            <span className="eyebrow">Wealth summary</span>
          </div>
          <div className="worth-group">
            <p>Total net worth</p>
            <div className="worth" id="worth">
              {hidden ? '••••••' : money(animatedNetWorth)}
            </div>
          </div>
          <div className="wealth-bottom">
            <span className="luminous-dot" />
            <span>Available to spend</span>
            <strong id="available">{hidden ? '••••••' : money(safeToSpendMonthly)}</strong>
          </div>
        </div>
      </section>

      <section className="fg-cashflow-panel" aria-label="Cash flow">
        <header>
          <h2>Cash flow</h2>
          <span className="fg-cashflow-range">6 months <span aria-hidden="true">⌄</span></span>
        </header>
        <div className="fg-cashflow-totals">
          <div><span><i />Money in</span><strong>{hidden ? '••••' : money(selectedCashFlow.income)}</strong></div>
          <div><span><i />Money out</span><strong>{hidden ? '••••' : money(selectedCashFlow.expense)}</strong></div>
        </div>
        <div className="fg-cashflow-plot" role="group" aria-label="Select a month to see its cash flow">
          {cashFlowMonths.map((month, index) => (
            <button
              key={month.date}
              type="button"
              className={index === selectedCashMonth ? 'active' : ''}
              aria-pressed={index === selectedCashMonth}
              aria-label={`${month.date}: money in ${money(month.income)}, money out ${money(month.expense)}`}
              onClick={() => setSelectedCashMonth(index)}
            >
              <span className="fg-cashflow-bars">
                <i style={{ height: `${month.income ? Math.max(5, month.income / cashFlowMax * 100) : 0}%` }} />
                <i style={{ height: `${month.expense ? Math.max(5, month.expense / cashFlowMax * 100) : 0}%` }} />
              </span>
              <span>{month.label}</span>
            </button>
          ))}
        </div>
        <footer><span><Icon name="calendar" size={13} />{selectedCashFlow.date}</span><span>INR</span></footer>
      </section>
      </div>

      <FullArtworkModal
        open={artworkModal}
        onClose={() => {
          setArtworkModal(false)
          artworkButtonRef.current?.focus()
        }}
        assessment={assessment}
      />

      <WhyStatusModal
        open={whyStatusModal}
        onClose={() => setWhyStatusModal(false)}
        assessment={assessment}
      />

      <section className="fg-account-strip">
        <header>
          <div>
            <p className="eyebrow">CONNECTED MONEY</p>
            <h2>Your accounts</h2>
          </div>
          <button type="button" className="fg-account-view-all" onClick={() => onNavigate?.('Money')}>
            View accounts <Icon name="arrow-up-right" size={15} />
          </button>
        </header>
        <div className="fg-account-grid">
          {accounts.map((account) => {
            const isCredit = account.type === 'credit-card'
            const isInvest = account.type === 'investment'
            const isCash = account.type === 'cash'
            const badgeClass = isInvest
              ? 'investment'
              : isCredit
                ? 'credit'
                : isCash
                  ? 'cash'
                  : 'bank'
            const isNegative = account.balanceMinor < 0
            return (
              <button
                type="button"
                key={account.id}
                className="fg-account-card"
                onClick={() => onNavigate && onNavigate('Money')}
              >
                <div className="fg-account-card-top">
                  <span className={`fg-account-icon-badge ${badgeClass}`}>
                    <Icon
                      name={isInvest ? 'trend' : isCredit ? 'card' : isCash ? 'money' : 'grid'}
                      size={15}
                    />
                  </span>
                  <div className="fg-account-info">
                    <b className="fg-account-name">{account.name}</b>
                    <small className="fg-account-sub">{getAccountSub(account)}</small>
                  </div>
                  <span className="fg-account-chevron" aria-hidden="true">↗</span>
                </div>
                <div className="fg-account-card-bottom">
                  <strong className={`fg-account-balance ${isNegative ? 'negative' : ''}`}>
                    {hidden ? '••••••' : money(account.balanceMinor)}
                  </strong>
                  <small>Current balance</small>
                </div>
              </button>
            )
          })}
        </div>
      </section>

      <section className="fg-metrics">
        <article className="fg-metric-card net-worth">
          <div className="fg-metric-top">
            <span className="fg-metric-icon">
              <Icon name="trend" size={15} />
            </span>
            <span className="fg-metric-label">ACCOUNT BALANCE</span>
          </div>
          <b>{money(assets)}</b>
          <small>
            {assets > 0 && retained > 0 ? (
              <span className="trend-up">↑ +{money(retained)} this month</span>
            ) : (
              'Across active accounts'
            )}
          </small>
        </article>
        <article className="fg-metric-card invested">
          <div className="fg-metric-top">
            <span className="fg-metric-icon">
              <Icon name="grow" size={15} />
            </span>
            <span className="fg-metric-label">TOTAL INVESTED</span>
          </div>
          <b>{money(totalInvested)}</b>
          <small>
            {totalInvested > 0 ? (
              <span className="trend-mint">{formatLakhs(totalInvested)} in portfolio</span>
            ) : (
              'Across active portfolios'
            )}
          </small>
        </article>
        <article className="fg-metric-card spend">
          <div className="fg-metric-top">
            <span className="fg-metric-icon">
              <Icon name="card" size={15} />
            </span>
            <span className="fg-metric-label">MONTHLY SPEND</span>
          </div>
          <b>{money(spend)}</b>
          <small>
            {spend > 0 ? (
              <span className="trend-up">{money(spend)} spent this cycle</span>
            ) : (
              'No expenses recorded this month'
            )}
          </small>
        </article>
        <article className="fg-metric-card dues">
          <div className="fg-metric-top">
            <span className="fg-metric-icon">
              <Icon name="calendar" size={15} />
            </span>
            <span className="fg-metric-label">UPCOMING DUES</span>
          </div>
          <b>{money(cardLiabilities)}</b>
          <small>
            {upcomingDuesCount > 0 ? (
              <span>{upcomingDuesCount} payments due soon</span>
            ) : (
              'No outstanding card balances'
            )}
          </small>
        </article>
      </section>

      <section className="fg-dashboard-lower">
        <article className="fg-wealth-panel">
          <header>
            <div>
              <p className="eyebrow">WEALTH TREND</p>
              <h2>Moving in the right direction</h2>
            </div>
            <div className="fg-timeframe-pills">
              {(['1M', '3M', '6M', '1Y', 'ALL'] as const).map((t) => (
                <button
                  key={t}
                  type="button"
                  className={timeframe === t ? 'active' : ''}
                  onClick={() => setTimeframe(t)}
                >
                  {t}
                </button>
              ))}
            </div>
          </header>

          <div className="fg-wealth-summary">
            <span>
              Account balance <b>{formatLakhs(assets)}</b>
            </span>
            <span>
              Total invested <b>{formatLakhs(totalInvested)}</b>
            </span>
            <span>
              Net change{' '}
              <b className={periodNetChange > 0 ? 'positive' : ''}>
                {periodNetChange > 0
                  ? `+${formatLakhs(periodNetChange)}`
                  : formatLakhs(periodNetChange)}
              </b>
            </span>
          </div>

          <div className="fg-wealth-chart-container">
            <svg viewBox="0 0 760 130" preserveAspectRatio="none" aria-hidden>
              <defs>
                <linearGradient id="wealthFillGrad" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="var(--chart-series, #10b981)" stopOpacity="0.32" />
                  <stop offset="60%" stopColor="var(--chart-series, #06b6d4)" stopOpacity="0.12" />
                  <stop offset="100%" stopColor="var(--chart-series, #06b6d4)" stopOpacity="0.01" />
                </linearGradient>
                <linearGradient id="wealthBackGrad" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="var(--chart-series, #34d399)" stopOpacity="0.12" />
                  <stop offset="100%" stopColor="var(--chart-series, #34d399)" stopOpacity="0.0" />
                </linearGradient>
              </defs>
              <path className="fill" d={chartArea} fill="url(#wealthFillGrad)" />
              <path
                d={chartLine}
                fill="none"
                stroke="var(--chart-series, #10b981)"
                strokeWidth="3.2"
                strokeLinecap="round"
              />
              <circle
                cx={chartPoints.at(-1)?.x ?? 0}
                cy={chartPoints.at(-1)?.y ?? 110}
                r="5"
                fill="#141416"
                stroke="var(--chart-selection, var(--chart-series, #10b981))"
                strokeWidth="3"
              />
            </svg>
          </div>
        </article>

        <article className="fg-outlook-panel">
          <header>
            <div>
              <p className="eyebrow">30-DAY OUTLOOK</p>
              <h2>Your safe-to-spend</h2>
            </div>
            <span className="fg-live-badge">CURRENT</span>
          </header>
          <div className="fg-outlook-row">
            <strong>{money(safeToSpendMonthly)}</strong>
            <span>{money(safeToSpendDaily)} / day</span>
          </div>
          <div className="fg-outlook-progress-track">
            <div
              className={`fg-outlook-progress-bar ${activeHealth}`}
              style={{
                width: `${assets > 0 ? Math.min(100, Math.max(10, Math.round((safeToSpendMonthly / assets) * 100))) : 0}%`,
              }}
            />
          </div>
          <p className="fg-outlook-note">
            Available cash less the outstanding balances recorded on your cards.
          </p>
        </article>
      </section>
    </>
  )
}

function MoneyPage({
  profile,
  accounts,
  transactions,
  groups,
  recurringRules = [],
  categoryBudgets = [],
  currentUserName,
  openTransactionRequest,
  onHandledTransactionRequest,
}: {
  profile: string | number
  accounts: FinGrowAccount[]
  transactions: FinGrowTransaction[]
  groups: FinGrowSplitGroup[]
  recurringRules?: Array<Record<string, any>>
  categoryBudgets?: Array<Record<string, any>>
  currentUserName: string
  openTransactionRequest: number
  onHandledTransactionRequest?: () => void
}) {
  const [tab, setTab] = useState<'accounts' | 'activity' | 'split' | 'budgets'>('accounts')
  const [modal, setModal] = useState<
    'account' | 'transaction' | 'group' | 'addExpense' | 'settle' | 'groupDetails' | 'recurring' | 'budget' | null
  >(null)
  const [selectedGroupId, setSelectedGroupId] = useState<string | number>(groups[0]?.id || '')
  const [groupSwitcherOpen, setGroupSwitcherOpen] = useState(false)
  const [toastMessage, setToastMessage] = useState<string | null>(null)
  const [timeFilter, setTimeFilter] = useState<'all' | '30' | '90'>('all')
  const [categoryFilter, setCategoryFilter] = useState<FinGrowSplitExpense['category'] | 'all'>(
    'all',
  )
  const [transactionType, setTransactionType] = useState<FinGrowTransaction['type']>('expense')
  const [transactionAccount, setTransactionAccount] = useState(String(accounts[0]?.id ?? ''))
  const [accountModalType, setAccountModalType] = useState<FinGrowAccount['type']>('bank')
  const [editAccount, setEditAccount] = useState<FinGrowAccount | null>(null)
  const [editAccountType, setEditAccountType] = useState<FinGrowAccount['type']>('bank')
  const [actionPending, startTransition] = useTransition()
  const router = useRouter()

  useEffect(() => {
    if (!openTransactionRequest) return
    setTab('activity')
    setModal('transaction')
    onHandledTransactionRequest?.()
  }, [openTransactionRequest, onHandledTransactionRequest])

  useEffect(() => {
    if (!accounts.some((account) => String(account.id) === transactionAccount)) {
      setTransactionAccount(String(accounts[0]?.id ?? ''))
    }
  }, [accounts, transactionAccount])

  const showToast = (msg: string) => {
    setToastMessage(msg)
    window.setTimeout(() => setToastMessage(null), 3000)
  }

  const activeGroup = useMemo(() => {
    return groups.find((g) => String(g.id) === String(selectedGroupId)) || groups[0] || null
  }, [groups, selectedGroupId])

  const groupExpenses = activeGroup?.expenses ?? []
  const activeExpenses = groupExpenses.filter((expense) => !expense.settledAt)
  const members = activeGroup?.members ?? []
  const filteredExpenses = groupExpenses.filter((expense) => {
    if (categoryFilter !== 'all' && expense.category !== categoryFilter) return false
    if (timeFilter === 'all') return true
    const occurredAt = new Date(expense.date).getTime()
    return Number.isFinite(occurredAt) && occurredAt >= Date.now() - Number(timeFilter) * 86400000
  })

  const totalExpensesMinor = useMemo(() => {
    return activeExpenses.reduce((sum, expense) => sum + expense.amountMinor, 0)
  }, [activeExpenses])

  const memberCount = Math.max(1, members.length)
  const baseShare = Math.floor(totalExpensesMinor / memberCount)
  const remainder = totalExpensesMinor % memberCount
  const shares = members.map((_, index) => baseShare + (index < remainder ? 1 : 0))
  const normalizedUserNames = new Set(
    [currentUserName, currentUserName.split(/\s+/)[0], 'you']
      .map((name) => name.trim().toLowerCase())
      .filter(Boolean),
  )

  const memberBalances = useMemo(() => {
    return members.map((member, index) => {
      const memberName = member.name.trim().toLowerCase()
      const isYou = normalizedUserNames.has(memberName)
      const paid = activeExpenses
        .filter((expense) => expense.paidBy.trim().toLowerCase() === memberName)
        .reduce((sum, e) => sum + e.amountMinor, 0)
      const net = paid - (shares[index] ?? 0)
      return {
        name: member.name,
        isYou,
        paid,
        net,
      }
    })
  }, [members, activeExpenses, shares, normalizedUserNames])

  const settlementInfo = useMemo(() => {
    const you = memberBalances.find((m) => m.isYou) || memberBalances[0]
    const creditors = memberBalances
      .filter((member) => member.net > 0)
      .map((member) => ({ ...member, remaining: member.net }))
    const debtors = memberBalances
      .filter((member) => member.net < 0)
      .map((member) => ({ ...member, remaining: Math.abs(member.net) }))

    const transfers: Array<{ from: string; to: string; amountMinor: number }> = []
    let creditorIndex = 0
    let debtorIndex = 0
    while (creditorIndex < creditors.length && debtorIndex < debtors.length) {
      const creditor = creditors[creditorIndex]
      const debtor = debtors[debtorIndex]
      const amountMinor = Math.min(creditor.remaining, debtor.remaining)
      if (amountMinor > 0) {
        transfers.push({
          from: debtor.name,
          to: creditor.name,
          amountMinor,
        })
      }
      creditor.remaining -= amountMinor
      debtor.remaining -= amountMinor
      if (creditor.remaining === 0) creditorIndex += 1
      if (debtor.remaining === 0) debtorIndex += 1
    }

    return {
      you,
      transfers,
    }
  }, [memberBalances])

  const handleExportCSV = () => {
    if (!activeGroup) return
    const csvCell = (value: string | number) => {
      const source = String(value)
      const safe = /^[=+\-@]/.test(source) ? `'${source}` : source
      return `"${safe.replaceAll('"', '""')}"`
    }
    const rows = [
      ['Expense', 'Category', 'Paid By', 'Amount (INR)', 'Date'],
      ...activeExpenses.map((e) => [
        e.title,
        e.category,
        e.paidBy,
        (e.amountMinor / 100).toFixed(2),
        e.date,
      ]),
      [''],
      ['Open Expenses', '', '', (totalExpensesMinor / 100).toFixed(2), ''],
      ['Average Share', '', '', (baseShare / 100).toFixed(2), ''],
    ]
    const csvContent = rows.map((row) => row.map(csvCell).join(',')).join('\r\n')
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8' })
    const encodedUri = URL.createObjectURL(blob)
    const link = document.createElement('a')
    const rawSafeGroupName = activeGroup.name
      .toLowerCase()
      .replace(/[^a-z0-9_-]+/g, '_')
    let startIdx = 0
    let endIdx = rawSafeGroupName.length
    while (startIdx < endIdx && rawSafeGroupName[startIdx] === '_') startIdx += 1
    while (endIdx > startIdx && rawSafeGroupName[endIdx - 1] === '_') endIdx -= 1
    const safeGroupName = rawSafeGroupName.slice(startIdx, endIdx) || 'group'
    link.setAttribute('href', encodedUri)
    link.setAttribute('download', `${safeGroupName}_expenses.csv`)
    document.body.appendChild(link)
    link.click()
    document.body.removeChild(link)
    URL.revokeObjectURL(encodedUri)
    showToast('Exported group summary to CSV.')
  }

  const handleDeleteExpense = (expenseId: string | number) => {
    startTransition(async () => {
      const result = await deleteGroupExpenseAction(expenseId)
      if (!result.ok) return showToast(result.error || 'Unable to delete that expense.')
      showToast('Expense deleted.')
      router.refresh()
    })
  }

  return (
    <>
      {toastMessage && (
        <div className="fg-toast" role="status" aria-live="polite">
          {toastMessage}
        </div>
      )}

      <div className="fg-page-title">
        <div>
          <p className="eyebrow">MONEY</p>
          <h1>Money</h1>
          <p>Accounts, transactions and shared expenses in one place.</p>
        </div>
        <button
          className="fg-primary small"
          onClick={() =>
            setModal(tab === 'accounts' ? 'account' : tab === 'activity' ? 'transaction' : 'group')
          }
        >
          <Icon name="plus" /> Add new
        </button>
      </div>

      <div className="fg-tabs">
        {(['accounts', 'activity', 'split', 'budgets'] as const).map((item) => (
          <button key={item} className={tab === item ? 'active' : ''} onClick={() => setTab(item)}>
            <Icon name={item === 'accounts' ? 'money' : item === 'activity' ? 'trend' : item === 'budgets' ? 'shield' : 'users'} />{' '}
            {item === 'budgets' ? 'Recurring & Budgets' : item[0].toUpperCase() + item.slice(1)}
          </button>
        ))}
      </div>

      {tab === 'accounts' && (
        <section className="fg-list-card">
          <header>
            <h2>Your accounts</h2>
            <span>{accounts.length}</span>
          </header>
          {accounts.map((account) => (
            <div className="fg-row" key={account.id}>
              <span>
                <Icon name="money" />
              </span>
              <div>
                <b>{account.name}</b>
                <small>
                  {account.institution}
                  {account.lastFour ? ` · ••••${account.lastFour}` : ''}
                  {account.ifscCode ? ` · ${account.ifscCode}` : ''}
                </small>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                <strong>{money(account.balanceMinor)}</strong>
                <button
                  type="button"
                  className="fg-ghost-btn"
                  aria-label={`Edit ${account.name}`}
                  onClick={() => {
                    setEditAccountType(account.type)
                    setEditAccount(account)
                  }}
                >
                  Edit
                </button>
              </div>
            </div>
          ))}
          {!accounts.length && (
            <Empty
              icon="money"
              title="No accounts yet"
              text="Add a bank, cash, card or investment account."
            />
          )}
        </section>
      )}

      {tab === 'activity' && (
        <section className="fg-list-card">
          <header>
            <h2>Transaction ledger</h2>
            <span>{transactions.length}</span>
          </header>
          {[...transactions].sort((a, b) => {
            const byAdded = Date.parse(b.createdAt || b.occurredAt) - Date.parse(a.createdAt || a.occurredAt)
            return byAdded || Date.parse(b.occurredAt) - Date.parse(a.occurredAt)
          }).map((item) => (
            <div className="fg-row" key={item.id}>
              <span>
                <Icon name="trend" />
              </span>
              <div>
                <b>{item.note || item.category}</b>
                <small>{new Date(item.occurredAt).toLocaleDateString()}</small>
              </div>
              <strong className={item.type === 'income' ? 'positive' : ''}>
                {item.type === 'income' ? '+' : '−'}
                {moneyWithDecimals(item.amountMinor, accounts.find((account) => String(account.id) === String(item.account))?.currency || profileCurrency())}
              </strong>
            </div>
          ))}
          {!transactions.length && (
            <Empty
              icon="trend"
              title="No transactions yet"
              text="Record income, expenses or transfers."
            />
          )}
        </section>
      )}

      {tab === 'split' && (
        <>
          <section className="fg-split-subhead">
            <div className="fg-split-subhead-left">
              <div className="fg-split-icon-badge">
                <Icon name="users" size={20} />
              </div>
              <div>
                <h2>Split Expenses</h2>
                <p>Manage group expenses, track shares and settle up easily.</p>
              </div>
            </div>
          </section>

          {groups.length === 0 ? (
            <div className="fg-split-empty-full">
              <div className="fg-split-empty-icon">
                <Icon name="users" size={28} />
              </div>
              <h3>No split groups yet</h3>
              <p>Create a group for trips, rent, dining or outings to split costs transparently.</p>
              <button className="fg-primary small" onClick={() => setModal('group')}>
                <Icon name="plus" /> Create first group
              </button>
            </div>
          ) : (
            activeGroup && (
              <>

                <section className="fg-split-hero-grid">

                  <article className="fg-split-navy-hero">
                    <div className="fg-navy-palm-watermark" aria-hidden="true">
                      <svg
                        width="220"
                        height="150"
                        viewBox="0 0 220 150"
                        fill="none"
                        xmlns="http://www.w3.org/2000/svg"
                      >
                        <path
                          d="M190 150C185 110 170 70 140 40C125 25 105 15 85 12"
                          stroke="rgba(255,255,255,0.08)"
                          strokeWidth="4"
                          strokeLinecap="round"
                        />
                        <path
                          d="M140 40C120 40 100 50 85 65M140 40C135 25 125 10 110 0M140 40C155 30 175 25 195 28M140 40C150 50 160 68 165 85"
                          stroke="rgba(255,255,255,0.08)"
                          strokeWidth="3"
                          strokeLinecap="round"
                        />
                        <path
                          d="M210 150C205 120 195 90 175 68C165 55 150 48 135 45"
                          stroke="rgba(255,255,255,0.06)"
                          strokeWidth="3"
                          strokeLinecap="round"
                        />
                        <ellipse cx="180" cy="140" rx="40" ry="12" fill="rgba(255,255,255,0.04)" />
                      </svg>
                    </div>

                    <div className="fg-split-navy-top">
                      <div className="fg-split-group-info">
                        <div className="fg-split-island-icon">
                          <Icon name="users" size={20} />
                        </div>
                        <div>
                          <h3>{activeGroup.name}</h3>
                          <p>
                            {members.length} members •{' '}
                            {activeGroup.createdAt
                              ? `Created ${new Date(activeGroup.createdAt).toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' })}`
                              : 'Shared group'}
                          </p>
                        </div>
                      </div>

                      <div className="fg-switch-group-container">
                        <button
                          type="button"
                          className="fg-switch-group-btn"
                          onClick={() => setGroupSwitcherOpen(!groupSwitcherOpen)}
                        >
                          Switch group ∨
                        </button>
                        {groupSwitcherOpen && (
                          <div className="fg-group-switcher-menu">
                            {groups.map((g) => (
                              <button
                                key={g.id}
                                className={`fg-group-switcher-item ${String(g.id) === String(activeGroup.id) ? 'active' : ''}`}
                                onClick={() => {
                                  setSelectedGroupId(g.id)
                                  setGroupSwitcherOpen(false)
                                }}
                              >
                                <span>{g.name}</span>
                                <small>{(g.members || []).length || 1} members</small>
                              </button>
                            ))}
                            <button
                              className="fg-group-switcher-new"
                              onClick={() => {
                                setGroupSwitcherOpen(false)
                                setModal('group')
                              }}
                            >
                              + Create new group
                            </button>
                          </div>
                        )}
                      </div>
                    </div>

                    <div className="fg-split-navy-stats">
                      <div className="fg-split-stat-col">
                        <small>Open expenses</small>
                        <strong>{moneyWithDecimals(totalExpensesMinor)}</strong>
                      </div>
                      <div className="fg-split-stat-col">
                        <small>Average share</small>
                        <strong>{moneyWithDecimals(baseShare)}</strong>
                      </div>
                    </div>
                  </article>

                  <article className="fg-split-members-panel">
                    <div>
                      <div className="fg-split-members-header">
                        <Icon name="users" size={16} /> Members ({members.length})
                      </div>
                      <div className="fg-split-members-list">
                        {memberBalances.map((m, idx) => {
                          const initial = (m.name[0] || 'M').toUpperCase()
                          return (
                            <div className="fg-split-member-row" key={m.name + idx}>
                              <div className="fg-split-member-name-wrap">
                                <span
                                  className={`fg-split-member-avatar ${idx === 2 ? 'green' : ''}`}
                                >
                                  {initial}
                                </span>
                                <b>{m.isYou ? `${m.name} (You)` : m.name}</b>
                              </div>
                              <span
                                className={`fg-split-status-pill ${
                                  m.net > 0 ? 'gets' : m.net < 0 ? 'owes' : 'settled'
                                }`}
                              >
                                {m.net > 0
                                  ? `gets ${moneyWithDecimals(m.net)}`
                                  : m.net < 0
                                    ? `owes ${moneyWithDecimals(Math.abs(m.net))}`
                                    : 'settled'}
                              </span>
                            </div>
                          )
                        })}
                      </div>
                    </div>
                  </article>
                </section>

                <section className="fg-split-actions-bar">
                  <button
                    type="button"
                    className="fg-split-action-card highlight"
                    onClick={() => setModal('addExpense')}
                  >
                    <div className="fg-split-action-icon">
                      <Icon name="plus" size={16} />
                    </div>
                    <div className="fg-split-action-text">
                      <b>Add expense</b>
                      <small>Record a new group expense</small>
                    </div>
                  </button>

                  <button
                    type="button"
                    className="fg-split-action-card"
                    onClick={() => setModal('settle')}
                    disabled={!activeExpenses.length || actionPending}
                  >
                    <div className="fg-split-action-icon">
                      <Icon name="bolt" size={16} />
                    </div>
                    <div className="fg-split-action-text">
                      <b>Settle up</b>
                      <small>Clear dues and close balances</small>
                    </div>
                  </button>

                  <button
                    type="button"
                    className="fg-split-action-card"
                    onClick={() => setModal('groupDetails')}
                  >
                    <div className="fg-split-action-icon">
                      <Icon name="users" size={16} />
                    </div>
                    <div className="fg-split-action-text">
                      <b>Group details</b>
                      <small>Members, settings &amp; more</small>
                    </div>
                  </button>

                  <button type="button" className="fg-split-action-card" onClick={handleExportCSV}>
                    <div className="fg-split-action-icon">
                      <Icon name="download" size={16} />
                    </div>
                    <div className="fg-split-action-text">
                      <b>Export</b>
                      <small>Download a CSV summary</small>
                    </div>
                  </button>
                </section>

                <section className="fg-split-lower-grid">

                  <article className="fg-split-expenses-card">
                    <header className="fg-split-card-header">
                      <div className="fg-split-card-title">
                        <Icon name="file" size={18} />
                        <h3>Group expenses</h3>
                      </div>
                      <div className="fg-split-filter-pills">
                        <select
                          className="fg-split-dropdown-pill"
                          aria-label="Expense period"
                          value={timeFilter}
                          onChange={(event) =>
                            setTimeFilter(event.target.value as 'all' | '30' | '90')
                          }
                        >
                          <option value="all">All time</option>
                          <option value="30">Last 30 days</option>
                          <option value="90">Last 90 days</option>
                        </select>
                        <select
                          className="fg-split-dropdown-pill"
                          aria-label="Expense category"
                          value={categoryFilter}
                          onChange={(event) =>
                            setCategoryFilter(
                              event.target.value as FinGrowSplitExpense['category'] | 'all',
                            )
                          }
                        >
                          <option value="all">All categories</option>
                          <option value="hotel">Hotel</option>
                          <option value="food">Food</option>
                          <option value="travel">Travel</option>
                          <option value="shopping">Shopping</option>
                          <option value="entertainment">Entertainment</option>
                          <option value="other">Other</option>
                        </select>
                      </div>
                    </header>

                    <div className="fg-split-expenses-list">
                      {filteredExpenses.map((expense) => {
                        const cat = expense.category || 'other'
                        return (
                          <div className="fg-split-expense-row" key={expense.id}>
                            <div className="fg-split-expense-left">
                              <div className={`fg-split-cat-icon ${cat}`}>
                                <Icon
                                  name={
                                    cat === 'hotel'
                                      ? 'hotel'
                                      : cat === 'food'
                                        ? 'utensils'
                                        : cat === 'travel'
                                          ? 'car'
                                          : 'money'
                                  }
                                  size={16}
                                />
                              </div>
                              <div className="fg-split-expense-info">
                                <b>{expense.title}</b>
                                <small>
                                  Added by {expense.paidBy} •{' '}
                                  {new Date(expense.date).toLocaleDateString()}
                                  {expense.settledAt ? ' • Settled' : ''}
                                </small>
                              </div>
                            </div>
                            <div className="fg-split-expense-right">
                              <span className="fg-split-expense-amount">
                                {moneyWithDecimals(expense.amountMinor)}
                              </span>
                              <button
                                className="fg-split-more-btn"
                                aria-label={`Delete ${expense.title}`}
                                title="Delete expense"
                                onClick={() => handleDeleteExpense(expense.id)}
                              >
                                <Icon name="x" size={14} />
                              </button>
                            </div>
                          </div>
                        )
                      })}

                      {filteredExpenses.length === 0 && (
                        <div className="fg-chart-empty">
                          No expenses recorded yet in this group. Click "+ Add expense" above.
                        </div>
                      )}
                    </div>
                  </article>

                  <article className="fg-split-settlement-card">
                    <header className="fg-split-card-header">
                      <div className="fg-split-card-title">
                        <Icon name="scales" size={18} />
                        <div>
                          <h3>Settlement map</h3>
                          <p className="fg-split-card-subtitle">
                            Who pays whom to settle all balances.
                          </p>
                        </div>
                      </div>
                    </header>

                    {settlementInfo.you && settlementInfo.you.net > 0 && (
                      <div className="fg-settlement-summary-banner">
                        <span>
                          {settlementInfo.you.name} gets {moneyWithDecimals(settlementInfo.you.net)}
                        </span>
                      </div>
                    )}

                    <div className="fg-settlement-list">
                      {settlementInfo.transfers.map((t, idx) => (
                        <div className="fg-settlement-item" key={idx}>
                          <span>→</span>
                          <b>{t.from}</b> pays <b>{moneyWithDecimals(t.amountMinor)}</b> to{' '}
                          <b>{t.to}</b>
                        </div>
                      ))}

                      {settlementInfo.transfers.length === 0 && (
                        <div className="fg-chart-empty">
                          All balances settled! No pending payments in this group.
                        </div>
                      )}
                    </div>
                  </article>
                </section>
              </>
            )
          )}
        </>
      )}

      {tab === 'budgets' && (
        <div style={{ display: 'grid', gap: '16px', marginTop: '14px' }}>
          <section className="fg-panel" style={{ padding: '18px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '10px', marginBottom: '12px' }}>
              <div>
                <h2 style={{ margin: 0 }}>Recurring Transactions &amp; SIP Auto-Ledger</h2>
                <small className="fg-muted">
                  Schedule recurring bills/income and post due entries &amp; monthly SIPs automatically.
                </small>
              </div>
              <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
                <button
                  type="button"
                  className="fg-secondary small"
                  disabled={actionPending}
                  onClick={() => {
                    startTransition(async () => {
                      const res = await processRecurringRulesAction(profile)
                      if (res.ok) {
                        showToast(
                          res.postedCount
                            ? `Auto-Ledger posted ${res.postedCount} due transaction(s).`
                            : 'No recurring bills or SIPs are due right now.',
                        )
                        router.refresh()
                      } else {
                        showToast(res.error || 'Unable to run Auto-Ledger.')
                      }
                    })
                  }}
                >
                  Run Auto-Ledger Now
                </button>
                <button
                  type="button"
                  className="fg-primary small"
                  onClick={() => setModal('recurring')}
                >
                  <Icon name="plus" size={13} /> Add recurring rule
                </button>
              </div>
            </div>
            {recurringRules.length ? (
              <div className="fg-tx-list">
                {recurringRules.map((rule) => (
                  <div key={String(rule.id)} className="fg-tx-row">
                    <div className="fg-tx-left">
                      <span className="fg-panel-icon">
                        <Icon name="calendar" size={15} />
                      </span>
                      <div>
                        <b>{String(rule.title)}</b>
                        <small className="fg-muted" style={{ display: 'block' }}>
                          {String(rule.frequency).toUpperCase()} · Day {String(rule.dayOfMonth)} · Next:{' '}
                          {String(rule.nextRunAt)} · {String(rule.category)}
                        </small>
                      </div>
                    </div>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                      <strong className={rule.kind === 'income' ? 'positive' : ''}>
                        {rule.kind === 'income' ? '+' : '−'}
                        {money(Number(rule.amountMinor || 0))}
                      </strong>
                      <button
                        type="button"
                        className="fg-ghost-btn"
                        style={{ color: '#f87171' }}
                        onClick={() => {
                          startTransition(async () => {
                            await deleteRecurringRuleAction(String(rule.id))
                            router.refresh()
                          })
                        }}
                      >
                        Remove
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <p className="fg-muted" style={{ margin: 0 }}>
                No recurring rules yet. Add rent, salary, utilities, or subscriptions to automate your ledger.
              </p>
            )}
          </section>

          <section className="fg-panel" style={{ padding: '18px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '10px', marginBottom: '12px' }}>
              <div>
                <h2 style={{ margin: 0 }}>Budgeting &amp; Category Caps</h2>
                <small className="fg-muted">
                  Track month-to-date spending against your monthly category caps.
                </small>
              </div>
              <button type="button" className="fg-primary small" onClick={() => setModal('budget')}>
                <Icon name="plus" size={13} /> Set category cap
              </button>
            </div>
            {categoryBudgets.length ? (
              <div style={{ display: 'grid', gap: '12px' }}>
                {categoryBudgets.map((b) => {
                  const currentMonth = new Date().toISOString().slice(0, 7)
                  const spentMinor = transactions
                    .filter(
                      (tx) =>
                        tx.type === 'expense' &&
                        tx.category.toLowerCase() === String(b.category).toLowerCase() &&
                        String(tx.occurredAt).startsWith(currentMonth),
                    )
                    .reduce((s, tx) => s + tx.amountMinor, 0)
                  const capMinor = Number(b.monthlyLimitMinor || 1)
                  const pct = Math.round((spentMinor / capMinor) * 100)
                  const over = spentMinor > capMinor
                  return (
                    <div key={String(b.id)} style={{ padding: '10px 12px', borderRadius: '12px', background: 'rgba(248, 250, 252, 0.9)', border: '1px solid rgba(15, 23, 42, 0.06)' }}>
                      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '6px' }}>
                        <b style={{ textTransform: 'capitalize' }}>{String(b.category)}</b>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          <span className={over ? 'fg-pill-rose' : 'fg-pill-neutral'}>
                            {money(spentMinor)} / {money(capMinor)} ({pct}%)
                          </span>
                          <button
                            type="button"
                            className="fg-ghost-btn"
                            style={{ color: '#f87171' }}
                            onClick={() => {
                              startTransition(async () => {
                                await deleteCategoryBudgetAction(String(b.id))
                                router.refresh()
                              })
                            }}
                          >
                            Remove
                          </button>
                        </div>
                      </div>
                      <div style={{ height: '7px', borderRadius: '999px', background: '#27272a', overflow: 'hidden' }}>
                        <div
                          style={{
                            width: `${Math.min(pct, 100)}%`,
                            height: '100%',
                            background: over ? '#dc2626' : pct >= 80 ? '#d97706' : '#2563eb',
                          }}
                        />
                      </div>
                    </div>
                  )
                })}
              </div>
            ) : (
              <p className="fg-muted" style={{ margin: 0 }}>
                No category caps set yet. Add a monthly cap for Food, Shopping, Housing, or Travel.
              </p>
            )}
          </section>
        </div>
      )}

      {modal === 'recurring' && (
        <Modal eyebrow="AUTO-LEDGER" title="Add recurring rule" onClose={() => setModal(null)}>
          <ActionForm
            action={createRecurringRuleAction}
            onDone={() => {
              setModal(null)
              router.refresh()
            }}
            submitLabel="Save recurring rule"
          >
            <input type="hidden" name="profile" value={String(profile)} />
            <label>
              <span>TITLE</span>
              <input name="title" placeholder="e.g. House Rent / Monthly Salary" required />
            </label>
            <div className="fg-form-grid">
              <label>
                <span>TYPE</span>
                <select name="kind" defaultValue="expense">
                  <option value="expense">Expense</option>
                  <option value="income">Income</option>
                </select>
              </label>
              <label>
                <span>FREQUENCY</span>
                <select name="frequency" defaultValue="monthly">
                  <option value="monthly">Monthly</option>
                  <option value="weekly">Weekly</option>
                  <option value="yearly">Yearly</option>
                </select>
              </label>
            </div>
            <label>
              <span>ACCOUNT</span>
              <select name="accountId" required defaultValue={String(accounts[0]?.id || '')}>
                {accounts.map((acc) => (
                  <option key={acc.id} value={String(acc.id)}>
                    {acc.name} ({acc.institution})
                  </option>
                ))}
              </select>
            </label>
            <div className="fg-form-grid three">
              <label>
                <span>AMOUNT (₹)</span>
                <input name="amount" type="number" step="0.01" min="1" required />
              </label>
              <label>
                <span>DAY (1-28)</span>
                <input name="dayOfMonth" type="number" min="1" max="28" defaultValue="5" required />
              </label>
              <label>
                <span>CATEGORY</span>
                <select name="category" defaultValue="housing">
                  <option value="housing">Housing</option>
                  <option value="food">Food</option>
                  <option value="groceries">Groceries</option>
                  <option value="transport">Transport</option>
                  <option value="shopping">Shopping</option>
                  <option value="utilities">Utilities</option>
                  <option value="salary">Salary</option>
                  <option value="other">Other</option>
                </select>
              </label>
            </div>
          </ActionForm>
        </Modal>
      )}

      {modal === 'budget' && (
        <Modal eyebrow="BUDGETING" title="Set monthly category cap" onClose={() => setModal(null)}>
          <ActionForm
            action={upsertCategoryBudgetAction}
            onDone={() => {
              setModal(null)
              router.refresh()
            }}
            submitLabel="Save cap"
          >
            <input type="hidden" name="profile" value={String(profile)} />
            <label>
              <span>CATEGORY</span>
              <select name="category" defaultValue="food">
                <option value="food">Food</option>
                <option value="groceries">Groceries</option>
                <option value="shopping">Shopping</option>
                <option value="housing">Housing</option>
                <option value="transport">Transport</option>
                <option value="entertainment">Entertainment</option>
                <option value="health">Health</option>
                <option value="other">Other</option>
              </select>
            </label>
            <label>
              <span>MONTHLY CAP (₹)</span>
              <input name="monthlyLimit" type="number" step="100" min="100" placeholder="e.g. 15000" required />
            </label>
          </ActionForm>
        </Modal>
      )}

      {modal === 'account' && (
        <Modal eyebrow="CONNECTED MONEY" title="Add account" onClose={() => setModal(null)}>
          <ActionForm
            action={createAccountAction}
            onDone={() => setModal(null)}
            submitLabel="Add account"
          >
            <input type="hidden" name="profile" value={String(profile)} />
            <label>
              <span>ACCOUNT NAME</span>
              <input name="name" placeholder="e.g. HDFC Savings Primary" required />
            </label>
            <label>
              <span>INSTITUTION / BANK NAME</span>
              <input name="institution" placeholder="e.g. HDFC Bank" required />
            </label>
            <label>
              <span>TYPE</span>
              <select
                name="type"
                value={accountModalType}
                onChange={(e) => setAccountModalType(e.target.value as FinGrowAccount['type'])}
              >
                <option value="bank">Bank</option>
                <option value="cash">Cash</option>
                <option value="credit-card">Credit card</option>
                <option value="investment">Investment</option>
              </select>
            </label>
            <label>
              <span>OPENING BALANCE</span>
              <input
                name="balance"
                inputMode="decimal"
                pattern="-?[0-9]+([.][0-9]{1,4})?"
                required
              />
            </label>
            {accountModalType === 'bank' && (
              <>
                <div className="fg-form-grid">
                  <label>
                    <span>FULL ACCOUNT NUMBER</span>
                    <input
                      name="accountNumber"
                      placeholder="e.g. 50100234891234"
                      autoComplete="off"
                    />
                  </label>
                  <label>
                    <span>IFSC CODE</span>
                    <input
                      name="ifscCode"
                      placeholder="e.g. HDFC0001234"
                      style={{ textTransform: 'uppercase' }}
                    />
                  </label>
                </div>
                <div className="fg-form-grid">
                  <label>
                    <span>ACCOUNT HOLDER NAME</span>
                    <input name="holderName" placeholder="Full name as per KYC" />
                  </label>
                  <label>
                    <span>BRANCH NAME (OPTIONAL)</span>
                    <input name="branchName" placeholder="e.g. Indiranagar, Bengaluru" />
                  </label>
                </div>
                <div className="fg-form-grid">
                  <label>
                    <span>LINKED MOBILE NUMBER</span>
                    <input name="linkedMobile" type="tel" placeholder="+91 98XXXXXXXX" />
                  </label>
                  <label>
                    <span>KYC EMAIL ID</span>
                    <input name="kycEmail" type="email" placeholder="name@example.com" />
                  </label>
                </div>
                <label>
                  <span>UPI ID (OPTIONAL)</span>
                  <input name="upiId" placeholder="e.g. name@okhdfcbank" />
                </label>
              </>
            )}
          </ActionForm>
        </Modal>
      )}

      {editAccount && (
        <Modal eyebrow="CONNECTED MONEY" title={`Edit ${editAccount.name}`} onClose={() => setEditAccount(null)}>
          <ActionForm
            action={updateAccountAction}
            onDone={() => {
              setEditAccount(null)
              router.refresh()
            }}
            submitLabel="Save changes"
          >
            <input type="hidden" name="accountId" value={String(editAccount.id)} />
            <label>
              <span>ACCOUNT NAME</span>
              <input name="name" defaultValue={editAccount.name} required />
            </label>
            <label>
              <span>INSTITUTION / BANK NAME</span>
              <input name="institution" defaultValue={editAccount.institution} required />
            </label>
            <label>
              <span>TYPE</span>
              <select
                name="type"
                value={editAccountType}
                onChange={(e) => setEditAccountType(e.target.value as FinGrowAccount['type'])}
              >
                <option value="bank">Bank</option>
                <option value="cash">Cash</option>
                <option value="credit-card">Credit card</option>
                <option value="investment">Investment</option>
              </select>
            </label>
            <label>
              <span>CURRENT BALANCE</span>
              <input
                name="balance"
                inputMode="decimal"
                pattern="-?[0-9]+([.][0-9]{1,4})?"
                defaultValue={(editAccount.balanceMinor / 10 ** currencyDecimalDigits(editAccount.currency)).toFixed(currencyDecimalDigits(editAccount.currency))}
                required
              />
            </label>
            {editAccountType === 'bank' && (
              <>
                <div className="fg-form-grid">
                  <label>
                    <span>FULL ACCOUNT NUMBER</span>
                    <input
                      name="accountNumber"
                      defaultValue={editAccount.accountNumber || ''}
                      placeholder="e.g. 50100234891234"
                      autoComplete="off"
                    />
                  </label>
                  <label>
                    <span>IFSC CODE</span>
                    <input
                      name="ifscCode"
                      defaultValue={editAccount.ifscCode || ''}
                      placeholder="e.g. HDFC0001234"
                      style={{ textTransform: 'uppercase' }}
                    />
                  </label>
                </div>
                <div className="fg-form-grid">
                  <label>
                    <span>ACCOUNT HOLDER NAME</span>
                    <input name="holderName" defaultValue={editAccount.holderName || ''} placeholder="Full name as per KYC" />
                  </label>
                  <label>
                    <span>BRANCH NAME (OPTIONAL)</span>
                    <input name="branchName" defaultValue={editAccount.branchName || ''} placeholder="e.g. Indiranagar, Bengaluru" />
                  </label>
                </div>
                <div className="fg-form-grid">
                  <label>
                    <span>LINKED MOBILE NUMBER</span>
                    <input name="linkedMobile" type="tel" defaultValue={editAccount.linkedMobile || ''} placeholder="+91 98XXXXXXXX" />
                  </label>
                  <label>
                    <span>KYC EMAIL ID</span>
                    <input name="kycEmail" type="email" defaultValue={editAccount.kycEmail || ''} placeholder="name@example.com" />
                  </label>
                </div>
                <label>
                  <span>UPI ID (OPTIONAL)</span>
                  <input name="upiId" defaultValue={editAccount.upiId || ''} placeholder="e.g. name@okhdfcbank" />
                </label>
              </>
            )}
          </ActionForm>
        </Modal>
      )}

      {modal === 'transaction' && (
        <Modal eyebrow="QUICK CAPTURE" title="Add transaction" onClose={() => setModal(null)}>
          <ActionForm
            action={createTransactionAction}
            onDone={() => setModal(null)}
            submitLabel="Save transaction"
          >
            <input type="hidden" name="profile" value={String(profile)} />
            <label>
              <span>TYPE</span>
              <select
                name="type"
                value={transactionType}
                onChange={(event) =>
                  setTransactionType(event.target.value as FinGrowTransaction['type'])
                }
              >
                <option value="expense">Expense</option>
                <option value="income">Income</option>
                <option value="transfer">Transfer</option>
              </select>
            </label>
            <label>
              <span>AMOUNT</span>
              <input name="amount" inputMode="decimal" pattern="[0-9]+([.][0-9]{1,4})?" required />
            </label>
            <label>
              <span>ACCOUNT</span>
              <select
                name="account"
                required
                value={transactionAccount}
                onChange={(event) => setTransactionAccount(event.target.value)}
              >
                {accounts.map((account) => (
                  <option key={account.id} value={String(account.id)}>
                    {account.name}
                  </option>
                ))}
              </select>
            </label>
            {transactionType === 'transfer' && (
              <label>
                <span>DESTINATION ACCOUNT</span>
                <select name="destinationAccount" required defaultValue="">
                  <option value="" disabled>
                    Select an account
                  </option>
                  {accounts
                    .filter((account) => String(account.id) !== transactionAccount)
                    .map((account) => (
                      <option key={account.id} value={String(account.id)}>
                        {account.name}
                      </option>
                    ))}
                </select>
              </label>
            )}
            {transactionType === 'expense' ? (
              <label>
                <span>CATEGORY</span>
                <select name="category">
                  <option value="food">Food</option>
                  <option value="transport">Transport</option>
                  <option value="groceries">Groceries</option>
                  <option value="shopping">Shopping</option>
                  <option value="housing">Housing</option>
                  <option value="health">Health</option>
                  <option value="education">Education</option>
                  <option value="entertainment">Entertainment</option>
                  <option value="utilities">Utilities</option>
                  <option value="investment">Investment</option>
                  <option value="other">Other</option>
                </select>
              </label>
            ) : (
              <input type="hidden" name="category" value={transactionType} />
            )}
            <label>
              <span>NOTE</span>
              <input name="note" maxLength={160} />
            </label>
          </ActionForm>
        </Modal>
      )}

      {modal === 'group' && (
        <Modal eyebrow="SHARED MONEY" title="Create split group" onClose={() => setModal(null)}>
          <ActionForm
            action={createSplitGroupAction}
            onDone={() => setModal(null)}
            submitLabel="Create group"
          >
            <input type="hidden" name="profile" value={String(profile)} />
            <label>
              <span>GROUP NAME</span>
              <input name="name" placeholder="Weekend trip" required />
            </label>
            <label>
              <span>MEMBERS</span>
              <input
                name="members"
                placeholder={`${currentUserName.split(/\s+/)[0]}, Alex, Sam`}
                required
              />
              <small>Separate names with commas.</small>
            </label>
          </ActionForm>
        </Modal>
      )}

      {modal === 'addExpense' && activeGroup && (
        <Modal eyebrow="GROUP EXPENSE" title="Add group expense" onClose={() => setModal(null)}>
          <ActionForm
            action={addGroupExpenseAction}
            onDone={() => {
              setModal(null)
              showToast('Group expense recorded!')
            }}
            submitLabel="Record expense"
          >
            <input type="hidden" name="groupId" value={String(activeGroup.id)} />
            <label>
              <span>TITLE</span>
              <input name="title" placeholder="Hotel stay, Dinner, Taxi, etc." required />
            </label>
            <label>
              <span>AMOUNT</span>
              <input
                name="amount"
                inputMode="decimal"
                pattern="[0-9]+([.][0-9]{1,4})?"
                placeholder="12000"
                required
              />
            </label>
            <label>
              <span>CATEGORY</span>
              <select name="category">
                <option value="hotel">Hotel &amp; stay</option>
                <option value="food">Food &amp; dining</option>
                <option value="travel">Travel (Fuel, Flight, Taxi)</option>
                <option value="other">Other</option>
              </select>
            </label>
            <label>
              <span>PAID BY</span>
              <select name="paidBy">
                {members.map((m) => (
                  <option key={m.name} value={m.name}>
                    {m.name}
                  </option>
                ))}
              </select>
            </label>
          </ActionForm>
        </Modal>
      )}

      {modal === 'settle' && activeGroup && (
        <Modal eyebrow="SETTLE UP" title="Close group balances" onClose={() => setModal(null)}>
          <div style={{ padding: '8px 0 16px' }}>
            <p style={{ fontSize: '14px', color: '#a1a1aa', lineHeight: 1.5 }}>
              Are you sure you want to settle all pending balances for <b>{activeGroup.name}</b>?
              All recorded dues will be marked as settled.
            </p>
          </div>
          <ActionForm
            action={settleGroupAction}
            onDone={() => {
              setModal(null)
              showToast('Group settled successfully!')
            }}
            submitLabel="Confirm & Settle All"
          >
            <input type="hidden" name="groupId" value={String(activeGroup.id)} />
          </ActionForm>
        </Modal>
      )}

      {modal === 'groupDetails' && activeGroup && (
        <Modal eyebrow="GROUP INFO" title={activeGroup.name} onClose={() => setModal(null)}>
          <div style={{ padding: '8px 0 16px' }}>
            <p style={{ fontSize: '13px', color: '#a1a1aa' }}>Members ({members.length}):</p>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px', marginTop: '8px' }}>
              {members.map((m) => (
                <span
                  key={m.name}
                  style={{
                    background: '#1c1c1f',
                    padding: '6px 12px',
                    borderRadius: '8px',
                    fontSize: '13px',
                    fontWeight: 600,
                  }}
                >
                  {m.name}
                </span>
              ))}
            </div>
            <div style={{ marginTop: '24px' }}>
              <button
                type="button"
                className="fg-text-btn"
                style={{ color: '#ef4444' }}
                disabled={actionPending}
                onClick={() => {
                  startTransition(async () => {
                    const result = await deleteSplitGroupAction(activeGroup.id)
                    if (!result.ok) return showToast(result.error || 'Unable to delete this group.')
                    setModal(null)
                    showToast('Group deleted.')
                    router.refresh()
                  })
                }}
              >
                Delete this group
              </button>
            </div>
          </div>
        </Modal>
      )}
    </>
  )
}

function Empty({ icon, title, text }: { icon: IconName; title: string; text: string }) {
  return (
    <div className="fg-empty">
      <span>
        <Icon name={icon} size={26} />
      </span>
      <h3>{title}</h3>
      <p>{text}</p>
    </div>
  )
}

function CardsPage({
  profile,
  cards,
  accounts = [],
}: {
  profile: string | number
  cards: FinGrowCard[]
  accounts?: FinGrowAccount[]
}) {
  const [open, setOpen] = useState(false)
  const [editCard, setEditCard] = useState<FinGrowCard | null>(null)
  const [flippedCardId, setFlippedCardId] = useState<string | null>(null)
  const [cardKind, setCardKind] = useState<'credit' | 'debit' | 'prepaid'>('credit')
  const [cardNickname, setCardNickname] = useState('')
  const [cardIssuer, setCardIssuer] = useState('')
  const [cardNetwork, setCardNetwork] = useState<'visa' | 'mastercard' | 'rupay' | 'amex' | 'other'>('visa')
  const [cardLinkedAccountId, setCardLinkedAccountId] = useState('')
  const [cardLastFour, setCardLastFour] = useState('')
  const [cardExpiryMonth, setCardExpiryMonth] = useState('')
  const [cardExpiryYear, setCardExpiryYear] = useState('')
  const [cardLimit, setCardLimit] = useState('')
  const [cardOutstanding, setCardOutstanding] = useState('0')
  const [cardPaymentDue, setCardPaymentDue] = useState('')
  const [cardUrl, setCardUrl] = useState('')
  const [cardImageUrl, setCardImageUrl] = useState('')
  const [cardMonthlyLimit, setCardMonthlyLimit] = useState('')
  const [cardRewardSummary, setCardRewardSummary] = useState('')
  const [cardPointsPer100, setCardPointsPer100] = useState('')
  const [cardPointValue, setCardPointValue] = useState('')
  const [cardRewardRules, setCardRewardRules] = useState('')
  const [analyzingUrl, setAnalyzingUrl] = useState(false)
  const [urlError, setUrlError] = useState('')
  const router = useRouter()
  const bankAccounts = accounts.filter((a) => a.type === 'bank')

  const resetCardDraft = () => {
    setEditCard(null)
    setCardKind('credit')
    setCardNickname('')
    setCardIssuer('')
    setCardNetwork('visa')
    setCardLinkedAccountId('')
    setCardLastFour('')
    setCardExpiryMonth('')
    setCardExpiryYear('')
    setCardLimit('')
    setCardOutstanding('0')
    setCardPaymentDue('')
    setCardUrl('')
    setCardImageUrl('')
    setCardMonthlyLimit('')
    setCardRewardSummary('')
    setCardPointsPer100('')
    setCardPointValue('')
    setCardRewardRules('')
    setUrlError('')
  }

  const openEditCardModal = (card: FinGrowCard) => {
    setEditCard(card)
    setCardKind(card.kind)
    setCardNickname(card.nickname)
    setCardIssuer(card.issuer)
    setCardNetwork(card.network)
    setCardLinkedAccountId(card.linkedAccountId || '')
    setCardLastFour(card.lastFour)
    setCardExpiryMonth(String(card.expiryMonth))
    setCardExpiryYear(String(card.expiryYear))
    setCardLimit((card.limitMinor / 100).toFixed(2))
    setCardOutstanding((card.outstandingMinor / 100).toFixed(2))
    setCardPaymentDue(card.paymentDueAt ? card.paymentDueAt.slice(0, 10) : '')
    setCardUrl(card.cardUrl || '')
    setCardImageUrl(card.cardImageUrl || '')
    setCardMonthlyLimit(card.monthlyLimitMinor ? (card.monthlyLimitMinor / 100).toFixed(2) : '')
    setCardRewardSummary(card.rewardRateSummary || '')
    setCardPointsPer100(card.rewardPointsPer100 != null ? String(card.rewardPointsPer100) : '')
    setCardPointValue(card.rewardPointValue != null ? String(card.rewardPointValue) : '')
    setCardRewardRules(card.rewardRules || '')
    setUrlError('')
    setOpen(true)
  }

  const handleAnalyzeCardUrl = async () => {
    const trimmed = cardUrl.trim()
    if (!trimmed) {
      setUrlError('Paste a card product URL first (e.g. SBI Cashback or ICICI Amazon Pay).')
      return
    }
    setAnalyzingUrl(true)
    setUrlError('')
    const res = await analyzeCardUrlOnBackend({
      url: trimmed,
      nickname: cardNickname.trim() || undefined,
      issuer: cardIssuer.trim() || undefined,
    })
    setAnalyzingUrl(false)
    if (res.cardImageUrl) {
      setCardImageUrl(res.cardImageUrl)
    }
    if (!res.ok || !res.analysis) {
      setUrlError(res.error || 'Could not analyze URL. You can still enter reward details manually.')
      return
    }
    if (res.analysis.nickname && !cardNickname.trim()) setCardNickname(res.analysis.nickname)
    if (res.analysis.issuer && !cardIssuer.trim()) setCardIssuer(res.analysis.issuer)
    if (res.analysis.network) setCardNetwork(res.analysis.network)
    if (res.analysis.monthlyLimitInr) setCardMonthlyLimit(String(res.analysis.monthlyLimitInr))
    if (res.analysis.rewardRateSummary) setCardRewardSummary(res.analysis.rewardRateSummary)
    if (res.analysis.rewardPointsPer100 != null) setCardPointsPer100(String(res.analysis.rewardPointsPer100))
    if (res.analysis.rewardPointValue != null) setCardPointValue(String(res.analysis.rewardPointValue))
    if (res.analysis.rewardRules) setCardRewardRules(res.analysis.rewardRules)
  }

  return (
    <>
      <div className="fg-page-title">
        <div>
          <p className="eyebrow">CARDS</p>
          <h1>All your cards, one clear view.</h1>
          <p>Click any card to flip between its front artwork, linked bank/limit, and reward rules.</p>
        </div>
        <button
          type="button"
          className="fg-primary small"
          onClick={() => {
            resetCardDraft()
            setOpen(true)
          }}
        >
          <Icon name="plus" /> Add card
        </button>
      </div>

      <section className="fg-card-grid">
        {cards.map((card) => {
          const isFlipped = flippedCardId === String(card.id)
          const effectiveLimit = card.monthlyLimitMinor || card.limitMinor
          const use = effectiveLimit
            ? Math.round((card.outstandingMinor / effectiveLimit) * 100)
            : 0
          const linkedBank = card.linkedAccountId
            ? bankAccounts.find((a) => String(a.id) === String(card.linkedAccountId))
            : null
          const rewardPer10k =
            card.rewardPointsPer100 != null && card.rewardPointValue != null
              ? Math.round(100 * card.rewardPointsPer100 * card.rewardPointValue)
              : null
          return (
            <article key={card.id}>
              <button
                type="button"
                onClick={() => setFlippedCardId(isFlipped ? null : String(card.id))}
                aria-label={`Toggle details for ${card.nickname}`}
                style={{
                  width: '100%',
                  textAlign: 'left',
                  padding: 0,
                  border: 'none',
                  background: 'transparent',
                  cursor: 'pointer',
                  display: 'block',
                }}
              >
                {!isFlipped ? (
                  <ReflectiveCard
                    className="fg-rc-card"
                    theme="light"
                    tint="#d4af37"
                    metalness={1}
                    roughness={0.18}
                    blurStrength={4}
                    grayscale={0}
                    warp={0.85}
                    warpScale={1.2}
                    shine={1.8}
                    glare={0.85}
                    bevel={3}
                    radius={14}
                    intro={false}
                    enableTilt
                    tiltStrength={10}
                  >
                    <div className="fg-rc-face">
                      <header>
                        <span>
                          {card.issuer} · {card.kind.toUpperCase()}
                        </span>
                        <b>{card.network.toUpperCase()}</b>
                      </header>
                      <strong>{card.nickname}</strong>
                      <div className="fg-rc-row">
                        <p>•••• •••• •••• {card.lastFour}</p>
                        <small>Tap to flip ↻</small>
                      </div>
                    </div>
                  </ReflectiveCard>
                ) : (
                  <ReflectiveCard
                    className="fg-rc-card"
                    theme="light"
                    tint="#d4af37"
                    metalness={1}
                    roughness={0.18}
                    blurStrength={4}
                    grayscale={0}
                    warp={0.85}
                    warpScale={1.2}
                    shine={1.8}
                    glare={0.85}
                    bevel={3}
                    radius={14}
                    intro={false}
                    enableTilt
                    tiltStrength={10}
                  >
                    <div className="fg-rc-face">
                      <header>
                        <span>{card.nickname} · DETAILS</span>
                        <b>Tap to flip ↻</b>
                      </header>
                      {card.kind === 'debit' ? (
                        <div className="fg-rc-back-line">
                          LINKED BANK ACCOUNT
                          <br />
                          {linkedBank
                            ? `${linkedBank.name} (${linkedBank.institution}${linkedBank.lastFour ? ` ••${linkedBank.lastFour}` : ''})`
                            : 'No bank account linked'}
                        </div>
                      ) : (
                        <div className="fg-rc-back-line">
                          REWARD RATE &amp; CALCULATION
                          <br />
                          {card.rewardRateSummary || 'Standard rewards'}
                          {rewardPer10k != null && (
                            <>
                              <br />
                              ₹10,000 spend ≈ ₹{rewardPer10k.toLocaleString('en-IN')} value (
                              {card.rewardPointsPer100} pts/₹100 @ ₹{card.rewardPointValue})
                            </>
                          )}
                        </div>
                      )}
                      {card.rewardRules && (
                        <div className="fg-rc-back-note">
                          {card.rewardRules.slice(0, 140)}
                          {card.rewardRules.length > 140 ? '…' : ''}
                        </div>
                      )}
                    </div>
                  </ReflectiveCard>
                )}
              </button>
              <div className="fg-card-meta">
                <span>
                  <small>{card.kind === 'debit' ? 'LINKED BANK' : 'OUTSTANDING'}</small>
                  <b>
                    {card.kind === 'debit'
                      ? linkedBank?.institution || 'Not linked'
                      : money(card.outstandingMinor)}
                  </b>
                </span>
                <span>
                  <small>EXPIRES</small>
                  <b>
                    {String(card.expiryMonth).padStart(2, '0')}/{String(card.expiryYear).slice(-2)}
                  </b>
                </span>
                {card.kind !== 'debit' && (
                  <>
                    <i>
                      <em style={{ width: `${Math.min(use, 100)}%` }} />
                    </i>
                    <small>
                      {use}% of {money(card.limitMinor)} limit
                      {card.monthlyLimitMinor ? ` · Monthly cap ${money(card.monthlyLimitMinor)}` : ''}
                    </small>
                  </>
                )}
                {card.paymentDueAt && card.outstandingMinor > 0 && (
                  <small>Payment due {new Date(card.paymentDueAt).toLocaleDateString()}</small>
                )}
                <div style={{ marginTop: '8px', display: 'flex', justifyContent: 'flex-end' }}>
                  <button
                    type="button"
                    className="fg-ghost-btn"
                    onClick={() => openEditCardModal(card)}
                  >
                    Edit card
                  </button>
                </div>
              </div>
            </article>
          )
        })}
        {!cards.length && (
          <Empty
            icon="card"
            title="No cards added"
            text="Store issuer details, linked bank account, monthly limits, reward rules, and the last four digits—never a CVV or full number."
          />
        )}
      </section>
      {open && (
        <Modal
          eyebrow="SAFE CARD SETUP"
          title={editCard ? `Edit ${editCard.nickname}` : 'Add card'}
          onClose={() => {
            setOpen(false)
            setEditCard(null)
          }}
        >
          <ActionForm
            action={editCard ? updateCardAction : createCardAction}
            onDone={() => {
              setOpen(false)
              setEditCard(null)
              router.refresh()
            }}
            submitLabel={editCard ? 'Save changes' : 'Validate and save'}
          >
            <input type="hidden" name="profile" value={String(profile)} />
            {editCard && <input type="hidden" name="cardId" value={String(editCard.id)} />}
            <input type="hidden" name="cardImageUrl" value={cardImageUrl} />
            <div className="fg-form-grid">
              <label>
                <span>TYPE</span>
                <select
                  name="kind"
                  value={cardKind}
                  onChange={(e) => setCardKind(e.target.value as 'credit' | 'debit' | 'prepaid')}
                >
                  <option value="credit">Credit</option>
                  <option value="debit">Debit</option>
                  <option value="prepaid">Prepaid</option>
                </select>
              </label>
              <label>
                <span>NETWORK</span>
                <select
                  name="network"
                  value={cardNetwork}
                  onChange={(e) =>
                    setCardNetwork(e.target.value as 'visa' | 'mastercard' | 'rupay' | 'amex' | 'other')
                  }
                >
                  <option value="visa">Visa</option>
                  <option value="mastercard">Mastercard</option>
                  <option value="rupay">RuPay</option>
                  <option value="amex">Amex</option>
                </select>
              </label>
            </div>

            {cardKind === 'credit' && (
              <div style={{ marginBottom: '10px' }}>
                <label htmlFor="fg-card-url">
                  <span>CARD PRODUCT URL (OPTIONAL — AI AUTO-ANALYZE)</span>
                </label>
                <div style={{ display: 'flex', gap: '8px', marginTop: '6px' }}>
                  <input
                    id="fg-card-url"
                    name="cardUrl"
                    type="url"
                    value={cardUrl}
                    onChange={(e) => setCardUrl(e.target.value)}
                    placeholder="https://www.sbicard.com/.../cashback-sbi-card.page"
                  />
                  <button
                    type="button"
                    className="fg-secondary small"
                    disabled={analyzingUrl}
                    onClick={() => void handleAnalyzeCardUrl()}
                  >
                    {analyzingUrl ? 'Analyzing…' : 'Analyze URL'}
                  </button>
                </div>
                {urlError && (
                  <small className="fg-error" style={{ display: 'block', marginTop: '6px' }}>
                    {urlError}
                  </small>
                )}
                {cardImageUrl && (
                  <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginTop: '8px' }}>
                    <img
                      src={cardImageUrl}
                      alt="Card preview"
                      style={{ width: '64px', height: '40px', objectFit: 'cover', borderRadius: '6px' }}
                    />
                    <small className="fg-muted">Card artwork detected from product page</small>
                  </div>
                )}
              </div>
            )}

            <label>
              <span>CARD NAME</span>
              <input
                name="nickname"
                value={cardNickname}
                onChange={(e) => setCardNickname(e.target.value)}
                placeholder="e.g. SBI Cashback / Amazon Pay ICICI"
                required
              />
            </label>
            <label>
              <span>ISSUER</span>
              <input
                name="issuer"
                value={cardIssuer}
                onChange={(e) => setCardIssuer(e.target.value)}
                placeholder="e.g. SBI Card, ICICI Bank, HDFC Bank"
                required
              />
            </label>

            {cardKind === 'debit' && (
              <label>
                <span>LINKED BANK ACCOUNT</span>
                <select
                  name="linkedAccountId"
                  value={cardLinkedAccountId}
                  onChange={(e) => setCardLinkedAccountId(e.target.value)}
                >
                  <option value="">Select bank account (optional)</option>
                  {bankAccounts.map((acc) => (
                    <option key={acc.id} value={String(acc.id)}>
                      {acc.name} — {acc.institution}
                      {acc.lastFour ? ` (••${acc.lastFour})` : ''}
                    </option>
                  ))}
                </select>
              </label>
            )}

            <div className="fg-form-grid three">
              <label>
                <span>LAST 4</span>
                <input
                  name="lastFour"
                  inputMode="numeric"
                  pattern="[0-9]{4}"
                  maxLength={4}
                  value={cardLastFour}
                  onChange={(e) => setCardLastFour(e.target.value)}
                  required
                />
              </label>
              <label>
                <span>MONTH</span>
                <input
                  name="expiryMonth"
                  inputMode="numeric"
                  value={cardExpiryMonth}
                  onChange={(e) => setCardExpiryMonth(e.target.value)}
                  required
                />
              </label>
              <label>
                <span>YEAR</span>
                <input
                  name="expiryYear"
                  inputMode="numeric"
                  value={cardExpiryYear}
                  onChange={(e) => setCardExpiryYear(e.target.value)}
                  required
                />
              </label>
            </div>

            {cardKind === 'credit' ? (
              <>
                <div className="fg-form-grid">
                  <label>
                    <span>TOTAL CREDIT LIMIT</span>
                    <input
                      name="limit"
                      inputMode="decimal"
                      pattern="[0-9]+([.][0-9]{1,2})?"
                      value={cardLimit}
                      onChange={(e) => setCardLimit(e.target.value)}
                      required
                    />
                  </label>
                  <label>
                    <span>MONTHLY SPEND LIMIT (OPTIONAL)</span>
                    <input
                      name="monthlyLimit"
                      inputMode="decimal"
                      pattern="[0-9]+([.][0-9]{1,2})?"
                      value={cardMonthlyLimit}
                      onChange={(e) => setCardMonthlyLimit(e.target.value)}
                      placeholder="e.g. 50000"
                    />
                  </label>
                </div>
                <div className="fg-form-grid">
                  <label>
                    <span>OUTSTANDING</span>
                    <input
                      name="outstanding"
                      inputMode="decimal"
                      pattern="[0-9]+([.][0-9]{1,2})?"
                      value={cardOutstanding}
                      onChange={(e) => setCardOutstanding(e.target.value)}
                    />
                  </label>
                  <label>
                    <span>PAYMENT DUE</span>
                    <input
                      name="paymentDueAt"
                      type="date"
                      value={cardPaymentDue}
                      onChange={(e) => setCardPaymentDue(e.target.value)}
                    />
                  </label>
                </div>
                <label>
                  <span>REWARD / CASHBACK SUMMARY</span>
                  <input
                    name="rewardRateSummary"
                    value={cardRewardSummary}
                    onChange={(e) => setCardRewardSummary(e.target.value)}
                    placeholder="e.g. 5% cashback online (cap ₹5,000/mo), 1% offline"
                  />
                </label>
                <div className="fg-form-grid">
                  <label>
                    <span>POINTS / CASHBACK PER ₹100</span>
                    <input
                      name="rewardPointsPer100"
                      type="number"
                      step="0.01"
                      min="0"
                      value={cardPointsPer100}
                      onChange={(e) => setCardPointsPer100(e.target.value)}
                      placeholder="e.g. 5"
                    />
                  </label>
                  <label>
                    <span>VALUE PER POINT (₹)</span>
                    <input
                      name="rewardPointValue"
                      type="number"
                      step="0.01"
                      min="0"
                      value={cardPointValue}
                      onChange={(e) => setCardPointValue(e.target.value)}
                      placeholder="e.g. 1.00 or 0.25"
                    />
                  </label>
                </div>
                <label>
                  <span>REWARD CALCULATION RULES</span>
                  <textarea
                    name="rewardRules"
                    rows={2}
                    value={cardRewardRules}
                    onChange={(e) => setCardRewardRules(e.target.value)}
                    placeholder="How points/cashback are calculated, exclusions, and monthly caps"
                  />
                </label>
              </>
            ) : (
              <label>
                <span>DAILY SPEND / ATM LIMIT (OPTIONAL)</span>
                <input
                  name="limit"
                  inputMode="decimal"
                  pattern="[0-9]+([.][0-9]{1,2})?"
                  defaultValue="50000"
                />
              </label>
            )}

            <small className="fg-form-note">
              FinGrow stores issuer details and the last four digits only. Never enter a full card
              number or CVV.
            </small>
          </ActionForm>
        </Modal>
      )}
    </>
  )
}

function GrowPage({
  profile,
  plans,
  accounts = [],
  holdings = [],
  goalBuckets = [],
  assessment,
}: {
  profile: string | number
  plans: FinGrowPlan[]
  accounts?: FinGrowAccount[]
  holdings?: FinGrowInvestmentHolding[]
  goalBuckets?: Array<Record<string, any>>
  assessment?: PortfolioAssessment
}) {
  const [open, setOpen] = useState(false)
  const [valuationOpen, setValuationOpen] = useState(false)
  const [goalBucketOpen, setGoalBucketOpen] = useState(false)
  const router = useRouter()
  const plan = plans[0]
  const projection = useMemo(() => {
    if (!plan) return null
    const years = plan.retirementAge - plan.currentAge
    const months = years * 12
    const rate = plan.annualReturnRate / 100 / 12
    const current = plan.currentInvestmentMinor / 100
    const contribution = plan.monthlyInvestmentMinor / 100
    const corpus =
      current * Math.pow(1 + rate, months) +
      (rate ? contribution * ((Math.pow(1 + rate, months) - 1) / rate) : contribution * months)
    const futureAnnualExpense =
      (plan.monthlyExpenseMinor / 100) * 12 * Math.pow(1 + plan.inflationRate / 100, years)
    const target = futureAnnualExpense / (plan.withdrawalRate / 100)
    return { years, corpus, target, funded: target ? Math.min(100, (corpus / target) * 100) : 0 }
  }, [plan])
  return (
    <>
      <div className="fg-page-title">
        <div>
          <p className="eyebrow">LONG-TERM PLANNING &amp; VALUATIONS</p>
          <h1>Freedom plan</h1>
          <p>Track investment valuations, flow-adjusted returns, and retirement goals.</p>
        </div>
        <div style={{ display: 'flex', gap: '8px' }}>
          <button className="fg-secondary small" onClick={() => setValuationOpen(true)}>
            <Icon name="plus" /> Record valuation
          </button>
          <button className="fg-primary small" onClick={() => setOpen(true)}>
            <Icon name="plus" /> {plan ? 'Update assumptions' : 'Create freedom plan'}
          </button>
        </div>
      </div>

      <section className="fg-plan-metrics" style={{ marginBottom: '24px' }}>
        <article>
          <span style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <Icon name="trend" size={14} /> Flow-Adjusted 90D Return
          </span>
          <b
            style={{
              color: assessment?.components.investmentReturn.available
                ? 'var(--health-dark, #2e6f40)'
                : 'inherit',
            }}
          >
            {assessment?.components.investmentReturn.available
              ? `${assessment.components.investmentReturn.details?.return90Day !== undefined ? (assessment.components.investmentReturn.details.return90Day >= 0 ? '+' : '') + (assessment.components.investmentReturn.details.return90Day * 100).toFixed(1) + '%' : '—'}`
              : 'No valuation history'}
          </b>
          <small style={{ color: 'var(--text-sub, #a1a1aa)' }}>
            {assessment?.components.investmentReturn.earned ?? 0} / 12 health points
          </small>
        </article>
        <article>
          <span style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <Icon name="shield" size={14} /> 90D High Drawdown
          </span>
          <b>
            {assessment?.components.investmentDrawdown.available
              ? `${assessment.components.investmentDrawdown.details?.drawdown !== undefined ? (assessment.components.investmentDrawdown.details.drawdown * 100).toFixed(1) + '%' : '0.0%'}`
              : '0.0%'}
          </b>
          <small style={{ color: 'var(--text-sub, #a1a1aa)' }}>
            {assessment?.components.investmentDrawdown.earned ?? 0} / 8 health points
          </small>
        </article>
        <article>
          <span style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
            <Icon name="cloud" size={14} /> Market Pricing Source
          </span>
          <b>Twelve Data &amp; User Records</b>
          <small style={{ color: 'var(--text-sub, #a1a1aa)' }}>
            15-min cached quotes &amp; dated valuations
          </small>
        </article>
      </section>
      {plan && projection ? (
        <>
          <section className="fg-plan-hero">
            <div>
              <span>FINANCIAL FREEDOM PROJECTION</span>
              <h2>{projection.years} years to your chosen retirement age</h2>
              <strong>{money(Math.round(projection.target * 100))}</strong>
              <p>Estimated target using your expenses, inflation and withdrawal rate.</p>
            </div>
            <aside>
              <span>Trajectory funded</span>
              <b>{Math.round(projection.funded)}%</b>
              <i>
                <em style={{ width: `${projection.funded}%` }} />
              </i>
              <small>
                {money(Math.max(0, Math.round((projection.target - projection.corpus) * 100)))}{' '}
                projected gap
              </small>
            </aside>
          </section>
          <section className="fg-plan-metrics">
            <article>
              <span>Current investments</span>
              <b>{money(plan.currentInvestmentMinor)}</b>
            </article>
            <article>
              <span>Monthly contribution</span>
              <b>{money(plan.monthlyInvestmentMinor)}</b>
            </article>
            <article>
              <span>Future annual expense</span>
              <b>
                {money(
                  Math.round(
                    plan.monthlyExpenseMinor *
                      12 *
                      Math.pow(1 + plan.inflationRate / 100, projection.years),
                  ),
                )}
              </b>
            </article>
          </section>
        </>
      ) : (
        <div className="fg-grow-empty-showcase">
          <div className="fg-grow-empty-banner">
            <div className="fg-grow-empty-banner-content">
              <span className="fg-grow-badge">RETIREMENT &amp; WEALTH COMPOUNDING</span>
              <h2>Design your path to financial freedom.</h2>
              <p>
                Calculate your retirement corpus, inflation-adjusted monthly expenses, and
                personalized milestone trajectory with complete local privacy.
              </p>
              <button className="fg-primary" onClick={() => setOpen(true)}>
                <Icon name="plus" /> Create your freedom plan
              </button>
            </div>
            <div className="fg-grow-empty-banner-visual" aria-hidden="true">
              <svg width="190" height="150" viewBox="0 0 190 150" fill="none">
                <circle cx="95" cy="75" r="60" fill="url(#growVisGrad1)" opacity="0.15" />
                <circle cx="95" cy="75" r="42" fill="url(#growVisGrad2)" opacity="0.3" />
                <path
                  d="M45 105C65 100 80 85 95 65C110 45 125 40 145 35"
                  stroke="#e2c058"
                  strokeWidth="4"
                  strokeLinecap="round"
                />
                <circle cx="145" cy="35" r="6" fill="#3b82f6" stroke="#e2c058" strokeWidth="3" />
                <path
                  d="M45 118H145"
                  stroke="#94a3b8"
                  strokeWidth="1.5"
                  strokeDasharray="4 4"
                  opacity="0.4"
                />
                <defs>
                  <radialGradient id="growVisGrad1" cx="50%" cy="50%" r="50%">
                    <stop stopColor="#3b82f6" />
                    <stop offset="100%" stopColor="#1e40af" stopOpacity="0" />
                  </radialGradient>
                  <radialGradient id="growVisGrad2" cx="50%" cy="50%" r="50%">
                    <stop stopColor="#e2c058" />
                    <stop offset="100%" stopColor="#3b82f6" stopOpacity="0" />
                  </radialGradient>
                </defs>
              </svg>
            </div>
          </div>

          <div className="fg-grow-pillars">
            <div className="fg-grow-pillar-card">
              <div className="fg-grow-pillar-icon target">
                <Icon name="trend" size={20} />
              </div>
              <span className="fg-grow-pillar-tag">Goal-oriented</span>
              <h3>Target Corpus Projection</h3>
              <p>
                Calculates the exact future net worth needed to sustain your monthly expenses
                indefinitely without depleting principal.
              </p>
            </div>

            <div className="fg-grow-pillar-card">
              <div className="fg-grow-pillar-icon compound">
                <Icon name="bolt" size={20} />
              </div>
              <span className="fg-grow-pillar-tag">Compound curve</span>
              <h3>Monthly Trajectory</h3>
              <p>
                Simulates compounding equity contributions across your working years with realistic
                annualized return modeling.
              </p>
            </div>

            <div className="fg-grow-pillar-card">
              <div className="fg-grow-pillar-icon inflation">
                <Icon name="shield" size={20} />
              </div>
              <span className="fg-grow-pillar-tag">Inflation-safe</span>
              <h3>Safe Withdrawal Rate</h3>
              <p>
                Protects against purchasing-power erosion and long-term inflation with conservative
                distribution benchmarks.
              </p>
            </div>
          </div>
        </div>
      )}

      <section className="fg-panel" style={{ padding: '18px', marginTop: '18px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '10px', marginBottom: '12px' }}>
          <div>
            <p className="eyebrow" style={{ margin: '0 0 2px' }}>GOAL-LINKED BUCKETS</p>
            <h2 style={{ margin: 0 }}>Track goals against live accounts &amp; holdings</h2>
          </div>
          <button type="button" className="fg-primary small" onClick={() => setGoalBucketOpen(true)}>
            <Icon name="plus" size={13} /> Link goal bucket
          </button>
        </div>
        {goalBuckets.length ? (
          <div style={{ display: 'grid', gap: '12px' }}>
            {goalBuckets.map((g) => {
              const acc = g.linkedAccountId ? accounts.find((a) => String(a.id) === String(g.linkedAccountId)) : null
              const h = g.linkedHoldingId ? holdings.find((item) => String(item.id) === String(g.linkedHoldingId)) : null
              const currentMinor =
                (acc ? acc.balanceMinor : 0) +
                (h ? Math.round(h.quantity * h.currentPriceMinor) : 0)
              const targetMinor = Number(g.targetMinor || 1)
              const pct = Math.min(100, Math.round((currentMinor / targetMinor) * 100))
              return (
                <div key={String(g.id)} style={{ padding: '12px', borderRadius: '12px', background: 'rgba(248, 250, 252, 0.9)', border: '1px solid rgba(15, 23, 42, 0.06)' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '6px' }}>
                    <div>
                      <b>{String(g.title)}</b>
                      <small className="fg-muted" style={{ display: 'block' }}>
                        {acc ? `Account: ${acc.name}` : ''}{acc && h ? ' · ' : ''}{h ? `Holding: ${h.symbol}` : ''}
                      </small>
                    </div>
                    <span className="fg-pill-neutral">
                      {money(currentMinor)} / {money(targetMinor)} ({pct}%)
                    </span>
                  </div>
                  <div style={{ height: '7px', borderRadius: '999px', background: '#27272a', overflow: 'hidden' }}>
                    <div style={{ width: `${pct}%`, height: '100%', background: pct >= 100 ? '#16a34a' : '#2563eb' }} />
                  </div>
                </div>
              )
            })}
          </div>
        ) : (
          <p className="fg-muted" style={{ margin: 0 }}>
            Link an Emergency Fund, Home Downpayment, or Vacation goal directly to a savings account or mutual fund holding.
          </p>
        )}
      </section>

      {goalBucketOpen && (
        <Modal eyebrow="GOAL BUCKET" title="Link goal to account or holding" onClose={() => setGoalBucketOpen(false)}>
          <ActionForm
            action={linkGoalBucketAction}
            onDone={() => {
              setGoalBucketOpen(false)
              router.refresh()
            }}
            submitLabel="Save goal bucket"
          >
            <input type="hidden" name="profile" value={String(profile)} />
            <label>
              <span>GOAL NAME</span>
              <input name="title" placeholder="e.g. Emergency Fund / Home Downpayment" required />
            </label>
            <label>
              <span>TARGET AMOUNT (₹)</span>
              <input name="targetAmount" type="number" step="100" min="100" placeholder="e.g. 500000" required />
            </label>
            <label>
              <span>LINK ACCOUNT (OPTIONAL)</span>
              <select name="linkedAccountId" defaultValue="">
                <option value="">None</option>
                {accounts.map((acc) => (
                  <option key={acc.id} value={String(acc.id)}>
                    {acc.name} ({money(acc.balanceMinor)})
                  </option>
                ))}
              </select>
            </label>
            <label>
              <span>LINK INVESTMENT HOLDING (OPTIONAL)</span>
              <select name="linkedHoldingId" defaultValue="">
                <option value="">None</option>
                {holdings.map((h) => (
                  <option key={h.id} value={String(h.id)}>
                    {h.name || h.symbol} ({money(Math.round(h.quantity * h.currentPriceMinor))})
                  </option>
                ))}
              </select>
            </label>
          </ActionForm>
        </Modal>
      )}

      {open && (
        <Modal
          eyebrow="PLAN ASSUMPTIONS"
          title={plan ? 'Update freedom plan' : 'Create freedom plan'}
          onClose={() => setOpen(false)}
        >
          <ActionForm
            action={createFinancialPlanAction}
            onDone={() => setOpen(false)}
            submitLabel={plan ? 'Update projection' : 'Calculate and save'}
          >
            <input type="hidden" name="profile" value={String(profile)} />
            {plan && <input type="hidden" name="planId" value={String(plan.id)} />}
            <label>
              <span>PLAN NAME</span>
              <input
                name="name"
                placeholder="My freedom plan"
                defaultValue={plan?.name || 'My freedom plan'}
                required
              />
            </label>
            <div className="fg-form-grid">
              <label>
                <span>CURRENT AGE</span>
                <input
                  name="currentAge"
                  type="number"
                  min="18"
                  max="99"
                  inputMode="numeric"
                  placeholder="e.g. 28"
                  defaultValue={plan?.currentAge || 28}
                  required
                />
              </label>
              <label>
                <span>RETIREMENT AGE</span>
                <input
                  name="retirementAge"
                  type="number"
                  min="25"
                  max="100"
                  inputMode="numeric"
                  placeholder="e.g. 55"
                  defaultValue={plan?.retirementAge || 55}
                  required
                />
              </label>
            </div>
            <label>
              <span>CURRENT INVESTMENT AMOUNT (₹)</span>
              <input
                name="currentInvestment"
                type="number"
                step="any"
                min="0"
                inputMode="decimal"
                placeholder="₹ e.g. 5,00,000"
                defaultValue={plan ? plan.currentInvestmentMinor / 100 : undefined}
                required
              />
            </label>
            <div className="fg-form-grid">
              <label>
                <span>MONTHLY INVESTMENT (₹)</span>
                <input
                  name="monthlyInvestment"
                  type="number"
                  step="any"
                  min="0"
                  inputMode="decimal"
                  placeholder="₹ e.g. 25,000"
                  defaultValue={plan ? plan.monthlyInvestmentMinor / 100 : undefined}
                  required
                />
              </label>
              <label>
                <span>MONTHLY EXPENSES (₹)</span>
                <input
                  name="monthlyExpense"
                  type="number"
                  step="any"
                  min="0"
                  inputMode="decimal"
                  placeholder="₹ e.g. 50,000"
                  defaultValue={plan ? plan.monthlyExpenseMinor / 100 : undefined}
                  required
                />
              </label>
            </div>
            <div className="fg-form-grid three">
              <label>
                <span>RETURN %</span>
                <input
                  name="annualReturnRate"
                  type="number"
                  step="0.1"
                  min="1"
                  max="50"
                  inputMode="decimal"
                  placeholder="e.g. 12"
                  defaultValue={plan?.annualReturnRate || 12}
                  required
                />
              </label>
              <label>
                <span>INFLATION %</span>
                <input
                  name="inflationRate"
                  type="number"
                  step="0.1"
                  min="0"
                  max="30"
                  inputMode="decimal"
                  placeholder="e.g. 6"
                  defaultValue={plan?.inflationRate || 6}
                  required
                />
              </label>
              <label>
                <span>WITHDRAWAL %</span>
                <input
                  name="withdrawalRate"
                  type="number"
                  step="0.1"
                  min="1"
                  max="20"
                  inputMode="decimal"
                  placeholder="e.g. 4"
                  defaultValue={plan?.withdrawalRate || 4}
                  required
                />
              </label>
            </div>
          </ActionForm>
        </Modal>
      )}
      <ValuationModal
        open={valuationOpen}
        onClose={() => setValuationOpen(false)}
        profile={profile}
        accounts={accounts}
      />
    </>
  )
}

function DocumentsPage({
  reviewId, onReady,
  profile,
  documents,
  desktop,
}: {
  reviewId?: string
  onReady: (notice: FinGrowNotification) => void
  profile: string | number
  documents: FinGrowDocument[]
  desktop: boolean
}) {
  const [open, setOpen] = useState(false)
  const [previewDoc, setPreviewDoc] = useState<FinGrowDocument | null>(null)
  const [previewUrl, setPreviewUrl] = useState('')
  const [previewError, setPreviewError] = useState('')
  const [deleteTarget, setDeleteTarget] = useState<FinGrowDocument | null>(null)
  type PendingDocUpdate = {
    id: string
    title: string
    detectedKind: string
    modelUsed: string
    createdAt: string
    accounts: Array<Record<string, any>>
    transactions: Array<Record<string, any>>
    holdings: Array<Record<string, any>>
    investmentTransactions: Array<Record<string, any>>
    selectedAccounts: boolean[]
    selectedTransactions: boolean[]
    selectedHoldings: boolean[]
  }
  const updatesStorageKey = `fingrow:doc_updates:${String(profile || 'default')}`
  const [pendingUpdates, setPendingUpdates] = useState<PendingDocUpdate[]>(() =>
    desktopStore.getPrivateUiCache<PendingDocUpdate[]>(updatesStorageKey) ?? [],
  )
  const migratingDocReviews = useRef(false)
  useEffect(() => {
    if (!desktopStore.isUnlocked() || migratingDocReviews.current) return
    try {
      const legacy = localStorage.getItem(updatesStorageKey)
      if (!legacy) return
      const items = JSON.parse(legacy) as PendingDocUpdate[]
      if (!Array.isArray(items)) return
      if (items.length && !documents.some((doc) => items.some((item) => item.id === String(doc.id)))) return
      const restored = [...pendingUpdates, ...items.filter((item) =>
        documents.some((doc) => String(doc.id) === item.id) &&
        !pendingUpdates.some((saved) => saved.id === item.id))]
      migratingDocReviews.current = true
      void desktopStore.setPrivateUiCache(updatesStorageKey, restored).then(() => {
        localStorage.removeItem(updatesStorageKey)
        setPendingUpdates(restored)
      }).catch(() => { migratingDocReviews.current = false })
    } catch {}
  }, [updatesStorageKey, documents, pendingUpdates])
  const savePendingUpdates = async (next: PendingDocUpdate[]) => {
    try {
      await desktopStore.setPrivateUiCache(updatesStorageKey, next)
      setPendingUpdates(next)
      return true
    } catch {
      showToast('Could not save the document review.')
      return false
    }
  }
  const [reviewModal, setReviewModal] = useState<PendingDocUpdate | null>(null)
  useEffect(() => {
    if (reviewId) setReviewModal(pendingUpdates.find((update) => update.id === reviewId) ?? null)
  }, [reviewId, pendingUpdates])

  const [applyingReview, setApplyingReview] = useState(false)
  const [selectedCategory, setSelectedCategory] = useState<string | null>(null)
  const [activityTab, setActivityTab] = useState<'recent' | 'updates' | 'expiring'>('recent')
  const [toastMessage, setToastMessage] = useState<string | null>(null)
  const [pinnedIds, setPinnedIds] = useState<Set<string>>(() => {
    if (typeof window !== 'undefined') {
      try {
        const raw = localStorage.getItem('fingrow:pinned_docs')
        if (raw) return new Set(JSON.parse(raw))
      } catch {}
    }
    return new Set()
  })
  const [actionPending, startTransition] = useTransition()
  const [isOnline, setIsOnline] = useState(() =>
    typeof navigator !== 'undefined' ? navigator.onLine : true,
  )
  const router = useRouter()

  useEffect(() => {
    const syncStatus = () =>
      setIsOnline(typeof navigator !== 'undefined' ? navigator.onLine : true)
    syncStatus()
    window.addEventListener('online', syncStatus)
    window.addEventListener('offline', syncStatus)
    return () => {
      window.removeEventListener('online', syncStatus)
      window.removeEventListener('offline', syncStatus)
    }
  }, [])

  const togglePin = (docId: string | number) => {
    const idStr = String(docId)
    const next = new Set(pinnedIds)
    const isNowPinned = !next.has(idStr)
    if (isNowPinned) next.add(idStr)
    else next.delete(idStr)
    setPinnedIds(next)
    if (typeof window !== 'undefined') {
      localStorage.setItem('fingrow:pinned_docs', JSON.stringify(Array.from(next)))
    }
    startTransition(async () => {
      await toggleDocumentOfflinePinAction(docId, isNowPinned)
      showToast(isNowPinned ? 'Document pinned for offline use.' : 'Offline pin removed.')
    })
  }

  const showToast = (msg: string) => {
    setToastMessage(msg)
    window.setTimeout(() => setToastMessage(null), 3000)
  }

  const insuranceDocs = documents.filter((doc) => doc.category.toLowerCase().includes('insurance'))
  const statementDocs = documents.filter((doc) => doc.category.toLowerCase().includes('statement'))
  const investmentDocs = documents.filter((doc) =>
    doc.category.toLowerCase().includes('investment'),
  )
  const receiptDocs = documents.filter((doc) => doc.category.toLowerCase().includes('receipt'))

  const renewalCutoff = Date.now() + 60 * 86400000
  const expiringDocs = documents.filter((document) => {
    if (!document.renewalAt) return false
    const renewalAt = new Date(document.renewalAt).getTime()
    return renewalAt >= Date.now() - 90 * 86400000 && renewalAt <= renewalCutoff
  })

  const displayDocs = useMemo(() => {
    let list = [...documents]
    if (selectedCategory) {
      list = list.filter((document) => document.category.toLowerCase().includes(selectedCategory))
    }
    if (activityTab === 'expiring') {
      return list.filter((document) => expiringDocs.some((item) => item.id === document.id))
    }
    if (activityTab === 'updates') {
      return list.filter((document) => document.category.toLowerCase().includes('statement'))
    }
    return list
  }, [documents, selectedCategory, activityTab, expiringDocs])

  const handleDelete = (doc: FinGrowDocument) => setDeleteTarget(doc)

  const confirmDelete = () => {
    if (!deleteTarget) return
    startTransition(async () => {
      const result = await deleteDocumentAction(deleteTarget.id)
      if (!result.ok) return showToast(result.error || 'Unable to delete this document.')
      setDeleteTarget(null)
      showToast('Document deleted.')
      router.refresh()
    })
  }

  const handleDownload = (doc: FinGrowDocument) => {
    if (typeof navigator !== 'undefined' && !navigator.onLine && !pinnedIds.has(String(doc.id))) {
      showToast('This document needs an online connection for its first download.')
      return
    }
    startTransition(async () => {
      const result = await getDocumentAccessAction(doc.id, 'download')
      if (!result.ok || !result.downloadUrl) {
        return showToast(result.error || 'Unable to download this document.')
      }
      const link = document.createElement('a')
      link.href = result.downloadUrl
      link.download = result.fileName || doc.fileName || doc.title
      link.rel = 'noopener'
      document.body.appendChild(link)
      link.click()
      link.remove()
      showToast(`Downloading ${result.fileName || doc.title}.`)
    })
  }

  const handlePreview = (doc: FinGrowDocument) => {
    if (typeof navigator !== 'undefined' && !navigator.onLine && !pinnedIds.has(String(doc.id))) {
      showToast('This document needs an online connection for its first download.')
      return
    }
    setPreviewDoc(doc)
    setPreviewUrl('')
    setPreviewError('')
    startTransition(async () => {
      const result = await getDocumentAccessAction(doc.id, 'preview')
      if (!result.ok || !result.previewUrl) {
        return setPreviewError(result.error || 'Unable to preview this document.')
      }
      setPreviewUrl(result.previewUrl)
    })
  }

  return (
    <>
      {toastMessage && (
        <div className="fg-toast" role="status" aria-live="polite">
          {toastMessage}
        </div>
      )}

      <div className="fg-doc-hero">
        <div className="fg-doc-hero-content">
          <p className="eyebrow">
            <span className="fg-eyebrow-badge">DOCUMENT LIBRARY</span>
          </p>
          <h1>
            Your financial <b className="fg-text-blue">documents.</b>
          </h1>
          <p className="fg-doc-hero-desc">
            Policies, statements and scanned receipts — all in one secure place.
          </p>

          <div className="fg-doc-chips">
            <div className="fg-doc-chip">
              <span className="fg-chip-icon">
                <Icon name="shield" size={16} />
              </span>
              <div>
                <b>Auto-sync to Overview</b>
                <small>Update insights from your files</small>
              </div>
            </div>
            <div className="fg-doc-chip">
              <span className="fg-chip-icon">
                <Icon name="calendar" size={16} />
              </span>
              <div>
                <b>Smart Reminders</b>
                <small>Renewals, expiries &amp; due dates</small>
              </div>
            </div>
            <div className="fg-doc-chip">
              <span className="fg-chip-icon">
                <Icon name="bolt" size={16} />
              </span>
              <div>
                <b>All Documents in One Vault</b>
                <small>Insurance, investments, receipts &amp; more</small>
              </div>
            </div>
          </div>
        </div>

        <div className="fg-doc-hero-action">
          <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
            <button
              type="button"
              className="fg-primary small"
              disabled={!isOnline}
              title={
                isOnline
                  ? 'Upload & scan a financial document'
                  : 'Offline — connect to the internet to upload and scan documents'
              }
              onClick={() => {
                if (!isOnline) {
                  showToast('Connect to the internet to upload and scan documents.')
                  return
                }
                setOpen(true)
              }}
            >
              <Icon name="plus" /> Add document
            </button>
            <button
              type="button"
              className="fg-secondary small"
              disabled={!isOnline || actionPending}
              onClick={() => {
                startTransition(async () => {
                  const res = await listProfileDocumentsOnBackend(String(profile))
                  await triggerAutoSync()
                  if (res.ok) {
                    showToast(`Synced with cloud (${res.documents?.length ?? 0} encrypted files).`)
                  } else {
                    showToast(res.error || 'Cloud document check failed.')
                  }
                  router.refresh()
                })
              }}
            >
              Sync Cloud Docs
            </button>
          </div>
          {!isOnline && (
            <small className="fg-muted" style={{ display: 'block', marginTop: '6px' }}>
              Offline — connect to upload &amp; scan
            </small>
          )}

          <div className="fg-archive-art" aria-hidden="true">
            <div className="fg-archive-sheet"><i /><i /><i /></div>
            <div className="fg-archive-pocket"><span /><Icon name="lock" size={16} /></div>
          </div>
        </div>
      </div>

      <section className="fg-doc-categories">

        <button
          type="button"
          className={`fg-doc-cat-card insurance ${selectedCategory === 'insurance' ? 'selected' : ''}`}
          onClick={() => setSelectedCategory(selectedCategory === 'insurance' ? null : 'insurance')}
        >
          <div className="fg-doc-cat-top">
            <span className="fg-doc-cat-icon">
              <Icon name="shield" size={20} />
            </span>
            <span className="fg-doc-cat-arrow">
              <Icon name="arrow" size={14} />
            </span>
          </div>
          <div className="fg-doc-cat-mid">
            <h3>Insurance</h3>
            <p>{insuranceDocs.length} files</p>
          </div>
        </button>

        <button
          type="button"
          className={`fg-doc-cat-card statements ${selectedCategory === 'statement' ? 'selected' : ''}`}
          onClick={() => setSelectedCategory(selectedCategory === 'statement' ? null : 'statement')}
        >
          <div className="fg-doc-cat-top">
            <span className="fg-doc-cat-icon">
              <Icon name="file" size={20} />
            </span>
            <span className="fg-doc-cat-arrow">
              <Icon name="arrow" size={14} />
            </span>
          </div>
          <div className="fg-doc-cat-mid">
            <h3>Statements</h3>
            <p>{statementDocs.length} files</p>
          </div>
        </button>

        <button
          type="button"
          className={`fg-doc-cat-card investments ${selectedCategory === 'investment' ? 'selected' : ''}`}
          onClick={() =>
            setSelectedCategory(selectedCategory === 'investment' ? null : 'investment')
          }
        >
          <div className="fg-doc-cat-top">
            <span className="fg-doc-cat-icon">
              <Icon name="trend" size={20} />
            </span>
            <span className="fg-doc-cat-arrow">
              <Icon name="arrow" size={14} />
            </span>
          </div>
          <div className="fg-doc-cat-mid">
            <h3>Investments</h3>
            <p>{investmentDocs.length} files</p>
          </div>
        </button>

        <button
          type="button"
          className={`fg-doc-cat-card identity ${selectedCategory === 'receipt' ? 'selected' : ''}`}
          onClick={() => setSelectedCategory(selectedCategory === 'receipt' ? null : 'receipt')}
        >
          <div className="fg-doc-cat-top">
            <span className="fg-doc-cat-icon">
              <Icon name="file" size={20} />
            </span>
            <span className="fg-doc-cat-arrow">
              <Icon name="arrow" size={14} />
            </span>
          </div>
          <div className="fg-doc-cat-mid">
            <h3>Receipts</h3>
            <p>{receiptDocs.length} files</p>
          </div>
        </button>
      </section>

      <section className="fg-doc-activity-card">
        <header className="fg-doc-activity-header">
          <div className="fg-doc-activity-title">
            <div className="fg-doc-activity-icon">
              <Icon name="file" size={18} />
            </div>
            <div>
              <h2>Document Activity</h2>
              <p>Recently added and updated files</p>
            </div>
          </div>

          <div className="fg-doc-activity-filters">
            <button
              className={`fg-doc-filter-btn ${activityTab === 'recent' && !selectedCategory ? 'active' : ''}`}
              onClick={() => {
                setActivityTab('recent')
                setSelectedCategory(null)
              }}
            >
              Files
            </button>
            <button
              className={`fg-doc-filter-btn ${activityTab === 'updates' ? 'active' : ''}`}
              onClick={() => setActivityTab('updates')}
            >
              Updates {pendingUpdates.length}
            </button>
            <button
              className={`fg-doc-filter-btn ${activityTab === 'expiring' ? 'active' : ''}`}
              onClick={() => setActivityTab('expiring')}
            >
              Expiring soon {expiringDocs.length}
            </button>
          </div>
        </header>

        <div className="fg-doc-list">
          {activityTab === 'updates' ? (
            pendingUpdates.length > 0 ? (
              <div style={{ display: 'grid', gap: '12px' }}>
                {pendingUpdates.map((upd) => (
                  <div
                    key={upd.id}
                    style={{
                      padding: '16px',
                      borderRadius: '14px',
                      background: '#1c1c1f',
                      border: '1px solid #27272a',
                      display: 'grid',
                      gap: '10px',
                    }}
                  >
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: '10px' }}>
                      <div>
                        <b>{upd.title}</b>
                        <small className="fg-muted" style={{ display: 'block' }}>
                          {upd.detectedKind.toUpperCase()} · Extracted by {upd.modelUsed}
                        </small>
                      </div>
                      <span className="fg-pill-neutral">Pending review</span>
                    </div>

                    {upd.accounts.map((acc, idx) => (
                      <label
                        key={`upd-acc-${upd.id}-${idx}`}
                        htmlFor={`upd-acc-${upd.id}-${idx}`}
                        style={{ display: 'flex', alignItems: 'center', gap: '8px', flexDirection: 'row' }}
                      >
                        <input
                          id={`upd-acc-${upd.id}-${idx}`}
                          type="checkbox"
                          checked={upd.selectedAccounts[idx]}
                          onChange={(e) => {
                            const next = pendingUpdates.map((item) => {
                              if (item.id !== upd.id) return item
                              const sel = [...item.selectedAccounts]
                              sel[idx] = e.target.checked
                              return { ...item, selectedAccounts: sel }
                            })
                            savePendingUpdates(next)
                          }}
                        />
                        <span>
                          Account: <b>{acc.name}</b> ({money(Number(acc.balanceMinor) || 0)}) ·{' '}
                          <small className="fg-muted">{acc.alreadyExists ? 'Update' : 'New'}</small>
                        </span>
                      </label>
                    ))}

                    {upd.holdings.map((h, idx) => (
                      <label
                        key={`upd-hold-${upd.id}-${idx}`}
                        htmlFor={`upd-hold-${upd.id}-${idx}`}
                        style={{ display: 'flex', alignItems: 'center', gap: '8px', flexDirection: 'row' }}
                      >
                        <input
                          id={`upd-hold-${upd.id}-${idx}`}
                          type="checkbox"
                          checked={upd.selectedHoldings[idx]}
                          onChange={(e) => {
                            const next = pendingUpdates.map((item) => {
                              if (item.id !== upd.id) return item
                              const sel = [...item.selectedHoldings]
                              sel[idx] = e.target.checked
                              return { ...item, selectedHoldings: sel }
                            })
                            savePendingUpdates(next)
                          }}
                        />
                        <span>
                          Holding: <b>{h.symbol}</b> ({h.quantity} units @{' '}
                          {money(Number(h.currentPriceMinor || h.avgPriceMinor) || 0)}) ·{' '}
                          <small className="fg-muted">{h.alreadyExists ? 'Update' : 'New'}</small>
                        </span>
                      </label>
                    ))}

                    {upd.transactions.map((tx, idx) => (
                      <label
                        key={`upd-tx-${upd.id}-${idx}`}
                        htmlFor={`upd-tx-${upd.id}-${idx}`}
                        style={{ display: 'flex', alignItems: 'center', gap: '8px', flexDirection: 'row' }}
                      >
                        <input
                          id={`upd-tx-${upd.id}-${idx}`}
                          type="checkbox"
                          checked={upd.selectedTransactions[idx]}
                          onChange={(e) => {
                            const next = pendingUpdates.map((item) => {
                              if (item.id !== upd.id) return item
                              const sel = [...item.selectedTransactions]
                              sel[idx] = e.target.checked
                              return { ...item, selectedTransactions: sel }
                            })
                            savePendingUpdates(next)
                          }}
                        />
                        <span>
                          Transaction: <b>{tx.note || tx.category || 'Entry'}</b> (
                          {tx.type === 'income' ? '+' : '-'}
                          {money(Number(tx.amountMinor) || 0)}) ·{' '}
                          <small className="fg-muted">{tx.alreadyExists ? 'Existing' : 'New'}</small>
                        </span>
                      </label>
                    ))}

                    <div style={{ display: 'flex', gap: '8px', justifyContent: 'flex-end', marginTop: '4px' }}>
                      <button
                        type="button"
                        className="fg-ghost-btn"
                        onClick={() => savePendingUpdates(pendingUpdates.filter((item) => item.id !== upd.id))}
                      >
                        Discard
                      </button>
                      <button
                        type="button"
                        className="fg-primary small"
                        disabled={applyingReview}
                        onClick={async () => {
                          setApplyingReview(true)
                          const res = await applyDocumentAnalysisAction({
                            profile,
                            title: upd.title,
                            accounts: upd.accounts.filter((_, i) => upd.selectedAccounts[i]),
                            transactions: upd.transactions.filter((_, i) => upd.selectedTransactions[i]),
                            holdings: upd.holdings.filter((_, i) => upd.selectedHoldings[i]),
                            investmentTransactions: upd.investmentTransactions,
                          })
                          setApplyingReview(false)
                          if (res.ok) {
                            savePendingUpdates(pendingUpdates.filter((item) => item.id !== upd.id))
                            showToast('Confirmed and updated your portfolio!')
                            router.refresh()
                          } else {
                            showToast(res.error || 'Unable to apply selected updates.')
                          }
                        }}
                      >
                        {applyingReview ? 'Confirming…' : 'Confirm & update'}
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <div className="fg-doc-empty">
                <span className="fg-doc-empty-icon">
                  <Icon name="check" size={28} />
                </span>
                <h3>No pending AI updates</h3>
                <p>When AI extracts new holdings, accounts, or transactions from an upload, review and confirm them here.</p>
              </div>
            )
          ) : displayDocs.length > 0 ? (
            displayDocs.map((doc) => {
              const isToday = new Date(doc.createdAt).toDateString() === new Date().toDateString()
              const dateStr = isToday
                ? 'Today'
                : new Date(doc.createdAt).toLocaleDateString('en-GB', {
                    day: 'numeric',
                    month: 'short',
                  })
              const categoryLabel = doc.category[0].toUpperCase() + doc.category.slice(1)
              return (
                <div className="fg-doc-row" key={doc.id}>
                  <div className="fg-doc-file-icon">
                    <Icon name="file" size={18} />
                  </div>
                  <div className="fg-doc-info">
                    <b>{doc.title}</b>
                    <small>
                      {categoryLabel} • {formatBytes(doc.fileSize)} • Encrypted
                      {pinnedIds.has(String(doc.id)) && ' • Pinned offline'}
                    </small>
                  </div>
                  <div className="fg-doc-meta-right">
                    <span className="fg-doc-date">{dateStr}</span>
                    <div className="fg-doc-actions">
                      <button
                        className={`fg-doc-action-btn ${pinnedIds.has(String(doc.id)) ? 'pinned' : ''}`}
                        title={
                          pinnedIds.has(String(doc.id))
                            ? 'Pinned offline (click to unpin)'
                            : 'Keep available offline'
                        }
                        disabled={actionPending}
                        onClick={() => togglePin(doc.id)}
                        style={{
                          color: pinnedIds.has(String(doc.id))
                            ? 'var(--accent, #3b82f6)'
                            : undefined,
                        }}
                      >
                        <Icon name="pin" size={15} />
                      </button>
                      <button
                        className="fg-doc-action-btn"
                        title="Preview document"
                        disabled={actionPending}
                        onClick={() => handlePreview(doc)}
                      >
                        <Icon name="eye" size={15} />
                      </button>
                      <button
                        className="fg-doc-action-btn"
                        title="Download file"
                        disabled={actionPending}
                        onClick={() => handleDownload(doc)}
                      >
                        <Icon name="download" size={15} />
                      </button>
                      <button
                        className="fg-doc-action-btn"
                        title="Delete document"
                        disabled={actionPending}
                        onClick={() => handleDelete(doc)}
                      >
                        <Icon name="more" size={15} />
                      </button>
                    </div>
                  </div>
                </div>
              )
            })
          ) : (
            <div className="fg-drawer-empty">
              <span>
                <Icon name="file" size={28} />
              </span>
              <h4>No documents yet</h4>
              <p>
                Upload your first policy, statement or scanned receipt to keep your records
                organized and protected.
              </p>
              <button
                className="fg-primary small"
                style={{ marginTop: '14px' }}
                onClick={() => setOpen(true)}
              >
                <Icon name="plus" /> Upload document
              </button>
            </div>
          )}
        </div>

        {displayDocs.length > 0 && (
          <div className="fg-doc-view-all">
            <button
              onClick={() => {
                setSelectedCategory(null)
                setActivityTab('recent')
              }}
            >
              View all documents →
            </button>
          </div>
        )}
      </section>

      {open && (
        <Modal eyebrow="PRIVATE UPLOAD" title="Add document" onClose={() => setOpen(false)}>
          <ActionForm
            action={uploadFinancialDocumentAction}
            onDone={(result) => {
              setOpen(false)
              router.refresh()
              if (result?.docId && result?.docKind !== 'none') {
                showToast('Document saved! Analyzing in background with FinGrowVL…')
                const generation = desktopStore.currentUnlockGeneration()
                void runDocumentBackgroundAnalysisAction({
                  docId: String(result.docId),
                  profile,
                  title: String(result.title || 'Document'),
                  category: String(result.category || 'other'),
                  fileName: String(result.fileName || 'document'),
                  mimeType: String(result.mimeType || 'application/pdf'),
                  docKind: String(result.docKind || 'auto'),
                }).then(async (res) => {
                  if (!res.ok) {
                    showToast(res.error || 'Background analysis failed.')
                    return
                  }
                  const accs = res.accounts ?? []
                  const txs = res.transactions ?? []
                  const holds = res.holdings ?? []
                  const itxs = res.investmentTransactions ?? []
                  if (desktopStore.isUnlocked() && desktopStore.currentUnlockGeneration() === generation) {
                    const pendingBatch: PendingDocUpdate = {
                      id: String(result.docId),
                      title: String(result.title || 'Document'),
                      detectedKind: res.detectedKind || String(result.docKind || 'auto'),
                      modelUsed: res.modelUsed || 'FinGrowVL',
                      createdAt: new Date().toISOString(),
                      accounts: accs,
                      transactions: txs,
                      holdings: holds,
                      investmentTransactions: itxs,
                      selectedAccounts: accs.map((a) => !a.alreadyExists),
                      selectedTransactions: txs.map((t) => !t.alreadyExists),
                      selectedHoldings: holds.map(() => true),
                    }
                    const existing = desktopStore.getPrivateUiCache<PendingDocUpdate[]>(updatesStorageKey) ?? []
                    if (!(await savePendingUpdates([pendingBatch, ...existing.filter((item) => item.id !== pendingBatch.id)]))) return
                    onReady({ id: 'review-' + pendingBatch.id, category: 'doc', title: 'AI finished reviewing your upload',
                      description: 'Pending your review: ' + pendingBatch.title, timeAgo: 'Just now', unread: true,
                      section: 'Documents', targetId: pendingBatch.id })
                    setReviewModal(pendingBatch)
                  }
                }).catch(() => showToast('Could not save the document review.'))
              } else {
                showToast(
                  desktop
                    ? 'Document encrypted and saved.'
                    : 'Document uploaded to your private workspace.',
                )
              }
            }}
            submitLabel="Upload & analyze"
          >
            <input type="hidden" name="profile" value={String(profile)} />
            <label>
              <span>TITLE</span>
              <input name="title" placeholder="HDFC Ergo Health Policy.pdf" required />
            </label>
            <label>
              <span>CATEGORY</span>
              <select name="category">
                <option value="insurance">Insurance</option>
                <option value="statement">Statement</option>
                <option value="investment">Investment</option>
                <option value="receipts">Receipts</option>
                <option value="tax">Tax</option>
                <option value="other">Other</option>
              </select>
            </label>
            <label htmlFor="fg-doc-kind">
              <span>AI DOCUMENT ANALYSIS (FINGROWVL)</span>
              <select id="fg-doc-kind" name="docKind" defaultValue="auto" disabled={!isOnline}>
                <option value="auto">Auto-detect (CAS, Bank Statement, Receipt)</option>
                <option value="cas">CAS / Investment Statement (Stocks, MF, ETF, Gold)</option>
                <option value="bank_statement">Bank Statement (Accounts &amp; Transactions)</option>
                <option value="receipt">Receipt / Bill (Add Transaction)</option>
                <option value="none">Store only (Skip extraction)</option>
              </select>
              <small>
                {isOnline
                  ? 'Routed through FinGrow backend to FinGrowVL to extract holdings, accounts & transactions.'
                  : 'Offline — connect to upload and analyze documents.'}
              </small>
            </label>
            <label>
              <span>FILE</span>
              <input name="file" type="file" accept=".pdf,.jpg,.jpeg,.png,.csv,.txt,.json" required />
              <small>PDF, JPG, PNG, CSV, TXT or JSON up to 10 MB.</small>
            </label>
            <label>
              <span>RENEWAL DATE (OPTIONAL)</span>
              <input name="renewalAt" type="date" />
              <small>Add this for policies or records that need renewal reminders.</small>
            </label>
          </ActionForm>
        </Modal>
      )}

      {reviewModal && (
        <Modal
          eyebrow={`REVIEW EXTRACTED DATA (${reviewModal.modelUsed.toUpperCase()})`}
          title={`Review items from ${reviewModal.title}`}
          onClose={() => setReviewModal(null)}
        >
          <p className="fg-muted" style={{ marginBottom: '12px' }}>
            Tick the accounts, transactions, or holdings you want to add or update in your profile.
          </p>
          <div style={{ display: 'grid', gap: '12px', maxHeight: '340px', overflowY: 'auto', marginBottom: '16px' }}>
            {reviewModal.accounts.length > 0 && (
              <div>
                <small className="fg-muted" style={{ fontWeight: 700, display: 'block', marginBottom: '6px' }}>
                  ACCOUNTS ({reviewModal.accounts.length})
                </small>
                {reviewModal.accounts.map((acc, idx) => (
                  <label
                    key={`${acc.name}-${idx}`}
                    htmlFor={`fg-rev-acc-${idx}`}
                    style={{ display: 'flex', alignItems: 'center', gap: '8px', flexDirection: 'row', marginBottom: '6px' }}
                  >
                    <input
                      id={`fg-rev-acc-${idx}`}
                      type="checkbox"
                      checked={reviewModal.selectedAccounts[idx]}
                      onChange={(e) => {
                        const next = [...reviewModal.selectedAccounts]
                        next[idx] = e.target.checked
                        setReviewModal({ ...reviewModal, selectedAccounts: next })
                      }}
                    />
                    <span>
                      <b>{acc.name}</b> ({money(Number(acc.balanceMinor) || 0)}) ·{' '}
                      <small className="fg-muted">
                        {acc.alreadyExists ? 'Already in list (update balance)' : 'New — not in list'}
                      </small>
                    </span>
                  </label>
                ))}
              </div>
            )}

            {reviewModal.holdings.length > 0 && (
              <div>
                <small className="fg-muted" style={{ fontWeight: 700, display: 'block', marginBottom: '6px' }}>
                  INVESTMENTS &amp; CAS HOLDINGS ({reviewModal.holdings.length})
                </small>
                {reviewModal.holdings.map((h, idx) => (
                  <label
                    key={`${h.symbol}-${idx}`}
                    htmlFor={`fg-rev-hold-${idx}`}
                    style={{ display: 'flex', alignItems: 'center', gap: '8px', flexDirection: 'row', marginBottom: '6px' }}
                  >
                    <input
                      id={`fg-rev-hold-${idx}`}
                      type="checkbox"
                      checked={reviewModal.selectedHoldings[idx]}
                      onChange={(e) => {
                        const next = [...reviewModal.selectedHoldings]
                        next[idx] = e.target.checked
                        setReviewModal({ ...reviewModal, selectedHoldings: next })
                      }}
                    />
                    <span>
                      <b>{h.symbol}</b> ({h.quantity} units @ {money(Number(h.currentPriceMinor || h.avgPriceMinor) || 0)}) ·{' '}
                      <small className="fg-muted">
                        {h.alreadyExists ? 'Already in list (update)' : 'New — not in list'}
                      </small>
                    </span>
                  </label>
                ))}
              </div>
            )}

            {reviewModal.transactions.length > 0 && (
              <div>
                <small className="fg-muted" style={{ fontWeight: 700, display: 'block', marginBottom: '6px' }}>
                  TRANSACTIONS ({reviewModal.transactions.length})
                </small>
                {reviewModal.transactions.map((tx, idx) => (
                  <label
                    key={`${tx.note}-${idx}`}
                    htmlFor={`fg-rev-tx-${idx}`}
                    style={{ display: 'flex', alignItems: 'center', gap: '8px', flexDirection: 'row', marginBottom: '6px' }}
                  >
                    <input
                      id={`fg-rev-tx-${idx}`}
                      type="checkbox"
                      checked={reviewModal.selectedTransactions[idx]}
                      onChange={(e) => {
                        const next = [...reviewModal.selectedTransactions]
                        next[idx] = e.target.checked
                        setReviewModal({ ...reviewModal, selectedTransactions: next })
                      }}
                    />
                    <span>
                      <b>{tx.note || tx.category || 'Transaction'}</b> ({tx.type === 'income' ? '+' : '-'}
                      {money(Number(tx.amountMinor) || 0)}) ·{' '}
                      <small className="fg-muted">
                        {tx.alreadyExists ? 'Already in list' : 'New — not in list'}
                      </small>
                    </span>
                  </label>
                ))}
              </div>
            )}
          </div>
          {!reviewModal.accounts.length && !reviewModal.transactions.length && !reviewModal.holdings.length &&
            !reviewModal.investmentTransactions.length && <p>No records were extracted from this document.</p>}
          <div style={{ display: 'flex', gap: '10px', justifyContent: 'flex-end' }}>
            <button type="button" className="fg-ghost-btn" onClick={() => setReviewModal(null)}>
              Skip
            </button>
            <button
              type="button"
              className="fg-primary small"
              disabled={applyingReview || !(
                reviewModal.selectedAccounts.some(Boolean) || reviewModal.selectedTransactions.some(Boolean) ||
                reviewModal.selectedHoldings.some(Boolean) || reviewModal.investmentTransactions.length
              )}
              onClick={async () => {
                setApplyingReview(true)
                const res = await applyDocumentAnalysisAction({
                  profile,
                  title: reviewModal.title,
                  accounts: reviewModal.accounts.filter((_, i) => reviewModal.selectedAccounts[i]),
                  transactions: reviewModal.transactions.filter((_, i) => reviewModal.selectedTransactions[i]),
                  holdings: reviewModal.holdings.filter((_, i) => reviewModal.selectedHoldings[i]),
                  investmentTransactions: reviewModal.investmentTransactions,
                })
                setApplyingReview(false)
                const doneId = reviewModal.id
                setReviewModal(null)
                if (res.ok) {
                  savePendingUpdates(pendingUpdates.filter((item) => item.id !== doneId))
                  showToast('Confirmed and updated your portfolio!')
                  router.refresh()
                } else {
                  showToast(res.error || 'Unable to apply selected items.')
                }
              }}
            >
              {applyingReview ? 'Applying…' : 'Apply selected'}
            </button>
          </div>
        </Modal>
      )}

      {previewDoc && (
        <Modal
          eyebrow="SECURE PREVIEW"
          title={previewDoc.title}
          onClose={() => {
            setPreviewDoc(null)
            setPreviewUrl('')
            setPreviewError('')
          }}
        >
          <div style={{ padding: '8px 0 16px' }}>
            <div className="fg-document-preview">
              {previewError ? (
                <p role="alert">{previewError}</p>
              ) : !previewUrl ? (
                <p>Opening private preview…</p>
              ) : previewDoc.mimeType?.startsWith('image/') ? (
                <img src={previewUrl} alt={previewDoc.title} />
              ) : (
                <iframe src={previewUrl} sandbox="" referrerPolicy="no-referrer" title={`Preview of ${previewDoc.title}`} />
              )}
              {!isDesktopRuntime() && (
                <div className="fg-dev-banner">
                  <p>
                    Local development?{' '}
                    <a href="/desktop/">Open Local Encrypted Vault →</a>
                  </p>
                </div>
              )}
            </div>
            <div
              style={{
                display: 'grid',
                gridTemplateColumns: '1fr 1fr',
                gap: '12px',
                marginBottom: '16px',
              }}
            >
              <div style={{ background: '#1c1c1f', padding: '12px', borderRadius: '10px' }}>
                <small style={{ color: '#a1a1aa', fontSize: '11px', display: 'block' }}>
                  CATEGORY
                </small>
                <b style={{ color: '#f4f4f5', fontSize: '13px' }}>
                  {previewDoc.category.toUpperCase()}
                </b>
              </div>
              <div style={{ background: '#1c1c1f', padding: '12px', borderRadius: '10px' }}>
                <small style={{ color: '#a1a1aa', fontSize: '11px', display: 'block' }}>
                  PROTECTION
                </small>
                <b style={{ color: '#34d399', fontSize: '13px' }}>
                  {desktop ? 'AES-256-GCM' : 'Private account access'}
                </b>
              </div>
              <div style={{ background: '#1c1c1f', padding: '12px', borderRadius: '10px' }}>
                <small style={{ color: '#a1a1aa', fontSize: '11px', display: 'block' }}>
                  FILE SIZE
                </small>
                <b style={{ color: '#f4f4f5', fontSize: '13px' }}>
                  {formatBytes(previewDoc.fileSize)}
                </b>
              </div>
              <div style={{ background: '#1c1c1f', padding: '12px', borderRadius: '10px' }}>
                <small style={{ color: '#a1a1aa', fontSize: '11px', display: 'block' }}>
                  DATE STORED
                </small>
                <b style={{ color: '#f4f4f5', fontSize: '13px' }}>
                  {new Date(previewDoc.createdAt).toLocaleDateString()}
                </b>
              </div>
            </div>
            <p style={{ fontSize: '12px', color: '#a1a1aa', lineHeight: 1.5 }}>
              {desktop
                ? 'This file is decrypted in memory only while your local vault is unlocked.'
                : 'This file is streamed through an authenticated, non-cached private route.'}
            </p>
          </div>
        </Modal>
      )}
      {deleteTarget && (
        <Modal
          eyebrow="DELETE DOCUMENT"
          title="Remove this file?"
          onClose={() => setDeleteTarget(null)}
        >
          <div className="fg-confirm-copy">
            <p>
              <b>{deleteTarget.title}</b> and its stored file will be permanently deleted from this
              workspace.
            </p>
          </div>
          <div className="fg-confirm-actions">
            <button type="button" className="fg-ghost-btn" onClick={() => setDeleteTarget(null)}>
              Keep document
            </button>
            <button
              type="button"
              className="fg-danger-btn"
              disabled={actionPending}
              onClick={confirmDelete}
            >
              {actionPending ? 'Deleting…' : 'Delete document'}
            </button>
          </div>
        </Modal>
      )}
    </>
  )
}

function InvestmentsPage({
  profile,
  holdings,
  transactions,
  hidden,
}: {
  profile: string | number
  holdings: FinGrowInvestmentHolding[]
  transactions: FinGrowInvestmentTransaction[]
  hidden: boolean
}) {
  const [section, setSection] = useState<'all' | 'equity' | 'mf' | 'metals' | 'alt' | 'bond' | 'txns'>('all')
  const [portfolioSearch, setPortfolioSearch] = useState('')
  const [showHidden, setShowHidden] = useState(false)
  const [addOpen, setAddOpen] = useState(false)
  const [editHoldingTarget, setEditHoldingTarget] = useState<FinGrowInvestmentHolding | null>(null)
  const [openHoldingMenuId, setOpenHoldingMenuId] = useState<string | null>(null)
  const [tradeTarget, setTradeTarget] = useState<FinGrowInvestmentHolding | null>(null)
  const [isOnline, setIsOnline] = useState(() =>
    typeof navigator !== 'undefined' ? navigator.onLine : true,
  )
  const [refreshing, setRefreshing] = useState(false)
  const [statusMsg, setStatusMsg] = useState('')
  const [statusError, setStatusError] = useState('')
  const [metals, setMetals] = useState<{
    gold24kPer10gMinor: number
    gold22kPer10gMinor: number
    silverPer10gMinor: number
  } | null>(null)
  const [marketFilter, setMarketFilter] = useState<'india' | 'us' | 'all'>('india')
  const [searchTerm, setSearchTerm] = useState('')
  const [searchResults, setSearchResults] = useState<MarketSearchResult[]>([])
  const [searching, setSearching] = useState(false)
  const [fetchingQuote, setFetchingQuote] = useState(false)
  const [selectedQuoteInfo, setSelectedQuoteInfo] = useState<{
    priceMinor: number
    currency: string
    marketRegion: string
    exchange: string
  } | null>(null)
  const [draftSymbol, setDraftSymbol] = useState('')
  const [draftName, setDraftName] = useState('')
  const [draftType, setDraftType] = useState<InvestmentAssetType>('stock')
  const [draftExchange, setDraftExchange] = useState('NSE')
  const [draftCurrency, setDraftCurrency] = useState('INR')
  const [draftSchemeCode, setDraftSchemeCode] = useState('')
  const [draftAvgPrice, setDraftAvgPrice] = useState('')
  const [draftCurrentPrice, setDraftCurrentPrice] = useState('')
  const [draftPriceSource, setDraftPriceSource] = useState<'manual' | 'backend-live'>('manual')
  const [draftPurchaseDate, setDraftPurchaseDate] = useState(() => new Date().toISOString().slice(0, 10))
  const [draftGoldPurity, setDraftGoldPurity] = useState<'24k' | '22k'>('24k')
  const [draftFolio, setDraftFolio] = useState('')
  const [draftInvestMode, setDraftInvestMode] = useState<'onetime' | 'sip'>('onetime')
  const [draftSipAmount, setDraftSipAmount] = useState('')
  const [draftStepUpPct, setDraftStepUpPct] = useState('')
  const [draftSipDay, setDraftSipDay] = useState('')
  const [draftSipStartDate, setDraftSipStartDate] = useState(() => new Date().toISOString().slice(0, 10))
  const [pending, startTransition] = useTransition()
  const router = useRouter()

  useEffect(() => {
    const syncOnline = () =>
      setIsOnline(typeof navigator !== 'undefined' ? navigator.onLine : true)
    syncOnline()
    window.addEventListener('online', syncOnline)
    window.addEventListener('offline', syncOnline)
    return () => {
      window.removeEventListener('online', syncOnline)
      window.removeEventListener('offline', syncOnline)
    }
  }, [])

  useEffect(() => {
    if (!isOnline) return
    let active = true
    void fetchMarketQuotesFromBackend([]).then((res) => {
      if (active && res.ok && res.metals) {
        setMetals(res.metals)
      }
    })
    return () => {
      active = false
    }
  }, [isOnline])

  useEffect(() => {
    if (!addOpen || !isOnline) return
    if (draftType === 'bond' || draftType === 'cash') {
      setSearchResults([])
      return
    }
    const q = searchTerm.trim()
    if (q.length < 2) {
      setSearchResults([])
      return
    }
    const timer = window.setTimeout(() => {
      setSearching(true)
      void searchMarketOnBackend(q, draftType, marketFilter).then((res) => {
        setSearching(false)
        if (res.ok) {
          setSearchResults(res.results || [])
        }
      })
    }, 300)
    return () => window.clearTimeout(timer)
  }, [addOpen, isOnline, searchTerm, draftType, marketFilter])

  const hiddenCount = useMemo(() => holdings.filter((item) => item.hidden).length, [holdings])

  const filteredHoldings = useMemo(() => {
    const q = portfolioSearch.trim().toLowerCase()
    return holdings.filter((item) => {
      if (!showHidden && item.hidden) return false
      if (section === 'equity' && item.assetType !== 'stock' && item.assetType !== 'etf') return false
      if (section === 'metals' && item.assetType !== 'gold' && item.assetType !== 'silver') return false
      if (section === 'alt' && item.assetType !== 'crypto' && item.assetType !== 'reit') return false
      if (section === 'bond' && item.assetType !== 'bond' && item.assetType !== 'cash') return false
      if (section === 'mf' && item.assetType !== 'mf') return false
      if (!q) return true
      return (
        item.symbol.toLowerCase().includes(q) ||
        item.name.toLowerCase().includes(q) ||
        item.exchange.toLowerCase().includes(q) ||
        item.assetType.toLowerCase().includes(q) ||
        (item.folioNumber || '').toLowerCase().includes(q)
      )
    })
  }, [holdings, section, showHidden, portfolioSearch])

  const totals = useMemo(() => {
    let invested = 0
    let current = 0
    let sipCount = 0
    let equityVal = 0
    let mfVal = 0
    let metalsVal = 0
    let altVal = 0
    let bondVal = 0
    for (const item of holdings) {
      if (item.hidden) continue
      const inv = Math.round(item.quantity * item.avgPriceMinor)
      const cur = Math.round(item.quantity * item.currentPriceMinor)
      invested += inv
      current += cur
      if ((item.sipAmountMinor || 0) > 0 || item.investmentMode === 'sip') sipCount += 1
      if (item.assetType === 'stock' || item.assetType === 'etf') equityVal += cur
      else if (item.assetType === 'mf') mfVal += cur
      else if (item.assetType === 'gold' || item.assetType === 'silver') metalsVal += cur
      else if (item.assetType === 'crypto' || item.assetType === 'reit') altVal += cur
      else if (item.assetType === 'bond' || item.assetType === 'cash') bondVal += cur
    }
    const pnl = current - invested
    const pnlPct = invested > 0 ? ((pnl / invested) * 100).toFixed(2) : '0.00'
    return { invested, current, pnl, pnlPct, sipCount, equityVal, mfVal, metalsVal, altVal, bondVal }
  }, [holdings])

  const handleMarketSearch = async () => {
    if (!isOnline || searchTerm.trim().length < 2) return
    setSearching(true)
    setStatusError('')
    const res = await searchMarketOnBackend(searchTerm.trim(), draftType, marketFilter)
    setSearching(false)
    if (!res.ok) {
      setStatusError(res.error || 'Market search failed.')
      return
    }
    setSearchResults(res.results || [])
  }

  const handleSelectSuggestion = async (res: MarketSearchResult) => {
    setDraftSymbol(res.symbol)
    setDraftName(res.name)
    setDraftType(res.assetType)
    setDraftExchange(res.exchange)
    setDraftCurrency(res.currency)
    setDraftSchemeCode(res.schemeCode || '')
    setSearchResults([])
    setFetchingQuote(true)
    const quoteRes = await fetchMarketQuotesFromBackend([
      {
        symbol: res.symbol,
        exchange: res.exchange,
        assetType: res.assetType,
        schemeCode: res.schemeCode,
      },
    ])
    setFetchingQuote(false)
    if (quoteRes.ok && quoteRes.metals) {
      setMetals(quoteRes.metals)
    }
    const q = quoteRes.ok ? quoteRes.quotes?.[res.symbol] : undefined
    if (q && Number.isFinite(q.priceMinor) && q.priceMinor > 0) {
      const priceStr = (q.priceMinor / 100).toFixed(2)
      setDraftCurrentPrice(priceStr)
      setDraftAvgPrice((prev) => prev || priceStr)
      setDraftPriceSource('backend-live')
      setSelectedQuoteInfo({
        priceMinor: q.priceMinor,
        currency: q.currency || res.currency,
        marketRegion: res.marketRegion || (res.currency === 'USD' ? 'US / Global Market' : 'Indian Market'),
        exchange: res.exchange,
      })
    } else {
      setDraftPriceSource('manual')
      setSelectedQuoteInfo(null)
    }
  }

  const handleRefreshQuotes = async () => {
    if (!isOnline) {
      setStatusError('Offline — manual prices active. Connect to refresh live quotes.')
      return
    }
    setRefreshing(true)
    setStatusError('')
    setStatusMsg('')
    const res = await refreshInvestmentQuotesAction(profile)
    setRefreshing(false)
    if (!res.ok) {
      setStatusError(res.error || 'Unable to refresh quotes.')
      return
    }
    if (res.metals) {
      setMetals(res.metals)
    }
    setStatusMsg('Live & EOD market quotes updated via FinGrow backend.')
    router.refresh()
  }

  return (
    <>
      <div className="fg-page-title">
        <div>
          <p className="eyebrow">MARKET PORTFOLIO</p>
          <h1>
            Investments &amp; <b className="blue">Holdings.</b>
          </h1>
          <p>
            Stocks, mutual funds, ETFs, 24K/22K gold, silver, crypto, REITs, bonds &amp; cash.
            Live quotes connect through the FinGrow backend when online.
          </p>
        </div>
        <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
          <label className="fg-secondary small" style={{ cursor: isOnline ? 'pointer' : 'not-allowed', display: 'inline-flex', alignItems: 'center', margin: 0 }}>
            <span>Import CAS / Broker</span>
            <input
              type="file"
              accept=".pdf,.csv,.txt,.json,image/*"
              style={{ display: 'none' }}
              disabled={!isOnline || pending}
              onChange={(e) => {
                const file = e.target.files?.[0]
                if (!file) return
                const fd = new FormData()
                fd.set('profile', String(profile))
                fd.set('reportType', file.name.toLowerCase().includes('cas') ? 'cas' : 'broker')
                fd.set('file', file)
                startTransition(async () => {
                  setStatusError('')
                  setStatusMsg('')
                  const res = await importInvestmentReportAction(fd)
                  if (!res.ok) {
                    setStatusError(res.error || 'CAS / broker report import failed.')
                  } else {
                    setStatusMsg(`Imported ${res.importedCount ?? 0} holdings/transactions from report.`)
                    router.refresh()
                  }
                })
                e.target.value = ''
              }}
            />
          </label>
          <button
            type="button"
            className="fg-primary small"
            onClick={() => {
              setDraftType('stock')
              setMarketFilter('india')
              setSearchTerm('')
              setDraftSymbol('')
              setDraftName('')
              setDraftExchange('NSE')
              setDraftCurrency('INR')
              setDraftSchemeCode('')
              setDraftAvgPrice('')
              setDraftCurrentPrice('')
              setDraftPriceSource('manual')
              setDraftPurchaseDate(new Date().toISOString().slice(0, 10))
              setDraftGoldPurity('24k')
              setDraftFolio('')
              setDraftInvestMode('onetime')
              setDraftSipAmount('')
              setDraftStepUpPct('')
              setDraftSipDay('')
              setDraftSipStartDate(new Date().toISOString().slice(0, 10))
              setSelectedQuoteInfo(null)
              setSearchResults([])
              setAddOpen(true)
            }}
          >
            <Icon name="plus" size={14} /> Add holding
          </button>
        </div>
      </div>

      {!isOnline && (
        <p className="fg-muted" style={{ marginBottom: '14px' }}>
          Offline mode — portfolio math and manual entry work locally; live quote refresh is paused
          until reconnected.
        </p>
      )}
      {statusError && (
        <p className="fg-error" style={{ marginBottom: '14px' }}>
          {statusError}
        </p>
      )}
      {statusMsg && (
        <p className="fg-success" style={{ marginBottom: '14px' }}>
          {statusMsg}
        </p>
      )}

      <section className="fg-metrics">
        <article className="fg-metric-card invested">
          <div className="fg-metric-top">
            <span className="fg-metric-icon">
              <Icon name="layers" size={15} />
            </span>
            <span className="fg-metric-label">INVESTED CAPITAL</span>
          </div>
          <b>{hidden ? '••••••' : money(totals.invested)}</b>
          <small>Local cost basis</small>
        </article>
        <article className="fg-metric-card net-worth">
          <div className="fg-metric-top">
            <span className="fg-metric-icon">
              <Icon name="trend" size={15} />
            </span>
            <span className="fg-metric-label">CURRENT VALUE</span>
          </div>
          <b>{hidden ? '••••••' : money(totals.current)}</b>
          <small>{holdings.filter((h) => !h.hidden).length} active positions</small>
        </article>
        <article className="fg-metric-card spend">
          <div className="fg-metric-top">
            <span className="fg-metric-icon">
              <Icon name="spark" size={15} />
            </span>
            <span className="fg-metric-label">UNREALIZED P&amp;L</span>
          </div>
          <b style={{ color: totals.pnl >= 0 ? '#34d399' : '#f87171' }}>
            {hidden ? '••••••' : `${totals.pnl >= 0 ? '+' : ''}${money(totals.pnl)}`}
          </b>
          <small>{hidden ? '••%' : `${totals.pnl >= 0 ? '+' : ''}${totals.pnlPct}% return`}</small>
        </article>
        <article className="fg-metric-card dues">
          <div className="fg-metric-top">
            <span className="fg-metric-icon">
              <Icon name="calendar" size={15} />
            </span>
            <span className="fg-metric-label">ACTIVE SIPS &amp; BONDS</span>
          </div>
          <b>{totals.sipCount}</b>
          <small>
            {holdings.filter((h) => (h.assetType === 'bond' || h.assetType === 'cash') && !h.hidden).length} fixed-income / cash notes
          </small>
        </article>
      </section>

      {metals && section === 'metals' && (
        <section
          className="fg-panel"
          style={{
            marginTop: '14px',
            padding: '12px 18px',
            display: 'flex',
            flexWrap: 'wrap',
            alignItems: 'center',
            justifyContent: 'space-between',
            gap: '12px',
          }}
        >
          <span className="eyebrow" style={{ margin: 0 }}>
            LIVE BULLION TRACKER (INR / 10G)
          </span>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: '20px', fontSize: '13px' }}>
            <span>
              <b>24K Gold:</b> {hidden ? '••••' : money(metals.gold24kPer10gMinor)}
            </span>
            <span>
              <b>22K Gold:</b> {hidden ? '••••' : money(metals.gold22kPer10gMinor)}
            </span>
            <span>
              <b>Silver:</b> {hidden ? '••••' : money(metals.silverPer10gMinor)}
            </span>
          </div>
        </section>
      )}

      <div
        style={{
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          flexWrap: 'wrap',
          gap: '12px',
          margin: '18px 0 12px',
        }}
      >
        <div className="fg-tabs">
          {(
            [
              ['all', 'Portfolio'],
              ['equity', `Stocks & ETFs (${hidden ? '••' : money(totals.equityVal)})`],
              ['mf', `Mutual Funds (${hidden ? '••' : money(totals.mfVal)})`],
              ['metals', `Gold & Silver (${hidden ? '••' : money(totals.metalsVal)})`],
              ['alt', `Crypto & REIT (${hidden ? '••' : money(totals.altVal)})`],
              ['bond', `Bonds & Cash (${hidden ? '••' : money(totals.bondVal)})`],
              ['txns', `Transactions (${transactions.length})`],
            ] as const
          ).map(([key, label]) => (
            <button
              key={key}
              type="button"
              className={section === key ? 'active' : ''}
              onClick={() => setSection(key)}
            >
              {label}
            </button>
          ))}
        </div>
      </div>

      {section === 'txns' ? (
        <section className="fg-panel" style={{ padding: '16px 18px' }}>
          {transactions.length ? (
            <div style={{ overflowX: 'auto' }}>
              <table
                style={{
                  width: '100%',
                  borderCollapse: 'collapse',
                  fontSize: '13px',
                  textAlign: 'left',
                }}
              >
                <thead>
                  <tr
                    style={{
                      borderBottom: '1px solid rgba(15, 23, 42, 0.08)',
                      color: '#a1a1aa',
                      fontSize: '11px',
                      letterSpacing: '0.06em',
                    }}
                  >
                    <th style={{ padding: '10px 12px 10px 4px', fontWeight: 600 }}>ASSET</th>
                    <th style={{ padding: '10px 12px', fontWeight: 600 }}>ACTION</th>
                    <th style={{ padding: '10px 12px', fontWeight: 600 }}>QTY</th>
                    <th style={{ padding: '10px 12px', fontWeight: 600 }}>PRICE / UNIT</th>
                    <th style={{ padding: '10px 12px', fontWeight: 600 }}>TOTAL</th>
                    <th style={{ padding: '10px 4px 10px 12px', fontWeight: 600 }}>DATE &amp; SOURCE</th>
                  </tr>
                </thead>
                <tbody>
                  {transactions.map((tx) => (
                    <tr
                      key={tx.id}
                      style={{ borderBottom: '1px solid rgba(15, 23, 42, 0.05)' }}
                    >
                      <td style={{ padding: '12px 12px 12px 4px' }}>
                        <b style={{ display: 'block', color: '#f4f4f5' }}>{tx.symbol}</b>
                        <small className="fg-muted">{tx.assetType.toUpperCase()}</small>
                      </td>
                      <td style={{ padding: '12px' }}>
                        <span className="fg-pill-neutral">{tx.action.toUpperCase()}</span>
                      </td>
                      <td style={{ padding: '12px', fontVariantNumeric: 'tabular-nums' }}>
                        {tx.quantity}
                      </td>
                      <td style={{ padding: '12px', fontVariantNumeric: 'tabular-nums' }}>
                        {hidden ? '••••' : money(tx.priceMinor)}
                      </td>
                      <td style={{ padding: '12px', fontWeight: 600, fontVariantNumeric: 'tabular-nums' }}>
                        {hidden ? '••••' : money(Math.round(tx.quantity * tx.priceMinor))}
                      </td>
                      <td style={{ padding: '12px 4px 12px 12px' }}>
                        <span style={{ display: 'block', color: '#f4f4f5' }}>
                          {new Date(tx.occurredAt).toLocaleDateString()}
                        </span>
                        <small className="fg-muted">{tx.source}</small>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : (
            <div className="fg-empty">
              <span>
                <Icon name="trend" size={26} />
              </span>
              <h3>No market transactions yet</h3>
              <p>Add a holding or record a Buy, Sell, SIP, or Dividend order.</p>
            </div>
          )}
        </section>
      ) : (
        <section className="fg-panel" style={{ padding: '16px 18px' }}>
          <div
            style={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              flexWrap: 'wrap',
              gap: '10px',
              marginBottom: '14px',
            }}
          >
            <div style={{ flex: '1 1 260px', maxWidth: '420px', position: 'relative' }}>
              <label htmlFor="fg-inv-filter-search" className="sr-only">
                Search holdings
              </label>
              <input
                id="fg-inv-filter-search"
                className="min-h-10 rounded-lg border border-slate-300 bg-white px-3 text-sm text-slate-800"
                value={portfolioSearch}
                onChange={(e) => setPortfolioSearch(e.target.value)}
                placeholder="Search name, symbol, exchange, folio..."
                style={{ width: '100%' }}
              />
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
              <span className="fg-pill-neutral">
                {filteredHoldings.length} / {holdings.length}
              </span>
              {hiddenCount > 0 && (
                <button
                  type="button"
                  className={showHidden ? 'fg-secondary small' : 'fg-ghost-btn'}
                  onClick={() => setShowHidden((v) => !v)}
                >
                  {showHidden ? `Showing ${hiddenCount} hidden` : `${hiddenCount} hidden`}
                </button>
              )}
              <button
                type="button"
                className="fg-secondary small"
                disabled={!isOnline || refreshing}
                title={
                  isOnline
                    ? 'Sync latest live & EOD market prices from FinGrow backend'
                    : 'Offline — connect to refresh quotes'
                }
                onClick={() => void handleRefreshQuotes()}
                style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', whiteSpace: 'nowrap' }}
              >
                <Icon name="trend" size={13} />
                <span>{refreshing ? 'Refreshing…' : 'Refresh quotes'}</span>
              </button>
            </div>
          </div>

          {filteredHoldings.length ? (
            <div style={{ overflowX: 'auto' }}>
              <table
                style={{
                  width: '100%',
                  borderCollapse: 'collapse',
                  fontSize: '13px',
                  textAlign: 'left',
                }}
              >
                <thead>
                  <tr
                    style={{
                      borderBottom: '1px solid rgba(15, 23, 42, 0.08)',
                      color: '#a1a1aa',
                      fontSize: '11px',
                      letterSpacing: '0.06em',
                    }}
                  >
                    <th style={{ padding: '10px 12px 10px 4px', fontWeight: 600 }}>ASSET</th>
                    <th style={{ padding: '10px 12px', fontWeight: 600 }}>TYPE</th>
                    <th style={{ padding: '10px 12px', fontWeight: 600 }}>QTY</th>
                    <th style={{ padding: '10px 12px', fontWeight: 600 }}>INVESTED</th>
                    <th style={{ padding: '10px 12px', fontWeight: 600 }}>CURRENT VALUE</th>
                    <th style={{ padding: '10px 12px', fontWeight: 600 }}>P / L</th>
                    <th style={{ padding: '10px 4px 10px 12px', fontWeight: 600, textAlign: 'right' }}>
                      ACTIONS
                    </th>
                  </tr>
                </thead>
                <tbody>
                  {filteredHoldings.map((item) => {
                    const inv = Math.round(item.quantity * item.avgPriceMinor)
                    const cur = Math.round(item.quantity * item.currentPriceMinor)
                    const pnl = cur - inv
                    const pnlPct = inv > 0 ? ((pnl / inv) * 100).toFixed(2) : '0.00'
                    const typeLabel =
                      item.assetType === 'gold' && item.goldPurity
                        ? `GOLD ${item.goldPurity.toUpperCase()}`
                        : item.assetType === 'mf'
                          ? 'MUTUAL'
                          : item.assetType.toUpperCase()
                    return (
                      <tr
                        key={item.id}
                        style={{
                          borderBottom: '1px solid rgba(15, 23, 42, 0.05)',
                          opacity: item.hidden ? 0.55 : 1,
                        }}
                      >
                        <td style={{ padding: '13px 12px 13px 4px', minWidth: '190px' }}>
                          <b style={{ display: 'block', color: '#f4f4f5', fontSize: '13.5px' }}>
                            {item.name || item.symbol}
                          </b>
                          <small className="fg-muted" style={{ display: 'block', marginTop: '2px' }}>
                            {item.symbol}
                            {item.exchange ? ` · ${item.exchange}` : ''}
                            {item.folioNumber ? ` · Folio ${item.folioNumber}` : ''}
                            {item.investmentMode === 'sip' && item.sipAmountMinor
                              ? ` · SIP ${money(item.sipAmountMinor)}/mo`
                              : ''}
                          </small>
                        </td>
                        <td style={{ padding: '13px 12px', whiteSpace: 'nowrap' }}>
                          <div style={{ display: 'inline-flex', flexDirection: 'column', gap: '4px', alignItems: 'flex-start' }}>
                            <span className="fg-pill-neutral">{typeLabel}</span>
                            {item.currency && item.currency !== 'INR' && (
                              <span
                                style={{
                                  fontSize: '10px',
                                  fontWeight: 600,
                                  padding: '1px 6px',
                                  borderRadius: '6px',
                                  background: '#262114',
                                  color: '#e2c058',
                                }}
                              >
                                {item.currency}
                              </span>
                            )}
                          </div>
                        </td>
                        <td
                          style={{
                            padding: '13px 12px',
                            fontVariantNumeric: 'tabular-nums',
                            whiteSpace: 'nowrap',
                            color: '#f4f4f5',
                          }}
                        >
                          {item.quantity.toLocaleString('en-IN', { maximumFractionDigits: 4 })}
                        </td>
                        <td
                          style={{
                            padding: '13px 12px',
                            fontVariantNumeric: 'tabular-nums',
                            whiteSpace: 'nowrap',
                          }}
                        >
                          <b style={{ display: 'block', color: '#f4f4f5' }}>
                            {hidden ? '••••••' : money(inv)}
                          </b>
                          <small className="fg-muted">
                            {hidden ? '••••' : `${money(item.avgPriceMinor)} / unit`}
                          </small>
                        </td>
                        <td
                          style={{
                            padding: '13px 12px',
                            fontVariantNumeric: 'tabular-nums',
                            whiteSpace: 'nowrap',
                          }}
                        >
                          <b style={{ display: 'block', color: '#f4f4f5' }}>
                            {hidden ? '••••••' : money(cur)}
                          </b>
                          <small className="fg-muted">
                            {hidden
                              ? '••••'
                              : `${money(item.currentPriceMinor)} / unit · ${item.priceSource === 'backend-live' ? 'live' : item.priceSource}`}
                          </small>
                        </td>
                        <td
                          style={{
                            padding: '13px 12px',
                            fontVariantNumeric: 'tabular-nums',
                            whiteSpace: 'nowrap',
                          }}
                        >
                          <b
                            style={{
                              display: 'block',
                              color: hidden ? '#a1a1aa' : pnl >= 0 ? '#16a34a' : '#dc2626',
                            }}
                          >
                            {hidden ? '••••' : `${pnl >= 0 ? '+' : ''}${money(pnl)}`}
                          </b>
                          <small
                            style={{
                              color: hidden ? '#a1a1aa' : pnl >= 0 ? '#16a34a' : '#dc2626',
                            }}
                          >
                            {hidden ? '••%' : `${pnl >= 0 ? '+' : ''}${pnlPct}%`}
                          </small>
                        </td>
                        <td style={{ padding: '13px 4px 13px 12px', textAlign: 'right', whiteSpace: 'nowrap', position: 'relative' }}>
                          <div style={{ display: 'inline-block', position: 'relative' }}>
                            <button
                              type="button"
                              className="fg-ghost-btn"
                              aria-label={`Actions for ${item.name || item.symbol}`}
                              aria-expanded={openHoldingMenuId === String(item.id)}
                              onClick={() =>
                                setOpenHoldingMenuId((cur) =>
                                  cur === String(item.id) ? null : String(item.id),
                                )
                              }
                              style={{ padding: '4px 8px', fontWeight: 700, letterSpacing: '0.08em' }}
                            >
                              ⋮
                            </button>
                            {openHoldingMenuId === String(item.id) && (
                              <div
                                style={{
                                  position: 'absolute',
                                  right: 0,
                                  top: 'calc(100% + 4px)',
                                  zIndex: 50,
                                  minWidth: '140px',
                                  background: '#141416',
                                  border: '1px solid rgba(15, 23, 42, 0.1)',
                                  borderRadius: '10px',
                                  boxShadow: '0 10px 25px rgba(15, 23, 42, 0.14)',
                                  padding: '6px',
                                  display: 'grid',
                                  gap: '2px',
                                }}
                              >
                                <button
                                  type="button"
                                  className="fg-ghost-btn"
                                  style={{ width: '100%', justifyContent: 'flex-start', textAlign: 'left' }}
                                  onClick={() => {
                                    setOpenHoldingMenuId(null)
                                    setTradeTarget(item)
                                  }}
                                >
                                  Trade
                                </button>
                                <button
                                  type="button"
                                  className="fg-ghost-btn"
                                  style={{ width: '100%', justifyContent: 'flex-start', textAlign: 'left' }}
                                  onClick={() => {
                                    setOpenHoldingMenuId(null)
                                    setEditHoldingTarget(item)
                                  }}
                                >
                                  Edit
                                </button>
                                <button
                                  type="button"
                                  className="fg-ghost-btn"
                                  style={{ width: '100%', justifyContent: 'flex-start', textAlign: 'left' }}
                                  disabled={pending}
                                  onClick={() => {
                                    setOpenHoldingMenuId(null)
                                    startTransition(async () => {
                                      await toggleInvestmentVisibilityAction(item.id)
                                      router.refresh()
                                    })
                                  }}
                                >
                                  {item.hidden ? 'Show' : 'Hide'}
                                </button>
                                <button
                                  type="button"
                                  className="fg-ghost-btn"
                                  style={{
                                    width: '100%',
                                    justifyContent: 'flex-start',
                                    textAlign: 'left',
                                    color: '#f87171',
                                  }}
                                  disabled={pending}
                                  onClick={() => {
                                    setOpenHoldingMenuId(null)
                                    startTransition(async () => {
                                      await deleteInvestmentHoldingAction(item.id)
                                      router.refresh()
                                    })
                                  }}
                                >
                                  Remove
                                </button>
                              </div>
                            )}
                          </div>
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>
          ) : (
            <div className="fg-empty">
              <span>
                <Icon name="trend" size={26} />
              </span>
              <h3>No holdings in this category</h3>
              <p>
                Add a stock, mutual fund, ETF, gold, silver, crypto, REIT, bond, or cash position—or
                import a CAS/broker report from Documents.
              </p>
            </div>
          )}
        </section>
      )}

      {section !== 'txns' && holdings.length > 0 && (() => {
        const oneYearMs = 365 * 86400000
        const nowMs = Date.now()
        let stcgMinor = 0
        let ltcgMinor = 0
        let taxSavingMinor = 0
        for (const h of holdings) {
          if (h.hidden) continue
          const gain = Math.round(h.quantity * (h.currentPriceMinor - h.avgPriceMinor))
          const pMs = h.purchaseDate ? new Date(h.purchaseDate).getTime() : nowMs
          if (Number.isFinite(pMs) && nowMs - pMs >= oneYearMs) ltcgMinor += gain
          else stcgMinor += gain
          const label = `${h.name} ${h.symbol}`.toLowerCase()
          if (label.includes('elss') || label.includes('tax') || label.includes('nps') || label.includes('ppf')) {
            taxSavingMinor += Math.round(h.quantity * h.avgPriceMinor)
          }
        }
        return (
          <section className="fg-panel" style={{ padding: '16px 18px', marginTop: '14px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px' }}>
              <div>
                <p className="eyebrow" style={{ margin: '0 0 2px' }}>TAX &amp; CAPITAL GAINS SUMMARY</p>
                <small className="fg-muted">Estimated unrealized STCG (&lt; 12m) vs LTCG (≥ 12m) &amp; 80C/NPS positions</small>
              </div>
              <div style={{ display: 'flex', gap: '18px', flexWrap: 'wrap', fontSize: '13px' }}>
                <span>
                  <b>Unrealized STCG:</b> {hidden ? '••••' : money(stcgMinor)}
                </span>
                <span>
                  <b>Unrealized LTCG:</b> {hidden ? '••••' : money(ltcgMinor)}
                </span>
                <span>
                  <b>80C / NPS Cost:</b> {hidden ? '••••' : money(taxSavingMinor)}
                </span>
              </div>
            </div>
          </section>
        )
      })()}

      {addOpen && (
        <Modal
          eyebrow="ADD HOLDING"
          title={isOnline ? 'Search market or add manually' : 'Manual holding entry (Offline)'}
          onClose={() => setAddOpen(false)}
        >
          <ActionForm
            action={createInvestmentHoldingAction}
            onDone={() => {
              setAddOpen(false)
              router.refresh()
            }}
            submitLabel="Save holding"
          >
            <input type="hidden" name="profile" value={profile} />
            <input type="hidden" name="schemeCode" value={draftSchemeCode} />
            <input type="hidden" name="priceSource" value={draftPriceSource} />
            <input type="hidden" name="currency" value={draftCurrency} />

            <label htmlFor="fg-inv-type">
              <span>ASSET TYPE</span>
              <select
                id="fg-inv-type"
                name="assetType"
                value={draftType}
                onChange={(e) => {
                  const nextType = e.target.value as InvestmentAssetType
                  setDraftType(nextType)
                  setSelectedQuoteInfo(null)
                  setSearchResults([])
                  if (nextType === 'mf') {
                    setDraftExchange('AMFI')
                    setDraftCurrency('INR')
                  } else if (nextType === 'gold' || nextType === 'silver') {
                    setDraftExchange('MCX')
                    setDraftCurrency('INR')
                    if (metals) {
                      const per10g =
                        nextType === 'silver'
                          ? metals.silverPer10gMinor
                          : draftGoldPurity === '22k'
                            ? metals.gold22kPer10gMinor
                            : metals.gold24kPer10gMinor
                      const perGram = (per10g / 1000).toFixed(2)
                      setDraftCurrentPrice(perGram)
                      setDraftAvgPrice(perGram)
                      setDraftPriceSource('backend-live')
                    }
                  } else if (nextType === 'bond' || nextType === 'cash') {
                    setDraftExchange(nextType === 'cash' ? 'BANK' : 'RBI / CORP')
                    setDraftCurrency('INR')
                    setDraftPriceSource('manual')
                  } else {
                    setDraftExchange(marketFilter === 'us' ? 'NASDAQ' : 'NSE')
                    setDraftCurrency(marketFilter === 'us' ? 'USD' : 'INR')
                  }
                }}
              >
                <option value="stock">Stock</option>
                <option value="mf">Mutual Fund</option>
                <option value="etf">ETF</option>
                <option value="gold">Gold (24K / 22K / ETF)</option>
                <option value="silver">Silver / Silver ETF</option>
                <option value="crypto">Crypto</option>
                <option value="reit">REIT / InvIT</option>
                <option value="bond">Bond / FD</option>
                <option value="cash">Cash &amp; Other Savings</option>
              </select>
            </label>

            {draftType !== 'bond' && draftType !== 'cash' && (
              <label htmlFor="fg-inv-market">
                <span>MARKET</span>
                <select
                  id="fg-inv-market"
                  value={marketFilter}
                  onChange={(e) => {
                    const nextMarket = e.target.value as 'india' | 'us' | 'all'
                    setMarketFilter(nextMarket)
                    setSearchResults([])
                    if (nextMarket === 'us') {
                      setDraftExchange('NASDAQ')
                      setDraftCurrency('USD')
                    } else if (nextMarket === 'india') {
                      setDraftExchange(draftType === 'mf' ? 'AMFI' : 'NSE')
                      setDraftCurrency('INR')
                    }
                  }}
                >
                  <option value="india">Indian Market (NSE / BSE / AMFI)</option>
                  <option value="us">US Market (NASDAQ / NYSE)</option>
                  <option value="all">All Markets (Global)</option>
                </select>
              </label>
            )}

            {isOnline && draftType !== 'bond' && draftType !== 'cash' && (
              <div style={{ marginBottom: '6px' }}>
                <label htmlFor="fg-inv-search">
                  <span>
                    {draftType === 'mf'
                      ? 'SEARCH MUTUAL FUND NAME'
                      : draftType === 'etf'
                        ? 'SEARCH ETF NAME OR SYMBOL'
                        : `SEARCH ${draftType.toUpperCase()} NAME OR SYMBOL`}
                  </span>
                </label>
                <div className="fg-asset-search-field">
                  <input
                    id="fg-inv-search"
                    onKeyDown={(event) => {
                      if (event.key === 'Enter' && !event.nativeEvent.isComposing) {
                        event.preventDefault()
                        if (!searching) void handleMarketSearch()
                      }
                    }}
                    value={searchTerm}
                    onChange={(e) => setSearchTerm(e.target.value)}
                    placeholder={
                      draftType === 'mf'
                        ? 'e.g. Principal Nifty 100, HDFC Mid-Cap'
                        : marketFilter === 'us'
                          ? 'e.g. AAPL, NVDA, MSFT'
                          : 'e.g. Jio, RELIANCE, NIFTYBEES, GOLDBEES'
                    }
                  />
                  <button
                    type="button"
                    className="fg-ghost-btn"
                    disabled={searching || searchTerm.trim().length < 2}
                    onClick={() => void handleMarketSearch()}
                  >
                    {searching ? 'Searching…' : 'Search'}
                  </button>
                </div>
                {searchResults.length > 0 && (
                  <div
                    style={{
                      display: 'grid',
                      gap: '6px',
                      marginTop: '8px',
                      maxHeight: '160px',
                      overflowY: 'auto',
                    }}
                  >
                    {searchResults.map((res) => (
                      <button
                        key={`${res.symbol}-${res.exchange}`}
                        type="button"
                        className="fg-ghost-btn"
                        style={{ justifyContent: 'space-between', textAlign: 'left', width: '100%' }}
                        onClick={() => void handleSelectSuggestion(res)}
                      >
                        <span style={{ minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis' }}>
                          <b>{res.symbol}</b> — {res.name}
                        </span>
                        <small style={{ flexShrink: 0 }}>
                          {res.exchange} · {res.marketRegion || res.currency}
                        </small>
                      </button>
                    ))}
                  </div>
                )}
                {fetchingQuote && (
                  <small className="fg-muted" style={{ display: 'block', marginTop: '6px' }}>
                    Retrieving the latest available price…
                  </small>
                )}
                {selectedQuoteInfo && !fetchingQuote && (
                  <div
                    style={{
                      marginTop: '8px',
                      padding: '8px 12px',
                      borderRadius: '10px',
                      background: '#1c1c1f',
                      color: '#e2c058',
                      fontSize: '12px',
                      display: 'flex',
                      justifyContent: 'space-between',
                      flexWrap: 'wrap',
                      gap: '8px',
                    }}
                  >
                    <span>
                      <b>{draftType === 'mf' ? 'Latest NAV' : 'Last Traded Price'}:</b>{' '}
                      {selectedQuoteInfo.currency} {(selectedQuoteInfo.priceMinor / 100).toFixed(2)}
                    </span>
                    <span>
                      <b>Market:</b> {selectedQuoteInfo.marketRegion} ({selectedQuoteInfo.exchange})
                    </span>
                  </div>
                )}
              </div>
            )}

            <label htmlFor="fg-inv-symbol">
              <span>{draftType === 'mf' ? 'SCHEME CODE / SYMBOL' : 'SYMBOL / CODE'}</span>
              <input
                id="fg-inv-symbol"
                name="symbol"
                value={draftSymbol}
                onChange={(e) => setDraftSymbol(e.target.value)}
                placeholder={
                  draftType === 'bond'
                    ? 'HDFC-FD-2027 or SGB2029'
                    : draftType === 'cash'
                      ? 'SAVINGS-HDFC'
                      : 'RELIANCE.NS or GOLDBEES'
                }
                required
              />
            </label>
            <label htmlFor="fg-inv-name">
              <span>
                {draftType === 'stock'
                  ? 'STOCK NAME'
                  : draftType === 'mf'
                    ? 'MUTUAL FUND NAME'
                    : draftType === 'etf'
                      ? 'ETF NAME'
                      : 'ASSET NAME'}
              </span>
              <input
                id="fg-inv-name"
                name="name"
                value={draftName}
                onChange={(e) => setDraftName(e.target.value)}
                placeholder="e.g. Jio Financial Services Ltd"
              />
            </label>
            <label htmlFor="fg-inv-exchange">
              <span>EXCHANGE / REGISTRY</span>
              <input
                id="fg-inv-exchange"
                name="exchange"
                value={draftExchange}
                onChange={(e) => setDraftExchange(e.target.value)}
              />
            </label>

            {draftType === 'gold' && (
              <label htmlFor="fg-inv-purity">
                <span>GOLD PURITY</span>
                <select
                  id="fg-inv-purity"
                  name="goldPurity"
                  value={draftGoldPurity}
                  onChange={(e) => {
                    const p = e.target.value as '24k' | '22k'
                    setDraftGoldPurity(p)
                    if (metals) {
                      const per10g = p === '22k' ? metals.gold22kPer10gMinor : metals.gold24kPer10gMinor
                      const perGram = (per10g / 1000).toFixed(2)
                      setDraftCurrentPrice(perGram)
                      setDraftAvgPrice(perGram)
                      setDraftPriceSource('backend-live')
                    }
                  }}
                >
                  <option value="24k">24 Carat (99.9%)</option>
                  <option value="22k">22 Carat (91.6%)</option>
                </select>
              </label>
            )}

            <label htmlFor="fg-inv-qty">
              <span>
                {draftType === 'gold' || draftType === 'silver'
                  ? 'WEIGHT (GRAMS) / UNITS'
                  : draftType === 'bond' || draftType === 'cash'
                    ? 'UNITS (1 FOR LUMP SUM)'
                    : 'QUANTITY / UNITS'}
              </span>
              <input id="fg-inv-qty" name="quantity" type="number" step="0.0001" min="0.0001" required />
            </label>
            <label htmlFor="fg-inv-avg">
              <span>
                {draftType === 'mf'
                  ? 'AVERAGE BUY NAV'
                  : draftType === 'bond' || draftType === 'cash'
                    ? 'INVESTED / PRINCIPAL AMOUNT'
                    : 'AVERAGE BUY PRICE'}
              </span>
              <input
                id="fg-inv-avg"
                name="avgPrice"
                type="number"
                step="any"
                min="0"
                value={draftAvgPrice}
                onChange={(e) => setDraftAvgPrice(e.target.value)}
                required
              />
            </label>
            <label htmlFor="fg-inv-cur">
              <span>{draftType === 'mf' ? 'LATEST NAV (AUTO OR MANUAL)' : 'CURRENT PRICE (AUTO OR MANUAL)'}</span>
              <input
                id="fg-inv-cur"
                name="currentPrice"
                type="number"
                step="any"
                min="0"
                value={draftCurrentPrice}
                onChange={(e) => setDraftCurrentPrice(e.target.value)}
                placeholder="Defaults to avg buy price"
              />
            </label>
            <label htmlFor="fg-inv-pdate">
              <span>PURCHASE / START DATE</span>
              <input
                id="fg-inv-pdate"
                name="purchaseDate"
                type="date"
                value={draftPurchaseDate}
                onChange={(e) => setDraftPurchaseDate(e.target.value)}
              />
            </label>

            {draftType === 'mf' && (
              <>
                <label htmlFor="fg-inv-folio">
                  <span>FOLIO NUMBER (OPTIONAL)</span>
                  <input
                    id="fg-inv-folio"
                    name="folioNumber"
                    value={draftFolio}
                    onChange={(e) => setDraftFolio(e.target.value)}
                    placeholder="e.g. 9102847510 / 0"
                  />
                </label>
                <label htmlFor="fg-inv-mode">
                  <span>INVESTMENT MODE</span>
                  <select
                    id="fg-inv-mode"
                    name="investmentMode"
                    value={draftInvestMode}
                    onChange={(e) => setDraftInvestMode(e.target.value as 'onetime' | 'sip')}
                  >
                    <option value="onetime">One-time / Lump sum</option>
                    <option value="sip">Monthly SIP</option>
                  </select>
                </label>
                {draftInvestMode === 'sip' && (
                  <>
                    <label htmlFor="fg-inv-sip">
                      <span>MONTHLY SIP AMOUNT</span>
                      <input
                        id="fg-inv-sip"
                        name="sipAmount"
                        type="number"
                        step="1"
                        min="1"
                        value={draftSipAmount}
                        onChange={(e) => setDraftSipAmount(e.target.value)}
                      />
                    </label>
                    <label htmlFor="fg-inv-stepup">
                      <span>ANNUAL STEP-UP % (OPTIONAL)</span>
                      <input
                        id="fg-inv-stepup"
                        name="stepUpPct"
                        type="number"
                        step="0.5"
                        min="0"
                        max="100"
                        value={draftStepUpPct}
                        onChange={(e) => setDraftStepUpPct(e.target.value)}
                        placeholder="e.g. 10"
                      />
                    </label>
                    <label htmlFor="fg-inv-sipday">
                      <span>SIP DEDUCTION DAY (1-28)</span>
                      <input
                        id="fg-inv-sipday"
                        name="sipDay"
                        type="number"
                        min="1"
                        max="28"
                        value={draftSipDay}
                        onChange={(e) => setDraftSipDay(e.target.value)}
                      />
                    </label>
                    <label htmlFor="fg-inv-sipstart">
                      <span>SIP START DATE</span>
                      <input
                        id="fg-inv-sipstart"
                        name="sipStartDate"
                        type="date"
                        value={draftSipStartDate}
                        onChange={(e) => setDraftSipStartDate(e.target.value)}
                      />
                    </label>
                  </>
                )}
              </>
            )}

            {(draftType === 'bond' || draftType === 'cash') && (
              <>
                <label htmlFor="fg-inv-coupon">
                  <span>COUPON / INTEREST RATE % (OPTIONAL)</span>
                  <input id="fg-inv-coupon" name="couponRatePct" type="number" step="any" min="0" />
                </label>
                <label htmlFor="fg-inv-payout">
                  <span>PAYOUT MODE</span>
                  <select id="fg-inv-payout" name="payoutMode" defaultValue="cumulative">
                    <option value="monthly">Monthly</option>
                    <option value="quarterly">Quarterly</option>
                    <option value="half-yearly">Half-Yearly</option>
                    <option value="annual">Annual</option>
                    <option value="cumulative">Cumulative</option>
                  </select>
                </label>
                <label htmlFor="fg-inv-maturity">
                  <span>MATURITY DATE (OPTIONAL)</span>
                  <input id="fg-inv-maturity" name="maturityAt" type="date" />
                </label>
              </>
            )}
          </ActionForm>
        </Modal>
      )}

      {editHoldingTarget && (
        <Modal
          eyebrow="EDIT HOLDING"
          title={`Edit ${editHoldingTarget.name || editHoldingTarget.symbol}`}
          onClose={() => setEditHoldingTarget(null)}
        >
          <ActionForm
            action={updateInvestmentHoldingAction}
            onDone={() => {
              setEditHoldingTarget(null)
              router.refresh()
            }}
            submitLabel="Save changes"
          >
            <input type="hidden" name="holdingId" value={String(editHoldingTarget.id)} />
            <input type="hidden" name="currency" value={editHoldingTarget.currency || 'INR'} />
            <label htmlFor="fg-edit-inv-type">
              <span>ASSET TYPE</span>
              <select id="fg-edit-inv-type" name="assetType" defaultValue={editHoldingTarget.assetType}>
                <option value="stock">Stock</option>
                <option value="mf">Mutual Fund</option>
                <option value="etf">ETF</option>
                <option value="gold">Gold</option>
                <option value="silver">Silver</option>
                <option value="crypto">Crypto</option>
                <option value="reit">REIT / InvIT</option>
                <option value="bond">Bond / FD</option>
                <option value="cash">Cash &amp; Other Savings</option>
              </select>
            </label>
            <label htmlFor="fg-edit-inv-symbol">
              <span>SYMBOL / CODE</span>
              <input id="fg-edit-inv-symbol" name="symbol" defaultValue={editHoldingTarget.symbol} required />
            </label>
            <label htmlFor="fg-edit-inv-name">
              <span>NAME</span>
              <input id="fg-edit-inv-name" name="name" defaultValue={editHoldingTarget.name} />
            </label>
            <label htmlFor="fg-edit-inv-exchange">
              <span>EXCHANGE / REGISTRY</span>
              <input id="fg-edit-inv-exchange" name="exchange" defaultValue={editHoldingTarget.exchange} />
            </label>
            <label htmlFor="fg-edit-inv-qty">
              <span>QUANTITY / UNITS</span>
              <input
                id="fg-edit-inv-qty"
                name="quantity"
                type="number"
                step="0.0001"
                min="0.0001"
                defaultValue={String(editHoldingTarget.quantity)}
                required
              />
            </label>
            <label htmlFor="fg-edit-inv-avg">
              <span>AVERAGE BUY PRICE</span>
              <input
                id="fg-edit-inv-avg"
                name="avgPrice"
                type="number"
                step="any"
                min="0"
                defaultValue={(editHoldingTarget.avgPriceMinor / 10 ** currencyDecimalDigits(editHoldingTarget.currency)).toFixed(currencyDecimalDigits(editHoldingTarget.currency))}
                required
              />
            </label>
            <label htmlFor="fg-edit-inv-cur">
              <span>CURRENT PRICE</span>
              <input
                id="fg-edit-inv-cur"
                name="currentPrice"
                type="number"
                step="any"
                min="0"
                defaultValue={(editHoldingTarget.currentPriceMinor / 10 ** currencyDecimalDigits(editHoldingTarget.currency)).toFixed(currencyDecimalDigits(editHoldingTarget.currency))}
              />
            </label>
            <label htmlFor="fg-edit-inv-pdate">
              <span>PURCHASE / START DATE</span>
              <input
                id="fg-edit-inv-pdate"
                name="purchaseDate"
                type="date"
                defaultValue={editHoldingTarget.purchaseDate ? editHoldingTarget.purchaseDate.slice(0, 10) : ''}
              />
            </label>
            {editHoldingTarget.assetType === 'mf' && (
              <>
                <label htmlFor="fg-edit-inv-folio">
                  <span>FOLIO NUMBER (OPTIONAL)</span>
                  <input id="fg-edit-inv-folio" name="folioNumber" defaultValue={editHoldingTarget.folioNumber || ''} />
                </label>
                <label htmlFor="fg-edit-inv-sip">
                  <span>MONTHLY SIP AMOUNT (OPTIONAL)</span>
                  <input
                    id="fg-edit-inv-sip"
                    name="sipAmount"
                    type="number"
                    step="1"
                    min="0"
                    defaultValue={editHoldingTarget.sipAmountMinor ? String(editHoldingTarget.sipAmountMinor / 10 ** currencyDecimalDigits(editHoldingTarget.currency)) : ''}
                  />
                </label>
              </>
            )}
          </ActionForm>
        </Modal>
      )}

      {tradeTarget && (
        <Modal
          eyebrow="MARKET TRANSACTION"
          title={`Record trade for ${tradeTarget.symbol}`}
          onClose={() => setTradeTarget(null)}
        >
          <ActionForm
            action={recordInvestmentTransactionAction}
            onDone={() => {
              setTradeTarget(null)
              router.refresh()
            }}
            submitLabel="Record transaction"
          >
            <input type="hidden" name="profile" value={profile} />
            <input type="hidden" name="holdingId" value={tradeTarget.id} />
            <label htmlFor="fg-trade-action">
              <span>ACTION</span>
              <select id="fg-trade-action" name="action" defaultValue="buy">
                <option value="buy">Buy</option>
                <option value="sell">Sell</option>
                <option value="sip">SIP Installment</option>
                <option value="dividend">Dividend</option>
              </select>
            </label>
            <label htmlFor="fg-trade-qty">
              <span>QUANTITY</span>
              <input id="fg-trade-qty" name="quantity" type="number" step="0.0001" min="0.0001" required />
            </label>
            <label htmlFor="fg-trade-price">
              <span>PRICE PER UNIT</span>
              <input
                id="fg-trade-price"
                name="price"
                type="number"
                step="any"
                min="0"
                defaultValue={(tradeTarget.currentPriceMinor / 10 ** currencyDecimalDigits(tradeTarget.currency)).toFixed(currencyDecimalDigits(tradeTarget.currency))}
                required
              />
            </label>
            <label htmlFor="fg-trade-note">
              <span>NOTE (OPTIONAL)</span>
              <input id="fg-trade-note" name="note" placeholder="Order note" />
            </label>
          </ActionForm>
        </Modal>
      )}
    </>
  )
}

type AiChatSession = {
  id: string
  title: string
  createdAt: string
  messages: Array<{ role: 'user' | 'assistant'; text: string; source?: string }>
}

function InsightsPage({
  chatId, onReady,
  profile,
  transactions,
  accounts,
  cards,
  investments = [],
  documents = [],
}: {
  chatId?: string
  onReady: (notice: FinGrowNotification) => void
  profile: string | number
  transactions: FinGrowTransaction[]
  accounts: FinGrowAccount[]
  cards: FinGrowCard[]
  investments?: FinGrowInvestmentHolding[]
  documents?: FinGrowDocument[]
  enabled?: boolean
}) {
  const storageKey = `fingrow:ai_chats:${String(profile || 'default')}`
  const [isOnline, setIsOnline] = useState(() =>
    typeof navigator !== 'undefined' ? navigator.onLine : true,
  )
  const [sessions, setSessions] = useState<AiChatSession[]>(() =>
    desktopStore.getPrivateUiCache<AiChatSession[]>(storageKey) ?? [],
  )
  const [activeSessionId, setActiveSessionId] = useState<string | null>(null)
  const [chatTransitionKey, setChatTransitionKey] = useState(0)
  const [chatHistory, setChatHistory] = useState<
    Array<{ role: 'user' | 'assistant'; text: string; source?: string }>
  >([])
  const [chatInput, setChatInput] = useState('')
  const [chatLoading, setChatLoading] = useState(false)
  const [aiError, setAiError] = useState('')
  const [attachedDocIds, setAttachedDocIds] = useState<string[]>([])
  const [attachPickerOpen, setAttachPickerOpen] = useState(false)
  const [renamingSessionId, setRenamingSessionId] = useState<string | null>(null)
  const [renameDraft, setRenameDraft] = useState('')
  const [openSessionMenuId, setOpenSessionMenuId] = useState<string | null>(null)
  const streamEndRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    streamEndRef.current?.scrollIntoView({ behavior: 'smooth', block: 'end' })
  }, [chatHistory.length, chatLoading])

  useEffect(() => {
    const syncOnline = () =>
      setIsOnline(typeof navigator !== 'undefined' ? navigator.onLine : true)
    syncOnline()
    window.addEventListener('online', syncOnline)
    window.addEventListener('offline', syncOnline)
    return () => {
      window.removeEventListener('online', syncOnline)
      window.removeEventListener('offline', syncOnline)
    }
  }, [])

  const saveSessions = async (next: AiChatSession[]) => {
    setSessions(next)
    try {
      await desktopStore.setPrivateUiCache(storageKey, next)
      return true
    } catch {
      setAiError('Could not save the conversation in your vault.')
      return false
    }
  }

  useEffect(() => {
    if (!chatId) return
    try {
      const fresh = desktopStore.getPrivateUiCache<AiChatSession[]>(storageKey) ?? []
      const selected = fresh.find((item) => item.id === chatId)
      if (selected) {
        setSessions(fresh)
        setActiveSessionId(selected.id)
        setChatHistory(selected.messages)
      }
    } catch {}
  }, [chatId, storageKey])

  const startNewChat = () => {
    setActiveSessionId(null)
    setChatHistory([])
    setChatInput('')
    setAiError('')
    setChatTransitionKey((k) => k + 1)
  }

  const spend = transactions
    .filter((item) => item.type === 'expense')
    .reduce((sum, item) => sum + item.amountMinor, 0)
  const income = transactions
    .filter((item) => item.type === 'income')
    .reduce((sum, item) => sum + item.amountMinor, 0)
  const totalBalanceMinor = accounts.reduce((sum, acc) => sum + acc.balanceMinor, 0)
  const overdueMinor = cards
    .filter(
      (card) =>
        card.paymentDueAt &&
        new Date(card.paymentDueAt).getTime() < Date.now() &&
        card.outstandingMinor > 0,
    )
    .reduce((sum, card) => sum + card.outstandingMinor, 0)
  const investedMinor = investments.reduce(
    (sum, item) => sum + Math.round(item.quantity * item.avgPriceMinor),
    0,
  )
  const investmentCurrentMinor = investments.reduce(
    (sum, item) => sum + Math.round(item.quantity * item.currentPriceMinor),
    0,
  )
  const categoryTotals = transactions
    .filter((item) => item.type === 'expense')
    .reduce<Record<string, number>>(
      (map, item) => ({ ...map, [item.category]: (map[item.category] || 0) + item.amountMinor }),
      {},
    )
  const sortedCategories = Object.entries(categoryTotals).sort((a, b) => b[1] - a[1])
  const top = sortedCategories[0]

  const sendPrompt = async (promptText: string) => {
    const generation = desktopStore.currentUnlockGeneration()
    const question = promptText.trim()
    if (!isOnline || !question || chatLoading) return
    const selectedDocs = documents.filter((d) => attachedDocIds.includes(String(d.id)))
    const displayPrompt =
      selectedDocs.length > 0
        ? `${question}\n\n[Attached: ${selectedDocs.map((d) => d.title).join(', ')}]`
        : question
    const nextHistory = [...chatHistory, { role: 'user' as const, text: displayPrompt }]
    setChatHistory(nextHistory)
    setChatInput('')
    setAttachPickerOpen(false)
    setChatLoading(true)
    setAiError('')

    const attachedDocuments =
      attachedDocIds.length > 0 ? await prepareChatAttachmentsAction(attachedDocIds) : []

    const res = await askAiInsightsOnBackend({
      question,
      history: nextHistory.slice(-12).map(({ role, text }) => ({ role, text })),
      attachedDocumentIds: attachedDocIds,
      attachedDocuments,
      summary: {
        currency: accounts[0]?.currency || 'INR',
        totalBalanceMinor,
        monthlyIncomeMinor: income,
        monthlyExpenseMinor: spend,
        overdueMinor,
        investedMinor,
        investmentCurrentMinor,
        holdingsCount: investments.length,
        accountCount: accounts.length,
        cardCount: cards.length,
        topCategories: sortedCategories.slice(0, 5).map(([category, amountMinor]) => ({
          category,
          amountMinor,
        })),
      },
    })
    setChatLoading(false)
    setAttachedDocIds([])
    const assistantReply =
      res.ok && res.reply
        ? { role: 'assistant' as const, text: res.reply, source: res.source }
        : {
            role: 'assistant' as const,
            text:
              res.error ||
              'FinGrow AI is temporarily unavailable while our model service reconnects. This will be fixed within minutes—please try again shortly.',
            source: 'service-unavailable',
          }
    if (!desktopStore.isUnlocked() || desktopStore.currentUnlockGeneration() !== generation) return
    const updatedHistory = [...nextHistory, assistantReply]
    setChatHistory(updatedHistory)

    const sessionId = activeSessionId || crypto.randomUUID()
    setActiveSessionId(sessionId)
    const existingIdx = sessions.findIndex((s) => s.id === sessionId)
    const sessionObj: AiChatSession = {
      id: sessionId,
      title: existingIdx >= 0 ? sessions[existingIdx].title : question.slice(0, 64),
      createdAt: existingIdx >= 0 ? sessions[existingIdx].createdAt : new Date().toISOString(),
      messages: updatedHistory,
    }
    const nextSessions =
      existingIdx >= 0
        ? sessions.map((s) => (s.id === sessionId ? sessionObj : s))
        : [sessionObj, ...sessions]
    const saved = await saveSessions(nextSessions)
    if (saved && res.ok && res.reply) onReady({ id: 'chat-' + crypto.randomUUID(), category: 'insight',
      title: 'FinGrow AI replied', description: 'Open the conversation.',
      timeAgo: 'Just now', unread: true, section: 'Insights', targetId: sessionId })
  }

  const [tradeOpen, setTradeOpen] = useState(false)
  const [tradeInput, setTradeInput] = useState('')
  const [trade, setTrade] = useState<Record<string, string | number> | null>(null)
  const [tradeError, setTradeError] = useState('')
  const [tradeBusy, setTradeBusy] = useState(false)
  const requestTrade = async (save: boolean) => {
    setTradeBusy(true)
    setTradeError('')
    try {
      if (!save) {
        const creds = getCloudSyncCredentials()
        if (!creds) throw new Error('Sign in online to use portfolio drafts.')
        const response = await fetch(getBackendBaseUrl() + '/v1/insights/portfolio-draft', {
          method: 'POST', headers: { 'Content-Type': 'application/json', Authorization: 'Bearer ' + creds.accessToken },
          body: JSON.stringify({ description: tradeInput }), signal: AbortSignal.timeout(55000),
        })
        const data = await response.json()
        if (!response.ok) throw new Error(data.error)
        setTrade(data)
        return
      }
      if (!trade) return
      const existing = investments.filter((holding) => holding.symbol === trade.symbol &&
        holding.exchange === trade.exchange && holding.currency === trade.currency)
      if (existing.length > 1) throw new Error('Multiple holdings match. Record the purchase on the intended holding.')
      const form = new FormData()
      for (const [key, value] of Object.entries({
        ...trade, profile, assetType: 'stock', avgPrice: trade.price, price: trade.price,
        purchaseDate: trade.date, occurredAt: trade.date, action: 'buy', holdingId: existing[0]?.id ?? '',
      })) form.set(key, String(value))
      const result = await (existing.length ? recordInvestmentTransactionAction(form) : createInvestmentHoldingAction(form))
      if (!result.ok) throw new Error(result.error)
      setTrade(null)
      setTradeInput('')
      setTradeOpen(false)
    } catch (error) { setTradeError(error instanceof Error ? error.message : 'Unable to prepare the purchase.') }
    finally { setTradeBusy(false) }
  }

  return (
    <>
      {tradeOpen && <Modal title="Draft a portfolio purchase" eyebrow="FINGROW AI" onClose={() => { if (!tradeBusy) setTradeOpen(false) }}>
        <textarea aria-label="Purchase description" value={tradeInput} disabled={tradeBusy}
          onChange={(event) => { setTradeInput(event.target.value); setTrade(null) }} />
        {trade && <p>{trade.quantity} × {trade.symbol} ({trade.exchange}) at {trade.currency} {trade.price} · {trade.date}</p>}
        {tradeError && <p role="alert">{tradeError}</p>}
        <button className="fg-primary-btn" type="button" disabled={tradeBusy || !tradeInput.trim()}
          onClick={() => void requestTrade(Boolean(trade))}>{tradeBusy ? 'Working…' : trade ? 'Confirm portfolio update' : 'Preview purchase'}</button>
      </Modal>}

      <div className="fg-page-title">
        <div>
          <p className="eyebrow">FINANCIAL HEALTH</p>
          <h1>
            Financial <b className="blue">insights.</b>
          </h1>
          <p>
            Unlimited AI research with FinGrowVL when online, paired with instant local signals.
          </p>
        </div>
        <div>
          <button type="button" className="fg-primary small" onClick={startNewChat}>
            <Icon name="plus" size={14} /> New chat
          </button>
        </div>
      </div>

      {!isOnline && (
        <p className="fg-muted" style={{ marginBottom: '12px' }}>
          Offline mode — local insights remain active; connect to chat with FinGrowVL.
        </p>
      )}

      <section className="fg-chat-shell">
        <div key={chatTransitionKey} className="fg-chat-stage">
          {chatHistory.length === 0 ? (
            <div style={{ textAlign: 'center', padding: '24px 12px 12px' }}>
              <span className="fg-panel-icon" style={{ margin: '0 auto 12px' }}>
                <Icon name="spark" size={22} />
              </span>
              <h2 style={{ marginBottom: '6px' }}>What would you like to research?</h2>
              <p className="fg-muted" style={{ maxWidth: '520px', margin: '0 auto 16px' }}>
                Ask any question about your spending, accounts, or investments. Deep analysis with
                FinGrowVL takes 20–60 seconds (up to 4 minutes) and returns a detailed report.
              </p>
              <div style={{ display: 'flex', justifyContent: 'center', gap: '8px', flexWrap: 'wrap' }}>
                {[
                  'Why did my spending change recently?',
                  'Analyze my investments & portfolio performance',
                  'How can I increase my monthly surplus?',
                ].map((samplePrompt) => (
                  <button
                    key={samplePrompt}
                    type="button"
                    className="fg-ghost-btn"
                    disabled={!isOnline || chatLoading}
                    onClick={() => void sendPrompt(samplePrompt)}
                  >
                    {samplePrompt}
                  </button>
                ))}
                <button
                  key="draft-stock-purchase"
                  type="button"
                  className="fg-ghost-btn"
                  onClick={() => setTradeOpen(true)}
                >
                  Draft a stock purchase
                </button>
              </div>
            </div>
          ) : (
            <div className="fg-chat-stream">
              {chatHistory.map((msg, idx) => (
                <div key={`${msg.role}-${idx}`} className={`fg-chat-msg ${msg.role}`}>
                  {msg.role === 'assistant' && (
                    <span className="fg-chat-avatar" aria-hidden="true">
                      <Icon name="spark" size={14} />
                    </span>
                  )}
                  <div className={msg.role === 'user' ? 'fg-chat-bubble-user' : 'fg-chat-bubble-ai'}>
                    {msg.text}
                  </div>
                </div>
              ))}
              {chatLoading && (
                <div className="fg-chat-msg assistant">
                  <span className="fg-chat-avatar" aria-hidden="true">
                    <Icon name="spark" size={14} />
                  </span>
                  <div className="fg-chat-typing" role="status" aria-live="polite">
                    <span className="fg-chat-dot" />
                    <span className="fg-chat-dot" />
                    <span className="fg-chat-dot" />
                    <span style={{ marginLeft: '4px' }}>
                      Researching with FinGrowVL… (20–60s for a detailed report)
                    </span>
                  </div>
                </div>
              )}
              <div ref={streamEndRef} />
            </div>
          )}
        </div>

        {attachedDocIds.length > 0 && (
          <div style={{ display: 'flex', gap: '6px', flexWrap: 'wrap' }}>
            {documents
              .filter((d) => attachedDocIds.includes(String(d.id)))
              .map((doc) => (
                <button
                  key={doc.id}
                  type="button"
                  className="fg-ghost-btn"
                  style={{ fontSize: '12px', padding: '4px 10px' }}
                  onClick={() =>
                    setAttachedDocIds((prev) => prev.filter((id) => id !== String(doc.id)))
                  }
                >
                  <span>
                    <Icon name="file" size={12} /> {doc.title} ×
                  </span>
                </button>
              ))}
          </div>
        )}

        <div className="fg-chat-composer">
          <div className="fg-attach-anchor">
            <button
              type="button"
              className="fg-attach-plus-btn"
              disabled={!isOnline || chatLoading}
              aria-label="Attach uploaded documents"
              title="Attach uploaded documents from Library"
              onClick={() => setAttachPickerOpen((open) => !open)}
            >
              <Icon name="plus" size={16} />
            </button>
            {attachPickerOpen && (
              <div className="fg-attach-popover" role="dialog" aria-label="Attach documents">
                <small className="fg-muted" style={{ fontWeight: 700, display: 'block' }}>
                  ATTACH FROM LIBRARY ({documents.length})
                </small>
                {documents.length === 0 ? (
                  <small className="fg-muted" style={{ display: 'block', marginTop: '6px' }}>
                    No documents uploaded in this profile yet.
                  </small>
                ) : (
                  <div className="fg-attach-grid">
                    {documents.map((doc) => {
                      const isSelected = attachedDocIds.includes(String(doc.id))
                      return (
                        <button
                          key={doc.id}
                          type="button"
                          className={`fg-attach-tile ${isSelected ? 'selected' : ''}`}
                          onClick={() =>
                            setAttachedDocIds((prev) =>
                              isSelected
                                ? prev.filter((id) => id !== String(doc.id))
                                : [...prev.slice(0, 4), String(doc.id)],
                            )
                          }
                        >
                          <div style={{ display: 'flex', justifyContent: 'space-between', width: '100%' }}>
                            <Icon name="file" size={14} />
                            {isSelected && <small style={{ fontWeight: 700 }}>✓</small>}
                          </div>
                          <b
                            style={{
                              width: '100%',
                              overflow: 'hidden',
                              textOverflow: 'ellipsis',
                              whiteSpace: 'nowrap',
                            }}
                          >
                            {doc.title}
                          </b>
                          <small className="fg-muted">{doc.category}</small>
                        </button>
                      )
                    })}
                  </div>
                )}
              </div>
            )}
          </div>
          <label htmlFor="fg-ai-chat-input" className="sr-only">
            Ask FinGrowVL
          </label>
          <textarea
            id="fg-ai-chat-input"
            rows={1}
            value={chatInput}
            disabled={!isOnline || chatLoading}
            onChange={(e) => setChatInput(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault()
                void sendPrompt(chatInput)
              }
            }}
            placeholder={
              isOnline
                ? 'Message FinGrowVL… (Enter to send, Shift+Enter for new line)'
                : 'Connect to the internet to talk to FinGrowVL'
            }
          />
          <button
            type="button"
            className="fg-chat-send"
            aria-label="Send message"
            disabled={!isOnline || chatLoading || !chatInput.trim()}
            onClick={() => void sendPrompt(chatInput)}
          >
            <Icon name="arrow-up-right" size={16} />
          </button>
        </div>
      </section>

      <div style={{ marginBottom: '10px' }}>
        <h2 style={{ marginBottom: '2px' }}>Conversation history</h2>
        <p className="fg-muted">
          {sessions.length > 0
            ? 'Click any past chat to reopen it.'
            : 'Your conversations will appear here.'}
        </p>
      </div>

      {sessions.length > 0 ? (
        <div className="fg-chat-history-list">
          {sessions.map((session) => {
            const isRenaming = renamingSessionId === session.id
            const menuOpen = openSessionMenuId === session.id
            return (
              <div
                key={session.id}
                className="fg-chat-history-row"
                style={{
                  cursor: isRenaming ? 'default' : 'pointer',
                  gap: '10px',
                  position: 'relative',
                  zIndex: menuOpen ? 40 : 1,
                }}
              >
                {isRenaming ? (
                  <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flex: 1, minWidth: 0 }}>
                    <label htmlFor={`fg-rename-${session.id}`} className="sr-only">
                      Rename conversation
                    </label>
                    <input
                      id={`fg-rename-${session.id}`}
                      value={renameDraft}
                      onChange={(e) => setRenameDraft(e.target.value)}
                      onKeyDown={(e) => {
                        if (e.key === 'Enter') {
                          e.preventDefault()
                          const trimmed = renameDraft.trim()
                          if (trimmed) {
                            saveSessions(
                              sessions.map((s) =>
                                s.id === session.id ? { ...s, title: trimmed } : s,
                              ),
                            )
                          }
                          setRenamingSessionId(null)
                          setRenameDraft('')
                        } else if (e.key === 'Escape') {
                          setRenamingSessionId(null)
                          setRenameDraft('')
                        }
                      }}
                      placeholder="Conversation title"
                      style={{ flex: 1, minWidth: 0 }}
                    />
                    <button
                      type="button"
                      className="fg-primary small"
                      onClick={() => {
                        const trimmed = renameDraft.trim()
                        if (trimmed) {
                          saveSessions(
                            sessions.map((s) =>
                              s.id === session.id ? { ...s, title: trimmed } : s,
                            ),
                          )
                        }
                        setRenamingSessionId(null)
                        setRenameDraft('')
                      }}
                    >
                      Save
                    </button>
                    <button
                      type="button"
                      className="fg-ghost-btn"
                      onClick={() => {
                        setRenamingSessionId(null)
                        setRenameDraft('')
                      }}
                    >
                      Cancel
                    </button>
                  </div>
                ) : (
                  <>
                    <button
                      type="button"
                      onClick={() => {
                        setOpenSessionMenuId(null)
                        setActiveSessionId(session.id)
                        setChatHistory(session.messages)
                        setAiError('')
                        setChatTransitionKey((k) => k + 1)
                      }}
                      style={{
                        flex: 1,
                        minWidth: 0,
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'space-between',
                        gap: '12px',
                        textAlign: 'left',
                        background: 'transparent',
                        border: 'none',
                        padding: 0,
                        cursor: 'pointer',
                        color: 'inherit',
                        font: 'inherit',
                      }}
                    >
                      <div style={{ minWidth: 0, flex: 1 }}>
                        <b
                          style={{
                            display: 'block',
                            whiteSpace: 'nowrap',
                            overflow: 'hidden',
                            textOverflow: 'ellipsis',
                          }}
                        >
                          {session.title}
                        </b>
                        <small className="fg-muted">
                          {new Date(session.createdAt).toLocaleDateString()} · {session.messages.length}{' '}
                          messages
                        </small>
                      </div>
                      <span className="fg-pill-neutral" style={{ flexShrink: 0 }}>
                        {activeSessionId === session.id ? 'Active' : 'Open'}
                      </span>
                    </button>
                    <div style={{ position: 'relative', flexShrink: 0 }}>
                      <button
                        type="button"
                        className="fg-ghost-btn"
                        aria-label={`Options for ${session.title}`}
                        aria-expanded={menuOpen}
                        onClick={(e) => {
                          e.stopPropagation()
                          setOpenSessionMenuId((cur) => (cur === session.id ? null : session.id))
                        }}
                        style={{ padding: '4px 8px', fontWeight: 700, letterSpacing: '0.08em' }}
                      >
                        ⋮
                      </button>
                      {menuOpen && (
                        <div
                          style={{
                            position: 'absolute',
                            right: 0,
                            top: 'calc(100% + 6px)',
                            zIndex: 50,
                            minWidth: '140px',
                            background: '#141416',
                            border: '1px solid rgba(15, 23, 42, 0.1)',
                            borderRadius: '10px',
                            boxShadow: '0 10px 25px rgba(15, 23, 42, 0.12)',
                            padding: '6px',
                            display: 'grid',
                            gap: '2px',
                          }}
                        >
                          <button
                            type="button"
                            className="fg-ghost-btn"
                            style={{ width: '100%', justifyContent: 'flex-start', textAlign: 'left' }}
                            onClick={(e) => {
                              e.stopPropagation()
                              setOpenSessionMenuId(null)
                              setRenamingSessionId(session.id)
                              setRenameDraft(session.title)
                            }}
                          >
                            Rename
                          </button>
                          <button
                            type="button"
                            className="fg-ghost-btn"
                            style={{
                              width: '100%',
                              justifyContent: 'flex-start',
                              textAlign: 'left',
                              color: '#f87171',
                            }}
                            onClick={(e) => {
                              e.stopPropagation()
                              setOpenSessionMenuId(null)
                              saveSessions(sessions.filter((s) => s.id !== session.id))
                              if (activeSessionId === session.id) {
                                startNewChat()
                              }
                            }}
                          >
                            Delete
                          </button>
                        </div>
                      )}
                    </div>
                  </>
                )}
              </div>
            )
          })}
        </div>
      ) : (
        <div className="fg-chat-history-list">
          <div className="fg-chat-history-row" style={{ cursor: 'default' }}>
            <div>
              <b>Local snapshot ready</b>
              <small className="fg-muted" style={{ display: 'block' }}>
                {accounts.length} account{accounts.length === 1 ? '' : 's'} · {investments.length}{' '}
                holding{investments.length === 1 ? '' : 's'} ·{' '}
                {top ? `Top spend: ${top[0]} (${money(top[1])})` : 'No expenses recorded yet'}
              </small>
            </div>
            <span className="fg-pill-success">Ready</span>
          </div>
        </div>
      )}
    </>
  )
}

function SettingsPage({
  preferences,
  currentUser,
  profiles = [],
  ambientLight = true,
  onToggleAmbient,
  desktop = false,
}: {
  preferences: FinGrowPreferences | null
  currentUser?: FinGrowUser | null
  profiles?: FinGrowProfile[]
  ambientLight?: boolean
  onToggleAmbient?: (enabled: boolean) => void
  desktop?: boolean
}) {
  const [values, setValues] = useState<FinGrowPreferences>(
    preferences || {
      autoLockMinutes: '3',
      privacyMode: false,
      localAI: false,
      notifications: true,
      density: 'comfortable',
      defaultCurrency: 'INR',
      defaultMarket: 'india',
      quoteRefreshInterval: 'manual',
      billReminderDays: 3,
      sipReminders: true,
      budgetAlerts: true,
    },
  )
  const [confirmWithdraw, setConfirmWithdraw] = useState(false)
  const [confirmDelete, setConfirmDelete] = useState(false)
  const [message, setMessage] = useState('')
  const [legalMessage, setLegalMessage] = useState('')
  const [sessions, setSessions] = useState<BackendSessionInfo[]>([])
  const [sessionsLoaded, setSessionsLoaded] = useState(false)
  const [sessionsMsg, setSessionsMsg] = useState('')
  const [hasRecoveryKey, setHasRecoveryKey] = useState<boolean | null>(null)
  const [generatedRecoveryKey, setGeneratedRecoveryKey] = useState('')
  const [recoveryWrapPassword, setRecoveryWrapPassword] = useState('')
  const [recoveryMsg, setRecoveryMsg] = useState('')
  const [twoFaStatus, setTwoFaStatus] = useState<{
    loaded: boolean
    enabled: boolean
    totpEnabled: boolean
    emailOtpEnabled: boolean
    remainingBackupCodes: number
  }>({ loaded: false, enabled: false, totpEnabled: false, emailOtpEnabled: false, remainingBackupCodes: 0 })
  const [twoFaSetup, setTwoFaSetup] = useState<{
    secret: string
    otpauthUri: string
    backupCodes: string[]
    totpCode: string
    emailOtpEnabled: boolean
  } | null>(null)
  const [twoFaManageCode, setTwoFaManageCode] = useState('')
  const [twoFaChallengeId, setTwoFaChallengeId] = useState('')
  const [twoFaMsg, setTwoFaMsg] = useState('')
  const [pwCurrent, setPwCurrent] = useState('')
  const [pwNext, setPwNext] = useState('')
  const [pw2faCode, setPw2faCode] = useState('')
  const [pw2faChallengeId, setPw2faChallengeId] = useState('')
  const [pwMsg, setPwMsg] = useState('')
  const [backendStatusMsg, setBackendStatusMsg] = useState('')
  const [backupMsg, setBackupMsg] = useState('')
  const [thirdPartyAI, setThirdPartyAI] = useState<boolean>(() => {
    if (typeof window === 'undefined') return false
    try {
      const raw = window.localStorage.getItem('fingrow_consents_accepted')
      return Boolean(raw ? JSON.parse(raw)?.consents?.thirdPartyAI : false)
    } catch {
      return false
    }
  })
  const [pending, startTransition] = useTransition()
  const router = useRouter()

  useEffect(() => {
    if (preferences) setValues(preferences)
  }, [preferences])

  useEffect(() => {
    let active = true
    void getTwoFactorStatusOnBackend().then((res) => {
      if (active && res.ok) {
        setTwoFaStatus({
          loaded: true,
          enabled: Boolean(res.enabled),
          totpEnabled: Boolean(res.totpEnabled),
          emailOtpEnabled: Boolean(res.emailOtpEnabled),
          remainingBackupCodes: Number(res.remainingBackupCodes || 0),
        })
      }
    })
    return () => {
      active = false
    }
  }, [])
  return (
    <>
      <div className="fg-page-title">
        <div>
          <p className="eyebrow">PREFERENCES</p>
          <h1>Settings & privacy</h1>
          <p>Control security, notifications, lighting, and interface density.</p>
        </div>
      </div>
      <section className="fg-settings">
        <label htmlFor="fg-setting-ambient">
          <span>
            <b>Ambient lighting &amp; caustics</b>
            <small>Glass reflections and caustics atmosphere</small>
          </span>
          <input
            id="fg-setting-ambient"
            type="checkbox"
            aria-label="Ambient lighting and caustics"
            checked={ambientLight}
            onChange={(e) => onToggleAmbient?.(e.target.checked)}
          />
        </label>
        <label htmlFor="fg-setting-privacy">
          <span>
            <b>Privacy mode</b>
            <small>Conceal balances, health verdict, and artwork</small>
          </span>
          <input
            id="fg-setting-privacy"
            type="checkbox"
            aria-label="Privacy mode"
            checked={values.privacyMode}
            onChange={(e) => setValues({ ...values, privacyMode: e.target.checked })}
          />
        </label>
        <label htmlFor="fg-setting-third-party-ai">
          <span>
            <b>Third-party AI processing</b>
            <small>Allow documents and anonymized totals to be sent to a hosted AI model</small>
          </span>
          <input
            id="fg-setting-third-party-ai"
            type="checkbox"
            aria-label="Allow third-party AI processing"
            checked={thirdPartyAI}
            onChange={(e) => {
              const enabled = e.target.checked
              setThirdPartyAI(enabled)
              startTransition(async () => {
                let existing: Record<string, boolean> = {
                  transactionalSms: true,
                  encryptedCloudSync: true,
                  localVault: true,
                }
                try {
                  const raw = window.localStorage.getItem('fingrow_consents_accepted')
                  const parsed = raw ? JSON.parse(raw) : null
                  if (parsed?.consents) existing = parsed.consents as Record<string, boolean>
                } catch {}
                const result = await recordConsentAction(
                  {
                    transactionalSms: Boolean(existing.transactionalSms),
                    encryptedCloudSync: Boolean(existing.encryptedCloudSync),
                    localVault: Boolean(existing.localVault),
                    thirdPartyAI: enabled,
                  },
                  currentUser?.email,
                )
                if (!result.ok) {
                  setThirdPartyAI(!enabled)
                  setMessage(result.error || 'Could not update AI processing consent.')
                } else {
                  setMessage(enabled ? 'Third-party AI processing enabled.' : 'Third-party AI processing disabled.')
                }
              })
            }}
          />
        </label>
        <label htmlFor="fg-setting-autolock">
          <span>
            <b>Auto-lock</b>
            <small>Lock after inactivity</small>
          </span>
          <select
            id="fg-setting-autolock"
            aria-label="Auto-lock"
            value={values.autoLockMinutes}
            onChange={(e) =>
              setValues({ ...values, autoLockMinutes: e.target.value as '1' | '3' | '5' | '10' | '30' })
            }
          >
            <option value="1">1 minute</option>
            <option value="3">3 minutes (Recommended)</option>
            <option value="5">5 minutes</option>
            <option value="10">10 minutes</option>
            <option value="30">30 minutes</option>
          </select>
        </label>
        <label htmlFor="fg-setting-notifications">
          <span>
            <b>Notifications</b>
            <small>Security and payment reminders</small>
          </span>
          <input
            id="fg-setting-notifications"
            type="checkbox"
            aria-label="Notifications"
            checked={values.notifications}
            onChange={(e) => setValues({ ...values, notifications: e.target.checked })}
          />
        </label>
        <label htmlFor="fg-setting-density">
          <span>
            <b>Interface density</b>
            <small>Adjust spacing for this workspace</small>
          </span>
          <select
            id="fg-setting-density"
            aria-label="Interface density"
            value={values.density}
            onChange={(event) =>
              setValues({ ...values, density: event.target.value as 'comfortable' | 'compact' })
            }
          >
            <option value="comfortable">Comfortable</option>
            <option value="compact">Compact</option>
          </select>
        </label>
        <label htmlFor="fg-setting-localai">
          <span>
            <b>Local insights</b>
            <small>Use only the records in this workspace</small>
          </span>
          <input
            id="fg-setting-localai"
            type="checkbox"
            aria-label="Local insights"
            checked={values.localAI}
            onChange={(e) => setValues({ ...values, localAI: e.target.checked })}
          />
        </label>
        <label htmlFor="fg-setting-currency">
          <span>
            <b>Default currency</b>
            <small>Primary display currency for Net Worth &amp; Investments</small>
          </span>
          <select
            id="fg-setting-currency"
            value={values.defaultCurrency || 'INR'}
            onChange={(e) => setValues({ ...values, defaultCurrency: e.target.value })}
          >
            {currencyCodes.map((code) => <option key={code} value={code}>{code}</option>)}
          </select>
        </label>
        <label htmlFor="fg-setting-market">
          <span>
            <b>Default market region</b>
            <small>Pre-selected market when searching Stocks &amp; ETFs</small>
          </span>
          <select
            id="fg-setting-market"
            value={values.defaultMarket || 'india'}
            onChange={(e) => setValues({ ...values, defaultMarket: e.target.value as 'india' | 'us' | 'all' })}
          >
            <option value="india">Indian Market (NSE / BSE / AMFI)</option>
            <option value="us">US Market (NASDAQ / NYSE)</option>
            <option value="all">All Markets (Global)</option>
          </select>
        </label>
        <label htmlFor="fg-setting-quote-refresh">
          <span>
            <b>Live quote auto-refresh</b>
            <small>Control when market &amp; bullion prices sync</small>
          </span>
          <select
            id="fg-setting-quote-refresh"
            value={values.quoteRefreshInterval || 'manual'}
            onChange={(e) =>
              setValues({ ...values, quoteRefreshInterval: e.target.value as 'manual' | '5m' | 'launch' })
            }
          >
            <option value="manual">Manual only</option>
            <option value="launch">On workspace launch</option>
            <option value="5m">Every 5 minutes</option>
          </select>
        </label>
        <label htmlFor="fg-setting-bill-days">
          <span>
            <b>Card bill reminder threshold</b>
            <small>Days before payment due date to surface alerts</small>
          </span>
          <select
            id="fg-setting-bill-days"
            value={String(values.billReminderDays ?? 3)}
            onChange={(e) => setValues({ ...values, billReminderDays: Number(e.target.value) })}
          >
            <option value="1">1 day before</option>
            <option value="3">3 days before</option>
            <option value="7">7 days before</option>
            <option value="14">14 days before</option>
          </select>
        </label>
        <label htmlFor="fg-setting-sip-rem">
          <span>
            <b>SIP &amp; recurring alerts</b>
            <small>Notify when monthly SIPs or recurring bills are due</small>
          </span>
          <input
            id="fg-setting-sip-rem"
            type="checkbox"
            checked={values.sipReminders !== false}
            onChange={(e) => setValues({ ...values, sipReminders: e.target.checked })}
          />
        </label>
        <label htmlFor="fg-setting-budget-alerts">
          <span>
            <b>Monthly budget overspend alerts</b>
            <small>Highlight categories exceeding their monthly cap</small>
          </span>
          <input
            id="fg-setting-budget-alerts"
            type="checkbox"
            checked={values.budgetAlerts !== false}
            onChange={(e) => setValues({ ...values, budgetAlerts: e.target.checked })}
          />
        </label>
        <button
          className="fg-primary"
          disabled={pending}
          onClick={() => {
            const data = new FormData()
            Object.entries(values).forEach(([key, value]) => data.set(key, String(value)))
            startTransition(async () => {
              const result = await updatePreferencesAction(data)
              setMessage(result.ok ? 'Preferences saved.' : result.error || 'Unable to save.')
              if (result.ok) router.refresh()
            })
          }}
        >
          {pending ? 'Saving…' : 'Save preferences'}
        </button>
        {message && (
          <p className="fg-preferences-message" role="status" aria-live="polite">
            <Icon name="check" size={16} />
            {message}
          </p>
        )}
      </section>

      <div className="fg-page-title" style={{ marginTop: '36px' }}>
        <div>
          <p className="eyebrow">TWO-FACTOR AUTHENTICATION &amp; VAULT PASSWORD</p>
          <h2>2FA, Backup Codes &amp; Master Password</h2>
          <p>
            Required for major security changes (like changing your master password). Ten one-time
            backup codes are compulsory when enabling 2FA.
          </p>
        </div>
      </div>
      <section className="fg-settings" style={{ gap: '16px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '10px' }}>
          <div>
            <b>2-Step Verification ({twoFaStatus.enabled ? 'Enabled' : 'Disabled'})</b>
            <small className="fg-muted" style={{ display: 'block' }}>
              {twoFaStatus.enabled
                ? `Authenticator: ${twoFaStatus.totpEnabled ? 'On' : 'Off'} · Email OTP: ${twoFaStatus.emailOtpEnabled ? 'On' : 'Off'} · ${twoFaStatus.remainingBackupCodes}/10 backup codes remaining`
                : 'Protect master password changes with Google Authenticator + Email OTP + 10 backup codes.'}
            </small>
          </div>
          {!twoFaStatus.enabled ? (
            <button
              type="button"
              className="fg-primary small"
              onClick={async () => {
                setTwoFaMsg('')
                const res = await setupTwoFactorOnBackend()
                if (!res.ok || !res.secret || !res.backupCodes) {
                  setTwoFaMsg(res.error || 'Unable to start 2FA setup.')
                  return
                }
                setTwoFaSetup({
                  secret: res.secret,
                  otpauthUri: res.otpauthUri || '',
                  backupCodes: res.backupCodes,
                  totpCode: '',
                  emailOtpEnabled: true,
                })
              }}
            >
              Set up 2FA
            </button>
          ) : (
            <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap', alignItems: 'center' }}>
              <input
                value={twoFaManageCode}
                onChange={(e) => setTwoFaManageCode(e.target.value)}
                placeholder="2FA / Backup code"
                style={{ width: '160px' }}
              />
              <button
                type="button"
                className="fg-ghost-btn"
                onClick={async () => {
                  const otpRes = await sendTwoFactorEmailOtpOnBackend()
                  if (otpRes.ok && otpRes.challengeId) {
                    setTwoFaChallengeId(otpRes.challengeId)
                    setTwoFaMsg('Email OTP sent to your account email.')
                  } else {
                    setTwoFaMsg(otpRes.error || 'Could not send Email OTP.')
                  }
                }}
              >
                Send Email OTP
              </button>
              <button
                type="button"
                className="fg-secondary small"
                onClick={async () => {
                  const res = await regenerateBackupCodesOnBackend({
                    twoFactorCode: twoFaManageCode.trim(),
                    twoFactorChallengeId: twoFaChallengeId || undefined,
                  })
                  if (!res.ok || !res.backupCodes) {
                    setTwoFaMsg(res.error || 'Verification failed.')
                    return
                  }
                  setTwoFaSetup({
                    secret: '',
                    otpauthUri: '',
                    backupCodes: res.backupCodes,
                    totpCode: '',
                    emailOtpEnabled: true,
                  })
                  setTwoFaStatus((s) => ({ ...s, remainingBackupCodes: 10 }))
                  setTwoFaMsg('10 new backup codes generated. Save them now!')
                }}
              >
                New 10 Backup Codes
              </button>
              <button
                type="button"
                className="fg-ghost-btn"
                style={{ color: '#f87171' }}
                onClick={async () => {
                  const res = await disableTwoFactorOnBackend({
                    twoFactorCode: twoFaManageCode.trim(),
                    twoFactorChallengeId: twoFaChallengeId || undefined,
                  })
                  if (!res.ok) {
                    setTwoFaMsg(res.error || 'Verification failed.')
                    return
                  }
                  setTwoFaStatus({ loaded: true, enabled: false, totpEnabled: false, emailOtpEnabled: false, remainingBackupCodes: 0 })
                  setTwoFaManageCode('')
                  setTwoFaMsg('2FA disabled.')
                }}
              >
                Disable 2FA
              </button>
            </div>
          )}
        </div>

        {twoFaSetup && (
          <div style={{ background: '#1c1c1f', padding: '14px', borderRadius: '12px', border: '1px solid rgba(15, 23, 42, 0.08)', display: 'grid', gap: '10px' }}>
            {twoFaSetup.secret && (
              <div>
                <b>1. Add this key to Google Authenticator:</b>
                <code style={{ display: 'block', marginTop: '4px', wordBreak: 'break-all' }}>{twoFaSetup.secret}</code>
              </div>
            )}
            <div>
              <b>{twoFaSetup.secret ? '2. ' : ''}Save your 10 Compulsory Backup Codes:</b>
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: '4px 16px', marginTop: '6px', fontFamily: 'monospace', fontSize: '13px' }}>
                {twoFaSetup.backupCodes.map((c) => (
                  <span key={c}>{c}</span>
                ))}
              </div>
            </div>
            {twoFaSetup.secret && (
              <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap', alignItems: 'center' }}>
                <input
                  value={twoFaSetup.totpCode}
                  onChange={(e) => setTwoFaSetup({ ...twoFaSetup, totpCode: e.target.value })}
                  placeholder="6-digit Authenticator code"
                  maxLength={6}
                  style={{ width: '200px' }}
                />
                <label style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', padding: 0, border: 0 }}>
                  <input
                    type="checkbox"
                    checked={twoFaSetup.emailOtpEnabled}
                    onChange={(e) => setTwoFaSetup({ ...twoFaSetup, emailOtpEnabled: e.target.checked })}
                  />
                  <span>Also allow Email OTP</span>
                </label>
                <button
                  type="button"
                  className="fg-primary small"
                  onClick={async () => {
                    const res = await enableTwoFactorOnBackend({
                      secret: twoFaSetup.secret,
                      totpCode: twoFaSetup.totpCode.trim() || undefined,
                      emailOtpEnabled: twoFaSetup.emailOtpEnabled,
                      backupCodes: twoFaSetup.backupCodes,
                    })
                    if (!res.ok) {
                      setTwoFaMsg(res.error || 'Could not enable 2FA.')
                      return
                    }
                    setTwoFaStatus({
                      loaded: true,
                      enabled: true,
                      totpEnabled: Boolean(twoFaSetup.totpCode.trim()),
                      emailOtpEnabled: twoFaSetup.emailOtpEnabled,
                      remainingBackupCodes: 10,
                    })
                    setTwoFaSetup(null)
                    setTwoFaMsg('2FA enabled with 10 compulsory backup codes!')
                  }}
                >
                  Confirm &amp; Enable 2FA
                </button>
                <button type="button" className="fg-ghost-btn" onClick={() => setTwoFaSetup(null)}>
                  Cancel
                </button>
              </div>
            )}
          </div>
        )}
        {twoFaMsg && <p className="fg-preferences-message" style={{ margin: 0 }}>{twoFaMsg}</p>}

        <div style={{ borderTop: '1px solid rgba(15, 23, 42, 0.08)', paddingTop: '14px', display: 'grid', gap: '10px' }}>
          <b>Change Vault Password &amp; Sync Recovery Key</b>
          <div className="fg-password-change-form">
            <label className="fg-input-group">
              <span className="fg-input-label">CURRENT MASTER PASSWORD</span>
              <div className="fg-input-box">
                <span className="fg-input-icon-lock">
                  <Icon name="lock" size={17} />
                </span>
                <input
                  type="password"
                  autoComplete="current-password"
                  value={pwCurrent}
                  onChange={(e) => setPwCurrent(e.target.value)}
                  placeholder="Enter your current master password"
                />
              </div>
            </label>
            <label className="fg-input-group">
              <span className="fg-input-label">NEW MASTER PASSWORD</span>
              <div className="fg-input-box">
                <span className="fg-input-icon-lock">
                  <Icon name="lock" size={17} />
                </span>
                <input
                  type="password"
                  autoComplete="new-password"
                  value={pwNext}
                  onChange={(e) => setPwNext(e.target.value)}
                  placeholder="Enter a new master password (8+ characters)"
                />
              </div>
            </label>
          </div>
          {twoFaStatus.enabled && (
            <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap', alignItems: 'center' }}>
              <input
                value={pw2faCode}
                onChange={(e) => setPw2faCode(e.target.value)}
                placeholder="2FA Code (Authenticator / Email OTP / Backup Code)"
                style={{ flex: '1 1 240px' }}
              />
              <button
                type="button"
                className="fg-ghost-btn"
                onClick={async () => {
                  const res = await sendTwoFactorEmailOtpOnBackend()
                  if (res.ok && res.challengeId) {
                    setPw2faChallengeId(res.challengeId)
                    setPwMsg('2FA Email OTP sent.')
                  } else {
                    setPwMsg(res.error || 'Unable to send Email OTP.')
                  }
                }}
              >
                Send Email OTP
              </button>
            </div>
          )}
          <div>
            <button
              type="button"
              className="fg-secondary small"
              disabled={pending}
              onClick={() => {
                const fd = new FormData()
                fd.set('currentPassword', pwCurrent)
                fd.set('newPassword', pwNext)
                if (pw2faCode.trim()) fd.set('twoFactorCode', pw2faCode.trim())
                if (pw2faChallengeId) fd.set('twoFactorChallengeId', pw2faChallengeId)
                startTransition(async () => {
                  const res = await changeVaultPasswordAction(fd)
                  if (res.ok) {
                    setPwCurrent('')
                    setPwNext('')
                    setPw2faCode('')
                    setPwMsg('Vault password & sync key updated successfully.')
                  } else {
                    setPwMsg(res.error || 'Unable to change password.')
                  }
                })
              }}
            >
              Update Master Password
            </button>
          </div>
          {pwMsg && <p className="fg-preferences-message" style={{ margin: 0 }}>{pwMsg}</p>}
        </div>

        <div style={{ borderTop: '1px solid rgba(15, 23, 42, 0.08)', paddingTop: '14px', display: 'grid', gap: '10px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '8px' }}>
            <div>
              <b>Recovery Key Backup {hasRecoveryKey === true ? '(Configured)' : hasRecoveryKey === false ? '(Not set)' : ''}</b>
              <small className="fg-muted" style={{ display: 'block' }}>
                Generate a recovery key to reset your password offline on this device.
              </small>
            </div>
            <div style={{ display: 'flex', gap: '8px' }}>
              <button
                type="button"
                className="fg-ghost-btn"
                onClick={() => setHasRecoveryKey(Boolean(currentUser?.email && hasLocalRecoveryKey(currentUser.email)))}
              >
                Check Status
              </button>
              <button
                type="button"
                className="fg-secondary small"
                onClick={() => {
                  setGeneratedRecoveryKey(generateRecoveryKey())
                  setRecoveryMsg('Save this recovery key in a safe place before enabling it.')
                }}
              >
                Generate Recovery Key
              </button>
            </div>
          </div>
          {generatedRecoveryKey && (
            <div style={{ padding: '10px 12px', borderRadius: '8px', background: '#1c1c1f', border: '1px solid #3f3f46', display: 'grid', gap: '8px' }}>
              <code style={{ wordBreak: 'break-all', fontSize: '12.5px', fontWeight: 600 }}>{generatedRecoveryKey}</code>
              <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap', alignItems: 'center' }}>
                <input
                  type="password"
                  value={recoveryWrapPassword}
                  onChange={(e) => setRecoveryWrapPassword(e.target.value)}
                  placeholder="Enter master password to wrap key"
                  style={{ flex: '1 1 220px' }}
                />
                <button
                  type="button"
                  className="fg-primary small"
                  disabled={pending}
                  onClick={() => {
                    startTransition(async () => {
                      const res = await setupRecoveryKeyAction(recoveryWrapPassword, generatedRecoveryKey)
                      if (res.ok) {
                        setHasRecoveryKey(true)
                        setRecoveryWrapPassword('')
                        setRecoveryMsg('Recovery key enabled on this device. Keep your copy somewhere safe.')
                      } else {
                        setRecoveryMsg(res.error || 'Could not wrap recovery key.')
                      }
                    })
                  }}
                >
                  Enable recovery key
                </button>
              </div>
            </div>
          )}
          {recoveryMsg && <p className="fg-preferences-message" style={{ margin: 0 }}>{recoveryMsg}</p>}
        </div>

        <div style={{ borderTop: '1px solid rgba(15, 23, 42, 0.08)', paddingTop: '14px', display: 'grid', gap: '10px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '8px' }}>
            <div>
              <b>Active Device Sessions</b>
              <small className="fg-muted" style={{ display: 'block' }}>
                Inspect signed-in devices, refresh the current token, or revoke remote sessions.
              </small>
            </div>
            <div style={{ display: 'flex', gap: '8px' }}>
              <button
                type="button"
                className="fg-ghost-btn"
                onClick={async () => {
                  const r = await refreshTokenOnBackend()
                  setSessionsMsg(r.ok ? 'Current session token rotated cleanly.' : r.error || 'Refresh failed.')
                }}
              >
                Refresh Token
              </button>
              <button
                type="button"
                className="fg-secondary small"
                onClick={async () => {
                  const res = await listSessionsOnBackend()
                  if (res.ok) {
                    setSessions(res.sessions ?? [])
                    setSessionsLoaded(true)
                    setSessionsMsg('')
                  } else {
                    setSessionsMsg(res.error || 'Unable to load sessions.')
                  }
                }}
              >
                {sessionsLoaded ? 'Reload Sessions' : 'View Active Devices'}
              </button>
            </div>
          </div>
          {sessionsLoaded && (
            <div style={{ display: 'grid', gap: '6px' }}>
              {sessions.length === 0 ? (
                <small className="fg-muted">No active cloud sessions found.</small>
              ) : (
                sessions.map((s) => (
                  <div key={s.id} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '8px 10px', borderRadius: '8px', border: '1px solid rgba(15,23,42,0.08)' }}>
                    <div>
                      <b>{s.deviceName}</b> <small className="fg-muted">({s.platform}){s.current ? ' · Current device' : ''}</small>
                      <small className="fg-muted" style={{ display: 'block' }}>
                        Last active: {new Date(s.lastUsedAt).toLocaleString()}
                      </small>
                    </div>
                    {!s.current && (
                      <button
                        type="button"
                        className="fg-ghost-btn"
                        style={{ color: '#f87171' }}
                        onClick={async () => {
                          const r = await revokeSessionOnBackend(s.id)
                          if (r.ok) {
                            setSessions((prev) => prev.filter((item) => item.id !== s.id))
                            setSessionsMsg('Device session revoked.')
                          } else {
                            setSessionsMsg(r.error || 'Revoke failed.')
                          }
                        }}
                      >
                        Revoke
                      </button>
                    )}
                  </div>
                ))
              )}
            </div>
          )}
          {sessionsMsg && <p className="fg-preferences-message" style={{ margin: 0 }}>{sessionsMsg}</p>}
        </div>
      </section>

      <div className="fg-page-title" style={{ marginTop: '36px' }}>
        <div>
          <p className="eyebrow">BACKUP &amp; DIAGNOSTICS</p>
          <h2>Data Backup, Restore &amp; Connection</h2>
          <p>Export or restore your workspace snapshot, clear cached AI history, or test backend connectivity.</p>
        </div>
      </div>
      <section className="fg-settings" style={{ gap: '12px' }}>
        <div style={{ display: 'flex', gap: '10px', flexWrap: 'wrap', alignItems: 'center' }}>
          <button
            type="button"
            className="fg-secondary small"
            onClick={async () => {
              const res = await exportVaultDataAction()
              if (!res.ok || !res.data) {
                setBackupMsg(res.error || 'Unable to export backup.')
                return
              }
              const blob = new Blob([res.data], { type: 'application/json' })
              const url = URL.createObjectURL(blob)
              const a = document.createElement('a')
              a.href = url
              a.download = `fingrow-backup-${new Date().toISOString().slice(0, 10)}.json`
              document.body.appendChild(a)
              a.click()
              document.body.removeChild(a)
              URL.revokeObjectURL(url)
              setBackupMsg('Vault backup downloaded.')
            }}
          >
            Export Vault Backup (JSON)
          </button>
          <label className="fg-secondary small" style={{ cursor: 'pointer', display: 'inline-flex', alignItems: 'center', margin: 0 }}>
            <span>Restore Backup (JSON)</span>
            <input
              type="file"
              accept=".json,application/json"
              style={{ display: 'none' }}
              onChange={async (e) => {
                const file = e.target.files?.[0]
                if (!file) return
                const raw = await file.text()
                const res = await restoreVaultBackupAction(raw)
                setBackupMsg(res.ok ? 'Backup restored into vault.' : res.error || 'Restore failed.')
                if (res.ok) router.refresh()
                e.target.value = ''
              }}
            />
          </label>
          <button
            type="button"
            className="fg-ghost-btn"
            onClick={async () => {
              try {
                await desktopStore.mutate((draft) => {
                  for (const p of profiles) {
                    if (draft.privateUiCache) delete draft.privateUiCache[`fingrow:ai_chats:${String(p.id)}`]
                  }
                })
                setBackupMsg('Cached AI conversation history cleared.')
              } catch {
                setBackupMsg('Unable to clear AI chat cache.')
              }
            }}
          >
            Clear AI Chat History
          </button>
          <button
            type="button"
            className="fg-ghost-btn"
            onClick={async () => {
              try {
                const res = await fetch(`${getBackendBaseUrl()}/health`)
                setBackendStatusMsg(res.ok ? 'FinGrow Backend & Quote API: Online' : `Backend returned HTTP ${res.status}`)
              } catch {
                setBackendStatusMsg('FinGrow Backend unreachable right now.')
              }
            }}
          >
            Test Backend Connection
          </button>
        </div>
        {(backupMsg || backendStatusMsg) && (
          <p className="fg-preferences-message" style={{ margin: 0 }}>
            {backupMsg || backendStatusMsg}
          </p>
        )}
      </section>

      <div className="fg-page-title" style={{ marginTop: '36px' }}>
        <div>
          <p className="eyebrow">ACCOUNT</p>
          <h2>Account &amp; data</h2>
          <p>
            {desktop
              ? 'Encrypted snapshots sync in the background whenever you are online. Permanently remove your account and local vault here.'
              : 'Settings are saved to this workspace. Encrypted snapshot sync and local vault deletion are available in the FinGrow Desktop app.'}
          </p>
        </div>
      </div>
      <section className="fg-settings">
        {confirmDelete && (
          <div className="fg-privacy-permission-card" style={{ background: '#2a1416', borderColor: '#fee2e2', display: 'flex', flexDirection: 'column', alignItems: 'flex-start', gap: '8px' }}>
            <b style={{ color: '#f87171' }}>Permanently delete account and erase all data?</b>
            <small style={{ color: '#dc2626' }}>
              This action is permanent and irreversible. All server accounts and cloud snapshots will be destroyed, and your local vault on this machine will be completely wiped.
            </small>
            <div style={{ display: 'flex', gap: '8px', marginTop: '4px' }}>
              <button
                type="button"
                className="fg-primary small"
                style={{ background: '#dc2626', borderColor: '#f87171' }}
                onClick={async () => {
                  await deleteAccountPermanentlyAction()
                  window.location.reload()
                }}
              >
                Yes, permanently delete
              </button>
              <button type="button" className="fg-secondary small" onClick={() => setConfirmDelete(false)}>
                Cancel
              </button>
            </div>
          </div>
        )}

        {confirmWithdraw && (
          <div className="fg-privacy-permission-card" style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-start', gap: '8px' }}>
            <b>Withdraw privacy &amp; AI processing consent?</b>
            <small>
              Cloud sync and third-party AI processing will be revoked immediately. Your local encrypted vault remains intact on this device.
            </small>
            <div style={{ display: 'flex', gap: '8px', marginTop: '4px' }}>
              <button
                type="button"
                className="fg-primary small"
                onClick={async () => {
                  const res = await withdrawConsentAction()
                  setConfirmWithdraw(false)
                  setLegalMessage(res.ok ? 'Consent withdrawn and cloud sync disconnected.' : res.error || 'Unable to withdraw consent.')
                  if (res.ok) router.refresh()
                }}
              >
                Confirm withdraw consent
              </button>
              <button type="button" className="fg-secondary small" onClick={() => setConfirmWithdraw(false)}>
                Cancel
              </button>
            </div>
          </div>
        )}

        <div style={{ display: 'flex', gap: '10px', flexWrap: 'wrap' }}>
          <button
            type="button"
            className="fg-secondary small"
            onClick={() => setConfirmWithdraw(true)}
          >
            Withdraw consent &amp; pause cloud sync
          </button>
          <button
            type="button"
            className="fg-secondary small"
            style={{ color: '#ef4444', borderColor: '#fca5a5' }}
            onClick={() => setConfirmDelete(true)}
          >
            <Icon name="lock" size={14} /> Permanently delete account &amp; data
          </button>
        </div>

        {legalMessage && (
          <p className="fg-preferences-message" role="status" aria-live="polite" style={{ marginTop: '14px' }}>
            <Icon name="check" size={16} />
            {legalMessage}
          </p>
        )}
      </section>
      <div className="fg-credit">
        <span className="fg-credit-version">FinGrow v1.0.0</span>
        <span className="fg-credit-label">Made by</span>
        <a
          className="fg-credit-logo-link"
          href="https://github.com/Thrytes"
          target="_blank"
          rel="noopener noreferrer"
          aria-label="THRYTES on GitHub (opens in a new tab)"
          onClick={(event) => {
            event.preventDefault()
            void openExternalLink('https://github.com/Thrytes')
          }}
        >
          <img className="fg-credit-logo" src="/brand/thrytes.svg" alt="THRYTES" />
        </a>
      </div>
    </>
  )
}

type FinGrowNotification = {
  section?: string
  targetId?: string
  id: string
  category: 'security' | 'bill' | 'doc' | 'split' | 'insight'
  title: string
  description: string
  timeAgo: string
  unread: boolean
}

const buildNotifications = (
  cards: FinGrowCard[],
  documents: FinGrowDocument[],
): FinGrowNotification[] => {
  const now = Date.now()
  const notices: FinGrowNotification[] = []
  for (const card of cards) {
    if (!card.paymentDueAt || card.outstandingMinor <= 0) continue
    const days = Math.ceil((new Date(card.paymentDueAt).getTime() - now) / 86400000)
    if (days < -90 || days > 30) continue
    const dueText =
      days < 0
        ? `${Math.abs(days)} day${Math.abs(days) === 1 ? '' : 's'} overdue`
        : days === 0
          ? 'due today'
          : `due in ${days} day${days === 1 ? '' : 's'}`
    notices.push({
      id: `card-${card.id}-${card.paymentDueAt}`,
      section: 'Cards',
      targetId: String(card.id),
      category: 'bill',
      title: `${card.nickname} payment due`,
      description: `A saved card balance is ${dueText}.`,
      timeAgo: days < 0 ? 'Overdue' : days === 0 ? 'Today' : `${days}d`,
      unread: true,
    })
  }
  for (const document of documents) {
    if (!document.renewalAt) continue
    const days = Math.ceil((new Date(document.renewalAt).getTime() - now) / 86400000)
    if (days < -90 || days > 60) continue
    const renewalText =
      days < 0
        ? `${Math.abs(days)} day${Math.abs(days) === 1 ? '' : 's'} past due`
        : days === 0
          ? 'today'
          : `in ${days} day${days === 1 ? '' : 's'}`
    notices.push({
      id: `document-${document.id}-${document.renewalAt}`,
      section: 'Documents',
      category: 'doc',
      title: `${document.title} renewal`,
      description: `The saved renewal date is ${renewalText}.`,
      timeAgo: days < 0 ? 'Past due' : days === 0 ? 'Today' : `${days}d`,
      unread: true,
    })
  }
  return notices
}

function formatMinimalSyncError(raw?: string): string {
  const lower = (raw || '').toLowerCase()
  if (lower.includes('expired') || lower.includes('401') || lower.includes('403') || lower.includes('sign in')) {
    return 'Session expired. Sign in again to resume sync.'
  }
  if (lower.includes('decrypt') || lower.includes('password')) {
    return 'Check your master password to unlock cloud sync.'
  }
  return 'Could not sync right now. Tap to retry.'
}

function NotificationDrawer({
  open,
  onClose,
  notifications,
  onMarkRead,
  onMarkAllRead,
  onDismiss,
  onClearAll,
  onOpen,
}: {
  open: boolean
  onClose: () => void
  notifications: FinGrowNotification[]
  onMarkRead: (id: string) => void
  onMarkAllRead: () => void
  onDismiss: (id: string) => void
  onClearAll: () => void
  onOpen: (item: FinGrowNotification) => void
}) {
  const [filter, setFilter] = useState<'all' | 'bills' | 'renewals' | 'updates'>('all')

  useEffect(() => {
    if (!open) return
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') onClose()
    }
    document.addEventListener('keydown', handleKeyDown)
    return () => document.removeEventListener('keydown', handleKeyDown)
  }, [open, onClose])

  const markAllRead = onMarkAllRead
  const dismissNotification = onDismiss
  const clearAll = onClearAll

  const filtered = notifications.filter((n) => {
    if (filter === 'bills') return n.category === 'bill'
    if (filter === 'renewals') return n.category === 'doc'
    if (filter === 'updates') return Boolean(n.section)
    return true
  })

  const unreadCount = notifications.filter((n) => n.unread).length

  if (!open) return null

  return (
    <>
      <div className="fg-drawer-backdrop" role="presentation" onClick={onClose} />
      <aside
        className="fg-notification-drawer"
        role="dialog"
        aria-modal="true"
        aria-label="Notifications"
      >
        <header className="fg-drawer-header">
          <div className="fg-drawer-header-left">
            <h3>Notifications</h3>
            {unreadCount > 0 && <span className="fg-drawer-unread-badge">{unreadCount} new</span>}
          </div>
          <div className="fg-drawer-header-actions">
            {unreadCount > 0 && (
              <button type="button" className="fg-text-btn" onClick={markAllRead}>
                Mark all read
              </button>
            )}
            <button
              type="button"
              className="fg-drawer-close-btn"
              onClick={onClose}
              aria-label="Close notifications"
            >
              <Icon name="x" size={16} />
            </button>
          </div>
        </header>

        <div className="fg-drawer-tabs">
          <button
            type="button"
            className={filter === 'all' ? 'active' : ''}
            onClick={() => setFilter('all')}
          >
            All ({notifications.length})
          </button>
          <button
            type="button"
            className={filter === 'bills' ? 'active' : ''}
            onClick={() => setFilter('bills')}
          >
            Bills
          </button>
          <button
            type="button"
            className={filter === 'renewals' ? 'active' : ''}
            onClick={() => setFilter('renewals')}
          >
            Renewals
          </button>
          <button
            type="button"
            className={filter === 'updates' ? 'active' : ''}
            onClick={() => setFilter('updates')}
          >
            AI & Updates
          </button>
        </div>

        <div className="fg-drawer-body">
          {filtered.map((item) => (
            <article
              key={item.id}
              className={`fg-notif-card ${item.unread ? 'unread' : ''}`}
            >
              <button
                type="button"
                onClick={() => {
                  if (item.section) onOpen(item)
                  if (item.id === 'sync-status-error') {
                    void triggerAutoSync()
                  }
                  if (item.unread) onMarkRead(item.id)
                }}
                style={{
                  display: 'flex',
                  alignItems: 'flex-start',
                  gap: '12px',
                  flex: 1,
                  minWidth: 0,
                  background: 'transparent',
                  border: 0,
                  padding: 0,
                  textAlign: 'left',
                  color: 'inherit',
                  cursor: 'pointer',
                  font: 'inherit',
                }}
              >
                <div className={`fg-notif-icon ${item.category}`}>
                  <Icon
                    name={
                      item.category === 'security'
                        ? 'shield'
                        : item.category === 'bill'
                          ? 'bell'
                          : item.category === 'doc'
                            ? 'file'
                            : item.category === 'split'
                              ? 'users'
                              : 'trend'
                    }
                    size={16}
                  />
                </div>
                <div className="fg-notif-content">
                  <div className="fg-notif-top">
                    <b>{item.title}</b>
                    <time>{item.timeAgo}</time>
                  </div>
                  <p>{item.description}</p>
                </div>
              </button>
              <button
                type="button"
                className="fg-notif-dismiss"
                onClick={() => dismissNotification(item.id)}
                title="Dismiss"
                aria-label="Dismiss notification"
              >
                <Icon name="x" size={12} />
              </button>
            </article>
          ))}

          {filtered.length === 0 && (
            <div className="fg-drawer-empty">
              <span>
                <Icon name="bell" size={28} />
              </span>
              <h4>All caught up!</h4>
              <p>No new notifications at this time.</p>
            </div>
          )}
        </div>

        {notifications.length > 0 && (
          <footer className="fg-drawer-footer">
            <button type="button" className="fg-drawer-clear-btn" onClick={clearAll}>
              Clear all notifications
            </button>
          </footer>
        )}
      </aside>
    </>
  )
}

const nav: Array<[string, IconName]> = [
  ['Overview', 'grid'],
  ['Money', 'money'],
  ['Cards', 'card'],
  ['Investments', 'trend'],
  ['Grow', 'grow'],
  ['Documents', 'file'],
  ['Insights', 'spark'],
]

function AuthenticatedWorkspace({
  currentUser,
  profiles,
  accounts = [],
  cards = [],
  transactions = [],
  preferences = null,
  plans = [],
  splitGroups = [],
  documents = [],
  investments = [],
  investmentTransactions = [],
  valuationSnapshots = [],
  recurringRules = [],
  categoryBudgets = [],
  goalBuckets = [],
  desktop,
  onLock,
}: {
  currentUser: FinGrowUser
  profiles: FinGrowProfile[]
  accounts: FinGrowAccount[]
  cards: FinGrowCard[]
  transactions: FinGrowTransaction[]
  preferences: FinGrowPreferences | null
  plans?: FinGrowPlan[]
  splitGroups?: FinGrowSplitGroup[]
  documents?: FinGrowDocument[]
  investments?: FinGrowInvestmentHolding[]
  investmentTransactions?: FinGrowInvestmentTransaction[]
  valuationSnapshots?: Array<{ id: string; profile: string | number; totalValueMinor: number; totalCostMinor: number; recordedAt: string; note?: string | null }>
  recurringRules?: Array<Record<string, any>>
  categoryBudgets?: Array<Record<string, any>>
  goalBuckets?: Array<Record<string, any>>
  desktop: boolean
  onLock: () => void
}) {
  const [syncStatus, setSyncStatus] = useState<SyncStatusState>(() => getSyncStatus())
  const [active, setActive] = useState('Overview')

  const visibleNav = desktop ? nav : nav.filter(([label]) => label !== 'Investments')
  const [hidden, setHidden] = useState<boolean>(() => Boolean(preferences?.privacyMode))
  const [profileOpen, setProfileOpen] = useState(false)
  const [activeProfile, setActiveProfile] = useState<string | number>(profiles[0]?.id || '')
  const [profileModal, setProfileModal] = useState(false)
  const [completionBanner, setCompletionBanner] = useState<FinGrowNotification | null>(null)
  useEffect(() => {
    if (!completionBanner) return
    const timer = window.setTimeout(() => setCompletionBanner(null), 6000)
    return () => window.clearTimeout(timer)
  }, [completionBanner])
  const [notificationTarget, setNotificationTarget] = useState<FinGrowNotification | null>(null)
  const [completionNotices, setCompletionNotices] = useState<Record<string, FinGrowNotification[]>>(() =>
    desktopStore.getPrivateUiCache('completion-notices') ?? {},
  )
  const [dismissedNotificationIds, setDismissedNotificationIds] = useState<string[]>(() =>
    desktopStore.getPrivateUiCache('notif-dismissed') ?? [],
  )
  const [readNotificationIds, setReadNotificationIds] = useState<string[]>(() =>
    desktopStore.getPrivateUiCache('notif-read') ?? [],
  )
  const notificationCacheInitialized = useRef(false)
  useEffect(() => {
    if (!desktopStore.isUnlocked()) return
    if (!notificationCacheInitialized.current) {
      notificationCacheInitialized.current = true
      try {
        const raw = localStorage.getItem('fingrow:completion-notices')
        if (!raw) return
        const legacy = JSON.parse(raw) as Record<string, FinGrowNotification[]>
        setCompletionNotices((current) => {
          const next = { ...current }
          for (const profile of profiles) {
            const id = String(profile.id)
            if (!next[id] && Array.isArray(legacy[id])) next[id] = legacy[id]
          }
          return next
        })
        for (const [key, setter] of [['notif-dismissed', setDismissedNotificationIds], ['notif-read', setReadNotificationIds]] as const) {
          const ids = JSON.parse(localStorage.getItem('fingrow:' + key) || '[]')
          if (Array.isArray(ids)) setter((current) => Array.from(new Set([...current, ...ids.map(String)])))
        }
        return
      } catch {}
    }
    void desktopStore.mutate((draft) => {
      draft.privateUiCache ??= {}
      draft.privateUiCache['completion-notices'] = completionNotices
      draft.privateUiCache['notif-dismissed'] = dismissedNotificationIds.slice(-200)
      draft.privateUiCache['notif-read'] = readNotificationIds.slice(-200)
    }).then(() => {
      for (const key of ['completion-notices', 'notif-dismissed', 'notif-read']) {
        localStorage.removeItem('fingrow:' + key)
      }
    }).catch(() => {})
  }, [completionNotices, dismissedNotificationIds, readNotificationIds])
  const postCompletion = (item: FinGrowNotification) => {
    setDismissedNotificationIds((ids) => ids.filter((id) => id !== item.id))
    setCompletionNotices((prev) => ({
      ...prev, [noticeProfile]: [item, ...(prev[noticeProfile] ?? []).filter((notice) => notice.id !== item.id)].slice(0, 50),
    }))
    setCompletionBanner(item)
  }
  const [notificationOpen, setNotificationOpen] = useState(false)
  const [notifications, setNotifications] = useState<FinGrowNotification[]>([])
  const [quickTransactionRequest, setQuickTransactionRequest] = useState(0)
  const [searchQuery, setSearchQuery] = useState('')
  const [searchOpen, setSearchOpen] = useState(false)
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false)
  const [clockInstant, setClockInstant] = useState(() => new Date())
  const [ambientLight, setAmbientLight] = useState<boolean>(() => {
    if (typeof window !== 'undefined') {
      return localStorage.getItem('fingrow:ambient') !== 'off'
    }
    return true
  })
  const searchRef = useRef<HTMLInputElement>(null)
  const profileMenuRef = useRef<HTMLDivElement>(null)
  const router = useRouter()
  const [, startLogout] = useTransition()
  const profile = profiles.find((item) => String(item.id) === String(activeProfile)) || profiles[0]
  const noticeProfile = String(profile?.id || '')
  const [consentEnforced, setConsentEnforced] = useState(() => {
    return !hasValidConsentForEmail(currentUser.email)
  })

  useEffect(() => {
    setConsentEnforced(!hasValidConsentForEmail(currentUser.email))
  }, [currentUser.email])

  useEffect(() => {
    const timer = window.setInterval(() => setClockInstant(new Date()), 60000)
    const handleFocus = () => setClockInstant(new Date())
    const handleVisibility = () => {
      if (document.visibilityState === 'visible') setClockInstant(new Date())
    }
    window.addEventListener('focus', handleFocus)
    document.addEventListener('visibilitychange', handleVisibility)
    return () => {
      window.clearInterval(timer)
      window.removeEventListener('focus', handleFocus)
      document.removeEventListener('visibilitychange', handleVisibility)
    }
  }, [])

  useEffect(() => {
    if (typeof document !== 'undefined') {
      if (ambientLight) {
        document.documentElement.classList.remove('light-off')
        localStorage.setItem('fingrow:ambient', 'on')
      } else {
        document.documentElement.classList.add('light-off')
        localStorage.setItem('fingrow:ambient', 'off')
      }
    }
  }, [ambientLight])

  useEffect(() => {
    if (preferences?.notifications === false || !profile) {
      setNotifications([])
      return
    }
    const ownCards = cards.filter((card) => String(card.profile) === String(profile.id))
    const ownDocuments = documents.filter(
      (document) => String(document.profile) === String(profile.id),
    )
    const base = buildNotifications(ownCards, ownDocuments)
    if (syncStatus.state === 'error') {
      base.unshift({
        id: 'sync-status-error',
        category: 'security',
        title: 'Cloud sync paused',
        description: formatMinimalSyncError(syncStatus.message),
        timeAgo: 'Just now',
        unread: true,
      })
    }
    setNotifications((prev) => [
      ...(completionNotices[noticeProfile] ?? []),
      ...base,
    ]
      .filter((item) => !dismissedNotificationIds.includes(item.id))
      .map((item) => {
        const existing = prev.find((n) => n.id === item.id)
        const unread = readNotificationIds.includes(item.id)
          ? false
          : existing?.unread ?? item.unread
        return { ...item, unread }
      }))
  }, [cards, documents, preferences?.notifications, profile, syncStatus, completionNotices, noticeProfile, dismissedNotificationIds, readNotificationIds])

  const notifiedIdsRef = useRef<Set<string>>(new Set())
  useEffect(() => {
    if (preferences?.notifications === false) return
    if (!isWindowInBackground()) {
      for (const item of notifications) notifiedIdsRef.current.add(item.id)
      return
    }
    let raised = 0
    for (const item of notifications) {
      if (!item.unread || notifiedIdsRef.current.has(item.id)) continue
      notifiedIdsRef.current.add(item.id)
      if (raised >= 3) continue
      raised += 1
      void notifySystem({ title: item.title, body: item.description, tag: item.id })
    }
  }, [notifications, preferences?.notifications])

  useEffect(() => {
    if (!completionBanner || preferences?.notifications === false) return
    if (!isWindowInBackground()) return
    void notifySystem({
      title: completionBanner.title,
      body: completionBanner.description,
      tag: completionBanner.id,
    })
  }, [completionBanner, preferences?.notifications])

  useEffect(() => {
    const minutes = Number(preferences?.autoLockMinutes || '3')
    let timer = window.setTimeout(() => undefined, 0)
    const lock = () => {
      onLock()
      startLogout(async () => {
        try {
          await logoutAction()
        } finally {
          router.refresh()
        }
      })
    }
    const reset = () => {
      window.clearTimeout(timer)
      timer = window.setTimeout(lock, minutes * 60 * 1000)
    }
    const events: Array<keyof WindowEventMap> = ['pointerdown', 'keydown', 'touchstart']
    events.forEach((event) => window.addEventListener(event, reset, { passive: true }))
    reset()
    return () => {
      window.clearTimeout(timer)
      events.forEach((event) => window.removeEventListener(event, reset))
    }
  }, [preferences?.autoLockMinutes, router, startLogout, onLock])

  useEffect(() => {
    const handlePointerDown = (event: PointerEvent) => {
      if (
        profileOpen &&
        event.target instanceof Node &&
        !profileMenuRef.current?.contains(event.target)
      ) {
        setProfileOpen(false)
      }
    }
    document.addEventListener('pointerdown', handlePointerDown)
    return () => document.removeEventListener('pointerdown', handlePointerDown)
  }, [profileOpen])

  useEffect(() => {
    const handleOutsideClick = (event: MouseEvent) => {
      const target = event.target as Node | null
      const wrap = document.querySelector('.fg-search-wrap')
      if (wrap && !wrap.contains(target)) {
        setSearchOpen(false)
      }
    }
    if (searchOpen) {
      document.addEventListener('pointerdown', handleOutsideClick)
      return () => document.removeEventListener('pointerdown', handleOutsideClick)
    }
  }, [searchOpen])

  useEffect(() => {
    const handleShortcut = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        setSearchQuery('')
        setSearchOpen(false)
        setProfileOpen(false)
        setNotificationOpen(false)
        return
      }
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'k') {
        event.preventDefault()
        setSearchOpen(true)
        searchRef.current?.focus()
        return
      }
      const target = event.target
      const isEditing =
        target instanceof HTMLInputElement ||
        target instanceof HTMLTextAreaElement ||
        target instanceof HTMLSelectElement
      if (!isEditing && !event.metaKey && !event.ctrlKey && event.key.toLowerCase() === 'n') {
        event.preventDefault()
        setActive('Money')
        setQuickTransactionRequest((request) => request + 1)
      }
    }
    window.addEventListener('keydown', handleShortcut)
    return () => window.removeEventListener('keydown', handleShortcut)
  }, [])

  const own = <T extends { profile: string | number }>(items: T[]) =>
    items.filter((item) => String(item.profile) === String(profile?.id))

  useEffect(() => {
    const handleSyncStatus = (ev: Event) => {
      const detail = (ev as CustomEvent<SyncStatusState>).detail
      if (detail) setSyncStatus(detail)
    }
    window.addEventListener('fingrow:sync-status', handleSyncStatus)
    return () => window.removeEventListener('fingrow:sync-status', handleSyncStatus)
  }, [])

  const assessment = useMemo(
    () =>
      assessPortfolio(
        {
          profileId: profile?.id,
          baseCurrency: profile?.baseCurrency || 'INR',
          accounts: own(accounts),
          cards: own(cards),
          transactions: own(transactions),
          holdings: own(investments).map((h) => ({
            id: h.id,
            account: h.profile,
            symbol: h.symbol,
            currency: h.currency,
            quantity: h.quantity,
            currentPriceMinor: h.currentPriceMinor,
            costBasisMinor: Math.round(h.quantity * h.avgPriceMinor),
            valuationEffectiveAt: h.lastQuoteAt || h.updatedAt,
          })),
          valuationHistory: valuationSnapshots
            .filter((s) => String(s.profile) === String(profile?.id))
            .map((s) => ({
              date: String(s.recordedAt).slice(0, 10),
              portfolioValueMinor: Number(s.totalValueMinor || 0),
            })),
        },
        clockInstant,
      ),
    [profile, accounts, cards, transactions, investments, valuationSnapshots, clockInstant],
  )

  useEffect(() => {
    if (typeof preferences?.privacyMode === 'boolean') {
      setHidden(preferences.privacyMode)
    }
  }, [preferences?.privacyMode])

  const isPrivate = hidden
  const activeHealth = isPrivate ? 'neutral' : assessment.artworkState

  useEffect(() => {
    if (typeof document !== 'undefined') {
      document.documentElement.dataset.health = activeHealth
      document.documentElement.dataset.private = isPrivate ? 'true' : 'false'
      document.documentElement.dataset.ambient = ambientLight ? 'on' : 'off'
    }
  }, [activeHealth, isPrivate, ambientLight])

  const togglePrivacy = () => {
    const next = !hidden
    setHidden(next)
    if (preferences) {
      const data = new FormData()
      Object.entries(preferences).forEach(([key, value]) => data.set(key, String(value)))
      data.set('privacyMode', String(next))
      updatePreferencesAction(data).catch(() => {})
    }
  }

  const searchableSections = useMemo(
    () => [...visibleNav.map(([label]) => label), 'Settings'],
    [desktop],
  )

  const searchPlaceholder = useMemo(() => {
    switch (active) {
      case 'Cards':
        return 'Search cards by nickname, issuer, network…'
      case 'Investments':
        return 'Search stocks, mutual funds, ETFs, gold, bonds…'
      case 'Money':
        return 'Search transactions, merchants, accounts…'
      case 'Grow':
        return 'Search investment plans, goals…'
      case 'Documents':
        return 'Search documents, files, categories…'
      case 'Insights':
        return 'Search insights & analytics…'
      case 'Settings':
        return 'Search settings & preferences…'
      case 'Overview':
      default:
        return 'Search workspace, cards, accounts, records…'
    }
  }, [active])

  const activeCards = useMemo(() => {
    const ownC = own(cards)
    if (active === 'Cards' && searchQuery.trim()) {
      const q = searchQuery.trim().toLowerCase()
      return ownC.filter(
        (c) =>
          (c.nickname && c.nickname.toLowerCase().includes(q)) ||
          c.issuer.toLowerCase().includes(q) ||
          c.network.toLowerCase().includes(q) ||
          c.lastFour.includes(q),
      )
    }
    return ownC
  }, [cards, active, searchQuery, profile?.id])

  const activeTransactions = useMemo(() => {
    const ownTx = own(transactions)
    if (active === 'Money' && searchQuery.trim()) {
      const q = searchQuery.trim().toLowerCase()
      return ownTx.filter(
        (tx) =>
          (tx.note && tx.note.toLowerCase().includes(q)) ||
          tx.category.toLowerCase().includes(q) ||
          tx.type.toLowerCase().includes(q) ||
          String(tx.amountMinor / 100).includes(q),
      )
    }
    return ownTx
  }, [transactions, active, searchQuery, profile?.id])

  const activeAccounts = useMemo(() => {
    const ownAcc = own(accounts)
    if (active === 'Money' && searchQuery.trim()) {
      const q = searchQuery.trim().toLowerCase()
      return ownAcc.filter(
        (acc) =>
          acc.name.toLowerCase().includes(q) ||
          acc.institution.toLowerCase().includes(q) ||
          acc.type.toLowerCase().includes(q) ||
          (acc.lastFour && acc.lastFour.includes(q)),
      )
    }
    return ownAcc
  }, [accounts, active, searchQuery, profile?.id])

  const activePlans = useMemo(() => {
    const ownP = own(plans)
    if (active === 'Grow' && searchQuery.trim()) {
      const q = searchQuery.trim().toLowerCase()
      return ownP.filter((p) => p.name.toLowerCase().includes(q))
    }
    return ownP
  }, [plans, active, searchQuery, profile?.id])

  const activeDocuments = useMemo(() => {
    const ownDocs = own(documents)
    if (active === 'Documents' && searchQuery.trim()) {
      const q = searchQuery.trim().toLowerCase()
      return ownDocs.filter(
        (d) =>
          d.title.toLowerCase().includes(q) ||
          d.category.toLowerCase().includes(q) ||
          (d.fileName && d.fileName.toLowerCase().includes(q)),
      )
    }
    return ownDocs
  }, [documents, active, searchQuery, profile?.id])

  const searchResults = useMemo(() => {
    const q = searchQuery.trim().toLowerCase()
    const ownAccounts = own(accounts)
    const ownCards = own(cards)
    const ownTransactions = own(transactions)
    const ownPlans = own(plans)
    const ownDocs = own(documents)

    const list: Array<{
      id: string
      title: string
      subtitle: string
      categoryBadge: string
      section: string
      action: () => void
    }> = []

    const addCards = () => {
      for (const card of ownCards) {
        const title = card.nickname || `${card.issuer} •••• ${card.lastFour}`
        const match =
          !q ||
          (card.nickname && card.nickname.toLowerCase().includes(q)) ||
          card.issuer.toLowerCase().includes(q) ||
          card.network.toLowerCase().includes(q) ||
          card.lastFour.includes(q)
        if (match) {
          list.push({
            id: `card-${card.id}`,
            title,
            subtitle: `${card.issuer} (${card.network.toUpperCase()}) · Outstanding ${money(card.outstandingMinor)} · Limit ${money(card.limitMinor)}`,
            categoryBadge: 'Card',
            section: 'Cards',
            action: () => {
              setActive('Cards')
              setSearchQuery('')
              setSearchOpen(false)
            },
          })
        }
      }
    }

    const addTransactions = () => {
      for (const tx of ownTransactions) {
        const title = tx.note || tx.category
        const match =
          !q ||
          (tx.note && tx.note.toLowerCase().includes(q)) ||
          tx.category.toLowerCase().includes(q) ||
          tx.type.toLowerCase().includes(q) ||
          String(tx.amountMinor / 100).includes(q)
        if (match) {
          list.push({
            id: `tx-${tx.id}`,
            title,
            subtitle: `${tx.type.toUpperCase()} · ${tx.category} · ${money(tx.amountMinor)} · ${new Date(tx.occurredAt).toLocaleDateString()}`,
            categoryBadge: 'Transaction',
            section: 'Money',
            action: () => {
              setActive('Money')
              setSearchQuery('')
              setSearchOpen(false)
            },
          })
        }
      }
    }

    const addAccounts = () => {
      for (const acc of ownAccounts) {
        const match =
          !q ||
          acc.name.toLowerCase().includes(q) ||
          acc.institution.toLowerCase().includes(q) ||
          acc.type.toLowerCase().includes(q) ||
          (acc.lastFour && acc.lastFour.includes(q))
        if (match) {
          list.push({
            id: `acc-${acc.id}`,
            title: acc.name,
            subtitle: `${acc.institution} · ${acc.type.toUpperCase()} · Balance ${money(acc.balanceMinor)}`,
            categoryBadge: 'Account',
            section: 'Money',
            action: () => {
              setActive('Money')
              setSearchQuery('')
              setSearchOpen(false)
            },
          })
        }
      }
    }

    const addPlans = () => {
      for (const plan of ownPlans) {
        const match = !q || plan.name.toLowerCase().includes(q)
        if (match) {
          list.push({
            id: `plan-${plan.id}`,
            title: plan.name,
            subtitle: `Target age ${plan.retirementAge} · Current ${money(plan.currentInvestmentMinor)}`,
            categoryBadge: 'Plan',
            section: 'Grow',
            action: () => {
              setActive('Grow')
              setSearchQuery('')
              setSearchOpen(false)
            },
          })
        }
      }
    }

    const addDocs = () => {
      for (const doc of ownDocs) {
        const match =
          !q ||
          doc.title.toLowerCase().includes(q) ||
          doc.category.toLowerCase().includes(q) ||
          (doc.fileName && doc.fileName.toLowerCase().includes(q))
        if (match) {
          list.push({
            id: `doc-${doc.id}`,
            title: doc.title,
            subtitle: `${doc.category} · ${doc.fileName || 'Encrypted File'}`,
            categoryBadge: 'Document',
            section: 'Documents',
            action: () => {
              setActive('Documents')
              setSearchQuery('')
              setSearchOpen(false)
            },
          })
        }
      }
    }

    const addSections = () => {
      for (const label of searchableSections) {
        if (!q || label.toLowerCase().includes(q)) {
          list.push({
            id: `section-${label}`,
            title: label,
            subtitle: `Jump to ${label} workspace`,
            categoryBadge: 'Section',
            section: label,
            action: () => {
              setActive(label)
              setSearchQuery('')
              setSearchOpen(false)
            },
          })
        }
      }
    }

    if (active === 'Cards') {
      addCards()
      addSections()
    } else if (active === 'Money') {
      addTransactions()
      addAccounts()
      addSections()
    } else if (active === 'Grow') {
      addPlans()
      addSections()
    } else if (active === 'Documents') {
      addDocs()
      addSections()
    } else {
      addAccounts()
      addCards()
      addTransactions()
      addPlans()
      addDocs()
      addSections()
    }

    return list.slice(0, 15)
  }, [active, searchQuery, accounts, cards, transactions, plans, documents, searchableSections, profile?.id])

  const page =
    active === 'Overview' ? (
      <Dashboard
        user={currentUser}
        profile={profile}
        assessment={assessment}
        hidden={hidden}
        accounts={own(accounts)}
        transactions={own(transactions)}
        cards={own(cards)}
        onAdd={() => {
          setActive('Money')
          setQuickTransactionRequest((request) => request + 1)
        }}
        onNavigate={(p) => setActive(p)}
      />
    ) : active === 'Money' ? (
      <MoneyPage
        profile={profile?.id || ''}
        accounts={activeAccounts}
        transactions={activeTransactions}
        groups={own(splitGroups)}
        recurringRules={recurringRules.filter((r) => String(r.profile) === String(profile?.id))}
        categoryBudgets={categoryBudgets.filter((b) => String(b.profile) === String(profile?.id))}
        currentUserName={currentUser.fullName}
        openTransactionRequest={quickTransactionRequest}
        onHandledTransactionRequest={() => setQuickTransactionRequest(0)}
      />
    ) : active === 'Cards' ? (
      <CardsPage profile={profile?.id || ''} cards={activeCards} accounts={activeAccounts} />
    ) : active === 'Investments' ? (
      <InvestmentsPage
        profile={profile?.id || ''}
        holdings={own(investments)}
        transactions={own(investmentTransactions)}
        hidden={hidden}
      />
    ) : active === 'Grow' ? (
      <GrowPage
        profile={profile?.id || ''}
        plans={activePlans}
        accounts={own(accounts)}
        holdings={own(investments)}
        goalBuckets={goalBuckets.filter((g) => String(g.profile) === String(profile?.id))}
        assessment={assessment}
      />
    ) : active === 'Documents' ? (
      <DocumentsPage key={noticeProfile} reviewId={notificationTarget?.section === 'Documents' ? notificationTarget.targetId : undefined} onReady={postCompletion} profile={profile?.id || ''} documents={activeDocuments} desktop={desktop} />
    ) : active === 'Insights' ? (
      <InsightsPage
        key={noticeProfile}
        chatId={notificationTarget?.section === 'Insights' ? notificationTarget.targetId : undefined}
        onReady={postCompletion}
        profile={profile?.id || ''}
        transactions={own(transactions)}
        accounts={own(accounts)}
        cards={own(cards)}
        investments={own(investments)}
        documents={own(documents)}
        enabled={preferences?.localAI ?? true}
      />
    ) : (
      <SettingsPage
        preferences={preferences}
        currentUser={currentUser}
        profiles={profiles}
        ambientLight={ambientLight}
        onToggleAmbient={setAmbientLight}
        desktop={desktop}
      />
    )

  if (consentEnforced) {
    return (
      <LegalConsentModal
        user={{ name: currentUser.fullName || currentUser.email.split('@')[0], email: currentUser.email }}
        onAccept={async (consents) => {
          const result = await recordConsentAction(consents, currentUser.email)
          if (result && result.ok === false) return result
          setConsentEnforced(false)
          if (typeof window !== 'undefined') {
            window.dispatchEvent(new CustomEvent('fingrow:sync'))
          }
          return result
        }}
        onDecline={() => {
          startLogout(async () => {
            onLock()
            try {
              localStorage.removeItem('fingrow_remembered_user')
              localStorage.removeItem('fingrow_consents_accepted')
              if (currentUser.email) {
                localStorage.removeItem(`fingrow_consents_accepted:${currentUser.email.toLowerCase()}`)
              }
              await signOutAction()
            } finally {
              router.refresh()
            }
          })
        }}
      />
    )
  }

  return (
    <PortfolioThemeProvider
      profileId={profile?.id ?? null}
      assessment={assessment}
      isPrivate={isPrivate}
      ambientEnabled={ambientLight}
    >
      <div
        className={`fg-window-shell fg-theme-root light ${desktop ? 'is-desktop' : 'is-web'}`}
        data-health={activeHealth}
        data-private={isPrivate ? 'true' : 'false'}
        data-ambient={ambientLight ? 'on' : 'off'}
      >
        <AmbientCanvas desktop={desktop} />
        <WindowBar theme="light" health={activeHealth} />
        <div
          className={`fg-app ${isPrivate ? 'hide-values' : ''} ${preferences?.density === 'compact' ? 'compact' : ''}`}
        >
        <aside className="fg-sidebar">
          <Logo />
          <div ref={profileMenuRef} className="fg-user-card unified">
            <button
              type="button"
              className="fg-user-card-main"
              onClick={() => setProfileOpen(!profileOpen)}
              aria-label="Switch account or profile"
              aria-expanded={profileOpen}
            >
              <span className="fg-user-avatar">
                {currentUser.fullName.slice(0, 2).toUpperCase()}
              </span>
              <div className="fg-user-info">
                <b>{currentUser.fullName}</b>
                <small>{profile?.name || 'Personal Workspace'}</small>
              </div>
              <i
                className={`fg-acc-switch-icon ${profileOpen ? 'open' : ''}`}
                title="Switch account or profile"
              >
                <svg
                  width="14"
                  height="14"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2.2"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <path d="m6 9 6 6 6-6" />
                </svg>
              </i>
            </button>
            {profileOpen && (
              <div className="fg-profile-dropdown">
                <div className="fg-dropdown-section-title">PROFILES</div>
                {profiles.map((item) => (
                  <button
                    key={item.id}
                    className={`fg-dropdown-item ${String(item.id) === String(profile?.id) ? 'active' : ''}`}
                    onClick={() => {
                      setActiveProfile(item.id)
                      setProfileOpen(false)
                    }}
                  >
                    <span>{item.name.slice(0, 2).toUpperCase()}</span>
                    <div className="fg-dropdown-item-text">
                      <b>{item.name}</b>
                      <small>
                        {item.kind
                          ? item.kind.charAt(0).toUpperCase() + item.kind.slice(1)
                          : 'Personal'}
                      </small>
                    </div>
                    {String(item.id) === String(profile?.id) && <Icon name="check" size={14} />}
                  </button>
                ))}
                <div className="fg-dropdown-divider" />
                <button
                  className="fg-dropdown-action"
                  onClick={() => {
                    setProfileOpen(false)
                    setProfileModal(true)
                  }}
                >
                  <Icon name="plus" size={13} />
                  <span>Add profile</span>
                </button>
                <button
                  className="fg-dropdown-action"
                  onClick={() =>
                    startLogout(async () => {
                      onLock()
                      try {
                        await logoutAction()
                      } finally {
                        router.refresh()
                      }
                    })
                  }
                >
                  <svg
                    width="13"
                    height="13"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  >
                    <path d="M16 3h5v5M4 20L20 4M21 16v5h-5M15 15l6 6M4 4l5 5" />
                  </svg>
                  <span>Sign out / switch account</span>
                </button>
              </div>
            )}
          </div>
          <nav>
            <span className="fg-nav-group-label">Workspace</span>
            {visibleNav.map(([label, icon]) => (
              <Fragment key={label}>
                {label === 'Documents' && <span className="fg-nav-group-label fg-nav-group-second">Library</span>}
                <button
                  className={active === label ? 'active' : ''}
                  onClick={() => setActive(label)}
                  aria-label={label}
                  title={label}
                  aria-current={active === label ? 'page' : undefined}
                >
                  <Icon name={icon} />
                  <span>{label}</span>
                </button>
              </Fragment>
            ))}
          </nav>
          <div className="fg-side-bottom">
            <button
              title="Settings"
              aria-label="Settings"
              className={active === 'Settings' ? 'active' : ''}
              onClick={() => setActive('Settings')}
            >
              <Icon name="settings" /> <span>Settings</span>
            </button>
            <button
              aria-label="Lock workspace" title="Lock workspace"
              onClick={() =>
                startLogout(async () => {
                  onLock()
                  try {
                    await logoutAction()
                  } finally {
                    router.refresh()
                  }
                })
              }
            >
              <Icon name="lock" /> <span>Lock workspace</span>
            </button>
          </div>
        </aside>
        <section className="fg-workspace">
          <header className="fg-topbar">
            <div className="fg-breadcrumb">
              <button type="button" onClick={() => setActive('Overview')}>Workspace</button>
              <span className="fg-breadcrumb-sep" aria-hidden="true" />
              <strong>{active}</strong>
            </div>
            <div className={`fg-search-wrap ${searchOpen ? 'is-open' : ''}`}>
              <div className="fg-search">
                <button
                  type="button"
                  className="fg-search-toggle"
                  aria-label="Search workspace"
                  aria-expanded={searchOpen}
                  onClick={() => {
                    setSearchOpen(true)
                    searchRef.current?.focus()
                  }}
                >
                  <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true"><circle cx="10.5" cy="10.5" r="6.5" /><path d="m16 16 5 5" /></svg>
                </button>
                <input
                  ref={searchRef}
                  value={searchQuery}
                  onChange={(event) => setSearchQuery(event.target.value)}
                  onFocus={() => setSearchOpen(true)}
                  onKeyDown={(event) => {
                    if (event.key === 'Escape') {
                      setSearchOpen(false)
                      setSearchQuery('')
                      searchRef.current?.blur()
                    }
                  }}
                  placeholder={searchPlaceholder}
                  aria-label="Search workspace"
                  aria-expanded={searchOpen && searchResults.length > 0}
                />
                {searchQuery ? (
                  <button
                    type="button"
                    className="fg-search-clear"
                    onClick={() => {
                      setSearchQuery('')
                      searchRef.current?.focus()
                    }}
                    aria-label="Clear search"
                  >
                    ×
                  </button>
                ) : (
                  <kbd>Ctrl K</kbd>
                )}
              </div>
              {searchOpen && (
                <div className="fg-search-results">
                  {searchResults.length > 0 ? (
                    searchResults.map((item) => (
                      <button
                        type="button"
                        key={item.id}
                        className="fg-search-result-item"
                        onClick={item.action}
                      >
                        <div className="fg-search-item-info">
                          <span className="fg-search-item-title">{item.title}</span>
                          <span className="fg-search-item-sub">{item.subtitle}</span>
                        </div>
                        <span className="fg-search-badge">{item.categoryBadge}</span>
                      </button>
                    ))
                  ) : (
                    <div className="fg-search-empty">
                      <span>No matching {active === 'Cards' ? 'cards' : active === 'Money' ? 'records' : 'items'} found</span>
                    </div>
                  )}
                </div>
              )}
            </div>
            <div className="fg-topbar-actions">
              <span className="fg-topbar-date"><Icon name="calendar" size={16} />{new Intl.DateTimeFormat('en-US', { weekday: 'short', day: 'numeric', month: 'short', year: 'numeric' }).format(new Date())}</span>
              <button
                type="button"
                className={`fg-privacy-toggle ${hidden ? 'is-masked' : 'is-visible'}`}
                onClick={togglePrivacy}
                aria-label={hidden ? 'Show balances' : 'Hide balances'}
                aria-pressed={hidden}
                title={hidden ? 'Show balances' : 'Hide balances'}
              >
                <Icon name={hidden ? 'eye-off' : 'eye'} />
              </button>
              {preferences?.notifications !== false && (
                <button
                  type="button"
                  aria-label="Notifications"
                  className="fg-bell-btn"
                  onClick={() => setNotificationOpen(true)}
                >
                  <Icon name="bell" />
                  {notifications.some((notification) => notification.unread) && (
                    <i className="fg-bell-badge" />
                  )}
                </button>
              )}
              <button
                type="button"
                className="fg-mobile-menu-btn"
                aria-label="Workspace menu"
                onClick={() => setMobileMenuOpen(true)}
              >
                {currentUser.fullName.slice(0, 1).toUpperCase()}
              </button>
            </div>
          </header>
          <main>
            <div className="fg-page" key={active}>
              {page}
            </div>
          </main>
        </section>
        {completionBanner && preferences?.notifications !== false && (
          <button type="button" className="fg-toast" onClick={() => {
            setNotificationTarget(completionBanner)
            setActive(completionBanner.section!)
            setReadNotificationIds((ids) => ids.includes(completionBanner.id) ? ids : [...ids, completionBanner.id])
            setNotifications((items) => items.map((item) => item.id === completionBanner.id ? { ...item, unread: false } : item))
            setCompletionBanner(null)
            window.setTimeout(() => setNotificationTarget(null), 800)
          }}>{completionBanner.title}</button>
        )}
        <NotificationDrawer
          open={notificationOpen}
          onClose={() => setNotificationOpen(false)}
          notifications={notifications}
          onMarkRead={(id) => {
            setReadNotificationIds((ids) => (ids.includes(id) ? ids : [...ids, id]))
            setNotifications((items) =>
              items.map((n) => (n.id === id ? { ...n, unread: false } : n)),
            )
          }}
          onMarkAllRead={() => {
            setReadNotificationIds((ids) =>
              Array.from(new Set([...ids, ...notifications.map((n) => n.id)])),
            )
            setNotifications((items) => items.map((n) => ({ ...n, unread: false })))
          }}
          onDismiss={(id) => {
            setDismissedNotificationIds((ids) => (ids.includes(id) ? ids : [...ids, id]))
            setCompletionNotices((prev) => ({
              ...prev,
              [noticeProfile]: (prev[noticeProfile] ?? []).filter((n) => n.id !== id),
            }))
            setNotifications((items) => items.filter((n) => n.id !== id))
          }}
          onClearAll={() => {
            setDismissedNotificationIds((ids) =>
              Array.from(new Set([...ids, ...notifications.map((n) => n.id)])),
            )
            setCompletionNotices((prev) => ({ ...prev, [noticeProfile]: [] }))
            setNotifications([])
          }}
          onOpen={(item) => {
            setNotificationTarget(item)
            setActive(item.section!)
            setNotificationOpen(false)

            window.setTimeout(() => setNotificationTarget(null), 800)
          }}
        />
        {mobileMenuOpen && (
          <Modal
            eyebrow="WORKSPACE"
            title={profile?.name || 'Workspace menu'}
            onClose={() => setMobileMenuOpen(false)}
          >
            <div className="fg-mobile-workspace-menu">
              <span className="fg-mobile-menu-label">Workspace</span>
              {visibleNav.map(([label, icon]) => (
                <button
                  type="button"
                  key={label}
                  className={active === label ? 'active' : ''}
                  onClick={() => {
                    setActive(label)
                    setMobileMenuOpen(false)
                  }}
                >
                  <span>{label}</span>
                  <Icon name={icon} size={16} />
                </button>
              ))}
              <span className="fg-mobile-menu-label">Profiles</span>
              {profiles.map((item) => (
                <button
                  type="button"
                  key={item.id}
                  className={String(item.id) === String(profile?.id) ? 'active' : ''}
                  onClick={() => {
                    setActiveProfile(item.id)
                    setMobileMenuOpen(false)
                  }}
                >
                  <span>{item.name}</span>
                  {String(item.id) === String(profile?.id) && <Icon name="check" size={15} />}
                </button>
              ))}
              <button
                type="button"
                onClick={() => {
                  setMobileMenuOpen(false)
                  setProfileModal(true)
                }}
              >
                <span>Add profile</span>
                <Icon name="plus" size={15} />
              </button>
              <button
                type="button"
                onClick={() => {
                  setActive('Settings')
                  setMobileMenuOpen(false)
                }}
              >
                <span>Settings</span>
                <Icon name="settings" size={15} />
              </button>
              <button
                type="button"
                onClick={() =>
                  startLogout(async () => {
                    onLock()
                    try {
                      await logoutAction()
                    } finally {
                      router.refresh()
                    }
                    setMobileMenuOpen(false)
                  })
                }
              >
                <span>Lock workspace</span>
                <Icon name="lock" size={15} />
              </button>
            </div>
          </Modal>
        )}
        {profileModal && (
          <Modal eyebrow="MULTI-PROFILE" title="Add profile" onClose={() => setProfileModal(false)}>
            <ActionForm
              action={createProfileAction}
              onDone={() => setProfileModal(false)}
              submitLabel="Create profile"
            >
              <label>
                <span>PROFILE NAME</span>
                <input name="name" required />
              </label>
              <label>
                <span>TYPE</span>
                <select name="kind">
                  <option value="personal">Personal</option>
                  <option value="household">Household</option>
                  <option value="business">Business</option>
                </select>
              </label>
            </ActionForm>
          </Modal>
        )}
        </div>
        <div id="fg-overlay-host" className="fg-overlay-host" />
      </div>
    </PortfolioThemeProvider>
  )
}

export default function FinGrowApp({
  currentUser,
  profiles: initialProfiles = [],
  accounts = [],
  cards = [],
  transactions = [],
  preferences = null,
  plans = [],
  splitGroups = [],
  documents = [],
  investments = [],
  investmentTransactions = [],
  valuationSnapshots = [],
  recurringRules = [],
  categoryBudgets = [],
  goalBuckets = [],
  desktopOverride,
}: {
  currentUser: FinGrowUser | null
  profiles: FinGrowProfile[]
  accounts: FinGrowAccount[]
  cards: FinGrowCard[]
  transactions: FinGrowTransaction[]
  preferences: FinGrowPreferences | null
  plans?: FinGrowPlan[]
  splitGroups?: FinGrowSplitGroup[]
  documents?: FinGrowDocument[]
  investments?: FinGrowInvestmentHolding[]
  investmentTransactions?: FinGrowInvestmentTransaction[]
  valuationSnapshots?: Array<{ id: string; profile: string | number; totalValueMinor: number; totalCostMinor: number; recordedAt: string; note?: string | null }>
  recurringRules?: Array<Record<string, any>>
  categoryBudgets?: Array<Record<string, any>>
  goalBuckets?: Array<Record<string, any>>
  desktopOverride?: boolean
}) {
  const desktop = desktopOverride ?? isDesktopRuntime()

  const [intro, setIntro] = useState(() => {
    if (typeof window === 'undefined') return true
    try {
      return window.sessionStorage.getItem('fingrow:intro_shown') !== '1'
    } catch {
      return true
    }
  })
  const [locallyLocked, setLocallyLocked] = useState(false)

  const [activeUser, setActiveUser] = useState<FinGrowUser | null>(currentUser)

  const [activeProfiles, setActiveProfiles] = useState<FinGrowProfile[]>(() => {
    if (initialProfiles.length) return initialProfiles
    const user = currentUser
    if (user) {
      return [
        {
          id: 'prf_personal',
          name: `${user.fullName.split(/\s+/)[0]}'s Personal`,
          kind: 'personal',
          baseCurrency: 'INR',
          accent: 'blue',
          createdAt: new Date().toISOString(),
          updatedAt: new Date().toISOString(),
        },
      ]
    }
    return []
  })

  useEffect(() => {
    if (currentUser) {
      setActiveUser(currentUser)
      if (initialProfiles.length) setActiveProfiles(initialProfiles)
    }
  }, [currentUser, initialProfiles])

  const effectiveUser = activeUser || currentUser

  useEffect(() => {
    if (!intro) return
    try {
      window.sessionStorage.setItem('fingrow:intro_shown', '1')
    } catch {}
    if (typeof navigator !== 'undefined' && navigator.onLine) {
      fetch(`${getBackendBaseUrl()}/health`, {
        signal:
          typeof AbortSignal !== 'undefined' && AbortSignal.timeout
            ? AbortSignal.timeout(1700)
            : undefined,
      }).catch(() => {})
    }
    const timer = window.setTimeout(() => {
      setIntro(false)
    }, 1800)
    return () => window.clearTimeout(timer)
  }, [intro])

  if (intro) {
    return (
      <div
        className={`fg-window-shell fg-theme-root light ${desktop ? 'is-desktop' : 'is-web'}`}
        data-health="neutral"
      >
        <AmbientCanvas desktop={desktop} />
        <WindowBar theme="light" health="neutral" />
        <Intro />
      </div>
    )
  }

  if (!currentUser || locallyLocked) {
    if (!effectiveUser || locallyLocked) {
      return (
        <div
          className={`fg-window-shell fg-theme-root light ${desktop ? 'is-desktop' : 'is-web'}`}
          data-health="neutral"
        >
          <AmbientCanvas desktop={desktop} />
          <WindowBar theme="light" health="neutral" />
          <AuthScreen
            onAuthenticated={(user) => {
              if (user) {
                setActiveUser(user)
                setActiveProfiles((prev) =>
                  prev.length
                    ? prev
                    : [
                        {
                          id: 'prf_personal',
                          name: `${user.fullName.split(/\s+/)[0]}'s Personal`,
                          kind: 'personal',
                          baseCurrency: 'INR',
                          accent: 'blue',
                          createdAt: new Date().toISOString(),
                          updatedAt: new Date().toISOString(),
                        },
                      ]
                )
              }
              setLocallyLocked(false)
            }}
          />
        </div>
      )
    }
  }

  return (
    <AuthenticatedWorkspace
      currentUser={effectiveUser!}
      profiles={activeProfiles.length ? activeProfiles : initialProfiles}
      accounts={accounts}
      cards={cards}
      transactions={transactions}
      preferences={preferences}
      plans={plans}
      splitGroups={splitGroups}
      documents={documents}
      investments={investments}
      investmentTransactions={investmentTransactions}
      valuationSnapshots={valuationSnapshots}
      recurringRules={recurringRules}
      categoryBudgets={categoryBudgets}
      goalBuckets={goalBuckets}
      desktop={desktop}
      onLock={() => setLocallyLocked(true)}
    />
  )
}
