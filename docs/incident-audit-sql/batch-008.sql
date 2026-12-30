\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'lBwyzh4PJw43goq0TcTXq') <> 1 THEN
		RAISE EXCEPTION 'batch-008 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'lBwyzh4PJw43goq0TcTXq') <> 5 THEN
		RAISE EXCEPTION 'batch-008 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'lBwyzh4PJw43goq0TcTXq',
		'pkVPb5NV0RazU_5moWdbC', '2ehB3jN1zPIoAYL850Eo3',
		'ycOJW_0TWxENAhvQZoKaU', 'zFqU0Bf9lDMoeg9XPBbUz',
		'Act8fOXJMYthrrKlxgXpq', 'otsckFPy7I8PDR7Zce1fs',
		'nIjz6nALJsHH-lDAsGJP6', '7O9_Mj-9iZfWtdlJyBBJ-',
		'42ca8ef1-1bcc-40df-85ba-1c2af539bf6c',
		'c898a26b-72bc-4d0e-ab20-9f3d739aa059'
	)) <> 33 THEN
		RAISE EXCEPTION 'batch-008 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Hackean cuenta en Twitter de Luis Chataing',
	publisher_name = 'Espacio Público', published_at = DATE '2016-02-12',
	published_at_raw = '12 febrero 2016; Harold Álvarez; metadata 2016-02-12T19:53:39Z, modified 20:52:16Z',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article body and publication metadata visibly inspected',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["reporta que @LuisChataing perdió el control de su cuenta el 11 de febrero de 2016", "reporta la publicación de presuntas conversaciones personales y mensajes sobre figuras políticas y Empresas Polar", "reproduce una confirmación atribuida a una imagen publicada por Chataing en Instagram"]'::jsonb,
	traceability = '["Contemporary NGO report", "Cites Noticia al Día, 2001 and El Nacional", "Relays rather than embeds the victim Instagram statement"]'::jsonb,
	uncertainty_explanation = 'La publicación no aporta registros técnicos ni el artefacto original de Instagram. Contiene una aparente errata al atribuir la cuenta de Instagram al locutor Miguel Arias. No demuestra autenticidad de las supuestas conversaciones, método ni autor.',
	relevance_explanation = 'Corroboración contemporánea de la toma de cuenta y de la confirmación atribuida a la víctima; no es una declaración oficial primaria.',
	language = 'es', updated_at = transaction_timestamp()
WHERE id = 'pkVPb5NV0RazU_5moWdbC';

UPDATE incident_evidence_sources
SET title = 'Le hackearon la cuenta de Twitter a Luis Chataing [Foto + Tweets]',
	publisher_name = 'El Farándi', published_at = DATE '2016-02-11',
	published_at_raw = '11 febrero 2016, 20:39:35 -04:30; autor visible El Farandi; metadata coincide',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article, body, images labels and metadata visibly inspected',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["reporta la toma de la cuenta durante la noche del 11 de febrero", "describe mensajes sobre Empresas Polar y figuras políticas", "califica como ficticias las conversaciones de WhatsApp publicadas y muestra capturas no verificadas"]'::jsonb,
	traceability = '["Contemporary entertainment-media report", "Article images labelled Captura/Capturas", "No live exact status links in the article"]'::jsonb,
	uncertainty_explanation = 'Las capturas documentan lo que se mostró públicamente, pero no prueban la autenticidad de conversaciones, extracción, vector o identidad del intruso.',
	relevance_explanation = 'Corrobora contemporáneamente la pérdida de control y la publicación de contenido no autorizado.',
	updated_at = transaction_timestamp()
WHERE id = '2ehB3jN1zPIoAYL850Eo3';

UPDATE incident_evidence_sources
SET title = 'Luis Chataing creó nueva cuenta en Twitter luego de hackeo',
	publisher_name = 'Diario La Región', published_at = DATE '2016-02-13',
	published_at_raw = '13/02/2016; rflores; metadata 2016-02-13T05:14:52-04:30',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article body and metadata visibly inspected',
	source_category = 'media_report', evidence_purpose = 'timeline',
	confidence_level = 'medium',
	supported_claims = '["reporta que @LuisChataing había sido comprometida", "identifica @ChataingSupremo como cuenta temporal mientras Chataing recuperaba la original", "reproduce la biografía temporal y reporta su rápida acumulación de seguidores"]'::jsonb,
	traceability = '["Contemporary media report", "Temporary-account identity independently confirmed by a live exact X post"]'::jsonb,
	uncertainty_explanation = 'La nota se publicó después de la recuperación visible de @LuisChataing y usa presente; sirve como relato de la cuenta temporal, no como reloj exacto del estado operativo.',
	relevance_explanation = 'Evidencia secundaria para la respuesta temporal y la pérdida de control reportada.',
	updated_at = transaction_timestamp()
WHERE id = 'ycOJW_0TWxENAhvQZoKaU';

UPDATE incident_evidence_sources
SET title = 'Hackearon la cuenta de Twitter de Luis Chataing (+Tuits)',
	publisher_name = '2001 Online / 2001.com.ve', published_at = DATE '2016-02-10',
	published_at_raw = 'La página actual muestra miércoles 10 febrero 2016, 07:30 pm; el cuerpo dice “la noche de este jueves” y Espacio Público la cita como 12 febrero: conflicto no resuelto',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live browser metadata and indexed article body inspected',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low',
	supported_claims = '["reporta que la cuenta de Twitter de Luis Chataing fue tomada", "el texto conservado describe la noche de un jueves, coherente con el 11 de febrero, pese a la fecha visible incompatible"]'::jsonb,
	traceability = '["Live article metadata", "Article body recovered by indexed page parser", "Publication-date conflict preserved verbatim"]'::jsonb,
	uncertainty_explanation = 'La fecha visible de miércoles 10 es incompatible con “este jueves”, con el resto de la evidencia y con la fecha 12 citada por Espacio Público. El cuerpo actualmente visible es incompleto y no aporta prueba técnica.',
	relevance_explanation = 'Se conserva como reporte contemporáneo limitado, con su conflicto cronológico explícito.',
	updated_at = transaction_timestamp()
WHERE id = 'zFqU0Bf9lDMoeg9XPBbUz';

UPDATE incident_evidence_sources
SET title = 'Hackeada cuenta en Twitter de Luis Chataing',
	publisher_name = 'El Carabobeño', published_at = DATE '2016-02-12',
	published_at_raw = '12 febrero 2016, 11:17 UTC; Redacción Web / Enmillyn Araujo; modified 12:06 UTC; con información de Globovisión',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article body, byline and metadata visibly inspected in T3 browser',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["reporta la toma de @LuisChataing y reproduce la confirmación atribuida a Instagram", "describe mensajes críticos y subidos de tono publicados por quien usurpó la cuenta", "identifica @ChataingSupremo como la nueva cuenta reportada por seguidores"]'::jsonb,
	traceability = '["Contemporary local-media report", "Credits Globovisión", "Live link to @ChataingSupremo profile but not to the original incident statuses"]'::jsonb,
	uncertainty_explanation = 'Es una síntesis secundaria y no conserva la publicación original de Instagram, método, autor o prueba de extracción de conversaciones.',
	relevance_explanation = 'Corroboración contemporánea del control no autorizado, confirmación atribuida y cuenta temporal.',
	updated_at = transaction_timestamp()
WHERE id = 'Act8fOXJMYthrrKlxgXpq';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-luis-chataing-redesayuda-2016',
	'lBwyzh4PJw43goq0TcTXq', 5,
	'https://www.redesayuda.org/wp-content/uploads/2016/12/Informe_Publico_Redes_Ayuda_2016.pdf',
	'Informe Público: Situación de los Derechos Humanos en el entorno digital en Venezuela 2016 — Luis Chataing',
	'Redes Ayuda', DATE '2016-12-08',
	'Informe anual 2016; metadatos internos del PDF: creado/modificado 2016-12-08T11:31:01-04:00',
	transaction_timestamp(), '2026-08-30 UTC: live 43-page PDF opened; Luis Chataing section on PDF pages 31–32 inspected; downloaded SHA-256 d0c0093254f0041cfd061de2b1542f6ae9aa758c61fad9265db5513bffb62219',
	'public_record', 'corroborating', 'medium',
	'["documenta por separado la toma de Twitter el 11 de febrero y la de Instagram el 14 de febrero de 2016", "reporta publicaciones ofensivas contra dirigentes opositores desde la cuenta de Twitter", "afirma que Chataing recuperó la cuenta, sin aportar registros técnicos"]'::jsonb,
	'["Venezuelan digital-rights NGO annual report", "Incident-specific section on PDF pages 31–32", "Internally created 8 December 2016"]'::jsonb,
	'Es una reconstrucción posterior y de incidencia en derechos humanos, no un informe forense. Mezcla contexto político y otros episodios, por lo que no prueba vector, autoría ni autenticidad de las conversaciones.',
	'Corroboración institucional posterior que separa correctamente Twitter e Instagram y confirma la recuperación reportada.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-luis-chataing-temp-x-698095950598926336',
	'lBwyzh4PJw43goq0TcTXq', 7,
	'https://x.com/ChataingSupremo/status/698095950598926336',
	'Nada, ni nadie nos detendrá!', 'Luis Chataing (@ChataingSupremo)', DATE '2016-02-12',
	'Visible: 6:16 AM · Feb 12, 2016 (browser locale UTC-04:30); snowflake 2016-02-12T10:46:59.275Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3 collaborative browser; account, text and displayed time inspected',
	'social_media', 'timeline', 'high',
	'["confirma que la cuenta temporal @ChataingSupremo publicó el 12 de febrero de 2016", "el texto visible dice “Nada, ni nadie nos detendrá!”"]'::jsonb,
	'["Exact live X status 698095950598926336", "Visible account, text and time", "Snowflake timestamp cross-check"]'::jsonb,
	'El texto visible no explica por sí solo la toma de @LuisChataing ni muestra la biografía temporal reportada por la prensa.',
	'Prueba primaria de la existencia y actividad contemporánea de la cuenta temporal.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-luis-chataing-recovery-x-698299471181058049',
	'lBwyzh4PJw43goq0TcTXq', 8,
	'https://x.com/LuisChataing/status/698299471181058049',
	'ESTOY DE VUELTA! CUENTA RECUPERADA!', 'Luis Chataing (@LuisChataing)', DATE '2016-02-12',
	'Visible: 7:45 PM · Feb 12, 2016 (browser locale UTC-04:30); snowflake 2016-02-13T00:15:42.363Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3 collaborative browser; account, text and displayed time inspected',
	'social_media', 'primary', 'high',
	'["Luis Chataing anunció desde @LuisChataing que la cuenta había sido recuperada", "fecha local visible 12 de febrero de 2016", "agradeció el apoyo recibido"]'::jsonb,
	'["Exact live X status 698299471181058049", "Visible account, text and time", "Snowflake timestamp cross-check"]'::jsonb,
	'Confirma directamente la recuperación y, por implicación, una pérdida de control previa; no identifica método, intruso ni autenticidad de contenido publicado durante la toma.',
	'Declaración primaria de la víctima actualmente visible y fuente más fuerte para el cierre del incidente.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Compromiso de la cuenta de Twitter de Luis Chataing y publicación de mensajes no autorizados',
	description = 'El 11 de febrero de 2016, según la confirmación de Luis Chataing reproducida por fuentes contemporáneas y varios reportes coincidentes, la cuenta @LuisChataing quedó bajo control no autorizado y fue utilizada para publicar mensajes políticos y textos presentados como conversaciones privadas de WhatsApp con Henrique Capriles, Lilian Tintori y Patricia de Ceballos, además de referencias a Empresas Polar. No se verificaron la autenticidad ni el origen de esas conversaciones, el método de acceso o la identidad del intruso. Chataing utilizó temporalmente @ChataingSupremo y el 12 de febrero anunció desde @LuisChataing, en una publicación aún visible, que había recuperado la cuenta. La posterior toma de su Instagram, fechada el 14 de febrero por Redes Ayuda, es un evento distinto y queda fuera de este registro.',
	updated_at = transaction_timestamp()
WHERE id = 'lBwyzh4PJw43goq0TcTXq';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2016-02-11',
	publicly_reported_at = DATE '2016-02-11', attacker_claimed_at = NULL,
	official_statement_date = DATE '2016-02-11',
	primary_timeline_date = DATE '2016-02-11',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'lBwyzh4PJw43goq0TcTXq';

UPDATE incident_classifications
SET confidence_level = 'high',
	rationale = 'La confirmación de recuperación de la propia cuenta y múltiples reportes contemporáneos respaldan una toma de control de red social. No se conoce el vector ni se verificó la autenticidad de las supuestas conversaciones.',
	source_id = 'audit-src-luis-chataing-recovery-x-698299471181058049',
	updated_at = transaction_timestamp()
WHERE id = '42ca8ef1-1bcc-40df-85ba-1c2af539bf6c';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Toma de control de @LuisChataing; ninguna fuente pública identifica phishing, robo de credenciales, SIM swap, malware u otro método de acceso inicial.',
	confidence_level = 'unknown',
	source_id = 'audit-src-luis-chataing-recovery-x-698299471181058049',
	updated_at = transaction_timestamp()
WHERE id = 'c898a26b-72bc-4d0e-ab20-9f3d739aa059';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["cuenta de Twitter @LuisChataing"]'::jsonb,
	exposed_data_types = '["supuestas conversaciones privadas de WhatsApp cuya autenticidad y origen no fueron verificados"]'::jsonb,
	impact_description = 'Hubo pérdida temporal de control de @LuisChataing, publicación de mensajes no autorizados y uso indebido de identidad. Las fuentes describieron supuestas conversaciones de WhatsApp, pero no establecen que fueran auténticas o extraídas de un sistema comprometido. La cuenta fue recuperada el 12 de febrero.',
	service_disrupted = true, confidentiality_impacted = NULL,
	integrity_impacted = true, availability_impacted = true,
	data_impacted = NULL, people_impacted = true, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'lBwyzh4PJw43goq0TcTXq';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'degraded_non_critical',
	information_impact = 'suspected', recoverability = 'regular',
	affected_scope = 'single_user', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Toma temporal de una cuenta pública individual con publicación no autorizada; recuperación visible al día siguiente y sin evidencia de compromiso más amplio, datos auténticos extraídos, servicio crítico o pérdida económica.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'lBwyzh4PJw43goq0TcTXq';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-02-11', event_type = 'compromise',
	description = 'Fuentes contemporáneas reportan que @LuisChataing quedó bajo control no autorizado y publicó mensajes políticos y supuestas conversaciones de WhatsApp no verificadas.',
	updated_at = transaction_timestamp()
WHERE id = 'otsckFPy7I8PDR7Zce1fs';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-02-11', event_type = 'disclosure',
	description = 'Chataing confirmó la pérdida de control mediante una imagen publicada en Instagram, según varias fuentes contemporáneas; el artefacto original no se recuperó.',
	updated_at = transaction_timestamp()
WHERE id = 'nIjz6nALJsHH-lDAsGJP6';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-02-12', event_type = 'remediation',
	description = 'Chataing utilizó @ChataingSupremo como cuenta temporal mientras recuperaba @LuisChataing; una publicación exacta de la cuenta temporal continúa visible.',
	updated_at = transaction_timestamp()
WHERE id = '7O9_Mj-9iZfWtdlJyBBJ-';

INSERT INTO incident_chronology_events (
	id, incident_id, sequence, occurred_at, event_date_raw, event_type,
	description, created_at, updated_at
)
VALUES (
	'audit-event-luis-chataing-twitter-recovery-2016-02-12',
	'lBwyzh4PJw43goq0TcTXq', 4, DATE '2016-02-12',
	'Visible 7:45 PM Feb 12, 2016 (browser locale UTC-04:30); 2016-02-13T00:15:42.363Z by snowflake',
	'remediation',
	'Luis Chataing anunció desde @LuisChataing que la cuenta había sido recuperada.',
	transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://x.com/LuisChataing/status/698299471181058049',
	missing_evidence_items = '["publicación original de Instagram que confirmó la pérdida de control", "registros de acceso o recuperación de Twitter", "método de acceso inicial", "identidad del intruso", "prueba de autenticidad y origen de las supuestas conversaciones de WhatsApp"]'::jsonb,
	conflicting_evidence_items = '["2001 Online muestra 10 de febrero, pero su cuerpo dice jueves; Espacio Público cita la nota como 12 de febrero y las demás fuentes sitúan el incidente el 11.", "Las fuentes califican las conversaciones como presuntas o ficticias; no se puede tratarlas como datos auténticos extraídos."]'::jsonb,
	analyst_notes = '["Las cinco fuentes almacenadas y las tres fuentes añadidas se inspeccionaron individualmente.", "Espacio Público es un informe de ONG que reproduce una declaración atribuida a la víctima; no es por sí mismo una declaración oficial primaria.", "Los estados X 697952332147924992, 697949147245252609, 697931991484731393 y 697932404015534081 se abrieron individualmente en navegador y hoy muestran que la página no existe; sus contenidos solo quedan reflejados en reportes/capturas contemporáneos.", "El estado exacto 698095950598926336 de @ChataingSupremo está visible y confirma la actividad de la cuenta temporal, pero su texto no explica el incidente.", "El estado exacto 698299471181058049 de @LuisChataing está visible y confirma directamente la recuperación.", "Redes Ayuda distingue este compromiso de Twitter del posterior compromiso de Instagram del 14 de febrero; no deben fusionarse.", "No existe otro registro Chataing ni URL de evidencia duplicada en el inventario de 360 incidentes."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_015_luis_chataing',
	updated_at = transaction_timestamp()
WHERE incident_id = 'lBwyzh4PJw43goq0TcTXq';

DELETE FROM record_translations
WHERE record_id IN (
	'lBwyzh4PJw43goq0TcTXq',
	'pkVPb5NV0RazU_5moWdbC', '2ehB3jN1zPIoAYL850Eo3',
	'ycOJW_0TWxENAhvQZoKaU', 'zFqU0Bf9lDMoeg9XPBbUz',
	'Act8fOXJMYthrrKlxgXpq', 'otsckFPy7I8PDR7Zce1fs',
	'nIjz6nALJsHH-lDAsGJP6', '7O9_Mj-9iZfWtdlJyBBJ-',
	'42ca8ef1-1bcc-40df-85ba-1c2af539bf6c',
	'c898a26b-72bc-4d0e-ab20-9f3d739aa059'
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
		RAISE EXCEPTION 'batch-008 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
