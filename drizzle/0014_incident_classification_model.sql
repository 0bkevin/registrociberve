-- Public classification model: what happened (incident_type + official RSIT
-- pair), how strong the evidence is (evidence_level + per-source origin) and
-- who did it (simplified attribution). See
-- docs/incident-classification-20261104/GUIDE.md.
--
-- Guard constraints are added NOT VALID: they apply to every new or updated row
-- immediately and are validated against existing rows by the reviewed data
-- script (docs/incident-classification-20261104/apply-classification.sql).

-- Views expand `r.*` at creation time and block column type changes, so drop
-- them and recreate them unchanged at the end of this migration.
DROP VIEW IF EXISTS main_registry_incidents CASCADE;--> statement-breakpoint

CREATE TYPE incident_type AS ENUM (
	'data_leak', 'service_disruption', 'ransomware', 'defacement',
	'account_takeover', 'intrusion', 'fraud', 'undetermined'
);--> statement-breakpoint
CREATE TYPE evidence_level AS ENUM ('confirmed', 'corroborated', 'claimed', 'disputed');--> statement-breakpoint
CREATE TYPE evidence_origin AS ENUM ('victim_or_authority', 'independent', 'relay', 'actor', 'context');--> statement-breakpoint

ALTER TABLE incidents
	ADD COLUMN incident_type incident_type NOT NULL DEFAULT 'undetermined',
	ADD COLUMN evidence_level evidence_level NOT NULL DEFAULT 'claimed',
	ADD COLUMN evidence_level_reason text,
	ADD COLUMN attribution_note text;--> statement-breakpoint
-- Fail closed: a published record must explain its evidence level.
ALTER TABLE incidents ADD CONSTRAINT incidents_evidence_reason_check CHECK (
	registry_status <> 'included' OR NULLIF(btrim(evidence_level_reason), '') IS NOT NULL
) NOT VALID;--> statement-breakpoint
CREATE INDEX incidents_incident_type_idx ON incidents (incident_type);--> statement-breakpoint
CREATE INDEX incidents_evidence_level_idx ON incidents (evidence_level);--> statement-breakpoint

ALTER TABLE incident_evidence_sources ADD COLUMN evidence_origin evidence_origin;--> statement-breakpoint

-- Only official ENISA RSIT class/type pairs (v1003, machine values with "_").
ALTER TABLE incident_classifications ADD CONSTRAINT incident_classifications_rsit_pair_check CHECK (
	taxonomy <> 'ENISA_RSIT' OR (category::text || '/' || subcategory) IN (
		'abusive_content/spam', 'abusive_content/harmful_speech', 'abusive_content/violence',
		'malicious_code/infected_system', 'malicious_code/c2_server',
		'malicious_code/malware_distribution', 'malicious_code/malware_configuration',
		'information_gathering/scanner', 'information_gathering/sniffing',
		'information_gathering/social_engineering',
		'intrusion_attempts/exploit', 'intrusion_attempts/brute_force', 'intrusion_attempts/ids_alert',
		'intrusions/privileged_account_compromise', 'intrusions/unprivileged_account_compromise',
		'intrusions/application_compromise', 'intrusions/system_compromise', 'intrusions/burglary',
		'availability/dos', 'availability/ddos', 'availability/misconfiguration',
		'availability/sabotage', 'availability/outage',
		'information_content_security/unauthorised_information_access',
		'information_content_security/unauthorised_information_modification',
		'information_content_security/data_loss', 'information_content_security/data_leak',
		'fraud/unauthorised_use_of_resources', 'fraud/copyright', 'fraud/masquerade', 'fraud/phishing',
		'vulnerable/weak_crypto', 'vulnerable/ddos_amplifier',
		'vulnerable/potentially_unwanted_accessible', 'vulnerable/information_disclosure',
		'vulnerable/vulnerable_system',
		'other/other', 'other/undetermined'
	)
) NOT VALID;--> statement-breakpoint

-- Attribution: role says what the actor did; basis/confidence say how we know.
ALTER TYPE incident_role RENAME TO incident_role_legacy;--> statement-breakpoint
CREATE TYPE incident_role AS ENUM ('perpetrator', 'facilitator');--> statement-breakpoint
ALTER TABLE incident_attackers ALTER COLUMN incident_role TYPE incident_role USING (
	CASE incident_role::text WHEN 'facilitator' THEN 'facilitator' ELSE 'perpetrator' END
)::incident_role;--> statement-breakpoint
DROP TYPE incident_role_legacy;--> statement-breakpoint

ALTER TYPE attribution_basis RENAME TO attribution_basis_legacy;--> statement-breakpoint
CREATE TYPE attribution_basis AS ENUM (
	'actor_claim', 'victim_statement', 'authority_statement',
	'researcher_assessment', 'media_report', 'contested'
);--> statement-breakpoint
ALTER TABLE incident_attackers ALTER COLUMN attribution_basis TYPE attribution_basis USING (
	CASE attribution_basis::text WHEN 'technical_evidence' THEN 'researcher_assessment' ELSE attribution_basis::text END
)::attribution_basis;--> statement-breakpoint
DROP TYPE attribution_basis_legacy;--> statement-breakpoint

ALTER TABLE incident_attackers ADD CONSTRAINT incident_attackers_attribution_check CHECK (
	incident_role IS NOT NULL
	AND attribution_basis IS NOT NULL
	AND attribution_confidence IN ('low', 'medium', 'high')
	AND (attribution_basis NOT IN ('actor_claim', 'contested') OR attribution_confidence = 'low')
) NOT VALID;--> statement-breakpoint

-- Actors.
ALTER TYPE actor_form RENAME TO actor_form_legacy;--> statement-breakpoint
CREATE TYPE actor_form AS ENUM ('group', 'individual', 'brand', 'unknown');--> statement-breakpoint
ALTER TABLE attackers ALTER COLUMN actor_form TYPE actor_form USING (
	CASE actor_form::text
		WHEN 'group' THEN 'group'
		WHEN 'alias' THEN 'individual'
		WHEN 'forum_user' THEN 'individual'
		WHEN 'coalition' THEN 'brand'
		WHEN 'leak_site_operator' THEN 'brand'
		ELSE 'unknown'
	END
)::actor_form;--> statement-breakpoint
DROP TYPE actor_form_legacy;--> statement-breakpoint

ALTER TYPE motivation RENAME TO motivation_legacy;--> statement-breakpoint
CREATE TYPE motivation AS ENUM ('financial', 'political', 'espionage', 'notoriety', 'unknown');--> statement-breakpoint
ALTER TABLE attackers ALTER COLUMN motivation TYPE motivation USING (
	CASE motivation::text WHEN 'disruption' THEN 'unknown' ELSE motivation::text END
)::motivation;--> statement-breakpoint
DROP TYPE motivation_legacy;--> statement-breakpoint

-- Victim sectors built for a registry dominated by public institutions,
-- replacing the GICS market sectors.
ALTER TYPE victim_sector RENAME TO victim_sector_legacy;--> statement-breakpoint
CREATE TYPE victim_sector AS ENUM (
	'government', 'defense_security', 'finance', 'telecommunications', 'media',
	'energy_utilities', 'health', 'education', 'commerce_industry', 'transport',
	'technology', 'civil_society', 'individuals', 'other', 'unknown'
);--> statement-breakpoint
ALTER TABLE victims ALTER COLUMN entity_sector TYPE victim_sector USING (
	CASE entity_sector::text
		WHEN 'government' THEN 'government'
		WHEN 'financials' THEN 'finance'
		WHEN 'communication_services' THEN 'media'
		WHEN 'energy' THEN 'energy_utilities'
		WHEN 'utilities' THEN 'energy_utilities'
		WHEN 'health_care' THEN 'health'
		WHEN 'education' THEN 'education'
		WHEN 'information_technology' THEN 'technology'
		WHEN 'consumer_discretionary' THEN 'commerce_industry'
		WHEN 'consumer_staples' THEN 'commerce_industry'
		WHEN 'industrials' THEN 'commerce_industry'
		WHEN 'materials' THEN 'commerce_industry'
		WHEN 'other' THEN 'other'
		ELSE 'unknown'
	END
)::victim_sector;--> statement-breakpoint
ALTER TABLE incident_victims ALTER COLUMN sector TYPE victim_sector USING (
	CASE sector::text
		WHEN 'government' THEN 'government'
		WHEN 'financials' THEN 'finance'
		WHEN 'communication_services' THEN 'media'
		WHEN 'energy' THEN 'energy_utilities'
		WHEN 'utilities' THEN 'energy_utilities'
		WHEN 'health_care' THEN 'health'
		WHEN 'education' THEN 'education'
		WHEN 'information_technology' THEN 'technology'
		WHEN 'consumer_discretionary' THEN 'commerce_industry'
		WHEN 'consumer_staples' THEN 'commerce_industry'
		WHEN 'industrials' THEN 'commerce_industry'
		WHEN 'materials' THEN 'commerce_industry'
		WHEN 'other' THEN 'other'
		ELSE 'unknown'
	END
)::victim_sector;--> statement-breakpoint
DROP TYPE victim_sector_legacy;--> statement-breakpoint

-- Recreate the public registry views (definitions unchanged from 0010).
CREATE VIEW main_registry_incidents AS
	SELECT * FROM incidents WHERE registry_status = 'included';--> statement-breakpoint
CREATE VIEW registry_incident_evidence_sources AS
	SELECT r.* FROM incident_evidence_sources r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_date_summaries AS
	SELECT r.* FROM incident_date_summaries r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_chronology_events AS
	SELECT r.* FROM incident_chronology_events r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_victims AS
	SELECT r.* FROM incident_victims r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_attackers AS
	SELECT r.* FROM incident_attackers r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_classifications AS
	SELECT r.* FROM incident_classifications r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_vectors AS
	SELECT r.* FROM incident_vectors r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_primary_classifications AS
	SELECT r.* FROM incident_primary_classifications r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_primary_vectors AS
	SELECT r.* FROM incident_primary_vectors r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_impacts AS
	SELECT r.* FROM incident_impacts r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_severity_assessments AS
	SELECT r.* FROM incident_severity_assessments r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_verifications AS
	SELECT r.* FROM incident_verifications r JOIN main_registry_incidents i ON i.id = r.incident_id;
