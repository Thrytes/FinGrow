import type { Access, CollectionConfig } from 'payload'

import { getRelationshipID, hasSameID } from './helpers'

const ownProfiles: Access = ({ req }) => {
  if (req.user?.collection !== 'users') return false
  return { owner: { equals: req.user.id } }
}

export const VaultProfiles: CollectionConfig = {
  slug: 'vault-profiles',
  admin: {
    hidden: true,
    useAsTitle: 'name',
  },
  access: {
    create: ({ req }) => req.user?.collection === 'users',
    delete: () => false,
    read: ownProfiles,
    update: ownProfiles,
  },
  hooks: {
    beforeChange: [
      ({ data, req, operation, originalDoc }) => {
        const prospective = { ...(originalDoc ?? {}), ...(data ?? {}) }
        if (operation === 'create') {
          const owner =
            req.user?.collection === 'users' ? req.user.id : getRelationshipID(prospective.owner)
          if (owner === undefined) throw new Error('A profile owner is required.')
          return { ...data, owner }
        }

        if (originalDoc?.owner && !hasSameID(prospective.owner, originalDoc.owner)) {
          throw new Error('A profile owner cannot be changed.')
        }
        return data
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
      name: 'name',
      type: 'text',
      required: true,
      maxLength: 60,
    },
    {
      name: 'kind',
      type: 'select',
      required: true,
      defaultValue: 'personal',
      options: [
        { label: 'Personal', value: 'personal' },
        { label: 'Household', value: 'household' },
        { label: 'Business', value: 'business' },
      ],
    },
    {
      name: 'baseCurrency',
      type: 'text',
      required: true,
      defaultValue: 'INR',
      validate: (value: string | null | undefined) =>
        !value || /^[A-Z]{3}$/.test(value) || 'Use a 3-letter ISO 4217 currency code.',
      admin: {
        description: 'Any ISO 4217 code, for example INR, USD, EUR, JPY, KWD.',
      },
    },
    {
      name: 'accent',
      type: 'select',
      required: true,
      defaultValue: 'blue',
      options: ['blue', 'teal', 'violet', 'amber'],
    },
  ],
  versions: false,
}
