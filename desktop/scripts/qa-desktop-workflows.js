"use strict";
(() => {

  var DATABASE_NAME = "fingrow-desktop-vaults";
  var DATABASE_VERSION = 1;
  var VAULT_STORE = "vaults";
  var VAULT_VERSION = 1;
  var PBKDF2_ITERATIONS = 6e5;
  var REMEMBERED_USER_KEY = "fingrow_remembered_user";
  var LEGACY_KEYS = [
    "fingrow_desktop_user",
    "fingrow_desktop_profiles",
    "fingrow_desktop_accounts",
    "fingrow_desktop_cards",
    "fingrow_desktop_transactions",
    "fingrow_desktop_preferences",
    "fingrow_desktop_plans",
    "fingrow_desktop_groups",
    "fingrow_desktop_documents"
  ];
  var MAX_DOCUMENT_BYTES = 10 * 1024 * 1024;
  var DEFAULT_PREFERENCES = {
    autoLockMinutes: "10",
    privacyMode: false,
    localAI: false,
    notifications: true,
    density: "comfortable"
  };
  var DesktopStoreError = class extends Error {
    constructor(message, code) {
      super(message);
      this.code = code;
      this.name = "DesktopStoreError";
    }
    code;
  };
  var encoder = new TextEncoder();
  var decoder = new TextDecoder("utf-8", { fatal: true });
  var uuidPattern = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
  var emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  var databasePromise = null;
  var initializationPromise = null;
  var initialized = false;
  var unloadHandlerInstalled = false;
  var unlockedKey = null;
  var unlockedEmail = null;
  var unlockedSalt = null;
  var unlockedIterations = PBKDF2_ITERATIONS;
  var unlockedState = null;
  var sessionGeneration = 0;
  var mutationQueue = Promise.resolve();
  var normalizeEmail = (email) => email.trim().toLowerCase();
  var isObject = (value) => typeof value === "object" && value !== null && !Array.isArray(value);
  var asString = (value, maxLength = 200) => typeof value === "string" ? value.trim().slice(0, maxLength) : "";
  var asFiniteNumber = (value) => typeof value === "number" && Number.isFinite(value) ? value : null;
  var asArray = (value) => Array.isArray(value) ? value : [];
  var newID = () => crypto.randomUUID();
  function clone(value) {
    return structuredClone(value);
  }
  function clearUnlockedState() {
    unlockedKey = null;
    unlockedEmail = null;
    unlockedSalt = null;
    unlockedIterations = PBKDF2_ITERATIONS;
    unlockedState = null;
    sessionGeneration += 1;
  }
  function notify() {
    if (typeof window !== "undefined") {
      window.dispatchEvent(new CustomEvent("fingrow:sync"));
    }
  }
  function openDatabase() {
    if (databasePromise) return databasePromise;
    if (typeof indexedDB === "undefined") {
      return Promise.reject(
        new DesktopStoreError("Encrypted desktop storage is unavailable.", "STORAGE_UNAVAILABLE")
      );
    }
    databasePromise = new Promise((resolve, reject) => {
      const request = indexedDB.open(DATABASE_NAME, DATABASE_VERSION);
      request.onupgradeneeded = () => {
        const database = request.result;
        if (!database.objectStoreNames.contains(VAULT_STORE)) {
          database.createObjectStore(VAULT_STORE, { keyPath: "email" });
        }
      };
      request.onerror = () => {
        databasePromise = null;
        reject(
          new DesktopStoreError(
            "Encrypted desktop storage could not be opened.",
            "STORAGE_UNAVAILABLE"
          )
        );
      };
      request.onblocked = () => {
        databasePromise = null;
        reject(
          new DesktopStoreError(
            "Close other FinGrow windows before opening the encrypted vault.",
            "STORAGE_UNAVAILABLE"
          )
        );
      };
      request.onsuccess = () => {
        const database = request.result;
        database.onversionchange = () => database.close();
        resolve(database);
      };
    });
    return databasePromise;
  }
  async function getVaultRecord(email) {
    const database = await openDatabase();
    return new Promise((resolve, reject) => {
      const transaction = database.transaction(VAULT_STORE, "readonly");
      const request = transaction.objectStore(VAULT_STORE).get(email);
      request.onsuccess = () => resolve(request.result);
      request.onerror = () => reject(new DesktopStoreError("The encrypted vault could not be read.", "STORAGE_UNAVAILABLE"));
    });
  }
  async function putVaultRecord(record) {
    const database = await openDatabase();
    await new Promise((resolve, reject) => {
      const transaction = database.transaction(VAULT_STORE, "readwrite");
      transaction.objectStore(VAULT_STORE).put(record);
      transaction.oncomplete = () => resolve();
      transaction.onerror = () => reject(
        new DesktopStoreError("The encrypted vault could not be saved.", "STORAGE_UNAVAILABLE")
      );
      transaction.onabort = () => reject(
        new DesktopStoreError("The encrypted vault save was cancelled.", "STORAGE_UNAVAILABLE")
      );
    });
  }
  async function deriveVaultKey(password, salt, iterations) {
    const keyMaterial = await crypto.subtle.importKey(
      "raw",
      encoder.encode(password),
      "PBKDF2",
      false,
      ["deriveKey"]
    );
    return crypto.subtle.deriveKey(
      { name: "PBKDF2", hash: "SHA-256", salt: new Uint8Array(salt).buffer, iterations },
      keyMaterial,
      { name: "AES-GCM", length: 256 },
      false,
      ["encrypt", "decrypt"]
    );
  }
  var additionalData = (email) => encoder.encode(`FinGrow:v${VAULT_VERSION}:${email}`);
  async function encryptState(email, state, key, salt, iterations) {
    const iv = crypto.getRandomValues(new Uint8Array(12));
    const ciphertext = await crypto.subtle.encrypt(
      { name: "AES-GCM", iv, additionalData: additionalData(email), tagLength: 128 },
      key,
      encoder.encode(JSON.stringify(state))
    );
    return {
      email,
      format: VAULT_VERSION,
      iterations,
      salt: salt.slice().buffer,
      iv: iv.buffer,
      ciphertext
    };
  }
  async function decryptState(record, key) {
    try {
      const plaintext = await crypto.subtle.decrypt(
        {
          name: "AES-GCM",
          iv: new Uint8Array(record.iv),
          additionalData: additionalData(record.email),
          tagLength: 128
        },
        key,
        record.ciphertext
      );
      return JSON.parse(decoder.decode(plaintext));
    } catch {
      throw new DesktopStoreError("Password or email is incorrect.", "INVALID_CREDENTIALS");
    }
  }
  function base64ByteLength(value) {
    if (!value) return 0;
    const padding = value.endsWith("==") ? 2 : value.endsWith("=") ? 1 : 0;
    return Math.floor(value.length * 3 / 4) - padding;
  }
  function encodeDocumentBytes(bytes) {
    let binary = "";
    const chunkSize = 32768;
    for (let offset = 0; offset < bytes.length; offset += chunkSize) {
      binary += String.fromCharCode(...bytes.subarray(offset, offset + chunkSize));
    }
    return btoa(binary);
  }
  function decodeDocumentBytes(value) {
    const binary = atob(value);
    const bytes = new Uint8Array(binary.length);
    for (let index = 0; index < binary.length; index += 1) {
      bytes[index] = binary.charCodeAt(index);
    }
    return bytes;
  }
  function assertUniqueIDs(items, label) {
    const ids =  new Set();
    for (const item of items) {
      const id = String(item.id);
      if (!uuidPattern.test(id) || ids.has(id)) {
        throw new DesktopStoreError(`The ${label} data is invalid.`, "INVALID_STATE");
      }
      ids.add(id);
    }
  }
  function assertVaultState(state, email) {
    if (!isObject(state) || state.version !== VAULT_VERSION || !isObject(state.currentUser) || normalizeEmail(String(state.currentUser.email || "")) !== email || !uuidPattern.test(String(state.currentUser.id)) || !Array.isArray(state.profiles) || !Array.isArray(state.accounts) || !Array.isArray(state.cards) || !Array.isArray(state.transactions) || !isObject(state.preferences) || !Array.isArray(state.plans) || !Array.isArray(state.splitGroups) || !Array.isArray(state.documents)) {
      throw new DesktopStoreError("The encrypted vault is damaged or incompatible.", "INVALID_STATE");
    }
    assertUniqueIDs(state.profiles, "profile");
    assertUniqueIDs(state.accounts, "account");
    assertUniqueIDs(state.cards, "card");
    assertUniqueIDs(state.transactions, "transaction");
    assertUniqueIDs(state.plans, "plan");
    assertUniqueIDs(state.splitGroups, "split group");
    assertUniqueIDs(state.documents, "document");
    const profileIDs = new Set(state.profiles.map((profile) => String(profile.id)));
    const accountsByID = new Map(state.accounts.map((account) => [String(account.id), account]));
    const hasProfile = (value) => profileIDs.has(String(value));
    if (state.accounts.some((item) => !hasProfile(item.profile)) || state.cards.some((item) => !hasProfile(item.profile)) || state.transactions.some((item) => {
      const source = accountsByID.get(String(item.account));
      const destination = item.destinationAccount == null ? null : accountsByID.get(String(item.destinationAccount));
      return !hasProfile(item.profile) || !source || String(source.profile) !== String(item.profile) || item.destinationAccount != null && (!destination || String(destination.profile) !== String(item.profile));
    }) || state.plans.some((item) => !hasProfile(item.profile)) || state.splitGroups.some((item) => !hasProfile(item.profile)) || state.documents.some((item) => !hasProfile(item.profile))) {
      throw new DesktopStoreError(
        "The encrypted vault contains invalid relationships.",
        "INVALID_STATE"
      );
    }
    for (const group of state.splitGroups) {
      if (!Array.isArray(group.expenses)) {
        throw new DesktopStoreError("The split group data is invalid.", "INVALID_STATE");
      }
      assertUniqueIDs(group.expenses, "split expense");
    }
    for (const document2 of state.documents) {
      const byteLength = base64ByteLength(document2.fileData);
      if (typeof document2.fileData !== "string" || byteLength <= 0 || byteLength > MAX_DOCUMENT_BYTES || byteLength !== document2.fileSize) {
        throw new DesktopStoreError("The document data is invalid.", "INVALID_STATE");
      }
    }
    if (!["5", "10", "30"].includes(state.preferences.autoLockMinutes) || !["comfortable", "compact"].includes(state.preferences.density) || typeof state.preferences.privacyMode !== "boolean" || typeof state.preferences.localAI !== "boolean" || typeof state.preferences.notifications !== "boolean") {
      throw new DesktopStoreError("The preference data is invalid.", "INVALID_STATE");
    }
  }
  function readRememberedUser() {
    if (typeof localStorage === "undefined") return null;
    try {
      const raw = localStorage.getItem(REMEMBERED_USER_KEY);
      if (!raw) return null;
      const value = JSON.parse(raw);
      if (!isObject(value)) return null;
      const name = asString(value.name, 100);
      const email = normalizeEmail(asString(value.email, 254));
      return name && emailPattern.test(email) ? { name, email } : null;
    } catch {
      return null;
    }
  }
  function setRememberedUser(user, remember) {
    if (typeof localStorage === "undefined") return;
    try {
      if (remember) {
        localStorage.setItem(
          REMEMBERED_USER_KEY,
          JSON.stringify({ name: user.fullName, email: normalizeEmail(user.email) })
        );
      } else {
        localStorage.removeItem(REMEMBERED_USER_KEY);
      }
    } catch {
    }
  }
  function readLegacyJSON(key) {
    try {
      const raw = localStorage.getItem(key);
      return raw === null ? void 0 : JSON.parse(raw);
    } catch {
      return void 0;
    }
  }
  function hasLegacyData() {
    if (typeof localStorage === "undefined") return false;
    try {
      return LEGACY_KEYS.some((key) => localStorage.getItem(key) !== null);
    } catch {
      return false;
    }
  }
  function hasLegacyDataFor(email) {
    return readRememberedUser()?.email === normalizeEmail(email) && hasLegacyData();
  }
  function removeLegacyData() {
    try {
      for (const key of LEGACY_KEYS) localStorage.removeItem(key);
      sessionStorage.removeItem("fingrow_desktop_user");
    } catch {
    }
  }
  function clearObsoleteOTPData() {
    try {
      for (let index = localStorage.length - 1; index >= 0; index -= 1) {
        const key = localStorage.key(index);
        if (key?.startsWith("otp_")) localStorage.removeItem(key);
      }
    } catch {
    }
  }
  function importLegacyData(state) {
    const next = clone(state);
    const profileMap =  new Map();
    const accountMap =  new Map();
    const importedProfiles = [];
    const profileKinds = ["personal", "household", "business"];
    const profileAccents = ["blue", "teal", "violet", "amber"];
    asArray(readLegacyJSON("fingrow_desktop_profiles")).forEach((raw, index) => {
      if (!isObject(raw)) return;
      const name = asString(raw.name, 60);
      const kind = asString(raw.kind);
      const accent = asString(raw.accent);
      if (!name || !profileKinds.includes(kind)) return;
      const id = newID();
      profileMap.set(String(raw.id ?? index), id);
      importedProfiles.push({
        id,
        name,
        kind,
        baseCurrency: asString(raw.baseCurrency, 3) || "INR",
        accent: profileAccents.includes(accent) ? accent : "blue"
      });
    });
    const freshWorkspace = next.profiles.length === 1 && next.accounts.length === 0 && next.cards.length === 0 && next.transactions.length === 0 && next.plans.length === 0 && next.splitGroups.length === 0 && next.documents.length === 0;
    if (importedProfiles.length) {
      next.profiles = freshWorkspace ? importedProfiles : [...next.profiles, ...importedProfiles];
    }
    const resolveProfile = (value) => profileMap.get(String(value)) || String(next.profiles.find((profile) => String(profile.id) === String(value))?.id || "") || String(next.profiles[0]?.id || "");
    const accountTypes = ["bank", "credit-card", "cash", "investment"];
    const accounts = [];
    asArray(readLegacyJSON("fingrow_desktop_accounts")).forEach((raw, index) => {
      if (!isObject(raw)) return;
      const profile = resolveProfile(raw.profile);
      const name = asString(raw.name, 80);
      const institution = asString(raw.institution, 80);
      const type = asString(raw.type);
      const balanceMinor = asFiniteNumber(raw.balanceMinor);
      if (!profile || !name || !institution || !accountTypes.includes(type) || balanceMinor === null)
        return;
      const id = newID();
      accountMap.set(String(raw.id ?? index), id);
      accounts.push({
        id,
        profile,
        name,
        institution,
        type,
        currency: asString(raw.currency, 3) || "INR",
        balanceMinor: Math.round(balanceMinor),
        lastFour: /^\d{4}$/.test(asString(raw.lastFour)) ? asString(raw.lastFour) : null
      });
    });
    next.accounts = [...next.accounts, ...accounts];
    const cardNetworks = ["visa", "mastercard", "rupay", "amex", "other"];
    const cardKinds = ["credit", "debit", "prepaid"];
    const cards = asArray(readLegacyJSON("fingrow_desktop_cards")).flatMap((raw) => {
      if (!isObject(raw)) return [];
      const profile = resolveProfile(raw.profile);
      const network = asString(raw.network);
      const kind = asString(raw.kind);
      const expiryMonth = asFiniteNumber(raw.expiryMonth);
      const expiryYear = asFiniteNumber(raw.expiryYear);
      const limitMinor = asFiniteNumber(raw.limitMinor);
      const outstandingMinor = asFiniteNumber(raw.outstandingMinor);
      if (!profile || !cardNetworks.includes(network) || !cardKinds.includes(kind) || expiryMonth === null || expiryYear === null || limitMinor === null || outstandingMinor === null || !/^\d{4}$/.test(asString(raw.lastFour)))
        return [];
      return [
        {
          id: newID(),
          profile,
          nickname: asString(raw.nickname, 60),
          issuer: asString(raw.issuer, 60),
          network,
          kind,
          lastFour: asString(raw.lastFour),
          expiryMonth: Math.round(expiryMonth),
          expiryYear: Math.round(expiryYear),
          limitMinor: Math.round(limitMinor),
          outstandingMinor: Math.round(outstandingMinor),
          paymentDueAt: asString(raw.paymentDueAt) || null
        }
      ];
    });
    next.cards = [...next.cards, ...cards];
    const transactionTypes2 = ["expense", "income", "transfer"];
    const transactions = asArray(readLegacyJSON("fingrow_desktop_transactions")).flatMap((raw) => {
      if (!isObject(raw)) return [];
      const profile = resolveProfile(raw.profile);
      const account = accountMap.get(String(raw.account));
      const type = asString(raw.type);
      const amountMinor = asFiniteNumber(raw.amountMinor);
      if (!profile || !account || !transactionTypes2.includes(type) || amountMinor === null) return [];
      const destinationAccount = accountMap.get(String(raw.destinationAccount));
      return [
        {
          id: newID(),
          profile,
          account,
          ...destinationAccount ? { destinationAccount } : {},
          type,
          amountMinor: Math.round(amountMinor),
          category: asString(raw.category, 40) || "other",
          note: asString(raw.note, 160) || null,
          occurredAt: asString(raw.occurredAt) || ( new Date()).toISOString()
        }
      ];
    });
    next.transactions = [...next.transactions, ...transactions];
    const plans = asArray(readLegacyJSON("fingrow_desktop_plans")).flatMap((raw) => {
      if (!isObject(raw)) return [];
      const profile = resolveProfile(raw.profile);
      const values = [
        raw.currentAge,
        raw.retirementAge,
        raw.currentInvestmentMinor,
        raw.monthlyInvestmentMinor,
        raw.monthlyExpenseMinor,
        raw.annualReturnRate,
        raw.inflationRate,
        raw.withdrawalRate
      ].map(asFiniteNumber);
      if (!profile || values.some((value) => value === null)) return [];
      return [
        {
          id: newID(),
          profile,
          name: asString(raw.name, 80),
          currentAge: values[0],
          retirementAge: values[1],
          currentInvestmentMinor: Math.round(values[2]),
          monthlyInvestmentMinor: Math.round(values[3]),
          monthlyExpenseMinor: Math.round(values[4]),
          annualReturnRate: values[5],
          inflationRate: values[6],
          withdrawalRate: values[7]
        }
      ];
    });
    next.plans = [...next.plans, ...plans];
    const splitCategories2 = ["hotel", "food", "travel", "shopping", "entertainment", "other"];
    const splitGroups = asArray(readLegacyJSON("fingrow_desktop_groups")).flatMap((raw) => {
      if (!isObject(raw)) return [];
      const profile = resolveProfile(raw.profile);
      const name = asString(raw.name, 80);
      const members = asArray(raw.members).flatMap(
        (member) => isObject(member) && asString(member.name, 80) ? [
          {
            name: asString(member.name, 80),
            ...asString(member.email, 254) ? { email: asString(member.email, 254) } : {}
          }
        ] : []
      );
      if (!profile || !name || !members.length) return [];
      const expenses = asArray(raw.expenses).flatMap((expense) => {
        if (!isObject(expense)) return [];
        const category = asString(expense.category);
        const amountMinor = asFiniteNumber(expense.amountMinor);
        const title = asString(expense.title, 120);
        const paidBy = asString(expense.paidBy, 80);
        if (!splitCategories2.includes(category) || amountMinor === null || !title || !paidBy)
          return [];
        return [
          {
            id: newID(),
            title,
            amountMinor: Math.round(amountMinor),
            category,
            paidBy,
            date: asString(expense.date) || ( new Date()).toISOString(),
            settledAt: asString(expense.settledAt) || null
          }
        ];
      });
      return [
        {
          id: newID(),
          profile,
          name,
          members,
          expenses,
          createdAt: asString(raw.createdAt) || ( new Date()).toISOString()
        }
      ];
    });
    next.splitGroups = [...next.splitGroups, ...splitGroups];
    const documents = asArray(readLegacyJSON("fingrow_desktop_documents")).flatMap((raw) => {
      if (!isObject(raw)) return [];
      const profile = resolveProfile(raw.profile);
      const rawFileData = typeof raw.fileData === "string" ? raw.fileData.trim() : "";
      if (!profile || !rawFileData || rawFileData.length > Math.ceil(MAX_DOCUMENT_BYTES * 4 / 3) + 4) {
        return [];
      }
      let bytes;
      try {
        bytes = decodeDocumentBytes(rawFileData);
      } catch {
        return [];
      }
      if (bytes.byteLength <= 0 || bytes.byteLength > MAX_DOCUMENT_BYTES) return [];
      const createdAt = asString(raw.createdAt) || ( new Date()).toISOString();
      return [
        {
          id: newID(),
          profile,
          title: asString(raw.title, 120),
          category: asString(raw.category, 40) || "other",
          createdAt,
          updatedAt: asString(raw.updatedAt) || createdAt,
          renewalAt: asString(raw.renewalAt) || null,
          fileName: asString(raw.fileName, 255) || "document",
          fileSize: bytes.byteLength,
          mimeType: asString(raw.mimeType, 100) || "application/octet-stream",
          fileData: encodeDocumentBytes(bytes)
        }
      ];
    });
    next.documents = [...next.documents, ...documents];
    const preferences = readLegacyJSON("fingrow_desktop_preferences");
    if (isObject(preferences) && ["5", "10", "30"].includes(String(preferences.autoLockMinutes)) && ["comfortable", "compact"].includes(String(preferences.density)) && typeof preferences.privacyMode === "boolean" && typeof preferences.localAI === "boolean" && typeof preferences.notifications === "boolean") {
      next.preferences = {
        autoLockMinutes: String(preferences.autoLockMinutes),
        privacyMode: preferences.privacyMode,
        localAI: preferences.localAI,
        notifications: preferences.notifications,
        density: String(preferences.density)
      };
    }
    next.legacyImportedAt = ( new Date()).toISOString();
    return next;
  }
  async function ensureInitialized() {
    if (!initialized) {
      throw new DesktopStoreError("The desktop vault has not finished loading.", "NOT_INITIALIZED");
    }
  }
  var desktopStore = {
    async init() {
      if (initialized) return;
      if (initializationPromise) return initializationPromise;
      initializationPromise = (async () => {
        await openDatabase();
        clearUnlockedState();
        clearObsoleteOTPData();
        if (!unloadHandlerInstalled && typeof window !== "undefined") {
          window.addEventListener("pagehide", clearUnlockedState);
          unloadHandlerInstalled = true;
        }
        initialized = true;
      })();
      try {
        await initializationPromise;
      } catch (error) {
        initializationPromise = null;
        throw error;
      }
    },
    async createVault({
      email: rawEmail,
      fullName: rawFullName,
      password,
      remember = false,
      importLegacy = true
    }) {
      await ensureInitialized();
      const email = normalizeEmail(rawEmail);
      const fullName = rawFullName.trim().slice(0, 100);
      if (!emailPattern.test(email) || fullName.length < 2 || password.length < 8) {
        throw new DesktopStoreError("The account details are invalid.", "INVALID_STATE");
      }
      if (await getVaultRecord(email)) {
        throw new DesktopStoreError(
          "That email is already registered. Sign in instead.",
          "ALREADY_EXISTS"
        );
      }
      const salt = crypto.getRandomValues(new Uint8Array(16));
      const key = await deriveVaultKey(password, salt, PBKDF2_ITERATIONS);
      const user = { id: newID(), fullName, email };
      const firstName = fullName.split(/\s+/)[0];
      let state = {
        version: VAULT_VERSION,
        currentUser: user,
        profiles: [
          {
            id: newID(),
            name: `${firstName}'s Personal`,
            kind: "personal",
            baseCurrency: "INR",
            accent: "blue"
          }
        ],
        accounts: [],
        cards: [],
        transactions: [],
        preferences: clone(DEFAULT_PREFERENCES),
        plans: [],
        splitGroups: [],
        documents: []
      };
      const importedLegacy = importLegacy && hasLegacyDataFor(email);
      if (importedLegacy) state = importLegacyData(state);
      assertVaultState(state, email);
      await putVaultRecord(await encryptState(email, state, key, salt, PBKDF2_ITERATIONS));
      if (importedLegacy) removeLegacyData();
      clearUnlockedState();
      unlockedEmail = email;
      unlockedKey = key;
      unlockedSalt = salt;
      unlockedIterations = PBKDF2_ITERATIONS;
      unlockedState = state;
      setRememberedUser(user, remember);
      notify();
    },
    async unlockVault({
      email: rawEmail,
      password,
      remember = false,
      importLegacy = true
    }) {
      await ensureInitialized();
      const email = normalizeEmail(rawEmail);
      clearUnlockedState();
      if (!emailPattern.test(email) || !password) {
        throw new DesktopStoreError("Password or email is incorrect.", "INVALID_CREDENTIALS");
      }
      const record = await getVaultRecord(email);
      if (!record || record.format !== VAULT_VERSION || !Number.isInteger(record.iterations) || record.iterations < 1e5 || record.iterations > 2e6 || new Uint8Array(record.salt).byteLength !== 16 || new Uint8Array(record.iv).byteLength !== 12) {
        throw new DesktopStoreError("Password or email is incorrect.", "INVALID_CREDENTIALS");
      }
      const salt = new Uint8Array(record.salt);
      const key = await deriveVaultKey(password, salt, record.iterations);
      let state = await decryptState(record, key);
      try {
        assertVaultState(state, email);
      } catch {
        throw new DesktopStoreError(
          "The encrypted vault is damaged or incompatible.",
          "CORRUPT_VAULT"
        );
      }
      const importedLegacy = importLegacy && !state.legacyImportedAt && hasLegacyDataFor(email);
      if (importedLegacy) {
        state = importLegacyData(state);
        assertVaultState(state, email);
        await putVaultRecord(await encryptState(email, state, key, salt, record.iterations));
        removeLegacyData();
      } else if (state.legacyImportedAt && hasLegacyDataFor(email)) {
        removeLegacyData();
      }
      unlockedEmail = email;
      unlockedKey = key;
      unlockedSalt = salt;
      unlockedIterations = record.iterations;
      unlockedState = state;
      setRememberedUser(state.currentUser, remember);
      notify();
    },
    lock() {
      clearUnlockedState();
      notify();
    },
    isUnlocked() {
      return unlockedState !== null && unlockedKey !== null;
    },
    getRememberedUser() {
      return readRememberedUser();
    },
    getSnapshot() {
      if (!unlockedState) return null;
      const state = clone(unlockedState);
      const documents = state.documents.map(({ fileData: _fileData, ...document2 }) => document2);
      const { legacyImportedAt: _legacyImportedAt, ...snapshot } = state;
      return { ...snapshot, documents };
    },
    getCurrentUser() {
      return unlockedState ? clone(unlockedState.currentUser) : null;
    },
    getProfiles() {
      return unlockedState ? clone(unlockedState.profiles) : [];
    },
    getAccounts() {
      return unlockedState ? clone(unlockedState.accounts) : [];
    },
    getCards() {
      return unlockedState ? clone(unlockedState.cards) : [];
    },
    getTransactions() {
      return unlockedState ? clone(unlockedState.transactions) : [];
    },
    getPreferences() {
      return clone(unlockedState?.preferences ?? DEFAULT_PREFERENCES);
    },
    getPlans() {
      return unlockedState ? clone(unlockedState.plans) : [];
    },
    getSplitGroups() {
      return unlockedState ? clone(unlockedState.splitGroups) : [];
    },
    getDocuments() {
      if (!unlockedState) return [];
      return unlockedState.documents.map(({ fileData: _fileData, ...document2 }) => clone(document2));
    },
    getDocumentBytes(id) {
      if (!unlockedState || !unlockedKey) {
        throw new DesktopStoreError("Unlock the workspace to access documents.", "VAULT_LOCKED");
      }
      const document2 = unlockedState.documents.find((item) => String(item.id) === String(id));
      if (!document2) {
        throw new DesktopStoreError("Document not found.", "NOT_FOUND");
      }
      return {
        bytes: decodeDocumentBytes(document2.fileData),
        fileName: document2.fileName,
        mimeType: document2.mimeType
      };
    },
    async mutate(mutation) {
      await ensureInitialized();
      const operation = mutationQueue.then(async () => {
        if (!unlockedState || !unlockedKey || !unlockedEmail || !unlockedSalt) {
          throw new DesktopStoreError("Unlock the workspace before making changes.", "VAULT_LOCKED");
        }
        const generation = sessionGeneration;
        const email = unlockedEmail;
        const key = unlockedKey;
        const salt = unlockedSalt.slice();
        const iterations = unlockedIterations;
        const draft = clone(unlockedState);
        const result = await mutation(draft);
        assertVaultState(draft, email);
        if (generation !== sessionGeneration) {
          throw new DesktopStoreError(
            "The workspace was locked before the change completed.",
            "VAULT_LOCKED"
          );
        }
        await putVaultRecord(await encryptState(email, draft, key, salt, iterations));
        if (generation !== sessionGeneration) {
          throw new DesktopStoreError(
            "The workspace was locked before the change completed.",
            "VAULT_LOCKED"
          );
        }
        unlockedState = draft;
        notify();
        return result;
      });
      mutationQueue = operation.then(
        () => void 0,
        () => void 0
      );
      return operation;
    },
    notify
  };

  var validEmail = (email) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
  var moneyPattern = /^\d{1,13}(?:\.\d{1,2})?$/;
  var signedMoneyPattern = /^-?\d{1,13}(?:\.\d{1,2})?$/;
  var datePattern = /^\d{4}-\d{2}-\d{2}$/;
  var transactionTypes = ["expense", "income", "transfer"];
  var transactionCategories = [
    "food",
    "transport",
    "groceries",
    "shopping",
    "housing",
    "health",
    "education",
    "entertainment",
    "utilities",
    "investment",
    "income",
    "transfer",
    "other"
  ];
  var splitCategories = ["hotel", "food", "travel", "shopping", "entertainment", "other"];
  var documentCategories = [
    "insurance",
    "statement",
    "investment",
    "identity",
    "tax",
    "other"
  ];
  var documentTypes = ["application/pdf", "image/jpeg", "image/png"];
  var text = (value) => typeof value === "string" ? value.trim() : "";
  var rawText = (value) => typeof value === "string" ? value : "";
  var ActionValidationError = class extends Error {
  };
  var invalid = (message) => {
    throw new ActionValidationError(message);
  };
  function actionError(error, fallback) {
    if (error instanceof ActionValidationError) return { ok: false, error: error.message };
    if (error instanceof DesktopStoreError) {
      if (error.code === "VAULT_LOCKED" || error.code === "NOT_INITIALIZED") {
        return { ok: false, error: "Unlock the workspace before making changes." };
      }
      if (error.code === "ALREADY_EXISTS" || error.code === "INVALID_CREDENTIALS") {
        return { ok: false, error: error.message };
      }
    }
    return { ok: false, error: fallback };
  }
  async function persistMutation(fallback, mutation) {
    try {
      await desktopStore.mutate(mutation);
      return { ok: true };
    } catch (error) {
      return actionError(error, fallback);
    }
  }
  function booleanChoice(formData, names, fallback) {
    for (const name of names) {
      if (!formData.has(name)) continue;
      return ["1", "on", "true", "yes"].includes(text(formData.get(name)).toLowerCase());
    }
    return fallback;
  }
  function rememberChoice(formData, email, fallback) {
    if (formData.has("remember") || formData.has("rememberMe")) {
      return booleanChoice(formData, ["remember", "rememberMe"], false);
    }
    return desktopStore.getRememberedUser()?.email === email || fallback;
  }
  function importLegacyChoice(formData) {
    return booleanChoice(formData, ["importLegacy"], true);
  }
  async function createLocalVault(formData, rememberByDefault) {
    const fullName = text(formData.get("fullName")).slice(0, 100);
    const email = text(formData.get("email")).toLowerCase();
    const password = rawText(formData.get("password"));
    if (fullName.length < 2) return { ok: false, error: "Enter your full name." };
    if (!validEmail(email)) return { ok: false, error: "Enter a valid email address." };
    if (password.length < 8 || password.length > 128) {
      return { ok: false, error: "Use 8 to 128 characters for your password." };
    }
    try {
      await desktopStore.createVault({
        fullName,
        email,
        password,
        remember: rememberChoice(formData, email, rememberByDefault),
        importLegacy: importLegacyChoice(formData)
      });
      return { ok: true };
    } catch (error) {
      return actionError(error, "Unable to create the encrypted local vault.");
    }
  }
  async function signUpAction(formData) {
    return createLocalVault(formData, true);
  }
  async function loginAction(formData) {
    const email = text(formData.get("email")).toLowerCase();
    const password = rawText(formData.get("password"));
    if (!validEmail(email) || !password) {
      return { ok: false, error: "Enter your email and password." };
    }
    try {
      await desktopStore.unlockVault({
        email,
        password,
        remember: rememberChoice(formData, email, false),
        importLegacy: importLegacyChoice(formData)
      });
      return { ok: true };
    } catch (error) {
      if (error instanceof DesktopStoreError && error.code === "CORRUPT_VAULT") {
        return { ok: false, error: "This local vault is damaged and cannot be opened." };
      }
      return { ok: false, error: "Password or email is incorrect." };
    }
  }
  async function logoutAction() {
    desktopStore.lock();
    return { ok: true };
  }
  var profileExists = (state, id) => state.profiles.some((profile) => String(profile.id) === id);
  async function createProfileAction(formData) {
    const name = text(formData.get("name")).slice(0, 60);
    const kind = text(formData.get("kind"));
    const allowedKinds = ["personal", "household", "business"];
    if (name.length < 2) return { ok: false, error: "Enter a profile name." };
    if (!allowedKinds.includes(kind)) {
      return { ok: false, error: "Choose a valid profile type." };
    }
    return persistMutation("Unable to create that profile.", (state) => {
      state.profiles.push({
        id: crypto.randomUUID(),
        name,
        kind,
        baseCurrency: "INR",
        accent: kind === "household" ? "teal" : kind === "business" ? "violet" : "blue"
      });
    });
  }
  async function createAccountAction(formData) {
    const profile = text(formData.get("profile"));
    const name = text(formData.get("name")).slice(0, 80);
    const institution = text(formData.get("institution")).slice(0, 80);
    const type = text(formData.get("type"));
    const balanceText = text(formData.get("balance")) || "0";
    const balanceMinor = Math.round(Number(balanceText) * 100);
    const lastFour = text(formData.get("lastFour")).replace(/\D/g, "");
    const accountTypes = ["bank", "credit-card", "cash", "investment"];
    if (!profile || name.length < 2 || institution.length < 2) {
      return { ok: false, error: "Complete the account name and institution." };
    }
    if (!accountTypes.includes(type) || !signedMoneyPattern.test(balanceText) || lastFour && !/^\d{4}$/.test(lastFour) || !Number.isSafeInteger(balanceMinor)) {
      return { ok: false, error: "Check the account type and opening balance." };
    }
    return persistMutation("Unable to add that account to this profile.", (state) => {
      if (!profileExists(state, profile)) invalid("Choose a valid profile.");
      state.accounts.unshift({
        id: crypto.randomUUID(),
        profile,
        name,
        institution,
        type,
        currency: "INR",
        balanceMinor,
        lastFour: lastFour || null
      });
    });
  }
  async function createTransactionAction(formData) {
    const profile = text(formData.get("profile"));
    const account = text(formData.get("account"));
    const destinationAccount = text(formData.get("destinationAccount"));
    const type = text(formData.get("type")).toLowerCase();
    const amount = text(formData.get("amount"));
    const category = text(formData.get("category")).toLowerCase();
    const note = text(formData.get("note")).slice(0, 160);
    if (!profile || !account || !moneyPattern.test(amount) || Number(amount) <= 0) {
      return { ok: false, error: "Enter a valid amount and select an account." };
    }
    if (!transactionTypes.includes(type) || !transactionCategories.includes(category) || type === "income" && category !== "income" || type === "transfer" && category !== "transfer" || type === "expense" && (category === "income" || category === "transfer")) {
      return { ok: false, error: "Choose a valid transaction type and category." };
    }
    if (type === "transfer" && (!destinationAccount || destinationAccount === account)) {
      return { ok: false, error: "Choose a different destination account for the transfer." };
    }
    const amountMinor = Math.round(Number(amount) * 100);
    return persistMutation("Unable to save this transaction.", (state) => {
      if (!profileExists(state, profile)) invalid("Choose a valid profile.");
      const source = state.accounts.find((item) => String(item.id) === account);
      if (!source || String(source.profile) !== profile) {
        throw new ActionValidationError("Choose a valid account.");
      }
      const destination = destinationAccount ? state.accounts.find((item) => String(item.id) === destinationAccount) : void 0;
      if (type === "transfer" && (!destination || String(destination.profile) !== profile)) {
        invalid("Choose a valid destination account.");
      }
      if (type === "transfer" && destination && destination.currency !== source.currency) {
        invalid("Transfers require accounts in the same currency.");
      }
      const nextSourceBalance = source.balanceMinor + (type === "income" ? amountMinor : -amountMinor);
      const nextDestinationBalance = destination ? destination.balanceMinor + amountMinor : null;
      if (!Number.isSafeInteger(nextSourceBalance) || nextDestinationBalance !== null && !Number.isSafeInteger(nextDestinationBalance)) {
        invalid("The resulting account balance is outside the supported range.");
      }
      source.balanceMinor = nextSourceBalance;
      if (type === "transfer" && destination && nextDestinationBalance !== null) {
        destination.balanceMinor = nextDestinationBalance;
      }
      state.transactions.unshift({
        id: crypto.randomUUID(),
        profile,
        account,
        ...type === "transfer" ? { destinationAccount } : {},
        type,
        amountMinor,
        category,
        note: note || null,
        occurredAt: ( new Date()).toISOString()
      });
    });
  }
  function validDate(value) {
    if (!datePattern.test(value)) return false;
    const parsed =  new Date(`${value}T00:00:00Z`);
    return !Number.isNaN(parsed.getTime()) && parsed.toISOString().slice(0, 10) === value;
  }
  async function createCardAction(formData) {
    const profile = text(formData.get("profile"));
    const nickname = text(formData.get("nickname")).slice(0, 60);
    const issuer = text(formData.get("issuer")).slice(0, 60);
    const network = text(formData.get("network")).toLowerCase();
    const kind = text(formData.get("kind")).toLowerCase();
    const lastFour = text(formData.get("lastFour")).replace(/\D/g, "");
    const expiryMonth = Number(text(formData.get("expiryMonth")));
    const expiryYear = Number(text(formData.get("expiryYear")));
    const limit = text(formData.get("limit")) || "0";
    const outstanding = text(formData.get("outstanding")) || "0";
    const paymentDueAt = text(formData.get("paymentDueAt"));
    const networks = ["visa", "mastercard", "rupay", "amex", "other"];
    const kinds = ["credit", "debit", "prepaid"];
    const now =  new Date();
    if (!profile || nickname.length < 2 || issuer.length < 2 || !/^\d{4}$/.test(lastFour)) {
      return { ok: false, error: "Complete the card name, issuer, and final four digits." };
    }
    if (!networks.includes(network) || !kinds.includes(kind) || !Number.isInteger(expiryMonth) || expiryMonth < 1 || expiryMonth > 12 || !Number.isInteger(expiryYear) || expiryYear < now.getFullYear() || expiryYear === now.getFullYear() && expiryMonth < now.getMonth() + 1 || !moneyPattern.test(limit) || !moneyPattern.test(outstanding) || paymentDueAt && !validDate(paymentDueAt)) {
      return { ok: false, error: "Check the network, expiry date, limit, and amount due." };
    }
    return persistMutation("Unable to save this card.", (state) => {
      if (!profileExists(state, profile)) invalid("Choose a valid profile.");
      state.cards.unshift({
        id: crypto.randomUUID(),
        profile,
        nickname,
        issuer,
        network,
        kind,
        lastFour,
        expiryMonth,
        expiryYear,
        limitMinor: Math.round(Number(limit) * 100),
        outstandingMinor: Math.round(Number(outstanding) * 100),
        paymentDueAt: paymentDueAt || null
      });
    });
  }
  async function updatePreferencesAction(formData) {
    const autoLockMinutes = text(formData.get("autoLockMinutes"));
    const density = text(formData.get("density"));
    if (!["5", "10", "30"].includes(autoLockMinutes) || !["comfortable", "compact"].includes(density)) {
      return { ok: false, error: "Choose valid preference values." };
    }
    return persistMutation("Unable to save preferences.", (state) => {
      state.preferences = {
        autoLockMinutes,
        privacyMode: text(formData.get("privacyMode")) === "true",
        localAI: text(formData.get("localAI")) === "true",
        notifications: text(formData.get("notifications")) === "true",
        density
      };
    });
  }
  var boundedNumber = (formData, name, minimum, maximum) => {
    const value = Number(text(formData.get(name)));
    return Number.isFinite(value) && value >= minimum && value <= maximum ? value : null;
  };
  async function createFinancialPlanAction(formData) {
    const planId = text(formData.get("planId"));
    const profile = text(formData.get("profile"));
    const name = text(formData.get("name")).slice(0, 80);
    const currentAge = boundedNumber(formData, "currentAge", 18, 90);
    const retirementAge = boundedNumber(formData, "retirementAge", 25, 100);
    const currentInvestment = text(formData.get("currentInvestment"));
    const monthlyInvestment = text(formData.get("monthlyInvestment"));
    const monthlyExpense = text(formData.get("monthlyExpense"));
    const annualReturnRate = boundedNumber(formData, "annualReturnRate", 0, 40);
    const inflationRate = boundedNumber(formData, "inflationRate", 0, 20);
    const withdrawalRate = boundedNumber(formData, "withdrawalRate", 1, 10);
    if (!profile || name.length < 2 || currentAge === null || retirementAge === null || retirementAge <= currentAge || !moneyPattern.test(currentInvestment) || !moneyPattern.test(monthlyInvestment) || !moneyPattern.test(monthlyExpense) || annualReturnRate === null || inflationRate === null || withdrawalRate === null) {
      return { ok: false, error: "Check every planning assumption and retirement age." };
    }
    return persistMutation("Unable to save this plan.", (state) => {
      if (!profileExists(state, profile)) invalid("Choose a valid profile.");
      const plan = {
        id: planId || crypto.randomUUID(),
        profile,
        name,
        currentAge,
        retirementAge,
        currentInvestmentMinor: Math.round(Number(currentInvestment) * 100),
        monthlyInvestmentMinor: Math.round(Number(monthlyInvestment) * 100),
        monthlyExpenseMinor: Math.round(Number(monthlyExpense) * 100),
        annualReturnRate,
        inflationRate,
        withdrawalRate
      };
      if (planId) {
        const index = state.plans.findIndex((item) => String(item.id) === planId);
        if (index < 0 || String(state.plans[index].profile) !== profile) invalid("Plan not found.");
        state.plans[index] = plan;
      } else {
        state.plans.unshift(plan);
      }
    });
  }
  async function createSplitGroupAction(formData) {
    const profile = text(formData.get("profile"));
    const name = text(formData.get("name")).slice(0, 80);
    const seen =  new Set();
    const members = text(formData.get("members")).split(",").map((member) => member.trim().slice(0, 80)).filter((member) => {
      const key = member.toLowerCase();
      if (!member || seen.has(key)) return false;
      seen.add(key);
      return true;
    }).slice(0, 30).map((member) => ({ name: member }));
    if (!profile || name.length < 2 || !members.length) {
      return { ok: false, error: "Enter a group name and at least one member." };
    }
    return persistMutation("Unable to create this split group.", (state) => {
      if (!profileExists(state, profile)) invalid("Choose a valid profile.");
      state.splitGroups.unshift({
        id: crypto.randomUUID(),
        profile,
        name,
        members,
        expenses: [],
        createdAt: ( new Date()).toISOString()
      });
    });
  }
  async function addGroupExpenseAction(formData) {
    const groupId = text(formData.get("groupId"));
    const title = text(formData.get("title")).slice(0, 120);
    const amount = text(formData.get("amount"));
    const category = text(formData.get("category")).toLowerCase();
    const paidBy = text(formData.get("paidBy")).slice(0, 80);
    if (!groupId || title.length < 2 || !moneyPattern.test(amount) || Number(amount) <= 0) {
      return { ok: false, error: "Enter a valid expense description and amount." };
    }
    if (!splitCategories.includes(category)) {
      return { ok: false, error: "Choose a valid expense category." };
    }
    return persistMutation("Unable to add this group expense.", (state) => {
      const group = state.splitGroups.find((item) => String(item.id) === groupId);
      if (!group) throw new ActionValidationError("Group not found.");
      if (!group.members.some((member) => member.name === paidBy)) {
        invalid("Choose a group member who paid this expense.");
      }
      group.expenses.unshift({
        id: crypto.randomUUID(),
        title,
        amountMinor: Math.round(Number(amount) * 100),
        category,
        paidBy,
        date: ( new Date()).toISOString(),
        settledAt: null
      });
    });
  }
  async function settleGroupAction(formData) {
    const groupId = text(formData.get("groupId"));
    if (!groupId) return { ok: false, error: "Group not found." };
    return persistMutation("Unable to settle this group.", (state) => {
      const group = state.splitGroups.find((item) => String(item.id) === groupId);
      if (!group) throw new ActionValidationError("Group not found.");
      const settledAt = ( new Date()).toISOString();
      group.expenses = group.expenses.map(
        (expense) => expense.settledAt ? expense : { ...expense, settledAt }
      );
    });
  }
  async function deleteGroupExpenseAction(expenseId) {
    return persistMutation("Unable to delete this group expense.", (state) => {
      const group = state.splitGroups.find(
        (item) => item.expenses.some((expense) => String(expense.id) === String(expenseId))
      );
      if (!group) throw new ActionValidationError("Expense not found.");
      const next = group.expenses.filter((expense) => String(expense.id) !== String(expenseId));
      if (next.length === group.expenses.length) invalid("Expense not found.");
      group.expenses = next;
    });
  }
  async function deleteSplitGroupAction(id) {
    return persistMutation("Unable to delete this split group.", (state) => {
      const next = state.splitGroups.filter((group) => String(group.id) !== String(id));
      if (next.length === state.splitGroups.length) invalid("Group not found.");
      state.splitGroups = next;
    });
  }
  function matchesFileSignature(bytes, mimeType) {
    if (mimeType === "application/pdf") {
      return bytes.length >= 5 && String.fromCharCode(...bytes.subarray(0, 5)) === "%PDF-";
    }
    if (mimeType === "image/jpeg") {
      return bytes.length >= 3 && bytes[0] === 255 && bytes[1] === 216 && bytes[2] === 255;
    }
    return bytes.length >= 8 && bytes[0] === 137 && bytes[1] === 80 && bytes[2] === 78 && bytes[3] === 71 && bytes[4] === 13 && bytes[5] === 10 && bytes[6] === 26 && bytes[7] === 10;
  }
  async function uploadFinancialDocumentAction(formData) {
    const profile = text(formData.get("profile"));
    const title = text(formData.get("title")).slice(0, 120);
    const category = text(formData.get("category")).toLowerCase();
    const renewalAt = text(formData.get("renewalAt"));
    const upload = formData.get("file");
    if (!profile || title.length < 2 || !documentCategories.includes(category) || !(upload instanceof File) || !documentTypes.includes(upload.type) || upload.size <= 0 || upload.size > MAX_DOCUMENT_BYTES || renewalAt && !validDate(renewalAt)) {
      return { ok: false, error: "Choose a PDF, JPG, or PNG under 10 MB." };
    }
    try {
      const bytes = new Uint8Array(await upload.arrayBuffer());
      if (bytes.byteLength !== upload.size || bytes.byteLength > MAX_DOCUMENT_BYTES) {
        return { ok: false, error: "Choose a PDF, JPG, or PNG under 10 MB." };
      }
      if (!matchesFileSignature(bytes, upload.type)) {
        return { ok: false, error: "The selected file does not match its PDF, JPG, or PNG type." };
      }
      const now = ( new Date()).toISOString();
      return persistMutation("Unable to encrypt and save this document.", (state) => {
        if (!profileExists(state, profile)) invalid("Choose a valid profile.");
        const document2 = {
          id: crypto.randomUUID(),
          profile,
          title,
          category,
          fileName: upload.name.slice(0, 255),
          fileSize: bytes.byteLength,
          mimeType: upload.type,
          createdAt: now,
          updatedAt: now,
          renewalAt: renewalAt || null,
          fileData: encodeDocumentBytes(bytes)
        };
        state.documents.unshift(document2);
      });
    } catch (error) {
      return actionError(error, "Unable to encrypt and save this document.");
    }
  }
  async function deleteDocumentAction(id) {
    return persistMutation("Unable to delete this document.", (state) => {
      const next = state.documents.filter((document2) => String(document2.id) !== String(id));
      if (next.length === state.documents.length) invalid("Document not found.");
      state.documents = next;
    });
  }
  async function getDocumentAccessAction(id, mode) {
    if (mode !== "preview" && mode !== "download") {
      return { ok: false, error: "Choose a valid document access mode." };
    }
    try {
      const document2 = desktopStore.getDocumentBytes(id);
      const dataUrl = `data:${document2.mimeType};base64,${encodeDocumentBytes(document2.bytes)}`;
      return {
        ok: true,
        dataUrl,
        previewUrl: dataUrl,
        downloadUrl: dataUrl,
        fileName: document2.fileName,
        mimeType: document2.mimeType,
        mode
      };
    } catch (error) {
      return actionError(error, "Unable to decrypt this document.");
    }
  }
  async function recordValuationAction(formData) {
    const profile = text(formData.get("profile"));
    const account = text(formData.get("account"));
    const amount = text(formData.get("amount"));
    if (!profile || !account || !moneyPattern.test(amount) || Number(amount) < 0) {
      return { ok: false, error: "Enter a valid valuation amount and select an investment account." };
    }
    const amountMinor = Math.round(Number(amount) * 100);
    return persistMutation("Unable to save this valuation.", (state) => {
      const target = state.accounts.find((item) => String(item.id) === account);
      if (!target || String(target.profile) !== profile || target.type !== "investment") {
        throw new ActionValidationError("Choose a valid account belonging to this profile.");
      }
      target.balanceMinor = amountMinor;
    });
  }
  async function toggleDocumentOfflinePinAction(id, pinned) {
    return persistMutation("Unable to update document offline pin.", (state) => {
      if (!state.documents.some((document2) => String(document2.id) === String(id))) {
        invalid("Document not found.");
      }
      const pins = new Set(state.pinnedDocumentIds?.map(String) || []);
      if (pinned) {
        pins.add(String(id));
      } else {
        pins.delete(String(id));
      }
      ;
      state.pinnedDocumentIds = Array.from(pins);
    });
  }
  async function linkCloudAccountAction(email, _password) {
    const cleanEmail = email.trim().toLowerCase();
    if (!validEmail(cleanEmail)) {
      return { ok: false, error: "Enter a valid email address." };
    }
    return { ok: false, error: "Cloud synchronization is not configured in this desktop build. Your vault remains saved locally." };
  }
  async function syncProfileOperationsAction(_profileId, operations) {
    return {
      ok: false,
      error: "Cloud synchronization is not configured. No operations were uploaded.",
      acknowledgedOpIds: [],
      serverRevision: 0,
      serverTimestamp: ( new Date()).toISOString()
    };
  }

  var results = [];
  var fd = (values) => {
    const data = new FormData();
    for (const [key, value] of Object.entries(values)) data.set(key, value);
    return data;
  };
  var assert = (value, message = "Assertion failed") => {
    if (!value) throw new Error(message);
  };
  var ok = async (promise) => {
    const value = await promise;
    assert(value.ok, value.error);
  };
  var test = async (name, fn) => {
    try {
      await fn();
      results.push({ name, passed: true });
    } catch (error) {
      results.push({ name, passed: false, error: String(error) });
    }
    document.body.textContent = JSON.stringify({ running: true, results }, null, 2);
  };
  async function run() {
    const email = "audit-" + Date.now() + "@example.invalid";
    const password = crypto.randomUUID();
    await desktopStore.init();
    await test("Reject invalid signup", async () => assert(!(await signUpAction(fd({ fullName: "A", email, password }))).ok));
    await test("Create encrypted vault", () => ok(signUpAction(fd({ fullName: "Audit Profile", email, password, importLegacy: "false", remember: "false" }))));
    const profile = String(desktopStore.getProfiles()[0].id);
    await test("Reject duplicate signup", async () => assert(!(await signUpAction(fd({ fullName: "Audit Profile", email, password }))).ok));
    await test("Create bank and investment accounts", async () => {
      for (const [name, type] of [["Checking", "bank"], ["Savings", "bank"], ["Portfolio", "investment"]]) await ok(createAccountAction(fd({ profile, name, type, institution: "Audit Bank", balance: "1000" })));
      assert(desktopStore.getAccounts().length === 3);
    });
    const bank = String(desktopStore.getAccounts().find((x) => x.name === "Checking").id);
    const second = String(desktopStore.getAccounts().find((x) => x.name === "Savings").id);
    const investment = String(desktopStore.getAccounts().find((x) => x.type === "investment").id);
    await test("Reject invalid account without mutation", async () => {
      assert(!(await createAccountAction(fd({ profile, name: "Invalid", type: "bank", institution: "Audit Bank", balance: "NaN" }))).ok);
      assert(desktopStore.getAccounts().length === 3);
    });
    await test("Income increases account balance", async () => {
      await ok(createTransactionAction(fd({ profile, account: bank, type: "income", category: "income", amount: "100" })));
      assert(desktopStore.getAccounts().find((x) => String(x.id) === bank).balanceMinor === 11e4);
    });
    await test("Expense decreases balance", async () => {
      await ok(createTransactionAction(fd({ profile, account: bank, type: "expense", category: "food", amount: "25.50" })));
      assert(desktopStore.getAccounts().find((x) => String(x.id) === bank).balanceMinor === 107450);
    });
    await test("Transfer conserves total money", async () => {
      const before = desktopStore.getAccounts().reduce((s, x) => s + x.balanceMinor, 0);
      await ok(createTransactionAction(fd({ profile, account: bank, destinationAccount: second, type: "transfer", category: "transfer", amount: "50" })));
      assert(desktopStore.getAccounts().reduce((s, x) => s + x.balanceMinor, 0) === before);
    });
    await test("Reject self transfer", async () => assert(!(await createTransactionAction(fd({ profile, account: bank, destinationAccount: bank, type: "transfer", category: "transfer", amount: "50" }))).ok));
    await test("Reject negative expense", async () => assert(!(await createTransactionAction(fd({ profile, account: bank, type: "expense", category: "food", amount: "-1" }))).ok));
    await test("Reject foreign profile transaction", async () => assert(!(await createTransactionAction(fd({ profile: "missing", account: bank, type: "expense", category: "food", amount: "1" }))).ok));
    await test("Concurrent transactions preserve both updates", async () => {
      const before = desktopStore.getAccounts().find((x) => String(x.id) === bank).balanceMinor;
      await Promise.all([1, 2].map(() => ok(createTransactionAction(fd({ profile, account: bank, type: "income", category: "income", amount: "1" })))));
      assert(desktopStore.getAccounts().find((x) => String(x.id) === bank).balanceMinor === before + 200);
    });
    await test("Create credit card", () => ok(createCardAction(fd({ profile, nickname: "Audit Card", issuer: "Audit Bank", network: "visa", kind: "credit", lastFour: "4242", expiryMonth: "12", expiryYear: String(( new Date()).getFullYear() + 2), limit: "5000", outstanding: "200" }))));
    await test("Reject expired card", async () => assert(!(await createCardAction(fd({ profile, nickname: "Expired", issuer: "Audit Bank", network: "visa", kind: "credit", lastFour: "4242", expiryMonth: "1", expiryYear: "2000", limit: "1" }))).ok));
    await test("Save preferences", async () => {
      await ok(updatePreferencesAction(fd({ autoLockMinutes: "5", density: "compact", privacyMode: "true", notifications: "false", localAI: "true" })));
      assert(desktopStore.getSnapshot().preferences.privacyMode);
    });
    await test("Reject invalid preferences", async () => assert(!(await updatePreferencesAction(fd({ autoLockMinutes: "0", density: "invalid" }))).ok));
    const plan = { profile, name: "Retirement", currentAge: "30", retirementAge: "60", currentInvestment: "1000", monthlyInvestment: "100", monthlyExpense: "100", annualReturnRate: "8", inflationRate: "5", withdrawalRate: "4" };
    await test("Create and update financial plan", async () => {
      await ok(createFinancialPlanAction(fd(plan)));
      const id = String(desktopStore.getSnapshot().plans[0].id);
      await ok(createFinancialPlanAction(fd({ ...plan, planId: id, name: "Updated plan" })));
      assert(desktopStore.getSnapshot().plans.length === 1 && desktopStore.getSnapshot().plans[0].name === "Updated plan");
    });
    await test("Reject retirement before current age", async () => assert(!(await createFinancialPlanAction(fd({ ...plan, retirementAge: "25" }))).ok));
    await test("Create group with unique members", async () => {
      await ok(createSplitGroupAction(fd({ profile, name: "Audit Trip", members: "Alex, Sam, alex" })));
      assert(desktopStore.getSnapshot().splitGroups[0].members.length === 2);
    });
    const groupId = String(desktopStore.getSnapshot().splitGroups[0].id);
    await test("Add group expense", () => ok(addGroupExpenseAction(fd({ groupId, title: "Dinner", category: "food", amount: "50", paidBy: "Alex" }))));
    await test("Reject unknown payer", async () => assert(!(await addGroupExpenseAction(fd({ groupId, title: "Dinner", category: "food", amount: "50", paidBy: "Unknown" }))).ok));
    await test("Settle group", async () => {
      await ok(settleGroupAction(fd({ groupId })));
      assert(desktopStore.getSnapshot().splitGroups[0].expenses.every((x) => x.settledAt));
    });
    await test("Delete group expense and group", async () => {
      await ok(deleteGroupExpenseAction(desktopStore.getSnapshot().splitGroups[0].expenses[0].id));
      await ok(deleteSplitGroupAction(groupId));
      assert(desktopStore.getSnapshot().splitGroups.length === 0);
    });
    await test("Reject disguised document", async () => assert(!(await uploadFinancialDocumentAction(fd({ profile, title: "Bad file", category: "other", file: new File(["invalid"], "bad.pdf", { type: "application/pdf" }) }))).ok));
    await test("Upload and decrypt PDF", async () => {
      await ok(uploadFinancialDocumentAction(fd({ profile, title: "Audit PDF", category: "statement", file: new File(["%PDF-1.4\n%%EOF"], "audit.pdf", { type: "application/pdf" }) })));
      const id = desktopStore.getSnapshot().documents[0].id;
      const result = await getDocumentAccessAction(id, "preview");
      assert(result.ok && atob(result.dataUrl.split(",")[1]).startsWith("%PDF-1.4"));
    });
    await test("Pin document", () => ok(toggleDocumentOfflinePinAction(desktopStore.getSnapshot().documents[0].id, true)));
    await test("Reject pin of missing document", async () => assert(!(await toggleDocumentOfflinePinAction("missing", true)).ok));
    await test("Record investment valuation", async () => {
      await ok(recordValuationAction(fd({ profile, account: investment, amount: "1500" })));
      assert(desktopStore.getAccounts().find((x) => String(x.id) === investment).balanceMinor === 15e4);
    });
    await test("Reject valuation of bank account", async () => assert(!(await recordValuationAction(fd({ profile, account: bank, amount: "1500" }))).ok));
    await test("Cloud linking must not claim unauthenticated success", async () => assert(!(await linkCloudAccountAction("audit@example.invalid", "wrong-password")).ok));
    await test("Cloud sync must not acknowledge unsent operations", async () => assert(!(await syncProfileOperationsAction(profile, [{ opId: "audit-op", type: "test", payload: {}, clientTimestamp: ( new Date()).toISOString() }])).ok));
    await test("Delete document", async () => {
      await ok(deleteDocumentAction(desktopStore.getSnapshot().documents[0].id));
      assert(desktopStore.getSnapshot().documents.length === 0);
    });
    const beforeLock = JSON.stringify(desktopStore.getSnapshot());
    await test("Lock removes decrypted snapshot", async () => {
      await logoutAction();
      assert(desktopStore.getSnapshot() === null);
    });
    await test("Reject mutation while locked", async () => assert(!(await createProfileAction(fd({ name: "Locked", kind: "personal" }))).ok));
    await test("Wrong password rejected", async () => assert(!(await loginAction(fd({ email, password: "incorrect" }))).ok));
    await test("Unlock restores all persisted data", async () => {
      await ok(loginAction(fd({ email, password })));
      assert(JSON.stringify(desktopStore.getSnapshot()) === beforeLock);
    });
    await logoutAction();
    document.body.textContent = JSON.stringify({ running: false, passed: results.filter((x) => x.passed).length, failed: results.filter((x) => !x.passed).length, results }, null, 2);
  }
  run().catch((error) => {
    document.body.textContent = JSON.stringify({ fatal: String(error), results });
  });
})();
