BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='ldlp-dgcim-db-destruction-claim-2020-09')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')<>1
	THEN RAISE EXCEPTION 'Batch 95 row 90 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='ldlp-dgcim-db-destruction-claim-2020-09'
			OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
			OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
			OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
			OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
			OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
			OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
			OR record_id='ldlp-dgcim-db-destruction-claim-2020-09:CWFODsg-JlpWRdeo426o8')<>31
	THEN RAISE EXCEPTION 'Batch 95 row 90 expected 31 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='ldlp-dgcim-db-destruction-claim-2020-09'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
	OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
	OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
	OR record_id='ldlp-dgcim-db-destruction-claim-2020-09:CWFODsg-JlpWRdeo426o8';

UPDATE incident_evidence_sources
SET display_order=display_order+100
WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09';

UPDATE incidents SET
	title='Los Libertadores de la Patria afirmaron haber destruido una base de datos de la DGCIM (reclamo no verificado)',
	description='El 18 de septiembre de 2020, la cuenta @LDLP2020, denominada Los Libertadores de la Patria, afirmó que el martes anterior había destruido una base de datos de la Dirección General de Contrainteligencia Militar (DGCIM). La publicación exacta permanece visible e incluye capturas controladas por el actor de un buzón rotulado DGCIM, una lista de equipos de red, un panel PBX y un GIF. Dos medios reprodujeron la afirmación el 10 de octubre. Las imágenes no autentican los equipos o sistemas, no prueban destrucción, extracción o interrupción y no existe confirmación oficial, forense o técnica independiente.',
	updated_at=transaction_timestamp()
WHERE id='ldlp-dgcim-db-destruction-claim-2020-09';

UPDATE incident_chronology_events SET
	description='La cuenta @LDLP2020 publicó su reclamo de destrucción de una base de datos de la DGCIM',
	updated_at=transaction_timestamp()
WHERE id='audit-event-ldlp-dgcim-db-destruction-claim-2020-09-1';

UPDATE incident_evidence_sources SET
	display_order=2,
	publisher_name='Miami Diario / Daniel Brito',
	published_at=DATE '2020-10-10',
	published_at_raw='Visible byline/date: Daniel Brito, 10 October 2020',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article and all four substantive images rendered or recovered and individually inspected by Root in real Chromium on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='low',
	language='es',
	supported_claims='["Miami Diario reported that @LDLP2020 publicly claimed access to SEBIN and DGCIM systems and later claimed destruction of a DGCIM database", "the article quotes the 18 September claim and links two exact 24 September posts", "the article explicitly says there had been no official statement and supplies no independent technical validation"]'::jsonb,
	traceability='[{"inspection":"full live page rendered and read by Root","checked_at":"2026-09-01"},{"media":"generic SEBIN photograph; contextual only","sha256":"1095dc6abdf77550246e4227bd79117883be3dba53e51f53c3482e1992788792"},{"media":"Windows desktop image presented by the actor; same binary as El Político image; unauthenticated","sha256":"0ebb1b667eb898afb767e5856da1b6bdd2d6a7caf4383abc152ffe0a804fcfe7"},{"media":"webmail inbox labeled DGCIM; same binary as El Político image; unauthenticated","sha256":"76399734d4f081980b4bec053d6313235b0aac42decb9edcf42ae992e348fac1"},{"media":"generic hacker illustration; contextual only","sha256":"7a3b2732bad6c9af640a1f90b5a036dda6de0ae337eafee44028ad3af093d8a5"},{"x_check":"exact official browser embeds visibly available","statuses":[{"id":"1309195894936530947","account":"@LDLP2020","timestamp":"2020-09-24T18:19:59Z","result":"visible actor card; political proclamation image"},{"id":"1309195900808560644","account":"@LDLP2020","timestamp":"2020-09-24T18:20:01Z","result":"visible actor card; desktop, note, DGCIM webmail and command-shell images"}]}]'::jsonb,
	uncertainty_explanation='Contemporaneous secondary reporting derived from actor-controlled posts and images. It verifies publication of the claim, not the asserted access, destruction or impact.',
	relevance_explanation='Retained as low-confidence corroboration of the public claim and absence of an official response; no longer treated as primary technical evidence.',
	updated_at=transaction_timestamp()
WHERE id='audit-src-ldlp-dgcim-db-destruction-claim-2020-09-1';

UPDATE incident_evidence_sources SET
	display_order=3,
	publisher_name='El Político / Fernando Núñez-Noda',
	published_at=DATE '2020-10-10',
	published_at_raw='Visible byline/date: Fernando Núñez-Noda, 10 October 2020; stored 24 September date corrected',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article and all five substantive images rendered and individually inspected by Root in real Chromium on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='low',
	language='es',
	supported_claims='["El Político reported the actor claim of access to SEBIN and DGCIM computers and reproduced actor-controlled screenshots", "the page explicitly states that there was no government reaction or independent confirmation", "its prediction that confidential documents would later be distributed is speculation, not observed impact"]'::jsonb,
	traceability='[{"inspection":"full live page rendered and read by Root","checked_at":"2026-09-01"},{"media":"generic Guy Fawkes illustration; contextual only","sha256":"f07a75f5cc3ec67023d3eba69ecbc00e7544fa1d661e88068c8846a3530e8532"},{"media":"screenshot of the actor political proclamation","sha256":"56472af15f3ce646b0cd2d9fd131e9feda40f8a565416d003413b09f42f84ea2"},{"media":"Windows desktop image presented by the actor; unauthenticated","sha256":"0ebb1b667eb898afb767e5856da1b6bdd2d6a7caf4383abc152ffe0a804fcfe7"},{"media":"webmail inbox labeled DGCIM; unauthenticated","sha256":"76399734d4f081980b4bec053d6313235b0aac42decb9edcf42ae992e348fac1"},{"media":"Windows command shell presented by the actor; unauthenticated","sha256":"553e5ec93fab0f07b88ee70d7521297c9874d994d760e0ffded0a6dd27096981"},{"x_check":"exact official browser embed visibly available","status_id":"1309195894936530947","account":"@LDLP2020","result":"visible; proclamation image; actor provenance only"}]'::jsonb,
	uncertainty_explanation='Secondary report based on the same actor-controlled posts and screenshots. The article itself notes the absence of official or independent confirmation.',
	relevance_explanation='Retained as a second contemporaneous publication of the allegation and its explicit non-confirmation; publication date corrected.',
	updated_at=transaction_timestamp()
WHERE id='audit-src-ldlp-dgcim-db-destruction-claim-2020-09-2';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row90-x-ldlp-1306948795830333442','ldlp-dgcim-db-destruction-claim-2020-09',1,'https://x.com/LDLP2020/status/1306948795830333442','@LDLP2020 afirma haber destruido una base de datos de la DGCIM','Los Libertadores de la Patria / @LDLP2020',DATE '2020-09-18','Exact official embed timestamp: 2020-09-18T13:30:49Z',transaction_timestamp(),'Exact platform.twitter.com post card, reply context, three still images and GIF thumbnail visibly rendered and individually inspected by Root on 2026-09-01 UTC','threat_actor_claim','primary','low',NULL,'["The exact actor account publicly claimed that it had destroyed a DGCIM database on the preceding Tuesday", "the post claimed thousands of data items and accounts had been destroyed", "attached media depicts a DGCIM-labeled mail inbox, a network-computer listing and a PBX panel but does not authenticate the systems or prove destruction"]'::jsonb,'[{"x_check":"exact official browser embed visibly available","status_id":"1306948795830333442","account":"@LDLP2020","timestamp":"2020-09-18T13:30:49Z","card_screenshot_sha256":"29177dd7a0dea62f35ca469b565bb035a8ce7d4ad963bea0543e5dd45d10a0cd"},{"media":"FelaMiMail inbox labeled Dirección General de Contrainteligencia Militar","sha256":"cfcbdbf9fbeac7f33f5d7f18d6b8eb0451e69a4d0aaa0aa12ced2fd1c4357f1d"},{"media":"Windows network-computer listing with dgim.int path; unauthenticated","sha256":"682e0f74a9cb200d9c4c0510828142e5fc0dd2129069c14dfaaab695de19b5b1"},{"media":"Issabel PBX operator panel; unauthenticated","sha256":"b669696665b374db734f588349e948f0b8648fb968c6ff52fb3ce13ae31307a0"},{"media":"GIF thumbnail visibly rendered; playback was not required to read the claim and supplies no authenticated technical proof"}]'::jsonb,'Primary only for the actor claim. The account, screenshots and GIF are actor-controlled and provide no independently authenticated host identity, chain of custody, destructive action, extraction or service impact.','Added as the exact browser-verified provenance for the claim; low confidence for the underlying event.',transaction_timestamp(),transaction_timestamp(),NULL,'es');

UPDATE incident_attackers SET
	attribution_confidence='low',
	attribution_basis='actor_claim',
	claim_source_id='audit-row90-x-ldlp-1306948795830333442',
	observed_summary='La cuenta @LDLP2020 se atribuyó la supuesta destrucción y afirmó representar a militares activos; ni la identidad del grupo ni la operación han sido verificadas.',
	updated_at=transaction_timestamp()
WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09' AND attacker_id='CWFODsg-JlpWRdeo426o8';

UPDATE incident_victims SET
	name='Dirección General de Contrainteligencia Militar (DGCIM)',
	website_url='http://dgim.mil.ve',
	domain='dgim.mil.ve',
	industry='defensa militar',
	updated_at=transaction_timestamp()
WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09' AND victim_id='otkya2SH9pzm4quxp6WzN';

UPDATE incident_classifications SET
	confidence_level='low',
	rationale='La cuenta @LDLP2020 afirmó haber destruido una base de datos de la DGCIM. La categoría describe el reclamo, no una eliminación o destrucción confirmada; las capturas no autentican el sistema ni demuestran la acción.',
	source_id='audit-row90-x-ldlp-1306948795830333442',
	updated_at=transaction_timestamp()
WHERE id='de886bb6-eb0a-4e9a-9bd3-c71f3f9400ae';

UPDATE incident_vectors SET
	vector='unknown',
	vector_detail='No se publicó evidencia que identifique el vector de acceso inicial. El reclamo y las capturas controladas por el actor no permiten inferir credenciales, vulnerabilidad, malware u otro método.',
	confidence_level='unknown',
	source_id=NULL,
	updated_at=transaction_timestamp()
WHERE id='74dc93b7-e59a-4484-b938-a0acc473b09b';

UPDATE incident_impacts SET
	exfiltration_claimed=NULL,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=NULL,
	contains_credentials=NULL,
	affected_system_types='["base de datos de la DGCIM (alegada)", "correo y sistemas internos de la DGCIM (capturas no autenticadas)"]'::jsonb,
	exposed_data_types='[]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='La cuenta @LDLP2020 alegó acceso y destrucción de una base de datos de la DGCIM y publicó capturas presentadas como correo, red interna, PBX y shell. El material no autentica el sistema, el host, la ejecución del acceso, la destrucción, la extracción de registros ni una interrupción. No se confirma ninguna categoría, volumen o efecto sobre datos, personas, sistemas o servicios.',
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
WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09';

UPDATE incident_severity_assessments SET
	severity_level='unknown',
	functional_impact='unknown',
	information_impact='unknown',
	recoverability='unknown',
	affected_scope='unknown',
	critical_service_impact='unknown',
	public_confidence_impact='unknown',
	rationale='La DGCIM es un objetivo gubernamental sensible, pero la evidencia sólo demuestra que un actor publicó el reclamo. No se verificaron destrucción, exposición, interrupción, alcance ni recuperación; por ello la severidad observada es desconocida.',
	confidence_level='low',
	updated_at=transaction_timestamp()
WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09';

UPDATE incident_verifications SET
	has_official_statement=false,
	strongest_source_url='https://x.com/LDLP2020/status/1306948795830333442',
	missing_evidence_items='["confirmación de la DGCIM o de otra fuente oficial", "validación forense o técnica independiente", "autenticación de los sistemas y capturas", "fecha exacta y método de la supuesta operación", "prueba de destrucción, extracción, publicación o interrupción", "cadena de custodia o artefactos técnicos verificables"]'::jsonb,
	conflicting_evidence_items='[]'::jsonb,
	analyst_notes='["Un revisor Luna/xhigh/Fast auditó individualmente esta fila; Root reconstruyó y adjudicó el grafo y trató el resultado sólo como propuesta.", "Root abrió las dos fuentes almacenadas en Chromium, leyó sus cuerpos completos e inspeccionó individualmente sus nueve imágenes sustantivas. Ambas son reportes secundarios derivados del mismo material del actor y señalan falta de confirmación.", "Root cargó individualmente los tres estados X exactos expuestos por las fuentes mediante tarjetas oficiales. Los tres permanecían visibles; la publicación del 18 de septiembre contiene el reclamo de destrucción y las dos del 24 de septiembre contienen una proclama y capturas adicionales.", "Root inspeccionó individualmente las tres imágenes y el GIF de la publicación del 18 de septiembre, la proclama del 24 y sus cuatro capturas. Muestran interfaces rotuladas DGCIM o dgim.int, pero no autentican los sistemas ni prueban acceso o destrucción.", "No existe duplicado entre 360 incidentes. El reclamo de marzo de 2020 contra SEBIN, el reclamo documental de 2021 y los dos reclamos de agosto de 2024 contra DGCIM son eventos separados.", "Se conservó dgim.mil.ve: coincide con la entidad canónica compartida y con referencias históricas y del perfil oficial de DGCIM; no se sustituyó por el acrónimo dgcim.mil.ve."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/fast/cli-090-source-challenge-r11',
	updated_at=transaction_timestamp()
WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 95 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')<>1
		OR (SELECT count(*) FROM record_translations
			WHERE record_id='ldlp-dgcim-db-destruction-claim-2020-09'
				OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
				OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
				OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
				OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
				OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
				OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='ldlp-dgcim-db-destruction-claim-2020-09')
				OR record_id='ldlp-dgcim-db-destruction-claim-2020-09:CWFODsg-JlpWRdeo426o8')<>2
	THEN RAISE EXCEPTION 'Batch 95 row 90 final graph count'; END IF;
END $$;

COMMIT;
