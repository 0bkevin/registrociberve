\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'go4OXc2UOWw2XMqkFSBAZ') <> 1 THEN
		RAISE EXCEPTION 'batch-010 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'go4OXc2UOWw2XMqkFSBAZ') <> 5 THEN
		RAISE EXCEPTION 'batch-010 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'go4OXc2UOWw2XMqkFSBAZ',
		'08zLjeus3uGjMMCHY5CNm', '0T5YyCoMBmx-s_5C3thMm',
		'haGz-fcxVL9awMh9oSpP4', 'K_AQDFcdabnRUJhcIFfTb',
		'ah4XV8ZbsVJKGJUttxsHW',
		'e63247af-b425-48f1-b928-5eaba65065c3',
		'14fbf3ee-e51b-4b5c-be19-b6232ada8ad2',
		'Hfe72OAY5syQNvju_f6Uq', 'Q0LRf0xYPdgUENjzyAnWm',
		'JX8cnEvwVJLfb0weM9eQ2', 'Ci1jECDsQMuN2YTXC-Cmi'
	)) <> 38 THEN
		RAISE EXCEPTION 'batch-010 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET published_at = DATE '2016-05-09',
	published_at_raw = 'Página visible 10 mayo 2016; cuerpo del llamado: Ginebra-París, 9 mayo 2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva, fecha, autoría conjunta y párrafos específicos del incidente inspeccionados; contenido coincide con la alerta OMCT de 2016',
	confidence_level = 'medium',
	supported_claims = '["el Observatorio FIDH/OMCT informó que la cuenta personal de Facebook de Prado fue comprometida la tarde del 26 de abril", "informó publicaciones falsas y fotografías difamatorias desde la cuenta", "informó una campaña simultánea en Twitter y fotografías de comunicaciones privadas por correo", "atribuyó los hechos a fuentes recibidas, sin aportar evidencia técnica ni identificar al operador"]'::jsonb,
	traceability = '["Alerta institucional conjunta FIDH/OMCT", "Fecha del cuerpo 9 mayo 2016", "Versión paralela en OMCT", "No es declaración directa de la víctima ni informe forense"]'::jsonb,
	uncertainty_explanation = 'La alerta dice haber recibido información de fuentes fidedignas y usa el 26 de abril, mientras Amnistía y Front Line Defenders sitúan el hecho el 23. No identifica método, cuenta de correo de origen, duración de la pérdida de control ni responsable.',
	relevance_explanation = 'Fuente institucional contemporánea que respalda el reporte del compromiso y la campaña, no una verificación técnica independiente.',
	updated_at = transaction_timestamp()
WHERE id = '08zLjeus3uGjMMCHY5CNm';

UPDATE incident_evidence_sources
SET title = 'Difamación contra Humberto Prado Sifontes',
	published_at = DATE '2016-05-17',
	published_at_raw = 'Actualización visible: 17 mayo 2016; hechos descritos desde 23 abril 2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: página viva en español, bloque de actualización, fecha y contenido del incidente inspeccionados',
	confidence_level = 'medium',
	supported_claims = '["Front Line Defenders informó el compromiso de Facebook el 23 de abril", "describió una fotografía de perfil manipulada, acusaciones falsas y la etiqueta #HumbertoPradoPranDePolar", "informó la publicación de supuestos intercambios privados de correo", "informó que Prado denunció los hechos ante el Ministerio Público el 27 de abril"]'::jsonb,
	traceability = '["Página institucional de Front Line Defenders", "Versión inglesa equivalente", "Relato basado en información recibida; no adjunta denuncia ni artefactos técnicos"]'::jsonb,
	uncertainty_explanation = 'No publica la denuncia, los mensajes originales, datos de Facebook ni evidencia sobre el acceso al correo. Su fecha del 23 de abril contradice el 26 de abril indicado por FIDH/OMCT.',
	relevance_explanation = 'Corrobora institucionalmente el reporte del incidente y la denuncia, con limitaciones explícitas.',
	updated_at = transaction_timestamp()
WHERE id = '0T5YyCoMBmx-s_5C3thMm';

UPDATE incident_evidence_sources
SET title = 'Defamation against Humberto Prado Sifontes',
	published_at = DATE '2016-05-17',
	published_at_raw = 'Visible update: 17 May 2016; described events begin 23 April 2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live English page, update block, date and incident content inspected',
	evidence_purpose = 'context', confidence_level = 'medium',
	supported_claims = '["English-language version of the same Front Line Defenders account of a 23 April Facebook compromise", "repeats the altered image, hashtag, purported private-email exchanges and reported 27 April complaint"]'::jsonb,
	traceability = '["Language version of evidence 0T5YyCoMBmx-s_5C3thMm", "Not independent corroboration"]'::jsonb,
	uncertainty_explanation = 'This is the English rendering of the same institutional case page, not a separate investigation or source. It supplies no platform, complaint or forensic record.',
	relevance_explanation = 'Retained for language provenance and checked independently, but counted only as duplicate context.',
	updated_at = transaction_timestamp()
WHERE id = 'haGz-fcxVL9awMh9oSpP4';

UPDATE incident_evidence_sources
SET title = 'Actos de difamación acontecidos contra el Sr. Humberto Prado Sifontes (caso distinto de 2013)',
	published_at = DATE '2013-04-10',
	published_at_raw = 'Visible: Venezuela, 10.04.13',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: URL exacta abierta e inspeccionada; la página viva corresponde a un llamamiento de 2013 sobre declaraciones de Iris Varela, no al incidente de Facebook de 2016',
	source_category = 'official_statement', evidence_purpose = 'context',
	confidence_level = 'low',
	supported_claims = '["la URL almacenada contiene un caso distinto del 10 de abril de 2013 y no respalda el incidente de 2016"]'::jsonb,
	traceability = '["Bad-link audit preserved", "Correct 2016 OMCT alert added separately"]'::jsonb,
	uncertainty_explanation = 'Fuente no pertinente al registro de abril de 2016. Se conserva como fila auditada para no ocultar el error histórico de enlace.',
	relevance_explanation = 'No usar para ninguna afirmación del incidente de 2016.',
	updated_at = transaction_timestamp()
WHERE id = 'K_AQDFcdabnRUJhcIFfTb';

UPDATE incident_evidence_sources
SET published_at = DATE '2016-05-06',
	published_at_raw = 'Amnesty USA landing page: UA 104/16; action ended 9 May 2016; underlying Amnesty issue date 6 May 2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live Amnesty USA landing page inspected in browser; summary and action status visible; linked legacy PDF unavailable there, so the global Amnesty PDF was inspected and added separately',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["Amnesty USA published urgent action UA 104/16 concerning threats against Prado", "the action requested investigation into interception of his communications", "the landing page itself does not set out the Facebook incident in detail"]'::jsonb,
	traceability = '["Official Amnesty USA landing page", "Detailed Spanish Amnesty PDF added as separate evidence", "Legacy landing-page PDF link unavailable"]'::jsonb,
	uncertainty_explanation = 'La página resumida no ofrece por sí sola el detalle técnico o cronológico del compromiso de Facebook.',
	relevance_explanation = 'Corrobora la existencia y alcance general de la acción urgente; el PDF global es la fuente sustantiva.',
	updated_at = transaction_timestamp()
WHERE id = 'ah4XV8ZbsVJKGJUttxsHW';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-humberto-prado-amnesty-2016', 'go4OXc2UOWw2XMqkFSBAZ', 6,
	'https://www.amnesty.org/es/wp-content/uploads/sites/4/2021/05/AMR5339522016SPANISH.pdf',
	'Defensor de derechos humanos amenazado: Humberto Prado Sifontes (AU 104/16)',
	'Amnistía Internacional', DATE '2016-05-06',
	'Índice AMR 53/3952/2016; fecha de emisión 6 mayo 2016',
	transaction_timestamp(), '2026-08-30 UTC: PDF oficial de dos páginas abierto; texto completo, fecha, párrafos del 23 de abril y solicitud de investigación inspeccionados',
	'official_statement', 'primary', 'high',
	'["sitúa el compromiso de la cuenta personal de Facebook en la tarde del 23 de abril de 2016", "describe mensajes y una fotografía alterada publicados desde la cuenta", "informa que cuentas en Twitter replicaron el contenido y publicaron comunicaciones privadas por correo", "califica la publicación como violación de privacidad y pide investigar la intervención de comunicaciones"]'::jsonb,
	'["PDF oficial contemporáneo de Amnistía Internacional", "Texto y fecha visibles", "Corroborado por Front Line Defenders y, con fecha distinta, FIDH/OMCT"]'::jsonb,
	'Es una acción urgente de derechos humanos, no un informe forense. No demuestra qué cuenta originó las comunicaciones, su autenticidad técnica, el método de acceso, duración, recuperación o autoría.',
	'Fuente institucional más clara para fecha, compromiso reportado y alcance públicamente descrito.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-humberto-prado-omct-2016', 'go4OXc2UOWw2XMqkFSBAZ', 7,
	'https://www.omct.org/es/recursos/llamamientos-urgentes/repeated-harassment-and-threats-against-humberto-prado-director-of-the-venezeulan-observatory-of-prisons-ovp',
	'Hostigamiento repetido y amenazas en contra de Humberto Prado, Director del OVP',
	'OMCT / Observatorio para la Protección de los Defensores de Derechos Humanos', DATE '2016-05-09',
	'Visible Venezuela 09.05.16; cuerpo Ginebra-París, 9 mayo 2016',
	transaction_timestamp(), '2026-08-30 UTC: página viva completa abierta; fecha, autoría conjunta y párrafos 82–91 del incidente inspeccionados',
	'official_statement', 'corroborating', 'medium',
	'["informa que la cuenta personal de Facebook fue comprometida el 26 de abril y usada para contenido falso", "informa campaña simultánea en Twitter y fotografías de comunicaciones privadas de correo"]'::jsonb,
	'["Página oficial OMCT", "Mismo llamado conjunto que la fila FIDH; no es corroboración independiente"]'::jsonb,
	'La alerta se basa en informaciones recibidas y difiere de Amnistía/Front Line Defenders en la fecha. No contiene evidencia de plataforma o forense.',
	'Corrige el enlace OMCT erróneo y conserva la versión institucional paralela del llamado conjunto.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Fuentes de derechos humanos reportan el compromiso de la cuenta de Facebook de Humberto Prado en una campaña difamatoria (abril de 2016)',
	description = 'El 23 de abril de 2016 —aunque FIDH/OMCT sitúan el hecho el 26 de abril— Amnistía Internacional y Front Line Defenders reportaron que la cuenta personal de Facebook de Humberto Prado Sifontes, director del Observatorio Venezolano de Prisiones, fue comprometida y utilizada para publicar mensajes falsos y una imagen manipulada que lo calificaba de “pran” y alegaba vínculos con Empresas Polar. En Twitter circuló #HumbertoPradoPranDePolar y se publicaron imágenes presentadas como comunicaciones privadas de correo. Las fuentes institucionales documentan esos reportes y la campaña pública, pero no prueban qué cuenta produjo las comunicaciones, el método inicial, la exfiltración técnica, el tiempo de pérdida de control ni la identidad del responsable. Front Line Defenders informa que Prado presentó una denuncia ante el Ministerio Público el 27 de abril; no se localizó copia pública de la denuncia. No hay evidencia pública de afectación a sistemas internos del OVP, interrupción prolongada de un servicio o pérdidas económicas.',
	updated_at = transaction_timestamp()
WHERE id = 'go4OXc2UOWw2XMqkFSBAZ';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2016-04-23',
	publicly_reported_at = DATE '2016-05-06', attacker_claimed_at = NULL,
	official_statement_date = DATE '2016-05-06',
	primary_timeline_date = DATE '2016-04-23',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'go4OXc2UOWw2XMqkFSBAZ';

UPDATE incident_classifications
SET confidence_level = 'high',
	rationale = 'Amnistía Internacional, Front Line Defenders y el llamado conjunto FIDH/OMCT reportan convergentemente el control no autorizado de la cuenta de Facebook y su uso para una campaña difamatoria. Esas fuentes no establecen el método ni autoría.',
	source_id = 'audit-src-humberto-prado-amnesty-2016',
	updated_at = transaction_timestamp()
WHERE id = 'e63247af-b425-48f1-b928-5eaba65065c3';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Las fuentes reportan apropiación de una cuenta personal de Facebook, pero no identifican phishing, reutilización de credenciales, recuperación abusiva, compromiso de correo ni otro método de acceso inicial.',
	confidence_level = 'unknown',
	source_id = 'audit-src-humberto-prado-amnesty-2016',
	updated_at = transaction_timestamp()
WHERE id = '14fbf3ee-e51b-4b5c-be19-b6232ada8ad2';

UPDATE incident_impacts
SET exfiltration_claimed = true, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = true, contains_credentials = NULL,
	affected_system_types = '["cuenta personal de Facebook", "origen de comunicaciones de correo no establecido"]'::jsonb,
	exposed_data_types = '["supuestas comunicaciones privadas por correo relacionadas con su trabajo", "contenido e imagen de perfil manipulados"]'::jsonb,
	impact_description = 'Fuentes institucionales reportan que la cuenta personal de Facebook fue usada para publicar material falso y que en Twitter aparecieron imágenes presentadas como comunicaciones privadas. La publicación y la afectación de integridad/privacidad están reportadas, pero no se confirmó técnicamente la autenticidad u origen de los correos, una exfiltración, el método de acceso, el tiempo de pérdida de control o una afectación a sistemas del OVP.',
	service_disrupted = false, estimated_downtime_hours = NULL,
	confidentiality_impacted = true, integrity_impacted = true,
	availability_impacted = NULL, data_impacted = true,
	people_impacted = true, systems_impacted = true,
	money_impacted = false, service_availability_impacted = false,
	updated_at = transaction_timestamp()
WHERE incident_id = 'go4OXc2UOWw2XMqkFSBAZ';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'minimal',
	information_impact = 'sensitive_personal_data', recoverability = 'unknown',
	affected_scope = 'single_user', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Compromiso reportado de una cuenta personal de un defensor de derechos humanos, publicación difamatoria y aparente exposición de comunicaciones privadas. No hay prueba técnica de exfiltración, alcance más allá de la cuenta, interrupción de servicio o pérdida económica.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'go4OXc2UOWw2XMqkFSBAZ';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-04-23',
	event_date_raw = 'Amnistía Internacional y Front Line Defenders: 23 abril; FIDH/OMCT: tarde del 26 abril',
	event_type = 'compromise',
	description = 'Fuentes institucionales reportaron que la cuenta personal de Facebook de Humberto Prado fue comprometida y usada para publicar mensajes falsos y una fotografía manipulada; la fecha difiere entre el 23 y el 26 de abril.',
	updated_at = transaction_timestamp()
WHERE id = 'Q0LRf0xYPdgUENjzyAnWm';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-04-23',
	event_date_raw = 'Fecha de Amnistía/Front Line Defenders; FIDH/OMCT sitúan la campaña el 26 abril',
	event_type = 'publication',
	description = 'La campaña en Twitter replicó acusaciones, #HumbertoPradoPranDePolar e imágenes presentadas como comunicaciones privadas; las fuentes no establecen su autenticidad técnica ni la cuenta de origen.',
	updated_at = transaction_timestamp()
WHERE id = 'Hfe72OAY5syQNvju_f6Uq';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-04-27', event_date_raw = 'Fecha informada por Front Line Defenders',
	event_type = 'disclosure',
	description = 'Front Line Defenders informó que Humberto Prado presentó una denuncia ante el Ministerio Público; no se localizó una copia pública para inspección.',
	updated_at = transaction_timestamp()
WHERE id = 'JX8cnEvwVJLfb0weM9eQ2';

UPDATE incident_chronology_events
SET occurred_at = DATE '2016-05-06', event_date_raw = 'Amnistía Internacional, AU 104/16, AMR 53/3952/2016',
	event_type = 'publication',
	description = 'Amnistía Internacional publicó una acción urgente que detalló el compromiso reportado, la campaña y las comunicaciones privadas; FIDH/OMCT publicaron su llamado conjunto el 9 de mayo y Front Line Defenders actualizó el caso el 17 de mayo.',
	updated_at = transaction_timestamp()
WHERE id = 'Ci1jECDsQMuN2YTXC-Cmi';

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://www.amnesty.org/es/wp-content/uploads/sites/4/2021/05/AMR5339522016SPANISH.pdf',
	missing_evidence_items = '["declaración directa o copia pública de la denuncia de Humberto Prado", "registros o confirmación de Facebook", "publicaciones originales de Facebook y estados exactos de X de la campaña", "método de acceso y duración/recuperación de la cuenta", "autenticidad y cuenta de origen de las comunicaciones de correo", "identidad del responsable"]'::jsonb,
	conflicting_evidence_items = '["Amnistía Internacional y Front Line Defenders indican 23 de abril; FIDH/OMCT indican 26 de abril.", "Las fuentes describen comunicaciones privadas publicadas, pero no permiten confirmar una exfiltración técnica ni su origen.", "La URL OMCT almacenada apuntaba a un caso distinto del 10 de abril de 2013; la alerta correcta del 9 de mayo de 2016 se añadió por separado."]'::jsonb,
	analyst_notes = '["Las cinco fuentes almacenadas y las dos filas nuevas se inspeccionaron y documentaron individualmente.", "La versión inglesa de Front Line Defenders y las páginas paralelas FIDH/OMCT no son corroboración independiente de sus respectivas versiones.", "El PDF de Amnistía ofrece el detalle institucional más claro y usa lenguaje de acción urgente, no evidencia forense.", "No se recuperó un estado X exacto para adjuntar; no se usó disponibilidad de perfil o HTTP como prueba.", "La búsqueda integral de 360 registros no encontró duplicado; el incidente de Twitter de Humberto Prado en 2012 es distinto."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_016_humberto_prado',
	updated_at = transaction_timestamp()
WHERE incident_id = 'go4OXc2UOWw2XMqkFSBAZ';

DELETE FROM record_translations
WHERE record_id IN (
	'go4OXc2UOWw2XMqkFSBAZ',
	'08zLjeus3uGjMMCHY5CNm', '0T5YyCoMBmx-s_5C3thMm',
	'haGz-fcxVL9awMh9oSpP4', 'K_AQDFcdabnRUJhcIFfTb',
	'ah4XV8ZbsVJKGJUttxsHW',
	'e63247af-b425-48f1-b928-5eaba65065c3',
	'14fbf3ee-e51b-4b5c-be19-b6232ada8ad2',
	'Hfe72OAY5syQNvju_f6Uq', 'Q0LRf0xYPdgUENjzyAnWm',
	'JX8cnEvwVJLfb0weM9eQ2', 'Ci1jECDsQMuN2YTXC-Cmi'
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
		RAISE EXCEPTION 'batch-010 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
