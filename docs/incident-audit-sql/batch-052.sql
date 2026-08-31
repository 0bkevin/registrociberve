\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-inpsasel-2017-08-07') <> 1 THEN RAISE EXCEPTION 'Batch 52 target incident missing or duplicated'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-inpsasel-2017-08-07') <> 2 THEN RAISE EXCEPTION 'Batch 52 expected two evidence rows'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-inpsasel-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 52 expected three chronology rows'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-inpsasel-2017-08-07' OR record_id LIKE 'tbguardians-inpsasel-2017-08-07-%' OR record_id IN ('bd597c7f-0d35-4c6e-9971-bd6a8ec74c36', '7a8de448-e057-4cb1-ac51-77dda58e9df2') OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-inpsasel-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 36 THEN RAISE EXCEPTION 'Batch 52 expected 36 stale translations'; END IF;
END $$;

UPDATE incidents
SET title = 'IT Projects y El Pitazo reportaron a INPSASEL entre los objetivos de la campaña del 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, IT Projects publicó una lista parcial que incluye http://inpsasel.gob.ve y El Pitazo incluyó “Inpsaasel” entre 25 páginas que reportó como víctimas de la campaña atribuida a The Binary Guardians. Ambas páginas fueron recuperadas e inspeccionadas. El Pitazo advierte que algunas páginas no cargaban por volumen de tráfico y que otras volvieron a la normalidad; no individualiza la condición de INPSASEL. Los tres estados X exactos incrustados están visibles: dos son mensajes generales del actor y uno es la declaración de la Asamblea sobre su propio portal; ninguno nombra a INPSASEL. Las fuentes corroboran la inclusión reportada del objetivo, no defacement, redirección DNS, indisponibilidad, duración, recuperación, acceso interno, exfiltración ni impacto en datos o servicios laborales.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-inpsasel-2017-08-07';

UPDATE incident_date_summaries SET probable_start_date = NULL, publicly_reported_at = DATE '2017-08-07', attacker_claimed_at = DATE '2017-08-07', ransom_deadline = NULL, official_statement_date = NULL, primary_timeline_date = DATE '2017-08-07', best_estimated_incident_date_confidence = 'high', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-inpsasel-2017-08-07';

UPDATE incident_evidence_sources
SET title = 'Hackean al menos 25 páginas webs y llaman a protestar', publisher_name = 'Redacción El Pitazo (con información de EFE)', published_at = DATE '2017-08-07', published_at_raw = '7 de agosto de 2017', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo y tres estados X incrustados inspeccionados por Root en navegador renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["El Pitazo includes the spelling Inpsaasel among 25 reported victim pages", "the article attributes the broader campaign to The Binary Guardians", "the article warns some pages only failed to load and others returned to normal", "no target-specific INPSASEL condition or artifact is supplied"]'::jsonb,
	traceability = '[{"inspection":"full article read in rendered Chromium by Root","checked_at":"2026-08-31","target_string":"Inpsaasel"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; The Binary Guardians says previously hacked sites fell again, but does not name INPSASEL"},{"platform":"X/Twitter","status_id":"894605236001787905","finding":"rendered; general #ResistenciaEnLaRed message, no INPSASEL"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; official Assembly report about its own site, no INPSASEL"}]'::jsonb,
	uncertainty_explanation = 'The contemporaneous article names Inpsaasel in a target list, but does not supply the exact domain, an individual observation, a victim statement or a target artifact.', relevance_explanation = 'Independent named-target report; supports campaign-list inclusion only.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-inpsasel-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = 'Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name = 'IT Projects C.A.', published_at = DATE '2017-08-07', published_at_raw = 'IT Projects — 07/08/2017', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo recuperado e inspeccionado por Root en navegador Chromium renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["the published partial list includes http://inpsasel.gob.ve", "the article characterizes the broader event as a defacement campaign against more than 30 portals", "the page provides no target-specific capture or condition for INPSASEL"]'::jsonb,
	traceability = '[{"inspection":"full article recovered and read in rendered Chromium by Root","checked_at":"2026-08-31","target_string":"http://inpsasel.gob.ve"}]'::jsonb,
	uncertainty_explanation = 'The exact domain is recoverable in a secondary target list, but the article provides no target-specific capture, measurement, victim statement or technical artifact.', relevance_explanation = 'Best exact-domain source; supports target-list inclusion only.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-inpsasel-2017-08-07-source-2';

UPDATE incident_classifications SET category = 'undetermined', subcategory = 'reported_campaign_target', confidence_level = 'medium', rationale = 'IT Projects lists inpsasel.gob.ve and El Pitazo names Inpsaasel, but neither maps a capture, measurement or technical effect to the target. Campaign-level defacement and availability statements cannot be assigned to INPSASEL.', source_id = 'tbguardians-inpsasel-2017-08-07-source-2', updated_at = transaction_timestamp() WHERE id = 'bd597c7f-0d35-4c6e-9971-bd6a8ec74c36';

UPDATE incident_vectors SET vector = 'unknown', vector_detail = 'The exact target-specific initial vector and mechanism are not public; sources only place INPSASEL in a broader web campaign.', confidence_level = 'low', source_id = NULL, updated_at = transaction_timestamp() WHERE id = '7a8de448-e057-4cb1-ac51-77dda58e9df2';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL, data_leak_confirmed = NULL, contains_payment_data = NULL, contains_personal_data = NULL, contains_credentials = NULL, affected_system_types = '["portal público reportado de INPSASEL"]'::jsonb, exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb, exposed_record_count = NULL, affected_person_count = NULL,
	impact_description = 'Sources report INPSASEL or inpsasel.gob.ve among campaign targets, but neither establishes its target-specific condition. The schema-required service_disrupted value is false because availability is unknown, not because normal operation was affirmatively verified. No evidence proves defacement, DNS redirection, outage, duration, recovery, internal access, labor-service disruption, confidentiality loss, data exposure, people impact or financial loss.',
	service_disrupted = false, estimated_downtime_hours = NULL, financial_impact = NULL, financial_impact_currency = NULL, cve_ids = '[]'::jsonb, confidentiality_impacted = NULL, integrity_impacted = NULL, availability_impacted = NULL, data_impacted = NULL, people_impacted = NULL, systems_impacted = NULL, money_impacted = NULL, service_availability_impacted = NULL, updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-inpsasel-2017-08-07';

UPDATE incident_severity_assessments SET severity_level = 'unknown', functional_impact = 'unknown', information_impact = 'unknown', recoverability = 'unknown', affected_scope = 'single_system', critical_service_impact = 'unknown', public_confidence_impact = 'limited', rationale = 'INPSASEL was named as a campaign target, but target-specific integrity, availability and operational effects are not established.', confidence_level = 'medium', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-inpsasel-2017-08-07';

UPDATE incident_attackers SET observed_summary = 'IT Projects and El Pitazo attribute the broader campaign to The Binary Guardians. Two exact actor posts are visibly available but contain only campaign-wide messages and do not name INPSASEL, so target-specific causality remains reported rather than technically confirmed.', attribution_confidence = 'medium', attribution_basis = 'media_report', claim_source_id = 'tbguardians-inpsasel-2017-08-07-source-1', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-inpsasel-2017-08-07' AND attacker_id = 'NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'IT Projects y El Pitazo, 2017-08-07', event_type = 'disclosure', description = 'IT Projects publicó inpsasel.gob.ve y El Pitazo nombró Inpsaasel entre los objetivos reportados; ninguna fuente individualizó el estado técnico del portal.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-inpsasel-2017-08-07-event-1';
UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'Estados 894602070535307264 y 894605236001787905', event_type = 'claim', description = 'The Binary Guardians difundió dos mensajes generales de campaña; ambos estados exactos están visibles y ninguno nombra a INPSASEL.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-inpsasel-2017-08-07-event-2';
UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'Listas públicas del 7 de agosto de 2017', event_type = 'publication', description = 'Dos fuentes publicaron listas que incluyen a INPSASEL o su dominio, sin artefacto ni condición técnica individual.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-inpsasel-2017-08-07-event-3';

UPDATE incident_verifications
SET has_official_statement = false, strongest_source_url = 'https://itp-projects.com/venezuela-hacktivistas-en-desobediencia-civil-electronica-realizan-ataque-masivo-portales-web', missing_evidence_items = '["target-specific capture or measurement of inpsasel.gob.ve", "statement from INPSASEL", "target-specific technical method and initial vector", "individual portal condition, duration and recovery", "evidence of any internal-system, labor-service or data impact"]'::jsonb,
	conflicting_evidence_items = '["Sources describe defacement or hacking at campaign level without mapping a condition to INPSASEL", "El Pitazo says some listed pages only failed to load from traffic and others returned to normal", "IT Projects gives the exact domain but no target artifact", "the three exact posts embedded by El Pitazo are visible but do not name INPSASEL"]'::jsonb,
	analyst_notes = '["The unique Luna owner inspected both stored evidence rows; Root independently recovered and inspected both complete pages, correcting the worker access limitation for IT Projects.", "Root rendered statuses 894602070535307264, 894605236001787905 and 894585636493066240. None names INPSASEL.", "No exact duplicate exists. The 2024 INPSASEL incident has a different date and official victim-context statement; other 7 August entries are separate victims."]'::jsonb,
	review_recommendation = 'retain_with_corrections', verified_at = transaction_timestamp(), verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-058', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-inpsasel-2017-08-07';

WITH deleted AS (
	DELETE FROM record_translations
	WHERE record_id = 'tbguardians-inpsasel-2017-08-07'
		OR record_id LIKE 'tbguardians-inpsasel-2017-08-07-%'
		OR record_id IN ('bd597c7f-0d35-4c6e-9971-bd6a8ec74c36', '7a8de448-e057-4cb1-ac51-77dda58e9df2')
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-inpsasel-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
	RETURNING id
) SELECT count(*) AS invalidated_translations FROM deleted;

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id = c.source_id AND e.incident_id = c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id = v.source_id AND e.incident_id = v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id = a.claim_source_id AND e.incident_id = a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 52 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-inpsasel-2017-08-07') <> 2 THEN RAISE EXCEPTION 'Batch 52 final evidence count is not two'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-inpsasel-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 52 final chronology count is not three'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-inpsasel-2017-08-07' OR record_id LIKE 'tbguardians-inpsasel-2017-08-07-%' OR record_id IN ('bd597c7f-0d35-4c6e-9971-bd6a8ec74c36', '7a8de448-e057-4cb1-ac51-77dda58e9df2') OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-inpsasel-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 0 THEN RAISE EXCEPTION 'Batch 52 stale translations remain'; END IF;
END $$;

COMMIT;
