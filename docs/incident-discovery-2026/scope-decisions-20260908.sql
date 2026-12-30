-- Targeted, local-only follow-up to the completed audit and initial scope mapping.
-- Five individual owner packets and Root adjudication: scope-followup-20260908.md.
-- Never replay this file against production or the old unreviewed dump.
-- The original mapping/dumps remain immutable. No incidents/sources are deleted.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

DO $$ BEGIN
	IF current_database() <> 'incident_registry_scope_followup_20260908_test' THEN
		RAISE EXCEPTION 'Local-only scope review: use the explicitly prepared follow-up test database';
	END IF;
END $$;
LOCK TABLE incidents, incident_evidence_sources, record_translations IN SHARE ROW EXCLUSIVE MODE;

CREATE TEMP TABLE scope_decisions (
	incident_id text PRIMARY KEY,
	status registry_status NOT NULL,
	reason_code text NOT NULL,
	reason text NOT NULL,
	reason_en text NOT NULL,
	expected_sources integer NOT NULL
) ON COMMIT DROP;

INSERT INTO scope_decisions VALUES
('OsFmNS2GkwW0_LCeDJBr9', 'pending_verification', 'insufficient_evidence',
 'Las fuentes conservan una denuncia oficial de ciberataque contra la plataforma GSM de Movilnet, pero no aportan evidencia técnica suficiente del mecanismo ni del vínculo con la interrupción. Los cortes físicos de fibra y los ataques a otros sitios web no prueban esa relación. Se conserva la denuncia pendiente de verificación, fuera del registro principal.',
 'The sources preserve an official allegation of a cyberattack against Movilnet''s GSM platform, but provide insufficient technical evidence of the mechanism or its connection to the interruption. Physical fiber cuts and attacks on other websites do not establish that connection. The allegation remains pending verification outside the main registry.', 6),
('3P32wC-JM5wnfqAxAuFJI', 'excluded', 'outside_scope',
 'Las fuentes documentan filtrado DNS/HTTP, censura y problemas de acceso desde redes de operadores, con límites particulares en las mediciones de Armando.info. Este registro no documenta por separado una intrusión, robo, malware o DDoS contra los medios. Se conserva como contexto de restricciones de acceso fuera del alcance principal; los ataques DDoS de otras fechas son eventos distintos.',
 'The sources document DNS/HTTP filtering, censorship and access problems across operator networks, with specific limitations in the Armando.info measurements. This record does not separately document intrusion, theft, malware or DDoS against the publishers. It is preserved as access-restriction context outside the main scope; DDoS attacks on other dates are separate events.', 14),
('VJP6uzzISiTQmDVWfIijq', 'pending_verification', 'insufficient_evidence',
 'El apagón nacional está documentado y el Gobierno denunció un ciberataque, pero las fuentes no aportan evidencia técnica suficiente de esa causa. Los análisis citados plantean fallas eléctricas, mantenimiento y otras explicaciones sin establecer una causa definitiva. Se conserva la denuncia pendiente de verificación; la magnitud del apagón no demuestra por sí sola un ataque cibernético.',
 'The nationwide blackout is documented and the government alleged a cyberattack, but the sources provide insufficient technical evidence for that cause. The cited analyses discuss electrical faults, maintenance and other explanations without establishing a definitive cause. The allegation remains pending verification; the scale of the blackout does not itself demonstrate a cyberattack.', 8),
('qpev-false-copyright-restriction-2023-03-04', 'excluded', 'outside_scope',
 'Las fuentes documentan una falsa denuncia de derechos de autor mediante suplantación y restricciones administrativas o editoriales del proveedor. No documentan acceso o intento no autorizado, robo de credenciales, malware, DDoS ni exfiltración. Se conserva el expediente como abuso del proceso de copyright, fuera del alcance del registro principal.',
 'The sources document a false copyright complaint using impersonation and administrative or editorial restrictions imposed by the provider. They do not document unauthorized access or an attempt, credential theft, malware, DDoS or exfiltration. The record is preserved as copyright-process abuse outside the main registry''s scope.', 2),
('Dk8gkWRnjcpCqNnuRGQ7d', 'excluded', 'outside_scope',
 'La fuga de rutas BGP está documentada, pero los análisis técnicos favorecen una explicación de política o configuración de enrutamiento y convergencia, sin establecer actividad maliciosa de un tercero. No se demuestra interceptación, robo de datos ni ataque deliberado. Se conserva la anomalía y sus fuentes como contexto técnico fuera del registro principal; la causa accidental es probable, no definitiva.',
 'The BGP route leak is documented, but the technical analyses favor routing-policy or configuration and convergence explanations without establishing malicious third-party activity. Interception, data theft and a deliberate attack are not demonstrated. The anomaly and its sources remain as technical context outside the main registry; an accidental cause is probable, not definitive.', 6);

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents) <> 360
		OR (SELECT count(*) FROM incident_evidence_sources) <> 1411
		OR (SELECT count(*) FROM record_translations) <> 1199
		OR (SELECT count(*) FROM incidents WHERE registry_status = 'included') <> 352
		OR (SELECT count(*) FROM incidents WHERE registry_status = 'pending_verification') <> 2
		OR (SELECT count(*) FROM incidents WHERE registry_status = 'excluded') <> 6 THEN
		RAISE EXCEPTION 'Expected the unchanged, previously scoped reviewed checkpoint';
	END IF;
	IF (SELECT count(*) FROM incidents i JOIN scope_decisions d ON d.incident_id = i.id) <> 5
		OR EXISTS (SELECT 1 FROM incidents i JOIN scope_decisions d ON d.incident_id = i.id
			WHERE i.registry_status <> 'included' OR i.registry_reason_code <> 'registry_criteria_met'
			OR i.registry_decided_at IS DISTINCT FROM '2026-09-08 00:06:04.47554+00'::timestamptz
			OR i.registry_decided_by IS DISTINCT FROM 'User-approved registry scope decision, 2026-09-07; implemented by root')
		OR EXISTS (SELECT 1 FROM scope_decisions d WHERE d.expected_sources <>
			(SELECT count(*) FROM incident_evidence_sources s WHERE s.incident_id = d.incident_id)) THEN
		RAISE EXCEPTION 'Target records differ from the reviewed baseline; do not overwrite later decisions';
	END IF;
	IF EXISTS (SELECT 1 FROM record_translations WHERE id LIKE 'scope-review-20260908-%') THEN
		RAISE EXCEPTION 'Scope follow-up was already applied';
	END IF;
	IF NOT EXISTS (SELECT 1 FROM incident_evidence_sources
		WHERE id = 'G-0kxWVw8o6vHUFN7ASKT' AND incident_id = 'OsFmNS2GkwW0_LCeDJBr9'
		AND url = 'https://www.oneindia.com/international/cyber-attack-affects-7-million-mobile-phones-in-venezuela-2525632.html'
		AND jsonb_typeof(traceability) = 'array') THEN
		RAISE EXCEPTION 'Oneindia source differs from the inspected baseline';
	END IF;
END $$;

CREATE TEMP TABLE scope_before_incidents ON COMMIT DROP AS
	SELECT id, to_jsonb(i) AS row_value FROM incidents i;
CREATE TEMP TABLE scope_before_translations ON COMMIT DROP AS
	SELECT id, to_jsonb(t) AS row_value FROM record_translations t;
CREATE TEMP TABLE scope_before_sources ON COMMIT DROP AS
	SELECT id, to_jsonb(s) AS row_value FROM incident_evidence_sources s;
CREATE TEMP TABLE scope_before_tables (name text PRIMARY KEY, fingerprint text) ON COMMIT DROP;
DO $$ DECLARE t record; h text; BEGIN
	FOR t IN SELECT tablename FROM pg_tables WHERE schemaname = 'public'
		AND tablename NOT IN ('incidents', 'record_translations', 'incident_evidence_sources') LOOP
		EXECUTE format('SELECT md5(COALESCE(string_agg(to_jsonb(r)::text, chr(10) ORDER BY to_jsonb(r)::text COLLATE "C"), '''')) FROM public.%I r', t.tablename) INTO h;
		INSERT INTO scope_before_tables VALUES (t.tablename, h);
	END LOOP;
END $$;

UPDATE incidents i SET
	registry_status = d.status,
	registry_reason_code = d.reason_code,
	registry_reason = d.reason,
	registry_decided_at = transaction_timestamp(),
	registry_decided_by = 'Root-adjudicated individual Luna scope follow-up, 2026-09-08; local only',
	updated_at = transaction_timestamp()
FROM scope_decisions d WHERE d.incident_id = i.id;

-- The previous numeric ID opens an unrelated Indian railway article. Root
-- browser-confirmed that redirect and read the correct PTI/Oneindia article.
-- Preserve the old URL in provenance, not in archived_url (it is not an archive).
UPDATE incident_evidence_sources SET
	url = 'https://www.oneindia.com/international/cyber-attack-affects-7-million-mobile-phones-in-venezuela-2519572.html',
	traceability = traceability || jsonb_build_array(jsonb_build_object(
		'checked_at', '2026-09-08',
		'previous_url', url,
		'replacement_url', 'https://www.oneindia.com/international/cyber-attack-affects-7-million-mobile-phones-in-venezuela-2519572.html',
		'inspection', 'Root browser-confirmed that numeric ID 2525632 opens an unrelated Utkal Express derailment article; read the correct PTI/Oneindia article at ID 2519572, dated 11 August 2017 09:30 IST. It repeats the official allegation, not independent technical proof.'
	)),
	accessed_at = transaction_timestamp(),
	accessed_at_raw = 'Root leyó el artículo PTI/Oneindia correcto y verificó en navegador que la URL anterior redirige a una noticia ferroviaria no relacionada, 2026-09-08 UTC; historial preservado en traceability.',
	updated_at = transaction_timestamp()
WHERE id = 'G-0kxWVw8o6vHUFN7ASKT' AND incident_id = 'OsFmNS2GkwW0_LCeDJBr9';

INSERT INTO record_translations (
	id, record_type, record_id, field_name, source_locale, target_locale,
	source_hash, source_text, translated_text, provider
)
SELECT 'scope-review-20260908-reason-' || incident_id, 'incident', incident_id,
	'registry_reason', 'es', 'en', encode(sha256(convert_to(reason, 'UTF8')), 'hex'),
	reason, reason_en, 'editorial'
FROM scope_decisions;

DO $$ DECLARE t record; h text; BEGIN
	IF (SELECT count(*) FROM incidents WHERE registry_status = 'included') <> 347
		OR (SELECT count(*) FROM incidents WHERE registry_status = 'pending_verification') <> 4
		OR (SELECT count(*) FROM incidents WHERE registry_status = 'excluded') <> 9
		OR (SELECT count(*) FROM main_registry_incidents) <> 347 THEN
		RAISE EXCEPTION 'Unexpected scope totals';
	END IF;
	IF EXISTS (
		SELECT 1 FROM scope_before_incidents b FULL JOIN incidents i ON i.id = b.id
		WHERE b.id IS NULL OR i.id IS NULL OR
		CASE WHEN i.id IN (SELECT incident_id FROM scope_decisions)
			THEN b.row_value - ARRAY['registry_status','registry_reason_code','registry_reason','registry_decided_at','registry_decided_by','updated_at']
				IS DISTINCT FROM to_jsonb(i) - ARRAY['registry_status','registry_reason_code','registry_reason','registry_decided_at','registry_decided_by','updated_at']
			ELSE b.row_value IS DISTINCT FROM to_jsonb(i) END
	) THEN RAISE EXCEPTION 'Incident data outside the approved decision fields changed'; END IF;
	IF EXISTS (
		SELECT 1 FROM scope_before_sources b FULL JOIN incident_evidence_sources s ON s.id = b.id
		WHERE b.id IS NULL OR s.id IS NULL OR
		CASE WHEN s.id = 'G-0kxWVw8o6vHUFN7ASKT'
			THEN b.row_value - ARRAY['url','traceability','accessed_at','accessed_at_raw','updated_at']
				IS DISTINCT FROM to_jsonb(s) - ARRAY['url','traceability','accessed_at','accessed_at_raw','updated_at']
			ELSE b.row_value IS DISTINCT FROM to_jsonb(s) END
	) THEN RAISE EXCEPTION 'Source data outside the approved URL/provenance repair changed'; END IF;
	IF NOT EXISTS (SELECT 1 FROM incident_evidence_sources s
		JOIN scope_before_sources b ON b.id = s.id WHERE s.id = 'G-0kxWVw8o6vHUFN7ASKT'
		AND s.url = 'https://www.oneindia.com/international/cyber-attack-affects-7-million-mobile-phones-in-venezuela-2519572.html'
		AND s.traceability @> (b.row_value->'traceability')
		AND s.traceability @> jsonb_build_array(jsonb_build_object('previous_url', b.row_value->>'url'))) THEN
		RAISE EXCEPTION 'Oneindia URL repair or original provenance not preserved';
	END IF;
	IF (SELECT count(*) FROM record_translations) <> 1204 OR EXISTS (
		SELECT 1 FROM scope_before_translations b LEFT JOIN record_translations tr ON tr.id = b.id
		WHERE b.row_value IS DISTINCT FROM to_jsonb(tr)
	) THEN RAISE EXCEPTION 'Existing translations changed'; END IF;
	FOR t IN SELECT * FROM scope_before_tables LOOP
		EXECUTE format('SELECT md5(COALESCE(string_agg(to_jsonb(r)::text, chr(10) ORDER BY to_jsonb(r)::text COLLATE "C"), '''')) FROM public.%I r', t.name) INTO h;
		IF h IS DISTINCT FROM t.fingerprint THEN
			RAISE EXCEPTION 'Protected table changed: %', t.name;
		END IF;
	END LOOP;
	IF EXISTS (
		SELECT 1 FROM incident_classifications c LEFT JOIN incident_evidence_sources s
			ON s.id = c.source_id AND s.incident_id = c.incident_id WHERE c.source_id IS NOT NULL AND s.id IS NULL
		UNION ALL SELECT 1 FROM incident_vectors v LEFT JOIN incident_evidence_sources s
			ON s.id = v.source_id AND s.incident_id = v.incident_id WHERE v.source_id IS NOT NULL AND s.id IS NULL
		UNION ALL SELECT 1 FROM incident_attackers a LEFT JOIN incident_evidence_sources s
			ON s.id = a.claim_source_id AND s.incident_id = a.incident_id WHERE a.claim_source_id IS NOT NULL AND s.id IS NULL
	) THEN RAISE EXCEPTION 'Dangling or cross-incident evidence references'; END IF;
END $$;
SELECT registry_status, count(*) FROM incidents GROUP BY registry_status ORDER BY registry_status;
COMMIT;
