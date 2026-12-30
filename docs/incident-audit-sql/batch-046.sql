\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-directv-2017-08-07') <> 1 THEN RAISE EXCEPTION 'Batch 46 target incident missing or duplicated'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-directv-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 46 expected three pre-existing evidence rows'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-directv-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 46 expected three chronology rows'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-directv-2017-08-07' OR record_id LIKE 'tbguardians-directv-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-directv-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 43 THEN
		RAISE EXCEPTION 'Batch 46 expected 43 stale translations';
	END IF;
	IF EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id = 'audit-src-directv-afp-uol-2017') THEN RAISE EXCEPTION 'Batch 46 new evidence ID already exists'; END IF;
END $$;

UPDATE incidents
SET title = 'DIRECTV Venezuela fue reportado como objetivo afectado durante la campaña atribuida a The Binary Guardians el 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, El Pitazo incluyó a DIRECTV entre al menos 25 páginas consideradas víctimas, IT Projects incluyó directv.com.ve entre empresas privadas de su lista parcial y AFP informó que la campaña también afectó a DirecTV. El 8 de agosto, IBTimes UK añadió, citando a Deutsche Welle, que el sitio había sido objetivo. Estas fuentes contemporáneas sostienen la inclusión de DIRECTV en la campaña, pero ninguna individualiza si directv.com.ve fue alterado, redirigido, quedó fuera de línea o ya se había recuperado. Los cinco estados X exactos inspeccionados son generales o corresponden a otros objetivos y ninguno nombra a DIRECTV. No se encontró declaración de la empresa, captura del portal, telemetría, método, duración, interrupción del servicio de televisión, acceso interno, exfiltración ni impacto en clientes o datos.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-directv-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date = NULL, publicly_reported_at = DATE '2017-08-07', attacker_claimed_at = NULL,
	ransom_deadline = NULL, official_statement_date = NULL, primary_timeline_date = DATE '2017-08-07',
	best_estimated_incident_date_confidence = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-directv-2017-08-07';

UPDATE incident_evidence_sources
SET title = 'Hackean al menos 25 páginas webs y llaman a protestar', publisher_name = 'Redacción El Pitazo / EFE',
	published_at = DATE '2017-08-07', published_at_raw = 'Fecha visible: 7 de agosto de 2017',
	accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo y tres estados X incrustados inspeccionados por Root el 2026-08-31 UTC',
	source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium', language = 'es',
	supported_claims = '["El Pitazo lists Directv among at least 25 pages it considered campaign victims", "the article distinguishes collectively between altered, non-loading and recovered pages without individualizing DIRECTV", "the broader campaign was attributed publicly to The Binary Guardians"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign statement, no DIRECTV"},{"platform":"X/Twitter","status_id":"894605236001787905","finding":"rendered; campaign hashtag, no DIRECTV"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; Asamblea Nacional, different victim"}]'::jsonb,
	uncertainty_explanation = 'Target-list corroboration without a target-specific artifact, condition, duration, method or recovery.',
	relevance_explanation = 'Corroborates DIRECTV as a reported campaign target, not a target-specific modality or impact.', archived_url = NULL, updated_at = transaction_timestamp()
WHERE id = 'tbguardians-directv-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = 'Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name = 'IT Projects C.A.',
	published_at = DATE '2017-08-07', published_at_raw = 'Fecha visible: 07/08/2017',
	accessed_at = transaction_timestamp(), accessed_at_raw = 'Artículo completo recuperado en Chromium e inspeccionado por Root el 2026-08-31 UTC',
	source_category = 'security_research', evidence_purpose = 'corroborating', confidence_level = 'medium', language = 'es',
	supported_claims = '["the article describes the broader campaign as defacement", "it explicitly names Directv.com.ve among private-company targets and in its partial domain list", "it says most campaign pages were recovered during the afternoon without individualizing DIRECTV"]'::jsonb,
	traceability = '[{"inspection":"full article rendered and read by Root","checked_at":"2026-08-31","finding":"exact DIRECTV domain appears twice"}]'::jsonb,
	uncertainty_explanation = 'Secondary technical/editorial account without a DIRECTV capture, direct observation, technical indicator or individual recovery record.',
	relevance_explanation = 'Preserves exact-domain linkage and broad campaign context; it does not prove DIRECTV-specific defacement.', archived_url = NULL, updated_at = transaction_timestamp()
WHERE id = 'tbguardians-directv-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title = '''Our struggle is digital'' – Hackers open up about attacks on Venezuelan government websites',
	publisher_name = 'Jason Murdock / International Business Times UK', published_at = DATE '2017-08-08',
	published_at_raw = 'Published 08 August 2017, 1:09 PM BST', accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo y estado X incrustado inspeccionados por Root el 2026-08-31 UTC',
	source_category = 'media_report', evidence_purpose = 'attribution', confidence_level = 'medium', language = 'en',
	supported_claims = '["IBTimes says Deutsche Welle reported the DirecTV and Digitel websites as targeted", "IBTimes directly interviewed a representative of The Binary Guardians about the broader campaign", "the article describes campaign-level attacks as traditional defacements but does not show or directly observe DIRECTV"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31","relevant_lines":"87-123"},{"platform":"X/Twitter","status_id":"894576248780935168","finding":"rendered; names gobiernoenlinea.gob.ve, a different victim, not DIRECTV"}]'::jsonb,
	uncertainty_explanation = 'The DIRECTV target statement is explicitly attributed to Deutsche Welle and is not a direct target observation; the direct actor interview concerns the campaign generally.',
	relevance_explanation = 'Corroborates another contemporary report that DIRECTV was targeted and supports broad actor attribution, not target-specific defacement or availability.', archived_url = NULL, updated_at = transaction_timestamp()
WHERE id = 'tbguardians-directv-2017-08-07-source-3';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw,
	accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level,
	supported_claims, traceability, uncertainty_explanation, relevance_explanation,
	archived_url, language, created_at, updated_at
) VALUES (
	'audit-src-directv-afp-uol-2017', 'tbguardians-directv-2017-08-07', 4,
	'https://noticias.uol.com.br/ultimas-noticias/afp/2017/08/07/venezuela-sofre-amplo-ciberataque-em-apoio-a-invasao-de-base-militar.htm',
	'Venezuela sofre amplo ciberataque em apoio a invasão de base militar', 'Agence France-Presse / UOL Notícias',
	DATE '2017-08-07', '07/08/2017 18:09 BRT; dateline Caracas, 7 Aug 2017', transaction_timestamp(),
	'Artículo completo inspeccionado por Root el 2026-08-31 UTC', 'media_report', 'corroborating', 'high',
	'["AFP reports that the campaign also affected private companies including subscription-TV service DirecTV", "many unspecified sites remained offline shortly after 16:00 local time", "the actor showed defaced homepages for many unspecified portals", "the article does not individualize DIRECTV condition or technical modality"]'::jsonb,
	'[{"inspection":"full AFP report read by Root","checked_at":"2026-08-31","relevant_lines":"494-500"}]'::jsonb,
	'Independent wire report for target inclusion, but its effect and recovery statements are aggregate and cannot be assigned specifically to DIRECTV.',
	'Strong independent corroboration that DIRECTV was reported affected, with target-specific technical impact still unknown.', NULL, 'pt', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_classifications
SET category = 'undetermined', subcategory = 'reported_campaign_target', confidence_level = 'medium',
	rationale = 'Four contemporary reports name DIRECTV or directv.com.ve in the campaign, including independent AFP coverage, but none individualizes the target state. Defacement, DNS redirection and availability cannot be assigned target-specifically.',
	source_id = 'audit-src-directv-afp-uol-2017', updated_at = transaction_timestamp()
WHERE id = '6dc038b3-c9a7-4dab-b536-6835f10afc7f';

UPDATE incident_vectors
SET vector = 'unknown', vector_detail = 'The target reports do not establish web access, DNS, traffic saturation, vulnerability use, credentials or another mechanism for DIRECTV.',
	confidence_level = 'low', source_id = NULL, updated_at = transaction_timestamp()
WHERE id = '2b893d44-ceda-4363-a77f-baeb5bdbe1e8';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL, data_leak_confirmed = NULL,
	contains_payment_data = NULL, contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["directv.com.ve, reported target with target-specific effect unknown"]'::jsonb,
	exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb, exposed_record_count = NULL, affected_person_count = NULL,
	impact_description = 'Four contemporary sources named DIRECTV or directv.com.ve within the campaign, but none established whether its portal was altered, redirected, unavailable or already recovered. No DIRECTV statement, television-service impact, internal-system access, data exposure, people impact or financial loss was documented. service_disrupted=false satisfies the required column and does not mean normal availability was proved; target-specific impact remains unknown.',
	service_disrupted = false, estimated_downtime_hours = NULL, financial_impact = NULL, financial_impact_currency = NULL,
	cve_ids = '[]'::jsonb, confidentiality_impacted = NULL, integrity_impacted = NULL, availability_impacted = NULL,
	data_impacted = NULL, people_impacted = NULL, systems_impacted = NULL, money_impacted = NULL,
	service_availability_impacted = NULL, updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-directv-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level = 'unknown', functional_impact = 'unknown', information_impact = 'unknown', recoverability = 'unknown',
	affected_scope = 'unknown', critical_service_impact = 'unknown', public_confidence_impact = 'unknown',
	rationale = 'Multiple sources identify DIRECTV as affected or targeted, but no target-specific effect, duration, service impact, system compromise or data impact is established.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-directv-2017-08-07';

UPDATE incident_attackers
SET observed_summary = 'Contemporary media placed DIRECTV in the campaign attributed to The Binary Guardians, but the five exact actor/embedded posts inspected do not name DIRECTV. No target-specific technical attribution exists.',
	attribution_confidence = 'medium', attribution_basis = 'media_report', claim_source_id = 'audit-src-directv-afp-uol-2017', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-directv-2017-08-07' AND attacker_id = 'NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-07', event_date_raw = 'El Pitazo, IT Projects y AFP, 7 de agosto de 2017', event_type = 'disclosure',
	description = 'El Pitazo, IT Projects y AFP nombraron a DIRECTV o directv.com.ve dentro de la campaña, sin individualizar modalidad, duración o impacto.', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-directv-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-07', event_date_raw = 'Estados X de campaña del 7 de agosto', event_type = 'claim',
	description = 'The Binary Guardians difundió mensajes generales y reclamos de otros objetivos. Ninguno de los cinco estados exactos inspeccionados nombra a DIRECTV.', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-directv-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-08-08', event_date_raw = 'IBTimes UK, 2017-08-08 13:09 BST', event_type = 'publication',
	description = 'IBTimes UK informó, citando a Deutsche Welle, que el sitio de DirecTV fue objetivo; su evidencia directa restante corresponde a la campaña general.', updated_at = transaction_timestamp()
WHERE id = 'tbguardians-directv-2017-08-07-event-3';

UPDATE incident_verifications
SET has_official_statement = false, strongest_source_url = 'https://noticias.uol.com.br/ultimas-noticias/afp/2017/08/07/venezuela-sofre-amplo-ciberataque-em-apoio-a-invasao-de-base-militar.htm',
	missing_evidence_items = '["direct capture or measurement of directv.com.ve", "statement from DIRECTV", "target-specific condition, method, duration and recovery", "evidence of television-service, internal-system, customer or data impact"]'::jsonb,
	conflicting_evidence_items = '["Campaign sources mix altered, unavailable and recovered sites without individualizing DIRECTV", "AFP says the campaign affected DIRECTV but assigns outage and defacement descriptions only to unspecified subsets", "IBTimes attributes its DIRECTV statement to Deutsche Welle", "none of the five exact X statuses inspected names DIRECTV"]'::jsonb,
	analyst_notes = '["The unique Luna owner inspected all three stored evidence rows; Root independently read every stored page and recovered IT Projects in rendered Chromium.", "Root also read the full AFP/UOL report and added it as independent target-name corroboration.", "Root rendered exact statuses 894602070535307264, 894605236001787905, 894585636493066240, 894576248780935168 and 894571514783248384. They are general or concern Asamblea, Gobierno en Línea and CICPC; none names DIRECTV.", "The 360-record inventory contains only this DIRECTV incident. Other 7 August campaign rows are distinct victims."]'::jsonb,
	review_recommendation = 'retain_as_reported_campaign_target', verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-052', updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-directv-2017-08-07';

WITH deleted AS (
	DELETE FROM record_translations
	WHERE record_id = 'tbguardians-directv-2017-08-07'
		OR record_id LIKE 'tbguardians-directv-2017-08-07-%'
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-directv-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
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
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 46 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-directv-2017-08-07') <> 4 THEN RAISE EXCEPTION 'Batch 46 final evidence count is not four'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-directv-2017-08-07') <> 3 THEN RAISE EXCEPTION 'Batch 46 final chronology count is not three'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id = 'tbguardians-directv-2017-08-07' OR record_id LIKE 'tbguardians-directv-2017-08-07-%' OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-directv-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')) <> 0 THEN RAISE EXCEPTION 'Batch 46 stale translations remain'; END IF;
END $$;

COMMIT;
