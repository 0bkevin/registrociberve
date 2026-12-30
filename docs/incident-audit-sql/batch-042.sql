\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tbguardians-cne-2017-08-07') <> 1 THEN
		RAISE EXCEPTION 'Batch 42 target incident missing or duplicated';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-cne-2017-08-07') <> 7 THEN
		RAISE EXCEPTION 'Batch 42 expected seven pre-existing evidence rows';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-cne-2017-08-07') <> 3 THEN
		RAISE EXCEPTION 'Batch 42 expected three pre-existing chronology rows';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE
		record_id = 'tbguardians-cne-2017-08-07'
		OR record_id LIKE 'tbguardians-cne-2017-08-07-%'
		OR record_id IN ('c5120bbe-d8fe-41e1-bce0-7f1086105745', '6974114a-484d-4ad3-8496-0fb79c7dc173')
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-cne-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
	) <> 87 THEN
		RAISE EXCEPTION 'Batch 42 expected 87 stale translations';
	END IF;
	IF EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id IN (
		'audit-src-cne-x-894575758412316672',
		'audit-src-cne-x-894578251867271168',
		'audit-src-cne-x-894577650223767552'
	)) THEN
		RAISE EXCEPTION 'Batch 42 new evidence ID already exists';
	END IF;
END $$;

UPDATE incidents
SET title = 'El CNE confirmó la alteración de su portal durante la campaña de The Binary Guardians del 7 de agosto de 2017',
	description = 'El 7 de agosto de 2017, el portal público del Consejo Nacional Electoral mostró un panfleto de apoyo a la llamada Operación David, un fragmento de El gran dictador y mensajes atribuidos a The Binary Guardians. Dos publicaciones contemporáneas en X conservan imágenes visibles de www.cne.gob.ve con ese contenido, Reuters describió la página y un portavoz del CNE confirmó el hackeo a BBC Mundo; el portal fue restablecido después del mediodía. El presidente de CANTV atribuyó la campaña a una intrusión en NIC.ve/DNS, pero esa explicación oficial no fue corroborada técnicamente para el CNE. No hay evidencia pública de acceso a sistemas electorales internos, alteración de resultados, exfiltración ni impacto sobre datos de votantes.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07';

UPDATE incident_date_summaries
SET official_statement_date = DATE '2017-08-07',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-cne-2017-08-07';

UPDATE incident_evidence_sources
SET title = 'Hackean al menos 25 páginas webs y llaman a protestar',
	publisher_name = 'Redacción El Pitazo / EFE',
	published_at = DATE '2017-08-07',
	published_at_raw = 'Fecha visible: 7 de agosto de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo y sus tres estados X incrustados inspeccionados por Root el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'high',
	supported_claims = '["CNE aparece en la lista contemporánea de objetivos", "la cobertura describe el mensaje político mostrado por la campaña", "al menos 25 páginas fueron reportadas como afectadas"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31"},{"platform":"X/Twitter","status_id":"894602070535307264","finding":"rendered; general campaign post, no CNE"},{"platform":"X/Twitter","status_id":"894605236001787905","finding":"rendered; campaign hashtag, no CNE"},{"platform":"X/Twitter","status_id":"894585636493066240","finding":"rendered; Asamblea Nacional reports its own site, not CNE"}]'::jsonb,
	uncertainty_explanation = 'Contemporaneous report, partly based on EFE; it supports CNE campaign inclusion and altered content but provides no technical method or electoral-system impact.',
	relevance_explanation = 'Independent media corroboration of the CNE public-portal event; embedded posts are separately scoped.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title = 'Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web',
	publisher_name = 'IT Projects C.A.',
	published_at = DATE '2017-08-07',
	published_at_raw = 'Fecha visible: 07/08/2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo recuperado en navegador Chromium e inspeccionado por Root el 2026-08-31 UTC',
	source_category = 'security_research',
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["el artículo describe la campaña general como desfiguración", "la lista parcial incluye www.cne.gob.ve", "más de 30 portales fueron reportados en la campaña"]'::jsonb,
	traceability = '[{"inspection":"full article rendered and read by Root","checked_at":"2026-08-31","finding":"exact CNE domain appears in partial target list"}]'::jsonb,
	uncertainty_explanation = 'Secondary technical/editorial account without a CNE-specific capture, observation, recovery time or method.',
	relevance_explanation = 'Preserves the exact CNE domain in a contemporary campaign list; not used as the strongest target-specific evidence.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title = 'Un ciberataque en protesta contra el gobierno de Maduro afecta al menos a 40 instituciones de Venezuela',
	publisher_name = 'BBC Mundo / Los Angeles Times',
	published_at = DATE '2017-08-08',
	published_at_raw = '8 de agosto de 2017, 06:46 PT',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo inspeccionado por Root el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'high',
	supported_claims = '["el portal del CNE mostró un llamado a uniformados", "un portavoz del CNE confirmó a BBC Mundo que la página fue hackeada", "el portal fue restablecido después del mediodía", "The Binary Guardians dijo a Reuters que la campaña comprendía unas 40 páginas"]'::jsonb,
	traceability = '[{"inspection":"full article read by Root","checked_at":"2026-08-31","publisher":"BBC Mundo republished by Los Angeles Times"}]'::jsonb,
	uncertainty_explanation = 'Strong target-specific journalistic and victim-spokesperson evidence, but it does not establish the technical access method or impact beyond the public portal.',
	relevance_explanation = 'Strongest stored target-specific confirmation and same-day recovery source.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07-source-3';

UPDATE incident_evidence_sources
SET published_at = NULL,
	published_at_raw = 'Freedom on the Net 2018; report edition released November 2018',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Informe HTML y edición oficial inspeccionados por Root el 2026-08-31 UTC',
	source_category = 'security_research',
	evidence_purpose = 'context',
	confidence_level = 'medium',
	supported_claims = '["Freedom House reports a Binary Guardians campaign affecting at least 40 government websites", "the report names CNE among affected institutions", "the report also describes a fraud message and CNE Twitter takeover belonging to the distinct 31 July event"]'::jsonb,
	traceability = '[{"inspection":"full country report read by Root","checked_at":"2026-08-31","finding":"paragraph conflates the 31 July and 7 August CNE events"}]'::jsonb,
	uncertainty_explanation = 'High-quality later synthesis but chronologically conflated for CNE: its fraud-message and Twitter-takeover details belong to the separate 31 July incident.',
	relevance_explanation = 'Retained only as broad campaign context, not target-specific proof for 7 August.',
	archived_url = 'http://web.archive.org/web/20200330051634/https://freedomhouse.org/country/venezuela/freedom-net/2018',
	language = 'en',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07-source-4';

UPDATE incident_evidence_sources
SET title = 'Red de telecomunicaciones del Estado registró tres ataques simultáneos de extrema gravedad',
	publisher_name = 'Alba Ciudad / VTV; declaración de Manuel Fernández, presidente de CANTV',
	published_at = DATE '2017-08-10',
	published_at_raw = 'Artículo fechado 10 de agosto de 2017; declaraciones emitidas el 9 de agosto por la noche',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'URL original no recuperable; reproducción íntegra de NODAL inspeccionada por propietario y Root el 2026-08-31 UTC',
	source_category = 'official_statement',
	evidence_purpose = 'context',
	confidence_level = 'medium',
	supported_claims = '["Manuel Fernández afirmó que NIC.ve/DNS fue vulnerado desde el extranjero", "la fuente dice que el ataque del 7 de agosto volvió a involucrar al CNE y mostró el panfleto Operación David", "Fernández dijo que el evento NIC.ve ya había sido solventado", "Alba Ciudad atribuyó la campaña a The Binary Guardians"]'::jsonb,
	traceability = '[{"inspection":"complete NODAL republication read by Root","checked_at":"2026-08-31","url":"https://www.nodal.am/2017/08/la-oposicion-venezolana-anuncia-la-inscripcion-candidatos-las-elecciones-gobernadores-diciembre/","lines":"87-118"}]'::jsonb,
	uncertainty_explanation = 'Official CANTV allegation, not independent technical evidence. It does not publish indicators proving that the CNE host specifically was redirected through NIC.ve/DNS.',
	relevance_explanation = 'Preserves the official infrastructure explanation as attributed context and independently names the 7 August CNE event.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07-source-5';

UPDATE incident_evidence_sources
SET title = 'Protesta digital: Hackearon varias páginas web del gobierno; otra vez le tocó al CNE',
	publisher_name = 'Redacción Maduradas',
	published_at = DATE '2017-08-07',
	published_at_raw = '7 de agosto de 2017, 12:01; zona no especificada',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo completo y sus tres estados X incrustados, incluidos los tres adjuntos, inspeccionados por Root el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["el CNE fue reportado como hackeado nuevamente el 7 de agosto", "la página mostraba el panfleto Operación David y un video de Chaplin", "los tres estados incrustados nombran CNE y sus imágenes muestran el contenido alterado"]'::jsonb,
	traceability = '[{"platform":"X/Twitter","status_id":"894575758412316672","finding":"rendered post and attached 1152x2048 image visibly show www.cne.gob.ve with altered content"},{"platform":"X/Twitter","status_id":"894578251867271168","finding":"rendered post and attached 1080x607 image visibly show altered CNE page"},{"platform":"X/Twitter","status_id":"894577650223767552","finding":"rendered VPItv post and attached 1278x849 image visibly show altered CNE page"}]'::jsonb,
	uncertainty_explanation = 'Contemporaneous screenshots and reports strongly corroborate visible public-page alteration but are not forensic evidence of the access method.',
	relevance_explanation = 'Bridge to three separately preserved target-specific social posts and their visible image artifacts.',
	archived_url = NULL,
	language = 'es',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07-source-6';

UPDATE incident_evidence_sources
SET title = 'Venezuela launches manhunt for leaders of attack on army base',
	publisher_name = 'Reuters via The Straits Times',
	published_at = DATE '2017-08-08',
	published_at_raw = '8 August 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Artículo Reuters completo inspeccionado por Root el 2026-08-31 UTC',
	source_category = 'media_report',
	evidence_purpose = 'attribution',
	confidence_level = 'high',
	supported_claims = '["a Binary Guardians representative told Reuters the group hacked about 40 state websites", "Reuters names CNE among the hacked sites", "the CNE page displayed an Operation David flyer and a Chaplin video", "the representative said the group supported but was not part of Operation David"]'::jsonb,
	traceability = '[{"inspection":"full Reuters article read by Root","checked_at":"2026-08-31","publisher":"The Straits Times"}]'::jsonb,
	uncertainty_explanation = 'Strong contemporaneous reporting and direct actor interview; actor claim is not forensic attribution and the article does not establish the technical method.',
	relevance_explanation = 'Strongest stored actor-claim and target-content attribution source.',
	archived_url = NULL,
	language = 'en',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07-source-7';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw,
	accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level,
	supported_claims, traceability, uncertainty_explanation, relevance_explanation,
	archived_url, language, created_at, updated_at
) VALUES
(
	'audit-src-cne-x-894575758412316672', 'tbguardians-cne-2017-08-07', 8,
	'https://x.com/jesusmedinae/status/894575758412316672',
	'“Operación David” hackea página del CNE', 'Jesús Medina Ezaine (@jesusmedinae)',
	DATE '2017-08-07', '2017-08-07 15:07:35 UTC', transaction_timestamp(),
	'Rendered through the official X/Twitter embed; attached image retrieved and visually inspected',
	'social_media', 'primary', 'medium',
	'["the post says the CNE page was hacked", "the attached image visibly shows www.cne.gob.ve with the Operation David flyer, Chaplin video and Binary Guardians contact"]'::jsonb,
	'[{"platform":"X/Twitter","status_id":"894575758412316672","inspection":"official rendered embed","image_url":"https://pbs.twimg.com/media/DGor5G4XoAE8TbH?format=jpg&name=large","image_dimensions":"1152x2048","checked_at":"2026-08-31"}]'::jsonb,
	'Contemporaneous target-specific screenshot, but not an independently authenticated forensic capture and not proof of the access method.',
	'Primary visual corroboration of the altered public CNE page.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cne-x-894578251867271168', 'tbguardians-cne-2017-08-07', 9,
	'https://x.com/anavescobar/status/894578251867271168',
	'“Así está la web del CNE a esta hora. Hackeada”', 'Ana Virginia Escobar (@anavescobar)',
	DATE '2017-08-07', '2017-08-07 15:17:30 UTC', transaction_timestamp(),
	'Rendered through the official X/Twitter embed; attached image retrieved and visually inspected',
	'social_media', 'primary', 'medium',
	'["the post says the CNE page was hacked", "the attached image visibly shows the browser at www.cne.gob.ve displaying the Operation David and Chaplin content"]'::jsonb,
	'[{"platform":"X/Twitter","status_id":"894578251867271168","inspection":"official rendered embed","image_url":"https://pbs.twimg.com/media/DGouJcNXsAA3zgB?format=jpg&name=large","image_dimensions":"1080x607","checked_at":"2026-08-31"}]'::jsonb,
	'Independent contemporaneous screenshot report, but not a forensic capture and not proof of the technical access method.',
	'Target-specific visual corroboration of the altered public CNE page.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cne-x-894577650223767552', 'tbguardians-cne-2017-08-07', 10,
	'https://x.com/VPITV/status/894577650223767552',
	'Hackearon la web del CNE en nombre de la “Operación David”', 'VPItv (@VPITV)',
	DATE '2017-08-07', '2017-08-07 15:15:06 UTC', transaction_timestamp(),
	'Rendered through the official X/Twitter embed; attached image retrieved and visually inspected',
	'social_media', 'corroborating', 'medium',
	'["VPItv reports the CNE page hack and public attribution to The Binary Guardians", "the attached image visibly shows an altered page identifying www.cne.gob.ve"]'::jsonb,
	'[{"platform":"X/Twitter","status_id":"894577650223767552","inspection":"official rendered embed","image_url":"https://pbs.twimg.com/media/DGotGaJXkAEwtjc?format=jpg&name=large","image_dimensions":"1278x849","checked_at":"2026-08-31"}]'::jsonb,
	'Contemporaneous media post and screenshot; supports visible alteration and reported attribution, not forensic causation or method.',
	'Target-specific social-media corroboration and preserved image artifact.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_classifications
SET category = 'information_content_security',
	subcategory = 'website_defacement',
	confidence_level = 'high',
	rationale = 'A CNE spokesperson confirmed the hack, Reuters and BBC described the target-specific altered content, and three rendered contemporaneous X posts preserve visible screenshots of www.cne.gob.ve. The evidence supports public-website defacement, not DNS redirection as the proven target-specific method.',
	source_id = 'tbguardians-cne-2017-08-07-source-3',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-cne-2017-08-07';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'The public CNE portal displayed attacker-controlled content, but the initial access method is unknown. CANTV later alleged a NIC.ve/DNS compromise at campaign level; no public technical artifact proves that mechanism for CNE.',
	confidence_level = 'medium',
	source_id = 'tbguardians-cne-2017-08-07-source-3',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-cne-2017-08-07';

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
	impact_description = 'El contenido del portal público del CNE fue alterado con un panfleto de Operación David, un video de Chaplin y mensajes políticos; un portavoz del CNE confirmó el hackeo y la página fue restablecida después del mediodía. No se documentó impacto en sistemas electorales internos, resultados, datos de votantes, confidencialidad, personas o dinero.',
	service_disrupted = true,
	estimated_downtime_hours = NULL,
	financial_impact = NULL,
	financial_impact_currency = NULL,
	cve_ids = '[]'::jsonb,
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = false,
	people_impacted = false,
	systems_impacted = true,
	money_impacted = false,
	service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-cne-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss',
	recoverability = 'regular',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	rationale = 'Confirmed political defacement and temporary unavailability of an essential electoral authority public portal, restored the same day. No electoral operations, results, internal systems or data were shown affected.',
	confidence_level = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-cne-2017-08-07';

UPDATE incident_attackers
SET observed_summary = 'A representative of The Binary Guardians told Reuters the group had hacked about 40 state websites; Reuters identified CNE among them and described the altered CNE content. This is a strong public actor claim, not forensic attribution. The representative said the group supported but was not part of Operation David.',
	attribution_confidence = 'high',
	attribution_basis = 'actor_claim',
	claim_source_id = 'tbguardians-cne-2017-08-07-source-7',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-cne-2017-08-07';

UPDATE incident_chronology_events
SET event_type = 'compromise',
	description = 'El portal público www.cne.gob.ve mostró un panfleto de Operación David, un video de Chaplin y mensajes políticos; publicaciones contemporáneas conservaron imágenes visibles del contenido alterado.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07-event-1';

UPDATE incident_chronology_events
SET event_type = 'claim',
	description = 'Un representante de The Binary Guardians dijo a Reuters que el grupo había hackeado unas 40 páginas estatales; afirmó apoyar, pero no formar parte, de Operación David.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07-event-2';

UPDATE incident_chronology_events
SET event_type = 'disclosure',
	description = 'Un portavoz del CNE confirmó el hackeo a BBC Mundo; medios y publicaciones sociales documentaron el contenido mostrado por el portal.',
	updated_at = transaction_timestamp()
WHERE id = 'tbguardians-cne-2017-08-07-event-3';

INSERT INTO incident_chronology_events (
	id, incident_id, sequence, occurred_at, event_date_raw, event_type, description, created_at, updated_at
) VALUES (
	'tbguardians-cne-2017-08-07-event-4', 'tbguardians-cne-2017-08-07', 4,
	DATE '2017-08-07', 'Después del mediodía; hora y zona no publicadas', 'remediation',
	'BBC Mundo informó que el portal del CNE fue restablecido después del mediodía.',
	transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://www.latimes.com/espanol/noticas-mas/articulo/2017-08-08/hoyla-int-un-ciberataque-en-protesta-contra-el-gobierno-de-maduro-afecta-al-menos-a-40-instituciones-de-venezu-20170808',
	missing_evidence_items = '["direct archived capture from an independent web archive", "technical indicators for the initial access vector", "independent technical confirmation of the NIC.ve/DNS allegation", "CNE statement on internal-system and electoral-data scope"]'::jsonb,
	conflicting_evidence_items = '["Freedom House combines details from the separate 31 July CNE incident with the broader campaign and is context only.", "CANTV alleged NIC.ve/DNS compromise, but no public target-specific artifact confirms that method for CNE.", "Campaign totals vary between at least 25, more than 30 and about 40 sites."]'::jsonb,
	analyst_notes = '["Batch 42 Root inspected all seven stored sources individually; the unavailable Alba Ciudad page was recovered through the complete NODAL republication.", "Root visibly rendered all six X statuses embedded by El Pitazo and Maduradas and inspected every attached image; the three Maduradas posts are CNE-specific and were added as separate source rows.", "BBC Mundo quotes a CNE spokesperson confirming the hack and same-day restoration; Reuters independently describes the altered content and reports the actor interview.", "Scope is the public portal only. No evidence supports alteration of election results, access to internal electoral systems, voter-data exposure or exfiltration."]'::jsonb,
	review_recommendation = 'Conservar como desfiguración confirmada del portal público con restauración el mismo día; mantener DNS como alegación oficial no corroborada.',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-048',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tbguardians-cne-2017-08-07';

WITH deleted AS (
	DELETE FROM record_translations
	WHERE
		record_id = 'tbguardians-cne-2017-08-07'
		OR record_id LIKE 'tbguardians-cne-2017-08-07-%'
		OR record_id IN ('c5120bbe-d8fe-41e1-bce0-7f1086105745', '6974114a-484d-4ad3-8496-0fb79c7dc173')
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-cne-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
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
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'Batch 42 dangling references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tbguardians-cne-2017-08-07') <> 10 THEN
		RAISE EXCEPTION 'Batch 42 final evidence count is not ten';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tbguardians-cne-2017-08-07') <> 4 THEN
		RAISE EXCEPTION 'Batch 42 final chronology count is not four';
	END IF;
	IF EXISTS (SELECT 1 FROM record_translations WHERE
		record_id = 'tbguardians-cne-2017-08-07'
		OR record_id LIKE 'tbguardians-cne-2017-08-07-%'
		OR record_id IN ('c5120bbe-d8fe-41e1-bce0-7f1086105745', '6974114a-484d-4ad3-8496-0fb79c7dc173')
		OR (record_type = 'incident_attacker' AND record_id = 'tbguardians-cne-2017-08-07:NHQeqoeN1h8ZQbNbr1rew')
	) THEN
		RAISE EXCEPTION 'Batch 42 stale translations remain';
	END IF;
END $$;

COMMIT;
