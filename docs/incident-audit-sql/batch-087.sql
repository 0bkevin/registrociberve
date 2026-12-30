BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='Z979BripPzMqeFyxcivkn')<>1 OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='Z979BripPzMqeFyxcivkn')<>3 OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='Z979BripPzMqeFyxcivkn')<>2 THEN RAISE EXCEPTION 'Batch 87 row 88 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='Z979BripPzMqeFyxcivkn' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='Z979BripPzMqeFyxcivkn') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='Z979BripPzMqeFyxcivkn') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='Z979BripPzMqeFyxcivkn') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='Z979BripPzMqeFyxcivkn') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='Z979BripPzMqeFyxcivkn') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='Z979BripPzMqeFyxcivkn'))<>23 THEN RAISE EXCEPTION 'Batch 87 row 88 expected 23 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='Z979BripPzMqeFyxcivkn'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='Z979BripPzMqeFyxcivkn')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='Z979BripPzMqeFyxcivkn')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='Z979BripPzMqeFyxcivkn')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='Z979BripPzMqeFyxcivkn');

DELETE FROM incident_evidence_sources
WHERE incident_id='Z979BripPzMqeFyxcivkn'
	AND id IN ('VX1IBHjnjPQuxyraOsduV','F4dLr3pgeEoyt6Nu6yGLj');

UPDATE incident_evidence_sources SET
	display_order=1,
	title='Ataques DDoS, un mecanismo de censura a medios de comunicación',
	publisher_name='Julián Castillo / El Diario',
	published_at=DATE '2020-07-27',
	published_at_raw='Published and last updated 27 July 2020 at 7:55 p.m. -04:00',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 10,320-character article, all three substantive article images, six exact X cards and their two unique attachments inspected by Root on 2026-09-01 UTC',
	source_category='official_statement',
	evidence_purpose='primary',
	confidence_level='high',
	supported_claims='["El Diario reported that eldiario.com was unavailable for approximately three hours on 26 July 2020 after what it described as an HTTP DDoS attack", "the victim reported 18.23 million homepage requests in under one hour and approximately 500,000 from one IP", "the victim associated request IP addresses with Russia, China and Nigeria", "the public report does not identify the operator or publish independent server or provider telemetry"]'::jsonb,
	traceability='[{"inspection":"full live article, visible byline/date and complete incident passage rendered/read by Root","checked_at":"2026-09-01","page_screenshot_sha256":"4f91f0aa0cd5259dac8b32976efb754b97e830111e06d1ee1a9efd5b0cb28029"},{"article_image":"generic DDoS stock hero; not incident evidence","sha256":"fcd8e2e54d56ab3368d4c4ced26bf629097326dd22f49b47f15c887321c544b5"},{"article_image":"generic DDoS topology diagram; not incident evidence","sha256":"69040421803c5da0cb1df1889e01847d7c9f53e4e69e56796f07860977597aac"},{"article_image":"generic global attack map; not incident evidence","sha256":"97f84d007d122afaab70685e7bf21f4c36cf69b18554555a241881d24ea7ac3a"},{"x_status":"1287460103382335490","account":"El Diario / @eldiario","timestamp_utc":"2020-07-26T18:49:43.000Z","browser_verdict":"exact official card visibly rendered; first-party DDoS/request-count statement","screenshot_sha256":"a8950c8ddd9e47ab2a8d3531b9bd32ea9b356d9c6b0ce11a381336dbaef947c6","attachment":"unrelated El Diario article-preview image","attachment_sha256":"f1129287b2025e1e3f58b33ac28f777d22d4b6e4defc4cc4659dd13ca1326058"},{"x_status":"1287760557643366403","account":"IPYS Venezuela / @ipysvenezuela","timestamp_utc":"2020-07-27T14:43:37.000Z","browser_verdict":"exact official card visibly rendered; derivative report quoting El Diario","screenshot_sha256":"165debbde1b207589acb876b858473b99f3052adaee389df2e7fcd21e906c854"},{"x_status":"1287737284075421699","account":"Espacio Público / @espaciopublico","timestamp_utc":"2020-07-27T13:11:08.000Z","browser_verdict":"exact official card visibly rendered; derivative report and restoration statement","screenshot_sha256":"467408d5fed37658966bc296241a8db7a1fc22ad8ca1ab2d457f96f8d874d6fb"},{"x_status":"839884598746234880","account":"El Pitazo / @ElPitazoTV","timestamp_utc":"2017-03-09T17:04:27.000Z","browser_verdict":"exact card and communiqué attachment visible; historical comparator unrelated to row 88","screenshot_sha256":"bdbf1f51313b155e17d2771f429c941573ab04660b7e72e27a338fcd8c14b118","attachment_sha256":"7e275a46bd551b7ce02a2b1c1f6433893c2a967361d9e6e5bf49fde67173e016"},{"x_status":"993948929665454080","account":"Vendata / @VendataOrg","timestamp_utc":"2018-05-08T20:21:06.000Z","browser_verdict":"exact card visible; historical comparator unrelated to row 88","screenshot_sha256":"1b36611b2a1e46a4028d1f65d111dd602597403037d5c16696188863764e9d38"},{"x_status":"993955953044312064","account":"IPYS Venezuela / @ipysvenezuela","timestamp_utc":"2018-05-08T20:49:00.000Z","browser_verdict":"exact card visible; derivative historical comparator unrelated to row 88","screenshot_sha256":"4df62308318dfdd1d63f162a2d3269f9754d7a45457c2a92086478a3f9f2b5d9"}]'::jsonb,
	uncertainty_explanation='High confidence in the victim''s public report and approximately three-hour outage. No public provider logs, raw traffic export or independent telemetry verifies the request counts, source-IP geolocation or DDoS classification; IP countries are not actor attribution.',
	relevance_explanation='Primary first-party account and strongest source for the event, timing, availability impact and reported traffic metrics.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='w3ze_GEXltAWd-2Ce4XwJ';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row88-espacio-publico-20200727','Z979BripPzMqeFyxcivkn',2,'https://espaciopublico.ong/atacan-el-sitio-web-de-el-diario/','Atacan el sitio web de El Diario','Espacio Público',DATE '2020-07-27','27 July 2020',transaction_timestamp(),'Full live 3,462-character page, exact X card and generic page logo inspected by Root on 2026-09-01 UTC','media_report','corroborating','medium',NULL,'["Contemporaneously reports El Diario''s statement that it received 18.23 million requests and approximately 500,000 from one IP", "reports that El Diario associated request IPs with Russia, China and Nigeria", "reports that WordPress Engine''s technical team restored the site"]'::jsonb,'[{"inspection":"full live page and visible date rendered/read by Root","checked_at":"2026-09-01","page_screenshot_sha256":"fd1b94c6559cedec732bf48a70fc247b5f19ede7a64e7106492d61681604d26e"},{"page_image":"generic Espacio Público logo; not incident evidence"},{"x_status":"1287737284075421699","account":"Espacio Público / @espaciopublico","timestamp_utc":"2020-07-27T13:11:08.000Z","browser_verdict":"exact official card visibly rendered; quotes El Diario and says the page is back online","screenshot_sha256":"467408d5fed37658966bc296241a8db7a1fc22ad8ca1ab2d457f96f8d874d6fb","quoted_attachment_sha256":"f1129287b2025e1e3f58b33ac28f777d22d4b6e4defc4cc4659dd13ca1326058"}]'::jsonb,'Contemporaneous and target-specific, but derivative of El Diario''s own report and not independent technical validation.','Corroborates public circulation and reports restoration by the hosting provider''s technical team.',transaction_timestamp(),transaction_timestamp(),NULL,'es');

UPDATE incidents SET
	title='El Diario reportó un ataque HTTP DDoS que dejó su portal fuera de línea unas tres horas (26 de julio de 2020)',
	description='El 26 de julio de 2020, El Diario informó que eldiario.com permaneció fuera de línea durante aproximadamente tres horas tras un ataque que describió como HTTP DDoS. El medio reportó 18,23 millones de solicitudes a la página de inicio en menos de una hora, aproximadamente 500.000 desde una sola dirección IP, y ubicó direcciones IP de solicitud en Rusia, China y Nigeria. Espacio Público reprodujo el reporte y señaló que el sitio volvió al aire con intervención del equipo técnico de WordPress Engine. No se publicaron registros del proveedor, telemetría independiente ni identificación del operador. Un informe posterior de RedesAyuda transcribió 1,5 millones desde una IP y la CIDH resumió una duración aproximada de 10 horas; ambos valores contradicen el reporte primario y se conservan como discrepancias, no como hechos confirmados.',
	updated_at=transaction_timestamp()
WHERE id='Z979BripPzMqeFyxcivkn';

UPDATE incident_date_summaries SET probable_start_date=DATE '2020-07-26',publicly_reported_at=DATE '2020-07-27',attacker_claimed_at=NULL,ransom_deadline=NULL,official_statement_date=DATE '2020-07-27',primary_timeline_date=DATE '2020-07-26',best_estimated_incident_date_confidence='high',updated_at=transaction_timestamp() WHERE incident_id='Z979BripPzMqeFyxcivkn';

UPDATE incident_chronology_events SET sequence=1,occurred_at=DATE '2020-07-26',event_date_raw='El Diario first-party report: Sunday 26 July 2020; approximately three hours',event_type='other',description='El Diario informó que su portal quedó fuera de línea durante aproximadamente tres horas por un ataque que describió como HTTP DDoS. Las cifras y la clasificación proceden del medio; no se publicó telemetría independiente.',updated_at=transaction_timestamp() WHERE id='I4ZIbGDFZd2HU1KPdNxPF';
UPDATE incident_chronology_events SET sequence=2,occurred_at=DATE '2020-07-27',event_date_raw='El Diario publication and Espacio Público report: 27 July 2020',event_type='publication',description='El Diario publicó su reporte; Espacio Público reprodujo las cifras y señaló que el sitio había vuelto al aire con intervención del equipo técnico de WordPress Engine.',updated_at=transaction_timestamp() WHERE id='nWY7mF-O7APIctB_M2KTp';

UPDATE incident_attackers SET
	incident_role='unknown',
	observed_summary='Ninguna fuente revisada identifica al operador ni contiene una reivindicación. Rusia, China y Nigeria son ubicaciones atribuidas por El Diario a direcciones IP de solicitudes, no una atribución del actor.',
	attribution_confidence='unknown',
	attribution_basis=NULL,
	claim_source_id=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='Z979BripPzMqeFyxcivkn' AND attacker_id='UFclUDqtixWulbmulGaQ-';

UPDATE incident_classifications SET category='availability',subcategory='distributed_denial_of_service',confidence_level='medium',rationale='El propio medio describió un HTTP DDoS, publicó un volumen de solicitudes y una interrupción aproximada de tres horas. La clasificación es coherente con el relato de disponibilidad, pero no se recuperaron registros del proveedor ni telemetría independiente.',source_id='w3ze_GEXltAWd-2Ce4XwJ',updated_at=transaction_timestamp() WHERE id='790fa92c-4947-4acd-809e-f2ae974e50fa';
UPDATE incident_vectors SET vector='attrition',vector_detail='El Diario atribuyó la indisponibilidad a una avalancha de solicitudes HTTP; no se publicaron botnet, capa/protocolo detallado, registros del servidor ni medición independiente.',confidence_level='medium',source_id='w3ze_GEXltAWd-2Ce4XwJ',updated_at=transaction_timestamp() WHERE id='c3989457-39c8-491b-b02f-20909761c0ad';

UPDATE incident_impacts SET
	exfiltration_claimed=false,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=NULL,
	contains_credentials=NULL,
	affected_system_types='["sitio web de noticias eldiario.com", "servidor o servicio de alojamiento web"]'::jsonb,
	exposed_data_types='[]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='El Diario reportó que el portal estuvo fuera de línea aproximadamente tres horas y que recibió 18,23 millones de solicitudes en menos de una hora. Espacio Público informó que el acceso fue restablecido con ayuda del equipo técnico de WordPress Engine. La CIDH resumió posteriormente unas 10 horas, por lo que la duración no es completamente consistente. No se alegó acceso interno, alteración ni exposición de datos.',
	service_disrupted=true,
	estimated_downtime_hours=3,
	financial_impact=NULL,
	financial_impact_currency=NULL,
	cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL,
	integrity_impacted=NULL,
	availability_impacted=true,
	data_impacted=NULL,
	people_impacted=true,
	systems_impacted=true,
	money_impacted=NULL,
	service_availability_impacted=true,
	updated_at=transaction_timestamp()
WHERE incident_id='Z979BripPzMqeFyxcivkn';

UPDATE incident_severity_assessments SET
	severity_level='medium',
	functional_impact='denial_non_critical',
	information_impact='unknown',
	recoverability='regular',
	affected_scope='organization',
	critical_service_impact='none',
	public_confidence_impact='limited',
	rationale='La indisponibilidad temporal de un medio independiente tuvo un impacto real de acceso a información, pero el servicio fue restaurado y no existe evidencia pública de compromiso de datos, infraestructura crítica o impacto financiero.',
	confidence_level='medium',
	updated_at=transaction_timestamp()
WHERE incident_id='Z979BripPzMqeFyxcivkn';

UPDATE incident_verifications SET
	has_official_statement=true,
	strongest_source_url='https://eldiario.com/2020/07/27/ataques-ddos-un-mecanismo-de-censura-a-medios-de-comunicacion/',
	missing_evidence_items='["registros del servidor o del proveedor de alojamiento", "telemetría independiente de volumen, capa y duración", "metodología de geolocalización de direcciones IP", "identificación técnica o reivindicación del operador"]'::jsonb,
	conflicting_evidence_items='["El Diario reportó aproximadamente tres horas fuera de línea; la CIDH resumió posteriormente aproximadamente 10 horas y citó el post de El Diario e IPYS", "El Diario publicó aproximadamente 500.000 solicitudes desde una IP; Voces Confinadas: Informe 2.0 de RedesAyuda transcribió 1,5 millones y citó el artículo primario", "las ubicaciones Rusia, China y Nigeria describen direcciones IP de solicitudes según El Diario y no prueban origen ni atribución del actor"]'::jsonb,
	analyst_notes='["Un owner Luna/xhigh/Fast y un source helper Luna/xhigh/Fast revisaron individualmente el incidente; Root reconstruyó el grafo, abrió cada fuente y adjudicó todos los campos.", "Root renderizó el artículo completo de El Diario y abrió por separado sus tres imágenes editoriales: un stock DDoS, un diagrama genérico y un mapa genérico; ninguna es evidencia específica del incidente.", "Los seis estados X exactos expuestos por El Diario fueron renderizados individualmente en navegador real durante Batch 84 y sus tarjetas/adjuntos se volvieron a reconciliar para esta fila: tres apoyan el caso y tres son comparadores históricos no relacionados.", "Root renderizó el artículo completo de Espacio Público y su estado exacto; la página es corroboración derivada del reporte de la víctima.", "Freedom House 2020 termina su cobertura antes del evento y no nombra a El Diario; el enlace IPYS almacenado documenta La Gran Aldea y su nota al pie en RedesAyuda lo confirma. Ambos fueron retirados sólo de esta fila y permanecen asociados a sus incidentes pertinentes.", "Freedom House 2021, RedesAyuda y la CIDH fueron leídos como síntesis posteriores; dependen de fuentes primarias y preservan las discrepancias numéricas, pero no aportan telemetría independiente.", "No hay duplicado entre los 360 registros. La fila 85 es un agregado de otros medios y la fila 89 corresponde a La Gran Aldea en septiembre; son relaciones contextuales, no el mismo incidente."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-088-r5;source-helper:gpt-5.6-luna/xhigh/cli-088-source-r6',
	updated_at=transaction_timestamp()
WHERE incident_id='Z979BripPzMqeFyxcivkn';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 87 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='Z979BripPzMqeFyxcivkn')<>2 OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='Z979BripPzMqeFyxcivkn')<>2 THEN RAISE EXCEPTION 'Batch 87 row 88 final graph count'; END IF;
END $$;

COMMIT;
