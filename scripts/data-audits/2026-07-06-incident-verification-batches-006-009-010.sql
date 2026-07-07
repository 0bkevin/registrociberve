BEGIN;

-- Manual audit integration for batches 006, 009 and 010.
-- Sources: read-only subagent reports returned on 2026-07-06, then reconciled
-- against the live schema and current database rows.

CREATE TEMP TABLE audit_deleted_records (
	record_type text NOT NULL,
	record_id text NOT NULL
) ON COMMIT DROP;

INSERT INTO audit_deleted_records (record_type, record_id)
SELECT 'incident', i.id
FROM incidents i
WHERE i.id IN ('MnVuRX20E8MA1ECVEJy-l', 'jr4NG9Dk04Oo_y8xqlwYr')
UNION ALL
SELECT 'incident_evidence_source', s.id
FROM incident_evidence_sources s
WHERE s.incident_id IN ('MnVuRX20E8MA1ECVEJy-l', 'jr4NG9Dk04Oo_y8xqlwYr')
UNION ALL
SELECT 'incident_classification', c.id
FROM incident_classifications c
WHERE c.incident_id IN ('MnVuRX20E8MA1ECVEJy-l', 'jr4NG9Dk04Oo_y8xqlwYr')
UNION ALL
SELECT 'incident_vector', v.id
FROM incident_vectors v
WHERE v.incident_id IN ('MnVuRX20E8MA1ECVEJy-l', 'jr4NG9Dk04Oo_y8xqlwYr')
UNION ALL
SELECT 'incident_attacker', ia.incident_id || ':' || ia.attacker_id
FROM incident_attackers ia
WHERE ia.incident_id IN ('MnVuRX20E8MA1ECVEJy-l', 'jr4NG9Dk04Oo_y8xqlwYr')
UNION ALL
SELECT 'incident_victim', iv.incident_id || ':' || iv.victim_id
FROM incident_victims iv
WHERE iv.incident_id IN ('MnVuRX20E8MA1ECVEJy-l', 'jr4NG9Dk04Oo_y8xqlwYr')
UNION ALL
SELECT 'incident_impact', imp.incident_id
FROM incident_impacts imp
WHERE imp.incident_id IN ('MnVuRX20E8MA1ECVEJy-l', 'jr4NG9Dk04Oo_y8xqlwYr')
UNION ALL
SELECT 'incident_severity_assessment', sev.incident_id
FROM incident_severity_assessments sev
WHERE sev.incident_id IN ('MnVuRX20E8MA1ECVEJy-l', 'jr4NG9Dk04Oo_y8xqlwYr')
UNION ALL
SELECT 'incident_verification', ver.incident_id
FROM incident_verifications ver
WHERE ver.incident_id IN ('MnVuRX20E8MA1ECVEJy-l', 'jr4NG9Dk04Oo_y8xqlwYr');

INSERT INTO incident_evidence_sources (
	id,
	incident_id,
	display_order,
	url,
	title,
	publisher_name,
	published_at,
	accessed_at,
	source_category,
	evidence_purpose,
	confidence_level,
	supported_claims,
	language,
	relevance_explanation,
	uncertainty_explanation
)
VALUES
	(
		'audit-src-krece-eldiario-20260706',
		'DOJMpHJAaWTYPLruuY-jg',
		4,
		'https://eldiario.com/2026/03/05/krece-confirmo-un-acceso-no-autorizado-exposicion-datos/',
		'Plataforma Krece confirmó un acceso no autorizado y exposición de datos de sus usuarios',
		'El Diario',
		'2026-03-05',
		now(),
		'media_report',
		'corroborating',
		'high',
		'["Krece statement reported by media", "unauthorized access", "company and user data exposed", "passwords and payment data not exposed", "service remained operational"]'::jsonb,
		'es',
		'Reports Krece company statements confirming unauthorized access and limited data exposure while denying password/payment exposure and service disruption.',
		'Does not validate the actor/media 6M-record count or the technical access vector.'
	),
	(
		'audit-src-fevp-cst-20260706',
		'Gl-XwlbP22xVEbQyv4m8i',
		4,
		'https://cybersecuritytimes.com/claim-leak-315000-record-venezuelas-school/',
		'Threat Actors Claim Leak of 315,000 Sensitive Records from Venezuela’s School',
		'Cybersecurity Times',
		'2026-02-26',
		now(),
		'media_report',
		'corroborating',
		'medium',
		'["FEVP victim", "malconguerra2 claim", "315k claimed records", "claimed PII fields"]'::jsonb,
		'en',
		'Secondary reporting supports the public malconguerra2/FEVP claim and claimed scale.',
		'Based on underground-forum/DarkWebInformer material; does not prove dataset authenticity.'
	)
ON CONFLICT (id) DO NOTHING;

UPDATE incident_verifications
SET
	strongest_source_url = 'https://eldiario.com/2026/03/05/krece-confirmo-un-acceso-no-autorizado-exposicion-datos/',
	missing_evidence_items = '["Independent validation of the 6M-record actor/media count", "Exact exposed fields confirmed by the company", "Technical evidence identifying the access vector"]'::jsonb,
	conflicting_evidence_items = '["Krece acknowledged unauthorized access and data exposure, but did not confirm the claimed 6M-record scale."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'DOJMpHJAaWTYPLruuY-jg';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = true,
	data_impacted = true,
	people_impacted = true,
	systems_impacted = false,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'Krece publicly acknowledged unauthorized access and exposure of some company/user data, while saying passwords, payment data, and service availability were not affected. The 6M-record count remains an actor/media claim and was not confirmed by Krece.',
	updated_at = now()
WHERE incident_id = 'DOJMpHJAaWTYPLruuY-jg';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'regular',
	affected_scope = 'multiple_users',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Company statements reported by media confirm unauthorized access and some exposure, but not the actor-claimed 6M-record scale or password/payment compromise.',
	updated_at = now()
WHERE incident_id = 'DOJMpHJAaWTYPLruuY-jg';

UPDATE incident_impacts
SET
	impact_description = 'Actor/social sources allege exposure of roughly 650k SUVE/Metro de Caracas user or transit-card records. No victim statement, independent technical validation, or operational disruption evidence was found.',
	updated_at = now()
WHERE incident_id = 'xhCPSqAGEU7BS7q4GTMxp';

UPDATE incident_verifications
SET
	verified_at = NULL,
	verified_by = NULL,
	missing_evidence_items = '["Official statement from Metro de Caracas or SUVE operator", "Independent validation of the alleged dataset", "Original forum/source material and technical vector"]'::jsonb,
	updated_at = now()
WHERE incident_id = 'xhCPSqAGEU7BS7q4GTMxp';

UPDATE incidents
SET
	verification_status = 'unverified',
	updated_at = now()
WHERE id = '91NlaY9zG5I1e1Hnjleqm';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Ransomware.live, RedPacket and HookPhish support a The Gentlemen ransomware/leak-site claim against Industrias Iberia, but no source validates encryption, leaked files, or service impact.',
	source_id = 'N2OxAddT-dQ4yk4TpKJzw',
	updated_at = now()
WHERE incident_id = '91NlaY9zG5I1e1Hnjleqm'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = NULL,
	people_impacted = NULL,
	systems_impacted = NULL,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'The Gentlemen leak-site listing is mirrored by ransomware trackers, but no victim statement, validated leaked files, encryption evidence, data exfiltration, or service disruption is confirmed.',
	updated_at = now()
WHERE incident_id = '91NlaY9zG5I1e1Hnjleqm';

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
	rationale = 'Tracker/leak-site reporting supports only a claimed ransomware listing. No confirmed encryption, leaked-data authenticity, service disruption, or recovery impact was found.',
	updated_at = now()
WHERE incident_id = '91NlaY9zG5I1e1Hnjleqm';

UPDATE incident_evidence_sources
SET
	confidence_level = 'medium',
	uncertainty_explanation = 'Aggregator/tracker evidence supports the public ransomware listing, not breach authenticity.',
	updated_at = now()
WHERE incident_id = '91NlaY9zG5I1e1Hnjleqm';

UPDATE incidents
SET
	verification_status = 'unverified',
	updated_at = now()
WHERE id = 'Gl-XwlbP22xVEbQyv4m8i';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	exposed_record_count = NULL,
	impact_description = 'Public reporting attributes to malconguerra2 a claimed FEVP dataset of about 315k records/217 MB with sensitive personal fields. No official FEVP/government statement or independent forensic validation was found.',
	updated_at = now()
WHERE incident_id = 'Gl-XwlbP22xVEbQyv4m8i';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	information_impact = 'sensitive_personal_data',
	affected_scope = 'organization',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'The claimed FEVP dataset could expose sensitive personal data if authentic, but current evidence is secondary reporting and actor/social claims.',
	updated_at = now()
WHERE incident_id = 'Gl-XwlbP22xVEbQyv4m8i';

UPDATE incident_vectors
SET
	vector = 'other',
	vector_detail = 'Confirmed by Cashea: valid credentials from an externally compromised merchant-employee account, with insufficient API authorization/rate limiting and excessive token TTL.',
	confidence_level = 'high',
	source_id = 'cashea-official-technical-report-2026',
	updated_at = now()
WHERE incident_id = 'nx4NOkggZBo1YjurOQKWj'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = true,
	exposed_record_count = NULL,
	systems_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'Cashea officially confirmed exfiltration of operational and transactional Merchant Web data involving users and commercial allies. It did not confirm the actor-claimed 46.5 GB / 79,006,942-record count, and stated that user passwords, infrastructure credentials, secrets, cloud infrastructure, financial systems, and payment-processing components were not compromised.',
	updated_at = now()
WHERE incident_id = 'nx4NOkggZBo1YjurOQKWj';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'sensitive_personal_data',
	recoverability = 'regular',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Cashea officially confirmed data exfiltration and explained the credential/API-control failure path, while limiting the confirmed scope and denying payment, password, secret, infrastructure, cloud and financial-system compromise.',
	updated_at = now()
WHERE incident_id = 'nx4NOkggZBo1YjurOQKWj';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://www.cashea.app/releases/informe-tecnico',
	missing_evidence_items = '["Independent validation of the actor-claimed 46.5 GB / 79,006,942-record count", "Full list of exposed fields confirmed by Cashea"]'::jsonb,
	conflicting_evidence_items = '["Actor/media counts are larger than the scope Cashea publicly confirmed."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'nx4NOkggZBo1YjurOQKWj';

UPDATE incident_verifications
SET
	verified_at = NULL,
	verified_by = NULL,
	strongest_source_url = 'https://www.brinztech.com/breach-alerts/brinztech-alert-the-alleged-database-of-bancrecer-venezuela-is-on-sale/',
	missing_evidence_items = '["Official Bancrecer or Sudeban statement", "Validated sample proving authenticity/currentness", "Original marketplace thread"]'::jsonb,
	updated_at = now()
WHERE incident_id = 'G1GVPdn0UIpFp3QyHuWVw';

UPDATE incident_impacts
SET
	impact_description = 'Public sources describe an alleged sale of 65k Bancrecer financial/account records attributed to GordonFreeman. No official confirmation, regulator notice, or independent technical validation was found.',
	updated_at = now()
WHERE incident_id = 'G1GVPdn0UIpFp3QyHuWVw';

UPDATE incident_classifications
SET
	category = 'intrusions',
	subcategory = 'privileged_account_compromise',
	confidence_level = 'low',
	rationale = 'Public evidence describes a claimed BCV webmail access compromise/sale, not a confirmed data leak.',
	source_id = 'NKdP-8_xqgmwjbwL4w8jW',
	updated_at = now()
WHERE incident_id = 'bNj0BhOusDCN5Ju0lkGDc'
	AND is_primary = true;

UPDATE incident_impacts
SET
	data_impacted = NULL,
	people_impacted = NULL,
	confidentiality_impacted = NULL,
	systems_impacted = NULL,
	exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	impact_description = 'GordonFreeman/VECERT sources allege unauthorized access to the BCV webmail system. No leaked data, mailbox sample, victim confirmation, or service impact is publicly validated.',
	updated_at = now()
WHERE incident_id = 'bNj0BhOusDCN5Ju0lkGDc';

UPDATE incident_classifications
SET
	category = 'vulnerable',
	subcategory = 'reported_security_weakness',
	confidence_level = 'low',
	rationale = 'Public evidence describes an alleged Banco Plaza security weakness, not a confirmed breach or leak.',
	source_id = 'audit-src-omoikane-vecert-20260704',
	updated_at = now()
WHERE incident_id = '3UxDQPLI0ZjHhmId6QvN6'
	AND is_primary = true;

UPDATE incident_impacts
SET
	data_impacted = false,
	people_impacted = false,
	systems_impacted = NULL,
	confidentiality_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	impact_description = 'Omoikane/VECERT sources allege security weaknesses affecting Banco Plaza. No public sample, exploitation evidence, data leakage, or service disruption is confirmed.',
	updated_at = now()
WHERE incident_id = '3UxDQPLI0ZjHhmId6QvN6';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	impact_description = 'malconguerra2 publicly claimed a 420 GB Venezuelan Armed Forces dataset including military entities and sensitive personnel/family data. This is a public actor/forum claim; no official confirmation or transparent independent dataset validation was found.',
	updated_at = now()
WHERE incident_id = 'XkeMKxe-WacUJAUTbJGry';

UPDATE incident_severity_assessments
SET
	information_impact = 'government_sensitive',
	severity_level = 'unknown',
	confidence_level = 'low',
	rationale = 'Potentially severe military/personnel exposure if authentic, but current evidence is actor/forum claim plus nontransparent summaries.',
	updated_at = now()
WHERE incident_id = 'XkeMKxe-WacUJAUTbJGry';

UPDATE incident_evidence_sources
SET
	url = 'https://darkforums.ru/Thread-Document-VENEZUELA-UNES-1TB-NATIONAL-EXPERIMENTAL-UNIVERSITY-OF-SECURITY-21-01-2026',
	publisher_name = 'DarkForums',
	source_category = 'threat_actor_claim',
	confidence_level = 'medium',
	uncertainty_explanation = 'Directly supports the public actor claim, not authenticity of the dataset.',
	updated_at = now()
WHERE id = 'Fjh9luJDcZyotfaVwEfx4';

UPDATE incident_evidence_sources
SET
	evidence_purpose = 'context',
	uncertainty_explanation = 'Appears to describe an older December 2025 UNES 1TB listing; useful for possible duplicate/repost context, not direct support for the Jan. 21 claim.',
	updated_at = now()
WHERE id = '5VzPKmWaPVU4fwWojeQpc';

UPDATE incident_impacts
SET
	systems_impacted = NULL,
	impact_description = 'malconguerra2 publicly claimed a roughly 1 TB UNES dataset containing student/professor/graduate records, diplomas, CVs and related files. No victim statement, forensic validation, or operational impact is confirmed.',
	updated_at = now()
WHERE incident_id = 'ej9E2UltcECjRGdlqq_mW';

UPDATE incident_severity_assessments
SET
	information_impact = 'sensitive_personal_data',
	confidence_level = 'low',
	rationale = 'Potentially high if authentic, but current evidence remains an actor/forum claim and possibly a repost of a December 2025 dataset.',
	updated_at = now()
WHERE incident_id = 'ej9E2UltcECjRGdlqq_mW';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'RedPacket, BreachSense and other public sources support a Dire Wolf ransomware/leak-site claim for Coral and 160 GB claimed data. No source validates encryption, leaked-data authenticity, or service disruption.',
	source_id = 'k1YKeiPDsfyA2h1nOYsHp',
	updated_at = now()
WHERE incident_id = 'zunfxYaPfhkTDjMHTM_3f'
	AND is_primary = true;

UPDATE incident_impacts
SET
	systems_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	exposed_file_types = '["160_gb_claimed"]'::jsonb,
	impact_description = 'Public sources support only an unconfirmed Dire Wolf claim of 160 GB exfiltrated from Coral, C.A.; no victim statement or independent validation confirms breach, encryption, leak publication, or disruption.',
	updated_at = now()
WHERE incident_id = 'zunfxYaPfhkTDjMHTM_3f';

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
	rationale = 'Tracker/leak-site reporting supports a claimed data leak only; no confirmed service disruption, integrity impact, or recovery impact.',
	updated_at = now()
WHERE incident_id = 'zunfxYaPfhkTDjMHTM_3f';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	people_impacted = NULL,
	exposed_file_types = '["36.3_mb_claimed"]'::jsonb,
	impact_description = 'BreachSense reports an unconfirmed Kazu claim against sincoop.mpcomunas.gob.ve with 36.3 MB claimed leaked data; official SINCOOP pages support identity context only.',
	updated_at = now()
WHERE incident_id = 'GMfAVkM-T9cyrjGY_Sf4T';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	information_impact = 'suspected',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Secondary tracker evidence supports a claimed data leak but no official or technical confirmation.',
	updated_at = now()
WHERE incident_id = 'GMfAVkM-T9cyrjGY_Sf4T';

DELETE FROM record_translations
WHERE record_type = 'incident_attacker'
	AND record_id = 'ytYUi4iVfC_IynX2CYZoq:QyjeyMJJhxKT79dL8j_0w';

DELETE FROM incident_attackers
WHERE incident_id = 'ytYUi4iVfC_IynX2CYZoq'
	AND attacker_id = 'QyjeyMJJhxKT79dL8j_0w';

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	incident_role,
	attribution_confidence,
	attribution_basis,
	claim_source_id,
	observed_summary,
	updated_at
)
VALUES (
	'ytYUi4iVfC_IynX2CYZoq',
	'ezEMQqr4H6OKpploHQqxi',
	'BlackHexBrotherHood',
	'claimed_actor',
	'low',
	'media_report',
	'tsj-cheo070777-x-1986182680522690952',
	'Only a public social-media exposure/vulnerability claim was found; no dataset, breach, or independent validation was found.',
	now()
)
ON CONFLICT (incident_id, attacker_id) DO UPDATE
SET
	name = EXCLUDED.name,
	incident_role = EXCLUDED.incident_role,
	attribution_confidence = EXCLUDED.attribution_confidence,
	attribution_basis = EXCLUDED.attribution_basis,
	claim_source_id = EXCLUDED.claim_source_id,
	observed_summary = EXCLUDED.observed_summary,
	updated_at = now();

UPDATE incident_evidence_sources
SET
	confidence_level = 'low',
	supported_claims = '["TSJ named", "public exposure/vulnerability claim"]'::jsonb,
	uncertainty_explanation = 'Source does not directly validate a breach, actor identity, exfiltration, or impact.',
	updated_at = now()
WHERE id = 'tsj-cheo070777-x-1986182680522690952';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	exposed_data_types = '["civil_service_photos", "academic_degree_documents", "certificates", "family_relationship_certificates"]'::jsonb,
	impact_description = 'DarkForums directly supports a malconguerra2 claim involving CPNB-related personal/civil-service photos, academic degree PDFs, certificates, and family relationship certificates; authenticity is unconfirmed.',
	updated_at = now()
WHERE incident_id = 'W1NaT2JPiU9DW5LfA4FpZ';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = NULL,
	publicly_reported_at = '2025-10-14',
	primary_timeline_date = '2025-10-14',
	updated_at = now()
WHERE incident_id = 'DyWzqbdc8diOkObs8RI_z';

UPDATE incident_evidence_sources
SET
	url = 'https://0.zone/hvckmvsoneria33-venezuelan-fundraising-platform-patria-data-leak-30000000-for-sale/',
	evidence_purpose = 'primary',
	confidence_level = 'medium',
	uncertainty_explanation = 'Supports the public sale/leak claim and claimed scale, not authenticity or source-system compromise.',
	updated_at = now()
WHERE id = 'FqL4LnitAAxtxL-5cOTQa';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	exposed_record_count = 30000000,
	exposed_data_types = '["identification_numbers", "phone_numbers", "email_addresses"]'::jsonb,
	impact_description = '0.zone reports an unconfirmed HvcKMvsoneria33 sale/leak claim for 30,000,000 Patria records with ID numbers, phones, and emails.',
	updated_at = now()
WHERE incident_id = 'DyWzqbdc8diOkObs8RI_z';

DELETE FROM record_translations
WHERE record_type = 'incident_evidence_source'
	AND record_id IN ('TCNc0saWmDJAEyXIP4e2j', 'GNg_dkfCyxpUnlYxtBv7_');

DELETE FROM incident_evidence_sources
WHERE id IN ('TCNc0saWmDJAEyXIP4e2j', 'GNg_dkfCyxpUnlYxtBv7_');

UPDATE incident_evidence_sources
SET
	publisher_name = 'HookPhish',
	confidence_level = 'medium',
	uncertainty_explanation = 'Secondary tracker article; supports a Sinobi claim but incorrectly labels the country as Argentina.',
	updated_at = now()
WHERE id = '9cRYys9f7S4-Co7nM30FP';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Sources support a Sinobi ransomware/leak-site data exposure claim against Grupo de Clínicas IDB/idbclinicas.com, not unauthorized modification of information.',
	source_id = 'MjdcYbgHbgV2y7PhPE8lL',
	updated_at = now()
WHERE incident_id = '4DQGugr_eqxpE6RfHOe7o'
	AND is_primary = true;

UPDATE incident_impacts
SET
	systems_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	data_impacted = true,
	confidentiality_impacted = true,
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	exposed_file_types = '["50_gb_claimed"]'::jsonb,
	impact_description = 'Trackers support an unconfirmed Sinobi claim against Grupo de Clínicas IDB/idbclinicas.com, including a claimed 50 GB leak; no victim statement or independent technical validation confirms intrusion, encryption, or disruption.',
	updated_at = now()
WHERE incident_id = '4DQGugr_eqxpE6RfHOe7o';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Sinobi/IDB trackers support a claimed 50 GB ransomware leak, but no official statement, leaked-data validation, encryption evidence, or service disruption was found.',
	updated_at = now()
WHERE incident_id = '4DQGugr_eqxpE6RfHOe7o';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = '2025-10-10',
	publicly_reported_at = '2025-10-10',
	primary_timeline_date = '2025-10-10',
	updated_at = now()
WHERE incident_id = 'eK5BJtAAjsb4kUVuZREJP';

UPDATE incident_evidence_sources
SET
	published_at = '2025-10-10',
	uncertainty_explanation = 'Primary forum post supports the claim text only; no official or independent validation confirms authenticity.',
	updated_at = now()
WHERE id = 'cRrDNC2fk49h6SDvYzOPt';

UPDATE incident_impacts
SET
	exposed_record_count = 27000,
	exposed_data_types = '["images", "identification_numbers", "full_names"]'::jsonb,
	impact_description = 'DarkForums directly supports an HvcKMvsoneria33 claim of 27k CPNB images plus a text file with ID numbers and full names; authenticity is unconfirmed.',
	updated_at = now()
WHERE incident_id = 'eK5BJtAAjsb4kUVuZREJP';

UPDATE incident_impacts
SET
	exposed_record_count = 30000,
	affected_person_count = NULL,
	exposed_data_types = '["identification_numbers", "email_addresses", "images"]'::jsonb,
	impact_description = 'DarkForums/HackerAlert support an unconfirmed HvcKMvsoneria33 claim for 30k Venezuelan military records plus 3k images; sources disagree on whether publication was 2025-10-10 or 2025-10-11 UTC/local.',
	updated_at = now()
WHERE incident_id = '560eMcWQgGkFvLRncyAXL';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = '2025-10-08',
	publicly_reported_at = '2025-10-09',
	primary_timeline_date = '2025-10-08',
	updated_at = now()
WHERE incident_id = 'aNllpBe1_T6ztaV7wCyzg';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	exposed_data_types = '["full_names", "phone_numbers", "email_addresses", "delivery_addresses", "payment_methods", "order_details", "store_information"]'::jsonb,
	impact_description = 'DarknetSearch/Kaduu and HackerAlert support an alleged iDaddy DarkForums claim involving 1,067,291 KFC Venezuela customer/order records; no KFC statement or independent forensic validation confirms the breach.',
	updated_at = now()
WHERE incident_id = 'aNllpBe1_T6ztaV7wCyzg';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	information_impact = 'suspected',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Evidence supports an alleged customer/order data leak claim only, with no confirmed operational disruption or victim confirmation.',
	updated_at = now()
WHERE incident_id = 'aNllpBe1_T6ztaV7wCyzg';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Public sources support a DragonForce ransomware/leak-site claim and alleged/threatened data exposure, but not confirmed encryption or unauthorized modification.',
	source_id = '17YSQ1EiYo1GBKz2X545Z',
	updated_at = now()
WHERE incident_id = 'jnoyQLY6hhp1iaMNxdgby'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	systems_impacted = false,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'Public sources support a DragonForce claim and alleged/threatened data exposure. No official/victim statement or independent technical validation confirms encryption, operational disruption, integrity impact, or availability impact.',
	updated_at = now()
WHERE incident_id = 'jnoyQLY6hhp1iaMNxdgby';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	recoverability = 'unknown',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'No public source confirms encryption, outage, recovery effort, or operational impact; impact remains a ransomware/leak-site claim.',
	updated_at = now()
WHERE incident_id = 'jnoyQLY6hhp1iaMNxdgby';

UPDATE incident_impacts
SET
	exposed_record_count = 163500,
	exposed_data_types = '["militia_member_photos_claimed", "militia_ids_claimed", "full_names_claimed", "identity_cards_claimed", "military_headquarters_claimed"]'::jsonb,
	impact_description = 'DarkForums post claims 163.5K militia-member records and 15.2GB of photos/information. Authenticity and extraction remain unconfirmed.',
	updated_at = now()
WHERE incident_id = 'bGTC2o7fJirGLxWk_LbO4';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	information_impact = 'government_sensitive',
	affected_scope = 'organization',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'If authentic, the claimed militia dataset would expose sensitive government/military personal information. Evidence remains actor-claim only.',
	updated_at = now()
WHERE incident_id = 'bGTC2o7fJirGLxWk_LbO4';

UPDATE incident_impacts
SET
	people_impacted = false,
	exposed_data_types = '["company_rif_claimed", "company_email_claimed", "company_phone_claimed"]'::jsonb,
	impact_description = 'DarkForums post claims 2,000 company records from sigdme.desarrollominero.gob.ve with RIF, email and phone numbers. No official/victim confirmation or independent validation was found.',
	updated_at = now()
WHERE incident_id = 'hmCHt9azYwsS4glqtZiNw';

UPDATE incident_severity_assessments
SET
	critical_service_impact = 'none',
	rationale = 'Actor claim involves data exposure from a government mining portal; no public evidence of service disruption or critical service impact.',
	updated_at = now()
WHERE incident_id = 'hmCHt9azYwsS4glqtZiNw';

UPDATE victims
SET
	name = 'Fuerza Armada Nacional Bolivariana (FANB)',
	updated_at = now()
WHERE id = '-U0ZklreOm7v_B_uGacLm';

UPDATE incident_victims
SET
	name = 'Fuerza Armada Nacional Bolivariana (FANB)',
	updated_at = now()
WHERE incident_id = 'rPyrjUP4sQsDUrxICc576'
	AND victim_id = '-U0ZklreOm7v_B_uGacLm';

UPDATE incident_impacts
SET
	exposed_data_types = '["photos_claimed", "signatures_claimed", "fingerprints_claimed", "family_kinship_data_claimed", "armed_forces_personnel_records_claimed"]'::jsonb,
	impact_description = 'Forum post claims data on Venezuelan National Armed Forces entities, including photos, signatures, fingerprints and family kinship data. The line count is ambiguous and authenticity is unconfirmed.',
	updated_at = now()
WHERE incident_id = 'rPyrjUP4sQsDUrxICc576';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	information_impact = 'government_sensitive',
	affected_scope = 'organization',
	public_confidence_impact = 'moderate',
	confidence_level = 'low',
	rationale = 'If authentic, claimed FANB data would be highly sensitive. Evidence remains actor-claim only.',
	updated_at = now()
WHERE incident_id = 'rPyrjUP4sQsDUrxICc576';

UPDATE incident_date_summaries
SET
	attacker_claimed_at = '2025-09-16',
	publicly_reported_at = '2025-09-16',
	primary_timeline_date = '2025-09-16',
	updated_at = now()
WHERE incident_id = '8pTQQTWU42StNDDDoTFqd';

UPDATE incident_classifications
SET
	category = 'intrusion_attempts',
	subcategory = 'credential_compromise_claim',
	confidence_level = 'low',
	rationale = 'XForums page supports an advertised/claimed WordPress admin login for www.ipasme.gob.ve, but hidden content prevents validation of credentials or intrusion.',
	source_id = 'IsCNBhRbph8jfpuSyZXrO',
	updated_at = now()
WHERE incident_id = '8pTQQTWU42StNDDDoTFqd'
	AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Claimed WordPress admin-login access listing; credential validity not publicly validated.',
	confidence_level = 'low',
	source_id = 'IsCNBhRbph8jfpuSyZXrO',
	updated_at = now()
WHERE incident_id = '8pTQQTWU42StNDDDoTFqd'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	people_impacted = false,
	exposed_data_types = '["wordpress_admin_login_claimed"]'::jsonb,
	impact_description = 'XForums thread title supports a claimed/advertised WordPress admin login for www.ipasme.gob.ve; hidden content prevents validation of credentials or intrusion.',
	updated_at = now()
WHERE incident_id = '8pTQQTWU42StNDDDoTFqd';

UPDATE incident_severity_assessments
SET
	information_impact = 'credentials',
	confidence_level = 'low',
	rationale = 'Potential credential exposure claim only; no validated login, intrusion, or data leak.',
	updated_at = now()
WHERE incident_id = '8pTQQTWU42StNDDDoTFqd';

UPDATE incident_evidence_sources
SET
	url = 'https://darkforums.ru/Thread-LEAK-inces-gob-ve-%E2%80%94-18-8K-Venezuelan-Citizens-PII-Patria-Codes-Hashes',
	updated_at = now()
WHERE id = 'nkXNiLzRguPwWOuG4RvD8';

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exposed_record_count = 18888,
	exposed_data_types = '["national_id_claimed", "email_claimed", "address_claimed", "phone_claimed", "patria_code_claimed", "password_or_hash_claimed", "disability_status_claimed", "education_work_fields_claimed"]'::jsonb,
	impact_description = 'DarkForums post claims 18,888 INCES lines with PII, Patria-code and password/hash-related fields. Authenticity and source-system compromise are unconfirmed.',
	updated_at = now()
WHERE incident_id = 'YAgw_eo4-h0swB4zTV7no';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	information_impact = 'sensitive_personal_data',
	affected_scope = 'organization',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'If authentic, the claimed INCES dataset exposes sensitive personal data at moderate volume. Evidence remains actor-claim only.',
	updated_at = now()
WHERE incident_id = 'YAgw_eo4-h0swB4zTV7no';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	source_id = 'pHL41URLnxgwWtziwd5KA',
	rationale = 'Ransomware trackers and BlackFog support a The Gentlemen ransomware victim listing for Oriental de Seguros. No source confirms encryption, outage, or data theft for this victim.',
	updated_at = now()
WHERE incident_id = 'Ux61fXwe7BKhOyV819E4g'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = NULL,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	systems_impacted = NULL,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'Public trackers list Oriental de Seguros as a The Gentlemen claimed victim. No official statement or independent technical validation confirms encryption, outage, exfiltration, or data authenticity.',
	updated_at = now()
WHERE incident_id = 'Ux61fXwe7BKhOyV819E4g';

UPDATE incident_severity_assessments
SET
	recoverability = 'unknown',
	critical_service_impact = 'none',
	confidence_level = 'medium',
	rationale = 'The record is a ransomware tracker claim only; no recovery effort, outage, or critical-service impact is publicly confirmed.',
	updated_at = now()
WHERE incident_id = 'Ux61fXwe7BKhOyV819E4g';

UPDATE incident_attackers
SET
	claim_source_id = 'pHL41URLnxgwWtziwd5KA',
	observed_malware_family = 'the_gentlemen',
	updated_at = now()
WHERE incident_id = 'Ux61fXwe7BKhOyV819E4g'
	AND attacker_id = 'l7MQWgRl5v85lJsHzZQ_f';

UPDATE incident_impacts
SET
	exposed_data_types = '["national_id_numbers_claimed", "full_names_claimed"]'::jsonb,
	impact_description = 'DarkForums post claims a .txt Universidad de Carabobo dataset with 171,703 rows containing cedula/national ID and full-name fields. No official statement or independent validation was found.',
	updated_at = now()
WHERE incident_id = 'zFDq1lOrlksdsQv29iOEt';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	information_impact = 'personal_data',
	affected_scope = 'organization',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'If authentic, the claimed university dataset exposes personal data at significant volume. Evidence remains actor-claim only.',
	updated_at = now()
WHERE incident_id = 'zFDq1lOrlksdsQv29iOEt';

DELETE FROM record_translations rt
USING audit_deleted_records adr
WHERE rt.record_type = adr.record_type
	AND rt.record_id = adr.record_id;

DELETE FROM incidents
WHERE id IN ('MnVuRX20E8MA1ECVEJy-l', 'jr4NG9Dk04Oo_y8xqlwYr');

WITH deleted_victims AS (
	DELETE FROM victims v
	WHERE v.id IN ('PD8vG0i7Dp7hyDKhFG9XL', 'ujqAhxsB_Yw8_RjnxNhz4')
		AND NOT EXISTS (
			SELECT 1
			FROM incident_victims iv
			WHERE iv.victim_id = v.id
		)
	RETURNING v.id
)
DELETE FROM record_translations rt
USING deleted_victims dv
WHERE rt.record_type = 'victim'
	AND rt.record_id = dv.id;

WITH deleted_attackers AS (
	DELETE FROM attackers a
	WHERE a.id IN ('RPrMF2FRlIzh5LFvxvgmu', 'QyjeyMJJhxKT79dL8j_0w')
		AND NOT EXISTS (
			SELECT 1
			FROM incident_attackers ia
			WHERE ia.attacker_id = a.id
		)
	RETURNING a.id
)
DELETE FROM record_translations rt
USING deleted_attackers da
WHERE rt.record_type = 'attacker'
	AND rt.record_id = da.id;

WITH touched_incidents(id) AS (
	VALUES
		('DOJMpHJAaWTYPLruuY-jg'),
		('xhCPSqAGEU7BS7q4GTMxp'),
		('91NlaY9zG5I1e1Hnjleqm'),
		('Gl-XwlbP22xVEbQyv4m8i'),
		('nx4NOkggZBo1YjurOQKWj'),
		('G1GVPdn0UIpFp3QyHuWVw'),
		('bNj0BhOusDCN5Ju0lkGDc'),
		('3UxDQPLI0ZjHhmId6QvN6'),
		('XkeMKxe-WacUJAUTbJGry'),
		('ej9E2UltcECjRGdlqq_mW'),
		('zunfxYaPfhkTDjMHTM_3f'),
		('GMfAVkM-T9cyrjGY_Sf4T'),
		('ytYUi4iVfC_IynX2CYZoq'),
		('W1NaT2JPiU9DW5LfA4FpZ'),
		('DyWzqbdc8diOkObs8RI_z'),
		('4DQGugr_eqxpE6RfHOe7o'),
		('eK5BJtAAjsb4kUVuZREJP'),
		('560eMcWQgGkFvLRncyAXL'),
		('aNllpBe1_T6ztaV7wCyzg'),
		('jnoyQLY6hhp1iaMNxdgby'),
		('Y30st5avYxNuYezJU1Xs-'),
		('bGTC2o7fJirGLxWk_LbO4'),
		('hmCHt9azYwsS4glqtZiNw'),
		('rPyrjUP4sQsDUrxICc576'),
		('8pTQQTWU42StNDDDoTFqd'),
		('YAgw_eo4-h0swB4zTV7no'),
		('Ux61fXwe7BKhOyV819E4g'),
		('zFDq1lOrlksdsQv29iOEt')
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
