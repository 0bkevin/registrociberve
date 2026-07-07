BEGIN;

-- Manual audit batch 015.
-- Scope: incidents in .tmp/manual-incident-audit/batch-015.json.
-- Campaign-level #OpVenezuela reporting is kept as context unless it names the
-- specific victim and impact type.

UPDATE incidents
SET
	verification_status = 'unverified',
	updated_at = now()
WHERE id IN (
	'h5WDJHHBBnm67pkYOUoEW',
	'eDQ0jmgiW87yQIRqXqeRx',
	'-4-TxxGJejKYA34DiKXSu',
	'ItKOkD4lOVEbH6puUooMj'
);

UPDATE incident_evidence_sources
SET
	confidence_level = 'low',
	uncertainty_explanation = 'Actor/social or weak monitoring source; supports a public claim, not target-specific outage validation or service impact.',
	updated_at = now()
WHERE id IN (
	'uOlgfCTb9RK2PkYsq4Qlr',
	'rfe08gmzrJhywF1yAqpaq',
	'6raVhl2lM7dI5jD1olOcu',
	'ET6z5wWHPjx5svvIXI3sP'
);

UPDATE incident_evidence_sources
SET
	evidence_purpose = 'context',
	confidence_level = 'low',
	uncertainty_explanation = 'Hackmanac source is dated January 2025 and does not directly validate this August 2024 SEDATEZ DDoS claim.',
	updated_at = now()
WHERE id = 'Vz-iIDvzEY4iplIYEhkgD';

UPDATE incident_evidence_sources
SET
	evidence_purpose = 'context',
	confidence_level = 'medium',
	uncertainty_explanation = 'Campaign-level #OpVenezuela analysis; does not name Digitel as a confirmed DDoS victim for this specific date.',
	updated_at = now()
WHERE id = 'z0aTGv9fdFXZ0YzNVyDp4';

UPDATE incident_classifications
SET
	confidence_level = 'low',
	rationale = 'Available evidence is an actor-controlled DDoS claim for the named target. No victim statement, independent outage report, or technical telemetry was found for this specific target/date.',
	updated_at = now()
WHERE incident_id IN ('h5WDJHHBBnm67pkYOUoEW', 'eDQ0jmgiW87yQIRqXqeRx', '-4-TxxGJejKYA34DiKXSu')
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Claimed DDoS activity; no independent technical validation found for this specific target/date.',
	confidence_level = 'low',
	updated_at = now()
WHERE incident_id IN ('h5WDJHHBBnm67pkYOUoEW', 'eDQ0jmgiW87yQIRqXqeRx', '-4-TxxGJejKYA34DiKXSu')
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
		WHEN 'h5WDJHHBBnm67pkYOUoEW' THEN 'Wond3rGhost/GhostSec claimed a DDoS attack against SEDATEZ. VenariX weakly repeats the claim, while the Hackmanac source is from January 2025 and is not target/date-specific. No independent outage report, victim statement, or technical telemetry was found for 2024-08-18.'
		WHEN 'eDQ0jmgiW87yQIRqXqeRx' THEN 'White_Hunters/Anonymous claimed a DDoS attack against Digitel. Check Point supports the broader #OpVenezuela DDoS campaign but does not name Digitel as a confirmed target for this date. No independent outage report, victim statement, or telemetry was found.'
		WHEN '-4-TxxGJejKYA34DiKXSu' THEN 'W0nd3rGhost claimed a DDoS attack against Loteria de Caracas. No independent outage report, victim statement, technical telemetry, data exposure, or durable operational impact was found for this specific target/date.'
		ELSE impact_description
	END,
	updated_at = now()
WHERE incident_id IN ('h5WDJHHBBnm67pkYOUoEW', 'eDQ0jmgiW87yQIRqXqeRx', '-4-TxxGJejKYA34DiKXSu');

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
	rationale = 'Target-specific DDoS impact is not independently confirmed; evidence is an actor claim or weak repost plus broad campaign context.',
	updated_at = now()
WHERE incident_id IN ('h5WDJHHBBnm67pkYOUoEW', 'eDQ0jmgiW87yQIRqXqeRx', '-4-TxxGJejKYA34DiKXSu');

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id IN ('h5WDJHHBBnm67pkYOUoEW', 'eDQ0jmgiW87yQIRqXqeRx', '-4-TxxGJejKYA34DiKXSu');

UPDATE incident_evidence_sources
SET
	evidence_purpose = 'context',
	confidence_level = 'medium',
	uncertainty_explanation = 'Check Point supports the broader #OpVenezuela campaign; it does not name UBA/secretariauba.net.ve as a confirmed victim.',
	updated_at = now()
WHERE id = '9azUfvjchqApsA3seZ6bC';

UPDATE incident_classifications
SET
	category = 'intrusion_attempts',
	subcategory = 'credential_compromise_claim',
	confidence_level = 'low',
	rationale = 'AnonymousVene10 claimed exposed access to secretariauba.net.ve/UBA. The public evidence does not validate the credential, intrusion, data access, or source system compromise.',
	source_id = 'lK2jsqKvDkcvb90cSXHW0',
	updated_at = now()
WHERE incident_id = '5Ep37g35MsaL7DZvaKYZr'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Claimed web/portal access exposure; credential validity and intrusion were not publicly validated.',
	confidence_level = 'low',
	source_id = 'lK2jsqKvDkcvb90cSXHW0',
	updated_at = now()
WHERE incident_id = '5Ep37g35MsaL7DZvaKYZr'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	data_impacted = NULL,
	people_impacted = NULL,
	confidentiality_impacted = NULL,
	systems_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '["portal_access_claimed", "credentials_claimed"]'::jsonb,
	impact_description = 'AnonymousVene10 claimed exposed access to secretariauba.net.ve/UBA. No official UBA statement, credential validation, independent technical report, data access proof, or service impact was found.',
	updated_at = now()
WHERE incident_id = '5Ep37g35MsaL7DZvaKYZr';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'unknown',
	information_impact = 'credentials',
	recoverability = 'unknown',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'Potential portal credential exposure is unvalidated and limited to an actor social-media claim.',
	updated_at = now()
WHERE incident_id = '5Ep37g35MsaL7DZvaKYZr';

UPDATE incident_attackers
SET
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = '5Ep37g35MsaL7DZvaKYZr';

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	systems_impacted = true,
	integrity_impacted = false,
	availability_impacted = true,
	service_disrupted = true,
	service_availability_impacted = true,
	impact_description = 'Koeyu Digital and Noti Veraz report BCV among Venezuelan institutions affected by the August 2024 DDoS-heavy cyberattack wave. The supported impact is temporary website availability disruption; no data exposure or material financial loss is confirmed.',
	updated_at = now()
WHERE incident_id = '7jYdB8McRD6ph_fz_jilY';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'organization',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'Public reporting names BCV in the DDoS campaign, but impact is limited to web availability and no data compromise or payment-system disruption is confirmed.',
	updated_at = now()
WHERE incident_id = '7jYdB8McRD6ph_fz_jilY';

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'DDoS activity reported during the August 2024 #OpVenezuela cyberattack wave.',
	confidence_level = 'medium',
	source_id = 'f25M7sxrivQm93iJshZ99',
	updated_at = now()
WHERE incident_id = '7jYdB8McRD6ph_fz_jilY'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'f25M7sxrivQm93iJshZ99',
	attribution_confidence = 'medium',
	attribution_basis = 'media_report',
	updated_at = now()
WHERE incident_id = '7jYdB8McRD6ph_fz_jilY';

UPDATE incident_evidence_sources
SET
	published_at = '2024-08-17',
	confidence_level = 'low',
	uncertainty_explanation = 'Single actor social-media claim; no independent source confirms Loteria de Caracas outage or DDoS impact for this specific date.',
	updated_at = now()
WHERE id = 'ET6z5wWHPjx5svvIXI3sP';

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = false,
	people_impacted = false,
	confidentiality_impacted = false,
	systems_impacted = true,
	integrity_impacted = false,
	availability_impacted = true,
	service_disrupted = true,
	service_availability_impacted = true,
	impact_description = 'White_Hunters/Anonymous and public reporting describe BANFANB as part of the August 2024 DDoS campaign against Venezuelan state-linked targets. The supported impact is temporary website availability disruption; no data exposure or banking-system compromise is confirmed.',
	updated_at = now()
WHERE incident_id = 'VNvbd-yqaglj6w9jKrcrN';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'BANFANB is a state-owned bank and public reports mention it in the DDoS campaign, but no core banking disruption or data compromise is confirmed.',
	updated_at = now()
WHERE incident_id = 'VNvbd-yqaglj6w9jKrcrN';

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'DDoS activity reported/claimed during the August 2024 #OpVenezuela cyberattack wave.',
	confidence_level = 'medium',
	source_id = 'nTmNwCGIDMZVLkVR-9XM9',
	updated_at = now()
WHERE incident_id = 'VNvbd-yqaglj6w9jKrcrN'
	AND is_primary = true;

UPDATE incident_attackers
SET
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = 'VNvbd-yqaglj6w9jKrcrN';

UPDATE incident_classifications
SET
	category = 'intrusions',
	subcategory = 'privileged_account_compromise',
	confidence_level = 'medium',
	rationale = 'Multiple media reports describe Cyber Hunters/Anonymous claiming control or unauthorized access to Venezuelan national intelligence/SEBIN systems. No official or forensic validation confirms the access or leaked data.',
	source_id = 'AWZk6dRBTsfzlQUkPrNfO',
	updated_at = now()
WHERE incident_id = 'YkOLVXE64yOarrtO_HMfE'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	people_impacted = NULL,
	confidentiality_impacted = true,
	systems_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_data_types = '["intelligence_records_claimed", "informant_data_claimed", "sensitive_government_data_claimed"]'::jsonb,
	impact_description = 'Publimetro, Diario de Yucatan and Check Point report Cyber Hunters/Anonymous claims of control or unauthorized access involving SEBIN/national intelligence and threatened data exposure. No official statement or independent forensic validation confirms the claimed access, data authenticity, or scope.',
	updated_at = now()
WHERE incident_id = 'YkOLVXE64yOarrtO_HMfE';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'If authentic, the SEBIN claim would involve highly sensitive intelligence data. Public evidence supports a widely reported actor claim, not official or forensic confirmation.',
	updated_at = now()
WHERE incident_id = 'YkOLVXE64yOarrtO_HMfE';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Claimed unauthorized access; public reporting does not establish the initial access vector.',
	confidence_level = 'low',
	source_id = 'AWZk6dRBTsfzlQUkPrNfO',
	updated_at = now()
WHERE incident_id = 'YkOLVXE64yOarrtO_HMfE'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'AWZk6dRBTsfzlQUkPrNfO',
	attribution_confidence = 'medium',
	attribution_basis = 'media_report',
	updated_at = now()
WHERE incident_id = 'YkOLVXE64yOarrtO_HMfE';

UPDATE incident_classifications
SET
	confidence_level = 'low',
	rationale = 'Campaign-level sources mention CICPC as a target, but do not validate the specific intranet.cicpc.gob.ve data-leak claim or the 2024-08-17 date.',
	source_id = '7BzSEWoM8mGPykCQDvnhk',
	updated_at = now()
WHERE incident_id = 'ItKOkD4lOVEbH6puUooMj'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = NULL,
	exfiltration_confirmed = NULL,
	data_impacted = NULL,
	people_impacted = NULL,
	confidentiality_impacted = NULL,
	systems_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'Public sources provide campaign-level reporting naming CICPC as a target, but they do not independently validate the specific intranet.cicpc.gob.ve data-leak claim, exposed fields, affected people, or the 2024-08-17 date.',
	updated_at = now()
WHERE incident_id = 'ItKOkD4lOVEbH6puUooMj';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'CICPC is a critical law-enforcement body, but this specific data-leak row is not independently validated beyond campaign-level reporting.',
	updated_at = now()
WHERE incident_id = 'ItKOkD4lOVEbH6puUooMj';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'No initial access vector identified; sources are campaign-level reporting, not technical validation for the specific intranet claim.',
	confidence_level = 'low',
	source_id = '7BzSEWoM8mGPykCQDvnhk',
	updated_at = now()
WHERE incident_id = 'ItKOkD4lOVEbH6puUooMj'
	AND is_primary = true;

UPDATE incident_date_summaries
SET
	attacker_claimed_at = '2024-08-05',
	publicly_reported_at = '2024-08-05',
	primary_timeline_date = '2024-08-05',
	updated_at = now()
WHERE incident_id = '38mBgBtIPdLiMlBsVbFBR';

UPDATE incident_evidence_sources
SET
	published_at = '2024-08-05',
	uncertainty_explanation = 'The X post date is 2024-08-05 UTC; it supports an AMB/FANB-related claim but not the previously stored 2024-08-17 date.',
	updated_at = now()
WHERE id = 'C6-lchBMKZrAGwti4Aqch';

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
	exposed_data_types = '["military_or_air_force_data_claimed", "intelligence_data_claimed"]'::jsonb,
	impact_description = 'Sources support an early-August 2024 AMB/FANB-related claim and media reporting about alleged Venezuelan intelligence/air-force/army data exposure. They do not support the previous 2024-08-17 date, and no official statement or forensic validation confirms the dataset.',
	updated_at = now()
WHERE incident_id = '38mBgBtIPdLiMlBsVbFBR';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'Military aviation/intelligence data would be highly sensitive if authentic, but evidence remains public reporting of actor claims without official or forensic validation.',
	updated_at = now()
WHERE incident_id = '38mBgBtIPdLiMlBsVbFBR';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'No initial access vector identified; sources describe claimed leak/compromise but not the access method.',
	confidence_level = 'low',
	source_id = 'C6-lchBMKZrAGwti4Aqch',
	updated_at = now()
WHERE incident_id = '38mBgBtIPdLiMlBsVbFBR'
	AND is_primary = true;

WITH touched_incidents(id) AS (
	VALUES
		('h5WDJHHBBnm67pkYOUoEW'),
		('eDQ0jmgiW87yQIRqXqeRx'),
		('5Ep37g35MsaL7DZvaKYZr'),
		('7jYdB8McRD6ph_fz_jilY'),
		('-4-TxxGJejKYA34DiKXSu'),
		('VNvbd-yqaglj6w9jKrcrN'),
		('YkOLVXE64yOarrtO_HMfE'),
		('ItKOkD4lOVEbH6puUooMj'),
		('38mBgBtIPdLiMlBsVbFBR')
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
