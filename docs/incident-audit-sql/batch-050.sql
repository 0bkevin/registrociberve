\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-gobierno-en-linea-2017-08-07') <> 1 THEN RAISE EXCEPTION 'Batch 50 target incident missing or duplicated'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-gobierno-en-linea-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 50 expected three evidence rows'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-gobierno-en-linea-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 50 expected three chronology rows'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-gobierno-en-linea-2017-08-07' OR record_id LIKE 'tbguardians-gobierno-en-linea-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-gobierno-en-linea-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 50 THEN RAISE EXCEPTION 'Batch 50 expected 50 stale translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id = 'audit-src-gobierno-en-linea-x-894576248780935168') THEN RAISE EXCEPTION 'Batch 50 new evidence ID already exists'; END IF;
END $$;

UPDATE incidents
SET title = 'The Binary Guardians publicó una captura de gobiernoenlinea.gob.ve con contenido alterado el 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, la cuenta de The Binary Guardians publicó el estado exacto “http://gobiernoenlinea.gob.ve #DOWN!” y adjuntó una captura donde se ve ese dominio cargando el contenido político alterado de la campaña. El Pitazo y EFE/El Economista nombraron “Gobierno en línea”, e IT Projects publicó el dominio exacto en su lista parcial. La captura respalda una reclamación directa y target-specific de defacement del portal público, pero no es una adquisición forense independiente y no demuestra redirección DNS, método de acceso, duración de indisponibilidad, recuperación, compromiso de sistemas internos, exfiltración ni impacto en datos o servicios gubernamentales.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-gobierno-en-linea-2017-08-07';

UPDATE incident_date_summaries SET probable_start_date = NULL, publicly_reported_at = DATE '2017-08-07', attacker_claimed_at = DATE '2017-08-07', ransom_deadline = NULL, official_statement_date = NULL, primary_timeline_date = DATE '2017-08-07', best_estimated_incident_date_confidence = 'high', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-gobierno-en-linea-2017-08-07';

UPDATE incident_evidence_sources
SET title = 'Hackean al menos 25 páginas webs y llaman a protestar', publisher_name = 'Redacción El Pitazo / EFE', published_at = DATE '2017-08-07', published_at_raw = '7 de agosto de 2017', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo y tres estados X incrustados inspeccionados por Root en navegador renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["El Pitazo nombró Gobierno en línea entre al menos 25 páginas víctimas reportadas", "el artículo atribuye la campaña a The Binary Guardians", "sus tres estados X incrustados son generales o pertenecen a la Asamblea y ninguno nombra Gobierno en línea"]'::jsonb,
	traceability = '[{"inspection":"full article read in rendered browser by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign fall statement, no target"},{"platform":"X/Twitter","status_id":"894605236001787905","finding":"rendered; campaign hashtag, no target"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; official Assembly report about its own site"}]'::jsonb,
	uncertainty_explanation = 'Contemporary named-target reporting but no target artifact in this article; the target-specific screenshot comes from the separately inspected actor post.', relevance_explanation = 'Corroborates campaign inclusion and reported attribution.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-gobierno-en-linea-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = 'Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name = 'IT Projects C.A.', published_at = DATE '2017-08-07', published_at_raw = 'IT Projects — 07/08/2017', accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo recuperado e inspeccionado por Root en navegador Chromium renderizado el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["la lista parcial publicada incluye http://gobiernoenlinea.gob.ve", "el artículo atribuye al conjunto una campaña de defacement contra más de 30 portales", "no muestra una captura individual del dominio"]'::jsonb,
	traceability = '[{"inspection":"full article recovered and read in rendered Chromium by Root","checked_at":"2026-08-31","target_string":"http://gobiernoenlinea.gob.ve"}]'::jsonb,
	uncertainty_explanation = 'Exact-domain secondary corroboration, not independent technical acquisition of the target.', relevance_explanation = 'Corroborates the exact target domain and campaign context.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-gobierno-en-linea-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title = '“Hackean” webs de poderes públicos en Venezuela y llaman a protestar', publisher_name = 'EFE / El Economista', published_at = DATE '2017-08-07', published_at_raw = '7 de agosto de 2017 — 13:56 HS', accessed_at = transaction_timestamp(), accessed_at_raw = 'Navegador compartido recibió bloqueo geográfico 403; texto completo recuperado e inspeccionado mediante el lector web estructurado y contrastado con el dueño Luna el 2026-08-31 UTC', source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'high',
	supported_claims = '["EFE says the actor claimed Gobierno en línea among approximately 20 additional pages", "EFE observed that most campaign pages were altered while some did not load", "the article does not map an individual condition or exact domain to Gobierno en línea"]'::jsonb,
	traceability = '[{"inspection":"complete article text inspected by Root through structured web reader after rendered-browser geographic block","checked_at":"2026-08-31","relevant_lines":"23-36"}]'::jsonb,
	uncertainty_explanation = 'High-quality campaign report and named-target corroboration, but the target-specific technical artifact comes from the actor post.', relevance_explanation = 'Corroborates the named target and wider campaign; contaminated claims removed.', archived_url = NULL, language = 'es', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-gobierno-en-linea-2017-08-07-source-3';

INSERT INTO incident_evidence_sources (id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw, accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level, supported_claims, traceability, uncertainty_explanation, relevance_explanation, archived_url, language, created_at, updated_at)
VALUES ('audit-src-gobierno-en-linea-x-894576248780935168', 'tbguardians-gobierno-en-linea-2017-08-07', 4, 'https://x.com/TBGuardians/status/894576248780935168', '@TBGuardians publica gobiernoenlinea.gob.ve #DOWN con captura del contenido alterado', 'The Binary Guardians (@TBGuardians)', DATE '2017-08-07', '2017-08-07 15:09:32 UTC', transaction_timestamp(), 'Exact post rendered through official X/Twitter embed; 1919×1002 attached image independently recovered and visually inspected by Root on 2026-08-31 UTC', 'social_media', 'attribution', 'medium',
	'["the exact actor post explicitly names gobiernoenlinea.gob.ve and says #DOWN", "the attached image visibly shows gobiernoenlinea.gob.ve in the browser address bar with the campaign political content", "the post and image do not establish the initial vector, DNS method, duration, recovery or internal-system impact"]'::jsonb,
	'[{"platform":"X/Twitter","status_id":"894576248780935168","inspection":"official rendered embed","account":"The Binary Guardians @TBGuardians","checked_at":"2026-08-31"},{"media_id":"894576215218106368","image_url":"https://pbs.twimg.com/media/DGosU_yWsAA5DJf.jpg?name=orig","dimensions":"1919x1002","sha256":"81b5d397379de111ba45576a8ed1f69332a590b2839f3f0c918ba504f803c6e3","finding":"address bar visibly shows gobiernoenlinea.gob.ve with altered campaign content"}]'::jsonb,
	'Primary actor-claim artifact rather than independent forensic acquisition; #DOWN does not establish a measured outage or duration.', 'Strongest target-specific evidence for public-site defacement and actor claim.', NULL, 'es', transaction_timestamp(), transaction_timestamp());

UPDATE incident_classifications SET category = 'information_content_security', subcategory = 'website_defacement', confidence_level = 'medium', rationale = 'The actor account published a target-specific screenshot visibly showing gobiernoenlinea.gob.ve with the campaign content. This supports public-site defacement, while DNS redirection and the initial method remain unproven.', source_id = 'audit-src-gobierno-en-linea-x-894576248780935168', updated_at = transaction_timestamp() WHERE id = 'acc6923e-bc53-4989-8ac5-7c83b84c8f24';

UPDATE incident_vectors SET vector = 'web', vector_detail = 'The screenshot shows altered content on the public portal, but the initial access method is unknown; no target-specific evidence proves DNS compromise or redirection.', confidence_level = 'medium', source_id = 'audit-src-gobierno-en-linea-x-894576248780935168', updated_at = transaction_timestamp() WHERE id = 'fd2ca3af-c481-4111-969e-bbabbdf68966';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = false, data_leak_confirmed = false, contains_payment_data = NULL, contains_personal_data = NULL, contains_credentials = NULL, affected_system_types = '["sitio web público"]'::jsonb, exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb, exposed_record_count = NULL, affected_person_count = NULL,
	impact_description = 'The Binary Guardians published a screenshot visibly showing altered political content at gobiernoenlinea.gob.ve. Although the post says #DOWN, no independent measurement establishes target availability, duration or recovery. No evidence proves a DNS method, internal-system access, confidentiality loss, data exposure, people impact, service impact or financial loss.',
	service_disrupted = false, estimated_downtime_hours = NULL, financial_impact = NULL, financial_impact_currency = NULL, cve_ids = '[]'::jsonb, confidentiality_impacted = false, integrity_impacted = true, availability_impacted = NULL, data_impacted = false, people_impacted = false, systems_impacted = true, money_impacted = false, service_availability_impacted = NULL, updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-gobierno-en-linea-2017-08-07';

UPDATE incident_severity_assessments SET severity_level = 'low', functional_impact = 'minimal', information_impact = 'integrity_loss', recoverability = 'unknown', affected_scope = 'single_system', critical_service_impact = 'unknown', public_confidence_impact = 'limited', rationale = 'Target-specific actor screenshot supports public-content alteration, but no outage duration, critical-service loss, internal compromise or data impact is established.', confidence_level = 'medium', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-gobierno-en-linea-2017-08-07';

UPDATE incident_attackers SET observed_summary = 'The Binary Guardians account directly named gobiernoenlinea.gob.ve, stated #DOWN and published a screenshot visibly showing the campaign content on that domain. This strongly establishes the public actor claim and artifact provenance, not forensic causation or the technical access method.', attribution_confidence = 'medium', attribution_basis = 'actor_claim', claim_source_id = 'audit-src-gobierno-en-linea-x-894576248780935168', updated_at = transaction_timestamp() WHERE incident_id = 'tbguardians-gobierno-en-linea-2017-08-07' AND attacker_id = 'NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = '@TBGuardians, 2017-08-07 15:09:32 UTC', event_type = 'claim', description = 'La cuenta de The Binary Guardians nombró gobiernoenlinea.gob.ve, afirmó #DOWN y publicó una captura que muestra contenido político alterado en ese dominio.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-gobierno-en-linea-2017-08-07-event-1';
UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'Mensajes de campaña del 7 de agosto', event_type = 'claim', description = 'The Binary Guardians difundió mensajes generales de campaña; el estado 894576248780935168 es el artefacto target-specific de este registro.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-gobierno-en-linea-2017-08-07-event-2';
UPDATE incident_chronology_events SET occurred_at = DATE '2017-08-07', event_date_raw = 'El Pitazo, IT Projects y EFE, 2017-08-07', event_type = 'publication', description = 'Tres fuentes nombraron Gobierno en línea o su dominio entre los objetivos de la campaña.', updated_at = transaction_timestamp() WHERE id = 'tbguardians-gobierno-en-linea-2017-08-07-event-3';

UPDATE incident_verifications
SET has_official_statement = false, strongest_source_url = 'https://x.com/TBGuardians/status/894576248780935168', missing_evidence_items = '["independent capture or measurement of gobiernoenlinea.gob.ve", "statement from the portal operator", "technical cause and initial vector", "availability duration and exact recovery", "evidence of any internal-system, service or data impact"]'::jsonb,
	conflicting_evidence_items = '["The actor post says #DOWN while its attached image visibly shows altered content loaded at the domain; no independent availability measurement resolves the portal condition", "Campaign coverage mixes defacement, non-loading pages and recovery without target-specific mapping", "DNS redirection is described at campaign level elsewhere but is not proven for this domain"]'::jsonb,
	analyst_notes = '["The unique Luna owner inspected all three stored evidence rows; Root independently inspected all three, recovering IT Projects in rendered Chromium and El Economista through the structured reader after a geographic browser block.", "Root rendered exact X statuses 894602070535307264, 894605236001787905, 894585636493066240, 894576248780935168 and 894577787012558853. Only 894576248780935168 names this target.", "Root visually inspected the target-specific 1919x1002 image. Status 894577787012558853 and its 2732x1720 image were also inspected and show tsj.gob.ve, a different victim.", "No exact duplicate or other active Gobierno en línea incident exists. A reported 31 July condition is a separate earlier event and is not merged."]'::jsonb,
	review_recommendation = 'retain_with_corrections', verified_at = transaction_timestamp(), verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-056', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-gobierno-en-linea-2017-08-07';

WITH deleted AS (DELETE FROM record_translations WHERE record_id = 'tbguardians-gobierno-en-linea-2017-08-07' OR record_id LIKE 'tbguardians-gobierno-en-linea-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-gobierno-en-linea-2017-08-07:NHQeqoeN1h8ZQbNbr1rew') RETURNING id) SELECT count(*) AS invalidated_translations FROM deleted;

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id = c.source_id AND e.incident_id = c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id = v.source_id AND e.incident_id = v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id = a.claim_source_id AND e.incident_id = a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 50 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-gobierno-en-linea-2017-08-07') <> 4 THEN RAISE EXCEPTION 'Batch 50 final evidence count is not four'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-gobierno-en-linea-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 50 final chronology count is not three'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-gobierno-en-linea-2017-08-07' OR record_id LIKE 'tbguardians-gobierno-en-linea-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-gobierno-en-linea-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 0 THEN RAISE EXCEPTION 'Batch 50 stale translations remain'; END IF;
END $$;

COMMIT;
