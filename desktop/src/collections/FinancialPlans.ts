import type { Access, CollectionConfig } from 'payload'

import { getRelationshipID, hasSameID } from './helpers'

const ownPlans: Access = ({ req }) =>
  req.user?.collection === 'users' ? { owner: { equals: req.user.id } } : false

export const FinancialPlans: CollectionConfig = {
  slug: 'financial-plans',
  admin: { hidden: true, useAsTitle: 'name' },
  access: {
    create: ({ req }) => req.user?.collection === 'users',
    delete: ownPlans,
    read: ownPlans,
    update: ownPlans,
  },
  hooks: {
    beforeChange: [
      async ({ data, req, operation, originalDoc }) => {
        const prospective = { ...(originalDoc ?? {}), ...(data ?? {}) }
        const appUser = req.user?.collection === 'users' ? req.user : null
        const ownerID = appUser?.id ?? getRelationshipID(prospective.owner)
        const profileID = getRelationshipID(prospective.profile)
        if (ownerID === undefined || profileID === undefined) {
          throw new Error('A plan owner and profile are required.')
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
          throw new Error('The selected profile does not belong to this plan owner.')
        }
        if (Number(prospective.retirementAge) <= Number(prospective.currentAge)) {
          throw new Error('Retirement age must be later than current age.')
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
    { name: 'name', type: 'text', required: true, maxLength: 80 },
    { name: 'currentAge', type: 'number', required: true, min: 18, max: 90 },
    { name: 'retirementAge', type: 'number', required: true, min: 25, max: 100 },
    { name: 'currentInvestmentMinor', type: 'number', required: true, min: 0 },
    { name: 'monthlyInvestmentMinor', type: 'number', required: true, min: 0 },
    { name: 'monthlyExpenseMinor', type: 'number', required: true, min: 0 },
    { name: 'annualReturnRate', type: 'number', required: true, min: 0, max: 40 },
    { name: 'inflationRate', type: 'number', required: true, min: 0, max: 20 },
    { name: 'withdrawalRate', type: 'number', required: true, min: 1, max: 10 },
  ],
  versions: false,
}
