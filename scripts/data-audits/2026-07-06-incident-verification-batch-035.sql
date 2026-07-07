BEGIN;

-- Manual audit batch 035.
-- Scope: .tmp/manual-incident-audit/batch-035.json.

-- Media, civil-society, and religious victims are public-interest targets,
-- but not public services in the critical-infrastructure sense used here.
UPDATE victims
SET
	criticality = 'important',
	public_service = false,
	updated_at = now()
WHERE id IN (
	'victim-accion-solidaria',
	'victim-caraota-digital',
	'W47_dU8Zj1bTR1DjpF5zo',
	'ydMwE6nnPLw4AcKp6IcQl',
	'victim-provea'
);

UPDATE incident_victims
SET
	criticality = 'important',
	public_service = false,
	updated_at = now()
WHERE victim_id IN (
	'victim-accion-solidaria',
	'victim-caraota-digital',
	'W47_dU8Zj1bTR1DjpF5zo',
	'ydMwE6nnPLw4AcKp6IcQl',
	'victim-provea'
);

-- Clean source metadata created by the earlier normalized-import pass.
UPDATE incident_evidence_sources
SET
	publisher_name = 'PROVEA',
	title = 'Medios alternativos y ONGs sufrieron ataques ciberneticos',
	source_category = 'official_statement',
	evidence_purpose = 'primary',
	supported_claims = CASE incident_id
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN
			'["Accion Solidaria salio del aire tras un ataque cibernetico", "La ONG perdio contenido publicado", "El portal seguia fuera de la red al momento del reporte"]'::jsonb
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN
			'["Caraota Digital sufrio dos ataques contra su portal web", "Una fase redirigia usuarios hacia una pagina de ventas", "Otra fase dejo el sitio fuera de linea por mas de 13 horas", "El coordinador del medio atribuyo el colapso a un virus introducido en la pagina"]'::jsonb
		ELSE
			'["PROVEA denuncio un ataque digital contra su portal", "El sitio estuvo offline por al menos 30 minutos", "El ataque fue reportado junto a otros ataques contra medios y ONG venezolanas"]'::jsonb
	END,
	updated_at = now()
WHERE id IN (
	'audit-src-accion-solidaria-webattack-2017-03-09-1',
	'audit-src-caraota-digital-cyberattack-2017-03-08-1',
	'audit-src-provea-ddos-attempt-2017-03-09-1'
);

UPDATE incident_evidence_sources
SET
	publisher_name = 'Security Affairs',
	title = '@Kapustkiy is back and hacked the Government of Venezuela',
	source_category = 'security_research',
	evidence_purpose = 'primary',
	supported_claims = '["Kapustkiy claimed to have hacked www.gdc.gob.ve", "The reported vector was Local File Inclusion against a public web resource", "Kapustkiy claimed a Pastebin data leak and political motivation against Nicolas Maduro"]'::jsonb,
	updated_at = now()
WHERE id = 'audit-src-kapustkiy-gdc-data-breach-2017-01-14-1';

UPDATE incident_evidence_sources
SET
	publisher_name = 'Softpedia',
	title = 'Government of Venezuela Websites Hacked',
	source_category = 'media_report',
	evidence_purpose = 'primary',
	supported_claims = CASE incident_id
		WHEN 'kapustkiy-sunaval-data-breach-2017-01-14' THEN
			'["Kapustkiy claimed compromise of snv.gob.ve and sunaval.gob.ve", "Softpedia reviewed a database dump containing names, emails, phone numbers, and hashed passwords", "The reported vector was LFI/SQLi against public government websites", "The government had not publicly confirmed the breach at publication time"]'::jsonb
		ELSE
			'["Kapustkiy claimed compromise of estudiosydesatres.gob.ve", "Softpedia reviewed a database dump containing names, emails, phone numbers, and hashed passwords", "The reported vector was LFI/SQLi against public government websites", "The government had not publicly confirmed the breach at publication time"]'::jsonb
	END,
	updated_at = now()
WHERE id IN (
	'audit-src-kapustkiy-sunaval-data-breach-2017-01-14-1',
	'audit-src-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1'
);

-- March 2017 public-interest website attacks.
UPDATE incident_classifications
SET
	category = CASE incident_id
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'information_content_security'::incident_classification_category
		ELSE 'availability'::incident_classification_category
	END,
	subcategory = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'website_outage_or_take_down'
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'website_outage_with_public_content_loss'
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'website_compromise_or_malicious_redirection'
		ELSE subcategory
	END,
	confidence_level = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'Sources confirm the CEV website was hacked and unavailable, but do not confirm defacement, data theft, or internal compromise.'
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'PROVEA reports Accion Solidaria went offline after a cyberattack and lost published site content; no confidential data exposure is reported.'
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'PROVEA reports redirection to a sales page, a virus affecting the portal, and more than 13 hours offline; this supports public website compromise/redirection plus availability impact.'
		ELSE rationale
	END,
	source_id = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'aRa2ULK3LKhAAkQ_5yYTT'
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'audit-src-accion-solidaria-webattack-2017-03-09-1'
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'audit-src-caraota-digital-cyberattack-2017-03-08-1'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'syaXlJl-MeXqCHWSKKOoI',
	'accion-solidaria-webattack-2017-03-09',
	'caraota-digital-cyberattack-2017-03-08'
) AND is_primary = true;

UPDATE incident_classifications
SET
	rationale = CASE incident_id
		WHEN 'el-pitazo-ddos-2017-03-09' THEN 'LatAm Journalism Review and El Pitazo sources describe a two-phase attack including a powerful DDoS that kept the publication offline for 17 hours.'
		WHEN 'provea-ddos-attempt-2017-03-09' THEN 'PROVEA reports its own portal was offline for at least 30 minutes under the same attack pattern against media and NGOs.'
		WHEN 'e4a8rYfSAQj2sNLYt3qey' THEN 'Aporrea and corroborating reports describe a sustained DDoS that made the site inaccessible for almost a week.'
		WHEN 'RKbJ30RZbYO-8O5WqWWBV' THEN 'IPYS reports repeated attacks against El Cambur servers that left the portal offline and affected its Twitter image proxy.'
		ELSE rationale
	END,
	source_id = CASE incident_id
		WHEN 'el-pitazo-ddos-2017-03-09' THEN 'audit-src-el-pitazo-ddos-2017-03-09-2'
		WHEN 'provea-ddos-attempt-2017-03-09' THEN 'audit-src-provea-ddos-attempt-2017-03-09-1'
		WHEN 'e4a8rYfSAQj2sNLYt3qey' THEN 'QhlW1EBcRD-k4n34_g_LY'
		WHEN 'RKbJ30RZbYO-8O5WqWWBV' THEN 'AXBQS_nW5rpC_pY47uUok'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'el-pitazo-ddos-2017-03-09',
	'provea-ddos-attempt-2017-03-09',
	'e4a8rYfSAQj2sNLYt3qey',
	'RKbJ30RZbYO-8O5WqWWBV'
) AND is_primary = true;

UPDATE incident_vectors
SET
	vector = CASE incident_id
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'web'::incident_vector
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'web'::incident_vector
		ELSE vector
	END,
	vector_detail = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'Public website hack/outage; exact exploit path is not public.'
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'Public website attack that took the NGO portal offline and reportedly caused loss of published content; exact exploit path is not public.'
		WHEN 'el-pitazo-ddos-2017-03-09' THEN 'Two-phase attack against search visibility and availability, including a DDoS that kept the site offline for 17 hours.'
		WHEN 'provea-ddos-attempt-2017-03-09' THEN 'Reported DDoS-style attack against the PROVEA public website, causing about 30 minutes offline.'
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'Public website compromise/redirection and malware/virus described by the victim; exact exploit path is not public.'
		WHEN 'e4a8rYfSAQj2sNLYt3qey' THEN 'Sustained DDoS traffic avalanche against Aporrea public website/network connectivity.'
		WHEN 'RKbJ30RZbYO-8O5WqWWBV' THEN 'Repeated mass attacks against El Cambur servers and its Twitter-image proxy.'
		ELSE vector_detail
	END,
	confidence_level = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'medium'::confidence_level
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'medium'::confidence_level
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	source_id = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'aRa2ULK3LKhAAkQ_5yYTT'
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'audit-src-accion-solidaria-webattack-2017-03-09-1'
		WHEN 'el-pitazo-ddos-2017-03-09' THEN 'audit-src-el-pitazo-ddos-2017-03-09-2'
		WHEN 'provea-ddos-attempt-2017-03-09' THEN 'audit-src-provea-ddos-attempt-2017-03-09-1'
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'audit-src-caraota-digital-cyberattack-2017-03-08-1'
		WHEN 'e4a8rYfSAQj2sNLYt3qey' THEN 'QhlW1EBcRD-k4n34_g_LY'
		WHEN 'RKbJ30RZbYO-8O5WqWWBV' THEN 'AXBQS_nW5rpC_pY47uUok'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'syaXlJl-MeXqCHWSKKOoI',
	'accion-solidaria-webattack-2017-03-09',
	'el-pitazo-ddos-2017-03-09',
	'provea-ddos-attempt-2017-03-09',
	'caraota-digital-cyberattack-2017-03-08',
	'e4a8rYfSAQj2sNLYt3qey',
	'RKbJ30RZbYO-8O5WqWWBV'
) AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN false
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN false
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN false
		ELSE confidentiality_impacted
	END,
	integrity_impacted = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN NULL
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN true
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN true
		ELSE integrity_impacted
	END,
	availability_impacted = true,
	data_impacted = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN false
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN true
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN true
		ELSE data_impacted
	END,
	systems_impacted = true,
	people_impacted = false,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN '["public_website"]'::jsonb
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN '["public_website", "human_rights_and_health_portal", "published_site_content"]'::jsonb
		WHEN 'el-pitazo-ddos-2017-03-09' THEN '["public_website", "news_portal", "search_visibility"]'::jsonb
		WHEN 'provea-ddos-attempt-2017-03-09' THEN '["public_website", "human_rights_organization_portal"]'::jsonb
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN '["public_website", "news_portal", "web_redirection", "published_site_content"]'::jsonb
		WHEN 'e4a8rYfSAQj2sNLYt3qey' THEN '["public_website", "news_portal", "network_connectivity"]'::jsonb
		ELSE '["public_website", "news_portal", "twitter_image_proxy"]'::jsonb
	END,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'The CEV public website was reported hacked and unavailable while its technical team worked to recover it. Sources do not confirm data theft, defacement, or internal-system compromise.'
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'Accion Solidaria went offline after a cyberattack and reportedly lost published website content. No source reports confidential data exposure or theft.'
		WHEN 'el-pitazo-ddos-2017-03-09' THEN 'El Pitazo was kept offline for about 17 hours by a two-phase attack including DDoS; the newsroom continued reporting through social networks.'
		WHEN 'provea-ddos-attempt-2017-03-09' THEN 'PROVEA reported a DDoS-style digital attack that took its public website offline for at least 30 minutes. No data exposure was reported.'
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'Caraota Digital reported redirection of users to a sales page and a virus affecting the portal, followed by more than 13 hours offline. No confidential data exposure was reported.'
		WHEN 'e4a8rYfSAQj2sNLYt3qey' THEN 'Aporrea was inaccessible for almost a week due to a sustained DDoS traffic avalanche. The response included relocation and a network-protection service; no exfiltration or content takeover was reported.'
		ELSE 'El Cambur suffered repeated attacks against its servers that left the portal offline and damaged the image proxy used by its official Twitter account. No data theft was reported.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'syaXlJl-MeXqCHWSKKOoI',
	'accion-solidaria-webattack-2017-03-09',
	'el-pitazo-ddos-2017-03-09',
	'provea-ddos-attempt-2017-03-09',
	'caraota-digital-cyberattack-2017-03-08',
	'e4a8rYfSAQj2sNLYt3qey',
	'RKbJ30RZbYO-8O5WqWWBV'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'low'::incident_severity_level
		WHEN 'provea-ddos-attempt-2017-03-09' THEN 'low'::incident_severity_level
		ELSE 'medium'::incident_severity_level
	END,
	functional_impact = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'denial_non_critical'::functional_impact
		WHEN 'provea-ddos-attempt-2017-03-09' THEN 'minimal'::functional_impact
		ELSE 'denial_non_critical'::functional_impact
	END,
	information_impact = CASE incident_id
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'destructive_loss'::information_impact
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'integrity_loss'::information_impact
		ELSE 'none'::information_impact
	END,
	recoverability = CASE incident_id
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'supplemented'::recoverability
		WHEN 'e4a8rYfSAQj2sNLYt3qey' THEN 'supplemented'::recoverability
		ELSE 'regular'::recoverability
	END,
	affected_scope = CASE incident_id
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'multiple_systems'::affected_scope
		ELSE 'single_system'::affected_scope
	END,
	critical_service_impact = 'none',
	public_confidence_impact = CASE incident_id
		WHEN 'provea-ddos-attempt-2017-03-09' THEN 'limited'::public_confidence_impact
		ELSE 'limited'::public_confidence_impact
	END,
	confidence_level = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = CASE incident_id
		WHEN 'syaXlJl-MeXqCHWSKKOoI' THEN 'Confirmed public website outage for a public-interest religious institution; no confirmed data exposure, defacement, or critical service impact.'
		WHEN 'accion-solidaria-webattack-2017-03-09' THEN 'Public website outage plus reported loss of published content for a health/human-rights NGO; no confidential data exposure or critical infrastructure impact.'
		WHEN 'el-pitazo-ddos-2017-03-09' THEN 'Seventeen-hour DDoS-related outage of an independent news portal; reporting continued through social channels and no data exposure was reported.'
		WHEN 'provea-ddos-attempt-2017-03-09' THEN 'Short public website outage of about 30 minutes; no data exposure or critical service impact.'
		WHEN 'caraota-digital-cyberattack-2017-03-08' THEN 'Public news portal compromise/redirection and more than 13 hours of downtime; no confidential data exposure or critical service impact.'
		WHEN 'e4a8rYfSAQj2sNLYt3qey' THEN 'Almost week-long DDoS outage of an alternative news portal that required relocation/protection work; no data exposure or critical service impact.'
		ELSE 'Repeated attacks left the El Cambur news portal offline and affected its Twitter image proxy; no data exposure or critical service impact.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'syaXlJl-MeXqCHWSKKOoI',
	'accion-solidaria-webattack-2017-03-09',
	'el-pitazo-ddos-2017-03-09',
	'provea-ddos-attempt-2017-03-09',
	'caraota-digital-cyberattack-2017-03-08',
	'e4a8rYfSAQj2sNLYt3qey',
	'RKbJ30RZbYO-8O5WqWWBV'
);

-- Kapustkiy government-site compromise/leak claims.
UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'Security Affairs reports Kapustkiy exploited a Local File Inclusion vulnerability on www.gdc.gob.ve.'
		WHEN 'kapustkiy-sunaval-data-breach-2017-01-14' THEN 'Softpedia reports Kapustkiy used LFI/SQLi against Venezuelan government websites including snv.gob.ve and sunaval.gob.ve; exact per-domain exploit assignment is not fully public.'
		ELSE 'Softpedia reports Kapustkiy used LFI/SQLi against Venezuelan government websites including estudiosydesatres.gob.ve; exact per-domain exploit assignment is not fully public.'
	END,
	confidence_level = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'high'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	source_id = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'audit-src-kapustkiy-gdc-data-breach-2017-01-14-1'
		WHEN 'kapustkiy-sunaval-data-breach-2017-01-14' THEN 'audit-src-kapustkiy-sunaval-data-breach-2017-01-14-1'
		ELSE 'audit-src-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1'
	END,
	updated_at = now()
WHERE incident_id IN (
	'kapustkiy-gdc-data-breach-2017-01-14',
	'kapustkiy-sunaval-data-breach-2017-01-14',
	'kapustkiy-funvisis-estudiosydesastres-2017-01-14'
) AND is_primary = true;

UPDATE incident_classifications
SET
	rationale = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'Security Affairs reports a Kapustkiy claim, LFI on the Government of the Capital District website, and a Pastebin leak; there is no official Venezuelan confirmation.'
		WHEN 'kapustkiy-sunaval-data-breach-2017-01-14' THEN 'Softpedia reports Kapustkiy compromised SUNAVAL-related domains and reviewed a database dump with personal/contact data and hashed passwords; no official confirmation was public.'
		ELSE 'Softpedia reports Kapustkiy compromised estudiosydesatres.gob.ve and reviewed a database dump with personal/contact data and hashed passwords; the domain spelling and owner mapping require caution.'
	END,
	source_id = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'audit-src-kapustkiy-gdc-data-breach-2017-01-14-1'
		WHEN 'kapustkiy-sunaval-data-breach-2017-01-14' THEN 'audit-src-kapustkiy-sunaval-data-breach-2017-01-14-1'
		ELSE 'audit-src-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1'
	END,
	updated_at = now()
WHERE incident_id IN (
	'kapustkiy-gdc-data-breach-2017-01-14',
	'kapustkiy-sunaval-data-breach-2017-01-14',
	'kapustkiy-funvisis-estudiosydesastres-2017-01-14'
) AND is_primary = true;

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
	exfiltration_confirmed = true,
	service_disrupted = false,
	affected_system_types = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN '["public_website", "government_portal", "web_server_files"]'::jsonb
		WHEN 'kapustkiy-sunaval-data-breach-2017-01-14' THEN '["public_website", "securities_regulator_portals", "snv.gob.ve", "sunaval.gob.ve", "website_database"]'::jsonb
		ELSE '["public_website", "disaster_research_portal", "website_database"]'::jsonb
	END,
	exposed_data_types = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN '["system_files", "pastebin_data_dump"]'::jsonb
		ELSE '["names", "email_addresses", "phone_numbers", "hashed_passwords"]'::jsonb
	END,
	impact_description = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'Security Affairs reports Kapustkiy exploited an LFI on www.gdc.gob.ve and leaked data on Pastebin. The article confirms the public claim and leak reference, but no official Venezuelan confirmation was found.'
		WHEN 'kapustkiy-sunaval-data-breach-2017-01-14' THEN 'Softpedia reports Kapustkiy compromised SUNAVAL-related government domains and provided a database dump containing names, emails, phone numbers, and hashed passwords. No service outage or official confirmation was reported.'
		ELSE 'Softpedia reports Kapustkiy compromised estudiosydesatres.gob.ve and provided a database dump containing names, emails, phone numbers, and hashed passwords. No service outage or official confirmation was reported, and the domain/owner mapping remains cautious.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'kapustkiy-gdc-data-breach-2017-01-14',
	'kapustkiy-sunaval-data-breach-2017-01-14',
	'kapustkiy-funvisis-estudiosydesastres-2017-01-14'
);

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'none',
	information_impact = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'government_sensitive'::information_impact
		ELSE 'credentials'::information_impact
	END,
	recoverability = 'regular',
	affected_scope = CASE incident_id
		WHEN 'kapustkiy-sunaval-data-breach-2017-01-14' THEN 'multiple_systems'::affected_scope
		ELSE 'single_system'::affected_scope
	END,
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'high'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	rationale = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'Publicly reported compromise/leak claim against a government portal with LFI evidence and Pastebin reference, but no reported service disruption or official confirmation.'
		WHEN 'kapustkiy-sunaval-data-breach-2017-01-14' THEN 'Reported compromise of securities-regulator domains with a reviewed dump containing personal/contact data and hashed passwords; no reported service disruption or official confirmation.'
		ELSE 'Reported compromise of a government-linked disaster/research portal with a reviewed dump containing personal/contact data and hashed passwords; owner/domain mapping is cautious and no service disruption was reported.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'kapustkiy-gdc-data-breach-2017-01-14',
	'kapustkiy-sunaval-data-breach-2017-01-14',
	'kapustkiy-funvisis-estudiosydesastres-2017-01-14'
);

UPDATE incident_attackers
SET
	attribution_confidence = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'high'::confidence_level
		ELSE 'medium'::confidence_level
	END,
	attribution_basis = 'actor_claim',
	claim_source_id = CASE incident_id
		WHEN 'kapustkiy-gdc-data-breach-2017-01-14' THEN 'audit-src-kapustkiy-gdc-data-breach-2017-01-14-1'
		WHEN 'kapustkiy-sunaval-data-breach-2017-01-14' THEN 'audit-src-kapustkiy-sunaval-data-breach-2017-01-14-1'
		ELSE 'audit-src-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1'
	END,
	updated_at = now()
WHERE incident_id IN (
	'kapustkiy-gdc-data-breach-2017-01-14',
	'kapustkiy-sunaval-data-breach-2017-01-14',
	'kapustkiy-funvisis-estudiosydesastres-2017-01-14'
);

COMMIT;
