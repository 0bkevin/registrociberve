\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'VbBnnVqDdj0gSjelvD4dy') <> 1 THEN
		RAISE EXCEPTION 'batch-009 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'VbBnnVqDdj0gSjelvD4dy') <> 2 THEN
		RAISE EXCEPTION 'batch-009 evidence precondition failed';
	END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'VbBnnVqDdj0gSjelvD4dy',
		'zOGHkjmxsSgpC_K695Wlb', 'adhVNqoax_J47NzX9qwOY',
		'2e1b5aa3-0a3d-4e92-8aeb-fa5cd32bfe48',
		'1927e53d-7fb3-4ce3-ad54-5661ca9e04ea',
		'xu8r2FiXuy728mJRAqOhW', 'YAsszEd8E0BL7utRODZcB',
		'gRF7f-qNF2KN-Y_tg-zj5', 'uOxwgyoRrrwHUvqAlIDNy'
	)) <> 25 THEN
		RAISE EXCEPTION 'batch-009 translation precondition failed';
	END IF;
END $$;

UPDATE incident_evidence_sources
SET title = '¡SE BURLAN DEL RÉGIMEN! Anonymous Venezuela hackea página web de CANTV',
	publisher_name = 'Maduradas', published_at = DATE '2014-06-22',
	published_at_raw = '22 junio 2014, 9:10 pm; metadata 2014-06-22T21:10:41-04:30; sin byline individual visible',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article body, metadata and exact embedded X status links visibly inspected in T3 browser; archived copy also available',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["reproduce dos publicaciones oficiales de CANTV sobre un corte de fibra y atención técnica", "reproduce cuatro publicaciones de @AnonymousVene10 dirigidas a CANTV, incluida la frase “¡HACKEADA Y ERRADICADA!”", "reporta una supuesta intervención de www.cantv.com.ve y atribuye el texto a InfoVzla"]'::jsonb,
	traceability = '["Contemporary derivative report", "Exact embedded status IDs", "Credits archived InfoVzla source", "Wayback capture 2021-04-13"]'::jsonb,
	uncertainty_explanation = 'No contiene captura identificable del sitio de CANTV, registro HTTP, confirmación de CANTV ni análisis técnico. La coincidencia con el corte de fibra no demuestra causalidad y las imágenes visibles son genéricas, no un espejo del dominio.',
	relevance_explanation = 'Conserva y enlaza publicaciones contemporáneas del actor y de CANTV, pero solo prueba la narrativa pública y el reclamo.',
	archived_url = 'https://web.archive.org/web/20210413183641/https://maduradas.com/se-burlan-del-regimen-anonymous-venezuela-hackea-pagina-web-de-cantv/',
	updated_at = transaction_timestamp()
WHERE id = 'zOGHkjmxsSgpC_K695Wlb';

UPDATE incident_evidence_sources
SET title = 'Venezuela incomunicada por un ataque a Cantv de Anonymous',
	publisher_name = 'SiliconWeek', published_at = DATE '2014-06-23',
	published_at_raw = 'Bárbara Bécares; visible 23 junio 2014, 10:18 pm; metadata 2014-06-23T20:18:16Z',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article body, byline, metadata and embedded actor-profile reference visibly inspected in T3 browser; archive available',
	source_category = 'media_report', evidence_purpose = 'corroborating',
	confidence_level = 'medium',
	supported_claims = '["reporta el corte de fibra anunciado por CANTV y su restablecimiento el mismo sábado", "reporta que Anonymous afirmó haber atacado y que el sitio principal estaba incluido", "reproduce la alegación del actor de más de 20 horas y de espionaje por CANTV, sin validarla"]'::jsonb,
	traceability = '["Contemporary technology-media report", "Relies on actor statements and earlier reporting", "Wayback capture available"]'::jsonb,
	uncertainty_explanation = 'El titular y primer párrafo presentan el corte de fibra como ataque, pero el cuerpo usa “según parece” y “supuesto hackeo”. No aporta telemetría, captura del sitio o fuente independiente que vincule el corte con el reclamo.',
	relevance_explanation = 'Corrobora que la reivindicación circuló públicamente; no confirma defacement, interrupción causada por ataque o tiempo de recuperación alegado.',
	archived_url = 'https://web.archive.org/web/20250420193419/https://www.siliconweek.com/cloud/venezuela-incomunicada-por-un-ataque-cantv-de-anonymous-52553',
	updated_at = transaction_timestamp()
WHERE id = 'adhVNqoax_J47NzX9qwOY';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-cantv-2014-infovzla', 'VbBnnVqDdj0gSjelvD4dy', 3,
	'https://web.archive.org/web/20140625092113id_/http://infovzla.net/2014/06/22/grupos-anonymous-de-venezuela-se-adjudican-bloqueo-a-la-fibra-principal-y-hackeo-de-la-pagina-web-de-cantv/',
	'Grupos ANONYMOUS de Venezuela se adjudican bloqueo a la fibra principal y hackeo de la página web de CANTV',
	'InfoVzla', DATE '2014-06-22',
	'Archived metadata: published 2014-06-22T05:27:33Z, modified 05:35:30Z; author InfoVzla',
	transaction_timestamp(), '2026-08-30 UTC: Wayback archived HTML fetched and inspected after T3 navigation failed; article body, metadata, exact status IDs and quoted embeds inspected; linked 345.png/ojo.jpg were not recovered as target-identifiable technical artifacts',
	'archive', 'primary', 'medium',
	'["earliest recovered report reproducing official CANTV outage posts and five @AnonymousVene10 posts", "documents the account claim that the CANTV site was being cleaned and later “HACKEADA Y ERRADICADA”", "reports the fiber outage and site claim together without proving causal connection"]'::jsonb,
	'["Wayback capture 2014-06-25 of original InfoVzla article", "Exact historical X status URLs preserved in HTML", "Source subsequently republished by Maduradas"]'::jsonb,
	'No preserved target page, HTTP log, official defacement confirmation or forensic evidence was recovered. The archive proves the publication/reproduction of the claim, not the technical result or operator identity.',
	'Strongest recovered source for the originating contemporaneous claim and exact post provenance.',
	'https://web.archive.org/web/20140625092113id_/http://infovzla.net/2014/06/22/grupos-anonymous-de-venezuela-se-adjudican-bloqueo-a-la-fibra-principal-y-hackeo-de-la-pagina-web-de-cantv/',
	'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cantv-x-480484428054274048', 'VbBnnVqDdj0gSjelvD4dy', 4,
	'https://x.com/salaprensaCantv/status/480484428054274048',
	'#Cantv informa que corte de fibra óptica afecta servicio telefónico e Internet',
	'Cantv (@salaprensaCantv)', DATE '2014-06-21',
	'Visible 6:26 PM · Jun 21, 2014 (Venezuela); snowflake 2014-06-21T22:56:29.274Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3 browser; account, literal text and displayed time inspected',
	'social_media', 'context', 'high',
	'["CANTV informó un corte de fibra que afectaba telefonía e Internet"]'::jsonb,
	'["Exact live X status 480484428054274048", "Visible account/text/time", "Snowflake timestamp cross-check"]'::jsonb,
	'Es evidencia oficial del corte de fibra solamente; no menciona hackeo, defacement, Anonymous ni causalidad cibernética.',
	'Contexto oficial que separa una avería real del reclamo no confirmado.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cantv-x-480499132629790720', 'VbBnnVqDdj0gSjelvD4dy', 5,
	'https://x.com/salaprensaCantv/status/480499132629790720',
	'Personal técnico de #Cantv atiende afectación de servicio telefónico e Internet',
	'Cantv (@salaprensaCantv)', DATE '2014-06-21',
	'Visible 7:24 PM · Jun 21, 2014 (Venezuela); snowflake 2014-06-21T23:54:55.118Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3 browser; account, literal text and displayed time inspected',
	'social_media', 'context', 'high',
	'["CANTV afirmó que personal técnico atendía la afectación de telefonía e Internet"]'::jsonb,
	'["Exact live X status 480499132629790720", "Visible account/text/time", "Snowflake timestamp cross-check"]'::jsonb,
	'No menciona causa maliciosa, sitio web, Anonymous ni defacement.',
	'Contexto oficial para la atención de la avería separada.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cantv-x-480557524106493954', 'VbBnnVqDdj0gSjelvD4dy', 6,
	'https://x.com/AnonymousVene10/status/480557524106493954',
	'Que paso CANTV no pueden con nosotros? ¡Noob!',
	'ANONYMOUS VENEZUELA (@AnonymousVene10)', DATE '2014-06-21',
	'Visible 11:16 PM · Jun 21, 2014 (Venezuela); snowflake 2014-06-22T03:46:56.731Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3 browser; account, literal text and displayed time inspected',
	'social_media', 'attribution', 'high',
	'["@AnonymousVene10 publicó una provocación dirigida a CANTV"]'::jsonb,
	'["Exact live X status 480557524106493954", "Visible account/text/time", "Snowflake timestamp cross-check"]'::jsonb,
	'El texto no afirma explícitamente un defacement ni demuestra acceso, efecto técnico, operador real o causalidad del corte.',
	'Prueba primaria de una publicación dirigida a la víctima, no del resultado técnico.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cantv-x-480567950663876610', 'VbBnnVqDdj0gSjelvD4dy', 7,
	'https://x.com/AnonymousVene10/status/480567950663876610',
	'Lamentamos que los cajeros y puntos a nivel nacional se encuentren fallando hoy #21JN',
	'ANONYMOUS VENEZUELA (@AnonymousVene10)', DATE '2014-06-21',
	'Visible 11:58 PM · Jun 21, 2014 (Venezuela); snowflake 2014-06-22T04:28:22.616Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3 browser; account, literal text and displayed time inspected',
	'social_media', 'context', 'high',
	'["@AnonymousVene10 atribuyó políticamente al gobierno las fallas de cajeros y puntos de venta"]'::jsonb,
	'["Exact live X status 480567950663876610", "Visible account/text/time", "Snowflake timestamp cross-check"]'::jsonb,
	'Es una alegación del actor y no afirma de forma explícita que la cuenta causó la avería ni demuestra acceso o control de CANTV.',
	'Documenta la narrativa pública sobre el impacto, no causalidad.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cantv-x-480558450737299459', 'VbBnnVqDdj0gSjelvD4dy', 8,
	'https://x.com/AnonymousVene10/status/480558450737299459',
	'Publicación histórica: CANTV “está siendo limpiada” y acusación de espionaje',
	'ANONYMOUS VENEZUELA (@AnonymousVene10)', DATE '2014-06-21',
	'Browser-visible content/date unavailable; snowflake 2014-06-22T03:50:37.657Z (2014-06-21 23:20 Venezuela); InfoVzla/Maduradas embeds display June 22',
	transaction_timestamp(), '2026-08-30 UTC: exact X status opened in T3 browser and showed Sensitive Content / only available in the X app; no text/date visible; archived InfoVzla and live Maduradas reproductions inspected',
	'social_media', 'attribution', 'medium',
	'["InfoVzla y Maduradas reproducen que la cuenta dijo que CANTV estaba siendo limpiada y la acusó de espiar", "la publicación exacta existe pero su contenido no es visible actualmente en la web"]'::jsonb,
	'["Exact X status 480558450737299459 app-only", "Contemporaneous archived InfoVzla embed", "Live Maduradas reproduction"]'::jsonb,
	'La inspección actual no expone el contenido ni la imagen; las reproducciones no muestran un artefacto técnico identificable del sitio y la acusación de espionaje no está verificada.',
	'Conserva el post exacto y la reproducción histórica como reclamo limitado.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cantv-x-480578644335534080', 'VbBnnVqDdj0gSjelvD4dy', 9,
	'https://x.com/AnonymousVene10/status/480578644335534080',
	'Publicación histórica: “Que paso CANTV Fail??? … Down CHAOLIN!”',
	'ANONYMOUS VENEZUELA (@AnonymousVene10)', DATE '2014-06-22',
	'Browser-visible content/date unavailable; snowflake 2014-06-22T05:10:52.186Z (2014-06-22 00:40 Venezuela); InfoVzla/Maduradas embeds display June 22',
	transaction_timestamp(), '2026-08-30 UTC: exact X status opened in T3 browser and showed Sensitive Content / only available in the X app; no text/date visible; archived InfoVzla and live Maduradas reproductions inspected',
	'social_media', 'attribution', 'medium',
	'["InfoVzla y Maduradas reproducen el mensaje “CANTV Fail” y “Down”", "la publicación exacta existe pero su contenido no es visible actualmente en la web"]'::jsonb,
	'["Exact X status 480578644335534080 app-only", "Contemporaneous archived InfoVzla embed", "Live Maduradas reproduction"]'::jsonb,
	'No se recuperó la imagen enlazada ni una medición independiente de disponibilidad; “Down” es lenguaje del actor, no prueba del estado del sitio.',
	'Conserva el reclamo de resultado como actor claim no verificado.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-cantv-x-480581642327564288', 'VbBnnVqDdj0gSjelvD4dy', 10,
	'https://x.com/AnonymousVene10/status/480581642327564288',
	'Publicación histórica: “¡HACKEADA Y ERRADICADA! Que paso CANTV Fail???”',
	'ANONYMOUS VENEZUELA (@AnonymousVene10)', DATE '2014-06-22',
	'Browser-visible content/date unavailable; snowflake 2014-06-22T05:22:46.963Z (2014-06-22 00:52 Venezuela); InfoVzla/Maduradas embeds display June 22',
	transaction_timestamp(), '2026-08-30 UTC: exact X status opened in T3 browser and showed Sensitive Content / only available in the X app; no text/date visible; archived InfoVzla and live Maduradas reproductions inspected',
	'social_media', 'attribution', 'medium',
	'["InfoVzla y Maduradas reproducen la frase “¡HACKEADA Y ERRADICADA!” dirigida a CANTV", "la publicación exacta existe pero su contenido no es visible actualmente en la web"]'::jsonb,
	'["Exact X status 480581642327564288 app-only", "Contemporaneous archived InfoVzla embed", "Live Maduradas reproduction"]'::jsonb,
	'No se recuperó la imagen enlazada, espejo del dominio o evidencia técnica; la frase prueba una reivindicación publicada, no el defacement.',
	'Fuente exacta del reclamo explícito, retenida a confianza media por contenido web actual app-only y falta de prueba técnica.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title = 'Anonymous Venezuela afirma haber desfigurado el sitio web de CANTV (www.cantv.com.ve)',
	description = 'El 22 de junio de 2014, la cuenta @AnonymousVene10 difundió mensajes dirigidos a CANTV que InfoVzla y Maduradas reprodujeron como una reivindicación de intervención del sitio www.cantv.com.ve, incluidas las frases “CANTV Fail” y “¡HACKEADA Y ERRADICADA!”. La existencia de la reivindicación y varios mensajes de la cuenta está respaldada, pero no se recuperó una captura técnica identificable del sitio alterado, un registro HTTP ni confirmación de CANTV que pruebe el defacement. La acusación de que CANTV espiaba a ciudadanos también es una alegación del actor. El 21 de junio CANTV sí anunció un corte de fibra y atención técnica; esa avería y su impacto en telefonía e Internet son contexto separado y no prueban causalidad con el supuesto ataque. No hay evidencia pública de sistemas internos comprometidos, exfiltración o datos expuestos.',
	updated_at = transaction_timestamp()
WHERE id = 'VbBnnVqDdj0gSjelvD4dy';

UPDATE incident_date_summaries
SET probable_start_date = NULL, publicly_reported_at = DATE '2014-06-22',
	attacker_claimed_at = DATE '2014-06-22', official_statement_date = NULL,
	primary_timeline_date = DATE '2014-06-22',
	best_estimated_incident_date_confidence = 'low',
	updated_at = transaction_timestamp()
WHERE incident_id = 'VbBnnVqDdj0gSjelvD4dy';

UPDATE incident_classifications
SET confidence_level = 'low',
	rationale = 'Publicaciones exactas y reportes contemporáneos establecen una reivindicación de desfiguración de www.cantv.com.ve, pero no existe captura target-specific, registro HTTP, confirmación oficial o prueba forense del resultado técnico.',
	source_id = 'audit-src-cantv-2014-infovzla', updated_at = transaction_timestamp()
WHERE id = '2e1b5aa3-0a3d-4e92-8aeb-fa5cd32bfe48';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'El objetivo nombrado en la reivindicación fue el sitio público www.cantv.com.ve; ninguna fuente identifica exploit, credenciales, acceso inicial o alteración técnica verificable.',
	confidence_level = 'low', source_id = 'audit-src-cantv-2014-infovzla',
	updated_at = transaction_timestamp()
WHERE id = '1927e53d-7fb3-4ce3-ad54-5661ca9e04ea';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = NULL,
	data_leak_confirmed = NULL, contains_payment_data = NULL,
	contains_personal_data = NULL, contains_credentials = NULL,
	affected_system_types = '["sitio web público www.cantv.com.ve (resultado técnico no verificado)"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'La cuenta @AnonymousVene10 reivindicó una alteración/caída del sitio público, pero no se confirmó el defacement, indisponibilidad o impacto técnico. El corte de fibra anunciado por CANTV y las fallas reportadas de telefonía, Internet, cajeros y puntos de venta se mantienen como contexto separado sin causalidad demostrada.',
	service_disrupted = false, confidentiality_impacted = false,
	integrity_impacted = NULL, availability_impacted = NULL,
	data_impacted = NULL, people_impacted = false, systems_impacted = NULL,
	money_impacted = false, service_availability_impacted = NULL,
	updated_at = transaction_timestamp()
WHERE incident_id = 'VbBnnVqDdj0gSjelvD4dy';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'unknown',
	information_impact = 'suspected', recoverability = 'unknown',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Reivindicación no verificada contra un portal público; no hay prueba de alteración, indisponibilidad, compromiso interno, datos, interrupción del servicio de telecomunicaciones o pérdida económica causada por el supuesto ataque.',
	confidence_level = 'low', updated_at = transaction_timestamp()
WHERE incident_id = 'VbBnnVqDdj0gSjelvD4dy';

UPDATE incident_attackers
SET incident_role = 'claimed_actor',
	observed_summary = 'La cuenta @AnonymousVene10 publicó mensajes dirigidos a CANTV y un reclamo explícito reproducido contemporáneamente; esto prueba la reivindicación de la cuenta, no la identidad de sus operadores ni responsabilidad técnica.',
	attribution_confidence = 'low', attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-cantv-x-480581642327564288',
	updated_at = transaction_timestamp()
WHERE incident_id = 'VbBnnVqDdj0gSjelvD4dy' AND attacker_id = 'OS3Gq-soYLNAC3LFKWCrY';

UPDATE incident_chronology_events
SET occurred_at = DATE '2014-06-21', event_type = 'other',
	description = 'CANTV anunció en publicaciones exactas un corte de fibra que afectaba telefonía e Internet y que personal técnico atendía la falla; no atribuyó la avería a un ciberataque.',
	updated_at = transaction_timestamp()
WHERE id = 'xu8r2FiXuy728mJRAqOhW';

UPDATE incident_chronology_events
SET occurred_at = DATE '2014-06-22', event_type = 'claim',
	description = 'La cuenta @AnonymousVene10 afirmó que www.cantv.com.ve había sido hackeado/derribado; no se recuperó una prueba técnica del resultado.',
	updated_at = transaction_timestamp()
WHERE id = 'YAsszEd8E0BL7utRODZcB';

UPDATE incident_chronology_events
SET occurred_at = DATE '2014-06-22', event_type = 'claim',
	description = 'InfoVzla y Maduradas reprodujeron mensajes de @AnonymousVene10 como “CANTV Fail” y “¡HACKEADA Y ERRADICADA!”, además de una acusación no verificada de espionaje.',
	updated_at = transaction_timestamp()
WHERE id = 'gRF7f-qNF2KN-Y_tg-zj5';

UPDATE incident_chronology_events
SET occurred_at = DATE '2014-06-22', event_type = 'publication',
	description = 'InfoVzla publicó el reporte originario recuperado; Maduradas lo reprodujo ese día y SiliconWeek publicó cobertura derivada el 23 de junio.',
	updated_at = transaction_timestamp()
WHERE id = 'uOxwgyoRrrwHUvqAlIDNy';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://web.archive.org/web/20140625092113id_/http://infovzla.net/2014/06/22/grupos-anonymous-de-venezuela-se-adjudican-bloqueo-a-la-fibra-principal-y-hackeo-de-la-pagina-web-de-cantv/',
	missing_evidence_items = '["captura o espejo target-specific de www.cantv.com.ve alterado", "confirmación o negación oficial de CANTV sobre el sitio", "registro HTTP, DNS, servidor o análisis forense", "método de acceso", "duración/recuperación del portal", "prueba de identidad del operador de @AnonymousVene10"]'::jsonb,
	conflicting_evidence_items = '["CANTV documentó un corte de fibra y atención técnica, no un hackeo o defacement.", "SiliconWeek y otros relatos sugieren causalidad entre la avería y Anonymous, pero no la demuestran.", "Tres estados X exactos hoy ocultan texto/fecha como contenido sensible app-only; sus frases sobreviven en reproducciones contemporáneas.", "Las fechas visibles de X y los embeds cruzan el límite horario 21/22 de junio; el reclamo explícito “HACKEADA” corresponde al 22 local por snowflake."]'::jsonb,
	analyst_notes = '["Las dos fuentes almacenadas, el archivo originario InfoVzla y los siete estados X exactos se inspeccionaron por separado.", "Los estados oficiales 480484428054274048 y 480499132629790720 están visibles y solo prueban la avería de fibra/atención técnica.", "Los estados 480557524106493954 y 480567950663876610 están visibles y prueban provocación/alegaciones de @AnonymousVene10, no compromiso técnico.", "Los estados 480558450737299459, 480578644335534080 y 480581642327564288 son app-only; InfoVzla/Maduradas preservan sus frases, pero las imágenes enlazadas no se recuperaron como artefactos target-specific.", "Alta Densidad se inspeccionó como contexto independiente y reporta normalización cerca de las 20:30 del 21 de junio, lo que contradice usar la alegación de más de 20 horas como hecho.", "No existe duplicado exacto: los registros CANTV de 2011, diciembre 2016, agosto 2017 y posteriores son eventos distintos."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_013_cantv_2014',
	updated_at = transaction_timestamp()
WHERE incident_id = 'VbBnnVqDdj0gSjelvD4dy';

DELETE FROM record_translations
WHERE record_id IN (
	'VbBnnVqDdj0gSjelvD4dy',
	'zOGHkjmxsSgpC_K695Wlb', 'adhVNqoax_J47NzX9qwOY',
	'2e1b5aa3-0a3d-4e92-8aeb-fa5cd32bfe48',
	'1927e53d-7fb3-4ce3-ad54-5661ca9e04ea',
	'xu8r2FiXuy728mJRAqOhW', 'YAsszEd8E0BL7utRODZcB',
	'gRF7f-qNF2KN-Y_tg-zj5', 'uOxwgyoRrrwHUvqAlIDNy'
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
		RAISE EXCEPTION 'batch-009 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
