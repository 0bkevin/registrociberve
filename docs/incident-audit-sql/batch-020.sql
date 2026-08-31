\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'caraota-digital-cyberattack-2017-03-08') <> 1 THEN
		RAISE EXCEPTION 'batch-020 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'caraota-digital-cyberattack-2017-03-08') <> 2 THEN
		RAISE EXCEPTION 'batch-020 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'caraota-digital-cyberattack-2017-03-08') <> 1 THEN
		RAISE EXCEPTION 'batch-020 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'caraota-digital-cyberattack-2017-03-08',
		'audit-src-caraota-digital-cyberattack-2017-03-08-1',
		'audit-src-caraota-digital-cyberattack-2017-03-08-2',
		'930444dc-1206-4d9a-bbe5-9fa981fb087d',
		'292e8fda-8746-4489-ba32-49741ed43804',
		'audit-event-caraota-digital-cyberattack-2017-03-08-1'
	)) <> 24 THEN
		RAISE EXCEPTION 'batch-020 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Medios alternativos y ONG sufrieron ataques cibernéticos',
	published_at = DATE '2017-03-15',
	published_at_raw = 'Visible metadata: 15 de marzo de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva y pasaje específico sobre Caraota Digital inspeccionados',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'es',
	supported_claims = '["Caraota Digital contabilizó dos ataques contra su portal", "el primero redirigía a usuarios hacia una página de ventas", "el segundo mantuvo el portal fuera de línea más de 13 horas", "el coordinador Isnardo Bravo describió coloquialmente un virus en el corazón del sitio"]'::jsonb,
	traceability = '["Reporte secundario que atribuye los detalles a personal de la víctima", "No aporta muestra de malware, logs, telemetría o peritaje", "La fecha almacenada de 8 de marzo era la fecha del evento, no la publicación"]'::jsonb,
	uncertainty_explanation = 'La expresión virus fue la descripción pública de la víctima y no una identificación técnica. La fuente no demuestra DDoS, vía de explotación, actor o acceso a datos.',
	relevance_explanation = 'Principal relato contemporáneo y específico sobre las dos manifestaciones reportadas y la duración de la caída.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-caraota-digital-cyberattack-2017-03-08-1';

UPDATE incident_evidence_sources
SET title = 'DDoSgemony: Civil Society Websites Under Attack',
	published_at = DATE '2017-03-12',
	published_at_raw = 'Visible metadata: March 12, 2017, 17:30 UTC',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: live article, Caraota table row and incident discussion inspected',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'en',
	supported_claims = '["records Caraota Digital as down for more than 12 hours on March 8", "reports two attacks based on an interview with coordinator Isnardo Bravo", "describes one redirect to a sales page and a later knockdown of the site"]'::jsonb,
	traceability = '["Contemporaneous independent outlet", "Target-specific details are attributed to the victim interview", "DDoS details elsewhere in the article concern other targets and do not establish DDoS against Caraota"]'::jsonb,
	uncertainty_explanation = 'The article does not publish forensic artifacts or establish the exploit, malware family, actor, or data access.',
	relevance_explanation = 'Target-specific corroboration of the date, two reported episodes, redirect and outage duration; its campaign title must not be treated as target-specific DDoS proof.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-caraota-digital-cyberattack-2017-03-08-2';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-caraota-x-isnardobravo-839510794006052864',
	'caraota-digital-cyberattack-2017-03-08', 3,
	'https://x.com/isnardobravo/status/839510794006052864',
	'@isnardobravo: desde la madrugada de este miércoles @CaraotaDigital fue atacada',
	'Isnardo Bravo (@isnardobravo)', DATE '2017-03-08',
	'Visible post date: March 8, 2017', transaction_timestamp(),
	'2026-08-31 UTC: exact status opened in the T3 collaborative browser; visible X page title contained the complete post text',
	'social_media', 'primary', 'high',
	'["Caraota Digital coordinator Isnardo Bravo said the outlet had been attacked since dawn Wednesday", "the post framed the event as an attempt to impede continued reporting"]'::jsonb,
	'["Exact status ID and author account visibly inspected", "The post establishes a victim-representative report and timing, not a technical mechanism"]'::jsonb,
	'The post does not identify a DDoS, exploit, malware family, operator, outage duration, or data impact.',
	'Primary contemporaneous victim-representative statement supporting occurrence and March 8 timing.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-caraota-efectococuyo-2017-03-09',
	'caraota-digital-cyberattack-2017-03-08', 4,
	'https://efectococuyo.com/la-humanidad/provea-y-10-medios-de-comunicacion-venezolanos-han-sido-atacados-en-las-ultimas-72-horas/',
	'Provea y 10 medios de comunicación venezolanos han sido atacados en las últimas 72 horas',
	'Efecto Cocuyo', DATE '2017-03-09',
	'Visible metadata: 9 de marzo de 2017, 10:01 pm', transaction_timestamp(),
	'2026-08-31 UTC: live article, Caraota passage and both incident screenshots inspected',
	'media_report', 'corroborating', 'high',
	'["reports that Caraota Digital publicly described strong cyberattacks beginning early March 8", "quotes coordinator Isnardo Bravo and journalist Dereck Blanco", "reports at least 12 continuous hours of outage", "preserves a Google warning that the site might have been hacked"]'::jsonb,
	'["Contemporaneous secondary report quoting victim personnel", "Screenshot preserves the exact Isnardo Bravo status", "The Google warning is an indicator, not a forensic conclusion"]'::jsonb,
	'The phrase international IP does not attribute an operator. The page supplies no logs, malware sample or proof of data access.',
	'Independent contemporaneous corroboration of occurrence, duration and compromise indicators.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-caraota-iachr-rele2017-es',
	'caraota-digital-cyberattack-2017-03-08', 5,
	'https://www.oas.org/es/cidh/docs/anual/2017/docs/anexorele.pdf',
	'Informe Anual 2017 de la Relatoría Especial para la Libertad de Expresión',
	'Comisión Interamericana de Derechos Humanos / OEA', DATE '2017-12-31',
	'OEA/Ser.L/V/II. Doc. 210/17, 31 de diciembre de 2017', transaction_timestamp(),
	'2026-08-31 UTC: official PDF, paragraph 1278 and footnote 1996 inspected',
	'public_record', 'corroborating', 'high',
	'["paragraph 1278 includes Caraota Digital among sites that reported other vulnerabilities during the 2017 wave", "footnote 1996 cites the March 8 IPYS alert and a March 9 Caraota item", "the report does not classify this target-specific event as DDoS"]'::jsonb,
	'["Authoritative institutional retrospective report", "Secondary synthesis based on contemporaneous target-specific reports", "The PDF misspells Caraota as Carota in one passage"]'::jsonb,
	'It records public reports and does not independently validate a technical compromise, actor, duration, or data impact.',
	'High-quality corroboration and an important scope control against importing DDoS claims from other victims in the same wave.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Caraota Digital reportó una redirección maliciosa y una interrupción de unas 13 horas (marzo de 2017)',
	description = 'Caraota Digital reportó dos episodios contra su portal alrededor del 8 de marzo de 2017: uno redirigía a usuarios hacia una página de ventas y otro mantuvo el sitio fuera de línea durante unas 12 a 13 horas. El coordinador Isnardo Bravo dijo públicamente que el ataque comenzó en la madrugada del miércoles 8 y describió posteriormente un virus en el corazón del sitio; Efecto Cocuyo también preservó una advertencia de Google de que el portal podía haber sido hackeado. Estas expresiones e indicadores sustentan una redirección o compromiso web reportado, pero no identifican una familia de malware ni una ruta de explotación. Caracas Chronicles incluyó el caso dentro de una ola cuyo título alude a DDoS, pero sus detalles sobre Caraota no lo clasifican técnicamente como DDoS; la CIDH lo agrupó entre otras vulnerabilidades. No hay evidencia pública de actor, acceso o extracción de datos, ni peritaje técnico independiente.',
	updated_at = transaction_timestamp()
WHERE id = 'caraota-digital-cyberattack-2017-03-08';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2017-03-08',
	publicly_reported_at = DATE '2017-03-08',
	official_statement_date = DATE '2017-03-08',
	primary_timeline_date = DATE '2017-03-08',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'caraota-digital-cyberattack-2017-03-08';

UPDATE incident_classifications
SET category = 'information_content_security',
	subcategory = 'website_compromise_or_malicious_redirection',
	confidence_level = 'medium',
	rationale = 'Los relatos contemporáneos describen una redirección hacia una página de ventas, una advertencia de Google sobre posible hackeo y una segunda interrupción. El personal de la víctima usó la palabra virus, pero no publicó artefactos forenses; por ello se conserva el compromiso/redireccionamiento reportado con confianza media y no se clasifica como DDoS.',
	source_id = 'audit-src-caraota-digital-cyberattack-2017-03-08-1',
	updated_at = transaction_timestamp()
WHERE id = '930444dc-1206-4d9a-bbe5-9fa981fb087d';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'Compromiso o manipulación del sitio web público según la redirección reportada y la advertencia de posible hackeo. La vía inicial de acceso, vulnerabilidad y supuesto virus no fueron publicados.',
	confidence_level = 'medium',
	source_id = 'audit-src-caraota-digital-cyberattack-2017-03-08-1',
	updated_at = transaction_timestamp()
WHERE id = '292e8fda-8746-4489-ba32-49741ed43804';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["portal web público caraotadigital.net"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'La víctima reportó una redirección no autorizada y una interrupción posterior de unas 12 a 13 horas en su único portal público. No se reportó acceso o extracción de datos; sin un peritaje público, la ausencia de reporte no confirma forensemente la confidencialidad.',
	service_disrupted = true, estimated_downtime_hours = 13,
	confidentiality_impacted = NULL, integrity_impacted = true,
	availability_impacted = true, data_impacted = false,
	people_impacted = false, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'caraota-digital-cyberattack-2017-03-08';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'denial_non_critical',
	information_impact = 'integrity_loss', recoverability = 'regular',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Un portal informativo público sufrió redirección reportada e indisponibilidad durante unas 13 horas. El efecto fue material para la publicación, pero se limitó al portal y no hay evidencia pública de datos expuestos, pérdida financiera o servicio esencial afectado.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'caraota-digital-cyberattack-2017-03-08';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-03-08',
	event_date_raw = 'Post de Isnardo Bravo 839510794006052864: madrugada del miércoles 8 de marzo de 2017',
	event_type = 'discovery',
	description = 'El coordinador de Caraota Digital informó que el portal era atacado desde la madrugada; reportes contemporáneos describieron redirección y una interrupción posterior de unas 12 a 13 horas.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-caraota-digital-cyberattack-2017-03-08-1';

UPDATE incident_attackers
SET incident_role = 'unknown', attribution_confidence = 'unknown',
	attribution_basis = NULL, claim_source_id = NULL,
	observed_summary = 'No se identificó públicamente al operador. Referencias a direcciones IP internacionales o a un intento de impedir la labor informativa no constituyen atribución técnica.',
	updated_at = transaction_timestamp()
WHERE incident_id = 'caraota-digital-cyberattack-2017-03-08';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://x.com/isnardobravo/status/839510794006052864',
	missing_evidence_items = '["muestra del supuesto virus o malware", "logs, telemetría o peritaje del compromiso y la interrupción", "ruta de explotación o vulnerabilidad inicial", "identidad o infraestructura verificable del operador", "informe forense sobre confidencialidad"]'::jsonb,
	conflicting_evidence_items = '["Caracas Chronicles enmarca la ola con DDoS en el título, pero no atribuye técnicamente DDoS a Caraota", "la CIDH ubica Caraota entre otras vulnerabilidades, no entre los casos target-specific de DDoS", "las fuentes varían entre más de 12 y más de 13 horas"]'::jsonb,
	analyst_notes = '["Las dos fuentes almacenadas y tres fuentes añadidas fueron inspeccionadas y documentadas individualmente.", "PROVEA se publicó el 15 de marzo, no el 8; su pasaje target-specific deriva de personal de Caraota.", "Caracas Chronicles sustenta dos episodios, redirección y caída, pero sus detalles DDoS se refieren a otras víctimas.", "El post exacto 839510794006052864 de Isnardo Bravo fue abierto en el navegador T3 y su texto completo quedó visible; apoya ocurrencia y fecha, no el mecanismo.", "Efecto Cocuyo preserva entrevistas contemporáneas y capturas del post y de una advertencia de Google; no aporta forensia.", "El párrafo 1278 y la nota 1996 del informe oficial CIDH/OEA fueron inspeccionados; clasifican Caraota entre otras vulnerabilidades y remiten a fuentes contemporáneas.", "No se halló otro registro de Caraota en el inventario de 360 incidentes."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_026_caraota',
	updated_at = transaction_timestamp()
WHERE incident_id = 'caraota-digital-cyberattack-2017-03-08';

DELETE FROM record_translations
WHERE record_id IN (
	'caraota-digital-cyberattack-2017-03-08',
	'audit-src-caraota-digital-cyberattack-2017-03-08-1',
	'audit-src-caraota-digital-cyberattack-2017-03-08-2',
	'930444dc-1206-4d9a-bbe5-9fa981fb087d',
	'292e8fda-8746-4489-ba32-49741ed43804',
	'audit-event-caraota-digital-cyberattack-2017-03-08-1'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count
	FROM (
		SELECT c.source_id FROM incident_classifications c
		LEFT JOIN incident_evidence_sources e ON e.id = c.source_id
		WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT v.source_id FROM incident_vectors v
		LEFT JOIN incident_evidence_sources e ON e.id = v.source_id
		WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT a.claim_source_id FROM incident_attackers a
		LEFT JOIN incident_evidence_sources e ON e.id = a.claim_source_id
		WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) dangling;
	IF dangling_count <> 0 THEN
		RAISE EXCEPTION 'batch-020 dangling source references: %', dangling_count;
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'caraota-digital-cyberattack-2017-03-08') <> 5 THEN
		RAISE EXCEPTION 'batch-020 final evidence count failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'caraota-digital-cyberattack-2017-03-08',
		'audit-src-caraota-digital-cyberattack-2017-03-08-1',
		'audit-src-caraota-digital-cyberattack-2017-03-08-2',
		'930444dc-1206-4d9a-bbe5-9fa981fb087d',
		'292e8fda-8746-4489-ba32-49741ed43804',
		'audit-event-caraota-digital-cyberattack-2017-03-08-1'
	)) <> 0 THEN
		RAISE EXCEPTION 'batch-020 stale translations remain';
	END IF;
END $$;

COMMIT;
