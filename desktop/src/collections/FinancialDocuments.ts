import type { Access, CollectionConfig } from 'payload'

import { getRelationshipID, hasSameID } from './helpers'

const ownDocuments: Access = ({ req }) =>
  req.user?.collection === 'users' ? { owner: { equals: req.user.id } } : false

export const FinancialDocuments: CollectionConfig = {
  slug: 'financial-documents',
  admin: { hidden: true, useAsTitle: 'title' },
  access: {
    create: ({ req }) => req.user?.collection === 'users',
    delete: ownDocuments,
    read: ownDocuments,
    update: ownDocuments,
  },
  hooks: {
    beforeChange: [
      async ({ data, req, operation, originalDoc }) => {
        const prospective = { ...(originalDoc ?? {}), ...(data ?? {}) }
        const appUser = req.user?.collection === 'users' ? req.user : null
        const ownerID = appUser?.id ?? getRelationshipID(prospective.owner)
        const profileID = getRelationshipID(prospective.profile)
        const fileID = getRelationshipID(prospective.file)
        if (ownerID === undefined || profileID === undefined || fileID === undefined) {
          throw new Error('A document owner, profile, and file are required.')
        }
        const [profile, file] = await Promise.all([
          req.payload.findByID({
            collection: 'vault-profiles',
            id: profileID,
            depth: 0,
            overrideAccess: !appUser,
            req,
            user: appUser,
          }),
          req.payload.findByID({
            collection: 'financial-files',
            id: fileID,
            depth: 0,
            overrideAccess: !appUser,
            req,
            user: appUser,
          }),
        ])
        if (!hasSameID(profile.owner, ownerID) || !hasSameID(file.owner, ownerID)) {
          throw new Error('The selected profile and file must belong to the document owner.')
        }
        return operation === 'create'
          ? { ...data, owner: ownerID }
          : { ...data, owner: originalDoc.owner }
      },
    ],
    afterDelete: [
      async ({ doc, req }) => {
        const fileID = getRelationshipID(doc.file)
        if (fileID === undefined) return
        const references = await req.payload.count({
          collection: 'financial-documents',
          where: { file: { equals: fileID } },
          overrideAccess: true,
          req,
        })
        if (references.totalDocs === 0) {
          await req.payload.delete({
            collection: 'financial-files',
            id: fileID,
            context: { deletingFinancialDocument: true },
            overrideAccess: true,
            req,
          })
        }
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
    { name: 'title', type: 'text', required: true, maxLength: 120 },
    {
      name: 'category',
      type: 'select',
      required: true,
      options: ['insurance', 'statement', 'investment', 'identity', 'tax', 'other'],
    },
    { name: 'file', type: 'upload', relationTo: 'financial-files' as any, required: true },
    { name: 'renewalAt', type: 'date' },
  ],
  versions: false,
}
