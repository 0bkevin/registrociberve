\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='4HlvGdU617QavQC3F1knn') <> 1 THEN RAISE EXCEPTION 'batch-029 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='4HlvGdU617QavQC3F1knn') <> 13 THEN RAISE EXCEPTION 'batch-029 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='4HlvGdU617QavQC3F1knn') <> 5 THEN RAISE EXCEPTION 'batch-029 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'4HlvGdU617QavQC3F1knn', 'e89915ef-8397-448b-9cd1-26c87ec02451', '82bd2e01-0542-4f40-84a3-62a95197888c',
		'qaf7k-WQunnW1Q4gA_2ps', 'dzM63lshISyWNbwkufIjx', 'xUle8PhtHwD3KAjJvQnNJ', 'QqgizSJrneXfYNx6GQVQf', 'zx3omZKHKENrnVq1NgMBT',
		'sA_OspNiSC4K_hb4NgzEe', 'fA9GPVtv7IrBMGCM3nlKH', 'lc5Nb_vYco1sn4Je6F6T7', 'pOqGFSJ92PfL0oS1_h-xd',
		'qxi6v1Ku5y2la1p6M8Llb', '4jF9oQZf5hHMRdFomElbZ', 'NDUOTqgIE09jq54XNBriM', '3AGX9SKyB7y9GamPO_7UO',
		'RVxHRPbjfOptct5clmvKK', 'W0Mxxk4hAJmY9RkiuYZ4T', '709kYP1g6CnR4io3ZHINV', 'ZKW8m-HDN-oXr3whhM0Hj', 'u4hBB_o8LdKw5yTo3yOEQ'
	)) <> 67 THEN RAISE EXCEPTION 'batch-029 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title = '“Hackean” el sitio web del Consejo Nacional Electoral de Venezuela',
	published_at = DATE '2017-07-31', published_at_raw = 'Publicado: 31 de julio de 2017, 11:15 GMT',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron el artículo completo',
	source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'high', language = 'es',
	supported_claims = '["el portal del CNE apareció bloqueado y con CNE marcado como hacked", "la portada mostraba mensajes y un enlace asociado con The Binary Guardians", "RT informó que el portal había vuelto a su estado normal al publicarse la nota"]'::jsonb,
	traceability = '["Cobertura contemporánea con observación de la portada y publicaciones incrustadas", "La identificación de The Binary Guardians deriva del branding y la reclamación pública, no de atribución forense", "No informa la toma de la cuenta del CNE"]'::jsonb,
	uncertainty_explanation = 'Sustenta la desfiguración, mensajes y recuperación observada; no el método, la autoría técnica, el supuesto fraude electoral o la toma de Twitter.',
	relevance_explanation = 'Corroboración contemporánea directa de la desfiguración del 31 de julio.', updated_at = transaction_timestamp()
WHERE id='sA_OspNiSC4K_hb4NgzEe';

UPDATE incident_evidence_sources
SET title = 'Un ciberataque en protesta contra el gobierno de Maduro afecta al menos 40 instituciones de Venezuela',
	published_at = DATE '2017-08-07', published_at_raw = '7 de agosto de 2017, 5:42 p. m.',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron la página completa',
	source_category = 'media_report', evidence_purpose = 'context', confidence_level = 'high', language = 'es',
	supported_claims = '["documenta la campaña separada del 7 de agosto contra aproximadamente 40 sitios", "dice que un vocero del CNE confirmó el nuevo hackeo y la restauración pasado el mediodía", "menciona retrospectivamente que Tibisay Lucena había hablado de ataques digitales la semana anterior"]'::jsonb,
	traceability = '["Cobertura de la campaña del 7 de agosto, no evidencia primaria del evento del 31 de julio", "Se conserva únicamente para continuidad y separación de eventos"]'::jsonb,
	uncertainty_explanation = 'No debe usarse para fusionar ni probar detalles técnicos del incidente del 31 de julio.',
	relevance_explanation = 'Contexto de recurrencia que distingue el reataque del CNE una semana después.', updated_at = transaction_timestamp()
WHERE id='fA9GPVtv7IrBMGCM3nlKH';

UPDATE incident_evidence_sources
SET title = 'Hackean página del Consejo Nacional Electoral de Venezuela tras votación de constituyente',
	published_at = DATE '2017-07-31', published_at_raw = 'Fecha visible: 31 de julio de 2017',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna inspeccionó el artículo en navegador; la raíz fue limitada por robots.txt',
	source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'high', language = 'es',
	supported_claims = '["el sitio del CNE estuvo caído durante varias horas y mostró contenido de The Binary Guardians", "la nota reproduce la comunicación de restablecimiento de Tibisay Lucena"]'::jsonb,
	traceability = '["Cobertura contemporánea con publicaciones incrustadas", "Los estados de Radio Fe y Alegría y Tibisay Lucena fueron verificados por separado en navegador renderizado"]'::jsonb,
	uncertainty_explanation = 'Corrobora la indisponibilidad, desfiguración y restauración, no el acceso inicial ni una atribución forense.',
	relevance_explanation = 'Fuente contemporánea para duración aproximada y declaración de restauración.', updated_at = transaction_timestamp()
WHERE id='lc5Nb_vYco1sn4Je6F6T7';

UPDATE incident_evidence_sources
SET title = '“Buscamos sacudir al régimen”: hablamos con los hackers que atacaron al gobierno venezolano',
	published_at = DATE '2017-07-31', published_at_raw = '31 de julio de 2017, 8:07 p. m.; autor: Felipe Sánchez Villarreal',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron la entrevista completa',
	source_category = 'media_report', evidence_purpose = 'attribution', confidence_level = 'high', language = 'es',
	supported_claims = '["VICE observó que la portada del CNE fue reemplazada durante más de cuatro horas", "entrevistó a una persona que habló en nombre de The Binary Guardians y reclamó la campaña", "la persona explicó objetivos políticos y repitió su alegación de fraude"]'::jsonb,
	traceability = '["Entrevista directa con el actor reclamante", "Fuerte para existencia y contenido de la reclamación, no para identidad personal o atribución técnica", "Las afirmaciones electorales del entrevistado no fueron verificadas"]'::jsonb,
	uncertainty_explanation = 'No establece quién operó técnicamente la intrusión ni valida las afirmaciones sobre votos o fraude.',
	relevance_explanation = 'Fuente primaria para la autoatribución y motivación reclamada; la fecha almacenada se corrige del 1 de agosto al 31 de julio.', updated_at = transaction_timestamp()
WHERE id='pOqGFSJ92PfL0oS1_h-xd';

UPDATE incident_evidence_sources
SET title = 'Hackean sitio del órgano electoral de Venezuela tras Constituyente',
	published_at = DATE '2017-07-31', published_at_raw = '31 de julio de 2017, 16:21',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna inspeccionó la página; la herramienta web de raíz rechazó actualmente la URL como no segura',
	source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'medium', language = 'es',
	supported_claims = '["informa que la página del CNE mostró hacked y branding de The Binary Guardians", "repite mensajes políticos visibles y menciona un ataque separado a VTV"]'::jsonb,
	traceability = '["Cobertura contemporánea secundaria", "Depende de los mismos artefactos y publicaciones públicas; no es corroboración técnica independiente"]'::jsonb,
	uncertainty_explanation = 'Sustenta circulación contemporánea del reporte, no el método, autoría técnica o toma de la cuenta del CNE.',
	relevance_explanation = 'Corroboración secundaria de la desfiguración del 31 de julio.', updated_at = transaction_timestamp()
WHERE id='qxi6v1Ku5y2la1p6M8Llb';

UPDATE incident_evidence_sources
SET url = 'https://www.wral.com/story/este-es-el-mensaje-del-grupo-que-hacke-al-cne-en-venezuela/16851612/',
	title = 'Este es el mensaje del grupo que hackeó al CNE en Venezuela',
	publisher_name = 'WRAL / CNN en Español', published_at = DATE '2017-07-31',
	published_at_raw = 'Republicación de CNN en Español del 31 de julio de 2017; el URL almacenado redirigió al canónico 16851612',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna inspeccionó la republicación legible; la raíz recibió timeout en el URL anterior',
	source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'high', language = 'es',
	supported_claims = '["CNN informó que el grupo tomó temporalmente la cuenta de Twitter del CNE", "reportó mensajes que llamaban mentira o fraude total a la cifra oficial", "reportó la alegación no verificada de que los votos reales no superaban dos millones", "incluyó la restauración del sitio"]'::jsonb,
	traceability = '["Republicación sindicada de CNN, no fuente independiente de la fila CNN", "La publicación exacta atribuida a la cuenta del CNE ya no está disponible", "Conserva el contenido histórico reportado, no valida la afirmación electoral"]'::jsonb,
	uncertainty_explanation = 'La toma de la cuenta está respaldada por reporteo contemporáneo, pero el estado exacto fue borrado y la cifra de dos millones no fue verificada.',
	relevance_explanation = 'Republicación accesible de la cobertura de CNN sobre la toma de Twitter; dependencia explícita.', updated_at = transaction_timestamp()
WHERE id='4jF9oQZf5hHMRdFomElbZ';

UPDATE incident_evidence_sources
SET title = 'Este es el mensaje del grupo que hackeó al CNE en Venezuela',
	publisher_name = 'CNN en Español', published_at = DATE '2017-07-31', published_at_raw = '31 de julio de 2017, 16:56 GMT',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna renderizó el artículo completo; la raíz recibió una limitación de seguridad de la herramienta web',
	source_category = 'media_report', evidence_purpose = 'primary', confidence_level = 'high', language = 'es',
	supported_claims = '["CNN informó la desfiguración del sitio y la posterior toma de la cuenta de Twitter del CNE", "reprodujo la comunicación de restablecimiento de Tibisay Lucena", "atribuyó al grupo mensajes y alegaciones sobre fraude electoral"]'::jsonb,
	traceability = '["Cobertura original de CNN; WRAL es una republicación dependiente", "El estado exacto de la cuenta del CNE no sobrevive", "Las alegaciones electorales se preservan como afirmaciones del grupo"]'::jsonb,
	uncertainty_explanation = 'Es la fuente más fuerte para el reporteo de la toma de Twitter, no evidencia forense ni verificación de las cifras alegadas.',
	relevance_explanation = 'Cobertura contemporánea original del efecto combinado en el sitio y canal social.', updated_at = transaction_timestamp()
WHERE id='NDUOTqgIE09jq54XNBriM';

UPDATE incident_evidence_sources
SET title = 'El grupo que hackeó al Consejo Nacional Electoral en Venezuela dice que habrá más ataques',
	publisher_name = 'CNN en Español', published_at = DATE '2017-08-01', published_at_raw = '1 de agosto de 2017, 19:11 GMT',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna renderizó el artículo completo; la raíz no pudo recuperarlo con su herramienta web',
	source_category = 'media_report', evidence_purpose = 'timeline', confidence_level = 'medium', language = 'es',
	supported_claims = '["CNN informó que el actor reclamante decía conservar control de la cuenta y prometía nuevos ataques", "documenta continuación de la comunicación del grupo el 1 de agosto"]'::jsonb,
	traceability = '["Continuación de la misma cadena editorial de CNN", "Basada en mensajes del actor y no independiente de la cobertura del 31 de julio"]'::jsonb,
	uncertainty_explanation = 'Prueba que CNN recibió y publicó la reclamación, no control técnico continuado ni ataques futuros.',
	relevance_explanation = 'Actualización cronológica de la reclamación pública posterior al evento.', updated_at = transaction_timestamp()
WHERE id='3AGX9SKyB7y9GamPO_7UO';

UPDATE incident_evidence_sources
SET title = 'Hackers atacan sitios del Gobierno de Venezuela y llaman a una insurrección armada',
	publisher_name = 'Reuters, reproducido por Emol', published_at = DATE '2017-08-07', published_at_raw = '7 de agosto de 2017, 15:40; firma Reuters',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron el artículo completo',
	source_category = 'media_report', evidence_purpose = 'context', confidence_level = 'high', language = 'es',
	supported_claims = '["Reuters informó la campaña distinta del 7 de agosto contra unos 40 portales", "un portavoz del CNE confirmó ese hackeo y su restauración", "Reuters contactó a una persona que habló por The Binary Guardians"]'::jsonb,
	traceability = '["Investigación de Reuters sobre el evento del 7 de agosto", "No es evidencia directa del evento del 31 de julio y no debe fusionarse con él"]'::jsonb,
	uncertainty_explanation = 'Sirve para continuidad del actor reclamante y separación de eventos, no para probar efectos del 31 de julio.',
	relevance_explanation = 'Contexto independiente y de alta calidad para la campaña posterior.', updated_at = transaction_timestamp()
WHERE id='RVxHRPbjfOptct5clmvKK';

UPDATE incident_evidence_sources
SET title = 'Fue hackeada la página del CNE en Venezuela tras Constituyente de Maduro',
	publisher_name = 'Noticias RCN', published_at = DATE '2017-08-01', published_at_raw = '1 de agosto de 2017, 6:55 a. m.',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron el artículo completo',
	source_category = 'media_report', evidence_purpose = 'corroborating', confidence_level = 'high', language = 'es',
	supported_claims = '["informa que el portal apareció suspendido y con mensajes atribuidos a The Binary Guardians", "dice que el servicio se restableció después de varias horas", "reproduce mensajes visibles contra el supuesto fraude"]'::jsonb,
	traceability = '["Cobertura contemporánea del efecto público", "Presenta al grupo como presunto y no aporta evidencia forense", "No documenta la toma de Twitter"]'::jsonb,
	uncertainty_explanation = 'Corrobora desfiguración, mensajes e indisponibilidad, no autoría técnica ni afirmaciones electorales.',
	relevance_explanation = 'Corroboración contemporánea independiente del efecto en el portal.', updated_at = transaction_timestamp()
WHERE id='W0Mxxk4hAJmY9RkiuYZ4T';

UPDATE incident_evidence_sources
SET title = 'Hackers in Venezuela Hit Dozens of Government Websites',
	publisher_name = 'NPR / South Carolina Public Radio', published_at = DATE '2017-08-07', published_at_raw = '7 de agosto de 2017, 8:08 p. m. EDT; autor: Scott Neuman, NPR',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron la página completa',
	source_category = 'media_report', evidence_purpose = 'context', confidence_level = 'high', language = 'en',
	supported_claims = '["reproduce el informe de NPR basado en Reuters sobre la campaña de unos 40 sitios del 7 de agosto", "menciona al CNE entre los sitios del evento posterior"]'::jsonb,
	traceability = '["NPR resume a Reuters", "La fila WGBH reproduce sustancialmente el mismo texto y no es corroboración independiente", "Describe el reataque del 7 de agosto"]'::jsonb,
	uncertainty_explanation = 'No aporta evidencia específica del incidente del 31 de julio.',
	relevance_explanation = 'Contexto de campaña posterior; dependencia de Reuters explícita.', updated_at = transaction_timestamp()
WHERE id='709kYP1g6CnR4io3ZHINV';

UPDATE incident_evidence_sources
SET title = 'Hackers in Venezuela Hit Dozens of Government Websites',
	publisher_name = 'NPR / GBH', published_at = DATE '2017-08-08', published_at_raw = '8 de agosto de 2017; texto NPR',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron la página completa',
	source_category = 'media_report', evidence_purpose = 'context', confidence_level = 'medium', language = 'en',
	supported_claims = '["reproduce el mismo informe NPR/Reuters sobre la campaña del 7 de agosto y menciona al CNE"]'::jsonb,
	traceability = '["Republicación casi literal de la fila de South Carolina Public Radio", "No añade corroboración independiente", "Se conserva por procedencia sin eliminarla"]'::jsonb,
	uncertainty_explanation = 'Es redundante y se refiere al evento posterior; no prueba el incidente del 31 de julio.',
	relevance_explanation = 'Contexto sindicado de baja contribución marginal; candidata a depuración de evidencia, no eliminada.', updated_at = transaction_timestamp()
WHERE id='ZKW8m-HDN-oXr3whhM0Hj';

UPDATE incident_evidence_sources
SET title = 'Venezuela: Hackers target Venezuelan government sites',
	publisher_name = 'BBC News', published_at = DATE '2017-08-07', published_at_raw = '7 de agosto de 2017',
	accessed_at = transaction_timestamp(), accessed_at_raw = '2026-08-31 UTC: propietario Luna y raíz inspeccionaron la página completa',
	source_category = 'media_report', evidence_purpose = 'context', confidence_level = 'high', language = 'en',
	supported_claims = '["BBC documenta la campaña distinta del 7 de agosto y enumera al CNE entre los sitios afectados", "describe los mensajes de Operación David del evento posterior"]'::jsonb,
	traceability = '["Cobertura internacional independiente del contexto del 7 de agosto", "No documenta por separado la desfiguración ni toma de Twitter del 31 de julio"]'::jsonb,
	uncertainty_explanation = 'No debe usarse como evidencia directa del primer evento del CNE.',
	relevance_explanation = 'Contexto independiente para diferenciar la campaña posterior.', updated_at = transaction_timestamp()
WHERE id='u4hBB_o8LdKw5yTo3yOEQ';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw,
	accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level,
	supported_claims, traceability, uncertainty_explanation, relevance_explanation,
	archived_url, language, created_at, updated_at
)
VALUES
(
	'audit-src-cne-x-891958190342119424', '4HlvGdU617QavQC3F1knn', 14,
	'https://x.com/radiofeyalegria/status/891958190342119424',
	'Radio Fe y Alegría observa la página del CNE hackeada', 'Radio Fe y Alegría Noticias (@radiofeyalegria)', DATE '2017-07-31',
	'2017-07-31T09:46:19Z; 5:46 a. m. VET; el texto del post dice 5:43 a. m.', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz abrieron el estado exacto en navegador renderizado; cuenta, texto, ID y datetime visibles',
	'social_media', 'primary', 'high',
	'["a primera hora informó que la página del CNE aparecía hackeada", "dijo que mostraba un mensaje de quienes se identificaban como The Binary Guardians"]'::jsonb,
	'["Observación periodística contemporánea con imagen", "Prueba el estado visible y branding reclamante, no autoría forense ni método"]'::jsonb,
	'La imagen no constituye acceso a registros del servidor y la identidad del operador no fue validada.',
	'Primera observación directa conservada del portal desfigurado.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cne-x-891997783590408193', '4HlvGdU617QavQC3F1knn', 15,
	'https://x.com/tibisay_lucena/status/891997783590408193',
	'Tibisay Lucena informa que la página del CNE volvió a estar activa', 'Tibisay Lucena (@tibisay_lucena)', DATE '2017-07-31',
	'2017-07-31T12:23:38Z; 8:23 a. m. VET', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna y raíz abrieron el estado exacto en navegador renderizado; cuenta, texto, ID y datetime visibles',
	'social_media', 'primary', 'high',
	'["Ya esta activa la pagina web de nuestro CNE luego de una violación por parte de grupo delictivos que la mantenían inactiva"]'::jsonb,
	'["Declaración pública directa de la presidenta del CNE", "Confirma restauración e inactividad previa según la autoridad", "No identifica vector, duración exacta o autor técnico"]'::jsonb,
	'La expresión grupos delictivos es la caracterización de la funcionaria, no atribución técnica a The Binary Guardians.',
	'Fuente oficial más fuerte para inactividad y restauración del portal.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'The Binary Guardians reclama la desfiguración del sitio del CNE; medios reportan toma de su cuenta de Twitter (31 de julio de 2017)',
	description = 'El 31 de julio de 2017, durante la madrugada posterior a la elección de la Asamblea Nacional Constituyente, el sitio público del Consejo Nacional Electoral (CNE) apareció desfigurado e inaccesible durante varias horas. Reportes contemporáneos y una publicación de Radio Fe y Alegría documentaron una portada “CNE HACKED”, mensajes políticos y branding de The Binary Guardians. Una persona entrevistada por VICE reclamó la campaña en nombre del grupo; esta autoatribución no equivale a atribución forense. La presidenta del CNE, Tibisay Lucena, informó esa mañana que la página había vuelto a estar activa después de una violación por “grupos delictivos”. CNN en Español informó además que la cuenta oficial de Twitter del CNE fue tomada temporalmente y usada para calificar los aproximadamente 8,1 millones de votos reportados como una mentira o fraude; el estado exacto ya no está disponible. La alegación del grupo de que los votos reales no superaban dos millones no fue verificada. No hay evidencia pública de filtración de datos, compromiso de sistemas electorales internos o manipulación de votos. El reataque del CNE dentro de la campaña de unos 40 portales del 7 de agosto es un incidente separado.',
	updated_at = transaction_timestamp()
WHERE id='4HlvGdU617QavQC3F1knn';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2017-07-31', publicly_reported_at = DATE '2017-07-31',
	attacker_claimed_at = DATE '2017-07-31', ransom_deadline = NULL,
	official_statement_date = DATE '2017-07-31', primary_timeline_date = DATE '2017-07-31',
	best_estimated_incident_date_confidence = 'high', updated_at = transaction_timestamp()
WHERE incident_id='4HlvGdU617QavQC3F1knn';

UPDATE incident_classifications
SET category='information_content_security', subcategory='website_defacement_and_social_media_account_takeover',
	confidence_level='high',
	rationale='La portada desfigurada y la inactividad del portal están documentadas por observación contemporánea y declaración oficial. CNN reportó la toma de la cuenta del CNE, aunque el estado exacto ya no es recuperable. No hay evidencia de compromiso de sistemas electorales internos o datos.',
	source_id='audit-src-cne-x-891958190342119424', updated_at=transaction_timestamp()
WHERE id='e89915ef-8397-448b-9cd1-26c87ec02451';

UPDATE incident_vectors
SET vector='unknown',
	vector_detail='Las superficies afectadas fueron el sitio público y, según CNN, la cuenta oficial de Twitter; ninguna fuente revela el método de acceso inicial, vulnerabilidad, credencial o relación técnica entre ambos efectos.',
	confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='82bd2e01-0542-4f40-84a3-62a95197888c';

UPDATE incident_impacts
SET exfiltration_claimed=NULL, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["sitio web público del CNE", "cuenta oficial de Twitter del CNE reportada como tomada", "canal público de información electoral"]'::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='El contenido público del portal fue alterado y el sitio permaneció inactivo durante varias horas; CNN informó una toma temporal de la cuenta oficial de Twitter. Esto sustenta impacto en integridad y disponibilidad de canales públicos, no acceso a sistemas electorales internos, exfiltración, filtración de datos, manipulación de votos o daño individual. data_impacted se limita al contenido público alterado.',
	service_disrupted=true, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=true, availability_impacted=true, data_impacted=true,
	people_impacted=NULL, systems_impacted=true, money_impacted=NULL, service_availability_impacted=true,
	updated_at=transaction_timestamp()
WHERE incident_id='4HlvGdU617QavQC3F1knn';

UPDATE incident_severity_assessments
SET severity_level='high', functional_impact='degraded_critical', information_impact='integrity_loss',
	recoverability='regular', affected_scope='multiple_systems', critical_service_impact='degraded',
	public_confidence_impact='significant',
	rationale='Una autoridad electoral esencial perdió temporalmente la integridad y disponibilidad de su portal inmediatamente después de una elección, y CNN reportó compromiso de su canal social oficial. El sitio fue restaurado esa mañana; no se demostró afectación de sistemas electorales internos, datos o votos.',
	confidence_level='medium', updated_at=transaction_timestamp()
WHERE incident_id='4HlvGdU617QavQC3F1knn';

UPDATE incident_attackers
SET incident_role='claimed_actor', attribution_confidence='medium', attribution_basis='actor_claim',
	claim_source_id='pOqGFSJ92PfL0oS1_h-xd',
	observed_summary='La portada mostró branding de The Binary Guardians, la cuenta asociada reclamó acciones y una persona entrevistada por VICE habló en nombre del grupo. Esto sustenta autoatribución pública, no una vinculación forense del operador con el acceso.',
	updated_at=transaction_timestamp()
WHERE incident_id='4HlvGdU617QavQC3F1knn';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-30', event_date_raw='Elección de la Asamblea Nacional Constituyente del 30 de julio de 2017',
	event_type='other',
	description='El CNE anunció aproximadamente 8,1 millones de votos para la Asamblea Nacional Constituyente; la cifra fue disputada políticamente, pero este registro no evalúa ni valida alegaciones electorales.', updated_at=transaction_timestamp()
WHERE id='qaf7k-WQunnW1Q4gA_2ps';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-31', event_date_raw='Observación publicada a las 5:46 a. m. VET; la hora inicial exacta no se conoce',
	event_type='compromise',
	description='El portal público del CNE apareció desfigurado e inactivo, con “CNE HACKED”, mensajes políticos y branding de The Binary Guardians; no se conoce el acceso inicial.', updated_at=transaction_timestamp()
WHERE id='dzM63lshISyWNbwkufIjx';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-31', event_date_raw='Cobertura contemporánea de CNN/WRAL; el estado exacto atribuido al CNE ya no está disponible',
	event_type='claim',
	description='CNN informó que The Binary Guardians tomó la cuenta de Twitter del CNE y publicó mensajes que calificaban la cifra oficial como mentira o fraude. La alegación de no más de dos millones de votos no fue verificada.', updated_at=transaction_timestamp()
WHERE id='xUle8PhtHwD3KAjJvQnNJ';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-07-31', event_date_raw='Estado de Tibisay Lucena a las 8:23 a. m. VET (12:23:38Z)',
	event_type='remediation',
	description='Tibisay Lucena informó públicamente que la página del CNE estaba activa nuevamente después de una violación de “grupos delictivos” que la había mantenido inactiva.', updated_at=transaction_timestamp()
WHERE id='QqgizSJrneXfYNx6GQVQf';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-01', event_date_raw='Fecha de la actualización de CNN', event_type='update',
	description='CNN informó que el actor reclamante prometía más ataques y decía conservar acceso a la cuenta; la reclamación no constituye prueba técnica de control continuado.', updated_at=transaction_timestamp()
WHERE id='zx3omZKHKENrnVq1NgMBT';

UPDATE incident_verifications
SET has_official_statement=true,
	strongest_source_url='https://x.com/tibisay_lucena/status/891997783590408193',
	missing_evidence_items='["registros del servidor, vulnerabilidad, credenciales o método de acceso", "evidencia forense que atribuya el acceso a The Binary Guardians", "estado exacto superviviente de la cuenta del CNE durante la toma reportada", "alcance de la cuenta social y relación técnica con el portal", "evidencia de sistemas electorales internos, votos o datos afectados", "duración medida con precisión"]'::jsonb,
	conflicting_evidence_items='["la autoatribución y el branding sostienen claimed_actor, no autoría forense", "el estado CNE 892008756783067138 devuelve Not found y su contenido histórico no puede verificarse directamente", "la alegación de no más de dos millones de votos es una afirmación política no verificada", "cinco fuentes almacenadas describen principalmente el evento separado del 7 de agosto", "las filas NPR/South Carolina Public Radio y NPR/GBH son reproducciones dependientes del mismo texto"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó individualmente las 13 fuentes almacenadas; la raíz inspeccionó directamente RT, VICE, Semana, Emol/Reuters, Noticias RCN, NPR/South Carolina Public Radio, NPR/GBH y BBC, y documentó limitaciones actuales con El Tiempo, HispanTV, WRAL y CNN.", "Propietario y raíz abrieron en navegador renderizado los estados exactos 891958190342119424, 891974719053983745, 891997783590408193 y 892008756783067138.", "Radio Fe y Alegría 891958190342119424 mostró cuenta, texto y 2017-07-31T09:46:19Z; se añadió como observación contemporánea del CNE.", "The Binary Guardians 891974719053983745 mostró una reclamación VTV.GOB.VE DOWN a 2017-07-31T10:51:59Z; no prueba el CNE y no se adjuntó.", "Tibisay Lucena 891997783590408193 mostró cuenta, texto de restauración y 2017-07-31T12:23:38Z; se añadió como declaración oficial.", "CNE 892008756783067138 renderizó Not found; no se aceptó HTTP o el ID como prueba de contenido.", "El evento tbguardians-cne-2017-08-07 es un reataque separado; no existe duplicado del 31 de julio entre los 360 incidentes.", "La fila WGBH/NPR es evidencia redundante candidata a depuración, pero no se eliminó ningún registro."]'::jsonb,
	review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_035_cne_july31', updated_at=transaction_timestamp()
WHERE incident_id='4HlvGdU617QavQC3F1knn';

DELETE FROM record_translations WHERE record_id IN (
	'4HlvGdU617QavQC3F1knn', 'e89915ef-8397-448b-9cd1-26c87ec02451', '82bd2e01-0542-4f40-84a3-62a95197888c',
	'qaf7k-WQunnW1Q4gA_2ps', 'dzM63lshISyWNbwkufIjx', 'xUle8PhtHwD3KAjJvQnNJ', 'QqgizSJrneXfYNx6GQVQf', 'zx3omZKHKENrnVq1NgMBT',
	'sA_OspNiSC4K_hb4NgzEe', 'fA9GPVtv7IrBMGCM3nlKH', 'lc5Nb_vYco1sn4Je6F6T7', 'pOqGFSJ92PfL0oS1_h-xd',
	'qxi6v1Ku5y2la1p6M8Llb', '4jF9oQZf5hHMRdFomElbZ', 'NDUOTqgIE09jq54XNBriM', '3AGX9SKyB7y9GamPO_7UO',
	'RVxHRPbjfOptct5clmvKK', 'W0Mxxk4hAJmY9RkiuYZ4T', '709kYP1g6CnR4io3ZHINV', 'ZKW8m-HDN-oXr3whhM0Hj', 'u4hBB_o8LdKw5yTo3yOEQ'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-029 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='4HlvGdU617QavQC3F1knn') <> 15 THEN RAISE EXCEPTION 'batch-029 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='4HlvGdU617QavQC3F1knn') <> 5 THEN RAISE EXCEPTION 'batch-029 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'4HlvGdU617QavQC3F1knn', 'e89915ef-8397-448b-9cd1-26c87ec02451', '82bd2e01-0542-4f40-84a3-62a95197888c',
		'qaf7k-WQunnW1Q4gA_2ps', 'dzM63lshISyWNbwkufIjx', 'xUle8PhtHwD3KAjJvQnNJ', 'QqgizSJrneXfYNx6GQVQf', 'zx3omZKHKENrnVq1NgMBT',
		'sA_OspNiSC4K_hb4NgzEe', 'fA9GPVtv7IrBMGCM3nlKH', 'lc5Nb_vYco1sn4Je6F6T7', 'pOqGFSJ92PfL0oS1_h-xd',
		'qxi6v1Ku5y2la1p6M8Llb', '4jF9oQZf5hHMRdFomElbZ', 'NDUOTqgIE09jq54XNBriM', '3AGX9SKyB7y9GamPO_7UO',
		'RVxHRPbjfOptct5clmvKK', 'W0Mxxk4hAJmY9RkiuYZ4T', '709kYP1g6CnR4io3ZHINV', 'ZKW8m-HDN-oXr3whhM0Hj', 'u4hBB_o8LdKw5yTo3yOEQ'
	)) <> 0 THEN RAISE EXCEPTION 'batch-029 stale translations remain'; END IF;
END $$;

COMMIT;
