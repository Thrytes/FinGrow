import type { Access, CollectionConfig } from 'payload'

import { getRelationshipID, hasSameID } from './helpers'

const ownExpenses: Access = ({ req }) =>
  req.user?.collection === 'users' ? { owner: { equals: req.user.id } } : false

export const SplitExpenses: CollectionConfig = {
  slug: 'split-expenses',
  admin: { hidden: true, useAsTitle: 'description' },
  access: {
    create: ({ req }) => req.user?.collection === 'users',
    delete: ownExpenses,
    read: ownExpenses,
    update: ownExpenses,
  },
  hooks: {
    beforeChange: [
      async ({ data, req, operation, originalDoc }) => {
        const prospective = { ...(originalDoc ?? {}), ...(data ?? {}) }
        const appUser = req.user?.collection === 'users' ? req.user : null
        const ownerID = appUser?.id ?? getRelationshipID(prospective.owner)
        const groupID = getRelationshipID(prospective.group)
        if (ownerID === undefined || groupID === undefined) {
          throw new Error('An expense owner and group are required.')
        }
        const group = await req.payload.findByID({
          collection: 'split-groups',
          id: groupID,
          depth: 0,
          overrideAccess: !appUser,
          req,
          user: appUser,
        })
        if (!hasSameID(group.owner, ownerID)) {
          throw new Error('The selected group does not belong to this expense owner.')
        }
        const paidBy = typeof prospective.paidBy === 'string' ? prospective.paidBy.trim() : ''
        if (!group.members.some((member) => member.name === paidBy)) {
          throw new Error('The payer must be a member of the selected group.')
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
      name: 'group',
      type: 'relationship',
      relationTo: 'split-groups' as any,
      required: true,
      index: true,
    },
    { name: 'description', type: 'text', required: true, maxLength: 120 },
    { name: 'amountMinor', type: 'number', required: true, min: 1 },
    {
      name: 'category',
      type: 'select',
      defaultValue: 'other',
      options: ['hotel', 'food', 'travel', 'shopping', 'entertainment', 'other'],
    },
    { name: 'paidBy', type: 'text', required: true, maxLength: 80 },
    { name: 'occurredAt', type: 'date', required: true },
    {
      name: 'settledAt',
      type: 'date',
      access: {
        create: () => false,
        update: ({ req }) => req.context.settlingSplitGroup === true,
      },
    },
  ],
  versions: false,
}
