-- Taxonomy alignment (codebook 2026-12): affected assets (VERIS-aligned),
-- MITRE ATT&CK techniques that replace the withdrawn NIST SP 800-61r2 vector
-- list, and campaigns as a unit of analysis (STIX 2.1 Campaign). See
-- docs/incident-taxonomy-alignment-20261219/README.md.
--
-- incident_vectors and incident_severity_assessments are kept unchanged as
-- legacy provenance; the public app stops presenting them.

CREATE TYPE asset_type AS ENUM (
	'website', 'database', 'internal_system', 'email', 'social_account', 'user_device',
	'network_infrastructure', 'ot_ics', 'cloud_hosting', 'documents', 'people', 'unknown'
);--> statement-breakpoint

-- What the sources say was affected or targeted. One primary asset per
-- incident; 'unknown' stands alone and needs no evidence.
CREATE TABLE incident_assets (
	incident_id text NOT NULL REFERENCES incidents(id) ON DELETE CASCADE,
	asset_type asset_type NOT NULL,
	is_primary boolean NOT NULL DEFAULT false,
	source_id text REFERENCES incident_evidence_sources(id) ON DELETE SET NULL,
	evidence_location text,
	evidence_quote text,
	created_at timestamptz NOT NULL DEFAULT now(),
	updated_at timestamptz NOT NULL DEFAULT now(),
	PRIMARY KEY (incident_id, asset_type),
	CONSTRAINT incident_assets_evidence_check CHECK (
		asset_type = 'unknown' OR NULLIF(btrim(evidence_quote), '') IS NOT NULL
	),
	CONSTRAINT incident_assets_location_check CHECK (
		(asset_type = 'unknown' AND evidence_location IS NULL)
		OR (asset_type <> 'unknown' AND evidence_location IN ('source', 'description', 'impact'))
	)
);--> statement-breakpoint
CREATE UNIQUE INDEX incident_assets_one_primary_idx ON incident_assets (incident_id) WHERE is_primary;--> statement-breakpoint
CREATE INDEX incident_assets_type_idx ON incident_assets (asset_type);--> statement-breakpoint

-- MITRE ATT&CK Enterprise technique observed or claimed for the incident. The
-- tactic is the one under which the technique was used. Only coded when a
-- source states the method; confidence derives from that source's origin.
CREATE TABLE incident_attack_techniques (
	id text PRIMARY KEY,
	incident_id text NOT NULL REFERENCES incidents(id) ON DELETE CASCADE,
	attack_id text NOT NULL,
	attack_name text NOT NULL,
	tactic text NOT NULL,
	attack_version text NOT NULL,
	source_id text REFERENCES incident_evidence_sources(id) ON DELETE SET NULL,
	evidence_quote text NOT NULL,
	confidence_level confidence_level NOT NULL,
	created_at timestamptz NOT NULL DEFAULT now(),
	updated_at timestamptz NOT NULL DEFAULT now(),
	CONSTRAINT incident_attack_techniques_unique UNIQUE (incident_id, attack_id, tactic),
	CONSTRAINT incident_attack_techniques_id_check CHECK (attack_id ~ '^T[0-9]{4}(\.[0-9]{3})?$'),
	CONSTRAINT incident_attack_techniques_tactic_check CHECK (tactic IN (
		'reconnaissance', 'resource-development', 'initial-access', 'execution', 'persistence',
		'privilege-escalation', 'stealth', 'defense-impairment', 'credential-access', 'discovery',
		'lateral-movement', 'collection', 'command-and-control', 'exfiltration', 'impact'
	)),
	CONSTRAINT incident_attack_techniques_confidence_check CHECK (confidence_level IN ('low', 'medium', 'high')),
	CONSTRAINT incident_attack_techniques_quote_check CHECK (NULLIF(btrim(evidence_quote), '') IS NOT NULL)
);--> statement-breakpoint
CREATE INDEX incident_attack_techniques_incident_idx ON incident_attack_techniques (incident_id);--> statement-breakpoint
CREATE INDEX incident_attack_techniques_attack_idx ON incident_attack_techniques (attack_id);--> statement-breakpoint

-- A named, coordinated operation that groups incidents (STIX 2.1 Campaign).
CREATE TABLE campaigns (
	id text PRIMARY KEY,
	name text NOT NULL UNIQUE,
	aliases jsonb NOT NULL DEFAULT '[]'::jsonb,
	description text NOT NULL,
	created_at timestamptz NOT NULL DEFAULT now(),
	updated_at timestamptz NOT NULL DEFAULT now()
);--> statement-breakpoint

-- A link exists only when a source ties this incident to the campaign.
CREATE TABLE incident_campaigns (
	incident_id text NOT NULL REFERENCES incidents(id) ON DELETE CASCADE,
	campaign_id text NOT NULL REFERENCES campaigns(id) ON DELETE CASCADE,
	source_id text REFERENCES incident_evidence_sources(id) ON DELETE SET NULL,
	evidence_quote text NOT NULL,
	created_at timestamptz NOT NULL DEFAULT now(),
	updated_at timestamptz NOT NULL DEFAULT now(),
	PRIMARY KEY (incident_id, campaign_id),
	CONSTRAINT incident_campaigns_quote_check CHECK (NULLIF(btrim(evidence_quote), '') IS NOT NULL)
);--> statement-breakpoint
CREATE INDEX incident_campaigns_campaign_idx ON incident_campaigns (campaign_id, incident_id);--> statement-breakpoint

CREATE VIEW registry_incident_assets AS
	SELECT r.* FROM incident_assets r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_attack_techniques AS
	SELECT r.* FROM incident_attack_techniques r JOIN main_registry_incidents i ON i.id = r.incident_id;--> statement-breakpoint
CREATE VIEW registry_incident_campaigns AS
	SELECT r.* FROM incident_campaigns r JOIN main_registry_incidents i ON i.id = r.incident_id;
