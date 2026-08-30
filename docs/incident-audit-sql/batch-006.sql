\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'tAywzFCALYrs94_kFuqHZ') <> 1 THEN
		RAISE EXCEPTION 'batch-006 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'tAywzFCALYrs94_kFuqHZ') <> 6 THEN
		RAISE EXCEPTION 'batch-006 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id = 'tAywzFCALYrs94_kFuqHZ') <> 4 THEN
		RAISE EXCEPTION 'batch-006 chronology precondition failed';
	END IF;
END $$;

-- Attach accessible versions of the ministerial campaign report plus three
-- exact, browser-verified actor claims. These prove publication of claims, not
-- per-domain outage, method, duration, or forensic attribution.
INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-tAywzFCALYrs94_kFuqHZ-7', 'tAywzFCALYrs94_kFuqHZ', 7,
	'https://www.elimpulso.com/2014/02/15/61-paginas-gubernamentales-han-sido-hackeadas-en-48-horas/',
	'61 páginas gubernamentales han sido hackeadas en 48 horas',
	'El Impulso', DATE '2014-02-15', '15 febrero, 2014; El Impulso',
	transaction_timestamp(), '2026-08-30 UTC: live article visibly inspected',
	'media_report', 'corroborating', 'high',
	'["atribuye al ministro Manuel Fernández la afirmación de 61 páginas de servicios públicos atacadas en 48 horas", "atribuye 16 desfiguraciones y 27 casos de denegación de servicio", "describe un intento alegado de 500.000 visitas por minuto contra Cadivi"]'::jsonb,
	'["Contemporaneous Venezuelan report quoting the minister", "Exact aggregate counts preserved as attributed claims"]'::jsonb,
	'No es la publicación o transcripción oficial ni aporta lista de dominios, telemetría, deduplicación, duración o validación técnica. Las cifras son afirmaciones gubernamentales reportadas.',
	'Versión venezolana accesible y detallada del reporte oficial agregado.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-tAywzFCALYrs94_kFuqHZ-8', 'tAywzFCALYrs94_kFuqHZ', 8,
	'https://www.emol.com/noticias/internacional/2014/02/16/645087/gobierno-venezolano-denuncia-ataque-de-anonymous-a-mas-de-60-sitios-oficiales.html',
	'Anonymous ha atacado más de 60 webs oficiales en Venezuela',
	'Emol / EFE', DATE '2014-02-16', '16 de Febrero de 2014 | 10:03 | EFE',
	transaction_timestamp(), '2026-08-30 UTC: live EFE republication inspected',
	'media_report', 'context', 'medium',
	'["atribuye a Manuel Fernández la afirmación de 61 páginas oficiales atacadas", "atribuye al ministro denuncias de extracción de datos y trámites fraudulentos", "identifica DDoS y desfiguración como modalidades reportadas y Cadivi como objetivo destacado"]'::jsonb,
	'["Accessible copy of the same EFE dispatch carried by SinEmbargo", "Official claims preserved as allegations"]'::jsonb,
	'Es el mismo cable EFE que la fila SinEmbargo y no constituye corroboración independiente. No prueba extracción, fraude, lista de dominios, técnica o impacto por sitio.',
	'Conserva accesible el contenido del cable EFE bloqueado en su URL almacenada.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-tAywzFCALYrs94_kFuqHZ-9', 'tAywzFCALYrs94_kFuqHZ', 9,
	'https://x.com/AnonymousPeru/status/434029981187178496',
	'#TangoDown Web de Nicolas Maduro #OpVenezuela',
	'Anonymous Perú (@AnonymousPeru)', DATE '2014-02-13',
	'Visible: 1:53 PM · Feb 13, 2014 (Venezuela); snowflake 2014-02-13T18:23:06.059Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3; account, text, link target, and time inspected',
	'social_media', 'primary', 'high',
	'["@AnonymousPeru publicó una reivindicación #TangoDown contra la web de Nicolás Maduro bajo #OpVenezuela"]'::jsonb,
	'["Exact live X status 434029981187178496", "Visible account/text/time", "Snowflake timestamp cross-check"]'::jsonb,
	'Prueba que la cuenta publicó la reivindicación, no que el sitio estuviera fuera de línea, ni la duración, método o identidad real del operador.',
	'Reivindicación primaria visible que fija el inicio público de la campaña.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-tAywzFCALYrs94_kFuqHZ-10', 'tAywzFCALYrs94_kFuqHZ', 10,
	'https://x.com/AnonymousPeru/status/434031324215930880',
	'conatel.gob.ve #TangoDown',
	'Anonymous Perú (@AnonymousPeru)', DATE '2014-02-13',
	'Visible: 1:58 PM · Feb 13, 2014 (Venezuela); snowflake 2014-02-13T18:28:26.262Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3; account, text, image link, and time inspected',
	'social_media', 'primary', 'high',
	'["@AnonymousPeru publicó conatel.gob.ve #TangoDown y enlazó una imagen"]'::jsonb,
	'["Exact live X status 434031324215930880", "Visible account/text/time", "Snowflake timestamp cross-check"]'::jsonb,
	'Es una reivindicación de objetivo/caída; no aporta medición independiente, duración, método, contenido de servidor o atribución forense.',
	'Reivindicación primaria visible de un dominio nombrado.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-tAywzFCALYrs94_kFuqHZ-11', 'tAywzFCALYrs94_kFuqHZ', 11,
	'https://x.com/AnonymousPeru/status/434202944003919872',
	'#DOWN ww.aviacion.mil.ve By @Bug_Mind',
	'Anonymous Perú (@AnonymousPeru)', DATE '2014-02-14',
	'Visible: 1:20 AM · Feb 14, 2014 (Venezuela); snowflake 2014-02-14T05:50:23.608Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3; account, text, typo, credited handle, and time inspected',
	'social_media', 'primary', 'high',
	'["@AnonymousPeru publicó #DOWN ww.aviacion.mil.ve y acreditó @Bug_Mind"]'::jsonb,
	'["Exact live X status 434202944003919872", "Visible account/text/time", "Literal ww. typo preserved"]'::jsonb,
	'La publicación contiene literalmente ww.aviacion.mil.ve; prueba la reivindicación, no el dominio correcto, disponibilidad, duración, método o identidad del operador.',
	'Reivindicación primaria visible adicional que demuestra el carácter multiobjetivo alegado.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_evidence_sources
SET title = 'Global hackers hit Venezuelan government, servers “falling like dominoes”',
	publisher_name = 'The World from PRX / GlobalPost',
	published_at_raw = 'Original URL/context February 17, 2014; migrated page visibly displays July 30, 2016; Jeb Boone',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: canonical migrated page visibly inspected in T3 browser',
	evidence_purpose = 'primary', confidence_level = 'medium',
	supported_claims = '["reporta una campaña #OpVenezuela con reivindicaciones de desfiguración, borrado y DDoS contra sitios oficiales", "atribuye al Gobierno la cifra de 61 páginas atacadas en 48 horas", "incluye entrevistas con participantes que describen coordinación y continuación de ataques", "reporta DDoS contra el Ministerio de Cultura el 17 de febrero"]'::jsonb,
	traceability = '["GlobalPost reporting migrated to The World/PRX", "Current rehost date differs from original URL date", "Direct participant interviews plus attributed government claim"]'::jsonb,
	uncertainty_explanation = 'Reporte periodístico sólido pero no telemetría primaria. No valida la cifra de 61, la unicidad de sitios, resultados por dominio, extracción/fraude o atribución forense. Su sección PSUV corresponde al incidente hijo separado.',
	relevance_explanation = 'Fuente panorámica más completa para alcance alegado, coordinación y continuidad, con límites agregados explícitos.',
	updated_at = transaction_timestamp()
WHERE id = 'kqh3dATVnXT49Mdc6WE2e';

UPDATE incident_evidence_sources
SET title = 'Redirección PRI al mismo artículo de The World',
	publisher_name = 'PRI (redirect to The World/PRX)',
	published_at_raw = 'Legacy PRI URL dated February 17, 2014; redirects to migrated The World page displaying July 30, 2016',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: redirect chain visibly followed to the identical canonical The World article',
	evidence_purpose = 'context', confidence_level = 'low',
	supported_claims = '[]'::jsonb,
	traceability = '["301/307 redirect to kqh3dATVnXT49Mdc6WE2e canonical URL", "No independent article body"]'::jsonb,
	uncertainty_explanation = 'Duplicado a nivel de fuente: no aporta corroboración o contenido independiente.',
	relevance_explanation = 'Se conserva como rastro de disponibilidad/redirección de la URL histórica, no como segundo corroborador.',
	updated_at = transaction_timestamp()
WHERE id = '9JGd3Qt-193W8bd6TGVG1';

UPDATE incident_evidence_sources
SET title = 'Tras la censura a fotos en Twitter, hackearon la cuenta del PSUV',
	publisher_name = 'Infobae',
	published_at_raw = 'Visible: 14 de febrero de 2014, 8:45 p.m. EST; URL dated 15 February',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article and its two official embedded-post links inspected',
	evidence_purpose = 'context', confidence_level = 'medium',
	supported_claims = '["confirma por cobertura y posts oficiales la toma de @PartidoPSUV", "documenta el contexto de bloqueo de imágenes en Twitter"]'::jsonb,
	traceability = '["Target-specific PSUV child-incident source", "Exact official response posts separately attached to the child incident"]'::jsonb,
	uncertainty_explanation = 'No sustenta la cifra de 61 sitios, impactos web agregados o dominios de esta campaña. Su evento principal pertenece al incidente PSUV separado.',
	relevance_explanation = 'Solo contexto político/campaña; no se usa para clasificación, fechas, conteos o impacto agregado.',
	updated_at = transaction_timestamp()
WHERE id = '1IlCImr1zaPbqn4Ext79F';

UPDATE incident_evidence_sources
SET title = 'LulzSecPeru: cómo dos adolescentes tuvieron en vilo a varios gobiernos latinoamericanos con sus revelaciones',
	publisher_name = 'La Nación / BBC Mundo',
	published_at = DATE '2022-02-14',
	published_at_raw = '14 de febrero de 2022, 16:48; BBC Mundo / Gabriella Coleman',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live retrospective article visibly inspected',
	evidence_purpose = 'context', confidence_level = 'medium',
	supported_claims = '["contextualiza la composición e historial atribuido de LulzSecPeru", "describe actividad histórica del grupo en Venezuela y otros países"]'::jsonb,
	traceability = '["BBC Mundo retrospective republished by La Nación", "Interviews/history eight years after the event"]'::jsonb,
	uncertainty_explanation = 'No sustenta la cifra, fechas, dominios o impacto técnico de #OpVenezuela 2014 y puede conflar tomas de cuentas de 2013/2014. No es prueba de la campaña web agregada.',
	relevance_explanation = 'Contexto histórico del grupo, sin uso probatorio para los campos principales del agregado.',
	updated_at = transaction_timestamp()
WHERE id = 'SFc6mcNMY3zRrVtOvmOmr';

UPDATE incident_evidence_sources
SET title = 'Gobierno venezolano denuncia ataque de Anonymous a 61 sitios oficiales; es una “guerra informática”, dicen',
	publisher_name = 'SinEmbargo / EFE',
	published_at_raw = '15 de febrero de 2014; Redacción/EFE',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: direct page blocked by Cloudflare challenge; indexed content and identical accessible EFE dispatch on Emol inspected',
	evidence_purpose = 'context', confidence_level = 'medium',
	supported_claims = '["atribuye a Manuel Fernández la denuncia de 61 sitios atacados en 48 horas", "preserva la calificación gubernamental de guerra informática y alegaciones de DDoS, desfiguración, extracción y fraude"]'::jsonb,
	traceability = '["EFE wire copy", "Accessible same-wire Emol row audit-src-tAywzFCALYrs94_kFuqHZ-8"]'::jsonb,
	uncertainty_explanation = 'Página directa inaccesible por desafío Cloudflare y duplicada por el cable EFE accesible. Las afirmaciones oficiales no son validación técnica independiente.',
	relevance_explanation = 'Retenida como procedencia histórica del cable; no cuenta como corroborador independiente.',
	updated_at = transaction_timestamp()
WHERE id = 'JcxhtQj1Z4Xhc9yuYFPKj';

UPDATE incident_evidence_sources
SET title = '“Tango down”: así anuncia Anonymous ataques a webs oficiales de Venezuela',
	publisher_name = 'Con-Cafe', published_at = DATE '2014-02-13',
	published_at_raw = '13.FEBRERO.2014; Hugo Londoño',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article visibly inspected in T3 browser',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["atribuye a @YourAnonNews reivindicaciones contra conatel.gob.ve, mpprij.gob.ve, fgma.gov.ve, merida.gov.ve, sudebip.mpf.gob.ve y funtha.gov.ve", "afirma que uno de los sitios había vuelto en línea al momento de escribir", "establece reporte temprano de una campaña multiobjetivo"]'::jsonb,
	traceability = '["Contemporaneous Venezuelan technology blog", "Named target claims", "No exact @YourAnonNews post recovered"]'::jsonb,
	uncertainty_explanation = 'No aporta logs, duración, estado verificable, defacement artifact o método por dominio; la búsqueda histórica de @YourAnonNews quedó limitada por login.',
	relevance_explanation = 'Fuente temprana de objetivos/reivindicaciones, no prueba de resultados técnicos.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-tAywzFCALYrs94_kFuqHZ-6';

UPDATE incidents
SET title = 'Campaña #OpVenezuela de 2014: reivindicaciones de ataques a sitios oficiales y reporte de 61 páginas afectadas',
	description = 'Entre el 13 y el 17 de febrero de 2014, cuentas y grupos que se identificaban con Anonymous, Anonymous Perú y LulzSecPeru afirmaron haber atacado sitios web oficiales venezolanos durante #OpVenezuela. Medios contemporáneos y autoridades venezolanas reportaron ataques contra numerosos portales, incluidos DDoS y desfiguraciones, y el Gobierno afirmó que 61 páginas habían sido atacadas en 48 horas. La evidencia disponible documenta principalmente declaraciones de actores y reportes agregados, por lo que no permite convertir la cifra de 61 páginas en 61 incidentes verificados ni confirmar por dominio los resultados técnicos, una extracción de datos o transacciones fraudulentas. La toma de la cuenta @PartidoPSUV se mantiene como un incidente separado por tener víctima, técnica y actor específicos.',
	updated_at = transaction_timestamp()
WHERE id = 'tAywzFCALYrs94_kFuqHZ';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2014-02-13',
	publicly_reported_at = DATE '2014-02-13',
	attacker_claimed_at = DATE '2014-02-13',
	official_statement_date = NULL,
	primary_timeline_date = DATE '2014-02-13',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tAywzFCALYrs94_kFuqHZ';

UPDATE victims
SET name = 'Gobierno de Venezuela (sitios web oficiales afectados durante #OpVenezuela 2014)',
	updated_at = transaction_timestamp()
WHERE id = 'vx5oGmbKNz4X7HJ9LKoP7';
UPDATE incident_victims
SET name = 'Gobierno de Venezuela (sitios web oficiales afectados durante #OpVenezuela 2014)',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tAywzFCALYrs94_kFuqHZ' AND victim_id = 'vx5oGmbKNz4X7HJ9LKoP7';

UPDATE incident_classifications
SET confidence_level = 'medium',
	rationale = 'Fuentes periodísticas, declaraciones gubernamentales atribuidas y reivindicaciones X visibles documentan una campaña multiobjetivo con DDoS/desfiguración reportados. No existe lista técnica deduplicada ni validación por dominio, y la toma de @PartidoPSUV queda fuera de este agregado.',
	source_id = 'kqh3dATVnXT49Mdc6WE2e', updated_at = transaction_timestamp()
WHERE id = 'fb641784-b6e8-4d49-9e20-46650ddd7c46';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'Denegación de servicio y presunta alteración de contenido en sitios web gubernamentales; el método exacto por dominio no fue publicado. Las alegaciones de extracción o fraude no constituyen evidencia del vector.',
	confidence_level = 'medium', source_id = 'audit-src-tAywzFCALYrs94_kFuqHZ-6',
	updated_at = transaction_timestamp()
WHERE id = 'b5efe0a6-d62c-4ecf-8f69-0ec262711378';

UPDATE incident_impacts
SET exfiltration_claimed = true, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["sitios web gubernamentales", "portales públicos", "sitios web transaccionales del Gobierno"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Informes de campaña atribuyen al Gobierno 61 páginas oficiales atacadas en 48 horas, incluidas 16 desfiguraciones y 27 denegaciones de servicio. La extracción de datos y los trámites fraudulentos fueron alegaciones oficiales no confirmadas por evidencia técnica independiente. No existe lista verificada/deduplicada de dominios, telemetría, duración de indisponibilidad o conteo de incidentes individuales. La toma de @PartidoPSUV no forma parte de este impacto agregado.',
	service_disrupted = true, confidentiality_impacted = NULL,
	integrity_impacted = true, availability_impacted = true,
	data_impacted = NULL, people_impacted = NULL, systems_impacted = true,
	money_impacted = NULL, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'tAywzFCALYrs94_kFuqHZ';

UPDATE incident_severity_assessments
SET severity_level = 'medium', functional_impact = 'degraded_non_critical',
	information_impact = 'suspected', recoverability = 'unknown',
	affected_scope = 'sector', critical_service_impact = 'potential',
	public_confidence_impact = 'moderate',
	rationale = 'Campaña gubernamental multiportal con DDoS y desfiguración reportados, pero sin lista deduplicada, datos expuestos confirmados, duración o validación por dominio. El posible alcance transaccional justifica impacto potencial, no degradación crítica comprobada.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'tAywzFCALYrs94_kFuqHZ';

UPDATE incident_attackers
SET incident_role = 'claimed_actor',
	observed_summary = 'Cuentas y participantes que se presentaban como Anonymous, Anonymous Perú y aliados publicaron reivindicaciones de #OpVenezuela; las identidades, coordinación y responsabilidad técnica por cada sitio no fueron verificadas. LulzSecPeru se conserva principalmente en el incidente PSUV separado.',
	attribution_confidence = 'medium', attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-tAywzFCALYrs94_kFuqHZ-9',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tAywzFCALYrs94_kFuqHZ' AND attacker_id = 'Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_chronology_events
SET sequence = 1, occurred_at = DATE '2014-02-13',
	event_date_raw = 'Exact @AnonymousPeru claims at 13:53 and 13:58 Venezuela; Con-Cafe publication 13 February',
	event_type = 'claim',
	description = 'Cuentas asociadas con Anonymous/Anonymous Perú publican reivindicaciones #TangoDown contra sitios oficiales venezolanos durante #OpVenezuela; los posts nombran objetivos pero no aportan verificación técnica independiente de disponibilidad, duración o método.',
	updated_at = transaction_timestamp()
WHERE id = 'Sv8TVj5yB4OFLdM4e2wp9';

DELETE FROM incident_chronology_events
WHERE id = 't4uNQN0J6BdbW7_d_wSSk';

UPDATE incident_chronology_events
SET sequence = 2, occurred_at = DATE '2014-02-15',
	event_date_raw = 'Declaración de Manuel Fernández a VTV, según reportes de El Impulso y EFE',
	event_type = 'disclosure',
	description = 'Medios atribuyen al ministro Manuel Fernández la denuncia de 61 páginas oficiales atacadas en 48 horas, incluidas 16 desfiguraciones y 27 denegaciones de servicio; las cifras no vienen acompañadas de lista o validación técnica pública.',
	updated_at = transaction_timestamp()
WHERE id = 'AErvKNiV8xlcvfSDZ0GZx';

UPDATE incident_chronology_events
SET sequence = 3, occurred_at = DATE '2014-02-17',
	event_date_raw = 'The World/GlobalPost report dated February 17, 2014; migrated page displays July 30, 2016',
	event_type = 'update',
	description = 'The World/GlobalPost informa que continuaban reivindicaciones y ataques DDoS contra sitios oficiales, incluido el Ministerio de Cultura; no aporta telemetría independiente.',
	updated_at = transaction_timestamp()
WHERE id = 'awpDX8HIE9AsUJ6bPJ_mm';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://theworld.org/stories/2014/02/17/global-hackers-hit-venezuelan-government-servers-falling-dominoes',
	missing_evidence_items = '["lista completa y deduplicada de las 61 páginas alegadas", "estado/timestamps y evidencia DDoS o desfiguración por dominio", "publicación o transcripción oficial directa de Manuel Fernández", "prueba de extracción de datos o transacciones fraudulentas", "duración y recuperación por sitio", "atribución técnica de los operadores"]'::jsonb,
	conflicting_evidence_items = '["La página migrada de The World muestra 30 de julio de 2016 aunque la ruta/contexto y URL PRI datan el artículo original el 17 de febrero de 2014.", "La URL PRI redirige al mismo artículo y no es corroboración independiente.", "SinEmbargo está bloqueado por Cloudflare; Emol conserva el mismo cable EFE, no una segunda fuente independiente.", "Infobae y La Nación se centran en eventos/actores del incidente PSUV y no prueban el agregado web."]'::jsonb,
	analyst_notes = '["Las seis filas almacenadas, dos reportes añadidos y tres estados X exactos se inspeccionaron por separado.", "Los tres posts de @AnonymousPeru cargaron visiblemente con cuenta, texto y hora; se usan como reivindicaciones, nunca como mediciones de disponibilidad.", "La búsqueda histórica de @YourAnonNews quedó limitada por login y no se recuperó su post exacto.", "Se retiró del cronograma agregado la toma de @PartidoPSUV; el incidente hijo conserva sus fuentes y cronología propias.", "La cifra de 61 es alcance oficial reportado, no 61 incidentes individualmente verificados.", "No existe agregado duplicado; Op15O 2013, CANTV junio 2014, Packrat 2015 y campañas 2024 son distintos."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_012_opvenezuela2014',
	updated_at = transaction_timestamp()
WHERE incident_id = 'tAywzFCALYrs94_kFuqHZ';

DELETE FROM record_translations
WHERE record_id IN (
	'tAywzFCALYrs94_kFuqHZ',
	'tAywzFCALYrs94_kFuqHZ:Y6U2rKAq9xx95wyOVClM8',
	'tAywzFCALYrs94_kFuqHZ:vx5oGmbKNz4X7HJ9LKoP7',
	'vx5oGmbKNz4X7HJ9LKoP7',
	'fb641784-b6e8-4d49-9e20-46650ddd7c46',
	'b5efe0a6-d62c-4ecf-8f69-0ec262711378',
	'Sv8TVj5yB4OFLdM4e2wp9',
	't4uNQN0J6BdbW7_d_wSSk',
	'AErvKNiV8xlcvfSDZ0GZx',
	'awpDX8HIE9AsUJ6bPJ_mm',
	'kqh3dATVnXT49Mdc6WE2e',
	'9JGd3Qt-193W8bd6TGVG1',
	'1IlCImr1zaPbqn4Ext79F',
	'SFc6mcNMY3zRrVtOvmOmr',
	'JcxhtQj1Z4Xhc9yuYFPKj',
	'audit-src-tAywzFCALYrs94_kFuqHZ-6'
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
		RAISE EXCEPTION 'batch-006 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
