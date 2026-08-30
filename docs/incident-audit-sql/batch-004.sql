\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id = 'anonvz-atmb-op15o-defacement-2013-10-16') <> 1 THEN
		RAISE EXCEPTION 'batch-004 incident precondition failed';
	END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id = 'anonvz-atmb-op15o-defacement-2013-10-16') <> 2 THEN
		RAISE EXCEPTION 'batch-004 evidence precondition failed';
	END IF;
END $$;

-- Preserve both direct mirrors in the record. The October mirror is the best
-- event artifact; the July mirror prevents a commonly cited ATMB mirror from
-- being conflated with the October #Op15O observation.
INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at,
	published_at_raw, accessed_at, accessed_at_raw, source_category,
	evidence_purpose, confidence_level, supported_claims, traceability,
	uncertainty_explanation, relevance_explanation, archived_url, language,
	created_at, updated_at
)
VALUES
(
	'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-3',
	'anonvz-atmb-op15o-defacement-2013-10-16', 3,
	'https://zonehmirrors.org/defaced/2013/10/16/etm.mil.ve/',
	':: Anonymous Venezuela :: — espejo de etm.mil.ve',
	'Zone-H / zonehmirrors.org', DATE '2013-10-16',
	'Zone-H mirror 20993267; saved 2013-10-16 05:57:49',
	transaction_timestamp(), '2026-08-30 UTC: live reconstructed mirror visibly inspected; archived original Zone-H record metadata inspected',
	'archive', 'primary', 'high',
	'["etm.mil.ve mostró una página de desfiguración de Anonymous Venezuela", "el artefacto visible dice Hacked by R4lph y enlaza identidades asociadas a Anonymous Venezuela", "el registro Zone-H 20993267 fue guardado el 16 de octubre de 2013 a las 05:57:49 y notificado por ColombianH"]'::jsonb,
	'["Visible defacement artifact", "Zone-H record 20993267", "Wayback capture of original Zone-H metadata"]'::jsonb,
	'El espejo demuestra el contenido público alterado y la reivindicación, pero no identifica el método de intrusión, el operador real ni el alcance más allá del sitio web.',
	'Artefacto primario más fuerte para el dominio y la fecha de este incidente.',
	'https://web.archive.org/web/20131022102903id_/http://zone-h.org/mirror/id/20993267',
	'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-4',
	'anonvz-atmb-op15o-defacement-2013-10-16', 4,
	'https://zonehmirrors.org/defaced/2013/07/24/www.atmb.mil.ve/robots.txt',
	'Espejo de www.atmb.mil.ve/robots.txt guardado el 24 de julio de 2013',
	'Zone-H / zonehmirrors.org', DATE '2013-07-24',
	'Zone-H mirror 20349344; saved 2013-07-24',
	transaction_timestamp(), '2026-08-30 UTC: mirror artifact and archived original Zone-H record inspected',
	'archive', 'contradiction', 'high',
	'["el espejo Zone-H 20349344 corresponde a www.atmb.mil.ve/robots.txt", "el registro fue guardado el 24 de julio de 2013 y no documenta el evento del 16 de octubre"]'::jsonb,
	'["Zone-H record 20349344", "Wayback capture of original Zone-H metadata"]'::jsonb,
	'Este artefacto prueba un evento histórico diferente y no debe usarse para ampliar el incidente de octubre a www.atmb.mil.ve.',
	'Conserva de forma verificable la limitación cronológica que evita mezclar dos eventos.',
	'https://web.archive.org/web/20131022110510id_/http://zone-h.org/mirror/id/20349344',
	'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incident_evidence_sources
SET title = 'Anonymous group of Venezuela defaces Venezuelan police and army websites for #Op15O',
	published_at_raw = 'October 16, 2013',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: current page blocked by Cloudflare; archived article inspected',
	evidence_purpose = 'corroborating',
	supported_claims = '["Anonymous Venezuela reivindicó desfiguraciones de sitios policiales y militares durante #Op15O", "HackRead enumeró etm.mil.ve y atmb.mil.ve y enlazó espejos Zone-H", "la nota no reportó robo de datos"]'::jsonb,
	traceability = '["Contemporaneous media report", "Links to Zone-H mirrors"]'::jsonb,
	uncertainty_explanation = 'Reporte secundario contemporáneo. Repite la reivindicación y la lista de objetivos, pero no demuestra el método, la autoría forense ni un compromiso de sistemas militares internos.',
	relevance_explanation = 'Corrobora el contexto de #Op15O y dirige al espejo primario de etm.mil.ve.',
	archived_url = 'https://web.archive.org/web/20131019035344id_/http://hackread.com/anonymous-defaces-venezuela-army-sites/',
	language = 'en',
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-1';

UPDATE incident_evidence_sources
SET url = 'https://foro.elhacker.net/noticias/sitios_web_del_ejercito_y_el_gobierno_de_venezuela_fueron_hackeados_por-t400773.0.html',
	title = 'Sitios web del Ejército y el Gobierno de Venezuela fueron hackeados por Anonymous',
	publisher_name = 'Foro elhacker.net',
	published_at_raw = '16 Octubre 2013, 13:36; publicado por wolfbcn',
	accessed_at = transaction_timestamp(),
	accessed_at_raw = '2026-08-30 UTC: original stored /trucos_google15.html returned a visible 404; corrected forum post visibly inspected',
	evidence_purpose = 'context',
	confidence_level = 'low',
	supported_claims = '["la republicación enumera etm.mil.ve y atmb.mil.ve entre sitios presuntamente desfigurados", "la publicación atribuye públicamente la campaña a Anonymous Venezuela", "la nota afirma que los sitios seguían alterados al momento de escribir"]'::jsonb,
	traceability = '["Forum repost by wolfbcn", "Links to a now-unavailable Softpedia España report"]'::jsonb,
	uncertainty_explanation = 'Republicación de foro basada en Softpedia; no es corroboración técnica o independiente. La URL almacenada originalmente era una página 404 sin el artículo.',
	relevance_explanation = 'Contexto contemporáneo de la lista de objetivos; no se usa para establecer el método o el alcance técnico.',
	archived_url = NULL,
	updated_at = transaction_timestamp()
WHERE id = 'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-2';

UPDATE incidents
SET title = 'Se documenta la desfiguración de etm.mil.ve durante #Op15O, reivindicada por Anonymous Venezuela',
	description = 'El 16 de octubre de 2013, durante #Op15O, un espejo de Zone-H capturó el sitio público etm.mil.ve, de la Academia Técnica Militar Bolivariana, mostrando una página de desfiguración de Anonymous Venezuela. El registro fue guardado a las 05:57:49, indicó que ColombianH lo notificó y el artefacto visible decía "Hacked by R4lph". HackRead y una republicación contemporánea también enumeraron etm.mil.ve y atmb.mil.ve. Sin embargo, el espejo Zone-H 20349344 de www.atmb.mil.ve/robots.txt fue guardado el 24 de julio de 2013 y corresponde a un evento diferente. No existe evidencia pública de acceso a sistemas militares internos, robo de datos o interrupción de operaciones militares; la identidad del operador permanece sin atribución forense.',
	updated_at = transaction_timestamp()
WHERE id = 'anonvz-atmb-op15o-defacement-2013-10-16';

UPDATE incident_date_summaries
SET probable_start_date = DATE '2013-10-16',
	publicly_reported_at = DATE '2013-10-16',
	attacker_claimed_at = DATE '2013-10-16',
	primary_timeline_date = DATE '2013-10-16',
	best_estimated_incident_date_confidence = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-atmb-op15o-defacement-2013-10-16';

UPDATE victims
SET name = 'Academia Técnica Militar Bolivariana',
	criticality = 'important',
	public_service = false,
	updated_at = transaction_timestamp()
WHERE id = 'victim-atmb-ve';

UPDATE incident_victims
SET name = 'Academia Técnica Militar Bolivariana',
	criticality = 'important',
	public_service = false,
	updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-atmb-op15o-defacement-2013-10-16'
	AND victim_id = 'victim-atmb-ve';

UPDATE incident_classifications
SET confidence_level = 'high',
	rationale = 'El espejo del sitio muestra directamente una página de desfiguración en etm.mil.ve. La clasificación se limita a la integridad/disponibilidad del contenido del sitio público y no implica acceso a sistemas militares internos.',
	source_id = 'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-3',
	updated_at = transaction_timestamp()
WHERE id = '5efcb5e4-cd11-47e0-853f-ea89312eac13';

UPDATE incident_vectors
SET vector = 'web',
	vector_detail = 'La superficie afectada fue el sitio público etm.mil.ve. El espejo demuestra la sustitución del contenido, pero el exploit o método inicial no se hizo público.',
	confidence_level = 'medium',
	source_id = 'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-3',
	updated_at = transaction_timestamp()
WHERE id = '0f578999-5fdc-4545-ba36-00932a42a491';

UPDATE incident_impacts
SET exfiltration_claimed = false,
	exfiltration_confirmed = false,
	data_leak_confirmed = false,
	contains_payment_data = false,
	contains_personal_data = false,
	contains_credentials = false,
	affected_system_types = '["sitio web público etm.mil.ve"]'::jsonb,
	exposed_data_types = '[]'::jsonb,
	impact_description = 'El espejo confirma pérdida de integridad y disponibilidad del contenido legítimo del sitio público etm.mil.ve mientras se mostraba la página de desfiguración. No hay evidencia de robo de datos, acceso a sistemas militares internos o interrupción de operaciones militares.',
	service_disrupted = true,
	confidentiality_impacted = false,
	integrity_impacted = true,
	availability_impacted = true,
	data_impacted = true,
	people_impacted = false,
	systems_impacted = true,
	money_impacted = false,
	service_availability_impacted = true,
	updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-atmb-op15o-defacement-2013-10-16';

UPDATE incident_severity_assessments
SET severity_level = 'low',
	functional_impact = 'degraded_non_critical',
	information_impact = 'integrity_loss',
	recoverability = 'unknown',
	affected_scope = 'single_system',
	critical_service_impact = 'none',
	public_confidence_impact = 'limited',
	rationale = 'Desfiguración comprobada de un sitio público de una academia militar, sin evidencia de acceso interno, pérdida de confidencialidad o impacto en un servicio crítico. La duración y recuperación no están documentadas.',
	confidence_level = 'high',
	updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-atmb-op15o-defacement-2013-10-16';

UPDATE incident_attackers
SET incident_role = 'claimed_actor',
	observed_summary = 'La página alterada y los reportes públicos vinculan la reivindicación a Anonymous Venezuela y muestran "Hacked by R4lph"; Zone-H identifica a ColombianH como notificador. Estos nombres documentan la reivindicación y su cadena de publicación, no la identidad forense del operador.',
	attribution_confidence = 'medium',
	attribution_basis = 'actor_claim',
	claim_source_id = 'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-3',
	updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-atmb-op15o-defacement-2013-10-16'
	AND attacker_id = 'OS3Gq-soYLNAC3LFKWCrY';

UPDATE incident_chronology_events
SET occurred_at = DATE '2013-10-16',
	event_date_raw = 'Zone-H mirror saved 2013-10-16 05:57:49',
	event_type = 'compromise',
	description = 'Zone-H guarda un espejo de etm.mil.ve que muestra contenido de desfiguración de Anonymous Venezuela y el texto "Hacked by R4lph".',
	updated_at = transaction_timestamp()
WHERE id = 'audit-event-anonvz-atmb-op15o-defacement-2013-10-16-1';

UPDATE incident_verifications
SET strongest_source_url = 'https://zonehmirrors.org/defaced/2013/10/16/etm.mil.ve/',
	missing_evidence_items = '["confirmación oficial de la Academia", "método o exploit inicial", "hora de compromiso anterior al guardado del espejo", "duración y recuperación del sitio", "atribución forense del operador"]'::jsonb,
	conflicting_evidence_items = '["El espejo Zone-H 20349344 de www.atmb.mil.ve/robots.txt fue guardado el 24 de julio de 2013 y no demuestra un segundo dominio afectado durante el evento de octubre."]'::jsonb,
	analyst_notes = '["Los dos registros almacenados originalmente y los dos espejos añadidos fueron examinados por separado.", "La URL elhacker.net almacenada originalmente muestra una página 404; se corrigió al post de foro contemporáneo, que es una republicación y no una corroboración técnica independiente.", "El espejo de octubre confirma la desfiguración de etm.mil.ve, pero los nombres Anonymous Venezuela, R4lph y ColombianH conservan funciones distintas de reivindicación, firma y notificación.", "No existe una URL X/Twitter adjunta; los identificadores incrustados en el artefacto no se trataron como verificación de posts.", "El registro de Policía Municipal de Vargas pertenece a la misma campaña y fecha, pero es otra víctima y no un duplicado."]'::jsonb,
	review_recommendation = 'retain_with_corrections',
	verified_at = transaction_timestamp(),
	verified_by = 'audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/inc_009_atmb',
	updated_at = transaction_timestamp()
WHERE incident_id = 'anonvz-atmb-op15o-defacement-2013-10-16';

DELETE FROM record_translations
WHERE record_id IN (
	'anonvz-atmb-op15o-defacement-2013-10-16',
	'5efcb5e4-cd11-47e0-853f-ea89312eac13',
	'0f578999-5fdc-4545-ba36-00932a42a491',
	'audit-event-anonvz-atmb-op15o-defacement-2013-10-16-1',
	'victim-atmb-ve',
	'anonvz-atmb-op15o-defacement-2013-10-16:victim-atmb-ve',
	'anonvz-atmb-op15o-defacement-2013-10-16:OS3Gq-soYLNAC3LFKWCrY',
	'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-1',
	'audit-src-anonvz-atmb-op15o-defacement-2013-10-16-2'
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
		RAISE EXCEPTION 'batch-004 dangling source references: %', dangling_count;
	END IF;
END $$;

COMMIT;
