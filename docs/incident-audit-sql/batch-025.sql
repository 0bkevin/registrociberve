\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'syaXlJl-MeXqCHWSKKOoI') <> 1 THEN
		RAISE EXCEPTION 'batch-025 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'syaXlJl-MeXqCHWSKKOoI') <> 3 THEN
		RAISE EXCEPTION 'batch-025 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'syaXlJl-MeXqCHWSKKOoI') <> 3 THEN
		RAISE EXCEPTION 'batch-025 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE id IN (
		'SgX5Hdf_KtsZ7TmkVhHeq', 'jVK_ykF_lNVOSM1bgP6-y', 'ACvzjLlNU6EHdvA53J5xg',
		'sMm7K3btCkRxjqjuV4a-l', 'CIOeGS-2P_Ir_CrSHLLE6', 'lTICsqeuN-lQDmoZqZaNm',
		'eEu2gzWBc8G4fRLxFFbLr', 'GQP5Ze8UQGNER1tSm6taM', 'VzFBGx-ZJEhZ7H4RWzDBE',
		'vR6EMCw0-edqRdoDbKxq6', 'jFPaUalvIw7PY4eoM64RT', 'viRQLNJFwljZnKOfAHw--',
		'aJ1AGaO9DRL0ElQ1dkKJ4', 'R1PegDo02U68twTAQId9R', 'HvhjW9XHV4NWWjXvW1M8o',
		'gn-SOCG5RR9m8YVZpOwYf', 'MxAgDE1ZAiDhGAeo0zJAJ', 'RtmerTcDsYYTY6cgeJyNc',
		'jRg2f6DersHSqLCTEhb_S', 'fpmDTs_qkUcLBCsPoW5A2'
	)) <> 20 THEN
		RAISE EXCEPTION 'batch-025 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Medios y organizaciones críticas a Maduro sufren ataques cibernéticos en Venezuela',
	published_at = DATE '2017-03-10',
	published_at_raw = 'Fecha visible: 10 de marzo de 2017, 9:13 p. m. EST',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página, metadatos y pasaje target-specific renderizados por propietario y raíz',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium', language = 'es',
	supported_claims = '["incluye el sitio de la Conferencia Episcopal de Venezuela entre los objetivos reportados durante la ola de marzo de 2017", "dice que ningún actor había reclamado la autoría del conjunto de ataques"]'::jsonb,
	traceability = '["Reporte contemporáneo de Univision", "La mención de la CEV no aporta técnica, duración o alcance técnico", "Las sospechas políticas del reportaje son generales y no constituyen atribución"]'::jsonb,
	uncertainty_explanation = 'No demuestra el método, la duración, el operador, acceso a sistemas internos o impacto sobre datos de la CEV. Las sospechas políticas y la infraestructura costosa se refieren al contexto de campaña.',
	relevance_explanation = 'Corrobora contemporáneamente que el reporte de la CEV formó parte de la ola de marzo, sin detalle técnico target-specific.',
	updated_at = transaction_timestamp()
WHERE id = 'B1XJqHTxdKTQjypVUX8UW';

UPDATE incident_evidence_sources
SET title = 'Página web del Episcopado venezolano fue hackeada',
	published_at = DATE '2017-03-10',
	published_at_raw = 'Fecha histórica almacenada: 10 de marzo de 2017; cuerpo actual no disponible',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: la URL exacta renderizó la página 404/Attention Required del editor; no se encontró archivo utilizable',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low', language = 'es',
	supported_claims = '[]'::jsonb,
	traceability = '["URL histórica de El Pitazo", "El cuerpo ya no es accesible", "Los metadatos históricos de la fila son consistentes con el estado exacto de la CEV e IPYS, pero no se atribuyen al cuerpo no inspeccionado"]'::jsonb,
	uncertainty_explanation = 'La página actual no permite examinar el artículo ni confirmar directamente su autor, texto o detalle. Se preserva como rastro de procedencia, sin usarla para fortalecer ninguna afirmación.',
	relevance_explanation = 'Proveniencia histórica inaccesible; el estado primario de la CEV y el monitoreo de IPYS sostienen por separado el reporte y la recuperación.',
	updated_at = transaction_timestamp()
WHERE id = 'aRa2ULK3LKhAAkQ_5yYTT';

UPDATE incident_evidence_sources
SET title = 'Medios de comunicación social y ONG sufren ataques masivos en sus plataformas web',
	published_at = DATE '2017-03-10',
	published_at_raw = 'Fecha visible: 10 de marzo de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: propietario Luna renderizó el pasaje vivo; la raíz recibió una interposición Cloudflare y no usó la mera respuesta HTTP como prueba',
	source_category = 'public_record', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'es',
	supported_claims = '["IPYS registró que la cuenta de la CEV informó el hackeo de su sitio", "registró que la página estaba caída y que el personal técnico coordinaba la recuperación", "situó el hecho entre seis ataques reportados en menos de 72 horas"]'::jsonb,
	traceability = '["Monitoreo contemporáneo de IPYS Venezuela", "La técnica DDoS descrita para otros objetivos no se transfiere a la CEV", "No publica telemetría o peritaje de la CEV"]'::jsonb,
	uncertainty_explanation = 'Corrobora el reporte y la indisponibilidad, no el método, autor, acceso interno, duración o impacto sobre datos.',
	relevance_explanation = 'Principal corroboración contemporánea independiente de la cuenta de la CEV.',
	updated_at = transaction_timestamp()
WHERE id = 'cJSYdiqTflfiRnOibm96c';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES (
	'audit-src-cev-x-840260732440719360',
	'syaXlJl-MeXqCHWSKKOoI', 4,
	'https://x.com/CEVmedios/status/840260732440719360',
	'@CEVmedios: la página web de la CEV fue hackeada y se trabajaba en su recuperación',
	'Conferencia Episcopal Venezolana CEV (@CEVmedios)', DATE '2017-03-10',
	'Estado exacto: 10 de marzo de 2017, 1:59 p. m. VET; el embed renderiza 5:59 p. m. UTC',
	transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna abrió el estado exacto en T3; raíz renderizó el embed específico con cuenta, texto, timestamp 2017-03-10T17:59:04Z e ID',
	'social_media', 'primary', 'high',
	'["la cuenta oficial de la CEV informó que su página web había sido hackeada", "la organización dijo que trabajaba en su recuperación"]'::jsonb,
	'["Estado exacto 840260732440719360", "Cuenta organizacional oficial de la víctima", "Texto citado por IPYS y medios contemporáneos"]'::jsonb,
	'Prueba la declaración pública y el esfuerzo de recuperación, no el mecanismo, el operador, una intrusión forense, desfiguración, duración o impacto sobre datos.',
	'Declaración primaria más fuerte para existencia pública, fecha y respuesta.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'La CEV informó que su página web había sido hackeada (10 de marzo de 2017)',
	description = 'El 10 de marzo de 2017, la Conferencia Episcopal Venezolana (CEV) informó desde su cuenta oficial @CEVmedios que su página web había sido hackeada y que trabajaba en recuperarla. IPYS Venezuela registró que el portal estaba caído y que el personal técnico coordinaba la recuperación, dentro de una ola de ataques contra sitios venezolanos. No se identificaron públicamente el método, el operador, la duración total, una desfiguración, acceso a sistemas internos o impacto sobre datos.',
	updated_at = transaction_timestamp()
WHERE id = 'syaXlJl-MeXqCHWSKKOoI';

UPDATE incident_date_summaries
SET publicly_reported_at = DATE '2017-03-10',
	official_statement_date = DATE '2017-03-10',
	primary_timeline_date = DATE '2017-03-10',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'syaXlJl-MeXqCHWSKKOoI';

UPDATE victims
SET name = 'Conferencia Episcopal Venezolana (CEV)', updated_at = transaction_timestamp()
WHERE id = 'ydMwE6nnPLw4AcKp6IcQl';

UPDATE incident_victims
SET name = 'Conferencia Episcopal Venezolana (CEV)', updated_at = transaction_timestamp()
WHERE incident_id = 'syaXlJl-MeXqCHWSKKOoI'
	AND victim_id = 'ydMwE6nnPLw4AcKp6IcQl';

UPDATE incident_classifications
SET category = 'availability', subcategory = 'website_outage_or_take_down',
	confidence_level = 'medium',
	rationale = 'La cuenta oficial de la CEV informó que su página había sido hackeada y que trabajaba en recuperarla; IPYS registró que el portal estaba caído. No existen pruebas públicas del método, una desfiguración, acceso interno o impacto sobre datos.',
	source_id = 'audit-src-cev-x-840260732440719360',
	updated_at = transaction_timestamp()
WHERE id = '902d008e-8f1e-4bb4-be43-c373b25bbbdf';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Las fuentes solo identifican el portal público como objetivo y reportan indisponibilidad; no se publicó el mecanismo de acceso o interrupción.',
	confidence_level = 'unknown', source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = 'd04e57ca-9635-43b6-87e2-53211d6f2a70';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["sitio web público"]'::jsonb,
	exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb,
	exposed_record_count = NULL,
	impact_description = 'La cuenta oficial de la CEV reportó que su sitio había sido hackeado y que trabajaba en recuperarlo; IPYS registró que estaba caído. No se publicó la duración ni evidencia de desfiguración, acceso interno, exfiltración o impacto sobre información.',
	service_disrupted = true, estimated_downtime_hours = NULL,
	confidentiality_impacted = NULL, integrity_impacted = NULL,
	availability_impacted = true, data_impacted = NULL,
	people_impacted = false, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'syaXlJl-MeXqCHWSKKOoI';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'denial_non_critical',
	information_impact = 'unknown', recoverability = 'unknown',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Indisponibilidad reportada de un único sitio público de una institución religiosa; duración y recuperación exactas desconocidas, sin evidencia de interrupción crítica, pérdida financiera, acceso interno o exposición de datos.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'syaXlJl-MeXqCHWSKKOoI';

DELETE FROM incident_chronology_events
WHERE id = 'UXcXanWBcquP3x8wzS3DF';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2017-03-10',
	event_date_raw = 'Estado exacto 840260732440719360: 10 de marzo de 2017, 1:59 p. m. VET',
	event_type = 'claim',
	description = 'La cuenta oficial @CEVmedios informó que la página web de la Conferencia Episcopal Venezolana había sido hackeada.',
	updated_at = transaction_timestamp()
WHERE id = 'jGpE-L0coq5E3vzcm33Fo';

UPDATE incident_chronology_events
SET sequence = 2, occurred_at = DATE '2017-03-10',
	event_date_raw = 'Mismo estado oficial del 10 de marzo de 2017',
	event_type = 'remediation',
	description = 'La CEV dijo que trabajaba en la recuperación del portal; no publicó una hora de restauración.',
	updated_at = transaction_timestamp()
WHERE id = 'jL5nMUNcWj9zYhrWQp8t4';

UPDATE incident_attackers
SET incident_role = 'unknown', attribution_confidence = 'unknown',
	attribution_basis = NULL, claim_source_id = NULL,
	observed_summary = 'No se identificó públicamente al operador y no existen indicadores técnicos o un reclamo verificable de actor para este evento.',
	updated_at = transaction_timestamp()
WHERE incident_id = 'syaXlJl-MeXqCHWSKKOoI';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://x.com/CEVmedios/status/840260732440719360',
	missing_evidence_items = '["método técnico y vector", "actor o atribución confirmados", "hora exacta de inicio y restauración", "telemetría o peritaje", "evidencia sobre sistemas internos, desfiguración e impacto sobre datos"]'::jsonb,
	conflicting_evidence_items = '["El Carabobeño atribuye al post una hora de 2:37 p. m.; el estado exacto renderiza 1:59 p. m. VET", "un comentario de tercero alegó un servidor chino y reportajes discutieron sospechas políticas generales; ninguno constituye atribución", "las descripciones DDoS de la campaña se refieren a otros objetivos y no demuestran el método de la CEV"]'::jsonb,
	analyst_notes = '["Las tres filas almacenadas y el estado exacto añadido fueron revisados individualmente.", "Univision fue renderizado por propietario y raíz; respalda el contexto y el reporte, no la técnica o atribución target-specific.", "La URL de El Pitazo devuelve una página 404/Cloudflare y no se encontró archivo; se preserva solo como procedencia histórica sin claims inspeccionados.", "El propietario Luna renderizó el pasaje target-specific de IPYS; la raíz recibió una interposición Cloudflare y no trató la respuesta HTTP como prueba.", "El propietario abrió el estado exacto 840260732440719360 en T3 y la raíz renderizó el embed específico con cuenta, texto, timestamp e ID.", "El estado oficial sostiene el reporte y el trabajo de recuperación, no una técnica, actor, desfiguración, acceso interno o impacto sobre datos.", "La cronología política general del 9 de marzo fue eliminada por no ser un evento de la CEV.", "No existe otro incidente de la CEV en los 360 registros; el uso compartido de Univision/IPYS por otros objetivos de la campaña no crea duplicados."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_031_cev',
	updated_at = transaction_timestamp()
WHERE incident_id = 'syaXlJl-MeXqCHWSKKOoI';

DELETE FROM record_translations
WHERE id IN (
	'SgX5Hdf_KtsZ7TmkVhHeq', 'jVK_ykF_lNVOSM1bgP6-y', 'ACvzjLlNU6EHdvA53J5xg',
	'sMm7K3btCkRxjqjuV4a-l', 'CIOeGS-2P_Ir_CrSHLLE6', 'lTICsqeuN-lQDmoZqZaNm',
	'eEu2gzWBc8G4fRLxFFbLr', 'GQP5Ze8UQGNER1tSm6taM', 'VzFBGx-ZJEhZ7H4RWzDBE',
	'vR6EMCw0-edqRdoDbKxq6', 'jFPaUalvIw7PY4eoM64RT', 'viRQLNJFwljZnKOfAHw--',
	'aJ1AGaO9DRL0ElQ1dkKJ4', 'R1PegDo02U68twTAQId9R', 'HvhjW9XHV4NWWjXvW1M8o',
	'gn-SOCG5RR9m8YVZpOwYf', 'MxAgDE1ZAiDhGAeo0zJAJ', 'RtmerTcDsYYTY6cgeJyNc',
	'jRg2f6DersHSqLCTEhb_S', 'fpmDTs_qkUcLBCsPoW5A2'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-025 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='syaXlJl-MeXqCHWSKKOoI') <> 4 THEN RAISE EXCEPTION 'batch-025 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='syaXlJl-MeXqCHWSKKOoI') <> 2 THEN RAISE EXCEPTION 'batch-025 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE id IN (
		'SgX5Hdf_KtsZ7TmkVhHeq', 'jVK_ykF_lNVOSM1bgP6-y', 'ACvzjLlNU6EHdvA53J5xg',
		'sMm7K3btCkRxjqjuV4a-l', 'CIOeGS-2P_Ir_CrSHLLE6', 'lTICsqeuN-lQDmoZqZaNm',
		'eEu2gzWBc8G4fRLxFFbLr', 'GQP5Ze8UQGNER1tSm6taM', 'VzFBGx-ZJEhZ7H4RWzDBE',
		'vR6EMCw0-edqRdoDbKxq6', 'jFPaUalvIw7PY4eoM64RT', 'viRQLNJFwljZnKOfAHw--',
		'aJ1AGaO9DRL0ElQ1dkKJ4', 'R1PegDo02U68twTAQId9R', 'HvhjW9XHV4NWWjXvW1M8o',
		'gn-SOCG5RR9m8YVZpOwYf', 'MxAgDE1ZAiDhGAeo0zJAJ', 'RtmerTcDsYYTY6cgeJyNc',
		'jRg2f6DersHSqLCTEhb_S', 'fpmDTs_qkUcLBCsPoW5A2'
	)) <> 0 THEN RAISE EXCEPTION 'batch-025 stale translations remain'; END IF;
END $$;

COMMIT;
