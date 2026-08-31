\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14') <> 1 THEN
		RAISE EXCEPTION 'batch-015 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14') <> 1 THEN
		RAISE EXCEPTION 'batch-015 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14') <> 1 THEN
		RAISE EXCEPTION 'batch-015 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'kapustkiy-funvisis-estudiosydesastres-2017-01-14',
		'audit-src-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1',
		'31ef2553-d0f4-484f-a9b9-f1800a836705',
		'8fc21148-04dd-4595-ad92-700b534c5e12',
		'audit-event-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1'
	)) <> 23 THEN
		RAISE EXCEPTION 'batch-015 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Government of Venezuela Websites Hacked',
	published_at = DATE '2017-01-14',
	published_at_raw = 'Visible: Jan 14, 2017 18:58 GMT',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva de Softpedia, metadatos y cuerpo completo inspeccionados',
	source_category = 'media_report', evidence_purpose = 'primary',
	confidence_level = 'low', language = 'en',
	supported_claims = '["Softpedia informó que Kapustkiy afirmó haber vulnerado tres sitios: snv.gob.ve, estudiosydesatres.gob.ve y sunaval.gob.ve", "el actor dijo que utilizó LFI contra uno de los tres sitios y SQLi contra los otros dos, sin asignar cada técnica a un dominio", "Softpedia dijo haber recibido un volcado no atribuido a un dominio específico con aparentes nombres, correos, teléfonos y hashes de contraseñas", "los tres sitios seguían operativos y no había respuesta oficial al publicarse la nota"]'::jsonb,
	traceability = '["Artículo de Bogdan Popa basado en una declaración entregada directamente por Kapustkiy", "Softpedia afirma haber examinado un volcado, pero no publica su identificador, procedencia por dominio ni una copia verificable", "La fuente escribe estudiosydesatres.gob.ve sin la segunda s de desastres"]'::jsonb,
	uncertainty_explanation = 'La nota no identifica cuál de los tres dominios produjo el volcado ni cuál fue atacado con LFI o SQLi. No aporta evidencia técnica pública, confirmación oficial o corroboración independiente del acceso específico a Estudios y Desastres.',
	relevance_explanation = 'Única fuente contemporánea encontrada para el reclamo específico; sustenta que el dominio fue nombrado como objetivo, no una filtración target-specific confirmada.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1';

UPDATE incidents
SET title = 'Kapustkiy afirmó haber vulnerado el dominio estudiosydesatres.gob.ve (enero de 2017)',
	description = 'El 14 de enero de 2017, Softpedia informó que Kapustkiy afirmó haber vulnerado tres sitios gubernamentales venezolanos: snv.gob.ve, estudiosydesatres.gob.ve y sunaval.gob.ve. La fuente atribuyó una explotación LFI a uno de los tres sitios y SQLi a los otros dos, pero no indicó qué técnica correspondía a cada dominio. Softpedia dijo haber examinado un volcado con aparentes nombres, correos electrónicos, teléfonos y hashes de contraseñas, sin identificar de cuál de los tres sitios procedía. La grafía publicada estudiosydesatres.gob.ve omite una s; referencias académicas vinculan el servicio correctamente escrito Estudios y Desastres y el dominio estudiosydesastres.gob.ve con FUNVISIS, por lo que esa asociación es probable, no confirmación del objetivo técnico. No se encontró el volcado con procedencia verificable, evidencia forense, declaración oficial ni corroboración independiente de acceso o filtración en este dominio específico.',
	updated_at = transaction_timestamp()
WHERE id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

UPDATE incident_date_summaries
SET probable_start_date = NULL, publicly_reported_at = DATE '2017-01-14',
	attacker_claimed_at = DATE '2017-01-14', official_statement_date = NULL,
	primary_timeline_date = DATE '2017-01-14',
	best_estimated_incident_date_confidence = 'low',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

UPDATE incident_classifications
SET category = 'undetermined', subcategory = 'unconfirmed_actor_claim',
	confidence_level = 'low',
	rationale = 'Softpedia registra que Kapustkiy nombró el dominio entre tres sitios presuntamente vulnerados. La técnica y el volcado descritos no fueron asignados a un dominio específico y no hay artefacto, confirmación oficial o corroboración técnica del efecto en Estudios y Desastres.',
	source_id = 'audit-src-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1',
	updated_at = transaction_timestamp()
WHERE id = '31ef2553-d0f4-484f-a9b9-f1800a836705';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Kapustkiy dijo haber utilizado LFI en uno de tres sitios y SQLi en los otros dos, pero Softpedia no asignó ninguna técnica al dominio estudiosydesatres.gob.ve. El vector específico permanece desconocido.',
	confidence_level = 'unknown',
	source_id = 'audit-src-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1',
	updated_at = transaction_timestamp()
WHERE id = '8fc21148-04dd-4595-ad92-700b534c5e12';

UPDATE incident_impacts
SET exfiltration_claimed = NULL, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["sitio web público atribuido al portal Estudios y Desastres"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'El dominio fue incluido en un reclamo de vulneración de tres sitios. Softpedia examinó un volcado con aparentes datos personales y hashes, pero no identificó el dominio de origen; por ello no puede atribuirse a este portal una filtración, exposición de credenciales o impacto sobre personas. Los tres sitios seguían operativos y no se informó interrupción.',
	service_disrupted = false, estimated_downtime_hours = NULL,
	confidentiality_impacted = NULL, integrity_impacted = NULL,
	availability_impacted = false, data_impacted = NULL,
	people_impacted = NULL, systems_impacted = NULL,
	money_impacted = false, service_availability_impacted = false,
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'none',
	information_impact = 'unknown', recoverability = 'unknown',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Registro de baja confianza basado en un único reclamo de actor que nombra el dominio. No se confirmó una filtración target-specific, indisponibilidad, modificación del portal ni afectación del servicio público de FUNVISIS.',
	confidence_level = 'low', updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2017-01-14',
	event_date_raw = 'Softpedia: Jan 14, 2017 18:58 GMT; fecha del reclamo/nota, no fecha técnica de intrusión confirmada',
	event_type = 'claim',
	description = 'Softpedia publicó que Kapustkiy había nombrado estudiosydesatres.gob.ve entre tres sitios presuntamente vulnerados; no asignó el volcado ni la técnica a este dominio.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1';

UPDATE incident_attackers
SET incident_role = 'claimed_actor', attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	observed_summary = 'Softpedia atribuyó a Kapustkiy la declaración directa sobre los tres dominios. Esto autentica el reclamo público, no demuestra técnicamente el acceso al portal ni la procedencia del volcado.',
	claim_source_id = 'audit-src-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://news.softpedia.com/news/government-of-venezuela-websites-hacked-511842.shtml',
	missing_evidence_items = '["declaración o registro técnico del administrador del dominio", "volcado o artefacto con procedencia atribuible a este portal", "asignación target-specific de LFI o SQLi", "fecha técnica de acceso", "corroboración independiente del compromiso", "confirmación histórica de la grafía y titularidad exactas del dominio nombrado"]'::jsonb,
	conflicting_evidence_items = '["Softpedia escribe estudiosydesatres.gob.ve, mientras referencias académicas usan estudiosydesastres.gob.ve para el servicio de FUNVISIS", "la nota presenta tres dominios y un volcado, pero no identifica cuál originó los datos", "LFI se atribuye a un sitio y SQLi a los otros dos sin correspondencia por dominio"]'::jsonb,
	analyst_notes = '["La única fuente almacenada fue abierta y examinada completamente; contiene un reclamo directo del actor y no una confirmación oficial o forense.", "Softpedia, Bogdan Popa, 14 enero 2017 18:58 GMT: página viva; nombra el dominio con error ortográfico, conserva el reclamo agregado, dice haber visto un volcado no atribuido y afirma que los tres sitios seguían operativos.", "Búsquedas exactas de ambas grafías y de FUNVISIS no encontraron una segunda fuente del incidente ni el volcado; referencias académicas sí conectan el servicio correctamente escrito con FUNVISIS.", "No hay evidencia X/Twitter adjunta ni status exacto que requiera verificación en navegador.", "Los incidentes de snv/gdc y sunaval son otros objetivos del mismo artículo agregado, no duplicados de este registro."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_021_funvisis',
	updated_at = transaction_timestamp()
WHERE incident_id = 'kapustkiy-funvisis-estudiosydesastres-2017-01-14';

DELETE FROM record_translations
WHERE record_id IN (
	'kapustkiy-funvisis-estudiosydesastres-2017-01-14',
	'audit-src-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1',
	'31ef2553-d0f4-484f-a9b9-f1800a836705',
	'8fc21148-04dd-4595-ad92-700b534c5e12',
	'audit-event-kapustkiy-funvisis-estudiosydesastres-2017-01-14-1'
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
		RAISE EXCEPTION 'batch-015 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
