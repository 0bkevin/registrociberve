BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='5xd-GbXZCXHIOY7XjyAU0')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0')<>7
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0')<>3
	THEN RAISE EXCEPTION 'Batch 93 row 95 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='5xd-GbXZCXHIOY7XjyAU0' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0') OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0') OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0'))<>64
	THEN RAISE EXCEPTION 'Batch 93 row 95 expected 64 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='5xd-GbXZCXHIOY7XjyAU0'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0')
	OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0')
	OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0');

DELETE FROM incident_evidence_sources
WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0'
	AND id IN ('qzi4fgaiFIb_vTaqnr2GB','YW280tD-C6wCNmrC-ugSr','audit-src-5xd-GbXZCXHIOY7XjyAU0-7');

UPDATE incident_evidence_sources
SET display_order=display_order+100
WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0';

UPDATE incident_evidence_sources SET
	display_order=5,
	title='#teamHDP — Venezuelan hacker group exposes DCGIM and SEBIN',
	publisher_name='The Cyber Shafarat / Treadstone 71',
	published_at=DATE '2021-09-17',
	published_at_raw='Visible article date: 17 September 2021; page metadata resolves to 18 September UTC',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article, its target profile image and all seven linked PDFs individually inspected by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["The article publicly attributed a DGCIM/SEBIN document disclosure to TeamHDP and described alleged profiles, locations, tasks and work plans", "all seven linked PDFs are currently accessible and together contain 160 pages of DGCIM-labelled reports/profile pages and a work-plan presentation", "the files demonstrate public availability of alleged material but do not authenticate its origin, completeness, source system or acquisition", "the detailed material is DGCIM-focused; SEBIN is a broad contextual allegation rather than a separately evidenced dataset"]'::jsonb,
	traceability='[{"inspection":"full live article rendered and read by Root","checked_at":"2026-09-01"},{"media":"the target profile image was individually inspected but contains personal data and is not reproduced in the report","sha256":"f570a94d0c4481ec2a922fd0b60c1f3edf30ddc7c88810d16113e94c842d11c3"},{"attachment":"wp-1631922678083.pdf","pages":26,"sha256":"c71843f87fcd28a0d0be72e41e1a564d538031962a3f756df0060237e96452f2"},{"attachment":"wp-1631922711998.pdf","pages":29,"sha256":"beffa7fff1c839c9a3d41a861057a6d61adf40c1c5e110f9a4e630f6d15faa05"},{"attachment":"wp-1631922747647.pdf","pages":23,"sha256":"99abf2cb1fb5e6a9db715992ac052c99b3ba1a625a8e2c0a60551684f409c086"},{"attachment":"wp-1631922759012.pdf","pages":20,"sha256":"df78eb9fa99b04eb367e82fb7df9ec34a948e7b424b7bc542e031bc8e514392f"},{"attachment":"wp-1631922771708.pdf","pages":31,"sha256":"4e3c3087bf9c6cff07baee4708c1fe56aaa27d96b0982d25c5c75e9cf05990ec"},{"attachment":"wp-1631922781393.pdf","pages":22,"sha256":"93c844efcaa6bfa30dd2025cbf6970bd0530be386523d9085bd4aa6192c5bac9"},{"attachment":"wp-1631922791557.pdf","pages":9,"sha256":"3896fdc4ec00414b1e742e6bd0b6c34cc8709ce086186932340cc63a3f6ea886"},{"x_check":"no exact X status URL or status ID appears in this source"}]'::jsonb,
	uncertainty_explanation='Security/intelligence commentary relaying actor-supplied or source-supplied material. The documents are publicly readable and internally labelled, but there is no digital signature, authoritative provenance, source-system hash, forensic chain or DGCIM confirmation.',
	relevance_explanation='Retained as evidence of public document publication and the claim narrative, not as confirmation of an intrusion or authentic government records.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='zrauAoYmwMcfz2WnsSrWJ';

UPDATE incident_evidence_sources SET
	display_order=6,
	title='Un ciberataque a la Inteligencia militar del régimen de Maduro reveló que agentes de Hezbollah se refugian en Venezuela',
	publisher_name='Infobae',
	published_at=DATE '2021-10-26',
	published_at_raw='Visible publication: 26 October 2021 09:18 EST',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article and its substantive editorial image inspected in real Chromium by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["Infobae reported that TeamHDP alleged access to DGCIM databases and described alleged Hezbollah-linked records", "the article explicitly depends on an Israel Hayom report by Damian Pachter, a TeamHDP member and unnamed or former intelligence sources", "the source does not independently authenticate access, the alleged records, their origin or the named-person allegations"]'::jsonb,
	traceability='[{"inspection":"full live article rendered and read by Root","checked_at":"2026-09-01"},{"dependency":"derivative of Israel Hayom; not counted as independent technical corroboration"},{"media":"generic Reuters Hezbollah photograph individually inspected; it is contextual and supplies no incident evidence","sha256":"2897fe9e9ce8f528ea23890f430f15175f1bc5066010d8a7d7f470b37821773e"},{"x_check":"no exact X status URL or status ID appears in this source"}]'::jsonb,
	uncertainty_explanation='Secondary derivative reporting based on an actor member and unnamed sources. It supports later public reporting, not forensic validation or official confirmation.',
	relevance_explanation='Retained for the October reporting phase and its explicit source dependence; downgraded from high confidence.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='nwUZ9cRxUM1CVdiD06TaO';

UPDATE incident_evidence_sources SET
	display_order=1,
	title='Archivos confidenciales de la DGCIM extraídos por el TeamHDP disparan alarmas de autoridades colombianas',
	publisher_name='DataConfirmada / Data Confirmada',
	published_at=DATE '2021-09-14',
	published_at_raw='Open Graph and JSON-LD datePublished: 2021-09-14T15:17:47+00:00',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article, target hero and all eight directly linked office files individually fetched and inspected by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='primary',
	confidence_level='medium',
	supported_claims='["DataConfirmada said its newsroom received confidential DGCIM-related material and publicly linked seven DOCX reports and one PPT work plan", "the article describes more than 100 pages containing alleged names, profiles, locations, tasks and work plans concerning Colombia", "all eight direct files are currently accessible and contain alleged DGCIM or military-counterintelligence report and work-plan material", "the publication does not authenticate the files, prove their source system or demonstrate how they were acquired"]'::jsonb,
	traceability='[{"inspection":"full live article rendered and read by Root","checked_at":"2026-09-01"},{"media":"target HACKED/DGCIM graphic individually inspected; it is editorial artwork rather than technical proof","sha256":"1efa2e1eee7f03cd80735a783592f10de2513546136d1c42ae257fe0d30f2540"},{"attachment":"CASO_AGENTES_CONTRAINTELIGENCIA_QUE_OPERAN_EN_COLOMBIA.docx","sha256":"cd6f3de19159a24c4c44a19f07acf3b65723c34dc3cd840a58ac4fef2810df54"},{"attachment":"CASO_AGENTES_DE_CONTRAINTELIGENCIA_MILITAR_2.docx","sha256":"cb41a473c56cc28f17f51c37fdf1cc78a1488f55e21f6ed70715e0119a01769d"},{"attachment":"CASO-AGENTES-DE-CONTRAINTELIGENCIA-MILITAR-3.docx","sha256":"71da150be04b49cc645da442159702780e4b29be279a6427f7e4f4bb02b37958"},{"attachment":"CASO_AGENTES_DE_CONTRAINTELIGENCIA_MILITAR_4.docx","sha256":"2db9d4bc4ddeff3039cf9b6456cc110db560678538667ba6867d4504cda74124"},{"attachment":"CASO_AGENTES_DE_CONTRAINTELIGENCIA_MILITAR_5.docx","sha256":"9f532b8e2bdee09a54b0413b36627bb1839a27345aa3ce3ead9af78122ef3d20"},{"attachment":"CASO_AGENTES_DE_CONTRAINTELIGENCIA_MILITAR_6_2.docx","sha256":"d53463f5afef79d27d07df70d009136548f5aa64ac9bdc7d575d2d7c7251f9c1"},{"attachment":"7.-CASO-AGENTES-DE-CONTRAINTELIGENCIA-MILITAR-7.docx","sha256":"bc74b31ee3859e3e3d3be99f803fec0ee8a4463fd847633f093fc09ed73d7929"},{"attachment":"Plan-de-Trabajo-DGCOM.ppt","sha256":"fe6368424b74de389c2d739b490a2c199ebe2e5843ae7a1c36058f809e64054a"},{"safety":"files contain alleged personal profiles; inspected for provenance/content but personal details are not reproduced"},{"x_check":"no exact X status URL or status ID appears in this source"}]'::jsonb,
	uncertainty_explanation='Strongest public artifact source, but it is a media publisher and recipient of alleged files, not an official repository or forensic examiner. Internal labels and contents do not prove authenticity, completeness, origin or unauthorized access.',
	relevance_explanation='Retained as primary publication evidence for the public document set and corrected from the unsupported 1 September date to visible 14 September metadata.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='audit-src-5xd-GbXZCXHIOY7XjyAU0-5';

UPDATE incident_evidence_sources SET
	display_order=2,
	title='Grupo de hackers venezolanos filtran información sobre agentes del DGCIM haciendo trabajos de inteligencia en Colombia',
	publisher_name='TheFreedomPost / Redacción TFP',
	published_at=DATE '2021-09-14',
	published_at_raw='Visible byline/date: Redacción TFP, 14 September 2021',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live article and all nine exact embedded status IDs inspected through official browser embeds by Root on 2026-09-01 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["The contemporaneous article reported a TeamHDP/System Failure claim involving alleged DGCIM documents and operations in Colombia", "two exact Tamara Suju amplification posts are visibly available and one displays an alleged document page", "all seven exact actor-account posts currently return Not found; article transcriptions preserve claims but are not direct browser verification", "the article does not authenticate the document image, actor identity, access or source-system provenance"]'::jsonb,
	traceability='[{"inspection":"full live article rendered and read by Root","checked_at":"2026-09-01"},{"x_check":"real browser, official platform.twitter.com embeds","statuses":[{"id":"1437828567921045505","account":"@TAMARA_SUJU","result":"visible; amplification of alleged DGCIM documents; one image"},{"id":"1437833506390937607","account":"@TAMARA_SUJU","result":"visible; quotes the first post and calls for a denunciation; repeats the same image"},{"id":"1437813283684225032","account":"@failure_sistem","result":"Not found"},{"id":"1437815295557709825","account":"@failure_sistem","result":"Not found"},{"id":"1437816201367990278","account":"@failure_sistem","result":"Not found"},{"id":"1437816776230940673","account":"@failure_sistem","result":"Not found"},{"id":"1437818213195296772","account":"@failure_sistem","result":"Not found"},{"id":"1437819970168184833","account":"@failure_sistem","result":"Not found"},{"id":"1437820269897322504","account":"@failure_sistem","result":"Not found"}]},{"media":"the repeated Tamara Suju attachment was individually inspected; it depicts an alleged confidential report page, but has no independently authenticated provenance and is not reproduced because it contains sensitive allegations","sha256":"61d96dd7d409652c0c0ef3e800625acc71a2adb68bcf534ed8e4a75ef42a54d0"}]'::jsonb,
	uncertainty_explanation='Contemporaneous opposition/activist reporting and social amplification. The target documents and actor claims are public, but the article provides no forensic or official authentication.',
	relevance_explanation='Retained for the earliest contemporaneous publication/claim phase and exact-post provenance, carefully separated from proof of an intrusion.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='audit-src-5xd-GbXZCXHIOY7XjyAU0-6';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row95-x-tamarasuju-1437828567921045505','5xd-GbXZCXHIOY7XjyAU0',3,'https://x.com/TAMARA_SUJU/status/1437828567921045505','Tamara Suju amplifica documentos atribuidos a la DGCIM','Tamara Suju / @TAMARA_SUJU',DATE '2021-09-14','Visible official embed timestamp: 5:20 PM, 14 September 2021',transaction_timestamp(),'Exact official platform.twitter.com card and its sole attachment visibly inspected by Root on 2026-09-01 UTC','social_media','corroborating','medium',NULL,'["The visible post says hackers obtained documents alleging more than 200 DGCIM agents conducting intelligence, espionage and sabotage work in Colombia", "the attached image depicts one alleged confidential report page", "the post amplifies the document claim but does not authenticate the file, prove system access or establish TeamHDP as the intruder"]'::jsonb,'[{"x_check":"exact official browser embed visibly available","status_id":"1437828567921045505","account":"@TAMARA_SUJU","timestamp":"2021-09-14 17:20 displayed local platform time"},{"media":"sole attachment individually inspected; alleged report page, not independently authenticated and not reproduced because of sensitive content","sha256":"61d96dd7d409652c0c0ef3e800625acc71a2adb68bcf534ed8e4a75ef42a54d0"}]'::jsonb,'Independent public amplification of alleged material, not forensic verification or an official statement.','Added as an exact browser-verified contemporaneous post supporting publication history only.',transaction_timestamp(),transaction_timestamp(),NULL,'es'),
('audit-row95-x-tamarasuju-1437833506390937607','5xd-GbXZCXHIOY7XjyAU0',4,'https://x.com/TAMARA_SUJU/status/1437833506390937607','Tamara Suju pide denunciar las alegadas operaciones de inteligencia','Tamara Suju / @TAMARA_SUJU',DATE '2021-09-14','Visible official embed timestamp: 5:39 PM, 14 September 2021',transaction_timestamp(),'Exact official platform.twitter.com card and quoted parent attachment visibly inspected by Root on 2026-09-01 UTC','social_media','context','low',NULL,'["The visible post quotes the earlier document-amplification post and calls on Colombian authorities to denounce alleged foreign intelligence activity", "it repeats the same alleged document image and adds no independent technical validation"]'::jsonb,'[{"x_check":"exact official browser embed visibly available","status_id":"1437833506390937607","account":"@TAMARA_SUJU","timestamp":"2021-09-14 17:39 displayed local platform time"},{"dependency":"quotes status 1437828567921045505 and repeats its attachment; not an independent confirmation"}]'::jsonb,'Advocacy/amplification post dependent on the preceding allegation and unauthenticated document image.','Added as exact context for the public response, not as confirmation of an attack.',transaction_timestamp(),transaction_timestamp(),NULL,'es');

UPDATE incidents SET
	title='TeamHDP/System Failure afirmó haber divulgado documentos atribuidos a la DGCIM sobre operaciones en Colombia (septiembre de 2021)',
	description='El 14 de septiembre de 2021, DataConfirmada y TheFreedomPost publicaron una reclamación atribuida a TeamHDP/System Failure y enlaces a documentos presentados como informes y planes de la Dirección General de Contrainteligencia Militar (DGCIM) sobre agentes y operaciones en Colombia. Dos publicaciones exactas de Tamara Suju amplificaron el material; los siete estados exactos de la cuenta del actor incorporados por TheFreedomPost ya no están disponibles. Los quince archivos enlazados revisados contienen material rotulado como DGCIM o contrainteligencia y perfiles personales, pero no existe autenticación oficial o forense, firma digital, cadena de custodia, hash del sistema de origen ni prueba del método de obtención. El SEBIN aparece sólo como mención contextual. La divulgación de más de 5.000 archivos de la Armada en junio de 2022 es un incidente distinto y se retira de este grafo.',
	updated_at=transaction_timestamp()
WHERE id='5xd-GbXZCXHIOY7XjyAU0';

UPDATE incident_date_summaries SET
	probable_start_date=NULL,
	publicly_reported_at=DATE '2021-09-14',
	attacker_claimed_at=DATE '2021-09-14',
	ransom_deadline=NULL,
	official_statement_date=NULL,
	primary_timeline_date=DATE '2021-09-14',
	best_estimated_incident_date_confidence='low',
	updated_at=transaction_timestamp()
WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0';

UPDATE incident_chronology_events SET
	sequence=1,
	occurred_at=DATE '2021-09-14',
	event_date_raw='DataConfirmada metadata and TheFreedomPost visible publication date; seven embedded actor status IDs fall on 14 September but now render Not found',
	event_type='claim',
	description='DataConfirmada y TheFreedomPost publicaron la reclamación atribuida a TeamHDP/System Failure y documentos presentados como material de la DGCIM. La publicación está verificada; la autenticidad y el origen de los archivos y el acceso no.',
	updated_at=transaction_timestamp()
WHERE id='cyFjfCwI-JWpuF_O5EGkB';

UPDATE incident_chronology_events SET
	sequence=2,
	occurred_at=DATE '2021-10-26',
	event_date_raw='Visible Infobae publication date; article explicitly depends on Israel Hayom reporting',
	event_type='publication',
	description='Infobae reprodujo un reporte de Israel Hayom sobre supuestos registros de la DGCIM relacionados con personas alegadamente vinculadas a Hezbollah; la cadena depende del actor y de fuentes anónimas y no autentica los datos.',
	updated_at=transaction_timestamp()
WHERE id='Dm_FfjSK5cwXK7QsWBIWj';

DELETE FROM incident_chronology_events
WHERE id='yDd-IMzSP2fNNaH1mrUP7' AND incident_id='5xd-GbXZCXHIOY7XjyAU0';

UPDATE incident_attackers SET
	incident_role='claimed_actor',
	observed_summary='DataConfirmada, TheFreedomPost y Cyber Shafarat atribuyeron públicamente la divulgación a TeamHDP/System Failure. Los siete estados exactos de la cuenta @failure_sistem incorporados por TheFreedomPost ahora muestran Not found; no existe atribución técnica o forense independiente.',
	observed_malware_type=NULL,
	observed_malware_family=NULL,
	observed_variant=NULL,
	attribution_confidence='low',
	attribution_basis='actor_claim',
	claim_source_id='audit-src-5xd-GbXZCXHIOY7XjyAU0-6',
	updated_at=transaction_timestamp()
WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0' AND attacker_id='vkTBRBHSOzCVdcOhyH66K';

UPDATE incident_classifications SET
	category='information_content_security',
	subcategory='leak_of_confidential_information',
	confidence_level='medium',
	rationale='Varias fuentes publicaron archivos y páginas presentados como documentos confidenciales de la DGCIM y atribuyeron la divulgación a TeamHDP. La presencia pública del material está verificada, pero su autenticidad, origen, extracción y acceso al sistema no.',
	source_id='audit-src-5xd-GbXZCXHIOY7XjyAU0-5',
	updated_at=transaction_timestamp()
WHERE id='c23fa7e3-f492-46ce-8d2b-8f9a6180ad00';

UPDATE incident_vectors SET
	vector='unknown',
	vector_detail='Ninguna fuente revisada revela credenciales, vulnerabilidad, exploit o ruta técnica de acceso. La publicación de archivos no demuestra el vector ni siquiera el acceso a un sistema de la DGCIM.',
	confidence_level='unknown',
	source_id=NULL,
	updated_at=transaction_timestamp()
WHERE id='b883f6ef-801a-4051-8016-b419089b44b3';

UPDATE incident_impacts SET
	exfiltration_claimed=true,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=true,
	contains_credentials=NULL,
	affected_system_types='[]'::jsonb,
	exposed_data_types='["perfiles personales alegadamente vinculados a la DGCIM", "ubicaciones, tareas y planes de trabajo alegados", "informes de contrainteligencia alegados"]'::jsonb,
	exposed_file_types='["pdf", "docx", "ppt"]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='Quince archivos enlazados públicamente contienen documentos rotulados como DGCIM o contrainteligencia, planes de trabajo y perfiles personales alegados. Se verificó su publicación y contenido visible, no su autenticidad, procedencia, integridad, extracción ni origen de sistema. No hay evidencia de indisponibilidad o afectación operativa. El valor service_disrupted=false representa ausencia de reporte de interrupción.',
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
	money_impacted=false,
	service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0';

UPDATE incident_severity_assessments SET
	severity_level='medium',
	functional_impact='none',
	information_impact='government_sensitive',
	recoverability='unknown',
	affected_scope='organization',
	critical_service_impact='none',
	public_confidence_impact='limited',
	rationale='La publicación incluye material presentado como sensible y perfiles personales alegadamente vinculados a una entidad de inteligencia, lo que podría ser serio si fuera auténtico. La autenticidad, origen, acceso, alcance y efecto real no están confirmados y no se reportó interrupción operativa.',
	confidence_level='low',
	updated_at=transaction_timestamp()
WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0';

UPDATE incident_verifications SET
	has_official_statement=false,
	strongest_source_url='https://www.dataconfirmada.com/archivos-confidenciales-de-la-dgcim-extraidos-por-el-teamhdp-disparan-alarmas-de-autoridades-colombianas/',
	missing_evidence_items='["confirmación oficial de la DGCIM", "firma digital, metadata verificable o cadena de custodia que autentique los archivos", "hashes o registros del sistema de origen", "artefacto técnico, vector o prueba forense de acceso o extracción", "validación independiente de las identidades, funciones y alegaciones contenidas en los perfiles", "conjunto independiente y exclusivo del SEBIN"]'::jsonb,
	conflicting_evidence_items='["Cyber Shafarat titula el relato como DGCIM y SEBIN, pero el material detallado revisado se concentra en la DGCIM y contrainteligencia militar", "los siete estados exactos de @failure_sistem incorporados por TheFreedomPost ya no están disponibles, aunque el artículo conserva transcripciones", "Infobae depende de Israel Hayom, un miembro de TeamHDP y fuentes anónimas; no es corroboración técnica independiente", "la cobertura de junio de 2022 sobre más de 5.000 archivos corresponde a la Armada y al Ministerio de Defensa y fue retirada de este grafo"]'::jsonb,
	analyst_notes='["Un owner Luna/xhigh/Fast y dos source/challenge helpers Luna/xhigh/Fast revisaron individualmente esta fila; Root trató sus resultados como propuestas y reconstruyó y adjudicó el grafo independientemente.", "Root abrió individualmente los siete URL almacenados. Cuatro se retienen; La Patilla e Infobae de junio de 2022 fueron removidos sólo de esta fila y permanecen en el incidente distinto de la Armada. ABC Noticias falló por DNS y su título era de Inteligencia Naval, por lo que también se retiró de esta fila.", "Root inspeccionó individualmente los siete PDF enlazados por Cyber Shafarat, de 160 páginas en total, y los siete DOCX y un PPT enlazados por DataConfirmada. Se registraron hashes sin reproducir datos personales. La disponibilidad y rotulación interna no prueban autenticidad ni extracción.", "Root inspeccionó en navegador real los nueve estados exactos de TheFreedomPost: los dos de Tamara Suju están visibles y repiten una imagen alegada; los siete de @failure_sistem muestran Not found. La imagen se inspeccionó pero no se reproduce por contener alegaciones personales sensibles.", "Las imágenes editoriales de Cyber Shafarat, Infobae 2021, La Patilla 2022, Infobae 2022 y DataConfirmada fueron inspeccionadas individualmente; sólo las primeras y la tarjeta social muestran material alegadamente específico, sin autenticación.", "No existe duplicado entre los 360 incidentes. El registro UtEfx9noKIrz-w9RUZGW9 es la divulgación distinta de la Armada de junio de 2022; los otros casos de DGCIM y TeamHDP tienen fechas, superficies y reclamos diferentes."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-095;source-helper:gpt-5.6-luna/xhigh/cli-095-source-r6;challenge:gpt-5.6-luna/xhigh/cli-095-source-r9',
	updated_at=transaction_timestamp()
WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 93 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0')<>6
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0')<>2
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0')<>1
		OR (SELECT count(*) FROM record_translations WHERE record_id='5xd-GbXZCXHIOY7XjyAU0' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0') OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0') OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='5xd-GbXZCXHIOY7XjyAU0'))<>5
	THEN RAISE EXCEPTION 'Batch 93 row 95 final graph count'; END IF;
END $$;

COMMIT;
