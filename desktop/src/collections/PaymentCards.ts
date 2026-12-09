import type { Access, CollectionConfig } from 'payload'

import { getRelationshipID, hasSameID } from './helpers'

const ownCards: Access = ({ req }) =>
  req.user?.collection === 'users' ? { owner: { equals: req.user.id } } : false

export const PaymentCards: CollectionConfig = {
  slug: 'payment-cards',
  admin: { hidden: true, useAsTitle: 'nickname' },
  access: {
    create: ({ req }) => req.user?.collection === 'users',
    delete: ownCards,
    read: ownCards,
    update: ownCards,
  },
  hooks: {
    beforeChange: [
      async ({ data, req, operation, originalDoc }) => {
        const prospective = { ...(originalDoc ?? {}), ...(data ?? {}) }
        const now = new Date()
        const month = Number(prospective.expiryMonth)
        const year = Number(prospective.expiryYear)
        if (
          !Number.isInteger(month) ||
          !Number.isInteger(year) ||
          month < 1 ||
          month > 12 ||
          year < now.getFullYear() ||
          (year === now.getFullYear() && month < now.getMonth() + 1)
        ) {
          throw new Error('The card expiry date must be in the future.')
        }
        const appUser = req.user?.collection === 'users' ? req.user : null
        const ownerID = appUser?.id ?? getRelationshipID(prospective.owner)
        const profileID = getRelationshipID(prospective.profile)
        if (ownerID === undefined || profileID === undefined) {
          throw new Error('A card owner and profile are required.')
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
          throw new Error('The selected profile does not belong to this card owner.')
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
    { name: 'nickname', type: 'text', required: true, maxLength: 60 },
    { name: 'issuer', type: 'text', required: true, maxLength: 60 },
    {
      name: 'network',
      type: 'select',
      required: true,
      options: ['visa', 'mastercard', 'rupay', 'amex', 'other'],
    },
    {
      name: 'kind',
      type: 'select',
      required: true,
      options: ['credit', 'debit', 'prepaid'],
    },
    {
      name: 'lastFour',
      type: 'text',
      required: true,
      minLength: 4,
      maxLength: 4,
      validate: (value: unknown) =>
        typeof value === 'string' && /^\d{4}$/.test(value)
          ? true
          : 'Enter exactly the final four digits.',
    },
    { name: 'expiryMonth', type: 'number', required: true, min: 1, max: 12 },
    {
      name: 'expiryYear',
      type: 'number',
      required: true,
      min: new Date().getFullYear(),
      max: new Date().getFullYear() + 25,
    },
    { name: 'limitMinor', type: 'number', min: 0, max: 9000000000000000 },
    { name: 'outstandingMinor', type: 'number', min: 0, max: 9000000000000000 },
    { name: 'paymentDueAt', type: 'date' },
  ],
  versions: false,
}
