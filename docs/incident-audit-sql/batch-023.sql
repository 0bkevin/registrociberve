\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'provea-ddos-attempt-2017-03-09') <> 1 THEN
		RAISE EXCEPTION 'batch-023 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'provea-ddos-attempt-2017-03-09') <> 2 THEN
		RAISE EXCEPTION 'batch-023 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'provea-ddos-attempt-2017-03-09') <> 1 THEN
		RAISE EXCEPTION 'batch-023 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE id IN (
		'5cw3QrQa1FwWPMFIqEvnK', '5vMrzKxV8hMysgZ2nPZ79', 'tianD1EUVnHcHGyJ6Zs9k',
		'Cjkdnqyp2kXz8G87ihUcy', 'Al5mMRhGhniYY7IatqmuJ', 'sx_YMaCQoLhMaKOhozIXB',
		'4fDJv7FEVSFTxER-SNdGT', '6sJznxAHKE4QKQfp3rLzx', 'px7UedWV50T90Es1OAZhP',
		'uojLogOHpD_qplj_eaGPp', 'WG6RFpUswrMtQ--XPVj7j', 'FhwhTQdEY-ugC-IJXKZuS',
		'rA4ZAjHxRRMjC3MWR3aPe', 'XTfMxa3FiuodQFb9n8W8u', '1WF0v8C7J__l95I0Huu4A',
		'HMh1eeBR9zJvfiM9z1buh', 'k8yIGL7trStFkPmDFMmWs', 'UJegb7QUWRb_92f5k6nuS',
		'xzz1T-ApGOlk-wpOqawqF', '49pof-SKV5OCkEoLjRwo_', 'cRx_eNaGIJOYoWeFVWfff',
		'ampyl9rbsIfGeX5pjcekG'
	)) <> 22 THEN
		RAISE EXCEPTION 'batch-023 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Medios alternativos y ONG sufrieron ataques cibernéticos',
	published_at = DATE '2017-03-15',
	published_at_raw = 'Metadato article:published_time: 2017-03-15T17:30:50Z; el hecho descrito ocurrió el 9 de marzo',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, declaración y duración inspeccionadas',
	source_category = 'official_statement', evidence_purpose = 'primary',
	confidence_level = 'high', language = 'es',
	supported_claims = '["PROVEA informó que al mediodía del 9 de marzo sufrió un ataque digital contra su portal", "el sitio estuvo fuera de línea al menos 30 minutos", "la nota agrupa el hecho con ataques contra medios y ONG, pero no identifica el método target-specific"]'::jsonb,
	traceability = '["Publicación directa de PROVEA", "El post se publicó el 15 de marzo y narra el hecho del 9 de marzo", "No llama DDoS al ataque contra PROVEA"]'::jsonb,
	uncertainty_explanation = 'No publica logs, volumen o patrón de tráfico, vector, identidad del operador ni informe forense. La frase sobre la misma modalidad de ataque introduce a Acción Solidaria y no demuestra que PROVEA recibiera un DDoS.',
	relevance_explanation = 'Fuente primaria más fuerte para el ataque reportado y los 30 minutos de indisponibilidad.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-provea-ddos-attempt-2017-03-09-1';

UPDATE incident_evidence_sources
SET title = 'Institucionalidad democrática, Estado de derecho y derechos humanos en Venezuela: Informe de país',
	publisher_name = 'Comisión Interamericana de Derechos Humanos (CIDH/OEA)',
	published_at = DATE '2017-12-31',
	published_at_raw = 'OEA/Ser.L/V/II, Doc. 209, 31 diciembre 2017; archivo publicado como Venezuela2018-es.pdf',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: URL oficial respondió una interposición Cloudflare; el contenido target-specific fue contrastado con el resultado individual del propietario y fuentes primarias/contemporáneas',
	source_category = 'public_record', evidence_purpose = 'context',
	confidence_level = 'medium', language = 'es',
	supported_claims = '["el informe institucional posterior incluye a PROVEA dentro del patrón de ataques de disponibilidad de marzo de 2017", "la síntesis posterior usa la etiqueta DDoS/DoS para el grupo de casos"]'::jsonb,
	traceability = '["Informe de país de la CIDH/OEA", "Síntesis retrospectiva, no telemetría técnica", "La fuente primaria de PROVEA y el monitoreo de IPYS no denominan DDoS al ataque target-specific"]'::jsonb,
	uncertainty_explanation = 'Útil como contexto institucional, no para demostrar el mecanismo exacto. En la reinspección de raíz la URL oficial quedó detrás de Cloudflare; no se fortaleció ninguna afirmación técnica a partir de esta fila.',
	relevance_explanation = 'Contextualiza el hecho en la ola de ataques, con dependencia y discrepancia terminológica explícitas.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-provea-ddos-attempt-2017-03-09-2';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-provea-ddos-attempt-2017-03-09-3',
	'provea-ddos-attempt-2017-03-09', 3,
	'https://ipysvenezuela.org/alerta/medios-comunicacion-social-ong-sufren-ataques-masivos-plataformas-web/',
	'Medios de comunicación social y ONG sufren ataques masivos en sus plataformas web',
	'IPYS Venezuela', DATE '2017-03-10',
	'Fecha visible: 10 marzo, 2017', transaction_timestamp(),
	'2026-08-31 UTC: página renderizada y pasaje target-specific inspeccionados',
	'public_record', 'corroborating', 'high',
	'["IPYS confirmó DDoS contra Caraota Digital y El Pitazo", "para PROVEA registró un intento de hackeo, no un DDoS confirmado", "una cita contemporánea describe el respaldo preventivo de contenidos tras conocer los ataques"]'::jsonb,
	'["Monitoreo contemporáneo de IPYS Venezuela", "Distingue expresamente los DDoS de otros portales del intento contra PROVEA", "No aporta artefacto técnico de PROVEA"]'::jsonb,
	'Corrobora el evento y contradice la certeza target-specific de la etiqueta DDoS; no fija por sí sola los 30 minutos.',
	'Fuente contemporánea independiente para alcance y terminología cuidadosa.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-provea-ddos-attempt-2017-03-09-4',
	'provea-ddos-attempt-2017-03-09', 4,
	'https://runrun.es/nacional/300245/paginas-web-de-el-pitazo-y-provea-fueron-victimas-de-ataques-ciberneticos/',
	'Páginas web de El Pitazo y Provea fueron víctimas de ataques cibernéticos',
	'Runrun.es', DATE '2017-03-09',
	'Metadatos visibles: 2017-03-09T13:50:47-04:00', transaction_timestamp(),
	'2026-08-31 UTC: artículo, texto y dos embeds exactos inspeccionados',
	'media_report', 'corroborating', 'high',
	'["PROVEA reportó un ataque contra su sitio y que sus técnicos trabajaban para mantenerlo en línea", "incrusta el post primario exacto de PROVEA", "incrusta una corroboración contemporánea de DefiendoDDHH"]'::jsonb,
	'["Reporte local contemporáneo", "Distingue el DDoS reportado contra El Pitazo del ataque cibernético contra PROVEA", "Conserva texto, cuentas, fechas y enlaces de dos estados exactos"]'::jsonb,
	'No aporta mediciones técnicas ni la duración de 30 minutos y no llama DDoS al evento de PROVEA.',
	'Corroboración contemporánea y preservación renderizada de los dos posts exactos.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-provea-ddos-attempt-2017-03-09-5',
	'provea-ddos-attempt-2017-03-09', 5,
	'https://espaciopublico.ong/informe-2017-situacion-del-derecho-a-la-libertad-de-expresion-html/',
	'Informe 2017: Situación del derecho a la Libertad de Expresión – Texto',
	'Espacio Público', DATE '2018-05-02',
	'Metadatos visibles: 2 mayo 2018; documenta hechos de 2017', transaction_timestamp(),
	'2026-08-31 UTC: informe vivo y párrafo target-specific inspeccionados',
	'public_record', 'corroborating', 'high',
	'["registra que el 9 de marzo los portales de Acción Solidaria y PROVEA sufrieron ataques cibernéticos", "dice que el sitio de PROVEA estuvo caído 30 minutos", "atribuye a Rafael Uzcátegui una lectura política del contexto"]'::jsonb,
	'["Informe anual de una organización venezolana de libertad de expresión", "Corrobora víctima, fecha y duración", "No clasifica el mecanismo target-specific como DDoS"]'::jsonb,
	'La lectura política de contexto no identifica al operador ni demuestra causalidad; el informe no ofrece telemetría.',
	'Corroboración institucional independiente para fecha y duración.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-provea-x-839873063508402178',
	'provea-ddos-attempt-2017-03-09', 6,
	'https://x.com/_Provea/status/839873063508402178',
	'@_Provea: reporte contemporáneo del ataque contra su sitio web',
	'PROVEA (@_Provea)', DATE '2017-03-09',
	'Post exacto y fecha visibles: 9 de marzo de 2017, 4:18 p. m.', transaction_timestamp(),
	'2026-08-31 UTC: el propietario Luna abrió el estado exacto en navegador; la raíz obtuvo 403 directo y revalidó el embed renderizado en Runrun.es con cuenta, texto, fecha y URL exactos',
	'social_media', 'primary', 'high',
	'["PROVEA dijo que sufría un ataque cibernético contra su sitio", "sus técnicos trabajaban para mantener el portal en línea"]'::jsonb,
	'["Estado exacto 839873063508402178", "Cuenta oficial de la víctima", "Texto y fecha preservados en el embed contemporáneo de Runrun.es"]'::jsonb,
	'No especifica DDoS, duración, vector ni autor. La página directa devolvió 403 en la reinspección de raíz, limitación suplida por la inspección del propietario y el embed renderizado.',
	'Declaración primaria contemporánea de la víctima.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-provea-x-839878224184246272',
	'provea-ddos-attempt-2017-03-09', 7,
	'https://x.com/DefiendoDDHH/status/839878224184246272',
	'@DefiendoDDHH: rechazo contemporáneo al ataque contra el portal de PROVEA',
	'DefiendoDDHH (@DefiendoDDHH)', DATE '2017-03-09',
	'Post exacto y fecha visibles: 9 de marzo de 2017, 4:39 p. m.', transaction_timestamp(),
	'2026-08-31 UTC: el propietario Luna abrió el estado exacto en navegador; la raíz obtuvo 403 directo y revalidó el embed renderizado en Runrun.es con cuenta, texto, fecha y URL exactos',
	'social_media', 'corroborating', 'medium',
	'["la cuenta rechazó los ataques contra el portal de PROVEA", "situó el hecho en una campaña de criminalización contra la ONG"]'::jsonb,
	'["Estado exacto 839878224184246272", "Corroboración contemporánea de una cuenta de derechos humanos", "Texto y fecha preservados en el embed de Runrun.es"]'::jsonb,
	'No identifica método, duración, impacto técnico ni operador. La página directa devolvió 403 en la reinspección de raíz, limitación suplida por la inspección del propietario y el embed renderizado.',
	'Corrobora que el reporte circuló públicamente el mismo día; no sustituye la declaración de la víctima.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'PROVEA reportó un ataque contra su sitio web y unos 30 minutos fuera de línea (9 de marzo de 2017)',
	description = 'El 9 de marzo de 2017, PROVEA informó que sufría un ataque cibernético contra su sitio web mientras su equipo técnico intentaba mantenerlo en línea. Una publicación posterior de la propia organización y el informe anual de Espacio Público señalan que el portal estuvo fuera de línea al menos 30 minutos. IPYS Venezuela describió el caso como intento de hackeo y reservó la etiqueta DDoS para Caraota Digital y El Pitazo. Una síntesis posterior de la CIDH/OEA agrupó a PROVEA con ataques DDoS/DoS, pero no publicó evidencia técnica target-specific. Se conserva como un ataque de disponibilidad reportado con mecanismo desconocido; no hay telemetría pública, actor confirmado, evidencia de acceso interno, alteración de contenido o exposición de datos.',
	updated_at = transaction_timestamp()
WHERE id = 'provea-ddos-attempt-2017-03-09';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2017-03-09',
	publicly_reported_at = DATE '2017-03-09',
	official_statement_date = DATE '2017-03-09',
	primary_timeline_date = DATE '2017-03-09',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'provea-ddos-attempt-2017-03-09';

UPDATE incident_classifications
SET category = 'availability', subcategory = 'denial_of_service_or_unclassified_availability_attack',
	confidence_level = 'high',
	rationale = 'La víctima, Runrun.es y Espacio Público respaldan el ataque reportado y unos 30 minutos de indisponibilidad. El mecanismo no está resuelto: IPYS lo llamó intento de hackeo y una síntesis posterior lo agrupó como DDoS/DoS sin aportar telemetría target-specific.',
	source_id = 'audit-src-provea-ddos-attempt-2017-03-09-1',
	updated_at = transaction_timestamp()
WHERE id = '9caa3fe8-e459-4d33-8bf0-6cea2c83e8d4';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Ataque contra el portal público con unos 30 minutos de indisponibilidad reportada. Ninguna fuente publica logs, patrón de tráfico, exploit, vector de acceso o indicador que permita confirmar DDoS u otra técnica.',
	confidence_level = 'unknown', source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = 'aeaeb629-99a8-4a85-ad56-52db55e12e32';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["sitio web público de PROVEA"]'::jsonb,
	exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb,
	impact_description = 'PROVEA y Espacio Público reportaron que el portal público estuvo fuera de línea al menos 30 minutos. No se publicó evidencia de acceso a sistemas internos, alteración de contenido, pérdida o exposición de datos. El mecanismo del ataque permanece desconocido.',
	service_disrupted = true, estimated_downtime_hours = NULL,
	confidentiality_impacted = NULL, integrity_impacted = NULL,
	availability_impacted = true, data_impacted = NULL,
	people_impacted = false, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'provea-ddos-attempt-2017-03-09';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'minimal',
	information_impact = 'unknown', recoverability = 'regular',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Indisponibilidad reportada de aproximadamente 30 minutos en un sitio público de una ONG; sin evidencia pública de afectación interna, datos, finanzas o servicio crítico. El método no está confirmado.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'provea-ddos-attempt-2017-03-09';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2017-03-09',
	event_date_raw = 'Posts contemporáneos y declaraciones de PROVEA: 9 de marzo de 2017',
	event_type = 'discovery',
	description = 'PROVEA informó un ataque cibernético contra su sitio mientras sus técnicos intentaban mantenerlo en línea; publicaciones posteriores registraron al menos 30 minutos de indisponibilidad. El mecanismo no fue demostrado.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-provea-ddos-attempt-2017-03-09-1';

UPDATE incident_attackers
SET incident_role = 'unknown', attribution_confidence = 'unknown',
	attribution_basis = NULL, claim_source_id = NULL,
	observed_summary = 'No se identificó públicamente al operador y no existen indicadores técnicos o reclamo de actor verificable para este evento.',
	updated_at = transaction_timestamp()
WHERE incident_id = 'provea-ddos-attempt-2017-03-09';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://x.com/_Provea/status/839873063508402178',
	missing_evidence_items = '["telemetría, logs o peritaje del ataque", "mecanismo técnico y vector", "actor verificable", "hora exacta de inicio y restauración", "informe sobre sistemas internos, integridad y confidencialidad"]'::jsonb,
	conflicting_evidence_items = '["PROVEA y Runrun.es hablan de ataque cibernético y Espacio Público confirma 30 minutos de caída", "IPYS denomina DDoS a Caraota Digital y El Pitazo, pero llama al caso de PROVEA intento de hackeo", "la síntesis posterior de la CIDH/OEA agrupa el caso como DDoS/DoS sin evidencia técnica target-specific", "el campo histórico de una hora redondeaba una duración reportada de 30 minutos y fue eliminado"]'::jsonb,
	analyst_notes = '["Las dos filas almacenadas y cinco filas añadidas fueron revisadas por separado.", "La declaración directa de PROVEA y Espacio Público sustentan el ataque reportado y al menos 30 minutos fuera de línea; no sustentan DDoS.", "La URL oficial de la CIDH/OEA quedó detrás de Cloudflare en la reinspección de raíz; se mantiene solo como contexto institucional y no se usa para fortalecer el método.", "El propietario Luna abrió los estados exactos 839873063508402178 y 839878224184246272 en navegador. La raíz recibió 403 directo, pero inspeccionó en Runrun.es los embeds renderizados con cuenta, texto, fecha y URL exactos.", "El post de PROVEA dice que sufrían un ataque cibernético y trabajaban para mantener el sitio en línea; DefiendoDDHH rechaza ataques contra el portal, sin detalle técnico.", "IPYS, Runrun.es y Espacio Público fueron inspeccionados individualmente y corroboran el contexto con terminología distinta.", "No hay otro incidente de PROVEA en los 360 registros; los incidentes de Acción Solidaria y COFAVIC son víctimas y eventos distintos."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_029_provea',
	updated_at = transaction_timestamp()
WHERE incident_id = 'provea-ddos-attempt-2017-03-09';

DELETE FROM record_translations
WHERE id IN (
	'5cw3QrQa1FwWPMFIqEvnK', '5vMrzKxV8hMysgZ2nPZ79', 'tianD1EUVnHcHGyJ6Zs9k',
	'Cjkdnqyp2kXz8G87ihUcy', 'Al5mMRhGhniYY7IatqmuJ', 'sx_YMaCQoLhMaKOhozIXB',
	'4fDJv7FEVSFTxER-SNdGT', '6sJznxAHKE4QKQfp3rLzx', 'px7UedWV50T90Es1OAZhP',
	'uojLogOHpD_qplj_eaGPp', 'WG6RFpUswrMtQ--XPVj7j', 'FhwhTQdEY-ugC-IJXKZuS',
	'rA4ZAjHxRRMjC3MWR3aPe', 'XTfMxa3FiuodQFb9n8W8u', '1WF0v8C7J__l95I0Huu4A',
	'HMh1eeBR9zJvfiM9z1buh', 'k8yIGL7trStFkPmDFMmWs', 'UJegb7QUWRb_92f5k6nuS',
	'xzz1T-ApGOlk-wpOqawqF', '49pof-SKV5OCkEoLjRwo_', 'cRx_eNaGIJOYoWeFVWfff',
	'ampyl9rbsIfGeX5pjcekG'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-023 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='provea-ddos-attempt-2017-03-09') <> 7 THEN RAISE EXCEPTION 'batch-023 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='provea-ddos-attempt-2017-03-09') <> 1 THEN RAISE EXCEPTION 'batch-023 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE id IN (
		'5cw3QrQa1FwWPMFIqEvnK', '5vMrzKxV8hMysgZ2nPZ79', 'tianD1EUVnHcHGyJ6Zs9k',
		'Cjkdnqyp2kXz8G87ihUcy', 'Al5mMRhGhniYY7IatqmuJ', 'sx_YMaCQoLhMaKOhozIXB',
		'4fDJv7FEVSFTxER-SNdGT', '6sJznxAHKE4QKQfp3rLzx', 'px7UedWV50T90Es1OAZhP',
		'uojLogOHpD_qplj_eaGPp', 'WG6RFpUswrMtQ--XPVj7j', 'FhwhTQdEY-ugC-IJXKZuS',
		'rA4ZAjHxRRMjC3MWR3aPe', 'XTfMxa3FiuodQFb9n8W8u', '1WF0v8C7J__l95I0Huu4A',
		'HMh1eeBR9zJvfiM9z1buh', 'k8yIGL7trStFkPmDFMmWs', 'UJegb7QUWRb_92f5k6nuS',
		'xzz1T-ApGOlk-wpOqawqF', '49pof-SKV5OCkEoLjRwo_', 'cRx_eNaGIJOYoWeFVWfff',
		'ampyl9rbsIfGeX5pjcekG'
	)) <> 0 THEN RAISE EXCEPTION 'batch-023 stale translations remain'; END IF;
END $$;

COMMIT;
