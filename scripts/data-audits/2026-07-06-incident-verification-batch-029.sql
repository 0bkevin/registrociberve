BEGIN;

-- Manual audit batch 029.
-- Scope: .tmp/manual-incident-audit/batch-029.json.

-- Media/civil-society outlets are public-interest targets, but not public
-- services in the strict critical-infrastructure sense.
UPDATE victims
SET
	criticality = 'important',
	public_service = false,
	victim_kind = CASE id WHEN 'WnLoUsHkFEhCt6uVskeKa' THEN 'person'::victim_kind ELSE victim_kind END,
	updated_at = now()
WHERE id IN (
	'd8O5_wR1nFUDa3-TDpe4G',
	'LfJ911ZSOwRIECv2XVIM8',
	'23UkYWqYEozqgxt_UT_xR',
	'5ii4xkkSNYrE360oh-rt9',
	'WnLoUsHkFEhCt6uVskeKa'
);

UPDATE incident_victims
SET
	criticality = 'important',
	public_service = false,
	victim_kind = CASE victim_id WHEN 'WnLoUsHkFEhCt6uVskeKa' THEN 'person'::victim_kind ELSE victim_kind END,
	updated_at = now()
WHERE victim_id IN (
	'd8O5_wR1nFUDa3-TDpe4G',
	'LfJ911ZSOwRIECv2XVIM8',
	'23UkYWqYEozqgxt_UT_xR',
	'5ii4xkkSNYrE360oh-rt9',
	'WnLoUsHkFEhCt6uVskeKa'
);

-- Normalize source claims for this batch.
UPDATE incident_evidence_sources
SET
	title = CASE id
		WHEN 'audit-src-ldlp-dgcim-db-destruction-claim-2020-09-1' THEN 'Atacaron base de datos del SEBIN: Los Libertadores de la Patria se atribuyeron el hecho'
		WHEN 'audit-src-ldlp-sebin-db-destruction-claim-2020-03-1' THEN 'Grupo cibernético hackeó las bases de datos del SEBIN y la DGCIM'
		ELSE title
	END,
	publisher_name = CASE id
		WHEN 'audit-src-ldlp-dgcim-db-destruction-claim-2020-09-1' THEN 'Miami Diario'
		WHEN 'audit-src-ldlp-sebin-db-destruction-claim-2020-03-1' THEN 'Por la Calle del Medio'
		ELSE publisher_name
	END,
	supported_claims = CASE id
		WHEN 'audit-src-ldlp-dgcim-db-destruction-claim-2020-09-1' THEN '["Los Libertadores de la Patria claimed attacks against Venezuelan intelligence databases", "DGCIM claim described as a later action than the SEBIN claim", "Claims are public actor statements repeated by media"]'::jsonb
		WHEN 'audit-src-ldlp-dgcim-db-destruction-claim-2020-09-2' THEN '["DGCIM and SEBIN database-entry claims", "No official reaction or independent technical confirmation noted"]'::jsonb
		WHEN 'audit-src-ldlp-sebin-db-destruction-claim-2020-03-1' THEN '["Los Libertadores de la Patria claimed destruction of SEBIN databases", "Actor said the action affected operations for weeks", "Claim repeated by media without technical validation"]'::jsonb
		WHEN 'audit-src-ldlp-sebin-db-destruction-claim-2020-03-2' THEN '["Los Libertadores de la Patria claimed actions against SEBIN and DGCIM", "La Patilla repeated the actor claim", "No independent technical validation"]'::jsonb
		WHEN '9NjFxRjjREHT7RlMUZ53_' THEN '["La Gran Aldea DDoS from September 10 to 12, 2020", "More than 40 hours of impaired availability", "Up to 700 spam visits per minute", "Access to two articles was affected"]'::jsonb
		WHEN 'DpjIXZTsiwsCaMFSy5gMx' THEN '["IPYS documented La Gran Aldea DDoS from September 10 to 12, 2020", "Most requests came from Venezuelan IP addresses", "Up to 700 requests per minute", "Organic reader access was impeded"]'::jsonb
		WHEN 'w3ze_GEXltAWd-2Ce4XwJ' THEN '["El Diario DDoS on July 26, 2020", "Portal offline for about three hours", "More than 18 million requests in less than one hour", "One IP generated about 500000 requests"]'::jsonb
		WHEN 'a2qkZp2ugNcLKvfFw_9xB' THEN '["VE sin Filtro documented state-sponsored phishing against Heroes de la Salud", "CANTV DNS manipulation redirected users to a malicious clone", "Sensitive health-worker registration data was collected"]'::jsonb
		WHEN '-ySLdO_3RXt_kqdt7QdsW' THEN '["Efecto Cocuyo reported phishing against Heroes de la Salud", "Government-linked/CANTV redirection to clone site", "Health workers were targeted during COVID-19"]'::jsonb
		WHEN 'mM_U5O6lyFyoCywdYm06h' THEN '["VE sin Filtro documented phishing against VoluntariosXVenezuela", "CANTV DNS manipulation redirected users to a fake site", "Personal data including national ID, phone and email was collected"]'::jsonb
		WHEN 'fFcdkt3v4bxc0_29zvYaV' THEN '["DFRLab documented publication of personal data from phishing victims", "24 national IDs were checked against CNE records and 22 matched", "Pro-regime accounts published registrant data"]'::jsonb
		WHEN 'LKWbS-Kwq9t2J1ljPhBvx' THEN '["Motherboard reported Venezuelan government phishing of aid volunteers", "Fake VoluntariosXVenezuela page used to collect volunteer data"]'::jsonb
		WHEN 'ORlyUimSlFFupwlB4N12c' THEN '["Freedom House reported attacks against sebastianasinsecretos.com twice in 2019", "One attack followed an article by Sebastiana Barráez about ELN threats", "The journalist continued publishing on other platforms"]'::jsonb
		WHEN 'qEH52zJz6aXegF9R8rZgi' THEN '["Maduro blamed the March 2019 national blackout on a cyberattack and infiltrators", "The claim targeted El Guri and alleged international sabotage"]'::jsonb
		WHEN 'wntm5h09WmSIjU0t8gON_' THEN '["Maduro claimed attacks against the computerized system at Guri and Corpoelec control systems", "Official attribution claimed US capability", "Cyber/electromagnetic/physical phases were alleged"]'::jsonb
		WHEN 'EJt9N3NpOnt-I2uqsjJ4M' THEN '["Freedom House documented DDoS attacks against independent Venezuelan media in 2020", "The report describes likely military or state-linked involvement as probable rather than proven"]'::jsonb
		WHEN 'nL3bS6Kds0X0CITFVoqde' THEN '["El Diario described DDoS as a censorship mechanism against media", "El Diario received more than 18 million requests in less than an hour"]'::jsonb
		WHEN 'bDH5PQc9kBpnWTvnPIYU4' THEN '["Armando.info reported a massive electronic attack", "The portal was made inaccessible beginning March 2, 2019"]'::jsonb
		WHEN 'r_Csem4D7l7CYT7hAc4sZ' THEN '["IPYS report described up to 9 million requests in one hour against Armando.info", "The attack began around March 2, 2019", "No data compromise was reported"]'::jsonb
		ELSE supported_claims
	END,
	uncertainty_explanation = CASE id
		WHEN 'audit-src-ldlp-dgcim-db-destruction-claim-2020-09-1' THEN 'Media report repeats actor claims; no official or forensic validation was found.'
		WHEN 'audit-src-ldlp-sebin-db-destruction-claim-2020-03-1' THEN 'Media report repeats actor claims; no official or forensic validation was found.'
		WHEN 'qEH52zJz6aXegF9R8rZgi' THEN 'Source documents the government allegation, not independent proof of a cyberattack.'
		WHEN 'wntm5h09WmSIjU0t8gON_' THEN 'Official attribution statement; cyber cause remains externally disputed.'
		ELSE uncertainty_explanation
	END,
	updated_at = now()
WHERE id IN (
	'audit-src-ldlp-dgcim-db-destruction-claim-2020-09-1',
	'audit-src-ldlp-dgcim-db-destruction-claim-2020-09-2',
	'audit-src-ldlp-sebin-db-destruction-claim-2020-03-1',
	'audit-src-ldlp-sebin-db-destruction-claim-2020-03-2',
	'9NjFxRjjREHT7RlMUZ53_',
	'DpjIXZTsiwsCaMFSy5gMx',
	'w3ze_GEXltAWd-2Ce4XwJ',
	'a2qkZp2ugNcLKvfFw_9xB',
	'-ySLdO_3RXt_kqdt7QdsW',
	'mM_U5O6lyFyoCywdYm06h',
	'fFcdkt3v4bxc0_29zvYaV',
	'LKWbS-Kwq9t2J1ljPhBvx',
	'ORlyUimSlFFupwlB4N12c',
	'qEH52zJz6aXegF9R8rZgi',
	'wntm5h09WmSIjU0t8gON_',
	'EJt9N3NpOnt-I2uqsjJ4M',
	'nL3bS6Kds0X0CITFVoqde',
	'bDH5PQc9kBpnWTvnPIYU4',
	'r_Csem4D7l7CYT7hAc4sZ'
);

-- LDLP SEBIN/DGCIM claims: preserve as actor claims, not confirmed leaks.
UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'unauthorised_deletion_or_destruction_of_information_claimed',
	confidence_level = 'medium',
	rationale = 'Public sources preserve Los Libertadores de la Patria claims of database compromise/destruction, but not independent technical confirmation.',
	source_id = CASE incident_id
		WHEN 'ldlp-dgcim-db-destruction-claim-2020-09' THEN 'audit-src-ldlp-dgcim-db-destruction-claim-2020-09-1'
		ELSE 'audit-src-ldlp-sebin-db-destruction-claim-2020-03-1'
	END,
	updated_at = now()
WHERE incident_id IN ('ldlp-dgcim-db-destruction-claim-2020-09', 'ldlp-sebin-db-destruction-claim-2020-03') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Claimed database compromise/destruction; technical initial access vector is not public.',
	confidence_level = 'unknown',
	source_id = NULL,
	updated_at = now()
WHERE incident_id IN ('ldlp-dgcim-db-destruction-claim-2020-09', 'ldlp-sebin-db-destruction-claim-2020-03') AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = NULL,
	exfiltration_confirmed = false,
	confidentiality_impacted = true,
	integrity_impacted = true,
	availability_impacted = NULL,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	service_disrupted = false,
	affected_system_types = '["database_claimed", "internal_systems_claimed"]'::jsonb,
	exposed_data_types = CASE incident_id
		WHEN 'ldlp-dgcim-db-destruction-claim-2020-09' THEN '["names_claimed", "salaries_claimed", "aliases_claimed", "locations_claimed", "detention_or_torture_site_references_claimed"]'::jsonb
		ELSE '["names_claimed", "salaries_claimed", "aliases_claimed", "locations_claimed"]'::jsonb
	END,
	impact_description = CASE incident_id
		WHEN 'ldlp-dgcim-db-destruction-claim-2020-09' THEN 'Los Libertadores de la Patria claimed a DGCIM database compromise/destruction and referenced personnel and location data. Public sources repeat the actor claim but do not independently verify destruction, leaked files, or service disruption.'
		ELSE 'Los Libertadores de la Patria claimed destruction of SEBIN databases and weeks of operational disruption. Public sources repeat the actor claim but do not independently verify destruction, leaked files, or service disruption.'
	END,
	updated_at = now()
WHERE incident_id IN ('ldlp-dgcim-db-destruction-claim-2020-09', 'ldlp-sebin-db-destruction-claim-2020-03');

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'unknown',
	information_impact = 'government_sensitive',
	recoverability = 'unknown',
	affected_scope = 'organization',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'High-consequence government-sensitive target and claimed database destruction, but public evidence remains actor/media claim only.',
	updated_at = now()
WHERE incident_id IN ('ldlp-dgcim-db-destruction-claim-2020-09', 'ldlp-sebin-db-destruction-claim-2020-03');

UPDATE incident_attackers
SET
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = CASE incident_id
		WHEN 'ldlp-dgcim-db-destruction-claim-2020-09' THEN 'audit-src-ldlp-dgcim-db-destruction-claim-2020-09-1'
		ELSE 'audit-src-ldlp-sebin-db-destruction-claim-2020-03-1'
	END,
	updated_at = now()
WHERE incident_id IN ('ldlp-dgcim-db-destruction-claim-2020-09', 'ldlp-sebin-db-destruction-claim-2020-03');

-- DDoS / media availability incidents.
UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = CASE incident_id WHEN 'h1xlgiXHX-rD_tmmynI_j' THEN 'website_outage_or_take_down' ELSE 'distributed_denial_of_service' END,
	confidence_level = CASE incident_id WHEN '5TNJ_DuGmxQY47w57QT0Q' THEN 'medium'::confidence_level ELSE 'high'::confidence_level END,
	rationale = CASE incident_id
		WHEN 'h1xlgiXHX-rD_tmmynI_j' THEN 'Freedom House reports attacks that took Sebastiana Barreaz''s site out of circulation; the precise technical method is not public.'
		WHEN '5TNJ_DuGmxQY47w57QT0Q' THEN 'Freedom House describes a pattern of DDoS attacks against independent Venezuelan media in 2020; this is a campaign-level record.'
		ELSE 'Public reporting documents DDoS traffic preventing normal reader access, with no data compromise.'
	END,
	source_id = CASE incident_id
		WHEN 's7OT_fxdSGCYVNRKlOOiu' THEN 'DpjIXZTsiwsCaMFSy5gMx'
		WHEN 'Z979BripPzMqeFyxcivkn' THEN 'w3ze_GEXltAWd-2Ce4XwJ'
		WHEN '5TNJ_DuGmxQY47w57QT0Q' THEN 'EJt9N3NpOnt-I2uqsjJ4M'
		WHEN 'h1xlgiXHX-rD_tmmynI_j' THEN 'ORlyUimSlFFupwlB4N12c'
		WHEN 'Bu5gfIv0xG6XhbXrx2OkK' THEN 'r_Csem4D7l7CYT7hAc4sZ'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN ('s7OT_fxdSGCYVNRKlOOiu', 'Z979BripPzMqeFyxcivkn', '5TNJ_DuGmxQY47w57QT0Q', 'h1xlgiXHX-rD_tmmynI_j', 'Bu5gfIv0xG6XhbXrx2OkK') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = CASE incident_id WHEN 'h1xlgiXHX-rD_tmmynI_j' THEN 'unknown'::incident_vector ELSE 'attrition'::incident_vector END,
	vector_detail = CASE incident_id
		WHEN 'h1xlgiXHX-rD_tmmynI_j' THEN 'Website attack/outage reported by Freedom House; technical method is not public.'
		WHEN 's7OT_fxdSGCYVNRKlOOiu' THEN 'DDoS/attrition traffic, reportedly up to 700 spam visits per minute and mostly from Venezuelan IP addresses.'
		WHEN 'Z979BripPzMqeFyxcivkn' THEN 'DDoS/attrition traffic; El Diario reported more than 18 million requests in less than one hour.'
		WHEN 'Bu5gfIv0xG6XhbXrx2OkK' THEN 'DDoS/attrition traffic; IPYS reported up to 9 million requests in one hour against Armando.info.'
		ELSE 'Campaign-level DDoS/attrition attacks against independent media.'
	END,
	confidence_level = CASE incident_id WHEN 'h1xlgiXHX-rD_tmmynI_j' THEN 'unknown'::confidence_level ELSE 'high'::confidence_level END,
	updated_at = now()
WHERE incident_id IN ('s7OT_fxdSGCYVNRKlOOiu', 'Z979BripPzMqeFyxcivkn', '5TNJ_DuGmxQY47w57QT0Q', 'h1xlgiXHX-rD_tmmynI_j', 'Bu5gfIv0xG6XhbXrx2OkK') AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = false,
	availability_impacted = true,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = CASE incident_id
		WHEN '5TNJ_DuGmxQY47w57QT0Q' THEN '["news_websites", "web_servers"]'::jsonb
		WHEN 'h1xlgiXHX-rD_tmmynI_j' THEN '["personal_news_website"]'::jsonb
		ELSE '["news_website", "web_server"]'::jsonb
	END,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 's7OT_fxdSGCYVNRKlOOiu' THEN 'DDoS traffic made La Gran Aldea effectively inaccessible for more than 40 hours between September 10 and 12, 2020. No data compromise was reported.'
		WHEN 'Z979BripPzMqeFyxcivkn' THEN 'El Diario reported more than 18 million requests in less than one hour and about three hours offline on July 26, 2020. No data compromise was reported.'
		WHEN '5TNJ_DuGmxQY47w57QT0Q' THEN 'Freedom House and media reporting describe a 2020 pattern of DDoS attacks against independent media, including the El Diario case. This campaign-level record represents availability/censorship impact, not data exposure.'
		WHEN 'h1xlgiXHX-rD_tmmynI_j' THEN 'Freedom House reports that attacks took sebastianasinsecretos.com out of circulation during 2019. The journalist continued publishing through other platforms; no data compromise was reported.'
		ELSE 'Armando.info was made inaccessible by a massive DDoS beginning March 2, 2019; IPYS reported up to 9 million requests in one hour. No data compromise was reported.'
	END,
	updated_at = now()
WHERE incident_id IN ('s7OT_fxdSGCYVNRKlOOiu', 'Z979BripPzMqeFyxcivkn', '5TNJ_DuGmxQY47w57QT0Q', 'h1xlgiXHX-rD_tmmynI_j', 'Bu5gfIv0xG6XhbXrx2OkK');

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN 'h1xlgiXHX-rD_tmmynI_j' THEN 'low'::incident_severity_level ELSE 'medium'::incident_severity_level END,
	functional_impact = CASE incident_id WHEN '5TNJ_DuGmxQY47w57QT0Q' THEN 'degraded_non_critical'::functional_impact ELSE 'denial_non_critical'::functional_impact END,
	information_impact = 'none',
	recoverability = CASE incident_id WHEN '5TNJ_DuGmxQY47w57QT0Q' THEN 'unknown'::recoverability ELSE 'regular'::recoverability END,
	affected_scope = CASE incident_id WHEN '5TNJ_DuGmxQY47w57QT0Q' THEN 'sector'::affected_scope ELSE 'organization'::affected_scope END,
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = CASE incident_id WHEN '5TNJ_DuGmxQY47w57QT0Q' THEN 'medium'::confidence_level ELSE 'high'::confidence_level END,
	rationale = 'Availability/censorship impact against media. No public evidence of data compromise or critical-service disruption.',
	updated_at = now()
WHERE incident_id IN ('s7OT_fxdSGCYVNRKlOOiu', 'Z979BripPzMqeFyxcivkn', '5TNJ_DuGmxQY47w57QT0Q', 'h1xlgiXHX-rD_tmmynI_j', 'Bu5gfIv0xG6XhbXrx2OkK');

-- CANTV/DNS phishing against civic and public-health platforms.
UPDATE victims
SET
	victim_kind = 'platform',
	criticality = 'important',
	public_service = true,
	updated_at = now()
WHERE id IN ('vRaGs9DJfgTb4aVvagPvQ', 'urM46qA0TSzuhXRAp1WBm');

UPDATE incident_victims
SET
	victim_kind = 'platform',
	criticality = 'important',
	public_service = true,
	updated_at = now()
WHERE victim_id IN ('vRaGs9DJfgTb4aVvagPvQ', 'urM46qA0TSzuhXRAp1WBm');

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = CASE incident_id
		WHEN 'u7ljGln6-R5Ofk7VVcVJG' THEN 'CANTV DNS manipulation redirected users from the legitimate Heroes de la Salud registration site to a malicious clone.'
		ELSE 'CANTV DNS manipulation redirected users from VoluntariosXVenezuela to a phishing clone.'
	END,
	confidence_level = 'high',
	source_id = CASE incident_id
		WHEN 'u7ljGln6-R5Ofk7VVcVJG' THEN 'a2qkZp2ugNcLKvfFw_9xB'
		ELSE 'mM_U5O6lyFyoCywdYm06h'
	END,
	updated_at = now()
WHERE incident_id IN ('u7ljGln6-R5Ofk7VVcVJG', 'xhQeffEyhlDdt_LmLdurp') AND is_primary = true;

UPDATE incident_classifications
SET
	category = 'fraud',
	subcategory = 'phishing_via_dns_redirection',
	confidence_level = 'high',
	rationale = 'VE sin Filtro and corroborating sources documented DNS manipulation/CANTV redirection to phishing clones that collected personal data.',
	source_id = CASE incident_id
		WHEN 'u7ljGln6-R5Ofk7VVcVJG' THEN 'a2qkZp2ugNcLKvfFw_9xB'
		ELSE 'mM_U5O6lyFyoCywdYm06h'
	END,
	updated_at = now()
WHERE incident_id IN ('u7ljGln6-R5Ofk7VVcVJG', 'xhQeffEyhlDdt_LmLdurp') AND is_primary = true;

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
	affected_system_types = '["dns_resolution", "phishing_clone", "registration_platform"]'::jsonb,
	exposed_data_types = CASE incident_id
		WHEN 'u7ljGln6-R5Ofk7VVcVJG' THEN '["national_id", "home_address", "email", "workplace", "job_role", "official_document_images", "health_worker_registration_data"]'::jsonb
		ELSE '["names", "national_id", "email", "phone_number", "political_or_humanitarian_volunteer_registration_data"]'::jsonb
	END,
	impact_description = CASE incident_id
		WHEN 'u7ljGln6-R5Ofk7VVcVJG' THEN 'VE sin Filtro documented CANTV DNS redirection to a phishing clone of Heroes de la Salud, collecting sensitive registration data from health workers during COVID-19.'
		ELSE 'VE sin Filtro/DFRLab documented DNS redirection to a fake VoluntariosXVenezuela site and later publication of personal data by pro-government accounts, including national ID data checked against CNE records.'
	END,
	updated_at = now()
WHERE incident_id IN ('u7ljGln6-R5Ofk7VVcVJG', 'xhQeffEyhlDdt_LmLdurp');

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'none',
	information_impact = 'sensitive_personal_data',
	recoverability = 'not_recoverable',
	affected_scope = 'multiple_users',
	critical_service_impact = CASE incident_id WHEN 'u7ljGln6-R5Ofk7VVcVJG' THEN 'potential'::critical_service_impact ELSE 'none'::critical_service_impact END,
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Confirmed DNS-based phishing against civic/health registration platforms with sensitive personal-data exposure and political/safety risk.',
	updated_at = now()
WHERE incident_id IN ('u7ljGln6-R5Ofk7VVcVJG', 'xhQeffEyhlDdt_LmLdurp');

UPDATE attackers
SET motivation = 'political', updated_at = now()
WHERE id IN ('d4BW9aK5xQuytDTkohSa0', 'bsQS6IvgZn2bCfCXEpmxC');

UPDATE incident_attackers
SET
	attribution_confidence = 'high',
	attribution_basis = 'researcher_assessment',
	claim_source_id = CASE incident_id
		WHEN 'u7ljGln6-R5Ofk7VVcVJG' THEN 'a2qkZp2ugNcLKvfFw_9xB'
		ELSE 'mM_U5O6lyFyoCywdYm06h'
	END,
	updated_at = now()
WHERE incident_id IN ('u7ljGln6-R5Ofk7VVcVJG', 'xhQeffEyhlDdt_LmLdurp');

-- 2019 national blackout: keep the real national outage impact, but make the
-- cyber cause explicitly disputed.
UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'national_power_outage_disputed_cyberattack_claim',
	confidence_level = 'low',
	rationale = 'The national outage is well documented, but the cyberattack explanation is a disputed government claim rather than independently verified technical evidence.',
	source_id = 'wntm5h09WmSIjU0t8gON_',
	updated_at = now()
WHERE incident_id = 'VJP6uzzISiTQmDVWfIijq' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'The Venezuelan government alleged cyber/electromagnetic sabotage against Guri/Corpoelec systems; independent public evidence for the cyber vector remains disputed.',
	confidence_level = 'unknown',
	source_id = 'wntm5h09WmSIjU0t8gON_',
	updated_at = now()
WHERE incident_id = 'VJP6uzzISiTQmDVWfIijq' AND is_primary = true;

UPDATE incident_impacts
SET
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	confidentiality_impacted = false,
	integrity_impacted = NULL,
	availability_impacted = true,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = true,
	service_availability_impacted = true,
	service_disrupted = true,
	affected_system_types = '["national_power_grid", "hydroelectric_generation", "electric_utility_control_systems_claimed"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'The March 2019 blackout caused national power-service disruption across Venezuela. Government sources alleged cyber/electromagnetic attacks against Guri and Corpoelec systems, but the cyber cause remains disputed by external reporting and was not technically verified in public sources.',
	updated_at = now()
WHERE incident_id = 'VJP6uzzISiTQmDVWfIijq';

UPDATE incident_severity_assessments
SET
	severity_level = 'emergency',
	functional_impact = 'denial_critical',
	information_impact = 'none',
	recoverability = 'extended',
	affected_scope = 'national',
	critical_service_impact = 'disrupted',
	public_confidence_impact = 'severe',
	confidence_level = 'high',
	rationale = 'National critical-service outage is confirmed; cyberattack attribution remains disputed and should not be treated as verified.',
	updated_at = now()
WHERE incident_id = 'VJP6uzzISiTQmDVWfIijq';

UPDATE incident_attackers
SET
	incident_role = 'unknown',
	attribution_confidence = 'low',
	attribution_basis = 'media_report',
	claim_source_id = NULL,
	updated_at = now()
WHERE incident_id = 'VJP6uzzISiTQmDVWfIijq';

COMMIT;
