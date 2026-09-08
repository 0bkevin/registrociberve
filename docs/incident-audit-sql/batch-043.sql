\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-conatel-2017-08-07') <> 1 THEN
		RAISE EXCEPTION 'Batch 43 target incident missing or duplicated';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-conatel-2017-08-07') <> 4 THEN
		RAISE EXCEPTION 'Batch 43 expected four pre-existing evidence rows';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-conatel-2017-08-07') <> 3 THEN
		RAISE EXCEPTION 'Batch 43 expected three chronology rows';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE
		record_id = 'tbguardians-conatel-2017-08-07'
		OR record_id LIKE 'tbguardians-conatel-2017-08-07-%'
		OR record_id IN ('342e7630-2d63-4439-9fee-3f0ef556bbce', 'd8a07d72-8c6e-4c04-8a39-9cd024a7284c')
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-conatel-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
	) <> 63 THEN
		RAISE EXCEPTION 'Batch 43 expected 63 stale translations';
	END IF;
	IF EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id IN ('audit-src-conatel-2017-elpais', 'audit-src-conatel-x-894574036256251906')) THEN
		RAISE EXCEPTION 'Batch 43 new evidence ID already exists';
	END IF;
END $$;

UPDATE incidents
SET title = 'The Binary Guardians publicó una captura de conatel.gob.ve con contenido alterado el 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, la cuenta de The Binary Guardians dirigió un mensaje a @Conatel y adjuntó una captura visible de www.conatel.gob.ve mostrando el panfleto de Operación David, un video de Chaplin y el contenido político de la campaña. El Pitazo, EFE, IT Projects y El País también incluyeron a CONATEL entre los objetivos reclamados; El País informó que todos los portales citados operaban normalmente al final de la tarde. La captura aporta evidencia específica del contenido del portal, pero no es una adquisición forense independiente. Una declaración posterior del presidente de CANTV atribuyó redirecciones de dominios .ve a una intrusión en NIC.ve/DNS, dependencia de CONATEL; esa explicación no prueba el método usado contra conatel.gob.ve. No hay evidencia pública de acceso a sistemas internos, exfiltración ni impacto sobre datos.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-conatel-2017-08-07';

UPDATE incident_date_summaries
SET best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-conatel-2017-08-07';

UPDATE incident_evidence_sources
SET title = 'Hackean al menos 25 páginas webs y llaman a protestar',
	publisher_name = 'Redacción El Pitazo / EFE',
	published_at_raw = 'Fecha visible: 7 de agosto de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo y tres estados X incrustados inspeccionados por Root el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'high',
	supported_claims = '["The Binary Guardians was reported as claiming CONATEL in the campaign", "CONATEL appears in a contemporaneous target list", "the article reports at least 25 affected pages but does not individualize CONATEL state"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign post, no CONATEL"},{"platform":"X/Twitter","status_id":"894605236001787905","finding":"rendered; campaign hashtag, no CONATEL"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; Asamblea Nacional post, different victim"}]'::jsonb,
	uncertainty_explanation = 'Contemporary media support for claimed target inclusion, partly EFE-derived; no CONATEL-specific capture or observed state in this article.',
	relevance_explanation = 'Corroborates that CONATEL was publicly named in the 7 August campaign.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-conatel-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = 'Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web',
	publisher_name = 'IT Projects C.A.',
	published_at_raw = 'Fecha visible: 07/08/2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo recuperado en Chromium e inspeccionado por Root el 2026-08-31 UTC',
	source_category = 'security_research',
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["the article describes the broader campaign as defacement", "the partial list includes the CONATEL domain", "more than 30 portals were reported in the campaign"]'::jsonb,
	traceability = '[{"inspection":"full article rendered and read by Root","checked_at":"2026-08-31","finding":"CONATEL domain appears in partial campaign list"}]'::jsonb,
	uncertainty_explanation = 'Secondary technical/editorial account; no independent CONATEL screenshot, telemetry, access method or recovery observation.',
	relevance_explanation = 'Preserves exact-domain linkage but is not the strongest target-specific evidence.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-conatel-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title = '“Hackean” webs de poderes públicos en Venezuela y llaman a protestar',
	publisher_name = 'EFE / El Economista',
	published_at_raw = '7 de agosto de 2017, 13:56; zona no especificada',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo inspeccionado por Root el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'high',
	supported_claims = '["EFE reports that The Binary Guardians claimed CONATEL among additional targets", "EFE found most pages in the collective set hacked or not loading", "the aggregate observation does not establish the specific condition of conatel.gob.ve"]'::jsonb,
	traceability = '[{"inspection":"full EFE article read by Root","checked_at":"2026-08-31"}]'::jsonb,
	uncertainty_explanation = 'Strong wire report for the actor claim and target list, but EFE does not say which observed condition applied to CONATEL.',
	relevance_explanation = 'Strongest stored contemporary target-list report; malformed unrelated claims removed.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-conatel-2017-08-07-source-3';

UPDATE incident_evidence_sources
SET title = 'Red de telecomunicaciones del Estado registró tres ataques simultáneos de extrema gravedad',
	publisher_name = 'Alba Ciudad / VTV; declaración de Manuel Fernández, presidente de CANTV',
	published_at_raw = 'Artículo fechado 10 de agosto de 2017; declaraciones emitidas el 9 de agosto por la noche',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'URL original no recuperable; reproducción íntegra de NODAL inspeccionada por propietario y Root el 2026-08-31 UTC',
	source_category = 'official_statement',
	evidence_purpose = 'context',
	confidence_level = 'medium',
	supported_claims = '["Manuel Fernández alleged that NIC.ve/DNS was compromised from abroad", "he described redirection of numerous official .ve pages", "NIC.ve is a CONATEL dependency", "the statement does not name conatel.gob.ve as an observed redirected target"]'::jsonb,
	traceability = '[{"inspection":"complete NODAL republication read by Root","checked_at":"2026-08-31","url":"https://www.nodal.am/2017/08/la-oposicion-venezolana-anuncia-la-inscripcion-candidatos-las-elecciones-gobernadores-diciembre/","lines":"87-118"}]'::jsonb,
	uncertainty_explanation = 'Official CANTV infrastructure allegation without public technical indicators; administrative linkage to CONATEL does not prove target-specific DNS compromise of conatel.gob.ve.',
	relevance_explanation = 'Retained only as attributed NIC.ve/DNS campaign context, not direct CONATEL portal-impact evidence.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-conatel-2017-08-07-source-4';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw,
	accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level,
	supported_claims, traceability, uncertainty_explanation, relevance_explanation,
	archived_url, language, created_at, updated_at
) VALUES
(
	'audit-src-conatel-2017-elpais', 'tbguardians-conatel-2017-08-07', 5,
	'https://elpais.com/internacional/2017/08/08/actualidad/1502154499_717927.html',
	'Un ataque “hacker” tumba las webs gubernamentales en Venezuela',
	'Alfredo Meza / El País', DATE '2017-08-08', '8 de agosto de 2017, 09:28 CEST',
	transaction_timestamp(), 'Artículo completo inspeccionado por Root el 2026-08-31 UTC',
	'media_report', 'corroborating', 'high',
	'["El País reports that The Binary Guardians claimed CONATEL among about twenty official sites", "the campaign placed political messages on government websites", "all portals cited were operating normally by late afternoon"]'::jsonb,
	'[{"inspection":"full article read by Root","checked_at":"2026-08-31","relevant_lines":"60-64"}]'::jsonb,
	'Independent high-quality report of the actor claim and collective recovery; it does not say El País directly observed the CONATEL page while altered.',
	'Independent target-name corroboration and same-day recovery evidence.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-conatel-x-894574036256251906', 'tbguardians-conatel-2017-08-07', 6,
	'https://x.com/TBGuardians/status/894574036256251906',
	'@Conatel ¿Qué pasó?, ¿Van a seguir apoyando la dictadura?',
	'The Binary Guardians (@TBGuardians)', DATE '2017-08-07', '2017-08-07 15:00:45 UTC',
	transaction_timestamp(), 'Exact post rendered through the official X/Twitter embed; attached image retrieved and visually inspected',
	'threat_actor_claim', 'primary', 'medium',
	'["the actor account directly addresses @Conatel", "the attached 2048x1310 image visibly shows www.conatel.gob.ve serving the Operation David flyer, Chaplin video and campaign text", "the post was published on 2017-08-07"]'::jsonb,
	'[{"platform":"X/Twitter","status_id":"894574036256251906","inspection":"official rendered embed","image_url":"https://pbs.twimg.com/media/DGoqSigWsAQMUuW?format=jpg&name=large","image_dimensions":"2048x1310","checked_at":"2026-08-31"}]'::jsonb,
	'Primary evidence of the actor publication and target-specific screenshot, but not an independently authenticated forensic capture or proof of technical causation or access method.',
	'Strongest target-specific evidence for visible public-content alteration and actor claim.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_classifications
SET category = 'information_content_security',
	subcategory = 'website_defacement',
	confidence_level = 'medium',
	rationale = 'The actor account published a target-specific screenshot visibly showing www.conatel.gob.ve with the campaign defacement, and independent media report that the group claimed CONATEL. The screenshot is not an independent forensic acquisition; DNS redirection is not proven for this target.',
	source_id = 'audit-src-conatel-x-894574036256251906',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-conatel-2017-08-07';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'The screenshot shows attacker-controlled content on the public portal, but the initial access method is unknown. A later CANTV statement alleged NIC.ve/DNS compromise at campaign level without target-specific technical proof for conatel.gob.ve.',
	confidence_level = 'medium',
	source_id = 'audit-src-conatel-x-894574036256251906',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-conatel-2017-08-07';

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_leak_confirmed = false,
	contains_payment_data = NULL,
	contains_personal_data = NULL,
	contains_credentials = NULL,
	affected_system_types = '["sitio web público"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	exposed_file_types = '[]'::jsonb,
	exposed_record_count = NULL,
	affected_person_count = NULL,
	impact_description = 'The Binary Guardians published a screenshot visibly showing altered political content at www.conatel.gob.ve. El País reported the cited portals operating normally by late afternoon. No target-specific outage, DNS method, internal-system access, confidentiality loss, data exposure, people impact or financial impact was established.',
	service_disrupted = false,
	estimated_downtime_hours = NULL,
	financial_impact = NULL,
	financial_impact_currency = NULL,
	cve_ids = '[]'::jsonb,
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = NULL,
	data_impacted = false,
	people_impacted = false,
	systems_impacted = true,
	money_impacted = false,
	service_availability_impacted = NULL,
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-conatel-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level = 'low',
	functional_impact = 'minimal',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Target-specific actor screenshot supports temporary public-content alteration, and El País reports normal operation by late afternoon. No critical regulatory service loss, outage duration, internal compromise or data impact was shown.',
	confidence_level = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-conatel-2017-08-07';

UPDATE incident_attackers
SET observed_summary = 'The Binary Guardians account directly addressed @Conatel and published a screenshot visibly showing www.conatel.gob.ve with the campaign content. This strongly establishes the public actor claim and screenshot provenance, not forensic causation or the technical access method.',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-conatel-x-894574036256251906',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-conatel-2017-08-07';

UPDATE incident_chronology_events
SET event_type = 'claim',
	description = 'A las 15:00:45 UTC, la cuenta de The Binary Guardians dirigió un mensaje a @Conatel y publicó una captura de www.conatel.gob.ve mostrando el contenido alterado de la campaña.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-conatel-2017-08-07-event-1';

UPDATE incident_chronology_events
SET event_type = 'claim',
	description = 'The Binary Guardians difundió el mensaje político de la campaña y afirmó apoyar, sin formar parte, de Operación David.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-conatel-2017-08-07-event-2';

UPDATE incident_chronology_events
SET event_type = 'remediation',
	description = 'El País informó posteriormente que todos los portales citados operaban con normalidad al final de la tarde del 7 de agosto.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-conatel-2017-08-07-event-3';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://x.com/TBGuardians/status/894574036256251906',
	missing_evidence_items = '["independent archived capture of conatel.gob.ve while altered", "direct CONATEL statement", "technical indicators for the access method", "independent confirmation of the target-specific NIC.ve/DNS mechanism"]'::jsonb,
	conflicting_evidence_items = '["CANTV alleged campaign-level NIC.ve/DNS compromise, but no public artifact proves that method for conatel.gob.ve.", "EFE reports aggregate hacked/non-loading observations without individualizing CONATEL.", "Campaign totals vary across sources."]'::jsonb,
	analyst_notes = '["Batch 43 Root inspected all four stored sources; recovered the IT Projects page in rendered Chromium and the unavailable Alba Ciudad text through its complete NODAL republication.", "Root rendered five unique exact X posts reached through the evidence/corroboration. Only status 894574036256251906 is CONATEL-specific; its 2048x1310 attachment visibly shows www.conatel.gob.ve with altered content.", "El País independently reports that the group claimed CONATEL and that all cited portals operated normally by late afternoon.", "Retain public-content integrity only. Do not infer target-specific DNS redirection, outage, internal-system compromise or data impact."]'::jsonb,
	review_recommendation = 'Conservar como desfiguración reportada y respaldada por captura del actor; mantener el método DNS como alegación contextual no corroborada.',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-049',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-conatel-2017-08-07';

WITH deleted AS (
	DELETE FROM record_translations
	WHERE
		record_id = 'tbguardians-conatel-2017-08-07'
		OR record_id LIKE 'tbguardians-conatel-2017-08-07-%'
		OR record_id IN ('342e7630-2d63-4439-9fee-3f0ef556bbce', 'd8a07d72-8c6e-4c04-8a39-9cd024a7284c')
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-conatel-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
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
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 43 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-conatel-2017-08-07') <> 6 THEN
		RAISE EXCEPTION 'Batch 43 final evidence count is not six';
	END IF;
	IF EXISTS (SELECT 1 FROM record_translations WHERE
		record_id = 'tbguardians-conatel-2017-08-07'
		OR record_id LIKE 'tbguardians-conatel-2017-08-07-%'
		OR record_id IN ('342e7630-2d63-4439-9fee-3f0ef556bbce', 'd8a07d72-8c6e-4c04-8a39-9cd024a7284c')
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-conatel-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
	) THEN
		RAISE EXCEPTION 'Batch 43 stale translations remain';
	END IF;
END $$;

COMMIT;
