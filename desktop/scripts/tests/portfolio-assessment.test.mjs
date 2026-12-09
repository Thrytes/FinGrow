import test from 'node:test'
import assert from 'node:assert/strict'
import { assessPortfolio, mapScoreToHealthBand } from '../../src/lib/portfolio-assessment.ts'

const base = {
  profileId: 'p1',
  baseCurrency: 'INR',
  knownCoverageDays: 200,
  accounts: [{ id: 'a1', type: 'bank', currency: 'INR', balanceMinor: 50000000 }],
  cards: [{ id: 'c1', limitMinor: 10000000, outstandingMinor: 1000000, paymentDueAt: '2026-12-05T00:00:00.000Z' }],
  transactions: [
    { id: 't1', account: 'a1', type: 'income', amountMinor: 10000000, occurredAt: '2026-10-05T00:00:00.000Z' },
    { id: 't2', account: 'a1', type: 'expense', amountMinor: 4000000, occurredAt: '2026-10-06T00:00:00.000Z' },
  ],
}

test('portfolio assessment handles coverage windows longer than 90 days', () => {
  const result = assessPortfolio(base, new Date('2026-11-27T12:00:00.000Z'))
  assert.ok(result.score >= 0 && result.score <= 100)
  assert.ok(['good', 'neutral', 'bad', 'insufficient-history'].includes(result.band))
  assert.ok(result.components && typeof result.components === 'object')
})

test('score bands remain strict at boundaries', () => {
  assert.equal(mapScoreToHealthBand(39).band, 'bad')
  assert.equal(mapScoreToHealthBand(40).band, 'neutral')
  assert.equal(mapScoreToHealthBand(69).band, 'neutral')
  assert.equal(mapScoreToHealthBand(70).band, 'good')
})
