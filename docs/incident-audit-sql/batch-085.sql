BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='ldlp-sebin-db-destruction-claim-2020-03')<>1 OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03')<>2 OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03')<>1 THEN RAISE EXCEPTION 'Batch 85 row 86 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='ldlp-sebin-db-destruction-claim-2020-03' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03') OR record_id IN ((SELECT attacker_id FROM incident_attackers WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03'),(SELECT victim_id FROM incident_victims WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03')))<>30 THEN RAISE EXCEPTION 'Batch 85 row 86 expected 30 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='ldlp-sebin-db-destruction-claim-2020-03'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03');

UPDATE incident_evidence_sources SET display_order=3 WHERE id='audit-src-ldlp-sebin-db-destruction-claim-2020-03-2';
UPDATE incident_evidence_sources SET
	display_order=2,
	title='Grupo cibernético hackeó las bases de datos del Sebin y la Dgcim',
	publisher_name='Por la Calle del Medio',
	published_at=DATE '2020-10-10',
	published_at_raw='WordPress metadata and visible page: 10 October 2020, 11:06 local metadata time',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live page, WordPress JSON body, embedded exact-status permalink and page rendering inspected by Root on 2026-08-31 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["Reports that Los Libertadores de la Patria publicly claimed two actions against SEBIN and DGCIM", "quotes and embeds exact status 1306948784006594567, in which @LDLP2020 claimed it had destroyed a SEBIN database in March", "reports that no official response had been located"]'::jsonb,
	traceability='[{"inspection":"full 2,653-character live page and WordPress post 7279 rendered/read by Root","checked_at":"2026-08-31","page_screenshot_sha256":"42ef75b5d4c20363c971bbc324253c8ed5c0612d450a7206c1c755419fb66580"},{"embedded_x":"HTML preserves exact status 1306948784006594567 and its quoted text; the exact official card and four attachments were inspected separately"},{"date_correction":"stored 18 September date was the embedded claim date; the article itself was published 10 October 2020"}]'::jsonb,
	uncertainty_explanation='Secondary reporting that embeds the actor claim. It does not authenticate the screenshots, identify the accessed systems, prove database destruction or establish operational impact.',
	relevance_explanation='Preserves the exact permalink and media report surrounding the September actor claim.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='audit-src-ldlp-sebin-db-destruction-claim-2020-03-1';

UPDATE incident_evidence_sources SET
	display_order=3,
	title='Grupo cibernético se atribuye ataques a los sistemas informáticos del Sebin y la Dgcim',
	publisher_name='La Patilla',
	published_at=DATE '2020-10-10',
	published_at_raw='10 October 2020, 8:56 a.m. -04:00',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 4,577-character page rendered and read by Root in real Chromium on 2026-08-31 UTC; direct HTTP was Cloudflare-blocked',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["Reports that @LDLP2020 publicly attributed two actions against SEBIN and DGCIM to itself", "reports the 18 September assertion that a SEBIN database had been destroyed in March", "states that no official response had been found"]'::jsonb,
	traceability='[{"inspection":"full live page, visible date and complete incident passage rendered/read by Root","checked_at":"2026-08-31","page_screenshot_sha256":"9992bb29364198fd4b7c85d9c0476180a118ee755406fc2903ab50aed18f4ecf"},{"dependence":"wording substantially repeats Por la Calle del Medio/Diario Contraste reporting and supplies no independent technical validation"}]'::jsonb,
	uncertainty_explanation='Derivative secondary report. It confirms circulation of the actor claim, not the authenticity of access, screenshots, destruction or outage.',
	relevance_explanation='Corroborates public circulation of the exact September claim and the absence of an official response.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='audit-src-ldlp-sebin-db-destruction-claim-2020-03-2';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row86-ldlp-x-20200918','ldlp-sebin-db-destruction-claim-2020-03',1,'https://x.com/LDLP2020/status/1306948784006594567','@LDLP2020 afirmó haber destruido la base de datos del SEBIN en marzo','Los Libertadores de la Patria (@LDLP2020)',DATE '2020-09-18','1:30 PM · Sep 18, 2020; DOM 2020-09-18T13:30:46.000Z',transaction_timestamp(),'Exact official X card visibly rendered; complete text, account, timestamp and all four image attachments inspected by Root on 2026-08-31 UTC','social_media','primary','high',NULL,'["@LDLP2020 publicly claimed that its first objective in March was destruction of the SEBIN database", "the post addresses @DGCIMofficial and says the group would hold abusers responsible", "the post carries four actor-supplied screenshots presented as access evidence"]'::jsonb,'[{"x_status":"1306948784006594567","account":"Los Libertadores de la Patria / @LDLP2020","browser_verdict":"visible exact official card with complete text, timestamp and four images","timestamp_utc":"2020-09-18T13:30:46.000Z","checked_at":"2026-08-31","screenshot_sha256":"21996dfa392d8d2e0216e9addd6596436ba1af0fe415e15c868343669368c9ce"},{"attachment_1":"FreeRDP desktop at 172.16.1.3, visible system date 15/09/2020; SHA-256 8a87c8eae05c2492d1466aff01450857524231a18e23a2300ef49fa48e263a6b"},{"attachment_2":"Notepad message saying SEBIN had felt the group''s anger; SHA-256 65089790c26266c1597b68997600379f52c2f2d34f8913c1a3c1855054c018db"},{"attachment_3":"webmail inbox labeled DGCIM with 2,156 messages; SHA-256 919892d33bbcde17ab417bcd85f0cadfe12290fee4bc6e7578c4d6f6cf437402"},{"attachment_4":"FreeRDP desktop at 172.16.1.95 with task list and files dated September 2020; SHA-256 b74212dea2c2fe5c1266c9974489c3adebc3743a77555bb98a5df115c7bce7f2"}]'::jsonb,'High confidence that the account published this claim and these four images. The images are actor-controlled, mix SEBIN and DGCIM context, show September rather than March dates and do not independently prove database destruction, system ownership, persistence or impact.','Primary preserved evidence of the public claim, not independent verification of the underlying event.',transaction_timestamp(),transaction_timestamp(),NULL,'es');

UPDATE incidents SET
	title='Los Libertadores de la Patria afirmaron haber destruido la base de datos del SEBIN (reclamo no verificado de marzo de 2020)',
	description='El 18 de septiembre de 2020, la cuenta @LDLP2020, denominada Los Libertadores de la Patria, afirmó que su primer objetivo en marzo había sido destruir la base de datos del SEBIN. La publicación exacta continúa visible e incluye cuatro imágenes controladas por el actor: dos sesiones FreeRDP, una nota de reivindicación y un buzón rotulado DGCIM. Las capturas muestran fechas de septiembre de 2020, mezclan contexto de SEBIN y DGCIM y no exponen una base destruida, datos verificables ni telemetría independiente. Dos medios repitieron la afirmación el 10 de octubre. No se encontró confirmación oficial, validación forense, evidencia de interrupción durante semanas ni una fecha exacta de la supuesta operación de marzo.',
	updated_at=transaction_timestamp()
WHERE id='ldlp-sebin-db-destruction-claim-2020-03';

UPDATE incident_date_summaries SET probable_start_date=NULL,publicly_reported_at=DATE '2020-09-18',attacker_claimed_at=DATE '2020-09-18',ransom_deadline=NULL,official_statement_date=NULL,primary_timeline_date=DATE '2020-09-18',best_estimated_incident_date_confidence='low',updated_at=transaction_timestamp() WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03';

UPDATE incident_chronology_events SET
	sequence=1,
	occurred_at=DATE '2020-09-18',
	event_date_raw='Exact claim published 18 September 2020; it alleges an operation sometime in March 2020, exact date unknown',
	event_type='claim',
	description='@LDLP2020 publicó que en marzo había cumplido su primer objetivo: la destrucción de la base de datos del SEBIN. La tarjeta exacta y cuatro imágenes son visibles, pero no prueban de manera independiente la destrucción ni la fecha de la supuesta operación.',
	updated_at=transaction_timestamp()
WHERE id='audit-event-ldlp-sebin-db-destruction-claim-2020-03-1';

UPDATE incident_attackers SET
	incident_role='claimed_actor',
	observed_summary='La cuenta @LDLP2020 se atribuyó públicamente la supuesta destrucción. La identidad, la alegada condición militar, la autenticidad de las capturas y la autoría técnica no han sido verificadas.',
	attribution_confidence='low',
	attribution_basis='actor_claim',
	claim_source_id='audit-row86-ldlp-x-20200918',
	updated_at=transaction_timestamp()
WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03' AND attacker_id='CWFODsg-JlpWRdeo426o8';

UPDATE incident_classifications SET
	category='information_content_security',
	subcategory='unauthorised_deletion_or_destruction_of_information_claimed',
	confidence_level='low',
	rationale='La tarjeta exacta confirma una reivindicación pública de destrucción de base de datos, pero las cuatro capturas controladas por el actor no prueban la eliminación, la propiedad de los sistemas ni el impacto.',
	source_id='audit-row86-ldlp-x-20200918',
	updated_at=transaction_timestamp()
WHERE id='3a33ef62-33ec-4159-bbfd-77ebe2758180';

UPDATE incident_vectors SET
	vector='unknown',
	vector_detail='No se publicó un método verificable de acceso inicial. Las capturas muestran sesiones remotas alegadas, pero no identifican el vector ni demuestran que los sistemas pertenezcan al SEBIN.',
	confidence_level='unknown',
	source_id=NULL,
	updated_at=transaction_timestamp()
WHERE id='370dc643-bd34-4680-9567-256f522e2eec';

UPDATE incident_impacts SET
	exfiltration_claimed=false,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=NULL,
	contains_credentials=NULL,
	affected_system_types='["base de datos del SEBIN (reclamada)"]'::jsonb,
	exposed_data_types='[]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='La publicación exacta reclama destrucción de una base de datos del SEBIN. Sus cuatro capturas muestran escritorios remotos, una nota y un buzón rotulado DGCIM, pero no una base destruida, registros extraídos ni evidencia de indisponibilidad. Los nombres, salarios, alias y ubicaciones citados en otras noticias proceden de una alegación distinta de Tamara Suju y no se atribuyen como datos confirmados en este incidente. No se verificó afectación de confidencialidad, integridad, disponibilidad, personas o sistemas.',
	service_disrupted=false,
	estimated_downtime_hours=NULL,
	financial_impact=NULL,
	financial_impact_currency=NULL,
	cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL,
	integrity_impacted=NULL,
	availability_impacted=NULL,
	data_impacted=NULL,
	people_impacted=NULL,
	systems_impacted=NULL,
	money_impacted=NULL,
	service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03';

UPDATE incident_severity_assessments SET
	severity_level='low',
	functional_impact='unknown',
	information_impact='unknown',
	recoverability='unknown',
	affected_scope='organization',
	critical_service_impact='unknown',
	public_confidence_impact='limited',
	rationale='La destrucción reclamada sería sensible si fuera auténtica, pero la evidencia pública solo establece la reivindicación y capturas no autenticadas. No hay prueba pública de pérdida, indisponibilidad, alcance o recuperación.',
	confidence_level='low',
	updated_at=transaction_timestamp()
WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03';

UPDATE incident_verifications SET
	has_official_statement=false,
	strongest_source_url='https://x.com/LDLP2020/status/1306948784006594567',
	missing_evidence_items='["confirmación o negación oficial del SEBIN", "autenticación independiente de las cuatro capturas y de la propiedad de los sistemas", "registros, hashes, imagen forense o artefacto que demuestre destrucción", "evidencia de interrupción operativa o recuperación", "fecha exacta y alcance de la supuesta operación de marzo"]'::jsonb,
	conflicting_evidence_items='["la reivindicación sitúa el primer objetivo en marzo, pero las capturas visibles muestran fechas de septiembre de 2020", "las cuatro imágenes mezclan escritorios alegados, una nota sobre SEBIN y un buzón rotulado DGCIM sin vinculación técnica verificable", "los dos artículos son publicaciones derivadas del 10 de octubre y no corroboración técnica independiente"]'::jsonb,
	analyst_notes='["Un owner Luna/xhigh/Fast y un source helper Luna/xhigh/Fast revisaron individualmente el incidente; Root reconstruyó el grafo y adjudicó cada fuente y campo.", "T3 Preview agotó el tiempo y preview_open devolvió un error de transporte. Root usó el Chromium real ya habilitado por CDP para renderizar ambos artículos, la reproducción de Telegram y la tarjeta X exacta.", "El artículo de Por la Calle del Medio está vivo y su HTML conserva el enlace exacto 1306948784006594567 que los workers no habían recuperado.", "La tarjeta exacta fue visible con cuenta, texto, hora y cuatro adjuntos; cada imagen se descargó e inspeccionó por separado. No se usó curl, estado HTTP, oEmbed, una cita o un espejo como prueba de X.", "La Patilla está viva en navegador aunque el HTTP directo devolvió Cloudflare 403. La reproducción de Telegram fue inspeccionada como preservación derivada, no como evidencia primaria.", "No existe duplicado entre los 360 incidentes. La fila 90 corresponde a la reclamación DGCIM de septiembre; las filas SEBIN de 2024 y 2025 tienen actores y fechas distintos."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-086-r4;source-helper:gpt-5.6-luna/xhigh/cli-086-source-r6',
	updated_at=transaction_timestamp()
WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 85 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03')<>3 OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='ldlp-sebin-db-destruction-claim-2020-03')<>1 THEN RAISE EXCEPTION 'Batch 85 row 86 final graph count'; END IF;
END $$;

COMMIT;
