BEGIN;

-- Manual audit batch 036.
-- Scope: .tmp/manual-incident-audit/batch-036.json.

-- The confirmed cyber event is the DDoS against CANTV links/PDSVA IP.
-- CrediCard's outage is retained only as same-day disputed context because
-- CANTV sources explicitly separated it from the DDoS.
UPDATE incidents
SET
	title = 'DDoS contra enlaces de CANTV dirigido a una IP de PDVSA (diciembre 2016)',
	description = 'El 2 de diciembre de 2016 se registró un ataque de denegación de servicio contra enlaces internacionales de CANTV, dirigido a la IP 200.11.137.56 asignada a PDVSA. LANautilus/Telecom Italia notificó el ataque y Digital Attack Map registró un pico de 5.559 Mbps durante unos seis minutos. La caída de CrediCard ocurrió el mismo día y fue denunciada por autoridades como ataque a la banca, pero fuentes de CANTV indicaron que la red interbancaria estaba separada de internet y que ambos eventos no debían tratarse como un único incidente técnico.',
	updated_at = now()
WHERE id = '-fswzO0QKCpF_Z6Y2QZK0';

INSERT INTO incident_victims (
	incident_id,
	victim_id,
	name,
	website_url,
	domain,
	sector,
	industry,
	organization_type,
	victim_kind,
	criticality,
	public_service,
	incident_victim_role
)
SELECT
	'-fswzO0QKCpF_Z6Y2QZK0',
	'-yZ0Gy563ZY_-l77-nTct',
	'Petróleos de Venezuela, S.A. (PDVSA)',
	'https://www.pdvsa.com',
	'pdvsa.com',
	'energy',
	'oil_gas',
	'state_owned',
	'organization',
	'critical',
	true,
	'direct_victim'
WHERE NOT EXISTS (
	SELECT 1
	FROM incident_victims
	WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0' AND victim_id = '-yZ0Gy563ZY_-l77-nTct'
);

-- Normalize people/media victims that were inflated during the legacy import.
UPDATE victims
SET
	victim_kind = CASE id
		WHEN 'TYEZvFd0G87EsDUj7Alwc' THEN 'person'::victim_kind
		WHEN 'HlC558HUPNThUVo7McHou' THEN 'person'::victim_kind
		WHEN 'oH0gwkyUNgt3bUXMHBivg' THEN 'person'::victim_kind
		WHEN 'xloPUeA3UEeNPG5Qo8pQ7' THEN 'person'::victim_kind
		ELSE victim_kind
	END,
	criticality = CASE id
		WHEN 'v8PM_seOC_Uydk1wWwRhA' THEN 'important'::victim_criticality
		WHEN 'oUnmuwyjzTRH5d9ngJ7Xm' THEN 'essential'::victim_criticality
		ELSE 'important'::victim_criticality
	END,
	public_service = CASE id WHEN 'oUnmuwyjzTRH5d9ngJ7Xm' THEN true ELSE false END,
	organization_type = CASE id
		WHEN 'TYEZvFd0G87EsDUj7Alwc' THEN 'unknown'::organization_type
		WHEN 'HlC558HUPNThUVo7McHou' THEN 'unknown'::organization_type
		WHEN 'oH0gwkyUNgt3bUXMHBivg' THEN 'unknown'::organization_type
		WHEN 'xloPUeA3UEeNPG5Qo8pQ7' THEN 'unknown'::organization_type
		ELSE organization_type
	END,
	updated_at = now()
WHERE id IN (
	'hp-TpfNZ4Dp7rD7awWp3-',
	'TYEZvFd0G87EsDUj7Alwc',
	'HlC558HUPNThUVo7McHou',
	'oH0gwkyUNgt3bUXMHBivg',
	'xloPUeA3UEeNPG5Qo8pQ7',
	'v8PM_seOC_Uydk1wWwRhA',
	'oUnmuwyjzTRH5d9ngJ7Xm'
);

UPDATE incident_victims
SET
	victim_kind = CASE victim_id
		WHEN 'TYEZvFd0G87EsDUj7Alwc' THEN 'person'::victim_kind
		WHEN 'HlC558HUPNThUVo7McHou' THEN 'person'::victim_kind
		WHEN 'oH0gwkyUNgt3bUXMHBivg' THEN 'person'::victim_kind
		WHEN 'xloPUeA3UEeNPG5Qo8pQ7' THEN 'person'::victim_kind
		ELSE victim_kind
	END,
	criticality = CASE victim_id
		WHEN 'v8PM_seOC_Uydk1wWwRhA' THEN 'important'::victim_criticality
		WHEN 'oUnmuwyjzTRH5d9ngJ7Xm' THEN 'essential'::victim_criticality
		ELSE 'important'::victim_criticality
	END,
	public_service = CASE victim_id WHEN 'oUnmuwyjzTRH5d9ngJ7Xm' THEN true ELSE false END,
	organization_type = CASE victim_id
		WHEN 'TYEZvFd0G87EsDUj7Alwc' THEN 'unknown'::organization_type
		WHEN 'HlC558HUPNThUVo7McHou' THEN 'unknown'::organization_type
		WHEN 'oH0gwkyUNgt3bUXMHBivg' THEN 'unknown'::organization_type
		WHEN 'xloPUeA3UEeNPG5Qo8pQ7' THEN 'unknown'::organization_type
		ELSE organization_type
	END,
	incident_victim_role = CASE victim_id
		WHEN 'xloPUeA3UEeNPG5Qo8pQ7' THEN 'data_subject_group'::incident_victim_role
		ELSE 'direct_victim'::incident_victim_role
	END,
	updated_at = now()
WHERE incident_id IN (
	'q7O1j6KMokMLjwB3XxfFi',
	'XIIVYe8-bv87Iia6cIQgo',
	'EPrs1TEjQlRHlshc5LlRw',
	'go4OXc2UOWw2XMqkFSBAZ',
	'lBwyzh4PJw43goq0TcTXq',
	'_Sv247H41DZLCE3n6F8l6',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14'
);

-- Source metadata cleanup for import placeholders.
UPDATE incident_evidence_sources
SET
	publisher_name = 'Diario La Voz',
	title = 'Hackean cuenta en Twitter del partido PSUV',
	source_category = 'media_report',
	evidence_purpose = 'primary',
	supported_claims = '["LulzSecPeru took control of the official PSUV Twitter account", "Unauthorized messages were posted during #OpVenezuela", "The party reported account recovery and rejected the attacker messages"]'::jsonb,
	updated_at = now()
WHERE id = 'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-1';

UPDATE incident_evidence_sources
SET
	publisher_name = 'Con-Cafe',
	title = '"Tango down" asi anuncia Anonymous ataques webs oficiales de Venezuela',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	supported_claims = '["Anonymous/YourAnonNews claimed attacks against official Venezuelan websites", "Named targets included conatel.gob.ve, mpprij.gob.ve, fgma.gov.ve, merida.gov.ve, sudebip.mpf.gob.ve, and funtha.gov.ve", "The source supports campaign-level targeting but not a count of 61 independently verified incidents"]'::jsonb,
	updated_at = now()
WHERE id = 'audit-src-tAywzFCALYrs94_kFuqHZ-6';

-- Classification and vector normalization.
UPDATE incident_classifications
SET
	subcategory = CASE incident_id
		WHEN 'q7O1j6KMokMLjwB3XxfFi' THEN 'social_media_account_takeover'
		WHEN 'XIIVYe8-bv87Iia6cIQgo' THEN 'social_media_account_takeover'
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'sim_swap_social_media_account_takeover'
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN 'social_media_account_takeover_and_digital_harassment'
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN 'social_media_account_takeover'
		WHEN 'lulzsecperu-psuv-twitter-takeover-2014-02-14' THEN 'social_media_account_takeover'
		ELSE subcategory
	END,
	rationale = CASE incident_id
		WHEN 'q7O1j6KMokMLjwB3XxfFi' THEN 'Espacio Publico and Analitica document takeover of the media outlet Twitter account, username changes, deleted posts, and recovery after about 24 hours.'
		WHEN 'XIIVYe8-bv87Iia6cIQgo' THEN 'Espacio Publico documents takeover of the IVSS Twitter account for about 25 minutes to publish false messages; no data breach or operational IVSS-system compromise is reported.'
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'Sources document SIM-swap-enabled takeover of Nelson Bocaranda''s Twitter account, deleted posts, false messages, and exposure of private messages.'
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN 'Front Line Defenders/FIDH document compromise of Humberto Prado''s Facebook account and publication of defamatory content; private communications were also circulated.'
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN 'Espacio Publico and media reports document takeover of Luis Chataing''s Twitter account and publication of alleged private WhatsApp conversations.'
		WHEN 'lulzsecperu-psuv-twitter-takeover-2014-02-14' THEN 'Contemporaneous reports document unauthorized posts from the official PSUV Twitter account attributed to LulzSecPeru during #OpVenezuela.'
		ELSE rationale
	END,
	source_id = CASE incident_id
		WHEN 'q7O1j6KMokMLjwB3XxfFi' THEN 'y99VaJ3MfFLcKX41K6Xdz'
		WHEN 'XIIVYe8-bv87Iia6cIQgo' THEN 'Jef0hMjxwt1ICXHxLW-cI'
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'D44g0eLoaMXTWtRZhtrhH'
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN '0T5YyCoMBmx-s_5C3thMm'
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN 'pkVPb5NV0RazU_5moWdbC'
		WHEN 'lulzsecperu-psuv-twitter-takeover-2014-02-14' THEN 'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-2'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'q7O1j6KMokMLjwB3XxfFi',
	'XIIVYe8-bv87Iia6cIQgo',
	'EPrs1TEjQlRHlshc5LlRw',
	'go4OXc2UOWw2XMqkFSBAZ',
	'lBwyzh4PJw43goq0TcTXq',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14'
) AND is_primary = true;

UPDATE incident_classifications
SET
	subcategory = CASE incident_id
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'remote_access_trojan_spyware_campaign'
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'website_defacement'
		WHEN 'tAywzFCALYrs94_kFuqHZ' THEN 'multi_site_government_web_attacks'
		ELSE subcategory
	END,
	rationale = CASE incident_id
		WHEN '-fswzO0QKCpF_Z6Y2QZK0' THEN 'Sources confirm a DDoS/DoS against CANTV international links targeting a PDVSA IP. The same-day CrediCard outage is context, not treated as a confirmed technical consequence of the DDoS.'
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'Citizen Lab documents Packrat as a multi-year Latin American espionage campaign using phishing, fake sites, and commodity RATs against journalists, activists, and political figures, including Venezuela-related targets.'
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'Public reports document Anonymous Venezuela claiming a defacement of CANTV''s website. A contemporaneous fiber outage is noted by sources but not treated as technically proven from the website defacement.'
		WHEN 'tAywzFCALYrs94_kFuqHZ' THEN 'Official and media reports describe campaign-level attacks against many Venezuelan government sites, including DDoS, defacement, data extraction, and unauthorized transactions. The separate PSUV Twitter takeover is modeled as its own incident.'
		ELSE rationale
	END,
	source_id = CASE incident_id
		WHEN '-fswzO0QKCpF_Z6Y2QZK0' THEN 'BX-S6rpxc4D3u4XPGuG61'
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'yzLi03SSWRluuFt-SbZZF'
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'zOGHkjmxsSgpC_K695Wlb'
		WHEN 'tAywzFCALYrs94_kFuqHZ' THEN 'JcxhtQj1Z4Xhc9yuYFPKj'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'-fswzO0QKCpF_Z6Y2QZK0',
	'_Sv247H41DZLCE3n6F8l6',
	'VbBnnVqDdj0gSjelvD4dy',
	'tAywzFCALYrs94_kFuqHZ'
) AND is_primary = true;

UPDATE incident_vectors
SET
	vector = CASE incident_id
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'impersonation_spoofing'::incident_vector
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'email_phishing'::incident_vector
		WHEN '-fswzO0QKCpF_Z6Y2QZK0' THEN 'attrition'::incident_vector
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'web'::incident_vector
		WHEN 'tAywzFCALYrs94_kFuqHZ' THEN 'web'::incident_vector
		ELSE 'unknown'::incident_vector
	END,
	vector_detail = CASE incident_id
		WHEN '-fswzO0QKCpF_Z6Y2QZK0' THEN 'DDoS/DoS traffic against CANTV international links, targeting a PDVSA IP address; CrediCard is not treated as the same technical vector.'
		WHEN 'q7O1j6KMokMLjwB3XxfFi' THEN 'Twitter account takeover; public sources do not establish the initial access method.'
		WHEN 'XIIVYe8-bv87Iia6cIQgo' THEN 'Twitter account takeover; public sources do not establish the initial access method.'
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'SIM swap/phone-number impersonation at Movistar was used to bypass Twitter two-factor recovery.'
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN 'Facebook account takeover; public sources do not establish the initial access method.'
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN 'Twitter account takeover; public sources do not establish the initial access method.'
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'Citizen Lab describes Packrat phishing and fake-document delivery of RATs; Venezuela-specific named victims are not public.'
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'Public website defacement claimed by Anonymous Venezuela; exact exploit path is not public.'
		WHEN 'lulzsecperu-psuv-twitter-takeover-2014-02-14' THEN 'Twitter account takeover; public sources do not establish the initial access method.'
		ELSE 'Campaign-level government web attacks involving DDoS, defacement, and reported data/transaction abuse; exact per-site methods are not public.'
	END,
	confidence_level = CASE incident_id
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'high'::confidence_level
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'medium'::confidence_level
		WHEN '-fswzO0QKCpF_Z6Y2QZK0' THEN 'high'::confidence_level
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'medium'::confidence_level
		WHEN 'tAywzFCALYrs94_kFuqHZ' THEN 'medium'::confidence_level
		ELSE 'unknown'::confidence_level
	END,
	source_id = CASE incident_id
		WHEN '-fswzO0QKCpF_Z6Y2QZK0' THEN 'BX-S6rpxc4D3u4XPGuG61'
		WHEN 'q7O1j6KMokMLjwB3XxfFi' THEN 'y99VaJ3MfFLcKX41K6Xdz'
		WHEN 'XIIVYe8-bv87Iia6cIQgo' THEN 'Jef0hMjxwt1ICXHxLW-cI'
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'D44g0eLoaMXTWtRZhtrhH'
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN '0T5YyCoMBmx-s_5C3thMm'
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN 'pkVPb5NV0RazU_5moWdbC'
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'yzLi03SSWRluuFt-SbZZF'
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'zOGHkjmxsSgpC_K695Wlb'
		WHEN 'lulzsecperu-psuv-twitter-takeover-2014-02-14' THEN 'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-2'
		ELSE 'audit-src-tAywzFCALYrs94_kFuqHZ-6'
	END,
	updated_at = now()
WHERE incident_id IN (
	'-fswzO0QKCpF_Z6Y2QZK0',
	'q7O1j6KMokMLjwB3XxfFi',
	'XIIVYe8-bv87Iia6cIQgo',
	'EPrs1TEjQlRHlshc5LlRw',
	'go4OXc2UOWw2XMqkFSBAZ',
	'lBwyzh4PJw43goq0TcTXq',
	'_Sv247H41DZLCE3n6F8l6',
	'VbBnnVqDdj0gSjelvD4dy',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14',
	'tAywzFCALYrs94_kFuqHZ'
) AND is_primary = true;

-- Impacts.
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
	affected_system_types = '["telecom_international_links", "pdvsa_ip_address", "internet_connectivity"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Confirmed DDoS/DoS traffic saturated CANTV international links and targeted a PDVSA IP address, causing internet slowdowns/degradation. The same-day CrediCard outage affected payment services but is not modeled as a confirmed technical impact of this DDoS because CANTV sources separated the events.',
	updated_at = now()
WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0';

UPDATE incident_impacts
SET
	confidentiality_impacted = CASE incident_id
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN true
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN true
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN true
		ELSE false
	END,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = CASE incident_id
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN true
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN true
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN true
		ELSE false
	END,
	exfiltration_confirmed = CASE incident_id
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN true
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN true
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN NULL
		ELSE false
	END,
	service_disrupted = true,
	affected_system_types = CASE incident_id
		WHEN 'q7O1j6KMokMLjwB3XxfFi' THEN '["twitter_account", "media_social_channel"]'::jsonb
		WHEN 'XIIVYe8-bv87Iia6cIQgo' THEN '["twitter_account", "official_public_information_channel"]'::jsonb
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN '["twitter_account", "phone_number_recovery_channel"]'::jsonb
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN '["facebook_account", "private_email_or_correspondence"]'::jsonb
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN '["twitter_account", "public_figure_social_channel"]'::jsonb
		ELSE '["twitter_account", "political_party_social_media"]'::jsonb
	END,
	exposed_data_types = CASE incident_id
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN '["private_messages", "contacts_or_sources"]'::jsonb
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN '["private_email_correspondence", "manipulated_profile_information"]'::jsonb
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN '["alleged_private_whatsapp_conversations"]'::jsonb
		ELSE '[]'::jsonb
	END,
	impact_description = CASE incident_id
		WHEN 'q7O1j6KMokMLjwB3XxfFi' THEN 'Analitica temporarily lost control of its Twitter account for about 24 hours; attackers changed usernames and deleted recent posts. There is no public evidence of confidential data theft.'
		WHEN 'XIIVYe8-bv87Iia6cIQgo' THEN 'The IVSS Twitter account was used for about 25 minutes to publish false messages about the president''s health. The account was recovered and no IVSS service system or beneficiary database compromise was reported.'
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'Nelson Bocaranda lost control of his Twitter account through SIM-swap-enabled recovery abuse; attackers deleted posts, published false messages, changed the handle, and exposed private messages.'
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN 'Humberto Prado''s Facebook account was used to publish defamatory content and a manipulated profile image. Front Line Defenders also reports private email exchanges circulated on Twitter, indicating confirmed exposure of private correspondence but uncertain source account.'
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN 'Luis Chataing''s Twitter account was taken over and used to publish alleged private WhatsApp conversations and unauthorized political messages. The private-message material is reported as alleged, not independently confirmed.'
		ELSE 'LulzSecPeru published unauthorized messages from the PSUV Twitter account during #OpVenezuela. The party reported recovery and rejected the attacker messages; no data theft or service-system compromise was reported.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'q7O1j6KMokMLjwB3XxfFi',
	'XIIVYe8-bv87Iia6cIQgo',
	'EPrs1TEjQlRHlshc5LlRw',
	'go4OXc2UOWw2XMqkFSBAZ',
	'lBwyzh4PJw43goq0TcTXq',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14'
);

UPDATE incident_impacts
SET
	confidentiality_impacted = true,
	integrity_impacted = false,
	availability_impacted = false,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	service_disrupted = false,
	affected_system_types = '["victim_devices", "email_accounts", "remote_access_trojans", "fake_sites"]'::jsonb,
	exposed_data_types = '["communications", "emails", "messages", "keystrokes", "device_audio_video_capability"]'::jsonb,
	impact_description = 'Citizen Lab documented Packrat as a regional espionage campaign using phishing, fake sites, and RATs against journalists, activists, politicians, and public figures, including Venezuela-related targeting. The record is campaign-level because public sources do not name separate Venezuelan victims suitable for individual incidents.',
	updated_at = now()
WHERE incident_id = '_Sv247H41DZLCE3n6F8l6';

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = false,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = '["public_website"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Anonymous Venezuela claimed a defacement of www.cantv.com.ve with anti-government messages. A contemporaneous CANTV fiber outage is noted in public reporting, but this record treats it as contextual because no source technically proves it was caused by the website defacement.',
	updated_at = now()
WHERE incident_id = 'VbBnnVqDdj0gSjelvD4dy';

UPDATE incident_impacts
SET
	confidentiality_impacted = true,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	systems_impacted = true,
	people_impacted = false,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	service_disrupted = true,
	affected_system_types = '["government_websites", "public_portals", "transactional_government_sites"]'::jsonb,
	exposed_data_types = '["government_site_data", "transaction_records_or_forms_unverified"]'::jsonb,
	impact_description = 'Campaign-level reports describe 61 official Venezuelan sites attacked in 48 hours, with frequent DDoS and defacement plus official claims of data extraction and unauthorized transactions. The specific PSUV Twitter takeover is modeled separately and is not counted as this record''s impact.',
	updated_at = now()
WHERE incident_id = 'tAywzFCALYrs94_kFuqHZ';

-- Severity recalibration.
UPDATE incident_severity_assessments
SET
	functional_impact = 'degraded_critical',
	information_impact = 'none',
	recoverability = 'regular',
	affected_scope = 'multiple_systems',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Confirmed DDoS/DoS against CANTV international links targeting a PDVSA IP, affecting critical telecom/energy-adjacent infrastructure. CrediCard is excluded from direct technical impact because sources separate it from the DDoS.',
	updated_at = now()
WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0';

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN 'q7O1j6KMokMLjwB3XxfFi' THEN 'medium'::incident_severity_level
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'medium'::incident_severity_level
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN 'medium'::incident_severity_level
		ELSE 'low'::incident_severity_level
	END,
	functional_impact = CASE incident_id
		WHEN 'XIIVYe8-bv87Iia6cIQgo' THEN 'minimal'::functional_impact
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN 'minimal'::functional_impact
		ELSE 'degraded_non_critical'::functional_impact
	END,
	information_impact = CASE incident_id
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'sensitive_personal_data'::information_impact
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN 'sensitive_personal_data'::information_impact
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN 'suspected'::information_impact
		ELSE 'integrity_loss'::information_impact
	END,
	recoverability = 'regular',
	affected_scope = CASE incident_id
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'single_user'::affected_scope
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN 'single_user'::affected_scope
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN 'single_user'::affected_scope
		ELSE 'single_system'::affected_scope
	END,
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = CASE incident_id
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = CASE incident_id
		WHEN 'q7O1j6KMokMLjwB3XxfFi' THEN 'Temporary takeover of a media outlet social channel with username changes and deleted posts; no confidential data exposure or critical-service impact.'
		WHEN 'XIIVYe8-bv87Iia6cIQgo' THEN 'Short-lived official Twitter takeover used for disinformation; no IVSS service platform or beneficiary database compromise reported.'
		WHEN 'EPrs1TEjQlRHlshc5LlRw' THEN 'SIM-swap-enabled takeover of a prominent journalist account with exposure of private messages and source/contacts risk.'
		WHEN 'go4OXc2UOWw2XMqkFSBAZ' THEN 'Targeted account compromise and private-correspondence exposure against a human-rights defender in a harassment campaign.'
		WHEN 'lBwyzh4PJw43goq0TcTXq' THEN 'Social account takeover of a public figure with alleged private-message publication; no confirmed broader compromise.'
		ELSE 'Political party Twitter account takeover with unauthorized posts; no data theft or government-service disruption reported.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'q7O1j6KMokMLjwB3XxfFi',
	'XIIVYe8-bv87Iia6cIQgo',
	'EPrs1TEjQlRHlshc5LlRw',
	'go4OXc2UOWw2XMqkFSBAZ',
	'lBwyzh4PJw43goq0TcTXq',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'high'::incident_severity_level
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'low'::incident_severity_level
		ELSE 'medium'::incident_severity_level
	END,
	functional_impact = CASE incident_id
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'none'::functional_impact
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'degraded_non_critical'::functional_impact
		ELSE 'degraded_critical'::functional_impact
	END,
	information_impact = CASE incident_id
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'sensitive_personal_data'::information_impact
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'integrity_loss'::information_impact
		ELSE 'government_sensitive'::information_impact
	END,
	recoverability = CASE incident_id WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'extended'::recoverability ELSE 'regular'::recoverability END,
	affected_scope = CASE incident_id
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'cross_sector'::affected_scope
		WHEN 'tAywzFCALYrs94_kFuqHZ' THEN 'organization'::affected_scope
		ELSE 'single_system'::affected_scope
	END,
	critical_service_impact = CASE incident_id
		WHEN 'tAywzFCALYrs94_kFuqHZ' THEN 'potential'::critical_service_impact
		ELSE 'none'::critical_service_impact
	END,
	public_confidence_impact = CASE incident_id
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'moderate'::public_confidence_impact
		WHEN 'tAywzFCALYrs94_kFuqHZ' THEN 'moderate'::public_confidence_impact
		ELSE 'limited'::public_confidence_impact
	END,
	confidence_level = CASE incident_id
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = CASE incident_id
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'Regional espionage campaign with Venezuela-related targeting and RAT capabilities; high sensitivity but campaign-level, not a named Venezuelan victim breach.'
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'Website defacement of CANTV public site; contemporaneous telecom outage is not treated as technically proven from the defacement.'
		ELSE 'Campaign-level official reports and media indicate many government sites attacked, with DDoS/defacement and claimed data extraction; individual site-level evidence remains aggregated.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'_Sv247H41DZLCE3n6F8l6',
	'VbBnnVqDdj0gSjelvD4dy',
	'tAywzFCALYrs94_kFuqHZ'
);

-- Attribution normalization.
UPDATE attackers
SET
	actor_type = 'state_linked',
	motivation = 'espionage',
	profile_summary = 'Packrat es una campaña regional de ciberespionaje documentada por Citizen Lab contra periodistas, activistas y figuras políticas en América Latina. Citizen Lab sugirió probable patrocinio estatal por persistencia y selección de objetivos, sin atribuirla públicamente a un gobierno concreto.',
	updated_at = now()
WHERE id = 'VC1DRxEdE-EKLoLXd-cyO';

UPDATE incident_attackers
SET
	attribution_confidence = 'unknown',
	attribution_basis = NULL,
	claim_source_id = NULL,
	updated_at = now()
WHERE incident_id IN (
	'-fswzO0QKCpF_Z6Y2QZK0',
	'q7O1j6KMokMLjwB3XxfFi',
	'XIIVYe8-bv87Iia6cIQgo',
	'EPrs1TEjQlRHlshc5LlRw',
	'go4OXc2UOWw2XMqkFSBAZ',
	'lBwyzh4PJw43goq0TcTXq'
);

UPDATE incident_attackers
SET
	attribution_confidence = CASE incident_id
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'low'::confidence_level
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'medium'::confidence_level
		WHEN 'lulzsecperu-psuv-twitter-takeover-2014-02-14' THEN 'high'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	attribution_basis = CASE incident_id
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'researcher_assessment'::attribution_basis
		ELSE 'actor_claim'::attribution_basis
	END,
	claim_source_id = CASE incident_id
		WHEN '_Sv247H41DZLCE3n6F8l6' THEN 'yzLi03SSWRluuFt-SbZZF'
		WHEN 'VbBnnVqDdj0gSjelvD4dy' THEN 'zOGHkjmxsSgpC_K695Wlb'
		WHEN 'lulzsecperu-psuv-twitter-takeover-2014-02-14' THEN 'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-2'
		ELSE 'audit-src-tAywzFCALYrs94_kFuqHZ-6'
	END,
	updated_at = now()
WHERE incident_id IN (
	'_Sv247H41DZLCE3n6F8l6',
	'VbBnnVqDdj0gSjelvD4dy',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14',
	'tAywzFCALYrs94_kFuqHZ'
);

COMMIT;
