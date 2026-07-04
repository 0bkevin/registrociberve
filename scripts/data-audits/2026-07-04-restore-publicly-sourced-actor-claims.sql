BEGIN;

-- Follow-up to the actor audit: deeper web review found exact public,
-- actor-controlled Telegram claims for these two #OpVenezuela records.
-- They are restored as unverified threat-actor claims, not independently
-- confirmed outages.

INSERT INTO incidents (
	id,
	title,
	description,
	incident_type,
	impact_level,
	incident_status,
	verification_status,
	created_at,
	updated_at
) VALUES
	(
		'pQcmzVHdaOhBiJ1COLl7h',
		'Anonymous Venezuela reclama DDoS contra la Gobernación del Estado Carabobo',
		'El 31 de julio de 2024, el canal público de Telegram @AnonymousVzla afirmó que el sitio oficial carabobo.gob.ve de la Gobernación del Estado Carabobo había sido derribado por #CyberHuntersOp durante la campaña #OpVenezuela. La campaña general está documentada por investigadores externos, pero no se encontró una fuente independiente que confirme la indisponibilidad o el impacto específico sobre la Gobernación de Carabobo. Se conserva como reclamo público del actor, no como incidente verificado.',
		'ddos',
		'unknown',
		'suspected',
		'unverified',
		now(),
		now()
	),
	(
		'6fGx1zfSylVhFQbf8ODGM',
		'Anonymous Venezuela reclama DDoS contra VenApp',
		'El 31 de julio de 2024, el canal público de Telegram @AnonymousVzla afirmó que el sitio app.venapp.com de VenApp había sido derribado por #CyberHuntersOp / #AnonymousVenezuela durante la campaña #OpVenezuela. La campaña general está documentada por investigadores externos, pero no se encontró una fuente independiente que confirme la indisponibilidad, duración o impacto específico sobre VenApp. Se conserva como reclamo público del actor, no como incidente verificado.',
		'ddos',
		'unknown',
		'suspected',
		'unverified',
		now(),
		now()
	)
ON CONFLICT (id) DO UPDATE
SET
	title = EXCLUDED.title,
	description = EXCLUDED.description,
	incident_type = EXCLUDED.incident_type,
	impact_level = EXCLUDED.impact_level,
	incident_status = EXCLUDED.incident_status,
	verification_status = EXCLUDED.verification_status,
	updated_at = now();

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	aliases,
	incident_role,
	observed_summary,
	created_at,
	updated_at
) VALUES
	(
		'pQcmzVHdaOhBiJ1COLl7h',
		'Y6U2rKAq9xx95wyOVClM8',
		'Anonymous',
		'["Cyber Hunters", "CyberHuntersOp", "Anonymous Venezuela"]'::jsonb,
		'claimed_actor',
		'Anonymous Venezuela publicó un reclamo público en Telegram sobre la caída de carabobo.gob.ve; no hay confirmación independiente del impacto.',
		now(),
		now()
	),
	(
		'6fGx1zfSylVhFQbf8ODGM',
		'Y6U2rKAq9xx95wyOVClM8',
		'Anonymous',
		'["Cyber Hunters", "CyberHuntersOp", "Anonymous Venezuela"]'::jsonb,
		'claimed_actor',
		'Anonymous Venezuela publicó un reclamo público en Telegram sobre la caída de app.venapp.com; no hay confirmación independiente del impacto.',
		now(),
		now()
	)
ON CONFLICT (incident_id, attacker_id) DO UPDATE
SET
	name = EXCLUDED.name,
	aliases = EXCLUDED.aliases,
	incident_role = EXCLUDED.incident_role,
	observed_summary = EXCLUDED.observed_summary,
	updated_at = now();

INSERT INTO incident_victims (
	incident_id,
	victim_id,
	name,
	website_url,
	domain,
	sector,
	industry,
	organization_type,
	created_at,
	updated_at
) VALUES
	(
		'pQcmzVHdaOhBiJ1COLl7h',
		'Rg7pYfQXt9gHUlaafLe_h',
		'Gobernación del Estado Carabobo',
		'http://www.carabobo.gob.ve/',
		'carabobo.gob.ve',
		'government',
		'government_agencies',
		'government',
		now(),
		now()
	),
	(
		'6fGx1zfSylVhFQbf8ODGM',
		'8MkdQJmK_-FQpYGCKKs_k',
		'VenApp',
		'https://app.venapp.com/',
		'app.venapp.com',
		'information_technology',
		'software',
		'government',
		now(),
		now()
	)
ON CONFLICT (incident_id, victim_id) DO UPDATE
SET
	name = EXCLUDED.name,
	website_url = EXCLUDED.website_url,
	domain = EXCLUDED.domain,
	sector = EXCLUDED.sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

INSERT INTO incident_date_summaries (
	incident_id,
	publicly_reported_at,
	attacker_claimed_at,
	primary_timeline_date,
	created_at,
	updated_at
) VALUES
	('pQcmzVHdaOhBiJ1COLl7h', NULL, '2024-07-31', '2024-07-31', now(), now()),
	('6fGx1zfSylVhFQbf8ODGM', NULL, '2024-07-31', '2024-07-31', now(), now())
ON CONFLICT (incident_id) DO UPDATE
SET
	publicly_reported_at = EXCLUDED.publicly_reported_at,
	attacker_claimed_at = EXCLUDED.attacker_claimed_at,
	primary_timeline_date = EXCLUDED.primary_timeline_date,
	updated_at = now();

INSERT INTO incident_chronology_events (
	id,
	incident_id,
	sequence,
	occurred_at,
	event_type,
	description,
	created_at,
	updated_at
) VALUES
	(
		'f3rTgI4UBsObo5Wtjmw7q',
		'pQcmzVHdaOhBiJ1COLl7h',
		1,
		'2024-07-31',
		'claim',
		'Anonymous Venezuela claimed that carabobo.gob.ve had been taken down by #CyberHuntersOp.',
		now(),
		now()
	),
	(
		'Vx5lAj-d0wKEG3246ZTn4',
		'6fGx1zfSylVhFQbf8ODGM',
		1,
		'2024-07-31',
		'claim',
		'Anonymous Venezuela claimed that app.venapp.com had been taken down by #CyberHuntersOp / #AnonymousVenezuela.',
		now(),
		now()
	)
ON CONFLICT (id) DO UPDATE
SET
	incident_id = EXCLUDED.incident_id,
	sequence = EXCLUDED.sequence,
	occurred_at = EXCLUDED.occurred_at,
	event_type = EXCLUDED.event_type,
	description = EXCLUDED.description,
	updated_at = now();

INSERT INTO incident_impacts (
	incident_id,
	exfiltration_claimed,
	exfiltration_confirmed,
	service_disrupted,
	estimated_downtime_hours,
	financial_impact,
	financial_impact_currency,
	affected_system_types,
	exposed_data_types,
	exposed_file_types,
	cve_ids,
	exposed_record_count,
	affected_person_count,
	victim_risk_rating,
	impact_description,
	created_at,
	updated_at
) VALUES
	(
		'pQcmzVHdaOhBiJ1COLl7h',
		NULL,
		NULL,
		true,
		NULL,
		NULL,
		NULL,
		'[]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'unknown',
		'La interrupción fue reclamada por el actor, pero no hay medición independiente de disponibilidad, duración o impacto material.',
		now(),
		now()
	),
	(
		'6fGx1zfSylVhFQbf8ODGM',
		NULL,
		NULL,
		true,
		NULL,
		NULL,
		NULL,
		'[]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		'[]'::jsonb,
		NULL,
		NULL,
		'unknown',
		'La interrupción fue reclamada por el actor, pero no hay medición independiente de disponibilidad, duración o impacto material.',
		now(),
		now()
	)
ON CONFLICT (incident_id) DO UPDATE
SET
	exfiltration_claimed = EXCLUDED.exfiltration_claimed,
	exfiltration_confirmed = EXCLUDED.exfiltration_confirmed,
	service_disrupted = EXCLUDED.service_disrupted,
	estimated_downtime_hours = EXCLUDED.estimated_downtime_hours,
	financial_impact = EXCLUDED.financial_impact,
	financial_impact_currency = EXCLUDED.financial_impact_currency,
	affected_system_types = EXCLUDED.affected_system_types,
	exposed_data_types = EXCLUDED.exposed_data_types,
	exposed_file_types = EXCLUDED.exposed_file_types,
	cve_ids = EXCLUDED.cve_ids,
	exposed_record_count = EXCLUDED.exposed_record_count,
	affected_person_count = EXCLUDED.affected_person_count,
	victim_risk_rating = EXCLUDED.victim_risk_rating,
	impact_description = EXCLUDED.impact_description,
	updated_at = now();

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
	url,
	archived_url,
	title,
	publisher_name,
	published_at,
	accessed_at,
	source_category,
	evidence_purpose,
	confidence_level,
	supported_claims,
	language,
	uncertainty_explanation,
	relevance_explanation,
	created_at,
	updated_at
) VALUES
	(
		'audit-src-anonymousvzla-carabobo-20260704',
		'pQcmzVHdaOhBiJ1COLl7h',
		1,
		'https://t.me/s/AnonymousVzla/188',
		NULL,
		'Anonymous Venezuela Telegram post claiming Carabobo takedown',
		'Anonymous Venezuela (Telegram)',
		'2024-07-31',
		now(),
		'threat_actor_claim',
		'primary',
		'low',
		'["The public Telegram post claims carabobo.gob.ve was taken down by #CyberHuntersOp"]'::jsonb,
		'es',
		'Actor-controlled Telegram post; no independent outage telemetry or official confirmation was found.',
		'Directly names Gobernación de Carabobo and carabobo.gob.ve, matching the restored incident target.',
		now(),
		now()
	),
	(
		'audit-src-anonymousvzla-venapp-20260704',
		'6fGx1zfSylVhFQbf8ODGM',
		1,
		'https://t.me/s/AnonymousVzla/196',
		NULL,
		'Anonymous Venezuela Telegram post claiming VenApp takedown',
		'Anonymous Venezuela (Telegram)',
		'2024-07-31',
		now(),
		'threat_actor_claim',
		'primary',
		'low',
		'["The public Telegram post claims app.venapp.com was taken down by #CyberHuntersOp / #AnonymousVenezuela"]'::jsonb,
		'es',
		'Actor-controlled Telegram post; no independent outage telemetry or official confirmation was found.',
		'Directly names VenApp and app.venapp.com, matching the restored incident target.',
		now(),
		now()
	)
ON CONFLICT (id) DO UPDATE
SET
	url = EXCLUDED.url,
	title = EXCLUDED.title,
	publisher_name = EXCLUDED.publisher_name,
	published_at = EXCLUDED.published_at,
	accessed_at = EXCLUDED.accessed_at,
	source_category = EXCLUDED.source_category,
	evidence_purpose = EXCLUDED.evidence_purpose,
	confidence_level = EXCLUDED.confidence_level,
	supported_claims = EXCLUDED.supported_claims,
	language = EXCLUDED.language,
	uncertainty_explanation = EXCLUDED.uncertainty_explanation,
	relevance_explanation = EXCLUDED.relevance_explanation,
	updated_at = now();

INSERT INTO incident_verifications (
	incident_id,
	has_official_statement,
	strongest_source_url,
	missing_evidence_items,
	conflicting_evidence_items,
	analyst_notes,
	verified_at,
	verified_by,
	created_at,
	updated_at
) VALUES
	(
		'pQcmzVHdaOhBiJ1COLl7h',
		false,
		'https://t.me/s/AnonymousVzla/188',
		'["No official victim statement found", "No independent outage telemetry found", "No independent media or CERT report found for this specific target"]'::jsonb,
		'[]'::jsonb,
		'["2026-07-04 follow-up: deeper bilingual search found an exact public actor-controlled Telegram claim, so the row is restored as unverified rather than deleted as source-less.", "Broader #OpVenezuela campaign context is externally documented, but does not independently verify this specific target."]'::jsonb,
		'2026-07-04',
		'actor-audit-follow-up',
		now(),
		now()
	),
	(
		'6fGx1zfSylVhFQbf8ODGM',
		false,
		'https://t.me/s/AnonymousVzla/196',
		'["No official victim statement found", "No independent outage telemetry found", "No independent media or CERT report found for this specific target"]'::jsonb,
		'[]'::jsonb,
		'["2026-07-04 follow-up: deeper bilingual search found an exact public actor-controlled Telegram claim, so the row is restored as unverified rather than deleted as source-less.", "Broader #OpVenezuela campaign context is externally documented, but does not independently verify this specific target."]'::jsonb,
		'2026-07-04',
		'actor-audit-follow-up',
		now(),
		now()
	)
ON CONFLICT (incident_id) DO UPDATE
SET
	has_official_statement = EXCLUDED.has_official_statement,
	strongest_source_url = EXCLUDED.strongest_source_url,
	missing_evidence_items = EXCLUDED.missing_evidence_items,
	conflicting_evidence_items = EXCLUDED.conflicting_evidence_items,
	analyst_notes = EXCLUDED.analyst_notes,
	verified_at = EXCLUDED.verified_at,
	verified_by = EXCLUDED.verified_by,
	updated_at = now();

COMMIT;
