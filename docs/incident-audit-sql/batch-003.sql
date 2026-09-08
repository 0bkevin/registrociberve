\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id IN (
		'n33-rocio-san-miguel-twitter-2011-09',
		'tCJ7XuydwX_ysN_I_Eg8c'
	)) <> 2 THEN
		RAISE EXCEPTION 'batch-003 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id IN (
		'n33-rocio-san-miguel-twitter-2011-09',
		'tCJ7XuydwX_ysN_I_Eg8c'
	)) <> 7 THEN
		RAISE EXCEPTION 'batch-003 evidence precondition failed';
	END IF;
END $$;

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-n33-rocio-san-miguel-twitter-2011-09-2',
	'n33-rocio-san-miguel-twitter-2011-09', 2,
	'https://espaciopublico.ong/situacion-de-la-libertad-de-expresion-en-venezuela-2011/',
	'Situación del derecho a la libertad de expresión en Venezuela 2011',
	'Espacio Público', DATE '2012-05-07', '7 de mayo de 2012; tabla: Rocío San Miguel, 6 de septiembre de 2011',
	transaction_timestamp(), '2026-08-30 UTC: live annual report and incident table inspected in T3 browser',
	'public_record', 'timeline', 'high',
	'["Rocío San Miguel incluida en la tabla de casos N33", "fecha individual 6 de septiembre de 2011"]'::jsonb,
	'["La celda de cuentas afectadas de esta fila aparece malformada y repite la fecha; AP aporta la prueba de la cuenta de Twitter."]'::jsonb,
	'La tabla sustenta víctima y fecha, pero no demuestra por sí sola la superficie, vector, impacto o atribución forense.',
	'Registro venezolano contemporáneo de la campaña, usado solo para fecha/víctima junto con AP.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-n33-campaign-2011-2012-7',
	'tCJ7XuydwX_ysN_I_Eg8c', 7,
	'https://espaciopublico.ong/irregularidades-provocan-zozobra-entre-usuarios-venezolanos-de-la-red-social-twitter/',
	'Hackeadas cuentas de Twitter de usuarios críticos al gobierno venezolano',
	'Espacio Público', DATE '2011-09-05', '5 de septiembre de 2011',
	transaction_timestamp(), '2026-08-30 UTC: live article visibly inspected in T3 browser',
	'media_report', 'primary', 'high',
	'["seis personas críticas del Gobierno despojadas de sus cuentas de Twitter", "N33 se atribuyó los ataques y negó vínculos gubernamentales", "Pacheco, Gómez, Torrealba, Márquez, Padrón y Semtei nombrados", "denuncia de Padrón y Gómez ante el CICPC"]'::jsonb,
	'["Contemporaneous Venezuelan civil-society report"]'::jsonb,
	'La nota no prueba el vector, operador real, vínculos estatales ni el alcance privado de cada cuenta.',
	'Primer reporte contemporáneo fuerte comprobado para la campaña y sus víctimas iniciales.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-n33-campaign-2011-2012-8',
	'tCJ7XuydwX_ysN_I_Eg8c', 8,
	'https://espaciopublico.ong/situacion-de-la-libertad-de-expresion-en-venezuela-2011/',
	'Situación del derecho a la libertad de expresión en Venezuela 2011',
	'Espacio Público', DATE '2012-05-07', '7 de mayo de 2012; tabla de 30 casos de 2011',
	transaction_timestamp(), '2026-08-30 UTC: live report, methodology and incident table inspected in T3 browser',
	'public_record', 'timeline', 'high',
	'["tabla de 30 casos atribuidos a la campaña en 2011", "fechas, víctimas y superficies de cuenta heterogéneas", "periodistas, activistas, políticos y otras figuras venezolanas afectadas"]'::jsonb,
	'["Annual monitoring registry and methodology"]'::jsonb,
	'El total es alcance documentado por la organización y puede incluir superficies/casos solapados; no es un recuento forense deduplicado de víctimas.',
	'Registro venezolano más detallado del alcance y cronología de 2011.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

-- Rocío San Miguel: AP directly reports takeover and publication of personal
-- material, but the vector and origin of that material are not forensically proven.
UPDATE incident_evidence_sources
SET title = 'Chavez critics find themselves under hack attack',
	published_at_raw = 'September 27, 2011 / 3:08 PM EDT / AP',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article visibly inspected in T3 collaborative browser',
	supported_claims = '["la cuenta de Twitter de Rocío San Miguel fue tomada", "fotografías y documentos personales, insultos y amenazas contra ella aparecieron en el feed de N33", "testimonio directo de San Miguel a AP", "N33 reclamó la campaña más amplia", "Twitter y Google consideraron el phishing probable a escala de campaña"]'::jsonb,
	traceability = '["AP direct victim interview", "CBS live article"]'::jsonb,
	uncertainty_explanation = 'AP no proporciona el señuelo/vector individual, recuperación, origen exacto de los documentos publicados ni atribución forense o estatal.',
	relevance_explanation = 'Fuente contemporánea con testimonio directo y detalles victimarios específicos.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-n33-rocio-san-miguel-twitter-2011-09-1';

UPDATE incidents
SET title = 'Toma de la cuenta de Twitter de Rocío San Miguel atribuida públicamente a N33',
	description = 'El 6 de septiembre de 2011, la cuenta de Twitter de la activista venezolana Rocío San Miguel fue tomada durante la campaña contra críticos de Hugo Chávez, según la fecha registrada por Espacio Público y la cobertura de Associated Press. AP informó que fotografías y documentos personales, insultos y amenazas contra San Miguel aparecieron en el feed de N33. N33 se atribuyó públicamente la campaña, pero no existe atribución forense del operador ni prueba del vector individual. La procedencia exacta de los documentos publicados tampoco se estableció.',
	updated_at = transaction_timestamp()
WHERE id = 'n33-rocio-san-miguel-twitter-2011-09';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2011-09-06',
	publicly_reported_at = DATE '2011-09-27',
	primary_timeline_date = DATE '2011-09-06',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-rocio-san-miguel-twitter-2011-09';

UPDATE victims SET name = 'Rocío San Miguel', updated_at = transaction_timestamp()
WHERE id = 'victim-rocio-san-miguel';
UPDATE incident_victims SET name = 'Rocío San Miguel', updated_at = transaction_timestamp()
WHERE incident_id = 'n33-rocio-san-miguel-twitter-2011-09' AND victim_id = 'victim-rocio-san-miguel';

UPDATE incident_classifications
SET rationale = 'AP identifica directamente a Rocío San Miguel como víctima de una toma de Twitter y reporta material personal publicado en el feed N33. Espacio Público corrobora víctima/fecha. La clasificación no implica un vector o actor forense confirmado.',
	source_id = 'audit-src-n33-rocio-san-miguel-twitter-2011-09-1',
	updated_at = transaction_timestamp()
WHERE id = '07e80b51-2ebc-4aa8-9f68-044517d7e6b2';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'AP informó que Twitter y Google consideraron probable el phishing para la campaña y que un experto sugirió phishing o registro de pulsaciones. No existe evidencia del método o señuelo usado específicamente contra Rocío San Miguel.',
	confidence_level = 'unknown',
	source_id = NULL,
	updated_at = transaction_timestamp()
WHERE id = 'ee8d93b3-6287-4e7a-9892-ad2ea50a067a';

UPDATE incident_impacts
SET exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_leak_confirmed = true,
	contains_payment_data = NULL,
	contains_personal_data = true,
	contains_credentials = NULL,
	affected_system_types = '["cuenta de Twitter"]'::jsonb,
	exposed_data_types = '["fotografías personales", "documentos personales"]'::jsonb,
	impact_description = 'AP confirmó la toma de la cuenta de Twitter de Rocío San Miguel y que fotografías y documentos personales, insultos y amenazas contra ella aparecieron en el feed de N33. Esto confirma una publicación de datos personales y pérdida de control de la cuenta, pero no establece que los documentos provinieran de Twitter/correo ni permite confirmar técnicamente la exfiltración.',
	confidentiality_impacted = true,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	people_impacted = true,
	systems_impacted = true,
	service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-rocio-san-miguel-twitter-2011-09';

UPDATE incident_severity_assessments
SET severity_level = 'medium',
	functional_impact = 'denial_non_critical',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'single_user',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Toma de una cuenta personal con publicación de fotografías/documentos y amenazas; impacto real sobre integridad, disponibilidad y datos personales, sin servicio crítico ni recuperación documentada.',
	confidence_level = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-rocio-san-miguel-twitter-2011-09';

UPDATE incident_attackers
SET incident_role = 'claimed_actor',
	observed_summary = 'N33 reclamó públicamente la campaña y el feed identificado con N33 difundió material contra San Miguel. La relación se conserva como actor reclamante con confianza media, no como operador forense o estatal confirmado.',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-n33-rocio-san-miguel-twitter-2011-09-1',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-rocio-san-miguel-twitter-2011-09' AND attacker_id = 'attacker-n33';

UPDATE incident_verifications
SET strongest_source_url = 'https://www.cbsnews.com/news/chavez-critics-find-themselves-under-hack-attack/',
	missing_evidence_items = '["post X histórico exacto o captura preservada", "señuelo/vector individual", "origen exacto de los documentos personales", "cronología de recuperación de Twitter/correo", "atribución forense o judicial"]'::jsonb,
	conflicting_evidence_items = '["N33 negó vínculos gubernamentales mientras fuentes posteriores alegaron vínculos con SEBIN/Estado; no existe confirmación forense o judicial.", "La lista inicial de Espacio Público del 5 de septiembre omitía a San Miguel; su tabla anual fecha el caso el 6 de septiembre, una diferencia de alcance/tiempo y no una contradicción."]'::jsonb,
	analyst_notes = '["La fuente AP/CBS almacenada y la nueva tabla anual de Espacio Público fueron inspeccionadas individualmente.", "No hay URL X histórica almacenada. @Cain_Supremo aparece actualmente suspendida y la búsqueda histórica fue login-gated; esos estados no se usaron como prueba del evento.", "El informe CPJ es contexto de campaña y no fuente victimaria específica para San Miguel.", "Registro individual relacionado con el agregado N33; no es duplicado."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_007_rocio',
	updated_at = transaction_timestamp()
WHERE incident_id = 'n33-rocio-san-miguel-twitter-2011-09';

-- Aggregate N33 campaign: preserve the campaign scope and public claim while
-- separating direct/local sources from derivative and duplicate-wire coverage.
UPDATE incident_evidence_sources
SET title = 'Pro-government hackers hound Venezuelan journalists',
	published_at = DATE '2012-08-29',
	published_at_raw = 'August 29, 2012',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live official CPJ article inspected',
	supported_claims = '["comunicado público de N33 del 2 de septiembre de 2011 y negación de vínculos gubernamentales", "N33 reclamó específicamente los casos Pacheco y Padrón", "Bocaranda, Díaz, Gómez y otras víctimas/reportes de campaña", "aproximadamente 30 casos documentados por Espacio Público en 2011 y al menos 14 en 2012", "alegaciones no confirmadas sobre SEBIN"]'::jsonb,
	uncertainty_explanation = 'Informe investigativo secundario con entrevistas; no aporta atribución forense o judicial. Los totales representan el alcance documentado y pueden solaparse.',
	relevance_explanation = 'Fuente investigativa más completa sobre alcance, víctimas, reivindicación y alegaciones, con lenguaje cauteloso.',
	updated_at = transaction_timestamp()
WHERE id = 'ZTvPA4nxIakv-Eg7nagso';

UPDATE incident_evidence_sources
SET title = 'Venezuela: Government Opponents’ Twitter Accounts Hacked',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live page inspected',
	confidence_level = 'medium',
	supported_claims = '["ola de tomas de cuentas de críticos venezolanos", "comunicado y reivindicación pública de N33", "publicaciones pro-revolución desde cuentas tomadas", "N33 negó vínculos gubernamentales"]'::jsonb,
	uncertainty_explanation = 'Reporte contemporáneo de medios ciudadanos con enlaces/capturas históricas, sin validación técnica ni atribución independiente.',
	relevance_explanation = 'Corroboración contemporánea de la campaña y su narrativa pública.',
	updated_at = transaction_timestamp()
WHERE id = 'QVayenqWByB35V3fh7egp';

UPDATE incident_evidence_sources
SET title = 'Venezuelan Journalists Threatened by Pro-Government Hackers',
	published_at = DATE '2012-08-29',
	published_at_raw = 'August 29, 2012; explicitly drawn from CPJ special report',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article inspected',
	evidence_purpose = 'context',
	confidence_level = 'medium',
	supported_claims = '["republicación derivada de CPJ sobre víctimas, amenazas y alcance documentado", "alegaciones de Díaz/Otero sobre CANTV o SEBIN, no confirmadas", "N33 negó vínculos gubernamentales"]'::jsonb,
	uncertainty_explanation = 'El artículo declara que deriva del informe CPJ del mismo autor; no es corroboración independiente y las alegaciones de identidad/vínculos no son prueba forense.',
	relevance_explanation = 'Contexto derivado que conserva entrevistas/alegaciones, con independencia rebajada.',
	updated_at = transaction_timestamp()
WHERE id = '_IR265Gc8uf2wk6MoFz_K';

UPDATE incident_evidence_sources
SET title = 'Chavez critics find themselves under hack attack',
	published_at = DATE '2011-09-27',
	published_at_raw = 'September 27, 2011 / 3:08 PM EDT / AP',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article visibly inspected in T3 collaborative browser',
	supported_claims = '["al menos nueve críticos afectados en septiembre de 2011", "testimonios de Leonardo Padrón y Rocío San Miguel", "comunicado de N33 del 2 de septiembre y negación de vínculos gubernamentales", "Twitter y Google consideraron probable el phishing; experto sugirió phishing o keylogging", "tomas de Twitter y algunos correos con publicaciones no autorizadas y material personal"]'::jsonb,
	uncertainty_explanation = 'Fuente AP contemporánea y sólida, pero phishing/keylogging son evaluaciones probables de campaña y la autoría estatal/operador sigue desconocida.',
	relevance_explanation = 'Corroboración independiente con entrevistas victimarias y detalles operativos.',
	updated_at = transaction_timestamp()
WHERE id = 'jI6xHvT-XWO4XUyabFu6g';

UPDATE incident_evidence_sources
SET title = 'Hackers hijack Twitter accounts of Chavez critics',
	published_at = DATE '2011-09-27',
	published_at_raw = 'September 27, 2011; Associated Press',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live NBC page and metadata inspected',
	supported_claims = '["misma cobertura AP de la campaña N33, víctimas, impacto y métodos probables", "fecha y contenido coincidentes con la copia CBS/AP"]'::jsonb,
	uncertainty_explanation = 'Es esencialmente el mismo cable de Associated Press que la fuente CBS; no constituye corroboración independiente adicional.',
	relevance_explanation = 'Copia accesible del cable AP, útil para disponibilidad y metadatos, con independencia nula frente a CBS/AP.',
	updated_at = transaction_timestamp()
WHERE id = 'mMpF3H-mvnEVM_MY5JyGX';

UPDATE incident_evidence_sources
SET title = 'Sebin habría detenido a Juan Almeida, alias “N33”, presunto “hacker” del chavismo y cercano a El Aissami',
	published_at_raw = '6 de abril de 2023, 6:45 am; reporte extraoficial',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article and embedded attribution claims inspected',
	confidence_level = 'low',
	supported_claims = '["La Patilla reportó extraoficialmente que Juan Almeida Morgado sería conocido como N33", "la nota reprodujo alegaciones de cercanía con El Aissami/chavismo y detención por SEBIN"]'::jsonb,
	uncertainty_explanation = 'La identificación y vínculos se basan en reportes extraoficiales, usuarios de Twitter y otra publicación secundaria; no hay confirmación judicial, oficial o forense.',
	relevance_explanation = 'Contexto de atribución posterior y no confirmado; no sustenta identidad u operación estatal como hecho.',
	updated_at = transaction_timestamp()
WHERE id = '5Zr-Olt85G6N8gwn3LDnr';

UPDATE incidents
SET title = 'Campaña de apropiación de cuentas atribuida públicamente a N33 contra periodistas, activistas y figuras opositoras venezolanas (2011–2012)',
	description = 'Una ola documentada desde el 31 de agosto de 2011 afectó cuentas de Twitter y, en algunos casos, correos de periodistas, escritores, activistas, artistas, políticos y otras figuras críticas u opositoras venezolanas. N33 se atribuyó públicamente parte de la actividad en un comunicado del 2 de septiembre y negó vínculos gubernamentales. Espacio Público registró alrededor de 30 casos en 2011 y CPJ informó al menos 14 en 2012; son alcances documentados, no necesariamente un total deduplicado. Algunas cuentas perdieron control, publicaron mensajes no autorizados y, en casos concretos, difundieron material personal. Las alegaciones sobre SEBIN/Estado y la identificación de Juan Almeida Morgado como N33 no están confirmadas forense ni judicialmente. Las víctimas con evidencia suficiente conservan registros individuales relacionados, no duplicados.',
	updated_at = transaction_timestamp()
WHERE id = 'tCJ7XuydwX_ysN_I_Eg8c';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2011-08-31',
	publicly_reported_at = DATE '2011-09-05',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tCJ7XuydwX_ysN_I_Eg8c';

UPDATE victims
SET name = 'Periodistas, activistas y figuras opositoras venezolanas (Pacheco, Padrón, Gómez, Díaz, Bocaranda, San Miguel y otras personas)',
	updated_at = transaction_timestamp()
WHERE id = 'zVNJ1N_zqpzEJ6DZga8UR';
UPDATE incident_victims
SET name = 'Periodistas, activistas y figuras opositoras venezolanas (Pacheco, Padrón, Gómez, Díaz, Bocaranda, San Miguel y otras personas)',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tCJ7XuydwX_ysN_I_Eg8c' AND victim_id = 'zVNJ1N_zqpzEJ6DZga8UR';

UPDATE incident_classifications
SET rationale = 'CPJ, AP, Global Voices y los registros venezolanos de Espacio Público documentan una campaña de tomas de cuentas contra múltiples críticos. “N33” es el nombre del actor reclamante, no un recuento de 33 incidentes. El alcance de campaña es de alta confianza; cada efecto victimario se evalúa por separado.',
	source_id = 'audit-src-n33-campaign-2011-2012-7',
	updated_at = transaction_timestamp()
WHERE id = '289f85f8-2047-43b6-947c-7d185ae3da91';

UPDATE incident_vectors
SET vector = 'email_phishing',
	vector_detail = 'AP informó que Twitter y Google consideraron el phishing el método más probable de la campaña; un experto también sugirió phishing o registro de pulsaciones. Son evaluaciones de campaña, no confirmación forense ni prueba de un único vector para todas las víctimas.',
	confidence_level = 'medium',
	source_id = 'jI6xHvT-XWO4XUyabFu6g',
	updated_at = transaction_timestamp()
WHERE id = '6444f5fa-add4-44bf-9d58-c6a0961d04c8';

UPDATE incident_impacts
SET exfiltration_claimed = true,
	exfiltration_confirmed = NULL,
	data_leak_confirmed = true,
	contains_payment_data = NULL,
	contains_personal_data = true,
	contains_credentials = true,
	affected_system_types = '["cuentas de Twitter", "cuentas de correo electrónico"]'::jsonb,
	exposed_data_types = '["fotografías y documentos personales publicados en al menos un caso", "mensajes y datos privados alegados en otros casos"]'::jsonb,
	impact_description = 'La campaña produjo pérdida de control, publicaciones no autorizadas e indisponibilidad de cuentas individuales; AP documentó además material personal publicado en al menos un caso. Esto no fue una interrupción de Twitter ni de un servicio público. La exfiltración y el acceso a mensajes privados no están confirmados de forma uniforme para la campaña, y los totales publicados pueden solaparse.',
	confidentiality_impacted = true,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	people_impacted = true,
	systems_impacted = true,
	service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'tCJ7XuydwX_ysN_I_Eg8c';

UPDATE incident_severity_assessments
SET severity_level = 'medium',
	functional_impact = 'degraded_non_critical',
	information_impact = 'personal_data',
	recoverability = 'unknown',
	affected_scope = 'cross_sector',
	critical_service_impact = 'none',
	public_confidence_impact = 'moderate',
	rationale = 'Campaña multivíctima con tomas de cuentas, publicaciones no autorizadas, amenazas y algunos datos personales divulgados; sin interrupción de plataforma/servicio crítico, alcance deduplicado ni recuperación uniforme.',
	confidence_level = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tCJ7XuydwX_ysN_I_Eg8c';

UPDATE incident_attackers
SET incident_role = 'claimed_actor',
	observed_summary = 'N33 se atribuyó públicamente parte de la campaña y negó vínculos gubernamentales. La relación como actor reclamante es de confianza media; las alegaciones sobre SEBIN/Estado y Juan Almeida Morgado carecen de confirmación forense o judicial.',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-n33-campaign-2011-2012-7',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tCJ7XuydwX_ysN_I_Eg8c' AND attacker_id = 'attacker-n33';

-- Use a temporary sequence to avoid transient uniqueness conflict when swapping 1/2.
UPDATE incident_chronology_events SET sequence = 0 WHERE id = 'M5ga_BU8-i97gMm2DqkEm';
UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2011-08-31',
	description = 'Comienza la primera ola documentada de tomas de cuentas de críticos venezolanos; los casos individuales continuaron durante septiembre y meses posteriores.',
	updated_at = transaction_timestamp()
WHERE id = '8V3tDsREtXBh6bgzv7Ae-';
UPDATE incident_chronology_events
SET sequence = 2,
	description = 'N33 difunde un comunicado atribuyéndose ataques contra críticos de Chávez y negando vínculos con entidades gubernamentales.',
	updated_at = transaction_timestamp()
WHERE id = 'M5ga_BU8-i97gMm2DqkEm';
UPDATE incident_chronology_events
SET sequence = 3,
	description = 'Global Voices documenta la ola de tomas de cuentas, el comunicado de N33 y publicaciones pro-revolución desde cuentas afectadas.',
	updated_at = transaction_timestamp()
WHERE id = 'sarcDxrN-wVbKegsjgH7h';
UPDATE incident_chronology_events
SET sequence = 4, occurred_at = DATE '2012-08-29',
	description = 'CPJ publica un informe con víctimas, alrededor de 30 casos documentados por Espacio Público en 2011, al menos 14 en 2012 y alegaciones no confirmadas sobre vínculos estatales.',
	updated_at = transaction_timestamp()
WHERE id = 'auJBeVf5lzXR7QuFUs61K';

UPDATE incident_verifications
SET strongest_source_url = 'https://cpj.org/reports/2012/08/pro-government-hackers-hound-venezuelan-journalist/',
	missing_evidence_items = '["lista completa y deduplicada de víctimas/casos", "fechas, vectores, impactos y recuperación por víctima", "alcance de acceso a mensajes/fotos/documentos por caso", "artefactos X históricos preservados", "identidad del operador y atribución estatal confirmadas forense o judicialmente"]'::jsonb,
	conflicting_evidence_items = '["N33 negó vínculos gubernamentales; otras fuentes alegaron o evaluaron implicación de CANTV, SEBIN o Estado sin confirmación.", "La Patilla identificó extraoficialmente a Juan Almeida Morgado como N33 en 2023, basada en reportes secundarios/sociales; no existe confirmación oficial, judicial o forense.", "Las cifras de 30 casos en 2011 y al menos 14 en 2012 son alcance documentado y pueden incluir superficies o casos solapados."]'::jsonb,
	analyst_notes = '["Los seis registros almacenados y las dos nuevas fuentes de Espacio Público fueron inspeccionados individualmente.", "Americas Quarterly deriva explícitamente de CPJ; NBC y CBS son copias del mismo cable AP y no cuentan como corroboradores independientes entre sí.", "No hay URL X/Twitter adjunta; referencias/capturas históricas dentro de artículos no se trataron como verificación de posts específicos.", "Este es el agregado padre de seis registros individuales y otras víctimas; no debe fusionarse con ellos. El incidente Bocaranda 2016 es separado."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_008_n33_campaign',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tCJ7XuydwX_ysN_I_Eg8c';

DELETE FROM record_translations
WHERE record_id IN (
	'n33-rocio-san-miguel-twitter-2011-09',
	'07e80b51-2ebc-4aa8-9f68-044517d7e6b2',
	'ee8d93b3-6287-4e7a-9892-ad2ea50a067a',
	'victim-rocio-san-miguel',
	'audit-src-n33-rocio-san-miguel-twitter-2011-09-1',
	'tCJ7XuydwX_ysN_I_Eg8c',
	'289f85f8-2047-43b6-947c-7d185ae3da91',
	'6444f5fa-add4-44bf-9d58-c6a0961d04c8',
	'zVNJ1N_zqpzEJ6DZga8UR',
	'ZTvPA4nxIakv-Eg7nagso',
	'QVayenqWByB35V3fh7egp',
	'_IR265Gc8uf2wk6MoFz_K',
	'jI6xHvT-XWO4XUyabFu6g',
	'mMpF3H-mvnEVM_MY5JyGX',
	'5Zr-Olt85G6N8gwn3LDnr',
	'M5ga_BU8-i97gMm2DqkEm',
	'8V3tDsREtXBh6bgzv7Ae-',
	'sarcDxrN-wVbKegsjgH7h',
	'auJBeVf5lzXR7QuFUs61K'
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
	) refs;
	IF dangling_count <> 0 THEN
		RAISE EXCEPTION 'batch-003 produced % dangling evidence references', dangling_count;
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id IN (
		'n33-rocio-san-miguel-twitter-2011-09',
		'tCJ7XuydwX_ysN_I_Eg8c'
	)) <> 10 THEN
		RAISE EXCEPTION 'batch-003 final evidence count failed';
	END IF;
END $$;

COMMIT;
