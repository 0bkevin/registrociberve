\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'Fa_h1SB76ewehMBM1payZ') <> 1 THEN
		RAISE EXCEPTION 'batch-026 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'Fa_h1SB76ewehMBM1payZ') <> 4 THEN
		RAISE EXCEPTION 'batch-026 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'Fa_h1SB76ewehMBM1payZ') <> 4 THEN
		RAISE EXCEPTION 'batch-026 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'Fa_h1SB76ewehMBM1payZ', '78571841-1d40-476e-bcda-a6395dcfb4b8',
		'25ad1757-a941-4d6d-b8ad-20f3ca0f0b95', 'bhW5ra8IVjQc3znG6MnzQ',
		'oIsijjnQv3VW-fmDjQ_99', 'ie5-oDioMxz57UTliy85j', 'wIz5Wq2gMDZkAs39uFC8x',
		'HxhqfQQJHdDKuG1goV4nY', 'JOVnywyXDZhpxPwwMmPe0',
		'kkGf9hX6d_TlPDrjRnzKL', 'TMLOAcF0GaLgg2G1q-ytL'
	)) <> 33 THEN
		RAISE EXCEPTION 'batch-026 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Cyber-ataque contra COFAVIC',
	published_at = DATE '2017-03-29',
	published_at_raw = 'Fecha visible: 29 de marzo de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz renderizaron la página completa y los pasajes de ambos eventos',
	source_category = 'public_record', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'es',
	supported_claims = '["Front Line Defenders informó que el sitio de COFAVIC fue atacado el 20 de marzo de 2017", "informó que el personal no pudo ver el contenido ni administrar el portal y recuperó el acceso tras aproximadamente cuatro horas con ayuda de especialistas", "registró un ataque similar el 20 de diciembre de 2016 y calificó como creencia la represalia por el informe del 9 de diciembre", "situó el episodio de marzo en la 161.ª sesión de la CIDH y una ola reportada entre el 7 y el 17 de marzo"]'::jsonb,
	traceability = '["Página institucional de Front Line Defenders en español", "La versión inglesa almacenada es una traducción paralela, no corroboración independiente", "No publica telemetría, registros o peritaje", "La versión española usa se cree para el motivo de diciembre"]'::jsonb,
	uncertainty_explanation = 'Fuente institucional fuerte para el relato y la recuperación, no prueba forense del método, operador, indisponibilidad pública exacta o impacto sobre datos. La motivación del evento de diciembre es una creencia atribuida.',
	relevance_explanation = 'Fuente institucional más detallada para los dos episodios y las aproximadamente cuatro horas de recuperación de acceso administrativo en marzo.',
	updated_at = transaction_timestamp()
WHERE id = 'HxhqfQQJHdDKuG1goV4nY';

UPDATE incident_evidence_sources
SET title = 'Cyber-attack on Comité de Familiares de Víctimas de los Sucesos de Febrero-Marzo de 1989 - COFAVIC',
	published_at = DATE '2017-03-29',
	published_at_raw = 'Visible date: 29 March 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz renderizaron la versión inglesa completa',
	source_category = 'public_record', evidence_purpose = 'context',
	confidence_level = 'medium', language = 'en',
	supported_claims = '["versión inglesa paralela del caso de Front Line Defenders sobre los ataques del 20 de diciembre de 2016 y 20 de marzo de 2017", "repite la pérdida de acceso administrativo y recuperación tras aproximadamente cuatro horas", "repite el contexto de la 161.ª sesión de la CIDH"]'::jsonb,
	traceability = '["Traducción institucional paralela de Front Line Defenders", "No es corroboración independiente de la versión española", "La redacción inglesa afirma represalia sin el se cree de la versión española; el registro canónico conserva la cautela española"]'::jsonb,
	uncertainty_explanation = 'No aporta independencia ni evidencia técnica adicional. Su formulación más fuerte sobre el motivo de diciembre no prevalece sobre la versión española cautelosa.',
	relevance_explanation = 'Se conserva para trazabilidad lingüística y contraste de redacción, no como una segunda fuente independiente.',
	updated_at = transaction_timestamp()
WHERE id = 'JOVnywyXDZhpxPwwMmPe0';

UPDATE incident_evidence_sources
SET title = 'Medios alternativos y ONG sufrieron ataques cibernéticos',
	published_at = DATE '2017-03-15',
	published_at_raw = 'Metadatos visibles: publicado 15 de marzo de 2017 a las 17:30:50 UTC; modificado 25 de enero de 2022; el cuerpo incorpora un hecho y estado exacto del 20 de marzo',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz renderizaron el cuerpo, metadatos y estado exacto incrustado',
	source_category = 'public_record', evidence_purpose = 'corroborating',
	confidence_level = 'medium', language = 'es',
	supported_claims = '["dice que COFAVIC informó el lunes 20 de marzo que su página había sido atacada", "preserva el estado exacto de COFAVIC que dice segundo ataque en menos de tres meses, inhabilitación temporal y trabajo de restauración"]'::jsonb,
	traceability = '["Publicación institucional de PROVEA", "El cuerpo incrusta el estado exacto 843907585304616960", "La fecha visible del 15 de marzo precede el hecho incorporado del 20 de marzo y no puede representar la versión final del cuerpo"]'::jsonb,
	uncertainty_explanation = 'La anomalía de fecha indica una actualización posterior sin republicación clara. No respalda cuatro horas, método, autor, impacto sobre datos ni motivo del evento de diciembre.',
	relevance_explanation = 'Corrobora contemporáneamente el reporte primario de COFAVIC, pero el estado exacto añadido es la fuente primaria más fuerte.',
	updated_at = transaction_timestamp()
WHERE id = 'kkGf9hX6d_TlPDrjRnzKL';

UPDATE incident_evidence_sources
SET title = 'Medios de comunicación social y ONG sufren ataques masivos en sus plataformas web',
	published_at = DATE '2017-03-10',
	published_at_raw = 'Fecha visible histórica: 10 de marzo de 2017; anterior al evento COFAVIC del 20 de marzo',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: propietario recibió HTTP 520 y raíz renderizó interposición Cloudflare; el cuerpo target-specific no fue accesible',
	source_category = 'public_record', evidence_purpose = 'context',
	confidence_level = 'low', language = 'es',
	supported_claims = '["documenta el contexto de ataques reportados contra plataformas web de medios y ONG venezolanas antes del episodio de COFAVIC del 20 de marzo"]'::jsonb,
	traceability = '["Alerta histórica de IPYS Venezuela", "La fecha del 10 de marzo demuestra que no puede documentar el evento COFAVIC del 20 de marzo", "La URL es citada por informes posteriores, pero su cuerpo no fue accesible en esta revisión"]'::jsonb,
	uncertainty_explanation = 'No se usa para afirmar un ataque específico contra COFAVIC, método, duración, actor o impacto. Se conserva únicamente como contexto de campaña y procedencia histórica.',
	relevance_explanation = 'Contexto previo de la ola; no evidencia target-specific del episodio del 20 de marzo.',
	updated_at = transaction_timestamp()
WHERE id = 'TMLOAcF0GaLgg2G1q-ytL';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-cofavic-x-843907585304616960',
	'Fa_h1SB76ewehMBM1payZ', 5,
	'https://x.com/COFAVIC/status/843907585304616960',
	'@COFAVIC: segundo ataque en menos de tres meses inhabilitó temporalmente su página',
	'COFAVIC (@COFAVIC)', DATE '2017-03-20',
	'Estado exacto: 20 de marzo de 2017, 3:30 p. m. VET; el embed renderiza 7:30 p. m. UTC',
	transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna abrió el estado exacto en T3; raíz renderizó y examinó visualmente el embed específico con cuenta verificada, texto, timestamp 2017-03-20T19:30:22Z e ID',
	'social_media', 'primary', 'high',
	'["la cuenta oficial de COFAVIC informó que su página web había sido atacada por segunda vez en menos de tres meses", "dijo que el ataque la inhabilitó temporalmente y que trabajaban en su restauración"]'::jsonb,
	'["Estado exacto 843907585304616960", "Cuenta organizacional verificada de la víctima", "Texto preservado por PROVEA"]'::jsonb,
	'Prueba la declaración pública, fecha y afectación temporal, no el mecanismo, actor, duración de cuatro horas, motivo, acceso interno o impacto sobre datos.',
	'Declaración primaria más fuerte para existencia pública, fecha y restauración en curso.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cofavic-joint-2017-03-21',
	'Fa_h1SB76ewehMBM1payZ', 6,
	'https://transparenciave.org/wp-content/uploads/2017/03/Carta-democratica-y-ataques-a-ONG-y-defensores.pdf',
	'Ataques y criminalización contra ONG y personas defensoras que solicitaron la reactivación de la Carta Democrática',
	'Acceso a la Justicia; Acción Solidaria; CDH-UCAB; Cepaz; Civilis; Espacio Público; Laboratorio de Paz; PROVEA; Transparencia Venezuela', DATE '2017-03-21',
	'Carta fechada en Caracas el 21 de marzo de 2017; PDF creado el 22 de marzo de 2017',
	transaction_timestamp(),
	'2026-08-31 UTC: raíz descargó el PDF de ocho páginas, verificó metadatos, pasaje COFAVIC y lista de nueve organizaciones suscriptoras; propietario también lo inspeccionó',
	'public_record', 'corroborating', 'high',
	'["una comunicación contemporánea de nueve ONG dijo que el portal de COFAVIC sufrió ataques el 20 de marzo", "dijo que debió suspenderse varias horas y volvió en línea después de controlar el episodio y resguardar la información"]'::jsonb,
	'["Comunicación contemporánea dirigida a la CIDH", "Nueve organizaciones suscriptoras visibles", "El PDF no publica telemetría ni permite inferir acceso o exposición de información"]'::jsonb,
	'La frase resguardada la información describe una medida/resultado declarado, no prueba forense de ausencia de acceso o exposición. No identifica técnica, actor o duración exacta.',
	'Corroboración institucional contemporánea independiente de Front Line para la fecha, suspensión durante varias horas y retorno en línea.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cofavic-cidh-2017',
	'Fa_h1SB76ewehMBM1payZ', 7,
	'https://www.oea.org/es/cidh/informes/pdfs/venezuela2018-es.pdf',
	'Institucionalidad democrática, estado de derecho y derechos humanos en Venezuela',
	'Comisión Interamericana de Derechos Humanos (CIDH/OEA)', DATE '2017-12-31',
	'OEA/Ser.L/V/II. Doc. 209, 31 de diciembre de 2017; archivo denominado Venezuela2018-es.pdf',
	transaction_timestamp(),
	'2026-08-31 UTC: raíz inspeccionó el PDF oficial parseado y el pasaje/pie de página 38; la descarga directa recibió 403; propietario lo inspeccionó en T3',
	'official_statement', 'context', 'high',
	'["la CIDH dijo haber recibido información sobre el ciberataque al sitio de COFAVIC en el contexto de su participación en la 161.ª sesión", "registró que varias organizaciones reportaron ciberataques entre el 7 y el 17 de marzo de 2017"]'::jsonb,
	'["Informe oficial de la CIDH/OEA", "Pasaje y nota al pie 38 inspeccionados", "La nota cita el llamamiento de Front Line Defenders del 29 de marzo"]'::jsonb,
	'Es una síntesis institucional autorizada pero derivada de Front Line Defenders para este hecho. No aporta método, cuatro horas, autor o impacto técnico independiente.',
	'Confirma el contexto correcto de la 161.ª sesión y el intervalo 7–17 de marzo sin fortalecer la técnica o atribución.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Ciberataques contra el sitio web de COFAVIC (20 de diciembre de 2016 y 20 de marzo de 2017)',
	description = 'El 20 de marzo de 2017, la cuenta oficial de COFAVIC informó que su sitio web había sido atacado por segunda vez en menos de tres meses, quedó temporalmente inhabilitado y estaba en restauración. Front Line Defenders informó que el personal no pudo ver el contenido ni administrar el portal y recuperó el acceso tras aproximadamente cuatro horas con ayuda de especialistas en seguridad digital. Nueve ONG comunicaron contemporáneamente a la CIDH que el portal se suspendió varias horas y luego volvió en línea. Front Line Defenders también registró un ataque similar el 20 de diciembre de 2016 y señaló que se creía que había sido una represalia por un informe de COFAVIC del 9 de diciembre. El ataque de marzo ocurrió en el contexto de la participación de COFAVIC en la 161.ª sesión de la CIDH y de ataques reportados por varias organizaciones entre el 7 y el 17 de marzo. No se identificaron públicamente el método, el operador, acceso a sistemas internos o impacto sobre datos.',
	updated_at = transaction_timestamp()
WHERE id = 'Fa_h1SB76ewehMBM1payZ';

UPDATE incident_date_summaries
SET probable_start_date = NULL,
	publicly_reported_at = DATE '2017-03-20',
	official_statement_date = DATE '2017-03-20',
	primary_timeline_date = DATE '2017-03-20',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'Fa_h1SB76ewehMBM1payZ';

UPDATE incident_classifications
SET category = 'availability', subcategory = 'website_outage_or_take_down',
	confidence_level = 'high',
	rationale = 'El estado oficial de COFAVIC y la comunicación contemporánea de nueve ONG registran inhabilitación o suspensión temporal del portal; Front Line documenta pérdida de acceso administrativo y recuperación. No hay evidencia pública del mecanismo, desfiguración, acceso interno o impacto sobre datos.',
	source_id = 'audit-src-cofavic-x-843907585304616960',
	updated_at = transaction_timestamp()
WHERE id = '78571841-1d40-476e-bcda-a6395dcfb4b8';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Las fuentes describen ataques e inhabilitación temporal del portal, pero no publican el mecanismo inicial o de interrupción; no se infiere DDoS, explotación, malware o robo de credenciales.',
	confidence_level = 'unknown', source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = '25ad1757-a941-4d6d-b8ad-20f3ca0f0b95';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["sitio web público", "acceso administrativo del portal"]'::jsonb,
	exposed_data_types = '[]'::jsonb, exposed_file_types = '[]'::jsonb,
	exposed_record_count = NULL, affected_person_count = NULL,
	impact_description = 'COFAVIC reportó inhabilitación temporal; Front Line Defenders dijo que el personal no pudo ver o administrar el portal y recuperó el acceso tras aproximadamente cuatro horas. Esa duración corresponde a recuperación de acceso administrativo y no a una medición independiente de disponibilidad pública. No se publicó evidencia de acceso interno, exfiltración, filtración o alteración de datos.',
	service_disrupted = true, estimated_downtime_hours = 4,
	confidentiality_impacted = NULL, integrity_impacted = NULL,
	availability_impacted = true, data_impacted = NULL,
	people_impacted = NULL, systems_impacted = true,
	money_impacted = NULL, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'Fa_h1SB76ewehMBM1payZ';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'minimal',
	information_impact = 'unknown', recoverability = 'regular',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Dos episodios reportados de indisponibilidad del mismo portal público de una ONG; en marzo se recuperó el acceso administrativo tras unas cuatro horas. No hay evidencia pública de servicio crítico, acceso interno, pérdida financiera o exposición de datos.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'Fa_h1SB76ewehMBM1payZ';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2016-12-20',
	event_date_raw = 'Front Line Defenders, publicado 29 de marzo de 2017, informa retrospectivamente un ataque similar el 20 de diciembre de 2016',
	event_type = 'claim',
	description = 'Front Line Defenders informó que el sitio de COFAVIC sufrió un ataque similar el 20 de diciembre de 2016 y señaló como creencia que fue una represalia por un informe del 9 de diciembre; no se halló una fuente primaria contemporánea independiente.',
	updated_at = transaction_timestamp()
WHERE id = 'bhW5ra8IVjQc3znG6MnzQ';

UPDATE incident_chronology_events
SET sequence = 2, occurred_at = DATE '2017-03-20',
	event_date_raw = 'Estado exacto de @COFAVIC 843907585304616960: 20 de marzo de 2017, 3:30 p. m. VET',
	event_type = 'claim',
	description = 'La cuenta oficial de COFAVIC informó un segundo ataque en menos de tres meses, inhabilitación temporal del portal y trabajo de restauración; Front Line añadió que el personal no podía ver ni administrar el contenido.',
	updated_at = transaction_timestamp()
WHERE id = 'oIsijjnQv3VW-fmDjQ_99';

UPDATE incident_chronology_events
SET sequence = 3, occurred_at = DATE '2017-03-20',
	event_date_raw = 'Front Line Defenders: recuperación después de aproximadamente cuatro horas; carta de nueve ONG: suspensión durante varias horas',
	event_type = 'remediation',
	description = 'Front Line Defenders informó que COFAVIC recuperó el acceso administrativo tras aproximadamente cuatro horas con ayuda de especialistas; la comunicación de nueve ONG dijo que el portal volvió en línea después de controlar el episodio y resguardar la información.',
	updated_at = transaction_timestamp()
WHERE id = 'ie5-oDioMxz57UTliy85j';

UPDATE incident_chronology_events
SET sequence = 4, occurred_at = DATE '2017-03-29',
	event_date_raw = 'Fecha visible de las páginas institucionales en español e inglés',
	event_type = 'disclosure',
	description = 'Front Line Defenders publicó su caso sobre ambos episodios, la recuperación de marzo y el contexto de la 161.ª sesión de la CIDH.',
	updated_at = transaction_timestamp()
WHERE id = 'wIz5Wq2gMDZkAs39uFC8x';

UPDATE incident_attackers
SET incident_role = 'unknown', attribution_confidence = 'unknown',
	attribution_basis = NULL, claim_source_id = NULL,
	observed_summary = 'No se identificó públicamente al operador ni se publicaron indicadores técnicos o un reclamo de actor. La creencia de represalia para diciembre describe un posible motivo, no una atribución.',
	updated_at = transaction_timestamp()
WHERE incident_id = 'Fa_h1SB76ewehMBM1payZ';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://x.com/COFAVIC/status/843907585304616960',
	missing_evidence_items = '["método técnico y vector", "actor o atribución confirmados", "telemetría o peritaje", "medición independiente de indisponibilidad pública", "evidencia sobre acceso interno, alteración o impacto sobre datos", "fuente primaria contemporánea independiente para el episodio de diciembre"]'::jsonb,
	conflicting_evidence_items = '["la página de PROVEA muestra publicación del 15 de marzo pero su cuerpo incorpora el reporte del 20 de marzo; se registra como actualización temporalmente anómala", "la versión inglesa de Front Line afirma represalia para diciembre mientras la versión española dice se cree; prevalece la formulación cautelosa", "las aproximadamente cuatro horas describen recuperación de acceso administrativo, no una medición independiente de disponibilidad pública", "IPYS es del 10 de marzo y no puede documentar el episodio COFAVIC del 20 de marzo"]'::jsonb,
	analyst_notes = '["Las cuatro filas almacenadas y las tres añadidas fueron revisadas individualmente.", "La raíz renderizó ambas páginas de Front Line, PROVEA y la interposición Cloudflare de IPYS; inspeccionó el PDF conjunto y el pasaje oficial de la CIDH.", "El propietario abrió el estado exacto 843907585304616960 en T3 y la raíz renderizó/inspeccionó visualmente el embed específico con cuenta, texto, timestamp e ID.", "Las páginas española e inglesa de Front Line son una sola fuente institucional bilingüe, no dos corroboradores independientes.", "La carta de nueve ONG es la corroboración contemporánea independiente más fuerte para varias horas y retorno en línea.", "El informe CIDH confirma el contexto de la 161.ª sesión y 7–17 de marzo, pero cita Front Line para el incidente.", "El evento de diciembre se conserva en el registro compuesto con motivación explícitamente calificada.", "No existe otro incidente COFAVIC entre los 360 registros; los demás objetivos de marzo son víctimas distintas."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_032_cofavic',
	updated_at = transaction_timestamp()
WHERE incident_id = 'Fa_h1SB76ewehMBM1payZ';

DELETE FROM record_translations
WHERE record_id IN (
	'Fa_h1SB76ewehMBM1payZ', '78571841-1d40-476e-bcda-a6395dcfb4b8',
	'25ad1757-a941-4d6d-b8ad-20f3ca0f0b95', 'bhW5ra8IVjQc3znG6MnzQ',
	'oIsijjnQv3VW-fmDjQ_99', 'ie5-oDioMxz57UTliy85j', 'wIz5Wq2gMDZkAs39uFC8x',
	'HxhqfQQJHdDKuG1goV4nY', 'JOVnywyXDZhpxPwwMmPe0',
	'kkGf9hX6d_TlPDrjRnzKL', 'TMLOAcF0GaLgg2G1q-ytL'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-026 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='Fa_h1SB76ewehMBM1payZ') <> 7 THEN RAISE EXCEPTION 'batch-026 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='Fa_h1SB76ewehMBM1payZ') <> 4 THEN RAISE EXCEPTION 'batch-026 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'Fa_h1SB76ewehMBM1payZ', '78571841-1d40-476e-bcda-a6395dcfb4b8',
		'25ad1757-a941-4d6d-b8ad-20f3ca0f0b95', 'bhW5ra8IVjQc3znG6MnzQ',
		'oIsijjnQv3VW-fmDjQ_99', 'ie5-oDioMxz57UTliy85j', 'wIz5Wq2gMDZkAs39uFC8x',
		'HxhqfQQJHdDKuG1goV4nY', 'JOVnywyXDZhpxPwwMmPe0',
		'kkGf9hX6d_TlPDrjRnzKL', 'TMLOAcF0GaLgg2G1q-ytL'
	)) <> 0 THEN RAISE EXCEPTION 'batch-026 stale translations remain'; END IF;
END $$;

COMMIT;
