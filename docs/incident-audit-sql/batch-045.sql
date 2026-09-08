\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-digitel-web-2017-08-07') <> 1 THEN
		RAISE EXCEPTION 'Batch 45 target incident missing or duplicated';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-digitel-web-2017-08-07') <> 2 THEN
		RAISE EXCEPTION 'Batch 45 expected two pre-existing evidence rows';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-digitel-web-2017-08-07') <> 3 THEN
		RAISE EXCEPTION 'Batch 45 expected three chronology rows';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE
		record_id = 'tbguardians-digitel-web-2017-08-07'
		OR record_id LIKE 'tbguardians-digitel-web-2017-08-07-%'
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-digitel-web-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
	) <> 45 THEN
		RAISE EXCEPTION 'Batch 45 expected 45 stale translations';
	END IF;
	IF EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id = 'audit-src-digitel-x-894596214196404225') THEN
		RAISE EXCEPTION 'Batch 45 new evidence ID already exists';
	END IF;
END $$;

UPDATE incidents
SET title = 'Fran Monroy reportó a Digitel entre las páginas caídas durante la campaña del 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, un estado exacto y visible del periodista especializado en tecnología Fran Monroy enumeró a Digitel entre varias páginas caídas durante #Festihackers. Runrun.es incrustó esa publicación y vinculó la lista con la campaña atribuida a The Binary Guardians. El 8 de agosto, IBTimes UK informó, citando a Deutsche Welle, que el sitio de Digitel había sido objetivo; su entrevista directa con el grupo y su descripción de defacements corresponden a la campaña general, no al estado específico de Digitel. Esto respalda una indisponibilidad puntual reportada del portal público, pero no demuestra defacement, redirección DNS, método, duración, recuperación individual ni causalidad del actor. No se encontró declaración de Digitel, captura del portal, telemetría, afectación de la red móvil, acceso a sistemas internos, exfiltración ni impacto en clientes o datos.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-digitel-web-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date = NULL,
	publicly_reported_at = DATE '2017-08-07',
	attacker_claimed_at = DATE '2017-08-07',
	ransom_deadline = NULL,
	official_statement_date = NULL,
	primary_timeline_date = DATE '2017-08-07',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-digitel-web-2017-08-07';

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
	supported_claims = '["the article embeds Fran Monroy status 894596214196404225 naming Digitel among pages then down", "it links that list to the broader campaign attributed to The Binary Guardians", "its two actor posts are general and do not name Digitel"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894596214196404225","finding":"rendered; directly names Digitel among pages down"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign statement, no Digitel"},{"platform":"X/Twitter","status_id":"894569499667685376","finding":"rendered; political campaign support, no Digitel"}]'::jsonb,
	uncertainty_explanation = 'Strong bridge to a target-specific contemporaneous report of unavailability, but neither the article nor post provides telemetry, duration, mechanism, recovery or actor causality.',
	relevance_explanation = 'Best stored bridge to target-specific reported availability evidence; malformed unrelated claims removed.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-digitel-web-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = '''Our struggle is digital'' – Hackers open up about attacks on Venezuelan government websites',
	publisher_name = 'Jason Murdock / International Business Times UK',
	published_at = DATE '2017-08-08',
	published_at_raw = 'Published 08 August 2017, 1:09 PM BST',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo y estado X incrustado inspeccionados por Root el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'attribution',
	confidence_level = 'medium',
	supported_claims = '["IBTimes says Deutsche Welle reported the Digitel and DirecTV websites as targeted", "IBTimes directly interviewed a representative of The Binary Guardians about the broader campaign", "the article describes campaign-level attacks as traditional defacements but does not show or directly observe Digitel", "some unspecified campaign sites remained offline"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31","relevant_lines":"87-123"},{"platform":"X/Twitter","status_id":"894576248780935168","finding":"rendered; names gobiernoenlinea.gob.ve, a different victim, not Digitel"}]'::jsonb,
	uncertainty_explanation = 'The Digitel target statement is explicitly attributed to Deutsche Welle and is not a direct target observation; the direct actor interview concerns the campaign generally.',
	relevance_explanation = 'Corroborates a second contemporary report that Digitel was targeted and supports broad actor attribution, not target-specific defacement or availability.',
	archived_url = NULL,
	language = 'en',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-digitel-web-2017-08-07-source-2';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw,
	accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level,
	supported_claims, traceability, uncertainty_explanation, relevance_explanation,
	archived_url, language, created_at, updated_at
) VALUES (
	'audit-src-digitel-x-894596214196404225', 'tbguardians-digitel-web-2017-08-07', 3,
	'https://x.com/fmonroy/status/894596214196404225',
	'@fmonroy incluye Digitel entre páginas caídas durante #Festihackers',
	'Fran Monroy Moret (@fmonroy)', DATE '2017-08-07', '2017-08-07 16:28:52 UTC',
	transaction_timestamp(), 'Exact post rendered through the official X/Twitter embed and visibly inspected by Root on 2026-08-31 UTC',
	'social_media', 'primary', 'medium',
	'["Fran Monroy names Digitel among several pages down during #Festihackers", "the post is contemporaneous and target-specific", "the post does not state a cause, duration, domain, technical method or recovery"]'::jsonb,
	'[{"platform":"X/Twitter","status_id":"894596214196404225","inspection":"official rendered embed","account":"Fran Monroy Moret @fmonroy","checked_at":"2026-08-31"}]'::jsonb,
	'Primary contemporaneous public observation, not telemetry or a victim statement; it does not prove causation by The Binary Guardians or distinguish the public portal from mobile-network services.',
	'Strongest target-specific evidence for reported public-portal unavailability.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_classifications
SET category = 'availability',
	subcategory = 'website_outage_or_take_down',
	confidence_level = 'medium',
	rationale = 'Fran Monroy contemporaneously listed Digitel among pages down, and IBTimes/DW reported its website targeted in the surrounding campaign. This supports reported public-portal unavailability, not defacement, DNS redirection, mobile-network impact, internal compromise or proven actor causality.',
	source_id = 'audit-src-digitel-x-894596214196404225',
	updated_at = transaction_timestamp()
WHERE id = '2f12ea89-a075-4017-9d04-8a9ffc8eba5c';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'The reported public-portal unavailability does not reveal whether the cause was malicious traffic, DNS, web access, a vulnerability, maintenance or another condition.',
	confidence_level = 'low',
	source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = '7e98f5ef-5cb8-4ace-b6ab-1b3878abff6a';

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL,
	contains_payment_data = NULL,
	contains_personal_data = NULL,
	contains_credentials = NULL,
	affected_system_types = '["portal web público de Digitel"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	exposed_record_count = NULL,
	affected_person_count = NULL,
	impact_description = 'Fran Monroy reported Digitel among pages down during the campaign. No evidence establishes the exact domain state, duration, recovery, altered content, DNS redirection, mobile-network or customer-service impact, internal-system access, confidentiality loss, data exposure, people impact or financial loss.',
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
WHERE incident_id = 'tbguardians-digitel-web-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level = 'low',
	functional_impact = 'degraded_non_critical',
	information_impact = 'unknown',
	recoverability = 'unknown',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Contemporaneous target-specific report of public-portal unavailability, without established duration, mobile-network impact, internal compromise or data impact.',
	confidence_level = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-digitel-web-2017-08-07';

UPDATE incident_attackers
SET observed_summary = 'Runrun.es and IBTimes placed Digitel in the campaign attributed to The Binary Guardians, but the exact actor posts inspected do not name Digitel. The target-specific Fran Monroy post reports unavailability without proving actor causality.',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = 'tbguardians-digitel-web-2017-08-07-source-2',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-digitel-web-2017-08-07' AND attacker_id = 'NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-07',
	event_date_raw = '@fmonroy, 2017-08-07 16:28:52 UTC',
	event_type = 'disclosure',
	description = 'Fran Monroy enumeró a Digitel entre varias páginas caídas durante #Festihackers; no documentó duración, causa, dominio exacto ni recuperación.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-digitel-web-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-07',
	event_date_raw = 'Mensajes de campaña de @TBGuardians del 7 de agosto',
	event_type = 'claim',
	description = 'The Binary Guardians difundió mensajes generales de campaña; ninguno de los estados exactos inspeccionados del actor nombra a Digitel.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-digitel-web-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-08',
	event_date_raw = 'IBTimes UK, 2017-08-08 13:09 BST',
	event_type = 'publication',
	description = 'IBTimes UK informó, citando a Deutsche Welle, que el sitio de Digitel fue objetivo; su evidencia directa restante corresponde a la campaña general.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-digitel-web-2017-08-07-event-3';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://x.com/fmonroy/status/894596214196404225',
	missing_evidence_items = '["direct capture or measurement of digitel.com.ve while unavailable", "statement from Digitel", "technical cause and initial vector", "duration and exact recovery", "evidence of any mobile-network, internal-system, customer or data impact"]'::jsonb,
	conflicting_evidence_items = '["Campaign coverage describes broad defacement while the exact target-specific post reports only that Digitel was down", "IBTimes attributes its Digitel target statement to Deutsche Welle and does not directly observe the target", "the exact actor posts inspected do not name Digitel or connect it to a technical method"]'::jsonb,
	analyst_notes = '["The unique Luna owner inspected both stored evidence rows; Root independently read both complete pages.", "Root rendered four unique exact X statuses: 894596214196404225, 894602070535307264, 894569499667685376 and 894576248780935168. Only the Fran Monroy status names Digitel; the final actor post names gobiernoenlinea.gob.ve, a different victim.", "The exact Fran Monroy status was added as target-specific evidence. General and different-victim actor posts were not added.", "Five later Digitel incidents concern different dates, actors and alleged effects. They are not duplicates of the 2017 public-portal report."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-051',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-digitel-web-2017-08-07';

WITH deleted AS (
	DELETE FROM record_translations
	WHERE record_id = 'tbguardians-digitel-web-2017-08-07'
		OR record_id LIKE 'tbguardians-digitel-web-2017-08-07-%'
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-digitel-web-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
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
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 45 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-digitel-web-2017-08-07') <> 3 THEN
		RAISE EXCEPTION 'Batch 45 final evidence count is not three';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-digitel-web-2017-08-07') <> 3 THEN
		RAISE EXCEPTION 'Batch 45 final chronology count is not three';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-digitel-web-2017-08-07' OR record_id LIKE 'tbguardians-digitel-web-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-digitel-web-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 0 THEN
		RAISE EXCEPTION 'Batch 45 stale translations remain';
	END IF;
END $$;

COMMIT;
