-- Editorial inclusion is separate from evidence confidence and attribution.
-- Fail closed: new/imported records require a deliberate inclusion decision.
CREATE TYPE registry_status AS ENUM ('included', 'pending_verification', 'excluded');

ALTER TABLE incidents
	ADD COLUMN registry_status registry_status NOT NULL DEFAULT 'pending_verification',
	ADD COLUMN registry_reason_code text NOT NULL DEFAULT 'awaiting_review',
	ADD COLUMN registry_reason text,
	ADD COLUMN registry_decided_at timestamptz,
	ADD COLUMN registry_decided_by text,
	ADD CONSTRAINT incidents_registry_decision_check CHECK (
		registry_status = 'pending_verification' OR (
			NULLIF(btrim(registry_reason_code), '') IS NOT NULL
			AND registry_reason_code <> 'awaiting_review'
			AND NULLIF(btrim(registry_reason), '') IS NOT NULL
			AND registry_decided_at IS NOT NULL
			AND NULLIF(btrim(registry_decided_by), '') IS NOT NULL
		)
	);

CREATE INDEX incidents_registry_status_idx ON incidents (registry_status);

-- Keep the unfiltered tables for evidence preservation and record detail pages.
-- Public lists, aggregates, facets and exports use these consistently scoped views.
CREATE VIEW main_registry_incidents AS
	SELECT * FROM incidents WHERE registry_status = 'included';

CREATE VIEW registry_incident_evidence_sources AS
	SELECT r.* FROM incident_evidence_sources r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_date_summaries AS
	SELECT r.* FROM incident_date_summaries r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_chronology_events AS
	SELECT r.* FROM incident_chronology_events r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_victims AS
	SELECT r.* FROM incident_victims r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_attackers AS
	SELECT r.* FROM incident_attackers r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_classifications AS
	SELECT r.* FROM incident_classifications r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_vectors AS
	SELECT r.* FROM incident_vectors r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_primary_classifications AS
	SELECT r.* FROM incident_primary_classifications r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_primary_vectors AS
	SELECT r.* FROM incident_primary_vectors r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_impacts AS
	SELECT r.* FROM incident_impacts r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_severity_assessments AS
	SELECT r.* FROM incident_severity_assessments r JOIN main_registry_incidents i ON i.id = r.incident_id;
CREATE VIEW registry_incident_verifications AS
	SELECT r.* FROM incident_verifications r JOIN main_registry_incidents i ON i.id = r.incident_id;
