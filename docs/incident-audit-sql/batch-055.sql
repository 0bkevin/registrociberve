\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-mercadolibre-2017-08-07') <> 1 THEN RAISE EXCEPTION 'Batch 55 target incident missing or duplicated'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-mercadolibre-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 55 expected three evidence rows'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-mercadolibre-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 55 expected three chronology rows'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-mercadolibre-2017-08-07' OR record_id LIKE 'tbguardians-mercadolibre-2017-08-07-%' OR record_id IN ('c0b0c7a4-52b6-49b8-a401-86c10cbfdee3', '9070bb39-88ff-4efa-ace1-e70058e51a5d') OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-mercadolibre-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 48 THEN RAISE EXCEPTION 'Batch 55 expected 48 stale translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id = 'audit-src-mercadolibre-x-894596214196404225') THEN RAISE EXCEPTION 'Batch 55 new evidence ID already exists'; END IF;
END $$;

UPDATE incidents
SET title = 'Fran Monroy reportó a Mercado Libre Venezuela entre las páginas caídas durante la campaña del 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, un estado exacto y visible del periodista especializado en tecnología Fran Monroy enumeró a Mercado Libre entre varias páginas caídas durante #Festihackers. Runrun.es incrustó esa publicación y vinculó la lista con la campaña atribuida a The Binary Guardians; El Pitazo incluyó a Mercado Libre entre al menos 25 objetivos reportados e IT Projects publicó mercadolibre.com.ve en su lista parcial. Esto respalda una indisponibilidad puntual reportada del portal público, pero no demuestra defacement, redirección DNS, método, duración, recuperación individual ni causalidad del actor. No se encontró declaración de Mercado Libre, captura del portal, telemetría, afectación de servicio de comercio electrónico o transacciones, acceso a sistemas internos, exfiltración ni impacto en clientes o datos.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-mercadolibre-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date = NULL, publicly_reported_at = DATE '2017-08-07', attacker_claimed_at = DATE '2017-08-07', ransom_deadline = NULL, official_statement_date = NULL, primary_timeline_date = DATE '2017-08-07', best_estimated_incident_date_confidence = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-mercadolibre-2017-08-07';

UPDATE incident_evidence_sources
SET title = 'Hackean al menos 25 páginas webs y llaman a protestar', publisher_name = 'Redacción El Pitazo / EFE', published_at = DATE '2017-08-07', published_at_raw = '7 de agosto de 2017', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo y tres estados X incrustados inspeccionados por Root en navegador renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["El Pitazo enumeró a Mercado Libre entre al menos 25 páginas víctimas reportadas", "el artículo dice que la mayoría de las páginas fueron pirateadas, algunas no cargaron y otras volvieron a la normalidad sin mapear una condición a Mercado Libre", "sus estados X incrustados son generales o pertenecen a la Asamblea y ninguno nombra a Mercado Libre"]'::jsonb,
	traceability = '[{"inspection":"full article read in rendered browser by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign fall statement, no Mercado Libre"},{"platform":"X/Twitter","status_id":"894605236001787905","finding":"rendered; campaign hashtag, no Mercado Libre"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; official Assembly report about its own site, not Mercado Libre"}]'::jsonb,
	uncertainty_explanation = 'Contemporary named-target reporting, but aggregate campaign effects are not mapped to Mercado Libre and no target artifact or victim confirmation is supplied.', relevance_explanation = 'Supports Mercado Libre inclusion in the campaign, not a particular technical condition.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-mercadolibre-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = 'Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name = 'IT Projects C.A.', published_at = DATE '2017-08-07', published_at_raw = 'IT Projects — 07/08/2017', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo recuperado e inspeccionado por Root en navegador Chromium renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["la lista parcial publicada incluye http://mercadolibre.com.ve", "el artículo atribuye al conjunto una campaña de defacement contra más de 30 portales", "no muestra captura o estado individual del dominio de Mercado Libre"]'::jsonb,
	traceability = '[{"inspection":"full article recovered and read in rendered Chromium by Root","checked_at":"2026-08-31","target_string":"http://mercadolibre.com.ve"}]'::jsonb,
	uncertainty_explanation = 'The exact domain is recoverable in a secondary target list, but the article provides no target-specific capture, measurement, victim statement or technical artifact.', relevance_explanation = 'Exact-domain campaign-list support only.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-mercadolibre-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title = 'Grupo de hackers tumban varias páginas web venezolanas públicas y privadas en protesta', publisher_name = 'Redacción Runrun.es / EFE', published_at = DATE '2017-08-07', published_at_raw = '07/08/2017', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo y tres estados X incrustados inspeccionados por Root en navegador renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["el artículo incrusta el estado exacto de Fran Monroy que nombra a Mercado Libre entre páginas caídas", "vincula esa lista con la campaña atribuida a The Binary Guardians", "sus dos estados del actor son generales y no nombran a Mercado Libre"]'::jsonb,
	traceability = '[{"inspection":"full article read in rendered browser by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894596214196404225","finding":"rendered; directly names Mercado Libre among pages down"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign statement, no Mercado Libre"},{"platform":"X/Twitter","status_id":"894569499667685376","finding":"rendered; political campaign support, no Mercado Libre"}]'::jsonb,
	uncertainty_explanation = 'Strong bridge to a target-specific contemporaneous report of unavailability, but neither article nor post provides telemetry, duration, mechanism, recovery or actor causality.', relevance_explanation = 'Best stored bridge to target-specific reported availability evidence; malformed claims removed.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-mercadolibre-2017-08-07-source-3';

INSERT INTO incident_evidence_sources (id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw, accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level, supported_claims, traceability, uncertainty_explanation, relevance_explanation, archived_url, language, created_at, updated_at)
VALUES ('audit-src-mercadolibre-x-894596214196404225', 'tbguardians-mercadolibre-2017-08-07', 4, 'https://x.com/fmonroy/status/894596214196404225', '@fmonroy incluye Mercado Libre entre páginas caídas durante #Festihackers', 'Fran Monroy Moret (@fmonroy)', DATE '2017-08-07', '2017-08-07 16:28:52 UTC', transaction_timestamp(), 'Exact post rendered through the official X/Twitter embed and visibly inspected by Root on 2026-08-31 UTC', 'social_media', 'primary', 'medium',
	'["Fran Monroy names Mercado Libre among several pages down during #Festihackers", "the post is contemporaneous and target-specific", "the post does not state a cause, duration, domain, technical method or recovery"]'::jsonb,
	'[{"platform":"X/Twitter","status_id":"894596214196404225","inspection":"official rendered embed","account":"Fran Monroy Moret @fmonroy","checked_at":"2026-08-31"}]'::jsonb,
	'Primary contemporaneous public observation, not telemetry or a victim statement; it does not prove causation by The Binary Guardians or establish whether marketplace or transaction services beyond the public portal were affected.', 'Strongest target-specific evidence for reported public-portal unavailability.', NULL, 'es', transaction_timestamp(), transaction_timestamp());

UPDATE incident_classifications
SET category = 'availability', subcategory = 'website_outage_or_take_down', confidence_level = 'medium', rationale = 'Fran Monroy contemporaneously listed Mercado Libre among pages down, while El Pitazo and IT Projects named it in the surrounding campaign. This supports reported public-portal unavailability, not defacement, DNS redirection, marketplace/transaction disruption, internal compromise or proven actor causality.', source_id = 'audit-src-mercadolibre-x-894596214196404225', updated_at = transaction_timestamp()
WHERE id = 'c0b0c7a4-52b6-49b8-a401-86c10cbfdee3';

UPDATE incident_vectors
SET vector = 'unknown', vector_detail = 'The reported public-portal unavailability does not reveal whether the cause was malicious traffic, DNS, web access, a vulnerability, maintenance or another condition.', confidence_level = 'low', source_id = NULL, updated_at = transaction_timestamp()
WHERE id = '9070bb39-88ff-4efa-ace1-e70058e51a5d';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL, data_leak_confirmed = NULL, contains_payment_data = NULL, contains_personal_data = NULL, contains_credentials = NULL, affected_system_types = '["portal web público de Mercado Libre"]'::jsonb, exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb, exposed_record_count = NULL, affected_person_count = NULL,
	impact_description = 'Fran Monroy reported Mercado Libre among pages down during the campaign. No evidence establishes the exact domain state, duration, recovery, altered content, DNS redirection, marketplace or transaction-service impact, internal-system access, confidentiality loss, data exposure, people impact or financial loss.',
	service_disrupted = true, estimated_downtime_hours = NULL, financial_impact = NULL, financial_impact_currency = NULL, cve_ids = '[]'::jsonb, confidentiality_impacted = NULL, integrity_impacted = NULL, availability_impacted = true, data_impacted = NULL, people_impacted = NULL, systems_impacted = true, money_impacted = NULL, service_availability_impacted = true, updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-mercadolibre-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'degraded_non_critical', information_impact = 'unknown', recoverability = 'unknown', affected_scope = 'single_system', critical_service_impact = 'none', public_confidence_impact = 'limited', rationale = 'Contemporaneous target-specific report of public-portal unavailability, without established duration, marketplace/transaction impact, internal compromise or data impact.', confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-mercadolibre-2017-08-07';

UPDATE incident_attackers
SET observed_summary = 'Runrun.es, El Pitazo and IT Projects placed Mercado Libre in the campaign attributed to The Binary Guardians, but the exact actor posts inspected do not name Mercado Libre. The target-specific Fran Monroy post reports unavailability without proving actor causality.', attribution_confidence = 'medium', attribution_basis = 'media_report', claim_source_id = 'tbguardians-mercadolibre-2017-08-07-source-3', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-mercadolibre-2017-08-07' AND attacker_id = 'NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = '@fmonroy, 2017-08-07 16:28:52 UTC', event_type = 'disclosure', description = 'Fran Monroy enumeró a Mercado Libre entre varias páginas caídas durante #Festihackers; no documentó duración, causa, dominio exacto ni recuperación.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-mercadolibre-2017-08-07-event-1';
UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'Mensajes de campaña de @TBGuardians del 7 de agosto', event_type = 'claim', description = 'The Binary Guardians difundió mensajes generales de campaña; ninguno de los estados exactos inspeccionados del actor nombra a Mercado Libre.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-mercadolibre-2017-08-07-event-2';
UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'El Pitazo, IT Projects y Runrun.es, 2017-08-07', event_type = 'publication', description = 'Tres fuentes publicaron listas que incluyen a Mercado Libre; solo el estado exacto de Fran Monroy individualiza la disponibilidad reportada.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-mercadolibre-2017-08-07-event-3';

UPDATE incident_verifications
SET has_official_statement = false, strongest_source_url = 'https://x.com/fmonroy/status/894596214196404225', missing_evidence_items = '["direct capture or measurement of mercadolibre.com.ve while unavailable", "statement from Mercado Libre", "technical cause and initial vector", "duration and exact recovery", "evidence of any marketplace, transaction, internal-system, user or data impact"]'::jsonb,
	conflicting_evidence_items = '["Campaign coverage describes broad defacement while the exact target-specific post reports only that Mercado Libre was down", "IT Projects gives the exact domain but no target artifact", "the exact actor posts inspected do not name Mercado Libre or connect it to a technical method"]'::jsonb,
	analyst_notes = '["The replacement unique Luna owner inspected all three stored evidence rows; Root independently read all three complete pages and recovered IT Projects in rendered Chromium.", "Root rendered five unique exact X statuses: 894596214196404225, 894602070535307264, 894605236001787905, 894569499667685376 and 894585636493066240. Only the Fran Monroy status names Mercado Libre; the last concerns the Assembly.", "The exact Fran Monroy status was added as target-specific evidence. General and different-victim posts were not added.", "The current 360-row inventory contains no separate late-July Mercado Libre incident despite the pre-audit description asserting one; that unsupported cross-reference was removed."]'::jsonb,
	review_recommendation = 'retain_with_corrections', verified_at = transaction_timestamp(), verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_061_mercadolibre_r2', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-mercadolibre-2017-08-07';

WITH deleted AS (
	DELETE FROM record_translations WHERE record_id = 'tbguardians-mercadolibre-2017-08-07' OR record_id LIKE 'tbguardians-mercadolibre-2017-08-07-%' OR record_id IN ('c0b0c7a4-52b6-49b8-a401-86c10cbfdee3', '9070bb39-88ff-4efa-ace1-e70058e51a5d') OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-mercadolibre-2017-08-07:NHQeqoeN1h8ZQbNbr1rew') RETURNING id
) SELECT count(*) AS invalidated_translations FROM deleted;

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id = c.source_id AND e.incident_id = c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id = v.source_id AND e.incident_id = v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id = a.claim_source_id AND e.incident_id = a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 55 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-mercadolibre-2017-08-07') <> 4 THEN RAISE EXCEPTION 'Batch 55 final evidence count is not four'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-mercadolibre-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 55 final chronology count is not three'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-mercadolibre-2017-08-07' OR record_id LIKE 'tbguardians-mercadolibre-2017-08-07-%' OR record_id IN ('c0b0c7a4-52b6-49b8-a401-86c10cbfdee3', '9070bb39-88ff-4efa-ace1-e70058e51a5d') OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-mercadolibre-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 0 THEN RAISE EXCEPTION 'Batch 55 stale translations remain'; END IF;
END $$;

COMMIT;
