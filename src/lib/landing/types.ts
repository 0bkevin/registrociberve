/**
 * Shared landing-page data contract.
 *
 * Kept in a non-server module (no `$env`/`postgres` imports) so the landing
 * variant components and the preview switcher can type their `data` prop without
 * pulling server-only code into the client bundle. The query that produces this
 * shape lives in `$lib/server/landing`.
 */

export type RecentIncident = {
	id: string;
	slug: string;
	title: string;
	incident_type: string | null;
	verification_status: string | null;
	victim_id: string | null;
	victim_name: string | null;
	attacker_id: string | null;
	attacker_name: string | null;
	victim_logo_path: string | null;
	attacker_logo_path: string | null;
	incident_date: string | null;
	evidence_count: number;
};

export type CountRow = { label: string; count: number };

export type MonthPoint = { year: number; month: number; count: number };

export type SummaryRow = {
	incidents: number;
	verified: number;
	partial: number;
	unverified: number;
	organizations: number;
	actors: number;
	sources: number;
};

export type LandingData = {
	summary: SummaryRow;
	byMonth: MonthPoint[];
	peakMonth: MonthPoint;
	byType: CountRow[];
	bySector: CountRow[];
	byActor: CountRow[];
	byOrgType: CountRow[];
	recent: RecentIncident[];
};
