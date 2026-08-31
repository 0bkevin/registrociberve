\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-cicpc-2017-08-07') <> 1 THEN
		RAISE EXCEPTION 'Batch 41 target incident missing or duplicated';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-cicpc-2017-08-07') <> 6 THEN
		RAISE EXCEPTION 'Batch 41 expected six pre-existing evidence rows';
	END IF;
	IF EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id = 'audit-src-cicpc-x-894571514783248384') THEN
		RAISE EXCEPTION 'Batch 41 new evidence ID already exists';
	END IF;
END $$;

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name,
	published_at, published_at_raw, accessed_at, accessed_at_raw,
	source_category, evidence_purpose, confidence_level, news_scope,
	supported_claims, traceability, uncertainty_explanation,
	relevance_explanation, archived_url, language, created_at, updated_at
) VALUES (
	'audit-src-cicpc-x-894571514783248384',
	'tbguardians-cicpc-2017-08-07',
	7,
	'https://x.com/TBGuardians/status/894571514783248384',
	'CICPC.GOB.VE #DOWN A la calle señores!!!',
	'The Binary Guardians (@TBGuardians)',
	DATE '2017-08-07',
	'14:50:44 UTC',
	now(),
	'Rendered through the official X/Twitter embed',
	'threat_actor_claim',
	'primary',
	'medium',
	NULL,
	'["The Binary Guardians named cicpc.gob.ve", "The actor account stated #DOWN", "The post was published on 2017-08-07"]'::jsonb,
	'[{"platform":"X/Twitter","status_id":"894571514783248384","account":"@TBGuardians","published_at":"2017-08-07T14:50:44Z","inspection":"official rendered X/Twitter embed","checked_at":"2026-08-31","visible_text":"http://CICPC.GOB.VE #DOWN A la calle señores!!!"}]'::jsonb,
	'Primary evidence of the actor account publication and its target-specific outage claim, not independent telemetry or proof of causation, duration, defacement, DNS redirection, internal access, or data impact.',
	'The post identifies the exact CICPC domain and states that it was down during the campaign.',
	NULL,
	'es',
	now(),
	now()
);

UPDATE incidents
SET title = 'The Binary Guardians afirmó que cicpc.gob.ve estaba caído el 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, la cuenta de The Binary Guardians (@TBGuardians) publicó en X que cicpc.gob.ve estaba caído. El post específico fue inspeccionado en un navegador mediante la vista oficial de X/Twitter. El Pitazo, EFE, BBC Mundo, IT Projects, Freedom House y Maduradas también incluyeron al CICPC en listas de objetivos reportados durante la campaña. La evidencia permite documentar una afirmación contemporánea y específica de indisponibilidad del portal público, pero no demuestra desfiguración, redirección DNS, duración, causalidad técnica, acceso a sistemas policiales internos ni impacto sobre datos.',
	updated_at = now()
WHERE id = 'tbguardians-cicpc-2017-08-07';

UPDATE incident_date_summaries
SET best_estimated_incident_date_confidence = 'medium',
	updated_at = now()
WHERE incident_id = 'tbguardians-cicpc-2017-08-07';

UPDATE incident_evidence_sources
SET supported_claims = '["The Binary Guardians campaign reported on 2017-08-07", "CICPC appears in a contemporaneous target list", "At least 25 pages were reported affected"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign post, no CICPC"},{"platform":"X/Twitter","status_id":"894605236001787905","finding":"rendered; campaign hashtag, no CICPC"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; Asamblea Nacional reports its own site, not CICPC"}]'::jsonb,
	uncertainty_explanation = 'The article names CICPC in a target list and describes aggregate site conditions; it does not document the condition of cicpc.gob.ve individually.',
	relevance_explanation = 'Contemporaneous independent media corroboration that CICPC was reported among campaign targets.',
	accessed_at = now(),
	accessed_at_raw = 'Full article and embedded X posts inspected on 2026-08-31',
	updated_at = now()
WHERE id = 'tbguardians-cicpc-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET supported_claims = '["The article lists http://www.cicpc.gob.ve/ and http://CICPC.GOB.VE", "The article describes the broader campaign as mass website defacement", "More than 30 portals were reported in the broader campaign"]'::jsonb,
	traceability = '[{"inspection":"full article rendered and read by Root","checked_at":"2026-08-31","finding":"exact CICPC domain listed twice"}]'::jsonb,
	uncertainty_explanation = 'The recovered article preserves the exact domain but provides no CICPC-specific screenshot, observed state, technique, duration, or independent technical artifact.',
	relevance_explanation = 'Technical-sector secondary source that preserves the exact CICPC domain in the campaign list.',
	accessed_at = now(),
	accessed_at_raw = 'Full article rendered and inspected on 2026-08-31',
	updated_at = now()
WHERE id = 'tbguardians-cicpc-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET supported_claims = '["EFE names CICPC among reported affected security-body sites", "EFE observed that most listed pages were hacked or not loading in aggregate", "The report was published on 2017-08-07"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31","publisher":"El Economista / EFE"}]'::jsonb,
	uncertainty_explanation = 'EFE reports an aggregate observation and does not specify which condition it observed for cicpc.gob.ve.',
	relevance_explanation = 'Contemporaneous agency report that explicitly names CICPC, with aggregate rather than target-specific verification.',
	accessed_at = now(),
	accessed_at_raw = 'Full article inspected on 2026-08-31',
	updated_at = now()
WHERE id = 'tbguardians-cicpc-2017-08-07-source-3';

UPDATE incident_evidence_sources
SET supported_claims = '["BBC Mundo names CICPC among reported campaign targets", "About 40 institutions were reported affected", "The article identifies CENCOEX and PNB, not CICPC, as specifically offline"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31","publisher":"Los Angeles Times / BBC Mundo"}]'::jsonb,
	uncertainty_explanation = 'The article names CICPC but does not state that BBC or Reuters personally observed cicpc.gob.ve offline or altered.',
	relevance_explanation = 'Strong secondary campaign corroboration that names CICPC while distinguishing the targets specifically observed offline.',
	accessed_at = now(),
	accessed_at_raw = 'Full article inspected on 2026-08-31',
	updated_at = now()
WHERE id = 'tbguardians-cicpc-2017-08-07-source-4';

UPDATE incident_evidence_sources
SET published_at = NULL,
	published_at_raw = 'Freedom on the Net 2018; report edition released November 2018',
	supported_claims = '["Freedom House reports a coordinated campaign affecting at least 40 government websites", "Freedom House names CICPC among attacked state security bodies", "The report is a later secondary synthesis"]'::jsonb,
	traceability = '[{"inspection":"full country report read by Root","checked_at":"2026-08-31"},{"document":"Freedom on the Net 2018 official PDF","finding":"edition identifies November 2018"}]'::jsonb,
	uncertainty_explanation = 'High-quality later synthesis, but not direct target telemetry and substantially dependent on prior reporting.',
	relevance_explanation = 'Later human-rights research report that explicitly names CICPC within the campaign.',
	accessed_at = now(),
	accessed_at_raw = 'HTML report and official report-edition metadata inspected on 2026-08-31',
	updated_at = now()
WHERE id = 'tbguardians-cicpc-2017-08-07-source-5';

UPDATE incident_evidence_sources
SET supported_claims = '["Maduradas says a CICPC hack was also reported", "The article was published on 2017-08-07", "The embedded posts concern CNE rather than CICPC"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894575758412316672","account":"@jesusmedinae","finding":"rendered; CNE claim only"},{"platform":"X/Twitter","status_id":"894578251867271168","account":"@anavescobar","finding":"rendered; CNE claim only"},{"platform":"X/Twitter","status_id":"894577650223767552","account":"@VPITV","finding":"rendered; CNE and campaign attribution only"}]'::jsonb,
	uncertainty_explanation = 'Secondary report with a CICPC list mention; none of its three rendered embedded posts concerns CICPC.',
	relevance_explanation = 'Contemporaneous corroboration that a CICPC hack was reported, but not target-specific primary proof.',
	accessed_at = now(),
	accessed_at_raw = 'Full article and all three embedded X posts inspected on 2026-08-31',
	updated_at = now()
WHERE id = 'tbguardians-cicpc-2017-08-07-source-6';

UPDATE incident_classifications
SET category = 'availability',
	subcategory = 'website_outage_or_take_down',
	confidence_level = 'medium',
	rationale = 'A target-specific post from the actor account states that cicpc.gob.ve was down, and several independent or partially independent reports name CICPC in the campaign. This supports a qualified availability claim, not defacement, DNS redirection, data compromise, or a known intrusion method.',
	source_id = 'audit-src-cicpc-x-894571514783248384',
	updated_at = now()
WHERE incident_id = 'tbguardians-cicpc-2017-08-07';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'The public evidence does not establish how or why cicpc.gob.ve became unavailable, or whether the actor caused the condition.',
	confidence_level = 'low',
	source_id = NULL,
	updated_at = now()
WHERE incident_id = 'tbguardians-cicpc-2017-08-07';

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_leak_confirmed = NULL,
	contains_payment_data = NULL,
	contains_personal_data = NULL,
	contains_credentials = NULL,
	affected_system_types = '["sitio web público"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	exposed_record_count = NULL,
	affected_person_count = NULL,
	impact_description = 'The Binary Guardians publicly stated that cicpc.gob.ve was down. This is a target-specific actor claim corroborated only at the campaign/list level; no independent telemetry establishes causation, duration, defacement, internal-system impact, or data impact.',
	service_disrupted = true,
	estimated_downtime_hours = NULL,
	financial_impact = NULL,
	financial_impact_currency = NULL,
	cve_ids = '[]'::jsonb,
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = true,
	data_impacted = NULL,
	people_impacted = false,
	systems_impacted = true,
	money_impacted = false,
	service_availability_impacted = true,
	updated_at = now()
WHERE incident_id = 'tbguardians-cicpc-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level = 'low',
	functional_impact = 'denial_non_critical',
	information_impact = 'unknown',
	recoverability = 'unknown',
	affected_scope = 'single_system',
	critical_service_impact = 'unknown',
	public_confidence_impact = 'limited',
	rationale = 'The only target-specific evidence is an actor post stating that the public CICPC domain was down. There is no confirmed duration, critical-service loss, internal-system compromise, defacement, or data impact.',
	confidence_level = 'medium',
	updated_at = now()
WHERE incident_id = 'tbguardians-cicpc-2017-08-07';

UPDATE incident_attackers
SET observed_summary = 'The Binary Guardians account published the target-specific statement “CICPC.GOB.VE #DOWN” on 2017-08-07. This proves the public claim and attribution to the claiming account, not technical causation or control of the target.',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-cicpc-x-894571514783248384',
	updated_at = now()
WHERE incident_id = 'tbguardians-cicpc-2017-08-07';

UPDATE incident_chronology_events
SET event_type = 'claim',
	description = 'At 14:50:44 UTC, the The Binary Guardians account published “CICPC.GOB.VE #DOWN” on X.',
	updated_at = now()
WHERE id = 'tbguardians-cicpc-2017-08-07-event-1';

UPDATE incident_chronology_events
SET event_type = 'claim',
	description = 'The Binary Guardians promoted its broader political campaign and the message “Nuestra lucha es digital”; this context does not establish a CICPC-specific technique or impact.',
	updated_at = now()
WHERE id = 'tbguardians-cicpc-2017-08-07-event-2';

UPDATE incident_chronology_events
SET event_type = 'publication',
	description = 'Contemporaneous media and technical sources published campaign lists that name CICPC, while reporting varying aggregate totals and no CICPC-specific technical observation.',
	updated_at = now()
WHERE id = 'tbguardians-cicpc-2017-08-07-event-3';

UPDATE incident_verifications
SET strongest_source_url = 'https://x.com/TBGuardians/status/894571514783248384',
	missing_evidence_items = '["independent availability telemetry for cicpc.gob.ve", "archived capture of the target state", "confirmation from CICPC", "technical evidence of causation, method, duration, or recovery"]'::jsonb,
	conflicting_evidence_items = '["Campaign sources report different aggregate totals and conditions; only the actor post makes a target-specific CICPC outage claim.", "Media lists name CICPC but do not establish defacement or distinguish its observed state."]'::jsonb,
	analyst_notes = '["Batch 41 Root review inspected all six stored pages individually and recovered the IT Projects article.", "The exact actor X status 894571514783248384 was visibly rendered and identifies cicpc.gob.ve with #DOWN.", "The other six embedded X posts inspected across El Pitazo and Maduradas concern the general campaign, Asamblea Nacional, or CNE, not CICPC.", "Retain as a qualified actor-claimed public-portal outage; do not infer defacement, DNS redirection, internal access, data impact, duration, or causal proof."]'::jsonb,
	review_recommendation = 'Conservar con lenguaje de afirmación atribuida y disponibilidad de confianza media; no eliminar ni fusionar.',
	verified_at = now(),
	verified_by = 'Sol orchestrator, incident audit Batch 41',
	updated_at = now()
WHERE incident_id = 'tbguardians-cicpc-2017-08-07';

WITH deleted AS (
	DELETE FROM record_translations
	WHERE
		(record_type = 'incident' AND record_id = 'tbguardians-cicpc-2017-08-07')
		OR (record_type = 'incident_evidence_source' AND record_id IN (
			'tbguardians-cicpc-2017-08-07-source-1',
			'tbguardians-cicpc-2017-08-07-source-2',
			'tbguardians-cicpc-2017-08-07-source-3',
			'tbguardians-cicpc-2017-08-07-source-4',
			'tbguardians-cicpc-2017-08-07-source-5',
			'tbguardians-cicpc-2017-08-07-source-6'
		))
		OR (record_type = 'incident_classification' AND record_id = '3919f0c8-4957-406e-9c38-20ab94f06395')
		OR (record_type = 'incident_vector' AND record_id = '0c374aa1-b792-4f76-9794-5339b4e30f15')
		OR (record_type = 'incident_impact' AND record_id = 'tbguardians-cicpc-2017-08-07')
		OR (record_type = 'incident_severity_assessment' AND record_id = 'tbguardians-cicpc-2017-08-07')
		OR (record_type = 'incident_chronology_event' AND record_id LIKE 'tbguardians-cicpc-2017-08-07-event-%')
		OR (record_type = 'incident_verification' AND record_id = 'tbguardians-cicpc-2017-08-07')
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-cicpc-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
	RETURNING id
)
SELECT count(*) AS invalidated_translations FROM deleted;

DO $$
BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-cicpc-2017-08-07') <> 7 THEN
		RAISE EXCEPTION 'Batch 41 evidence count is not seven after insert';
	END IF;
	IF EXISTS (
		SELECT 1
		FROM record_translations
		WHERE (record_type = 'incident' AND record_id = 'tbguardians-cicpc-2017-08-07')
			OR (record_type = 'incident_evidence_source' AND record_id LIKE 'tbguardians-cicpc-2017-08-07-source-%')
	) THEN
		RAISE EXCEPTION 'Batch 41 stale translations remain';
	END IF;
END $$;

COMMIT;
