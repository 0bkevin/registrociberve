/**
 * Shared landing-page and visual-analytics data contracts.
 *
 * Kept in a non-server module (no `$env`/`postgres` imports) so client
 * components can import these types without pulling server-only code into the
 * browser bundle.
 */

export type RecentIncident = {
	id: string;
	title: string;
	incident_type: string | null;
	evidence_level: string | null;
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
	organizations: number;
	actors: number;
	sources: number;
};

/** Compact per-incident row used for unit visualizations, timelines, and cross-cuts. */
export type RegistryIncident = {
	id: string;
	title: string;
	date: string | null;
	type: string | null;
	sector: string | null;
	victim_id: string | null;
	victim: string | null;
	actor_id: string | null;
	actor: string | null;
	sources: number;
	category: string | null;
	asset_type: string | null;
	critical_service_impact: string | null;
	affected_scope: string | null;
	org_type: string | null;
	criticality: string | null;
	public_service: boolean | null;
	actor_type: string | null;
	motivation: string | null;
	attribution_confidence: string | null;
	attribution_basis: string | null;
	started: string | null;
	claimed: string | null;
	reported: string | null;
	evidence_level: string;
	official: boolean | null;
	confidentiality: boolean | null;
	integrity: boolean | null;
	availability: boolean | null;
	data_impacted: boolean | null;
	people_impacted: boolean | null;
	systems_impacted: boolean | null;
	exfil_claimed: boolean | null;
	exfil_confirmed: boolean | null;
	service_disrupted: boolean | null;
	/** As claimed or reported in the sources, not independently verified. */
	records: number | null;
	people: number | null;
};

export type RegistryEvidence = { category: string; confidence: string; count: number };
export type RegistryPublisher = { name: string; count: number };

export type RegistryActor = {
	id: string;
	name: string;
	logo_path: string | null;
	actor_type: string | null;
	count: number;
	first: string | null;
	last: string | null;
};

export type RegistryTarget = {
	id: string;
	name: string;
	logo_path: string | null;
	sector: string | null;
	public_service: boolean | null;
	criticality: string | null;
	count: number;
	incident_ids: string[];
};

export type RepeatVictimStats = {
	unique_victims: number;
	repeat_victims: number;
	victims_3_plus: number;
	incidents_on_repeat_victims: number;
};

export type VisualDataset = {
	incidents: RegistryIncident[];
	actors: RegistryActor[];
	evidence: RegistryEvidence[];
	publishers: RegistryPublisher[];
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
	incidents: RegistryIncident[];
	actors: RegistryActor[];
	targets: RegistryTarget[];
	repeatStats: RepeatVictimStats;
	exposedDataTypes: CountRow[];
	evidence: RegistryEvidence[];
	publishers: RegistryPublisher[];
};
