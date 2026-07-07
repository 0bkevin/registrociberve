BEGIN;

-- Manual audit batch 031.
-- Scope: .tmp/manual-incident-audit/batch-031.json.

-- Asamblea Nacional / Capitolio TV account takeover.
UPDATE incident_classifications
SET
	category = 'intrusions',
	subcategory = 'unprivileged_account_compromise',
	confidence_level = 'high',
	rationale = 'Multiple media/civil-society reports document takeover of official Twitter, Instagram and YouTube accounts.',
	source_id = 'I9ywNgeHnmGa6s6fxwsFz',
	updated_at = now()
WHERE incident_id = 'rOFddVEFPuIyUI6tDnmcM' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'unknown',
	vector_detail = 'Initial access method for the social-media account takeover is not public.',
	confidence_level = 'unknown',
	source_id = 'I9ywNgeHnmGa6s6fxwsFz',
	updated_at = now()
WHERE incident_id = 'rOFddVEFPuIyUI6tDnmcM' AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = false,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = '["twitter_account", "instagram_account", "youtube_channel", "livestream_distribution"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	exposed_record_count = NULL,
	impact_description = 'Official social-media accounts of the Asamblea Nacional/Capitolio TV were taken over, interrupting parliamentary livestream distribution to around 121,000 YouTube subscribers and more than 11,000 Twitter followers. No data exfiltration was reported.',
	updated_at = now()
WHERE incident_id = 'rOFddVEFPuIyUI6tDnmcM';

UPDATE incident_severity_assessments
SET
	severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss',
	recoverability = 'supplemented',
	affected_scope = 'multiple_users',
	critical_service_impact = 'potential',
	public_confidence_impact = 'limited',
	confidence_level = 'high',
	rationale = 'Confirmed institutional social-media account takeover affecting public legislative communications, without confirmed data breach.',
	updated_at = now()
WHERE incident_id = 'rOFddVEFPuIyUI6tDnmcM';

UPDATE incident_attackers
SET
	incident_role = 'unknown',
	attribution_confidence = 'low',
	attribution_basis = 'media_report',
	claim_source_id = 'I9ywNgeHnmGa6s6fxwsFz',
	updated_at = now()
WHERE incident_id = 'rOFddVEFPuIyUI6tDnmcM';

-- Movilnet outage / fiber cuts. Keep as a major availability incident, but do
-- not attribute the service outage to The Binary Guardians based only on their
-- separate website-campaign claim.
UPDATE incident_classifications
SET
	category = 'availability',
	subcategory = 'telecommunications_service_outage',
	confidence_level = 'high',
	rationale = 'AFP/SecurityWeek/Runrun.es report a Movilnet GSM outage affecting seven million users and nine fiber cuts in seven states.',
	source_id = '9HNwgN4jxCxUcy1R3sn-q',
	updated_at = now()
WHERE incident_id = 'OsFmNS2GkwW0_LCeDJBr9' AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'other',
	vector_detail = 'Reported GSM platform outage plus nine fiber-optic cuts; exact cyber/physical mechanism and actor are not public.',
	confidence_level = 'medium',
	source_id = '9HNwgN4jxCxUcy1R3sn-q',
	updated_at = now()
WHERE incident_id = 'OsFmNS2GkwW0_LCeDJBr9' AND is_primary = true;

UPDATE incident_impacts
SET
	confidentiality_impacted = false,
	integrity_impacted = false,
	availability_impacted = true,
	data_impacted = false,
	systems_impacted = true,
	people_impacted = true,
	money_impacted = NULL,
	service_availability_impacted = true,
	exfiltration_claimed = false,
	exfiltration_confirmed = false,
	service_disrupted = true,
	affected_system_types = '["gsm_mobile_platform", "mobile_network", "fiber_optic_backbone", "internet_connectivity"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Movilnet GSM service disruption reportedly affected 7 of 13 million users and nine fiber-optic cuts interrupted internet access in seven Venezuelan states. Public sources do not confirm data exposure or a specific technical actor.',
	updated_at = now()
WHERE incident_id = 'OsFmNS2GkwW0_LCeDJBr9';

UPDATE incident_severity_assessments
SET
	severity_level = 'severe',
	functional_impact = 'denial_critical',
	information_impact = 'none',
	recoverability = 'supplemented',
	affected_scope = 'national',
	critical_service_impact = 'disrupted',
	public_confidence_impact = 'significant',
	confidence_level = 'high',
	rationale = 'Large telecommunications outage affecting millions of mobile users and connectivity in multiple states; attribution remains unproven.',
	updated_at = now()
WHERE incident_id = 'OsFmNS2GkwW0_LCeDJBr9';

DELETE FROM incident_attackers
WHERE incident_id = 'OsFmNS2GkwW0_LCeDJBr9'
	AND attacker_id = 'NHQeqoeN1h8ZQbNbr1rew';

INSERT INTO incident_attackers (
	incident_id,
	attacker_id,
	name,
	incident_role,
	observed_summary,
	attribution_confidence,
	attribution_basis,
	claim_source_id
) VALUES (
	'OsFmNS2GkwW0_LCeDJBr9',
	'UFclUDqtixWulbmulGaQ-',
	'Actor desconocido',
	'unknown',
	'Government and media sources described a cyberattack/fiber-cut incident, but no public source proves The Binary Guardians or another specific actor caused the Movilnet service outage.',
	'low',
	'media_report',
	'9HNwgN4jxCxUcy1R3sn-q'
)
ON CONFLICT (incident_id, attacker_id) DO UPDATE SET
	name = EXCLUDED.name,
	incident_role = EXCLUDED.incident_role,
	observed_summary = EXCLUDED.observed_summary,
	attribution_confidence = EXCLUDED.attribution_confidence,
	attribution_basis = EXCLUDED.attribution_basis,
	claim_source_id = EXCLUDED.claim_source_id,
	updated_at = now();

-- The Binary Guardians website campaign: content integrity / DNS redirection
-- only, unless sources prove deeper systems impact.
UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'website_defacement_or_dns_redirection',
	confidence_level = CASE incident_id
		WHEN 'tbguardians-caracas-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-digitel-web-2017-08-07' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = 'Public reporting links the target to The Binary Guardians campaign of website defacements/redirections. No source confirms data theft or internal system compromise for this specific target.',
	source_id = CASE incident_id
		WHEN 'tbguardians-caracas-2017-08-07' THEN 'tbguardians-caracas-2017-08-07-source-1'
		WHEN 'tbguardians-gobierno-en-linea-2017-08-07' THEN 'tbguardians-gobierno-en-linea-2017-08-07-source-3'
		WHEN 'tbguardians-cencoex-2017-08-07' THEN 'tbguardians-cencoex-2017-08-07-source-3'
		WHEN 'tbguardians-conatel-2017-08-07' THEN 'tbguardians-conatel-2017-08-07-source-4'
		WHEN 'tbguardians-directv-2017-08-07' THEN 'tbguardians-directv-2017-08-07-source-3'
		WHEN 'tbguardians-despegar-2017-08-07' THEN 'tbguardians-despegar-2017-08-07-source-3'
		WHEN 'tbguardians-digitel-web-2017-08-07' THEN 'tbguardians-digitel-web-2017-08-07-source-2'
		WHEN 'tbguardians-farmatodo-2017-08-07' THEN 'tbguardians-farmatodo-2017-08-07-source-3'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-caracas-2017-08-07',
	'tbguardians-gobierno-en-linea-2017-08-07',
	'tbguardians-cencoex-2017-08-07',
	'tbguardians-conatel-2017-08-07',
	'tbguardians-directv-2017-08-07',
	'tbguardians-despegar-2017-08-07',
	'tbguardians-digitel-web-2017-08-07',
	'tbguardians-farmatodo-2017-08-07'
) AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Website defacement/redirection campaign affecting public web portals; exact method varied or is not public.',
	confidence_level = 'medium',
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-caracas-2017-08-07',
	'tbguardians-gobierno-en-linea-2017-08-07',
	'tbguardians-cencoex-2017-08-07',
	'tbguardians-conatel-2017-08-07',
	'tbguardians-directv-2017-08-07',
	'tbguardians-despegar-2017-08-07',
	'tbguardians-digitel-web-2017-08-07',
	'tbguardians-farmatodo-2017-08-07'
) AND is_primary = true;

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
	affected_system_types = '["public_website", "dns_resolution_or_web_redirection"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'tbguardians-caracas-2017-08-07' THEN 'Gobierno de Caracas/caracas.gob.ve was listed in the August 7, 2017 The Binary Guardians website defacement/redirection campaign. Evidence is campaign-list based, without direct victim confirmation or data exposure.'
		WHEN 'tbguardians-gobierno-en-linea-2017-08-07' THEN 'Gobierno en Linea was listed by EFE/El Pitazo/IT Projects as affected in The Binary Guardians campaign. No data exposure or internal compromise was reported.'
		WHEN 'tbguardians-cencoex-2017-08-07' THEN 'CENCOEX was named by EFE/BBC/El Pitazo as affected in The Binary Guardians campaign, with public website availability/integrity impact only.'
		WHEN 'tbguardians-conatel-2017-08-07' THEN 'CONATEL was named in The Binary Guardians campaign and government statements referenced NIC.ve/DNS redirection affecting official pages. No data exposure was reported.'
		WHEN 'tbguardians-directv-2017-08-07' THEN 'DIRECTV Venezuela was named by El Pitazo/IT Projects/IBTimes as affected in The Binary Guardians campaign. No data exposure or internal compromise was reported.'
		WHEN 'tbguardians-despegar-2017-08-07' THEN 'Despegar Venezuela was named by El Pitazo/IT Projects/Runrun.es as affected in The Binary Guardians campaign. No data exposure or internal compromise was reported.'
		WHEN 'tbguardians-digitel-web-2017-08-07' THEN 'Digitel was named by Runrun.es/IBTimes as affected or targeted in The Binary Guardians campaign, but sources do not preserve direct proof of the specific portal state.'
		ELSE 'Farmatodo was named by El Pitazo/IT Projects/Runrun.es as affected in The Binary Guardians campaign. No data exposure or internal compromise was reported.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-caracas-2017-08-07',
	'tbguardians-gobierno-en-linea-2017-08-07',
	'tbguardians-cencoex-2017-08-07',
	'tbguardians-conatel-2017-08-07',
	'tbguardians-directv-2017-08-07',
	'tbguardians-despegar-2017-08-07',
	'tbguardians-digitel-web-2017-08-07',
	'tbguardians-farmatodo-2017-08-07'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN 'tbguardians-gobierno-en-linea-2017-08-07' THEN 'medium'::incident_severity_level
		WHEN 'tbguardians-cencoex-2017-08-07' THEN 'medium'::incident_severity_level
		WHEN 'tbguardians-conatel-2017-08-07' THEN 'medium'::incident_severity_level
		ELSE 'low'::incident_severity_level
	END,
	functional_impact = CASE incident_id
		WHEN 'tbguardians-gobierno-en-linea-2017-08-07' THEN 'degraded_non_critical'::functional_impact
		WHEN 'tbguardians-cencoex-2017-08-07' THEN 'degraded_non_critical'::functional_impact
		WHEN 'tbguardians-conatel-2017-08-07' THEN 'degraded_non_critical'::functional_impact
		ELSE 'minimal'::functional_impact
	END,
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = CASE incident_id
		WHEN 'tbguardians-gobierno-en-linea-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-cencoex-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-conatel-2017-08-07' THEN 'potential'::critical_service_impact
		ELSE 'none'::critical_service_impact
	END,
	public_confidence_impact = CASE incident_id
		WHEN 'tbguardians-gobierno-en-linea-2017-08-07' THEN 'limited'::public_confidence_impact
		WHEN 'tbguardians-cencoex-2017-08-07' THEN 'limited'::public_confidence_impact
		WHEN 'tbguardians-conatel-2017-08-07' THEN 'limited'::public_confidence_impact
		ELSE 'none'::public_confidence_impact
	END,
	confidence_level = CASE incident_id
		WHEN 'tbguardians-caracas-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-digitel-web-2017-08-07' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = 'Website defacement/redirection in a public campaign; no confirmed data exposure, internal compromise, or lasting service outage for the individual target.',
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-caracas-2017-08-07',
	'tbguardians-gobierno-en-linea-2017-08-07',
	'tbguardians-cencoex-2017-08-07',
	'tbguardians-conatel-2017-08-07',
	'tbguardians-directv-2017-08-07',
	'tbguardians-despegar-2017-08-07',
	'tbguardians-digitel-web-2017-08-07',
	'tbguardians-farmatodo-2017-08-07'
);

UPDATE incident_attackers
SET
	attribution_confidence = CASE incident_id
		WHEN 'tbguardians-caracas-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-digitel-web-2017-08-07' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	attribution_basis = 'actor_claim',
	claim_source_id = CASE incident_id
		WHEN 'tbguardians-caracas-2017-08-07' THEN 'tbguardians-caracas-2017-08-07-source-1'
		WHEN 'tbguardians-gobierno-en-linea-2017-08-07' THEN 'tbguardians-gobierno-en-linea-2017-08-07-source-3'
		WHEN 'tbguardians-cencoex-2017-08-07' THEN 'tbguardians-cencoex-2017-08-07-source-3'
		WHEN 'tbguardians-conatel-2017-08-07' THEN 'tbguardians-conatel-2017-08-07-source-4'
		WHEN 'tbguardians-directv-2017-08-07' THEN 'tbguardians-directv-2017-08-07-source-3'
		WHEN 'tbguardians-despegar-2017-08-07' THEN 'tbguardians-despegar-2017-08-07-source-3'
		WHEN 'tbguardians-digitel-web-2017-08-07' THEN 'tbguardians-digitel-web-2017-08-07-source-2'
		WHEN 'tbguardians-farmatodo-2017-08-07' THEN 'tbguardians-farmatodo-2017-08-07-source-3'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-caracas-2017-08-07',
	'tbguardians-gobierno-en-linea-2017-08-07',
	'tbguardians-cencoex-2017-08-07',
	'tbguardians-conatel-2017-08-07',
	'tbguardians-directv-2017-08-07',
	'tbguardians-despegar-2017-08-07',
	'tbguardians-digitel-web-2017-08-07',
	'tbguardians-farmatodo-2017-08-07'
);

COMMIT;
