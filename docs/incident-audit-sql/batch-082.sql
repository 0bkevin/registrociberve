\set ON_ERROR_STOP on
BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='VJP6uzzISiTQmDVWfIijq')<>1 OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='VJP6uzzISiTQmDVWfIijq')<>5 OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='VJP6uzzISiTQmDVWfIijq')<>4 THEN RAISE EXCEPTION 'Batch 82 row 83 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='VJP6uzzISiTQmDVWfIijq' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='VJP6uzzISiTQmDVWfIijq') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='VJP6uzzISiTQmDVWfIijq') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='VJP6uzzISiTQmDVWfIijq') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='VJP6uzzISiTQmDVWfIijq') OR record_id IN ((SELECT attacker_id FROM incident_attackers WHERE incident_id='VJP6uzzISiTQmDVWfIijq'),(SELECT victim_id FROM incident_victims WHERE incident_id='VJP6uzzISiTQmDVWfIijq')))<>36 THEN RAISE EXCEPTION 'Batch 82 row 83 expected 36 graph translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id IN ('audit-row83-ap-20190312','audit-row83-guardian-20190313','audit-row83-netblocks-20190313')) OR EXISTS (SELECT 1 FROM incident_chronology_events WHERE id IN ('audit-row83-claim-20190309','audit-row83-ap-20190312','audit-row83-netblocks-20190313')) THEN RAISE EXCEPTION 'Batch 82 generated ID already exists'; END IF;
END $$;

WITH deleted AS (
	DELETE FROM record_translations
	WHERE (
		record_id='VJP6uzzISiTQmDVWfIijq'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='VJP6uzzISiTQmDVWfIijq')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='VJP6uzzISiTQmDVWfIijq')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='VJP6uzzISiTQmDVWfIijq')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='VJP6uzzISiTQmDVWfIijq')
	)
	AND id NOT IN ('bwkSdiDEnfsWCTMe762I6','r5N575mzKQ3DxBxDWBQi-')
	RETURNING id
) SELECT count(*) AS row83_invalidated_translations FROM deleted;

UPDATE incident_evidence_sources SET display_order=display_order+100 WHERE incident_id='VJP6uzzISiTQmDVWfIijq';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row83-ap-20190312','VJP6uzzISiTQmDVWfIijq',1,'https://www.ksl.com/article/46509634/ap-explains-whats-behind-venezuelas-historic-blackout','AP Explains: What''s behind Venezuela''s historic blackout?','Christine Armario / Associated Press, republished by KSL',DATE '2019-03-12','March 12, 2019 at 2:15 p.m.',transaction_timestamp(),'Full live article and source media opened and read by Root on 2026-08-31 UTC after T3 Preview returned no automation host','media_report','contradiction','high',NULL,'["The nationwide blackout and its dependence on the Guri grid are established", "three engineers with direct knowledge said the operating computers were not connected to the internet and an outside cyberattack was almost impossible", "authorities had supplied no public proof of a cyberattack", "experts described poor maintenance, loss of engineers, fire and equipment failure as alternatives without claiming a definitive public forensic cause"]'::jsonb,'[{"inspection":"full live AP republication, byline, timestamp and article body read by Root","checked_at":"2026-08-31"},{"page_media":"main AP photograph shows transformer work and onlookers; second exposed KSL asset is a site placeholder, neither is technical proof","media_sha256":["bdea33f6d630bead8061c09ff97938636e2948804e782c6574af366150e93b85","0c8e70078ed669a3f6bf4f32394bf49fe2a8571e040abd5b644c3adc1f38270c"]},{"x_twitter":"no exact X/Twitter status URL appears in the article"}]'::jsonb,'Strong independent reporting and direct expert interviews, but the public article does not publish system diagrams, logs or a definitive forensic root-cause report.','Strongest independent source for the limits of the cyberattack allegation and the competing technical explanations.',transaction_timestamp(),transaction_timestamp(),NULL,'en'),
('audit-row83-netblocks-20190313','VJP6uzzISiTQmDVWfIijq',2,'https://netblocks.org/reports/progress-as-venezuela-restores-power-OxAG5Oyz','Progress as Venezuela restores power but 27% remain offline','NetBlocks',DATE '2019-03-13','Posted on March 13, 2019; updated March 14, 2019 at 4:50 PM UTC',transaction_timestamp(),'Full live report, four exact X cards and every exposed image/video attachment inspected by Root on 2026-08-31 UTC after T3 Preview returned no automation host','security_research','impact','high',NULL,'["NetBlocks measured 98% of Venezuelan connections offline after the 7 March blackout", "140 hours after onset, 73% of telecommunications infrastructure had recovered and 27% remained offline", "regional measurements showed Maracaibo, Mérida and other areas remaining severely affected", "the measurements document network and power-correlated impact; they do not prove a cyberattack against the electrical grid"]'::jsonb,'[{"inspection":"full live NetBlocks report and methodology read by Root","checked_at":"2026-08-31"},{"x_status":"1105572973954637832","account":"@netblocks","browser_verdict":"visible exact post; 119-hour recovery update and Maracaibo time-lapse","attachment_verdict":"video visibly loaded and playback time advanced; poster and time-lapse map inspected","media_sha256":["3e146928a6eb19956c8892a207440c89c23e45e8fefa8a789c06d93bc7fdda21","b68332cf69c1b8c29ef32ce19ae463237abd7f3f8baf5af7136ad25e1a96c3fc"]},{"x_status":"1105586069993648128","account":"@netblocks","browser_verdict":"visible exact post; Mérida almost entirely offline","attachment_verdict":"video visibly loaded and playback time advanced; poster inspected","media_sha256":"b89ecdd532042f886c395366fe7006781674d77092a2a5326232200d8354bdd3"},{"x_status":"1105895463356678144","account":"@netblocks","browser_verdict":"visible exact post; 140-hour update with 27% offline","attachment_verdict":"national connectivity graph inspected","media_sha256":"100b85dbd25b10806c36374c4c22dc8a70bd86ec1edf0692a7eae2c93f31c474"},{"x_status":"1106237253481914368","account":"@netblocks","browser_verdict":"visible exact post; March 14 regional-outage update","attachment_verdict":"graph image visible in exact card"}]'::jsonb,'Independent network measurements strongly establish communications impact and recovery, but connectivity measurements cannot by themselves identify the electrical failure mechanism or actor.','Primary measurement source for the scale, duration and regional pattern of the outage impact.',transaction_timestamp(),transaction_timestamp(),NULL,'en'),
('audit-row83-guardian-20190313','VJP6uzzISiTQmDVWfIijq',3,'https://www.theguardian.com/world/2019/mar/13/venezuela-blackout-what-caused-it-and-what-happens-next','Venezuela blackout: what caused it and what happens next?','Sam Jones / The Guardian',DATE '2019-03-13','Wed 13 Mar 2019 11.10 EDT; modified 11.24 EDT',transaction_timestamp(),'Full live explainer, linked exact X post and both article photographs inspected by Root on 2026-08-31 UTC after T3 Preview returned no automation host','media_report','contradiction','high',NULL,'["The outage affected at least 18 of 23 states and disrupted hospitals, transport, food preservation and daily life", "the government alleged cyber, electromagnetic and internal sabotage without publishing technical details", "engineers cited neglected infrastructure, vegetation, line failure and closed operating networks as competing explanations", "the article does not establish a definitive forensic root cause"]'::jsonb,'[{"inspection":"full live Guardian explainer, date, byline and expert passages read by Root","checked_at":"2026-08-31"},{"x_status":"1103851660743507968","account":"@marcorubio","browser_verdict":"visible exact post with text and 2:55 AM Mar 8, 2019 timestamp","attachment_verdict":"no media; quoted @madeleintlSUR post is visibly embedded and reports the government accusation"},{"page_media":"two editorial photographs inspected: a child reading by candle and Maduro at an energy-crisis meeting; neither is technical proof","media_sha256":["7b23eda8ac80bd92983a6e7f3ae00b71f5f8bb01629f27a5d97ba7122a1ee24d","717a95df8e354d07ab1e610655d235fba9d7f42b8f4dfda38a9265f9ca7b91f4"]}]'::jsonb,'High-quality independent synthesis with named experts, but it relies partly on AP interviews and does not publish a government forensic report or prove a single alternative cause.','Independent corroboration of national impact and the unresolved, disputed nature of the cyberattack claim.',transaction_timestamp(),transaction_timestamp(),NULL,'en');

UPDATE incident_evidence_sources SET
	display_order=4,
	title='Venezuela''s Maduro: Blackout due to cyber-attack, infiltrators',
	publisher_name='Al Jazeera',
	published_at=DATE '2019-03-10',
	published_at_raw='10 Mar 2019',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article and linked media opened and read by Root on 2026-08-31 UTC after T3 Preview returned no automation host',
	source_category='media_report',
	evidence_purpose='attribution',
	confidence_level='medium',
	supported_claims='["Maduro publicly attributed the national blackout and a renewed Saturday failure to an international cyberattack and internal infiltrators", "the report documents hospital and civilian impact and says 70% restoration was reportedly lost", "the opposition and US officials rejected the accusation", "the article provides no independent technical proof of a cyberattack or actor"]'::jsonb,
	traceability='[{"inspection":"full live article, date and body read by Root","checked_at":"2026-08-31"},{"page_media":"the page exposes a 2:26 Maduro report and links YouTube video 95tGzIxJ0yQ; the exact YouTube page visibly identifies that link as an unrelated Al Jazeera report about Venezuelan mental-health institutions, so it was not treated as blackout evidence"},{"x_twitter":"no exact X/Twitter status URL appears in the article"}]'::jsonb,
	uncertainty_explanation='Reliable evidence of what Maduro alleged and of reported impact, not independent evidence that a cyberattack occurred or that the alleged actors were responsible.',
	relevance_explanation='Contemporaneous report of the official cyberattack and infiltrator allegations with opposing denials.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='qEH52zJz6aXegF9R8rZgi';

UPDATE incident_evidence_sources SET
	display_order=5,
	title='Venezuela Suffers Major Power Outages After Alleged Cyber Attack',
	publisher_name='Ricardo Vaz / Venezuelanalysis',
	published_at=DATE '2019-03-10',
	published_at_raw='March 10, 2019; page updated May 20, 2023',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article and both exact embedded X cards inspected by Root on 2026-08-31 UTC after T3 Preview returned no automation host',
	source_category='media_report',
	evidence_purpose='context',
	confidence_level='medium',
	supported_claims='["The outage began at about 5 p.m. on 7 March and affected most of the country", "government officials alleged an attack on the Ardas control system and a renewed Saturday cyberattack", "the article explicitly said further evidence had not been made public", "Guaidó and Pompeo posts document political reactions, not the cause"]'::jsonb,
	traceability='[{"inspection":"full live article, author, publication date and body read by Root","checked_at":"2026-08-31"},{"x_status":"1103798495587287040","account":"@jguaido","browser_verdict":"visible exact post, 11:24 PM Mar 7, 2019; political response to outage","attachment_verdict":"no attached media exposed"},{"x_status":"1103872530450771968","account":"@SecPompeo","browser_verdict":"visible exact post, 4:18 AM Mar 8, 2019; political response denying responsibility context","attachment_verdict":"no attached media exposed"}]'::jsonb,
	uncertainty_explanation='Advocacy-oriented secondary reporting that carefully identifies the cyberattack as alleged and acknowledges the absence of public proof.',
	relevance_explanation='Useful contemporaneous timeline and political-reaction source, not technical verification.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='jGlwlAyvyr35jzgmp3oz8';

UPDATE incident_evidence_sources SET
	display_order=6,
	url='https://sputnikglobe.com/20190309/maduro-venezuela-energy-facilities-cyberattack-1073094531.html',
	title='Maduro Says One Venezuelan Energy Facility Suffered Cyber Attack on Saturday',
	publisher_name='Sputnik International',
	published_at=DATE '2019-03-09',
	published_at_raw='23:22 GMT 09.03.2019; updated 06.08.2022',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Canonical live Sputnik article and hero photograph opened and read by Root on 2026-08-31 UTC; originally stored GlobalSecurity mirror was unavailable',
	source_category='media_report',
	evidence_purpose='timeline',
	confidence_level='medium',
	supported_claims='["Maduro said that 70% restoration had been lost after another alleged cyberattack at noon on Saturday", "he accused opposition extremists of using high-technology and electromagnetic attacks", "Washington denied responsibility", "the article reports Maduro''s statements and does not independently verify the attack mechanism or actor"]'::jsonb,
	traceability='[{"inspection":"full canonical Sputnik article, timestamp and body read by Root","checked_at":"2026-08-31"},{"legacy_url":"https://www.globalsecurity.org/military/library/news/2019/03/mil-190310-sputnik01.htm","legacy_verdict":"exact stored mirror unavailable during audit; replaced by the accessible canonical original"},{"page_media":"Reuters editorial photograph of Maduro inspected; not technical evidence","media_sha256":"c7d9b53d46f93ec2d4d7b796825b7f2ca979793d7cc2b3bb8cfd9e0b92b22d0c"},{"x_twitter":"no exact X/Twitter status URL appears in the article"}]'::jsonb,
	uncertainty_explanation='Canonical version of a wire-style report of Maduro''s allegation. It verifies that the statement was made, not that a cyberattack or attribution was technically established.',
	relevance_explanation='Contemporaneous source for the claimed Saturday recurrence and reported loss of restoration progress.',
	archived_url='https://www.globalsecurity.org/military/library/news/2019/03/mil-190310-sputnik01.htm',
	language='en',
	updated_at=transaction_timestamp()
WHERE id='BALvDNzH4M2hI-fZKyLg2';

UPDATE incident_evidence_sources SET
	display_order=7,
	title='Presidente Maduro: Fueron atacados el sistema computarizado en Guri y el cerebro electrónico de Corpoelec en Caracas (+Video)',
	publisher_name='Alba Ciudad 96.3 FM',
	published_at=DATE '2019-03-11',
	published_at_raw='11 marzo, 2019',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live official-media article and exact linked YouTube page opened by Root on 2026-08-31 UTC after T3 Preview returned no automation host',
	source_category='official_statement',
	evidence_purpose='attribution',
	confidence_level='high',
	supported_claims='["Maduro officially alleged attacks against Guri''s computerized system and Corpoelec''s control systems", "he described cyber, electromagnetic and physical phases and attributed unique capability to the United States", "the page is primary evidence of the government allegation", "it supplies no reproducible technical evidence proving mechanism or actor"]'::jsonb,
	traceability='[{"inspection":"full live article and detailed official-claim text read by Root","checked_at":"2026-08-31"},{"youtube_id":"2YZMmPg1eyI","browser_verdict":"exact YouTube page visibly available with title identifying Maduro''s complete 11 March speech, publisher @Lubrio and matching description; anonymous playback blocked by YouTube bot-sign-in interstitial, so the video itself was not claimed as played"},{"x_twitter":"no exact X/Twitter status URL appears in the article"}]'::jsonb,
	uncertainty_explanation='Primary official-claim source. High confidence applies only to the fact and content of the statement; the alleged cyberattack, phases and attribution remain unverified.',
	relevance_explanation='Most detailed first-party government statement about the alleged cyberattack.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='wntm5h09WmSIjU0t8gON_';

UPDATE incident_evidence_sources SET
	display_order=8,
	title='Venezuela''s Maduro blames US “cyberattacks” for massive power outage as lights slowly turn back on',
	publisher_name='Lucia Suarez Sang / Fox News, with Associated Press',
	published_at=DATE '2019-03-11',
	published_at_raw='March 11, 2019 10:29am EDT',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article, linked 1:02 clip page and all three article photographs inspected by Root on 2026-08-31 UTC after T3 Preview returned no automation host',
	source_category='media_report',
	evidence_purpose='impact',
	confidence_level='medium',
	supported_claims='["The outage affected 22 of 23 states and disrupted hospitals, shops, communications and fuel distribution", "Maduro and defence officials alleged multiple US cyberattacks while US officials dismissed the accusation", "reported deaths remained unconfirmed in the article", "the report does not independently verify the cyberattack mechanism or actor"]'::jsonb,
	traceability='[{"inspection":"full live article, byline, timestamp and body read by Root","checked_at":"2026-08-31"},{"page_video":"linked Fox clip 6011619267001 is visibly available, dated March 8, 2019, 1:02, and describes the large outage"},{"page_media":"three Reuters/AP photographs individually inspected; they show looting aftermath, detainees and a fuel queue, not technical causation","media_sha256":["accc30a39a6efd8a4938caf1f71d93c191607c1d694929e1c31661486ba90579","575c435f18c2332844d711b7a3a5fc5bc3c736781f4210672fd843d2ed7d7db4","ee1ef4bc00e938f104ad4cc766322e86fa91afa10e682fc9d36629b54a7d21cf"]},{"x_twitter":"the article paraphrases a Maduro post but exposes no exact status URL; no post was treated as browser-verified from the quotation alone"}]'::jsonb,
	uncertainty_explanation='Useful independent impact reporting, but several death claims were explicitly unconfirmed and the cyberattack attribution is presented as a government allegation.',
	relevance_explanation='Corroborates widespread public impact and records both the allegation and official denial.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='cQvdaJOAMjoM-st8Hupu3';

UPDATE incidents SET
	title='Apagón nacional del 7 de marzo de 2019; el Gobierno denunció un ciberataque sin prueba técnica pública',
	description='El 7 de marzo de 2019 una falla de la red eléctrica dejó sin servicio a la mayor parte de Venezuela durante varios días y afectó hospitales, transporte, telecomunicaciones, agua, comercios y otros servicios dependientes. El Gobierno de Nicolás Maduro atribuyó el apagón y fallas posteriores a ataques cibernéticos, electromagnéticos y físicos contra Guri y Corpoelec, a infiltrados, a la oposición y a Estados Unidos. Las fuentes públicas inspeccionadas no incluyen registros, peritajes ni otra prueba técnica reproducible de esas afirmaciones. Ingenieros entrevistados por Associated Press y The Guardian cuestionaron la viabilidad de un ataque remoto y señalaron redes de control cerradas, falta de mantenimiento, pérdida de personal, vegetación, incendios y fallas de transmisión como explicaciones alternativas; tampoco existe en las fuentes un informe forense público que establezca de forma definitiva una única causa. El registro se conserva por el impacto nacional de disponibilidad y por la relevancia de la denuncia cibernética, siempre identificada como disputada y no verificada.',
	updated_at=transaction_timestamp()
WHERE id='VJP6uzzISiTQmDVWfIijq';

UPDATE incident_date_summaries SET probable_start_date=DATE '2019-03-07',publicly_reported_at=DATE '2019-03-07',attacker_claimed_at=NULL,ransom_deadline=NULL,official_statement_date=DATE '2019-03-07',primary_timeline_date=DATE '2019-03-07',best_estimated_incident_date_confidence='high',updated_at=transaction_timestamp() WHERE incident_id='VJP6uzzISiTQmDVWfIijq';

UPDATE incident_chronology_events SET sequence=sequence+100 WHERE incident_id='VJP6uzzISiTQmDVWfIijq';
UPDATE incident_chronology_events SET sequence=1,occurred_at=DATE '2019-03-07',event_date_raw='7 March 2019, approximately 16:55 local time',event_type='other',description='Comenzó una falla eléctrica de alcance nacional asociada al sistema de Guri. Las fuentes confirman el apagón, pero no establecen mediante un peritaje público una causa técnica única.',updated_at=transaction_timestamp() WHERE id='E-onlX4HGc4nCek-68qw0';
UPDATE incident_chronology_events SET sequence=2,occurred_at=DATE '2019-03-08',event_date_raw='Government statements reported March 7–8, 2019',event_type='claim',description='Funcionarios venezolanos atribuyeron el apagón a sabotaje y a un supuesto ciberataque contra el sistema de control de Guri, señalando a Estados Unidos y a la oposición sin publicar evidencia técnica reproducible.',updated_at=transaction_timestamp() WHERE id='abMAeldO6bIDNCq0sPgNf';
INSERT INTO incident_chronology_events (id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at) VALUES ('audit-row83-claim-20190309','VJP6uzzISiTQmDVWfIijq',3,DATE '2019-03-09','Maduro statement reported at 23:22 GMT 09.03.2019','claim','Maduro afirmó que, tras recuperar el servicio en 70% del territorio, otro supuesto ciberataque al mediodía interrumpió el progreso. La fuente documenta la declaración, no el mecanismo.',transaction_timestamp(),transaction_timestamp());
UPDATE incident_chronology_events SET sequence=4,occurred_at=DATE '2019-03-10',event_date_raw='Al Jazeera publication: 10 Mar 2019',event_type='disclosure',description='La oposición y funcionarios estadounidenses rechazaron la acusación; la cobertura señaló que corrupción y mala gestión eran explicaciones alternativas y que no se había presentado prueba técnica pública.',updated_at=transaction_timestamp() WHERE id='deQ8TukJch2JipfDH-DBF';
UPDATE incident_chronology_events SET sequence=5,occurred_at=DATE '2019-03-11',event_date_raw='Official speech on 11 March 2019',event_type='claim',description='Maduro detalló una denuncia de varias fases —cibernética, electromagnética y física— contra los sistemas de Guri y Corpoelec y atribuyó capacidad a Estados Unidos; la declaración no incluyó evidencia técnica reproducible.',updated_at=transaction_timestamp() WHERE id='OsGTqckjnXAVZxPwo4qVh';
INSERT INTO incident_chronology_events (id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at) VALUES ('audit-row83-ap-20190312','VJP6uzzISiTQmDVWfIijq',6,DATE '2019-03-12','Associated Press publication: March 12, 2019','publication','Associated Press publicó entrevistas con ingenieros que cuestionaron un ataque remoto y describieron redes cerradas, mantenimiento deficiente, incendios y fallas de equipos como alternativas; las autoridades no habían aportado prueba pública.',transaction_timestamp(),transaction_timestamp());
INSERT INTO incident_chronology_events (id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at) VALUES ('audit-row83-netblocks-20190313','VJP6uzzISiTQmDVWfIijq',7,DATE '2019-03-13','NetBlocks report posted March 13 and updated March 14, 2019','update','NetBlocks informó que 140 horas después del inicio se había recuperado 73% de la infraestructura de telecomunicaciones y 27% seguía desconectada; sus mediciones documentan impacto, no la causa del fallo eléctrico.',transaction_timestamp(),transaction_timestamp());

UPDATE incident_attackers SET incident_role='unknown',observed_summary='El Gobierno venezolano acusó públicamente a Estados Unidos, a la oposición y a infiltrados internos. Ninguna fuente inspeccionada aporta evidencia técnica pública que identifique al operador de un ciberataque; por ello el actor permanece desconocido y las acusaciones se registran solo como atribución oficial disputada.',attribution_confidence='unknown',attribution_basis=NULL,claim_source_id=NULL,updated_at=transaction_timestamp() WHERE incident_id='VJP6uzzISiTQmDVWfIijq' AND attacker_id='UFclUDqtixWulbmulGaQ-';

UPDATE incident_classifications SET category='availability',subcategory='national_power_outage_disputed_cyberattack_claim',confidence_level='medium',rationale='La indisponibilidad eléctrica nacional y sus efectos están ampliamente documentados. La dimensión cibernética es una denuncia oficial sin prueba técnica pública y es cuestionada por ingenieros; la confianza media corresponde a conservar el caso como incidente de disponibilidad con alegación cibernética disputada, no a validar la alegación.',source_id='audit-row83-ap-20190312',updated_at=transaction_timestamp() WHERE id='b0ff7cc0-5d8e-44f9-9861-bbe26cf76ce6';
UPDATE incident_vectors SET vector='unknown',vector_detail='El Gobierno alegó ataques cibernéticos, electromagnéticos y físicos, pero no publicó indicadores, registros, malware, punto de acceso ni una cadena técnica reproducible. Ingenieros señalaron que los sistemas de operación estaban en redes cerradas. El vector permanece desconocido.',confidence_level='unknown',source_id='audit-row83-ap-20190312',updated_at=transaction_timestamp() WHERE id='3a4c3eb4-d8b7-47a5-929c-c0ce7accf979';

UPDATE incident_impacts SET exfiltration_claimed=false,exfiltration_confirmed=NULL,data_leak_confirmed=NULL,contains_payment_data=NULL,contains_personal_data=NULL,contains_credentials=NULL,affected_system_types='["servicio eléctrico nacional", "telecomunicaciones y servicios dependientes de la electricidad"]'::jsonb,exposed_data_types='[]'::jsonb,exposed_file_types='[]'::jsonb,exposed_record_count=NULL,affected_person_count=NULL,impact_description='El apagón interrumpió el servicio eléctrico en gran parte del país y afectó hospitales, transporte, telecomunicaciones, agua, comercios, combustible y otros servicios. NetBlocks midió 98% de las conexiones fuera de línea al inicio y 27% aún desconectadas 140 horas después. Esas cifras miden conectividad asociada al apagón y no prueban un ataque cibernético. No existe evidencia pública inspeccionada de extracción, filtración o alteración de datos.',service_disrupted=true,estimated_downtime_hours=NULL,financial_impact=NULL,financial_impact_currency=NULL,cve_ids='[]'::jsonb,confidentiality_impacted=NULL,integrity_impacted=NULL,availability_impacted=true,data_impacted=NULL,people_impacted=true,systems_impacted=true,money_impacted=NULL,service_availability_impacted=true,updated_at=transaction_timestamp() WHERE incident_id='VJP6uzzISiTQmDVWfIijq';

UPDATE incident_severity_assessments SET severity_level='emergency',functional_impact='denial_critical',information_impact='unknown',recoverability='extended',affected_scope='national',critical_service_impact='disrupted',public_confidence_impact='severe',rationale='La interrupción nacional de electricidad y servicios críticos está confirmada y justifica severidad de emergencia. Esa valoración se basa en el impacto, no en validar el mecanismo cibernético ni la atribución, que permanecen sin prueba técnica pública.',confidence_level='high',updated_at=transaction_timestamp() WHERE incident_id='VJP6uzzISiTQmDVWfIijq';

UPDATE incident_verifications SET has_official_statement=true,strongest_source_url='https://www.ksl.com/article/46509634/ap-explains-whats-behind-venezuelas-historic-blackout',missing_evidence_items='["informe forense público del sistema eléctrico con registros, indicadores y cadena de custodia", "evidencia reproducible del supuesto acceso o ataque a sistemas de control", "prueba técnica que identifique a Estados Unidos, la oposición o infiltrados como operador", "determinación oficial e independiente de una causa raíz única", "cifras verificadas de mortalidad y pérdidas económicas atribuibles al apagón"]'::jsonb,conflicting_evidence_items='["el Gobierno alegó fases cibernéticas, electromagnéticas y físicas, mientras ingenieros entrevistados señalaron redes de operación cerradas y falta de viabilidad para un ataque remoto", "autoridades atribuyeron el incidente a Estados Unidos y la oposición sin publicar pruebas; ambos rechazaron la acusación", "incendio, vegetación, mantenimiento deficiente, pérdida de personal y fallas de transmisión aparecen como alternativas, pero las fuentes públicas no establecen de forma definitiva una sola causa", "las mediciones de NetBlocks confirman el impacto y la recuperación de conectividad, no el mecanismo del apagón"]'::jsonb,analyst_notes='["Un owner Luna/xhigh/Fast y un source helper Luna/xhigh/Fast revisaron individualmente el incidente; Root reconstruyó el grafo, abrió cada fuente y adjudicó cada campo.", "T3 Preview fue intentado primero y devolvió que no había host de automatización; Root usó Chromium real como respaldo para las tarjetas exactas X y páginas de video.", "Root renderizó los estados exactos de @jguaido, @SecPompeo, @marcorubio y cuatro estados de @netblocks; leyó cuenta, texto y hora, e inspeccionó cada adjunto expuesto. Los dos videos de NetBlocks cargaron y avanzaron en reproducción.", "El enlace YouTube de Alba Ciudad muestra la página exacta de la alocución del 11 de marzo, pero YouTube bloqueó la reproducción anónima con un intersticial; el enlace YouTube de Al Jazeera corresponde a un video no relacionado sobre instituciones de salud mental.", "La URL espejo de GlobalSecurity no fue accesible y se corrigió a la versión canónica visible de Sputnik, conservando la URL anterior en archived_url y trazabilidad.", "No se encontraron duplicados entre los 360 incidentes. Los registros posteriores sobre Corpoelec corresponden a hechos de 2026 y no a este apagón."]'::jsonb,review_recommendation='retain_with_corrections',verified_at=transaction_timestamp(),verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-083-r5;source-helper:gpt-5.6-luna/xhigh/cli-083-source-r6',updated_at=transaction_timestamp() WHERE incident_id='VJP6uzzISiTQmDVWfIijq';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 82 dangling refs'; END IF;
END $$;

COMMIT;
