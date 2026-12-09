import type { Access, CollectionConfig } from 'payload'

import { getRelationshipID, hasSameID } from './helpers'

const ownFiles: Access = ({ req }) =>
  req.user?.collection === 'users' ? { owner: { equals: req.user.id } } : false

export const FinancialFiles: CollectionConfig = {
  slug: 'financial-files',
  admin: { hidden: true, useAsTitle: 'filename' },
  access: {
    create: ({ req }) => req.user?.collection === 'users',
    delete: ownFiles,
    read: ownFiles,
    update: ownFiles,
  },
  hooks: {
    beforeChange: [
      ({ data, req, operation, originalDoc }) => {
        const prospective = { ...(originalDoc ?? {}), ...(data ?? {}) }
        if (req.file && req.file.size > 10 * 1024 * 1024) {
          throw new Error('Financial documents must be 10 MB or smaller.')
        }
        if (req.file?.data) {
          const bytes = Buffer.from(req.file.data)
          const isPDF = bytes.length >= 5 && bytes.subarray(0, 5).toString('ascii') === '%PDF-'
          const isJPEG =
            bytes.length >= 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff
          const pngSignature = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])
          const isPNG =
            bytes.length >= pngSignature.length && bytes.subarray(0, 8).equals(pngSignature)
          const validContent =
            (req.file.mimetype === 'application/pdf' && isPDF) ||
            (req.file.mimetype === 'image/jpeg' && isJPEG) ||
            (req.file.mimetype === 'image/png' && isPNG)
          if (!validContent) throw new Error('The uploaded file content does not match its type.')
        }
        if (operation === 'create') {
          const owner =
            req.user?.collection === 'users' ? req.user.id : getRelationshipID(prospective.owner)
          if (owner === undefined) throw new Error('A file owner is required.')
          return { ...data, owner }
        }
        if (originalDoc?.owner && !hasSameID(prospective.owner, originalDoc.owner)) {
          throw new Error('A file owner cannot be changed.')
        }
        return { ...data, owner: originalDoc.owner }
      },
    ],
    beforeDelete: [
      async ({ id, req }) => {
        if (req.context.deletingFinancialDocument === true) return
        const references = await req.payload.count({
          collection: 'financial-documents',
          where: { file: { equals: id } },
          overrideAccess: true,
          req,
        })
        if (references.totalDocs > 0) {
          throw new Error('Delete the financial document before deleting its file.')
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
  ],
  upload: {
    mimeTypes: ['application/pdf', 'image/jpeg', 'image/png'],
  },
  versions: false,
}
