BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='iikS7zH4GPKkaboDeIr3i')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='iikS7zH4GPKkaboDeIr3i')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='iikS7zH4GPKkaboDeIr3i')<>2
	THEN RAISE EXCEPTION 'Batch 99 row 101 graph precondition'; END IF;
	IF (SELECT count(*) FROM incidents WHERE id='h-as78_M4ksA25eSk-9pk')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='h-as78_M4ksA25eSk-9pk')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='h-as78_M4ksA25eSk-9pk')<>2
	THEN RAISE EXCEPTION 'Batch 99 row 102 graph precondition'; END IF;
	IF EXISTS (SELECT 1 FROM incident_evidence_sources WHERE id IN ('audit-row101-ivss-x-1544471357152497664','audit-row101-promo-x-1544350514036350977','audit-row102-armando-20230430'))
	THEN RAISE EXCEPTION 'Batch 99 evidence IDs already exist'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		SELECT 'iikS7zH4GPKkaboDeIr3i' UNION ALL SELECT id FROM incident_evidence_sources WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
		UNION ALL SELECT id FROM incident_chronology_events WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
		UNION ALL SELECT id::text FROM incident_classifications WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
		UNION ALL SELECT id::text FROM incident_vectors WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
		UNION ALL SELECT attacker_id FROM incident_attackers WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
		UNION ALL SELECT victim_id FROM incident_victims WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
		UNION ALL SELECT incident_id||':'||victim_id FROM incident_victims WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
	))<>32 THEN RAISE EXCEPTION 'Batch 99 row 101 expected 32 graph translations'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		SELECT 'h-as78_M4ksA25eSk-9pk' UNION ALL SELECT id FROM incident_evidence_sources WHERE incident_id='h-as78_M4ksA25eSk-9pk'
		UNION ALL SELECT id FROM incident_chronology_events WHERE incident_id='h-as78_M4ksA25eSk-9pk'
		UNION ALL SELECT id::text FROM incident_classifications WHERE incident_id='h-as78_M4ksA25eSk-9pk'
		UNION ALL SELECT id::text FROM incident_vectors WHERE incident_id='h-as78_M4ksA25eSk-9pk'
		UNION ALL SELECT attacker_id FROM incident_attackers WHERE incident_id='h-as78_M4ksA25eSk-9pk'
		UNION ALL SELECT victim_id FROM incident_victims WHERE incident_id='h-as78_M4ksA25eSk-9pk'
		UNION ALL SELECT incident_id||':'||victim_id FROM incident_victims WHERE incident_id='h-as78_M4ksA25eSk-9pk'
	))<>32 THEN RAISE EXCEPTION 'Batch 99 row 102 expected 32 graph translations'; END IF;
END $$;

-- Invalidate changed incident-local text while preserving unchanged shared actor/victim/link translations.
DELETE FROM record_translations WHERE record_id IN (
	SELECT 'iikS7zH4GPKkaboDeIr3i' UNION ALL SELECT id FROM incident_evidence_sources WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
	UNION ALL SELECT id FROM incident_chronology_events WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
	UNION ALL SELECT id::text FROM incident_classifications WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
	UNION ALL SELECT id::text FROM incident_vectors WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
);

DELETE FROM record_translations WHERE record_id IN (
	SELECT 'h-as78_M4ksA25eSk-9pk' UNION ALL SELECT id FROM incident_evidence_sources WHERE incident_id='h-as78_M4ksA25eSk-9pk'
	UNION ALL SELECT id FROM incident_chronology_events WHERE incident_id='h-as78_M4ksA25eSk-9pk'
	UNION ALL SELECT id::text FROM incident_classifications WHERE incident_id='h-as78_M4ksA25eSk-9pk'
	UNION ALL SELECT id::text FROM incident_vectors WHERE incident_id='h-as78_M4ksA25eSk-9pk'
);

-- Row 101: official IVSS X account used for a fake-NFT promotion.
UPDATE incidents SET
	title='Cuenta oficial de Twitter del IVSS utilizada para promocionar una falsa oferta de NFT (julio de 2022)',
	description='El 5 de julio de 2022, la cuenta oficial @ivssoficial del Instituto Venezolano de los Seguros Sociales publicó una falsa oferta de 1.000 NFT de «GlobinTowm». Ese mismo día, a las 20:00 hora venezolana, el IVSS informó desde @Somosivss que @ivssoficial había sido hackeada, pidió no abrir sus enlaces y dirigió al público a la nueva cuenta. Los dos posts exactos y el aviso institucional son visibles. No se ha establecido el método de acceso, la identidad del responsable, cuántas personas interactuaron con el enlace, pérdidas económicas, captura efectiva de credenciales ni acceso o filtración de datos internos. «GlobinTowm» y «Globin Town» son marcas observadas en la promoción y el aviso, no nombres verificados de un actor.',
	updated_at=transaction_timestamp()
WHERE id='iikS7zH4GPKkaboDeIr3i';

UPDATE incident_evidence_sources SET
	published_at=DATE '2022-07-06',
	published_at_raw='Visible publication: 6 July 2022 16:52 GMT-4; updated 17:03; incident described as 5 July',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full exact article text, metadata and both substantive images inspected by Root on 2026-09-01 UTC; direct browser delivery currently challenges some clients, so preserved/rendered article assets were also checked',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium',
	supported_claims='["Reports use of the IVSS Twitter account for a fake GlobinTowm NFT offer on 5 July", "reports an IVSS warning not to open the links and migration to @Somosivss", "reports approximately 284,000 followers"]'::jsonb,
	traceability='[{"inspection":"full article text and metadata inspected by Root","checked_at":"2026-09-01"},{"media":"generic hacker/NFT/IVSS hero; illustrative only","sha256":"ab5f302ee452473538f8324f8ee5a7f0526e59a4357e6734f04db69c6e2931aa"},{"media":"article screenshot of the fake NFT promotion","sha256":"2f50a73ce7beb05d507e41cf31498407d7e6d4b2c51c177f58913fc9ee2e8b85"}]'::jsonb,
	uncertainty_explanation='Secondary specialist report. It does not establish initial access, actor identity, clicks, credential capture, financial loss or institutional-data access.',
	relevance_explanation='Retained as contemporaneous Spanish-language corroboration and provenance for the fake promotion and victim warning.',
	updated_at=transaction_timestamp()
WHERE id='Gh1AjpU7j0Bt6EYIspSsM';

UPDATE incident_evidence_sources SET
	title='IVSS denuncia hackeo de su cuenta en Twitter', publisher_name='Primicia / reproducción de 2001Online',
	published_at=DATE '2022-07-06', published_at_raw='Visible publication: Wednesday 6 July 2022; modified 15 July; byline credits 2001',
	accessed_at=transaction_timestamp(), accessed_at_raw='Full exact live page, metadata and its substantive image inspected by Root in T3 collaborative browser on 2026-09-01 UTC',
	source_category='media_report', evidence_purpose='context', confidence_level='medium',
	supported_claims='["Reports the IVSS statement that @ivssoficial had been hacked", "reports a warning that the links were intended to obtain account information or access keys", "reports migration to @Somosivss"]'::jsonb,
	traceability='[{"inspection":"full exact live page and metadata rendered and read by Root","checked_at":"2026-09-01"},{"lineage":"Primicia visibly credits 2001 and substantially reproduces the 2001Online report"},{"media":"generic IVSS interior/sign photograph; illustrative only","sha256":"ef846c9a9d9076b7941a3cf09419ce811a14db45c7dc1be2d22c166d4fd203bc"}]'::jsonb,
	uncertainty_explanation='Syndicated/near-verbatim 2001 lineage, not an independent primary confirmation. The stated purpose of the links is an allegation/risk, not proof that credentials were captured.',
	relevance_explanation='Retained with disclosed lineage as context for the institutional warning.',
	updated_at=transaction_timestamp()
WHERE id='AxILj1eGXkJjX9EQ6POFg';

UPDATE incident_evidence_sources SET
	title='Cuenta de Twitter del IVSS de Venezuela es hackeada para ofrecer NFT', publisher_name='BeInCrypto / Daniel Limongi; edición Eduardo Venegas',
	published_at=DATE '2022-07-06', published_at_raw='Visible publication: 6 July 2022 18:51 UTC; updated 18:52 UTC',
	accessed_at=transaction_timestamp(), accessed_at_raw='Full exact article text, metadata and all three substantive images inspected by Root on 2026-09-01 UTC',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium',
	supported_claims='["Reports use of @ivssoficial for a fake GlobinTowm/GoblinTown NFT promotion", "reports approximately 283,000 followers", "reproduces the fake-post screenshot and IVSS warning"]'::jsonb,
	traceability='[{"inspection":"full exact article and metadata inspected by Root","checked_at":"2026-09-01"},{"media":"fake-promotion screenshot","sha256":"566ff37b9ef2521b4c811d60568aa085c190c11a90f2e36bc79f60209990be8a"},{"media":"official IVSS warning poster","sha256":"7d5c590301d20ae1bb20fa58b7be6db7da0bd39ecb24a601ab477ae714baceb2"},{"media":"generic IVSS building image; illustrative only","sha256":"40b5da10a27904463801f930db93cde34fe94d3ae7d420ef80b2b71d10271095"}]'::jsonb,
	uncertainty_explanation='Secondary report. Its suggestion that the same group also targeted El Universal is unsupported; similar branding or modus does not establish common authorship.',
	relevance_explanation='Retained as contemporaneous corroboration of the visible lure and institutional warning, not actor attribution.',
	updated_at=transaction_timestamp()
WHERE id='zaOQYa3HGc8VbdLtkSlED';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,language) VALUES
('audit-row101-ivss-x-1544471357152497664','iikS7zH4GPKkaboDeIr3i',4,'https://x.com/Somosivss/status/1544471357152497664','Aviso oficial del IVSS sobre el hackeo de @ivssoficial','Instituto Venezolano de los Seguros Sociales (@Somosivss)',DATE '2022-07-05','Visible local timestamp: 8:00 PM, 5 July 2022 (Venezuela); snowflake UTC: 2022-07-06 00:00:41Z',transaction_timestamp(),'Specific post and attached notice visibly rendered and read in a real browser by the Luna owner and Root on 2026-09-01 UTC','official_statement','primary','high','["IVSS states that @ivssoficial was hacked", "IVSS asks the public to use @Somosivss and not open links from the old account", "the attached notice describes the fake Globin Town NFT links as an attempted theft risk"]'::jsonb,'[{"x_check":"specific official embed visibly available and content/media read; no HTTP-status inference","status_id":"1544471357152497664","checked_at":"2026-09-01"},{"media_sha256":"0d6ee175d2c4433d8bf28102518e673d53f05869c493d0df7a97a30faf12241c"}]'::jsonb,'Primary institutional statement for the compromise and warning. Its name for the scam does not prove actor identity or successful credential theft.','Strongest source for victim acknowledgement, account migration and local-date chronology.',transaction_timestamp(),transaction_timestamp(),'es'),
('audit-row101-promo-x-1544350514036350977','iikS7zH4GPKkaboDeIr3i',5,'https://x.com/ivssoficial/status/1544350514036350977','Post de falsa promoción de 1.000 NFT desde @ivssoficial','Cuenta @ivssoficial (estado observado en X)',DATE '2022-07-05','Visible local timestamp: 12:00 PM, 5 July 2022 (Venezuela); snowflake UTC: 2022-07-05 16:00:29Z',transaction_timestamp(),'Specific post, canonical account state, text and attached image visibly rendered and read in a real browser by the Luna owner and Root on 2026-09-01 UTC','social_media','primary','high','["The exact status offers 1,000 New Goblins free except for gas", "the post contains a linktr.ee link and #goblintownwtf", "the currently rendered canonical card is under @ivssoficial"]'::jsonb,'[{"x_check":"specific official embed visibly available and content/media read; no HTTP-status inference","status_id":"1544350514036350977","checked_at":"2026-09-01"},{"media_sha256":"e49bbcde4ce7b611fe3d377d819c28ad0c0be96ffdb508c6125b7ad8e342c81a"}]'::jsonb,'The current card resolves under @ivssoficial while contemporary article screenshots show @goblintown_nft; this handle-state mismatch is preserved. The post proves the lure, not who controlled the account or whether anyone suffered loss.','Direct platform artifact for the promotion content and chronology.',transaction_timestamp(),transaction_timestamp(),'en');

UPDATE incident_date_summaries SET probable_start_date=DATE '2022-07-05', publicly_reported_at=DATE '2022-07-05', attacker_claimed_at=NULL, official_statement_date=DATE '2022-07-05', primary_timeline_date=DATE '2022-07-05', best_estimated_incident_date_confidence='high', updated_at=transaction_timestamp() WHERE incident_id='iikS7zH4GPKkaboDeIr3i';
UPDATE incident_chronology_events SET occurred_at=DATE '2022-07-05', event_date_raw='Exact post visible at 12:00 PM Venezuela time (16:00:29 UTC)', event_type='compromise', description='La cuenta @ivssoficial publicó una oferta falsa de 1.000 NFT con enlace externo. El post prueba el uso no autorizado descrito por el IVSS, pero no revela el método de acceso ni el responsable.', updated_at=transaction_timestamp() WHERE id='5DrGh5tM7R0pXRlQdQVjg';
UPDATE incident_chronology_events SET occurred_at=DATE '2022-07-05', event_date_raw='Exact post visible at 8:00 PM Venezuela time; 2022-07-06 00:00:41 UTC', event_type='disclosure', description='El IVSS informó desde @Somosivss que @ivssoficial había sido hackeada, pidió no abrir sus enlaces y dirigió al público a la nueva cuenta.', updated_at=transaction_timestamp() WHERE id='PDir68_uSZCniE9fh29Jz';
UPDATE incident_attackers SET aliases='[]'::jsonb, incident_role='unknown', observed_summary='No se identificó al responsable. «GlobinTowm»/«Globin Town» es el nombre observado en la promoción o el aviso, no un alias de actor verificado.', attribution_confidence='unknown', attribution_basis=NULL, claim_source_id=NULL, updated_at=transaction_timestamp() WHERE incident_id='iikS7zH4GPKkaboDeIr3i';
UPDATE incident_classifications SET confidence_level='high', rationale='El aviso oficial del IVSS y el post exacto sostienen un compromiso de cuenta; la taxonomía no implica conocimiento del vector ni del actor.', source_id='audit-row101-ivss-x-1544471357152497664', updated_at=transaction_timestamp() WHERE incident_id='iikS7zH4GPKkaboDeIr3i';
UPDATE incident_vectors SET vector='unknown', vector_detail='No hay telemetría ni declaración técnica que establezca cómo se obtuvo acceso a la cuenta. El enlace NFT fue actividad posterior al compromiso, no prueba del vector inicial.', confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp() WHERE incident_id='iikS7zH4GPKkaboDeIr3i';
UPDATE incident_impacts SET exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL, contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL, affected_system_types='["cuenta de Twitter", "presencia institucional en redes sociales"]'::jsonb, exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL, impact_description='El control y la integridad de la cuenta oficial se vieron afectados y el IVSS tuvo que dirigir al público a @Somosivss. No hay confirmación pública de clics, credenciales capturadas, pérdidas, acceso a datos internos o afectación del sitio y las prestaciones del IVSS.', service_disrupted=true, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb, confidentiality_impacted=false, integrity_impacted=true, availability_impacted=true, data_impacted=false, people_impacted=true, systems_impacted=true, money_impacted=NULL, service_availability_impacted=true, updated_at=transaction_timestamp() WHERE incident_id='iikS7zH4GPKkaboDeIr3i';
UPDATE incident_severity_assessments SET severity_level='medium', functional_impact='minimal', information_impact='integrity_loss', recoverability='unknown', affected_scope='multiple_users', critical_service_impact='none', public_confidence_impact='limited', rationale='Compromiso confirmado de una cuenta institucional con una promoción fraudulenta y pérdida de control suficiente para migrar; no se confirmó daño financiero, filtración interna ni interrupción del servicio de seguridad social.', confidence_level='medium', updated_at=transaction_timestamp() WHERE incident_id='iikS7zH4GPKkaboDeIr3i';
UPDATE incident_verifications SET has_official_statement=true, strongest_source_url='https://x.com/Somosivss/status/1544471357152497664', missing_evidence_items='["método de acceso y telemetría", "identidad del responsable", "fecha de recuperación de @ivssoficial", "clics o captura efectiva de credenciales", "pérdidas financieras", "acceso o exfiltración de datos del IVSS"]'::jsonb, conflicting_evidence_items='["El card canónico actual del post promocional aparece bajo @ivssoficial, mientras capturas contemporáneas muestran @goblintown_nft; se preserva el cambio histórico de handle sin inferir identidad", "Algunos medios llaman grupo a Goblin Town o sugieren el mismo autor de El Universal, pero no aportan atribución verificable"]'::jsonb, analyst_notes='["Los dos posts exactos fueron inspeccionados visualmente; el aviso ocurrió el 5 de julio a las 20:00 en Venezuela aunque su timestamp UTC es 6 de julio", "Primicia reproduce la línea de 2001 y no cuenta como corroboración independiente", "La finalidad de robo descrita en el aviso y los medios no demuestra que credenciales o fondos hayan sido obtenidos"]'::jsonb, review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(), verified_by='Root orchestrator after individual Luna/xhigh owner and source-level reconciliation', updated_at=transaction_timestamp() WHERE incident_id='iikS7zH4GPKkaboDeIr3i';

-- Row 102: Oryx entry in the Guacamaya/DDoSecrets ExtractivistLeaks publication.
UPDATE incidents SET
	title='Guacamaya atribuyó a Oryx Resources un conjunto de correos publicado en «ExtractivistLeaks» (agosto de 2022)',
	description='El 3 de agosto de 2022, Distributed Denial of Secrets y Enlace Hacktivista publicaron materiales atribuidos a Guacamaya, incluida una entrada sobre Oryx Resources, petrolera venezolana vinculada a la red empresarial de Samark López. DDoSecrets afirmó que el conjunto de Oryx tenía unos 133 GB y que sus correos llegaban hasta el 3 de mayo; también atribuyó a los documentos un informe sobre un derrame del 28 de abril. CyberScoop corroboró la publicación general y la inclusión de Oryx. En 2023, Armando.info informó que periodistas revisaron documentos y comunicaciones internas atribuidos a Oryx, incluido un informe de Gestión Ambiental sobre esa fecha. No están establecidos de forma independiente el acceso original, la autenticidad forense integral, el volumen o recuento exactos, los 175.000 litros ni la autoría técnica.',
	updated_at=transaction_timestamp()
WHERE id='h-as78_M4ksA25eSk-9pk';

UPDATE incident_evidence_sources SET
	title='Extractivist Leaks: Colombia, Ecuador, Chile, Brazil, Mexico and Venezuela', publisher_name='Distributed Denial of Secrets / Lorax B. Horne',
	published_at=DATE '2022-08-03', published_at_raw='Visible publication: 3 August 2022',
	accessed_at=transaction_timestamp(), accessed_at_raw='Full exact live page, metadata, Oryx entry, outbound corpus links and embedded exact X card inspected by Root in a real browser on 2026-09-01 UTC',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='medium', archived_url='https://web.archive.org/web/20220803192712id_/https://ddosecrets.substack.com/p/extractivist-leaks-colombia-ecuador-chile-brazil',
	supported_claims='["DDoSecrets says it co-published ExtractivistLeaks with Enlace from source Guacamaya", "the release lists Oryx Resources of Venezuela and claims approximately 133 GB", "the release says emails extend to 3 May 2022", "the release attributes an environmental report to an alleged 28 April spill and claims 175,000 litres"]'::jsonb,
	traceability='[{"inspection":"full exact live release and Oryx section rendered and read by Root","checked_at":"2026-09-01"},{"archive":"Wayback capture 20220803192712 inspected by the Luna reviewer"},{"x_check":"embedded exact Emma Best status 1550947848023310336 visibly rendered; it is a July 23 Guacamaya teaser and does not mention Oryx, volume, access or the spill"}]'::jsonb,
	uncertainty_explanation='Primary source for the publication and its claims, not forensic proof of acquisition, complete authenticity, exact size/count, spill volume or technical authorship. Enlace is the same campaign lineage, not independent corroboration.',
	relevance_explanation='Strongest provenance for the public release and Oryx-specific allegations.', updated_at=transaction_timestamp()
WHERE id='f0g3OuKD8CqXUn5QRj52b';

UPDATE incident_evidence_sources SET
	publisher_name='CyberScoop / AJ Vicens', published_at=DATE '2022-08-03', published_at_raw='Visible publication: 3 August 2022',
	accessed_at=transaction_timestamp(), accessed_at_raw='Full exact live article, metadata and hero image inspected by Root on 2026-09-01 UTC',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', archived_url='https://web.archive.org/web/20220803185745id_/https://www.cyberscoop.com/environmentalist-hacktivist-collective-mining-company/',
	supported_claims='["Reports publication of more than 2 TB attributed to Guacamaya", "names Oryx as a Venezuelan oil company included in the release", "reports DDoSecrets publication of the campaign statement"]'::jsonb,
	traceability='[{"inspection":"full exact live article and metadata rendered and read by Root","checked_at":"2026-09-01"},{"archive":"Wayback capture 20220803185745 inspected by the Luna reviewer"},{"media":"generic Guatemala/indigenous-municipality hero photograph; illustrative and not Oryx incident evidence"}]'::jsonb,
	uncertainty_explanation='Independent publisher but reporting the same public release. It does not support the Oryx-specific 133 GB, 170,000-message or spill-volume claims, nor an access vector.',
	relevance_explanation='Retained as independent secondary corroboration that the campaign was published and included Oryx.', updated_at=transaction_timestamp()
WHERE id='235y5e2cQWXvYcJ-vfVVQ';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,language) VALUES
('audit-row102-armando-20230430','h-as78_M4ksA25eSk-9pk',3,'https://armando.info/cuando-el-tesoro-le-cerro-la-puerta-a-samark-lopez-el-aissami-le-abrio-la-ventana/','Cuando el Tesoro le cerró la puerta a Samark López, El Aissami le abrió la ventana','Armando.info / Johanna Osorio y Carlos Crespo',DATE '2023-04-30','Visible publication: 30 April 2023',transaction_timestamp(),'Full exact live investigation, metadata and relevant article media inspected by Root on 2026-09-01 UTC','media_report','corroborating','medium','["Journalists report reviewing Oryx institutional emails, reports, presentations and internal communications obtained through Forbidden Stories", "the investigation describes Oryx corporate links to Samark López associates", "it reports review of an Oryx Environmental Management document concerning a 28 April 2022 spill"]'::jsonb,'[{"inspection":"full exact live investigation rendered and read by Root","checked_at":"2026-09-01"},{"media":"article images provide corporate/contextual illustration; sensitive payroll/personal-data graphics were not used as independent incident proof"}]'::jsonb,'Later independent reporting corroborates the existence and content context of documents attributed to Oryx, not the initial access, full corpus authenticity, exact size/count, 175,000-litre figure or technical actor.', 'Added as the strongest independent corroboration that journalists reviewed Oryx-attributed internal materials.',transaction_timestamp(),transaction_timestamp(),'es');

UPDATE incident_date_summaries SET probable_start_date=NULL, publicly_reported_at=DATE '2022-08-03', attacker_claimed_at=DATE '2022-08-03', official_statement_date=NULL, primary_timeline_date=DATE '2022-08-03', best_estimated_incident_date_confidence='medium', updated_at=transaction_timestamp() WHERE incident_id='h-as78_M4ksA25eSk-9pk';
UPDATE incident_chronology_events SET occurred_at=DATE '2022-04-28', event_date_raw='Date of an environmental-management report described in published/reviewed documents; not a technical incident-start date', event_type='other', description='Según la publicación y una revisión periodística posterior de documentos atribuidos a Oryx, un informe de Gestión Ambiental se refería a un derrame del 28 de abril de 2022. Las fuentes revisadas no verifican de forma independiente el volumen de 175.000 litros.', updated_at=transaction_timestamp() WHERE id='E4-IxKyNc37FiD__Pk1_6';
UPDATE incident_chronology_events SET occurred_at=DATE '2022-08-03', event_date_raw='Visible publication date on DDoSecrets and CyberScoop', event_type='publication', description='DDoSecrets y Enlace publicaron materiales atribuidos a Guacamaya; la entrada Oryx alegó unos 133 GB y correos hasta el 3 de mayo. CyberScoop confirmó la publicación general y la inclusión de Oryx, no las cifras específicas.', updated_at=transaction_timestamp() WHERE id='THdzjcAfRJn2kvuoVyUeI';
UPDATE incident_classifications SET confidence_level='medium', rationale='La publicación de correos/documentos atribuidos a Oryx y su revisión periodística sostienen una divulgación alegada; la adquisición, autenticidad integral y mecánica no fueron verificadas forénsicamente.', source_id='f0g3OuKD8CqXUn5QRj52b', updated_at=transaction_timestamp() WHERE incident_id='h-as78_M4ksA25eSk-9pk';
UPDATE incident_vectors SET vector='unknown', vector_detail='No se publicó telemetría ni evidencia específica suficiente para establecer el vector inicial contra Oryx; el comunicado general de Guacamaya no prueba el método en este caso.', confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp() WHERE incident_id='h-as78_M4ksA25eSk-9pk';
UPDATE incident_impacts SET exfiltration_claimed=true, exfiltration_confirmed=NULL, data_leak_confirmed=NULL, contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL, affected_system_types='[]'::jsonb, exposed_data_types='["correo corporativo atribuido", "comunicaciones internas atribuidas", "informes y presentaciones atribuidos", "informe ambiental atribuido"]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL, impact_description='DDoSecrets afirmó publicar un conjunto de aproximadamente 133 GB de Oryx. Armando.info informó que periodistas revisaron correos, reportes, presentaciones y comunicaciones internas atribuidos a la empresa. No se verificaron forénsicamente el acceso, la autenticidad integral, el volumen o recuento, los datos personales, las credenciales, pérdidas ni una interrupción operativa.', service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb, confidentiality_impacted=true, integrity_impacted=false, availability_impacted=false, data_impacted=true, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL, service_availability_impacted=false, updated_at=transaction_timestamp() WHERE incident_id='h-as78_M4ksA25eSk-9pk';
UPDATE incident_severity_assessments SET severity_level='medium', functional_impact='none', information_impact='proprietary_data', recoverability='unknown', affected_scope='organization', critical_service_impact='none', public_confidence_impact='moderate', rationale='Publicación alegada de un corpus corporativo grande y revisión periodística de materiales atribuidos a Oryx, sin validación forense de volumen, autenticidad, acceso o impacto operativo.', confidence_level='medium', updated_at=transaction_timestamp() WHERE incident_id='h-as78_M4ksA25eSk-9pk';
UPDATE incident_verifications SET has_official_statement=false, strongest_source_url='https://ddosecrets.substack.com/p/extractivist-leaks-colombia-ecuador-chile-brazil', missing_evidence_items='["corpus o muestra con hash y cadena de custodia", "recuento y volumen exactos", "telemetría, acceso y vector inicial", "declaración o desmentido de Oryx", "confirmación independiente del volumen del derrame", "prueba técnica de autoría"]'::jsonb, conflicting_evidence_items='["Las cifras 133 GB, más de 170.000 mensajes y 175.000 litros proceden de la misma línea de publicación; CyberScoop no las confirma y Armando.info corrobora documentos y fecha, no esas cifras", "DDoSecrets llama a Oryx propiedad de Samark López; Armando.info documenta vínculos societarios mediante asociados, por lo que el registro usa la fórmula vinculada a su red empresarial"]'::jsonb, analyst_notes='["DDoSecrets y Enlace comparten la misma línea de campaña y no cuentan como corroboraciones independientes", "CyberScoop confirma la publicación y la inclusión de Oryx únicamente", "Armando.info informó revisión independiente de documentos atribuidos a Oryx, pero no del acceso ni de las cifras exactas", "El post X 1550947848023310336 fue inspeccionado en navegador/archivo: es un teaser general de Guacamaya y no menciona Oryx"]'::jsonb, review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(), verified_by='Root orchestrator after individual Luna/xhigh owner and source-level reconciliation', updated_at=transaction_timestamp() WHERE incident_id='h-as78_M4ksA25eSk-9pk';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='iikS7zH4GPKkaboDeIr3i')<>5
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='h-as78_M4ksA25eSk-9pk')<>3
	THEN RAISE EXCEPTION 'Batch 99 postcondition evidence counts'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		SELECT 'iikS7zH4GPKkaboDeIr3i' UNION ALL SELECT id FROM incident_evidence_sources WHERE incident_id='iikS7zH4GPKkaboDeIr3i' UNION ALL SELECT id FROM incident_chronology_events WHERE incident_id='iikS7zH4GPKkaboDeIr3i' UNION ALL SELECT id::text FROM incident_classifications WHERE incident_id='iikS7zH4GPKkaboDeIr3i' UNION ALL SELECT id::text FROM incident_vectors WHERE incident_id='iikS7zH4GPKkaboDeIr3i'
	))<>0 THEN RAISE EXCEPTION 'Batch 99 row 101 stale local translations remain'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		SELECT 'h-as78_M4ksA25eSk-9pk' UNION ALL SELECT id FROM incident_evidence_sources WHERE incident_id='h-as78_M4ksA25eSk-9pk' UNION ALL SELECT id FROM incident_chronology_events WHERE incident_id='h-as78_M4ksA25eSk-9pk' UNION ALL SELECT id::text FROM incident_classifications WHERE incident_id='h-as78_M4ksA25eSk-9pk' UNION ALL SELECT id::text FROM incident_vectors WHERE incident_id='h-as78_M4ksA25eSk-9pk'
	))<>0 THEN RAISE EXCEPTION 'Batch 99 row 102 stale local translations remain'; END IF;
END $$;

COMMIT;
