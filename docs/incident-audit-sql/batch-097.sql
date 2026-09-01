BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='vk4PihG4SEcsLET7wuBhN')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='vk4PihG4SEcsLET7wuBhN')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='vk4PihG4SEcsLET7wuBhN')<>1
	THEN RAISE EXCEPTION 'Batch 97 row 98 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='vk4PihG4SEcsLET7wuBhN'
			OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
			OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
			OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
			OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
			OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
			OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
			OR record_id='vk4PihG4SEcsLET7wuBhN:qUWRkKfgLsW0CgDA8Z5cT')<>31
	THEN RAISE EXCEPTION 'Batch 97 row 98 expected 31 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='vk4PihG4SEcsLET7wuBhN'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
	OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
	OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='vk4PihG4SEcsLET7wuBhN');

UPDATE incidents SET
	title='Fuentes públicas listaron a UNEXCA como presunta víctima de Bl@Ckt0r (diciembre de 2021)',
	description='El 13 de diciembre de 2021, Cybercrimeinfo publicó una tabla que asociaba unexca.edu.ve con Bl@Ckt0r. Ransomware.live registra que descubrió el 30 de diciembre un listado de “unexca-edu-ve” bajo Blacktor, y Libre Expression informó al día siguiente que UNEXCA era un objetivo con una demanda alegada de 30.000 dólares y datos de identidad visibles. Un informe de 360CERT publicado en enero de 2022 identifica a Bl@ckt0r como una nueva familia de doble extorsión y, por separado, incluye “Unexca.edu.ve” en una tabla de organizaciones, pero no vincula esa fila con Bl@ckt0r. Las fuentes documentan listados o alegaciones públicas; no confirman intrusión, ejecución de ransomware, cifrado, exfiltración, publicación de datos, interrupción ni pérdida material. No se localizó declaración de UNEXCA, artefacto original verificable del actor, muestra autenticada, telemetría o informe forense. Las cifras previas de 14 GB y más de 11.000 documentos carecían de respaldo visible y se retiraron.',
	updated_at=transaction_timestamp()
WHERE id='vk4PihG4SEcsLET7wuBhN';

UPDATE incident_evidence_sources SET
	url='https://www.ccinfo.nl/menu-nieuws-trends/cyberaanvallen-weekoverzichten/797160_overzicht-cyberaanvallen-week-49-2021',
	title='Overzicht cyberaanvallen week 49-2021',
	publisher_name='Cybercrimeinfo.nl / Peter Lahousse',
	published_at=DATE '2021-12-13',
	published_at_raw='Visible publication time: 2021-12-13 15:00; NewsArticle JSON-LD datePublished/dateModified: 2021-12-13',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full exact live article, target table row, all substantive images and all three exposed exact X cards inspected by Root in T3 collaborative browser on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	language='nl',
	supported_claims='["The contemporaneous weekly table contains the exact row Unexca.edu.ve | Bl@ckt0r | unexca.edu.ve | Venezuela", "the page was published on 13 December 2021", "the table establishes a public listing association but provides no original actor artifact, victim statement, telemetry, data sample, encryption evidence or operational impact"]'::jsonb,
	traceability='[{"inspection":"full live page and target table row visibly rendered and read by Root","checked_at":"2026-09-01"},{"publisher":"Peter Lahousse / Cybercrimeinfo.nl","date":"2021-12-13","source_note":"page identifies sources as Diverse and anonymous tipsters"},{"media":"six substantive page images individually inspected; all concern the weekly roundup, Volvo, BlackCat, Nordic Choice or Abiom and none concerns UNEXCA","sha256":["a842cf256b22536838f7c71822b137246f32d839e014223fa01e221a082a9e58","bdeeba291a40b2a7ff83120aff947c52ff94f2e56bbe283d22a8a30bca9c9422","9aa9b8eb204672cd20599a199417c6a548c979e83a21033b315dc9392a8aedb1","7c990d89a672bb9e38a7fe9391d4e44f89094084637ef6902505f05118542a8a","5746a969f5df260968aef8bfb630bfeb3b998928371fb76133baa04c8ee4601e","cce981fea5a4a6711ed245aad8dd9bce3a0981ca996374528afe99c564beff89"]},{"x_check":"official browser embeds for 1468713125457371139 and 1467264298237972484 visibly rendered; 1467523631437828099 visibly returned Not found; all are unrelated BlackCat, Cerber or SPAR context and excluded"}]'::jsonb,
	uncertainty_explanation='The page is a secondary monitoring roundup, cites diverse/anonymous sources and may derive from ransomware-site monitoring. It does not independently validate the underlying event.',
	relevance_explanation='Retained as the earliest directly accessible target-specific public listing located, not as proof that UNEXCA was compromised.',
	updated_at=transaction_timestamp()
WHERE id='vuCPS4SO_itwO5xfasWR9';

UPDATE incident_evidence_sources SET
	title='Ransomware.live — Victim: unexca-edu-ve',
	publisher_name='Ransomware.live',
	published_at=DATE '2021-12-30',
	published_at_raw='Visible discovery timestamp: 2021-12-30 10:10 UTC; visible estimated attack date: 2021-12-30, not independently verified',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Exact victim page fully rendered and read by Root in T3 collaborative browser on 2026-09-01 UTC',
	source_category='security_research',
	evidence_purpose='primary',
	confidence_level='medium',
	language='en',
	supported_claims='["The exact live page lists unexca-edu-ve under Blacktor", "the page displays discovery at 2021-12-30 10:10 UTC and an estimated attack date of 2021-12-30", "the page disclaimer says Ransomware.live indexes publicly visible operator and open-web information without acquiring or inspecting underlying stolen content", "the listing does not establish intrusion, encryption, exfiltration, data publication or impact"]'::jsonb,
	traceability='[{"inspection":"full exact live page visibly rendered and read by Root in T3 collaborative browser","checked_at":"2026-09-01"},{"visible_fields":{"victim":"unexca-edu-ve","group":"Blacktor","discovered":"2021-12-30 10:10 UTC","estimated_attack_date":"2021-12-30"}},{"media":"site logo and one transparent placeholder only; no incident-specific artifact"},{"x_check":"no exact X status appears on the victim page"}]'::jsonb,
	uncertainty_explanation='Primary for the existence and current content of the tracker entry, not for the underlying actor allegation. No original leak-page capture, victim confirmation or technical artifact is exposed.',
	relevance_explanation='Retained as the strongest exact listing provenance for the target/group/discovery tuple; confidence is medium for the listing and low for an actual compromise.',
	updated_at=transaction_timestamp()
WHERE id='gsGlRe7MfGEvi9CbyHBed';

UPDATE incident_evidence_sources SET
	url='https://pub1-bjyt.s3.360.cn/bcms/2021%E5%B9%B412%E6%9C%88%E5%8B%92%E7%B4%A2%E7%97%85%E6%AF%92%E6%B5%81%E8%A1%8C%E6%80%81%E5%8A%BF%E5%88%86%E6%9E%90.pdf',
	title='2021年12月勒索病毒态势分析',
	publisher_name='360CERT / 360政企安全',
	published_at=DATE '2022-01-14',
	published_at_raw='Official report page published 2022-01-14 and updated 2022-01-15; PDF metadata creation/modification 2022-01-11; report period December 2021',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Exact 11-page official PDF downloaded, fully text-extracted and relevant pages 1 and 6 visually inspected by Root on 2026-09-01 UTC',
	source_category='security_research',
	evidence_purpose='context',
	confidence_level='medium',
	language='zh',
	supported_claims='["The report names Bl@ckt0r as a new double-extortion family active in December 2021", "a separate three-column organization table contains Unexca.edu.ve between RKPT and lipinskilogging.com", "the table does not identify RKPT as an actor column or explicitly connect the UNEXCA entry with Bl@ckt0r", "the report does not confirm UNEXCA intrusion, encryption, exfiltration or impact"]'::jsonb,
	traceability='[{"inspection":"exact official 11-page PDF downloaded and fully text-extracted by Root","checked_at":"2026-09-01","pdf_sha256":"c36a8cd520c28b47cf034e98366361299127492b3c1302a5ea72de4a4455468b"},{"visual":"page 1 identifies Bl@ckt0r among new double-extortion families","page_png_sha256":"3f5f2650a0b7403d1dc2d2b14cd79d21734fe1349fcd5afc4e2762c61e71a579"},{"visual":"page 6 shows a three-column list of organizations including RKPT, Unexca.edu.ve and lipinskilogging.com as adjacent entries, not an actor/victim mapping","page_png_sha256":"defe668c22a66c78dd05ebe15344639935b008d664cd87e4fc90aa08cb31a9ea"},{"source_chart_credit":"@darktracer_int (Twitter) is printed for the broad leak-family chart; no exact status URL is supplied"}]'::jsonb,
	uncertainty_explanation='The report is authoritative for its own December 2021 analysis but is secondary for this record. Its layout does not map the UNEXCA cell to Bl@ckt0r, contrary to the prior relevance text.',
	relevance_explanation='Retained as context that UNEXCA appeared in a broad December double-extortion organization list and Bl@ckt0r was active; it is not actor-specific corroboration.',
	updated_at=transaction_timestamp()
WHERE id='6jnk5TqAjTciMedpgM0zs';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row98-libre-expression-20211231','vk4PihG4SEcsLET7wuBhN',4,'https://librexpression.fr/ransomware-une-annee-record','Ransomware, une année record','Libre Expression / Fidel Plume',DATE '2021-12-31','Visible publication date and article metadata: 2021-12-31; current metadata modified 2025-07-18',transaction_timestamp(),'Full exact live article, all three contemporaneous article images and the one exposed exact archived-X status inspected by Root in browser on 2026-09-01 UTC','media_report','corroborating','low',NULL,'["The article names UNEXCA in Greater Caracas, Venezuela as one of Bl@cktor/Bl@ckt0r targets", "it reports an alleged 30,000 USD demand and displayed identity fields", "the article does not supply forensics, victim confirmation or a currently target-specific screenshot"]'::jsonb,'[{"inspection":"full live article rendered and read by Root","checked_at":"2026-09-01"},{"publisher":"Fidel Plume / Libre Expression","date":"2021-12-31"},{"media":"all three article images inspected: a generic ransomware illustration, unrelated automobile-brand graphic and unrelated Entropy leak-site capture; none depicts UNEXCA","sha256":["f152d691467b35ff5f4fb5910b8997b21ee769372c08cb883634725a105c0514","d5d6be8322f31abfd46f850f3a243dfc36b9dd0da15c911764b9680bcd9ef1d2","b2fae52194833a58193eed28223f5d20cce390430dffb5dd5bba444ac5da53e1"]},{"x_check":"official browser embed for the one exact archived status 1444651700766248965 visibly rendered; it concerns unrelated French ransomware victims and is excluded"}]'::jsonb,'Contemporaneous but secondary reporting that appears to rest on actor-site material. The current page does not expose a target-specific capture or independently authenticate the alleged data.','Added as low-confidence corroboration of the public Bl@ckt0r association and alleged demand, not as proof of compromise, exfiltration or exposed personal data.',transaction_timestamp(),transaction_timestamp(),NULL,'fr');

UPDATE victims SET
	website_url='https://www.unexca.org/',
	domain='unexca.org',
	updated_at=transaction_timestamp()
WHERE id='qUWRkKfgLsW0CgDA8Z5cT';

UPDATE incident_victims SET
	website_url='https://www.unexca.org/',
	domain='unexca.edu.ve',
	updated_at=transaction_timestamp()
WHERE incident_id='vk4PihG4SEcsLET7wuBhN' AND victim_id='qUWRkKfgLsW0CgDA8Z5cT';

UPDATE incident_date_summaries SET
	probable_start_date=NULL,
	publicly_reported_at=DATE '2021-12-13',
	attacker_claimed_at=NULL,
	primary_timeline_date=DATE '2021-12-13',
	best_estimated_incident_date_confidence='low',
	updated_at=transaction_timestamp()
WHERE incident_id='vk4PihG4SEcsLET7wuBhN';

UPDATE incident_chronology_events SET
	occurred_at=DATE '2021-12-13',
	event_date_raw='Cybercrimeinfo publication date; this is a public-listing date, not a confirmed incident date',
	event_type='discovery',
	description='Cybercrimeinfo publicó una tabla que asociaba unexca.edu.ve con Bl@ckt0r en Venezuela. La fecha acredita el listado público, no acceso, ransomware ejecutado ni exfiltración confirmada.',
	updated_at=transaction_timestamp()
WHERE id='ZaeY7LwTNL9vllfPV9h8V';

UPDATE incident_attackers SET
	incident_role='claimed_actor',
	observed_summary='Cybercrimeinfo, Ransomware.live y Libre Expression asociaron públicamente UNEXCA/unexca.edu.ve con Bl@Ckt0r o Blacktor. No se recuperó una captura original verificable del actor ni existe atribución técnica, confirmación de UNEXCA o artefacto que valide compromiso o impacto.',
	observed_malware_type=NULL,
	observed_malware_family=NULL,
	observed_variant=NULL,
	attribution_confidence='low',
	attribution_basis='actor_claim',
	claim_source_id='gsGlRe7MfGEvi9CbyHBed',
	updated_at=transaction_timestamp()
WHERE incident_id='vk4PihG4SEcsLET7wuBhN' AND attacker_id='JcFmGuKWU_E-3RlLDc3O0';

UPDATE incident_classifications SET
	category='malicious_code',
	subcategory='ransomware',
	confidence_level='low',
	rationale='Ransomware.live y dos publicaciones contemporáneas asociaron públicamente UNEXCA con Bl@Ckt0r/Blacktor. La clasificación conserva el tipo del reclamo; no confirma ejecución de malware, cifrado, exfiltración o compromiso.',
	source_id='gsGlRe7MfGEvi9CbyHBed',
	updated_at=transaction_timestamp()
WHERE id='9f68f256-5256-419c-ad4b-06ba70646c2f';

UPDATE incident_vectors SET
	vector='unknown',
	vector_detail='No se publicó el vector de acceso inicial ni evidencia técnica de intrusión, cifrado o ejecución de malware.',
	confidence_level='unknown',
	source_id=NULL,
	updated_at=transaction_timestamp()
WHERE id='6f4a4dd1-9ff7-4966-b064-4a5638488692';

UPDATE incident_impacts SET
	exfiltration_claimed=true,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=NULL,
	contains_credentials=NULL,
	affected_system_types='[]'::jsonb,
	exposed_data_types='[]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='Libre Expression atribuyó al listado una demanda de 30.000 dólares y datos de identidad visibles, mientras Ransomware.live conserva la asociación con Blacktor. No se confirmó acceso, extracción, publicación, cifrado, indisponibilidad, personas afectadas, pérdidas ni recuperación. El valor obligatorio service_disrupted=false representa ausencia de prueba, no disponibilidad normal confirmada.',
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
WHERE incident_id='vk4PihG4SEcsLET7wuBhN';

UPDATE incident_severity_assessments SET
	severity_level='unknown',
	functional_impact='unknown',
	information_impact='unknown',
	recoverability='unknown',
	affected_scope='unknown',
	critical_service_impact='unknown',
	public_confidence_impact='unknown',
	rationale='Sólo se verificaron listados y alegaciones públicas. Sin evidencia de compromiso, cifrado, filtración, indisponibilidad, afectación del servicio universitario, daño financiero o recuperación, la severidad observada permanece desconocida.',
	confidence_level='low',
	updated_at=transaction_timestamp()
WHERE incident_id='vk4PihG4SEcsLET7wuBhN';

UPDATE incident_verifications SET
	has_official_statement=false,
	strongest_source_url='https://ransomware.live/id/dW5leGNhLWVkdS12ZUBibGFja3Rvcg',
	missing_evidence_items='["declaración oficial de UNEXCA sobre el supuesto incidente", "captura o archivo original verificable del actor o sitio de filtraciones con cadena de procedencia", "nota de rescate, muestra autenticada, telemetría o artefacto técnico que confirme compromiso o cifrado", "prueba independiente de exfiltración, publicación, categorías o volumen de datos", "evidencia de indisponibilidad, impacto operativo, pago o recuperación"]'::jsonb,
	conflicting_evidence_items='["la cronología previa de 30 de noviembre no estaba respaldada por ninguna fuente adjunta", "Cybercrimeinfo publicó el listado el 13 de diciembre y Ransomware.live muestra descubrimiento el 30 de diciembre; el anexo World Bank de 2024 muestra 11/1/2021 sin explicar formato ni fuente subyacente", "360CERT nombra a Bl@ckt0r y, por separado, muestra Unexca.edu.ve en una tabla de tres organizaciones por fila; el diseño no vincula esa celda con Bl@ckt0r", "las cifras previas de 14 GB y más de 11.000 documentos no aparecen en ninguna fuente visible revisada"]'::jsonb,
	analyst_notes='["Un owner y dos helpers/challenges Luna/xhigh/Fast revisaron individualmente esta fila; un challenge adicional Luna/xhigh de colaboración fue solicitado porque esa interfaz no expone selector Fast. Root trató todos los resultados sólo como propuestas y reconstruyó y adjudicó el grafo.", "Root abrió Ransomware.live en T3: la página exacta estaba visible y mostraba Blacktor, descubrimiento 2021-12-30 10:10 UTC y su descargo sobre información pública; esto corrige las limitaciones temporales de los workers.", "Root renderizó Cybercrimeinfo, Libre Expression y el sitio oficial actual de UNEXCA, descargó y leyó las 11 páginas del PDF oficial de 360CERT y visualizó sus páginas 1 y 6.", "Root inspeccionó seis imágenes sustantivas de Cybercrimeinfo, tres de Libre Expression y las dos páginas relevantes de 360CERT; ninguna ofrece un artefacto específico y autenticado de UNEXCA.", "Cuatro estados X exactos expuestos sólo como contexto fueron abiertos en embeds oficiales: 1468713125457371139, 1467264298237972484 y 1444651700766248965 estaban visibles; 1467523631437828099 devolvió Not found. Todos son ajenos a UNEXCA y se excluyeron.", "El sitio oficial actual confirma https://www.unexca.org/ e identidad venezolana, pero no contiene una declaración del incidente. El dominio histórico unexca.edu.ve se preserva en el vínculo del incidente.", "No existe duplicado entre 360 incidentes; UNEXCA, unexca.edu.ve y Bl@Ckt0r aparecen juntos únicamente en esta fila."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/fast/cli-098-r5;source-helper:gpt-5.6-luna/xhigh/fast/cli-098-source-r6;challenge:gpt-5.6-luna/xhigh/fast/cli-098-source-r9;collab-challenge:gpt-5.6-luna/xhigh/inc_098_challenge-fast-selector-unavailable',
	updated_at=transaction_timestamp()
WHERE incident_id='vk4PihG4SEcsLET7wuBhN';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 97 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='vk4PihG4SEcsLET7wuBhN')<>4
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='vk4PihG4SEcsLET7wuBhN')<>1
		OR (SELECT count(*) FROM record_translations
			WHERE record_id='vk4PihG4SEcsLET7wuBhN'
				OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
				OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
				OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
				OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
				OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
				OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='vk4PihG4SEcsLET7wuBhN')
				OR record_id='vk4PihG4SEcsLET7wuBhN:qUWRkKfgLsW0CgDA8Z5cT')<>5
	THEN RAISE EXCEPTION 'Batch 97 row 98 final graph count'; END IF;
END $$;

COMMIT;
