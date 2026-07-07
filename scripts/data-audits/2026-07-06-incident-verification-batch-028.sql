BEGIN;

-- Manual audit batch 028.
-- Scope: .tmp/manual-incident-audit/batch-028.json.

-- Source metadata normalization.
UPDATE incident_evidence_sources
SET
	source_category = CASE id WHEN '6jnk5TqAjTciMedpgM0zs' THEN 'security_research'::source_category ELSE source_category END,
	supported_claims = CASE id
		WHEN 'Cll0-MkbTUiDp0z7bIOKC' THEN '["TeamHDP obtained more than 5000 confidential files", "Junta Permanente de Evaluacion de la Armada Bolivariana affected", "First 500 files were published through Dataconfirmada", "Reported exposed data includes Guardia de Honor, DGCIM, SEBIN and high-level officials"]'::jsonb
		WHEN 'LPEbI_EeidrnBYuny1kQr' THEN '["TeamHDP claimed more than 5000 confidential files", "Armada Bolivariana evaluation board documents", "First public tranche reported by Dataconfirmada"]'::jsonb
		WHEN '7rf7V0QcsuXx4O6DTLT-2' THEN '["El Universal Twitter account was hacked", "Account was used to promote Goblintown/Goblintowm NFT scam", "IPYS issued a press-freedom alert"]'::jsonb
		WHEN 'Mkb_g-mU8hbWorFySu-LS' THEN '["El Universal Twitter account compromised on June 4, 2022", "Account had about 5.1 million followers", "Attacker changed display name to goblintown.wtf", "Phishing URL was linked from the account", "At least one user claimed loss of 10 NFTs"]'::jsonb
		WHEN 'G_t28LU8AMNePncVqpnuu' THEN '["El Universal Twitter account hacked", "Fake NFT scam promoted", "Modus operandi similar to other Venezuelan account takeovers"]'::jsonb
		WHEN 'vuCPS4SO_itwO5xfasWR9' THEN '["UNEXCA listed as Bl@Ckt0r victim", "Victim domain unexca.edu.ve", "Weekly ransomware/cyberattack roundup"]'::jsonb
		WHEN 'gsGlRe7MfGEvi9CbyHBed' THEN '["unexca-edu-ve listed as Blacktor victim", "Ransomware tracker entry", "Discovery date December 30, 2021"]'::jsonb
		WHEN '6jnk5TqAjTciMedpgM0zs' THEN '["360 ransomware report lists Bl@ckt0r as a new double-extortion family", "Unexca.edu.ve appears in the December 2021 victim list"]'::jsonb
		WHEN '5o03JWJfojkxs_W4rwtZ6' THEN '["dusa.com.ve listed as LockBit2 victim", "Discovery date October 8, 2021", "Ransomware tracker listing only"]'::jsonb
		WHEN 'FjSGKF2qrro_MPuEM7lgp' THEN '["Government described Banco de Venezuela platform incident as sabotage/terrorist attack", "Users could not perform normal operations"]'::jsonb
		WHEN '74lwH0Qp3qurHLiFfYihe' THEN '["Government said Banco de Venezuela suffered a massive hack", "Statement claimed attempted disappearance or alteration of banking data", "Services were in gradual recovery"]'::jsonb
		WHEN 'SF1KpwKdENHowafIcETlB' THEN '["Banco de Venezuela warned some transactions might not appear immediately", "Bank said in-transit movements would be loaded progressively", "Users reported balance and transaction issues"]'::jsonb
		WHEN 'ZJkMBdnk02bVLO_3uSZkF' THEN '["Banco de Venezuela users reported platform still down on October 1", "Efecto Cocuyo reported instability lasting seven days", "Users complained of missing positive balances"]'::jsonb
		WHEN 'jB17mCnkZb-o8db0-M7EV' THEN '["Official Banco de Venezuela archived tweet", "Bank acknowledged restoration work for channels and financial services"]'::jsonb
		WHEN 'zrauAoYmwMcfz2WnsSrWJ' THEN '["TeamHDP exposed confidential DGCIM/SEBIN activity information", "Names, profiles, locations, tasks and work plans were described", "Documents were posted as leaked reports"]'::jsonb
		WHEN 'nwUZ9cRxUM1CVdiD06TaO' THEN '["TeamHDP breached DGCIM databases", "Information about alleged Hezbollah agents in Venezuela was reported", "DGCIM was the primary intelligence victim"]'::jsonb
		WHEN 'Qd-2O1XTQbFicEQMSTgxt' THEN '["cenco-zotti.com listed as LockBit2 victim", "Discovery date September 10, 2021", "Ransomware tracker listing only"]'::jsonb
		WHEN 'uy7yvdU8D5SPXDp8sgN5J' THEN '["ransomware.live victims CSV contains cenco-zotti.com, lockbit2 and timestamp 2021-09-10"]'::jsonb
		WHEN '6CpsfQhtWUe3c-UdE0S3f' THEN '["TeamHDP breached TSJ internal messaging system", "Mass messages were sent to judges", "TSJ personnel data was reportedly downloaded", "Date August 16, 2021"]'::jsonb
		WHEN '4MKjgFW5vk3jTFWPlpQlB' THEN '["TeamHDP reportedly hacked TSJ database", "Messages to judges demanded freedom for political prisoners"]'::jsonb
		WHEN 'Ylhk4iO4N9YM2jm6vVkGJ' THEN '["ESET documented the Bandidos spying campaign", "90 percent of detections were in Venezuela", "More than 200 malware-dropper detections in Venezuela in 2021", "Targets were corporate networks across several sectors", "Initial access used malicious emails with PDF attachments"]'::jsonb
		WHEN 'fPzWBTPELp9pLnLh5PMG9' THEN '["ESET press release on Bandidos campaign in Venezuela", "Bandook steals sensitive documents and credentials", "Delivery via malicious emails with PDF attachments and shortened links"]'::jsonb
		WHEN 'A4KZK30OOqnSufUJ9Tkg-' THEN '["The Hacker News corroborates ESET Bandidos/Bandook reporting", "Corporate networks in Latin America were targeted"]'::jsonb
		WHEN '8MT12tzLXaZZZzwVrntGc' THEN '["Maiquetia airport flight information screens showed Maduro dictador", "Incident reported July 6/8, 2021", "Security agencies investigated"]'::jsonb
		WHEN 'bs_iZgqsmuQ1TpQRCp2rj' THEN '["Porlamar and Maiquetia airport screens displayed Maduro-Dictador and DEA", "El Diario verified the event as true", "ThePinguinHDP account claimed the action", "A person was detained by SEBIN in Nueva Esparta"]'::jsonb
		WHEN 'xkJUkJ4KqBmGAQodylvnZ' THEN '["SEBIN detained a man over the airport screen hack", "Incident involved Nueva Esparta airport screens"]'::jsonb
		ELSE supported_claims
	END,
	updated_at = now()
WHERE id IN (
	'Cll0-MkbTUiDp0z7bIOKC',
	'LPEbI_EeidrnBYuny1kQr',
	'7rf7V0QcsuXx4O6DTLT-2',
	'Mkb_g-mU8hbWorFySu-LS',
	'G_t28LU8AMNePncVqpnuu',
	'vuCPS4SO_itwO5xfasWR9',
	'gsGlRe7MfGEvi9CbyHBed',
	'6jnk5TqAjTciMedpgM0zs',
	'5o03JWJfojkxs_W4rwtZ6',
	'FjSGKF2qrro_MPuEM7lgp',
	'74lwH0Qp3qurHLiFfYihe',
	'SF1KpwKdENHowafIcETlB',
	'ZJkMBdnk02bVLO_3uSZkF',
	'jB17mCnkZb-o8db0-M7EV',
	'zrauAoYmwMcfz2WnsSrWJ',
	'nwUZ9cRxUM1CVdiD06TaO',
	'Qd-2O1XTQbFicEQMSTgxt',
	'uy7yvdU8D5SPXDp8sgN5J',
	'6CpsfQhtWUe3c-UdE0S3f',
	'4MKjgFW5vk3jTFWPlpQlB',
	'Ylhk4iO4N9YM2jm6vVkGJ',
	'fPzWBTPELp9pLnLh5PMG9',
	'A4KZK30OOqnSufUJ9Tkg-',
	'8MT12tzLXaZZZzwVrntGc',
	'bs_iZgqsmuQ1TpQRCp2rj',
	'xkJUkJ4KqBmGAQodylvnZ'
);

-- TeamHDP leaks/intrusions.
UPDATE incident_classifications
SET
	confidence_level = CASE incident_id WHEN 'IxmdRxD8qwJv7I4PAbB34' THEN 'medium'::confidence_level ELSE 'high'::confidence_level END,
	rationale = CASE incident_id
		WHEN 'UtEfx9noKIrz-w9RUZGW9' THEN 'Public media reported a TeamHDP leak of confidential Armada/defense files, with a first tranche published through Dataconfirmada.'
		WHEN '5xd-GbXZCXHIOY7XjyAU0' THEN 'CyberShafarat/Infobae/DataConfirmada report a TeamHDP DGCIM/counterintelligence data leak.'
		ELSE 'TeamHDP reportedly breached TSJ internal messaging and downloaded personnel data; public proof is media/security reporting, not an official victim confirmation.'
	END,
	source_id = CASE incident_id
		WHEN 'UtEfx9noKIrz-w9RUZGW9' THEN 'Cll0-MkbTUiDp0z7bIOKC'
		WHEN '5xd-GbXZCXHIOY7XjyAU0' THEN 'audit-src-5xd-GbXZCXHIOY7XjyAU0-5'
		WHEN 'IxmdRxD8qwJv7I4PAbB34' THEN '6CpsfQhtWUe3c-UdE0S3f'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN ('UtEfx9noKIrz-w9RUZGW9', '5xd-GbXZCXHIOY7XjyAU0', 'IxmdRxD8qwJv7I4PAbB34') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access vector is not public in the available reporting.',
	confidence_level = 'unknown',
	source_id = NULL,
	updated_at = now()
WHERE incident_id IN ('UtEfx9noKIrz-w9RUZGW9', '5xd-GbXZCXHIOY7XjyAU0', 'IxmdRxD8qwJv7I4PAbB34') AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = CASE incident_id
		WHEN 'IxmdRxD8qwJv7I4PAbB34' THEN NULL
		ELSE true
	END,
	confidentiality_impacted = true,
	integrity_impacted = CASE incident_id WHEN 'IxmdRxD8qwJv7I4PAbB34' THEN true ELSE false END,
	availability_impacted = false,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	service_disrupted = false,
	exposed_record_count = NULL,
	affected_system_types = CASE incident_id
		WHEN 'UtEfx9noKIrz-w9RUZGW9' THEN '["defense_information_systems_claimed"]'::jsonb
		WHEN '5xd-GbXZCXHIOY7XjyAU0' THEN '["counterintelligence_database", "military_intelligence_records"]'::jsonb
		ELSE '["internal_messaging_system", "personnel_database_claimed"]'::jsonb
	END,
	exposed_data_types = CASE incident_id
		WHEN 'UtEfx9noKIrz-w9RUZGW9' THEN '["military_personnel_records", "intelligence_records", "personal_identifiable_information", "internal_documents", "defense_assessment_files"]'::jsonb
		WHEN '5xd-GbXZCXHIOY7XjyAU0' THEN '["agent_profiles", "locations", "tasks", "work_plans", "alleged_foreign_operation_records", "counterintelligence_records"]'::jsonb
		ELSE '["court_personnel_data_claimed", "court_collaborator_data_claimed", "internal_messaging_records"]'::jsonb
	END,
	impact_description = CASE incident_id
		WHEN 'UtEfx9noKIrz-w9RUZGW9' THEN 'TeamHDP claimed more than 5000 confidential defense files from the Armada Bolivariana evaluation board. Infobae reported that the first 500 files were published through Dataconfirmada. The exact authenticity of every file remains unconfirmed by the government.'
		WHEN '5xd-GbXZCXHIOY7XjyAU0' THEN 'Public reporting describes leaked DGCIM/counterintelligence records, including profiles, locations, tasks and alleged foreign-operation materials. Reporting corroborates publication of records, while official confirmation remains absent.'
		ELSE 'TeamHDP reportedly breached the TSJ internal messaging system, sent mass messages to judges, and claimed to download personnel/collaborator data. No official or forensic confirmation of the full dataset was found.'
	END,
	updated_at = now()
WHERE incident_id IN ('UtEfx9noKIrz-w9RUZGW9', '5xd-GbXZCXHIOY7XjyAU0', 'IxmdRxD8qwJv7I4PAbB34');

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'IxmdRxD8qwJv7I4PAbB34' THEN 'high'::incident_severity_level ELSE 'high'::incident_severity_level END,
	functional_impact = CASE incident_id WHEN 'IxmdRxD8qwJv7I4PAbB34' THEN 'minimal'::functional_impact ELSE 'none'::functional_impact END,
	information_impact = 'government_sensitive',
	recoverability = 'not_recoverable',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = CASE incident_id WHEN 'IxmdRxD8qwJv7I4PAbB34' THEN 'medium'::confidence_level ELSE 'high'::confidence_level END,
	rationale = 'Government-sensitive data leak or claimed leak affecting defense/intelligence/judicial systems; public data publication is strongest for the Armada/DGCIM cases.',
	updated_at = now()
WHERE incident_id IN ('UtEfx9noKIrz-w9RUZGW9', '5xd-GbXZCXHIOY7XjyAU0', 'IxmdRxD8qwJv7I4PAbB34');

-- El Universal account takeover: initial compromise method is unknown; the
-- post-compromise activity was an NFT phishing/scam.
UPDATE victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE id = 'c2oM9DFu9CZbsoIt4hryX';

UPDATE incident_victims
SET criticality = 'important', public_service = false, updated_at = now()
WHERE incident_id = 'm4gbJkgk3rEA1rMW9tuzW' AND victim_id = 'c2oM9DFu9CZbsoIt4hryX';

UPDATE incident_classifications
SET
	source_id = '7rf7V0QcsuXx4O6DTLT-2',
	rationale = 'Verified compromise of the outlet Twitter account, later used to distribute a fake NFT/phishing scam.',
	updated_at = now()
WHERE incident_id = 'm4gbJkgk3rEA1rMW9tuzW' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access method for the Twitter account takeover is not public; post-compromise tweets linked to a fake Goblintown NFT phishing site.',
	confidence_level = 'unknown',
	source_id = 'Mkb_g-mU8hbWorFySu-LS',
	updated_at = now()
WHERE incident_id = 'm4gbJkgk3rEA1rMW9tuzW' AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = false,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = true,
	service_availability_impacted = false,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = false,
	affected_system_types = '["twitter_account", "social_media_presence"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'El Universal Twitter account was taken over and used to promote a fake Goblintown/Goblintowm NFT phishing site. CryptoSlate reported a user claim of 10 NFTs stolen; no internal El Universal data exposure was reported.',
	updated_at = now()
WHERE incident_id = 'm4gbJkgk3rEA1rMW9tuzW';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'multiple_users',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Confirmed official media-account takeover and scam exposure to followers, without confirmed internal data breach or service disruption.',
	updated_at = now()
WHERE incident_id = 'm4gbJkgk3rEA1rMW9tuzW';

-- Ransomware/leak-site claims.
UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'ransomware',
	confidence_level = 'medium',
	rationale = 'Public ransomware/leak-site tracker or ransomware report identifies the victim as part of a ransomware/extortion campaign; victim-side confirmation remains unavailable.',
	source_id = CASE incident_id
		WHEN 'vk4PihG4SEcsLET7wuBhN' THEN '6jnk5TqAjTciMedpgM0zs'
		WHEN 'k8NVJo5ewtmkOzNO8yEh-' THEN '5o03JWJfojkxs_W4rwtZ6'
		WHEN 'iyhuKwhkyYDNo5Zo7Yz1j' THEN 'Qd-2O1XTQbFicEQMSTgxt'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN ('vk4PihG4SEcsLET7wuBhN', 'k8NVJo5ewtmkOzNO8yEh-', 'iyhuKwhkyYDNo5Zo7Yz1j') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Ransomware/extortion claim; initial access vector is not public.',
	confidence_level = 'unknown',
	source_id = NULL,
	updated_at = now()
WHERE incident_id IN ('vk4PihG4SEcsLET7wuBhN', 'k8NVJo5ewtmkOzNO8yEh-', 'iyhuKwhkyYDNo5Zo7Yz1j') AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	confidentiality_impacted = true,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	data_impacted = true,
	systems_impacted = NULL,
	people_impacted = CASE incident_id WHEN 'vk4PihG4SEcsLET7wuBhN' THEN true ELSE NULL END,
	money_impacted = NULL,
	service_availability_impacted = false,
	service_disrupted = false,
	affected_system_types = '[]'::jsonb,
	exposed_data_types = CASE incident_id
		WHEN 'vk4PihG4SEcsLET7wuBhN' THEN '["university_documents_claimed", "database_claimed"]'::jsonb
		ELSE '["corporate_data_claimed"]'::jsonb
	END,
	exposed_file_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'vk4PihG4SEcsLET7wuBhN' THEN 'Bl@Ckt0r/Blacktor ransomware trackers and a 360 ransomware report list UNEXCA/unexca.edu.ve as a victim. The claimed 14 GB / 11000 documents remain unverified by the university.'
		WHEN 'k8NVJo5ewtmkOzNO8yEh-' THEN 'Ransomware.live lists dusa.com.ve as a LockBit2 victim on October 8, 2021. No official statement, leak validation, data categories or operational impact were found.'
		ELSE 'Ransomware.live lists cenco-zotti.com as a LockBit2 victim on September 10, 2021. No official statement, leak validation, data categories or operational impact were found.'
	END,
	updated_at = now()
WHERE incident_id IN ('vk4PihG4SEcsLET7wuBhN', 'k8NVJo5ewtmkOzNO8yEh-', 'iyhuKwhkyYDNo5Zo7Yz1j');

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = CASE incident_id WHEN 'vk4PihG4SEcsLET7wuBhN' THEN 'suspected'::information_impact ELSE 'proprietary_data'::information_impact END,
	recoverability = 'extended',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Ransomware/extortion listing corroborated by public trackers or reports, but without official confirmation or validated operational impact.',
	updated_at = now()
WHERE incident_id IN ('vk4PihG4SEcsLET7wuBhN', 'k8NVJo5ewtmkOzNO8yEh-', 'iyhuKwhkyYDNo5Zo7Yz1j');

UPDATE incident_attackers
SET
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = CASE incident_id
		WHEN 'vk4PihG4SEcsLET7wuBhN' THEN 'gsGlRe7MfGEvi9CbyHBed'
		WHEN 'k8NVJo5ewtmkOzNO8yEh-' THEN '5o03JWJfojkxs_W4rwtZ6'
		WHEN 'iyhuKwhkyYDNo5Zo7Yz1j' THEN 'Qd-2O1XTQbFicEQMSTgxt'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN ('vk4PihG4SEcsLET7wuBhN', 'k8NVJo5ewtmkOzNO8yEh-', 'iyhuKwhkyYDNo5Zo7Yz1j');

-- Banco de Venezuela: service/data-integrity incident, not a leak.
UPDATE incident_date_summaries
SET publicly_reported_at = '2021-09-17', attacker_claimed_at = NULL, updated_at = now()
WHERE incident_id = 'f2FjqgqffnxCQajaprD-f';

UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'banking_platform_outage_or_service_disruption',
	confidence_level = 'high',
	rationale = 'Official and media sources document a major banking platform outage and data-integrity concern; no ransomware or exfiltration was confirmed.',
	source_id = 'jB17mCnkZb-o8db0-M7EV',
	updated_at = now()
WHERE incident_id = 'f2FjqgqffnxCQajaprD-f' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Government and bank sources described sabotage/hackeo masivo, but the technical initial access vector was not public.',
	confidence_level = 'unknown',
	source_id = '74lwH0Qp3qurHLiFfYihe',
	updated_at = now()
WHERE incident_id = 'f2FjqgqffnxCQajaprD-f' AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = true,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = '["online_banking", "mobile_banking", "point_of_sale_payments", "bank_transfers", "customer_account_services"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Banco de Venezuela suffered a major platform outage beginning around September 15-17, 2021. Government/bank statements described sabotage or massive hacking and promised account-data integrity; users reported prolonged service instability, missing balances and transaction display problems. No public source confirms ransomware or data exfiltration.',
	updated_at = now()
WHERE incident_id = 'f2FjqgqffnxCQajaprD-f';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'denial_critical',
	information_impact = 'integrity_loss',
	recoverability = 'extended',
	affected_scope = 'multiple_users',
	critical_service_impact = 'disrupted',
	public_confidence_impact = 'significant',
	confidence_level = 'high',
	rationale = 'Major state-bank service outage with reported data/transaction integrity problems and broad customer impact; no confirmed confidentiality breach.',
	updated_at = now()
WHERE incident_id = 'f2FjqgqffnxCQajaprD-f';

UPDATE incident_attackers
SET
	incident_role = 'unknown',
	attribution_confidence = 'low',
	attribution_basis = 'media_report',
	claim_source_id = NULL,
	updated_at = now()
WHERE incident_id = 'f2FjqgqffnxCQajaprD-f';

-- Bandidos/Bandook campaign.
UPDATE incidents
SET incident_status = 'resolved', updated_at = now()
WHERE id = 'vnNnWMyZEUs-2cdl6WPkO';

UPDATE incident_classifications
SET
	category = 'malicious_code',
	subcategory = 'spyware_remote_access_trojan',
	confidence_level = 'high',
	rationale = 'ESET documented Bandook malware/Bandidos espionage activity against corporate networks in Venezuela.',
	source_id = 'Ylhk4iO4N9YM2jm6vVkGJ',
	updated_at = now()
WHERE incident_id = 'vnNnWMyZEUs-2cdl6WPkO' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'email_phishing',
	vector_detail = 'ESET reports malicious emails with PDF attachments containing links to download compressed archives that install Bandook.',
	confidence_level = 'high',
	source_id = 'Ylhk4iO4N9YM2jm6vVkGJ',
	updated_at = now()
WHERE incident_id = 'vnNnWMyZEUs-2cdl6WPkO' AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = true,
	exfiltration_confirmed = true,
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	service_disrupted = false,
	affected_system_types = '["corporate_workstations", "corporate_networks", "infected_windows_hosts"]'::jsonb,
	exposed_data_types = '["credentials", "sensitive_documents", "system_information", "screenshots", "audio_recordings", "webcam_video"]'::jsonb,
	impact_description = 'ESET documented the Bandidos campaign using Bandook against corporate networks in Venezuela, with more than 200 dropper detections in 2021 and capabilities to steal credentials/documents, capture screenshots, and record audio/video.',
	updated_at = now()
WHERE incident_id = 'vnNnWMyZEUs-2cdl6WPkO';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'credentials',
	recoverability = 'extended',
	affected_scope = 'cross_sector',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Verified spyware/RAT campaign with credential and document theft capabilities across multiple Venezuelan corporate sectors.',
	updated_at = now()
WHERE incident_id = 'vnNnWMyZEUs-2cdl6WPkO';

UPDATE attackers
SET actor_form = 'unknown', motivation = 'espionage', updated_at = now()
WHERE id = 'ypR_YWvGSJJY-o5u3hwZL';

UPDATE incident_attackers
SET
	attribution_confidence = 'medium',
	attribution_basis = 'researcher_assessment',
	claim_source_id = 'Ylhk4iO4N9YM2jm6vVkGJ',
	updated_at = now()
WHERE incident_id = 'vnNnWMyZEUs-2cdl6WPkO';

-- Airport flight-information screens.
UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'unauthorised_modification_of_information',
	confidence_level = 'high',
	rationale = 'Public reporting and fact-checking confirm unauthorized modification of flight-information screens at Maiquetia and Porlamar.',
	source_id = 'bs_iZgqsmuQ1TpQRCp2rj',
	updated_at = now()
WHERE incident_id = 'kntYvGJCHQ9uzqYrbLQaB' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Unauthorized network/web access to airport flight-information display systems; reporting describes sabotage via the airport Internet/network.',
	confidence_level = 'medium',
	source_id = 'bs_iZgqsmuQ1TpQRCp2rj',
	updated_at = now()
WHERE incident_id = 'kntYvGJCHQ9uzqYrbLQaB' AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = false,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = false,
	money_impacted = false,
	service_availability_impacted = false,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = false,
	affected_system_types = '["flight_information_display_systems", "airport_public_screens"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Flight-information screens at Maiquetia and Porlamar displayed political messages. Reporting verifies content integrity compromise and subsequent detentions, with no reported data theft or meaningful flight-operation interruption.',
	updated_at = now()
WHERE incident_id = 'kntYvGJCHQ9uzqYrbLQaB';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'multiple_systems',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Verified public-screen content integrity incident at two airports; no confirmed flight disruption or data breach.',
	updated_at = now()
WHERE incident_id = 'kntYvGJCHQ9uzqYrbLQaB';

UPDATE incident_attackers
SET
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = 'bs_iZgqsmuQ1TpQRCp2rj',
	updated_at = now()
WHERE incident_id = 'kntYvGJCHQ9uzqYrbLQaB';

COMMIT;
