\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='mud-unidadvenezuela-defacement-2017-08-06') <> 1 THEN RAISE EXCEPTION 'batch-033 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='mud-unidadvenezuela-defacement-2017-08-06') <> 3 THEN RAISE EXCEPTION 'batch-033 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='mud-unidadvenezuela-defacement-2017-08-06') <> 3 THEN RAISE EXCEPTION 'batch-033 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'mud-unidadvenezuela-defacement-2017-08-06', '4f89c020-01f9-4ee9-9305-81af35aa082f', 'df545595-cb73-4eba-93e7-70f81d479578',
		'mud-unidadvenezuela-defacement-2017-08-06-event-1', 'mud-unidadvenezuela-defacement-2017-08-06-event-2', 'mud-unidadvenezuela-defacement-2017-08-06-event-3',
		'mud-unidadvenezuela-defacement-2017-08-06-source-1', 'mud-unidadvenezuela-defacement-2017-08-06-source-2', 'mud-unidadvenezuela-defacement-2017-08-06-source-3'
	)) <> 41 THEN RAISE EXCEPTION 'batch-033 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Venezuela: Freedom on the Net 2018', publisher_name='Freedom House',
	published_at=NULL,
	published_at_raw='Periodo de cobertura 1 de junio de 2017–31 de mayo de 2018; el informe global fue lanzado el 31 de octubre de 2018, pero la página nacional no ofrece una fecha original inequívoca',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz inspeccionaron la página nacional y raíz verificó la fecha del comunicado oficial de lanzamiento',
	source_category='security_research', evidence_purpose='context', confidence_level='high', language='en',
	supported_claims='["menciona ataques contra el sitio de la coalición opositora MUD", "documenta por separado la campaña de The Binary Guardians contra sitios gubernamentales", "no aporta fecha, dominio, contenido alterado o autor para este episodio del 6 de agosto"]'::jsonb,
	traceability='["Informe institucional retrospectivo", "El pasaje de la MUD y el de The Binary Guardians son afirmaciones separadas", "No es evidencia técnica o cronológica target-specific de este episodio"]'::jsonb,
	uncertainty_explanation='Corrobora que la coalición sufrió ataques en el periodo, pero no establece por sí sola cuál episodio, fecha, método o responsable.',
	relevance_explanation='Contexto institucional de campaña y víctima; no se usa para atribuir ni fechar la segunda alteración.',
	archived_url='http://web.archive.org/web/20200330051634/https://freedomhouse.org/country/venezuela/freedom-net/2018', updated_at=transaction_timestamp()
WHERE id='mud-unidadvenezuela-defacement-2017-08-06-source-1';

UPDATE incident_evidence_sources
SET title='Libertad de expresión 2.0 vulnerada en Venezuela 2017',
	publisher_name='Asociación Civil RedesAyuda', published_at=DATE '2017-12-10',
	published_at_raw='Informe Público Doc-01/17, fechado 10 de diciembre de 2017; PDF modificado 6 de marzo de 2018 según metadatos',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz descargaron, extrajeron e inspeccionaron el PDF completo y su cronología',
	source_category='security_research', evidence_purpose='timeline', confidence_level='high', language='es',
	supported_claims='["registra un hackeo de la página de la MUD el 28 de julio", "registra otro hackeo de la página de la MUD el domingo 6 de agosto", "sitúa por separado la campaña de The Binary Guardians contra sitios gubernamentales el martes 8 de agosto"]'::jsonb,
	traceability='["Cronología de derechos digitales venezolana", "Distingue expresamente las dos fechas de la MUD y la campaña gubernamental posterior", "No aporta método técnico o identidad del actor del 6 de agosto"]'::jsonb,
	uncertainty_explanation='Confirma la recurrencia y fecha, pero no el vector, duración, recuperación o atribución.',
	relevance_explanation='Corroboración independiente de que el 6 de agosto fue un segundo episodio, distinto del 28 de julio.',
	archived_url='http://web.archive.org/web/20200922110924/https://redesayuda.org/wp-content/uploads/2018/03/Informe_Redes_Ayuda_2017_ESPAN%CC%83OL-.pdf', updated_at=transaction_timestamp()
WHERE id='mud-unidadvenezuela-defacement-2017-08-06-source-2';

UPDATE incident_evidence_sources
SET title='Página web de la MUD fue hackeada de nuevo', publisher_name='El Carabobeño / Rosalie Méndez Rea',
	published_at=DATE '2017-08-06',
	published_at_raw='Fecha visible: 6 de agosto de 2017; metadatos 2017-08-07 03:39:11 UTC, equivalentes al 6 de agosto 23:39 VET',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el artículo, sus metadatos y los dos estados incrustados',
	source_category='media_report', evidence_purpose='primary', confidence_level='high', language='es',
	supported_claims='["informa que la página de la MUD fue hackeada otra vez en menos de un mes", "describe un video con un discurso de Jean-Luc Mélenchon visible en el portal", "incrusta dos publicaciones de la cuenta oficial @unidadvenezuela que denuncian el nuevo hackeo"]'::jsonb,
	traceability='["Reporte venezolano contemporáneo", "Los dos estados oficiales incrustados fueron verificados por separado", "No identifica método, atacante, indisponibilidad, recuperación o impacto de datos"]'::jsonb,
	uncertainty_explanation='La evidencia sostiene alteración visible del contenido, pero no permite inferir acceso a sistemas internos o atribución.',
	relevance_explanation='Narrativa contemporánea principal de la segunda alteración y puente verificable hacia las declaraciones oficiales de la víctima.',
	archived_url='http://web.archive.org/web/20170810091947/https://www.el-carabobeno.com/pagina-web-la-mud-fue-hackeada-nuevo/', updated_at=transaction_timestamp()
WHERE id='mud-unidadvenezuela-defacement-2017-08-06-source-3';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw,
	accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level,
	supported_claims, traceability, uncertainty_explanation, relevance_explanation,
	archived_url, language, created_at, updated_at
)
VALUES
(
	'audit-src-mud-aug06-x-894367375495229441', 'mud-unidadvenezuela-defacement-2017-08-06', 4,
	'https://x.com/unidadvenezuela/status/894367375495229441',
	'@unidadvenezuela: nuevamente la página de la Unidad ha sido hackeada', 'Unidad Venezuela (@unidadvenezuela)', DATE '2017-08-06',
	'Publicado 2017-08-07 01:19:33.517 UTC, equivalente a 2017-08-06 21:19:33 VET', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz inspeccionaron el estado exacto en navegador renderizado',
	'social_media', 'primary', 'high',
	'["la cuenta oficial de la víctima denunció que la página había sido hackeada nuevamente", "la publicación es del 6 de agosto en Venezuela"]'::jsonb,
	'["Estado exacto visible de @unidadvenezuela", "Confirma la declaración de la víctima, no el método o responsable"]'::jsonb,
	'La declaración no aporta captura del sitio, método, duración, recuperación o atribución.',
	'Primera de dos declaraciones oficiales consecutivas que confirman un nuevo episodio.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-mud-aug06-x-894367788168597504', 'mud-unidadvenezuela-defacement-2017-08-06', 5,
	'https://x.com/unidadvenezuela/status/894367788168597504',
	'@unidadvenezuela: unidadvenezuela.org fue hackeada de nuevo', 'Unidad Venezuela (@unidadvenezuela)', DATE '2017-08-06',
	'Publicado 2017-08-07 01:21:11.906 UTC, equivalente a 2017-08-06 21:21:11 VET', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz inspeccionaron el estado exacto en navegador renderizado',
	'social_media', 'primary', 'high',
	'["la cuenta oficial identifica unidadvenezuela.org y dice que fue hackeada de nuevo", "la publicación es del 6 de agosto en Venezuela"]'::jsonb,
	'["Estado exacto visible de @unidadvenezuela", "Identifica el dominio y la recurrencia, no el método o responsable"]'::jsonb,
	'No prueba por sí sola cómo se produjo la alteración ni documenta indisponibilidad, datos internos o recuperación.',
	'Declaración oficial target-specific que identifica el dominio y que se trató de un nuevo episodio.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title='La MUD denunció una segunda alteración de unidadvenezuela.org el 6 de agosto de 2017',
	description='El 6 de agosto de 2017, la Mesa de la Unidad Democrática (MUD)/Unidad Venezuela denunció que unidadvenezuela.org había sido hackeada nuevamente. Dos publicaciones de su cuenta oficial, visibles a las 21:19 y 21:21 hora de Venezuela, confirman la denuncia y el dominio. El Carabobeño informó que el portal mostraba un video con un discurso de Jean-Luc Mélenchon; RedesAyuda registra este episodio por separado del primer hackeo del 28 de julio y de la posterior campaña contra sitios gubernamentales. No se documentan método de acceso, identidad del atacante, indisponibilidad, recuperación, acceso a sistemas internos ni exposición o extracción de datos. Las fuentes no atribuyen este episodio a The Binary Guardians.',
	updated_at=transaction_timestamp()
WHERE id='mud-unidadvenezuela-defacement-2017-08-06';

UPDATE incident_date_summaries
SET probable_start_date=DATE '2017-08-06', publicly_reported_at=DATE '2017-08-06', attacker_claimed_at=NULL,
	ransom_deadline=NULL, official_statement_date=DATE '2017-08-06', primary_timeline_date=DATE '2017-08-06',
	best_estimated_incident_date_confidence='high', updated_at=transaction_timestamp()
WHERE incident_id='mud-unidadvenezuela-defacement-2017-08-06';

UPDATE incident_classifications
SET category='information_content_security', subcategory='website_defacement', confidence_level='high',
	rationale='La víctima denunció oficialmente un nuevo hackeo del dominio y El Carabobeño describió contenido ajeno visible en el portal. Esto sostiene alteración del contenido público, no acceso a sistemas internos o datos.',
	source_id='audit-src-mud-aug06-x-894367788168597504', updated_at=transaction_timestamp()
WHERE id='4f89c020-01f9-4ee9-9305-81af35aa082f';

UPDATE incident_vectors
SET vector='web',
	vector_detail='La superficie afectada fue el sitio público unidadvenezuela.org; las fuentes no revelan el método de acceso inicial, vulnerabilidad, credenciales o infraestructura comprometida.',
	confidence_level='medium', source_id='mud-unidadvenezuela-defacement-2017-08-06-source-3', updated_at=transaction_timestamp()
WHERE id='df545595-cb73-4eba-93e7-70f81d479578';

UPDATE incident_impacts
SET exfiltration_claimed=false, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["sitio web público unidadvenezuela.org"]'::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='El contenido visible de unidadvenezuela.org fue reportado como alterado para mostrar un video/discurso de Jean-Luc Mélenchon. Esto sostiene pérdida de integridad del contenido público. No se documentan indisponibilidad, duración, remediación, acceso interno, exposición o extracción de datos, personas o pérdida financiera.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=true, availability_impacted=NULL, data_impacted=true,
	people_impacted=NULL, systems_impacted=true, money_impacted=NULL, service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='mud-unidadvenezuela-defacement-2017-08-06';

UPDATE incident_severity_assessments
SET severity_level='low', functional_impact='minimal', information_impact='integrity_loss', recoverability='unknown',
	affected_scope='single_system', critical_service_impact='none', public_confidence_impact='limited',
	rationale='Alteración documentada del contenido de un sitio político público; no se probaron indisponibilidad, exposición de datos, servicio crítico, compromiso interno o recuperación.',
	confidence_level='high', updated_at=transaction_timestamp()
WHERE incident_id='mud-unidadvenezuela-defacement-2017-08-06';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-06', event_date_raw='Noche del domingo 6 de agosto de 2017', event_type='compromise',
	description='El portal unidadvenezuela.org fue reportado como alterado nuevamente y mostraba un video con un discurso de Jean-Luc Mélenchon.', updated_at=transaction_timestamp()
WHERE id='mud-unidadvenezuela-defacement-2017-08-06-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-06',
	event_date_raw='Estados 894367375495229441 y 894367788168597504: 2017-08-07 01:19:33/01:21:11 UTC, equivalentes al 6 de agosto 21:19/21:21 VET',
	event_type='disclosure',
	description='La cuenta oficial @unidadvenezuela publicó dos mensajes denunciando que su página había sido hackeada nuevamente e identificó unidadvenezuela.org.', updated_at=transaction_timestamp()
WHERE id='mud-unidadvenezuela-defacement-2017-08-06-event-2';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-06', event_date_raw='Fecha visible 6 de agosto; metadatos 7 de agosto 03:39:11 UTC', event_type='publication',
	description='El Carabobeño publicó el reporte contemporáneo, describió el contenido visible e incrustó las dos declaraciones oficiales.', updated_at=transaction_timestamp()
WHERE id='mud-unidadvenezuela-defacement-2017-08-06-event-3';

UPDATE incident_verifications
SET has_official_statement=true,
	strongest_source_url='https://x.com/unidadvenezuela/status/894367788168597504',
	missing_evidence_items='["captura o archivo contemporáneo directo del portal alterado", "indicadores o método de acceso inicial", "identidad y atribución del atacante", "evidencia de indisponibilidad, duración y recuperación", "evidencia de acceso interno o exposición de datos"]'::jsonb,
	conflicting_evidence_items='["Las fuentes no atribuyen este episodio a The Binary Guardians; RedesAyuda sitúa la campaña del grupo contra sitios gubernamentales en una entrada separada del 8 de agosto"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó las tres fuentes almacenadas por separado; la raíz inspeccionó el informe completo de RedesAyuda, Freedom House, El Carabobeño y sus metadatos.", "Propietario y raíz abrieron en navegador renderizado los estados exactos 894367375495229441 y 894367788168597504, verificando cuenta, texto, dominio y marcas horarias.", "Los dos estados se añadieron como evidencia primaria después de la doble inspección; la fecha canónica usa Venezuela y conserva UTC en published_at_raw.", "No es duplicado de mud-unidadvenezuela-defacement-2017-07-29: RedesAyuda y los estados dicen que es un nuevo episodio y el contenido visible difiere."]'::jsonb,
	review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_039_mud_aug06', updated_at=transaction_timestamp()
WHERE incident_id='mud-unidadvenezuela-defacement-2017-08-06';

DELETE FROM record_translations WHERE record_id IN (
	'mud-unidadvenezuela-defacement-2017-08-06', '4f89c020-01f9-4ee9-9305-81af35aa082f', 'df545595-cb73-4eba-93e7-70f81d479578',
	'mud-unidadvenezuela-defacement-2017-08-06-event-1', 'mud-unidadvenezuela-defacement-2017-08-06-event-2', 'mud-unidadvenezuela-defacement-2017-08-06-event-3',
	'mud-unidadvenezuela-defacement-2017-08-06-source-1', 'mud-unidadvenezuela-defacement-2017-08-06-source-2', 'mud-unidadvenezuela-defacement-2017-08-06-source-3'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-033 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='mud-unidadvenezuela-defacement-2017-08-06') <> 5 THEN RAISE EXCEPTION 'batch-033 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='mud-unidadvenezuela-defacement-2017-08-06') <> 3 THEN RAISE EXCEPTION 'batch-033 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'mud-unidadvenezuela-defacement-2017-08-06', '4f89c020-01f9-4ee9-9305-81af35aa082f', 'df545595-cb73-4eba-93e7-70f81d479578',
		'mud-unidadvenezuela-defacement-2017-08-06-event-1', 'mud-unidadvenezuela-defacement-2017-08-06-event-2', 'mud-unidadvenezuela-defacement-2017-08-06-event-3',
		'mud-unidadvenezuela-defacement-2017-08-06-source-1', 'mud-unidadvenezuela-defacement-2017-08-06-source-2', 'mud-unidadvenezuela-defacement-2017-08-06-source-3'
	)) <> 0 THEN RAISE EXCEPTION 'batch-033 stale translations remain'; END IF;
END $$;

COMMIT;
