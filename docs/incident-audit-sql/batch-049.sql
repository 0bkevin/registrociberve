\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-fona-2017-08-07') <> 1 THEN RAISE EXCEPTION 'Batch 49 target incident missing or duplicated'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-fona-2017-08-07') <> 2 THEN RAISE EXCEPTION 'Batch 49 expected two evidence rows'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-fona-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 49 expected three chronology rows'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-fona-2017-08-07' OR record_id LIKE 'tbguardians-fona-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-fona-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 34 THEN RAISE EXCEPTION 'Batch 49 expected 34 stale translations'; END IF;
END $$;

UPDATE incidents
SET title = 'El Pitazo e IT Projects incluyeron al portal de FONA entre los objetivos reportados de la campaña del 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, El Pitazo incluyó a FONA entre al menos 25 páginas reportadas como víctimas de la campaña atribuida a The Binary Guardians. IT Projects publicó una lista parcial que contiene FONA.GOB.VE. Ambas páginas fueron recuperadas e inspeccionadas; sus descripciones de defacement, páginas que no cargaban y recuperación corresponden al conjunto de la campaña y no individualizan la condición del portal de FONA. Los tres estados X exactos incrustados en El Pitazo están visibles, pero son generales o pertenecen a la Asamblea y ninguno nombra a FONA. El registro se conserva como objetivo reportado; no hay captura, medición, declaración oficial ni evidencia técnica que demuestre para FONA defacement, redirección DNS, indisponibilidad, duración, recuperación, acceso interno, exfiltración o impacto en servicios.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-fona-2017-08-07';

UPDATE incident_date_summaries SET probable_start_date = NULL, publicly_reported_at = DATE '2017-08-07', attacker_claimed_at = DATE '2017-08-07', ransom_deadline = NULL, official_statement_date = NULL, primary_timeline_date = DATE '2017-08-07', best_estimated_incident_date_confidence = 'high', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-fona-2017-08-07';

UPDATE incident_evidence_sources
SET title = 'Hackean al menos 25 páginas webs y llaman a protestar', publisher_name = 'Redacción El Pitazo / EFE', published_at = DATE '2017-08-07', published_at_raw = '7 de agosto de 2017', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo y tres estados X incrustados inspeccionados por Root en navegador renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["El Pitazo enumeró a FONA entre al menos 25 páginas víctimas reportadas", "el artículo dice que la mayoría de las páginas fueron pirateadas, algunas no cargaron y otras volvieron a la normalidad sin mapear una condición a FONA", "sus tres estados X incrustados son generales o pertenecen a la Asamblea y ninguno nombra a FONA"]'::jsonb,
	traceability = '[{"inspection":"full article read in rendered browser by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign fall statement, no FONA"},{"platform":"X/Twitter","status_id":"894605236001787905","finding":"rendered; campaign hashtag, no FONA"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; official Assembly report about its own site, not FONA"}]'::jsonb,
	uncertainty_explanation = 'Contemporary named-target reporting, but aggregate campaign effects are not mapped to FONA and no target artifact or victim confirmation is supplied.', relevance_explanation = 'Supports that FONA was publicly listed in the campaign, not a target-specific technical effect.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-fona-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = 'Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name = 'IT Projects C.A.', published_at = DATE '2017-08-07', published_at_raw = 'IT Projects — 07/08/2017', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo recuperado e inspeccionado por Root en navegador Chromium renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["la lista parcial publicada incluye http://FONA.GOB.VE", "el artículo atribuye al conjunto una campaña de defacement contra más de 30 portales", "no muestra captura o estado individual del dominio de FONA"]'::jsonb,
	traceability = '[{"inspection":"full article recovered and read in rendered Chromium by Root","checked_at":"2026-08-31","target_string":"http://FONA.GOB.VE"}]'::jsonb,
	uncertainty_explanation = 'The exact domain is recoverable in a secondary target list, but the article provides no target-specific capture, measurement, victim statement or technical artifact.', relevance_explanation = 'Best exact-domain source; retained as target-list support only.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-fona-2017-08-07-source-2';

UPDATE incident_classifications SET category = 'undetermined', subcategory = 'reported_campaign_target', confidence_level = 'medium', rationale = 'El Pitazo names FONA and IT Projects lists FONA.GOB.VE, but neither maps a capture, measurement or technical effect to the target. Campaign-level defacement and outages cannot be assigned to FONA.', source_id = 'tbguardians-fona-2017-08-07-source-1', updated_at = transaction_timestamp() WHERE id = 'f6558c97-5ef1-468c-885c-49b589f3fa37';

UPDATE incident_vectors SET vector = 'unknown', vector_detail = 'The exact target-specific initial vector and mechanism are not public; sources only place FONA in a broader web campaign.', confidence_level = 'low', source_id = NULL, updated_at = transaction_timestamp() WHERE id = '7a25a256-15df-4541-9237-ad558d49c65c';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL, data_leak_confirmed = NULL, contains_payment_data = NULL, contains_personal_data = NULL, contains_credentials = NULL, affected_system_types = '["portal público reportado de FONA"]'::jsonb, exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb, exposed_record_count = NULL, affected_person_count = NULL,
	impact_description = 'Sources report FONA or FONA.GOB.VE among campaign targets, but neither establishes its target-specific condition. The schema-required service_disrupted value is false because availability is unknown, not because normal operation was affirmatively verified. No evidence proves defacement, DNS redirection, outage, duration, recovery, internal access, operational disruption, confidentiality loss, data exposure, people impact or financial loss.',
	service_disrupted = false, estimated_downtime_hours = NULL, financial_impact = NULL, financial_impact_currency = NULL, cve_ids = '[]'::jsonb, confidentiality_impacted = NULL, integrity_impacted = NULL, availability_impacted = NULL, data_impacted = NULL, people_impacted = NULL, systems_impacted = NULL, money_impacted = NULL, service_availability_impacted = NULL, updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-fona-2017-08-07';

UPDATE incident_severity_assessments SET severity_level = 'unknown', functional_impact = 'unknown', information_impact = 'unknown', recoverability = 'unknown', affected_scope = 'single_system', critical_service_impact = 'unknown', public_confidence_impact = 'limited', rationale = 'FONA was named as a campaign target, but target-specific integrity, availability and operational effects are not established.', confidence_level = 'medium', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-fona-2017-08-07';

UPDATE incident_attackers SET observed_summary = 'El Pitazo and IT Projects attribute the broader campaign to The Binary Guardians. The exact rendered actor posts inspected are campaign-wide and do not name FONA, so target-specific causality remains reported rather than technically confirmed.', attribution_confidence = 'medium', attribution_basis = 'media_report', claim_source_id = 'tbguardians-fona-2017-08-07-source-1', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-fona-2017-08-07' AND attacker_id = 'NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'El Pitazo e IT Projects, 2017-08-07', event_type = 'disclosure', description = 'El Pitazo enumeró a FONA e IT Projects publicó FONA.GOB.VE entre los objetivos reportados; ninguna fuente individualizó el estado técnico del portal.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-fona-2017-08-07-event-1';
UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'Estados generales de @TBGuardians del 7 de agosto de 2017', event_type = 'claim', description = 'The Binary Guardians difundió mensajes generales sobre la campaña; los estados exactos inspeccionados no nombran a FONA.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-fona-2017-08-07-event-2';
UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'Listas públicas del 7 de agosto de 2017', event_type = 'publication', description = 'Dos fuentes publicaron listas que incluyen a FONA o su dominio, sin artefacto ni condición técnica individual.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-fona-2017-08-07-event-3';

UPDATE incident_verifications
SET has_official_statement = false, strongest_source_url = 'https://elpitazo.net/politica/hackean-al-menos-25-paginas-webs-y-llaman-a-protestar/', missing_evidence_items = '["target-specific capture or measurement of fona.gob.ve", "statement from FONA", "target-specific technical method and initial vector", "individual portal condition, duration and recovery", "evidence of any internal-system, operational or data impact"]'::jsonb,
	conflicting_evidence_items = '["Sources describe defacement, non-loading pages and restoration at campaign level without mapping any condition to FONA", "IT Projects gives the exact FONA domain but no target artifact", "the exact actor posts inspected are visibly available but do not name FONA"]'::jsonb,
	analyst_notes = '["The unique Luna owner inspected both stored evidence rows; Root independently inspected both complete pages and corrected the worker access limitation for IT Projects through rendered Chromium.", "Root rendered exact X statuses 894602070535307264, 894605236001787905 and 894585636493066240. None names FONA; the last concerns the Assembly.", "No exact duplicate or other FONA incident exists. Other 7 August records are distinct victim-scoped campaign siblings."]'::jsonb,
	review_recommendation = 'retain_with_corrections', verified_at = transaction_timestamp(), verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-055', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-fona-2017-08-07';

WITH deleted AS (DELETE FROM record_translations WHERE record_id = 'tbguardians-fona-2017-08-07' OR record_id LIKE 'tbguardians-fona-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-fona-2017-08-07:NHQeqoeN1h8ZQbNbr1rew') RETURNING id) SELECT count(*) AS invalidated_translations FROM deleted;

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id = c.source_id AND e.incident_id = c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id = v.source_id AND e.incident_id = v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id = a.claim_source_id AND e.incident_id = a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 49 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-fona-2017-08-07') <> 2 THEN RAISE EXCEPTION 'Batch 49 final evidence count is not two'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-fona-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 49 final chronology count is not three'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-fona-2017-08-07' OR record_id LIKE 'tbguardians-fona-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-fona-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 0 THEN RAISE EXCEPTION 'Batch 49 stale translations remain'; END IF;
END $$;

COMMIT;
