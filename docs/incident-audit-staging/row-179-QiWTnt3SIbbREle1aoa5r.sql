-- STAGED ONLY: Root-reconciled row 179 correction; not executed against production.
-- Verdict: retain two point-in-time reports of VTV portal unavailability; attack method and attribution unverified.
-- All three stored sources and the exact X attachment were individually inspected.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='QiWTnt3SIbbREle1aoa5r')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>1
	THEN RAISE EXCEPTION 'Staged row 179 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='QiWTnt3SIbbREle1aoa5r'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='QiWTnt3SIbbREle1aoa5r')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='QiWTnt3SIbbREle1aoa5r')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='QiWTnt3SIbbREle1aoa5r')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='QiWTnt3SIbbREle1aoa5r')
		OR (record_id LIKE 'QiWTnt3SIbbREle1aoa5r:%' AND record_type<>'incident_victim'))<>29
	THEN RAISE EXCEPTION 'Staged row 179 expected 29 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='QiWTnt3SIbbREle1aoa5r'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='QiWTnt3SIbbREle1aoa5r')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='QiWTnt3SIbbREle1aoa5r')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='QiWTnt3SIbbREle1aoa5r')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='QiWTnt3SIbbREle1aoa5r')
	OR (record_id LIKE 'QiWTnt3SIbbREle1aoa5r:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='Reportes puntuales de indisponibilidad de vtv.gob.ve; causa y atribución no verificadas',
	description='El 1 de agosto de 2024 por la noche, @AnonymousVene10 preguntó a @VTVcanal8 si tenía problemas con su página y adjuntó una captura propia donde www.vtv.gob.ve mostraba ERR_CONNECTION_CLOSED. El 9 de agosto, Noticia y Punto informó que usuarios reportaron el portal caído durante la noche del 8 y atribuyó a un grupo denominado «Anonymous Hackers» un reclamo de bloqueo, sin enlazar la fuente exacta ni aportar medición técnica. El Estímulo documentó la campaña general, pero no nombró VTV. Se conserva una indisponibilidad puntual reportada; no se confirmó duración, DDoS, causalidad, acceso, modificación o datos afectados.',
	updated_at=transaction_timestamp()
WHERE id='QiWTnt3SIbbREle1aoa5r';

UPDATE incident_evidence_sources SET
	title='@AnonymousVene10 preguntó por problemas en VTV y mostró una captura ERR_CONNECTION_CLOSED',
	publisher_name='ANONYMOUS VENEZUELA / @AnonymousVene10', published_at=DATE '2024-08-01',
	published_at_raw='Snowflake 2024-08-02T01:35:26.244Z; visible 9:35 PM on 1 Aug 2024 VET',
	accessed_at=transaction_timestamp(), accessed_at_raw='Exact official X embed visibly rendered in T3; account, full text, local date/time and sole attached error screenshot inspected',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["el post visible pregunta a @VTVcanal8 si tiene problemas con su página", "la captura controlada por el reclamante muestra www.vtv.gob.ve con ERR_CONNECTION_CLOSED", "el texto no afirma explícitamente haber causado la condición, no dice DDoS y no demuestra duración o impacto"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact official embed 1819185204533067956 visibly rendered in T3"},{"identity":"ANONYMOUS VENEZUELA / @AnonymousVene10; 1 Aug 21:35 VET"},{"media":"single attached browser-error screenshot visibly inspected; www.vtv.gob.ve closed connection"},{"browser":"official rendered card used; no HTTP status or mirror accepted as proof"}]$j$::jsonb,
	uncertainty_explanation='La captura no tiene cadena de custodia ni medición independiente y el texto es una pregunta o insinuación, no una reivindicación explícita de ataque.',
	relevance_explanation='Retener como observación/reclamo primario específico del objetivo el 1 de agosto, con confianza baja y sin causalidad.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='yyqIlLcqlRJ_boEYmH6ao';

UPDATE incident_evidence_sources SET
	title='El Estímulo documentó una campaña de 325 sitios sin nombrar VTV', publisher_name='El Estímulo',
	published_at=DATE '2024-08-02', published_at_raw='Metadata 2024-08-02T05:29:18-04:00',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página completa y extracción Firecrawl existente de 8514 caracteres inspeccionadas; VTV no aparece en el texto ni en la lista verificable',
	source_category='media_report', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["el artículo documenta una campaña general atribuida a Anonymous/Cyber Hunters y una lista de portales", "el artículo no nombra VTV ni vtv.gob.ve y no corrobora esta indisponibilidad"]$j$::jsonb,
	traceability=$j$[{"inspection":"full exact article and existing 8514-character authenticated extraction inspected"},{"identity":"El Estímulo; 2024-08-02T05:29:18-04:00"},{"target_limit":"no VTV or Venezolana de Televisión occurrence"},{"lineage":"campaign context reused across many target records"}]$j$::jsonb,
	uncertainty_explanation='Una campaña amplia no permite inferir que cada entidad no listada haya sido afectada.',
	relevance_explanation='Conservar sólo como contexto general; no contar como corroboración VTV.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='tIMdQE7ihphJjLt_GIsZe';

UPDATE incident_evidence_sources SET
	title='Noticia y Punto reportó vtv.gob.ve caído la noche del 8 de agosto', publisher_name='Noticia y Punto / texto acreditado a Noticia al Día',
	published_at=DATE '2024-08-09', published_at_raw='Metadata 2024-08-09T13:02:54Z; article says night of Thursday 8 August',
	accessed_at=transaction_timestamp(), accessed_at_raw='Exact page fully rendered in T3; complete text and generic VTV hero inspected; authenticated Firecrawl 200/cache miss/10307 characters/one credit',
	source_category='media_report', evidence_purpose='primary', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["el artículo dice que usuarios reportaron vtv.gob.ve caído la noche del 8 de agosto y también vía VPN", "atribuye un reclamo de bloqueo a un grupo llamado Anonymous Hackers sin enlazar cuenta o estado exactos", "no aporta medición, duración, método, prueba causal, declaración VTV ni impacto interno"]$j$::jsonb,
	traceability=$j$[{"inspection":"full exact article visibly rendered plus authenticated extraction inspected"},{"identity":"Noticia y Punto; 9 August 2024; body ends with credit Noticia al Día"},{"firecrawl":"status 200, cache miss, 10307 characters, one credit"},{"media":"generic VTV branding hero, not incident evidence"}]$j$::jsonb,
	uncertainty_explanation='El reporte de usuarios respalda una observación pública, pero no ofrece fuentes nombradas, sondas, continuidad ni evidencia técnica o de atribución.',
	relevance_explanation='Fuente secundaria específica para la observación del 8 de agosto; no confirma ataque o autor.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='vtv_noticiaypunto_20240809';

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-09', attacker_claimed_at=DATE '2024-08-01',
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-01',
	best_estimated_incident_date_confidence='medium', updated_at=transaction_timestamp()
WHERE incident_id='QiWTnt3SIbbREle1aoa5r';

UPDATE incident_chronology_events SET
	sequence=1, occurred_at=DATE '2024-08-01', event_date_raw='Visible 9:35 PM 1 Aug VET; snowflake 2024-08-02T01:35:26.244Z',
	event_type='claim',
	description='@AnonymousVene10 preguntó a @VTVcanal8 si tenía problemas con su página y adjuntó una captura propia de ERR_CONNECTION_CLOSED para www.vtv.gob.ve. El texto no reivindica explícitamente causar la condición.',
	updated_at=transaction_timestamp()
WHERE id='U5CiO0bdqyV2aL4bf5Crw';

INSERT INTO incident_chronology_events
(id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at)
VALUES
('audit-row179-vtv-report-20240808','QiWTnt3SIbbREle1aoa5r',2,DATE '2024-08-08','Noticia y Punto article published 9 Aug says night of Thursday 8 Aug','publication',
'Noticia y Punto informó que usuarios reportaron vtv.gob.ve caído, incluso mediante VPN, y reprodujo una atribución vaga a «Anonymous Hackers» sin fuente exacta o prueba técnica.',transaction_timestamp(),transaction_timestamp());

UPDATE incident_attackers SET
	aliases=$j$["@AnonymousVene10","Anonymous Hackers"]$j$::jsonb,
	incident_role='suspected_actor',
	observed_summary='@AnonymousVene10 publicó una insinuación y captura de error el 1 de agosto; Noticia y Punto atribuyó después un reclamo no enlazado a «Anonymous Hackers». No se autenticó pertenencia, ejecución, método o relación causal.',
	attribution_confidence='low', attribution_basis='media_report', claim_source_id='vtv_noticiaypunto_20240809', updated_at=transaction_timestamp()
WHERE incident_id='QiWTnt3SIbbREle1aoa5r' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='availability', subcategory='website_outage_report', is_primary=true, confidence_level='medium',
	rationale='Una captura específica del objetivo y un reporte posterior describen indisponibilidad puntual del portal. No establecen causa, continuidad, método o ciberataque confirmado.',
	source_id='vtv_noticiaypunto_20240809', updated_at=transaction_timestamp()
WHERE id='04360ca7-5373-46df-b2d3-d0f0671e9b65';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='Ninguna fuente aporta volumen, protocolo, botnet, vulnerabilidad, acceso, registro o mitigación. Un error de conexión y un reporte de caída no identifican DDoS ni otro vector.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='64c0d788-a7a7-4bed-89e4-502927c2ee59';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["sitio web público vtv.gob.ve"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='Dos fuentes separadas muestran o reportan indisponibilidad puntual del portal público el 1 y 8 de agosto. No se conocen continuidad, duración, recuperación, funciones de transmisión, usuarios, sistemas internos, datos o costo afectados.',
	service_disrupted=true, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=true,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=true, money_impacted=NULL,
	service_availability_impacted=true, updated_at=transaction_timestamp()
WHERE incident_id='QiWTnt3SIbbREle1aoa5r';

UPDATE incident_severity_assessments SET
	severity_level='low', functional_impact='degraded_non_critical', information_impact='unknown', recoverability='unknown',
	affected_scope='single_system', critical_service_impact='none', public_confidence_impact='limited',
	rationale='La evidencia se limita al portal público y a observaciones puntuales. No se documentaron duración, transmisión afectada, acceso, datos o daño persistente.',
	confidence_level='medium', updated_at=transaction_timestamp()
WHERE incident_id='QiWTnt3SIbbREle1aoa5r';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://noticiaypunto.net/reportan-caida-de-la-pagina-web-de-vtv/',
	missing_evidence_items=$j$["declaración oficial de VTV", "medición independiente y duración de ambas observaciones", "hora de recuperación y continuidad", "evidencia técnica del mecanismo o causalidad", "fuente exacta del reclamo Anonymous citado el 8 de agosto", "impacto en transmisión, usuarios o sistemas internos"]$j$::jsonb,
	conflicting_evidence_items=$j$["El post exacto es del 1 de agosto VET, no del 8, y formula una pregunta en vez de una reivindicación explícita", "El Estímulo no nombra VTV y sólo aporta contexto de campaña", "Noticia y Punto atribuye un reclamo sin enlazar la cuenta o estado exactos"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió independientemente las tres fuentes.", "Root corrigió la limitación del owner: el embed oficial 1819185204533067956 sí renderizó cuenta, texto, fecha y adjunto en T3. La imagen muestra www.vtv.gob.ve/ERR_CONNECTION_CLOSED.", "Noticia y Punto: página exacta completamente visible y extracción Firecrawl nueva 200/cache miss/10307 caracteres/un crédito; hero genérico no es evidencia.", "El Estímulo: extracción completa existente reutilizada y confirma cero menciones VTV.", "La fila VTV Binary Guardians de 2017 es distinta; no existe duplicado de 2024.", "No se elimina el incidente: existe evidencia específica del objetivo para observaciones puntuales, aunque causa y atribución no estén verificadas."]$j$::jsonb,
	review_recommendation='retain_two_point_in_time_public_portal_outage_reports; attack method and Anonymous causality unconfirmed; no deletion',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='QiWTnt3SIbbREle1aoa5r';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='QiWTnt3SIbbREle1aoa5r')<>2
	THEN RAISE EXCEPTION 'Staged row 179 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='QiWTnt3SIbbREle1aoa5r' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='QiWTnt3SIbbREle1aoa5r') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='QiWTnt3SIbbREle1aoa5r') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='QiWTnt3SIbbREle1aoa5r') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='QiWTnt3SIbbREle1aoa5r') OR (record_id LIKE 'QiWTnt3SIbbREle1aoa5r:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 179 expected zero changed translations'; END IF;
END $$;

COMMIT;
