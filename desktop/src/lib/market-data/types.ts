export type QuoteType = 'live' | 'delayed' | 'eod' | 'recorded'
export type ObservationSource = 'twelvedata' | 'recorded-valuation' | 'cached' | 'fixture'

export type MarketObservation = {
  instrument: string
  exchange?: string
  currency: string
  priceMinor: number
  effectiveAt: string
  retrievedAt: string
  quoteType: QuoteType
  source: ObservationSource
  isStale?: boolean
}

export type DatedValuationRecord = {
  id: string | number
  profile: string | number
  account: string | number
  valuationBasis: 'account-total' | 'holdings-sum'
  totalValueMinor: number
  currency: string
  effectiveAt: string
  source: 'user-recorded' | 'market-derived'
  note?: string
}

export type InvestmentHoldingRecord = {
  id: string | number
  profile: string | number
  account: string | number
  instrument: string
  exchange?: string
  currency: string
  quantity: number
  costBasisMinor?: number
  latestPriceMinor?: number
  valuationSource?: ObservationSource
  quoteType?: QuoteType
  effectiveAt: string
}

export interface IMarketDataProvider {
  getQuotes(instruments: string[]): Promise<Map<string, MarketObservation>>
  getHistoricalEOD?(instrument: string, fromDate: string, toDate: string): Promise<MarketObservation[]>
}
