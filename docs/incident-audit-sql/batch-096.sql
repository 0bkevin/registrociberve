BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='k8NVJo5ewtmkOzNO8yEh-')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')<>1
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')<>1
	THEN RAISE EXCEPTION 'Batch 96 row 97 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='k8NVJo5ewtmkOzNO8yEh-'
			OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
			OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
			OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
			OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
			OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
			OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
			OR record_id='k8NVJo5ewtmkOzNO8yEh-:toOQqKd0DSmihjs7oOgt6')<>22
	THEN RAISE EXCEPTION 'Batch 96 row 97 expected 22 graph translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='k8NVJo5ewtmkOzNO8yEh-'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
	OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
	OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
	OR record_id='k8NVJo5ewtmkOzNO8yEh-:toOQqKd0DSmihjs7oOgt6';

UPDATE incidents SET
	title='Ransomware.live registró dusa.com.ve como presunta víctima de LockBit 2.0 (8 de octubre de 2021)',
	description='Ransomware.live registra que descubrió el 8 de octubre de 2021 un listado que asociaba dusa.com.ve, dominio de Destilerías Unidas, S.A. (DUSA), con LockBit 2.0. Un resumen semanal contemporáneo de Cybercrimeinfo publicado el 11 de octubre reproduce el mismo dominio, grupo y país. Las fuentes acreditan el listado público, pero pueden depender del mismo ecosistema del actor y no prueban intrusión, cifrado, exfiltración, publicación de datos, indisponibilidad ni impacto operativo. No se localizó declaración de DUSA, publicación o archivo original del actor, muestra, nota de rescate, telemetría o informe forense. La afirmación previa sobre capturas de LockBit 3.0 y archivos de 2022 carecía de evidencia adjunta y se retiró.',
	updated_at=transaction_timestamp()
WHERE id='k8NVJo5ewtmkOzNO8yEh-';

UPDATE incident_evidence_sources SET
	title='Ransomware.live — Victim: dusa.com.ve',
	publisher_name='Ransomware.live',
	published_at=DATE '2021-10-08',
	published_at_raw='Visible discovery timestamp: 2021-10-08 14:48 UTC; visible estimated attack date: 2021-10-08, not independently verified',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Full exact victim page and all three page images visibly rendered and inspected by Root in real Chromium on 2026-09-01 UTC',
	source_category='security_research',
	evidence_purpose='primary',
	confidence_level='medium',
	language='en',
	supported_claims='["The exact live page lists dusa.com.ve under Lockbit2", "the page displays a discovery timestamp of 2021-10-08 14:48 UTC and an estimated attack date of 2021-10-08", "the page disclaimer says Ransomware.live indexes publicly visible operator and open-web information and does not acquire, possess or inspect underlying stolen data", "the listing does not independently establish intrusion, encryption, exfiltration, data publication or operational impact"]'::jsonb,
	traceability='[{"inspection":"full exact live page rendered and read by Root in real Chromium","checked_at":"2026-09-01","page_screenshot_sha256":"a32f2122d7ce362d9c1a9b2d454b1b99153e0ad93dab9e7021a05d0858613a00"},{"media":"generic dynamically supplied Ransomware.live logo; no incident artifact","sha256":"79270e29ab9b68f57b36dbc57b901390f79d320984a196cf97fd89426bd615ae"},{"media":"site logo and Venezuela flag are navigational/contextual only"},{"dynamic_content":"current Hudson Rock credential/external-surface enrichment was visible but is not historical evidence and was excluded from incident claims"},{"x_check":"no exact X status appears on the victim page"}]'::jsonb,
	uncertainty_explanation='Primary for the existence and current contents of the tracker record, not for the underlying LockBit claim. No original actor artifact, victim confirmation, stolen-data sample or technical evidence is exposed.',
	relevance_explanation='Retained as the strongest exact provenance for the domain/group/discovery tuple; confidence is medium for the listing and low for the underlying event.',
	updated_at=transaction_timestamp()
WHERE id='5o03JWJfojkxs_W4rwtZ6';

INSERT INTO incident_evidence_sources (id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,created_at,updated_at,archived_url,language) VALUES
('audit-row97-ccinfo-week40-2021','k8NVJo5ewtmkOzNO8yEh-',2,'https://www.ccinfo.nl/menu-nieuws-trends/cyberaanvallen-weekoverzichten/754557_overzicht-cyberaanvallen-week-40-2021','Overzicht cyberaanvallen week 40-2021','Cybercrimeinfo.nl / Peter Lahousse',DATE '2021-10-11','Structured datePublished/dateModified: 2021-10-11; author metadata: Peter Lahousse',transaction_timestamp(),'Full live article, target table row, structured metadata and substantive hero visibly rendered and inspected by Root in real Chromium on 2026-09-01 UTC','media_report','corroborating','low',NULL,'["The contemporaneous weekly table lists dusa.com.ve beside LockBit, dusa.com.ve and Venezuela", "the page status and structured publication date are 11 October 2021", "the table corroborates public listing history but supplies no original actor artifact, victim statement, telemetry, data sample or operational impact"]'::jsonb,'[{"inspection":"full live page rendered and target table row read by Root","checked_at":"2026-09-01","page_screenshot_sha256":"826ace384c5441ab0644504cf9b1b95db67cfbe5e565443b9346483d68df8eaf"},{"metadata":"NewsArticle JSON-LD identifies Peter Lahousse and datePublished 2021-10-11"},{"media":"generic weekly roundup hero marked GAME OVER / WEEKOVERZICHT; no DUSA-specific artifact","sha256":"db11642f7822143a8a80afb9b67d29e082d1492a2ce1c8efa772d23a03b6ae8a"},{"x_check":"page links only to the publisher profile and an intent URL; no exact X status is exposed"}]'::jsonb,'A contemporaneous secondary monitoring table. It may derive from the same ransomware-site ecosystem as Ransomware.live and is not independent technical confirmation.','Added as low-confidence corroboration of the public listing and Venezuelan domain identity, not proof of a ransomware incident.',transaction_timestamp(),transaction_timestamp(),NULL,'nl');

UPDATE incident_date_summaries SET
	probable_start_date=NULL,
	publicly_reported_at=DATE '2021-10-08',
	attacker_claimed_at=NULL,
	primary_timeline_date=DATE '2021-10-08',
	best_estimated_incident_date_confidence='low',
	updated_at=transaction_timestamp()
WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-';

UPDATE incident_chronology_events SET
	occurred_at=DATE '2021-10-08',
	event_date_raw='Visible Ransomware.live discovery timestamp: 2021-10-08 14:48 UTC',
	event_type='discovery',
	description='Ransomware.live registró dusa.com.ve bajo LockBit2. La fecha acredita el descubrimiento del listado, no una intrusión o ataque confirmado.',
	updated_at=transaction_timestamp()
WHERE id='FTabULyDYHd7NPRHp9Ffj';

UPDATE incident_attackers SET
	aliases='["LockBit 2.0"]'::jsonb,
	incident_role='claimed_actor',
	observed_summary='Ransomware.live y una tabla contemporánea de Cybercrimeinfo asociaron dusa.com.ve con LockBit 2.0. No se recuperó publicación original del actor ni existe atribución técnica, confirmación de DUSA o artefacto que valide compromiso o impacto.',
	observed_malware_type=NULL,
	observed_malware_family=NULL,
	observed_variant=NULL,
	attribution_confidence='low',
	attribution_basis='actor_claim',
	claim_source_id='5o03JWJfojkxs_W4rwtZ6',
	updated_at=transaction_timestamp()
WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-' AND attacker_id='toOQqKd0DSmihjs7oOgt6';

UPDATE incident_classifications SET
	category='malicious_code',
	subcategory='ransomware',
	confidence_level='low',
	rationale='Ransomware.live y Cybercrimeinfo asociaron públicamente dusa.com.ve con LockBit 2.0. La clasificación describe ese reclamo de ransomware; no confirma ejecución de malware, cifrado, exfiltración o compromiso.',
	source_id='5o03JWJfojkxs_W4rwtZ6',
	updated_at=transaction_timestamp()
WHERE id='9bae5586-f17e-4685-8354-a3b49387c1f9';

UPDATE incident_vectors SET
	vector='unknown',
	vector_detail='No se estableció acceso inicial ni mecanismo técnico; un listado atribuido a LockBit no permite inferir credenciales, vulnerabilidad, malware o vector.',
	confidence_level='unknown',
	source_id=NULL,
	updated_at=transaction_timestamp()
WHERE id='3ccd87d2-d7fe-4268-ae56-f5bfec053b04';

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
	impact_description='Los listados públicos asocian dusa.com.ve con LockBit o LockBit2 el 8 de octubre de 2021. No se confirmó acceso, cifrado, exfiltración, publicación de datos, indisponibilidad, duración, recuperación, afectación de personas ni pérdidas. El valor obligatorio service_disrupted=false representa ausencia de prueba, no disponibilidad normal confirmada.',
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
WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-';

UPDATE incident_severity_assessments SET
	severity_level='unknown',
	functional_impact='unknown',
	information_impact='unknown',
	recoverability='unknown',
	affected_scope='unknown',
	critical_service_impact='none',
	public_confidence_impact='unknown',
	rationale='Sólo se verificó un listado público contra una organización privada ordinaria. Sin evidencia de compromiso, cifrado, filtración, indisponibilidad, daño financiero o recuperación, la severidad observada permanece desconocida.',
	confidence_level='low',
	updated_at=transaction_timestamp()
WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-';

UPDATE incident_verifications SET
	has_official_statement=false,
	strongest_source_url='https://ransomware.live/id/ZHVzYS5jb20udmVAbG9ja2JpdDI',
	missing_evidence_items='["declaración oficial de Destilerías Unidas, S.A.", "publicación original o archivo independiente del actor o sitio de filtraciones", "nota de rescate, muestra, telemetría o artefacto técnico que confirme compromiso o cifrado", "prueba de exfiltración, publicación, categorías o volumen de datos", "evidencia de indisponibilidad, impacto operativo o recuperación"]'::jsonb,
	conflicting_evidence_items='["la descripción previa afirmaba capturas forenses, archivos de 2022 y presencia en infraestructura LockBit 3.0, pero no existía evidencia adjunta o recuperable para esas afirmaciones", "Ransomware.live y Cybercrimeinfo pueden compartir la misma procedencia de monitoreo del ecosistema del actor y no constituyen confirmaciones técnicas independientes"]'::jsonb,
	analyst_notes='["Un owner y dos helpers/challenges Luna/xhigh/Fast revisaron individualmente esta fila; Root trató sus resultados sólo como propuestas y reconstruyó y adjudicó el grafo.", "El owner no pudo abrir Ransomware.live durante su sesión. Root abrió la URL exacta en Chromium: la página estaba visible y mostraba Lockbit2, descubrimiento 2021-10-08 14:48 UTC y su descargo sobre información pública; esta diferencia temporal queda preservada.", "Root renderizó y leyó la tabla contemporánea de Cybercrimeinfo, su índice LockBit, Breach House, ZATAZ y el sitio oficial de DUSA. Sólo Ransomware.live y Cybercrimeinfo se retuvieron como evidencia; los demás son listados retrospectivos/actuales o contexto de identidad sin mayor fuerza probatoria.", "Root inspeccionó las imágenes de Ransomware.live y la imagen principal de Cybercrimeinfo. Son logotipos o ilustración genérica y no prueban el caso. Ninguna fuente expone un estado X exacto, por lo que la regla de inspección de posts no aplica.", "No existe duplicado entre 360 incidentes; dusa.com.ve y Destilerías Unidas aparecen únicamente en esta fila."]'::jsonb,
	review_recommendation='retain_with_corrections',
	verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/fast/cli-097;source-helper:gpt-5.6-luna/xhigh/fast/cli-097-source-r6;challenge:gpt-5.6-luna/xhigh/fast/cli-097-source-r9',
	updated_at=transaction_timestamp()
WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-';

DO $$ DECLARE n integer; BEGIN
	SELECT count(*) INTO n FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id AND e.incident_id=v.incident_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id AND e.incident_id=a.incident_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) q;
	IF n<>0 THEN RAISE EXCEPTION 'Batch 96 dangling refs'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')<>1
		OR (SELECT count(*) FROM record_translations
			WHERE record_id='k8NVJo5ewtmkOzNO8yEh-'
				OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
				OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
				OR record_id IN (SELECT id::text FROM incident_classifications WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
				OR record_id IN (SELECT id::text FROM incident_vectors WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
				OR record_id IN (SELECT attacker_id FROM incident_attackers WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
				OR record_id IN (SELECT victim_id FROM incident_victims WHERE incident_id='k8NVJo5ewtmkOzNO8yEh-')
				OR record_id='k8NVJo5ewtmkOzNO8yEh-:toOQqKd0DSmihjs7oOgt6')<>2
	THEN RAISE EXCEPTION 'Batch 96 row 97 final graph count'; END IF;
END $$;

COMMIT;
