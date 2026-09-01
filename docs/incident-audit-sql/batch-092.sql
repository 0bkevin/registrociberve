BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='iyhuKwhkyYDNo5Zo7Yz1j')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j')<>1
	THEN RAISE EXCEPTION 'Batch 92 row 94 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='iyhuKwhkyYDNo5Zo7Yz1j' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j') OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j') OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j'))<>24
	THEN RAISE EXCEPTION 'Batch 92 row 94 expected 24 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE id IN (
	'gFIhYtxFibaUfqhjF3W-4','bJww2fB0QqEvE9TcNH1Q3','S22cWb8ZupsNgFE8rH6C2','mpU1jECe3cqdFenkY_C5E','PqK__NlRre2cWKByHXvvT','IMCofVibRKia89MVZ0oIp','vFn1Wp5_WD_EP2RZmfnPT','NAkTMvYo0NK4-azK6cf01','cAZ9FINxZlMPYVCOjxJPs','38GrbCQFgJfbbsj1a-ooI','XuP9anb1Pc-RqcFo8ycTi','27J34BPOgPMxwvm6tDyFr','jRe_dR6-L2VXR1jupSzGA','qfHSEd-DXwIvbWdc_9RYx','Kuc3g8Ns0sKJ3o41gB2-3','cQZfrXFyayXcc6OkUsKXZ','xWhtc0-j5ODe1WNR4S0k1','KAnvVxL45jOVmh1FI-PdI','oGZBSyFCyalHazSR0GmNL'
);

UPDATE incident_evidence_sources
SET display_order=display_order+100
WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j';

UPDATE incident_evidence_sources SET
	display_order=1,
	title='Ransomware.live — Victim: cenco-zotti.com',
	publisher_name='Ransomware.live / Julien Mousqueton',
	published_at=DATE '2021-09-10',
	published_at_raw='Current page structured data says datePublished/dateModified 2021-09-10; visible discovery timestamp: 2021-09-10 00:40 UTC',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Exact live page fully rendered and its visible record inspected by Root on 2026-09-01 UTC',
	source_category='security_research',
	evidence_purpose='primary',
	confidence_level='medium',
	supported_claims='["The exact Ransomware.live page currently lists cenco-zotti.com under Lockbit2", "the page displays a discovery timestamp of 2021-09-10 00:40 UTC and an estimated attack date of 2021-09-10", "the page establishes a public ransomware-monitoring listing, not an independently confirmed compromise, encryption, exfiltration or operational impact", "the page legal disclaimer says the service indexes publicly visible information and does not acquire or possess the underlying stolen content"]'::jsonb,
	traceability='[{"inspection":"exact live page rendered and read by Root","checked_at":"2026-09-01","full_page_screenshot_sha256":"0b68e510f6958577779c760eb568d878c4765ed4fa77b35038702b0cb86ce390"},{"media":"visible page inspected; the Cencozotti logo and current dynamic HudsonRock/DNS panels do not validate the 2021 ransomware claim"},{"x_check":"no exact X status URL or status ID appears in this source"}]'::jsonb,
	uncertainty_explanation='Ransomware.live is primary for the existence and contents of its own tracker record, but the page is an aggregator and supplies no direct actor post, archive of a leak page, victim confirmation or technical artifact. Its current dynamic enrichment must not be projected back to 2021.',
	relevance_explanation='Strongest retained source for the public listing and 10 September discovery tuple; expressly bounded as claim provenance rather than incident confirmation.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='Qd-2O1XTQbFicEQMSTgxt';

UPDATE incident_evidence_sources SET
	display_order=3,
	title='Ransomware.live live victims CSV',
	publisher_name='Ransomware.live data service',
	published_at=NULL,
	published_at_raw='Live mutable export; target row currently carries timestamps 2021-09-10T00:40:42.949486+00:00',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Exact CSV URL fetched and the target row individually inspected by Root on 2026-09-01 UTC',
	source_category='security_research',
	evidence_purpose='corroborating',
	confidence_level='low',
	supported_claims='["The live CSV currently contains the row cenco-zotti.com, lockbit2, 2021-09-10T00:40:42.949486+00:00", "the CSV is the machine-readable representation of the same Ransomware.live data lineage and is not independent corroboration", "the row does not establish compromise, encryption, exfiltration or operational impact"]'::jsonb,
	traceability='[{"inspection":"exact live CSV target row individually fetched and read by Root","checked_at":"2026-09-01","target_row":"cenco-zotti.com,lockbit2,2021-09-10T00:40:42.949486+00:00,2021-09-10T00:40:42.949486+00:00,cenco-zotti.com,,Manufacturing,,"},{"dependency":"same Ransomware.live service and underlying dataset as evidence row Qd-2O1XTQbFicEQMSTgxt; not counted as an independent confirmation"},{"x_check":"CSV contains no X status source"}]'::jsonb,
	uncertainty_explanation='Mutable derivative feed without a fixed archived snapshot. It verifies the current feed tuple only and adds no independent incident evidence.',
	relevance_explanation='Preserved for machine-readable provenance and explicitly downgraded because it duplicates the Ransomware.live source lineage.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='uy7yvdU8D5SPXDp8sgN5J';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row94-ccinfo-week31-2021','iyhuKwhkyYDNo5Zo7Yz1j',2,'https://www.ccinfo.nl/menu-nieuws-trends/cyberaanvallen-weekoverzichten/719756_overzicht-cyberaanvallen-week-31-2021','Overzicht cyberaanvallen week 31-2021','Cybercrimeinfo.nl / Peter Lahousse',DATE '2021-08-09','Visible publication metadata: 9 August 2021 15:00 Europe/Amsterdam; structured datePublished 2021-08-09',transaction_timestamp(),'Full live roundup, target table row, generic hero and all six exact exposed X status cards inspected in real Chromium by Root on 2026-09-01 UTC','media_report','corroborating','low',NULL,'["The roundup places cenco-zotti.com beside LockBit in the table headed 2 August", "the page was published on 9 August 2021 and therefore supports an earlier reported listing date, not a directly observed attack date", "the table supplies no actor post, technical artifact, impact, data volume or victim confirmation"]'::jsonb,'[{"inspection":"full live page rendered and target table row read by Root","checked_at":"2026-09-01"},{"media":"generic weekly-roundup hero inspected; it contains no Cencozotti or incident artifact","sha256":"71bae7dae66ae2404cb18f39b93675e7f06b8f474945b72626474a32ed866892"},{"x_check":"real browser, official platform.twitter.com embeds","statuses":[{"id":"1423324472761794565","account":"@CISAJen","result":"visible archived card/video; unrelated"},{"id":"1423361119926816776","account":"@TheDFIRReport","result":"visible; Conti leak, unrelated"},{"id":"1423188690126266370","account":"@VK_Intel","result":"visible; BlackMatter Linux sample, unrelated"},{"id":"1423354500241367044","account":"@ddd1ms","result":"visible; Conti manuals, unrelated"},{"id":"1423454480344002564","account":"@dimitribest","result":"visible; Conti playbook, unrelated"},{"id":"1423336151860002816","account":"@vxunderground","result":"visible; Conti materials, unrelated"}],"incident_support":"none of the six exact posts concerns Cencozotti or independently supports the target table row"}]'::jsonb,'The roundup is independent only as publication history; the target row may ultimately derive from the same actor/leak-site ecosystem and conflicts with Ransomware.live''s 10 September discovery date.','Retained to preserve the earliest located public listing history while explicitly separating the table heading, page-publication date and unknown underlying claim date.',transaction_timestamp(),transaction_timestamp(),NULL,'nl'),
('audit-row94-zataz-lockbit-20221117','iyhuKwhkyYDNo5Zo7Yz1j',4,'https://www.zataz.com/un-cofondateur-de-lockbit-arrete/','Un cofondateur de Lockbit arrêté ?','ZATAZ.COM / Damien Bancal',DATE '2022-11-17','Visible and structured publication timestamp: 2022-11-17T16:04:54+02:00',transaction_timestamp(),'Full live retrospective, exact target list entry, hero composite and exact exposed X status inspected in real Chromium by Root on 2026-09-01 UTC','media_report','context','low',NULL,'["The retrospective text lists cenco-zotti.com 10/09/2021 under LockBit 2.0", "the article says its multi-year victim list is incomplete", "the repeated domain/date tuple corroborates public claim history but not an actual compromise, encryption, theft or impact"]'::jsonb,'[{"inspection":"full live article rendered and exact target list entry read by Root","checked_at":"2026-09-01"},{"media":"article hero composite inspected; it depicts unrelated LockBit 3.0 leak cards and no Cencozotti artifact","sha256":"650d6786a290933f7b3db03db9c527f0e1eff833921dbb323aad1e68b251bbdd"},{"x_check":"real browser, official platform.twitter.com embed","statuses":[{"id":"1587911876041592832","account":"@zataz","result":"visible; 2 November 2022 Ragnar Locker rumor, unrelated to Cencozotti and LockBit"}],"incident_support":"none"}]'::jsonb,'Retrospective secondary list without an incident-specific screenshot, direct leak page, archive, victim statement or technical artifact; likely repeats tracker/leak-site data rather than independently validating it.','Retained only as later corroboration that the same domain/date tuple circulated publicly.',transaction_timestamp(),transaction_timestamp(),NULL,'fr');

UPDATE incidents SET
	title='Fuentes públicas listaron a cenco-zotti.com como presunta víctima de LockBit 2.0 (agosto-septiembre de 2021)',
	description='Cybercrimeinfo incluyó a cenco-zotti.com junto a LockBit en una tabla titulada 2 de agosto de 2021, publicada el 9 de agosto. Ransomware.live registra el dominio bajo LockBit2 con descubrimiento el 10 de septiembre de 2021 y su CSV conserva el mismo dato; ZATAZ lo repitió retrospectivamente. Estas fuentes acreditan listados públicos, no una intrusión confirmada. No se localizaron declaración de Cencozotti, publicación original o archivo del actor, nota de rescate, artefacto técnico, prueba de cifrado o exfiltración ni impacto operativo. Las referencias previas a 44,7 GiB y RT35V.zip carecen de respaldo recuperable y se eliminan.',
	updated_at=transaction_timestamp()
WHERE id='iyhuKwhkyYDNo5Zo7Yz1j';

UPDATE incident_date_summaries SET
	probable_start_date=NULL,
	publicly_reported_at=DATE '2021-08-09',
	attacker_claimed_at=NULL,
	ransom_deadline=NULL,
	official_statement_date=NULL,
	primary_timeline_date=DATE '2021-08-02',
	best_estimated_incident_date_confidence='low',
	updated_at=transaction_timestamp()
WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j';

UPDATE incident_chronology_events SET
	sequence=1,
	occurred_at=DATE '2021-08-02',
	event_date_raw='Cybercrimeinfo table heading: 2 August; page itself published 9 August 2021',
	event_type='claim',
	description='Cybercrimeinfo agrupó a cenco-zotti.com junto a LockBit en su tabla del 2 de agosto. La página fue publicada el 9 de agosto y no aporta publicación del actor ni evidencia técnica.',
	updated_at=transaction_timestamp()
WHERE id='MTqK8hQ-xX22_d9DR-AfC';

INSERT INTO incident_chronology_events (id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at) VALUES
('audit-row94-ransomwarelive-discovery','iyhuKwhkyYDNo5Zo7Yz1j',2,DATE '2021-09-10','Visible Ransomware.live discovery timestamp: 2021-09-10 00:40 UTC','discovery','Ransomware.live registró cenco-zotti.com bajo LockBit2. Su página y CSV acreditan el listado público, no una intrusión confirmada.',transaction_timestamp(),transaction_timestamp());

UPDATE incident_attackers SET
	incident_role='claimed_actor',
	observed_summary='Ransomware.live y fuentes secundarias listaron cenco-zotti.com bajo LockBit 2.0. No se recuperó una publicación original o archivo del actor, y no existe atribución técnica, confirmación de la víctima ni artefacto que valide compromiso o impacto.',
	observed_malware_type=NULL,
	observed_malware_family=NULL,
	observed_variant=NULL,
	attribution_confidence='low',
	attribution_basis='actor_claim',
	claim_source_id='Qd-2O1XTQbFicEQMSTgxt',
	updated_at=transaction_timestamp()
WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j' AND attacker_id='toOQqKd0DSmihjs7oOgt6';

UPDATE incident_vectors SET
	vector='unknown',
	vector_detail='Reclamo público de ransomware/extorsión; ninguna fuente revisada revela el vector de acceso inicial.',
	confidence_level='unknown',
	source_id=NULL,
	updated_at=transaction_timestamp()
WHERE id='29d2c0f5-1738-4cf2-938a-41e0aff42946';

UPDATE incident_impacts SET
	exfiltration_claimed=NULL,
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
	impact_description='Solo se verificaron listados públicos que asocian cenco-zotti.com con LockBit 2.0. No se confirmó compromiso, cifrado, exfiltración, categorías o volumen de datos, indisponibilidad ni impacto operativo. El valor service_disrupted=false representa ausencia de prueba, no continuidad confirmada.',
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
WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j';

UPDATE incident_severity_assessments SET
	severity_level='low',
	functional_impact='unknown',
	information_impact='unknown',
	recoverability='unknown',
	affected_scope='organization',
	critical_service_impact='none',
	public_confidence_impact='unknown',
	rationale='El registro conserva una alegación pública contra una organización privada ordinaria, sin evidencia de compromiso, cifrado, filtración, indisponibilidad, daño financiero o recuperación. La gravedad real permanece desconocida.',
	confidence_level='low',
	updated_at=transaction_timestamp()
WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j';

UPDATE incident_verifications SET
	has_official_statement=false,
	strongest_source_url='https://ransomware.live/id/Y2VuY28tem90dGkuY29tQGxvY2tiaXQy',
	missing_evidence_items='["declaración oficial de Cencozotti S.A.", "publicación original o archivo independiente del actor o sitio de filtraciones", "nota de rescate, muestra, telemetría o artefacto técnico que confirme compromiso o cifrado", "prueba de exfiltración, categorías o volumen de datos", "evidencia de indisponibilidad, impacto operativo o recuperación"]'::jsonb,
	conflicting_evidence_items='["Cybercrimeinfo sitúa cenco-zotti.com en una tabla encabezada 2 de agosto y publicada el 9 de agosto de 2021, mientras Ransomware.live marca descubrimiento el 10 de septiembre de 2021", "la página y el CSV de Ransomware.live son dos representaciones del mismo conjunto de datos y no constituyen confirmaciones independientes", "ZATAZ repite retrospectivamente el dato del 10 de septiembre sin aportar un artefacto específico", "las referencias previas a 44,7 GiB, RT35V.zip y supuestas imágenes de LockBit 3.0 no están respaldadas por ninguna evidencia adjunta recuperable"]'::jsonb,
	analyst_notes='["Un owner Luna/xhigh/Fast y dos helpers/challenges Luna/xhigh/Fast revisaron individualmente esta fila; Root trató sus resultados como propuestas y reconstruyó y adjudicó el grafo independientemente.", "Los dos URL almacenados se comprobaron individualmente: la página exacta de Ransomware.live está hoy accesible y visible, y el CSV contiene la fila exacta. El owner no pudo resolverlos durante su sesión; Root registró el estado actual sin ocultar esa diferencia temporal.", "Root renderizó y leyó completos Cybercrimeinfo y ZATAZ como fuentes adicionales de historia del reclamo. La imagen genérica de Cybercrimeinfo y el montaje de LockBit 3.0 de ZATAZ fueron inspeccionados y no prueban este caso.", "Root inspeccionó en navegador real los seis estados exactos expuestos por Cybercrimeinfo y el estado exacto de ZATAZ: los siete están visibles, pero tratan CISA, Conti, BlackMatter o Ragnar Locker y ninguno concierne Cencozotti.", "No existe duplicado entre los 360 incidentes: Cencozotti y cenco-zotti.com aparecen únicamente en esta fila. Las dos fuentes Ransomware.live comparten linaje, pero ambas se conservan con dependencia explícita."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-094;source-helper:gpt-5.6-luna/xhigh/cli-094-source-r6;challenge:gpt-5.6-luna/xhigh/cli-094-source-r9',
	updated_at=transaction_timestamp()
WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 92 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j')<>4
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j')<>2
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j')<>1
		OR (SELECT count(*) FROM record_translations WHERE record_id='iyhuKwhkyYDNo5Zo7Yz1j' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j') OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j') OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='iyhuKwhkyYDNo5Zo7Yz1j'))<>5
	THEN RAISE EXCEPTION 'Batch 92 row 94 final graph count'; END IF;
END $$;

COMMIT;
