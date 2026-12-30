\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = '-fswzO0QKCpF_Z6Y2QZK0') <> 1 THEN
		RAISE EXCEPTION 'batch-014 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0') <> 8 THEN
		RAISE EXCEPTION 'batch-014 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_victims WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0') <> 2 THEN
		RAISE EXCEPTION 'batch-014 victim precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0') <> 5 THEN
		RAISE EXCEPTION 'batch-014 chronology precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'-fswzO0QKCpF_Z6Y2QZK0',
		'BX-S6rpxc4D3u4XPGuG61', 'CObIogXCjHsPPbE5tvrza',
		'Bg2W9n97cqXykvyXjw_D9', 'mor4c5MGmOvOvDM0U54RA',
		'vo8AnKeZLJ7urmqcrNj9R', 'QVNIa59qVIIDx6WALf6XT',
		'OXdEkOvcC5yOBGOqU1C4p', '6mAHewqxmJOhKWJSPnGhe',
		'32765fa5-f696-46cd-9cb6-b5e5cba74a5a',
		'9d7c039e-0517-44b2-b147-a87dd08546db',
		'TT2F5ky1zABX1QDgqCWF9', 'PDavQNJczMIGUpJsOznRo',
		'Gq4Bxwi_ndaxyNBLY1B0d', 'O-sya8NL7dVq4soVF-yzO',
		'GmUH63fRKufjlua7OpZvi'
	)) <> 52 THEN
		RAISE EXCEPTION 'batch-014 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = 'Servicio perteneciente a Google confirma uno de los ataques contra Cantv el viernes pasado',
	published_at = DATE '2016-12-06',
	published_at_raw = 'Metadatos visibles: 2016-12-06T15:57:12-04:00',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, metadatos, texto y captura de Digital Attack Map inspeccionados',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'medium',
	supported_claims = '["Alba Ciudad observó en Digital Attack Map tráfico anómalo hacia Venezuela el 2 de diciembre a las 18:27 GMT", "la visualización mostrada indica 5.559 Mbps durante aproximadamente seis minutos y origen rotulado Hong Kong", "el autor relacionó esa observación con el reporte posterior de CANTV y separó la falla de CrediCard"]'::jsonb,
	traceability = '["Artículo de Luigino Bracci publicado cuatro días después", "Captura de una visualización agregada/anónima de Digital Attack Map", "La FAQ oficial del mapa advierte que sus datos no identifican víctimas ni atacantes y pueden omitir o clasificar incorrectamente eventos"]'::jsonb,
	uncertainty_explanation = 'La visualización no identifica a CANTV, PDVSA ni la IP 200.11.137.56 y no constituye confirmación independiente del objetivo. El país de origen mostrado tampoco identifica al operador del tráfico.',
	relevance_explanation = 'Retener como contexto para la observación de tráfico y su hora/volumen aparentes, no como prueba autónoma de víctima, objetivo o atribución.',
	updated_at = transaction_timestamp()
WHERE id = 'BX-S6rpxc4D3u4XPGuG61';

UPDATE incident_evidence_sources
SET published_at = DATE '2016-12-03',
	published_at_raw = 'Metadatos visibles: 2016-12-03T17:31:37-04:00',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, entrevista/transcripción, videos y afirmaciones técnicas inspeccionados',
	source_category = 'official_statement', evidence_purpose = 'primary',
	confidence_level = 'high',
	supported_claims = '["Manuel Fernández informó que LANautilus notificó el 2 de diciembre una denegación de servicio dirigida a 200.11.137.56", "dijo que tráfico de múltiples direcciones saturó un circuito y afectó otros dos de treinta enlaces internacionales de 10 Gbps", "estimó que cerca de 7% del tráfico sufrió ralentización o suspensión breve antes de normalizarse", "aclaró que la IP estaba asignada a PDVSA pero era usada por un servidor del Correo del Orinoco y que sin análisis forense no podía concluirse un ataque contra PDVSA", "separó expresamente el evento de la falla de CrediCard y de la red interbancaria"]'::jsonb,
	traceability = '["Entrevista contemporánea al presidente de CANTV, Manuel Fernández", "Reproduce el aviso atribuido al proveedor internacional LANautilus/Telecom Italia", "No incluye el mensaje original del proveedor, telemetría, registros de tráfico ni informe forense"]'::jsonb,
	uncertainty_explanation = 'Es una declaración oficial de la víctima/proveedora, no una publicación de los registros técnicos subyacentes. No confirma que PDVSA o Correo del Orinoco fueran comprometidos ni identifica al actor.',
	relevance_explanation = 'Fuente primaria más fuerte para el reporte de CANTV, el alcance limitado en sus enlaces y la separación de CrediCard.',
	updated_at = transaction_timestamp()
WHERE id = 'CObIogXCjHsPPbE5tvrza';

UPDATE incident_evidence_sources
SET published_at_raw = 'Metadatos visibles: 2016-12-02',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, cuerpo y declaraciones políticas sobre CrediCard inspeccionados',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low',
	supported_claims = '["documenta la interrupción separada de CrediCard y las declaraciones de Nicolás Maduro del 2 de diciembre", "recoge que CrediCard atribuyó su problema a una falla técnica"]'::jsonb,
	traceability = '["Reporte de Alba Ciudad sobre el sistema de pagos", "No aporta evidencia sobre los enlaces internacionales de CANTV, la IP 200.11.137.56 ni el aviso de LANautilus"]'::jsonb,
	uncertainty_explanation = 'Las acusaciones de golpe económico y ataque contra pagos son afirmaciones políticas sin prueba técnica publicada y corresponden a un evento que CANTV separó de su denegación de servicio.',
	relevance_explanation = 'Retener únicamente como contexto que impide mezclar la falla de CrediCard con este incidente de CANTV.',
	updated_at = transaction_timestamp()
WHERE id = 'Bg2W9n97cqXykvyXjw_D9';

UPDATE incident_evidence_sources
SET published_at_raw = 'Metadatos visibles: 4 diciembre 2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, autoría, fecha y cuerpo completo inspeccionados',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low',
	supported_claims = '["reproduce denuncias de Nicolás Maduro sobre la interrupción bancaria y CrediCard", "describe problemas en pagos y efectivo como un evento separado"]'::jsonb,
	traceability = '["Reporte de Resumen Latinoamericano sobre banca y pagos", "No menciona el aviso de LANautilus, la IP 200.11.137.56 ni el impacto limitado en enlaces de CANTV"]'::jsonb,
	uncertainty_explanation = 'La atribución a Estados Unidos o al Departamento del Tesoro es una acusación política no sustentada con evidencia técnica y no debe trasladarse al incidente de CANTV.',
	relevance_explanation = 'Contexto del evento bancario simultáneo; no corrobora la denegación de servicio de CANTV ni atribución alguna.',
	updated_at = transaction_timestamp()
WHERE id = 'mor4c5MGmOvOvDM0U54RA';

UPDATE incident_evidence_sources
SET published_at_raw = 'Metadatos visibles: 23:25 GMT, 2 diciembre 2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, cuerpo, imágenes y cinco statuses X incrustados inspeccionados; cada status exacto se abrió en T3 Preview',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low',
	supported_claims = '["reporta la falla de CrediCard, cajeros y puntos de venta del 2 de diciembre", "preserva comunicaciones y reacciones contemporáneas sobre el sistema de pagos"]'::jsonb,
	traceability = '["Reporte contemporáneo de Sputnik Mundo", "Los statuses exactos de @LuisCarlos, @VTVcanal8, @credicardvzla, @VillegasPoljak y @NicolasMaduro fueron abiertos individualmente en navegador", "Ningún status aporta evidencia del aviso de LANautilus o del tráfico en enlaces de CANTV"]'::jsonb,
	uncertainty_explanation = 'Las atribuciones políticas y geográficas no están respaldadas por telemetría. El status histórico de CrediCard redirige a @credicardvzla y su texto no fue visible en el título/DOM, por lo que se conserva la limitación y se usa la imagen/texto preservado por el artículo.',
	relevance_explanation = 'Contexto contemporáneo de la falla bancaria separada; no es prueba del incidente de CANTV.',
	updated_at = transaction_timestamp()
WHERE id = 'vo8AnKeZLJ7urmqcrNj9R';

UPDATE incident_evidence_sources
SET published_at = DATE '2016-12-07',
	published_at_raw = 'Fecha visible: 7 diciembre 2016; vía Panorama',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: página viva, fecha, atribución editorial y cuerpo inspeccionados',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["reproduce la afirmación de Manuel Fernández de que el 2 de diciembre hubo un ataque", "describe ralentizaciones y relaciona de manera general la infraestructura de CANTV con servicios de CrediCard"]'::jsonb,
	traceability = '["Nota de Diario República atribuida a Panorama", "Publicada cuatro días después de la declaración detallada de CANTV", "No incluye el aviso de LANautilus, la IP o registros técnicos"]'::jsonb,
	uncertainty_explanation = 'Es una repetición secundaria y menos precisa; su discusión de CrediCard no prueba una relación causal con la denegación de servicio de CANTV.',
	relevance_explanation = 'Corroboración secundaria del reporte público de CANTV, con alcance técnico limitado.',
	updated_at = transaction_timestamp()
WHERE id = 'QVNIa59qVIIDx6WALf6XT';

UPDATE incident_evidence_sources
SET title = 'Digital Attack Map confirma uno de los ataques contra Venezuela el viernes pasado',
	published_at = DATE '2016-12-06',
	published_at_raw = 'Fecha visible en navegador: 06/12/2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: curl recibió 403/Cloudflare; página exacta abierta en T3 Preview, título, fecha y cifra 5.559 Mbps visibles',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low',
	supported_claims = '["republica la observación de Luigino Bracci sobre tráfico mostrado por Digital Attack Map el 2 de diciembre", "muestra la cifra de 5.559 Mbps y duración aproximada de seis minutos"]'::jsonb,
	traceability = '["Reedición en Aporrea del artículo de Alba Ciudad", "Página inspeccionada en navegador pese al bloqueo de Cloudflare", "No es corroboración editorial ni técnica independiente"]'::jsonb,
	uncertainty_explanation = 'La fuente depende del mismo autor y la misma captura que Alba Ciudad. Digital Attack Map no identifica víctimas ni atacantes, por lo que no confirma CANTV o PDVSA como objetivo.',
	relevance_explanation = 'Retener como republicación/contexto, no sumar como confirmación independiente.',
	updated_at = transaction_timestamp()
WHERE id = 'OXdEkOvcC5yOBGOqU1C4p';

UPDATE incident_evidence_sources
SET published_at_raw = 'Fecha visible: 5 diciembre 2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-31 UTC: URL almacenada presenta desafío Cloudflare; versión canónica heredada en es.panampost.com, autoría, fecha y cuerpo inspeccionados',
	source_category = 'media_report', evidence_purpose = 'context',
	confidence_level = 'low',
	supported_claims = '["reporta la detención de tres trabajadores de CrediCard y las explicaciones contrapuestas sobre la falla de pagos", "preserva la versión de CrediCard de una falla técnica frente a acusaciones oficiales"]'::jsonb,
	traceability = '["Nota de Karina Martín, PanAm Post, 5 diciembre 2016", "La URL almacenada no supera actualmente Cloudflare; el contenido se verificó en la versión canónica heredada es.panampost.com", "No contiene evidencia del incidente en enlaces de CANTV"]'::jsonb,
	uncertainty_explanation = 'Las detenciones y alegaciones corresponden a CrediCard. La nota no prueba un ataque contra el sistema de pagos ni aporta telemetría o atribución para CANTV.',
	relevance_explanation = 'Retener solo como contexto de la controversia sobre el evento separado de CrediCard.',
	updated_at = transaction_timestamp()
WHERE id = '6mAHewqxmJOhKWJSPnGhe';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-cantv-dam-faq-2016', '-fswzO0QKCpF_Z6Y2QZK0', 9,
	'https://digitalattackmap.com/faq/',
	'Digital Attack Map — FAQ', 'Digital Attack Map', NULL,
	'Página oficial sin fecha de publicación visible; copyright 2020 en la versión inspeccionada',
	transaction_timestamp(), '2026-08-31 UTC: FAQ oficial viva y completa inspeccionada',
	'public_record', 'contradiction', 'high',
	'["explica que los datos del mapa son anónimos y no contienen identidad de víctima o atacante", "advierte que el mapa es incompleto y puede identificar o excluir ataques incorrectamente", "aclara que el país de origen del tráfico no equivale a ubicación del atacante y que las noticias se correlacionan solo por tiempo"]'::jsonb,
	'["FAQ oficial del producto Digital Attack Map", "Limitaciones metodológicas declaradas por el propio proveedor", "Aplicable directamente a la interpretación de la captura usada por Alba Ciudad y Aporrea"]'::jsonb,
	'La FAQ actual describe las limitaciones del producto; no conserva por sí sola el dato histórico exacto del 2 de diciembre de 2016.',
	'Fuente autoritativa para impedir que la visualización anónima sea presentada como confirmación de CANTV, PDVSA, origen o autoría.',
	NULL, 'en', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cantv-freedom-house-2017', '-fswzO0QKCpF_Z6Y2QZK0', 10,
	'https://freedomhouse.org/country/venezuela/freedom-net/2017',
	'Freedom on the Net 2017 — Venezuela', 'Freedom House', DATE '2017-11-14',
	'Informe Freedom on the Net 2017; página fechada 14 noviembre 2017',
	transaction_timestamp(), '2026-08-31 UTC: página oficial viva y pasaje exacto sobre CANTV inspeccionados',
	'public_record', 'corroborating', 'high',
	'["resume que el presidente de CANTV reportó una denegación de servicio que afectó brevemente el internet", "señala que CANTV dijo que el evento no estaba relacionado con tarjetas de crédito ni cajeros", "advierte que los hechos no quedaron suficientemente aclarados y no hubo investigación independiente"]'::jsonb,
	'["Síntesis institucional independiente de Freedom House", "Corrobora el reporte público y preserva explícitamente sus límites", "No incluye telemetría propia ni identifica a PDVSA como víctima"]'::jsonb,
	'Es una síntesis retrospectiva y no una investigación técnica; confirma que el reporte existió, no la mecánica ni el objetivo exactos.',
	'Corroboración independiente de alta calidad para el reporte de afectación breve y la separación de CrediCard.',
	NULL, 'en', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'CANTV reportó una denegación de servicio que ralentizó brevemente enlaces internacionales (2 de diciembre de 2016)',
	description = 'El 3 de diciembre de 2016, el presidente de CANTV, Manuel Fernández, informó que LANautilus había notificado el día anterior una denegación de servicio contra la dirección 200.11.137.56. Según su explicación, tráfico de múltiples direcciones saturó un circuito y afectó otros dos de treinta enlaces internacionales de 10 Gbps, aproximadamente 7% del tráfico, con ralentizaciones o suspensiones breves antes de normalizarse. Fernández dijo que la IP estaba asignada a PDVSA pero era utilizada por un servidor del Correo del Orinoco y aclaró que, sin análisis forense, no podía concluirse que PDVSA fuera el objetivo. Digital Attack Map mostró tráfico anómalo hacia Venezuela de 5.559 Mbps durante unos seis minutos, pero su FAQ oficial indica que los datos son anónimos, no identifican víctimas o atacantes y pueden clasificar eventos incorrectamente; por ello la visualización no confirma de forma independiente el objetivo. No se publicaron el aviso original del proveedor, registros de red ni un informe forense. La falla de CrediCard del mismo día fue expresamente separada de este evento y no se incluye como impacto.',
	updated_at = transaction_timestamp()
WHERE id = '-fswzO0QKCpF_Z6Y2QZK0';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2016-12-02',
	publicly_reported_at = DATE '2016-12-03', attacker_claimed_at = NULL,
	official_statement_date = DATE '2016-12-03',
	primary_timeline_date = DATE '2016-12-02',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0';

UPDATE incident_victims
SET incident_victim_role = 'direct_victim', updated_at = transaction_timestamp()
WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0'
	AND victim_id = 'FVGGJNz-QZJ5VuDrtc8p7';

DELETE FROM incident_victims
WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0'
	AND victim_id = '-yZ0Gy563ZY_-l77-nTct';

UPDATE incident_classifications
SET confidence_level = 'medium',
	rationale = 'CANTV reportó una denegación de servicio con tráfico de múltiples direcciones que saturó un circuito y afectó brevemente otros dos enlaces. La categoría DDoS se conserva como clasificación reportada, pero no se publicaron telemetría, registros del proveedor ni peritaje independiente.',
	source_id = 'CObIogXCjHsPPbE5tvrza', updated_at = transaction_timestamp()
WHERE id = '32765fa5-f696-46cd-9cb6-b5e5cba74a5a';

UPDATE incident_vectors
SET vector = 'attrition',
	vector_detail = 'CANTV describió tráfico de denegación de servicio procedente de múltiples direcciones que saturó uno de sus enlaces internacionales y afectó brevemente otros dos. El método exacto y el objetivo final no fueron comprobados con registros públicos.',
	confidence_level = 'medium', source_id = 'CObIogXCjHsPPbE5tvrza',
	updated_at = transaction_timestamp()
WHERE id = '9d7c039e-0517-44b2-b147-a87dd08546db';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["enlaces internacionales de CANTV", "conectividad de internet"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Según CANTV, el tráfico saturó un circuito internacional y afectó otros dos de treinta enlaces, cerca de 7% de su tráfico, causando ralentización o suspensión breve antes de la normalización. No hay evidencia pública de pérdida o exposición de datos, compromiso de PDVSA o Correo del Orinoco, ni relación técnica con la falla de CrediCard.',
	service_disrupted = true, estimated_downtime_hours = NULL,
	confidentiality_impacted = NULL, integrity_impacted = NULL,
	availability_impacted = true, data_impacted = NULL,
	people_impacted = true, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'degraded_critical',
	information_impact = 'none', recoverability = 'regular',
	affected_scope = 'multiple_systems', critical_service_impact = 'degraded',
	public_confidence_impact = 'limited',
	rationale = 'CANTV reportó afectación breve de tres de treinta enlaces internacionales y aproximadamente 7% del tráfico, seguida de normalización. No se publicó una duración exacta, pérdida de datos, compromiso de PDVSA o relación técnica con CrediCard.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0';

DELETE FROM incident_chronology_events
WHERE id IN ('PDavQNJczMIGUpJsOznRo', 'Gq4Bxwi_ndaxyNBLY1B0d', 'GmUH63fRKufjlua7OpZvi');

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2016-12-02',
	event_date_raw = 'CANTV informó el 3 de diciembre que el aviso de LANautilus y la afectación ocurrieron el viernes 2; sin hora de inicio confirmada',
	event_type = 'other',
	description = 'CANTV reportó una denegación de servicio de múltiples fuentes contra 200.11.137.56 que saturó un circuito internacional, afectó brevemente otros dos y luego fue normalizada.',
	updated_at = transaction_timestamp()
WHERE id = 'TT2F5ky1zABX1QDgqCWF9';

UPDATE incident_chronology_events
SET sequence = 2, occurred_at = DATE '2016-12-03',
	event_date_raw = 'Metadatos de Alba Ciudad: 2016-12-03T17:31:37-04:00',
	event_type = 'disclosure',
	description = 'Manuel Fernández hizo público el reporte de CANTV, delimitó la afectación y dijo que no podía concluirse que PDVSA fuera el objetivo; separó la falla de CrediCard.',
	updated_at = transaction_timestamp()
WHERE id = 'O-sya8NL7dVq4soVF-yzO';

UPDATE incident_attackers
SET attribution_confidence = 'unknown', attribution_basis = NULL,
	observed_summary = 'No existe atribución verificable. El origen rotulado Hong Kong por una visualización anónima no identifica al operador, y las acusaciones políticas sobre CrediCard corresponden a un evento separado.',
	claim_source_id = NULL, updated_at = transaction_timestamp()
WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://albaciudad.org/2016/12/telecom-italia-informo-de-ataque-a-cantv-no-causo-fallas-en-credicard/',
	missing_evidence_items = '["aviso original de LANautilus/Telecom Italia", "registros de red y telemetría de CANTV", "informe forense o investigación técnica independiente", "identidad técnica de la víctima/objetivo en Digital Attack Map", "hora exacta de inicio, normalización y duración", "confirmación independiente del uso de la IP 200.11.137.56"]'::jsonb,
	conflicting_evidence_items = '["Digital Attack Map es anónimo y no identifica a CANTV o PDVSA, pese a que Alba Ciudad y Aporrea lo presentaron como confirmación", "CANTV dijo que la IP estaba asignada a PDVSA pero era usada por un servidor del Correo del Orinoco y que no podía concluirse un ataque contra PDVSA", "fuentes políticas y bancarias mezclaron CrediCard con ataques cibernéticos, mientras CANTV afirmó que ambos eventos eran técnicamente separados"]'::jsonb,
	analyst_notes = '["Las ocho fuentes almacenadas y las dos fuentes añadidas fueron inspeccionadas y documentadas individualmente.", "BX-S6rpxc4D3u4XPGuG61: Alba Ciudad, 6 diciembre, conserva la captura y cifras del mapa; es interpretación editorial y no identifica víctima.", "CObIogXCjHsPPbE5tvrza: Alba Ciudad, 3 diciembre, reproduce la declaración detallada de Manuel Fernández; es la fuente primaria más fuerte, sin registros subyacentes.", "Bg2W9n97cqXykvyXjw_D9: Alba Ciudad, 2 diciembre, trata CrediCard y acusaciones políticas; solo contexto separado.", "mor4c5MGmOvOvDM0U54RA: Resumen Latinoamericano, 4 diciembre, trata banca y atribución política; no corrobora CANTV.", "vo8AnKeZLJ7urmqcrNj9R: Sputnik, 2 diciembre, trata pagos y conserva posts contemporáneos; no corrobora CANTV.", "QVNIa59qVIIDx6WALf6XT: Diario República, 7 diciembre, repite el reporte de Fernández sin datos técnicos detallados.", "OXdEkOvcC5yOBGOqU1C4p: Aporrea, 6 diciembre, página abierta en T3 pese a 403 de Cloudflare; republica al mismo autor y la misma captura de Alba Ciudad.", "6mAHewqxmJOhKWJSPnGhe: PanAm Post, 5 diciembre, URL almacenada bajo Cloudflare y cuerpo verificado en es.panampost.com; trata detenciones de CrediCard, no CANTV.", "audit-src-cantv-dam-faq-2016: FAQ oficial viva; documenta anonimato, cobertura incompleta, posibles clasificaciones erróneas y que país de origen no equivale a atacante.", "audit-src-cantv-freedom-house-2017: Freedom House corrobora el reporte de afectación breve y la separación de pagos, y señala falta de claridad/investigación independiente.", "Status 804730200911151108 de @LuisCarlos abierto en T3: texto y 2 diciembre visibles; anécdota de pagos, no CANTV.", "Status 804813972901949444 de @VTVcanal8 abierto en T3: texto y 2 diciembre visibles; afirmación oficial sobre pagos, no CANTV.", "Status 804782833063591936 de @credicardve redirigió a @credicardvzla: cuenta y fecha 2 diciembre visibles, texto histórico no visible en DOM; Sputnik preserva la imagen/texto y la limitación queda registrada.", "Status 804839461288902656 de @VillegasPoljak abierto en T3: comunicado bancario y 2 diciembre visibles; no CANTV.", "Status 804783264112250882 de @NicolasMaduro abierto en T3: texto político genérico y 2 diciembre visibles; no CANTV.", "No existe duplicado del evento entre los 360 registros; los demás incidentes de CANTV, PDVSA y CrediCard tienen fechas y hechos distintos."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_020_cantv_pdvsa',
	updated_at = transaction_timestamp()
WHERE incident_id = '-fswzO0QKCpF_Z6Y2QZK0';

DELETE FROM record_translations
WHERE record_id IN (
	'-fswzO0QKCpF_Z6Y2QZK0',
	'BX-S6rpxc4D3u4XPGuG61', 'CObIogXCjHsPPbE5tvrza',
	'Bg2W9n97cqXykvyXjw_D9', 'mor4c5MGmOvOvDM0U54RA',
	'vo8AnKeZLJ7urmqcrNj9R', 'QVNIa59qVIIDx6WALf6XT',
	'OXdEkOvcC5yOBGOqU1C4p', '6mAHewqxmJOhKWJSPnGhe',
	'32765fa5-f696-46cd-9cb6-b5e5cba74a5a',
	'9d7c039e-0517-44b2-b147-a87dd08546db',
	'TT2F5ky1zABX1QDgqCWF9', 'PDavQNJczMIGUpJsOznRo',
	'Gq4Bxwi_ndaxyNBLY1B0d', 'O-sya8NL7dVq4soVF-yzO',
	'GmUH63fRKufjlua7OpZvi'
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
		RAISE EXCEPTION 'batch-014 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
