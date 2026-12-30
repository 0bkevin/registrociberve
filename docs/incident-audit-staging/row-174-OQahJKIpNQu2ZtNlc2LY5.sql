-- STAGED ONLY: Root-reconciled row 174 correction; not executed against production.
-- Verdict: retain a same-day public-site anomaly and a separate unrecoverable actor claim.
-- The sole stored X source and the discovered Wayback capture were individually inspected.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='OQahJKIpNQu2ZtNlc2LY5')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>1
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>1
	THEN RAISE EXCEPTION 'Staged row 174 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='OQahJKIpNQu2ZtNlc2LY5'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
		OR (record_id LIKE 'OQahJKIpNQu2ZtNlc2LY5:%' AND record_type<>'incident_victim'))<>23
	THEN RAISE EXCEPTION 'Staged row 174 expected 23 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='OQahJKIpNQu2ZtNlc2LY5'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
	OR (record_id LIKE 'OQahJKIpNQu2ZtNlc2LY5:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='www.mpppst.gob.ve mostró una página predeterminada de Apache; reclamo de @AnonGTReloaded no verificable',
	description='El 5 de agosto de 2024 a las 22:08:03 UTC, una captura de Internet Archive de www.mpppst.gob.ve mostró «Apache2 Debian Default Page: It works» en lugar del portal del MPPPST. El registro conserva además un permalink de @AnonGTReloaded asociado a un reclamo contra el dominio, pero la tarjeta X exacta muestra «Not found» y no permite recuperar texto, fecha visible ni medios. La captura demuestra un estado anómalo del servicio web en ese instante; no demuestra DDoS, intrusión, autoría, duración, recuperación, afectación interna ni compromiso de datos.',
	updated_at=transaction_timestamp()
WHERE id='OQahJKIpNQu2ZtNlc2LY5';

UPDATE incident_evidence_sources SET display_order=display_order+10 WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5';

UPDATE incident_evidence_sources SET
	display_order=2,
	title='Enlace de @AnonGTReloaded asociado al reclamo contra MPPPST — estado no encontrado',
	publisher_name='@AnonGTReloaded / X', published_at=DATE '2024-08-05',
	published_at_raw='Fecha derivada del identificador/permalink y metadatos históricos; no visible actualmente',
	accessed_at=transaction_timestamp(), accessed_at_raw='El estado exacto y su embed oficial se abrieron en el navegador T3; el embed mostró Not found y no expuso cuenta, texto, fecha ni medios',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims='[]'::jsonb,
	traceability=$j$[{"inspection":"exact official X embed 1820450297321283716 visibly rendered Not found"},{"account":"permalink names @AnonGTReloaded; current content did not render"},{"archive":"no exact archived post or stored local screenshot was recoverable"},{"browser":"real rendered browser used; HTTP status was not accepted as proof"}]$j$::jsonb,
	uncertainty_explanation='El contenido exacto, el objetivo mencionado, la fecha visible y cualquier medio no se recuperaron. El enlace no demuestra ataque, DDoS, indisponibilidad o autoría.',
	relevance_explanation='Conservar sólo como procedencia del reclamo; la observación independiente del estado del sitio proviene de Wayback.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='2tDA1kNaIFqsAEh_qg5sL';

INSERT INTO incident_evidence_sources
(id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language)
VALUES
('audit-row174-wayback-20240805','OQahJKIpNQu2ZtNlc2LY5',1,
'https://web.archive.org/web/20240805220803id_/http://www.mpppst.gob.ve/',
'Captura de www.mpppst.gob.ve mostró la página predeterminada de Apache2 Debian','Internet Archive / MPPPST',DATE '2024-08-05',
'Wayback capture timestamp 2024-08-05T22:08:03Z',transaction_timestamp(),
'Exact raw Wayback replay opened; HTTP 200, 10701-byte HTML and title/body Apache2 Debian Default Page: It works independently inspected',
'archive','corroborating','medium','Venezuela',
$j$["a las 22:08:03 UTC del 5 de agosto www.mpppst.gob.ve servía la página predeterminada de Apache2 Debian", "el contenido esperado del portal ministerial no aparecía en esa captura", "la captura no identifica causa, DDoS, intrusión, actor, duración, recuperación o impacto interno"]$j$::jsonb,
$j$[{"inspection":"exact id_ replay body and title inspected; response 200 and 10701 bytes"},{"identity":"Internet Archive capture of http://www.mpppst.gob.ve/ at 20240805220803"},{"quality":"primary archival observation of the public web surface at one instant"},{"limitation":"content anomaly is not technical attribution or continuity monitoring"}]$j$::jsonb,
'Una única captura demuestra el contenido servido en ese instante, no la causa, el inicio, la duración o la recuperación. Una página predeterminada también puede deberse a configuración o mantenimiento.',
'Fuente más sólida para el estado público anómalo; mantener separada del reclamo inaccesible de X.',
transaction_timestamp(),transaction_timestamp(),NULL,'en');

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-05', attacker_claimed_at=DATE '2024-08-05',
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-05',
	best_estimated_incident_date_confidence='medium', updated_at=transaction_timestamp()
WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5';

UPDATE incident_chronology_events SET
	sequence=2, occurred_at=DATE '2024-08-05', event_date_raw='Fecha derivada del permalink; contenido exacto actualmente no recuperable',
	event_type='claim',
	description='El registro conservó un permalink de @AnonGTReloaded asociado a un reclamo contra mpppst.gob.ve. La tarjeta exacta muestra Not found; no se recuperaron texto, medios ni prueba de DDoS o causalidad.',
	updated_at=transaction_timestamp()
WHERE id='c8cnFOfznsHZlIbnze0dQ';

INSERT INTO incident_chronology_events
(id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at)
VALUES
('audit-row174-wayback-observation','OQahJKIpNQu2ZtNlc2LY5',1,DATE '2024-08-05','Wayback capture 2024-08-05T22:08:03Z','discovery',
'Una captura de www.mpppst.gob.ve mostró la página predeterminada de Apache2 Debian en lugar del portal esperado. Es una observación puntual del servicio web, sin causa establecida.',transaction_timestamp(),transaction_timestamp());

UPDATE incident_attackers SET
	aliases=$j$["@AnonGTReloaded","Anonymous Guatemala"]$j$::jsonb,
	incident_role='claimed_actor',
	observed_summary='El permalink preservado se atribuye a @AnonGTReloaded, pero el estado no es recuperable. No se autenticaron la identidad, la representación de Anonymous, el contenido del reclamo, el método ni la relación causal con la anomalía archivada.',
	attribution_confidence='low', attribution_basis='actor_claim', claim_source_id='2tDA1kNaIFqsAEh_qg5sL', updated_at=transaction_timestamp()
WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='availability', subcategory='public_website_content_anomaly', is_primary=true, confidence_level='medium',
	rationale='Wayback observó que el host público servía una página predeterminada de Apache en lugar del portal. Esto confirma una anomalía puntual del servicio, pero no su causa, continuidad ni un ciberataque.',
	source_id='audit-row174-wayback-20240805', updated_at=transaction_timestamp()
WHERE id='d98c89f2-e2cb-4bf1-ba93-ac8263aa0da5';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='La captura identifica sólo el estado del contenido público. No hay registros, volumen, protocolo, vulnerabilidad, método de acceso o mitigación que permitan atribuir DDoS u otro vector.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='6125e6fe-e5bd-4791-bd09-ba7fb6adb416';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["sitio web público www.mpppst.gob.ve"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='En una captura puntual, el portal esperado no estaba disponible y el host servía la página predeterminada de Apache. No se conocen duración, recuperación, causa, funciones laborales afectadas, sistemas internos, datos, personas o costo.',
	service_disrupted=true, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=true,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=true, money_impacted=NULL,
	service_availability_impacted=true, updated_at=transaction_timestamp()
WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5';

UPDATE incident_severity_assessments SET
	severity_level='low', functional_impact='degraded_non_critical', information_impact='unknown', recoverability='unknown',
	affected_scope='single_system', critical_service_impact='unknown', public_confidence_impact='limited',
	rationale='Sólo se observó una anomalía puntual del portal público; no se establecieron continuidad, funciones esenciales afectadas, causa, intrusión, datos o daño persistente.',
	confidence_level='medium', updated_at=transaction_timestamp()
WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://web.archive.org/web/20240805220803id_/http://www.mpppst.gob.ve/',
	missing_evidence_items=$j$["declaración oficial específica del MPPPST", "medición continua, inicio, duración y recuperación", "evidencia técnica del mecanismo o causalidad", "contenido preservado del estado X exacto", "registros de acceso o afectación interna", "evidencia de datos, personas o funciones laborales afectadas"]$j$::jsonb,
	conflicting_evidence_items=$j$["La descripción anterior decía que check-host confirmaba indisponibilidad, pero ese artefacto no está almacenado", "El X exacto muestra Not found y no permite verificar objetivo, texto o DDoS", "Wayback obtuvo HTTP 200 con una página predeterminada: confirma contenido anómalo, no una caída de red ni ataque"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió independientemente el X y la captura Wayback.", "X browser: el embed oficial exacto 1820450297321283716 mostró Not found; el estado HTTP no se utilizó como prueba.", "Wayback: Root abrió el replay id_ exacto, inspeccionó el HTML/título Apache2 Debian Default Page: It works, HTTP 200 y 10701 bytes.", "La declaración oficial sobre INPSASEL corresponde a otra víctima/subdominio y no se adjunta a esta fila.", "No hay otra fila MPPPST directa; la fila INPSASEL del 30–31 de julio es distinta.", "El registro deja de ser candidato primario de eliminación porque existe una observación archivada específica del objetivo; ningún incidente o fuente fue eliminado."]$j$::jsonb,
	review_recommendation='retain_point_in_time_public_site_anomaly_and_separate_unrecoverable_claim; DDoS and causality unconfirmed; no deletion',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')<>2
	THEN RAISE EXCEPTION 'Staged row 174 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='OQahJKIpNQu2ZtNlc2LY5'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='OQahJKIpNQu2ZtNlc2LY5')
		OR (record_id LIKE 'OQahJKIpNQu2ZtNlc2LY5:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 174 expected zero changed translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.incident_id='OQahJKIpNQu2ZtNlc2LY5' AND c.source_id IS NOT NULL AND e.id IS NULL)
	THEN RAISE EXCEPTION 'Staged row 174 dangling classification source'; END IF;
END $$;

COMMIT;
