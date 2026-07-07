BEGIN;

-- Manual audit batch 038.
-- Scope: .tmp/manual-incident-audit/batch-038.json.

UPDATE incident_evidence_sources
SET
	publisher_name = 'IPYS Venezuela',
	title = 'Algoritmos del silencio / Reporte anual de Derechos Digitales 2023',
	source_category = 'official_statement',
	evidence_purpose = 'primary',
	confidence_level = 'medium',
	supported_claims = CASE incident_id
		WHEN 'portuguesa-al-dia-ddos-2023-ipys' THEN
			'["IPYS listed Portuguesa al Dia among portals that went offline after DoS/DDoS attacks during 2023", "The report does not provide a standalone incident date or duration", "No data exposure was reported"]'::jsonb
		ELSE
			'["IPYS listed the Sandy Aveledo portal among sites that went offline after DoS/DDoS attacks during 2023", "The report does not provide a standalone incident date or duration", "No data exposure was reported"]'::jsonb
	END,
	updated_at = now()
WHERE id IN (
	'audit-src-portuguesa-al-dia-ddos-2023-ipys-1',
	'audit-src-sandy-aveledo-ddos-2023-ipys-1'
);

UPDATE victims
SET
	criticality = 'important',
	public_service = false,
	updated_at = now()
WHERE id IN ('victim-portuguesa-al-dia', 'victim-sandy-aveledo');

UPDATE incident_victims
SET
	criticality = 'important',
	public_service = false,
	incident_victim_role = 'direct_victim',
	updated_at = now()
WHERE incident_id IN ('portuguesa-al-dia-ddos-2023-ipys', 'sandy-aveledo-ddos-2023-ipys');

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'distributed_denial_of_service',
	confidence_level = 'medium',
	rationale = CASE incident_id
		WHEN 'portuguesa-al-dia-ddos-2023-ipys' THEN 'IPYS annual reporting lists Portuguesa al Dia as offline after a DoS/DDoS attack in 2023, but no standalone public alert with exact date or duration was found.'
		ELSE 'IPYS annual reporting lists the Sandy Aveledo portal as offline after a DoS/DDoS attack in 2023, but no standalone public alert with exact date or duration was found.'
	END,
	source_id = CASE incident_id
		WHEN 'portuguesa-al-dia-ddos-2023-ipys' THEN 'audit-src-portuguesa-al-dia-ddos-2023-ipys-1'
		ELSE 'audit-src-sandy-aveledo-ddos-2023-ipys-1'
	END,
	updated_at = now()
WHERE incident_id IN ('portuguesa-al-dia-ddos-2023-ipys', 'sandy-aveledo-ddos-2023-ipys') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'DoS/DDoS attack reported by IPYS annual digital-rights reporting; exact attack traffic details, date, and duration are not public.',
	confidence_level = 'medium',
	source_id = CASE incident_id
		WHEN 'portuguesa-al-dia-ddos-2023-ipys' THEN 'audit-src-portuguesa-al-dia-ddos-2023-ipys-1'
		ELSE 'audit-src-sandy-aveledo-ddos-2023-ipys-1'
	END,
	updated_at = now()
WHERE incident_id IN ('portuguesa-al-dia-ddos-2023-ipys', 'sandy-aveledo-ddos-2023-ipys') AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = false,
	availability_impacted = true,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = false,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = CASE incident_id
		WHEN 'portuguesa-al-dia-ddos-2023-ipys' THEN '["public_website", "news_portal"]'::jsonb
		ELSE '["public_website", "journalist_news_portal"]'::jsonb
	END,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'portuguesa-al-dia-ddos-2023-ipys' THEN 'IPYS annual reporting says Portuguesa al Dia was offline after a DoS/DDoS attack during 2023. No exact date, duration, data exposure, or broader system compromise was found in standalone public sources.'
		ELSE 'IPYS annual reporting says the Sandy Aveledo portal was offline after a DoS/DDoS attack during 2023. No exact date, duration, data exposure, or broader system compromise was found in standalone public sources.'
	END,
	updated_at = now()
WHERE incident_id IN ('portuguesa-al-dia-ddos-2023-ipys', 'sandy-aveledo-ddos-2023-ipys');

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'denial_non_critical',
	information_impact = 'none',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Single-site media availability impact reported in an annual IPYS report, without public date, duration, data exposure, or critical-service impact.',
	updated_at = now()
WHERE incident_id IN ('portuguesa-al-dia-ddos-2023-ipys', 'sandy-aveledo-ddos-2023-ipys');

UPDATE incident_attackers
SET
	attribution_confidence = 'unknown',
	attribution_basis = NULL,
	claim_source_id = NULL,
	updated_at = now()
WHERE incident_id IN ('portuguesa-al-dia-ddos-2023-ipys', 'sandy-aveledo-ddos-2023-ipys');

COMMIT;
