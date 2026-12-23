export const RELATED_REGISTRY_VIEWS = [
	'registry_incident_assets',
	'registry_incident_attack_techniques',
	'registry_incident_attackers',
	'registry_incident_campaigns',
	'registry_incident_chronology_events',
	'registry_incident_classifications',
	'registry_incident_date_summaries',
	'registry_incident_evidence_sources',
	'registry_incident_exposure_figures',
	'registry_incident_impacts',
	'registry_incident_primary_classifications',
	'registry_incident_primary_vectors',
	'registry_incident_severity_assessments',
	'registry_incident_vectors',
	'registry_incident_verifications',
	'registry_incident_victims'
] as const;

export const REQUIRED_TAXONOMY_VIEWS = [
	'registry_incident_assets',
	'registry_incident_attack_techniques',
	'registry_incident_campaigns'
] as const;

export const REQUIRED_REGISTRY_VIEWS = [
	'main_registry_incidents',
	...RELATED_REGISTRY_VIEWS
] as const;
