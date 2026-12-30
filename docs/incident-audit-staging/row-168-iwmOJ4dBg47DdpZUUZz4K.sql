-- STAGED ONLY: Root-reconciled row 168 correction; not executed against production.
-- One incident only: iwmOJ4dBg47DdpZUUZz4K / ledger row 168.
-- Verdict: retain as an unverified actor claim with a materially mismatched screenshot domain.
-- The exact X post and its sole original image were visibly inspected; HTTP status was not proof.
-- No Firecrawl request was spent because the sole stored source is X and required real-browser inspection.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
	THEN RAISE EXCEPTION 'Staged row 168 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='iwmOJ4dBg47DdpZUUZz4K'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
		OR (record_id LIKE 'iwmOJ4dBg47DdpZUUZz4K:%' AND record_type<>'incident_victim'))<>24
	THEN RAISE EXCEPTION 'Staged row 168 expected 24 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='iwmOJ4dBg47DdpZUUZz4K'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
	OR (record_id LIKE 'iwmOJ4dBg47DdpZUUZz4K:%' AND record_type<>'incident_victim');

UPDATE incidents
SET title='@AnonymousVene10 insinuó problemas con teleSUR y adjuntó un error para telesurtv.gob.net; ataque no confirmado',
	description='El 4 de agosto de 2024, @AnonymousVene10 etiquetó a @teleSURtv, dijo que lamentaba que tuviera problemas con su página y atribuyó esos problemas a su apoyo político. La única imagen adjunta muestra un error de Safari para telesurtv.gob.net, dominio distinto del sitio oficial telesurtv.net. El post no afirma DDoS, no identifica el dominio oficial como caído y no aporta telemetría, duración, acceso ni impacto. No se encontró confirmación oficial o independiente de un ciberincidente de teleSUR asociado con este reclamo.',
	updated_at=transaction_timestamp()
WHERE id='iwmOJ4dBg47DdpZUUZz4K';

UPDATE incident_evidence_sources
SET title='@AnonymousVene10 insinuó problemas con la página de @teleSURtv y adjuntó un error para telesurtv.gob.net',
	publisher_name='ANONYMOUS VENEZUELA / @AnonymousVene10',
	published_at=DATE '2024-08-04',
	published_at_raw='Exact X snowflake 2024-08-05T02:11:14.792Z; visible post time 10:11 PM on 4 Aug 2024 (VET)',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Exact platform.twitter.com embed visibly rendered in the shared T3 Chromium browser; account, full text, date and sole original image inspected; HTTP status was never used as proof',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["the visible @AnonymousVene10 post tags @teleSURtv and insinuates that it was having page problems", "the visible post attributes those alleged problems rhetorically to teleSUR support for Nicolás Maduro", "the sole original attachment visibly shows a Safari DNS/server-not-found error for telesurtv.gob.net, not the official telesurtv.net domain", "the post does not mention DDoS, compromise, access, duration, data exposure or a confirmed outage of teleSUR's official domain"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact status 1820281379793301593 rendered through the official X/Twitter embed in the T3 browser; account, text and time visible"},{"account":"ANONYMOUS VENEZUELA / @AnonymousVene10; self-presented actor account"},{"media":"one original JPEG downloaded and visibly inspected: 1242x1545, SHA-256 b139547622b02ee9a4a98c925f4dd39a9d80d5db0466f084a64a69211ab8fefd"},{"domain_conflict":"attachment shows telesurtv.gob.net, whereas the registry victim domain is telesurtv.net"},{"firecrawl":"not used; X required visible browser inspection and the exact post rendered successfully"}]$j$::jsonb,
	uncertainty_explanation='The post proves only that the account made this insinuation. The attachment concerns a different domain and does not establish the condition of telesurtv.net. No DDoS wording, telemetry, causal evidence, official response, duration, access or data impact was found.',
	relevance_explanation='Retain as exact primary provenance for the public claim while explicitly separating it from proof of an incident affecting teleSUR.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='lsi0tt9hG-OSUp3tBTZgj';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2024-08-04', attacker_claimed_at=DATE '2024-08-04',
	ransom_deadline=NULL, official_statement_date=NULL, primary_timeline_date=DATE '2024-08-04',
	best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K';

UPDATE incident_chronology_events
SET sequence=1, occurred_at=DATE '2024-08-04',
	event_date_raw='Exact X snowflake 2024-08-05T02:11:14.792Z, corresponding to 2024-08-04 22:11:14.792 VET',
	event_type='claim',
	description='@AnonymousVene10 etiquetó a @teleSURtv e insinuó problemas con su página. La imagen adjunta muestra un error para telesurtv.gob.net, no para el dominio oficial telesurtv.net; no demuestra DDoS, caída del sitio oficial ni causalidad.',
	updated_at=transaction_timestamp()
WHERE id='00umbJ2QremdHVgkEk0XP';

UPDATE incident_attackers
SET aliases=$j$["Anonymous Venezuela","@AnonymousVene10"]$j$::jsonb,
	incident_role='claimed_actor',
	observed_summary='La cuenta @AnonymousVene10 publicó la insinuación y la imagen del dominio discordante. La relación conserva la atribución únicamente como reclamo del actor; no demuestra identidad colectiva, ejecución, DDoS, acceso ni causalidad.',
	observed_malware_type=NULL, observed_malware_family=NULL, observed_variant=NULL,
	attribution_confidence='low', attribution_basis='actor_claim', claim_source_id='lsi0tt9hG-OSUp3tBTZgj',
	updated_at=transaction_timestamp()
WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications
SET category='undetermined', subcategory='unverified_actor_claim', is_primary=true, confidence_level='low',
	rationale='El X exacto documenta una insinuación dirigida a teleSUR, pero el único adjunto muestra un error para telesurtv.gob.net y no para el dominio oficial. No se establecieron DDoS, intrusión, indisponibilidad del objetivo ni otro incidente técnico.',
	source_id='lsi0tt9hG-OSUp3tBTZgj', updated_at=transaction_timestamp()
WHERE id='b0cb3fd6-04f1-46cb-8b6d-99c538a2691c';

UPDATE incident_vectors
SET vector='unknown',
	vector_detail='El post no describe un método. La captura de un error de resolución para un dominio discordante no permite inferir DDoS, explotación, acceso ni causalidad.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='d149d316-998a-45c9-b3ac-9a5fe42345cd';

UPDATE incident_impacts
SET exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["captura aportada por el actor de telesurtv.gob.net, dominio distinto del sitio oficial"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='No se verificó impacto sobre teleSUR. El único adjunto muestra un error para telesurtv.gob.net, no para telesurtv.net. No se documentaron interrupción del sitio oficial, duración, funciones afectadas, acceso, datos, personas o costo. service_disrupted=false permanece por la restricción no nula del esquema y no constituye una medición de disponibilidad.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K';

UPDATE incident_severity_assessments
SET severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='No se confirmó un incidente en el dominio oficial de teleSUR. La única evidencia es una insinuación y una captura de un dominio distinto, sin método, duración, alcance o impacto verificable.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K';

UPDATE incident_verifications
SET has_official_statement=false,
	strongest_source_url='https://x.com/AnonymousVene10/status/1820281379793301593',
	missing_evidence_items=$j$["observación contemporánea independiente de telesurtv.net", "declaración oficial de teleSUR o respuesta de su equipo técnico", "telemetría que identifique método, duración y causalidad", "evidencia que relacione telesurtv.gob.net con la infraestructura oficial de teleSUR", "evidencia de intrusión, alteración, acceso o datos afectados"]$j$::jsonb,
	conflicting_evidence_items=$j$["El texto visible insinúa problemas con la página de @teleSURtv, pero no menciona DDoS ni el dominio oficial", "La única imagen muestra telesurtv.gob.net, distinto del dominio oficial registrado telesurtv.net", "El propietario individual no pudo renderizar X y propuso basarse en metadatos; Root renderizó el estado exacto y rechazó esa limitación material"]$j$::jsonb,
	analyst_notes=$j$["El propietario individual exacto gpt-5.6-luna/xhigh/Fast revisó exclusivamente este incidente y su única fuente; Root reabrió el grafo y resolvió de forma independiente la limitación de X.", "X browser: el embed oficial del estado 1820281379793301593 mostró ANONYMOUS VENEZUELA / @AnonymousVene10, texto completo y hora 10:11 PM del 4 Aug 2024; HTTP no fue prueba.", "Media: el JPEG original 1242x1545 fue descargado e inspeccionado visualmente; SHA-256 b139547622b02ee9a4a98c925f4dd39a9d80d5db0466f084a64a69211ab8fefd. Muestra telesurtv.gob.net, no telesurtv.net.", "Veredicto de fuente: conservar para probar la existencia y redacción del reclamo; no soporta DDoS, caída del dominio oficial, acceso, duración ni impacto.", "Firecrawl no se gastó en esta fila porque la única fuente es X y la inspección visual exacta funcionó; la API sí se usó económicamente para las páginas del mismo lote.", "El escaneo de 360 filas encontró un evento de desfiguración teleSUR de 2023 y un reporte público distinto de 30 July 2024; ninguno duplica este reclamo del 4 Aug.", "Eliminación-candidatura: no por ahora; se conserva la trazabilidad primaria exacta con advertencia de dominio discordante. No se elimina incidente ni fuente sin autorización explícita."]$j$::jsonb,
	review_recommendation='retain_as_unverified_actor_claim_with_wrong-domain_attachment; remove DDoS and confirmed-outage language',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of the sole Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')<>1
	THEN RAISE EXCEPTION 'Staged row 168 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='iwmOJ4dBg47DdpZUUZz4K'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='iwmOJ4dBg47DdpZUUZz4K')
		OR (record_id LIKE 'iwmOJ4dBg47DdpZUUZz4K:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 168 expected zero changed incident-local translations'; END IF;
END $$;

COMMIT;
