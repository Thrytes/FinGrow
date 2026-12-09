import type { Access, CollectionConfig } from 'payload'

import { getRelationshipID, hasSameID } from './helpers'

const ownAccounts: Access = ({ req }) => {
  if (req.user?.collection !== 'users') return false
  return { owner: { equals: req.user.id } }
}

export const FinancialAccounts: CollectionConfig = {
  slug: 'financial-accounts',
  admin: {
    hidden: true,
    useAsTitle: 'name',
  },
  access: {
    create: ({ req }) => req.user?.collection === 'users',
    delete: () => false,
    read: ownAccounts,
    update: ownAccounts,
  },
  hooks: {
    beforeChange: [
      async ({ data, req, operation, originalDoc }) => {
        const prospective = { ...(originalDoc ?? {}), ...(data ?? {}) }
        const appUser = req.user?.collection === 'users' ? req.user : null
        const ownerID = appUser?.id ?? getRelationshipID(prospective.owner)
        const profileID = getRelationshipID(prospective.profile)
        if (ownerID === undefined || profileID === undefined) {
          throw new Error('An account owner and profile are required.')
        }

        const profile = await req.payload.findByID({
          collection: 'vault-profiles',
          id: profileID,
          depth: 0,
          overrideAccess: !appUser,
          req,
          user: appUser,
        })
        if (!hasSameID(profile.owner, ownerID)) {
          throw new Error('The selected profile does not belong to this account owner.')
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
      access: {
        create: () => false,
        update: () => false,
      },
    },
    {
      name: 'profile',
      type: 'relationship',
      relationTo: 'vault-profiles',
      required: true,
      index: true,
      access: { update: () => false },
    },
    {
      name: 'name',
      type: 'text',
      required: true,
      maxLength: 80,
    },
    {
      name: 'institution',
      type: 'text',
      required: true,
      maxLength: 80,
    },
    {
      name: 'type',
      type: 'select',
      required: true,
      options: [
        { label: 'Bank account', value: 'bank' },
        { label: 'Credit card', value: 'credit-card' },
        { label: 'Cash wallet', value: 'cash' },
        { label: 'Investment account', value: 'investment' },
      ],
    },
    {
      name: 'currency',
      type: 'text',
      required: true,
      defaultValue: 'INR',
      validate: (value: string | null | undefined) =>
        !value || /^[A-Z]{3}$/.test(value) || 'Use a 3-letter ISO 4217 currency code.',
      access: { update: () => false },
    },
    {
      name: 'balanceMinor',
      type: 'number',
      required: true,
      defaultValue: 0,
      access: {
        update: ({ req }) => req.context.adjustingAccountBalance === true,
      },
      admin: {
        description: 'Stored in the currency’s minor unit, such as paise or cents.',
      },
    },
    {
      name: 'lastFour',
      type: 'text',
      maxLength: 4,
    },
    {
      name: 'archived',
      type: 'checkbox',
      defaultValue: false,
    },
  ],
  versions: false,
}
