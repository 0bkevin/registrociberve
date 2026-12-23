/** What a record card needs. Lists build it from their own query shape. */
export type IncidentCardData = {
	id: string;
	title: string | null;
	/** Set when the text is still in Spanish on an English page. */
	untranslated?: { title: boolean; description: boolean };
	description?: string | null;
	type: string | null;
	evidence: string | null;
	date: string | null;
	sources?: number | null;
	victim?: { name: string | null; logo?: string | null; sector?: string | null; more?: number } | null;
	actor?: { name: string | null; logo?: string | null; more?: number } | null;
};
