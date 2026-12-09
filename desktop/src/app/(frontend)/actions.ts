'use server'

import config from '@payload-config'
import { createHash, createHmac, randomInt, timingSafeEqual } from 'node:crypto'
import {
  commitTransaction as commitPayloadTransaction,
  createPayloadRequest,
  getPayload,
  killTransaction,
} from 'payload'
import { appAuth } from '@/lib/app-auth'

export type AuthActionResult = {
  ok: boolean
  error?: string
  challengeId?: string
  twoFactorRequired?: boolean
  twoFactorChallengeId?: string
  emailOtpEnabled?: boolean
  metals?: {
    gold24kPer10gMinor: number
    gold22kPer10gMinor: number
    silverPer10gMinor: number
  }
  fxRates?: Record<string, number>
}

export type DocumentAccessResult = AuthActionResult & {
  downloadUrl?: string
  fileName?: string
  mimeType?: string
  previewUrl?: string
}

const text = (value: FormDataEntryValue | null) => (typeof value === 'string' ? value.trim() : '')
const rawText = (value: FormDataEntryValue | null) => (typeof value === 'string' ? value : '')
const validEmail = (email: string): boolean => {
  if (!email || email.length > 254 || /\s/.test(email)) return false
  const at = email.indexOf('@')
  if (at <= 0 || at !== email.lastIndexOf('@')) return false
  const domain = email.slice(at + 1)
  const dot = domain.indexOf('.')
  return dot > 0 && dot < domain.length - 1 && !domain.includes('..')
}
const moneyPattern = /^\d{1,13}(?:\.\d{1,2})?$/
const signedMoneyPattern = /^-?\d{1,13}(?:\.\d{1,2})?$/
const otpPattern = /^\d{6}$/
const maxFileSize = 10 * 1024 * 1024

const transactionTypes = ['expense', 'income', 'transfer'] as const
const transactionCategories = [
  'food',
  'transport',
  'groceries',
  'shopping',
  'housing',
  'health',
  'education',
  'entertainment',
  'utilities',
  'investment',
  'income',
  'transfer',
  'other',
] as const
const expenseCategories = ['hotel', 'food', 'travel', 'shopping', 'entertainment', 'other'] as const

type PayloadInstance = Awaited<ReturnType<typeof getPayload>>
type SharedRequest = Awaited<ReturnType<typeof createPayloadRequest>>

const otpSecret = (): string => {
  const secret = process.env.FINGROW_OTP_HASH_SECRET || process.env.PAYLOAD_SECRET
  if (!secret || Buffer.byteLength(secret) < 32) {
    throw new Error('Email verification requires FINGROW_OTP_HASH_SECRET or PAYLOAD_SECRET (32+ bytes).')
  }
  return secret
}

const hashOTP = (challengeID: string, code: string) =>
  createHmac('sha256', otpSecret()).update(`${challengeID}:${code}`).digest('hex')

const matchesOTP = (storedHash: unknown, challengeID: string, code: string) => {
  if (typeof storedHash !== 'string' || !/^[a-f\d]{64}$/i.test(storedHash)) return false
  return timingSafeEqual(
    Buffer.from(storedHash, 'hex'),
    Buffer.from(hashOTP(challengeID, code), 'hex'),
  )
}

const getRelationshipID = (value: unknown): number | string | undefined => {
  if (typeof value === 'number' || typeof value === 'string') return value
  if (value && typeof value === 'object' && 'id' in value) {
    const id = (value as { id?: unknown }).id
    return typeof id === 'number' || typeof id === 'string' ? id : undefined
  }
  return undefined
}

const hasSameID = (left: unknown, right: unknown) => {
  const leftID = getRelationshipID(left)
  const rightID = getRelationshipID(right)
  return leftID !== undefined && rightID !== undefined && String(leftID) === String(rightID)
}

const validID = (id: unknown): id is number | string =>
  (typeof id === 'number' && Number.isFinite(id)) ||
  (typeof id === 'string' && id.trim().length > 0 && id.length <= 200)

const parseOptionalDate = (value: string) => {
  if (!value) return undefined
  const date = new Date(value)
  return Number.isNaN(date.getTime()) ? null : date.toISOString()
}

const isCompatibleTransactionCategory = (type: string, category: string) => {
  if (type === 'income') return category === 'income'
  if (type === 'transfer') return category === 'transfer'
  return type === 'expense' && category !== 'income' && category !== 'transfer'
}

async function beginSharedRequest(payload: PayloadInstance, user: any = null) {
  const transactionID = await payload.db.beginTransaction()
  const req = await createPayloadRequest({
    payload,
    user,
    ...(transactionID === null ? {} : { req: { transactionID } }),
  })
  return { req, transactionID }
}

async function commitSharedRequest(req: SharedRequest, transactionID: null | number | string) {
  if (transactionID !== null) await commitPayloadTransaction(req)
}

async function rollbackSharedRequest(req: SharedRequest, transactionID: null | number | string) {
  if (transactionID === null) return
  try {
    await killTransaction(req)
  } catch {

  }
}

export async function signUpAction(formData: FormData): Promise<AuthActionResult> {
  const fullName = text(formData.get('fullName')).slice(0, 100)
  const email = text(formData.get('email')).toLowerCase()
  const password = rawText(formData.get('password'))

  if (fullName.length < 2) return { ok: false, error: 'Enter your full name.' }
  if (!validEmail(email)) return { ok: false, error: 'Enter a valid email address.' }
  if (password.length < 8 || password.length > 128) {
    return { ok: false, error: 'Use 8 to 128 characters for your password.' }
  }

  return {
    ok: false,
    error: 'Email verification is required. Request a verification code to create your account.',
  }
}

export async function requestSignUpOTPAction(formData: FormData): Promise<AuthActionResult> {
  const fullName = text(formData.get('fullName')).slice(0, 100)
  const email = text(formData.get('email')).toLowerCase()
  const password = rawText(formData.get('password'))

  if (fullName.length < 2) return { ok: false, error: 'Enter your full name.' }
  if (!validEmail(email)) return { ok: false, error: 'Enter a valid email address.' }
  if (password.length < 8 || password.length > 128) {
    return { ok: false, error: 'Use 8 to 128 characters for your password.' }
  }

  try {
    const payload = await getPayload({ config })
    const domainPayload = payload as any
    if (!payload.email || payload.email.name === 'console') {
      return {
        ok: false,
        error: 'Email delivery is not configured for this deployment.',
      }
    }

    const existing = await payload.find({
      collection: 'users',
      where: { email: { equals: email } },
      limit: 1,
      overrideAccess: true,
    })
    if (existing.docs.length) {
      return { ok: false, error: 'That email is already registered. Sign in instead.' }
    }

    const recent = await domainPayload.count({
      collection: 'email-verifications',
      where: {
        and: [
          { email: { equals: email } },
          {
            createdAt: {
              greater_than: new Date(Date.now() - 15 * 60 * 1000).toISOString(),
            },
          },
        ],
      },
      overrideAccess: true,
    })
    if (recent.totalDocs >= 3) {
      return {
        ok: false,
        error: 'Too many verification requests. Wait 15 minutes before trying again.',
      }
    }

    const code = String(randomInt(100000, 1000000))
    const shared = await beginSharedRequest(payload)
    let challenge: any
    try {
      challenge = await domainPayload.create({
        collection: 'email-verifications',
        data: {
          email,
          codeHash: 'pending',
          expiresAt: new Date(Date.now() + 10 * 60 * 1000).toISOString(),
          attempts: 0,
          consumed: false,
        },
        overrideAccess: true,
        req: shared.req,
      })
      await domainPayload.update({
        collection: 'email-verifications',
        id: challenge.id,
        data: { codeHash: hashOTP(String(challenge.id), code) },
        overrideAccess: true,
        req: shared.req,
      })
      await commitSharedRequest(shared.req, shared.transactionID)
    } catch (error) {
      await rollbackSharedRequest(shared.req, shared.transactionID)
      throw error
    }

    try {
      await payload.email.sendEmail({
        to: email,
        subject: `${code} is your FinGrow verification code`,
        text: `Your FinGrow verification code is ${code}. It expires in 10 minutes. If you did not request this code, you can ignore this email.`,
        html: `<div style="font-family:Arial,sans-serif;max-width:520px;margin:auto;padding:32px;color:#102a46"><p style="font-size:12px;letter-spacing:1.5px;color:#65758b">FINGROW VERIFICATION</p><h1 style="font-size:30px;margin:12px 0">Confirm your email</h1><p style="line-height:1.6;color:#52657a">Enter this one-time code to finish creating your workspace.</p><div style="font-size:34px;font-weight:700;letter-spacing:10px;background:#f3f7fb;border:1px solid #dce6f0;border-radius:12px;padding:20px;text-align:center;margin:24px 0">${code}</div><p style="font-size:13px;color:#65758b">This code expires in 10 minutes. FinGrow will never ask you to share it.</p></div>`,
      })
    } catch {
      await domainPayload.update({
        collection: 'email-verifications',
        id: challenge.id,
        data: { consumed: true },
        overrideAccess: true,
      })
      return {
        ok: false,
        error: 'The verification email could not be sent. Try again later.',
      }
    }

    return { ok: true, challengeId: String(challenge.id) }
  } catch {
    return { ok: false, error: 'Unable to request a verification code. Please try again.' }
  }
}

export async function recordConsentAction(
  consents: {
    transactionalSms: boolean
    encryptedCloudSync: boolean
    localVault: boolean
    thirdPartyAI?: boolean
  },
  _email?: string,
): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in before recording consent.' }
  try {
    const payload = await getPayload({ config })
    const adminPayload = payload as any
    await adminPayload.update({
      collection: 'users',
      id: user.id,
      data: {
        consentedAt: new Date().toISOString(),
        consentVersion: '2026.11-v1',
        consents: {
          transactionalSms: Boolean(consents.transactionalSms),
          encryptedCloudSync: Boolean(consents.encryptedCloudSync),
          localVault: Boolean(consents.localVault),
          thirdPartyAI: Boolean(consents.thirdPartyAI),
        },
      },
      overrideAccess: true,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Consent could not be saved. Please try again.' }
  }
}

export async function withdrawConsentAction(): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in before managing consent.' }
  try {
    const payload = await getPayload({ config })
    const adminPayload = payload as any
    await adminPayload.update({
      collection: 'users',
      id: user.id,
      data: {
        consentedAt: null,
        consentVersion: null,
        consents: { withdrawn: true, withdrawnAt: new Date().toISOString() },
      },
      overrideAccess: true,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Consent could not be withdrawn. Please try again.' }
  }
}

export async function deleteAccountPermanentlyAction(): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in before deleting your account.' }
  try {
    const payload = await getPayload({ config })
    const adminPayload = payload as any

    const ownedCollections = [
      'financial-documents', 'financial-files', 'split-expenses', 'split-groups',
      'financial-plans', 'payment-cards', 'transactions', 'financial-accounts',
      'vault-profiles', 'user-preferences',
    ]
    for (const collection of ownedCollections) {
      await adminPayload.delete({ collection, where: { owner: { equals: user.id } }, overrideAccess: true, user })
    }
    await adminPayload.delete({ collection: 'email-verifications', where: { email: { equals: user.email } }, overrideAccess: true, user })
    await adminPayload.delete({ collection: 'users', id: user.id, overrideAccess: true, user })
    await appAuth.logout()
    return { ok: true }
  } catch {
    return { ok: false, error: 'Your account could not be deleted. Please try again.' }
  }
}

export async function exportVaultDataAction(): Promise<{ ok: boolean; data?: string; error?: string }> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in before exporting your data.' }
  try {
    const payload = await getPayload({ config })
    const find = (collection: string) =>
      (payload as any).find({ collection, depth: 0, pagination: false, limit: 0, overrideAccess: false, user })
    const [
      profiles, accounts, cards, transactions, plans, groups, expenses, documents, preferences,
    ] = await Promise.all([
      find('vault-profiles'), find('financial-accounts'), find('payment-cards'),
      find('transactions'), find('financial-plans'), find('split-groups'),
      find('split-expenses'), find('financial-documents'), find('user-preferences'),
    ])
    return {
      ok: true,
      data: JSON.stringify({
        exportFormat: 'FinGrow Personal Data Export',
        exportedAt: new Date().toISOString(),
        account: { id: user.id, email: user.email },
        profiles: profiles.docs, accounts: accounts.docs, cards: cards.docs,
        transactions: transactions.docs, plans: plans.docs, splitGroups: groups.docs,
        splitExpenses: expenses.docs, documents: documents.docs, preferences: preferences.docs,
      }, null, 2),
    }
  } catch {
    return { ok: false, error: 'Your data could not be exported. Please try again.' }
  }
}

export async function resendSignUpOTPAction(
  email: string,
  fullName: string,
): Promise<AuthActionResult> {
  const cleanEmail = email.trim().toLowerCase()
  if (!validEmail(cleanEmail)) return { ok: false, error: 'Enter a valid email address.' }

  const formData = new FormData()
  formData.set('email', cleanEmail)
  formData.set('fullName', fullName || cleanEmail.split('@')[0])
  formData.set('password', 'dummyPassword123!')
  return requestSignUpOTPAction(formData)
}

export async function verifySignUpOTPAction(
  challengeId: string,
  code: string,
  email: string,
  fullName: string,
  password: string,
): Promise<AuthActionResult> {
  const cleanChallengeID = challengeId.trim()
  const cleanCode = code.replace(/\D/g, '')
  const cleanEmail = email.trim().toLowerCase()
  const cleanName = fullName.trim().slice(0, 100)

  if (!cleanChallengeID || cleanChallengeID.length > 200 || !otpPattern.test(cleanCode)) {
    return { ok: false, error: 'Enter the complete 6-digit code.' }
  }
  if (cleanName.length < 2) return { ok: false, error: 'Enter your full name.' }
  if (!validEmail(cleanEmail)) return { ok: false, error: 'Enter a valid email address.' }
  if (password.length < 8 || password.length > 128) {
    return { ok: false, error: 'Use 8 to 128 characters for your password.' }
  }

  try {
    const payload = await getPayload({ config })
    const domainPayload = payload as any
    const challenge = await domainPayload.findByID({
      collection: 'email-verifications',
      id: cleanChallengeID,
      depth: 0,
      overrideAccess: true,
    })
    const challengeID = String(challenge.id)
    const expiresAt = new Date(challenge.expiresAt).getTime()
    if (
      challenge.consumed ||
      challenge.email !== cleanEmail ||
      !Number.isFinite(expiresAt) ||
      expiresAt <= Date.now() ||
      challenge.attempts >= 5
    ) {
      return { ok: false, error: 'This code has expired. Request a new one.' }
    }

    if (!matchesOTP(challenge.codeHash, challengeID, cleanCode)) {
      await domainPayload.update({
        collection: 'email-verifications',
        id: challenge.id,
        data: { attempts: Math.min(5, Number(challenge.attempts) + 1) },
        overrideAccess: true,
      })
      return { ok: false, error: 'That code is not correct. Check the email and try again.' }
    }

    const existing = await payload.find({
      collection: 'users',
      where: { email: { equals: cleanEmail } },
      limit: 1,
      overrideAccess: true,
    })
    if (existing.docs.length) {
      return { ok: false, error: 'That email is already registered. Sign in instead.' }
    }

    const shared = await beginSharedRequest(payload)
    try {
      const consumed = await domainPayload.update({
        collection: 'email-verifications',
        where: {
          and: [
            { id: { equals: challenge.id } },
            { email: { equals: cleanEmail } },
            { codeHash: { equals: challenge.codeHash } },
            { consumed: { equals: false } },
            { attempts: { less_than: 5 } },
            { expiresAt: { greater_than: new Date().toISOString() } },
          ],
        },
        data: { consumed: true },
        overrideAccess: true,
        req: shared.req,
      })
      if (!consumed?.docs?.length) {
        throw new Error('Verification challenge was already consumed.')
      }

      shared.req.context.emailOTPVerified = true
      const user = await domainPayload.create({
        collection: 'users',
        data: { fullName: cleanName, email: cleanEmail, password },
        context: { emailOTPVerified: true },
        overrideAccess: true,
        req: shared.req,
      })
      await domainPayload.create({
        collection: 'vault-profiles',
        data: {
          owner: user.id,
          name: `${cleanName.split(/\s+/)[0]}'s Personal`,
          kind: 'personal',
          baseCurrency: 'INR',
          accent: 'blue',
        },
        overrideAccess: true,
        req: shared.req,
      })
      await commitSharedRequest(shared.req, shared.transactionID)
    } catch (error) {
      await rollbackSharedRequest(shared.req, shared.transactionID)
      throw error
    }

    try {
      await appAuth.login(cleanEmail, password, false)
      return { ok: true }
    } catch {
      return {
        ok: false,
        error: 'Your account was created. Sign in with your email and password.',
      }
    }
  } catch {
    return { ok: false, error: 'Unable to verify this request. Please request a new code.' }
  }
}

export async function loginAction(formData: FormData): Promise<AuthActionResult> {
  const email = text(formData.get('email')).toLowerCase()
  const password = rawText(formData.get('password'))
  const rememberValue = text(formData.get('remember')).toLowerCase()
  const remember = ['1', 'on', 'true', 'yes'].includes(rememberValue)

  if (!validEmail(email) || !password) {
    return { ok: false, error: 'Enter your email and password.' }
  }

  try {
    await appAuth.login(email, password, remember)
    return { ok: true }
  } catch {
    return { ok: false, error: 'Password or email is incorrect.' }
  }
}

export async function logoutAction(): Promise<AuthActionResult> {
  try {
    await appAuth.logout()
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to end this session. Please try again.' }
  }
}

export async function signOutAction(): Promise<AuthActionResult> {
  return logoutAction()
}

export async function createProfileAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to add a synced profile.' }

  const name = text(formData.get('name')).slice(0, 60)
  const kind = text(formData.get('kind'))
  const allowedKinds = ['personal', 'household', 'business'] as const
  if (name.length < 2) return { ok: false, error: 'Enter a profile name.' }
  if (!allowedKinds.includes(kind as (typeof allowedKinds)[number])) {
    return { ok: false, error: 'Choose a valid profile type.' }
  }

  try {
    const payload = (await getPayload({ config })) as any
    await payload.create({
      collection: 'vault-profiles',
      data: {
        owner: user.id,
        name,
        kind,
        baseCurrency: 'INR',
        accent: kind === 'household' ? 'teal' : kind === 'business' ? 'violet' : 'blue',
      },
      overrideAccess: false,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to create that profile.' }
  }
}

export async function createAccountAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to add a synced account.' }

  const profile = text(formData.get('profile'))
  const name = text(formData.get('name')).slice(0, 80)
  const institution = text(formData.get('institution')).slice(0, 80)
  const type = text(formData.get('type'))
  const balanceText = text(formData.get('balance')) || '0'
  const balance = Number(balanceText)
  const balanceMinor = Math.round(balance * 100)
  const allowedTypes = ['bank', 'credit-card', 'cash', 'investment'] as const
  if (!profile || name.length < 2 || institution.length < 2) {
    return { ok: false, error: 'Complete the account name and institution.' }
  }
  if (
    !allowedTypes.includes(type as (typeof allowedTypes)[number]) ||
    !signedMoneyPattern.test(balanceText) ||
    !Number.isFinite(balance) ||
    !Number.isSafeInteger(balanceMinor)
  ) {
    return { ok: false, error: 'Check the account type and opening balance.' }
  }

  try {
    const payload = (await getPayload({ config })) as any
    await payload.create({
      collection: 'financial-accounts',
      data: {
        owner: user.id,
        profile,
        name,
        institution,
        type,
        currency: 'INR',
        balanceMinor,
        archived: false,
      },
      overrideAccess: false,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to add that account to this profile.' }
  }
}

export async function createTransactionAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to save synced transactions.' }

  const profile = text(formData.get('profile'))
  const account = text(formData.get('account'))
  const destinationAccount = text(formData.get('destinationAccount'))
  const type = text(formData.get('type')).toLowerCase()
  const amount = text(formData.get('amount'))
  const category = text(formData.get('category')).toLowerCase()
  const note = text(formData.get('note')).slice(0, 160)
  const amountMinor = Math.round(Number(amount) * 100)

  if (
    !profile ||
    !account ||
    !moneyPattern.test(amount) ||
    !Number.isSafeInteger(amountMinor) ||
    amountMinor <= 0
  ) {
    return { ok: false, error: 'Enter a valid amount and select an account.' }
  }
  if (
    !transactionTypes.includes(type as (typeof transactionTypes)[number]) ||
    !transactionCategories.includes(category as (typeof transactionCategories)[number]) ||
    !isCompatibleTransactionCategory(type, category)
  ) {
    return { ok: false, error: 'Choose a category that matches the transaction type.' }
  }
  if (type === 'transfer') {
    if (!destinationAccount || hasSameID(account, destinationAccount)) {
      return { ok: false, error: 'Choose a different destination account.' }
    }
  } else if (destinationAccount) {
    return { ok: false, error: 'Only transfers can specify a destination account.' }
  }

  const payload = await getPayload({ config })
  const domainPayload = payload as any
  let shared: { req: SharedRequest; transactionID: null | number | string } | null = null
  try {
    shared = await beginSharedRequest(payload, user)
    shared.req.context.allowTransactionMutation = true
    shared.req.context.adjustingAccountBalance = true
    const source = await domainPayload.findByID({
      collection: 'financial-accounts',
      id: account,
      depth: 0,
      overrideAccess: false,
      req: shared.req,
      user,
    })
    if (!hasSameID(source.profile, profile)) {
      throw new Error('The source account is not in the selected profile.')
    }

    let destination: any = null
    if (type === 'transfer') {
      destination = await domainPayload.findByID({
        collection: 'financial-accounts',
        id: destinationAccount,
        depth: 0,
        overrideAccess: false,
        req: shared.req,
        user,
      })
      if (!hasSameID(destination.profile, profile) || destination.currency !== source.currency) {
        throw new Error('The destination account must use the same profile and currency.')
      }
    }

    const sourceBalance = Number(source.balanceMinor)
    const sourceDelta = type === 'income' ? amountMinor : -amountMinor
    const nextSourceBalance = sourceBalance + sourceDelta
    const nextDestinationBalance = destination
      ? Number(destination.balanceMinor) + amountMinor
      : null
    if (
      !Number.isSafeInteger(sourceBalance) ||
      !Number.isSafeInteger(nextSourceBalance) ||
      (nextDestinationBalance !== null && !Number.isSafeInteger(nextDestinationBalance))
    ) {
      throw new Error('The account balance is outside the supported range.')
    }

    await domainPayload.create({
      collection: 'transactions',
      data: {
        owner: user.id,
        profile,
        account: source.id,
        ...(destination ? { destinationAccount: destination.id } : {}),
        type,
        amountMinor,
        category,
        note,
        occurredAt: new Date().toISOString(),
      },
      overrideAccess: false,
      req: shared.req,
      user,
    })

    await domainPayload.update({
      collection: 'financial-accounts',
      id: source.id,
      data: { balanceMinor: nextSourceBalance },
      overrideAccess: false,
      req: shared.req,
      user,
    })
    if (destination) {
      await domainPayload.update({
        collection: 'financial-accounts',
        id: destination.id,
        data: { balanceMinor: nextDestinationBalance },
        overrideAccess: false,
        req: shared.req,
        user,
      })
    }

    await commitSharedRequest(shared.req, shared.transactionID)
    return { ok: true }
  } catch {
    if (shared) await rollbackSharedRequest(shared.req, shared.transactionID)
    return { ok: false, error: 'Unable to save this transaction.' }
  }
}

export async function createCardAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to add a synced card.' }
  const profile = text(formData.get('profile'))
  const nickname = text(formData.get('nickname')).slice(0, 60)
  const issuer = text(formData.get('issuer')).slice(0, 60)
  const network = text(formData.get('network'))
  const kind = text(formData.get('kind'))
  const lastFour = text(formData.get('lastFour')).replace(/\D/g, '')
  const expiryMonth = Number(text(formData.get('expiryMonth')))
  const expiryYear = Number(text(formData.get('expiryYear')))
  const limit = text(formData.get('limit')) || '0'
  const outstanding = text(formData.get('outstanding'))
  const paymentDueAt = parseOptionalDate(text(formData.get('paymentDueAt')))
  const networks = ['visa', 'mastercard', 'rupay', 'amex', 'other'] as const
  const kinds = ['credit', 'debit', 'prepaid'] as const
  const now = new Date()
  if (!profile || nickname.length < 2 || issuer.length < 2 || !/^\d{4}$/.test(lastFour)) {
    return { ok: false, error: 'Complete the card name, issuer, and final four digits.' }
  }
  if (
    !networks.includes(network as (typeof networks)[number]) ||
    !kinds.includes(kind as (typeof kinds)[number]) ||
    !Number.isInteger(expiryMonth) ||
    !Number.isInteger(expiryYear) ||
    expiryMonth < 1 ||
    expiryMonth > 12 ||
    expiryYear < now.getFullYear() ||
    (expiryYear === now.getFullYear() && expiryMonth < now.getMonth() + 1) ||
    !moneyPattern.test(limit) ||
    (outstanding !== '' && !moneyPattern.test(outstanding)) ||
    paymentDueAt === null
  ) {
    return { ok: false, error: 'Check the network, amounts, expiry date, and payment date.' }
  }

  try {
    const payload = (await getPayload({ config })) as any
    await payload.create({
      collection: 'payment-cards',
      data: {
        owner: user.id,
        profile,
        nickname,
        issuer,
        network,
        kind,
        lastFour,
        expiryMonth,
        expiryYear,
        limitMinor: Math.round(Number(limit) * 100),
        outstandingMinor: outstanding ? Math.round(Number(outstanding) * 100) : 0,
        ...(paymentDueAt ? { paymentDueAt } : {}),
      },
      overrideAccess: false,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to save this card.' }
  }
}

export async function updatePreferencesAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to sync preferences.' }
  const autoLockMinutes = text(formData.get('autoLockMinutes'))
  const density = text(formData.get('density'))
  if (
    !['1', '3', '5', '10', '30'].includes(autoLockMinutes) ||
    !['comfortable', 'compact'].includes(density)
  ) {
    return { ok: false, error: 'Choose valid preference values.' }
  }
  const data = {
    autoLockMinutes,
    privacyMode: text(formData.get('privacyMode')) === 'true',
    localAI: text(formData.get('localAI')) === 'true',
    notifications: text(formData.get('notifications')) === 'true',
    density,
  }
  try {
    const payload = (await getPayload({ config })) as any
    const existing = await payload.find({
      collection: 'user-preferences',
      where: { owner: { equals: user.id } },
      limit: 1,
      overrideAccess: false,
      user,
    })
    if (existing.docs[0]) {
      await payload.update({
        collection: 'user-preferences',
        id: existing.docs[0].id,
        data,
        overrideAccess: false,
        user,
      })
    } else {
      await payload.create({
        collection: 'user-preferences',
        data: { ...data, owner: user.id },
        overrideAccess: false,
        user,
      })
    }
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to sync preferences.' }
  }
}

const boundedNumber = (formData: FormData, name: string, min: number, max: number) => {
  const value = Number(text(formData.get(name)))
  return Number.isFinite(value) && value >= min && value <= max ? value : null
}

export async function createFinancialPlanAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to save a plan.' }
  const planId = text(formData.get('planId'))
  const profile = text(formData.get('profile'))
  const name = text(formData.get('name')).slice(0, 80)
  const currentAge = boundedNumber(formData, 'currentAge', 18, 90)
  const retirementAge = boundedNumber(formData, 'retirementAge', 25, 100)
  const currentInvestment = text(formData.get('currentInvestment'))
  const monthlyInvestment = text(formData.get('monthlyInvestment'))
  const monthlyExpense = text(formData.get('monthlyExpense'))
  const annualReturnRate = boundedNumber(formData, 'annualReturnRate', 0, 40)
  const inflationRate = boundedNumber(formData, 'inflationRate', 0, 20)
  const withdrawalRate = boundedNumber(formData, 'withdrawalRate', 1, 10)
  if (
    !profile ||
    name.length < 2 ||
    currentAge === null ||
    retirementAge === null ||
    retirementAge <= currentAge ||
    !moneyPattern.test(currentInvestment) ||
    !moneyPattern.test(monthlyInvestment) ||
    !moneyPattern.test(monthlyExpense) ||
    annualReturnRate === null ||
    inflationRate === null ||
    withdrawalRate === null
  ) {
    return { ok: false, error: 'Check every planning assumption and retirement age.' }
  }

  const data = {
    profile,
    name,
    currentAge,
    retirementAge,
    currentInvestmentMinor: Math.round(Number(currentInvestment) * 100),
    monthlyInvestmentMinor: Math.round(Number(monthlyInvestment) * 100),
    monthlyExpenseMinor: Math.round(Number(monthlyExpense) * 100),
    annualReturnRate,
    inflationRate,
    withdrawalRate,
  }
  try {
    const payload = (await getPayload({ config })) as any
    if (planId) {
      await payload.update({
        collection: 'financial-plans',
        id: planId,
        data,
        overrideAccess: false,
        user,
      })
    } else {
      await payload.create({
        collection: 'financial-plans',
        data: { ...data, owner: user.id },
        overrideAccess: false,
        user,
      })
    }
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to save this plan.' }
  }
}

export async function createSplitGroupAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to create a group.' }
  const profile = text(formData.get('profile'))
  const name = text(formData.get('name')).slice(0, 80)
  const members = text(formData.get('members'))
    .split(',')
    .map((member) => member.trim())
    .filter(Boolean)
    .slice(0, 30)
    .map((member) => ({ name: member.slice(0, 80) }))
  if (!profile || name.length < 2 || !members.length) {
    return { ok: false, error: 'Enter a group name and at least one member.' }
  }
  if (new Set(members.map((member) => member.name.toLowerCase())).size !== members.length) {
    return { ok: false, error: 'Each group member must have a distinct name.' }
  }
  try {
    const payload = (await getPayload({ config })) as any
    await payload.create({
      collection: 'split-groups',
      data: { owner: user.id, profile, name, members },
      overrideAccess: false,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to create this split group.' }
  }
}

export async function addGroupExpenseAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to record a group expense.' }
  const groupID = text(formData.get('groupId'))
  const description = text(formData.get('title')).slice(0, 120)
  const amount = text(formData.get('amount'))
  const category = text(formData.get('category')).toLowerCase() || 'other'
  const paidBy = text(formData.get('paidBy')).slice(0, 80)
  const occurredAt = parseOptionalDate(
    text(formData.get('occurredAt')) || text(formData.get('date')),
  )
  const amountMinor = Math.round(Number(amount) * 100)
  if (
    !groupID ||
    description.length < 2 ||
    !moneyPattern.test(amount) ||
    !Number.isSafeInteger(amountMinor) ||
    amountMinor <= 0 ||
    !expenseCategories.includes(category as (typeof expenseCategories)[number]) ||
    !paidBy ||
    occurredAt === null
  ) {
    return { ok: false, error: 'Complete the expense amount, category, and payer.' }
  }

  try {
    const payload = (await getPayload({ config })) as any
    const group = await payload.findByID({
      collection: 'split-groups',
      id: groupID,
      depth: 0,
      overrideAccess: false,
      user,
    })
    if (!group.members.some((member: any) => member.name === paidBy)) {
      return { ok: false, error: 'Choose a payer who belongs to this group.' }
    }
    await payload.create({
      collection: 'split-expenses',
      data: {
        owner: user.id,
        group: group.id,
        description,
        amountMinor,
        category,
        paidBy,
        occurredAt: occurredAt ?? new Date().toISOString(),
      },
      overrideAccess: false,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to record this group expense.' }
  }
}

export async function settleGroupAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to settle a group.' }
  const groupID = text(formData.get('groupId'))
  if (!groupID) return { ok: false, error: 'Choose a split group.' }

  try {
    const payload = (await getPayload({ config })) as any
    const group = await payload.findByID({
      collection: 'split-groups',
      id: groupID,
      depth: 0,
      overrideAccess: false,
      user,
    })
    await payload.update({
      collection: 'split-expenses',
      where: {
        and: [
          { group: { equals: group.id } },
          {
            or: [{ settledAt: { exists: false } }, { settledAt: { equals: null } }],
          },
        ],
      },
      data: { settledAt: new Date().toISOString() },
      context: { settlingSplitGroup: true },
      overrideAccess: false,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to settle this group.' }
  }
}

export async function deleteGroupExpenseAction(id: string | number): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to delete a group expense.' }
  if (!validID(id)) return { ok: false, error: 'Choose a valid group expense.' }
  try {
    const payload = (await getPayload({ config })) as any
    await payload.delete({
      collection: 'split-expenses',
      id,
      overrideAccess: false,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to delete this group expense.' }
  }
}

const canonicalDocumentCategory = (value: string) => {
  const normalized: Record<string, string> = {
    insurance: 'insurance',
    statement: 'statement',
    statements: 'statement',
    investment: 'investment',
    investments: 'investment',
    identity: 'identity',
    tax: 'tax',
    other: 'other',
  }
  return normalized[value.toLowerCase()]
}

const detectAllowedMimeType = (data: Buffer) => {
  if (data.length >= 5 && data.subarray(0, 5).toString('ascii') === '%PDF-') {
    return 'application/pdf'
  }
  if (data.length >= 3 && data[0] === 0xff && data[1] === 0xd8 && data[2] === 0xff) {
    return 'image/jpeg'
  }
  const pngSignature = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])
  if (data.length >= pngSignature.length && data.subarray(0, 8).equals(pngSignature)) {
    return 'image/png'
  }
  return null
}

export async function uploadFinancialDocumentAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to upload documents.' }
  const profile = text(formData.get('profile'))
  const title = text(formData.get('title')).slice(0, 120)
  const category = canonicalDocumentCategory(text(formData.get('category')))
  const renewalAt = parseOptionalDate(text(formData.get('renewalAt')))
  const upload = formData.get('file')
  const declaredTypes = ['application/pdf', 'image/jpeg', 'image/png']
  if (
    !profile ||
    title.length < 2 ||
    !category ||
    !(upload instanceof File) ||
    !declaredTypes.includes(upload.type) ||
    upload.size <= 0 ||
    upload.size > maxFileSize ||
    renewalAt === null
  ) {
    return { ok: false, error: 'Choose a PDF, JPG, or PNG under 10 MB.' }
  }

  const data = Buffer.from(await upload.arrayBuffer())
  const detectedType = detectAllowedMimeType(data)
  if (!detectedType || detectedType !== upload.type) {
    return { ok: false, error: 'The uploaded file content does not match its file type.' }
  }
  const fileName =
    upload.name
      .replace(/[\0\r\n/\\]/g, '_')
      .trim()
      .slice(0, 180) ||
    `financial-document.${detectedType === 'application/pdf' ? 'pdf' : detectedType === 'image/png' ? 'png' : 'jpg'}`

  const payload = await getPayload({ config })
  const domainPayload = payload as any
  let shared: { req: SharedRequest; transactionID: null | number | string } | null = null
  let fileDoc: any = null
  try {
    shared = await beginSharedRequest(payload, user)
    fileDoc = await domainPayload.create({
      collection: 'financial-files',
      data: { owner: user.id },
      file: {
        data,
        mimetype: detectedType,
        name: fileName,
        size: data.length,
      },
      overrideAccess: false,
      req: shared.req,
      user,
    })
    await domainPayload.create({
      collection: 'financial-documents',
      data: {
        owner: user.id,
        profile,
        title,
        category,
        file: fileDoc.id,
        ...(renewalAt ? { renewalAt } : {}),
      },
      overrideAccess: false,
      req: shared.req,
      user,
    })
    await commitSharedRequest(shared.req, shared.transactionID)
    return { ok: true }
  } catch {
    if (fileDoc && shared) {
      try {
        await domainPayload.delete({
          collection: 'financial-files',
          id: fileDoc.id,
          context: { deletingFinancialDocument: true },
          overrideAccess: false,
          req: shared.req,
          user,
        })
      } catch {

      }
    }
    if (shared) await rollbackSharedRequest(shared.req, shared.transactionID)
    if (fileDoc) {
      try {
        await domainPayload.delete({
          collection: 'financial-files',
          id: fileDoc.id,
          context: { deletingFinancialDocument: true },
          overrideAccess: false,
          user,
        })
      } catch {

      }
    }
    return { ok: false, error: 'Unable to upload this document.' }
  }
}

export async function getDocumentAccessAction(
  id: string | number,
  mode: 'preview' | 'download' = 'preview',
): Promise<DocumentAccessResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to access this document.' }
  if (!validID(id)) return { ok: false, error: 'Choose a valid document.' }
  try {
    const payload = (await getPayload({ config })) as any
    const document = await payload.findByID({
      collection: 'financial-documents',
      id,
      depth: 0,
      overrideAccess: false,
      user,
    })
    const fileID = getRelationshipID(document.file)
    if (fileID === undefined) throw new Error('Document file is missing.')
    const file = await payload.findByID({
      collection: 'financial-files',
      id: fileID,
      depth: 0,
      overrideAccess: false,
      user,
    })
    if (mode !== 'preview' && mode !== 'download') {
      return { ok: false, error: 'Choose a valid document access mode.' }
    }
    const previewUrl = `/api/documents/${encodeURIComponent(String(document.id))}`
    return {
      ok: true,
      previewUrl,
      downloadUrl: `${previewUrl}?download=1`,
      fileName: file.filename || document.title,
      mimeType: file.mimeType || 'application/octet-stream',
    }
  } catch {
    return { ok: false, error: 'This document is unavailable.' }
  }
}

export async function deleteDocumentAction(id: string | number): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to delete documents.' }
  if (!validID(id)) return { ok: false, error: 'Choose a valid document.' }
  try {
    const payload = (await getPayload({ config })) as any
    await payload.delete({
      collection: 'financial-documents',
      id,
      overrideAccess: false,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to delete this document.' }
  }
}

export async function deleteSplitGroupAction(id: string | number): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to delete split groups.' }
  if (!validID(id)) return { ok: false, error: 'Choose a valid split group.' }
  try {
    const payload = (await getPayload({ config })) as any
    await payload.delete({
      collection: 'split-groups',
      id,
      overrideAccess: false,
      user,
    })
    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to delete this split group.' }
  }
}

export async function recordValuationAction(formData: FormData): Promise<AuthActionResult> {
  const user = await appAuth.currentUser()
  if (!user) return { ok: false, error: 'Sign in to record investment valuations.' }

  const profile = text(formData.get('profile'))
  const account = text(formData.get('account'))
  const amount = text(formData.get('amount'))
  const effectiveAt = text(formData.get('effectiveAt')) || new Date().toISOString()
  const amountMinor = Math.round(Number(amount) * 100)

  if (!profile || !account || !moneyPattern.test(amount) || !Number.isSafeInteger(amountMinor) || amountMinor < 0) {
    return { ok: false, error: 'Enter a valid valuation amount and select an investment account.' }
  }

  try {
    const payload = (await getPayload({ config })) as any
    const existing = await payload.findByID({
      collection: 'financial-accounts',
      id: account,
      depth: 0,
      overrideAccess: false,
      user,
    })
    if (!existing || String(getRelationshipID(existing.profile)) !== profile) {
      return { ok: false, error: 'Choose an investment account belonging to this profile.' }
    }

    await payload.update({
      collection: 'financial-accounts',
      id: account,
      data: {
        balanceMinor: amountMinor,
      },
      overrideAccess: false,
      user,
    })

    return { ok: true }
  } catch {
    return { ok: false, error: 'Unable to save valuation.' }
  }
}

export async function toggleDocumentOfflinePinAction(
  _id: string | number,
  _pinned: boolean,
): Promise<AuthActionResult> {
  return { ok: false, error: 'Offline document pinning requires the FinGrow Desktop app.' }
}

export async function linkCloudAccountAction(
  _email: string,
  _password: string,
): Promise<AuthActionResult> {

  return { ok: false, error: 'Cloud linking is available in the FinGrow Desktop app.' }
}

export async function syncProfileOperationsAction(
  _profileId: string | number,
  _operations: Array<{
    opId: string
    type: string
    payload: Record<string, any>
    clientTimestamp: string
  }>,
): Promise<{
  ok: boolean
  error?: string
  acknowledgedOpIds: string[]
  serverRevision: number
  serverTimestamp: string
}> {

  return {
    ok: false,
    error: 'Operation sync is unavailable. Use encrypted snapshot sync in the desktop app.',
    acknowledgedOpIds: [],
    serverRevision: 0,
    serverTimestamp: new Date().toISOString(),
  }
}
export async function createInvestmentHoldingAction(_formData: FormData): Promise<AuthActionResult> {
  return { ok: false, error: 'Investment holdings are managed in the FinGrow Desktop app.' }
}

export async function recordInvestmentTransactionAction(_formData: FormData): Promise<AuthActionResult> {
  return { ok: false, error: 'Investment transactions are managed in the FinGrow Desktop app.' }
}

export async function toggleInvestmentVisibilityAction(_holdingId: string | number): Promise<AuthActionResult> {
  return { ok: false, error: 'Investment visibility is managed in the FinGrow Desktop app.' }
}

export async function deleteInvestmentHoldingAction(_holdingId: string | number): Promise<AuthActionResult> {
  return { ok: false, error: 'Investment holdings are managed in the FinGrow Desktop app.' }
}

export async function refreshInvestmentQuotesAction(_profile: string | number): Promise<AuthActionResult> {
  return { ok: false, error: 'Live quote refresh is managed in the FinGrow Desktop app.' }
}

export async function importInvestmentReportAction(
  _formData: FormData,
): Promise<AuthActionResult & { importedCount?: number; warnings?: string[] }> {
  return { ok: false, error: 'CAS/report import is managed in the FinGrow Desktop app.' }
}

export async function prepareChatAttachmentsAction(
  _docIds: Array<string | number>,
): Promise<Array<{ id?: string; title: string; category?: string; mimeType: string; base64Content?: string; summary?: string }>> {
  return []
}

export async function runDocumentBackgroundAnalysisAction(_input: {
  docId: string
  profile: string | number
  title: string
  category: string
  fileName: string
  mimeType: string
  docKind: string
}): Promise<{
  ok: boolean
  detectedKind?: string
  modelUsed?: string
  accounts?: Array<Record<string, any>>
  transactions?: Array<Record<string, any>>
  holdings?: Array<Record<string, any>>
  investmentTransactions?: Array<Record<string, any>>
  error?: string
}> {
  return { ok: false, error: 'Background document analysis is managed in FinGrow Desktop.' }
}

export async function applyDocumentAnalysisAction(_input: {
  profile: string | number
  title: string
  accounts: Array<Record<string, any>>
  transactions: Array<Record<string, any>>
  holdings: Array<Record<string, any>>
  investmentTransactions: Array<Record<string, any>>
}): Promise<AuthActionResult> {
  return { ok: false, error: 'Document import is managed in FinGrow Desktop.' }
}

export async function updateAccountAction(_formData: FormData): Promise<AuthActionResult> {
  return { ok: false, error: 'Account editing is managed in the FinGrow Desktop app.' }
}

export async function updateCardAction(_formData: FormData): Promise<AuthActionResult> {
  return { ok: false, error: 'Card editing is managed in the FinGrow Desktop app.' }
}

export async function updateInvestmentHoldingAction(_formData: FormData): Promise<AuthActionResult> {
  return { ok: false, error: 'Investment editing is managed in the FinGrow Desktop app.' }
}

export async function changeVaultPasswordAction(
  _formData: FormData,
): Promise<AuthActionResult & { twoFactorRequired?: boolean }> {
  return { ok: false, error: 'Password changes are managed in the FinGrow Desktop app.' }
}

export async function restoreVaultBackupAction(_rawJson: string): Promise<AuthActionResult> {
  return { ok: false, error: 'Vault backup restore is managed in the FinGrow Desktop app.' }
}

export async function createRecurringRuleAction(_formData: FormData): Promise<AuthActionResult> {
  return { ok: false, error: 'Recurring rules are managed in the FinGrow Desktop app.' }
}

export async function processRecurringRulesAction(
  _profile: string | number,
): Promise<AuthActionResult & { postedCount?: number }> {
  return { ok: false, error: 'Recurring auto-ledger is managed in the FinGrow Desktop app.' }
}

export async function deleteRecurringRuleAction(_ruleId: string): Promise<AuthActionResult> {
  return { ok: false, error: 'Recurring rules are managed in the FinGrow Desktop app.' }
}

export async function upsertCategoryBudgetAction(_formData: FormData): Promise<AuthActionResult> {
  return { ok: false, error: 'Category budgets are managed in the FinGrow Desktop app.' }
}

export async function deleteCategoryBudgetAction(_budgetId: string): Promise<AuthActionResult> {
  return { ok: false, error: 'Category budgets are managed in the FinGrow Desktop app.' }
}

export async function linkGoalBucketAction(_formData: FormData): Promise<AuthActionResult> {
  return { ok: false, error: 'Goal buckets are managed in the FinGrow Desktop app.' }
}

export async function setupRecoveryKeyAction(
  _password: string,
  _recoveryKey: string,
): Promise<AuthActionResult> {
  return { ok: false, error: 'Recovery key management is available in FinGrow Desktop.' }
}

export async function recoverAccountWithOtpAction(_input: {
  method: 'email' | 'totp' | 'key'
  email: string
  challengeId: string
  code: string
  newPassword: string
  recoveryKey?: string
  twoFactorCode?: string
  twoFactorChallengeId?: string
}): Promise<AuthActionResult> {
  return { ok: false, error: 'OTP & recovery key reset is available in FinGrow Desktop.' }
}
