/**
 * Builds an ILIKE "contains" pattern that matches `text` literally. Without
 * escaping, a search for "%" or "_" would match every row. PostgreSQL's
 * default LIKE escape character is the backslash.
 */
export const containsPattern = (text: string) => `%${text.replace(/[\\%_]/g, '\\$&')}%`;
