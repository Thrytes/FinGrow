

const minorUnitExponents: Record<string, number> = {
  BIF: 0, CLP: 0, DJF: 0, GNF: 0, ISK: 0, JPY: 0, KMF: 0, KRW: 0, PYG: 0,
  RWF: 0, UGX: 0, UYI: 0, VND: 0, VUV: 0, XAF: 0, XOF: 0, XPF: 0,
  BHD: 3, IQD: 3, JOD: 3, KWD: 3, LYD: 3, OMR: 3, TND: 3,
  CLF: 4, UYW: 4,
}
const currencyDigits = (code: string): number =>
  minorUnitExponents[String(code || '').trim().toUpperCase()] ?? 2

export type HealthBand = 'good' | 'neutral' | 'bad' | 'insufficient-history'

export type AssessmentComponent<T = Record<string, unknown>> = {
  earned: number
  max: number
  available: boolean
  details?: T
}

export type OverdueShortfall = {
  overdueAmountMinor: number
  accessibleCashMinor: number
  shortfallMinor: number
  reason: string
}

export type PortfolioAssessment = {
  band: HealthBand
  score: number | null
  displayStatus: string
  artworkState: 'good' | 'neutral' | 'bad'
  artworkTitle: string
  artworkAlt: string
  explanations: [string, string]
  overdueShortfall: OverdueShortfall | null
  components: {
    cashFlow: AssessmentComponent<{ retainedRate?: number; incomeMinor?: number; spendingMinor?: number }>
    reserves: AssessmentComponent<{ accessibleCashMinor?: number; monthsOfSpending?: number }>
    netWorth: AssessmentComponent<{ netWorthMinor?: number; monthsOfSpending?: number }>
    creditUtilization: AssessmentComponent<{ utilization?: number; totalDebtMinor?: number; totalLimitMinor?: number }>
    paymentCoverage: AssessmentComponent<{ accessibleCashMinor?: number; outstandingDue30DaysMinor?: number }>
    investmentReturn: AssessmentComponent<{ return90Day?: number }>
    investmentDrawdown: AssessmentComponent<{ drawdown?: number }>
  }
  eligibleMaximum: number
  earnedPoints: number
  asOfInstant: string
  profileCalendarDay: string
  coverageDays: number
  baseCurrency: string
  timeZone: string
  investmentEffectiveDate?: string
  fxEffectiveDate?: string
  missingRequirements?: string[]
}

export type InputAccount = {
  id: string | number
  type: 'bank' | 'cash' | 'credit-card' | 'investment'
  currency: string
  balanceMinor: number
  isAccessible?: boolean
  archived?: boolean
}

export type InputCard = {
  id: string | number
  limitMinor?: number | null
  outstandingMinor?: number | null
  paymentDueAt?: string | null
  isOverdue?: boolean
  verifiedOverdueMinor?: number | null
}

export type InputTransaction = {
  id: string | number
  account: string | number
  destinationAccount?: string | number | null
  type: 'expense' | 'income' | 'transfer'
  amountMinor: number
  category?: string
  occurredAt: string
  isInvestmentContribution?: boolean
  isInvestmentWithdrawal?: boolean
}

export type InputHolding = {
  id: string | number
  account: string | number
  symbol: string
  currency: string
  quantity: number
  currentPriceMinor?: number
  costBasisMinor?: number
  valuationEffectiveAt?: string
}

export type InputValuationHistory = {
  date: string
  portfolioValueMinor: number
  netFlowMinor?: number
}

export type ProfileSnapshot = {
  profileId: string | number
  baseCurrency?: string
  timeZone?: string
  accounts: InputAccount[]
  cards?: InputCard[]
  transactions?: InputTransaction[]
  holdings?: InputHolding[]
  valuationHistory?: InputValuationHistory[]
  knownCoverageDays?: number
  earliestRecordDate?: string
  investmentReturn90Day?: number | null
  investmentDrawdown90Day?: number | null
  investmentEffectiveDate?: string
  fxRates?: Record<string, { rate: number; effectiveAt: string }>
}

function clamp(x: number): number {
  return Math.max(0, Math.min(1, x))
}

export function formatCurrencyAmount(minor: number, currency = 'INR'): string {
  const isNegative = minor < 0
  const absMinor = Math.abs(minor)
  const digits = currencyDigits(currency)
  const major = absMinor / 10 ** digits

  let formattedNumber = ''
  if (currency === 'INR') {

    const parts = major.toFixed(digits).split('.')
    let integerPart = parts[0]
    const decimalPart = parts[1] === '00' ? '' : `.${parts[1]}`

    if (integerPart.length > 3) {
      const lastThree = integerPart.slice(-3)
      const rest = integerPart.slice(0, -3)
      let restFormatted = ''
      for (let i = rest.length; i > 0; i -= 2) {
        const chunk = rest.slice(Math.max(0, i - 2), i)
        restFormatted = restFormatted ? `${chunk},${restFormatted}` : chunk
      }
      integerPart = `${restFormatted},${lastThree}`
    }
    formattedNumber = `₹${integerPart}${decimalPart}`
  } else {
    const symbol = currency === 'USD' ? '$' : currency === 'EUR' ? '€' : currency === 'GBP' ? '£' : `${currency} `
    formattedNumber = `${symbol}${major.toLocaleString('en-US', {
      minimumFractionDigits: major % 1 === 0 ? 0 : digits,
      maximumFractionDigits: digits,
    })}`
  }

  return isNegative ? `-${formattedNumber}` : formattedNumber
}

export function getCalendarDay(date: Date, timeZone: string): string {
  try {
    const formatter = new Intl.DateTimeFormat('en-CA', {
      timeZone,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
    })
    return formatter.format(date)
  } catch {

    return date.toISOString().slice(0, 10)
  }
}

export function daysBetween(dayA: string, dayB: string): number {
  const dateA = new Date(`${dayA}T00:00:00Z`)
  const dateB = new Date(`${dayB}T00:00:00Z`)
  return Math.round((dateB.getTime() - dateA.getTime()) / (1000 * 60 * 60 * 24))
}

export function subtractDays(day: string, days: number): string {
  const date = new Date(`${day}T00:00:00Z`)
  date.setUTCDate(date.getUTCDate() - days)
  return date.toISOString().slice(0, 10)
}

export function mapScoreToHealthBand(finalScore: number): {
  band: HealthBand
  displayStatus: string
  artworkState: 'good' | 'neutral' | 'bad'
  artworkTitle: string
  artworkAlt: string
} {
  if (finalScore >= 70) {
    return {
      band: 'good',
      displayStatus: 'Strong',
      artworkState: 'good',
      artworkTitle: 'Intact',
      artworkAlt: 'Intact emerald ribbon on a green reflective floor',
    }
  } else if (finalScore >= 40) {
    return {
      band: 'neutral',
      displayStatus: 'Steady',
      artworkState: 'neutral',
      artworkTitle: 'Cracked',
      artworkAlt: 'Sapphire ribbon with fractures in the ribbed glass',
    }
  } else {
    return {
      band: 'bad',
      displayStatus: 'Under pressure',
      artworkState: 'bad',
      artworkTitle: 'Shattered',
      artworkAlt: 'Shattered ruby-red glass ribbon on a crimson reflective floor',
    }
  }
}

export function assessPortfolio(
  snapshot: ProfileSnapshot,
  asOf: Date | string = new Date(),
): PortfolioAssessment {
  const asOfDate = typeof asOf === 'string' ? new Date(asOf) : asOf
  const baseCurrency = snapshot.baseCurrency || 'INR'
  const timeZone = snapshot.timeZone || (baseCurrency === 'INR' ? 'Asia/Kolkata' : 'UTC')
  const profileCalendarDay = getCalendarDay(asOfDate, timeZone)
  const windowStartDay = subtractDays(profileCalendarDay, 89)

  const accounts = snapshot.accounts.filter((a) => !a.archived)
  const cards = snapshot.cards || []
  const allTransactions = snapshot.transactions || []

  const validTransactions = allTransactions.filter((tx) => {
    const txDate = new Date(tx.occurredAt)
    return txDate.getTime() <= asOfDate.getTime()
  })

  let accessibleCashMinor = 0
  let investmentBalanceMinor = 0
  let totalLiabilitiesMinor = 0

  for (const acc of accounts) {
    if (acc.currency !== baseCurrency) {

      const fx = snapshot.fxRates?.[acc.currency]?.rate
      if (fx) {
        const converted = Math.round(acc.balanceMinor * fx)
        if (acc.type === 'bank' || acc.type === 'cash') {
          accessibleCashMinor += converted
        } else if (acc.type === 'investment') {
          investmentBalanceMinor += converted
        } else if (acc.type === 'credit-card') {
          totalLiabilitiesMinor += Math.max(0, -converted)
        }
      }
      continue
    }

    if (acc.type === 'bank' || acc.type === 'cash') {
      accessibleCashMinor += acc.balanceMinor
    } else if (acc.type === 'investment') {
      investmentBalanceMinor += Math.max(0, acc.balanceMinor)
    } else if (acc.type === 'credit-card') {
      totalLiabilitiesMinor += Math.max(0, -acc.balanceMinor)
    }
  }

  let totalCardDebtMinor = 0
  let totalCardLimitMinor = 0
  let hasKnownCardWithLimit = false
  let hasDebtWithUnknownLimit = false

  for (const card of cards) {
    const outstanding = Math.max(0, card.outstandingMinor ?? 0)
    totalCardDebtMinor += outstanding

    if (card.limitMinor !== undefined && card.limitMinor !== null && card.limitMinor > 0) {
      totalCardLimitMinor += card.limitMinor
      hasKnownCardWithLimit = true
    } else if (outstanding > 0) {
      hasDebtWithUnknownLimit = true
    }
  }

  let verifiedOverdueMinor = 0
  let dueNext30DaysMinor = 0

  const dayPlus30 = subtractDays(profileCalendarDay, -30)

  for (const card of cards) {
    const outstanding = Math.max(0, card.outstandingMinor ?? 0)
    if (outstanding <= 0) continue

    if (card.isOverdue || (card.verifiedOverdueMinor && card.verifiedOverdueMinor > 0)) {
      verifiedOverdueMinor += card.verifiedOverdueMinor ?? outstanding
    } else if (card.paymentDueAt) {
      const dueDay = getCalendarDay(new Date(card.paymentDueAt), timeZone)
      if (dueDay < profileCalendarDay) {

        verifiedOverdueMinor += outstanding
      } else if (dueDay <= dayPlus30) {

        dueNext30DaysMinor += outstanding
      }
    }
  }

  const outstandingDueThrough30Days = verifiedOverdueMinor + dueNext30DaysMinor

  let earliestTxDay: string | null = null
  for (const tx of validTransactions) {
    const txDay = getCalendarDay(new Date(tx.occurredAt), timeZone)
    if (!earliestTxDay || txDay < earliestTxDay) {
      earliestTxDay = txDay
    }
  }

  let earliestKnown = snapshot.earliestRecordDate || earliestTxDay
  let coverageDays = 0
  if (snapshot.knownCoverageDays !== undefined) {
    coverageDays = snapshot.knownCoverageDays
  } else if (earliestKnown) {
    const effectiveStart = earliestKnown < windowStartDay ? windowStartDay : earliestKnown
    coverageDays = Math.max(1, daysBetween(effectiveStart, profileCalendarDay) + 1)
  }

  const windowTransactions = validTransactions.filter((tx) => {
    const txDay = getCalendarDay(new Date(tx.occurredAt), timeZone)
    return txDay >= windowStartDay && txDay <= profileCalendarDay
  })

  let externalIncomeMinor = 0
  let spendingMinor = 0

  for (const tx of windowTransactions) {
    if (tx.type === 'income') {
      externalIncomeMinor += tx.amountMinor
    } else if (tx.type === 'expense') {
      spendingMinor += tx.amountMinor
    }

  }

  const spendingWindowDays = Math.min(coverageDays, 90)
  const averageMonthlySpendingMinor = spendingWindowDays > 0
    ? Math.round((spendingMinor / spendingWindowDays) * 30)
    : 0
  const netWorthMinor = accessibleCashMinor + investmentBalanceMinor - (totalLiabilitiesMinor + totalCardDebtMinor)

  const overdueShortfallMinor = verifiedOverdueMinor - Math.max(0, accessibleCashMinor)
  const isOverdueSafeguardTriggered = overdueShortfallMinor > 0

  let overdueShortfall: OverdueShortfall | null = null
  if (isOverdueSafeguardTriggered) {
    overdueShortfall = {
      overdueAmountMinor: verifiedOverdueMinor,
      accessibleCashMinor: Math.max(0, accessibleCashMinor),
      shortfallMinor: overdueShortfallMinor,
      reason: `${formatCurrencyAmount(verifiedOverdueMinor, baseCurrency)} is overdue and ${formatCurrencyAmount(
        Math.max(0, accessibleCashMinor),
        baseCurrency,
      )} is available, leaving ${formatCurrencyAmount(overdueShortfallMinor, baseCurrency)} uncovered.`,
    }
  }

  let cashFlowEarned = 0
  let cashFlowAvailable = false
  let retainedRate: number | undefined

  if (externalIncomeMinor > 0) {
    retainedRate = (externalIncomeMinor - spendingMinor) / externalIncomeMinor
    cashFlowEarned = 30 * clamp((retainedRate + 0.1) / 0.4)
    cashFlowAvailable = true
  } else if (spendingMinor > 0) {

    retainedRate = -1
    cashFlowEarned = 0
    cashFlowAvailable = true
  } else if (coverageDays >= 30 && accessibleCashMinor > 0) {

    retainedRate = 0
    cashFlowEarned = 30 * clamp(0.1 / 0.4)
    cashFlowAvailable = true
  } else {
    cashFlowAvailable = false
  }

  let reservesEarned = 0
  let reservesAvailable = false
  let monthsOfReserves: number | undefined

  if (averageMonthlySpendingMinor > 0) {
    monthsOfReserves = accessibleCashMinor / averageMonthlySpendingMinor
    reservesEarned = 20 * clamp(accessibleCashMinor / (3 * averageMonthlySpendingMinor))
    reservesAvailable = true
  } else if (accessibleCashMinor > 0 && coverageDays >= 30) {

    monthsOfReserves = 10
    reservesEarned = 20
    reservesAvailable = true
  } else {
    reservesAvailable = false
  }

  let netWorthEarned = 0
  let netWorthAvailable = false
  let netWorthSpendingRatio: number | undefined

  if (averageMonthlySpendingMinor > 0) {
    netWorthSpendingRatio = netWorthMinor / averageMonthlySpendingMinor
    netWorthEarned = 5 * clamp(netWorthMinor / averageMonthlySpendingMinor)
    netWorthAvailable = true
  } else if (netWorthMinor > 0 && coverageDays >= 30) {
    netWorthSpendingRatio = 10
    netWorthEarned = 5
    netWorthAvailable = true
  } else {
    netWorthAvailable = false
  }

  let creditEarned = 0
  let creditAvailable = false
  let utilization: number | undefined

  if (cards.length === 0 && totalLiabilitiesMinor === 0) {

    creditEarned = 15
    creditAvailable = true
    utilization = 0
  } else if (hasDebtWithUnknownLimit && totalCardLimitMinor === 0) {

    creditAvailable = false
  } else if (totalCardLimitMinor > 0) {
    utilization = totalCardDebtMinor / totalCardLimitMinor
    creditEarned = 15 * clamp((0.8 - utilization) / 0.6)
    creditAvailable = true
  } else if (totalCardDebtMinor === 0) {

    utilization = 0
    creditEarned = 15
    creditAvailable = true
  } else {
    creditAvailable = false
  }

  let paymentEarned = 0
  let paymentAvailable = false

  if (outstandingDueThrough30Days === 0) {

    paymentEarned = 10
    paymentAvailable = true
  } else if (accessibleCashMinor >= 0) {
    paymentEarned = 10 * clamp(accessibleCashMinor / outstandingDueThrough30Days)
    paymentAvailable = true
  } else {
    paymentAvailable = false
  }

  let returnEarned = 0
  let returnAvailable = false
  let drawdownEarned = 0
  let drawdownAvailable = false

  let return90Day: number | undefined
  let drawdown90Day: number | undefined

  if (snapshot.investmentReturn90Day !== undefined && snapshot.investmentReturn90Day !== null) {
    return90Day = snapshot.investmentReturn90Day
    returnEarned = 12 * clamp((return90Day + 0.1) / 0.15)
    returnAvailable = true
  }

  if (snapshot.investmentDrawdown90Day !== undefined && snapshot.investmentDrawdown90Day !== null) {
    drawdown90Day = snapshot.investmentDrawdown90Day
    drawdownEarned = 8 * clamp(1 - drawdown90Day / 0.2)
    drawdownAvailable = true
  }

  if (
    (!returnAvailable || !drawdownAvailable) &&
    snapshot.valuationHistory &&
    snapshot.valuationHistory.length >= 2
  ) {
    const val = computeFlowAdjustedPerformance(snapshot.valuationHistory)
    if (val) {
      if (!returnAvailable) {
        return90Day = val.return90Day
        returnEarned = 12 * clamp((return90Day + 0.1) / 0.15)
        returnAvailable = true
      }
      if (!drawdownAvailable) {
        drawdown90Day = val.drawdown90Day
        drawdownEarned = 8 * clamp(1 - drawdown90Day / 0.2)
        drawdownAvailable = true
      }
    }
  }

  if (!returnAvailable && investmentBalanceMinor === 0 && (!snapshot.holdings || snapshot.holdings.length === 0)) {
    returnAvailable = false
    drawdownAvailable = false
  }

  let eligibleMaximum = 0
  let earnedPoints = 0

  if (cashFlowAvailable) {
    eligibleMaximum += 30
    earnedPoints += cashFlowEarned
  }
  if (reservesAvailable) {
    eligibleMaximum += 20
    earnedPoints += reservesEarned
  }
  if (netWorthAvailable) {
    eligibleMaximum += 5
    earnedPoints += netWorthEarned
  }
  if (creditAvailable) {
    eligibleMaximum += 15
    earnedPoints += creditEarned
  }
  if (paymentAvailable) {
    eligibleMaximum += 10
    earnedPoints += paymentEarned
  }
  if (returnAvailable) {
    eligibleMaximum += 12
    earnedPoints += returnEarned
  }
  if (drawdownAvailable) {
    eligibleMaximum += 8
    earnedPoints += drawdownEarned
  }

  const rawScore = eligibleMaximum > 0 ? (100 * earnedPoints) / eligibleMaximum : 0
  const finalScore = Math.round(rawScore)

  const missingRequirements: string[] = []
  if (accounts.length === 0) {
    missingRequirements.push('No financial accounts connected')
  }
  if (coverageDays < 30) {
    missingRequirements.push(`${30 - coverageDays} more days of ledger history needed`)
  }
  if (eligibleMaximum < 55) {
    missingRequirements.push(`At least 55 eligible evaluation points needed (currently ${eligibleMaximum})`)
  }

  const hasSufficientHistory = coverageDays >= 30 && eligibleMaximum >= 55 && accounts.length > 0

  let band: HealthBand
  let displayStatus: string
  let artworkState: 'good' | 'neutral' | 'bad'
  let artworkTitle: string
  let artworkAlt: string

  if (isOverdueSafeguardTriggered) {

    band = 'bad'
    displayStatus = 'Under pressure'
    artworkState = 'bad'
    artworkTitle = 'Shattered'
    artworkAlt = 'Shattered ruby-red glass ribbon on a crimson reflective floor'
  } else if (!hasSufficientHistory) {
    band = 'insufficient-history'
    displayStatus = 'Building history'
    artworkState = 'neutral'
    artworkTitle = 'Building history'
    artworkAlt = 'Sapphire ribbon with fractures in the ribbed glass'
  } else {
    const mapped = mapScoreToHealthBand(finalScore)
    band = mapped.band
    displayStatus = mapped.displayStatus
    artworkState = mapped.artworkState
    artworkTitle = mapped.artworkTitle
    artworkAlt = mapped.artworkAlt
  }

  const candidateExplanations: Array<{ text: string; weight: number }> = []

  if (isOverdueSafeguardTriggered && overdueShortfall) {
    candidateExplanations.push({
      text: overdueShortfall.reason,
      weight: 1000,
    })
  }

  if (monthsOfReserves !== undefined && monthsOfReserves !== null) {
    const monthsText = monthsOfReserves.toFixed(1)
    candidateExplanations.push({
      text: `Accessible cash covers ${monthsText} ${monthsOfReserves === 1 ? 'month' : 'months'} of recorded spending.`,
      weight: Math.abs(monthsOfReserves - 3) * 10,
    })
  }

  if (retainedRate !== undefined && retainedRate !== null) {
    const pct = Math.round(retainedRate * 100)
    candidateExplanations.push({
      text: `${pct >= 0 ? `${pct}% retained income surplus` : `${Math.abs(pct)}% operating deficit`} across the 90-day window.`,
      weight: Math.abs(retainedRate - 0.2) * 15,
    })
  }

  if (utilization !== undefined && utilization > 0) {
    const utilPct = Math.round(utilization * 100)
    candidateExplanations.push({
      text: `Credit card utilization is at ${utilPct}% of available limit.`,
      weight: utilPct > 50 ? 50 : 20,
    })
  }

  if (return90Day !== undefined) {
    const retPct = (return90Day * 100).toFixed(1)
    candidateExplanations.push({
      text: `Investment portfolio return is ${return90Day >= 0 ? `+${retPct}%` : `${retPct}%`} over the last 90 days.`,
      weight: Math.abs(return90Day) * 25,
    })
  }

  if (candidateExplanations.length === 0) {
    if (missingRequirements.length > 0) {
      candidateExplanations.push({
        text: missingRequirements[0],
        weight: 100,
      })
      if (missingRequirements.length > 1) {
        candidateExplanations.push({
          text: missingRequirements[1],
          weight: 90,
        })
      }
    } else {
      candidateExplanations.push({
        text: 'Financial position is balanced across current accounts.',
        weight: 10,
      })
    }
  }

  while (candidateExplanations.length < 2) {
    candidateExplanations.push({
      text: 'No payment dues or collection shortfalls recorded.',
      weight: 5,
    })
  }

  candidateExplanations.sort((a, b) => b.weight - a.weight)
  const explanations: [string, string] = [candidateExplanations[0].text, candidateExplanations[1].text]

  return {
    band,
    score: hasSufficientHistory && !isOverdueSafeguardTriggered ? finalScore : isOverdueSafeguardTriggered ? finalScore : null,
    displayStatus,
    artworkState,
    artworkTitle,
    artworkAlt,
    explanations,
    overdueShortfall,
    components: {
      cashFlow: {
        earned: cashFlowEarned,
        max: 30,
        available: cashFlowAvailable,
        details: { retainedRate, incomeMinor: externalIncomeMinor, spendingMinor },
      },
      reserves: {
        earned: reservesEarned,
        max: 20,
        available: reservesAvailable,
        details: { accessibleCashMinor, monthsOfSpending: monthsOfReserves },
      },
      netWorth: {
        earned: netWorthEarned,
        max: 5,
        available: netWorthAvailable,
        details: { netWorthMinor, monthsOfSpending: netWorthSpendingRatio },
      },
      creditUtilization: {
        earned: creditEarned,
        max: 15,
        available: creditAvailable,
        details: { utilization, totalDebtMinor: totalCardDebtMinor, totalLimitMinor: totalCardLimitMinor },
      },
      paymentCoverage: {
        earned: paymentEarned,
        max: 10,
        available: paymentAvailable,
        details: { accessibleCashMinor, outstandingDue30DaysMinor: outstandingDueThrough30Days },
      },
      investmentReturn: {
        earned: returnEarned,
        max: 12,
        available: returnAvailable,
        details: { return90Day },
      },
      investmentDrawdown: {
        earned: drawdownEarned,
        max: 8,
        available: drawdownAvailable,
        details: { drawdown: drawdown90Day },
      },
    },
    eligibleMaximum,
    earnedPoints,
    asOfInstant: asOfDate.toISOString(),
    profileCalendarDay,
    coverageDays,
    baseCurrency,
    timeZone,
    investmentEffectiveDate: snapshot.investmentEffectiveDate,
    missingRequirements: missingRequirements.length > 0 ? missingRequirements : undefined,
  }
}

export function computeFlowAdjustedPerformance(
  history: InputValuationHistory[],
): { return90Day: number; drawdown90Day: number } | null {
  if (history.length < 2) return null

  const sorted = [...history].sort((a, b) => a.date.localeCompare(b.date))
  let cumulativeMultiplier = 1.0
  let peakIndex = 1.0
  let maxDrawdown = 0

  for (let i = 1; i < sorted.length; i += 1) {
    const prev = sorted[i - 1]
    const curr = sorted[i]
    const netFlow = curr.netFlowMinor || 0

    const baseVal = prev.portfolioValueMinor
    if (baseVal <= 0) continue

    const subReturn = (curr.portfolioValueMinor - netFlow - baseVal) / baseVal
    cumulativeMultiplier *= 1 + subReturn

    if (cumulativeMultiplier > peakIndex) {
      peakIndex = cumulativeMultiplier
    } else {
      const currentDrop = (peakIndex - cumulativeMultiplier) / peakIndex
      if (currentDrop > maxDrawdown) {
        maxDrawdown = currentDrop
      }
    }
  }

  const return90Day = cumulativeMultiplier - 1
  return {
    return90Day,
    drawdown90Day: maxDrawdown,
  }
}
