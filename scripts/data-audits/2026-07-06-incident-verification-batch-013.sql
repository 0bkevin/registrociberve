BEGIN;

-- Manual audit batch 013.
-- Scope: incidents in .tmp/manual-incident-audit/batch-013.json.
-- Most Anonymous/White_Hunters records in this batch are public claims only;
-- independent DDoS confirmation exists for the broader #OpVenezuela campaign,
-- but not for every named target/date.

UPDATE incident_evidence_sources
SET
	source_category = 'social_media',
	evidence_purpose = 'primary',
	confidence_level = 'low',
	uncertainty_explanation = 'Public repost/monitoring source; supports the existence of a rootkik claim, not breach authenticity, leaked-data validation, or victim impact.',
	updated_at = now()
WHERE id IN ('SXt5FMktt2gfSdPDXnQDA', 'NI9FIaJbsqJwOiwIiGEKX');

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
	impact_description = 'DarkEye/0.zone sources support a public rootkik claim against Districueros el Canguro C.A. No victim statement, validated dataset, affected-record count, specific exposed fields, or operational disruption was found.',
	updated_at = now()
WHERE incident_id = 'x6g47Hnsww7c61Fvzux1L';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'none',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'none',
	confidence_level = 'low',
	rationale = 'Only low-confidence monitoring/social sources support the claim. Data authenticity, scope and operational impact are not verified.',
	updated_at = now()
WHERE incident_id = 'x6g47Hnsww7c61Fvzux1L';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established; available evidence is limited to monitoring/social reposts of the actor claim.',
	confidence_level = 'low',
	source_id = 'NI9FIaJbsqJwOiwIiGEKX',
	updated_at = now()
WHERE incident_id = 'x6g47Hnsww7c61Fvzux1L'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'NI9FIaJbsqJwOiwIiGEKX',
	attribution_confidence = 'low',
	attribution_basis = 'actor_claim',
	updated_at = now()
WHERE incident_id = 'x6g47Hnsww7c61Fvzux1L';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Hackmanac and BreachSense support a LockBit/LockBit3 ransomware-leak listing for Miranda Produce / Alimentos Serimar. Public evidence does not confirm encryption, service outage, or data authenticity.',
	source_id = 'qTxJD0WnrZuMNdzC3-pmG',
	updated_at = now()
WHERE incident_id = 'GmGA6k4ecCgd-iqERNEr6'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	people_impacted = NULL,
	systems_impacted = false,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'Public trackers and Hackmanac support a LockBit 3.0 claim for Miranda Produce / Alimentos Serimar (Yolo). No official statement, validated leaked files, encryption evidence, or service disruption was found.',
	updated_at = now()
WHERE incident_id = 'GmGA6k4ecCgd-iqERNEr6';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'LockBit tracker evidence supports a ransomware/leak-site claim against a private food-sector organization, but no public source validates data authenticity or operational disruption.',
	updated_at = now()
WHERE incident_id = 'GmGA6k4ecCgd-iqERNEr6';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established by public sources; evidence is a LockBit leak-site/tracker claim.',
	confidence_level = 'low',
	source_id = 'qTxJD0WnrZuMNdzC3-pmG',
	updated_at = now()
WHERE incident_id = 'GmGA6k4ecCgd-iqERNEr6'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'qTxJD0WnrZuMNdzC3-pmG',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'lockbit',
	observed_variant = '3.0',
	updated_at = now()
WHERE incident_id = 'GmGA6k4ecCgd-iqERNEr6';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://hackmanac.com/news/hack-tuesday-week-30-oct-05-nov-2024',
	missing_evidence_items = '["Official Miranda Produce / Alimentos Serimar statement", "Independent validation of leaked files", "Evidence of encryption or service disruption", "Initial access vector"]'::jsonb,
	conflicting_evidence_items = '[]'::jsonb,
	updated_at = now()
WHERE incident_id = 'GmGA6k4ecCgd-iqERNEr6';

UPDATE incident_evidence_sources
SET
	confidence_level = 'medium',
	uncertainty_explanation = 'Direct social-media actor claim; supports the claim text/date, not dataset authenticity, compromise path, or victim impact.',
	updated_at = now()
WHERE id = 'se9Gb7kBdICvlO23fiPqD';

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
	impact_description = 'The available public evidence is a yefrey_so social-media claim against MINCYT. No official statement, validated leaked data, exposed-field list, affected count, or service disruption was found.',
	updated_at = now()
WHERE incident_id = 'iiwunlOOwoRd-OiN89pXM';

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
	rationale = 'Potential government data exposure would be material if authentic, but current public evidence is only a social-media actor claim.',
	updated_at = now()
WHERE incident_id = 'iiwunlOOwoRd-OiN89pXM';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'No initial access vector identified in public sources; evidence is a social-media actor claim.',
	confidence_level = 'low',
	source_id = 'se9Gb7kBdICvlO23fiPqD',
	updated_at = now()
WHERE incident_id = 'iiwunlOOwoRd-OiN89pXM'
	AND is_primary = true;

UPDATE incident_evidence_sources
SET
	confidence_level = 'medium',
	uncertainty_explanation = 'Direct Anonymous Venezuela claim/mirror; supports the public claim but does not validate exfiltration, exposed fields, or operational impact.',
	updated_at = now()
WHERE incident_id = '0tlBPLgtSrY4b5oMNZAqK';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	data_impacted = true,
	people_impacted = NULL,
	confidentiality_impacted = true,
	systems_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'Anonymous Venezuela claimed exposure related to the Aviacion Militar Bolivariana. Public sources found for this record support the claim and screenshots/mirrors only; no official statement, validated dataset, exposed-field inventory, affected count, or operational disruption was found.',
	updated_at = now()
WHERE incident_id = '0tlBPLgtSrY4b5oMNZAqK';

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
	rationale = 'Military aviation data would be highly sensitive if authentic, but available evidence supports only an unvalidated Anonymous claim.',
	updated_at = now()
WHERE incident_id = '0tlBPLgtSrY4b5oMNZAqK';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Ransomware.live, Hackmanac, ccinfo and BreachSense support a LockBit 3.0 ransomware-leak listing for Granja Alconca/alconca.com.ve. Public evidence does not confirm encryption, outage, or data authenticity.',
	source_id = 'FoP-Mumse72PBo5WP00xi',
	updated_at = now()
WHERE incident_id = '8rjZaXN-JdXtSEG_Kd5jp'
	AND is_primary = true;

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
	impact_description = 'Public ransomware trackers list Granja Alconca/alconca.com.ve as a LockBit 3.0 victim around 2024-08-30. No official statement, validated leaked files, encryption evidence, or confirmed service outage was found.',
	updated_at = now()
WHERE incident_id = '8rjZaXN-JdXtSEG_Kd5jp';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Multiple trackers support a LockBit claim against a private food/animal-products company, but leaked-data authenticity and operational impact remain unconfirmed.',
	updated_at = now()
WHERE incident_id = '8rjZaXN-JdXtSEG_Kd5jp';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established; evidence is limited to LockBit leak-site/tracker listings.',
	confidence_level = 'low',
	source_id = 'FoP-Mumse72PBo5WP00xi',
	updated_at = now()
WHERE incident_id = '8rjZaXN-JdXtSEG_Kd5jp'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'FoP-Mumse72PBo5WP00xi',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'lockbit',
	observed_variant = '3.0',
	updated_at = now()
WHERE incident_id = '8rjZaXN-JdXtSEG_Kd5jp';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://ransomware.live/id/YWxjb25jYS5jb20udmVAbG9ja2JpdDM',
	missing_evidence_items = '["Official Granja Alconca statement", "Independent validation of leaked files", "Evidence of encryption or confirmed service outage", "Initial access vector"]'::jsonb,
	conflicting_evidence_items = '["The record description mentions post-incident site inaccessibility, but the reviewed public sources do not independently confirm outage duration or cause."]'::jsonb,
	updated_at = now()
WHERE incident_id = '8rjZaXN-JdXtSEG_Kd5jp';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = NULL,
	publicly_reported_at = '2024-08-01',
	primary_timeline_date = '2024-08-01',
	updated_at = now()
WHERE incident_id = 'ZERY3QpFnFaM1xKZ0gt0x';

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
	impact_description = 'CNN Chile and Check Point support the Presidency/presidencia.gob.ve being affected in the early-August 2024 #OpVenezuela DDoS campaign. Evidence confirms availability disruption for the campaign window, not data exfiltration and not the later 2024-08-29 actor-claim date previously stored.',
	updated_at = now()
WHERE incident_id = 'ZERY3QpFnFaM1xKZ0gt0x';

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
	rationale = 'Independent reporting supports a DDoS-related availability disruption of the Presidency website in the early-August #OpVenezuela campaign. No data compromise is alleged or confirmed for this record.',
	updated_at = now()
WHERE incident_id = 'ZERY3QpFnFaM1xKZ0gt0x';

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'DDoS activity reported during the early-August 2024 #OpVenezuela campaign.',
	confidence_level = 'medium',
	source_id = 'oQGHunudJ8g9BJWidP6FN',
	updated_at = now()
WHERE incident_id = 'ZERY3QpFnFaM1xKZ0gt0x'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'OQiUG-7Qmotfqi4d34vKx',
	attribution_confidence = 'medium',
	attribution_basis = 'researcher_assessment',
	updated_at = now()
WHERE incident_id = 'ZERY3QpFnFaM1xKZ0gt0x';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://www.cnnchile.com/mundo/el-masivo-ataque-anunciado-por-anonymous-contra-nicolas-maduro-sitios-oficiales-del-gobierno-de-venezuela-estan-caidos_20240801/',
	missing_evidence_items = '["Victim/official statement for this specific site", "Technical telemetry for the precise outage window", "Direct corroboration for the previously stored 2024-08-29 claim date"]'::jsonb,
	conflicting_evidence_items = '["The strongest public sources support the early-August #OpVenezuela outage, not a distinct 2024-08-29 Presidency incident."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'ZERY3QpFnFaM1xKZ0gt0x';

UPDATE incident_evidence_sources
SET
	confidence_level = CASE WHEN id = 'YlavszoS6J4Ne1ggCSsDP' THEN 'medium'::confidence_level ELSE 'low'::confidence_level END,
	uncertainty_explanation = 'Social-media/archive actor claim; supports the existence of a CANTV leak claim but not dataset authenticity, exposed fields, affected count, or service impact.',
	updated_at = now()
WHERE incident_id = 'ndyqDVosKyKbue15tMLH5';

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
	impact_description = 'White_Hunters/Anonymous sources claim a CANTV data leak. Reviewed public evidence supports the existence of the claim and archived post only; no CANTV statement, validated dataset, exposed-field list, affected count, or service disruption was found.',
	updated_at = now()
WHERE incident_id = 'ndyqDVosKyKbue15tMLH5';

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
	rationale = 'CANTV is an essential telecom provider, but this record is supported only by a social-media/archive leak claim with no validated dataset or service impact.',
	updated_at = now()
WHERE incident_id = 'ndyqDVosKyKbue15tMLH5';

UPDATE incident_evidence_sources
SET
	confidence_level = 'low',
	uncertainty_explanation = 'Single actor social-media claim; no independent source confirms Globovision outage or DDoS impact for this specific date.',
	updated_at = now()
WHERE id = 'h7ueXtM35AA4JUkSwuBmL';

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
	impact_description = 'AnonymousVene10 claimed a DDoS attack against Globovision. No independent outage report, victim statement, technical telemetry, data exposure, or durable operational impact was found for this specific target/date.',
	updated_at = now()
WHERE incident_id = 'KMOTtP5b7zIPSWQwOa2uP';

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
	rationale = 'Only an actor social-media DDoS claim was found for Globovision; specific outage or service impact is not independently confirmed.',
	updated_at = now()
WHERE incident_id = 'KMOTtP5b7zIPSWQwOa2uP';

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Claimed DDoS activity; no independent technical validation found for this target/date.',
	confidence_level = 'low',
	source_id = 'h7ueXtM35AA4JUkSwuBmL',
	updated_at = now()
WHERE incident_id = 'KMOTtP5b7zIPSWQwOa2uP'
	AND is_primary = true;

UPDATE incident_evidence_sources
SET
	confidence_level = CASE WHEN id = 'UxgKp_XLakCu5vw6VRMc7' THEN 'medium'::confidence_level ELSE 'low'::confidence_level END,
	uncertainty_explanation = 'Actor-hosted file/link and social-media claim; supports claimed publication, but not authenticity, completeness, source system, or exposed-field inventory.',
	updated_at = now()
WHERE incident_id = '3v6KbObMmFodn3p-T9gK8';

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
	impact_description = 'Anonymous sources claimed publication of data related to Caja de Ahorro del Ejercito Bolivariano through a MEGA link and social-media post. Public evidence supports the claim/publication link, but no victim statement, independent validation, field list, affected count, or service impact was found.',
	updated_at = now()
WHERE incident_id = '3v6KbObMmFodn3p-T9gK8';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'A military-linked financial/savings organization could involve sensitive data if the published file is authentic, but public evidence does not validate the dataset.',
	updated_at = now()
WHERE incident_id = '3v6KbObMmFodn3p-T9gK8';

UPDATE incident_evidence_sources
SET
	confidence_level = CASE WHEN id = 'Q-sH-vBZlA9wSf3_D0S3P' THEN 'medium'::confidence_level ELSE 'low'::confidence_level END,
	uncertainty_explanation = CASE
		WHEN id = 'Q-sH-vBZlA9wSf3_D0S3P' THEN 'Campaign-level #OpVenezuela analysis; does not name SAINGO/imprentanacional.gob.ve as a confirmed victim.'
		ELSE 'Single actor social-media claim; no independent source confirms SAINGO outage or DDoS impact for this specific date.'
	END,
	updated_at = now()
WHERE incident_id = 'SSOMAOUgeC106qCQdb8oU';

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
	impact_description = 'White_Hunters claimed a DDoS attack against SAINGO/imprentanacional.gob.ve. Check Point supports the broader #OpVenezuela campaign, but no independent source was found confirming outage or service impact for SAINGO on this specific date.',
	updated_at = now()
WHERE incident_id = 'SSOMAOUgeC106qCQdb8oU';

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
	rationale = 'Specific SAINGO DDoS impact is not independently confirmed; evidence is a single actor claim plus campaign-level context.',
	updated_at = now()
WHERE incident_id = 'SSOMAOUgeC106qCQdb8oU';

UPDATE incident_vectors
SET
	vector = 'attrition',
	vector_detail = 'Claimed DDoS activity; campaign-level context exists, but no independent validation for this target/date.',
	confidence_level = 'low',
	source_id = 'Ul4Igkz7OVngjESCTUWcE',
	updated_at = now()
WHERE incident_id = 'SSOMAOUgeC106qCQdb8oU'
	AND is_primary = true;

WITH touched_incidents(id) AS (
	VALUES
		('x6g47Hnsww7c61Fvzux1L'),
		('GmGA6k4ecCgd-iqERNEr6'),
		('iiwunlOOwoRd-OiN89pXM'),
		('0tlBPLgtSrY4b5oMNZAqK'),
		('8rjZaXN-JdXtSEG_Kd5jp'),
		('ZERY3QpFnFaM1xKZ0gt0x'),
		('ndyqDVosKyKbue15tMLH5'),
		('KMOTtP5b7zIPSWQwOa2uP'),
		('3v6KbObMmFodn3p-T9gK8'),
		('SSOMAOUgeC106qCQdb8oU')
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
