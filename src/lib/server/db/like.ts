import { sql, type SQL } from 'drizzle-orm';

/**
 * Builds an ILIKE "contains" pattern that matches `text` literally. Without
 * escaping, a search for "%" or "_" would match every row. PostgreSQL's
 * default LIKE escape character is the backslash.
 */
export const containsPattern = (text: string) => `%${text.replace(/[\\%_]/g, '\\$&')}%`;

/**
 * Upper bound on words per search. Each word adds a full predicate scan, so
 * this bounds the cost of one public search request (the website API and MCP).
 */
export const MAX_SEARCH_TERMS = 5;

/**
 * Words that match nearly every record, so they cost a scan without narrowing
 * anything. Dropped when the search has other words.
 */
const STOPWORDS = new Set(
	(
		'a al ante con contra de del desde e el en entre la las lo los o para por sin sobre u un una y ' +
		'an and at by for from in of on or the to with'
	).split(' ')
);

const EDGE_PUNCTUATION = /^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$/gu;

/**
 * Splits free text into words that must all match, in any order, so
 * "CANTV ransomware" finds records mentioning both instead of requiring that
 * exact phrase. Punctuation at word edges is ignored ("CANTV?" finds CANTV),
 * and single characters and stopwords are skipped when other words remain.
 * Input made only of punctuation stays a single literal term, so "%" still
 * searches for a percent sign instead of matching everything.
 */
export function searchTerms(text: string | null | undefined): string[] {
	const trimmed = text?.trim() ?? '';
	if (!trimmed) return [];

	const seen = new Set<string>();
	const words: string[] = [];
	for (const raw of trimmed.split(/\s+/)) {
		const word = raw.replace(EDGE_PUNCTUATION, '');
		const key = word.toLocaleLowerCase();
		if (!word || seen.has(key)) continue;
		seen.add(key);
		words.push(word);
	}

	if (!words.length) return [trimmed];
	const meaningful = words.filter(
		(word) => word.length > 1 && !STOPWORDS.has(word.toLocaleLowerCase())
	);
	return (meaningful.length ? meaningful : words).slice(0, MAX_SEARCH_TERMS);
}

/** ANDs one predicate per search term; `predicate` receives an escaped ILIKE pattern. */
export function matchAllTerms(terms: readonly string[], predicate: (pattern: string) => SQL): SQL {
	if (!terms.length) return sql`TRUE`;
	return sql.join(
		terms.map((term) => sql`(${predicate(containsPattern(term))})`),
		sql` AND `
	);
}
