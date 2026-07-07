BEGIN;

-- Batch ad audit, pass 001.
-- Evidence reviewed:
-- - 0.zone INTT report confirms a Jan. 16, 2026 claim involving 500GB and identity/medical/license fields.
-- - 0.zone CICPC report confirms a malconguerra2 claim involving 22,618,000 records and personal fields.
-- - DarkForums indexed forum listing and HackerAlert search result confirm UNES 1TB malconguerra2 claim threads.
-- - CriptoNoticias/Protos/American Banker/DiarioBitcoin confirm Kontigo cybertheft, user impact and later reimbursement.
-- - ESMOL/Branton/FEI notices confirm a global France Education International GAEL incident but do not establish a Venezuela-specific incident.

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	confidentiality_impacted = true,
	data_impacted = true,
	people_impacted = true,
	systems_impacted = true,
	exposed_data_types = '["student records", "diplomas", "curricula vitae", "internal backups"]'::jsonb,
	impact_description = 'El reclamo publico atribuido a malconguerra2 describe una exposicion de aproximadamente 1 TB asociada a UNES, con registros de estudiantes, diplomas, curricula vitae y respaldos internos. No hay confirmacion oficial o forense independiente; se conserva como reclamo de filtracion parcialmente verificado.',
	updated_at = now()
WHERE incident_id = 'ej9E2UltcECjRGdlqq_mW';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'Public indexed actor-claim/forum-monitoring evidence supports a large UNES data-exposure claim, but no official confirmation or independent forensic validation was found.',
	updated_at = now()
WHERE incident_id = 'ej9E2UltcECjRGdlqq_mW';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	confidentiality_impacted = true,
	data_impacted = true,
	people_impacted = true,
	systems_impacted = true,
	exposed_data_types = '["names", "gender", "phone numbers", "photographs"]'::jsonb,
	impact_description = '0.zone reporta un reclamo de malconguerra2 sobre una filtracion del CICPC con 22.618.000 registros y campos como nombre, sexo y telefono, ademas de una carpeta de fotografias. La fuente reproduce inteligencia de dark web y no confirma de forma independiente la veracidad del conjunto.',
	updated_at = now()
WHERE incident_id = '3sqsQ-94sXGTy_n3wg0Vh';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = '0.zone documents a malconguerra2 claim for 22,618,000 CICPC records. The scale and law-enforcement context justify high severity, while confidence remains medium because the source frames it as monitored dark-web intelligence.',
	updated_at = now()
WHERE incident_id = '3sqsQ-94sXGTy_n3wg0Vh';

UPDATE incident_attackers
SET
	claim_source_id = 'fTySTey_c7niZ8rHtLU9J',
	attribution_basis = 'media_report',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = '3sqsQ-94sXGTy_n3wg0Vh'
	AND attacker_id = 'eqjBezLkdMfDpUyTHdOXv';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	confidentiality_impacted = true,
	data_impacted = true,
	people_impacted = true,
	systems_impacted = true,
	exposed_data_types = '["identity documents", "dates of birth", "license issue dates", "license expiry dates", "document types", "verification codes", "emergency contacts", "medical information", "blood type"]'::jsonb,
	impact_description = '0.zone reporta que el reclamo sobre INTT involucra 500 GB y campos sensibles como nombres, informacion de identidad, fechas de nacimiento, datos de licencias, contactos de emergencia, informacion medica y tipo de sangre. No hay confirmacion oficial; se conserva como reclamo de filtracion parcialmente verificado.',
	updated_at = now()
WHERE incident_id = 'Sn0Bjgf3qBb0yHMdJUQSi';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'sensitive_personal_data',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = '0.zone corroborates the INTT claim and lists identity, license and medical fields. Severity is high due to the sensitivity and national public-service context; confidence remains medium because the public evidence is actor-claim/reporting based.',
	updated_at = now()
WHERE incident_id = 'Sn0Bjgf3qBb0yHMdJUQSi';

UPDATE incident_classifications
SET
	category = 'fraud',
	subcategory = 'unauthorised_financial_transaction',
	confidence_level = 'high',
	rationale = 'Reclassified after source audit: public reporting describes unauthorized draining of user USDC balances, not a data leak.',
	updated_at = now()
WHERE incident_id = 'NhPBnh7eLqkha_YNxgh1j'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = false,
	people_impacted = true,
	systems_impacted = true,
	money_impacted = true,
	service_availability_impacted = true,
	impact_description = 'Fuentes publicas reportan que atacantes sustrajeron 340.905,28 USDC de 1.005 usuarios de Kontigo. La empresa restituyo los fondos y aplico restricciones temporales de retiro como medida de seguridad. No se encontro evidencia publica de compromiso de datos personales.',
	updated_at = now()
WHERE incident_id = 'NhPBnh7eLqkha_YNxgh1j';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'regular',
	affected_scope = 'multiple_users',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Multiple public reports and company statements support a cybertheft affecting 1,005 users and 340,905.28 USDC, later reimbursed. This is financial and service-impacting, not a data-confidentiality incident.',
	updated_at = now()
WHERE incident_id = 'NhPBnh7eLqkha_YNxgh1j';

-- Remove a non-Venezuela-specific GAEL/DELF-DALF entry. The reviewed sources support a global FEI/GAEL incident, but not a Venezuela-specific victim or incident.
DELETE FROM record_translations
WHERE (record_type = 'incident' AND record_id = 'sjwDw2gZbtpRHkPpHzvTW')
	OR (record_type = 'incident_impact' AND record_id = 'sjwDw2gZbtpRHkPpHzvTW')
	OR (record_type = 'incident_verification' AND record_id = 'sjwDw2gZbtpRHkPpHzvTW')
	OR (record_type = 'incident_evidence_source' AND record_id IN ('NO3WM7sHP9MDd1ihn7fY_', 'qL12Zat0rzb-FwAAqT4R1'))
	OR (record_type = 'victim' AND record_id = 'victim-france-education-international-gael')
	OR (record_type = 'incident_victim' AND record_id = 'sjwDw2gZbtpRHkPpHzvTW:victim-france-education-international-gael');

DELETE FROM incidents
WHERE id = 'sjwDw2gZbtpRHkPpHzvTW';

DELETE FROM victims v
WHERE v.id = 'victim-france-education-international-gael'
	AND NOT EXISTS (
		SELECT 1
		FROM incident_victims iv
		WHERE iv.victim_id = v.id
	);

COMMIT;
