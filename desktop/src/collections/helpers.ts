export const getRelationshipID = (value: unknown): number | string | undefined => {
  if (typeof value === 'number' || typeof value === 'string') return value
  if (value && typeof value === 'object' && 'id' in value) {
    const id = (value as { id?: unknown }).id
    return typeof id === 'number' || typeof id === 'string' ? id : undefined
  }
  return undefined
}

export const hasSameID = (left: unknown, right: unknown) => {
  const leftID = getRelationshipID(left)
  const rightID = getRelationshipID(right)
  return leftID !== undefined && rightID !== undefined && String(leftID) === String(rightID)
}
