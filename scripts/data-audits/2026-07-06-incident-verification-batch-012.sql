BEGIN;

-- Manual audit batch 012.
-- Scope: incidents in .tmp/manual-incident-audit/batch-012.json.
-- Ransomware/leak-site and forum records are kept as public claims unless
-- official statements, independent validation, or technical evidence confirm impact.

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
		'audit-src-digitel-heroic-20260706',
		'qTsNEjBgSvQruOcZPuepR',
		7,
		'https://heroic.com/darkhive-breaches/digitel-venezuela-breach/',
		'Digitel Venezuela Breach: 7 Million Telecom Subscribers Exposed',
		'HEROIC',
		'2025-04-09',
		now(),
		'security_research',
		'impact',
		'medium',
		'["Digitel victim", "7M claimed customer records", "2,943,640 records verified in HEROIC index", "names", "emails", "mobile numbers"]'::jsonb,
		'en',
		'Provides a victim-specific breach intelligence page and a narrower verified index count for the Digitel data exposure claim.',
		'Commercial breach-index source; corroborates dataset presence in the index, but it is not a Digitel statement or forensic report.'
	),
	(
		'audit-src-grupovargas-securitychu-20260706',
		'Rcx-WXjotD5VOXd0y6Lxz',
		2,
		'https://www.security-chu.com/2024/12/venezuela-laboratorios-vargas-ha-sido.html',
		'Venezuela: Laboratorios Vargas ha sido publicado en el sitio de RansomEXX y liberan sus datos',
		'Security CHU',
		'2024-12-30',
		now(),
		'media_report',
		'corroborating',
		'medium',
		'["Grupo Vargas", "Laboratorios Vargas", "RansomEXX", "21 December 2024 leak-site publication", "37.6 GB claimed data"]'::jsonb,
		'es',
		'Corroborates the RansomEXX/Laboratorios Vargas leak-site claim and the 37.6 GB claimed size.',
		'Secondary reporting based on the actor leak site; does not independently prove data authenticity or operational impact.'
	),
	(
		'audit-src-babuk2-halcyon-20260706',
		'wxNW_F-CnDGVwIoTMux9c',
		6,
		'https://www.halcyon.ai/blog/babuk2-ransomware-extortion-attempts-based-on-false-claims',
		'Babuk2 Ransomware: Extortion Attempts Based on False Claims',
		'Halcyon',
		'2025-03-27',
		now(),
		'security_research',
		'contradiction',
		'high',
		'["Babuk2 false claims", "no third-party or victim confirmation", "recycled or unsupported extortion claims"]'::jsonb,
		'en',
		'Contradicts treating Babuk2 listings as confirmed breaches and supports disputed status for the gob.ve claim.',
		'General Babuk2 campaign analysis; not a victim statement for gob.ve.'
	)
ON CONFLICT (id) DO NOTHING;

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Hackmanac and Ransomware.live support a NightSpire ransomware/leak-site claim against EPK. Public evidence supports the claim, but not encryption, outage, or data authenticity.',
	source_id = 'jAmiwutBFS_54kQP13V9W',
	updated_at = now()
WHERE incident_id = 'bpA4xfL2qhFtWkbVUD4Wh'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = true,
	people_impacted = false,
	systems_impacted = false,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_file_types = '[]'::jsonb,
	impact_description = 'NightSpire listed EPK as a ransomware/leak-site victim and claimed roughly 27 GB of data. Public sources support the actor claim, but no official statement, validated leaked data, encryption evidence, service outage, or material loss was found.',
	updated_at = now()
WHERE incident_id = 'bpA4xfL2qhFtWkbVUD4Wh';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Public evidence supports a NightSpire ransomware/leak-site claim against a private retailer, but the actual data exposure and business impact remain unconfirmed.',
	updated_at = now()
WHERE incident_id = 'bpA4xfL2qhFtWkbVUD4Wh';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established in public sources; available evidence is limited to ransomware tracker and security-summary listings.',
	confidence_level = 'low',
	source_id = 'jAmiwutBFS_54kQP13V9W',
	updated_at = now()
WHERE incident_id = 'bpA4xfL2qhFtWkbVUD4Wh'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'jAmiwutBFS_54kQP13V9W',
	attribution_basis = 'actor_claim',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'nightspire',
	updated_at = now()
WHERE incident_id = 'bpA4xfL2qhFtWkbVUD4Wh';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://ransomware.live/id/RVBLQG5pZ2h0c3BpcmU',
	missing_evidence_items = '["Official EPK statement", "Independent validation of the alleged 27 GB dataset", "Evidence of encryption or operational outage", "Initial access vector"]'::jsonb,
	conflicting_evidence_items = '[]'::jsonb,
	updated_at = now()
WHERE incident_id = 'bpA4xfL2qhFtWkbVUD4Wh';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established. Public reporting validates the data exposure, but not whether the data came directly from Movistar systems.',
	confidence_level = 'medium',
	source_id = 'oaYihG9FBDysK7SXo0CvY',
	updated_at = now()
WHERE incident_id = 'zQ-WNupgcJNafnEQ5mj8X'
	AND is_primary = true;

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'Public reporting and VE sin Filtro validation support exposure of roughly 3.25 million Movistar Venezuela users and more than 4 million records, but no service disruption or direct intrusion path has been confirmed.',
	updated_at = now()
WHERE incident_id = 'zQ-WNupgcJNafnEQ5mj8X';

UPDATE incident_attackers
SET
	claim_source_id = '6nW1JyiktafRlgz3XEqoI',
	attribution_basis = 'media_report',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = 'zQ-WNupgcJNafnEQ5mj8X';

UPDATE incident_classifications
SET
	category = 'fraud',
	subcategory = 'phishing',
	confidence_level = 'high',
	rationale = 'Multiple media reports describe phishing and cyber-enabled fraud that drained Banco de Venezuela and Sistema Patria-linked accounts. The primary incident is fraud/phishing, not a confirmed compromise of BDV or Patria infrastructure.',
	source_id = 'ihU9paXMaKJZJEOczq528',
	updated_at = now()
WHERE incident_id = 'T9lpRuxr4raFg57LPuaoA'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_impacted = true,
	people_impacted = true,
	systems_impacted = false,
	money_impacted = true,
	confidentiality_impacted = true,
	integrity_impacted = true,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	financial_impact = 10000000.00,
	financial_impact_currency = 'USD',
	affected_person_count = 200,
	exposed_data_types = '["credentials", "account_access", "personal_information"]'::jsonb,
	impact_description = 'Media reports describe a phishing/cyber-fraud operation by Los Ciberandinos that emptied accounts of natural and legal persons associated with Banco de Venezuela and Sistema Patria, with roughly USD 10 million stolen and about 200 affected people/institutions. BDV and Patria are treated as abused platforms, not confirmed breached infrastructure.',
	updated_at = now()
WHERE incident_id = 'T9lpRuxr4raFg57LPuaoA';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'credentials',
	recoverability = 'unknown',
	affected_scope = 'multiple_users',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Public sources consistently report phishing, credential/account misuse, about 200 affected people or institutions, and roughly USD 10 million in theft. No public evidence confirms a BDV or Patria infrastructure breach.',
	updated_at = now()
WHERE incident_id = 'T9lpRuxr4raFg57LPuaoA';

UPDATE incident_vectors
SET
	vector = 'impersonation_spoofing',
	vector_detail = 'Phishing and identity/social-engineering techniques used to access or drain victim accounts.',
	confidence_level = 'high',
	source_id = 'ihU9paXMaKJZJEOczq528',
	updated_at = now()
WHERE incident_id = 'T9lpRuxr4raFg57LPuaoA'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'ihU9paXMaKJZJEOczq528',
	attribution_basis = 'media_report',
	attribution_confidence = 'high',
	updated_at = now()
WHERE incident_id = 'T9lpRuxr4raFg57LPuaoA';

UPDATE incident_victims
SET
	incident_victim_role = 'infrastructure_provider',
	updated_at = now()
WHERE incident_id = 'T9lpRuxr4raFg57LPuaoA'
	AND victim_id IN ('YAxAHOPKov5TiSLCDDFaJ', '2_oVzjLfS0ijPHIfOsJee');

UPDATE incident_classifications
SET
	category = 'undetermined',
	subcategory = 'disputed_breach_claim',
	confidence_level = 'low',
	rationale = 'BreachSense records a Babuk/gob.ve claim, but BankInfoSecurity, Halcyon, and Rapid7 reporting show Babuk2 relied on bogus, recycled, or unsupported extortion claims. Treat as disputed rather than a confirmed data leak.',
	source_id = 'FKZ76sj8oK0zlDr_qKCY3',
	updated_at = now()
WHERE incident_id = 'wxNW_F-CnDGVwIoTMux9c'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = false,
	data_impacted = NULL,
	people_impacted = NULL,
	systems_impacted = false,
	confidentiality_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	exposed_record_count = NULL,
	impact_description = 'Babuk2 claimed a gob.ve breach with unknown leak size, but public security research describes Babuk2 as a false/recycled-claim extortion operation and no victim confirmation, validated data, ransomware execution, or service impact was found.',
	updated_at = now()
WHERE incident_id = 'wxNW_F-CnDGVwIoTMux9c';

UPDATE incident_severity_assessments
SET
	severity_level = 'low',
	functional_impact = 'none',
	information_impact = 'suspected',
	recoverability = 'unknown',
	affected_scope = 'unknown',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'low',
	rationale = 'The claim targets a national government domain, but strong contradiction sources indicate Babuk2 claims are frequently bogus or recycled and no actual gob.ve compromise is validated.',
	updated_at = now()
WHERE incident_id = 'wxNW_F-CnDGVwIoTMux9c';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'No reliable initial access vector; the underlying breach claim is disputed.',
	confidence_level = 'low',
	source_id = 'FKZ76sj8oK0zlDr_qKCY3',
	updated_at = now()
WHERE incident_id = 'wxNW_F-CnDGVwIoTMux9c'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'QBd1G_okXWDhbgjsO8w-U',
	attribution_basis = 'actor_claim',
	attribution_confidence = 'low',
	observed_malware_type = NULL,
	observed_malware_family = NULL,
	updated_at = now()
WHERE incident_id = 'wxNW_F-CnDGVwIoTMux9c';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://www.halcyon.ai/blog/babuk2-ransomware-extortion-attempts-based-on-false-claims',
	missing_evidence_items = '["Victim confirmation", "Validated gob.ve leaked dataset", "Technical evidence of ransomware execution or intrusion"]'::jsonb,
	conflicting_evidence_items = '["BankInfoSecurity, Halcyon, and Rapid7 describe Babuk2 activity as based on false, recycled, or unsupported claims."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'wxNW_F-CnDGVwIoTMux9c';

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
	exposed_record_count = 2943640,
	affected_person_count = NULL,
	exposed_data_types = '["customer_names", "phone_numbers", "email_addresses", "national_id_numbers_claimed", "account_statuses_claimed", "subscriber_profile_identifiers", "account_metadata"]'::jsonb,
	impact_description = 'Daily Dark Web reports an actor claim of roughly 7 million Digitel customer records from 2025, including names, phone numbers, emails, identification numbers, and account statuses. HEROIC later logged 2,943,640 records in its breach index tied to digitel.com.ve, covering subscriber names, emails, and mobile numbers. No Digitel statement or forensic report was found.',
	updated_at = now()
WHERE incident_id = 'qTsNEjBgSvQruOcZPuepR';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'national',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'medium',
	rationale = 'The exposure is publicly tracked and at least 2,943,640 records are indexed by HEROIC, with a larger 7M-record actor claim. Telecom personal data at this scale creates high fraud/social-engineering risk, but there is no official confirmation or service disruption.',
	updated_at = now()
WHERE incident_id = 'qTsNEjBgSvQruOcZPuepR';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established by public reporting; sources describe a dark-web dataset leak and later breach-indexing.',
	confidence_level = 'medium',
	source_id = 'audit-src-digitel-heroic-20260706',
	updated_at = now()
WHERE incident_id = 'qTsNEjBgSvQruOcZPuepR'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'olPpS3meektu55sf17NA0',
	attribution_basis = 'actor_claim',
	attribution_confidence = 'medium',
	updated_at = now()
WHERE incident_id = 'qTsNEjBgSvQruOcZPuepR';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://heroic.com/darkhive-breaches/digitel-venezuela-breach/',
	missing_evidence_items = '["Official Digitel statement", "Forensic confirmation of source system and access vector", "Independent validation of the full 7M-record actor claim"]'::jsonb,
	conflicting_evidence_items = '["The actor/media claim says about 7M records; HEROIC reports 2,943,640 records in its verified index."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'qTsNEjBgSvQruOcZPuepR';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Ransomware.live supports an Akira ransomware/leak-site claim against Farmatodo. Public evidence does not confirm encryption, outage, or data authenticity.',
	source_id = '1KzXh1kzuyhWk66W4pMP8',
	updated_at = now()
WHERE incident_id = 'ok0hkugef_sg0tJv6QCs0'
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
	exposed_data_types = '["sensitive_data_unspecified", "employee_or_user_credentials_claimed"]'::jsonb,
	impact_description = 'Akira listed Farmatodo on its leak-site/tracker entry. Public evidence supports the ransomware/extortion claim and third-party credential context, but no official statement, validated leaked files, encryption evidence, or service disruption was found.',
	updated_at = now()
WHERE incident_id = 'ok0hkugef_sg0tJv6QCs0';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Akira claim against a major private pharmacy/retail company could be material if authentic, but data exposure, encryption and service impact remain unconfirmed.',
	updated_at = now()
WHERE incident_id = 'ok0hkugef_sg0tJv6QCs0';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not publicly established for the Farmatodo/Akira claim.',
	confidence_level = 'low',
	source_id = '1KzXh1kzuyhWk66W4pMP8',
	updated_at = now()
WHERE incident_id = 'ok0hkugef_sg0tJv6QCs0'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = '1KzXh1kzuyhWk66W4pMP8',
	attribution_basis = 'actor_claim',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'akira',
	updated_at = now()
WHERE incident_id = 'ok0hkugef_sg0tJv6QCs0';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://www.ransomware.live/id/ZmFybWF0b2RvLmNvbUBha2lyYQ==',
	missing_evidence_items = '["Official Farmatodo statement", "Validated leaked files", "Evidence of encryption or service outage", "Initial access vector"]'::jsonb,
	conflicting_evidence_items = '[]'::jsonb,
	updated_at = now()
WHERE incident_id = 'ok0hkugef_sg0tJv6QCs0';

UPDATE incident_evidence_sources
SET
	source_category = 'social_media',
	evidence_purpose = 'primary',
	confidence_level = 'low',
	uncertainty_explanation = 'Single social-media source; supports the existence of a public claim but not incident authenticity or impact.',
	updated_at = now()
WHERE id = 'yGyYohByU0r_A6hPrrkUt';

UPDATE incident_classifications
SET
	confidence_level = 'low',
	rationale = 'The available source is a single public social-media claim against PNB/CPNB. It does not validate data authenticity, technical compromise, or operational impact.',
	source_id = 'yGyYohByU0r_A6hPrrkUt',
	updated_at = now()
WHERE incident_id = 'yC9mE1ejGFUg0IC43kjrQ'
	AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_impacted = NULL,
	people_impacted = NULL,
	systems_impacted = NULL,
	confidentiality_impacted = NULL,
	integrity_impacted = false,
	availability_impacted = false,
	service_disrupted = false,
	service_availability_impacted = false,
	impact_description = 'A single social-media source claims an attack against the Policia Nacional Bolivariana/CPNB. No public victim statement, dataset validation, leaked-field detail, technical compromise evidence, or service disruption was found.',
	updated_at = now()
WHERE incident_id = 'yC9mE1ejGFUg0IC43kjrQ';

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
	rationale = 'The victim is a critical law-enforcement body, so the potential impact is meaningful, but current public evidence is only a low-confidence social-media claim.',
	updated_at = now()
WHERE incident_id = 'yC9mE1ejGFUg0IC43kjrQ';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'No initial access vector identified; evidence is limited to a public social-media claim.',
	confidence_level = 'low',
	source_id = 'yGyYohByU0r_A6hPrrkUt',
	updated_at = now()
WHERE incident_id = 'yC9mE1ejGFUg0IC43kjrQ'
	AND is_primary = true;

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Ransomware.live and secondary reporting support a RansomEXX ransomware/leak-site claim against Grupo/Laboratorios Vargas; public evidence does not confirm encryption or operational outage.',
	source_id = 'zl1Ar-YFlaM07ZFyuW6Vg',
	updated_at = now()
WHERE incident_id = 'Rcx-WXjotD5VOXd0y6Lxz'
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
	exposed_file_types = '["37.6_gb_claimed"]'::jsonb,
	impact_description = 'RansomEXX listed Grupo/Laboratorios Vargas as a ransomware/leak-site victim. Security CHU reported that the group published 37.6 GB allegedly from the laboratory. Public evidence supports the claim and claimed size, but not data authenticity, encryption, or service outage.',
	updated_at = now()
WHERE incident_id = 'Rcx-WXjotD5VOXd0y6Lxz';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'RansomEXX leak-site claim against a pharmaceutical company is publicly corroborated and includes a 37.6 GB claimed size, but leaked-data authenticity and operational impact are not independently confirmed.',
	updated_at = now()
WHERE incident_id = 'Rcx-WXjotD5VOXd0y6Lxz';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established by public sources; available evidence is a ransomware/leak-site claim.',
	confidence_level = 'low',
	source_id = 'zl1Ar-YFlaM07ZFyuW6Vg',
	updated_at = now()
WHERE incident_id = 'Rcx-WXjotD5VOXd0y6Lxz'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'zl1Ar-YFlaM07ZFyuW6Vg',
	attribution_basis = 'actor_claim',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'ransomexx',
	updated_at = now()
WHERE incident_id = 'Rcx-WXjotD5VOXd0y6Lxz';

UPDATE victims
SET
	public_service = false,
	updated_at = now()
WHERE id = 'b_AgGiTh1BTV5qivxYUlp';

UPDATE incident_victims
SET
	public_service = false,
	updated_at = now()
WHERE incident_id = 'Rcx-WXjotD5VOXd0y6Lxz'
	AND victim_id = 'b_AgGiTh1BTV5qivxYUlp';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://www.security-chu.com/2024/12/venezuela-laboratorios-vargas-ha-sido.html',
	missing_evidence_items = '["Official Grupo/Laboratorios Vargas statement", "Independent validation of the alleged 37.6 GB dataset", "Evidence of encryption or operational outage", "Initial access vector"]'::jsonb,
	conflicting_evidence_items = '["Sources vary between 21 December 2024 leak-site publication and later tracker discovery dates."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'Rcx-WXjotD5VOXd0y6Lxz';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Hackmanac, BreachSense and RedPacket Security support a FunkSec ransomware/leak-site claim against La Mundial de Seguros. Public evidence does not confirm encryption, outage, or data authenticity.',
	source_id = 'audit-src-lamundial-breachsense-20260705',
	updated_at = now()
WHERE incident_id = 'sgf5Vxt1KYeSkhSxSgcue'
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
	exposed_data_types = '["names_claimed", "email_addresses_claimed", "phone_numbers_claimed", "hashed_passwords_claimed"]'::jsonb,
	impact_description = 'FunkSec listed La Mundial de Seguros as a ransomware/leak-site victim. Public trackers and RedPacket reporting support the claim and alleged sensitive fields, but no official statement, independent dataset validation, encryption evidence, or service disruption was found.',
	updated_at = now()
WHERE incident_id = 'sgf5Vxt1KYeSkhSxSgcue';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Ransomware/leak-site claim against an insurer could involve sensitive customer or user data, but the available public evidence does not validate dataset authenticity or operational impact.',
	updated_at = now()
WHERE incident_id = 'sgf5Vxt1KYeSkhSxSgcue';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established by public sources; available evidence is a FunkSec leak-site/tracker claim.',
	confidence_level = 'low',
	source_id = 'audit-src-lamundial-breachsense-20260705',
	updated_at = now()
WHERE incident_id = 'sgf5Vxt1KYeSkhSxSgcue'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'audit-src-lamundial-breachsense-20260705',
	attribution_basis = 'actor_claim',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'funksec',
	updated_at = now()
WHERE incident_id = 'sgf5Vxt1KYeSkhSxSgcue';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://www.breachsense.com/breaches/la-mundial-de-seguros-data-breach/',
	missing_evidence_items = '["Official La Mundial de Seguros statement", "Independent validation of alleged leaked fields", "Evidence of encryption or operational outage", "Initial access vector"]'::jsonb,
	conflicting_evidence_items = '[]'::jsonb,
	updated_at = now()
WHERE incident_id = 'sgf5Vxt1KYeSkhSxSgcue';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Ransomware.live and ccinfo.nl support a Brain Cipher ransomware/leak-site claim against Estar Seguros. Public evidence does not confirm encryption, outage, or data authenticity.',
	source_id = 'kWyvKpw-SfjlkdlMwgGaB',
	updated_at = now()
WHERE incident_id = 'yDe8rVkO47Pc8XPtqUHk5'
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
	exposed_file_types = '["230_gb_claimed"]'::jsonb,
	impact_description = 'Brain Cipher listed Estar Seguros as a ransomware/leak-site victim and claimed possession of roughly 230 GB of data. Public evidence supports the actor claim, but no official statement, validated leaked files, encryption evidence, or service disruption was found.',
	updated_at = now()
WHERE incident_id = 'yDe8rVkO47Pc8XPtqUHk5';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Brain Cipher ransomware/leak-site claim against an insurer is publicly tracked and includes a 230 GB claimed size, but leaked data, encryption and operational impact remain unconfirmed.',
	updated_at = now()
WHERE incident_id = 'yDe8rVkO47Pc8XPtqUHk5';

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector not established by public sources; available evidence is a Brain Cipher leak-site/tracker claim.',
	confidence_level = 'low',
	source_id = 'kWyvKpw-SfjlkdlMwgGaB',
	updated_at = now()
WHERE incident_id = 'yDe8rVkO47Pc8XPtqUHk5'
	AND is_primary = true;

UPDATE incident_attackers
SET
	claim_source_id = 'kWyvKpw-SfjlkdlMwgGaB',
	attribution_basis = 'actor_claim',
	attribution_confidence = 'medium',
	observed_malware_type = 'ransomware',
	observed_malware_family = 'brain_cipher',
	observed_variant = 'lockbit_3_based',
	updated_at = now()
WHERE incident_id = 'yDe8rVkO47Pc8XPtqUHk5';

UPDATE incident_verifications
SET
	strongest_source_url = 'https://ransomware.live/id/RXN0YXIgU2VndXJvcywgUy5BLkBCcmFpbkNpcGhlcg',
	missing_evidence_items = '["Official Estar Seguros statement", "Independent validation of the alleged 230 GB dataset", "Evidence of encryption or operational outage", "Initial access vector"]'::jsonb,
	conflicting_evidence_items = '["Minor date variance across trackers, likely reporting/discovery date differences."]'::jsonb,
	updated_at = now()
WHERE incident_id = 'yDe8rVkO47Pc8XPtqUHk5';

WITH touched_incidents(id) AS (
	VALUES
		('bpA4xfL2qhFtWkbVUD4Wh'),
		('zQ-WNupgcJNafnEQ5mj8X'),
		('T9lpRuxr4raFg57LPuaoA'),
		('wxNW_F-CnDGVwIoTMux9c'),
		('qTsNEjBgSvQruOcZPuepR'),
		('ok0hkugef_sg0tJv6QCs0'),
		('yC9mE1ejGFUg0IC43kjrQ'),
		('Rcx-WXjotD5VOXd0y6Lxz'),
		('sgf5Vxt1KYeSkhSxSgcue'),
		('yDe8rVkO47Pc8XPtqUHk5')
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
