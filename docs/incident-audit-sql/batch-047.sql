\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-ejercito-2017-08-07') <> 1 THEN
		RAISE EXCEPTION 'Batch 47 target incident missing or duplicated';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-ejercito-2017-08-07') <> 5 THEN
		RAISE EXCEPTION 'Batch 47 expected five evidence rows';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-ejercito-2017-08-07') <> 3 THEN
		RAISE EXCEPTION 'Batch 47 expected three chronology rows';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE
		record_id = 'tbguardians-ejercito-2017-08-07'
		OR record_id LIKE 'tbguardians-ejercito-2017-08-07-%'
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-ejercito-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
	) <> 74 THEN
		RAISE EXCEPTION 'Batch 47 expected 74 stale translations';
	END IF;
END $$;

UPDATE incidents
SET title = 'Fuentes contemporáneas reportaron al portal del Ejército Bolivariano entre los objetivos de la campaña del 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, El Pitazo y EFE incluyeron al Ejército entre los sitios reportados durante la campaña atribuida a The Binary Guardians. IT Projects publicó una lista parcial que contiene www.ejercito.mil.ve, BBC Mundo lo nombró entre los sitios atacados y Freedom House lo incluyó después entre los organismos de seguridad afectados. Las fuentes describen defacements e indisponibilidad en el conjunto de la campaña, pero ninguna individualiza la condición del portal del Ejército mediante captura, medición, declaración oficial o evidencia técnica. El registro se conserva como objetivo reportado; no se demuestra para este objetivo defacement, redirección DNS, indisponibilidad, duración, recuperación, acceso a redes militares, exfiltración ni impacto operativo.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-ejercito-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date = NULL,
	publicly_reported_at = DATE '2017-08-07',
	attacker_claimed_at = DATE '2017-08-07',
	ransom_deadline = NULL,
	official_statement_date = NULL,
	primary_timeline_date = DATE '2017-08-07',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-ejercito-2017-08-07';

UPDATE incident_evidence_sources
SET title = 'Hackean al menos 25 páginas webs y llaman a protestar',
	publisher_name = 'Redacción El Pitazo / EFE',
	published_at = DATE '2017-08-07',
	published_at_raw = '7 de agosto de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo y tres estados X incrustados inspeccionados por Root en navegador renderizado el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["El Pitazo enumeró al Ejército entre al menos 25 páginas víctimas reportadas", "el artículo dice que la mayoría de las páginas fueron pirateadas, algunas no cargaron y otras volvieron a la normalidad sin asignar una condición al Ejército", "los tres estados X incrustados son generales o pertenecen a la Asamblea y ninguno nombra al Ejército"]'::jsonb,
	traceability = '[{"inspection":"full article read in rendered browser by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign fall statement, no Ejército"},{"platform":"X/Twitter","status_id":"894605236001787905","finding":"rendered; campaign hashtag, no Ejército"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; official Assembly report about its own site, not Ejército"}]'::jsonb,
	uncertainty_explanation = 'Contemporary named-target reporting, but aggregate campaign effects are not mapped to the Army portal and no target artifact or victim confirmation is supplied.',
	relevance_explanation = 'Supports that the Army was publicly listed in the campaign, not a particular Army-specific technical effect.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-ejercito-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = 'Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web',
	publisher_name = 'IT Projects C.A.',
	published_at = DATE '2017-08-07',
	published_at_raw = 'IT Projects — 07/08/2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo recuperado e inspeccionado por Root en navegador Chromium renderizado el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["la lista parcial publicada incluye http://www.ejercito.mil.ve/", "el artículo atribuye al conjunto una campaña de defacement contra más de 30 portales", "no muestra captura o estado individual del dominio del Ejército"]'::jsonb,
	traceability = '[{"inspection":"full article recovered and read in rendered Chromium by Root","checked_at":"2026-08-31","target_string":"http://www.ejercito.mil.ve/"}]'::jsonb,
	uncertainty_explanation = 'The exact domain is recoverable in a secondary target list, but the article provides no target-specific capture, measurement, victim statement or technical artifact.',
	relevance_explanation = 'Best source for the exact reported Army domain; retained as target-list support only.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-ejercito-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title = '“Hackean” webs de poderes públicos en Venezuela y llaman a protestar',
	publisher_name = 'EFE / El Economista',
	published_at = DATE '2017-08-07',
	published_at_raw = '7 de agosto de 2017 — 13:56 HS',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Navegador compartido recibió bloqueo geográfico 403; texto completo recuperado e inspeccionado mediante el lector web estructurado y contrastado con el dueño Luna el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'high',
	supported_claims = '["EFE nombró al Ejército entre los sitios de cuerpos de seguridad que corrieron la misma suerte", "EFE constató que la mayoría de las páginas fueron pirateadas aunque algunas no cargaban", "la nota no asigna al Ejército una condición concreta ni identifica su dominio"]'::jsonb,
	traceability = '[{"inspection":"complete article text inspected by Root through structured web reader after rendered-browser geographic block","checked_at":"2026-08-31","relevant_lines":"23-36"}]'::jsonb,
	uncertainty_explanation = 'High-quality contemporaneous campaign report, but its majority-level observation cannot prove which condition applied to the Army portal.',
	relevance_explanation = 'Strong support for named inclusion in the campaign; insufficient for target-specific defacement or outage.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-ejercito-2017-08-07-source-3';

UPDATE incident_evidence_sources
SET title = 'Un ciberataque en protesta contra el gobierno de Maduro afecta al menos a 40 instituciones de Venezuela',
	publisher_name = 'Redacción BBC Mundo / Hoy Los Angeles',
	published_at = DATE '2017-08-08',
	published_at_raw = '8 de agosto de 2017, 6:46 AM PT',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo inspeccionado por Root en navegador renderizado el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'high',
	supported_claims = '["BBC Mundo nombró al Ejército entre los sitios atacados", "BBC comprobó que varios portales habían vuelto y que CENCOEX y PNB seguían fuera de línea", "la nota no dice que el portal del Ejército estuviera caído o visiblemente alterado"]'::jsonb,
	traceability = '[{"inspection":"full article read in rendered browser by Root","checked_at":"2026-08-31"}]'::jsonb,
	uncertainty_explanation = 'Strong contemporary named-target reporting, but BBC individualizes availability only for CENCOEX and PNB, not the Army.',
	relevance_explanation = 'Corroborates Army inclusion and the broader campaign while constraining target-specific impact claims.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-ejercito-2017-08-07-source-4';

UPDATE incident_evidence_sources
SET title = 'Venezuela: Freedom on the Net 2018 Country Report',
	publisher_name = 'Freedom House',
	published_at = NULL,
	published_at_raw = 'Freedom on the Net 2018; la página no muestra una fecha exacta de publicación',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Informe completo y pasaje pertinente inspeccionados por Root en navegador renderizado el 2026-08-31 UTC',
	source_category = 'security_research',
	evidence_purpose = 'context',
	confidence_level = 'high',
	supported_claims = '["Freedom House says the coordinated campaign affected at least 40 government websites", "it expressly includes the Army and Navy among state-security sites attacked", "it provides no Army domain, capture or individual impact description"]'::jsonb,
	traceability = '[{"inspection":"relevant report passage read in rendered browser by Root","checked_at":"2026-08-31","report_period":"2017-06-01 through 2018-05-31"}]'::jsonb,
	uncertainty_explanation = 'High-quality institutional retrospective corroboration, not primary technical evidence for the individual Army portal; exact publication date is not visible.',
	relevance_explanation = 'Strong independent contextual corroboration that the Army was included, without proving target-specific condition or mechanism.',
	archived_url = NULL,
	language = 'en',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-ejercito-2017-08-07-source-5';

UPDATE incident_classifications
SET category = 'undetermined',
	subcategory = 'reported_campaign_target',
	confidence_level = 'medium',
	rationale = 'Five sources name the Army or its public domain in the campaign, but none maps a capture, measurement or technical effect to the Army portal. Campaign-level defacement and outages cannot be assigned to this target.',
	source_id = 'tbguardians-ejercito-2017-08-07-source-5',
	updated_at = transaction_timestamp()
WHERE id = 'e68e4cb5-b5da-43af-bb0f-ccd226826d0c';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'The exact target-specific initial vector and mechanism are not public; reports only place the Army portal in a broader web campaign.',
	confidence_level = 'low',
	source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = '4fc53cb9-038d-4925-9fef-e184492d165c';

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL,
	contains_payment_data = NULL,
	contains_personal_data = NULL,
	contains_credentials = NULL,
	affected_system_types = '["portal público reportado del Ejército Bolivariano"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	exposed_record_count = NULL,
	affected_person_count = NULL,
	impact_description = 'Sources report the Army or www.ejercito.mil.ve among campaign targets, but none establishes the target-specific portal condition. The schema-required service_disrupted value is false because availability is unknown, not because normal operation was affirmatively verified. No evidence proves defacement, DNS redirection, outage, duration, recovery, internal access, military-service disruption, confidentiality loss, data impact, people impact or financial loss.',
	service_disrupted = false,
	estimated_downtime_hours = NULL,
	financial_impact = NULL,
	financial_impact_currency = NULL,
	cve_ids = '[]'::jsonb,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	data_impacted = NULL,
	people_impacted = NULL,
	systems_impacted = NULL,
	money_impacted = NULL,
	service_availability_impacted = NULL,
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-ejercito-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level = 'unknown',
	functional_impact = 'unknown',
	information_impact = 'unknown',
	recoverability = 'unknown',
	affected_scope = 'single_system',
	critical_service_impact = 'unknown',
	public_confidence_impact = 'limited',
	rationale = 'The public Army portal was named as a campaign target, but target-specific integrity, availability and operational effects are not established.',
	confidence_level = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-ejercito-2017-08-07';

UPDATE incident_attackers
SET observed_summary = 'Media and Freedom House attribute the broader campaign to The Binary Guardians. The exact rendered actor posts inspected are campaign-wide and do not name the Army, so target-specific causality remains reported rather than technically confirmed.',
	attribution_confidence = 'medium',
	attribution_basis = 'media_report',
	claim_source_id = 'tbguardians-ejercito-2017-08-07-source-1',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-ejercito-2017-08-07' AND attacker_id = 'NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-07',
	event_date_raw = 'El Pitazo, EFE e IT Projects, 2017-08-07',
	event_type = 'disclosure',
	description = 'Fuentes contemporáneas enumeraron al Ejército o www.ejercito.mil.ve entre los objetivos reportados; no individualizaron el estado técnico del portal.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-ejercito-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-07',
	event_date_raw = 'Estados generales de @TBGuardians del 7 de agosto de 2017',
	event_type = 'claim',
	description = 'The Binary Guardians difundió mensajes generales sobre la campaña y apoyo político; los estados exactos inspeccionados no nombran al Ejército.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-ejercito-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-08',
	event_date_raw = 'BBC Mundo / Hoy Los Angeles, 2017-08-08',
	event_type = 'publication',
	description = 'BBC Mundo incluyó al Ejército entre los sitios atacados, pero solo individualizó la disponibilidad de CENCOEX y PNB.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-ejercito-2017-08-07-event-3';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://freedomhouse.org/country/venezuela/freedom-net/2018',
	missing_evidence_items = '["target-specific capture or measurement of www.ejercito.mil.ve", "statement from the Army or Defense Ministry", "target-specific technical method and initial vector", "individual portal condition, duration and recovery", "evidence of any internal-network, military-service or data impact"]'::jsonb,
	conflicting_evidence_items = '["Sources describe defacement, non-loading pages and restoration at campaign level without mapping any condition to the Army", "IT Projects gives the exact Army domain but no target artifact", "the exact actor posts inspected are visibly available but do not name the Army"]'::jsonb,
	analyst_notes = '["The unique Luna owner inspected every stored source; Root independently inspected all five records and corrected the worker access limitation for IT Projects through rendered Chromium.", "Root rendered exact X statuses 894602070535307264, 894605236001787905 and 894585636493066240. None names the Army; the last concerns the Assembly.", "The El Economista page returned a geographic 403 in the shared browser, so Root inspected its complete text through the structured web reader and reconciled it with the Luna owner result.", "No exact duplicate exists. Separate Army incidents in 2024 and 2026 have different dates and actors; other 7 August records are distinct victim-scoped campaign siblings."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-053',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-ejercito-2017-08-07';

WITH deleted AS (
	DELETE FROM record_translations
	WHERE record_id = 'tbguardians-ejercito-2017-08-07'
		OR record_id LIKE 'tbguardians-ejercito-2017-08-07-%'
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-ejercito-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
	RETURNING id
)
SELECT count(*) AS invalidated_translations FROM deleted;

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id = c.source_id AND e.incident_id = c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id = v.source_id AND e.incident_id = v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id = a.claim_source_id AND e.incident_id = a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 47 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-ejercito-2017-08-07') <> 5 THEN
		RAISE EXCEPTION 'Batch 47 final evidence count is not five';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-ejercito-2017-08-07') <> 3 THEN
		RAISE EXCEPTION 'Batch 47 final chronology count is not three';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-ejercito-2017-08-07' OR record_id LIKE 'tbguardians-ejercito-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-ejercito-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 0 THEN
		RAISE EXCEPTION 'Batch 47 stale translations remain';
	END IF;
END $$;

COMMIT;
