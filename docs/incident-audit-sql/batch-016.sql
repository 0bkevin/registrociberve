\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14') <> 1 THEN
		RAISE EXCEPTION 'batch-016 FUNVISIS evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'kapustkiy-gdc-data-breach-2017-01-14') <> 2 THEN
		RAISE EXCEPTION 'batch-016 GDC evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'kapustkiy-gdc-data-breach-2017-01-14') <> 1 THEN
		RAISE EXCEPTION 'batch-016 GDC chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'kapustkiy-gdc-data-breach-2017-01-14',
		'audit-src-kapustkiy-gdc-data-breach-2017-01-14-1',
		'audit-src-kapustkiy-gdc-data-breach-2017-01-14-2',
		'b528e5c8-f90e-4b3f-acd3-8a93a5485505',
		'b8e01041-4045-48e3-bd17-96a59a0fcc81',
		'audit-event-kapustkiy-gdc-data-breach-2017-01-14-1'
	)) <> 26 THEN
		RAISE EXCEPTION 'batch-016 GDC translation precondition failed';
	END IF;
END $$;

-- Supplemental root correction for row 21 after the GDC source trail revealed
-- the shared, contemporaneously archived Pastebin artifact.
INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES (
	'audit-src-funvisis-kapustkiy-paste-2017',
	'kapustkiy-funvisis-estudiosydesastres-2017-01-14', 2,
	'https://pastebin.com/ud0pewGL',
	'Two Government of Venezuela - Hacked', 'Kapustkiy on Pastebin', DATE '2017-01-11',
	'Visible in capture: Kapustkiy, Jan 11th, 2017 (edited); Wayback capture 20170115222028',
	transaction_timestamp(), '2026-08-31 UTC: current Pastebin returns 404; contemporaneous Wayback capture opened and target sections/content inspected without redistributing personal data',
	'threat_actor_claim', 'primary', 'medium',
	'["the archived paste contains a section labeled Target: www.estudiosydesastres.gob.ve", "that section visibly contains claimed names/contact details, usernames and plaintext or hash-like password values", "the same paste labels GDC separately with an LFI path and SNV separately with a larger claimed data set"]'::jsonb,
	'["Exact Pastebin ID ud0pewGL linked by the contemporaneous Security Affairs article", "Wayback capture 20170115222028 preserves the page title, author Kapustkiy, 11 January date and target labels", "Sensitive row values were not copied into the registry or report"]'::jsonb,
	'An actor-controlled paste can be fabricated or misattributed. No server log, official response or independent forensic record authenticates that the published values originated from Estudios y Desastres, and the archive shows an edited paste.',
	'Direct claimed artifact that corrects the prior absence-of-artifact finding and strengthens the target/domain/data claim while preserving provenance uncertainty.',
	'https://web.archive.org/web/20170115222028id_/http://pastebin.com:80/ud0pewGL',
	'en', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Kapustkiy publicó datos que atribuyó al portal estudiosydesastres.gob.ve (enero de 2017)',
	description = 'Un Pastebin de Kapustkiy fechado el 11 de enero de 2017 y preservado por Wayback contiene una sección rotulada como objetivo www.estudiosydesastres.gob.ve y muestra aparentes nombres, datos de contacto, usuarios y valores de contraseña en texto o con formato de hash. El mismo artefacto separa secciones para GDC y SNV. El 14 de enero, Softpedia informó el reclamo con la grafía errónea estudiosydesatres.gob.ve, dijo que Kapustkiy había usado LFI contra uno de tres sitios y SQLi contra otros dos, y describió un volcado con nombres, correos, teléfonos y hashes sin asignarlo claramente por dominio. La grafía correcta y direcciones @funvisis.gob.ve presentes en el artefacto respaldan la asociación probable con el portal Estudios y Desastres de FUNVISIS. El contenido publicado es evidencia directa del reclamo y de la exposición pública, pero no hay registros del servidor, respuesta oficial o peritaje independiente que autentiquen su procedencia o confirmen la intrusión.',
	updated_at = transaction_timestamp()
WHERE id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

UPDATE incident_date_summaries
SET probable_start_date = NULL, publicly_reported_at = DATE '2017-01-11',
	attacker_claimed_at = DATE '2017-01-11', official_statement_date = NULL,
	primary_timeline_date = DATE '2017-01-11',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

UPDATE incident_classifications
SET category = 'information_content_security', subcategory = 'leak_of_confidential_information',
	confidence_level = 'medium',
	rationale = 'El Pastebin contemporáneamente archivado contiene una sección target-specific para estudiosydesastres.gob.ve con aparentes datos de contacto, usuarios y contraseñas/valores hash. Se confirma la existencia del reclamo y su publicación, pero no la procedencia del servidor mediante forenses independientes.',
	source_id = 'audit-src-funvisis-kapustkiy-paste-2017', updated_at = transaction_timestamp()
WHERE id = '31ef2553-d0f4-484f-a9b9-f1800a836705';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'Kapustkiy dijo haber usado LFI contra GDC y SQLi contra los otros sitios del artefacto; la sección de Estudios y Desastres se presenta como uno de esos objetivos SQLi. No hay logs públicos que confirmen la explotación.',
	confidence_level = 'medium', source_id = 'audit-src-funvisis-kapustkiy-paste-2017',
	updated_at = transaction_timestamp()
WHERE id = '8fc21148-04dd-4595-ad92-700b534c5e12';

UPDATE incident_impacts
SET exfiltration_claimed = true, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = false,
	contains_personal_data = true, contains_credentials = true,
	affected_system_types = '["sitio web público estudiosydesastres.gob.ve", "base de datos atribuida al portal"]'::jsonb,
	exposed_data_types = '["nombres y datos de contacto atribuidos", "direcciones de correo atribuidas", "nombres de usuario atribuidos", "contraseñas en texto o valores con formato hash atribuidos"]'::jsonb,
	impact_description = 'La captura preserva una publicación pública con datos que el actor atribuyó a estudiosydesastres.gob.ve. El contenido incluye datos personales/contacto y credenciales aparentes; no se reproducen valores individuales. La exposición del artefacto es verificable, pero su procedencia del servidor y la intrusión subyacente no están confirmadas de forma independiente.',
	service_disrupted = false, estimated_downtime_hours = NULL,
	confidentiality_impacted = NULL, integrity_impacted = NULL,
	availability_impacted = false, data_impacted = NULL,
	people_impacted = true, systems_impacted = true,
	money_impacted = false, service_availability_impacted = false,
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'none',
	information_impact = 'credentials', recoverability = 'unknown',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'El actor publicó un artefacto target-specific con aparentes datos personales y credenciales del portal; su exposición pública es verificable, pero su autenticidad/procedencia y el acceso técnico no cuentan con confirmación independiente. No se reportó indisponibilidad del servicio.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-01-11',
	event_date_raw = 'Pastebin visible en Wayback: Jan 11th, 2017 (edited); Softpedia publicó el 14 de enero',
	event_type = 'claim',
	description = 'Kapustkiy publicó un Pastebin con una sección que atribuyó a estudiosydesastres.gob.ve y que contiene aparentes datos personales/contacto y credenciales.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1';

UPDATE incident_attackers
SET incident_role = 'claimed_actor', attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	observed_summary = 'El Pastebin archivado bajo la cuenta Kapustkiy y la declaración directa recogida por Softpedia sostienen la autoría del reclamo público; no autentican forensemente la intrusión ni la procedencia de los datos.',
	claim_source_id = 'audit-src-funvisis-kapustkiy-paste-2017',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

UPDATE incident_verifications
SET strongest_source_url = 'https://web.archive.org/web/20170115222028id_/http://pastebin.com:80/ud0pewGL',
	missing_evidence_items = '["registros del servidor y confirmación forense de SQLi", "respuesta oficial de FUNVISIS o del administrador", "autenticación independiente de la procedencia de los datos", "fecha técnica de acceso y alcance completo", "estado de remediación y notificación a afectados"]'::jsonb,
	conflicting_evidence_items = '["Softpedia escribió estudiosydesatres.gob.ve y no asignó claramente cada parte del volcado; el Pastebin archivado rotula estudiosydesastres.gob.ve", "el actor presentó LFI para GDC y SQLi para otros objetivos, pero no publicó logs de explotación para este portal"]'::jsonb,
	analyst_notes = '["La conclusión de Batch 15 sobre ausencia de artefacto queda expresamente superada por este hallazgo cruzado durante la revisión individual de GDC.", "El Pastebin exacto ud0pewGL devuelve 404 actualmente; la captura Wayback 20170115222028 fue abierta y examinada.", "La captura muestra título, autor Kapustkiy, fecha 11 enero, etiqueta target-specific y datos sensibles aparentes; no se copiaron valores individuales.", "La fuente Softpedia permanece separadamente documentada y viva; su resumen agregado es menos preciso que el artefacto por dominio.", "No hay status X/Twitter adjunto o necesario para sostener este hallazgo.", "GDC y SNV/SUNAVAL son secciones/objetivos distintos del mismo artefacto y no duplican este incidente de FUNVISIS."]'::jsonb,
	review_recommendation = 'retain_with_corrections', verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_021_funvisis;supplement:batch016-cross-source',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

-- Row 22: GDC adjudication.
UPDATE incident_evidence_sources
SET title = '@Kapustkiy is back and hacked the Government of Venezuela',
	published_at_raw = 'Metadata: 2017-01-14T08:08:58+00:00',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, metadatos, cuerpo completo, cita del actor, URL LFI y enlace Pastebin inspeccionados',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium', language = 'en',
	supported_claims = '["Security Affairs reportó que Kapustkiy atribuyó a www.gdc.gob.ve una vulnerabilidad LFI", "publicó la ruta exacta que pretendía leer /etc/passwd", "enlazó el Pastebin ud0pewGL y reprodujo la motivación política declarada por el actor", "la cifra de unos 800 usuarios y 52 cuentas corresponde expresamente a los otros dos sitios, no a GDC"]'::jsonb,
	traceability = '["Artículo de Pierluigi Paganini publicado 14 enero 2017", "Cita directa de Kapustkiy y enlace exacto al actor-controlled Pastebin", "El Pastebin actual está eliminado, pero existe una captura Wayback contemporánea"]'::jsonb,
	uncertainty_explanation = 'Security Affairs no publicó logs del servidor ni obtuvo confirmación oficial. La presencia de un URL traversal y una salida en Pastebin es evidencia del reclamo, no prueba forense independiente de que la respuesta proviniera de GDC.',
	relevance_explanation = 'Fuente contemporánea que conecta el dominio, el reclamo LFI, el artefacto y la declaración de Kapustkiy.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-kapustkiy-gdc-data-breach-2017-01-14-1';

UPDATE incident_evidence_sources
SET title = '1-15 January 2017 Cyber Attacks Timeline',
	published_at_raw = 'Página publicada 30 enero 2017; entrada fechada 14/01/2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, entrada exacta GDC y tabla maestra inspeccionadas',
	source_category = 'security_research', evidence_purpose = 'corroborating',
	confidence_level = 'low', language = 'en',
	supported_claims = '["registra el 14 de enero a Kapustkiy y gdc.gob.ve", "resume el evento como LFI/SQLi y un volcado de aproximadamente 900 registros en Pastebin"]'::jsonb,
	traceability = '["Cronología curada por Hackmageddon", "La entrada enlaza Security Affairs como fuente", "No es corroboración técnica independiente"]'::jsonb,
	uncertainty_explanation = 'La cifra aproximada de 900 combina los conjuntos atribuidos a otros objetivos del Pastebin; GDC solo aparece con una salida /etc/passwd. La etiqueta LFI/SQLi es agregada y deriva de Security Affairs.',
	relevance_explanation = 'Retener como corroboración cronológica/índice, con dependencia y agregación explícitas.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-kapustkiy-gdc-data-breach-2017-01-14-2';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES (
	'audit-src-gdc-kapustkiy-paste-2017', 'kapustkiy-gdc-data-breach-2017-01-14', 3,
	'https://pastebin.com/ud0pewGL',
	'Two Government of Venezuela - Hacked', 'Kapustkiy on Pastebin', DATE '2017-01-11',
	'Visible in capture: Kapustkiy, Jan 11th, 2017 (edited); Wayback capture 20170115222028',
	transaction_timestamp(), '2026-08-31 UTC: current page returns Pastebin 404; contemporaneous Wayback page, target label, LFI path and claimed /etc/passwd output inspected',
	'threat_actor_claim', 'primary', 'medium',
	'["labels Target: www.gdc.gob.ve", "publishes an LFI traversal URL aimed at /etc/passwd", "shows output formatted as a Unix /etc/passwd file with system and local account names", "contains the Kapustkiy/New World Hackers political manifesto"]'::jsonb,
	'["Exact Pastebin ID ud0pewGL linked by Security Affairs", "Wayback capture 20170115222028 preserves the actor page from four days after its visible date", "Other target sections were kept separate and no sensitive values were copied to the registry"]'::jsonb,
	'La publicación es controlada por el actor, estaba editada y puede contener contenido fabricado. No hay registro del servidor, solicitud/respuesta archivada ni confirmación oficial que autentique la procedencia de la salida.',
	'Fuente primaria del reclamo y mejor artefacto para el objetivo/ruta/contenido atribuido a GDC, con autenticidad técnica no confirmada.',
	'https://web.archive.org/web/20170115222028id_/http://pastebin.com:80/ud0pewGL',
	'en', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Kapustkiy publicó un presunto /etc/passwd obtenido mediante LFI de gdc.gob.ve (enero de 2017)',
	description = 'Un Pastebin de Kapustkiy fechado el 11 de enero de 2017 y preservado por Wayback rotula www.gdc.gob.ve como objetivo, publica una ruta de inclusión local de archivos dirigida a /etc/passwd y muestra una salida con formato de ese archivo. Security Affairs enlazó el artefacto el 14 de enero y reprodujo la afirmación de Kapustkiy de que encontró la LFI en el portal del Gobierno del Distrito Capital. El mismo Pastebin contiene secciones separadas de otros objetivos; las cifras de cientos de usuarios y cuentas corresponden a esas secciones y no deben atribuirse a GDC. La existencia del reclamo y del artefacto archivado está verificada, pero no hay registros del servidor, solicitud/respuesta independiente, declaración oficial o peritaje que autentiquen que el contenido procedía del servidor de GDC. No se reportó indisponibilidad del portal.',
	updated_at = transaction_timestamp()
WHERE id = 'kapustkiy-gdc-data-breach-2017-01-14';

UPDATE incident_date_summaries
SET probable_start_date = NULL, publicly_reported_at = DATE '2017-01-11',
	attacker_claimed_at = DATE '2017-01-11', official_statement_date = NULL,
	primary_timeline_date = DATE '2017-01-11',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-gdc-data-breach-2017-01-14';

UPDATE incident_classifications
SET category = 'intrusions', subcategory = 'unauthorised_access_to_information_systems',
	confidence_level = 'medium',
	rationale = 'El actor publicó una ruta LFI target-specific y una salida atribuida a /etc/passwd de GDC; la captura contemporánea y Security Affairs preservan el reclamo. Sin logs o confirmación independiente, el acceso permanece claim-qualified y no se clasifica como filtración de cientos de registros.',
	source_id = 'audit-src-gdc-kapustkiy-paste-2017', updated_at = transaction_timestamp()
WHERE id = 'b528e5c8-f90e-4b3f-acd3-8a93a5485505';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'El Pastebin atribuye a gdc.gob.ve una ruta de path traversal/LFI que solicita ../../etc/passwd. La técnica está documentada como reclamo y artefacto, no validada mediante telemetría del servidor.',
	confidence_level = 'medium', source_id = 'audit-src-gdc-kapustkiy-paste-2017',
	updated_at = transaction_timestamp()
WHERE id = 'b8e01041-4045-48e3-bd17-96a59a0fcc81';

UPDATE incident_impacts
SET exfiltration_claimed = true, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = false,
	contains_personal_data = NULL, contains_credentials = false,
	affected_system_types = '["portal web público gdc.gob.ve", "archivo de cuentas del sistema atribuido al servidor web"]'::jsonb,
	exposed_data_types = '["contenido atribuido a /etc/passwd y nombres de cuentas del sistema/locales"]'::jsonb,
	impact_description = 'El artefacto publica una salida atribuida a /etc/passwd de GDC. No contiene hashes de contraseña del sistema y las bases de usuarios/contactos del mismo Pastebin pertenecen a secciones separadas, por lo que no se atribuyen a GDC. La autenticidad/procedencia de la salida no está confirmada de forma independiente y no se reportó interrupción.',
	service_disrupted = false, estimated_downtime_hours = NULL,
	confidentiality_impacted = NULL, integrity_impacted = NULL,
	availability_impacted = false, data_impacted = NULL,
	people_impacted = false, systems_impacted = true,
	money_impacted = false, service_availability_impacted = false,
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-gdc-data-breach-2017-01-14';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'none',
	information_impact = 'suspected', recoverability = 'unknown',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Reclamo LFI target-specific con una salida pública atribuida a /etc/passwd, sin confirmación independiente, datos personales de GDC, credenciales secretas, modificación o indisponibilidad del portal.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-gdc-data-breach-2017-01-14';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2017-01-11',
	event_date_raw = 'Pastebin visible en Wayback: Jan 11th, 2017 (edited)',
	event_type = 'claim',
	description = 'Kapustkiy publicó un Pastebin que rotuló gdc.gob.ve como objetivo y mostró una ruta LFI y salida atribuida a /etc/passwd.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-kapustkiy-gdc-data-breach-2017-01-14-1';

INSERT INTO incident_chronology_events (
	id, incident_id, sequence, occurred_at, event_date_raw, event_type,
	description, created_at, updated_at
)
VALUES (
	'audit-event-kapustkiy-gdc-securityaffairs-2017-01-14',
	'kapustkiy-gdc-data-breach-2017-01-14', 2, DATE '2017-01-14',
	'Security Affairs metadata: 2017-01-14T08:08:58+00:00', 'disclosure',
	'Security Affairs publicó el reclamo, la cita de Kapustkiy, la ruta LFI y el enlace al Pastebin.',
	transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_attackers
SET incident_role = 'claimed_actor', attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	observed_summary = 'El Pastebin atribuido a la cuenta Kapustkiy y la cita directa en Security Affairs sostienen la autoría del reclamo público; no constituyen identidad forense del operador ni autenticación de la intrusión.',
	claim_source_id = 'audit-src-gdc-kapustkiy-paste-2017',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-gdc-data-breach-2017-01-14';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://web.archive.org/web/20170115222028id_/http://pastebin.com:80/ud0pewGL',
	missing_evidence_items = '["registros del servidor y solicitud/respuesta LFI autenticada", "confirmación oficial del Gobierno del Distrito Capital", "peritaje independiente de la procedencia de /etc/passwd", "fecha técnica de acceso y remediación", "evidencia de alcance fuera del archivo publicado"]'::jsonb,
	conflicting_evidence_items = '["Hackmageddon resume aproximadamente 900 registros, pero el artefacto atribuye a GDC solo /etc/passwd y reserva los conjuntos de usuarios para otros objetivos", "la fecha visible del Pastebin es 11 de enero, mientras los reportes secundarios registran el 14 de enero"]'::jsonb,
	analyst_notes = '["Las dos fuentes almacenadas y el Pastebin añadido fueron inspeccionados y documentados separadamente.", "Security Affairs está vivo y enlaza directamente el ID ud0pewGL; es fuente primaria-adjacent del reclamo, no forense.", "Hackmageddon está vivo y deriva de Security Affairs; su cifra y etiqueta técnica agregan secciones distintas.", "Pastebin ud0pewGL devuelve 404 actualmente; la captura Wayback 20170115222028 conserva título, autor, fecha, GDC, ruta LFI y salida atribuida a /etc/passwd.", "El artefacto se inspeccionó sin reproducir valores sensibles; las bases de usuarios de otras secciones no se atribuyeron a GDC.", "No hay fuente X/Twitter adjunta ni status exacto que requiera verificación en navegador.", "FUNVISIS/Estudios y Desastres y SNV/SUNAVAL son objetivos relacionados por el mismo artefacto/campaña, no duplicados del incidente GDC."]'::jsonb,
	review_recommendation = 'retain_with_corrections', verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_022_gdc',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-gdc-data-breach-2017-01-14';

DELETE FROM record_translations
WHERE record_id IN (
	'kapustkiy-gdc-data-breach-2017-01-14',
	'audit-src-kapustkiy-gdc-data-breach-2017-01-14-1',
	'audit-src-kapustkiy-gdc-data-breach-2017-01-14-2',
	'b528e5c8-f90e-4b3f-acd3-8a93a5485505',
	'b8e01041-4045-48e3-bd17-96a59a0fcc81',
	'audit-event-kapustkiy-gdc-data-breach-2017-01-14-1'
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
		RAISE EXCEPTION 'batch-016 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
