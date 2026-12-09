import type { Access, CollectionConfig } from 'payload'

import { getRelationshipID, hasSameID } from './helpers'

const ownPreferences: Access = ({ req }) =>
  req.user?.collection === 'users' ? { owner: { equals: req.user.id } } : false

export const UserPreferences: CollectionConfig = {
  slug: 'user-preferences',
  admin: { hidden: true, useAsTitle: 'owner' },
  access: {
    create: ({ req }) => req.user?.collection === 'users',
    delete: ownPreferences,
    read: ownPreferences,
    update: ownPreferences,
  },
  hooks: {
    beforeChange: [
      ({ data, req, operation, originalDoc }) => {
        const prospective = { ...(originalDoc ?? {}), ...(data ?? {}) }
        if (operation === 'create') {
          const owner =
            req.user?.collection === 'users' ? req.user.id : getRelationshipID(prospective.owner)
          if (owner === undefined) throw new Error('A preferences owner is required.')
          return { ...data, owner }
        }
        if (originalDoc?.owner && !hasSameID(prospective.owner, originalDoc.owner)) {
          throw new Error('A preferences owner cannot be changed.')
        }
        return { ...data, owner: originalDoc.owner }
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
      unique: true,
      access: { create: () => false, update: () => false },
    },
    {
      name: 'autoLockMinutes',
      type: 'select',
      required: true,
      defaultValue: '3',
      options: ['1', '3', '5', '10', '30'],
    },
    { name: 'privacyMode', type: 'checkbox', required: true, defaultValue: false },
    { name: 'localAI', type: 'checkbox', required: true, defaultValue: false },
    { name: 'notifications', type: 'checkbox', required: true, defaultValue: true },
    {
      name: 'density',
      type: 'select',
      required: true,
      defaultValue: 'comfortable',
      options: ['comfortable', 'compact'],
    },
  ],
  versions: false,
}
