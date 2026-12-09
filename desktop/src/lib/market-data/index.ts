import 'server-only'
import type { IMarketDataProvider, MarketObservation } from './types'

export * from './types'

const observationCache = new Map<string, { observation: MarketObservation; cachedAt: number }>()
const CACHE_TTL_MS = 15 * 60 * 1000

export class TwelveDataProvider implements IMarketDataProvider {
  private apiKey: string | null

  constructor(apiKey?: string) {
    this.apiKey = apiKey || process.env.TWELVEDATA_API_KEY || null
  }

  async getQuotes(instruments: string[]): Promise<Map<string, MarketObservation>> {
    const results = new Map<string, MarketObservation>()
    const now = Date.now()
    const needed: string[] = []

    for (const inst of instruments) {
      const cached = observationCache.get(inst)
      if (cached && now - cached.cachedAt < CACHE_TTL_MS) {
        results.set(inst, { ...cached.observation, source: 'cached' })
      } else {
        needed.push(inst)
      }
    }

    if (needed.length === 0) {
      return results
    }

    if (!this.apiKey) {

      return results
    }

    try {

      const symbolsParam = needed.join(',')
      const url = `https://api.twelvedata.com/quote?symbol=${encodeURIComponent(symbolsParam)}&apikey=${this.apiKey}`

      const response = await fetch(url, {
        headers: { Accept: 'application/json' },
        signal: AbortSignal.timeout(6000),
      })

      if (!response.ok) {
        throw new Error(`Twelve Data API returned status ${response.status}`)
      }

      const data = await response.json()
      const retrievedAt = new Date().toISOString()

      const handleSingleQuote = (symbol: string, item: any) => {
        if (!item || item.status === 'error' || !item.close) {

          return
        }

        const price = Math.round(Number.parseFloat(item.close) * 100)
        const isIndia = (item.exchange || '').toUpperCase() === 'NSE' || (item.exchange || '').toUpperCase() === 'BSE'
        const quoteType = isIndia ? 'eod' : item.is_market_open ? 'live' : 'delayed'

        const obs: MarketObservation = {
          instrument: symbol,
          exchange: item.exchange,
          currency: item.currency || (isIndia ? 'INR' : 'USD'),
          priceMinor: price,
          effectiveAt: item.datetime ? new Date(item.datetime).toISOString() : retrievedAt,
          retrievedAt,
          quoteType,
          source: 'twelvedata',
        }
        results.set(symbol, obs)
        observationCache.set(symbol, { observation: obs, cachedAt: now })
      }

      if (needed.length === 1) {
        handleSingleQuote(needed[0], data)
      } else {
        for (const sym of needed) {
          handleSingleQuote(sym, data[sym])
        }
      }
    } catch (_error) {

      for (const inst of needed) {
        const cached = observationCache.get(inst)
        if (cached) {
          results.set(inst, { ...cached.observation, isStale: true, source: 'cached' })
        }
      }
    }

    return results
  }
}

export const defaultMarketDataProvider = new TwelveDataProvider()
