import type { Access, CollectionConfig } from 'payload'

import { getRelationshipID, hasSameID } from './helpers'

const ownGroups: Access = ({ req }) =>
  req.user?.collection === 'users' ? { owner: { equals: req.user.id } } : false

export const SplitGroups: CollectionConfig = {
  slug: 'split-groups',
  admin: { hidden: true, useAsTitle: 'name' },
  access: {
    create: ({ req }) => req.user?.collection === 'users',
    delete: ownGroups,
    read: ownGroups,
    update: ownGroups,
  },
  hooks: {
    beforeChange: [
      async ({ data, req, operation, originalDoc }) => {
        const prospective = { ...(originalDoc ?? {}), ...(data ?? {}) }
        const appUser = req.user?.collection === 'users' ? req.user : null
        const ownerID = appUser?.id ?? getRelationshipID(prospective.owner)
        const profileID = getRelationshipID(prospective.profile)
        if (ownerID === undefined || profileID === undefined) {
          throw new Error('A group owner and profile are required.')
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
          throw new Error('The selected profile does not belong to this group owner.')
        }
        const members = (Array.isArray(prospective.members) ? prospective.members : []) as Array<{
          name?: unknown
        }>
        const memberNames: string[] = members
          .map((member: { name?: unknown }) =>
            typeof member.name === 'string' ? member.name.trim() : '',
          )
          .filter(Boolean)
        if (
          !memberNames.length ||
          new Set(memberNames.map((name) => name.toLowerCase())).size !== memberNames.length
        ) {
          throw new Error('Group members must have distinct names.')
        }
        if (operation === 'update') {
          const expenses = await req.payload.find({
            collection: 'split-expenses',
            depth: 0,
            pagination: false,
            where: { group: { equals: originalDoc.id } },
            overrideAccess: !appUser,
            req,
            user: appUser,
          })
          const allowedNames = new Set(memberNames)
          if (expenses.docs.some((expense) => !allowedNames.has(expense.paidBy))) {
            throw new Error('Members with recorded expenses cannot be removed or renamed.')
          }
        }
        return operation === 'create'
          ? { ...data, owner: ownerID }
          : { ...data, owner: originalDoc.owner }
      },
    ],
    beforeDelete: [
      async ({ id, req }) => {
        await req.payload.delete({
          collection: 'split-expenses',
          where: { group: { equals: id } },
          overrideAccess: true,
          req,
        })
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
    {
      name: 'members',
      type: 'array',
      required: true,
      minRows: 1,
      maxRows: 30,
      fields: [
        { name: 'name', type: 'text', required: true, maxLength: 80 },
        { name: 'email', type: 'email' },
      ],
    },
  ],
  versions: false,
}
