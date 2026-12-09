import path from 'path'
import type { Config } from 'payload'
import { buildFigmaConfig } from '@payloadcms/figma'
import { nodemailerAdapter } from '@payloadcms/email-nodemailer'
import { mcpPlugin } from '@payloadcms/plugin-mcp'
import { en as adminLanguage } from '@payloadcms/translations/languages/en'
import { fileURLToPath } from 'url'
import { Admins } from './collections/Admins'
import { Media } from './collections/Media'
import { Folders } from './collections/Folders'
import { Tags } from './collections/Tags'
import { Users } from './collections/Users'
import { VaultProfiles } from './collections/VaultProfiles'
import { FinancialAccounts } from './collections/FinancialAccounts'
import { EmailVerifications } from './collections/EmailVerifications'
import { Transactions } from './collections/Transactions'
import { PaymentCards } from './collections/PaymentCards'
import { UserPreferences } from './collections/UserPreferences'
import { FinancialPlans } from './collections/FinancialPlans'
import { SplitGroups } from './collections/SplitGroups'
import { SplitExpenses } from './collections/SplitExpenses'
import { FinancialFiles } from './collections/FinancialFiles'
import { FinancialDocuments } from './collections/FinancialDocuments'

const filename = fileURLToPath(import.meta.url)
const dirname = path.dirname(filename)
const adminDefaultLayout: NonNullable<
  NonNullable<NonNullable<Config['admin']>['dashboard']>['defaultLayout']
> = [
  { widgetSlug: 'activity', width: 'full' },
  { widgetSlug: 'collections', width: 'full' },
]
const gmailSMTPEmail =
  process.env.GMAIL_SMTP_USER && process.env.GMAIL_SMTP_APP_PASSWORD
    ? await nodemailerAdapter({
        defaultFromAddress: process.env.GMAIL_SMTP_USER,
        defaultFromName: 'FinGrow',
        skipVerify: true,
        transportOptions: {
          host: 'smtp.gmail.com',
          port: 465,
          secure: true,
          auth: {
            user: process.env.GMAIL_SMTP_USER,
            pass: process.env.GMAIL_SMTP_APP_PASSWORD.replace(/\s/g, ''),
          },
        },
      })
    : undefined

const baseConfig = {
  admin: {
    user: Admins.slug,
    constrainWidth: true,
    dashboard: {
      widgets: [],
      defaultLayout: adminDefaultLayout,
    },
    importMap: {
      baseDir: path.resolve(dirname),
    },
  },
  i18n: {
    fallbackLanguage: 'en' as const,
    supportedLanguages: { en: adminLanguage },
  },
  collections: [
    Admins,
    Media,
    Folders,
    Tags,
    Users,
    VaultProfiles,
    FinancialAccounts,
    EmailVerifications,
    Transactions,
    PaymentCards,
    UserPreferences,
    FinancialPlans,
    SplitGroups,
    SplitExpenses,
    FinancialFiles,
    FinancialDocuments,
  ],
  typescript: {
    outputFile: path.resolve(dirname, 'payload-types.ts'),
  },
  localization: {
    locales: [{ code: 'en' as const, label: 'English' }],
    fallback: true,
    defaultLocale: 'en',
  },
  plugins: [mcpPlugin({})],
  ...(gmailSMTPEmail ? { email: gmailSMTPEmail } : {}),
}

export default buildFigmaConfig({
  ...baseConfig,
  figma: {},
})
