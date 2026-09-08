\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'EPrs1TEjQlRHlshc5LlRw') <> 1 THEN
		RAISE EXCEPTION 'batch-011 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'EPrs1TEjQlRHlshc5LlRw') <> 5 THEN
		RAISE EXCEPTION 'batch-011 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'EPrs1TEjQlRHlshc5LlRw',
		'D44g0eLoaMXTWtRZhtrhH', 'FfPVeLzMVbsNYPwzIbLTm',
		'W8HKP1ANTZnk2z4dxzmGv', 'l_xt3KSv8aUautsR5MoyD',
		'kUaGnoW0ua3c2MYGZ_8f9',
		'87a6d239-684f-4e95-9486-e7f7ed321894',
		'12509a0f-b78a-4e63-ad7f-763c42b5a6f0',
		'G3B9r-CoG07Gp7rGDgMQE', 'e7kEANL8fpqRt9D9HxszQ',
		'dm_sGRiQWnWlE_5hBG-Y5', 'kQ2ZWwf68kTQgcrLI2zLI'
	)) <> 36 THEN
		RAISE EXCEPTION 'batch-011 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET published_at = DATE '2016-05-10',
	published_at_raw = 'Visible: mayo 10, 2016; hechos 6–7 mayo; tres notas de Runrun.es citadas como fuentes',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva, fecha, cuerpo, afirmaciones de método/impacto y enlaces fuente inspeccionados',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["reporta la toma de la cuenta el 6 de mayo", "atribuye el acceso a una copia no autorizada del chip Movistar y el canal SMS de recuperación", "reporta borrado de tuits/seguidores, exposición de mensajes privados y recuperación", "estima unas treinta horas, en conflicto con reportes de recuperación el mismo 6 de mayo"]'::jsonb,
	traceability = '["Espacio Público", "Deriva de tres notas de Runrun.es del 6–7 mayo", "Las notas originarias se añadieron por separado"]'::jsonb,
	uncertainty_explanation = 'Es una síntesis posterior basada en Runrun.es. No adjunta registros de Movistar/Twitter; su estimación de treinta horas contradice reportes contemporáneos de recuperación el mismo viernes.',
	relevance_explanation = 'Corrobora el relato y la afectación, pero no es fuente independiente del método o duración.',
	updated_at = transaction_timestamp()
WHERE id = 'D44g0eLoaMXTWtRZhtrhH';

UPDATE incident_evidence_sources
SET published_at = DATE '2016-05-06',
	published_at_raw = 'Visible: mayo 06 2016, 2:33 pm',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva completa inspeccionada en T3; titular, hora, cuerpo y atribución a Runrun.es visibles',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["reporta toma de la cuenta y publicaciones atípicas el 6 de mayo", "reproduce de Runrun.es que una persona obtuvo copia del chip Movistar y pidió enviar la clave al número"]'::jsonb,
	traceability = '["Reporte contemporáneo", "Método atribuido expresamente a Runrun.es"]'::jsonb,
	uncertainty_explanation = 'No contiene confirmación de Movistar/Twitter, carta de solicitud, registro técnico ni evidencia independiente del método o responsable.',
	relevance_explanation = 'Corroboración contemporánea de la ocurrencia y de la versión pública del SIM replacement.',
	updated_at = transaction_timestamp()
WHERE id = 'FfPVeLzMVbsNYPwzIbLTm';

UPDATE incident_evidence_sources
SET published_at = DATE '2016-05-06',
	published_at_raw = 'Redacción El Estímulo; visible 06 mayo 2016, 05:05 pm',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva, byline, hora y cuerpo inspeccionados',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["reporta toma de la cuenta y cambio de presentación a “Cachorro de USA”", "reproduce mensajes falsos sobre CIA, Hillary Clinton y DolarToday", "afirma que el periodista ya había recuperado la cuenta a las 5:05 pm del 6 de mayo"]'::jsonb,
	traceability = '["Reporte contemporáneo independiente de la familia de artículos Runrun/Espacio Público", "Contenido de publicaciones descrito"]'::jsonb,
	uncertainty_explanation = 'No prueba el método ni operador. Su recuperación el mismo viernes contradice la duración aproximada de treinta horas de Espacio Público/IPYS.',
	relevance_explanation = 'Corrobora toma, contenido no autorizado y una hora de recuperación alternativa.',
	updated_at = transaction_timestamp()
WHERE id = 'W8HKP1ANTZnk2z4dxzmGv';

UPDATE incident_evidence_sources
SET published_at = DATE '2016-05-07',
	published_at_raw = 'Página Infobae fechada 7 mayo 2016; dos estados de @nelsonbocaranda incorporados con esa fecha',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva, cuerpo, dos textos incorporados y enlaces exactos 728934852452585473/728785408063098882 inspeccionados; estados exactos luego abiertos en T3',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["reporta pérdida temporal de control y de más de dos millones de seguidores", "reproduce dos mensajes de recuperación/agradecimiento de Bocaranda", "contextualiza un incidente distinto de julio de 2014"]'::jsonb,
	traceability = '["Reporte contemporáneo", "Exact status IDs preserved", "Embedded statuses currently suspended"]'::jsonb,
	uncertainty_explanation = 'La narrativa sobre si la cuenta ya estaba recuperada no es consistente con otras fuentes. No prueba SIM replacement, acceso a mensajes privados ni atribución.',
	relevance_explanation = 'Corrobora el incidente y preserva texto/procedencia de dos estados hoy no visibles.',
	updated_at = transaction_timestamp()
WHERE id = 'l_xt3KSv8aUautsR5MoyD';

UPDATE incident_evidence_sources
SET published_at = DATE '2016-05-17',
	published_at_raw = 'Visible: 17 mayo, 2016; hechos 6–7 mayo',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva completa inspeccionada en T3; fecha, cuerpo, fuente Runrun.es y clasificación de ciberagresión visibles',
	evidence_purpose = 'context', confidence_level = 'medium',
	supported_claims = '["IPYS registra la toma de la cuenta del 6 al 7 de mayo y mensajes intimidatorios", "reporta recuperación de seguidores/histórico como proceso y cita la cuenta temporal @NelsonBocarnda", "clasifica el hecho como ciberagresión intimidatoria"]'::jsonb,
	traceability = '["Alerta de libertad de expresión de IPYS Venezuela", "Deriva expresamente de Runrun.es"]'::jsonb,
	uncertainty_explanation = 'No es investigación técnica ni fuente independiente del método; su ventana hasta el sábado contradice reportes de recuperación parcial/completa el viernes.',
	relevance_explanation = 'Contexto institucional sobre la afectación a libertad de expresión y la cronología reportada.',
	updated_at = transaction_timestamp()
WHERE id = 'kUaGnoW0ua3c2MYGZ_8f9';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-bocaranda-runrun-original-2016', 'EPrs1TEjQlRHlshc5LlRw', 6,
	'https://runrun.es/nacional/260746/hackean-cuenta-en-twitter-de-nelson-bocaranda/',
	'Hackean cuenta en Twitter de Nelson Bocaranda', 'Runrun.es', DATE '2016-05-06',
	'Redacción Runrun.es; visible 06/05/2016',
	transaction_timestamp(), '2026-08-30 UTC: página viva del medio dirigido por la víctima; titular, fecha, cuerpo y afirmaciones de método inspeccionados',
	'official_statement', 'primary', 'medium',
	'["reporta contemporáneamente que la cuenta fue tomada al mediodía", "afirma que una persona pidió copia del chip Movistar y usó el número para recibir la clave", "reporta mensajes falsos y borrado de tuits", "indica que la cuenta aún no se había recuperado al publicarse"]'::jsonb,
	'["Medio dirigido por Nelson Bocaranda", "Fuente originaria de varias reproducciones", "No hay byline individual aparte de Redacción"]'::jsonb,
	'Es una fuente afiliada a la víctima, no un registro de Movistar/Twitter. No publica carta, código, registro de soporte o identidad del solicitante.',
	'Fuente contemporánea más cercana a la víctima para ocurrencia y mecanismo reportado.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-bocaranda-runrun-recovery-2016', 'EPrs1TEjQlRHlshc5LlRw', 7,
	'https://runrunes.org/nacional/260834/nelson-bocaranda-agradece-apoyo-tras-hackeo-en-su-cuenta-de-twitter/',
	'Nelson Bocaranda agradece apoyo tras hackeo en su cuenta de Twitter', 'Runrun.es', DATE '2016-05-07',
	'Redacción Runrun.es; visible 07/05/2016',
	transaction_timestamp(), '2026-08-30 UTC: página viva, resumen de recuperación y cuatro enlaces de estados exactos inspeccionados; cada estado se abrió separadamente en T3',
	'official_statement', 'primary', 'medium',
	'["reporta que Bocaranda recuperó su cuenta pero había perdido dos millones de seguidores", "preserva cuatro status IDs de la cuenta usados en la cobertura de recuperación"]'::jsonb,
	'["Medio dirigido por la víctima", "Exact X status IDs preserved", "Dos textos también reproducidos por Infobae"]'::jsonb,
	'La página no renderiza hoy el texto de los cuatro embeds y los estados exactos muestran cuenta suspendida. No resuelve la duración conflictiva ni prueba el método.',
	'Fuente primaria-afiliada de recuperación y procedencia de los estados históricos.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-bocaranda-ap-2016', 'EPrs1TEjQlRHlshc5LlRw', 8,
	'https://www.americateve.com/mundo/venezuela-ciberpiratas-toman-cuenta-afamado-periodista-n908642',
	'Venezuela: Ciberpiratas toman cuenta de afamado periodista', 'Associated Press / América TeVé', DATE '2016-05-06',
	'Visible 6 mayo 2016; cuerpo acredita Associated Press',
	transaction_timestamp(), '2026-08-30 UTC: página viva, fecha, crédito AP, cuerpo y cita del mensaje falso inspeccionados',
	'media_report', 'corroborating', 'high',
	'["Associated Press reporta que intrusos tomaron la cuenta y publicaron mensajes falsos", "reproduce una publicación falsa sobre la CIA", "reporta la acusación de Bocaranda contra seguidores oficialistas y borrado de tuits"]'::jsonb,
	'["Cable AP contemporáneo", "Independiente de Runrun para ocurrencia/contenido público", "No documenta el mecanismo SIM"]'::jsonb,
	'AP usa lenguaje “al parecer” y reproduce la atribución de la víctima; no aporta telemetría, confirmación de Twitter/Movistar ni identidad forense.',
	'Corroboración independiente fuerte de la toma y publicaciones no autorizadas.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-bocaranda-dfrlab-2026', 'EPrs1TEjQlRHlshc5LlRw', 9,
	'https://provea.org/wp-content/uploads/2026/03/VSF-DFRLab-Los_Vigilantes_en_la_Mira.pdf',
	'Los vigilantes en la mira: informe de política tecnológica', 'Venezuela Sin Filtro / DFRLab, Atlantic Council', DATE '2026-03-01',
	'Informe 2026; caso en página 53 del PDF; nota 150: entrevista con familiar que asistió a recuperar la cuenta',
	transaction_timestamp(), '2026-08-30 UTC: PDF oficial de 74 páginas abierto; párrafos 1517–1523 y nota metodológica 150 inspeccionados',
	'security_research', 'primary', 'high',
	'["documenta mediante entrevista familiar una nueva SIM Movistar, códigos SMS y cambio de contraseña", "reporta que la línea dejó de funcionar y debió recuperarse con otra SIM", "afirma acceso a mensajes directos confidenciales", "describe a los operadores como vinculados al Estado"]'::jsonb,
	'["Investigación de Venezuela Sin Filtro/DFRLab", "Nota 150: entrevista primaria con familiar que manejó recuperación", "Publicación retrospectiva diez años después"]'::jsonb,
	'No publica registros de operador/plataforma ni identifica a la persona entrevistada o a los operadores. La etiqueta “vinculados al Estado” no equivale a atribución individual o forense y se conserva a baja confianza.',
	'Fuente más detallada para el mecanismo y acceso a mensajes, con procedencia de entrevista explícita.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-bocaranda-x-728934852452585473', 'EPrs1TEjQlRHlshc5LlRw', 10,
	'https://x.com/nelsonbocaranda/status/728934852452585473',
	'Estado histórico de agradecimiento tras el hackeo (contenido actual no visible)', 'Nelson Bocaranda S. (@nelsonbocaranda)', DATE '2016-05-07',
	'Snowflake 2016-05-07T13:09:46.436Z; texto reproducido por Infobae/Runrun.es',
	transaction_timestamp(), '2026-08-30 UTC: estado exacto abierto en T3; la página muestra “This post is from a suspended account” sin texto/fecha/cuenta visible; reproducción contemporánea inspeccionada',
	'social_media', 'corroborating', 'medium',
	'["Infobae reproduce este ID como el agradecimiento de Bocaranda por apoyo tras el hackeo", "el contenido exacto ya no es visible en X"]'::jsonb,
	'["Exact status ID", "Contemporary Infobae quotation", "Runrun.es embed", "Browser-visible suspended-account limitation"]'::jsonb,
	'La inspección actual no permite validar el texto directamente; la atribución depende de reproducciones contemporáneas.',
	'Conserva procedencia exacta del mensaje de recuperación, no prueba el método.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-bocaranda-x-728785408063098882', 'EPrs1TEjQlRHlshc5LlRw', 11,
	'https://x.com/nelsonbocaranda/status/728785408063098882',
	'Estado histórico sobre recuperación de seguidores (contenido actual no visible)', 'Nelson Bocaranda S. (@nelsonbocaranda)', DATE '2016-05-07',
	'Snowflake 2016-05-07T03:15:56.117Z; texto reproducido por Infobae/Runrun.es',
	transaction_timestamp(), '2026-08-30 UTC: estado exacto abierto en T3; la página muestra “This post is from a suspended account” sin texto/fecha/cuenta visible; reproducción contemporánea inspeccionada',
	'social_media', 'corroborating', 'medium',
	'["Infobae reproduce este ID como solicitud de volver a seguir la cuenta durante la recuperación", "el contenido exacto ya no es visible en X"]'::jsonb,
	'["Exact status ID", "Contemporary Infobae quotation", "Runrun.es embed", "Browser-visible suspended-account limitation"]'::jsonb,
	'La inspección actual no permite validar el texto directamente; no prueba si el histórico/seguidores ya estaban restaurados.',
	'Conserva procedencia exacta de una actualización de recuperación.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-bocaranda-x-728747441554640896', 'EPrs1TEjQlRHlshc5LlRw', 12,
	'https://x.com/nelsonbocaranda/status/728747441554640896',
	'Estado histórico incorporado por Runrun.es (contenido no recuperado)', 'Nelson Bocaranda S. (@nelsonbocaranda)', DATE '2016-05-06',
	'Snowflake 2016-05-07T00:45:04.196Z, equivalente a 6 mayo en Venezuela',
	transaction_timestamp(), '2026-08-30 UTC: estado exacto abierto en T3; muestra únicamente “This post is from a suspended account”; Runrun.es preserva el ID sin texto renderizado',
	'social_media', 'context', 'low',
	'["Runrun.es incorporó este estado exacto en su cobertura de recuperación", "texto y fecha visual actuales no disponibles"]'::jsonb,
	'["Exact status ID", "Runrun.es embed", "Browser-visible suspended-account limitation"]'::jsonb,
	'No se recuperó texto en X, oEmbed, Runrun.es u otra reproducción fiable; no debe usarse para una afirmación sustantiva.',
	'Registro de verificación negativa y procedencia del enlace X.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-bocaranda-x-728683784019808258', 'EPrs1TEjQlRHlshc5LlRw', 13,
	'https://x.com/nelsonbocaranda/status/728683784019808258',
	'Estado histórico incorporado por Runrun.es (contenido no recuperado)', 'Nelson Bocaranda S. (@nelsonbocaranda)', DATE '2016-05-06',
	'Snowflake 2016-05-06T20:32:07.057Z',
	transaction_timestamp(), '2026-08-30 UTC: estado exacto abierto en T3; muestra únicamente “This post is from a suspended account”; Runrun.es preserva el ID sin texto renderizado',
	'social_media', 'context', 'low',
	'["Runrun.es incorporó este estado exacto en su cobertura de recuperación", "texto y fecha visual actuales no disponibles"]'::jsonb,
	'["Exact status ID", "Runrun.es embed", "Browser-visible suspended-account limitation"]'::jsonb,
	'No se recuperó texto en X, oEmbed, Runrun.es u otra reproducción fiable; no debe usarse para una afirmación sustantiva.',
	'Registro de verificación negativa y procedencia del enlace X.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Cuenta de X de Nelson Bocaranda tomada tras un reemplazo no autorizado de su SIM Movistar (mayo de 2016)',
	description = 'El 6 de mayo de 2016, personas no identificadas tomaron la cuenta de X/Twitter de Nelson Bocaranda después de obtener, según reportes contemporáneos y una entrevista familiar publicada por Venezuela Sin Filtro/DFRLab en 2026, una SIM de reemplazo para su línea Movistar y usar códigos SMS para cambiar la contraseña. Desde la cuenta se publicaron mensajes falsos que lo vinculaban con la CIA y se borraron tuits/seguidores; fuentes también reportan acceso o exposición de mensajes directos confidenciales. No se recuperaron registros de Movistar o Twitter, la solicitud original ni evidencia forense del operador. La recuperación se describe de forma conflictiva: El Estímulo y El Cooperante la sitúan el mismo viernes (aproximadamente cuatro horas), mientras Espacio Público/IPYS hablan de unas treinta horas o hasta el sábado. Bocaranda atribuyó el hecho a partidarios oficialistas y el informe de 2026 lo describe como obra de actores vinculados al Estado, pero la identidad y atribución técnica siguen sin confirmarse.',
	updated_at = transaction_timestamp()
WHERE id = 'EPrs1TEjQlRHlshc5LlRw';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2016-05-06',
	publicly_reported_at = DATE '2016-05-06', attacker_claimed_at = NULL,
	official_statement_date = DATE '2016-05-06',
	primary_timeline_date = DATE '2016-05-06',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'EPrs1TEjQlRHlshc5LlRw';

UPDATE incident_classifications
SET confidence_level = 'high',
	rationale = 'Reportes contemporáneos, un cable AP, el medio dirigido por la víctima y una entrevista familiar de 2026 respaldan la toma de la cuenta de X y su uso no autorizado. El mecanismo de SIM replacement es consistente pero carece de registro público de Movistar/Twitter.',
	source_id = 'audit-src-bocaranda-dfrlab-2026',
	updated_at = transaction_timestamp()
WHERE id = '87a6d239-684f-4e95-9486-e7f7ed321894';

UPDATE incident_vectors
SET vector = 'impersonation_spoofing',
	vector_detail = 'Fuentes reportan que una persona obtuvo una SIM de reemplazo de la línea Movistar de Bocaranda y recibió códigos SMS para cambiar la contraseña de X. No se recuperó la solicitud, validación del operador ni registro de la plataforma.',
	confidence_level = 'medium', source_id = 'audit-src-bocaranda-dfrlab-2026',
	updated_at = transaction_timestamp()
WHERE id = '12509a0f-b78a-4e63-ad7f-763c42b5a6f0';

UPDATE incident_impacts
SET exfiltration_claimed = true, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = true, contains_credentials = NULL,
	affected_system_types = '["cuenta de X/Twitter", "línea Movistar y canal SMS de recuperación"]'::jsonb,
	exposed_data_types = '["mensajes directos confidenciales reportados", "contenido público, tuits y seguidores de la cuenta"]'::jsonb,
	impact_description = 'Bocaranda perdió temporalmente el control de su cuenta y fuentes reportan publicaciones falsas, borrado de contenido/seguidores y acceso o exposición de mensajes directos. El informe de 2026 también dice que la SIM original dejó de funcionar. No se confirmó técnicamente una exfiltración o el alcance de mensajes consultados; la duración varía entre recuperación el mismo viernes y aproximadamente treinta horas.',
	service_disrupted = true, estimated_downtime_hours = NULL,
	confidentiality_impacted = true, integrity_impacted = true,
	availability_impacted = true, data_impacted = true,
	people_impacted = true, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'EPrs1TEjQlRHlshc5LlRw';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'minimal',
	information_impact = 'sensitive_personal_data', recoverability = 'regular',
	affected_scope = 'single_user', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Toma temporal de una cuenta periodística de alto alcance mediante reemplazo de SIM reportado, con mensajes falsos, pérdida/borrado de contenido y acceso a mensajes directos reportado. La víctima recuperó la cuenta; no hay pérdida económica, afectación crítica ni alcance técnico confirmado fuera de la cuenta y línea.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'EPrs1TEjQlRHlshc5LlRw';

UPDATE incident_attackers
SET incident_role = 'unknown',
	observed_summary = 'Bocaranda acusó a partidarios oficialistas; Venezuela Sin Filtro/DFRLab describió en 2026 a los operadores como vinculados al Estado con base en una entrevista familiar. No se identificó a la persona que obtuvo la SIM ni existe atribución técnica pública.',
	attribution_confidence = 'low', attribution_basis = 'researcher_assessment',
	claim_source_id = NULL, updated_at = transaction_timestamp()
WHERE incident_id = 'EPrs1TEjQlRHlshc5LlRw' AND attacker_id = 'UFclUDqtixWulbmulGaQ-';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-05-06',
	event_date_raw = 'Mediodía del viernes 6 mayo 2016, según Runrun.es/Espacio Público',
	event_type = 'compromise',
	description = 'Una persona no identificada habría obtenido una SIM de reemplazo de la línea Movistar de Bocaranda y usado códigos SMS para cambiar la contraseña de su cuenta de X; no se recuperaron registros del operador o plataforma.',
	updated_at = transaction_timestamp()
WHERE id = 'G3B9r-CoG07Gp7rGDgMQE';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-05-06', event_date_raw = 'Reportes contemporáneos del 6 mayo',
	event_type = 'publication',
	description = 'Desde la cuenta se publicaron mensajes falsos sobre la CIA y se borraron tuits/seguidores; fuentes reportaron acceso o exposición de mensajes directos confidenciales.',
	updated_at = transaction_timestamp()
WHERE id = 'e7kEANL8fpqRt9D9HxszQ';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-05-06', event_date_raw = 'Runrun.es, La Patilla, El Estímulo y AP publicaron el 6 mayo',
	event_type = 'disclosure',
	description = 'Runrun.es y medios contemporáneos informaron la toma de la cuenta; AP corroboró de forma independiente los mensajes falsos y la denuncia pública de Bocaranda.',
	updated_at = transaction_timestamp()
WHERE id = 'dm_sGRiQWnWlE_5hBG-Y5';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-05-07',
	event_date_raw = 'Conflicto: El Estímulo/El Cooperante reportan recuperación el 6 mayo; Espacio Público/IPYS, unas 30 horas o hasta el 7 mayo',
	event_type = 'remediation',
	description = 'Bocaranda recuperó el control y gestionó la restauración de seguidores/histórico; la hora y duración exactas no pueden fijarse por versiones incompatibles.',
	updated_at = transaction_timestamp()
WHERE id = 'kQ2ZWwf68kTQgcrLI2zLI';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://provea.org/wp-content/uploads/2026/03/VSF-DFRLab-Los_Vigilantes_en_la_Mira.pdf',
	missing_evidence_items = '["registro o declaración de Movistar sobre la SIM de reemplazo", "registro de recuperación/autenticación de Twitter/X", "solicitud/carta usada para obtener la SIM", "captura íntegra y autenticada de mensajes directos expuestos", "hora exacta de pérdida y recuperación", "identidad y evidencia técnica de atribución"]'::jsonb,
	conflicting_evidence_items = '["El Estímulo y El Cooperante reportan recuperación el 6 de mayo; Espacio Público/IPYS indican unas treinta horas o hasta el 7 de mayo.", "Bocaranda atribuyó el hecho a partidarios oficialistas y DFRLab habla de actores vinculados al Estado, pero no existe atribución técnica o identidad pública.", "Los cuatro estados X exactos incorporados por Runrun.es hoy muestran cuenta suspendida; dos sobreviven como texto reproducido y dos no tienen contenido recuperado."]'::jsonb,
	analyst_notes = '["Las cinco fuentes almacenadas, cuatro fuentes nuevas y cuatro estados X exactos se inspeccionaron/documentaron por separado.", "Runrun.es es el medio dirigido por la víctima y origina gran parte del relato contemporáneo; La Patilla, Espacio Público e IPYS no son corroboración independiente del método.", "AP corrobora independientemente la toma y mensajes falsos, pero no el SIM replacement.", "El informe Venezuela Sin Filtro/DFRLab cita una entrevista con un familiar que ayudó a recuperar la cuenta; es evidencia retrospectiva sustantiva, no registro de operador.", "El incidente N33 de 2011 es una relación histórica distinta con fecha individual incierta, no un duplicado."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_017_bocaranda_2016',
	updated_at = transaction_timestamp()
WHERE incident_id = 'EPrs1TEjQlRHlshc5LlRw';

DELETE FROM record_translations
WHERE record_id IN (
	'EPrs1TEjQlRHlshc5LlRw',
	'D44g0eLoaMXTWtRZhtrhH', 'FfPVeLzMVbsNYPwzIbLTm',
	'W8HKP1ANTZnk2z4dxzmGv', 'l_xt3KSv8aUautsR5MoyD',
	'kUaGnoW0ua3c2MYGZ_8f9',
	'87a6d239-684f-4e95-9486-e7f7ed321894',
	'12509a0f-b78a-4e63-ad7f-763c42b5a6f0',
	'G3B9r-CoG07Gp7rGDgMQE', 'e7kEANL8fpqRt9D9HxszQ',
	'dm_sGRiQWnWlE_5hBG-Y5', 'kQ2ZWwf68kTQgcrLI2zLI'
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
		RAISE EXCEPTION 'batch-011 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
