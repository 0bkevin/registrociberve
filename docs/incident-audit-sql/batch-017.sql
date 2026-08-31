\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'kapustkiy-sunaval-data-breach-2017-01-14') <> 1 THEN
		RAISE EXCEPTION 'batch-017 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'kapustkiy-sunaval-data-breach-2017-01-14') <> 2 THEN
		RAISE EXCEPTION 'batch-017 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'kapustkiy-sunaval-data-breach-2017-01-14') <> 1 THEN
		RAISE EXCEPTION 'batch-017 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'kapustkiy-sunaval-data-breach-2017-01-14',
		'audit-src-kapustkiy-sunaval-data-breach-2017-01-14-1',
		'audit-src-kapustkiy-sunaval-data-breach-2017-01-14-2',
		'71792a82-2f3d-40d0-92a6-71c4f5ae1d63',
		'9fa8596d-8732-4138-82c9-1ccdadfa798d',
		'audit-event-kapustkiy-sunaval-data-breach-2017-01-14-1'
	)) <> 29 THEN
		RAISE EXCEPTION 'batch-017 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Government of Venezuela Websites Hacked',
	published_at_raw = 'Visible: Jan 14, 2017 18:58 GMT',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva de Softpedia, metadatos y cuerpo completo inspeccionados',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium', language = 'en',
	supported_claims = '["Softpedia informó que Kapustkiy afirmó haber vulnerado snv.gob.ve, estudiosydesatres.gob.ve y sunaval.gob.ve", "el actor dijo que usó LFI en uno de esos tres sitios y SQLi en los otros dos sin asignación por dominio", "Softpedia dijo haber examinado un volcado con aparentes nombres, correos, teléfonos y hashes de contraseñas", "los sitios seguían operativos y no había respuesta oficial"]'::jsonb,
	traceability = '["Artículo de Bogdan Popa basado en una declaración entregada directamente por Kapustkiy", "El resumen de tres dominios no coincide exactamente con las tres secciones del Pastebin ud0pewGL", "No publica el volcado examinado ni asigna los datos/técnica a sunaval.gob.ve"]'::jsonb,
	uncertainty_explanation = 'La nota corrobora el reclamo contra los dos dominios institucionales, pero no permite saber qué datos o técnica corresponden a sunaval.gob.ve. El artefacto archivado sí rotula snv.gob.ve, no sunaval.gob.ve.',
	relevance_explanation = 'Retener como fuente contemporánea del reclamo adicional contra sunaval.gob.ve y como corroboración secundaria del conjunto SNV/SUNAVAL.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-kapustkiy-sunaval-data-breach-2017-01-14-1';

UPDATE incident_evidence_sources
SET published_at = NULL,
	published_at_raw = 'Informe Anual 2015; el PDF no muestra fecha exacta de publicación',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: PDF oficial vivo de 88 páginas descargado, metadatos, portada y referencia exacta www.snv.gob.ve inspeccionados',
	source_category = 'public_record', evidence_purpose = 'context',
	confidence_level = 'high',
	supported_claims = '["la portada identifica a la Superintendencia Nacional de Valores", "la segunda página muestra www.snv.gob.ve como dominio oficial de la institución", "el informe oficial permite normalizar snv.gob.ve bajo SUNAVAL"]'::jsonb,
	traceability = '["Documento oficial de SUNAVAL alojado en sunaval.gob.ve", "Informe Anual 2015, 88 páginas", "No contiene ninguna referencia al incidente de enero de 2017"]'::jsonb,
	uncertainty_explanation = 'El documento es anterior al reclamo y solo prueba la relación institucional del dominio; no corrobora compromiso, datos expuestos, vector o fecha del incidente.',
	relevance_explanation = 'Fuente autoritativa para tratar snv.gob.ve y sunaval.gob.ve como activos de una misma víctima, sin duplicar la entidad.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-kapustkiy-sunaval-data-breach-2017-01-14-2';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES (
	'audit-src-sunaval-kapustkiy-paste-2017',
	'kapustkiy-sunaval-data-breach-2017-01-14', 3,
	'https://pastebin.com/ud0pewGL',
	'Two Government of Venezuela - Hacked', 'Kapustkiy on Pastebin', DATE '2017-01-11',
	'Visible in capture: Kapustkiy, Jan 11th, 2017 (edited); Wayback capture 20170115222028',
	transaction_timestamp(), '2026-08-31 UTC: current page returns Pastebin 404; contemporaneous capture opened and SNV target/data section inspected without redistributing personal values',
	'threat_actor_claim', 'primary', 'medium',
	'["contains a section labeled Target: www.snv.gob.ve", "the SNV section visibly contains a large claimed set of organization/person names, usernames, phone/contact fields and hash-like password values", "the paste separately labels GDC and Estudios y Desastres sections"]'::jsonb,
	'["Exact Pastebin ID ud0pewGL linked by Security Affairs", "Wayback capture 20170115222028 preserves the actor page and 11 January date", "The official SUNAVAL report independently establishes snv.gob.ve as its institutional domain", "Sensitive individual values were not copied into the registry or report"]'::jsonb,
	'El Pastebin es un artefacto controlado y editado por el actor; puede contener datos fabricados o obtenidos por otra vía. No hay logs, declaración oficial o peritaje independiente que autentiquen su procedencia de SNV/SUNAVAL.',
	'Fuente primaria del reclamo y mejor artefacto target-specific para snv.gob.ve, con autenticidad técnica no confirmada.',
	'https://web.archive.org/web/20170115222028id_/http://pastebin.com:80/ud0pewGL',
	'en', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Kapustkiy publicó datos atribuidos a snv.gob.ve y afirmó vulnerar sunaval.gob.ve (enero de 2017)',
	description = 'Un Pastebin de Kapustkiy fechado el 11 de enero de 2017 y preservado por Wayback contiene una sección rotulada www.snv.gob.ve con un conjunto extenso de aparentes nombres de organizaciones/personas, usuarios, teléfonos u otros datos de contacto y valores de contraseña con formato hash. El informe oficial de SUNAVAL de 2015 identifica www.snv.gob.ve como dominio de la Superintendencia Nacional de Valores. El 14 de enero, Softpedia informó además que Kapustkiy había comprometido snv.gob.ve y sunaval.gob.ve junto con un tercer dominio, y que uno de los tres sitios fue atacado mediante LFI y los otros dos mediante SQLi, sin asignar la técnica o el volcado por dominio. La captura hace target-specific el reclamo y la exposición pública para snv.gob.ve; el reclamo contra sunaval.gob.ve carece de artefacto separado. No hay registros del servidor, confirmación oficial o peritaje independiente que autentiquen la procedencia de los datos, el acceso técnico o el alcance. No se reportó indisponibilidad del servicio.',
	updated_at = transaction_timestamp()
WHERE id = 'kapustkiy-sunaval-data-breach-2017-01-14';

UPDATE incident_date_summaries
SET probable_start_date = NULL, publicly_reported_at = DATE '2017-01-11',
	attacker_claimed_at = DATE '2017-01-11', official_statement_date = NULL,
	primary_timeline_date = DATE '2017-01-11',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-sunaval-data-breach-2017-01-14';

UPDATE incident_classifications
SET category = 'information_content_security', subcategory = 'leak_of_confidential_information',
	confidence_level = 'medium',
	rationale = 'El Pastebin contemporáneamente archivado contiene una sección target-specific para snv.gob.ve con aparentes datos personales/contacto, usuarios y valores hash. La existencia de la publicación está confirmada, pero no la procedencia o intrusión mediante forenses independientes; sunaval.gob.ve solo aparece en el reporte de Softpedia.',
	source_id = 'audit-src-sunaval-kapustkiy-paste-2017', updated_at = transaction_timestamp()
WHERE id = '71792a82-2f3d-40d0-92a6-71c4f5ae1d63';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'Kapustkiy dijo haber usado LFI contra un sitio y SQLi contra los otros dos; el artefacto compartido identifica GDC como LFI, por lo que SNV se presenta como objetivo SQLi. No hay telemetría o prueba independiente de explotación, y Softpedia no asigna técnica específica a sunaval.gob.ve.',
	confidence_level = 'medium', source_id = 'audit-src-sunaval-kapustkiy-paste-2017',
	updated_at = transaction_timestamp()
WHERE id = '9fa8596d-8732-4138-82c9-1ccdadfa798d';

UPDATE incident_impacts
SET exfiltration_claimed = true, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = false,
	contains_personal_data = true, contains_credentials = true,
	affected_system_types = '["portal snv.gob.ve", "base de datos atribuida a snv.gob.ve", "sunaval.gob.ve como objetivo adicional sin artefacto separado"]'::jsonb,
	exposed_data_types = '["nombres de organizaciones o personas atribuidos", "nombres de usuario atribuidos", "teléfonos u otros datos de contacto atribuidos", "valores de contraseña con formato hash atribuidos"]'::jsonb,
	impact_description = 'La captura preserva una publicación pública de un conjunto de datos que el actor atribuyó a snv.gob.ve; no se reproducen valores individuales. El contenido incluye datos personales/contacto y credenciales hash-like, pero su autenticidad y procedencia del servidor no están confirmadas. Softpedia añadió sunaval.gob.ve al reclamo sin un artefacto target-specific. No se informó interrupción del servicio ni impacto en operaciones regulatorias.',
	service_disrupted = false, estimated_downtime_hours = NULL,
	confidentiality_impacted = NULL, integrity_impacted = NULL,
	availability_impacted = false, data_impacted = NULL,
	people_impacted = true, systems_impacted = true,
	money_impacted = false, service_availability_impacted = false,
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-sunaval-data-breach-2017-01-14';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'none',
	information_impact = 'credentials', recoverability = 'unknown',
	affected_scope = 'organization', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'El actor publicó un conjunto target-specific atribuido al dominio institucional SNV con aparentes datos personales/contacto y valores de contraseña. Su exposición pública es verificable, pero la autenticidad/procedencia no tiene confirmación independiente y no se documentó indisponibilidad ni afectación del servicio regulatorio.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-sunaval-data-breach-2017-01-14';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2017-01-11',
	event_date_raw = 'Pastebin visible en Wayback: Jan 11th, 2017 (edited)',
	event_type = 'claim',
	description = 'Kapustkiy publicó un Pastebin con una sección que atribuyó a snv.gob.ve y un conjunto de aparentes datos personales/contacto, usuarios y valores hash.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-kapustkiy-sunaval-data-breach-2017-01-14-1';

INSERT INTO incident_chronology_events (
	id, incident_id, sequence, occurred_at, event_date_raw, event_type,
	description, created_at, updated_at
)
VALUES (
	'audit-event-kapustkiy-sunaval-softpedia-2017-01-14',
	'kapustkiy-sunaval-data-breach-2017-01-14', 2, DATE '2017-01-14',
	'Softpedia: Jan 14, 2017 18:58 GMT', 'disclosure',
	'Softpedia publicó que Kapustkiy había comprometido snv.gob.ve y sunaval.gob.ve, sin asignar técnica o datos específicos al segundo dominio.',
	transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_attackers
SET incident_role = 'claimed_actor', attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	observed_summary = 'El Pastebin archivado bajo la cuenta Kapustkiy y la declaración directa recogida por Softpedia sostienen la autoría del reclamo público; no autentican forensemente la intrusión ni la procedencia de los datos.',
	claim_source_id = 'audit-src-sunaval-kapustkiy-paste-2017',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-sunaval-data-breach-2017-01-14';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://web.archive.org/web/20170115222028id_/http://pastebin.com:80/ud0pewGL',
	missing_evidence_items = '["registros del servidor y confirmación forense de SQLi", "respuesta oficial de SUNAVAL", "autenticación independiente de la procedencia de los datos", "artefacto target-specific para sunaval.gob.ve", "fecha técnica de acceso, alcance, remediación y notificación"]'::jsonb,
	conflicting_evidence_items = '["El Pastebin archivado rotula snv.gob.ve, mientras Softpedia añade sunaval.gob.ve sin publicar un artefacto para ese dominio", "Softpedia enumera un conjunto de tres sitios diferente a las tres secciones del Pastebin y no asigna técnicas/datos por dominio", "La fecha visible del actor es 11 de enero y la nota secundaria es del 14"]'::jsonb,
	analyst_notes = '["Las dos fuentes almacenadas y el Pastebin añadido fueron inspeccionados y documentados individualmente.", "Softpedia está vivo y sostiene el reclamo agregado; no asigna el volcado o técnica a sunaval.gob.ve.", "El Informe Anual 2015 oficial de SUNAVAL está vivo, tiene 88 páginas y muestra www.snv.gob.ve; solo prueba identidad del activo.", "Pastebin ud0pewGL devuelve 404; Wayback 20170115222028 conserva autor, fecha, target SNV y datos sensibles aparentes, examinados sin copiar valores.", "No hay evidencia X/Twitter adjunta ni status exacto que requiera navegador.", "SNV y SUNAVAL se mantienen en un registro de una misma víctima institucional; GDC y Estudios y Desastres son otros objetivos, no duplicados."]'::jsonb,
	review_recommendation = 'retain_with_corrections', verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_023_sunaval',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-sunaval-data-breach-2017-01-14';

DELETE FROM record_translations
WHERE record_id IN (
	'kapustkiy-sunaval-data-breach-2017-01-14',
	'audit-src-kapustkiy-sunaval-data-breach-2017-01-14-1',
	'audit-src-kapustkiy-sunaval-data-breach-2017-01-14-2',
	'71792a82-2f3d-40d0-92a6-71c4f5ae1d63',
	'9fa8596d-8732-4138-82c9-1ccdadfa798d',
	'audit-event-kapustkiy-sunaval-data-breach-2017-01-14-1'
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
		RAISE EXCEPTION 'batch-017 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
