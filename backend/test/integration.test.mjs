import assert from 'node:assert/strict'
import { createCipheriv, createHash, randomBytes, randomUUID } from 'node:crypto'
import { mkdtempSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import test, { after, before } from 'node:test'

const tempDir = mkdtempSync(join(tmpdir(), 'fingrow-backend-test-'))
process.env.FINGROW_BACKEND_DATA_DIR = tempDir
process.env.FINGROW_OTP_HASH_SECRET = 'test-otp-secret-at-least-32-bytes-long-001'
process.env.FINGROW_TOKEN_HASH_SECRET = 'test-token-secret-at-least-32-bytes-long-002'
delete process.env.TURSO_DATABASE_URL
delete process.env.TURSO_AUTH_TOKEN
delete process.env.GEMINI_API_KEY

const { challengeHash, generateTotpCode, getStore, handleBackendRequest } = await import(
  '../src/server.mjs'
)

async function callApi(method, path, { token, body, ip = '127.0.0.1' } = {}) {
  let statusCode = 200
  let headers = {}
  let rawBody = ''
  const req = {
    method,
    url: path,
    headers: {
      host: '127.0.0.1:4317',
      ...(token ? { authorization: `Bearer ${token}` } : {}),
    },
    body: body === undefined ? undefined : body,
    socket: { remoteAddress: ip },
    async *[Symbol.asyncIterator]() {},
  }
  const res = {
    headersSent: false,
    setHeader(k, v) {
      headers[k.toLowerCase()] = v
    },
    writeHead(status, extra = {}) {
      statusCode = status
      for (const [k, v] of Object.entries(extra)) {
        headers[k.toLowerCase()] = v
      }
      this.headersSent = true
    },
    end(chunk = '') {
      rawBody += String(chunk)
    },
    destroy() {},
  }
  await handleBackendRequest(req, res)
  return {
    status: statusCode,
    headers,
    body: rawBody ? JSON.parse(rawBody) : null,
  }
}

async function seedVerifiedUser({ email, fullName, password }) {
  const db = await getStore()
  await db.initialize()
  const challengeId = randomUUID()
  const code = '123456'
  await db.run(
    `INSERT INTO otp_challenges (id, email, full_name, purpose, profile_name, profile_kind, currency, code_hash, expires_at, created_at)
     VALUES (?, ?, ?, 'account', 'Personal', 'personal', 'INR', ?, ?, ?)`,
    challengeId,
    email,
    fullName,
    challengeHash(challengeId, code),
    Date.now() + 600_000,
    Date.now(),
  )
  const verifyRes = await callApi('POST', '/v1/auth/otp/verify', {
    body: {
      challengeId,
      email,
      fullName,
      password,
      code,
      deviceId: 'dev-1',
      deviceName: 'Test Phone',
      platform: 'android',
    },
  })
  assert.equal(verifyRes.status, 200)
  const token = verifyRes.body.accessToken
  const consentRes = await callApi('POST', '/v1/auth/consent', {
    token,
    body: {
      version: '2026.11-v1',
      consents: {
        transactionalSms: false,
        encryptedCloudSync: true,
        localVault: true,
        thirdPartyAI: false,
      },
    },
  })
  assert.equal(consentRes.status, 200)
  return {
    token,
    userId: verifyRes.body.user.id,
    profileId: verifyRes.body.activeProfileId,
  }
}

before(async () => {
  const db = await getStore()
  await db.initialize()
})

after(async () => {
  const db = await getStore()
  db.close()
  rmSync(tempDir, { recursive: true, force: true })
})

test('GET /health verifies database connectivity dynamically', async () => {
  const res = await callApi('GET', '/health')
  assert.equal(res.status, 200)
  assert.equal(res.body.ok, true)
  assert.equal(res.body.storage, 'connected')
})

test('2FA is enforced at login and email-OTP challenge verification works without otpHash error', async () => {
  const email = 'twofa@example.com'
  const password = 'StrongPassword#123'
  const { token } = await seedVerifiedUser({ email, fullName: 'TwoFA User', password })

  const setupRes = await callApi('POST', '/v1/auth/2fa/setup', { token })
  assert.equal(setupRes.status, 200)
  const { secret, backupCodes } = setupRes.body

  const totp = generateTotpCode(secret)
  const enableRes = await callApi('POST', '/v1/auth/2fa/enable', {
    token,
    body: { secret, totpCode: totp, emailOtpEnabled: true, backupCodes },
  })
  assert.equal(enableRes.status, 200)
  assert.equal(enableRes.body.enabled, true)

  const blockedLogin = await callApi('POST', '/v1/auth/login', {
    body: { email, password },
  })
  assert.equal(blockedLogin.status, 403)
  assert.equal(blockedLogin.body.twoFactorRequired, true)

  const okLogin = await callApi('POST', '/v1/auth/login', {
    body: { email, password, twoFactorCode: generateTotpCode(secret) },
  })
  assert.equal(okLogin.status, 200)
  assert.ok(okLogin.body.accessToken)

  const db = await getStore()
  const challengeId = randomUUID()
  const emailCode = '654321'
  await db.run(
    `INSERT INTO otp_challenges (id, email, full_name, purpose, code_hash, expires_at, created_at)
     VALUES (?, ?, 'TwoFA User', 'account', ?, ?, ?)`,
    challengeId,
    email,
    challengeHash(challengeId, emailCode),
    Date.now() + 600_000,
    Date.now(),
  )
  const emailLogin = await callApi('POST', '/v1/auth/login', {
    body: { email, password, twoFactorCode: emailCode, twoFactorChallengeId: challengeId },
  })
  assert.equal(emailLogin.status, 200)

  const sendOtpRes = await callApi('POST', '/v1/auth/2fa/send-email-otp', { token })
  assert.equal(sendOtpRes.status, 503)
})

test('Document ownership isolation prevents cross-user overwrite and profile 404 has no fallback', async () => {
  const userA = await seedVerifiedUser({
    email: 'usera@example.com',
    fullName: 'User A',
    password: 'PasswordA#123',
  })
  const userB = await seedVerifiedUser({
    email: 'userb@example.com',
    fullName: 'User B',
    password: 'PasswordB#123',
  })

  const docId = 'shared-doc-id-test'
  const pngBytes = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x01])
  const uploadA = await callApi('POST', `/v1/profiles/${userA.profileId}/documents`, {
    token: userA.token,
    body: {
      id: docId,
      title: 'User A Policy',
      category: 'insurance',
      fileName: 'policy.png',
      mimeType: 'image/png',
      base64Content: pngBytes.toString('base64'),
    },
  })
  assert.equal(uploadA.status, 200)

  const uploadB = await callApi('POST', `/v1/profiles/${userB.profileId}/documents`, {
    token: userB.token,
    body: {
      id: docId,
      title: 'Tampered',
      category: 'insurance',
      fileName: 'tampered.png',
      mimeType: 'image/png',
      base64Content: pngBytes.toString('base64'),
    },
  })
  assert.equal(uploadB.status, 403)

  const missingProfile = await callApi('GET', '/v1/profiles/non-existent-profile/documents', {
    token: userA.token,
  })
  assert.equal(missingProfile.status, 404)
})

test('Document scan enforces AI consent and snapshot sync enforces 409 optimistic concurrency', async () => {
  const user = await seedVerifiedUser({
    email: 'sync@example.com',
    fullName: 'Sync User',
    password: 'SyncPassword#1',
  })

  const pngBytes = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x01])
  const scanRes = await callApi('POST', '/v1/documents/scan', {
    token: user.token,
    body: {
      fileName: 'receipt.png',
      mimeType: 'image/png',
      base64Content: pngBytes.toString('base64'),
      extractReceipt: true,
    },
  })
  assert.equal(scanRes.status, 200)
  assert.equal(scanRes.body.aiConsentRequired, true)
  assert.equal(scanRes.body.extracted, null)

  const envelope = {
    formatVersion: 1,
    iv: Buffer.alloc(12, 1).toString('base64'),
    ciphertext: Buffer.alloc(32, 2).toString('base64'),
  }
  const put1 = await callApi('PUT', `/v1/profiles/${user.profileId}/snapshot`, {
    token: user.token,
    body: { expectedRevision: 0, envelope },
  })
  assert.equal(put1.status, 200)
  assert.equal(put1.body.revision, 1)

  const stalePut = await callApi('PUT', `/v1/profiles/${user.profileId}/snapshot`, {
    token: user.token,
    body: { expectedRevision: 0, envelope },
  })
  assert.equal(stalePut.status, 409)
})

test('Recovery key, device sessions, per-profile biometrics, SMS route removal, and account deletion', async () => {
  const user = await seedVerifiedUser({
    email: 'life@example.com',
    fullName: 'Lifecycle User',
    password: 'LifePassword#1',
  })

  const putRec = await callApi('PUT', '/v1/auth/recovery-key', {
    token: user.token,
    body: { recoveryWrappedKey: 'wrapped-key-blob-v1' },
  })
  assert.equal(putRec.status, 200)
  const getRec = await callApi('GET', '/v1/auth/recovery-key', { token: user.token })
  assert.equal(getRec.status, 200)
  assert.equal(getRec.body.hasRecoveryKey, true)

  const unknownRec = await callApi('POST', '/v1/auth/otp/request', {
    body: { email: 'nobody@example.com', purpose: 'recovery' },
  })
  assert.equal(unknownRec.status, 200)
  assert.equal(typeof unknownRec.body.challengeId, 'string')

  const sessionsRes = await callApi('GET', '/v1/auth/sessions', { token: user.token })
  assert.equal(sessionsRes.status, 200)
  assert.equal(sessionsRes.body.sessions.length, 1)
  assert.equal(sessionsRes.body.sessions[0].current, true)

  const refreshRes = await callApi('POST', '/v1/auth/refresh', { token: user.token })
  assert.equal(refreshRes.status, 200)
  const freshToken = refreshRes.body.accessToken
  assert.notEqual(freshToken, user.token)

  const bioPut = await callApi('PUT', `/v1/profiles/${user.profileId}/biometrics`, {
    token: freshToken,
    body: { enabled: true, deviceId: 'dev-1' },
  })
  assert.equal(bioPut.status, 200)
  assert.equal(bioPut.body.enabled, true)

  const bioGet = await callApi('GET', `/v1/profiles/${user.profileId}/biometrics`, {
    token: freshToken,
  })
  assert.equal(bioGet.status, 200)
  assert.equal(bioGet.body.enabled, true)

  const smsRemoved = await callApi('POST', '/v1/mobile/sms/parse', {
    token: freshToken,
    body: { messages: [] },
  })
  assert.equal(smsRemoved.status, 404)

  const delRes = await callApi('DELETE', '/v1/auth/me', { token: freshToken })
  assert.equal(delRes.status, 200)

  const db = await getStore()
  assert.equal(
    await db.get('SELECT id FROM users WHERE id = ?', user.userId),
    undefined,
  )
  assert.equal(
    await db.get('SELECT profile_id FROM profile_biometrics WHERE user_id = ?', user.userId),
    undefined,
  )
})

test('email recovery is independent, single use and retryable without changing snapshot ciphertext', async () => {
  const email = 'enrolled-recovery@example.com'
  const password = 'test-old-password'
  const newPassword = 'test-new-password'
  const deviceId = 'recovery-device'
  const user = await seedVerifiedUser({ email, fullName: 'Recovery Test', password })
  const db = await getStore()
  const account = await db.get('SELECT id FROM users WHERE email = ?', email)
  const profile = await db.get('SELECT id FROM profiles WHERE user_id = ?', account.id)
  const ciphertext = JSON.stringify({ formatVersion: 1, iv: 'before', ciphertext: 'encrypted' })
  await db.run('INSERT INTO encrypted_snapshots (profile_id, revision, envelope_json, updated_at) VALUES (?, 1, ?, ?)', profile.id, ciphertext, Date.now())
  const post = (path, body, token) => callApi('POST', '/v1/auth/vault-recovery/' + path, {
    ip: '127.0.0.12', body: { email, deviceId, ...body }, token,
  })
  const enroll = await post('enroll', { password }, user.token)
  assert.equal(enroll.status, 200)
  const id = randomUUID()
  const code = '549031'
  await db.run(`INSERT INTO otp_challenges (id, email, full_name, purpose, code_hash, expires_at, created_at, recovery_flag)
    VALUES (?, ?, 'Recovery Test', 'account', ?, ?, ?, 1)`, id, email, challengeHash(id, code), Date.now() + 50000, Date.now())
  const proof = await post('verify', { method: 'email', code, challengeId: id })
  assert.equal(proof.status, 200)
  assert.equal(proof.body.deviceKey, enroll.body.deviceKey)
  assert.equal((await post('verify', { method: 'email', code, challengeId: id })).status, 403)
  const operation = randomUUID()
  const request = { operation, ticket: proof.body.ticket, newPassword, syncSecretWrap: '{"encrypted":"test"}' }
  assert.equal((await post('commit', { ...request, deviceId: 'another-device' })).status, 403)
  assert.equal((await post('commit', request)).status, 200)
  assert.equal((await post('commit', request)).status, 200)
  assert.equal((await db.get('SELECT envelope_json FROM encrypted_snapshots WHERE profile_id = ?', profile.id)).envelope_json, ciphertext)
  assert.equal((await callApi('POST', '/v1/auth/login', { body: { email, password } })).status, 401)
  const login = await callApi('POST', '/v1/auth/login', { body: { email, password: newPassword, deviceId } })
  assert.equal(login.status, 200)
  assert.equal(login.body.syncSecretWrap, request.syncSecretWrap)
})

test('authenticator recovery verifies TOTP without sending email and rejects reuse', async () => {
  const email = 'authenticator-recovery@example.com'
  const user = await seedVerifiedUser({ email, fullName: 'TOTP Recovery', password: 'test-totp-password' })
  const secret = 'JBSWY3DPEHPK3PXP'
  const db = await getStore()
  await db.run('INSERT INTO user_2fa (user_id, totp_secret, totp_enabled, email_otp_enabled, backup_codes_json, updated_at) VALUES (?, ?, 1, 0, ?, ?)',
    user.userId, secret, '[]', Date.now())
  const code = generateTotpCode(secret)
  const verify = () => callApi('POST', '/v1/auth/vault-recovery/verify', {
    ip: '127.0.0.13', body: { email, method: 'totp', code, deviceId: 'dev-1' },
  })
  assert.equal((await verify()).status, 200)
  assert.equal((await verify()).status, 403)
})

test('active devices coalesce repeated sessions for one installation', async () => {
  const email = 'devices@example.com'
  const password = 'test-devices-password'
  const { token } = await seedVerifiedUser({ email, fullName: 'Devices Test', password })
  for (let i = 0; i < 2; i++) {
    const response = await callApi('POST', '/v1/auth/login', {
      ip: '127.0.0.14', body: { email, password, deviceId: 'dev-1' },
    })
    assert.equal(response.status, 200)
  }
  const response = await callApi('GET', '/v1/auth/sessions', { token })
  assert.equal(response.body.sessions.length, 1)
  assert.equal(response.body.sessions[0].current, true)
})

test('desktop and Android document envelopes upload without salt and retain their encrypted bytes', async () => {
  const user = await seedVerifiedUser({
    email: 'encrypted-doc@example.com', fullName: 'Encrypted Document', password: 'encrypted-doc-password',
  })
  const path = `/v1/profiles/${user.profileId}/documents`
  const id = 'encrypted-document'
  const file = Buffer.alloc(10 * 1024 * 1024, 7)
  const iv = randomBytes(12)
  const cipher = createCipheriv('aes-256-gcm', randomBytes(32), iv)
  cipher.setAAD(Buffer.from('FinGrow:sync:v1:' + user.profileId))
  const ciphertext = Buffer.concat([
    cipher.update(JSON.stringify({ fileData: file.toString('base64') })),
    cipher.final(),
    cipher.getAuthTag(),
  ]).toString('base64')
  const encryptedEnvelope = { formatVersion: 1, iv: iv.toString('base64'), ciphertext }
  const body = { id, title: 'Financial statement', fileName: 'statement.pdf',
    mimeType: 'application/pdf', fileSize: file.length, encryptedEnvelope }
  const upload = await callApi('POST', path, { token: user.token, body })
  assert.equal(upload.status, 200)
  const fetched = await callApi('GET', path + '/' + id, { token: user.token })
  assert.equal(fetched.status, 200)
  assert.equal(fetched.body.document.fileSize, file.length)
  assert.equal(fetched.body.document.encryptedEnvelope.ciphertext, ciphertext)
  assert.ok(!fetched.body.document.base64Content)
  const invalid = await callApi('POST', path, {
    token: user.token, body: { ...body, encryptedEnvelope: { ...encryptedEnvelope, iv: 'c2hvcnQ=' } },
  })
  assert.equal(invalid.status, 422)
})
