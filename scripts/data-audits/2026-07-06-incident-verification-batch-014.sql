BEGIN;

-- Manual audit batch 014.
-- Scope: incidents in .tmp/manual-incident-audit/batch-014.json.
-- Individual DDoS rows in this batch mostly have only actor-controlled X posts;
-- broader #OpVenezuela coverage is not treated as victim-specific confirmation.

UPDATE incidents
SET
	verification_status = 'unverified',
	updated_at = now()
WHERE id IN (
	'559BhbLZt_nMSVYGLDlMs',
	'yc5pXXP_fzHUz_L-gWMoZ',
	'uiFaHtrkgPxXBq-hKf0Cf',
	'GnyVTR6fkOJCKE2zgnFtE',
	'IUeoBfj5zimDjHx88totF',
	'-bLXoTByx_gaHGBqBLvL-',
	'9OtgrDQnDGzYjLhDpNVZN',
	'KNAmlMPZuHYksRZgotsCg',
	'l9deo1Sf7m8ljyQ4EThxy'
);

UPDATE incidents
SET
	title = 'GhostSec reclama ataque contra la Embajada de la República Bolivariana de Venezuela en Noruega',
	verification_status = 'unverified',
	updated_at = now()
WHERE id = 'yc5pXXP_fzHUz_L-gWMoZ';

UPDATE incident_date_summaries
SET
	publicly_reported_at = COALESCE(publicly_reported_at, attacker_claimed_at),
	updated_at = now()
WHERE incident_id IN ('yc5pXXP_fzHUz_L-gWMoZ', '-bLXoTByx_gaHGBqBLvL-');

UPDATE incident_evidence_sources
SET
	published_at = '2024-08-22',
	confidence_level = 'low',
	uncertainty_explanation = 'Single actor social-media claim; no independent source confirms Miraflores TV outage or DDoS impact for this specific date.',
	updated_at = now()
WHERE id = 'htcwUjYVUilD72lTQTRpw';

UPDATE incident_evidence_sources
SET
	confidence_level = 'low',
	uncertainty_explanation = 'Single actor social-media claim; no independent source confirms outage or DDoS impact for this specific target/date.',
	updated_at = now()
WHERE id IN (
	'lhqVd0tgagRMZeVLIzi4j',
	'DkH8T7Zd-VZ8JdfrhlHvv',
	'67r6qzN0i5gIthPFw5eke',
	'zNiCn1dU1-sNLi5Zog7Ix',
	'IYc52A66FNykAsEu1vpOC',
	'gkLfCg5q9MoE0yP-z42QA',
	'I2-Iw4vrlwF8HrPoFbhGx'
);

UPDATE incident_classifications
SET
	confidence_level = 'low',
	rationale = 'Available evidence is an actor-controlled DDoS claim for the named target. No victim statement, independent outage report, or technical telemetry was found for this specific target/date.',
	updated_at = now()
WHERE incident_id IN (
	'559BhbLZt_nMSVYGLDlMs',
	'yc5pXXP_fzHUz_L-gWMoZ',
	'uiFaHtrkgPxXBq-hKf0Cf',
	'GnyVTR6fkOJCKE2zgnFtE',
	'IUeoBfj5zimDjHx88totF',
	'-bLXoTByx_gaHGBqBLvL-',
	'KNAmlMPZuHYksRZgotsCg',
	'l9deo1Sf7m8ljyQ4EThxy'
)
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Claimed DDoS activity; no independent technical validation found for this specific target/date.',
	confidence_level = 'low',
	updated_at = now()
WHERE incident_id IN (
	'559BhbLZt_nMSVYGLDlMs',
	'yc5pXXP_fzHUz_L-gWMoZ',
	'uiFaHtrkgPxXBq-hKf0Cf',
	'GnyVTR6fkOJCKE2zgnFtE',
	'IUeoBfj5zimDjHx88totF',
	'-bLXoTByx_gaHGBqBLvL-',
	'KNAmlMPZuHYksRZgotsCg',
	'l9deo1Sf7m8ljyQ4EThxy'
)
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	systems_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = CASE incident_id
		WHEN '559BhbLZt_nMSVYGLDlMs' THEN 'AnonymousVene10 claimed a DDoS attack against Miraflores TV. No independent outage report, victim statement, technical telemetry, data exposure, or durable operational impact was found for this specific target/date.'
		WHEN 'yc5pXXP_fzHUz_L-gWMoZ' THEN 'Wond3rGhost/GhostSec claimed a DDoS attack against the Venezuelan embassy site in Norway. No independent outage report, diplomatic statement, technical telemetry, data exposure, or durable operational impact was found for this specific target/date.'
		WHEN 'uiFaHtrkgPxXBq-hKf0Cf' THEN 'Wond3rGhost/GhostSec claimed a DDoS attack against FOGADE. No independent outage report, victim statement, technical telemetry, data exposure, or durable operational impact was found for this specific target/date.'
		WHEN 'GnyVTR6fkOJCKE2zgnFtE' THEN 'White_Hunters/Anonymous claimed a DDoS attack against SAREN. Public notes already distinguish this from later SAREN data-leak reporting; no independent report confirms SAREN outage or DDoS impact for 2024-08-19.'
		WHEN 'IUeoBfj5zimDjHx88totF' THEN 'White_Hunters/Anonymous claimed a DDoS attack against NIC.ve. Broader #OpVenezuela reporting exists, but no independent source found names NIC.ve as a confirmed outage target for 2024-08-18.'
		WHEN '-bLXoTByx_gaHGBqBLvL-' THEN 'IlasanKurosaki/Anonymous claimed a DDoS attack against Instituto Nacional de Hipodromos. No independent outage report, victim statement, technical telemetry, data exposure, or durable operational impact was found for this target/date.'
		WHEN 'KNAmlMPZuHYksRZgotsCg' THEN 'Wond3rGhost/GhostSec claimed a DDoS attack against MINEC. No independent outage report, victim statement, technical telemetry, data exposure, or durable operational impact was found for this target/date.'
		WHEN 'l9deo1Sf7m8ljyQ4EThxy' THEN 'Wond3rGhost/GhostSec claimed a DDoS attack against Prensa Presidencial. No independent outage report, victim statement, technical telemetry, data exposure, or durable operational impact was found for this target/date.'
		ELSE impact_description
	END,
	updated_at = now()
WHERE incident_id IN (
	'559BhbLZt_nMSVYGLDlMs',
	'yc5pXXP_fzHUz_L-gWMoZ',
	'uiFaHtrkgPxXBq-hKf0Cf',
	'GnyVTR6fkOJCKE2zgnFtE',
	'IUeoBfj5zimDjHx88totF',
	'-bLXoTByx_gaHGBqBLvL-',
	'KNAmlMPZuHYksRZgotsCg',
	'l9deo1Sf7m8ljyQ4EThxy'
);

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'unknown',
	information_impact = 'none',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Target-specific impact is not independently confirmed; evidence is an actor social-media DDoS claim, with broader campaign context not sufficient to validate this row.',
	updated_at = now()
WHERE incident_id IN (
	'559BhbLZt_nMSVYGLDlMs',
	'yc5pXXP_fzHUz_L-gWMoZ',
	'uiFaHtrkgPxXBq-hKf0Cf',
	'GnyVTR6fkOJCKE2zgnFtE',
	'IUeoBfj5zimDjHx88totF',
	'-bLXoTByx_gaHGBqBLvL-',
	'KNAmlMPZuHYksRZgotsCg',
	'l9deo1Sf7m8ljyQ4EThxy'
);

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id IN (
	'559BhbLZt_nMSVYGLDlMs',
	'yc5pXXP_fzHUz_L-gWMoZ',
	'uiFaHtrkgPxXBq-hKf0Cf',
	'GnyVTR6fkOJCKE2zgnFtE',
	'IUeoBfj5zimDjHx88totF',
	'-bLXoTByx_gaHGBqBLvL-',
	'KNAmlMPZuHYksRZgotsCg',
	'l9deo1Sf7m8ljyQ4EThxy'
);

UPDATE incident_evidence_sources
SET
	confidence_level = CASE WHEN id = '9P3SaArrQBp2Ai9qUug0q' THEN 'medium'::confidence_level ELSE 'low'::confidence_level END,
	uncertainty_explanation = CASE
		WHEN id = '9P3SaArrQBp2Ai9qUug0q' THEN 'Campaign-level Check Point analysis mentions party-data claims, but does not validate this specific PSUV defacement row.'
		ELSE COALESCE(uncertainty_explanation, 'Secondary campaign reporting; does not independently validate the specific PSUV defacement row.')
	END,
	updated_at = now()
WHERE incident_id = 'IVfFcoFxxwxCkZ9zYcpSj';

UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'unauthorised_modification_of_information',
	confidence_level = 'low',
	rationale = 'Public sources describe campaign-level Anonymous/GlorySec claims involving PSUV and possible party-data claims, but do not independently validate the specific psuv.org.ve defacement row.',
	source_id = 'owV-tv-Mqyg7vA_3b5gVT',
	updated_at = now()
WHERE incident_id = 'IVfFcoFxxwxCkZ9zYcpSj'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = NULL,
	exfiltration_confirmed = NULL,
	data_impacted = NULL,
	people_impacted = false,
	systems_impacted = true,
	confidentiality_impacted = NULL,
	integrity_impacted = true,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'Public sources support campaign-level claims involving PSUV and claimed party data, but they do not independently validate the specific psuv.org.ve defacement row or any confirmed data exfiltration. Treat impact as an alleged website integrity/defacement event.',
	updated_at = now()
WHERE incident_id = 'IVfFcoFxxwxCkZ9zYcpSj';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Website defacement/integrity impact is plausible from public reporting, but target-specific validation and data-exfiltration evidence are weak.',
	updated_at = now()
WHERE incident_id = 'IVfFcoFxxwxCkZ9zYcpSj';

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Alleged website defacement/web compromise; no independently validated vulnerability or access path was found.',
	confidence_level = 'low',
	source_id = 'owV-tv-Mqyg7vA_3b5gVT',
	updated_at = now()
WHERE incident_id = 'IVfFcoFxxwxCkZ9zYcpSj'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'owV-tv-Mqyg7vA_3b5gVT',
	attribution_confidence = 'low',
	attribution_basis = 'media_report',
	updated_at = now()
WHERE incident_id = 'IVfFcoFxxwxCkZ9zYcpSj';

UPDATE incident_evidence_sources
SET
	confidence_level = 'low',
	uncertainty_explanation = 'Single actor social-media claim; no independent source confirms Hidrolara data exposure, exposed fields, source system, or utility-service impact.',
	updated_at = now()
WHERE id = 'ykRmQjXDkTujgdH-vP5gP';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	people_impacted = NULL,
	confidentiality_impacted = true,
	systems_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'Wond3rGhost/ColHackers claimed a data exposure involving Hidrolara. No victim statement, independent validation, exposed-field list, affected count, or water-service disruption was found.',
	updated_at = now()
WHERE incident_id = '9OtgrDQnDGzYjLhDpNVZN';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Hidrolara is a critical utility, but the record is supported only by an actor social-media data-exposure claim and no service disruption is confirmed.',
	updated_at = now()
WHERE incident_id = '9OtgrDQnDGzYjLhDpNVZN';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established; evidence is an actor social-media data-exposure claim.',
	confidence_level = 'low',
	source_id = 'ykRmQjXDkTujgdH-vP5gP',
	updated_at = now()
WHERE incident_id = '9OtgrDQnDGzYjLhDpNVZN'
	AND is_primary = true;

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = '9OtgrDQnDGzYjLhDpNVZN';

WITH touched_incidents(id) AS (
	VALUES
		('559BhbLZt_nMSVYGLDlMs'),
		('yc5pXXP_fzHUz_L-gWMoZ'),
		('IVfFcoFxxwxCkZ9zYcpSj'),
		('uiFaHtrkgPxXBq-hKf0Cf'),
		('GnyVTR6fkOJCKE2zgnFtE'),
		('IUeoBfj5zimDjHx88totF'),
		('-bLXoTByx_gaHGBqBLvL-'),
		('9OtgrDQnDGzYjLhDpNVZN'),
		('KNAmlMPZuHYksRZgotsCg'),
		('l9deo1Sf7m8ljyQ4EThxy')
)
DELETE FROM record_translations rt
WHERE (rt.record_type = 'incident' AND rt.record_id IN (SELECT id FROM touched_incidents))
	OR (rt.record_type IN ('incident_impact', 'incident_severity_assessment', 'incident_verification') AND rt.record_id IN (SELECT id FROM touched_incidents))
	OR (rt.record_type = 'incident_classification' AND rt.record_id IN (SELECT id FROM incident_classifications WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_vector' AND rt.record_id IN (SELECT id FROM incident_vectors WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_evidence_source' AND rt.record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_attacker' AND rt.record_id IN (SELECT incident_id || ':' || attacker_id FROM incident_attackers WHERE incident_id IN (SELECT id FROM touched_incidents)))
	OR (rt.record_type = 'incident_victim' AND rt.record_id IN (SELECT incident_id || ':' || victim_id FROM incident_victims WHERE incident_id IN (SELECT id FROM touched_incidents)));

COMMIT;
