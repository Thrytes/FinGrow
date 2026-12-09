

export type SupportedTimezones =
  | 'Pacific/Midway'
  | 'Pacific/Niue'
  | 'Pacific/Honolulu'
  | 'Pacific/Rarotonga'
  | 'America/Anchorage'
  | 'Pacific/Gambier'
  | 'America/Los_Angeles'
  | 'America/Tijuana'
  | 'America/Denver'
  | 'America/Phoenix'
  | 'America/Chicago'
  | 'America/Guatemala'
  | 'America/New_York'
  | 'America/Bogota'
  | 'America/Caracas'
  | 'America/Santiago'
  | 'America/Buenos_Aires'
  | 'America/Sao_Paulo'
  | 'Atlantic/South_Georgia'
  | 'Atlantic/Azores'
  | 'Atlantic/Cape_Verde'
  | 'Europe/London'
  | 'Europe/Berlin'
  | 'Africa/Lagos'
  | 'Europe/Athens'
  | 'Africa/Cairo'
  | 'Europe/Moscow'
  | 'Asia/Riyadh'
  | 'Asia/Dubai'
  | 'Asia/Baku'
  | 'Asia/Karachi'
  | 'Asia/Tashkent'
  | 'Asia/Calcutta'
  | 'Asia/Dhaka'
  | 'Asia/Almaty'
  | 'Asia/Jakarta'
  | 'Asia/Bangkok'
  | 'Asia/Shanghai'
  | 'Asia/Singapore'
  | 'Asia/Tokyo'
  | 'Asia/Seoul'
  | 'Australia/Brisbane'
  | 'Australia/Sydney'
  | 'Pacific/Guam'
  | 'Pacific/Noumea'
  | 'Pacific/Auckland'
  | 'Pacific/Fiji';

export type LexicalNodes_3DE324E4 =
  | SerializedTextNode
  | SerializedTabNode
  | SerializedLineBreakNode
  | SerializedParagraphNode<LexicalNodes_3DE324E4>
  | SerializedListNode<LexicalNodes_3DE324E4>
  | SerializedListItemNode<LexicalNodes_3DE324E4>
  | SerializedHeadingNode<LexicalNodes_3DE324E4, 'h2' | 'h3' | 'h4'>;

export interface Config {
  auth: {
    admins: AdminAuthOperations;
    users: UserAuthOperations;
  };
  blocks: {};
  collections: {
    admins: Admin;
    media: Media;
    folders: Folder;
    tags: Tag;
    users: User;
    'vault-profiles': VaultProfile;
    'financial-accounts': FinancialAccount;
    'email-verifications': EmailVerification;
    transactions: Transaction;
    'payment-cards': PaymentCard;
    'user-preferences': UserPreference;
    'financial-plans': FinancialPlan;
    'split-groups': SplitGroup;
    'split-expenses': SplitExpense;
    'financial-files': FinancialFile;
    'financial-documents': FinancialDocument;
    'payload-kv': PayloadKv;
    'payload-locked-documents': PayloadLockedDocument;
    'payload-preferences': PayloadPreference;
    'payload-migrations': PayloadMigration;
    'payload-llm-instructions': PayloadLlmInstruction;
  };
  collectionsJoins: {};
  collectionsSelect: {
    admins: AdminsSelect<false> | AdminsSelect<true>;
    media: MediaSelect<false> | MediaSelect<true>;
    folders: FoldersSelect<false> | FoldersSelect<true>;
    tags: TagsSelect<false> | TagsSelect<true>;
    users: UsersSelect<false> | UsersSelect<true>;
    'vault-profiles': VaultProfilesSelect<false> | VaultProfilesSelect<true>;
    'financial-accounts': FinancialAccountsSelect<false> | FinancialAccountsSelect<true>;
    'email-verifications': EmailVerificationsSelect<false> | EmailVerificationsSelect<true>;
    transactions: TransactionsSelect<false> | TransactionsSelect<true>;
    'payment-cards': PaymentCardsSelect<false> | PaymentCardsSelect<true>;
    'user-preferences': UserPreferencesSelect<false> | UserPreferencesSelect<true>;
    'financial-plans': FinancialPlansSelect<false> | FinancialPlansSelect<true>;
    'split-groups': SplitGroupsSelect<false> | SplitGroupsSelect<true>;
    'split-expenses': SplitExpensesSelect<false> | SplitExpensesSelect<true>;
    'financial-files': FinancialFilesSelect<false> | FinancialFilesSelect<true>;
    'financial-documents': FinancialDocumentsSelect<false> | FinancialDocumentsSelect<true>;
    'payload-kv': PayloadKvSelect<false> | PayloadKvSelect<true>;
    'payload-locked-documents': PayloadLockedDocumentsSelect<false> | PayloadLockedDocumentsSelect<true>;
    'payload-preferences': PayloadPreferencesSelect<false> | PayloadPreferencesSelect<true>;
    'payload-migrations': PayloadMigrationsSelect<false> | PayloadMigrationsSelect<true>;
    'payload-llm-instructions': PayloadLlmInstructionsSelect<false> | PayloadLlmInstructionsSelect<true>;
  };
  db: {
    defaultIDType: number;
  };
  fallbackLocale: ('false' | 'none' | 'null') | false | null | 'en' | 'en'[];
  globals: {};
  globalsSelect: {};
  locale: 'en';
  widgets: {
    welcome: WelcomeWidget;
    collections: CollectionsWidget;
    'collection-query': CollectionQueryWidget;
    activity: ActivityWidget;
    'upload-dropzone': UploadDropzoneWidget;
  };
  user: Admin | User;
  jobs: {
    tasks: unknown;
    workflows: unknown;
  };
}
export interface AdminAuthOperations {
  forgotPassword: {
    email: string;
    password: string;
  };
  login: {
    email: string;
    password: string;
  };
  registerFirstUser: {
    email: string;
    password: string;
  };
  unlock: {
    email: string;
    password: string;
  };
}
export interface UserAuthOperations {
  forgotPassword: {
    email: string;
    password: string;
  };
  login: {
    email: string;
    password: string;
  };
  registerFirstUser: {
    email: string;
    password: string;
  };
  unlock: {
    email: string;
    password: string;
  };
}

export interface Admin {
  id: number;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
  email: string;
  resetPasswordToken?: string | null;
  resetPasswordExpiration?: string | null;
  salt?: string | null;
  hash?: string | null;
  resetPasswordRequestedAt?: string | null;
  loginAttempts?: number | null;
  lockUntil?: string | null;
  sessions?:
    | {
        id: string;
        createdAt?: string | null;
        expiresAt: string;
      }[]
    | null;
  password?: string | null;
  collection: 'admins';
}

export interface User {
  id: number;
  fullName: string;

  phone?: string | null;
  onboardingComplete?: boolean | null;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
  email: string;
  resetPasswordToken?: string | null;
  resetPasswordExpiration?: string | null;
  salt?: string | null;
  hash?: string | null;
  resetPasswordRequestedAt?: string | null;
  loginAttempts?: number | null;
  lockUntil?: string | null;
  sessions?:
    | {
        id: string;
        createdAt?: string | null;
        expiresAt: string;
      }[]
    | null;
  password?: string | null;
  collection: 'users';
}

export interface Media {
  id: number;
  alt: string;
  _h_folders?: (number | null) | Folder;
  _h_tags?: (number | Tag)[] | null;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
  url?: string | null;
  thumbnailURL?: string | null;
  filename?: string | null;
  mimeType?: string | null;
  filesize?: number | null;
  width?: number | null;
  height?: number | null;
  original?: {
    filename?: string | null;
    url?: string | null;
    mimeType?: string | null;
    filesize?: number | null;
    width?: number | null;
    height?: number | null;
    prefix?: string | null;
    _objectKey?: string | null;
  };
  focalX?: number | null;
  focalY?: number | null;
}

export interface Folder {
  id: number;
  _h_folders?: (number | null) | Folder;
  name: string;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
  _h_slugPath?: string | null;
  _h_titlePath?: string | null;
}

export interface Tag {
  id: number;
  _h_tags?: (number | null) | Tag;
  name: string;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
  _h_slugPath?: string | null;
  _h_titlePath?: string | null;
}

export interface VaultProfile {
  id: number;
  owner: number | User;
  name: string;
  kind: 'personal' | 'household' | 'business';
  baseCurrency: string;
  accent: 'blue' | 'teal' | 'violet' | 'amber';
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface FinancialAccount {
  id: number;
  owner: number | User;
  profile: number | VaultProfile;
  name: string;
  institution: string;
  type: 'bank' | 'credit-card' | 'cash' | 'investment';
  currency: string;

  balanceMinor: number;
  lastFour?: string | null;
  archived?: boolean | null;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface EmailVerification {
  id: number;
  email: string;
  codeHash: string;
  expiresAt: string;
  attempts: number;
  consumed: boolean;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface Transaction {
  id: number;
  owner: number | User;
  profile: number | VaultProfile;
  account: number | FinancialAccount;
  type: 'expense' | 'income' | 'transfer';
  amountMinor: number;
  category:
    | 'food'
    | 'transport'
    | 'groceries'
    | 'shopping'
    | 'housing'
    | 'health'
    | 'education'
    | 'entertainment'
    | 'utilities'
    | 'investment'
    | 'income'
    | 'transfer'
    | 'other';
  note?: string | null;
  occurredAt: string;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface PaymentCard {
  id: number;
  owner: number | User;
  profile: number | VaultProfile;
  nickname: string;
  issuer: string;
  network: 'visa' | 'mastercard' | 'rupay' | 'amex' | 'other';
  kind: 'credit' | 'debit' | 'prepaid';
  lastFour: string;
  expiryMonth: number;
  expiryYear: number;
  limitMinor?: number | null;
  outstandingMinor?: number | null;
  paymentDueAt?: string | null;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface UserPreference {
  id: number;
  owner: number | User;
  autoLockMinutes: '1' | '3' | '5' | '10' | '30';
  privacyMode: boolean;
  localAI: boolean;
  notifications: boolean;
  density: 'comfortable' | 'compact';
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface FinancialPlan {
  id: number;
  owner: number | User;
  profile: number | VaultProfile;
  name: string;
  currentAge: number;
  retirementAge: number;
  currentInvestmentMinor: number;
  monthlyInvestmentMinor: number;
  monthlyExpenseMinor: number;
  annualReturnRate: number;
  inflationRate: number;
  withdrawalRate: number;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface SplitGroup {
  id: number;
  owner: number | User;
  profile: number | VaultProfile;
  name: string;
  members: {
    name: string;
    email?: string | null;
    id?: string | null;
  }[];
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface SplitExpense {
  id: number;
  owner: number | User;
  group: number | SplitGroup;
  description: string;
  amountMinor: number;
  paidBy: string;
  occurredAt: string;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface FinancialFile {
  id: number;
  owner: number | User;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
  url?: string | null;
  thumbnailURL?: string | null;
  filename?: string | null;
  mimeType?: string | null;
  filesize?: number | null;
  width?: number | null;
  height?: number | null;
  original?: {
    filename?: string | null;
    url?: string | null;
    mimeType?: string | null;
    filesize?: number | null;
    width?: number | null;
    height?: number | null;
    prefix?: string | null;
    _objectKey?: string | null;
  };
  focalX?: number | null;
  focalY?: number | null;
}

export interface FinancialDocument {
  id: number;
  owner: number | User;
  profile: number | VaultProfile;
  title: string;
  category: 'insurance' | 'statement' | 'investment' | 'identity' | 'tax' | 'other';
  file: number | FinancialFile;
  renewalAt?: string | null;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface PayloadKv {
  id: number;
  key: string;
  data:
    | {
        [k: string]: unknown;
      }
    | unknown[]
    | string
    | number
    | boolean
    | null;
}

export interface PayloadLockedDocument {
  id: number;
  document?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'media';
        value: number | Media;
      } | null)
    | ({
        relationTo: 'folders';
        value: number | Folder;
      } | null)
    | ({
        relationTo: 'tags';
        value: number | Tag;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null)
    | ({
        relationTo: 'vault-profiles';
        value: number | VaultProfile;
      } | null)
    | ({
        relationTo: 'financial-accounts';
        value: number | FinancialAccount;
      } | null)
    | ({
        relationTo: 'email-verifications';
        value: number | EmailVerification;
      } | null)
    | ({
        relationTo: 'transactions';
        value: number | Transaction;
      } | null)
    | ({
        relationTo: 'payment-cards';
        value: number | PaymentCard;
      } | null)
    | ({
        relationTo: 'user-preferences';
        value: number | UserPreference;
      } | null)
    | ({
        relationTo: 'financial-plans';
        value: number | FinancialPlan;
      } | null)
    | ({
        relationTo: 'split-groups';
        value: number | SplitGroup;
      } | null)
    | ({
        relationTo: 'split-expenses';
        value: number | SplitExpense;
      } | null)
    | ({
        relationTo: 'financial-files';
        value: number | FinancialFile;
      } | null)
    | ({
        relationTo: 'financial-documents';
        value: number | FinancialDocument;
      } | null);
  globalSlug?: string | null;
  user:
    | {
        relationTo: 'admins';
        value: number | Admin;
      }
    | {
        relationTo: 'users';
        value: number | User;
      };
  updatedAt: string;
  createdAt: string;
}

export interface PayloadPreference {
  id: number;
  user:
    | {
        relationTo: 'admins';
        value: number | Admin;
      }
    | {
        relationTo: 'users';
        value: number | User;
      };
  key?: string | null;
  value?:
    | {
        [k: string]: unknown;
      }
    | unknown[]
    | string
    | number
    | boolean
    | null;
  updatedAt: string;
  createdAt: string;
}

export interface PayloadMigration {
  id: number;
  name?: string | null;
  batch?: number | null;
  updatedAt: string;
  createdAt: string;
}

export interface PayloadLlmInstruction {
  id: string;
  entitySlug: string;
  title?: string | null;
  entityType: 'collection' | 'global';
  additionalInstructions?: LexicalRichText<LexicalNodes_3DE324E4> | null;
  systemInstructions?: LexicalRichText<LexicalNodes_3DE324E4> | null;
  createdBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedBy?:
    | ({
        relationTo: 'admins';
        value: number | Admin;
      } | null)
    | ({
        relationTo: 'users';
        value: number | User;
      } | null);
  updatedAt: string;
  createdAt: string;
}

export interface AdminsSelect<T extends boolean = true> {
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
  email?: T;
  resetPasswordToken?: T;
  resetPasswordExpiration?: T;
  salt?: T;
  hash?: T;
  resetPasswordRequestedAt?: T;
  loginAttempts?: T;
  lockUntil?: T;
  sessions?:
    | T
    | {
        id?: T;
        createdAt?: T;
        expiresAt?: T;
      };
}

export interface MediaSelect<T extends boolean = true> {
  alt?: T;
  _h_folders?: T;
  _h_tags?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
  url?: T;
  thumbnailURL?: T;
  filename?: T;
  mimeType?: T;
  filesize?: T;
  width?: T;
  height?: T;
  original?:
    | T
    | {
        filename?: T;
        url?: T;
        mimeType?: T;
        filesize?: T;
        width?: T;
        height?: T;
        prefix?: T;
        _objectKey?: T;
      };
  focalX?: T;
  focalY?: T;
}

export interface FoldersSelect<T extends boolean = true> {
  _h_folders?: T;
  name?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
  _h_slugPath?: T;
  _h_titlePath?: T;
}

export interface TagsSelect<T extends boolean = true> {
  _h_tags?: T;
  name?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
  _h_slugPath?: T;
  _h_titlePath?: T;
}

export interface UsersSelect<T extends boolean = true> {
  fullName?: T;
  phone?: T;
  onboardingComplete?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
  email?: T;
  resetPasswordToken?: T;
  resetPasswordExpiration?: T;
  salt?: T;
  hash?: T;
  resetPasswordRequestedAt?: T;
  loginAttempts?: T;
  lockUntil?: T;
  sessions?:
    | T
    | {
        id?: T;
        createdAt?: T;
        expiresAt?: T;
      };
}

export interface VaultProfilesSelect<T extends boolean = true> {
  owner?: T;
  name?: T;
  kind?: T;
  baseCurrency?: T;
  accent?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface FinancialAccountsSelect<T extends boolean = true> {
  owner?: T;
  profile?: T;
  name?: T;
  institution?: T;
  type?: T;
  currency?: T;
  balanceMinor?: T;
  lastFour?: T;
  archived?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface EmailVerificationsSelect<T extends boolean = true> {
  email?: T;
  codeHash?: T;
  expiresAt?: T;
  attempts?: T;
  consumed?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface TransactionsSelect<T extends boolean = true> {
  owner?: T;
  profile?: T;
  account?: T;
  type?: T;
  amountMinor?: T;
  category?: T;
  note?: T;
  occurredAt?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface PaymentCardsSelect<T extends boolean = true> {
  owner?: T;
  profile?: T;
  nickname?: T;
  issuer?: T;
  network?: T;
  kind?: T;
  lastFour?: T;
  expiryMonth?: T;
  expiryYear?: T;
  limitMinor?: T;
  outstandingMinor?: T;
  paymentDueAt?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface UserPreferencesSelect<T extends boolean = true> {
  owner?: T;
  autoLockMinutes?: T;
  privacyMode?: T;
  localAI?: T;
  notifications?: T;
  density?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface FinancialPlansSelect<T extends boolean = true> {
  owner?: T;
  profile?: T;
  name?: T;
  currentAge?: T;
  retirementAge?: T;
  currentInvestmentMinor?: T;
  monthlyInvestmentMinor?: T;
  monthlyExpenseMinor?: T;
  annualReturnRate?: T;
  inflationRate?: T;
  withdrawalRate?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface SplitGroupsSelect<T extends boolean = true> {
  owner?: T;
  profile?: T;
  name?: T;
  members?:
    | T
    | {
        name?: T;
        email?: T;
        id?: T;
      };
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface SplitExpensesSelect<T extends boolean = true> {
  owner?: T;
  group?: T;
  description?: T;
  amountMinor?: T;
  paidBy?: T;
  occurredAt?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface FinancialFilesSelect<T extends boolean = true> {
  owner?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
  url?: T;
  thumbnailURL?: T;
  filename?: T;
  mimeType?: T;
  filesize?: T;
  width?: T;
  height?: T;
  original?:
    | T
    | {
        filename?: T;
        url?: T;
        mimeType?: T;
        filesize?: T;
        width?: T;
        height?: T;
        prefix?: T;
        _objectKey?: T;
      };
  focalX?: T;
  focalY?: T;
}

export interface FinancialDocumentsSelect<T extends boolean = true> {
  owner?: T;
  profile?: T;
  title?: T;
  category?: T;
  file?: T;
  renewalAt?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface PayloadKvSelect<T extends boolean = true> {
  key?: T;
  data?: T;
}

export interface PayloadLockedDocumentsSelect<T extends boolean = true> {
  document?: T;
  globalSlug?: T;
  user?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface PayloadPreferencesSelect<T extends boolean = true> {
  user?: T;
  key?: T;
  value?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface PayloadMigrationsSelect<T extends boolean = true> {
  name?: T;
  batch?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface PayloadLlmInstructionsSelect<T extends boolean = true> {
  id?: T;
  entitySlug?: T;
  title?: T;
  entityType?: T;
  additionalInstructions?: T;
  systemInstructions?: T;
  createdBy?: T;
  updatedBy?: T;
  updatedAt?: T;
  createdAt?: T;
}

export interface WelcomeWidget {
  data?: {
    [k: string]: unknown;
  };
  width: 'full';
}

export interface CollectionsWidget {
  data?: {
    [k: string]: unknown;
  };
  width: 'full';
}

export interface CollectionQueryWidget {
  data?: {
    title?: string | null;
    relatedCollection: 'admins' | 'media' | 'folders' | 'tags';
    where?:
      | {
          [k: string]: unknown;
        }
      | unknown[]
      | string
      | number
      | boolean
      | null;
    sortField?: string | null;
    sortDirection?: ('asc' | 'desc') | null;
    limit?: number | null;
  };
  width: 'x-small' | 'small' | 'medium' | 'large' | 'x-large' | 'full';
}

export interface ActivityWidget {
  data?: {
    excludedCollections?: ('admins' | 'media' | 'folders' | 'tags')[] | null;
  };
  width: 'small' | 'medium' | 'large' | 'x-large' | 'full';
}

export interface UploadDropzoneWidget {
  data?: {
    excludedCollections?: 'media'[] | null;
  };
  width: 'x-small' | 'small' | 'medium' | 'large' | 'x-large' | 'full';
}

export interface Auth {
  [k: string]: unknown;
}

export type LexicalElementFormat = 'left' | 'start' | 'center' | 'right' | 'end' | 'justify' | '';
export type LexicalElementDirection = ('ltr' | 'rtl') | null;

export interface SerializedLexicalElementBase<TChildren> {
  children: TChildren[];
  direction: LexicalElementDirection;
  format: LexicalElementFormat;
  indent: number;
  textFormat?: number;
  textStyle?: string;

  version: number;
}

export type LexicalTextMode = 'normal' | 'token' | 'segmented';

export interface SerializedTextNode {
  type: 'text';
  detail: number;
  format: number;
  mode: LexicalTextMode;
  style: string;
  text: string;

  version: number;
}

export interface SerializedTabNode {
  type: 'tab';
  detail: number;
  format: number;
  mode: LexicalTextMode;
  style: string;
  text: string;

  version: number;
}

export interface SerializedLineBreakNode {
  type: 'linebreak';

  version: number;
}

export interface SerializedParagraphNode<TChildren> extends SerializedLexicalElementBase<TChildren> {
  type: 'paragraph';
  textFormat: number;
  textStyle: string;
}

export interface SerializedListNode<TChildren> extends SerializedLexicalElementBase<TChildren> {
  type: 'list';
  checked?: boolean;
  listType: 'number' | 'bullet' | 'check';
  start: number;
  tag: 'ul' | 'ol';
}

export interface SerializedListItemNode<TChildren> extends SerializedLexicalElementBase<TChildren> {
  type: 'listitem';
  checked?: boolean;
  value: number;
}

export interface SerializedHeadingNode<
  TChildren,
  TTag extends 'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6' = 'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6',
> extends SerializedLexicalElementBase<TChildren> {
  type: 'heading';
  tag: TTag;
}

export interface LexicalRichText<TNode> {
  root: {
    children: TNode[];
    direction: LexicalElementDirection;
    format: LexicalElementFormat;
    indent: number;
    type: 'root';

    version: number;
  };
}

declare module 'payload' {
  export interface GeneratedTypes extends Config {}
}