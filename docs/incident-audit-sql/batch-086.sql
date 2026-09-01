BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='u7ljGln6-R5Ofk7VVcVJG')<>1 OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG')<>3 OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG')<>4 THEN RAISE EXCEPTION 'Batch 86 row 87 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='u7ljGln6-R5Ofk7VVcVJG' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG') OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG') OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG'))<>38 THEN RAISE EXCEPTION 'Batch 86 row 87 expected 38 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='u7ljGln6-R5Ofk7VVcVJG'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG')
	OR record_id=(SELECT victim_id FROM incident_victims WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG');

UPDATE incident_evidence_sources SET
	title='Preliminar report: State sponsored phishing against healthcare workers amid COVID-19 pandemic in Venezuela',
	publisher_name='VE sin Filtro',
	published_at=DATE '2020-04-27',
	published_at_raw='Published 27 April 2020 at 20:12 UTC; page says originally published in Spanish and updated 28 April 2020',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 5,192-character English report and all four body images plus social preview inspected by Root on 2026-08-31 UTC',
	source_category='security_research',
	evidence_purpose='primary',
	confidence_level='high',
	supported_claims='["VE sin Filtro observed false CANTV DNS responses for heroesdesaludve.info by 19:26 VET on 26 April 2020", "the false response sent users toward the look-alike domain heroesdesaludve.co and saludvzla.com later pointed to the same server", "the clone requested identity, residence, contact, work and official-document information", "the report attributes infrastructure participation to state-owned CANTV but publishes no victim-submission count"]'::jsonb,
	traceability='[{"inspection":"full live report rendered/read by Root","checked_at":"2026-08-31","page_screenshot_sha256":"e1f976bf1fc76b1df173d9e2a2f1865c498ba2330fd9e62b15d78b72926fd168"},{"social_preview":"VE sin Filtro Héroes de la Salud phishing card","sha256":"946713f8faf6eb0007659d43579e488f0f2bcb4c73d304129c4f42a5023fc82d"},{"body_image":"side-by-side legitimate and clone pages","sha256":"0fdf1a461bf05e61f0c329bdc614028a6a34c3054f54f2324a4adb310dc11c2c"},{"body_image":"Chrome certificate warning on legitimate domain","sha256":"2d5bd24c3a8d9bfc018fcc125ef2764397204e07882ca320f7a29f75f30d8c6f"},{"body_image":"clone registration form with personal fields","sha256":"b912b710e22991d0e47e969e69c0ca26cabfbd3711a35607cac9e0e14cce63a8"},{"body_image":"provider/domain blocking and DNS-poisoning table","sha256":"973d3ba130f92e54575a9f913c07541ef8e593e1ec598777469307174f5c361b"}]'::jsonb,
	uncertainty_explanation='Primary technical observation and screenshots support the phishing/DNS-redirection mechanism. Public material does not include a confirmed submission count, captured dataset, raw measurement export or independent proof that the Maduro government directed the action.',
	relevance_explanation='Strongest source for the observed CANTV response, clone, requested fields and 26–28 April timeline.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='a2qkZp2ugNcLKvfFw_9xB';

UPDATE incident_evidence_sources SET
	title='Héroes de la salud: cómo protegerse de la "piratería" del phishing',
	publisher_name='Shari Avendaño / Efecto Cocuyo',
	published_at=DATE '2020-04-27',
	published_at_raw='27 April 2020, 4:56 p.m.',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 6,741-character article and incident hero image inspected by Root on 2026-08-31 UTC',
	source_category='media_report',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["Contemporaneously reports VE sin Filtro''s phishing warning", "describes CANTV users being directed to heroesdesaludve.co through DNS manipulation", "warns that the clone sought personal data but supplies no independent technical measurement or submission count"]'::jsonb,
	traceability='[{"inspection":"full live article, visible byline/date and incident passage rendered/read by Root","checked_at":"2026-08-31","page_screenshot_sha256":"3d10c1ccd5ee2f7679ddfa11f93daee80ee51b2eff527df1de5728f1b8c85966"},{"hero_image":"certificate-warning and clone-form composite inspected; incident artifact","sha256":"d97618d4c0cad33f501e9d121f159e3c6f17c7085a9265df38fa83367ea9bda0"},{"source_conflict":"article writes heroesdelasalud.info; VE sin Filtro and the visible screenshot show canonical heroesdesaludve.info"}]'::jsonb,
	uncertainty_explanation='Contemporaneous journalism substantially dependent on VE sin Filtro; no independent DNS capture, confirmed submission or actor validation.',
	relevance_explanation='Corroborates public reporting and preserves a composite screenshot of the warning and phishing form.',
	archived_url=NULL,
	language='es',
	updated_at=transaction_timestamp()
WHERE id='-ySLdO_3RXt_kqdt7QdsW';

UPDATE incident_evidence_sources SET
	title='Venezuela: Freedom on the Net 2020 Country Report',
	publisher_name='Freedom House',
	published_at=DATE '2020-10-14',
	published_at_raw='Freedom on the Net 2020; published 14 October 2020',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full live 79,160-character report and exact Héroes de la Salud passage/footnote inspected by Root on 2026-08-31 UTC',
	source_category='security_research',
	evidence_purpose='corroborating',
	confidence_level='medium',
	supported_claims='["Records that VE sin Filtro reported a phishing attack assisted by CANTV against the Héroes de la Salud platform", "repeats that the look-alike site requested identity-card, work/home-address and official-document information", "describes potential privacy and retaliation risks to public-sector health workers"]'::jsonb,
	traceability='[{"inspection":"full live report and 2,010-character target context rendered/read by Root","checked_at":"2026-08-31","page_screenshot_sha256":"989df594d55e2d6faef429feedeb12db551144c01fb040eead8338bd41850d9b"},{"dependence":"target footnote points to VE sin Filtro; this is authoritative synthesis, not independent technical replication"},{"page_media":"generic February 2019 opposition-rally hero already inspected; not incident evidence","media_sha256":"76f0c2aca0d40beb0bdb3d22dc74ef9bd9cf13cc867766b1e0aa12503517d850"},{"x_links":"the report''s 21 exact outbound X links were individually browser-checked during Batch 84; all belong to other report sections and none supports this phishing incident"}]'::jsonb,
	uncertainty_explanation='Strong institutional synthesis but technically dependent on VE sin Filtro. It does not establish successful submissions, a victim count or independent state-command attribution.',
	relevance_explanation='Preserves later authoritative recognition of the event and its privacy/retaliation risk.',
	archived_url=NULL,
	language='en',
	updated_at=transaction_timestamp()
WHERE id='vKU9UQI9cm7cxTUHIGE3n';

UPDATE incidents SET
	title='VE sin Filtro documentó phishing contra Héroes de la Salud mediante redirección DNS observada en CANTV',
	description='El 26 de abril de 2020, VE sin Filtro observó que las respuestas DNS de CANTV para heroesdesaludve.info dirigían a usuarios hacia heroesdesaludve.co, un clon de la plataforma Héroes de la Salud. El clon reproducía el registro y solicitaba cédula, nombres, fecha de nacimiento, género, teléfono, dirección, correo, datos laborales e imágenes de documentos oficiales. El 28 de abril, saludvzla.com apuntaba al mismo servidor. Las capturas y el análisis apoyan el mecanismo de phishing y la participación de infraestructura de CANTV, pero no confirman cuántas personas enviaron información, una extracción efectiva ni que el gobierno de Nicolás Maduro ordenara la operación. Efecto Cocuyo y Freedom House reportaron el caso, aunque dependieron sustancialmente de VE sin Filtro.',
	updated_at=transaction_timestamp()
WHERE id='u7ljGln6-R5Ofk7VVcVJG';

UPDATE incident_date_summaries SET probable_start_date=DATE '2020-04-26',publicly_reported_at=DATE '2020-04-27',attacker_claimed_at=NULL,ransom_deadline=NULL,official_statement_date=NULL,primary_timeline_date=DATE '2020-04-26',best_estimated_incident_date_confidence='medium',updated_at=transaction_timestamp() WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG';

DELETE FROM incident_chronology_events WHERE id='R-fl1vR6ZoKKyvZJWtyIn';
UPDATE incident_chronology_events SET sequence=1,occurred_at=DATE '2020-04-26',event_date_raw='VE sin Filtro: false DNS response observed by 19:26 VET on 26 April 2020; one introductory sentence incorrectly says Sunday 26 March',event_type='discovery',description='VE sin Filtro observó a más tardar a las 19:26 VET que CANTV respondía con información DNS falsa para heroesdesaludve.info y dirigía navegadores al clon heroesdesaludve.co.',updated_at=transaction_timestamp() WHERE id='frX0EvjjG0fxG3F_UToo_';
UPDATE incident_chronology_events SET sequence=2,occurred_at=DATE '2020-04-27',event_date_raw='VE sin Filtro publication metadata: 27 April 2020 20:12 UTC; Efecto Cocuyo 27 April 2020 4:56 p.m.',event_type='publication',description='VE sin Filtro publicó su informe preliminar y Efecto Cocuyo reportó la campaña basándose en ese análisis.',updated_at=transaction_timestamp() WHERE id='gXn4OfaahXJCmgrjlOedW';
UPDATE incident_chronology_events SET sequence=3,occurred_at=DATE '2020-04-28',event_date_raw='VE sin Filtro report update: morning of 28 April 2020',event_type='update',description='VE sin Filtro actualizó el informe para indicar que el dominio alternativo saludvzla.com apuntaba al mismo servidor que el clon.',updated_at=transaction_timestamp() WHERE id='mIgUkVceKRna9E8JRDl5D';

UPDATE victims SET name='Plataforma Héroes de la Salud',industry='plataforma de asistencia económica para trabajadores de la salud',organization_type='unknown',victim_kind='platform',criticality='important',public_service=false,updated_at=transaction_timestamp() WHERE id='vRaGs9DJfgTb4aVvagPvQ';
UPDATE incident_victims SET name='Plataforma Héroes de la Salud',industry='plataforma de asistencia económica para trabajadores de la salud',organization_type='unknown',victim_kind='platform',criticality='important',public_service=false,updated_at=transaction_timestamp() WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG' AND victim_id='vRaGs9DJfgTb4aVvagPvQ';

UPDATE incident_attackers SET
	incident_role='suspected_actor',
	observed_summary='VE sin Filtro observó respuestas DNS falsas servidas a usuarios de la empresa estatal CANTV y caracterizó la campaña como patrocinada por el Estado. La participación de esa infraestructura está documentada, pero no existe evidencia pública independiente de quién ordenó u operó la campaña.',
	attribution_confidence='medium',
	attribution_basis='researcher_assessment',
	claim_source_id='a2qkZp2ugNcLKvfFw_9xB',
	updated_at=transaction_timestamp()
WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG' AND attacker_id='d4BW9aK5xQuytDTkohSa0';

UPDATE incident_classifications SET category='fraud',subcategory='phishing_via_dns_redirection',confidence_level='high',rationale='VE sin Filtro documentó respuestas DNS falsas observadas en CANTV, un dominio clon y un formulario que solicitaba información personal. Efecto Cocuyo y Freedom House corroboran la publicación, aunque dependen del análisis primario.',source_id='a2qkZp2ugNcLKvfFw_9xB',updated_at=transaction_timestamp() WHERE id='6811c27b-bf0b-46d4-a69c-e35be14ea9d1';
UPDATE incident_vectors SET vector='web',vector_detail='Respuestas DNS falsas observadas en CANTV dirigían solicitudes de heroesdesaludve.info hacia el sitio clon heroesdesaludve.co; no se identificó un exploit de software ni se publicó un export completo de medición independiente.',confidence_level='high',source_id='a2qkZp2ugNcLKvfFw_9xB',updated_at=transaction_timestamp() WHERE id='202cf315-9b0a-4aa5-b6af-c096e63a4af6';

UPDATE incident_impacts SET
	exfiltration_claimed=true,
	exfiltration_confirmed=NULL,
	data_leak_confirmed=NULL,
	contains_payment_data=NULL,
	contains_personal_data=true,
	contains_credentials=NULL,
	affected_system_types='["resolución DNS de CANTV para heroesdesaludve.info", "sitio clon heroesdesaludve.co", "acceso a la plataforma legítima"]'::jsonb,
	exposed_data_types='["cédula de identidad", "nombres y apellidos", "fecha de nacimiento", "género", "número telefónico", "estado, municipio y dirección de residencia", "correo electrónico", "dirección de trabajo", "cargo", "imágenes de documentos oficiales"]'::jsonb,
	exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL,
	affected_person_count=NULL,
	impact_description='Las fuentes y capturas confirman que el clon solicitaba información personal y que la respuesta DNS observada impedía a usuarios de CANTV llegar normalmente al sitio legítimo. No se publicó un conteo de formularios enviados, un conjunto de datos capturado ni prueba de exfiltración efectiva. Los tipos enumerados describen campos solicitados o visibles, no datos confirmados como sustraídos.',
	service_disrupted=true,
	estimated_downtime_hours=NULL,
	financial_impact=NULL,
	financial_impact_currency=NULL,
	cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL,
	integrity_impacted=true,
	availability_impacted=true,
	data_impacted=NULL,
	people_impacted=NULL,
	systems_impacted=true,
	money_impacted=NULL,
	service_availability_impacted=true,
	updated_at=transaction_timestamp()
WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG';

UPDATE incident_severity_assessments SET
	severity_level='medium',
	functional_impact='degraded_non_critical',
	information_impact='suspected',
	recoverability='unknown',
	affected_scope='multiple_users',
	critical_service_impact='none',
	public_confidence_impact='moderate',
	rationale='El mecanismo desvió usuarios de una plataforma de ayuda sanitaria hacia un formulario que solicitaba datos sensibles durante la pandemia. El riesgo de privacidad y represalias es material, pero no se conoce el número de envíos, la duración ni una exfiltración confirmada.',
	confidence_level='medium',
	updated_at=transaction_timestamp()
WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG';

UPDATE incident_verifications SET
	has_official_statement=false,
	strongest_source_url='https://vesinfiltro.org/noticias/2020-04-26-phishing_healthcare_heroes',
	missing_evidence_items='["export o captura forense independiente de las respuestas DNS", "conteo confirmado de usuarios que enviaron el formulario", "evidencia de almacenamiento o exfiltración efectiva", "declaración directa de CANTV o del gobierno", "identificación técnica del operador de la campaña"]'::jsonb,
	conflicting_evidence_items='["una frase introductoria del informe dice domingo 26 de marzo, pero la ruta, la publicación, la hora explícita y el calendario sitúan la observación el domingo 26 de abril de 2020", "Efecto Cocuyo escribe heroesdelasalud.info, mientras VE sin Filtro y las capturas muestran heroesdesaludve.info", "Efecto Cocuyo, Freedom House, CIDH y DFRLab dependen sustancialmente de VE sin Filtro y no son replicaciones técnicas independientes"]'::jsonb,
	analyst_notes='["Un owner Luna/xhigh/Fast y un source helper Luna/xhigh/Fast revisaron individualmente el incidente; Root reconstruyó el grafo, abrió las tres fuentes y adjudicó cada campo.", "Root renderizó el informe completo de VE sin Filtro y abrió por separado su tarjeta social y las cuatro imágenes técnicas: comparación, advertencia TLS, formulario y tabla de DNS/bloqueos.", "Root renderizó el artículo completo de Efecto Cocuyo e inspeccionó su imagen compuesta del error de certificado y el formulario. La fotografía de autora y las recomendaciones actuales no constituyen evidencia del incidente.", "Root volvió a leer el pasaje y la nota de Freedom House. Sus 21 enlaces X exactos ya habían sido renderizados individualmente en Batch 84 y pertenecen a otras secciones; ninguna fuente adjunta expone un post X específico de este phishing.", "No se encontró duplicado entre los 360 registros. La campaña de VoluntariosXVenezuela de 2019 comparte patrón y actor sospechado, pero tiene plataforma, dominios, fecha y consecuencias distintas."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-087-r5;source-helper:gpt-5.6-luna/xhigh/cli-087-source-r6',
	updated_at=transaction_timestamp()
WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 86 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG')<>3 OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='u7ljGln6-R5Ofk7VVcVJG')<>3 THEN RAISE EXCEPTION 'Batch 86 row 87 final graph count'; END IF;
END $$;

COMMIT;
