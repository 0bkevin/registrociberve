BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='IxmdRxD8qwJv7I4PAbB34')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='IxmdRxD8qwJv7I4PAbB34')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='IxmdRxD8qwJv7I4PAbB34')<>4
	THEN RAISE EXCEPTION 'Batch 91 row 93 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='IxmdRxD8qwJv7I4PAbB34' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='IxmdRxD8qwJv7I4PAbB34') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='IxmdRxD8qwJv7I4PAbB34') OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='IxmdRxD8qwJv7I4PAbB34') OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='IxmdRxD8qwJv7I4PAbB34') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='IxmdRxD8qwJv7I4PAbB34') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='IxmdRxD8qwJv7I4PAbB34'))<>30
	THEN RAISE EXCEPTION 'Batch 91 row 93 expected 30 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='IxmdRxD8qwJv7I4PAbB34'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='IxmdRxD8qwJv7I4PAbB34')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='IxmdRxD8qwJv7I4PAbB34')
	OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='IxmdRxD8qwJv7I4PAbB34')
	OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='IxmdRxD8qwJv7I4PAbB34');

UPDATE incident_evidence_sources
SET display_order=display_order+100
WHERE incident_id='IxmdRxD8qwJv7I4PAbB34';

UPDATE incident_evidence_sources SET
	display_order=1,
	title='«Team HDP» lo hizo de nuevo: jaqueó base de datos del TSJ para dejar estos mensajes (Videos)',
	publisher_name='AlbertoNews / VMarchán',
	published_at=DATE '2021-08-16',
	published_at_raw='Visible article date and metadata: VMarchán, 16 August 2021 16:13:36 UTC',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article, its lead image and all six exact embedded TeamHDP status URLs inspected in a real browser by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='attribution',
	confidence_level='medium',
	supported_claims='["AlbertoNews contemporaneously attributed the messaging-system incident to TeamHDP and reproduced statements attributed to the group", "the article says political messages were sent through the TSJ system and that TeamHDP claimed it downloaded personnel and collaborator information", "the article itself does not authenticate system access, the pictured interface or the claimed personnel-data download", "all six exact TeamHDP posts embedded by the article are now unavailable in the official X browser embed"]'::jsonb,
	traceability='[{"inspection":"full live article rendered and read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"ea7f3638fef6177046f13d1cea467ad2dca5eb63b310cd33d6b01ab4a8d90eba"},{"media":"lead image individually inspected; it depicts an unauthenticated messaging-interface photo and is not forensic proof","sha256":"5dff2b5a560d9f125b67a4b9bde95b87310304b7c832e14d73d337c334b1dffd"},{"x_check":"real browser, official platform.twitter.com embeds","statuses":[{"id":"1427271851789754370","result":"Not found"},{"id":"1427271405574496263","result":"Not found"},{"id":"1427270510950371341","result":"Not found"},{"id":"1427263079293898755","result":"Not found"},{"id":"1427260241977253892","result":"Not found"},{"id":"1427266160425320448","result":"Not found"}],"limitation":"The six snowflake IDs encode 2021-08-16 creation times, but no post body, account card or media is presently visible and no independent archive was found."}]'::jsonb,
	uncertainty_explanation='This is the strongest preserved source for the TeamHDP attribution, but it is a secondary media report. The exact actor posts are unavailable, the image is unauthenticated, and no forensic or victim confirmation supports the personnel-data claim.',
	relevance_explanation='Retained as contemporaneous attribution and claim provenance; corrected from the impossible stored date of 1 August to the visible publication date of 16 August.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='4MKjgFW5vk3jTFWPlpQlB';

UPDATE incident_evidence_sources SET
	display_order=3,
	title='Impacto Internacional del teamHDP: Activistas Venezolanos que Desafían al Statu Quo',
	publisher_name='Hive / @estafascrypto',
	published_at=DATE '2024-07-27',
	published_at_raw='Page metadata article:published_time: 2024-07-27T12:53:30',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 18,744-character user-authored article, all 39 substantive images and all 12 exact embedded status URLs inspected in a real browser by Root on 2026-09-01 UTC',
	source_category='other',
	evidence_purpose='context',
	confidence_level='low',
	supported_claims='["The user-authored article presents TeamHDP as a Venezuelan group associated with attacks against state entities", "the article does not mention or support this August 2021 TSJ messaging incident", "its extensive allegations and screenshots are actor context rather than incident evidence"]'::jsonb,
	traceability='[{"inspection":"full live Hive page rendered and read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"5fd0143cc5d6cee03c6352f0b6ed821b3a05b874e0b49f93c3fbf6c1a1352d88"},{"media":"all 39 substantive article images individually inspected; none depicts or independently validates the row-93 TSJ event","ordered_image_manifest_sha256":"5c26d57bc8edb2f5fc3b300f278399db75ff5fa5cb08de9ad5cd38994b10bb29"},{"x_check":"real browser, official platform.twitter.com embeds","statuses":[{"id":"1709628919970664925","account":"@Sol651","result":"visible; DGCIM claim, unrelated"},{"id":"1815773998870827334","account":"@N0cre0ennadie25","result":"visible; unrelated personal attack"},{"id":"1741548143248900201","account":"@Sol651","result":"visible; unrelated political accusation"},{"id":"1814083499873173845","result":"Not found"},{"id":"1135671352738947073","account":"@adeferr","result":"visible; unrelated Miguel Galindo post"},{"id":"1220183121964027914","account":"@echacone","result":"visible; unrelated SENIAT post"},{"id":"1690361926314868736","account":"@Alexher776","result":"visible; unrelated Digitel complaint"},{"id":"1489047570747953156","account":"@FlawlessShot1","result":"visible; unrelated Farmatodo reference"},{"id":"1462117852081709059","account":"@GeorgeArtwell","result":"visible; unrelated CNE/Banco de Venezuela claim"},{"id":"1497629032153681920","account":"@AlbertoRodNews","result":"visible; unrelated Kremlin report"},{"id":"1816170398075216162","result":"empty embed; no visible post content"},{"id":"1816992234069168477","result":"Not found"}],"incident_support":"none of the twelve statuses concerns the TSJ messaging event"}]'::jsonb,
	uncertainty_explanation='User-generated advocacy/accusation content with many unverified claims. It contributes only broad actor context and no row-93 incident fact.',
	relevance_explanation='Preserved for provenance as low-quality actor context; it must not be counted as corroboration of the TSJ event, attribution or exfiltration.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='Nc8nDl77wKXBx5xYaGBiU';

UPDATE incident_evidence_sources SET
	display_order=4,
	title='The Penguin Unmasked: Inside TeamHDP — The Venezuelan Hacktivist Group That Hacks Airports, Deploys Ransomware, and Blackmails Its Own People',
	publisher_name='Ringmast4r / Patrick Quirk (Substack)',
	published_at=DATE '2026-02-23',
	published_at_raw='Visible date and NewsArticle metadata: Patrick Quirk, 23 February 2026 04:44:22 UTC',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 24,338-character retrospective article and its loaded substantive image inspected in a real browser by Root on 2026-09-01 UTC',
	source_category='security_research',
	evidence_purpose='corroborating',
	confidence_level='low',
	supported_claims='["The 2026 self-published OSINT retrospective repeats that TeamHDP accessed TSJ messaging, sent messages to judges and claimed to download personnel data", "the retrospective supplies no incident-specific forensic artifact, authenticated dataset or victim confirmation", "its row-93 account is retrospective and dependent on earlier media/actor claims"]'::jsonb,
	traceability='[{"inspection":"full live article rendered and read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"13e7d8a05f6d476cd7a6cdf60205e452a13faa5f34fbef733c7188d646d112a6"},{"media":"the loaded article image was individually inspected and shows an unrelated Instagram profile, not a TSJ artifact","sha256":"f025a203d3b35c05c65608be263196b783f34fcad7887920309876ca6aa210b1"},{"x_check":"no exact X status URL or status ID appears in this source"}]'::jsonb,
	uncertainty_explanation='Retrospective self-published OSINT that repeats the incident and exfiltration allegations without incident-specific technical validation. It is not a primary source and was incorrectly marked high-confidence primary evidence.',
	relevance_explanation='Retained as later corroborating claim history, with its limitations explicit.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='6CpsfQhtWUe3c-UdE0S3f';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row93-2001online-20210816','IxmdRxD8qwJv7I4PAbB34',2,'https://2001online.com/nacionales/hackean-mensajeria-de-texto-de-la-sala-de-casacion-civil','Hackean mensajería de texto de la Sala de Casación Civil','2001Online / Libany Daniels',DATE '2021-08-16','Visible byline/date: Libany Daniels, Monday 16 August 2021 at 10:47 am',transaction_timestamp(),'Full live article and its target-specific hero image inspected in a real browser by Root on 2026-09-01 UTC','media_report','primary','medium',NULL,'["2001Online reported that attackers intervened in the Civil Chamber text-messaging service during Sunday afternoon, 15 August 2021", "the report says political messages were sent en masse to judges and quotes the message about 268 political prisoners and Óscar Pérez", "the report says technical support removed the messages and restored the service and that an investigation was ordered", "the report does not name TeamHDP, authenticate an actor claim, disclose an access vector or support personnel-data exfiltration"]'::jsonb,'[{"inspection":"full live article rendered and read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"3a2970dfe42b11f35065199cbec1d6193cbdf3800980671828e131234f38933b"},{"publication_identity":"2001Online / Libany Daniels; the article credits Últimas Noticias and unnamed sources of the highest court, so these form one source family rather than independent confirmations"},{"media":"target-specific hero image individually inspected; it is an illustrative TSJ building photograph without incident telemetry","sha256":"2ab45bb0ff850ba868b08696413e1b4faacdd51fa13261d17e1570c9d00b4659"},{"x_check":"no exact X status URL or status ID appears in the article"},{"corroboration":"Diario La Verdad de Vargas preserves the same 16 August report and attributes it to 2001/unnamed court sources; it is derivative, not independent"}]'::jsonb,'Strongest contemporaneous report, but still secondary and based on unnamed TSJ sources plus Últimas Noticias. It supports the reported event and remediation, not TeamHDP attribution or exfiltration.','Primary evidence role for the reported messaging intervention, date, message distribution and remediation, carefully bounded as a single secondary source family.',transaction_timestamp(),transaction_timestamp(),NULL,'es');

UPDATE incidents SET
	title='Intervención reportada de la mensajería de la Sala de Casación Civil del TSJ y envío masivo de mensajes políticos',
	description='El 15 de agosto de 2021, según un reporte contemporáneo de Últimas Noticias republicado por 2001Online y atribuido a fuentes del máximo juzgado, atacantes intervinieron la mensajería de texto de la Sala de Casación Civil del Tribunal Supremo de Justicia y enviaron masivamente a jueces un mensaje político que pedía libertad para 268 presos y mencionaba a Óscar Pérez. El soporte técnico retiró los mensajes y restableció el servicio. AlbertoNews atribuyó la acción a TeamHDP y reprodujo su alegación de haber descargado información del personal y colaboradores, pero los seis estados exactos que incorporó ya no están disponibles. No se encontró confirmación pública firmada por el TSJ, telemetría, método de acceso, conjunto de datos ni validación forense de la atribución o la exfiltración.',
	updated_at=transaction_timestamp()
WHERE id='IxmdRxD8qwJv7I4PAbB34';

UPDATE incident_date_summaries SET
	probable_start_date=DATE '2021-08-15',
	publicly_reported_at=DATE '2021-08-16',
	attacker_claimed_at=DATE '2021-08-16',
	ransom_deadline=NULL,
	official_statement_date=NULL,
	primary_timeline_date=DATE '2021-08-15',
	best_estimated_incident_date_confidence='medium',
	updated_at=transaction_timestamp()
WHERE incident_id='IxmdRxD8qwJv7I4PAbB34';

UPDATE incident_chronology_events SET sequence=1,occurred_at=DATE '2021-08-15',event_date_raw='2001Online reports the attack during Sunday afternoon; publication was Monday 16 August 2021',event_type='compromise',description='Según 2001Online/Últimas Noticias y fuentes no identificadas del máximo juzgado, atacantes intervinieron la mensajería de texto de la Sala de Casación Civil y enviaron masivamente a jueces un mensaje político.',updated_at=transaction_timestamp() WHERE id='OkG5IKDeJtkrSgk3sZae6';
UPDATE incident_chronology_events SET sequence=2,occurred_at=DATE '2021-08-16',event_date_raw='AlbertoNews publication and six embedded status IDs dated 16 August 2021',event_type='claim',description='AlbertoNews atribuyó el hecho a TeamHDP y reprodujo la alegación del grupo de haber enviado los mensajes y descargado información del personal y colaboradores. Los seis estados exactos están actualmente no disponibles y la descarga no fue corroborada.',updated_at=transaction_timestamp() WHERE id='41Wcu8MhSwJFmt8a-PjQf';
UPDATE incident_chronology_events SET sequence=3,occurred_at=DATE '2021-08-15',event_date_raw='Reported as occurring after detection of the Sunday attack; exact time unavailable',event_type='remediation',description='Según 2001Online/Últimas Noticias, soporte técnico retiró los mensajes y restableció el servicio; no se publicó la duración exacta.',updated_at=transaction_timestamp() WHERE id='dG19BJMIyFMJExFixrEHB';
DELETE FROM incident_chronology_events WHERE id='CzDEEowvzNNVgRX5vmN-V' AND incident_id='IxmdRxD8qwJv7I4PAbB34';

UPDATE incident_attackers SET
	incident_role='claimed_actor',
	observed_summary='AlbertoNews atribuyó contemporáneamente la acción a TeamHDP y reprodujo texto de seis estados exactos del actor. Los seis estados ahora muestran “Not found” en el navegador oficial de X; no se recuperó un archivo independiente ni atribución técnica o forense.',
	attribution_confidence='low',
	attribution_basis='actor_claim',
	claim_source_id='4MKjgFW5vk3jTFWPlpQlB',
	updated_at=transaction_timestamp()
WHERE incident_id='IxmdRxD8qwJv7I4PAbB34' AND attacker_id='vkTBRBHSOzCVdcOhyH66K';

UPDATE incident_classifications SET
	category='information_content_security',
	subcategory='unauthorised_modification_of_information',
	confidence_level='medium',
	rationale='El reporte contemporáneo de 2001Online/Últimas Noticias describe la intervención no autorizada de la mensajería de la Sala de Casación Civil y la inserción y distribución masiva de mensajes políticos. No valida una filtración de datos, la descarga de información del personal, el vector o una atribución forense a TeamHDP.',
	source_id='audit-row93-2001online-20210816',
	updated_at=transaction_timestamp()
WHERE id='5e53a532-8477-4bed-93c3-4a5adf02bb13';

UPDATE incident_vectors SET
	vector='unknown',
	vector_detail='Ninguna fuente revisada revela un exploit, credencial, ruta de acceso o mecanismo técnico de entrada al servicio de mensajería.',
	confidence_level='unknown',
	source_id=NULL,
	updated_at=transaction_timestamp()
WHERE id='ac838267-bbf1-41c6-b3d2-c59c68f7acc3';

UPDATE incident_impacts SET
	exfiltration_claimed=true,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=NULL,
	contains_credentials=NULL,
	affected_system_types='["servicio de mensajería de texto de la Sala de Casación Civil del TSJ"]'::jsonb,
	exposed_data_types='[]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='Un reporte contemporáneo describe la intervención del servicio de mensajería, el envío masivo de contenido político a jueces y la posterior retirada de los mensajes y restauración del servicio. AlbertoNews y una retrospectiva posterior reproducen la alegación de descarga de datos del personal, pero no existe conjunto, muestra, confirmación pública firmada ni validación forense. La duración exacta y cualquier afectación del servicio judicial fuera de la mensajería no están documentadas.',
	service_disrupted=true,
	estimated_downtime_hours=NULL,
	financial_impact=NULL,
	financial_impact_currency=NULL,
	cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL,
	integrity_impacted=true,
	availability_impacted=true,
	data_impacted=true,
	people_impacted=true,
	systems_impacted=true,
	money_impacted=false,
	service_availability_impacted=true,
	updated_at=transaction_timestamp()
WHERE incident_id='IxmdRxD8qwJv7I4PAbB34';

UPDATE incident_severity_assessments SET
	severity_level='low',
	functional_impact='degraded_non_critical',
	information_impact='integrity_loss',
	recoverability='regular',
	affected_scope='multiple_users',
	critical_service_impact='none',
	public_confidence_impact='limited',
	rationale='La evidencia contemporánea respalda de forma secundaria la pérdida de integridad y una interrupción breve del servicio de mensajería, seguida de retirada de mensajes y restauración. No respalda una filtración confirmada, pérdida de confidencialidad, indisponibilidad prolongada, daño financiero ni interrupción del servicio judicial crítico.',
	confidence_level='medium',
	updated_at=transaction_timestamp()
WHERE incident_id='IxmdRxD8qwJv7I4PAbB34';

UPDATE incident_verifications SET
	has_official_statement=false,
	strongest_source_url='https://2001online.com/nacionales/hackean-mensajeria-de-texto-de-la-sala-de-casacion-civil',
	missing_evidence_items='["comunicado público firmado por el TSJ o la Sala de Casación Civil", "publicación original o archivo independiente de los seis estados exactos de TeamHDP", "captura autenticada, registro o artefacto técnico del acceso y del envío de mensajes", "método o vector de acceso", "muestra o conjunto que valide la supuesta descarga de datos del personal", "duración exacta de la interrupción"]'::jsonb,
	conflicting_evidence_items='["El reporte contemporáneo sitúa el ataque durante la tarde del domingo 15 de agosto, mientras el registro original usaba el 16 de agosto como fecha del hecho", "AlbertoNews estaba almacenado con fecha 1 de agosto, pero la página visible y su metadata muestran 16 de agosto", "La descarga de datos del personal aparece sólo como una alegación de TeamHDP repetida por fuentes secundarias", "2001Online y La Verdad de Vargas dependen de Últimas Noticias o de la misma familia de fuentes judiciales y no constituyen confirmaciones independientes"]'::jsonb,
	analyst_notes='["Un owner Luna/xhigh/Fast y dos source/challenge helpers Luna/xhigh/Fast revisaron individualmente esta fila; Root trató sus resultados como propuestas y reconstruyó el grafo independientemente.", "Root renderizó y leyó completos los tres URL almacenados y la nueva fuente 2001Online. Los cuatro quedaron documentados fuente por fuente con identidad, fecha, accesibilidad, contenido, calidad, dependencia, media y veredicto.", "Root inspeccionó individualmente la imagen de la interfaz de AlbertoNews, las 39 imágenes de Hive, la imagen cargada de Substack y la imagen del TSJ de 2001Online. Ninguna es prueba forense autenticada del acceso o de exfiltración.", "Root inspeccionó en navegador real los seis estados exactos de TeamHDP incorporados por AlbertoNews: los seis muestran Not found. También inspeccionó los doce estados contextuales de Hive: nueve visibles, dos Not found y uno vacío; ninguno concierne este incidente.", "El URL original de Últimas Noticias presentó un desafío anti-bot. 2001Online preserva el texto y La Verdad de Vargas conserva una copia derivativa; se contaron como una sola familia informativa.", "No existe duplicado entre los 360 registros: los otros cuatro incidentes relacionados con el TSJ corresponden a 2017, 2024 o 2025 y difieren en fecha, superficie y reclamo."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-093-r5;source-helper:gpt-5.6-luna/xhigh/cli-093-source-r6;challenge:gpt-5.6-luna/xhigh/cli-093-source-r9',
	updated_at=transaction_timestamp()
WHERE incident_id='IxmdRxD8qwJv7I4PAbB34';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 91 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='IxmdRxD8qwJv7I4PAbB34')<>4
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='IxmdRxD8qwJv7I4PAbB34')<>3
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='IxmdRxD8qwJv7I4PAbB34')<>1
		OR (SELECT count(*) FROM record_translations WHERE record_id='IxmdRxD8qwJv7I4PAbB34' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='IxmdRxD8qwJv7I4PAbB34') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='IxmdRxD8qwJv7I4PAbB34') OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='IxmdRxD8qwJv7I4PAbB34') OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='IxmdRxD8qwJv7I4PAbB34') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='IxmdRxD8qwJv7I4PAbB34') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='IxmdRxD8qwJv7I4PAbB34'))<>5
	THEN RAISE EXCEPTION 'Batch 91 row 93 final graph count'; END IF;
END $$;

COMMIT;
