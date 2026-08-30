\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id IN (
		'anonvz-policia-vargas-op15o-defacement-2013-10-16',
		'lulzsecperu-psuv-twitter-takeover-2014-02-14'
	)) <> 2 THEN
		RAISE EXCEPTION 'batch-005 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id IN (
		'anonvz-policia-vargas-op15o-defacement-2013-10-16',
		'lulzsecperu-psuv-twitter-takeover-2014-02-14'
	)) <> 5 THEN
		RAISE EXCEPTION 'batch-005 evidence precondition failed';
	END IF;
END $$;

-- Police Vargas: no target-specific mirror was recovered. Preserve the broken
-- stored URL as an audited limitation and add the exact forum publication and
-- an independently inspected contemporaneous target-list report.
INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-3',
	'anonvz-policia-vargas-op15o-defacement-2013-10-16', 3,
	'https://foro.elhacker.net/noticias/sitios_web_del_ejercito_y_el_gobierno_de_venezuela_fueron_hackeados_por-t400773.0.html',
	'Sitios web del Ejército y el Gobierno de Venezuela fueron hackeados por Anonymous',
	'Foro elhacker.net', DATE '2013-10-16', '16 Octubre 2013, 13:36; publicado por wolfbcn',
	transaction_timestamp(), '2026-08-30 UTC: live forum post visibly inspected',
	'media_report', 'corroborating', 'low',
	'["la republicación enumera policiamunicipalvargas.gob.ve entre los sitios presuntamente desfigurados", "atribuye públicamente la campaña a Anonymous Venezuela", "afirma que los sitios seguían alterados al momento de escribir"]'::jsonb,
	'["Forum repost by wolfbcn", "Links to an unavailable Softpedia España report"]'::jsonb,
	'Republicación de foro basada en otra nota; no aporta espejo, registro técnico o corroboración independiente del dominio policial.',
	'Conserva el texto contemporáneo pretendido por el enlace almacenado roto, con calidad rebajada.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-4',
	'anonvz-policia-vargas-op15o-defacement-2013-10-16', 4,
	'https://www.techworm.net/2013/10/military-ploice-and-other-government.html',
	'Military, Police and other government websites Of Venezuela hacked by Anonymous Venezuela',
	'TechWorm', DATE '2013-10-16',
	'JSON-LD datePublished 2013-10-16T17:17:00Z; visible page shows modified date September 13, 2018; Abhishek Kumar Jha',
	transaction_timestamp(), '2026-08-30 UTC: live body and JSON-LD publication/modification metadata visibly inspected',
	'media_report', 'corroborating', 'medium',
	'["enumera policiamunicipalvargas.gob.ve entre sitios policiales y gubernamentales presuntamente desfigurados", "afirma que la mayoría mostraba una página de desfiguración al escribir", "atribuye públicamente la actividad a Anonymous Venezuela"]'::jsonb,
	'["Contemporaneous target-list article", "Publication and modification dates separated from JSON-LD"]'::jsonb,
	'La imagen visible es genérica y no un espejo identificable del dominio policial; la nota no prueba método, autenticidad, duración o impacto interno y puede depender de la misma narrativa de campaña.',
	'Corroboración secundaria adicional de la lista pública de objetivos, no prueba técnica independiente.',
	NULL, 'en', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_evidence_sources
SET title = 'Anonymous Venezuela Defaces Venezuelan Police and Military Websites for #Op15O',
	publisher_name = 'HackRead',
	published_at = DATE '2013-10-16',
	published_at_raw = 'October 16, 2013; Waqas',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: current page blocked by Cloudflare; archived article inspected',
	evidence_purpose = 'primary',
	confidence_level = 'medium',
	supported_claims = '["HackRead reportó desfiguraciones reivindicadas por Anonymous Venezuela durante #Op15O", "la nota enumera policiamunicipalvargas.gob.ve y lo identifica con la Policía Municipal de Vargas", "afirma que el sitio mostraba una página de desfiguración al publicarse", "no reporta robo de datos o compromiso de sistemas policiales internos"]'::jsonb,
	traceability = '["Contemporaneous media report", "Wayback capture of the same article"]'::jsonb,
	uncertainty_explanation = 'Informe secundario; enlaza espejos Zone-H de sitios militares, pero no un espejo del dominio policial. No demuestra método de explotación, autenticidad de la página, autoría forense o impacto fuera del contenido público.',
	relevance_explanation = 'Fuente almacenada más fuerte para el dominio específico, retenida con lenguaje de reporte y confianza media.',
	archived_url = 'https://web.archive.org/web/20131019035344id_/http://hackread.com/anonymous-defaces-venezuela-army-sites/',
	language = 'en',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-1';

UPDATE incident_evidence_sources
SET title = 'URL almacenada sin contenido de #Op15O: página 404 de elhacker.net',
	publisher_name = 'elhacker.net',
	published_at = NULL,
	published_at_raw = NULL,
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: visible Error 404 - Página no encontrada; no Wayback capture for exact URL',
	evidence_purpose = 'context',
	confidence_level = 'low',
	supported_claims = '[]'::jsonb,
	traceability = '["Exact stored URL inspected", "No exact Wayback capture found"]'::jsonb,
	uncertainty_explanation = 'La URL almacenada no contiene el artículo ni sustenta ninguna afirmación del incidente. El post de foro pretendido se conserva en una fila separada para no reescribir silenciosamente la procedencia.',
	relevance_explanation = 'Se conserva únicamente como rastro del enlace roto auditado.',
	archived_url = NULL,
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-2';

UPDATE incidents
SET title = 'Anonymous Venezuela reporta la presunta desfiguración del sitio de la Policía Municipal de Vargas durante #Op15O',
	description = 'El 16 de octubre de 2013, HackRead y otros reportes contemporáneos señalaron que el sitio público policiamunicipalvargas.gob.ve figuraba entre los sitios presuntamente desfigurados por actores que se identificaban como Anonymous Venezuela durante #Op15O. HackRead afirmó que, al publicar la nota, el sitio mostraba una página de desfiguración. No se recuperó un espejo directo del dominio, un registro técnico o una confirmación oficial; no hay evidencia pública de robo de datos, compromiso de sistemas internos policiales o interrupción de servicios de seguridad pública.',
	updated_at = transaction_timestamp()
WHERE id = 'anonvz-policia-vargas-op15o-defacement-2013-10-16';

UPDATE incident_date_summaries
SET probable_start_date = NULL,
	publicly_reported_at = DATE '2013-10-16',
	attacker_claimed_at = DATE '2013-10-16',
	official_statement_date = NULL,
	primary_timeline_date = DATE '2013-10-16',
	best_estimated_incident_date_confidence = 'medium',
	updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-policia-vargas-op15o-defacement-2013-10-16';

UPDATE victims SET name = 'Policía Municipal de Vargas', updated_at = transaction_timestamp()
WHERE id = 'victim-policia-municipal-vargas';
UPDATE incident_victims SET name = 'Policía Municipal de Vargas', updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-policia-vargas-op15o-defacement-2013-10-16'
	AND victim_id = 'victim-policia-municipal-vargas';

UPDATE incident_classifications
SET confidence_level = 'medium',
	rationale = 'Dos reportes contemporáneos y una republicación enumeran el dominio policial y describen una página alterada, pero no existe espejo target-specific, registro técnico o confirmación oficial. La clasificación representa un evento reportado, no una constatación forense.',
	source_id = 'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-1',
	updated_at = transaction_timestamp()
WHERE id = 'a2941f63-fb3d-4b21-b9d1-70a2266a1471';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'La superficie reportada fue el sitio público policiamunicipalvargas.gob.ve; ninguna fuente identifica el método o exploit inicial.',
	confidence_level = 'medium',
	source_id = 'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-1',
	updated_at = transaction_timestamp()
WHERE id = '3badfcf8-9e3c-4224-bc48-a4ae54a92616';

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_leak_confirmed = NULL,
	contains_payment_data = false,
	contains_personal_data = false,
	contains_credentials = false,
	affected_system_types = '["sitio web público policiamunicipalvargas.gob.ve"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'Los reportes describieron una página de desfiguración en el sitio público. Sin espejo directo, se conserva como pérdida de integridad reportada; no hay evidencia de indisponibilidad, robo de datos, acceso a sistemas policiales internos o interrupción de seguridad pública.',
	service_disrupted = false,
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = false,
	data_impacted = false,
	people_impacted = false,
	systems_impacted = true,
	money_impacted = false,
	service_availability_impacted = false,
	updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-policia-vargas-op15o-defacement-2013-10-16';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss', recoverability = 'unknown',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Presunta alteración del contenido de un portal público municipal; no se documentó afectación de sistemas internos, datos, disponibilidad o servicios de seguridad pública.',
	confidence_level = 'medium', updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-policia-vargas-op15o-defacement-2013-10-16';

UPDATE incident_attackers
SET incident_role = 'claimed_actor',
	observed_summary = 'Reportado por HackRead y otras publicaciones como parte de #Op15O; la afiliación, autenticidad e identidad de los actores no fueron verificadas.',
	attribution_confidence = 'medium', attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-1',
	updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-policia-vargas-op15o-defacement-2013-10-16'
	AND attacker_id = 'OS3Gq-soYLNAC3LFKWCrY';

UPDATE incident_chronology_events
SET occurred_at = DATE '2013-10-16', event_type = 'claim',
	description = 'HackRead y otras publicaciones enumeran policiamunicipalvargas.gob.ve entre los sitios presuntamente desfigurados durante #Op15O.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-anonvz-policia-vargas-op15o-defacement-2013-10-16-1';

UPDATE incident_verifications
SET has_official_statement = false,
	strongest_source_url = 'https://hackread.com/anonymous-defaces-venezuela-army-sites/',
	missing_evidence_items = '["espejo directo del dominio policial", "confirmación oficial", "registros técnicos o forenses", "post verificable del actor", "método de acceso", "duración y recuperación"]'::jsonb,
	conflicting_evidence_items = '["La URL elhacker.net almacenada devuelve una página 404 y no sustenta sus metadatos o afirmaciones originales."]'::jsonb,
	analyst_notes = '["Los dos enlaces almacenados y las dos fuentes añadidas se inspeccionaron por separado.", "El post de foro y TechWorm repiten una lista de campaña y no sustituyen un espejo target-specific.", "Wayback antes y después del evento ayuda a identificar el portal, pero no muestra la desfiguración y no se adjuntó como prueba del evento.", "No existe una URL X/Twitter adjunta; referencias genéricas a redes sociales no se trataron como verificación de un post.", "El registro ATMB es una víctima distinta de la misma campaña y no un duplicado."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_010_policia_vargas',
	updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-policia-vargas-op15o-defacement-2013-10-16';

-- PSUV: two live, exact official X responses independently confirm the account
-- takeover. The two historical posts preserved by SocialGeek are now absent.
INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-4',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14', 4,
	'https://x.com/TareckPSUV/status/434508192350240770',
	'La cuenta del @PartidoPSUV ha sido hackeada',
	'Tareck El Aissami (@TareckPSUV)', DATE '2014-02-14',
	'Visible: 9:33 PM · Feb 14, 2014 (Venezuela); snowflake timestamp 2014-02-15T02:03:20.485Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3 collaborative browser; account, text, and displayed time inspected',
	'social_media', 'primary', 'high',
	'["Tareck El Aissami afirmó que la cuenta @PartidoPSUV había sido hackeada", "indicó que toda la información difundida a través de esa cuenta era falsa"]'::jsonb,
	'["Exact live X status 434508192350240770", "Visible account and text", "Snowflake timestamp cross-check"]'::jsonb,
	'La publicación confirma la toma y falsedad de los mensajes, pero no identifica al actor, método, duración o recuperación.',
	'Respuesta oficial contemporánea más directa y aún visible.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-5',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14', 5,
	'https://x.com/HectoRodriguez/status/434510829531451392',
	'La cuenta @PartidoPSUV ha sido hackeada',
	'Héctor Rodríguez C. (@HectoRodriguez)', DATE '2014-02-14',
	'Visible: 9:43 PM · Feb 14, 2014 (Venezuela); snowflake timestamp 2014-02-15T02:13:49.238Z',
	transaction_timestamp(), '2026-08-30 UTC: exact X status visibly loaded in T3 collaborative browser; account, text, and displayed time inspected',
	'social_media', 'corroborating', 'high',
	'["Héctor Rodríguez afirmó que la cuenta @PartidoPSUV había sido hackeada", "describió el hecho como parte de una alegada guerra contra la Revolución"]'::jsonb,
	'["Exact live X status 434510829531451392", "Visible account and text", "Snowflake timestamp cross-check"]'::jsonb,
	'La afirmación política sobre una guerra no demuestra autoría. La publicación no identifica al actor, método, duración o recuperación.',
	'Corroboración oficial contemporánea e independiente de la primera respuesta.',
	NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_evidence_sources
SET title = 'Hackean cuenta en Twitter del partido Psuv',
	publisher_name = 'Diario La Voz', published_at = DATE '2014-02-14',
	published_at_raw = '14/02/2014; Redacción La Voz; metadata 2014-02-14T23:25:40Z',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article rendered and body/metadata inspected; archived copy also checked',
	evidence_purpose = 'primary', confidence_level = 'high',
	supported_claims = '["la cuenta oficial @PartidoPSUV fue reportada como hackeada la noche del 14 de febrero", "la nota atribuyó presuntamente la toma a @LulzSecPeru", "reproduce un comunicado del PSUV fechado en Caracas el 14 de febrero que confirma el hackeo y nombra a @LulzSecPeru"]'::jsonb,
	traceability = '["Contemporaneous Venezuelan media", "Reproduced PSUV communiqué", "Wayback capture consistent with live article"]'::jsonb,
	uncertainty_explanation = 'No informa el método, la duración o la recuperación. El comunicado atribuye públicamente el acto, pero no aporta prueba forense.',
	relevance_explanation = 'Cobertura venezolana contemporánea que conserva la respuesta institucional y la atribución pública.',
	archived_url = NULL,
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-1';

UPDATE incident_evidence_sources
SET title = 'Hackers peruanos capturan Twitter del partido de Hugo Chávez y Maduro',
	publisher_name = 'Diario Correo', published_at = DATE '2014-02-14',
	published_at_raw = 'Actualizado el 14/02/2014, 10:42 p.m.; metadata 2014-02-15T03:42:10Z; Redacción Correo',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article visibly inspected in T3 browser',
	supported_claims = '["reporta que @LulzSecPeru tomó control de @PartidoPSUV", "sitúa un video no autorizado a las 20:42 del 14 de febrero", "describe hashtags, llamados a movilización y mensajes políticos publicados desde la cuenta"]'::jsonb,
	traceability = '["Contemporaneous Peruvian media report", "Local display time and UTC metadata separated"]'::jsonb,
	uncertainty_explanation = 'No establece el método, duración, recuperación o atribución forense; describe la atribución pública y el contenido observado.',
	relevance_explanation = 'Corroboración contemporánea con detalles de tiempo local y contenido no autorizado.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-2';

UPDATE incident_evidence_sources
SET title = 'Hackean Twitter del Partido Socialista Unido de Venezuela (PSUV)',
	publisher_name = 'SocialGeek', published_at = DATE '2014-02-14',
	published_at_raw = '14 de febrero de 2014; Luis C. C. Rodríguez; metadata 2014-02-14T22:27:20-05:00; modified 16 February',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: live article and embedded-status links inspected; both exact X status IDs visibly return Post Not Found',
	evidence_purpose = 'corroborating', confidence_level = 'medium',
	supported_claims = '["reporta la toma de @PartidoPSUV, cambios de perfil/encabezado y mensajes no autorizados", "preserva texto atribuido a los status 434512997172527104 y 434517661012078595 con hashtags contra Maduro", "menciona un enlace que alegaba contener correos de Diosdado Cabello"]'::jsonb,
	traceability = '["Article-rendered historical status text", "Exact X status 434512997172527104 currently unavailable", "Exact X status 434517661012078595 currently unavailable"]'::jsonb,
	uncertainty_explanation = 'Los dos posts históricos no están disponibles directamente en X y sobreviven solo como texto reproducido por la nota. El archivo de supuestos correos no fue validado ni se atribuye al acceso a esta cuenta.',
	relevance_explanation = 'Corrobora cambios visibles y publicaciones, con la limitación X exacta documentada.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-3';

UPDATE incidents
SET title = 'Toma de la cuenta oficial de Twitter del PSUV atribuida públicamente a LulzSecPeru durante #OpVenezuela',
	description = 'El 14 de febrero de 2014, la cuenta oficial de Twitter del Partido Socialista Unido de Venezuela (@PartidoPSUV) fue tomada y utilizada para publicar mensajes políticos no autorizados vinculados a #OpVenezuela. El comunicado del PSUV reproducido por La Voz y las publicaciones aún visibles de Tareck El Aissami y Héctor Rodríguez confirmaron esa noche que la cuenta había sido hackeada; El Aissami indicó que la información difundida desde ella era falsa. Medios contemporáneos y el comunicado atribuyeron públicamente la toma a @LulzSecPeru, pero no existe prueba forense del operador o del método. Algunas reproducciones muestran 15 de febrero por su fecha UTC, mientras la actividad y las respuestas oficiales corresponden a la noche local venezolana del 14. No se documentan acceso a sistemas internos, robo de datos, duración o recuperación de la cuenta.',
	updated_at = transaction_timestamp()
WHERE id = 'lulzsecperu-psuv-twitter-takeover-2014-02-14';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2014-02-14', publicly_reported_at = DATE '2014-02-14',
	attacker_claimed_at = DATE '2014-02-14', official_statement_date = DATE '2014-02-14',
	primary_timeline_date = DATE '2014-02-14', best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'lulzsecperu-psuv-twitter-takeover-2014-02-14';

UPDATE incident_classifications
SET confidence_level = 'high',
	rationale = 'Dos publicaciones oficiales de X confirman que la cuenta @PartidoPSUV fue hackeada y que su contenido era falso; tres reportes contemporáneos documentan control y publicaciones no autorizadas. Esto confirma una toma de cuenta, sin establecer el método o el operador forense.',
	source_id = 'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-4',
	updated_at = transaction_timestamp()
WHERE id = 'c4d178df-997c-4199-8c5b-9b609400d3c4';

UPDATE incident_vectors
SET vector = 'unknown',
	vector_detail = 'Ninguna fuente pública identifica el mecanismo de acceso inicial a @PartidoPSUV.',
	confidence_level = 'unknown', source_id = NULL, updated_at = transaction_timestamp()
WHERE id = 'ce633628-fd84-4cb9-ba59-5a98435d4c0c';

UPDATE incident_impacts
SET exfiltration_claimed = false, exfiltration_confirmed = false,
	data_leak_confirmed = false, contains_payment_data = false,
	contains_personal_data = false, contains_credentials = false,
	affected_system_types = '["cuenta oficial de Twitter @PartidoPSUV"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'La cuenta oficial perdió integridad y control, difundió mensajes políticos no autorizados y dejó temporalmente de ser un canal confiable. No se documentan acceso a sistemas internos, extracción de datos, alcance de credenciales, duración o recuperación.',
	service_disrupted = true, confidentiality_impacted = false,
	integrity_impacted = true, availability_impacted = true,
	data_impacted = true, people_impacted = false, systems_impacted = true,
	money_impacted = false, service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'lulzsecperu-psuv-twitter-takeover-2014-02-14';

UPDATE incident_severity_assessments
SET severity_level = 'low', functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss', recoverability = 'unknown',
	affected_scope = 'single_system', critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Toma de una cuenta política de amplia audiencia con mensajes no autorizados, pero sin impacto probado sobre sistemas centrales, datos confidenciales o servicios críticos; la duración y recuperación son desconocidas.',
	confidence_level = 'high', updated_at = transaction_timestamp()
WHERE incident_id = 'lulzsecperu-psuv-twitter-takeover-2014-02-14';

UPDATE incident_attackers
SET incident_role = 'claimed_actor',
	observed_summary = 'El comunicado del PSUV y medios contemporáneos nombraron a @LulzSecPeru; los posts atribuidos al control de la cuenta ya no están disponibles directamente. Se conserva como atribución pública, no identificación forense.',
	attribution_confidence = 'medium', attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-1',
	updated_at = transaction_timestamp()
WHERE incident_id = 'lulzsecperu-psuv-twitter-takeover-2014-02-14'
	AND attacker_id = 'attacker-lulzsecperu';

UPDATE incident_chronology_events
SET occurred_at = DATE '2014-02-14',
	event_date_raw = 'Diario Correo: video publicado a las 20:42 hora local del 14 de febrero',
	event_type = 'compromise',
	description = 'La cuenta @PartidoPSUV publica mensajes políticos no autorizados durante #OpVenezuela; medios atribuyen públicamente el control a @LulzSecPeru.',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-lulzsecperu-psuv-twitter-takeover-2014-02-14-1';

INSERT INTO incident_chronology_events (
	id, incident_id, sequence, occurred_at, event_date_raw, event_type,
	description, created_at, updated_at
)
VALUES (
	'audit-event-lulzsecperu-psuv-twitter-takeover-2014-02-14-2',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14', 2, DATE '2014-02-14',
	'9:33 PM Venezuela / 2014-02-15T02:03:20.485Z', 'disclosure',
	'Tareck El Aissami publica en X que @PartidoPSUV fue hackeada y que toda la información difundida desde la cuenta era falsa.',
	transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_verifications
SET has_official_statement = true,
	strongest_source_url = 'https://x.com/TareckPSUV/status/434508192350240770',
	missing_evidence_items = '["post exacto del actor o posts no autorizados preservados directamente", "método de acceso", "duración y recuperación", "autenticidad y procedencia del archivo alegado de correos de Diosdado Cabello", "atribución forense"]'::jsonb,
	conflicting_evidence_items = '["Los textos históricos reproducidos por SocialGeek aparecen como 15 de febrero por UTC; la hora local venezolana, el comunicado y las respuestas oficiales sitúan el incidente el 14 de febrero."]'::jsonb,
	analyst_notes = '["Los tres enlaces almacenados y los dos estados X añadidos se inspeccionaron individualmente.", "Los status 434512997172527104 y 434517661012078595 de @PartidoPSUV cargan visiblemente como Post Not Found; solo se conserva el texto reproducido por SocialGeek.", "Los estados 434508192350240770 de @TareckPSUV y 434510829531451392 de @HectoRodriguez cargaron visiblemente con cuenta, texto y hora exactos.", "El perfil actual @LulzSecPeru existe, pero no se recuperó el post histórico del evento y el perfil no se usó como prueba.", "El agregado tAywzFCALYrs94_kFuqHZ es el padre de campaña #OpVenezuela 2014, no un duplicado; tres incidentes PSUV de 2024 son eventos distintos."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_011_psuv_twitter',
	updated_at = transaction_timestamp()
WHERE incident_id = 'lulzsecperu-psuv-twitter-takeover-2014-02-14';

DELETE FROM record_translations
WHERE record_id IN (
	'anonvz-policia-vargas-op15o-defacement-2013-10-16',
	'anonvz-policia-vargas-op15o-defacement-2013-10-16:OS3Gq-soYLNAC3LFKWCrY',
	'anonvz-policia-vargas-op15o-defacement-2013-10-16:victim-policia-municipal-vargas',
	'audit-event-anonvz-policia-vargas-op15o-defacement-2013-10-16-1',
	'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-1',
	'audit-src-anonvz-policia-vargas-op15o-defacement-2013-10-16-2',
	'a2941f63-fb3d-4b21-b9d1-70a2266a1471',
	'3badfcf8-9e3c-4224-bc48-a4ae54a92616',
	'victim-policia-municipal-vargas',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14:attacker-lulzsecperu',
	'lulzsecperu-psuv-twitter-takeover-2014-02-14:v8PM_seOC_Uydk1wWwRhA',
	'audit-event-lulzsecperu-psuv-twitter-takeover-2014-02-14-1',
	'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-1',
	'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-2',
	'audit-src-lulzsecperu-psuv-twitter-takeover-2014-02-14-3',
	'c4d178df-997c-4199-8c5b-9b609400d3c4',
	'ce633628-fd84-4cb9-ba59-5a98435d4c0c'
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
		RAISE EXCEPTION 'batch-005 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
