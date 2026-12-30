-- User-approved precision corrections after blackout amendment 4057892.
-- LOCAL ONLY. Restore 73d592a, apply blackout-exclusion-20260908.sql, then this.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';
DO $$ BEGIN
	IF current_database() <> 'incident_registry_scope_followup_20260908_test' THEN
		RAISE EXCEPTION 'Use only the named local review database';
	END IF;
END $$;
LOCK TABLE incidents, incident_evidence_sources, incident_verifications, record_translations IN SHARE ROW EXCLUSIVE MODE;
DO $$ BEGIN
	IF (SELECT count(*) FROM incidents) <> 360 OR (SELECT count(*) FROM record_translations) <> 1204
		OR (SELECT count(*) FROM incident_evidence_sources) <> 1411
		OR (SELECT count(*) FROM incidents WHERE registry_status='included') <> 347
		OR (SELECT count(*) FROM incidents WHERE registry_status='pending_verification') <> 3
		OR (SELECT count(*) FROM incidents WHERE registry_status='excluded') <> 10
		OR NOT EXISTS (SELECT 1 FROM incidents WHERE id='3P32wC-JM5wnfqAxAuFJI' AND registry_status='excluded'
			AND registry_reason_code='outside_scope' AND title='Bloqueos selectivos e intermitentes de acceso afectaron a El Pitazo y Armando.info en Venezuela (agosto de 2018)'
			AND registry_decided_at='2026-09-08 09:58:31.783117+00'::timestamptz)
		OR NOT EXISTS (SELECT 1 FROM incidents WHERE id='Dk8gkWRnjcpCqNnuRGQ7d' AND registry_status='excluded'
			AND registry_reason_code='outside_scope' AND registry_decided_at='2026-09-08 09:58:31.783117+00'::timestamptz)
		OR NOT EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id='oe7WI8yCaDwcSp-myATp1'
			AND incident_id='Dk8gkWRnjcpCqNnuRGQ7d' AND url='https://blog.cloudflare.com/bgp-route-leak-venezuela/') THEN
		RAISE EXCEPTION 'Expected post-blackout, pre-precision checkpoint not present';
	END IF;
END $$;

CREATE TEMP TABLE precision_before (table_name text PRIMARY KEY, rows jsonb) ON COMMIT DROP;
DO $$ DECLARE t record; data jsonb; BEGIN
	FOR t IN SELECT tablename FROM pg_tables WHERE schemaname='public' LOOP
		EXECUTE format('SELECT coalesce(jsonb_agg(to_jsonb(r) ORDER BY to_jsonb(r)::text COLLATE "C"), ''[]''::jsonb) FROM public.%I r',t.tablename) INTO data;
		INSERT INTO precision_before VALUES(t.tablename,data);
	END LOOP;
END $$;

UPDATE incidents SET
	title='Bloqueos de acceso reportados y anomalías de red afectaron a El Pitazo y Armando.info en Venezuela (agosto de 2018)',
	registry_reason='Excluido por alcance editorial: el registro principal no incluye censura o filtrado de acceso por proveedores de Internet como hechos independientes. La exclusión no niega una posible interferencia deliberada ni exige una intrusión para reconocer otros ataques de disponibilidad. Las fuentes documentan bloqueos de El Pitazo y anomalías de acceso a Armando.info, cuya intencionalidad no quedó resuelta por OONI. Los DDoS de otras fechas son eventos separados y no se atribuyen a este expediente.',
	registry_decided_at=transaction_timestamp(),
	registry_decided_by='Root: user-approved adversarial precision correction, 2026-09-08; local only',
	updated_at=transaction_timestamp()
WHERE id='3P32wC-JM5wnfqAxAuFJI';

UPDATE incidents SET
	description='Según el análisis de Cloudflare, el 2 de enero de 2026 CANTV (AS8048) recibió de Sparkle (AS6762) rutas de Dayco Telecom (AS21980) y las redistribuyó a GlobeNet (AS52320). El texto describe anuncios aproximadamente entre las 15:30 y 17:45 UTC del 2 de enero. Sin embargo, la captura del evento Radar 462460 muestra ocho prefijos, dos orígenes y un último mensaje el 3 de enero a las 23:59; la relación entre esa captura y el conjunto descrito en el texto no está aclarada. No se interpreta el intervalo citado como duración total del evento ni se atribuyen sin reservas todos los prefijos de la captura a un solo origen. El prepending repetido de AS8048 hacía la ruta filtrada menos atractiva. Cloudflare favorece una explicación de políticas BGP insuficientes o convergencia y documenta once fugas similares desde diciembre. Un análisis posterior de APNIC/Kentik describe para 200.74.226.0/24 una fuga efímera alrededor de una retirada temporal y dos caídas breves de visibilidad. La anomalía está verificada, pero no hay prueba pública de interceptación efectiva, espionaje, afectación de banca/correo, caída nacional ni motivación ligada a la operación estadounidense.',
	updated_at=transaction_timestamp()
WHERE id='Dk8gkWRnjcpCqNnuRGQ7d';

UPDATE incident_evidence_sources SET
	supported_claims=jsonb_build_array(
		'Cloudflare Radar event 462460 screenshot records eight prefixes leaked by CANTV AS8048 and an origin count of two',
		'AS8048 learned routes from Sparkle AS6762 and exported them to GlobeNet AS52320',
		'Cloudflare prose attributes the discussed routes to Dayco Telecom AS21980; its relationship to the screenshot''s two origins is unresolved',
		'Cloudflare prose describes announcements approximately 15:30–17:45 UTC on 2 January, while the screenshot lists a latest message on 3 January at 23:59; this is not a confirmed total duration',
		'repeated AS8048 prepending made the leaked path less attractive',
		'Cloudflare observed eleven similar AS8048 leaks since December',
		'insufficient BGP policy or route convergence was considered more likely than a targeted interception'),
	uncertainty_explanation=uncertainty_explanation || ' The prose and event screenshot differ in apparent origin count and observation window; their aggregation relationship is unresolved. Neither a complete duration nor one origin for all screenshot prefixes is established.',
	traceability=coalesce(traceability,'[]'::jsonb) || jsonb_build_array(jsonb_build_object(
		'checked_at','2026-09-08','inspection','Root read the Cloudflare prose and visually inspected the event 462460 screenshot during adversarial review; recorded its two origins and later message without assuming a shared aggregation window.',
		'previous_supported_claims',supported_claims,'previous_uncertainty_explanation',uncertainty_explanation)),
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Root adversarial inspection of article prose and original event screenshot, 2026-09-08 UTC; source discrepancy preserved.',
	updated_at=transaction_timestamp()
WHERE id='oe7WI8yCaDwcSp-myATp1';

UPDATE incident_verifications SET
	conflicting_evidence_items=conflicting_evidence_items || jsonb_build_array('El texto de Cloudflare describe rutas de AS21980 y anuncios el 2 de enero entre 15:30 y 17:45 UTC; la captura Radar 462460 indica dos orígenes y un último mensaje el 3 de enero a las 23:59. No está aclarada la relación entre los conjuntos observados; no se infiere duración total ni un único origen para todos los prefijos.'),
	analyst_notes=analyst_notes || jsonb_build_array('Root incorporó la salvedad entre figura y texto tras revisión adversarial y aprobación del usuario el 8 de septiembre de 2026; no cambia la exclusión ni se afirma intención maliciosa.'),
	updated_at=transaction_timestamp()
WHERE incident_id='Dk8gkWRnjcpCqNnuRGQ7d';

-- Keep every prior translation as historical/hash-keyed provenance.
INSERT INTO record_translations(id,record_type,record_id,field_name,source_locale,target_locale,source_hash,source_text,translated_text,provider)
SELECT 'adversarial-20260908-'||v.field||'-'||i.id,'incident',i.id,v.field,'es','en',
	encode(sha256(convert_to(to_jsonb(i)->>v.field,'UTF8')),'hex'),to_jsonb(i)->>v.field,v.english,'editorial'
FROM (VALUES
	('3P32wC-JM5wnfqAxAuFJI','title','Reported access blocking and network anomalies affected El Pitazo and Armando.info in Venezuela (August 2018)'),
	('3P32wC-JM5wnfqAxAuFJI','registry_reason','Excluded by editorial scope: the main registry does not include ISP censorship or access filtering as standalone events. Exclusion neither denies possible deliberate interference nor requires intrusion to recognize other availability attacks. The sources document blocking of El Pitazo and access anomalies affecting Armando.info, whose intentional nature OONI left unresolved. DDoS attacks on other dates are separate events and are not attributed to this record.'),
	('Dk8gkWRnjcpCqNnuRGQ7d','description','According to Cloudflare''s analysis, on 2 January 2026 CANTV (AS8048) received Dayco Telecom (AS21980) routes from Sparkle (AS6762) and redistributed them to GlobeNet (AS52320). The prose describes announcements around 15:30–17:45 UTC on 2 January. However, the Radar event 462460 screenshot shows eight prefixes, two origins and a latest message on 3 January at 23:59; the relationship between that screenshot and the set discussed in the prose is unresolved. The quoted window is not interpreted as the event''s total duration, nor are all screenshot prefixes unreservedly attributed to one origin. Repeated AS8048 prepending made the leaked route less attractive. Cloudflare favors insufficient BGP policy or convergence and documents eleven similar leaks since December. A later APNIC/Kentik analysis describes an ephemeral leak for 200.74.226.0/24 around a temporary withdrawal and two brief visibility dips. The anomaly is verified, but there is no public evidence of effective interception, espionage, banking/email impact, a nationwide outage or motivation linked to the U.S. operation.')
) AS v(id,field,english) JOIN incidents i ON i.id=v.id;

DO $$ DECLARE t record; after_rows jsonb; normalized_before jsonb; normalized_after jsonb; BEGIN
	FOR t IN SELECT * FROM precision_before LOOP
		EXECUTE format('SELECT coalesce(jsonb_agg(to_jsonb(r) ORDER BY to_jsonb(r)::text COLLATE "C"), ''[]''::jsonb) FROM public.%I r',t.table_name) INTO after_rows;
		IF t.table_name='record_translations' THEN
			IF jsonb_array_length(after_rows)<>1207 OR NOT after_rows @> t.rows THEN RAISE EXCEPTION 'Translation preservation failed'; END IF;
		ELSE
			SELECT jsonb_agg(v ORDER BY v::text COLLATE "C") INTO normalized_before FROM (
				SELECT r - CASE
					WHEN t.table_name='incidents' AND r->>'id'='3P32wC-JM5wnfqAxAuFJI' THEN ARRAY['title','registry_reason','registry_decided_at','registry_decided_by','updated_at']
					WHEN t.table_name='incidents' AND r->>'id'='Dk8gkWRnjcpCqNnuRGQ7d' THEN ARRAY['description','updated_at']
					WHEN t.table_name='incident_evidence_sources' AND r->>'id'='oe7WI8yCaDwcSp-myATp1' THEN ARRAY['supported_claims','uncertainty_explanation','traceability','accessed_at','accessed_at_raw','updated_at']
					WHEN t.table_name='incident_verifications' AND r->>'incident_id'='Dk8gkWRnjcpCqNnuRGQ7d' THEN ARRAY['conflicting_evidence_items','analyst_notes','updated_at']
					ELSE ARRAY[]::text[] END AS v FROM jsonb_array_elements(t.rows) r) x;
			SELECT jsonb_agg(v ORDER BY v::text COLLATE "C") INTO normalized_after FROM (
				SELECT r - CASE
					WHEN t.table_name='incidents' AND r->>'id'='3P32wC-JM5wnfqAxAuFJI' THEN ARRAY['title','registry_reason','registry_decided_at','registry_decided_by','updated_at']
					WHEN t.table_name='incidents' AND r->>'id'='Dk8gkWRnjcpCqNnuRGQ7d' THEN ARRAY['description','updated_at']
					WHEN t.table_name='incident_evidence_sources' AND r->>'id'='oe7WI8yCaDwcSp-myATp1' THEN ARRAY['supported_claims','uncertainty_explanation','traceability','accessed_at','accessed_at_raw','updated_at']
					WHEN t.table_name='incident_verifications' AND r->>'incident_id'='Dk8gkWRnjcpCqNnuRGQ7d' THEN ARRAY['conflicting_evidence_items','analyst_notes','updated_at']
					ELSE ARRAY[]::text[] END AS v FROM jsonb_array_elements(after_rows) r) x;
			IF normalized_after IS DISTINCT FROM normalized_before THEN RAISE EXCEPTION 'Unapproved changes in %',t.table_name; END IF;
		END IF;
	END LOOP;
	IF (SELECT count(*) FROM record_translations tr JOIN incidents i ON tr.record_id=i.id
		WHERE tr.id LIKE 'adversarial-20260908-%' AND tr.source_text=to_jsonb(i)->>tr.field_name
		AND tr.source_hash=encode(sha256(convert_to(tr.source_text,'UTF8')),'hex'))<>3 THEN
		RAISE EXCEPTION 'Current translation hashes do not match';
	END IF;
END $$;
COMMIT;
