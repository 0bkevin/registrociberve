BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='f2FjqgqffnxCQajaprD-f')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='f2FjqgqffnxCQajaprD-f')<>6
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='f2FjqgqffnxCQajaprD-f')<>1
	THEN RAISE EXCEPTION 'Batch 94 row 96 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='f2FjqgqffnxCQajaprD-f' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id='f2FjqgqffnxCQajaprD-f:UFclUDqtixWulbmulGaQ-' OR record_id='f2FjqgqffnxCQajaprD-f:YAxAHOPKov5TiSLCDDFaJ')<>44
	THEN RAISE EXCEPTION 'Batch 94 row 96 expected 44 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='f2FjqgqffnxCQajaprD-f'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='f2FjqgqffnxCQajaprD-f')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='f2FjqgqffnxCQajaprD-f')
	OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='f2FjqgqffnxCQajaprD-f')
	OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='f2FjqgqffnxCQajaprD-f')
	OR record_id='f2FjqgqffnxCQajaprD-f:UFclUDqtixWulbmulGaQ-';

UPDATE incident_evidence_sources
SET display_order=display_order+100
WHERE incident_id='f2FjqgqffnxCQajaprD-f';

UPDATE incident_evidence_sources SET
	display_order=4,
	publisher_name='EFE / Diario Libre',
	published_at=DATE '2021-09-17',
	published_at_raw='Visible byline/date: EFE, 17 September 2021, 01:57',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article and substantive image rendered and inspected by Root in real Chromium on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	language='es',
	supported_claims='["The Venezuelan government publicly alleged sabotage, a terrorist attack and a massive hack against the bank platform", "the official statement said users could not perform normal operations and that gradual restoration had begun", "EFE published no forensic evidence independently confirming attack cause, data alteration or attribution"]'::jsonb,
	traceability='[{"inspection":"full live page rendered and read by Root","checked_at":"2026-09-01","text_sha256":"de38423df8e3f8e22d66ef7acc85ada4ab07167b58083643f2478b9456c09096"},{"media":"generic EFE photograph of the Banco Central de Venezuela building dated 13 September; contextual only","sha256":"8e65b45cce0330a04a21f63bb802f9aa757971a8dec1101b3a13762bcbc5d3c3"},{"x_check":"no exact X status appears in this source"}]'::jsonb,
	uncertainty_explanation='Wire report reproducing an official allegation. It is authoritative for what the government said, not independent technical validation.',
	relevance_explanation='Retained for the 17 September official allegation and reported user impact; attack causation remains explicitly unverified.',
	updated_at=transaction_timestamp()
WHERE id='FjSGKF2qrro_MPuEM7lgp';

UPDATE incident_evidence_sources SET
	display_order=5,
	publisher_name='PRIMICIA / Redacción PRIMICIA',
	published_at=DATE '2021-09-17',
	published_at_raw='Visible publication: 17 September 2021; Open Graph timestamp 2021-09-17T23:52:44Z',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article and both substantive images rendered and inspected by Root in real Chromium on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	language='es',
	supported_claims='["PRIMICIA reproduced the Venezuelan economic vice-presidency communiqué alleging a massive hack and intended data alteration", "the communiqué said the source had been detected and neutralized and services were being restored gradually", "neither the page nor the communiqué publishes forensic evidence, technical indicators or an identified actor"]'::jsonb,
	traceability='[{"inspection":"full live page rendered and read by Root","checked_at":"2026-09-01","text_sha256":"cb56dfe122a4ca75c18c7468560841fe7cab53bd946c7e159deeb547dcc791da"},{"media":"the visible official communiqué image was individually inspected and matches the statement text; it is primary for the allegation, not proof of causation","sha256":"f4366411f7d33f4c83c027fecff74cbe52f9e60e36214e8a64af98e074e453ee"},{"media":"an older generic Banco de Venezuela image was inspected and is contextual only"},{"x_check":"the separate official economic vice-presidency status 1439001668583108610 was loaded through the official browser embed and visibly returned Not found"}]'::jsonb,
	uncertainty_explanation='Contemporaneous local reporting of a visible official communiqué. The statement asserts attack and data-alteration intent but supplies no independently verifiable technical evidence.',
	relevance_explanation='Retained as the clearest visible copy of the official allegation and restoration statement, with confidence reduced from high to medium.',
	updated_at=transaction_timestamp()
WHERE id='74lwH0Qp3qurHLiFfYihe';

UPDATE incident_evidence_sources SET
	display_order=8,
	publisher_name='Analítica',
	published_at=DATE '2021-09-23',
	published_at_raw='Visible matching same-day report: 23 September 2021; stored Analítica date corrected from 24 September',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Exact URL rendered a Cloudflare 403 block in real Chromium; the matching La Nación report was fully rendered and inspected by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='impact',
	confidence_level='medium',
	language='es',
	supported_claims='["The bank warned that some transactions might not be visible immediately and that in-transit movements would be processed progressively", "users reported balance and transaction-display discrepancies", "these reports do not establish permanent data alteration, loss, exfiltration or attack causation"]'::jsonb,
	traceability='[{"inspection":"exact Analítica URL rendered Cloudflare blocked page","status":403,"checked_at":"2026-09-01","text_sha256":"447d9d7f374c573f2a3ceaf277d99e63a693dcf1edd6031b69ef4e09d96636dd"},{"corroboration":"matching La Nación article fully rendered","url":"https://lanacionweb.com/nacional/banco-de-venezuela-advierte-a-sus-clientes-que-podrian-no-visualizar-algunas-operaciones/","visible_date":"2021-09-23","text_sha256":"f65147b6f272372765c7348a4449dbf1f91fcbe51546a442effde6b8b97f6b69"},{"media":"exact Analítica media could not be recovered; no image was accepted as incident proof"}]'::jsonb,
	uncertainty_explanation='The exact page is currently blocked by Cloudflare. A matching same-day report preserves the bank warning and user complaints, but neither source proves data corruption.',
	relevance_explanation='Retained as impact evidence for delayed transaction visibility, with corrected date and explicit accessibility limitation.',
	updated_at=transaction_timestamp()
WHERE id='SF1KpwKdENHowafIcETlB';

UPDATE incident_evidence_sources SET
	display_order=9,
	title='Usuarios del BDV reportan que la plataforma sigue caída este #1Oct',
	publisher_name='Efecto Cocuyo',
	published_at=DATE '2021-10-01',
	published_at_raw='Visible publication: 1 October 2021, 14:20 VET; metadata 2021-10-01T18:20:48Z',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live page, both substantive images and three exact embedded/raw X IDs inspected by Root in real Chromium on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='context',
	confidence_level='medium',
	language='es',
	supported_claims='["Users reported Banco de Venezuela availability problems on 1 October", "the article says the bank had suffered a seven-day instability period after the September outage", "the 1 October symptoms coincided with the scheduled monetary-reconversion interruption and cannot establish uninterrupted incident duration"]'::jsonb,
	traceability='[{"inspection":"full live page rendered and read by Root","checked_at":"2026-09-01","text_sha256":"abc10f4ca73d2c9a6de6a9553f2906ae042ed14fc434578ccc850651ddbb6eda"},{"media":"two current contextual Banco de Venezuela/BCV photographs inspected; no technical proof","hero_sha256":"82c212069526ea1d530bfa87e2d4d9f583a583e5fce27bc19072f85d0bf4bf50"},{"x_check":"official browser embeds","statuses":[{"id":"1443979923442515977","account":"@ejrl","result":"visible; user commentary says BDV and Bicentenario/cards did not function"},{"id":"1444001865360891905","account":"@a_jahens","result":"visible; user complaint about continued platform outage"},{"id":"1443992607466663939","account":"@traffiCARACAS","result":"Not found"}]}]'::jsonb,
	uncertainty_explanation='User-report synthesis during the scheduled reconversion window. It supports later complaints, not technical cause or continuous duration from the September incident.',
	relevance_explanation='Retained as later context and user-impact evidence; no longer used to prove a continuous cyberattack through 1 October.',
	updated_at=transaction_timestamp()
WHERE id='ZJkMBdnk02bVLO_3uSZkF';

UPDATE incident_evidence_sources SET
	display_order=10,
	publisher_name='Efecto Cocuyo',
	published_at=DATE '2021-09-27',
	published_at_raw='Visible publication: 27 September 2021, 13:13 VET; metadata 2021-09-27T17:13:30Z',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live page, contextual image and two exact X cards inspected by Root in real Chromium on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='context',
	confidence_level='medium',
	language='es',
	supported_claims='["The government replaced the Banco de Venezuela president days after the outage", "the article reports Delcy Rodríguez later alleged U.S. origin and cited 14 million affected customers", "the management change and later attribution are contextual and do not independently establish cause"]'::jsonb,
	traceability='[{"inspection":"full live page rendered and read by Root","checked_at":"2026-09-01","text_sha256":"80c59387a89df602f3102d24629e97c087eba84421a88ca9e50c1be470ce88bc"},{"media":"generic Banco de Venezuela building image inspected; contextual only","sha256":"d0d342126365f288b2a58a130811f885edc4a7f9c12a2825a078227fc94c488d"},{"x_check":"official browser embeds","statuses":[{"id":"1442511505170341888","account":"@romanmanigliave","result":"visible; appointment context only"},{"id":"1442483092883709955","account":"@JoseJMoralesU78","result":"visible; departure/appointment context only"}]}]'::jsonb,
	uncertainty_explanation='Later contextual reporting. The official U.S.-origin claim has no published forensic support, and the personnel change does not establish causation.',
	relevance_explanation='Retained as management and attribution context only; purpose corrected from corroborating.',
	updated_at=transaction_timestamp()
WHERE id='UGVOckSnulDsJCcFKsifS';

UPDATE incident_evidence_sources SET
	display_order=6,
	publisher_name='Banco de Venezuela / @BcodeVenezuela, archived by Internet Archive',
	published_at=DATE '2021-09-17',
	published_at_raw='Exact official embed timestamp: 2021-09-17T23:28:48Z; Wayback snapshot captured 2021-09-19',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Wayback snapshot and exact current official platform.twitter.com card both visibly rendered; attachment inspected by Root on 2026-09-01 UTC',
	source_category='official_statement',
	evidence_purpose='primary',
	confidence_level='high',
	language='es',
	supported_claims='["The official Banco de Venezuela account acknowledged ongoing restoration of channels and financial services on 17 September", "the attached government communiqué alleged a terrorist attack and massive hack and promised account/data integrity", "the visible post and attachment establish the official position and restoration activity, not forensic confirmation of cause or data alteration"]'::jsonb,
	traceability='[{"inspection":"full Wayback Twitter snapshot visibly rendered in real Chromium","checked_at":"2026-09-01","text_sha256":"2a0adda1efea2e2863b2098fac6229b48c66b70ff9a0850ac22e1991d4b74fef"},{"x_check":"exact official platform.twitter.com embed visibly available","status_id":"1439008466769747968","account":"@BcodeVenezuela","timestamp":"2021-09-17T23:28:48Z","card_text_sha256":"a2915569e356603b5ff41d658747a5040c56d700327c4c7172c826db220b2d94"},{"media":"official government communiqué image individually inspected; same substantive document reproduced by PRIMICIA","sha256":"2ce04f6f0e76c694c4f9e2fb4927cb115473705514b3718812c3586b8e9ed5b4"}]'::jsonb,
	uncertainty_explanation='High-confidence first-party evidence for acknowledgment, restoration work and the official allegation. It does not independently prove the alleged attack, actor, vector or data impact.',
	relevance_explanation='Retained as browser-verified primary evidence for the bank statement and restoration phase, not as technical proof of attack causation.',
	updated_at=transaction_timestamp()
WHERE id='jB17mCnkZb-o8db0-M7EV';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row96-efectococuyo-outage-20210916','f2FjqgqffnxCQajaprD-f',1,'https://efectococuyo.com/economia/banco-de-venezuela-falla-en-el-sistema/','Oficinas del Banco de Venezuela cierran este #16Sep por falla en el sistema','Efecto Cocuyo / Margaret López',DATE '2021-09-16','Visible publication: 16 September 2021, 11:48 VET; metadata 2021-09-16T15:48:55Z',transaction_timestamp(),'Full live page, both substantive images and both exposed exact X cards inspected by Root in real Chromium on 2026-09-01 UTC','media_report','impact','high',NULL,'["The general platform failure began late on 15 September and suspended branch, card, mobile-payment, transfer, foreign-exchange, Biopago and balance-query services", "the bank publicly said it was working to restore its platform and closed offices on 16 September", "the report predates the 17 September cyberattack allegation and independently establishes outage timing and scope"]'::jsonb,'[{"inspection":"full live page rendered and read by Root","text_sha256":"08ef2d0b9ab8c6d0ca714f0ab862e3b42360fbecac4b471e14e98cf2d962a6da"},{"media":"generic bank-counter photograph inspected","sha256":"95ca2800521cfbc0fd2cfe4d02fdd307f5bfc4026f8309aec3eec640bb8a662a"},{"media":"official 16 September outage/restoration card inspected","sha256":"fdf150cf6f11eab796fa92f97a8f03c6f5a14eb395974eeab2f0514f18229db8"},{"x_check":"official browser embeds","statuses":[{"id":"1438498590901612549","account":"@BcodeVenezuela","result":"visible; outage/restoration notice"},{"id":"1438240043248857090","account":"@BCV_ORG_VE","result":"visible but routine exchange-rate post unrelated to the outage"}]}]'::jsonb,'Strong contemporaneous outage reporting. It does not establish the cause or distinguish malicious activity from internal failure.','Added as the strongest independent source for start date, affected services and pre-allegation outage.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row96-x-bdv-1438498590901612549','f2FjqgqffnxCQajaprD-f',2,'https://x.com/BcodeVenezuela/status/1438498590901612549','Banco de Venezuela informa falla de plataforma y cierre de oficinas el 16 de septiembre','Banco de Venezuela / @BcodeVenezuela',DATE '2021-09-16','Exact official embed timestamp: 2021-09-16T13:42:44Z',transaction_timestamp(),'Exact official platform.twitter.com card and its sole attachment visibly inspected by Root on 2026-09-01 UTC','official_statement','primary','high',NULL,'["The official bank account said it was working to restore the platform within hours", "the bank said its offices would not provide commercial service on 16 September", "the post does not allege or establish a cyberattack"]'::jsonb,'[{"x_check":"exact official browser embed visibly available","status_id":"1438498590901612549","account":"@BcodeVenezuela","timestamp":"2021-09-16T13:42:44Z","card_text_sha256":"61b705ea8a0a1dbcab44b1f8e23b662747d124963c37bad3d0499727ebb9b5b7"},{"media":"official outage/restoration card individually inspected","sha256":"fdf150cf6f11eab796fa92f97a8f03c6f5a14eb395974eeab2f0514f18229db8"}]'::jsonb,'First-party operational notice; it establishes acknowledgment and restoration work, not technical cause.','Added as exact browser-verified official outage evidence predating the attack allegation.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row96-eldiario-restoration-20210919','f2FjqgqffnxCQajaprD-f',3,'https://eldiario.com/2021/09/19/que-sabe-restitucion-banco-de-venezuela/','¿Qué se sabe sobre la restitución de la plataforma del Banco de Venezuela?','El Diario / Jackelin Díaz',DATE '2021-09-19','Visible/metadata publication: 19 September 2021, 17:10 VET',transaction_timestamp(),'Full live page, hero and all four exact embedded X cards inspected by Root in real Chromium on 2026-09-01 UTC','media_report','impact','medium',NULL,'["The platform had been unavailable for more than 100 hours and users could not access funds or banking services", "the bank announced electronic services would become available on 20 September at 14:00", "the article preserves both the official attack claim and an unattributed internal-obsolescence alternative; neither is forensic proof"]'::jsonb,'[{"inspection":"full live page rendered and read by Root","text_sha256":"6148f6482aee1b5db10caa5e3b4034f770009eb4f1e9648e0786cc23dfacae6a"},{"media":"generic Banco de Venezuela interior photograph inspected","sha256":"d38266d0563cc7334a8f8040143b4ac357ff2cc6cb827fc3b19d78627b28d6cc"},{"x_check":"official browser embeds","statuses":[{"id":"1439937378857127939","account":"@BcodeVenezuela","result":"visible; official restoration communiqué"},{"id":"1439685389363687426","account":"@BcodeVenezuela","result":"visible; bank reply acknowledging restoration work"},{"id":"1439204619742240774","account":"@LuisTrincado","result":"visible; unattributed technician/internal-failure claim"},{"id":"1439580864917250049","account":"@jeysusmeister1","result":"visible; user impact complaint and unrelated reaction GIF"}]},{"media":"user GIF thumbnail inspected; generic reaction media, no incident proof","sha256":"802f818b3efc9831078be3d857339706f22474fd839c056165574beffa8a6a0e"}]'::jsonb,'Independent reporting supports duration and customer impact. The 16-million figure and internal-failure explanation are source claims, not verified measurements or forensics.','Added as independent impact and restoration-timeline evidence.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row96-x-bdv-1439937378857127939','f2FjqgqffnxCQajaprD-f',7,'https://x.com/BcodeVenezuela/status/1439937378857127939','Banco de Venezuela anuncia el restablecimiento total de su plataforma el 20 de septiembre','Banco de Venezuela / @BcodeVenezuela',DATE '2021-09-20','Exact official embed timestamp: 2021-09-20T12:59:58Z',transaction_timestamp(),'Exact official platform.twitter.com card and its sole attachment visibly inspected by Root on 2026-09-01 UTC','official_statement','primary','high',NULL,'["The official bank card said the platform and systems had been fully restored and electronic channels would begin becoming available at 14:00 on 20 September", "the card repeated the bank cyberattack narrative and asserted data/fund integrity", "the post is primary for restoration timing and official position, not forensic validation"]'::jsonb,'[{"x_check":"exact official browser embed visibly available","status_id":"1439937378857127939","account":"@BcodeVenezuela","timestamp":"2021-09-20T12:59:58Z","card_text_sha256":"0e27e54743be06dc8744b2e6a38ba3e554895974696f84d816150f2dcd0c2a91"},{"media":"official restoration communiqué individually inspected","sha256":"87a2ff3aae02d3bf4c5e5830df86c05a454063d434f380129c472b9c14cafcdc"}]'::jsonb,'First-party restoration statement. Its attack and integrity assertions are not independently verified.','Added as exact browser-verified primary evidence for the end of the principal outage.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row96-bloomberglinea-20210929','f2FjqgqffnxCQajaprD-f',11,'https://www.bloomberglinea.com/2021/09/29/a-dias-de-la-reconversion-en-venezuela-que-esta-pasando-con-la-banca-publica/','A días de la reconversión en Venezuela, ¿qué está pasando con la banca pública?','Bloomberg Línea / Andreína Itriago',DATE '2021-09-29','Visible publication: 29 September 2021, 08:54; metadata 2021-09-29T15:52:21.021Z',transaction_timestamp(),'Full live page, substantive photographs and all three exact embedded X cards inspected by Root in real Chromium on 2026-09-01 UTC','media_report','context','medium',NULL,'["Bloomberg Línea reported the Banco de Venezuela platform was down from 15 through 20 September and affected transfers, cards and access for a reported 14 million users", "the article presents the official U.S.-origin allegation alongside infrastructure and reconversion explanations", "no forensic evidence independently validates any cause"]'::jsonb,'[{"inspection":"full live page rendered and read by Root","text_sha256":"6d4637409f2d0b89268e7bf97cc46e0382f9618aa862786c4b2b7c903beb356c"},{"media":"Bloomberg photographs of Banco de Venezuela queues, building and ATMs inspected; historical/contextual, not technical evidence","hero_sha256":"2ef4db92e854a65196eafe13ccd2c43c88e15297e072546576872552ce21aaed"},{"x_check":"official browser embeds","statuses":[{"id":"1441236100085846016","account":"@BDT_VE","result":"visible; distinct Banco Bicentenario claim, context only"},{"id":"1442462694024564736","account":"@delcyrodriguezv","result":"visible; management appointment, context only"},{"id":"1439990236503855106","account":"@descifradocom","result":"visible; customer coping impact, context only"}]}]'::jsonb,'Strong secondary timeline/context source, but it relays competing explanations and does not provide attack telemetry.','Added to preserve the five-day outage boundary and causal uncertainty.',transaction_timestamp(),transaction_timestamp(),NULL,'es');

UPDATE incidents SET
	title='Interrupción grave de los servicios del Banco de Venezuela atribuida oficialmente a un presunto ciberataque (septiembre de 2021)',
	description='Desde la tarde del 15 de septiembre de 2021, la plataforma y varios canales del Banco de Venezuela sufrieron una interrupción grave que impidió a numerosos clientes acceder a banca en línea, transferencias, pagos, consultas de saldo y otros servicios. El banco reconoció la falla el 16 de septiembre. El 17 de septiembre, el Gobierno venezolano y la entidad la atribuyeron a un supuesto «ataque terrorista» o «hackeo masivo» y anunciaron recuperación gradual; el banco comunicó el restablecimiento total para el 20 de septiembre a las 14:00. Las fuentes públicas no aportan evidencia forense que confirme la causa, el vector, el actor, el alegado origen estadounidense, ransomware, alteración permanente de datos ni exfiltración. Reportes posteriores de saldos u operaciones no visibles se registran como impacto reportado, no como corrupción de datos confirmada.',
	updated_at=transaction_timestamp()
WHERE id='f2FjqgqffnxCQajaprD-f';

UPDATE incident_date_summaries SET
	probable_start_date=DATE '2021-09-15',
	publicly_reported_at=DATE '2021-09-16',
	attacker_claimed_at=NULL,
	ransom_deadline=NULL,
	official_statement_date=DATE '2021-09-17',
	primary_timeline_date=DATE '2021-09-15',
	best_estimated_incident_date_confidence='medium',
	updated_at=transaction_timestamp()
WHERE incident_id='f2FjqgqffnxCQajaprD-f';

UPDATE incident_chronology_events SET
	sequence=1,
	occurred_at=DATE '2021-09-15',
	event_date_raw='Efecto Cocuyo reported the failure began late on Wednesday 15 September 2021',
	event_type='discovery',
	description='Comenzó una falla general de la plataforma que suspendió canales y operaciones del Banco de Venezuela. La indisponibilidad está documentada; su causa técnica no.',
	updated_at=transaction_timestamp()
WHERE id='YoTOnIeYpUSap7lNgPrI2';

INSERT INTO incident_chronology_events (id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at) VALUES
('audit-row96-official-claim-20210917','f2FjqgqffnxCQajaprD-f',2,DATE '2021-09-17','Visible government communiqué dated 17 September 2021; exact bank X timestamp 2021-09-17T23:28:48Z','claim','La Vicepresidencia Sectorial de Economía y el banco atribuyeron públicamente la falla a un supuesto ataque o hackeo masivo y anunciaron una recuperación gradual. No publicaron evidencia forense.',transaction_timestamp(),transaction_timestamp()),
('audit-row96-restoration-20210920','f2FjqgqffnxCQajaprD-f',3,DATE '2021-09-20','Exact Banco de Venezuela X timestamp 2021-09-20T12:59:58Z; card announced availability beginning 14:00','remediation','El Banco de Venezuela anunció el restablecimiento total de la plataforma y la reanudación de sus servicios y canales electrónicos a partir de las 14:00.',transaction_timestamp(),transaction_timestamp());

UPDATE incident_attackers SET
	incident_role='unknown',
	observed_summary='No se identificó un actor. El Gobierno alegó un origen estadounidense días después, pero no publicó indicadores, infraestructura, artefactos ni análisis forense que permitan atribución.',
	observed_malware_type=NULL,
	observed_malware_family=NULL,
	observed_variant=NULL,
	attribution_confidence='unknown',
	attribution_basis=NULL,
	claim_source_id=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='f2FjqgqffnxCQajaprD-f' AND attacker_id='UFclUDqtixWulbmulGaQ-';

UPDATE incident_classifications SET
	category='availability',
	subcategory='banking_platform_outage_or_service_disruption',
	confidence_level='high',
	rationale='Fuentes independientes y comunicaciones del banco documentan una interrupción amplia y multicanal de aproximadamente cinco días. La clasificación describe el efecto de disponibilidad observado, no confirma que su causa fuera un ciberataque.',
	source_id='audit-row96-efectococuyo-outage-20210916',
	updated_at=transaction_timestamp()
WHERE id='8441bc5a-95dc-4a45-82ee-d435ce8b06ea';

UPDATE incident_vectors SET
	vector='unknown',
	vector_detail='No se publicaron credenciales, vulnerabilidades, malware, tráfico, registros, infraestructura ni otro artefacto que identifique el vector. Las declaraciones oficiales de sabotaje no permiten inferir acceso inicial.',
	confidence_level='unknown',
	source_id=NULL,
	updated_at=transaction_timestamp()
WHERE id='8083d6f9-8b4d-427b-8138-46c8bdb9f30d';

UPDATE incident_impacts SET
	exfiltration_claimed=false,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=false,
	contains_payment_data=NULL,
	contains_personal_data=NULL,
	contains_credentials=NULL,
	affected_system_types='["banca en línea", "banca móvil", "pagos con tarjetas, puntos de venta y Biopago", "transferencias bancarias y pago móvil", "consultas de saldo y movimientos", "oficinas bancarias"]'::jsonb,
	exposed_data_types='[]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='La interrupción comenzó la tarde del 15 de septiembre y el banco anunció restablecimiento total para las 14:00 del 20 de septiembre. Suspendió o degradó banca web y móvil, tarjetas y puntos de venta, Biopago, transferencias, pago móvil, consultas y atención en oficinas; las fuentes citan una base de clientes de alrededor de 14 millones. Reportes posteriores describieron movimientos o saldos temporalmente no visibles, pero no prueban corrupción, pérdida o exposición de datos. El ataque alegado, su causa y su actor no están confirmados.',
	service_disrupted=true,
	estimated_downtime_hours=NULL,
	financial_impact=NULL,
	financial_impact_currency=NULL,
	cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL,
	integrity_impacted=NULL,
	availability_impacted=true,
	data_impacted=NULL,
	people_impacted=true,
	systems_impacted=true,
	money_impacted=true,
	service_availability_impacted=true,
	updated_at=transaction_timestamp()
WHERE incident_id='f2FjqgqffnxCQajaprD-f';

UPDATE incident_severity_assessments SET
	severity_level='high',
	functional_impact='denial_critical',
	information_impact='unknown',
	recoverability='extended',
	affected_scope='multiple_users',
	critical_service_impact='disrupted',
	public_confidence_impact='significant',
	rationale='Una interrupción aproximada de cinco días afectó múltiples canales del mayor banco estatal y el acceso cotidiano de una base de clientes reportada en alrededor de 14 millones. La severidad refleja el impacto operativo observado en un servicio esencial, no la causa alegada ni una pérdida de integridad de datos.',
	confidence_level='medium',
	updated_at=transaction_timestamp()
WHERE incident_id='f2FjqgqffnxCQajaprD-f';

UPDATE incident_verifications SET
	has_official_statement=true,
	strongest_source_url='https://efectococuyo.com/economia/banco-de-venezuela-falla-en-el-sistema/',
	missing_evidence_items='["informe forense o telemetría que determine la causa", "vector, vulnerabilidad, malware, infraestructura o registros técnicos", "actor verificable o atribución técnica del supuesto origen estadounidense", "prueba de ransomware", "prueba de alteración, pérdida, exposición o exfiltración de datos", "resultado público de la investigación penal anunciada"]'::jsonb,
	conflicting_evidence_items='["la falla comenzó el 15 de septiembre y fue reportada antes de que el Gobierno la atribuyera a un ataque el 17 de septiembre", "el Gobierno y el banco afirmaron ataque y protección de la integridad; otras fuentes plantearon obsolescencia, falta de inversión o trabajos de reconversión sin prueba concluyente", "quejas sobre saldos u operaciones no visibles pueden reflejar procesamiento pendiente y no demuestran alteración permanente", "las fallas del 1 de octubre coincidieron con una pausa programada por la reconversión monetaria y no prueban continuidad ininterrumpida del evento"]'::jsonb,
	analyst_notes='["Un owner y dos helpers/challenges Luna/xhigh/Fast revisaron individualmente la fila; Root trató sus resultados sólo como propuestas y reconstruyó y adjudicó el grafo.", "Root abrió las seis fuentes almacenadas en Chromium. Cinco páginas/archivo renderizaron plenamente; Analítica mostró un bloqueo Cloudflare 403 y su contenido se contrastó con un reporte coincidente de La Nación del 23 de septiembre.", "Root añadió Efecto Cocuyo del 16 de septiembre, El Diario del 19, Bloomberg Línea del 29 y dos tarjetas oficiales exactas del banco para separar falla, alegación y restablecimiento.", "Root cargó individualmente 16 estados X exactos expuestos por las fuentes retenidas y añadidas mediante tarjetas oficiales: 14 estaban visibles y dos mostraron Not found. Sólo las tarjetas del banco sobre falla/restablecimiento son evidencia primaria del evento; las demás son impacto o contexto.", "Root inspeccionó individualmente los comunicados del 16, 17 y 20 de septiembre, el GIF de usuario y las fotografías sustantivas de cada página. Los comunicados prueban la posición oficial, no causalidad técnica; las fotografías son contextuales.", "No existe duplicado entre 360 incidentes. El reclamo LockBit de abril de 2023 y el fraude/phishing de 2025 contra el mismo banco son eventos distintos."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-096;source-helper:gpt-5.6-luna/xhigh/cli-096-source-r6;challenge:gpt-5.6-luna/xhigh/cli-096-source-r9;collaboration-challenge:gpt-5.6-luna/xhigh/inc-096-sources-r9',
	updated_at=transaction_timestamp()
WHERE incident_id='f2FjqgqffnxCQajaprD-f';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 94 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='f2FjqgqffnxCQajaprD-f')<>11
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='f2FjqgqffnxCQajaprD-f')<>3
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='f2FjqgqffnxCQajaprD-f')<>1
		OR (SELECT count(*) FROM record_translations WHERE record_id='f2FjqgqffnxCQajaprD-f' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='f2FjqgqffnxCQajaprD-f') OR record_id='f2FjqgqffnxCQajaprD-f:UFclUDqtixWulbmulGaQ-' OR record_id='f2FjqgqffnxCQajaprD-f:YAxAHOPKov5TiSLCDDFaJ')<>3
	THEN RAISE EXCEPTION 'Batch 94 row 96 final graph count'; END IF;
END $$;

COMMIT;
