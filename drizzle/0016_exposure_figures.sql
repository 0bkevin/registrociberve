-- How much data an incident is said to have exposed, and who says so. One row
-- per incident, basis and unit; sizes in gigabytes are never converted. See
-- docs/exposure-figures-20261223/README.md.
--
-- incident_impacts.exposed_record_count is empty and the public app stops
-- reading it. affected_person_count stays for harm that is not exposure.
CREATE TABLE incident_exposure_figures (
	incident_id text NOT NULL REFERENCES incidents(id) ON DELETE CASCADE,
	-- confirmed: the victim or an authority; counted: a third party that had the
	-- data; claimed: the actor, or whoever repeats it.
	basis text NOT NULL,
	unit text NOT NULL,
	amount bigint NOT NULL,
	-- False when the amount covers other countries or its meaning is unclear.
	in_total boolean NOT NULL DEFAULT true,
	-- Incidents of a group may hold the same data; a total counts its largest.
	overlap_group text,
	source_id text REFERENCES incident_evidence_sources(id) ON DELETE SET NULL,
	evidence_location text NOT NULL,
	evidence_quote text NOT NULL,
	note text,
	created_at timestamptz NOT NULL DEFAULT now(),
	updated_at timestamptz NOT NULL DEFAULT now(),
	PRIMARY KEY (incident_id, basis, unit),
	CONSTRAINT incident_exposure_figures_basis_check CHECK (basis IN ('confirmed', 'counted', 'claimed')),
	CONSTRAINT incident_exposure_figures_unit_check CHECK (unit IN ('records', 'people', 'accounts', 'files')),
	CONSTRAINT incident_exposure_figures_amount_check CHECK (amount > 0),
	CONSTRAINT incident_exposure_figures_location_check CHECK (evidence_location IN ('source', 'description', 'impact')),
	CONSTRAINT incident_exposure_figures_quote_check CHECK (NULLIF(btrim(evidence_quote), '') IS NOT NULL),
	CONSTRAINT incident_exposure_figures_note_check CHECK (in_total OR NULLIF(btrim(note), '') IS NOT NULL)
);--> statement-breakpoint

CREATE VIEW registry_incident_exposure_figures AS
	SELECT r.* FROM incident_exposure_figures r JOIN main_registry_incidents i ON i.id = r.incident_id;
