BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='vnNnWMyZEUs-2cdl6WPkO')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO')<>2
	THEN RAISE EXCEPTION 'Batch 90 row 92 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='vnNnWMyZEUs-2cdl6WPkO' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO'))<>40
	THEN RAISE EXCEPTION 'Batch 90 row 92 expected 40 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='vnNnWMyZEUs-2cdl6WPkO'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO');

UPDATE incident_evidence_sources SET
	display_order=1,
	title='Bandidos at large: A spying campaign in Latin America',
	publisher_name='ESET Research / WeLiveSecurity',
	published_at=DATE '2021-07-07',
	published_at_raw='Visible byline/date: Matías Porolli and Fernando Tavella, 7 July 2021',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 24,394-character technical report and all 15 substantive report images inspected in a real browser by Root on 2026-09-01 UTC',
	source_category='security_research',
	evidence_purpose='primary',
	confidence_level='high',
	supported_claims='["ESET documented an active Bandidos campaign using Bandook against corporate networks in Spanish-speaking countries, active since at least 2015", "ESET reported 90% of its campaign detections in Venezuela and more than 200 malware-dropper detections there during 2021", "ESET telemetry indicated interests spanning manufacturing, construction, healthcare, software services and retail but did not identify a specific vertical or any named organization", "ESET analyzed the PDF-link-compressed-archive delivery chain and Bandook execution, persistence, command-and-control and exfiltration behavior", "the report documents malware capabilities and sample behavior but does not publish a unique victim count or victim-specific impact"]'::jsonb,
	traceability='[{"inspection":"full live page rendered and read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"7180eb3c2af481acca09583718a92d2c9f4ae18ec260e8049fbedeb51a281ff2"},{"media":"hero plus Figures 1-14 individually inspected; figures show the attack chain, example lure email/PDFs, registry and code analysis, packet captures and malicious Chrome extension","sha256":["b9f9187da75576e0b8529a1767268cb421927565c8a4386c8011dd7f4006f62c","30dfcafacfab5a245df61303a729b7e567a2f9a509f4ff4e3bcbbacbd13f62c4","77316452c5b0e743bf274e8a783f307fb1b8ece6ef68bfccf897fbc8d03ca9e0","0b1dd55ac4de968035d762dc35621c4e90a48d1c4531e35c775589cbe4dea004","87b9122f3c7231d638d569c908a818ac7d0fc9e2e5a10e37586cd5d2bc72db9e","1d29fe58084a1a4e126579a21b9fdabe965d6c226ee0c01188467a1b9a6ee227","11324f4812a00a8836ea053ca1e107a9aa602402aad8fe0eecf45dc16f55e64e","be480682f68a562efd851f1ac88dfe569b4648f04b855cfe3da289b48ec979aa","ee165356b95e83b0a2357fca742e7ccc50e79fb5a187fedadc5ff595054b934e","d4c6acc76d53db06bf967a21109afba865251c958db2149c940473fa19502c1f","cc9c53e80f1f30a479ee070732fe52b485259973da5a8f7c776e5286dd03880a","46d0532b08c9f61c44f5926491d0b1f39a93b3f275e5dfcd329a03ee206759d5","1196ccfe94754c8b0ff5b76ff94ece71ed9f9ecb07236e93dd656fc3e9a52419","0181cf72e4b4910b975d7752f237444b85cad0fd40ed58a8e184e351212eed7b","470ef68107236404f78e7f7a0be465dd7ea6fdbb07e82d1b9cc6ab07b60925ff"]},{"x_check":"no exact status URL or status ID appears in the article; generic ESET profile/share links were not evidence"}]'::jsonb,
	uncertainty_explanation='ESET telemetry and reverse engineering are strong campaign evidence. A detection is not necessarily a successful compromise or a unique victim; no Venezuelan organization, affected-person count, victim-specific data loss or outage is identified.',
	relevance_explanation='Primary technical source for the campaign name, Venezuelan concentration, chronology, delivery chain, analyzed behavior and limitations.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='Ylhk4iO4N9YM2jm6vVkGJ';

UPDATE incident_evidence_sources SET
	display_order=2,
	title='ESET Research discovers Bandidos, a new spying campaign in Venezuela',
	publisher_name='ESET Newsroom',
	published_at=DATE '2021-07-07',
	published_at_raw='Visible dateline: Bratislava, 7 July 2021',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 6,766-character official newsroom page rendered and read by Root on 2026-09-01 UTC; no substantive image loaded in the browser DOM',
	source_category='official_statement',
	evidence_purpose='context',
	confidence_level='high',
	supported_claims='["ESET officially announced its Bandidos research and repeated that 90% of ESET telemetry detections were in Venezuela", "ESET reported more than 200 dropper detections in Venezuela in 2021 and said that it could not identify a specific vertical", "the newsroom summary describes the PDF-link-archive delivery chain and credential-retrieval functionality", "this is the same publisher and underlying investigation as the WeLiveSecurity report, not independent corroboration"]'::jsonb,
	traceability='[{"inspection":"exact /in/ newsroom URL visibly rendered and read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"a9823620f5dd36e053d9795e0c1d0563058dfea4da3c4183ff13e00928e007b2"},{"media":"no substantive image loaded in the rendered DOM"},{"x_check":"no exact status URL or status ID appears; generic ESET Research profile link was excluded"}]'::jsonb,
	uncertainty_explanation='Authoritative for ESET''s own announcement, but dependent on the same ESET investigation and not evidence of a named victim or victim-specific impact.',
	relevance_explanation='Useful official summary and dateline; retained as same-publisher context rather than an independent source.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='fPzWBTPELp9pLnLh5PMG9';

UPDATE incident_evidence_sources SET
	display_order=3,
	title='Experts Uncover Malware Attacks Targeting Corporate Networks in Latin America',
	publisher_name='The Hacker News / Ravie Lakshmanan',
	published_at=DATE '2021-07-08',
	published_at_raw='Visible byline/date: Ravie Lakshmanan, 8 July 2021',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 5,209-character article and both substantive incident images inspected in a real browser by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='context',
	confidence_level='medium',
	supported_claims='["Secondary reporting accurately summarizes ESET''s Bandidos/Bandook disclosure, Venezuelan focus and PDF-to-archive delivery chain", "the article repeats malware capabilities and ESET researcher statements", "it contributes no independent telemetry, named victim, forensic artifact or victim-impact confirmation"]'::jsonb,
	traceability='[{"inspection":"full live page rendered and read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"0a38d17e4d4a7a01a9266d32073f6eebeee2a6ebb0188b7ab4b7cde88957ed24"},{"media":"article hero and embedded ESET attack-chain/Chrome-extension figures individually inspected; both are derivative or illustrative","sha256":["692c12ebe461ec7cad7865530df8370debf0b1a1a046a20f529d6a5319ed6829","585018e7803471666e1a5527ae77291e2fc70d50a0aa585790cd88ed53e2522b"]},{"x_check":"no exact status URL or status ID appears; profile/share links were excluded"}]'::jsonb,
	uncertainty_explanation='Independent publisher but wholly derivative of ESET for this campaign. The remaining large images on the current page are advertising or unrelated current-content cards, not incident evidence.',
	relevance_explanation='Retained for contemporaneous secondary context and the corrected 8 July publication date, not as independent technical corroboration.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='A4KZK30OOqnSufUJ9Tkg-';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row92-proofpoint-ta2721-20210719','vnNnWMyZEUs-2cdl6WPkO',4,'https://www.proofpoint.com/us/blog/threat-insight/new-threat-actor-uses-spanish-language-lures-distribute-seldom-observed-bandook','New Threat Actor Uses Spanish Language Lures to Distribute Seldom Observed Bandook Malware','Proofpoint Threat Research',DATE '2021-07-19','Visible byline/date: Joe Wise, Konstantin Klinger, Selena Larson and Proofpoint Threat Research Team, 19 July 2021 14:34 UTC',transaction_timestamp(),'Full live 15,176-character technical report and all four substantive figures inspected in a real browser by Root on 2026-09-01 UTC','security_research','corroborating','medium',NULL,'["Proofpoint independently observed TA2721 delivering Bandook through Spanish-language PDF-link-encrypted-RAR chains during 2021", "Proofpoint observed South American, often Venezuelan or Mexican, company impersonation and published a Caracas-themed sample and independent infrastructure/hashes", "Proofpoint says ESET first published details of the malware used by this group", "Proofpoint does not independently validate ESET''s 90% or more-than-200 figures, and the evidence does not justify replacing the unknown operator with TA2721 across the historical Bandidos campaign"]'::jsonb,'[{"inspection":"full live page rendered and read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"9c478f51bb3ea971958bee26f942ae52a92e5de60990413853136e9d00a35f28"},{"media":"four substantive lure and attack-chain figures individually inspected","sha256":["4aa391a1cb3e95671d115e259811a861d31bbbf6c433e23dce7521cf25bfc718","e73fc137c2bf860bb6d38e212eafea2df1730c16731badf2c6cad6e0ad5b4ee0","757c87ef619c5335b4d3c99726b98232647064878b07d1878d74f822734fdc76","35e0c0644c164307af91b69df1db79e559762db52d449ac65d8c0fa85e5b1014"]},{"x_check":"no exact status URL or status ID appears in the report"}]'::jsonb,'Primary independent telemetry for closely related 2021 Bandook delivery. It does not name a successfully compromised Venezuelan organization or prove that TA2721 operated every Bandidos sample since 2015.','Independent technical corroboration for tradecraft and Venezuelan relevance, carefully bounded against identity conflation.',transaction_timestamp(),transaction_timestamp(),NULL,'en'),
('audit-row92-eset-ioc-bandook','vnNnWMyZEUs-2cdl6WPkO',5,'https://github.com/eset/malware-ioc/tree/master/bandook','Bandidos At Large — Indicators of Compromise','ESET Research (GitHub)',DATE '2021-07-05','Git commit 50b9fd4 authored 2021-07-05T14:23:02Z and committed 2021-07-05T14:27:26Z by ESET Research',transaction_timestamp(),'Full live repository directory and rendered README inspected in a real browser by Root on 2026-09-01 UTC','public_record','corroborating','high',NULL,'["ESET published reproducible Bandidos/Bandook sample hashes, detection names, IP addresses and domains", "the repository explicitly links the indicators to ESET''s analysis targeting Venezuela", "the IOC set improves technical traceability but remains part of the same ESET investigation and identifies no victim"]'::jsonb,'[{"inspection":"full live GitHub directory and README visibly rendered and read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"6a918a6da731e7b50a09fe398d6340309d333c9b0d78352477fdf051b53a7797"},{"commit":"50b9fd4c25c1acd7c55627eb1578b700ca1a3fc9","commit_identity":"ESET Research / eset-research","api_metadata_checked":"2026-09-01"},{"media":"no substantive image in the repository page"},{"x_check":"no exact status URL or status ID appears"}]'::jsonb,'Primary technical artifact but same-publisher support; indicators do not establish installation, exfiltration or impact at a named Venezuelan organization.','Adds exact reproducible indicators and publication provenance for the ESET analysis.',transaction_timestamp(),transaction_timestamp(),NULL,'en');

UPDATE incidents SET
	title='ESET documentó la campaña de espionaje «Bandidos» con Bandook; el 90 % de sus detecciones de 2021 se concentró en Venezuela',
	description='El 7 de julio de 2021, ESET publicó una investigación sobre «Bandidos», una campaña activa desde al menos 2015 que utilizaba variantes del RAT Bandook contra redes corporativas de países hispanohablantes. ESET informó que el 90 % de sus detecciones de la campaña se concentró en Venezuela y que registró allí más de 200 detecciones de droppers durante 2021. Su telemetría mostró intereses en manufactura, construcción, salud, servicios de software y comercio minorista, pero no identificó una organización ni un número de víctimas únicas. La cadena analizada usaba correos con PDF, enlaces y archivos comprimidos; las muestras podían persistir, comunicarse con C2, transmitir información del sistema y exfiltrar credenciales mediante una extensión maliciosa. Esos comportamientos técnicos y capacidades no demuestran por sí solos exfiltración o impacto en una víctima venezolana concreta. Proofpoint observó independientemente actividad Bandook relacionada en 2021, pero no valida las cifras de ESET ni permite atribuir toda la campaña histórica a TA2721.',
	updated_at=transaction_timestamp()
WHERE id='vnNnWMyZEUs-2cdl6WPkO';

UPDATE incident_date_summaries SET
	probable_start_date=DATE '2015-01-01',
	publicly_reported_at=DATE '2021-07-07',
	attacker_claimed_at=NULL,
	ransom_deadline=NULL,
	official_statement_date=NULL,
	primary_timeline_date=DATE '2021-07-07',
	best_estimated_incident_date_confidence='low',
	updated_at=transaction_timestamp()
WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO';

UPDATE incident_chronology_events SET sequence=3,occurred_at=DATE '2021-07-07',event_date_raw='Visible ESET publication date: 7 July 2021',event_type='disclosure',description='ESET publicó su investigación técnica de la campaña «Bandidos», con el 90 % de sus detecciones concentrado en Venezuela, y detalló la cadena de entrega y el comportamiento de Bandook.',updated_at=transaction_timestamp() WHERE id='Ukm-gKN_YChhqIQOxxHCn';
UPDATE incident_chronology_events SET sequence=2,occurred_at=DATE '2021-01-01',event_date_raw='Más de 200 detecciones de droppers durante 2021; ESET no publicó las fechas individuales',event_type='discovery',description='ESET registró más de 200 detecciones de droppers en Venezuela durante 2021. La cifra corresponde a detecciones de telemetría, no a víctimas únicas ni a compromisos exitosos confirmados.',updated_at=transaction_timestamp() WHERE id='scrjuKQGFKxDAUxmlQbBa';
INSERT INTO incident_chronology_events (id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at) VALUES
('audit-row92-chronology-2015-lower-bound','vnNnWMyZEUs-2cdl6WPkO',1,DATE '2015-01-01','ESET sitúa actividad de Bandidos desde al menos 2015; día y mes son marcadores de un límite anual','discovery','La revisión retrospectiva de ESET vinculó muestras con identificadores de campaña de enero y junio de 2015 y situó la actividad de «Bandidos» desde al menos ese año.',transaction_timestamp(),transaction_timestamp());

UPDATE victims SET name='Redes corporativas en Venezuela (organizaciones no identificadas)',entity_sector='unknown',industry='múltiples redes corporativas',organization_type='unknown',victim_kind='organization',criticality='unknown',public_service=false,updated_at=transaction_timestamp() WHERE id='CBuijq9Vgz1LNmuOOUfgI';
UPDATE incident_victims SET name='Redes corporativas en Venezuela (organizaciones no identificadas)',sector='unknown',industry='múltiples redes corporativas',organization_type='unknown',victim_kind='organization',criticality='unknown',public_service=false,incident_victim_role='direct_victim',updated_at=transaction_timestamp() WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO' AND victim_id='CBuijq9Vgz1LNmuOOUfgI';

UPDATE incident_attackers SET incident_role='unknown',observed_summary='ESET denominó «Bandidos» a la campaña por el malware y el ámbito geográfico; no atribuyó públicamente una organización, persona o Estado. Proofpoint relacionó actividad Bandook de 2021 con TA2721, pero esa observación no identifica al operador de toda la campaña desde 2015.',observed_malware_type='remote access trojan',observed_malware_family='Bandook',observed_variant='Bandidos campaign samples',attribution_confidence='unknown',attribution_basis=NULL,claim_source_id=NULL,updated_at=transaction_timestamp() WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO' AND attacker_id='ypR_YWvGSJJY-o5u3hwZL';

UPDATE incident_classifications SET category='malicious_code',subcategory='spyware_remote_access_trojan',confidence_level='high',rationale='ESET analizó muestras Bandook de la campaña «Bandidos», su persistencia, comunicación C2, comandos de vigilancia y extensión maliciosa de Chrome; publicó indicadores reproducibles.',source_id='Ylhk4iO4N9YM2jm6vVkGJ',updated_at=transaction_timestamp() WHERE id='76a62462-c27a-4a59-87cd-b64e4edcc956';
UPDATE incident_vectors SET vector='email_phishing',vector_detail='ESET y, de forma independiente para actividad Bandook relacionada de 2021, Proofpoint documentaron correos en español con PDF que enlazaban a un archivo comprimido protegido con contraseña y a un dropper. Esto describe la cadena observada, no confirma ejecución en cada detección.',confidence_level='high',source_id='Ylhk4iO4N9YM2jm6vVkGJ',updated_at=transaction_timestamp() WHERE id='fa3e257e-2b0a-429d-aa66-498480a5ec43';

UPDATE incident_impacts SET exfiltration_claimed=true,exfiltration_confirmed=NULL,data_leak_confirmed=NULL,contains_payment_data=NULL,contains_personal_data=NULL,contains_credentials=NULL,affected_system_types='["redes corporativas y equipos Windows observados en telemetría de ESET; organizaciones no identificadas"]'::jsonb,exposed_data_types='[]'::jsonb,exposed_file_types='[]'::jsonb,exposed_record_count=NULL,affected_person_count=NULL,impact_description='ESET analizó muestras capaces de transmitir información básica del sistema y de exfiltrar credenciales introducidas en formularios mediante una extensión maliciosa. También registró más de 200 detecciones de droppers en Venezuela durante 2021. No publicó una víctima nominal, un recuento de organizaciones únicas ni prueba víctima-por-víctima de ejecución, exfiltración, filtración, interrupción o pérdida financiera.',service_disrupted=false,estimated_downtime_hours=NULL,financial_impact=NULL,financial_impact_currency=NULL,cve_ids='[]'::jsonb,confidentiality_impacted=NULL,integrity_impacted=NULL,availability_impacted=NULL,data_impacted=NULL,people_impacted=NULL,systems_impacted=NULL,money_impacted=NULL,service_availability_impacted=NULL,updated_at=transaction_timestamp() WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO';

UPDATE incident_severity_assessments SET severity_level='medium',functional_impact='unknown',information_impact='suspected',recoverability='unknown',affected_scope='cross_sector',critical_service_impact='unknown',public_confidence_impact='unknown',rationale='La campaña y el comportamiento técnico de Bandook están sólidamente documentados y la telemetría abarca varios sectores venezolanos, pero no hay víctimas nominales, recuento de organizaciones, impacto operativo ni exposición de datos confirmada para una víctima concreta.',confidence_level='medium',updated_at=transaction_timestamp() WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO';

UPDATE incident_verifications SET has_official_statement=false,strongest_source_url='https://www.welivesecurity.com/2021/07/07/bandidos-at-large-spying-campaign-latin-america/',missing_evidence_items='["organizaciones venezolanas nominales y número de víctimas únicas", "metodología y denominador completos de la telemetría de detecciones", "confirmación víctima-por-víctima de ejecución e infección", "datos efectivamente exfiltrados de una víctima venezolana", "impacto operativo, financiero o de disponibilidad", "identidad o atribución técnica del operador"]'::jsonb,conflicting_evidence_items='["ESET describe comportamiento de exfiltración en las muestras analizadas, pero no publica confirmación de exfiltración para una víctima venezolana identificada", "la nota de The Hacker News está fechada el 8 de julio, no el 7 almacenado originalmente", "dos de las tres fuentes originales pertenecen a ESET y la tercera deriva de ESET; no son tres confirmaciones independientes", "Proofpoint atribuye actividad Bandook relacionada de 2021 a TA2721, pero no demuestra que ese actor operara toda la campaña Bandidos desde 2015"]'::jsonb,analyst_notes='["Un owner Luna/xhigh/Fast y dos source/challenge helpers Luna/xhigh/Fast revisaron individualmente esta fila; Root trató cada resultado como propuesta y volvió a reconstruir el grafo.", "Root renderizó y leyó completos los tres URL almacenados, Proofpoint y el repositorio IOC de ESET. Los cinco quedaron documentados fuente por fuente con alcance y dependencia editorial.", "Root inspeccionó individualmente el héroe y las Figuras 1-14 de ESET, las cuatro figuras técnicas de Proofpoint y las dos imágenes sustantivas de The Hacker News. Las figuras sustentan la cadena y el análisis de muestras, no víctimas nominales.", "Ninguna fuente adjunta contiene un URL /status/ ni un identificador exacto de X/Twitter; sólo hay perfiles y enlaces genéricos para compartir, que no se usaron como evidencia.", "No existe otro registro Bandidos/Bandook entre los 360 incidentes. Campañas históricas que emplearon la misma familia de malware son comparadores técnicos, no duplicados."]'::jsonb,review_recommendation='retain_with_corrections',verified_at=transaction_timestamp(),verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-092;source-helper:gpt-5.6-luna/xhigh/cli-092-source-r6;challenge:gpt-5.6-luna/xhigh/cli-092-source-r9',updated_at=transaction_timestamp() WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 90 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO')<>5
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO')<>3
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO')<>1
		OR (SELECT count(*) FROM record_translations WHERE record_id='vnNnWMyZEUs-2cdl6WPkO' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='vnNnWMyZEUs-2cdl6WPkO'))<>6
	THEN RAISE EXCEPTION 'Batch 90 row 92 final graph count'; END IF;
END $$;

COMMIT;
