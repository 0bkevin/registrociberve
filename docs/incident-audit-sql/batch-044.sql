\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-despegar-2017-08-07') <> 1 THEN
		RAISE EXCEPTION 'Batch 44 target incident missing or duplicated';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-despegar-2017-08-07') <> 3 THEN
		RAISE EXCEPTION 'Batch 44 expected three pre-existing evidence rows';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-despegar-2017-08-07') <> 3 THEN
		RAISE EXCEPTION 'Batch 44 expected three chronology rows';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE
		record_id = 'tbguardians-despegar-2017-08-07'
		OR record_id LIKE 'tbguardians-despegar-2017-08-07-%'
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-despegar-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
	) <> 46 THEN
		RAISE EXCEPTION 'Batch 44 expected 46 stale translations';
	END IF;
	IF EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id = 'audit-src-despegar-x-894596214196404225') THEN
		RAISE EXCEPTION 'Batch 44 new evidence ID already exists';
	END IF;
END $$;

UPDATE incidents
SET title = 'Fran Monroy reportó a Despegar entre las páginas caídas durante la campaña del 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, un estado exacto y visible del periodista especializado en tecnología Fran Monroy enumeró a Despegar entre varias páginas caídas durante #Festihackers. Runrun.es incrustó esa publicación y vinculó la lista con la campaña atribuida a The Binary Guardians; El Pitazo incluyó «Depegar.com.ve», aparente error tipográfico, entre al menos 25 objetivos reportados, e IT Projects incluyó el dominio exacto despegar.com.ve en su lista parcial de la campaña. Esto respalda una indisponibilidad puntual reportada del portal público, pero no demuestra defacement, redirección DNS, método, duración, recuperación individual ni causalidad del actor. No se encontró declaración de Despegar, captura del portal, telemetría, acceso a sistemas internos, exfiltración ni impacto en reservas o datos de clientes.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-despegar-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date = NULL,
	publicly_reported_at = DATE '2017-08-07',
	attacker_claimed_at = DATE '2017-08-07',
	ransom_deadline = NULL,
	official_statement_date = NULL,
	primary_timeline_date = DATE '2017-08-07',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-despegar-2017-08-07';

UPDATE incident_evidence_sources
SET title = 'Hackean al menos 25 páginas webs y llaman a protestar',
	publisher_name = 'Redacción El Pitazo / EFE',
	published_at = DATE '2017-08-07',
	published_at_raw = 'Fecha visible: 7 de agosto de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo y tres estados X incrustados inspeccionados por Root el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["El Pitazo lists Depegar.com.ve, an apparent typo for despegar.com.ve, among at least 25 reported targets", "the article distinguishes collectively between altered, non-loading and recovered pages without individualizing Despegar", "the broader campaign was attributed publicly to The Binary Guardians"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign availability claim, no Despegar"},{"platform":"X/Twitter","status_id":"894605236001787905","finding":"rendered; campaign hashtag, no Despegar"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; Asamblea Nacional, different victim"}]'::jsonb,
	uncertainty_explanation = 'Target-list corroboration with an apparent spelling error; no target-specific artifact, condition, duration or technical method.',
	relevance_explanation = 'Corroborates Despegar as a reported campaign target, not a particular target-specific modality or impact.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-despegar-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = 'Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web',
	publisher_name = 'IT Projects C.A.',
	published_at = DATE '2017-08-07',
	published_at_raw = 'Fecha visible: 07/08/2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo recuperado en Chromium e inspeccionado por Root el 2026-08-31 UTC',
	source_category = 'security_research',
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["the article describes the broader campaign as defacement", "it explicitly names despegar.com.ve among private-company targets and in its partial domain list", "it says most campaign pages were recovered during the afternoon without individualizing Despegar"]'::jsonb,
	traceability = '[{"inspection":"full article rendered and read by Root","checked_at":"2026-08-31","finding":"exact Despegar domain appears twice"}]'::jsonb,
	uncertainty_explanation = 'Secondary technical/editorial account without a Despegar capture, direct observation, technical indicator or individual recovery record.',
	relevance_explanation = 'Preserves exact-domain linkage and broad campaign context; it does not prove Despegar-specific defacement.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-despegar-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title = 'Grupo de hackers tumban varias páginas web venezolanas públicas y privadas en protesta',
	publisher_name = 'Redacción Runrun.es / EFE',
	published_at = DATE '2017-08-07',
	published_at_raw = 'Fecha visible: 07/08/2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo y tres estados X incrustados inspeccionados por Root el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["the article embeds Fran Monroy status 894596214196404225 naming Despegar among pages then down", "it links that list to the broader campaign attributed to The Binary Guardians", "its two actor posts are general and do not name Despegar"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894596214196404225","finding":"rendered; directly names Despegar among pages down"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign statement, no Despegar"},{"platform":"X/Twitter","status_id":"894569499667685376","finding":"rendered; political campaign support, no Despegar"}]'::jsonb,
	uncertainty_explanation = 'Strong bridge to a target-specific contemporaneous report of unavailability, but neither the article nor post provides telemetry, duration, mechanism, recovery or actor causality.',
	relevance_explanation = 'Best stored bridge to target-specific reported availability evidence; malformed unrelated claims removed.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-despegar-2017-08-07-source-3';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw,
	accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level,
	supported_claims, traceability, uncertainty_explanation, relevance_explanation,
	archived_url, language, created_at, updated_at
) VALUES (
	'audit-src-despegar-x-894596214196404225', 'tbguardians-despegar-2017-08-07', 4,
	'https://x.com/fmonroy/status/894596214196404225',
	'@fmonroy incluye Despegar entre páginas caídas durante #Festihackers',
	'Fran Monroy Moret (@fmonroy)', DATE '2017-08-07', '2017-08-07 16:28:52 UTC',
	transaction_timestamp(), 'Exact post rendered through the official X/Twitter embed and visibly inspected by Root on 2026-08-31 UTC',
	'social_media', 'primary', 'medium',
	'["Fran Monroy names Despegar among several pages down during #Festihackers", "the post is contemporaneous and target-specific", "the post does not state a cause, duration, domain, technical method or recovery"]'::jsonb,
	'[{"platform":"X/Twitter","status_id":"894596214196404225","inspection":"official rendered embed","account":"Fran Monroy Moret @fmonroy","checked_at":"2026-08-31"}]'::jsonb,
	'Primary contemporaneous public observation, not telemetry or a victim statement; it does not prove causation by The Binary Guardians or distinguish an attack from another outage cause.',
	'Strongest target-specific evidence for reported public-portal unavailability.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_classifications
SET category = 'availability',
	subcategory = 'website_outage_or_take_down',
	confidence_level = 'medium',
	rationale = 'Fran Monroy contemporaneously listed Despegar among pages down, and two media/domain lists place Despegar in the surrounding campaign. This supports reported unavailability, not defacement, DNS redirection, internal compromise or proven actor causality.',
	source_id = 'audit-src-despegar-x-894596214196404225',
	updated_at = transaction_timestamp()
WHERE id = 'e4b4d5d2-5830-4586-bcd2-c8ce2f943e02';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'The reported public-portal unavailability does not reveal whether the cause was malicious traffic, DNS, web access, a vulnerability, maintenance or another condition.',
	confidence_level = 'low',
	source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = 'b90f6f25-88cf-4a69-b34a-6ca59ca552e6';

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL,
	contains_payment_data = NULL,
	contains_personal_data = NULL,
	contains_credentials = NULL,
	affected_system_types = '["portal web público de Despegar Venezuela"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	exposed_record_count = NULL,
	affected_person_count = NULL,
	impact_description = 'Fran Monroy reported Despegar among pages down during the campaign. No evidence establishes the exact domain state, duration, recovery, altered content, DNS redirection, reservations impact, internal-system access, confidentiality loss, data exposure, people impact or financial loss.',
	service_disrupted = true,
	estimated_downtime_hours = NULL,
	financial_impact = NULL,
	financial_impact_currency = NULL,
	cve_ids = '[]'::jsonb,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = true,
	data_impacted = NULL,
	people_impacted = NULL,
	systems_impacted = true,
	money_impacted = NULL,
	service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-despegar-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level = 'low',
	functional_impact = 'degraded_non_critical',
	information_impact = 'unknown',
	recoverability = 'unknown',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Contemporaneous target-specific report of public-portal unavailability, without established duration, travel-service impact, internal compromise or data impact.',
	confidence_level = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-despegar-2017-08-07';

UPDATE incident_attackers
SET observed_summary = 'Media placed Despegar in the campaign attributed to The Binary Guardians, but the exact actor posts inspected do not name Despegar. The target-specific Fran Monroy post reports unavailability without proving actor causality.',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = 'tbguardians-despegar-2017-08-07-source-3',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-despegar-2017-08-07' AND attacker_id = 'NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-07',
	event_date_raw = '@fmonroy, 2017-08-07 16:28:52 UTC',
	event_type = 'disclosure',
	description = 'Fran Monroy enumeró a Despegar entre varias páginas caídas durante #Festihackers; no documentó duración, causa, dominio exacto ni recuperación.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-despegar-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-07',
	event_date_raw = 'Mensajes de campaña de @TBGuardians del 7 de agosto',
	event_type = 'claim',
	description = 'The Binary Guardians difundió mensajes generales de campaña; ninguno de los estados exactos inspeccionados del actor nombra a Despegar.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-despegar-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-07',
	event_date_raw = 'Publicaciones de El Pitazo, IT Projects y Runrun.es del 7 de agosto',
	event_type = 'publication',
	description = 'El Pitazo, IT Projects y Runrun.es publicaron listas que nombran a Despegar o despegar.com.ve dentro de la campaña, con distintos efectos agregados y sin artefacto target-specific.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-despegar-2017-08-07-event-3';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://x.com/fmonroy/status/894596214196404225',
	missing_evidence_items = '["direct capture or measurement of despegar.com.ve while unavailable", "statement from Despegar", "technical cause and initial vector", "duration and exact recovery", "evidence of any reservation, internal-system or customer-data impact"]'::jsonb,
	conflicting_evidence_items = '["Campaign sources mix altered, unavailable and recovered sites without individualizing Despegar", "El Pitazo spells the apparent target Depegar.com.ve while IT Projects records despegar.com.ve", "the exact target-specific post reports only that Despegar was down and does not establish actor causality"]'::jsonb,
	analyst_notes = '["The unique Luna owner inspected every stored evidence row; Root independently read all three pages, recovering IT Projects in rendered Chromium.", "Root rendered five unique exact X statuses: 894602070535307264, 894605236001787905, 894569499667685376, 894585636493066240 and 894596214196404225. Only the Fran Monroy status names Despegar; it reports the page down.", "The exact Fran Monroy status was added as target-specific evidence. General actor and different-victim posts were not added.", "The full 360-record inventory contains no other Despegar incident or victim relation; campaign siblings are separate victims."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-050',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-despegar-2017-08-07';

WITH deleted AS (
	DELETE FROM record_translations
	WHERE record_id = 'tbguardians-despegar-2017-08-07'
		OR record_id LIKE 'tbguardians-despegar-2017-08-07-%'
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-despegar-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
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
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 44 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-despegar-2017-08-07') <> 4 THEN
		RAISE EXCEPTION 'Batch 44 final evidence count is not four';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-despegar-2017-08-07') <> 3 THEN
		RAISE EXCEPTION 'Batch 44 final chronology count is not three';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-despegar-2017-08-07' OR record_id LIKE 'tbguardians-despegar-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-despegar-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 0 THEN
		RAISE EXCEPTION 'Batch 44 stale translations remain';
	END IF;
END $$;

COMMIT;
