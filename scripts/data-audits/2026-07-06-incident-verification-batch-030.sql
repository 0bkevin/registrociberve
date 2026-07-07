BEGIN;

-- Manual audit batch 030.
-- Scope: .tmp/manual-incident-audit/batch-030.json.

-- Victim normalization.
UPDATE victims
SET
	criticality = CASE id WHEN '1AYR9VlmhjzpAaJn4y1A_' THEN 'critical'::victim_criticality ELSE 'important'::victim_criticality END,
	public_service = CASE id WHEN '1AYR9VlmhjzpAaJn4y1A_' THEN true ELSE false END,
	victim_kind = CASE id
		WHEN 'FpzejfI12QKCuh2BlGZBs' THEN 'platform'::victim_kind
		WHEN '1AYR9VlmhjzpAaJn4y1A_' THEN 'system'::victim_kind
		ELSE victim_kind
	END,
	updated_at = now()
WHERE id IN (
	'89sIyx5-SSF5G24yfMGnE',
	'BAGCEL0H0arT6PwC69k3q',
	'sJbNQIoh8o_z-fkzGRq4Z',
	'9Wxtkf7oFIiFlDfjSYXsR',
	'DJhnI_YdxS7SUdBS1W91J',
	'FpzejfI12QKCuh2BlGZBs',
	'1AYR9VlmhjzpAaJn4y1A_'
);

UPDATE incident_victims
SET
	criticality = CASE victim_id WHEN '1AYR9VlmhjzpAaJn4y1A_' THEN 'critical'::victim_criticality ELSE 'important'::victim_criticality END,
	public_service = CASE victim_id WHEN '1AYR9VlmhjzpAaJn4y1A_' THEN true ELSE false END,
	victim_kind = CASE victim_id
		WHEN 'FpzejfI12QKCuh2BlGZBs' THEN 'platform'::victim_kind
		WHEN '1AYR9VlmhjzpAaJn4y1A_' THEN 'system'::victim_kind
		ELSE victim_kind
	END,
	updated_at = now()
WHERE victim_id IN (
	'89sIyx5-SSF5G24yfMGnE',
	'BAGCEL0H0arT6PwC69k3q',
	'sJbNQIoh8o_z-fkzGRq4Z',
	'9Wxtkf7oFIiFlDfjSYXsR',
	'DJhnI_YdxS7SUdBS1W91J',
	'FpzejfI12QKCuh2BlGZBs',
	'1AYR9VlmhjzpAaJn4y1A_'
);

-- Normalize source claim arrays for stronger provenance.
UPDATE incident_evidence_sources
SET
	supported_claims = CASE id
		WHEN 'sKqSr1-yZ2Zr1XnaxDfcL' THEN '["At least ten Venezuelan embassy websites were hacked on February 7, 2019", "False communiques recognized Juan Guaido", "Several portals shared MPPRE/Cancilleria infrastructure"]'::jsonb
		WHEN '7FybbwZsu55hzH6qC1IOa' THEN '["More than ten Venezuelan embassy portals were hacked", "Affected countries included Argentina, Mexico, Brazil, Colombia, Russia, Canada, Uruguay, Guatemala, Italy, Egypt and Costa Rica", "Foreign ministry described the incident as manipulation of web portals"]'::jsonb
		WHEN 'AEXA3-GA4-wQpfR31ILwf' THEN '["Lawfare summarizes Wired reporting on CIA disruption of Venezuelan military payroll", "Lawfare summarizes CNN reporting on CIA disabling a Venezuelan intelligence-service network", "The operation is discussed as a regime-change cyber operation"]'::jsonb
		WHEN 'ytx_Ne86Lx7iPGmTFJP9C' THEN '["CNN Newsource reports CIA cyberattack disabled the computer network of Maduro intelligence service", "Operation occurred in final year of Trump first term", "Sources characterized the operation as successful"]'::jsonb
		WHEN 'IN0CPO4YjaAUhlmK3mRtJ' THEN '["Kim Zetter cites prior Wired reporting that CIA hacked Venezuela military payroll system in 2019", "Zero Day distinguishes this prior payroll operation from later PDVSA wiper research"]'::jsonb
		WHEN 'MQOmcJkGhwkkaX18qcXYO' THEN '["Sebastiana Barreaz Twitter account was hacked after reporting torture of detained military personnel", "The journalist had to open another account"]'::jsonb
		WHEN 'VM6ZrmYUJeKLJkRUTku0o' THEN '["Sebastiana Barreaz account hacked after DGCIM/torture reporting", "Incident affected her Twitter/X presence"]'::jsonb
		WHEN 'gt73j56U-AbET1mL2h1R6' THEN '["IPYS reported selective ISP blocking of El Pitazo and Armando.info", "OONI/IPYS tests found DNS tampering and HTTP failures", "Affected ISPs included CANTV, Movistar, Digitel and Movilnet"]'::jsonb
		WHEN 'audit-src-3P32wC-JM5wnfqAxAuFJI-7' THEN '["OONI measured DNS tampering for El Pitazo", "OONI measured HTTP failures for Armando.info", "Affected networks included CANTV, Movistar, Digitel and Movilnet"]'::jsonb
		WHEN '2m5DFh4rIOQJQjZEEhcSU' THEN '["Punto de Corte went offline after publishing interview with Luisa Ortega Diaz", "Director Nicmer Evans linked the attack to the interview", "The site had to migrate server"]'::jsonb
		WHEN 'MhKjwB7gbTxMdPLPCT2eR' THEN '["Espacio Publico reported unauthorized access from several servers in parallel", "Technical analysis cited an apparent mass-file-encryption objective", "Punto de Corte remained offline and migrated server"]'::jsonb
		WHEN 'HrR4eWXDIW2BbKmibx27Q' THEN '["El Pitazo suffered DDoS with more than 1800 IPs", "Three domains were affected", "Incident ran from June 29 to June 30/July 2018"]'::jsonb
		WHEN '1XM5bY0O3HHG7CcCQlG5y' THEN '["Transparencia Venezuela defacement on June 29, 2018", "Public statement content was deleted/altered", "Signature Mister Spy Bot V3", "General site access was not affected"]'::jsonb
		WHEN '85U8XXuyyJMdZgP7ppxrM' THEN '["Vendata/vendata.org was targeted on May 8, 2018", "Server hosted by BlueHost was disabled", "No attribution identified"]'::jsonb
		WHEN 'oklQIwZNEgRHx2ombKOQT' THEN '["Espacio Publico identified the Vendata incident as DDoS", "Thousands of simultaneous connections to the same IP", "Portal collapsed and server was blocked/shut down"]'::jsonb
		WHEN '-Ynnjyi2g6n--uhIjOL4g' THEN '["Runrunes server attacked from March 3, 2018", "Runrunes web page went down", "The outlet continued publishing via Twitter and Facebook"]'::jsonb
		WHEN 's8D-AJMwK6sNUjzGUgVBl' THEN '["Rayma Suprani website was hacked on January 27, 2018", "Incident followed a cartoon about Oscar Perez", "Rayma said they were working to restore the page"]'::jsonb
		ELSE supported_claims
	END,
	uncertainty_explanation = CASE id
		WHEN 'AEXA3-GA4-wQpfR31ILwf' THEN 'Secondary analysis citing Wired/CNN; not an official CIA acknowledgement.'
		WHEN 'ytx_Ne86Lx7iPGmTFJP9C' THEN 'Media report based on anonymous sources; no public technical indicators or official CIA confirmation.'
		WHEN 'IN0CPO4YjaAUhlmK3mRtJ' THEN 'Context source cites earlier Wired reporting; not direct technical evidence for the 2019 payroll operation.'
		ELSE uncertainty_explanation
	END,
	updated_at = now()
WHERE id IN (
	'sKqSr1-yZ2Zr1XnaxDfcL',
	'7FybbwZsu55hzH6qC1IOa',
	'AEXA3-GA4-wQpfR31ILwf',
	'ytx_Ne86Lx7iPGmTFJP9C',
	'IN0CPO4YjaAUhlmK3mRtJ',
	'MQOmcJkGhwkkaX18qcXYO',
	'VM6ZrmYUJeKLJkRUTku0o',
	'gt73j56U-AbET1mL2h1R6',
	'audit-src-3P32wC-JM5wnfqAxAuFJI-7',
	'2m5DFh4rIOQJQjZEEhcSU',
	'MhKjwB7gbTxMdPLPCT2eR',
	'HrR4eWXDIW2BbKmibx27Q',
	'1XM5bY0O3HHG7CcCQlG5y',
	'85U8XXuyyJMdZgP7ppxrM',
	'oklQIwZNEgRHx2ombKOQT',
	'-Ynnjyi2g6n--uhIjOL4g',
	's8D-AJMwK6sNUjzGUgVBl'
);

-- Embassy portal defacement.
UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'website_defacement',
	confidence_level = 'high',
	rationale = 'Multiple reports and foreign-ministry response document false statements posted on embassy portals hosted through shared MPPRE infrastructure.',
	source_id = '7FybbwZsu55hzH6qC1IOa',
	updated_at = now()
WHERE incident_id = 'QuzKZquBrCgGtzx2rzXUJ' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Compromise of shared MPPRE/embassy web infrastructure; exact vulnerability or credentials used are not public.',
	confidence_level = 'medium',
	source_id = '7FybbwZsu55hzH6qC1IOa',
	updated_at = now()
WHERE incident_id = 'QuzKZquBrCgGtzx2rzXUJ' AND is_primary = true;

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
	affected_system_types = '["public_websites", "embassy_portals", "mppre_web_hosting"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'At least ten Venezuelan embassy portals displayed false pro-Guaido communiques and online publication was paused while security was restored. No data exposure was reported.',
	updated_at = now()
WHERE incident_id = 'QuzKZquBrCgGtzx2rzXUJ';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss',
	recoverability = 'supplemented',
	affected_scope = 'multiple_systems',
	critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	confidence_level = 'high',
	rationale = 'Confirmed multi-portal defacement of diplomatic web infrastructure; no data breach or core diplomatic service outage reported.',
	updated_at = now()
WHERE incident_id = 'QuzKZquBrCgGtzx2rzXUJ';

-- CIA covert cyber operations reported years later: credible media reporting,
-- but no public technical indicators or official acknowledgement.
UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'covert_cyber_operation_service_disruption',
	confidence_level = 'medium',
	rationale = 'Wired/CNN-derived reporting describes disruption of Venezuelan military payroll and an intelligence-service network. Public evidence is journalistic/source reporting, not technical artifacts.',
	source_id = 'ytx_Ne86Lx7iPGmTFJP9C',
	updated_at = now()
WHERE incident_id = 'apjDVNLwF8JrAcYON7jGY' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Reported covert operation; initial access vector and tooling are not public.',
	confidence_level = 'unknown',
	source_id = 'ytx_Ne86Lx7iPGmTFJP9C',
	updated_at = now()
WHERE incident_id = 'apjDVNLwF8JrAcYON7jGY' AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = NULL,
	availability_impacted = true,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = true,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = '["military_payroll_system", "intelligence_service_network"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Media and security-policy sources report CIA cyber operations in 2019 that temporarily disrupted Venezuela military payroll and disabled an intelligence-service computer network. No public source provides technical indicators, data-exfiltration evidence, or exact affected records.',
	updated_at = now()
WHERE incident_id = 'apjDVNLwF8JrAcYON7jGY';

UPDATE incident_severity_assessments
SET
	severity_level = 'high',
	functional_impact = 'degraded_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'multiple_systems',
	critical_service_impact = 'degraded',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Reported disruption of military payroll and intelligence-network services, with credible media provenance but limited public technical detail.',
	updated_at = now()
WHERE incident_id = 'apjDVNLwF8JrAcYON7jGY';

UPDATE incident_attackers
SET
	attribution_confidence = 'medium',
	attribution_basis = 'media_report',
	claim_source_id = 'ytx_Ne86Lx7iPGmTFJP9C',
	updated_at = now()
WHERE incident_id = 'apjDVNLwF8JrAcYON7jGY';

-- Account takeover of Sebastiana Barreaz.
UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial method for the Twitter account takeover is not public.',
	confidence_level = 'unknown',
	source_id = 'MQOmcJkGhwkkaX18qcXYO',
	updated_at = now()
WHERE incident_id = 'iVr_e58s5j5R5efJNGj9N' AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = false,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = false,
	affected_system_types = '["twitter_account", "social_media_presence"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Sebastiana Barreaz lost control of her Twitter account after reporting on alleged torture in DGCIM detention. Public reports do not identify the attacker or any data exfiltration.',
	updated_at = now()
WHERE incident_id = 'iVr_e58s5j5R5efJNGj9N';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'supplemented',
	affected_scope = 'single_user',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'medium',
	rationale = 'Reported journalist account takeover affecting a public reporting channel; no data breach or verified attribution.',
	updated_at = now()
WHERE incident_id = 'iVr_e58s5j5R5efJNGj9N';

-- Selective ISP blocking of Armando.info and El Pitazo.
UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'selective_isp_blocking',
	confidence_level = 'high',
	rationale = 'IPYS/OONI and media sources document selective blocking via DNS tampering and HTTP failures across Venezuelan ISPs.',
	source_id = 'audit-src-3P32wC-JM5wnfqAxAuFJI-7',
	updated_at = now()
WHERE incident_id = '3P32wC-JM5wnfqAxAuFJI' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'ISP-level DNS tampering and HTTP blocking affecting access to El Pitazo and Armando.info.',
	confidence_level = 'high',
	source_id = 'audit-src-3P32wC-JM5wnfqAxAuFJI-7',
	updated_at = now()
WHERE incident_id = '3P32wC-JM5wnfqAxAuFJI' AND is_primary = true;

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
	affected_system_types = '["news_websites", "dns_resolution", "http_access", "isp_networks"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'OONI/IPYS and media reports documented selective ISP blocking of El Pitazo and Armando.info in August 2018, including DNS tampering and HTTP failures across CANTV and private/mobile providers. Contextual DDoS events are separate and not treated as the same technical incident.',
	updated_at = now()
WHERE incident_id = '3P32wC-JM5wnfqAxAuFJI';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'denial_non_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'sector',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Verified selective blocking against independent media access; no data compromise.',
	updated_at = now()
WHERE incident_id = '3P32wC-JM5wnfqAxAuFJI';

DELETE FROM incident_attackers
WHERE incident_id = '3P32wC-JM5wnfqAxAuFJI'
	AND attacker_id = 'UFclUDqtixWulbmulGaQ-';

UPDATE incident_attackers
SET
	attribution_confidence = 'high',
	attribution_basis = 'technical_evidence',
	claim_source_id = 'audit-src-3P32wC-JM5wnfqAxAuFJI-7',
	updated_at = now()
WHERE incident_id = '3P32wC-JM5wnfqAxAuFJI'
	AND attacker_id = 'attacker-venezuelan-isps-blocking';

-- Availability incidents against media/civil-society sites.
UPDATE incident_classifications
SET
	category = CASE incident_id WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'information_content_security'::incident_classification_category ELSE 'availability'::incident_classification_category END,
	subcategory = CASE incident_id
		WHEN 'pIBNukPRjrEvDna3HhDuH' THEN 'distributed_denial_of_service'
		WHEN '8lUbKOkxV6ntHJ0XTyJEy' THEN 'distributed_denial_of_service'
		WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'website_defacement'
		ELSE 'website_outage_or_take_down'
	END,
	confidence_level = CASE incident_id WHEN 'eBe3lGlKUH5OIODTc-3sy' THEN 'medium'::confidence_level ELSE 'high'::confidence_level END,
	rationale = CASE incident_id
		WHEN 'cMpIdctbNs0jR8dNfP_l8' THEN 'Public reports document an attack that took Punto de Corte offline after the Luisa Ortega Diaz interview; Espacio Publico cited unauthorized access and attempted mass file encryption.'
		WHEN 'pIBNukPRjrEvDna3HhDuH' THEN 'Espacio Publico/IPYS reporting documents DDoS against El Pitazo involving more than 1800 IPs.'
		WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'Front Line Defenders documents a page defacement/content deletion on Transparencia Venezuela.'
		WHEN '8lUbKOkxV6ntHJ0XTyJEy' THEN 'Front Line Defenders/Espacio Publico document DDoS against Vendata that collapsed the portal/server.'
		WHEN '1nyhQy_gzYBfy8RWlH5uh' THEN 'Espacio Publico reports an attack to Runrunes server causing website outage; technical method is not public.'
		ELSE 'Media reports document Rayma Suprani website hack/outage after a political cartoon; no data exposure is reported.'
	END,
	source_id = CASE incident_id
		WHEN 'cMpIdctbNs0jR8dNfP_l8' THEN 'MhKjwB7gbTxMdPLPCT2eR'
		WHEN 'pIBNukPRjrEvDna3HhDuH' THEN 'HrR4eWXDIW2BbKmibx27Q'
		WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN '1XM5bY0O3HHG7CcCQlG5y'
		WHEN '8lUbKOkxV6ntHJ0XTyJEy' THEN 'oklQIwZNEgRHx2ombKOQT'
		WHEN '1nyhQy_gzYBfy8RWlH5uh' THEN '-Ynnjyi2g6n--uhIjOL4g'
		WHEN 'eBe3lGlKUH5OIODTc-3sy' THEN 's8D-AJMwK6sNUjzGUgVBl'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN ('cMpIdctbNs0jR8dNfP_l8', 'pIBNukPRjrEvDna3HhDuH', '3iTX-cLq8c0hBGHpdIRQ1', '8lUbKOkxV6ntHJ0XTyJEy', '1nyhQy_gzYBfy8RWlH5uh', 'eBe3lGlKUH5OIODTc-3sy') AND is_primary = true;

UPDATE incident_vectors
SET
	vector = CASE incident_id
		WHEN 'pIBNukPRjrEvDna3HhDuH' THEN 'attrition'::incident_vector
		WHEN '8lUbKOkxV6ntHJ0XTyJEy' THEN 'attrition'::incident_vector
		WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'web'::incident_vector
		WHEN 'eBe3lGlKUH5OIODTc-3sy' THEN 'web'::incident_vector
		ELSE 'unknown'::incident_vector
	END,
	vector_detail = CASE incident_id
		WHEN 'cMpIdctbNs0jR8dNfP_l8' THEN 'Unauthorized access from several servers in parallel; exact initial access method is not public.'
		WHEN 'pIBNukPRjrEvDna3HhDuH' THEN 'DDoS/attrition traffic from more than 1800 IP addresses against El Pitazo domains.'
		WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'Web content-management or page compromise; exact method not public.'
		WHEN '8lUbKOkxV6ntHJ0XTyJEy' THEN 'DDoS/attrition traffic with thousands of simultaneous connections to the same IP/server.'
		WHEN '1nyhQy_gzYBfy8RWlH5uh' THEN 'Attack to web server; exact technical method is not public.'
		ELSE 'Website hack/outage; exact technical method is not public.'
	END,
	confidence_level = CASE incident_id
		WHEN 'pIBNukPRjrEvDna3HhDuH' THEN 'high'::confidence_level
		WHEN '8lUbKOkxV6ntHJ0XTyJEy' THEN 'high'::confidence_level
		WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'medium'::confidence_level
		WHEN 'eBe3lGlKUH5OIODTc-3sy' THEN 'medium'::confidence_level
		ELSE 'unknown'::confidence_level
	END,
	updated_at = now()
WHERE incident_id IN ('cMpIdctbNs0jR8dNfP_l8', 'pIBNukPRjrEvDna3HhDuH', '3iTX-cLq8c0hBGHpdIRQ1', '8lUbKOkxV6ntHJ0XTyJEy', '1nyhQy_gzYBfy8RWlH5uh', 'eBe3lGlKUH5OIODTc-3sy') AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = CASE incident_id WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN true WHEN 'eBe3lGlKUH5OIODTc-3sy' THEN NULL ELSE false END,
	availability_impacted = CASE incident_id WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN false ELSE true END,
	data_impacted = CASE incident_id WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN true ELSE false END,
	systems_impacted = true,
	people_impacted = CASE incident_id WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN false ELSE true END,
	money_impacted = false,
	service_availability_impacted = CASE incident_id WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN false ELSE true END,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = CASE incident_id WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN false ELSE true END,
	affected_system_types = CASE incident_id
		WHEN 'cMpIdctbNs0jR8dNfP_l8' THEN '["news_website", "web_server", "file_system_encryption_attempt_claimed"]'::jsonb
		WHEN 'pIBNukPRjrEvDna3HhDuH' THEN '["news_website", "web_server", "dns_domains"]'::jsonb
		WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN '["website_page", "content_management_system"]'::jsonb
		WHEN '8lUbKOkxV6ntHJ0XTyJEy' THEN '["open_data_platform", "web_server", "hosting_provider_server"]'::jsonb
		WHEN '1nyhQy_gzYBfy8RWlH5uh' THEN '["news_website", "web_server"]'::jsonb
		ELSE '["personal_website", "web_server"]'::jsonb
	END,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'cMpIdctbNs0jR8dNfP_l8' THEN 'Punto de Corte went offline after publishing an interview with Luisa Ortega Diaz. Espacio Publico cited unauthorized access from parallel servers and an apparent attempt at mass file encryption; no data exfiltration was reported.'
		WHEN 'pIBNukPRjrEvDna3HhDuH' THEN 'El Pitazo suffered DDoS traffic from more than 1800 IPs affecting elpitazo.com, elpitazo.info and elpitazo.ml. No data compromise was reported.'
		WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'A Transparencia Venezuela page/communique was defaced and content deleted with the signature Mister Spy Bot V3. General site access was not affected and no data exposure was reported.'
		WHEN '8lUbKOkxV6ntHJ0XTyJEy' THEN 'Vendata collapsed under DDoS traffic and the server was blocked/shut down by administrators/hosting. No data theft or leak was reported.'
		WHEN '1nyhQy_gzYBfy8RWlH5uh' THEN 'Runrunes reported an attack against its server beginning March 3, 2018, causing its website to go down while the outlet continued publishing on social networks. No data compromise was reported.'
		ELSE 'Rayma Suprani reported her website was hacked/out of service after a cartoon about Oscar Perez. Public reports do not show data exfiltration.'
	END,
	updated_at = now()
WHERE incident_id IN ('cMpIdctbNs0jR8dNfP_l8', 'pIBNukPRjrEvDna3HhDuH', '3iTX-cLq8c0hBGHpdIRQ1', '8lUbKOkxV6ntHJ0XTyJEy', '1nyhQy_gzYBfy8RWlH5uh', 'eBe3lGlKUH5OIODTc-3sy');

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'low'::incident_severity_level WHEN 'eBe3lGlKUH5OIODTc-3sy' THEN 'low'::incident_severity_level ELSE 'medium'::incident_severity_level END,
	functional_impact = CASE incident_id WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'minimal'::functional_impact ELSE 'denial_non_critical'::functional_impact END,
	information_impact = CASE incident_id WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'integrity_loss'::information_impact ELSE 'none'::information_impact END,
	recoverability = 'regular',
	affected_scope = 'organization',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	confidence_level = CASE incident_id WHEN 'eBe3lGlKUH5OIODTc-3sy' THEN 'medium'::confidence_level ELSE 'high'::confidence_level END,
	rationale = 'Media/civil-society website availability or content-integrity incident; no confirmed data exposure or critical-service disruption.',
	updated_at = now()
WHERE incident_id IN ('cMpIdctbNs0jR8dNfP_l8', 'pIBNukPRjrEvDna3HhDuH', '3iTX-cLq8c0hBGHpdIRQ1', '8lUbKOkxV6ntHJ0XTyJEy', '1nyhQy_gzYBfy8RWlH5uh', 'eBe3lGlKUH5OIODTc-3sy');

UPDATE attackers
SET actor_form = 'alias', updated_at = now()
WHERE id = 'irwNh6bdsDtTdBs7A-nlc';

UPDATE incident_attackers
SET
	claim_source_id = CASE incident_id
		WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN '1XM5bY0O3HHG7CcCQlG5y'
		ELSE claim_source_id
	END,
	attribution_basis = CASE incident_id
		WHEN '3iTX-cLq8c0hBGHpdIRQ1' THEN 'actor_claim'::attribution_basis
		ELSE attribution_basis
	END,
	updated_at = now()
WHERE incident_id = '3iTX-cLq8c0hBGHpdIRQ1';

COMMIT;
