\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-inces-2017-08-07') <> 1 THEN RAISE EXCEPTION 'Batch 51 target incident missing or duplicated'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-inces-2017-08-07') <> 2 THEN RAISE EXCEPTION 'Batch 51 expected two evidence rows'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-inces-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 51 expected three chronology rows'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-inces-2017-08-07' OR record_id LIKE 'tbguardians-inces-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-inces-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 38 THEN RAISE EXCEPTION 'Batch 51 expected 38 stale translations'; END IF;
END $$;

UPDATE incidents
SET title = 'IT Projects y Maduradas reportaron a INCES/INCE entre los objetivos de la campaña del 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, IT Projects publicó una lista parcial que incluye INCES.GOB.VE y Maduradas reportó a “INCE” entre varias páginas presuntamente hackeadas durante la campaña atribuida a The Binary Guardians. Ambas páginas fueron recuperadas e inspeccionadas. Los cuatro estados X exactos incrustados por Maduradas están visibles, pero corresponden al CNE o a la Asamblea y ninguno nombra a INCES. Las fuentes corroboran la inclusión reportada del objetivo, no su condición técnica individual. No se encontró captura de INCES, medición, declaración oficial ni evidencia que demuestre defacement, redirección DNS, indisponibilidad, duración, recuperación, acceso interno, exfiltración o impacto en datos o servicios educativos.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-inces-2017-08-07';

UPDATE incident_date_summaries SET probable_start_date = NULL, publicly_reported_at = DATE '2017-08-07', attacker_claimed_at = DATE '2017-08-07', ransom_deadline = NULL, official_statement_date = NULL, primary_timeline_date = DATE '2017-08-07', best_estimated_incident_date_confidence = 'high', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-inces-2017-08-07';

UPDATE incident_evidence_sources
SET title = 'Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name = 'IT Projects C.A.', published_at = DATE '2017-08-07', published_at_raw = 'IT Projects — 07/08/2017', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo recuperado e inspeccionado por Root en navegador Chromium renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["la lista parcial publicada incluye http://INCES.GOB.VE", "el artículo atribuye al conjunto una campaña de defacement contra más de 30 portales", "no muestra captura o estado individual del dominio de INCES"]'::jsonb,
	traceability = '[{"inspection":"full article recovered and read in rendered Chromium by Root","checked_at":"2026-08-31","target_string":"http://INCES.GOB.VE"}]'::jsonb,
	uncertainty_explanation = 'The exact domain is recoverable in a secondary target list, but the article provides no target-specific capture, measurement, victim statement or technical artifact.', relevance_explanation = 'Best exact-domain source; supports target-list inclusion only.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-inces-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = '¡Protesta digital! Hackearon varias páginas web del gobierno: otra vez le tocó al CNE', publisher_name = 'Redacción Maduradas', published_at = DATE '2017-08-07', published_at_raw = '7 agosto, 2017 / 12:01 pm', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo y cuatro estados X incrustados inspeccionados por Root en navegador renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["Maduradas reports INCE among websites allegedly hacked alongside CANTV, Movilnet, TSJ, CICPC and INTT", "the article is centered on the CNE and supplies no INCES domain or target artifact", "all four embedded posts concern the CNE or Assembly and none names INCES"]'::jsonb,
	traceability = '[{"inspection":"full article read in rendered browser by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894575758412316672","finding":"rendered; Jesús Medina post about CNE, no INCES"},{"platform":"X/Twitter","status_id":"894578251867271168","finding":"rendered; Ana Virginia Escobar post about CNE, no INCES"},{"platform":"X/Twitter","status_id":"894577650223767552","finding":"rendered; VPItv post about CNE, no INCES"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; official Assembly report about its own site, no INCES"}]'::jsonb,
	uncertainty_explanation = 'Second named-target report but no exact domain, direct observation or target artifact; embedded social evidence concerns other victims.', relevance_explanation = 'Corroborates the public report that INCE/INCES appeared in the campaign, not a target-specific technical effect.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-inces-2017-08-07-source-2';

UPDATE incident_classifications SET category = 'undetermined', subcategory = 'reported_campaign_target', confidence_level = 'medium', rationale = 'IT Projects lists INCES.GOB.VE and Maduradas names INCE, but neither maps a capture, measurement or technical effect to the target. Campaign-level defacement and outages cannot be assigned to INCES.', source_id = 'tbguardians-inces-2017-08-07-source-1', updated_at = transaction_timestamp() WHERE id = '9f2f9f60-a7f9-4ff2-930e-ef1eb75ebcc6';

UPDATE incident_vectors SET vector = 'unknown', vector_detail = 'The exact target-specific initial vector and mechanism are not public; sources only place INCES/INCE in a broader web campaign.', confidence_level = 'low', source_id = NULL, updated_at = transaction_timestamp() WHERE id = '419474b8-6679-4599-875b-ce99a6f2dcd0';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL, data_leak_confirmed = NULL, contains_payment_data = NULL, contains_personal_data = NULL, contains_credentials = NULL, affected_system_types = '["portal público reportado de INCES"]'::jsonb, exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb, exposed_record_count = NULL, affected_person_count = NULL,
	impact_description = 'Sources report INCES/INCE or INCES.GOB.VE among campaign targets, but neither establishes its target-specific condition. The schema-required service_disrupted value is false because availability is unknown, not because normal operation was affirmatively verified. No evidence proves defacement, DNS redirection, outage, duration, recovery, internal access, educational-service disruption, confidentiality loss, data exposure, people impact or financial loss.',
	service_disrupted = false, estimated_downtime_hours = NULL, financial_impact = NULL, financial_impact_currency = NULL, cve_ids = '[]'::jsonb, confidentiality_impacted = NULL, integrity_impacted = NULL, availability_impacted = NULL, data_impacted = NULL, people_impacted = NULL, systems_impacted = NULL, money_impacted = NULL, service_availability_impacted = NULL, updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-inces-2017-08-07';

UPDATE incident_severity_assessments SET severity_level = 'unknown', functional_impact = 'unknown', information_impact = 'unknown', recoverability = 'unknown', affected_scope = 'single_system', critical_service_impact = 'unknown', public_confidence_impact = 'limited', rationale = 'INCES/INCE was named as a campaign target, but target-specific integrity, availability and operational effects are not established.', confidence_level = 'medium', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-inces-2017-08-07';

UPDATE incident_attackers SET observed_summary = 'IT Projects and Maduradas attribute the broader campaign to The Binary Guardians. The exact rendered posts in Maduradas concern the CNE or Assembly and do not name INCES, so target-specific causality remains reported rather than technically confirmed.', attribution_confidence = 'medium', attribution_basis = 'media_report', claim_source_id = 'tbguardians-inces-2017-08-07-source-2', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-inces-2017-08-07' AND attacker_id = 'NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'IT Projects y Maduradas, 2017-08-07', event_type = 'disclosure', description = 'IT Projects publicó INCES.GOB.VE y Maduradas nombró INCE entre los objetivos reportados; ninguna fuente individualizó el estado técnico del portal.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-inces-2017-08-07-event-1';
UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'Mensajes públicos del 7 de agosto de 2017', event_type = 'claim', description = 'The Binary Guardians fue atribuido como actor de la campaña; los cuatro estados exactos incrustados por Maduradas corresponden a otros objetivos.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-inces-2017-08-07-event-2';
UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'Listas públicas del 7 de agosto de 2017', event_type = 'publication', description = 'Dos fuentes publicaron listas que incluyen a INCES/INCE o su dominio, sin artefacto ni condición técnica individual.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-inces-2017-08-07-event-3';

UPDATE incident_verifications
SET has_official_statement = false, strongest_source_url = 'https://maduradas.com/protesta-digital-hackearon-varias-paginas-web-del-gobierno-otra-vez-le-toco-al-cne/', missing_evidence_items = '["target-specific capture or measurement of inces.gob.ve", "statement from INCES", "target-specific technical method and initial vector", "individual portal condition, duration and recovery", "evidence of any internal-system, educational-service or data impact"]'::jsonb,
	conflicting_evidence_items = '["Sources describe defacement or hacking at campaign level without mapping a condition to INCES", "IT Projects gives the exact INCES domain but no target artifact", "the four exact posts in Maduradas are visibly available but concern the CNE or Assembly"]'::jsonb,
	analyst_notes = '["The unique Luna owner inspected both stored evidence rows; Root independently inspected both complete pages and corrected the worker access limitation for IT Projects through rendered Chromium.", "Root rendered statuses 894575758412316672, 894578251867271168, 894577650223767552 and 894585636493066240. None names INCES.", "No exact duplicate exists. The 2025 privilege and 2026 J1NX5 INCES claims concern different dates, actors and alleged effects; other 7 August entries are separate victims."]'::jsonb,
	review_recommendation = 'retain_with_corrections', verified_at = transaction_timestamp(), verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-057', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-inces-2017-08-07';

WITH deleted AS (DELETE FROM record_translations WHERE record_id = 'tbguardians-inces-2017-08-07' OR record_id LIKE 'tbguardians-inces-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-inces-2017-08-07:NHQeqoeN1h8ZQbNbr1rew') RETURNING id) SELECT count(*) AS invalidated_translations FROM deleted;

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id = c.source_id AND e.incident_id = c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id = v.source_id AND e.incident_id = v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id = a.claim_source_id AND e.incident_id = a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 51 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-inces-2017-08-07') <> 2 THEN RAISE EXCEPTION 'Batch 51 final evidence count is not two'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-inces-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 51 final chronology count is not three'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-inces-2017-08-07' OR record_id LIKE 'tbguardians-inces-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-inces-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 0 THEN RAISE EXCEPTION 'Batch 51 stale translations remain'; END IF;
END $$;

COMMIT;
