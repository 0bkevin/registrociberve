BEGIN;

-- Manual audit batch 032.
-- Scope: .tmp/manual-incident-audit/batch-032.json.
-- Continuation of The Binary Guardians per-target website campaign audit.

UPDATE incident_classifications
SET
	category = 'information_content_security',
	subcategory = 'website_defacement_or_dns_redirection',
	confidence_level = CASE incident_id
		WHEN 'tbguardians-inpsasel-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-movistar-web-2017-08-07' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = 'Public reporting links the target to The Binary Guardians website defacement/redirection campaign. No source confirms data theft or internal system compromise for this specific target.',
	source_id = CASE incident_id
		WHEN 'tbguardians-inpsasel-2017-08-07' THEN 'tbguardians-inpsasel-2017-08-07-source-2'
		WHEN 'tbguardians-mercadolibre-2017-08-07' THEN 'tbguardians-mercadolibre-2017-08-07-source-3'
		WHEN 'tbguardians-movilnet-web-2017-08-07' THEN 'tbguardians-movilnet-web-2017-08-07-source-4'
		WHEN 'tbguardians-movistar-web-2017-08-07' THEN 'tbguardians-movistar-web-2017-08-07-source-1'
		WHEN 'tbguardians-armada-2017-08-07' THEN 'tbguardians-armada-2017-08-07-source-4'
		WHEN 'tbguardians-presidencia-2017-08-07' THEN 'tbguardians-presidencia-2017-08-07-source-3'
		WHEN 'tbguardians-cicpc-2017-08-07' THEN 'tbguardians-cicpc-2017-08-07-source-4'
		WHEN 'tbguardians-ejercito-2017-08-07' THEN 'tbguardians-ejercito-2017-08-07-source-4'
		WHEN 'tbguardians-fona-2017-08-07' THEN 'tbguardians-fona-2017-08-07-source-2'
		WHEN 'tbguardians-intt-2017-08-07' THEN 'tbguardians-intt-2017-08-07-source-4'
		ELSE source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-inpsasel-2017-08-07',
	'tbguardians-mercadolibre-2017-08-07',
	'tbguardians-movilnet-web-2017-08-07',
	'tbguardians-movistar-web-2017-08-07',
	'tbguardians-armada-2017-08-07',
	'tbguardians-presidencia-2017-08-07',
	'tbguardians-cicpc-2017-08-07',
	'tbguardians-ejercito-2017-08-07',
	'tbguardians-fona-2017-08-07',
	'tbguardians-intt-2017-08-07'
) AND is_primary = true;

UPDATE incident_vectors
SET
	vector = 'web',
	vector_detail = 'Website defacement/redirection campaign affecting public web portals; exact method varied or is not public.',
	confidence_level = 'medium',
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-inpsasel-2017-08-07',
	'tbguardians-mercadolibre-2017-08-07',
	'tbguardians-movilnet-web-2017-08-07',
	'tbguardians-movistar-web-2017-08-07',
	'tbguardians-armada-2017-08-07',
	'tbguardians-presidencia-2017-08-07',
	'tbguardians-cicpc-2017-08-07',
	'tbguardians-ejercito-2017-08-07',
	'tbguardians-fona-2017-08-07',
	'tbguardians-intt-2017-08-07'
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
		WHEN 'tbguardians-inpsasel-2017-08-07' THEN 'INPSASEL/inpsasel.gob.ve was listed in The Binary Guardians campaign. Evidence is campaign-list based, without direct victim confirmation, data exposure, or internal compromise.'
		WHEN 'tbguardians-mercadolibre-2017-08-07' THEN 'Mercado Libre Venezuela/mercadolibre.com.ve was listed as affected in The Binary Guardians campaign. This is separate from the late-July Mercado Libre incident; no data exposure was reported.'
		WHEN 'tbguardians-movilnet-web-2017-08-07' THEN 'Movilnet/movilnet.com.ve was listed as affected in the August 7 website campaign. This is separate from the later GSM/fiber service outage; no data exposure or internal compromise was reported for the web portal.'
		WHEN 'tbguardians-movistar-web-2017-08-07' THEN 'Movistar Venezuela was named by Runrun.es as a page/site down in the campaign. Sources do not preserve direct defacement proof for this specific portal.'
		WHEN 'tbguardians-armada-2017-08-07' THEN 'Armada Bolivariana/armada.mil.ve was named by EFE/BBC/El Pitazo as affected in the campaign, with public website integrity/availability impact only.'
		WHEN 'tbguardians-presidencia-2017-08-07' THEN 'Presidencia/presidencia.gob.ve was named in the The Binary Guardians campaign. No source confirms data exposure or internal compromise.'
		WHEN 'tbguardians-cicpc-2017-08-07' THEN 'CICPC/cicpc.gob.ve was named by EFE/BBC/El Pitazo as affected in the campaign, with public website integrity/availability impact only.'
		WHEN 'tbguardians-ejercito-2017-08-07' THEN 'Ejercito Bolivariano/ejercito.mil.ve was named by EFE/BBC/El Pitazo as affected in the campaign, with public website integrity/availability impact only.'
		WHEN 'tbguardians-fona-2017-08-07' THEN 'FONA/fona.gob.ve was listed in The Binary Guardians campaign. Evidence is campaign-list based, without direct victim confirmation, data exposure, or internal compromise.'
		ELSE 'INTT/intt.gob.ve was named by EFE/14ymedio/El Pitazo as affected in the campaign, with public website integrity/availability impact only.'
	END,
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-inpsasel-2017-08-07',
	'tbguardians-mercadolibre-2017-08-07',
	'tbguardians-movilnet-web-2017-08-07',
	'tbguardians-movistar-web-2017-08-07',
	'tbguardians-armada-2017-08-07',
	'tbguardians-presidencia-2017-08-07',
	'tbguardians-cicpc-2017-08-07',
	'tbguardians-ejercito-2017-08-07',
	'tbguardians-fona-2017-08-07',
	'tbguardians-intt-2017-08-07'
);

UPDATE incident_severity_assessments
SET
	severity_level = CASE incident_id
		WHEN 'tbguardians-armada-2017-08-07' THEN 'medium'::incident_severity_level
		WHEN 'tbguardians-presidencia-2017-08-07' THEN 'medium'::incident_severity_level
		WHEN 'tbguardians-cicpc-2017-08-07' THEN 'medium'::incident_severity_level
		WHEN 'tbguardians-ejercito-2017-08-07' THEN 'medium'::incident_severity_level
		WHEN 'tbguardians-intt-2017-08-07' THEN 'medium'::incident_severity_level
		ELSE 'low'::incident_severity_level
	END,
	functional_impact = CASE incident_id
		WHEN 'tbguardians-armada-2017-08-07' THEN 'degraded_non_critical'::functional_impact
		WHEN 'tbguardians-presidencia-2017-08-07' THEN 'degraded_non_critical'::functional_impact
		WHEN 'tbguardians-cicpc-2017-08-07' THEN 'degraded_non_critical'::functional_impact
		WHEN 'tbguardians-ejercito-2017-08-07' THEN 'degraded_non_critical'::functional_impact
		WHEN 'tbguardians-intt-2017-08-07' THEN 'degraded_non_critical'::functional_impact
		ELSE 'minimal'::functional_impact
	END,
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = CASE incident_id
		WHEN 'tbguardians-armada-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-presidencia-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-cicpc-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-ejercito-2017-08-07' THEN 'potential'::critical_service_impact
		WHEN 'tbguardians-intt-2017-08-07' THEN 'potential'::critical_service_impact
		ELSE 'none'::critical_service_impact
	END,
	public_confidence_impact = CASE incident_id
		WHEN 'tbguardians-armada-2017-08-07' THEN 'limited'::public_confidence_impact
		WHEN 'tbguardians-presidencia-2017-08-07' THEN 'limited'::public_confidence_impact
		WHEN 'tbguardians-cicpc-2017-08-07' THEN 'limited'::public_confidence_impact
		WHEN 'tbguardians-ejercito-2017-08-07' THEN 'limited'::public_confidence_impact
		WHEN 'tbguardians-intt-2017-08-07' THEN 'limited'::public_confidence_impact
		ELSE 'none'::public_confidence_impact
	END,
	confidence_level = CASE incident_id
		WHEN 'tbguardians-inpsasel-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-movistar-web-2017-08-07' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	rationale = 'Website defacement/redirection in a public campaign; no confirmed data exposure, internal compromise, or lasting service outage for the individual target.',
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-inpsasel-2017-08-07',
	'tbguardians-mercadolibre-2017-08-07',
	'tbguardians-movilnet-web-2017-08-07',
	'tbguardians-movistar-web-2017-08-07',
	'tbguardians-armada-2017-08-07',
	'tbguardians-presidencia-2017-08-07',
	'tbguardians-cicpc-2017-08-07',
	'tbguardians-ejercito-2017-08-07',
	'tbguardians-fona-2017-08-07',
	'tbguardians-intt-2017-08-07'
);

UPDATE incident_attackers
SET
	attribution_confidence = CASE incident_id
		WHEN 'tbguardians-inpsasel-2017-08-07' THEN 'medium'::confidence_level
		WHEN 'tbguardians-movistar-web-2017-08-07' THEN 'medium'::confidence_level
		ELSE 'high'::confidence_level
	END,
	attribution_basis = 'actor_claim',
	claim_source_id = CASE incident_id
		WHEN 'tbguardians-inpsasel-2017-08-07' THEN 'tbguardians-inpsasel-2017-08-07-source-2'
		WHEN 'tbguardians-mercadolibre-2017-08-07' THEN 'tbguardians-mercadolibre-2017-08-07-source-3'
		WHEN 'tbguardians-movilnet-web-2017-08-07' THEN 'tbguardians-movilnet-web-2017-08-07-source-4'
		WHEN 'tbguardians-movistar-web-2017-08-07' THEN 'tbguardians-movistar-web-2017-08-07-source-1'
		WHEN 'tbguardians-armada-2017-08-07' THEN 'tbguardians-armada-2017-08-07-source-4'
		WHEN 'tbguardians-presidencia-2017-08-07' THEN 'tbguardians-presidencia-2017-08-07-source-4'
		WHEN 'tbguardians-cicpc-2017-08-07' THEN 'tbguardians-cicpc-2017-08-07-source-4'
		WHEN 'tbguardians-ejercito-2017-08-07' THEN 'tbguardians-ejercito-2017-08-07-source-4'
		WHEN 'tbguardians-fona-2017-08-07' THEN 'tbguardians-fona-2017-08-07-source-2'
		WHEN 'tbguardians-intt-2017-08-07' THEN 'tbguardians-intt-2017-08-07-source-4'
		ELSE claim_source_id
	END,
	updated_at = now()
WHERE incident_id IN (
	'tbguardians-inpsasel-2017-08-07',
	'tbguardians-mercadolibre-2017-08-07',
	'tbguardians-movilnet-web-2017-08-07',
	'tbguardians-movistar-web-2017-08-07',
	'tbguardians-armada-2017-08-07',
	'tbguardians-presidencia-2017-08-07',
	'tbguardians-cicpc-2017-08-07',
	'tbguardians-ejercito-2017-08-07',
	'tbguardians-fona-2017-08-07',
	'tbguardians-intt-2017-08-07'
);

COMMIT;
