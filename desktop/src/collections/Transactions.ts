import type { Access, CollectionConfig } from 'payload'

import { getRelationshipID, hasSameID } from './helpers'

const ownTransactions: Access = ({ req }) =>
  req.user?.collection === 'users' ? { owner: { equals: req.user.id } } : false

export const Transactions: CollectionConfig = {
  slug: 'transactions',
  admin: { hidden: true, useAsTitle: 'note' },
  access: {
    create: ({ req }) =>
      req.user?.collection === 'users' && req.context.allowTransactionMutation === true,
    delete: () => false,
    read: ownTransactions,
    update: () => false,
  },
  hooks: {
    beforeChange: [
      async ({ data, req, operation, originalDoc }) => {
        const prospective = { ...(originalDoc ?? {}), ...(data ?? {}) }
        const appUser = req.user?.collection === 'users' ? req.user : null
        const ownerID = appUser?.id ?? getRelationshipID(prospective.owner)
        const accountID = getRelationshipID(prospective.account)
        const destinationAccountID = getRelationshipID(prospective.destinationAccount)
        const profileID = getRelationshipID(prospective.profile)
        if (ownerID === undefined || accountID === undefined || profileID === undefined) {
          throw new Error('A transaction owner, profile, and source account are required.')
        }

        const [profile, account] = await Promise.all([
          req.payload.findByID({
            collection: 'vault-profiles',
            id: profileID,
            depth: 0,
            overrideAccess: !appUser,
            req,
            user: appUser,
          }),
          req.payload.findByID({
            collection: 'financial-accounts',
            id: accountID,
            depth: 0,
            overrideAccess: !appUser,
            req,
            user: appUser,
          }),
        ])
        if (!hasSameID(profile.owner, ownerID) || !hasSameID(account.owner, ownerID)) {
          throw new Error('The selected profile and account must belong to the transaction owner.')
        }
        if (!hasSameID(account.profile, profileID)) {
          throw new Error('The selected account does not belong to this profile.')
        }

        const type = prospective.type
        const category = prospective.category
        if (
          (type === 'income' && category !== 'income') ||
          (type === 'transfer' && category !== 'transfer') ||
          (type === 'expense' && (category === 'income' || category === 'transfer'))
        ) {
          throw new Error('The transaction category is not valid for this transaction type.')
        }

        if (type === 'transfer') {
          if (destinationAccountID === undefined || hasSameID(accountID, destinationAccountID)) {
            throw new Error('Choose a different destination account for a transfer.')
          }
          const destinationAccount = await req.payload.findByID({
            collection: 'financial-accounts',
            id: destinationAccountID,
            depth: 0,
            overrideAccess: !appUser,
            req,
            user: appUser,
          })
          if (
            !hasSameID(destinationAccount.owner, ownerID) ||
            !hasSameID(destinationAccount.profile, profileID)
          ) {
            throw new Error('The destination account must belong to the same owner and profile.')
          }
          if (destinationAccount.currency !== account.currency) {
            throw new Error(
              'Transfers require source and destination accounts in the same currency.',
            )
          }
        } else if (destinationAccountID !== undefined) {
          throw new Error('Only transfers can specify a destination account.')
        }

        return operation === 'create'
          ? { ...data, owner: ownerID }
          : { ...data, owner: originalDoc.owner }
      },
    ],
  },
  fields: [
    {
      name: 'owner',
      type: 'relationship',
      relationTo: 'users',
      required: true,
      index: true,
      access: { create: () => false, update: () => false },
    },
    {
      name: 'profile',
      type: 'relationship',
      relationTo: 'vault-profiles',
      required: true,
      index: true,
    },
    {
      name: 'account',
      type: 'relationship',
      relationTo: 'financial-accounts',
      required: true,
      index: true,
    },
    {
      name: 'destinationAccount',
      type: 'relationship',
      relationTo: 'financial-accounts',
      index: true,
    },
    {
      name: 'type',
      type: 'select',
      required: true,
      options: ['expense', 'income', 'transfer'],
    },
    {
      name: 'amountMinor',
      type: 'number',
      required: true,
      min: 1,
      max: 9000000000000000,
    },
    {
      name: 'category',
      type: 'select',
      required: true,
      options: [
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
      ],
    },
    { name: 'note', type: 'text', maxLength: 160 },
    { name: 'occurredAt', type: 'date', required: true },
  ],
  versions: false,
}
