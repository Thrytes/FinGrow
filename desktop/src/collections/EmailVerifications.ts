import type { CollectionConfig } from 'payload'

export const EmailVerifications: CollectionConfig = {
  slug: 'email-verifications',
  admin: { hidden: true, useAsTitle: 'email' },
  access: {
    create: () => false,
    delete: () => false,
    read: () => false,
    update: () => false,
  },
  fields: [
    { name: 'email', type: 'email', required: true, index: true },
    { name: 'codeHash', type: 'text', required: true, access: { read: () => false } },
    { name: 'expiresAt', type: 'date', required: true, index: true },
    { name: 'attempts', type: 'number', required: true, defaultValue: 0, min: 0, max: 5 },
    { name: 'consumed', type: 'checkbox', required: true, defaultValue: false },
  ],
  versions: false,
}
