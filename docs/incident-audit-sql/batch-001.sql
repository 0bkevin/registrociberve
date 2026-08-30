\set ON_ERROR_STOP on

BEGIN;

-- Guard the exact three-record batch before applying any adjudicated changes.
DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id IN (
		'FxsgaGcmW9GkdNHNtYNLa',
		'n33-berenice-gomez-twitter-2011-09',
		'n33-ibeyise-pacheco-twitter-2011-09'
	)) <> 3 THEN
		RAISE EXCEPTION 'batch-001 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id IN (
		'FxsgaGcmW9GkdNHNtYNLa',
		'n33-berenice-gomez-twitter-2011-09',
		'n33-ibeyise-pacheco-twitter-2011-09'
	)) <> 7 THEN
		RAISE EXCEPTION 'batch-001 evidence precondition failed';
	END IF;
END $$;

-- FxsgaGcmW9GkdNHNtYNLa: retain, but distinguish the actor's public claim
-- from independently verified intrusion or exfiltration.
UPDATE incidents
SET title = 'SwichSmoke reclama haber filtrado datos de usuarios de CANTV y mensajes de Movilnet (Operación Venezuela)',
	description = 'El 28/29 de julio de 2011, la cuenta de Pastebin «smoke_ve», vinculada en la propia página a @SwichSmoke, afirmó haber obtenido acceso a CANTV desde el 25 de julio y publicó una supuesta filtración bajo #OpCantv/Operación Venezuela. El texto atribuyó el material a datos de usuarios y del proxy de CANTV y a algunos mensajes de Movilnet, y enlazó un archivo anunciado como de 5,6 MB. DataBreaches.net reprodujo la reclamación el 29 de julio. La procedencia y autenticidad del conjunto, el alcance de cualquier intrusión y la afectación de sistemas no fueron confirmados por CANTV, Movilnet ni por una fuente técnica independiente. No se encontró evidencia pública verificable de interrupción del servicio.',
	updated_at = transaction_timestamp()
WHERE id = 'FxsgaGcmW9GkdNHNtYNLa';

UPDATE incident_date_summaries
SET attacker_claimed_at = DATE '2011-07-28',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa';

UPDATE incident_chronology_events
SET event_type = 'claim',
	description = 'La publicación de SwichSmoke afirmó que el acceso atribuido a CANTV se mantenía desde el 25 de julio; no existe confirmación independiente del compromiso ni de esa fecha.',
	updated_at = transaction_timestamp()
WHERE id = 'J7AX7O-yJHQj8NjtAFhrG';

UPDATE incident_chronology_events
SET description = 'SwichSmoke publica en Pastebin (#OpCantv / Operación Venezuela) datos que atribuye a usuarios y al proxy de CANTV, además de mensajes que atribuye a Movilnet.',
	updated_at = transaction_timestamp()
WHERE id = 'RKBY8Iff-zA8tiZoXF49P';

UPDATE incident_chronology_events
SET description = 'DataBreaches.net informa sobre la reclamación de SwichSmoke y el archivo anunciado; la nota reproduce al actor y no valida técnicamente la procedencia del material.',
	updated_at = transaction_timestamp()
WHERE id = 'UIW23dRKVTkMojX-NnWzr';

UPDATE incident_chronology_events
SET description = 'DataBreaches.net informa sobre nuevas reclamaciones de SwichSmoke dentro de Operación Venezuela; la nota se conserva como contexto de campaña y no prueba este caso de CANTV/Movilnet.',
	updated_at = transaction_timestamp()
WHERE id = 'XtVHh898Q5Opbga-R_CoQ';

UPDATE incident_evidence_sources
SET published_at = DATE '2011-07-28',
	published_at_raw = 'Thursday 28th of July 2011 09:04:08 PM CDT (2011-07-29 UTC)',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live page and raw paste inspected',
	supported_claims = '["publicación de una reclamación de SwichSmoke sobre CANTV", "muestra pública de datos que el actor atribuyó a usuarios de CANTV", "material de proxy atribuido a CANTV", "mensajes atribuidos a Movilnet", "Operación Venezuela / #OpCantv", "acceso desde el 25 de julio alegado por el actor"]'::jsonb,
	uncertainty_explanation = 'La página prueba que la reclamación y una muestra fueron publicadas, pero no autentica la procedencia de los datos, el acceso alegado, el alcance ni la atribución técnica.',
	relevance_explanation = 'Fuente primaria de la reclamación pública que define este registro; no equivale a confirmación independiente.',
	updated_at = transaction_timestamp()
WHERE id = '6yqphLgYJuPjfi4_CEMDU';

UPDATE incident_evidence_sources
SET published_at = DATE '2011-08-07',
	published_at_raw = 'Sunday 7th of August 2011 08:44:24 PM CDT; text marked EDIT 9/AGO/2011',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live page and raw paste inspected',
	evidence_purpose = 'context',
	supported_claims = '["continuidad de la campaña Operación Venezuela reclamada por SwichSmoke", "CANTV y Movilnet mencionadas como empresas atendidas por Servisystem, no como objetivos confirmados en esta publicación"]'::jsonb,
	uncertainty_explanation = 'Es una reclamación del mismo actor, no corroboración independiente, y no establece por sí sola un compromiso de CANTV o Movilnet.',
	relevance_explanation = 'Contexto de la campaña y de una mención posterior a CANTV/Movilnet.',
	updated_at = transaction_timestamp()
WHERE id = 'FgtE-Bgs3YRr9dnoxfiU-';

UPDATE incident_evidence_sources
SET title = 'CANTV, Venezuela’s largest company, hacked by @SwichSmoke',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: direct page blocked by Cloudflare; official WordPress REST content and archived page inspected',
	archived_url = 'https://web.archive.org/web/20230605095551id_/https://www.databreaches.net/cantv-venezuelas-largest-company-hacked-by-swichsmoke/',
	confidence_level = 'medium',
	supported_claims = '["reporte contemporáneo de la reclamación contra CANTV", "archivo RAR anunciado como de 5,6 MB", "reproducción de afirmaciones sobre datos y material atribuidos a CANTV y Movilnet", "publicación del 29 de julio de 2011"]'::jsonb,
	uncertainty_explanation = 'La nota reproduce el comunicado del actor; no ofrece validación forense ni autentica el archivo o su procedencia.',
	relevance_explanation = 'Corrobora la existencia y fecha pública de la reclamación, no la autenticidad del supuesto incidente.',
	updated_at = transaction_timestamp()
WHERE id = 'IeIlLCtjQxexPpCXTYb2K';

UPDATE incident_evidence_sources
SET title = '3 sites hacked and data leaked in “Operation Venezuela” by @SwichSmoke',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: direct page blocked; official WordPress REST content and archived copy inspected',
	archived_url = 'https://web.archive.org/web/20250805073143id_/https://databreaches.net/2011/08/19/3-sites-hacked-and-data-leaked-in-operation-venezuela-by-swichsmoke/',
	supported_claims = '["continuidad de Operación Venezuela reclamada por SwichSmoke", "reclamaciones posteriores contra entidades venezolanas"]'::jsonb,
	uncertainty_explanation = 'La nota no menciona CANTV ni Movilnet y procede del mismo medio secundario; solo aporta contexto de campaña.',
	relevance_explanation = 'Contexto posterior de Operación Venezuela, sin soporte directo para este incidente.',
	updated_at = transaction_timestamp()
WHERE id = 'coMLtBnASR-ikLCha2UTX';

UPDATE incident_evidence_sources
SET title = 'AntiSec - Hackeos a páginas venezolanas',
	published_at = DATE '2011-07-19',
	published_at_raw = '2011-07-19T03:41:00+02:00',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live canonical page inspected',
	supported_claims = '["CANTV.NET incluida en una lista contemporánea de objetivos alegados o pendientes de SwichSmoke", "contexto de una campaña hacktivista contra sitios venezolanos"]'::jsonb,
	uncertainty_explanation = 'La publicación usa lenguaje de rumor y lista objetivos alegados o pendientes; no verifica un compromiso de CANTV.',
	relevance_explanation = 'Contexto contemporáneo de baja calidad, anterior a la reclamación específica.',
	updated_at = transaction_timestamp()
WHERE id = '3byjpQppfgD0GAU7qblkY';

UPDATE incident_classifications
SET confidence_level = 'medium',
	rationale = 'El Pastebin de smoke_ve muestra una reclamación pública y una muestra de datos atribuidos a CANTV/Movilnet. La divulgación alegada encaja en fuga de información confidencial, pero ninguna fuente técnica u oficial autentica la procedencia o el alcance.',
	source_id = '6yqphLgYJuPjfi4_CEMDU',
	updated_at = transaction_timestamp()
WHERE id = '37b7af2e-713b-4113-b571-c24cf52e35cf';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'El vector de acceso no se ha establecido públicamente. El actor mencionó Pangolin e inyección, pero la publicación no permite atribuir con rigor una técnica concreta al supuesto acceso.',
	confidence_level = 'unknown',
	source_id = '6yqphLgYJuPjfi4_CEMDU',
	updated_at = transaction_timestamp()
WHERE id = 'cf33a3c4-96c0-47bc-b147-f360d1b36780';

UPDATE incident_impacts
SET exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL,
	contains_payment_data = NULL,
	contains_personal_data = NULL,
	contains_credentials = NULL,
	affected_system_types = '["supuesta base de datos de clientes de CANTV", "material de proxy atribuido a CANTV", "mensajes atribuidos a Movilnet"]'::jsonb,
	exposed_data_types = '["datos personales, credenciales, PIN y números de tarjeta alegados por el actor", "mensajes de Movilnet alegados por el actor"]'::jsonb,
	impact_description = 'SwichSmoke publicó en Pastebin una muestra y reclamó haber filtrado datos de usuarios y material de CANTV, además de mensajes de Movilnet. DataBreaches.net reprodujo la reclamación, pero no validó la procedencia o autenticidad. Por ello se conserva la exfiltración como alegada, no confirmada. No se encontró evidencia verificable de interrupción del servicio.',
	confidentiality_impacted = NULL,
	integrity_impacted = NULL,
	availability_impacted = NULL,
	data_impacted = NULL,
	people_impacted = NULL,
	systems_impacted = NULL,
	service_availability_impacted = NULL,
	updated_at = transaction_timestamp()
WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa';

UPDATE incident_severity_assessments
SET severity_level = 'medium',
	functional_impact = 'unknown',
	information_impact = 'suspected',
	recoverability = 'unknown',
	public_confidence_impact = 'limited',
	rationale = 'La reclamación involucra datos potencialmente sensibles, pero su autenticidad, procedencia, volumen y alcance no están verificados y no hay evidencia de indisponibilidad. La severidad se conserva como media con confianza media.',
	confidence_level = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa';

UPDATE incident_attackers
SET attribution_confidence = 'medium',
	observed_summary = 'La cuenta smoke_ve se identificó y enlazó públicamente con SwichSmoke y reclamó la operación. Esto sustenta una atribución como actor reclamante, no una atribución técnica independiente.',
	updated_at = transaction_timestamp()
WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa' AND attacker_id = 'bsIIOecktTyIPi5Ow5R35';

UPDATE incident_victims
SET incident_victim_role = 'indirect_victim',
	updated_at = transaction_timestamp()
WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa' AND victim_id = 'nsJiYI-lxx-kfwdxrrbMA';

UPDATE incident_verifications
SET strongest_source_url = 'https://pastebin.com/2dJa9WPL',
	missing_evidence_items = '["declaración oficial de CANTV o Movilnet", "validación técnica independiente de la procedencia y autenticidad del material", "archivo descargable preservado y verificable", "volumen de afectados y vector de acceso"]'::jsonb,
	conflicting_evidence_items = '["La muestra pública demuestra que se publicaron datos, pero no demuestra que procedieran de CANTV/Movilnet ni que el acceso alegado ocurriera."]'::jsonb,
	analyst_notes = '["Los cinco registros de evidencia fueron inspeccionados individualmente. Los dos Pastebin son reclamaciones del mismo actor; las dos notas de DataBreaches comparten editor y la primera reproduce el comunicado; Anonymous Hispano es contexto de baja calidad.", "No hay fuente X/Twitter almacenada para este incidente; el enlace histórico de perfil incrustado no fue utilizado como prueba."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_001_fxsga',
	updated_at = transaction_timestamp()
WHERE incident_id = 'FxsgaGcmW9GkdNHNtYNLa';

-- Two named N33 victims: attach the root-checked contemporaneous source and the
-- detailed Espacio Público registry, then remove unsupported victim-specific
-- phishing, private-message exposure, and forensic attribution.
INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-n33-berenice-gomez-twitter-2011-09-2',
	'n33-berenice-gomez-twitter-2011-09', 2,
	'https://espaciopublico.ong/irregularidades-provocan-zozobra-entre-usuarios-venezolanos-de-la-red-social-twitter/',
	'Irregularidades provocan zozobra entre usuarios venezolanos de la red social Twitter',
	'Espacio Público', DATE '2011-09-05', '5 de septiembre de 2011',
	transaction_timestamp(), '2026-08-30 UTC: live page inspected',
	'media_report', 'corroborating', 'high',
	'["Berenice Gómez entre las cuentas afectadas", "N33 reclamó la campaña", "Gómez y Leonardo Padrón denunciaron la pérdida de sus cuentas ante el CICPC"]'::jsonb,
	'[]'::jsonb,
	'La nota no establece el vector técnico, la hora exacta, el alcance sobre datos privados ni atribución forense.',
	'Reporte venezolano contemporáneo que identifica a la víctima y su denuncia.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-n33-berenice-gomez-twitter-2011-09-3',
	'n33-berenice-gomez-twitter-2011-09', 3,
	'https://espaciopublico.ong/situacion-de-la-libertad-de-expresion-en-venezuela-2011/',
	'Situación del derecho a la libertad de expresión en Venezuela 2011',
	'Espacio Público', DATE '2012-05-07', '7 de mayo de 2012; tabla: 3 de septiembre de 2011',
	transaction_timestamp(), '2026-08-30 UTC: live report and incident table inspected',
	'public_record', 'primary', 'high',
	'["registro de Berenice Gómez el 3 de septiembre de 2011", "Twitter y dos cuentas de correo electrónico registradas como cuentas violadas", "documentación venezolana de la campaña N33"]'::jsonb,
	'[]'::jsonb,
	'El registro documenta fecha y cuentas afectadas, pero no demuestra método, acceso a contenido privado ni atribución forense.',
	'Registro anual de Espacio Público basado en monitoreo y documentación de casos venezolanos.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-n33-ibeyise-pacheco-twitter-2011-09-2',
	'n33-ibeyise-pacheco-twitter-2011-09', 2,
	'https://espaciopublico.ong/irregularidades-provocan-zozobra-entre-usuarios-venezolanos-de-la-red-social-twitter/',
	'Irregularidades provocan zozobra entre usuarios venezolanos de la red social Twitter',
	'Espacio Público', DATE '2011-09-05', '5 de septiembre de 2011',
	transaction_timestamp(), '2026-08-30 UTC: live page inspected',
	'media_report', 'corroborating', 'high',
	'["Ibéyise Pacheco entre las cuentas afectadas", "N33 reclamó la campaña", "primer reporte venezolano comprobado en la revisión"]'::jsonb,
	'[]'::jsonb,
	'La nota no establece el vector técnico, el alcance sobre datos privados ni atribución forense.',
	'Reporte venezolano contemporáneo que identifica a la víctima y la campaña.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-n33-ibeyise-pacheco-twitter-2011-09-3',
	'n33-ibeyise-pacheco-twitter-2011-09', 3,
	'https://espaciopublico.ong/situacion-de-la-libertad-de-expresion-en-venezuela-2011/',
	'Situación del derecho a la libertad de expresión en Venezuela 2011',
	'Espacio Público', DATE '2012-05-07', '7 de mayo de 2012; tabla: 31 de agosto de 2011',
	transaction_timestamp(), '2026-08-30 UTC: live report and incident table inspected',
	'public_record', 'primary', 'high',
	'["registro de Ibéyise Pacheco el 31 de agosto de 2011", "Twitter y correo electrónico registrados como cuentas violadas", "documentación venezolana de la campaña N33"]'::jsonb,
	'[]'::jsonb,
	'El registro documenta fecha y cuentas afectadas, pero no demuestra método, acceso a contenido privado ni atribución forense.',
	'Registro anual de Espacio Público basado en monitoreo y documentación de casos venezolanos.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_evidence_sources
SET title = 'Pro-government hackers hound Venezuelan journalists',
	published_at = DATE '2012-08-29',
	published_at_raw = 'August 29, 2012',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live CPJ page inspected',
	evidence_purpose = 'corroborating',
	supported_claims = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN '["Berenice Gómez como víctima de la campaña", "amenazas posteriores de personas que se identificaron como N33", "apertura posterior de una cuenta nueva", "reivindicación pública de N33 a escala de campaña"]'::jsonb
		ELSE '["Ibéyise Pacheco como víctima de la campaña", "reivindicación pública de N33", "comunicado de campaña del 2 de septiembre de 2011"]'::jsonb
	END,
	uncertainty_explanation = 'CPJ corrobora la víctima y la campaña, pero no establece el vector individual, acceso a mensajes privados ni atribución forense o estatal.',
	relevance_explanation = 'Informe de alta calidad sobre la campaña y sus víctimas; evidencia secundaria, no forense.',
	updated_at = transaction_timestamp()
WHERE id IN (
	'audit-src-n33-berenice-gomez-twitter-2011-09-1',
	'audit-src-n33-ibeyise-pacheco-twitter-2011-09-1'
);

UPDATE incidents
SET title = 'N33 se atribuye la toma de la cuenta de Twitter de la periodista Berenice Gómez',
	description = 'Espacio Público registró el 3 de septiembre de 2011 la intervención de la cuenta de Twitter y dos cuentas de correo de la periodista venezolana Berenice Gómez. El 5 de septiembre informó que Gómez y Leonardo Padrón denunciaron ante el CICPC la pérdida de sus cuentas. N33 se atribuyó públicamente la campaña; CPJ documentó después amenazas telefónicas de personas que se identificaron como N33 y que Gómez abrió una cuenta nueva. Las fuentes no establecen el método usado, no confirman copia o publicación de contenido privado y no aportan atribución forense o estatal.',
	updated_at = transaction_timestamp()
WHERE id = 'n33-berenice-gomez-twitter-2011-09';

UPDATE incidents
SET title = 'N33 se atribuye la toma de la cuenta de Twitter de la periodista Ibéyise Pacheco',
	description = 'Espacio Público registró el 31 de agosto de 2011 la intervención de la cuenta de Twitter y el correo electrónico de la periodista venezolana Ibéyise Pacheco, y la nombró en un reporte público del 5 de septiembre. N33 se atribuyó públicamente la campaña y CPJ documentó esa reivindicación. La cobertura disponible respalda la pérdida de control de las cuentas, pero no establece el método utilizado, no confirma copia o publicación de contenido privado en este caso y no aporta atribución forense o estatal.',
	updated_at = transaction_timestamp()
WHERE id = 'n33-ibeyise-pacheco-twitter-2011-09';

UPDATE incident_date_summaries
SET probable_start_date = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN DATE '2011-09-03'
		ELSE DATE '2011-08-31'
	END,
	publicly_reported_at = DATE '2011-09-05',
	primary_timeline_date = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN DATE '2011-09-03'
		ELSE DATE '2011-08-31'
	END,
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id IN (
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09'
);

UPDATE victims
SET name = 'Berenice Gómez', updated_at = transaction_timestamp()
WHERE id = 'victim-berenice-gomez';
UPDATE incident_victims
SET name = 'Berenice Gómez', updated_at = transaction_timestamp()
WHERE incident_id = 'n33-berenice-gomez-twitter-2011-09' AND victim_id = 'victim-berenice-gomez';
UPDATE victims
SET name = 'Ibéyise Pacheco', updated_at = transaction_timestamp()
WHERE id = 'victim-ibeyise-pacheco';
UPDATE incident_victims
SET name = 'Ibéyise Pacheco', updated_at = transaction_timestamp()
WHERE incident_id = 'n33-ibeyise-pacheco-twitter-2011-09' AND victim_id = 'victim-ibeyise-pacheco';

UPDATE incident_classifications
SET rationale = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN 'Espacio Público registró la intervención de Twitter y dos correos de Berenice Gómez, y CPJ corroboró su inclusión en la campaña. La toma de una cuenta social sustenta la clasificación, sin extenderla a un vector o actor forense.'
		ELSE 'Espacio Público registró la intervención de Twitter y correo de Ibéyise Pacheco, y CPJ corroboró su inclusión en la campaña. La toma de una cuenta social sustenta la clasificación, sin extenderla a un vector o actor forense.'
	END,
	source_id = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN 'audit-src-n33-berenice-gomez-twitter-2011-09-3'
		ELSE 'audit-src-n33-ibeyise-pacheco-twitter-2011-09-3'
	END,
	updated_at = transaction_timestamp()
WHERE incident_id IN (
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09'
);

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN 'No se ha establecido públicamente el vector empleado contra Berenice Gómez. Informes de la campaña consideraron probable el phishing, pero no lo vinculan forensemente con esta víctima.'
		ELSE 'No se ha establecido públicamente el vector empleado contra Ibéyise Pacheco. Informes de la campaña consideraron probable el phishing, pero no lo vinculan forensemente con esta víctima.'
	END,
	confidence_level = 'unknown',
	source_id = NULL,
	updated_at = transaction_timestamp()
WHERE incident_id IN (
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09'
);

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL,
	contains_payment_data = NULL,
	contains_personal_data = NULL,
	contains_credentials = NULL,
	affected_system_types = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN '["cuenta de Twitter", "dos cuentas de correo electrónico"]'::jsonb
		ELSE '["cuenta de Twitter", "cuenta de correo electrónico"]'::jsonb
	END,
	exposed_data_types = '[]'::jsonb,
	impact_description = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN 'Espacio Público registró como intervenidas la cuenta de Twitter y dos cuentas de correo de Berenice Gómez; también informó que denunció la pérdida de control ante el CICPC. CPJ documentó amenazas posteriores y la apertura de una cuenta nueva. No hay evidencia específica de copia o publicación de mensajes o datos privados.'
		ELSE 'Espacio Público registró como intervenidas la cuenta de Twitter y el correo electrónico de Ibéyise Pacheco. La evidencia respalda una pérdida de control e integridad de las cuentas, pero no confirma copia o publicación de mensajes o datos privados.'
	END,
	confidentiality_impacted = NULL,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = NULL,
	people_impacted = true,
	systems_impacted = true,
	service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id IN (
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09'
);

UPDATE incident_severity_assessments
SET severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'unknown',
	recoverability = 'unknown',
	affected_scope = 'single_user',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'La pérdida de control de cuentas de una persona está bien respaldada y afecta disponibilidad e integridad, pero la duración, recuperación y cualquier acceso a información privada no están documentados.',
	confidence_level = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id IN (
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09'
);

UPDATE incident_attackers
SET claim_source_id = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN 'audit-src-n33-berenice-gomez-twitter-2011-09-2'
		ELSE 'audit-src-n33-ibeyise-pacheco-twitter-2011-09-2'
	END,
	observed_summary = 'N33 se atribuyó públicamente la campaña. La relación se conserva como actor reclamante; las alegaciones sobre vínculos con el SEBIN o el Estado no constituyen atribución forense confirmada.',
	attribution_confidence = 'medium',
	attribution_basis = 'media_report',
	updated_at = transaction_timestamp()
WHERE incident_id IN (
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09'
) AND attacker_id = 'attacker-n33';

UPDATE incident_verifications
SET strongest_source_url = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN 'https://espaciopublico.ong/situacion-de-la-libertad-de-expresion-en-venezuela-2011/'
		ELSE 'https://espaciopublico.ong/situacion-de-la-libertad-de-expresion-en-venezuela-2011/'
	END,
	missing_evidence_items = '["hora y duración exactas", "registro técnico u original de las cuentas", "vector individual", "alcance sobre contenido privado", "atribución forense y detalles de recuperación"]'::jsonb,
	conflicting_evidence_items = '["Las fuentes reportan o evalúan posibles vínculos estatales; N33 negó vínculos con el Gobierno y no existe atribución forense pública."]'::jsonb,
	analyst_notes = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN '["La fuente CPJ almacenada y dos fuentes de Espacio Público fueron inspeccionadas individualmente; CPJ tiene fecha real 29 de agosto de 2012.", "No hay URL X/Twitter almacenada. El perfil actual @berenicegomez52 se mostró suspendido y no prueba el contenido histórico.", "Registro individual distinto, relacionado como miembro de la campaña agregada N33; no es duplicado."]'::jsonb
		ELSE '["La fuente CPJ almacenada y dos fuentes de Espacio Público fueron inspeccionadas individualmente; CPJ tiene fecha real 29 de agosto de 2012.", "No hay URL X/Twitter almacenada. Los perfiles actuales inspeccionados aportan identidad/contexto, pero el contenido histórico quedó bloqueado por inicio de sesión y no fue usado como prueba.", "Registro individual distinto, relacionado como miembro de la campaña agregada N33; no es duplicado."]'::jsonb
	END,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = CASE incident_id
		WHEN 'n33-berenice-gomez-twitter-2011-09' THEN 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_002_berenice'
		ELSE 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_003_ibeyise'
	END,
	updated_at = transaction_timestamp()
WHERE incident_id IN (
	'n33-berenice-gomez-twitter-2011-09',
	'n33-ibeyise-pacheco-twitter-2011-09'
);

-- Invalidate cached translations for every record whose translatable content
-- changed. Shared attacker profiles were not modified.
DELETE FROM record_translations
WHERE record_id IN (
	'FxsgaGcmW9GkdNHNtYNLa',
	'J7AX7O-yJHQj8NjtAFhrG',
	'RKBY8Iff-zA8tiZoXF49P',
	'UIW23dRKVTkMojX-NnWzr',
	'XtVHh898Q5Opbga-R_CoQ',
	'37b7af2e-713b-4113-b571-c24cf52e35cf',
	'cf33a3c4-96c0-47bc-b147-f360d1b36780',
	'6yqphLgYJuPjfi4_CEMDU',
	'FgtE-Bgs3YRr9dnoxfiU-',
	'IeIlLCtjQxexPpCXTYb2K',
	'coMLtBnASR-ikLCha2UTX',
	'3byjpQppfgD0GAU7qblkY',
	'n33-berenice-gomez-twitter-2011-09',
	'518ee4ae-fd37-410f-a273-14e8397f262a',
	'bd25baea-f3b7-4b28-a67d-627028bbe1ed',
	'victim-berenice-gomez',
	'audit-src-n33-berenice-gomez-twitter-2011-09-1',
	'n33-ibeyise-pacheco-twitter-2011-09',
	'fd2096d8-79bb-4e61-a176-fb628f2bc5b5',
	'0de06bef-602c-46a7-88ad-60b1bb96c3f8',
	'victim-ibeyise-pacheco',
	'audit-src-n33-ibeyise-pacheco-twitter-2011-09-1'
);

DO $$
DECLARE
	dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count
	FROM (
		SELECT c.source_id
		FROM incident_classifications c
		LEFT JOIN incident_evidence_sources e ON e.id = c.source_id
		WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT v.source_id
		FROM incident_vectors v
		LEFT JOIN incident_evidence_sources e ON e.id = v.source_id
		WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL
		SELECT a.claim_source_id
		FROM incident_attackers a
		LEFT JOIN incident_evidence_sources e ON e.id = a.claim_source_id
		WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN
		RAISE EXCEPTION 'batch-001 produced % dangling evidence references', dangling_count;
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id IN (
		'n33-berenice-gomez-twitter-2011-09',
		'n33-ibeyise-pacheco-twitter-2011-09'
	)) <> 6 THEN
		RAISE EXCEPTION 'batch-001 final N33 evidence count failed';
	END IF;
END $$;

COMMIT;
