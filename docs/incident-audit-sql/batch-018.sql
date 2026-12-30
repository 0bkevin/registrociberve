\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'RKbJ30RZbYO-8O5WqWWBV') <> 1 THEN
		RAISE EXCEPTION 'batch-018 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'RKbJ30RZbYO-8O5WqWWBV') <> 5 THEN
		RAISE EXCEPTION 'batch-018 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'RKbJ30RZbYO-8O5WqWWBV') <> 3 THEN
		RAISE EXCEPTION 'batch-018 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'RKbJ30RZbYO-8O5WqWWBV',
		'AXBQS_nW5rpC_pY47uUok', 'X-3NojHv_poClGh5CUP4x',
		'eUpR4hytrcMMvmprOKOgi', 'UzYJIItl02V5x2sAFwU1M',
		'DiOuCaTLckBcfNjceTQha',
		'688c7033-b5ee-44cf-aa34-cddb9a869cef',
		'84407ce4-6384-43ad-ac53-0240bb4d84b5',
		'bHWqVw7mc8llAplCdHumj', 'nWo79V7arcC92P3_2nvSp',
		'_3eLto7UjArUnESqxekB9'
	)) <> 31 THEN
		RAISE EXCEPTION 'batch-018 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET published_at = DATE '2017-02-25',
	published_at_raw = 'IPYS: 25 de febrero de 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página exacta inspeccionada por el propietario Luna; la raíz recibió Cloudflare 403 y revalidó fecha/contenido mediante las citas de Freedom House, CIDH y el informe SNTP',
	source_category = 'media_report', evidence_purpose = 'primary',
	confidence_level = 'high', language = 'es',
	supported_claims = '["IPYS sitúa ataques reiterados entre el 30 de enero y el 3 de febrero de 2017", "el portal de El Cambur estuvo fuera de línea alrededor de dos días", "el administrador Rodolfo Rico dijo que el proxy que generaba imágenes para los mensajes de Twitter quedó afectado durante semanas", "Rico no pudo determinar el origen de las IP porque estaban enmascaradas mediante VPN", "era la tercera ocasión en que el medio reportaba un ataque semejante"]'::jsonb,
	traceability = '["Alerta de IPYS basada en declaraciones directas del administrador de El Cambur", "Freedom House y CIDH citan la misma URL con fecha 25 de febrero", "SNTP preserva independientemente el hecho, la duración y el proxy"]'::jsonb,
	uncertainty_explanation = 'La alerta no publica telemetría, logs, muestra de tráfico ni diagnóstico que identifique DDoS, vulnerabilidad concreta o actor. El origen enmascarado por VPN es un relato del administrador, no atribución técnica.',
	relevance_explanation = 'Fuente primaria-adjacent más detallada y específica del incidente; sustenta la ocurrencia y el impacto, no el método ni la atribución.',
	updated_at = transaction_timestamp()
WHERE id = 'AXBQS_nW5rpC_pY47uUok';

UPDATE incident_evidence_sources
SET title = 'Venezuela: Freedom on the Net 2017 Country Report',
	published_at_raw = 'Freedom House: November 14, 2017',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, pasaje Technical Attacks y nota 58 inspeccionados',
	source_category = 'security_research', evidence_purpose = 'corroborating',
	confidence_level = 'high', language = 'en',
	supported_claims = '["IPYS registró diez ciberataques, incluidos seis DDoS, entre enero y marzo de 2017", "El Cambur aparece entre los medios objetivo y la nota 58 remite a la alerta específica de IPYS del 25 de febrero"]'::jsonb,
	traceability = '["Informe institucional independiente", "La cifra de seis DDoS corresponde al conjunto de diez ataques y no asigna DDoS individualmente a El Cambur", "La evidencia target-specific sigue dependiendo de IPYS"]'::jsonb,
	uncertainty_explanation = 'El texto no dice que el caso individual de El Cambur fuera DDoS ni aporta telemetría o atribución; no debe usarse para sostener la subclasificación DDoS.',
	relevance_explanation = 'Corrobora que el incidente fue incluido en la ola documentada y referencia la fuente específica, con límites explícitos sobre la técnica.',
	updated_at = transaction_timestamp()
WHERE id = 'X-3NojHv_poClGh5CUP4x';

UPDATE incident_evidence_sources
SET title = 'Fuera de línea seis portales informativos por ataques cibernéticos',
	published_at_raw = 'Visible: 20 de febrero de 2019, 09:30 UTC',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, metadatos y cuerpo completo inspeccionados',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low', language = 'es',
	supported_claims = '["documenta ataques DDoS de febrero de 2019 contra El Estímulo, Revista Clímax, Bienmesabe, Urbe Bikini Magazine, Konzapata y Tráfico Visual"]'::jsonb,
	traceability = '["Caso de 2019 con otras seis víctimas", "No menciona El Cambur ni el evento de enero-febrero de 2017"]'::jsonb,
	uncertainty_explanation = 'No es corroboración de este incidente y no permite inferir que El Cambur sufrió DDoS.',
	relevance_explanation = 'Se conserva únicamente como contexto histórico del patrón de indisponibilidad de medios; no sustenta ningún campo target-specific.',
	updated_at = transaction_timestamp()
WHERE id = 'eUpR4hytrcMMvmprOKOgi';

UPDATE incident_evidence_sources
SET title = 'Freedom of the press also targeted virtually in Venezuela, where cyberattacks can force independent sites offline',
	published_at = DATE '2017-04-05',
	published_at_raw = 'Visible metadata: 2017-04-05 17:38:27 UTC',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, metadatos y cuerpo completo inspeccionados',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low', language = 'en',
	supported_claims = '["documenta los ataques de marzo de 2017 contra El Pitazo y el contexto de amenazas a medios independientes", "describe desindexación y DDoS contra El Pitazo, no contra El Cambur"]'::jsonb,
	traceability = '["Knight Center/LatAm Journalism Review", "Entrevistas a El Pitazo e IPYS sobre la ola de ataques", "El cuerpo no menciona El Cambur"]'::jsonb,
	uncertainty_explanation = 'No corrobora a El Cambur, sus fechas, su duración, el proxy ni su vector.',
	relevance_explanation = 'Contexto sectorial solamente; no usar como evidencia target-specific ni para asignar DDoS.',
	updated_at = transaction_timestamp()
WHERE id = 'UzYJIItl02V5x2sAFwU1M';

UPDATE incident_evidence_sources
SET published_at = DATE '2017-03-10',
	published_at_raw = 'Visible metadata: 2017-03-10 21:13:44 -05:00',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, metadatos, cuerpo y tres embeds X exactos inspeccionados',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low', language = 'es',
	supported_claims = '["documenta la ola de marzo de 2017 contra El Pitazo, PROVEA y otras organizaciones", "recoge sospechas políticas no verificadas para esa ola y el total mensual del SNTP"]'::jsonb,
	traceability = '["No menciona El Cambur ni el evento de enero-febrero", "Los tres posts X embebidos pertenecen a El Pitazo, Caraota Digital y una suspensión de emisoras, no a El Cambur"]'::jsonb,
	uncertainty_explanation = 'No corrobora este incidente ni permite trasladar el vector o una sospecha de atribución a El Cambur.',
	relevance_explanation = 'Contexto de libertad de prensa solamente; no sustenta ningún campo target-specific.',
	updated_at = transaction_timestamp()
WHERE id = 'DiOuCaTLckBcfNjceTQha';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-elcambur-sntp-feb2017', 'RKbJ30RZbYO-8O5WqWWBV', 6,
	'https://elnuevopais.net/wp-content/uploads/2017/03/Informe-mensual.-Febrero-2017.-24-casos-de-agresi%C3%B3n-a-la-libertad-de-expresi%C3%B3n-afectaron-a-33-reporteros-y-10-medios-de-comunicaci%C3%B3n.pdf',
	'Informe mensual: febrero de 2017', 'Sindicato Nacional de Trabajadores de la Prensa (SNTP)', DATE '2017-03-07',
	'Metadatos PDF: Created 2017-03-07 15:36:14 UTC', transaction_timestamp(),
	'2026-08-31 UTC: PDF vivo de ocho páginas descargado; metadatos y entrada exacta de El Cambur inspeccionados',
	'public_record', 'corroborating', 'high',
	'["registra el 3 de febrero el ataque a los servidores de El Cambur", "dice que la caída web duró dos días", "dice que el proxy de imágenes enlazadas a Twitter quedó dañado varias semanas", "atribuye el reporte a la propia plataforma digital del medio"]'::jsonb,
	'["Informe contemporáneo del sindicato de prensa", "Corrobora de manera independiente los impactos descritos por IPYS", "No identifica DDoS, otra técnica ni actor"]'::jsonb,
	'La fecha 3 de febrero es la entrada del informe y no una marca técnica inequívoca del inicio; no hay logs o análisis forense.',
	'Corroboración contemporánea de víctima, disponibilidad, duración aproximada, proxy y reporte público.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-elcambur-iachr-rele2017', 'RKbJ30RZbYO-8O5WqWWBV', 7,
	'https://www.oas.org/en/iachr/expression/docs/reports/annual/2017/docs/annexrele.pdf',
	'Annual Report 2017 of the Office of the Special Rapporteur for Freedom of Expression',
	'Inter-American Commission on Human Rights / OAS', DATE '2017-12-31',
	'OEA/Ser.L/V/II. Doc. 210/17, December 31, 2017', transaction_timestamp(),
	'2026-08-31 UTC: página oficial del informe y pasaje 1278/nota 1998 inspeccionados; el servidor PDF negó la descarga directa a la raíz',
	'public_record', 'contradiction', 'high',
	'["el párrafo 1278 incluye a El Cambur entre portales que reportaron ataques basados en otros tipos de vulnerabilidades", "distingue expresamente ese grupo de PROVEA, El Pitazo y Aporrea, que sí reportaron DDoS", "la nota 1998 cita la alerta IPYS de 25 de febrero"]'::jsonb,
	'["Informe autoritativo de la Relatoría Especial de la CIDH", "Fuente secundaria que depende de IPYS para este caso", "La distinción impide clasificar El Cambur como DDoS con la evidencia pública disponible"]'::jsonb,
	'No identifica cuál fue la otra vulnerabilidad ni aporta telemetría; su categorización no prueba un vector concreto.',
	'Fuente de mayor calidad para corregir la subclasificación DDoS y mantener como desconocido el mecanismo de acceso/indisponibilidad.',
	NULL, 'en', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'El Cambur reportó ataques a sus servidores que dejaron el portal fuera de línea (enero-febrero de 2017)',
	description = 'Según una alerta de IPYS basada en el relato del administrador Rodolfo Rico, entre el 30 de enero y el 3 de febrero de 2017 el portal venezolano El Cambur sufrió ataques reiterados contra sus servidores y permaneció fuera de línea alrededor de dos días. Rico indicó que el sistema proxy que generaba imágenes enlazadas a los mensajes de la cuenta oficial del medio quedó afectado durante varias semanas y que no pudo establecer el origen de las IP porque estaban enmascaradas mediante VPN. Un informe contemporáneo del SNTP corrobora la caída de dos días y el daño al proxy. Freedom House incluyó a El Cambur entre diez ciberataques registrados por IPYS, seis de ellos DDoS, pero no asignó esa técnica al caso individual. La Relatoría Especial para la Libertad de Expresión de la CIDH distinguió a El Cambur de los casos DDoS y lo ubicó entre ataques basados en otras vulnerabilidades sin especificar cuál. No hay telemetría, logs, diagnóstico técnico o atribución pública que permitan identificar el vector o actor.',
	updated_at = transaction_timestamp()
WHERE id = 'RKbJ30RZbYO-8O5WqWWBV';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2017-01-30',
	publicly_reported_at = DATE '2017-02-03',
	official_statement_date = DATE '2017-02-03',
	primary_timeline_date = DATE '2017-01-30',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'RKbJ30RZbYO-8O5WqWWBV';

UPDATE incident_classifications
SET category = 'availability', subcategory = 'website_outage_or_take_down',
	confidence_level = 'high',
	rationale = 'IPYS y SNTP sostienen la indisponibilidad de aproximadamente dos días y la afectación prolongada del proxy. Freedom House no asigna DDoS al caso individual y la CIDH lo distingue expresamente de los casos DDoS, por lo que la clasificación se limita al resultado de disponibilidad.',
	source_id = 'audit-src-elcambur-sntp-feb2017', updated_at = transaction_timestamp()
WHERE id = '688c7033-b5ee-44cf-aa34-cddb9a869cef';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Las fuentes hablan de ataques a servidores y de IP enmascaradas mediante VPN, pero no publican telemetría o un diagnóstico del mecanismo. La CIDH los describe como basados en otras vulnerabilidades y no identifica cuál; DDoS/attrition no está demostrado para El Cambur.',
	confidence_level = 'high', source_id = 'audit-src-elcambur-iachr-rele2017',
	updated_at = transaction_timestamp()
WHERE id = '84407ce4-6384-43ad-ac53-0240bb4d84b5';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["portal web público elcambur.com.ve", "proxy que generaba imágenes enlazadas a la cuenta oficial de Twitter"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'IPYS y SNTP reportaron que el portal estuvo fuera de línea aproximadamente dos días y que el proxy de imágenes permaneció afectado durante semanas. No se documentó pérdida o exposición de datos, pero tampoco existe un peritaje público que permita convertir la ausencia de reporte en confirmación forense.',
	service_disrupted = true, estimated_downtime_hours = 48,
	confidentiality_impacted = NULL, integrity_impacted = true,
	availability_impacted = true, data_impacted = false,
	people_impacted = false, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'RKbJ30RZbYO-8O5WqWWBV';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'denial_non_critical',
	information_impact = 'none', recoverability = 'regular',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Un medio digital estuvo inaccesible alrededor de dos días y su proxy de imágenes quedó afectado durante semanas. El impacto a la disponibilidad e integridad funcional es directo, pero no hay evidencia de exposición de información, pérdida financiera o afectación de un servicio crítico.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'RKbJ30RZbYO-8O5WqWWBV';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-01-30',
	event_date_raw = 'IPYS: entre el 30 de enero y el 3 de febrero',
	event_type = 'compromise',
	description = 'Según IPYS, comenzaron los ataques reiterados contra los servidores de El Cambur que produjeron la caída del portal.',
	updated_at = transaction_timestamp()
WHERE id = 'bHWqVw7mc8llAplCdHumj';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-02-03',
	event_date_raw = 'SNTP registra el caso el 3 de febrero; IPYS cierra la ventana ese día',
	event_type = 'remediation',
	description = 'El portal volvió a estar disponible después de aproximadamente dos días; el proxy de imágenes siguió afectado durante varias semanas, según IPYS y SNTP.',
	updated_at = transaction_timestamp()
WHERE id = 'nWo79V7arcC92P3_2nvSp';

UPDATE incident_chronology_events
SET occurred_at = DATE '2017-02-25',
	event_date_raw = 'IPYS: 25 de febrero de 2017',
	event_type = 'disclosure',
	description = 'IPYS Venezuela publicó la alerta con declaraciones del administrador Rodolfo Rico.',
	updated_at = transaction_timestamp()
WHERE id = '_3eLto7UjArUnESqxekB9';

UPDATE incident_attackers
SET incident_role = 'unknown', attribution_confidence = 'unknown',
	attribution_basis = NULL, claim_source_id = NULL,
	observed_summary = 'Rodolfo Rico dijo a IPYS que no pudo determinar el origen de las IP porque estaban enmascaradas mediante VPN. Ninguna fuente identifica un actor de manera verificable; las sospechas políticas sobre otros ataques no se trasladan a este caso.',
	updated_at = transaction_timestamp()
WHERE incident_id = 'RKbJ30RZbYO-8O5WqWWBV';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://ipysvenezuela.org/alerta/medio-digital-cambur-sufrio-ataque-cibernetico/',
	missing_evidence_items = '["telemetría, logs o muestra de tráfico", "diagnóstico del vector o vulnerabilidad", "artefacto directo preservado del portal o proxy", "identidad y ubicación verificables del actor", "detalle técnico de remediación"]'::jsonb,
	conflicting_evidence_items = '["Freedom House agrupa a El Cambur entre diez ataques, seis DDoS, pero no asigna DDoS individualmente", "la CIDH coloca a El Cambur entre casos basados en otras vulnerabilidades, sin especificar cuál", "tres fuentes almacenadas tratan otros incidentes y no corroboran este objetivo"]'::jsonb,
	analyst_notes = '["Las cinco fuentes almacenadas y las dos añadidas fueron inspeccionadas y documentadas individualmente.", "IPYS quedó bloqueado por Cloudflare para la raíz; el propietario Luna inspeccionó la página y raíz revalidó título, fecha y afirmaciones mediante Freedom House, CIDH y SNTP.", "Freedom House corrobora inclusión en la ola, no DDoS target-specific.", "Espacio Público 2019, Knight Center y Univision se conservan como contexto no target-specific con confianza baja.", "El PDF SNTP de ocho páginas confirma la caída y el proxy sin identificar vector.", "El informe oficial CIDH distingue El Cambur de los casos DDoS.", "Univision embebe tres posts X exactos: ElPitazoTV 839884598746234880 e Isnardo Bravo 839510794006052864 fueron visibles en navegador y tratan otros medios; SNTP 839302787729080321 fue visible y trata siete emisoras de Yaracuy. Ninguno prueba este incidente.", "No existe otro incidente El Cambur entre los 360 registros."]'::jsonb,
	review_recommendation = 'retain_with_corrections', verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_024_el_cambur',
	updated_at = transaction_timestamp()
WHERE incident_id = 'RKbJ30RZbYO-8O5WqWWBV';

DELETE FROM record_translations
WHERE record_id IN (
	'RKbJ30RZbYO-8O5WqWWBV',
	'AXBQS_nW5rpC_pY47uUok', 'X-3NojHv_poClGh5CUP4x',
	'eUpR4hytrcMMvmprOKOgi', 'UzYJIItl02V5x2sAFwU1M',
	'DiOuCaTLckBcfNjceTQha',
	'688c7033-b5ee-44cf-aa34-cddb9a869cef',
	'84407ce4-6384-43ad-ac53-0240bb4d84b5',
	'bHWqVw7mc8llAplCdHumj', 'nWo79V7arcC92P3_2nvSp',
	'_3eLto7UjArUnESqxekB9'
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
		RAISE EXCEPTION 'batch-018 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
