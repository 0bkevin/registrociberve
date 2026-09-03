-- STAGED ONLY: Root-reconciled row 177 correction; not executed against production.
-- Verdict: retain an official CANTV-targeted allegation plus independent unnamed-telco DDoS context.
-- Anonymous attribution and CANTV-specific outage/impact are not supported.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='jij-WkePpLZNm6fcbuDmE')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>1
	THEN RAISE EXCEPTION 'Staged row 177 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='jij-WkePpLZNm6fcbuDmE'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='jij-WkePpLZNm6fcbuDmE')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='jij-WkePpLZNm6fcbuDmE')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='jij-WkePpLZNm6fcbuDmE')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='jij-WkePpLZNm6fcbuDmE')
		OR (record_id LIKE 'jij-WkePpLZNm6fcbuDmE:%' AND record_type<>'incident_victim'))<>19
	THEN RAISE EXCEPTION 'Staged row 177 expected 19 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='jij-WkePpLZNm6fcbuDmE'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='jij-WkePpLZNm6fcbuDmE')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='jij-WkePpLZNm6fcbuDmE')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='jij-WkePpLZNm6fcbuDmE')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='jij-WkePpLZNm6fcbuDmE')
	OR (record_id LIKE 'jij-WkePpLZNm6fcbuDmE:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='Fuentes oficiales reportaron ataques cibernéticos contra CANTV tras las elecciones de 2024',
	description='El 12 de agosto de 2024, la ministra Gabriela Jiménez nombró a CANTV entre instituciones atacadas desde el 28 de julio y describió secuestro o falsificación de direcciones IP de CANTV durante el fin de semana del 9 al 11 de agosto. Dos publicaciones cubanas posteriores repitieron esas afirmaciones y añadieron un supuesto incidente de denegación de servicio con tráfico cinco veces superior a la capacidad habitual. NETSCOUT observó el 29 de julio un fuerte aumento de DDoS de reflexión/amplificación contra un proveedor venezolano de telecomunicaciones no identificado. No se confirmó públicamente que ese proveedor fuera CANTV, una interrupción específica, duración, acceso interno, datos afectados ni autoría de Anonymous.',
	updated_at=transaction_timestamp()
WHERE id='jij-WkePpLZNm6fcbuDmE';

UPDATE incident_evidence_sources SET display_order=display_order+10 WHERE incident_id='jij-WkePpLZNm6fcbuDmE';

UPDATE incident_evidence_sources SET
	display_order=3, title='CubaSí entrevistó a un especialista cubano sobre afirmaciones oficiales de ataques a CANTV',
	publisher_name='Omar Pérez Salomón / CubaSí', published_at=DATE '2024-08-21', published_at_raw='Visible publication date 21 August 2024; translation staff credited',
	accessed_at=transaction_timestamp(), accessed_at_raw='Exact English page fully rendered in T3 and complete text inspected; authenticated Firecrawl attempt returned only a 59-character 403 page and spent one credit',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["the interview names CANTV among institutions said to have faced cyberattacks", "it repeats a reported denial-of-service incident against CANTV and alleged IP-block hijacking", "its Anonymous reference is explicitly a separate 2011 event and does not attribute the 2024 CANTV allegations"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact live English article fully rendered in T3; relevant CANTV and historical Anonymous passages read"},{"identity":"Omar Pérez Salomón / CubaSí; 21 August 2024; translated by CubaSí staff"},{"lineage":"interview repeats Venezuelan official claims and is not independent technical telemetry"},{"firecrawl":"authenticated request returned source status 403, cache miss, 59 characters, one credit; no claims taken from that response"}]$j$::jsonb,
	uncertainty_explanation='El artículo no presenta medición propia, fecha exacta del supuesto incidente CANTV, duración o atribución técnica.',
	relevance_explanation='Retener como reproducción secundaria de afirmaciones oficiales específicas de CANTV; no como corroboración independiente ni fuente de atribución a Anonymous.',
	archived_url=NULL, language='en', updated_at=transaction_timestamp()
WHERE id='-Zr_H-LY3DXB2HdZG66bH';

UPDATE incident_evidence_sources SET
	display_order=4, title='PCC reprodujo en español la entrevista sobre afirmaciones oficiales de ataques a CANTV',
	publisher_name='Omar Pérez Salomón / Partido Comunista de Cuba, reproducción de CubaSí', published_at=DATE '2024-08-19',
	published_at_raw='Visible/stored publication date 19 August 2024',
	accessed_at=transaction_timestamp(), accessed_at_raw='Exact page attempted in T3 and refused connection; authenticated Firecrawl returned HTTP 200, cache miss, 8847 characters and the full relevant passages; one credit',
	source_category='media_report', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["la reproducción nombra CANTV entre instituciones supuestamente atacadas", "repite un supuesto DDoS con tráfico cinco veces mayor y secuestro de bloques IP de CANTV", "la única mención de Anonymous corresponde a 2011 y no atribuye el episodio de 2024"]$j$::jsonb,
	traceability=$j$[{"inspection":"full 8847-character authenticated Firecrawl extraction inspected after T3 connection refusal"},{"identity":"Omar Pérez Salomón / PCC; Spanish reproduction of CubaSí interview; 19 August 2024"},{"firecrawl":"status 200, cache miss, one credit"},{"independence":"same interview/article family as CubaSí; do not double-count"}]$j$::jsonb,
	uncertainty_explanation='Es una reproducción dependiente y no aporta evidencia técnica, cronología o atribución propias.',
	relevance_explanation='Conservar como versión española/procedencia secundaria; no contar como fuente independiente.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='0AZMzv_M-xW_Wua_o5iVl';

INSERT INTO incident_evidence_sources
(id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language)
VALUES
('audit-row177-vtv-x93xrly','jij-WkePpLZNm6fcbuDmE',1,'https://www.dailymotion.com/video/x93xrly',
'Gabriela Jiménez nombró a CANTV y describió secuestro de sus direcciones IP','Venezolana de Televisión (VTV)',DATE '2024-08-12',
'Dailymotion API created_time 2024-08-12T23:10:47Z; statement around 01:43:28–01:45:23',transaction_timestamp(),
'Official Dailymotion API metadata and autogenerated Spanish subtitle inspected; CANTV, route/IP hijacking, redirection and server-collapse passages verified in the 8976-second recording',
'official_statement','primary','high','Venezuela',
$j$["la ministra nombró a CANTV entre instituciones atacadas desde el 28 de julio", "describió secuestro o falsificación de IP de CANTV, redirección a portales distintos y colapso conjunto de servidores durante el fin de semana previo", "la declaración no atribuye el episodio CANTV a Anonymous ni aporta telemetría pública específica"]$j$::jsonb,
$j$[{"inspection":"official video metadata plus exact Spanish subtitle cues 01:43:28–01:45:23 inspected"},{"identity":"Venezolana de Televisión verified platform partner; video x93xrly; created 2024-08-12T23:10:47Z"},{"media":"8976-second official recording; autogenerated subtitle enabled"},{"quality":"primary government statement, not independent forensic validation"}]$j$::jsonb,
'La declaración oficial es una alegación primaria de la autoridad; no publica direcciones afectadas, registros, duración, mitigación o validación independiente.',
'Fuente más fuerte para lo que el gobierno afirmó específicamente sobre CANTV; no demuestra atribución o impacto medido.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row177-netscout-20240731','jij-WkePpLZNm6fcbuDmE',2,'https://www.netscout.com/blog/asert/venezuelas-election-seen-cyberspace',
'NETSCOUT observó DDoS contra un proveedor venezolano de telecomunicaciones no identificado','NETSCOUT ASERT / Max Resing',DATE '2024-07-31',
'Article dated 31 July 2024; observations concern 29 July',transaction_timestamp(),
'Full exact technical article and existing authenticated Firecrawl extraction inspected; figures and target limitation read',
'security_research','context','high','Venezuela',
$j$["NETSCOUT observed a tenfold DDoS-count increase on 29 July and a 109-Gbps/16-percent ingress increase", "90 percent used DNS reflection/amplification and nearly every observed attack targeted one unnamed telecommunications provider", "NETSCOUT does not name CANTV or identify an actor"]$j$::jsonb,
$j$[{"inspection":"full 10711-character exact technical extraction and target passages inspected"},{"identity":"NETSCOUT ASERT / Max Resing; 31 July 2024"},{"quality":"independent primary network telemetry for regional context"},{"target_limit":"unnamed telco; mapping it to CANTV would be inference and is not made"}]$j$::jsonb,
'La telemetría confirma una campaña DDoS regional contra una red de telecomunicaciones, pero no identifica a CANTV, no coincide necesariamente con el episodio del 9–11 de agosto y no establece autor.',
'Retener sólo como contexto técnico independiente y límite contra inferir que la telemetría valida el objetivo CANTV.',transaction_timestamp(),transaction_timestamp(),NULL,'en');

UPDATE incident_date_summaries SET
	probable_start_date=DATE '2024-07-28', publicly_reported_at=DATE '2024-08-12', attacker_claimed_at=NULL,
	official_statement_date=DATE '2024-08-12', primary_timeline_date=DATE '2024-07-28',
	best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='jij-WkePpLZNm6fcbuDmE';

UPDATE incident_chronology_events SET
	sequence=2, occurred_at=DATE '2024-08-12', event_date_raw='Official VTV recording created 2024-08-12T23:10:47Z; statement says since 28 July and refers to the preceding weekend',
	event_type='disclosure',
	description='La ministra Gabriela Jiménez nombró a CANTV entre instituciones atacadas y describió secuestro o falsificación de IP, redirección de usuarios y colapso de servidores. No atribuyó ese episodio a Anonymous ni publicó telemetría específica.',
	updated_at=transaction_timestamp()
WHERE id='Q6HCE1Us3KUgX3NoZfzzc';

INSERT INTO incident_chronology_events
(id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at)
VALUES
('audit-row177-netscout-observation','jij-WkePpLZNm6fcbuDmE',1,DATE '2024-07-29','NETSCOUT observation dated 29 July; article 31 July','discovery',
'NETSCOUT observó un aumento de DDoS contra un proveedor venezolano de telecomunicaciones no identificado. Es contexto técnico independiente y no confirma que la red fuera CANTV.',transaction_timestamp(),transaction_timestamp());

DELETE FROM incident_attackers
WHERE incident_id='jij-WkePpLZNm6fcbuDmE' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='availability', subcategory='reported_network_attack', is_primary=true, confidence_level='medium',
	rationale='Una declaración oficial específica describe secuestro/falsificación de IP de CANTV y colapso de servidores. La evidencia pública no permite aislar un único DDoS, confirmar disponibilidad o medir impacto; la telemetría independiente nombra sólo un proveedor no identificado.',
	source_id='audit-row177-vtv-x93xrly', updated_at=transaction_timestamp()
WHERE id='7f188e0b-5de5-4674-a788-6286976a2828';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='Las fuentes describen DDoS, amplificación DNS y secuestro o falsificación de IP en el contexto general, pero no permiten determinar un vector único y validado para el episodio CANTV.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='e57d5483-57c4-440a-8833-86a8f71df9d5';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["infraestructura o servicios de red CANTV alegados"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='La autoridad describió redirección y colapso de servidores, pero no se publicó una medición CANTV específica de interrupción, usuarios afectados, duración, recuperación, sistemas internos, datos o costo. service_disrupted=false indica falta de confirmación pública, no ausencia probada.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='jij-WkePpLZNm6fcbuDmE';

UPDATE incident_severity_assessments SET
	severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='potential', public_confidence_impact='unknown',
	rationale='CANTV es infraestructura crítica, pero las fuentes públicas no permiten medir interrupción, alcance, usuarios, duración, recuperación o daño específico.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='jij-WkePpLZNm6fcbuDmE';

UPDATE incident_verifications SET
	has_official_statement=true, strongest_source_url='https://www.dailymotion.com/video/x93xrly',
	missing_evidence_items=$j$["telemetría CANTV específica y direcciones/rutas afectadas", "hora de inicio, duración y recuperación", "impacto en usuarios y servicios", "registros de mitigación o respuesta de CANTV", "evidencia de acceso o datos", "atribución técnica o actor autenticado"]$j$::jsonb,
	conflicting_evidence_items=$j$["Las dos publicaciones cubanas dependen de las mismas afirmaciones oficiales y no son corroboración independiente", "NETSCOUT observó DDoS contra un proveedor de telecomunicaciones no identificado y no debe mapearse a CANTV por inferencia", "La única mención de Anonymous en las fuentes almacenadas corresponde a un episodio de 2011"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió las dos fuentes almacenadas y dos nuevas fuentes.", "CubaSí: página inglesa exacta completamente visible en T3; el intento Firecrawl con la nueva clave devolvió sólo 403/59 caracteres/un crédito.", "PCC: conexión T3 rechazada; extracción Firecrawl autenticada 200/cache miss/8847 caracteres/un crédito inspeccionada.", "VTV: metadata oficial y subtítulos exactos 01:43:28–01:45:23 del video x93xrly inspeccionados; la declaración nombra CANTV pero no Anonymous.", "NETSCOUT: extracción completa existente reutilizada; confirma DDoS contra telco no identificada, no CANTV.", "La relación incidente-Anonymous se elimina como atribución incorrecta; no se modifica el actor global ni se elimina incidente/fuente.", "Otros 18 registros CANTV tienen fechas, actores o alegaciones distintas; no hay duplicado exacto."]$j$::jsonb,
	review_recommendation='retain_official_CANTV_targeted_allegation_with_independent_unnamed_telco_context; Anonymous attribution and measured impact unconfirmed; no deletion',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='jij-WkePpLZNm6fcbuDmE';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>4
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>2
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='jij-WkePpLZNm6fcbuDmE')<>0
	THEN RAISE EXCEPTION 'Staged row 177 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='jij-WkePpLZNm6fcbuDmE' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='jij-WkePpLZNm6fcbuDmE') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='jij-WkePpLZNm6fcbuDmE') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='jij-WkePpLZNm6fcbuDmE') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='jij-WkePpLZNm6fcbuDmE') OR (record_id LIKE 'jij-WkePpLZNm6fcbuDmE:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 177 expected zero changed translations'; END IF;
END $$;

COMMIT;
