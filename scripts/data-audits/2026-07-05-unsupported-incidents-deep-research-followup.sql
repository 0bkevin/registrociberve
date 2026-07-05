-- Deep research follow-up for the seven incidents removed by the
-- 2026-07-05 source reachability audit.
--
-- Result:
-- - Restore Urbavia/GlorySec as a conservative defacement/actor-claim row.
-- - Keep the other six removed rows deleted because the public evidence found
--   during the follow-up either points to different incidents or only supports
--   broad campaign/catalog context.

BEGIN;

INSERT INTO victims (
	id,
	name,
	website_url,
	domain,
	entity_sector,
	industry,
	organization_type,
	social_links
)
VALUES (
	'gxxZ6W1iYC7vO1TxqX1oI',
	'Urbavia Tu Mercado',
	'https://www.urbavia.com.ve/',
	'urbavia.com.ve',
	'consumer_staples',
	'food_staples_retailing',
	'private',
	'[]'::jsonb
)
ON CONFLICT (id) DO UPDATE
SET
	name = EXCLUDED.name,
	website_url = EXCLUDED.website_url,
	domain = EXCLUDED.domain,
	entity_sector = EXCLUDED.entity_sector,
	industry = EXCLUDED.industry,
	organization_type = EXCLUDED.organization_type,
	updated_at = now();

INSERT INTO attackers (
	id,
	name,
	aliases,
	actor_type,
	profile_summary,
	known_malware_types,
	known_malware_families,
	known_variants,
	known_attack_vectors
)
VALUES (
	'Z1i8aqpXvu2pFhslmjy6h',
	'GlorySec',
	'["Glory Security"]'::jsonb,
	'hacktivist',
	'GlorySec es un grupo hacktivista asociado en fuentes abiertas con campanas como #OpVenezuela y #OPTerrorismo. Sus reclamos por victima se conservan como afirmaciones del actor salvo corroboracion independiente.',
	'[]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb
)
ON CONFLICT (id) DO UPDATE
SET
	name = EXCLUDED.name,
	aliases = EXCLUDED.aliases,
	actor_type = EXCLUDED.actor_type,
	profile_summary = EXCLUDED.profile_summary,
	updated_at = now();

INSERT INTO incidents (
	id,
	title,
	description,
	incident_type,
	impact_level,
	incident_status,
	verification_status
)
VALUES (
	'QoTNQH-qD5yafVso8todO',
	'GlorySec reclama desfiguracion del sitio de Urbavia Tu Mercado',
	'El 6 de abril de 2024, una captura archivada del dominio www.urbavia.com.ve mostro marcadores asociados con GlorySec y #OPTerrorism. La evidencia publica permite tratar el caso como desfiguracion o reclamo de actor sobre el sitio de Urbavia Tu Mercado, pero no confirma exfiltracion, persistencia, impacto financiero ni indisponibilidad prolongada.',
	'defacement',
	'unknown',
	'suspected',
	'partially_verified'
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

INSERT INTO incident_date_summaries (
	incident_id,
	publicly_reported_at,
	attacker_claimed_at,
	primary_timeline_date
)
VALUES (
	'QoTNQH-qD5yafVso8todO',
	NULL,
	'2024-04-06',
	'2024-04-06'
)
ON CONFLICT (incident_id) DO UPDATE
SET
	publicly_reported_at = EXCLUDED.publicly_reported_at,
	attacker_claimed_at = EXCLUDED.attacker_claimed_at,
	primary_timeline_date = EXCLUDED.primary_timeline_date,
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
	impact_description
)
VALUES (
	'QoTNQH-qD5yafVso8todO',
	false,
	false,
	true,
	NULL,
	NULL,
	NULL,
	'["public_website"]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb,
	'[]'::jsonb,
	NULL,
	NULL,
	'unknown',
	'La captura archivada respalda una desfiguracion visible o modificacion del sitio publico. No hay evidencia publica suficiente de robo de datos, perdida economica, cantidad de usuarios afectados o duracion del impacto.'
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

INSERT INTO incident_verifications (
	incident_id,
	has_official_statement,
	strongest_source_url,
	missing_evidence_items,
	conflicting_evidence_items,
	analyst_notes,
	verified_at,
	verified_by
)
VALUES (
	'QoTNQH-qD5yafVso8todO',
	false,
	'https://web.archive.org/web/20240406152359/https://www.urbavia.com.ve/',
	'["confirmacion oficial de Urbavia", "confirmacion independiente de exfiltracion", "estimacion de duracion de la desfiguracion", "indicadores tecnicos del vector de acceso"]'::jsonb,
	'["La URL viva de Urbavia con el parametro cate=t.me/glorysec refleja texto controlado por query string y no se usa como prueba primaria de compromiso."]'::jsonb,
	'["Revision 2026-07-05: la busqueda publica en espanol e ingles encontro cobertura general de GlorySec contra sitios venezolanos, pero no una nota secundaria que nombre a Urbavia. La captura archivada de www.urbavia.com.ve del 2024-04-06 si es especifica del dominio de la victima y muestra marcadores GlorySec/#OPTerrorism. El API de disponibilidad de Wayback devolvio available=true/status=200 para esa captura; el acceso directo a web.archive.org puede devolver 429 por rate-limit desde algunos entornos."]'::jsonb,
	now(),
	'codex'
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
	relevance_explanation
)
VALUES (
	'w7-yP0hfeVRX1RFmZionX',
	'QoTNQH-qD5yafVso8todO',
	1,
	'https://web.archive.org/web/20240406152359/https://www.urbavia.com.ve/',
	NULL,
	'Wayback capture of www.urbavia.com.ve',
	'Internet Archive Wayback Machine',
	'2024-04-06',
	now(),
	'archive',
	'primary',
	'medium',
	'["victim_domain", "archive_timestamp", "defacement_marker", "claimed_actor_marker"]'::jsonb,
	'es',
	'Fuente primaria archivada del dominio de la victima. Respalda la presencia de marcadores GlorySec/#OPTerrorism en la captura, pero no confirma exfiltracion, vector de acceso ni duracion del compromiso. Puede estar sujeta a rate-limit temporal de web.archive.org.',
	'Captura archivada directamente relacionada con el dominio www.urbavia.com.ve en la fecha del incidente restaurado.'
)
ON CONFLICT (id) DO UPDATE
SET
	incident_id = EXCLUDED.incident_id,
	display_order = EXCLUDED.display_order,
	url = EXCLUDED.url,
	archived_url = EXCLUDED.archived_url,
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

INSERT INTO incident_victims (
	incident_id,
	victim_id,
	name,
	website_url,
	domain,
	sector,
	industry,
	organization_type
)
VALUES (
	'QoTNQH-qD5yafVso8todO',
	'gxxZ6W1iYC7vO1TxqX1oI',
	'Urbavia Tu Mercado',
	'https://www.urbavia.com.ve/',
	'urbavia.com.ve',
	'consumer_staples',
	'food_staples_retailing',
	'private'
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

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	aliases,
	incident_role,
	observed_summary,
	observed_malware_type,
	observed_malware_family,
	observed_variant,
	observed_attack_vector
)
VALUES (
	'QoTNQH-qD5yafVso8todO',
	'Z1i8aqpXvu2pFhslmjy6h',
	'GlorySec',
	'["Glory Security"]'::jsonb,
	'claimed_actor',
	'La captura archivada del sitio muestra marcadores vinculados con GlorySec y #OPTerrorism; no hay confirmacion independiente del vector tecnico.',
	NULL,
	NULL,
	NULL,
	NULL
)
ON CONFLICT (incident_id, attacker_id) DO UPDATE
SET
	name = EXCLUDED.name,
	aliases = EXCLUDED.aliases,
	incident_role = EXCLUDED.incident_role,
	observed_summary = EXCLUDED.observed_summary,
	observed_malware_type = EXCLUDED.observed_malware_type,
	observed_malware_family = EXCLUDED.observed_malware_family,
	observed_variant = EXCLUDED.observed_variant,
	observed_attack_vector = EXCLUDED.observed_attack_vector,
	updated_at = now();

DELETE FROM victims v
WHERE v.id = 'dZ5WOwcqRFO7aj4HSrHzs'
	AND v.name = 'TotalSAT'
	AND NOT EXISTS (
		SELECT 1
		FROM incident_victims iv
		WHERE iv.victim_id = v.id
	);

COMMIT;
