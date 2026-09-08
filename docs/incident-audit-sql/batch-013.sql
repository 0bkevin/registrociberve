\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'q7O1j6KMokMLjwB3XxfFi') <> 1 THEN
		RAISE EXCEPTION 'batch-013 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'q7O1j6KMokMLjwB3XxfFi') <> 3 THEN
		RAISE EXCEPTION 'batch-013 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'q7O1j6KMokMLjwB3XxfFi') <> 3 THEN
		RAISE EXCEPTION 'batch-013 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'q7O1j6KMokMLjwB3XxfFi',
		'BNpvjh67jxfIznYZ1Z_W8', 'y99VaJ3MfFLcKX41K6Xdz',
		'BpTjIOX9DGhe3v-OOVL6G',
		'c5075483-af63-4850-95f1-419fb19afd81',
		'18a7ccba-a7cf-4fdb-9de2-8d71321bea12',
		'v57A-8kYNTMyTwV1AA_8T', 'sR6ul9npG5iQ5ziy5iTfD',
		'WlhKchTE3vdJe4as0Rn_Y'
	)) <> 26 THEN
		RAISE EXCEPTION 'batch-013 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET published_at = DATE '2017-05-03',
	published_at_raw = 'Cronología publicada 3 mayo 2017 y modificada 29 noviembre 2018; entrada rotulada 30/06/2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva, metadatos y entrada exacta de Analítica inspeccionados',
	source_category = 'public_record', evidence_purpose = 'context',
	confidence_level = 'medium',
	supported_claims = '["la cronología de Espacio Público registra la toma de @analitica bajo la fecha 30/06/2016", "resume cambios de usuario a @datacaracas y @laboratorijhrva", "reporta recuperación 24 horas después"]'::jsonb,
	traceability = '["Cronología anual de Espacio Público", "La entrada enlaza la nota dedicada y no constituye corroboración independiente", "Metadatos visibles: Andrea Garrido, 3 mayo 2017; modificación 29 noviembre 2018"]'::jsonb,
	uncertainty_explanation = 'La fecha de la entrada contradice la alerta exacta del 29 de junio y la descripción contemporánea de Analítica de que el acceso se perdió el miércoles 29. La cronología deriva de la nota dedicada del mismo editor.',
	relevance_explanation = 'Retener como contexto cronológico y control cruzado del registro anual, con fecha y dependencia editorial explícitas.',
	updated_at = transaction_timestamp()
WHERE id = 'BNpvjh67jxfIznYZ1Z_W8';

UPDATE incident_evidence_sources
SET published_at = DATE '2016-07-13',
	published_at_raw = 'Artículo publicado 13 julio 2016; describe el hecho como ocurrido el 30 de junio y cita dos notas de Analítica del 30 de junio',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva, cuerpo completo, metadatos, imágenes y enlaces fuente inspeccionados',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["reporta la pérdida de control y los cambios sucesivos de usuario de @analitica", "reproduce el anuncio de recuperación aproximadamente 24 horas después con ayuda de Twitter y del equipo de redes", "atribuye al propio medio la versión de que se pretendía vender la cuenta y la presunción sobre un hacker panameño"]'::jsonb,
	traceability = '["Nota de Espacio Público por Harold Álvarez", "Cita las dos páginas contemporáneas de Analítica mediante enlaces goo.gl todavía resolubles", "No es investigación técnica independiente de las afirmaciones de la víctima"]'::jsonb,
	uncertainty_explanation = 'No aporta registros de plataforma, método de acceso ni atribución verificable. La venta de la cuenta y el supuesto hacker de Panamá son versiones reproducidas de Analítica y no corroboradas.',
	relevance_explanation = 'Fuente institucional secundaria útil para la secuencia de usuarios y recuperación, siempre con las afirmaciones técnicas y de atribución calificadas.',
	updated_at = transaction_timestamp()
WHERE id = 'y99VaJ3MfFLcKX41K6Xdz';

UPDATE incident_evidence_sources
SET published_at = DATE '2016-06-30',
	published_at_raw = 'Metadatos archivados: 2016-06-30T11:15:19-04:00 (15:15:19Z)',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: URL actual devuelve 403/Cloudflare; captura Wayback 20230326233028 abierta y cuerpo/metadatos examinados',
	source_category = 'official_statement', evidence_purpose = 'primary',
	confidence_level = 'high',
	supported_claims = '["Analítica informó que el equipo dejó de controlar el usuario y la clave de @analitica y que sus integrantes fueron bloqueados", "documenta cambios a @datacaracas, @laboratorijhrva, @frazestranice, @d7893user y @greeceloveplus", "afirma que se borraron campañas de branding y publicaciones recientes", "incrusta la alerta exacta de Emilio Figueredo del 29 de junio"]'::jsonb,
	traceability = '["Declaración contemporánea de la víctima", "Captura Wayback 20230326233028 inspeccionada", "Metadatos estructurados de Analitica.com", "Status exacto de @efigueredop inspeccionado en navegador"]'::jsonb,
	uncertainty_explanation = 'La página inicial no explica el método de acceso, no identifica responsable y no prueba afectación de sistemas fuera de la cuenta social. Su URL actual está detrás de Cloudflare, por lo que el cuerpo se verificó en Wayback.',
	relevance_explanation = 'Fuente primaria más fuerte para la pérdida de control, modificaciones y borrado de publicaciones.',
	updated_at = transaction_timestamp()
WHERE id = 'BpTjIOX9DGhe3v-OOVL6G';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-analitica-x-2016', 'q7O1j6KMokMLjwB3XxfFi', 4,
	'https://x.com/efigueredop/status/748239987720753152',
	'Alerta de Emilio Figueredo sobre la toma de @analitica',
	'Emilio Figueredo (@efigueredop)', DATE '2016-06-29',
	'Visible en X: 3:41 PM · Jun 29, 2016',
	transaction_timestamp(), '2026-08-30 UTC: status exacto abierto en T3 Preview; cuenta, texto y fecha visibles y comprobados en el DOM',
	'social_media', 'primary', 'high',
	'["Emilio Figueredo publicó que el Twitter de Analítica había sido hackeado", "pidió denunciar la cuenta públicamente el 29 de junio de 2016"]'::jsonb,
	'["Status ID exacto 748239987720753152", "Publicación visible en navegador, no inferida de HTTP", "El mismo status está incrustado en la declaración contemporánea de Analítica"]'::jsonb,
	'La alerta prueba conocimiento público y pérdida de control reportada, pero no identifica método, responsable, alcance técnico ni momento exacto de inicio.',
	'Fuente primaria para la fecha de divulgación y el aviso contemporáneo de la toma.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-analitica-recovery-2016', 'q7O1j6KMokMLjwB3XxfFi', 5,
	'https://www.analitica.com/actualidad/actualidad-nacional/analitica-recupera-su-cuenta-de-twitter/',
	'Analítica recupera su cuenta de Twitter', 'Analítica.com', DATE '2016-06-30',
	'Página fechada junio 30, 2016; captura Wayback 20160701055422',
	transaction_timestamp(), '2026-08-30 UTC: URL actual devuelve 403/Cloudflare; captura Wayback contemporánea 20160701055422 abierta y cuerpo inspeccionado',
	'official_statement', 'primary', 'high',
	'["Analítica anunció que recuperó @analitica aproximadamente 24 horas después", "atribuye la recuperación a gestiones con Twitter, su equipo de redes y colaboradores", "describe cambios de usuario y ubicación aparente en Grecia", "afirma, sin prueba pública adicional, que Twitter Latinoamérica informó una intención de venta y que se presumía la contratación de un hacker de Panamá"]'::jsonb,
	'["Declaración contemporánea de la víctima", "Captura Wayback 20160701055422 inspeccionada", "Enlace fuente de Espacio Público todavía resuelve a esta página"]'::jsonb,
	'No se publican registros de Twitter, correo, hora exacta de recuperación ni evidencia que corrobore la intención de venta o el supuesto hacker panameño.',
	'Fuente primaria más fuerte para la recuperación reportada y para delimitar qué afirmaciones proceden únicamente de la víctima.',
	'https://web.archive.org/web/20160701055422id_/http://www.analitica.com/actualidad/actualidad-nacional/analitica-recupera-su-cuenta-de-twitter/',
	'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-kienyke-analitica-2016', 'q7O1j6KMokMLjwB3XxfFi', 6,
	'https://www.kienyke.com/noticias/hackean-cuenta-de-twitter-de-analitica',
	'Hackean cuenta de Twitter de Analítica', 'KienyKe', DATE '2016-06-30',
	'Visible: Jue, 30/06/2016 - 10:13',
	transaction_timestamp(), '2026-08-30 UTC: página viva, fecha, editor y cuerpo completo inspeccionados',
	'media_report', 'corroborating', 'medium',
	'["reporta contemporáneamente que Analítica perdió el control de @analitica", "repite el bloqueo del personal, los cambios de usuario y el borrado de publicaciones", "atribuye expresamente la información al portal venezolano"]'::jsonb,
	'["Reporte contemporáneo de KienyKe", "Contenido ampliamente derivado de la declaración inicial de Analítica", "No aporta telemetría ni atribución independiente"]'::jsonb,
	'Es una corroboración editorial contemporánea, pero reproduce sustancialmente el relato de la víctima y no prueba método, actor o recuperación.',
	'Útil como preservación secundaria viva del aviso inicial y su fecha.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Toma temporal de la cuenta de X/Twitter de Analítica.com (junio de 2016)',
	description = 'Entre la tarde del 29 y el 30 de junio de 2016, personas no identificadas tomaron el control de la cuenta @analitica de Analítica.com. El medio informó que su equipo perdió el acceso, que las personas autorizadas fueron bloqueadas, que el usuario cambió sucesivamente a @datacaracas, @laboratorijhrva, @frazestranice, @d7893user y @greeceloveplus, y que se borraron publicaciones recientes y campañas de branding. Emilio Figueredo publicó una alerta desde @efigueredop el 29 de junio. Analítica anunció el 30 de junio que recuperó la cuenta aproximadamente 24 horas después con ayuda de Twitter, su equipo de redes y colaboradores. Espacio Público reprodujo la versión del medio de que se pretendía vender la cuenta y de que se habría contratado a un hacker panameño; esas afirmaciones no están corroboradas y no permiten atribuir el incidente. No hay evidencia pública de acceso a sistemas internos, exfiltración de datos ni caída del sitio web de Analítica.',
	updated_at = transaction_timestamp()
WHERE id = 'q7O1j6KMokMLjwB3XxfFi';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2016-06-29',
	publicly_reported_at = DATE '2016-06-29', attacker_claimed_at = NULL,
	official_statement_date = DATE '2016-06-30',
	primary_timeline_date = DATE '2016-06-29',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'q7O1j6KMokMLjwB3XxfFi';

UPDATE incident_classifications
SET confidence_level = 'high',
	rationale = 'La declaración contemporánea de Analítica, la alerta exacta de Emilio Figueredo y la posterior recuperación documentan la pérdida temporal de control de @analitica, cambios de usuario y borrado de publicaciones. No existe evidencia de compromiso de otros sistemas.',
	source_id = 'BpTjIOX9DGhe3v-OOVL6G', updated_at = transaction_timestamp()
WHERE id = 'c5075483-af63-4850-95f1-419fb19afd81';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Las fuentes respaldan una toma de la cuenta, pero no identifican phishing, reutilización de credenciales, recuperación abusiva, SIM swap ni otro método de acceso inicial.',
	confidence_level = 'unknown', source_id = 'BpTjIOX9DGhe3v-OOVL6G',
	updated_at = transaction_timestamp()
WHERE id = '18a7ccba-a7cf-4fdb-9de2-8d71321bea12';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["cuenta de X/Twitter @analitica"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Analítica perdió el control funcional de @analitica durante aproximadamente 24 horas. Se cambiaron nombres de usuario, se bloqueó al equipo autorizado y se borraron publicaciones/campañas. El impacto comprobable se limita a integridad, contenido y disponibilidad del canal social; no hay evidencia pública de exfiltración, acceso a sistemas internos, caída del sitio web o afectación de otros servicios.',
	service_disrupted = true, estimated_downtime_hours = 24,
	confidentiality_impacted = NULL, integrity_impacted = true,
	availability_impacted = true, data_impacted = true,
	people_impacted = true, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'q7O1j6KMokMLjwB3XxfFi';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss', recoverability = 'regular',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Toma temporal de un canal social de un medio durante aproximadamente 24 horas, con bloqueo del equipo, cambios de usuario y borrado de publicaciones. No se documentó acceso a sistemas internos, filtración de datos, caída del sitio web ni impacto en servicios críticos.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'q7O1j6KMokMLjwB3XxfFi';

UPDATE incident_chronology_events
SET sequence = -sequence, updated_at = transaction_timestamp()
WHERE incident_id = 'q7O1j6KMokMLjwB3XxfFi';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2016-06-29',
	event_date_raw = 'Analítica describe la tarde del miércoles 29; status exacto @efigueredop visible el 29 junio; Espacio Público rotula 30 junio',
	event_type = 'compromise',
	description = 'El equipo de Analítica perdió el control de @analitica; las personas autorizadas fueron bloqueadas, el usuario cambió varias veces y se borraron publicaciones.',
	updated_at = transaction_timestamp()
WHERE id = 'v57A-8kYNTMyTwV1AA_8T';

UPDATE incident_chronology_events
SET sequence = 2, occurred_at = DATE '2016-06-29',
	event_date_raw = 'Status exacto 748239987720753152: 3:41 PM · Jun 29, 2016; página de Analítica publicada 30 junio',
	event_type = 'disclosure',
	description = 'Emilio Figueredo alertó públicamente desde @efigueredop que la cuenta de Analítica había sido tomada y pidió denunciarla; Analítica publicó su declaración inicial al día siguiente.',
	updated_at = transaction_timestamp()
WHERE id = 'WlhKchTE3vdJe4as0Rn_Y';

UPDATE incident_chronology_events
SET sequence = 3, occurred_at = DATE '2016-06-30',
	event_date_raw = 'Duración aproximada de 24 horas reportada por Analítica; sin hora exacta de recuperación',
	event_type = 'remediation',
	description = 'Analítica anunció que recuperó @analitica aproximadamente 24 horas después mediante gestiones con Twitter, su equipo de redes y colaboradores.',
	updated_at = transaction_timestamp()
WHERE id = 'sR6ul9npG5iQ5ziy5iTfD';

UPDATE incident_attackers
SET attribution_confidence = 'unknown',
	attribution_basis = NULL,
	observed_summary = 'No hay atribución verificable. La versión reproducida sobre un hacker panameño es una presunción de la víctima sin corroboración pública.',
	claim_source_id = NULL, updated_at = transaction_timestamp()
WHERE incident_id = 'q7O1j6KMokMLjwB3XxfFi';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://www.analitica.com/actualidad/actualidad-nacional/cuenta-de-twitter-de-analitica-fue-hackeada/',
	missing_evidence_items = '["registros de X/Twitter y método de acceso inicial", "hora exacta de compromiso y recuperación", "copia verificable del supuesto correo sobre intención de venta", "evidencia de la presunta contratación de un hacker panameño", "confirmación técnica del alcance fuera de la cuenta social"]'::jsonb,
	conflicting_evidence_items = '["Espacio Público rotula el incidente como 30 de junio, mientras la alerta exacta del 29 de junio y el relato contemporáneo de Analítica sitúan la pérdida de acceso en la tarde del miércoles 29"]'::jsonb,
	analyst_notes = '["Las tres fuentes almacenadas y las tres fuentes añadidas fueron inspeccionadas y documentadas por separado.", "La cronología anual deriva de la nota dedicada de Espacio Público y no es corroboración independiente.", "La página inicial de Analítica está bloqueada actualmente por Cloudflare; se verificó la captura Wayback 20230326233028 y sus metadatos.", "La página de recuperación de Analítica está bloqueada actualmente por Cloudflare; se verificó la captura Wayback contemporánea 20160701055422.", "El status exacto de @efigueredop 748239987720753152 fue abierto en T3 Preview: cuenta, texto y fecha del 29 de junio fueron visibles; no se usó curl como prueba.", "KienyKe conserva un reporte contemporáneo vivo, pero reproduce sustancialmente el aviso de la víctima.", "No existe otro incidente de Analítica.com ni coincidencia de título/fecha/usuario en el inventario de 360 registros."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_019_analitica',
	updated_at = transaction_timestamp()
WHERE incident_id = 'q7O1j6KMokMLjwB3XxfFi';

DELETE FROM record_translations
WHERE record_id IN (
	'q7O1j6KMokMLjwB3XxfFi',
	'BNpvjh67jxfIznYZ1Z_W8', 'y99VaJ3MfFLcKX41K6Xdz',
	'BpTjIOX9DGhe3v-OOVL6G',
	'c5075483-af63-4850-95f1-419fb19afd81',
	'18a7ccba-a7cf-4fdb-9de2-8d71321bea12',
	'v57A-8kYNTMyTwV1AA_8T', 'sR6ul9npG5iQ5ziy5iTfD',
	'WlhKchTE3vdJe4as0Rn_Y'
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
		RAISE EXCEPTION 'batch-013 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
