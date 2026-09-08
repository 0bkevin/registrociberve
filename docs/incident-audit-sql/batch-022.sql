\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'el-pitazo-ddos-2017-03-09') <> 1 THEN
		RAISE EXCEPTION 'batch-022 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'el-pitazo-ddos-2017-03-09') <> 2 THEN
		RAISE EXCEPTION 'batch-022 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'el-pitazo-ddos-2017-03-09') <> 1 THEN
		RAISE EXCEPTION 'batch-022 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'el-pitazo-ddos-2017-03-09',
		'audit-src-el-pitazo-ddos-2017-03-09-1',
		'audit-src-el-pitazo-ddos-2017-03-09-2',
		'5740e047-5ce6-47cc-9ece-02401cb3ba09',
		'61df87d7-4e2a-4ece-af5f-c0925339bab6',
		'audit-event-el-pitazo-ddos-2017-03-09-1'
	)) <> 21 THEN
		RAISE EXCEPTION 'batch-022 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Audio | El Pitazo contuvo ataque cibernético',
	published_at = DATE '2017-03-09',
	published_at_raw = 'Visible metadata and first-party statement: 9 de marzo de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva y comunicado completo de la víctima inspeccionados',
	source_category = 'official_statement', evidence_purpose = 'primary',
	confidence_level = 'high', language = 'es',
	supported_claims = '["El Pitazo informó un DDoS contra su alojamiento el 9 de marzo", "el proveedor bloqueó preventivamente el acceso para evitar mayor daño", "el 8 de marzo el medio había sufrido desindexación de Google que luego revirtió", "el equipo afirmó que los atacantes no penetraron el portal"]'::jsonb,
	traceability = '["Comunicado directo de la víctima", "La referencia a una acción geolocalizada junto a Plaza Venezuela corresponde a un ataque anterior", "La infraestructura costosa y la capacidad del atacante son evaluaciones del equipo, no atribución independiente"]'::jsonb,
	uncertainty_explanation = 'No publica telemetría, volumen de tráfico, mecanismo de desindexación, duración desglosada ni identidad del operador. Un DDoS de semanas antes no afectó el servicio y es un episodio separado.',
	relevance_explanation = 'Fuente primaria más fuerte para el DDoS reportado, el bloqueo defensivo y la ausencia de penetración del portal.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-el-pitazo-ddos-2017-03-09-1';

UPDATE incident_evidence_sources
SET title = 'Freedom of the press also targeted virtually in Venezuela, where cyberattacks can force independent sites offline',
	published_at = DATE '2017-04-05',
	published_at_raw = 'Visible metadata: April 5, 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, fecha, entrevista y pasajes de El Pitazo inspeccionados',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'en',
	supported_claims = '["el director César Batiz describió dos ataques que mantuvieron al medio fuera de línea unas 17 horas el 9 de marzo", "la primera fase afectó resultados de Google y la segunda fue descrita como un DDoS más potente", "el medio continuó publicando mediante redes sociales"]'::jsonb,
	traceability = '["LatAm Journalism Review del Knight Center", "Incluye entrevista directa con el director de El Pitazo", "Enlaza el comunicado original de la víctima"]'::jsonb,
	uncertainty_explanation = 'La cifra de 17 horas se atribuye al conjunto de dos fases. Direcciones IP de China e Irak no permiten identificar al operador ni demostrar su ubicación.',
	relevance_explanation = 'Corroboración contemporánea con testimonio directo para la cronología, duración aproximada e impacto.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-el-pitazo-ddos-2017-03-09-2';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-el-pitazo-x-839884598746234880',
	'el-pitazo-ddos-2017-03-09', 3,
	'https://x.com/ElPitazoTV/status/839884598746234880',
	'@ElPitazoTV: comunicado sobre la contención del ataque cibernético',
	'El Pitazo (@ElPitazoTV)', DATE '2017-03-09',
	'X snowflake and visible post date: March 9, 2017', transaction_timestamp(),
	'2026-08-31 UTC: estado exacto abierto en el navegador T3; cuenta y texto completos visibles en el título de X',
	'social_media', 'primary', 'high',
	'["la cuenta oficial de El Pitazo publicó que el medio contuvo un ataque cibernético y enlazó el comunicado"]'::jsonb,
	'["Estado exacto 839884598746234880 inspeccionado en navegador real", "Publicación contemporánea de la víctima", "El texto breve no identifica por sí solo DDoS, duración o actor"]'::jsonb,
	'El post sustenta la publicación del comunicado, no la telemetría ni la atribución.',
	'Publicación primaria exacta que fija el reporte público del 9 de marzo.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-el-pitazo-caracaschron-2017-03-12',
	'el-pitazo-ddos-2017-03-09', 4,
	'https://www.caracaschronicles.com/2017/03/12/ddosgemony-civil-society-websites-attack/',
	'DDoSgemony: Civil Society Websites Under Attack',
	'Caracas Chronicles', DATE '2017-03-12',
	'Visible metadata: March 12, 2017', transaction_timestamp(),
	'2026-08-31 UTC: artículo vivo, párrafos 35–40 y enlaces sociales inspeccionados',
	'media_report', 'corroborating', 'high',
	'["atribuye a El Pitazo dos ataques en dos días y unas 17 horas fuera de línea", "describe primero afectación de la indexación de Google y luego un DDoS contenido", "cita a César Batiz diciendo que no pudieron penetrar el sitio"]'::jsonb,
	'["Reporte contemporáneo con entrevista directa a César Batiz", "El rótulo de campaña no sustituye telemetría target-specific", "Las direcciones IP citadas no constituyen atribución"]'::jsonb,
	'No publica registros técnicos y reproduce evaluaciones de la víctima sobre sofisticación. Sus posts exactos de CEV y Correo del Caroní son contexto de otras víctimas.',
	'Corroboración fuerte para el relato de dos fases, 17 horas aproximadas y ausencia de penetración.',
	NULL, 'en', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-el-pitazo-freedomhouse-2017',
	'el-pitazo-ddos-2017-03-09', 5,
	'https://freedomhouse.org/country/venezuela/freedom-net/2017',
	'Venezuela: Freedom on the Net 2017 Country Report',
	'Freedom House', NULL,
	'Freedom on the Net 2017; la página no expone fecha diaria de publicación', transaction_timestamp(),
	'2026-08-31 UTC: informe vivo, sección Technical Attacks y notas 57–62 inspeccionadas',
	'public_record', 'corroborating', 'high',
	'["registra a El Pitazo como objetivo notable de un DDoS en marzo de 2017", "dice que el medio salió de línea para contener el daño", "atribuye los detalles técnicos al comunicado de El Pitazo"]'::jsonb,
	'["Informe institucional retrospectivo", "Corrobora el patrón y la clasificación reportada", "Su detalle target-specific deriva de la declaración de la víctima"]'::jsonb,
	'No aporta telemetría independiente ni identifica actor. La contención defensiva contribuyó a la indisponibilidad.',
	'Corroboración institucional de alto valor con procedencia explícita.',
	NULL, 'en', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-el-pitazo-iapa-2017',
	'el-pitazo-ddos-2017-03-09', 6,
	'https://en.sipiapa.org/notas/1211284-venezuela',
	'Venezuela — IAPA Midyear Meeting 2017',
	'Inter American Press Association', DATE '2017-04-03',
	'IAPA Midyear Meeting, March 31–April 3, 2017', transaction_timestamp(),
	'2026-08-31 UTC: informe vivo y pasajes 106–110 inspeccionados',
	'public_record', 'corroborating', 'high',
	'["registra DDoS contra Caraota Digital y El Pitazo entre el 8 y el 10 de marzo", "sitúa el caso dentro del aumento de ataques reportados por IPYS Venezuela"]'::jsonb,
	'["Informe institucional contemporáneo de libertad de prensa", "Síntesis basada en registros de IPYS", "No contiene artefactos técnicos target-specific"]'::jsonb,
	'El intervalo de campaña no desglosa la hora, duración o mecanismo por fase de El Pitazo.',
	'Corroboración institucional de fecha, víctima y clasificación reportada.',
	NULL, 'en', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-el-pitazo-univision-2017-03-10',
	'el-pitazo-ddos-2017-03-09', 7,
	'https://www.univision.com/noticias/america-latina/medios-y-organizaciones-criticas-a-maduro-sufren-ataques-ciberneticos-en-venezuela',
	'Medios y organizaciones críticas a Maduro sufren ataques cibernéticos en Venezuela',
	'Univision Noticias', DATE '2017-03-10',
	'Fecha contemporánea citada por Freedom House: March 10, 2017', transaction_timestamp(),
	'2026-08-31 UTC: artículo vivo, pasajes 26–37 y tres estados X incrustados inspeccionados',
	'media_report', 'context', 'medium',
	'["reproduce el comunicado de El Pitazo y el post exacto de la cuenta oficial", "sitúa al medio entre los sitios atacados durante la ola de marzo"]'::jsonb,
	'["Reporte contemporáneo de campaña", "El estado de El Pitazo 839884598746234880 fue inspeccionado por separado", "Los estados de Isnardo Bravo 839510794006052864 y SNTP 839302787729080321 corresponden a Caraota Digital y radios de Yaracuy, no a este incidente"]'::jsonb,
	'La nota extrapola una geolocalización de un ataque anterior y presenta sospechas sobre SEBIN/Tareck El Aissami sin evidencia técnica del operador de este evento.',
	'Contexto contemporáneo útil y enlace al post primario, con límites de atribución explícitos.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'El Pitazo reportó desindexación, un DDoS y unas 17 horas de inaccesibilidad (marzo de 2017)',
	description = 'El Pitazo informó que el 8 de marzo de 2017 sufrió una desindexación de Google que luego revirtió y que el 9 de marzo recibió un ataque DDoS contra su alojamiento. El proveedor bloqueó preventivamente el acceso para contener daños mientras el medio continuó informando por redes sociales. Su director, César Batiz, dijo que las dos fases mantuvieron la publicación fuera de línea unas 17 horas y que los atacantes no penetraron el portal. Freedom House, la SIP/IAPA y reportes contemporáneos corroboran el DDoS reportado y la indisponibilidad, pero no publican telemetría independiente. Las IP observadas, una geolocalización mencionada de un ataque anterior y las sospechas políticas no permiten atribuir este evento. No hay evidencia pública de acceso a sistemas internos, exposición de datos ni alteración del contenido del portal.',
	updated_at = transaction_timestamp()
WHERE id = 'el-pitazo-ddos-2017-03-09';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2017-03-08',
	publicly_reported_at = DATE '2017-03-09',
	official_statement_date = DATE '2017-03-09',
	primary_timeline_date = DATE '2017-03-09',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'el-pitazo-ddos-2017-03-09';

UPDATE incident_classifications
SET category = 'availability', subcategory = 'distributed_denial_of_service',
	confidence_level = 'high',
	rationale = 'El comunicado de la víctima, entrevistas directas y dos informes institucionales describen target-specific un DDoS contra El Pitazo. No se publicó telemetría independiente, por lo que el registro conserva el mecanismo como reporte bien corroborado y no como atribución forense.',
	source_id = 'audit-src-el-pitazo-ddos-2017-03-09-1',
	updated_at = transaction_timestamp()
WHERE id = '5740e047-5ce6-47cc-9ece-02401cb3ba09';

UPDATE incident_vectors
SET vector = 'attrition',
	vector_detail = 'DDoS reportado contra el alojamiento del portal, precedido por una fase separada de desindexación de Google. No se publicaron volumen de tráfico, botnet, petición, capa, infraestructura ni mecanismo de desindexación.',
	confidence_level = 'medium',
	source_id = 'audit-src-el-pitazo-ddos-2017-03-09-1',
	updated_at = transaction_timestamp()
WHERE id = '61df87d7-4e2a-4ece-af5f-c0925339bab6';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["portal web público de El Pitazo", "visibilidad del contenido en Google", "acceso al alojamiento durante la contención"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'La desindexación y el DDoS reportados mantuvieron al medio fuera de línea aproximadamente 17 horas en conjunto, según su director. El proveedor bloqueó preventivamente el acceso para contener daños y la redacción continuó mediante redes sociales. La víctima dijo que los atacantes no penetraron el portal. No se reportó exposición de datos ni afectación de sistemas internos.',
	service_disrupted = true, estimated_downtime_hours = 17,
	confidentiality_impacted = NULL, integrity_impacted = NULL,
	availability_impacted = true, data_impacted = false,
	people_impacted = false, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'el-pitazo-ddos-2017-03-09';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'denial_non_critical',
	information_impact = 'unknown', recoverability = 'regular',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'La publicación independiente sufrió unas 17 horas de inaccesibilidad combinada, pero mantuvo cobertura por redes sociales y recuperó la indexación. No hay evidencia de acceso interno, alteración de contenido, exposición de datos o pérdida financiera.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'el-pitazo-ddos-2017-03-09';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2017-03-08',
	event_date_raw = 'Comunicado de El Pitazo: el día anterior al reporte del 9 de marzo',
	event_type = 'discovery',
	description = 'El equipo detectó una desindexación de El Pitazo en Google; el medio informó que el efecto fue revertido, sin publicar el mecanismo técnico.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-el-pitazo-ddos-2017-03-09-1';

INSERT INTO incident_chronology_events (
	id, incident_id, sequence, occurred_at, event_date_raw, event_type,
	description, created_at, updated_at
)
VALUES (
	'audit-event-el-pitazo-ddos-2017-03-09-2',
	'el-pitazo-ddos-2017-03-09', 2, DATE '2017-03-09',
	'Comunicado y post exacto de la víctima: 9 de marzo de 2017',
	'remediation',
	'El Pitazo reportó un DDoS; el proveedor bloqueó preventivamente el acceso para contener daños y el equipo trabajó en restaurar el portal. El director atribuyó unas 17 horas de inaccesibilidad al conjunto de las dos fases.',
	transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_attackers
SET incident_role = 'unknown', attribution_confidence = 'unknown',
	attribution_basis = NULL, claim_source_id = NULL,
	observed_summary = 'No se identificó públicamente al operador. Las IP de China e Irak no determinan ubicación o identidad; la geolocalización junto a Plaza Venezuela correspondía a un ataque anterior y las sospechas políticas no son atribución técnica.',
	updated_at = transaction_timestamp()
WHERE incident_id = 'el-pitazo-ddos-2017-03-09';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://elpitazo.net/pitazo-radio/audio-el-pitazo-contuvo-ataque-cibernetico/',
	missing_evidence_items = '["telemetría, logs o peritaje independiente del DDoS", "mecanismo de desindexación de Google", "desglose exacto de las 17 horas por fase", "volumen, capa e infraestructura del tráfico", "identidad verificable del operador", "informe forense sobre sistemas internos y confidencialidad"]'::jsonb,
	conflicting_evidence_items = '["titulares y resúmenes llaman hackeo al evento, pero la víctima dijo que los atacantes no penetraron el portal", "las 17 horas corresponden al conjunto de dos fases y no se prueban como duración exclusiva del DDoS", "la referencia a Plaza Venezuela describe un ataque anterior, no la procedencia confirmada de este evento", "direcciones IP de China e Irak no establecen atribución"]'::jsonb,
	analyst_notes = '["Las dos fuentes almacenadas y cinco fuentes añadidas fueron inspeccionadas y documentadas individualmente.", "El comunicado de El Pitazo es primario: confirma el DDoS reportado, el bloqueo defensivo y la ausencia de penetración, pero no aporta telemetría.", "LatAm Journalism Review publicó el 5 de abril, no el 1 de marzo; su entrevista con César Batiz sustenta las dos fases y unas 17 horas combinadas.", "El estado exacto de @ElPitazoTV 839884598746234880 se abrió en el navegador T3 y mostró cuenta, texto y fecha; sustenta la publicación del comunicado.", "Caracas Chronicles conserva otra entrevista con Batiz. Sus estados incrustados 840392761320845312 de CEV y 840619130512392192 de Correo del Caroní se abrieron visiblemente y pertenecen a incidentes distintos.", "Freedom House y la SIP/IAPA corroboran institucionalmente el DDoS reportado, pero derivan sus detalles de fuentes de víctima/IPYS.", "Univision incrusta tres posts inspeccionados: El Pitazo 839884598746234880 sí corresponde; Isnardo Bravo 839510794006052864 y SNTP 839302787729080321 son contexto de Caraota y Yaracuy.", "No existe otro incidente El Pitazo del 8–9 de marzo de 2017 en los 360 registros; episodios de 2018 y posteriores son distintos."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_028_el_pitazo',
	updated_at = transaction_timestamp()
WHERE incident_id = 'el-pitazo-ddos-2017-03-09';

DELETE FROM record_translations
WHERE record_id IN (
	'el-pitazo-ddos-2017-03-09',
	'audit-src-el-pitazo-ddos-2017-03-09-1',
	'audit-src-el-pitazo-ddos-2017-03-09-2',
	'5740e047-5ce6-47cc-9ece-02401cb3ba09',
	'61df87d7-4e2a-4ece-af5f-c0925339bab6',
	'audit-event-el-pitazo-ddos-2017-03-09-1'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-022 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='el-pitazo-ddos-2017-03-09') <> 7 THEN RAISE EXCEPTION 'batch-022 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='el-pitazo-ddos-2017-03-09') <> 2 THEN RAISE EXCEPTION 'batch-022 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'el-pitazo-ddos-2017-03-09',
		'audit-src-el-pitazo-ddos-2017-03-09-1',
		'audit-src-el-pitazo-ddos-2017-03-09-2',
		'5740e047-5ce6-47cc-9ece-02401cb3ba09',
		'61df87d7-4e2a-4ece-af5f-c0925339bab6',
		'audit-event-el-pitazo-ddos-2017-03-09-1'
	)) <> 0 THEN RAISE EXCEPTION 'batch-022 stale translations remain'; END IF;
END $$;

COMMIT;
