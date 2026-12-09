import type { Access, CollectionConfig } from 'payload'

const isAppUser: Access = ({ req }) => {
  if (req.user?.collection !== 'users') return false
  return { id: { equals: req.user.id } }
}

export const Users: CollectionConfig = {
  slug: 'users',
  admin: {
    hidden: true,
    useAsTitle: 'email',
  },
  auth: {
    tokenExpiration: 60 * 60 * 24 * 14,
    useSessions: true,

    maxLoginAttempts: 5,
    lockTime: 15 * 60 * 1000,
  },
  access: {
    create: () => false,
    delete: () => false,
    read: isAppUser,
    update: isAppUser,
  },
  hooks: {
    beforeChange: [
      ({ data, operation, req }) => {
        if (operation === 'create' && req.context.emailOTPVerified !== true) {
          throw new Error('Email verification is required before creating an account.')
        }
        return data
      },
    ],
  },
  fields: [
    {
      name: 'fullName',
      type: 'text',
      required: true,
      maxLength: 100,
    },
    {
      name: 'phone',
      type: 'text',
      maxLength: 20,
      admin: {
        description: 'Optional during signup. The user can add it later.',
      },
    },
    {
      name: 'onboardingComplete',
      type: 'checkbox',
      defaultValue: false,
      access: {
        create: () => false,
        update: () => false,
      },
    },
    {
      name: 'consentedAt',
      type: 'date',
      access: { create: () => false, update: () => false },
    },
    {
      name: 'consentVersion',
      type: 'text',
      access: { create: () => false, update: () => false },
    },
    {
      name: 'consents',
      type: 'json',
      access: { create: () => false, update: () => false },
    },
  ],
  versions: false,
}
