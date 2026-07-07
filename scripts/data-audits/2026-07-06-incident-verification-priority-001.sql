BEGIN;

-- Priority source-verification corrections from the July 6, 2026 incident audit.
-- Evidence reviewed:
-- - NICALEAKS/Granma-derived reporting and Agaton mirror mention La Iguana TV as affected in an August 2024 DDoS-heavy cyberattack wave, but do not directly support an actor-specific Anonymous claim against that outlet.
-- - ZONE.CI documents miyako's sale claim for FortiOS Admin+CLI access to an unnamed Venezuelan bank; this is an unauthorized-access claim, not a confirmed data leak.
-- - Public search/indexed content and Wayback metadata support the Urbavia/GlorySec defacement marker; no exfiltration or lasting outage is supported.

UPDATE incidents
SET
	title = 'Fuentes públicas reportan ataque DDoS contra La Iguana TV durante la ola de ciberataques de agosto de 2024',
	description = 'En agosto de 2024, fuentes publicas reportaron que La Iguana TV fue afectada dentro de una ola de ciberataques en Venezuela donde predominaban ataques de denegacion de servicio. La evidencia disponible menciona a La Iguana TV como medio afectado, pero no permite sostener publicamente un reclamo especifico de Anonymous contra ese objetivo ni confirmar intrusion, exfiltracion o modificacion de sistemas.',
	updated_at = now()
WHERE id = 'YSgFEhfY81-uC4lXb1QyO';

DELETE FROM incident_attackers
WHERE incident_id = 'YSgFEhfY81-uC4lXb1QyO'
	AND attacker_id = 'Y6U2rKAq9xx95wyOVClM8';

UPDATE victims
SET
	criticality = 'important',
	public_service = false,
	updated_at = now()
WHERE id = 'LJdBnDJCcgB1mpUfINiJL';

UPDATE incident_victims
SET
	criticality = 'important',
	public_service = false,
	updated_at = now()
WHERE incident_id = 'YSgFEhfY81-uC4lXb1QyO'
	AND victim_id = 'LJdBnDJCcgB1mpUfINiJL';

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	confidentiality_impacted = false,
	integrity_impacted = false,
	availability_impacted = true,
	data_impacted = false,
	people_impacted = false,
	systems_impacted = true,
	money_impacted = false,
	service_availability_impacted = true,
	impact_description = 'Fuentes publicas mencionan a La Iguana TV dentro de una ola de ataques de denegacion de servicio. No se encontro evidencia publica de exfiltracion, intrusion, modificacion de sistemas ni datos personales comprometidos para este objetivo especifico.',
	updated_at = now()
WHERE incident_id = 'YSgFEhfY81-uC4lXb1QyO';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Public reporting supports La Iguana TV being affected during a DDoS-heavy cyberattack wave, but does not establish a critical public-service interruption, data exposure, or actor-specific compromise.',
	updated_at = now()
WHERE incident_id = 'YSgFEhfY81-uC4lXb1QyO';

UPDATE incident_evidence_sources
SET
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["victim_name", "ddos_wave_context", "affected_media_outlet"]'::jsonb,
	uncertainty_explanation = 'La fuente menciona a La Iguana TV dentro de una ola de ciberataques y denegacion de servicio, pero no atribuye de forma directa un ataque especifico de Anonymous contra este objetivo.',
	relevance_explanation = 'Corrobora que La Iguana TV fue mencionada entre medios afectados por la ola de ciberataques de agosto de 2024; se usa solo para alcance y tipo general de afectacion.',
	updated_at = now()
WHERE id IN ('d_mGULSVMbFD24827lahQ', 'RrB5drGaalto31O3N5veP');

UPDATE incident_classifications
SET
	category = 'intrusions',
	subcategory = 'privileged_account_compromise',
	confidence_level = 'low',
	rationale = 'ZONE.CI documents an actor claim offering FortiOS Admin+CLI access to an unnamed Venezuelan bank. The public evidence supports an unauthorized privileged-access sale claim, not a confirmed data leak.',
	updated_at = now()
WHERE incident_id = 'cbICNMuWzPEeKup0ZPSvQ'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Claimed FortiOS/Fortinet edge-device administrative access; initial exploit path is not publicly confirmed.',
	confidence_level = 'low',
	source_id = 'ROyGBJ1VbBx51wM2jivDv',
	updated_at = now()
WHERE incident_id = 'cbICNMuWzPEeKup0ZPSvQ'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = false,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	data_impacted = false,
	people_impacted = false,
	systems_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	affected_system_types = '["firewall", "edge_network_device"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'La evidencia publica describe una venta de acceso FortiOS Admin+CLI a un banco venezolano no identificado. No confirma fuga de datos, transacciones no autorizadas, interrupcion operativa ni explotacion posterior.',
	updated_at = now()
WHERE incident_id = 'cbICNMuWzPEeKup0ZPSvQ';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'credentials',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'If authentic, claimed Admin+CLI access to a bank firewall is high-severity because it could enable privileged network access. Confidence remains low because the victim is unnamed and there is no victim confirmation or independent technical validation.',
	updated_at = now()
WHERE incident_id = 'cbICNMuWzPEeKup0ZPSvQ';

UPDATE incident_attackers
SET
	claim_source_id = 'ROyGBJ1VbBx51wM2jivDv',
	attribution_basis = 'media_report',
	attribution_confidence = 'low',
	updated_at = now()
WHERE incident_id = 'cbICNMuWzPEeKup0ZPSvQ'
	AND attacker_id = 'Dnt-VD1wPFliQgxbZsvbv';

UPDATE incident_evidence_sources
SET
	source_category = 'security_research',
	evidence_purpose = 'primary',
	confidence_level = 'medium',
	supported_claims = '["actor_claim", "unnamed_victim_sector", "claim_date", "privileged_firewall_access", "fortios_admin_cli", "unconfirmed_authenticity"]'::jsonb,
	uncertainty_explanation = 'ZONE.CI reports the dark-web claim but does not identify the bank or independently validate that the access was real or exploited.',
	relevance_explanation = 'Directly supports the existence and content of the miyako claim involving an unnamed Venezuelan bank and FortiOS Admin+CLI access.',
	updated_at = now()
WHERE id = 'ROyGBJ1VbBx51wM2jivDv';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss',
	recoverability = 'supplemented',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Publicly indexed/archive evidence supports a visible GlorySec marker on Urbavia, but no data exposure, financial loss, critical service impact, or sustained outage is publicly supported.',
	updated_at = now()
WHERE incident_id = 'QoTNQH-qD5yafVso8todO';

COMMIT;
