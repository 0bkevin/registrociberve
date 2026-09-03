-- STAGED ONLY: Root-reconciled row 169 correction; not executed against production.
-- One incident only: teamhdp-bancamiga-account-data-claim-2024-08-04 / ledger row 169.
-- Verdict: retain a public target-labelled artifact and claim; breach, provenance and impact unverified.
-- Firecrawl: one authenticated one-credit exact-page extraction for each of the two stored articles.
-- The exact historical X status was opened in the real T3 browser and visibly returned Post Not Found.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>0
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>1
	THEN RAISE EXCEPTION 'Staged row 169 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='teamhdp-bancamiga-account-data-claim-2024-08-04'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
		OR (record_id LIKE 'teamhdp-bancamiga-account-data-claim-2024-08-04:%' AND record_type<>'incident_victim'))<>29
	THEN RAISE EXCEPTION 'Staged row 169 expected 29 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='teamhdp-bancamiga-account-data-claim-2024-08-04'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
	OR (record_id LIKE 'teamhdp-bancamiga-account-data-claim-2024-08-04:%' AND record_type<>'incident_victim');

UPDATE incidents
SET title='TeamHDP afirmó haber publicado datos atribuidos a cuentas de Bancamiga',
	description='El 4 de agosto de 2024, TeamHDP/HdpYes afirmó haber publicado datos que atribuyó a cuentas de Bancamiga. Data Confirmada difundió el reclamo y enlazó un PDF de 156 páginas con registros rotulados online.bancamiga.com; Ciudad Gótica lo repitió el 7 de agosto y reconoció que no toda la información estaba verificada. La autenticidad, procedencia bancaria, acceso no autorizado, funcionamiento de credenciales, exfiltración y alcance no fueron confirmados por Bancamiga ni mediante validación forense independiente. No se documentó interrupción del servicio.',
	updated_at=transaction_timestamp()
WHERE id='teamhdp-bancamiga-account-data-claim-2024-08-04';

UPDATE incident_evidence_sources
SET display_order=1,
	title='Team HDP filtra base de datos de Bancamiga Banco Universal',
	publisher_name='Data Confirmada',
	published_at=DATE '2024-08-04',
	published_at_raw='Metadata published 2024-08-04T23:34:12Z',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Complete live page, metadata, images and linked 156-page PDF inspected; authenticated Firecrawl exact-page extraction succeeded with one credit and 9330 characters',
	source_category='media_report', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["Data Confirmada published a TeamHDP/HdpYes claim naming Bancamiga", "the article attributes a figure of at least 8,000 accounts to the claimant", "the page directly links a 156-page PDF containing records labelled online.bancamiga.com", "the source does not establish bank provenance, authentic records, working credentials, unauthorized access, exfiltration, true count or operational impact"]$j$::jsonb,
	traceability=$j$[{"inspection":"complete current page, metadata, page images and exact linked PDF inspected independently"},{"identity":"Data Confirmada; metadata 2024-08-04T23:34:12Z"},{"firecrawl":"authenticated HTTP 200, cache miss, one credit, 9330 characters; reading aid only"},{"lineage":"primary publication for the public claim and hosting provenance, but the incident assertions are actor-derived"}]$j$::jsonb,
	uncertainty_explanation='The page publishes the allegation and artifact but supplies no chain of custody, source-system authentication, integrity validation, authorized credential test, forensic evidence or official bank confirmation.',
	relevance_explanation='Retain as the first target-specific publication and host of the alleged artifact; it proves publication, not a confirmed Bancamiga breach.',
	archived_url='https://web.archive.org/web/20240814004335id_/https://www.dataconfirmada.com/team-hdp-filtra-base-de-datos-de-bancamiga-banco-universal/',
	language='es', updated_at=transaction_timestamp()
WHERE id='audit-src-teamhdp-bancamiga-account-data-claim-2024-08-04-1';

UPDATE incident_evidence_sources
SET display_order=2,
	title='Hackers del Team HDP filtran a las redes datos de Bancamiga y el Tribunal Supremo de Justicia de Venezuela',
	publisher_name='CIUDAD GÓTICA NEWS / admin',
	published_at=DATE '2024-08-07',
	published_at_raw='Visible local date 7 August 2024; JSON-LD 2024-08-07T20:12:16-04:00 (2024-08-08T00:12:16Z)',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Complete live article and metadata inspected; authenticated Firecrawl exact-page extraction succeeded with one credit and 11505 characters; nested exact X status separately opened in real browser',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["the article reports the same TeamHDP Bancamiga claim and alleged at-least-8,000 figure", "the article explicitly relies on Data Confirmada and is not independent technical corroboration", "the publisher states that not all information had been verified", "the TSJ material in the same page concerns a separate target and does not support this Bancamiga record"]$j$::jsonb,
	traceability=$j$[{"inspection":"complete live article and metadata inspected"},{"identity":"CIUDAD GÓTICA NEWS / admin; local publication date 2024-08-07"},{"dependency":"article links and relies on Data Confirmada; dependent corroboration only"},{"exact_x":"nested https://x.com/HdpYes/status/1820226112070537420 visibly returned Post Not Found in the T3 browser; no text, account, date or media was inferred from HTTP"},{"firecrawl":"authenticated HTTP 200, cache miss, one credit, 11505 characters; reading aid only"}]$j$::jsonb,
	uncertainty_explanation='The page repeats the actor/media claim, mixes in a distinct TSJ target and expressly notes incomplete verification. It does not authenticate the artifact, breach, credentials, count, exfiltration or impact.',
	relevance_explanation='Retain as contemporary but dependent circulation of the Bancamiga claim, not as independent confirmation.',
	archived_url='https://web.archive.org/web/20240814134839id_/https://www.ciudadgoticanews.com/index.php/2024/08/07/hackers-del-team-hdp-filtran-a-las-redes/',
	language='es', updated_at=transaction_timestamp()
WHERE id='audit-src-teamhdp-bancamiga-account-data-claim-2024-08-04-2';

INSERT INTO incident_evidence_sources
(id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,archived_url,language,created_at,updated_at)
VALUES
('audit-row169-bancamiga-pdf-20240804','teamhdp-bancamiga-account-data-claim-2024-08-04',3,
'https://www.dataconfirmada.com/wp-content/uploads/2024/08/Linea-encontrada-online.bancamiga.c.pdf',
'Linea-encontrada-online.bancamiga.c.pdf — artefacto público atribuido a Bancamiga',
'Data Confirmada-hosted PDF',DATE '2024-08-04',
'PDF metadata creation 2024-08-04T23:16:29Z; hosting article published 2024-08-04T23:34:12Z',
transaction_timestamp(),
'Exact PDF downloaded and examined with PDF metadata/text tools; structure and target-labelled references inspected without reproducing possible credentials or personal values',
'public_record','corroborating','low','Venezuela',
$j$["a public 156-page PDF contains apparent records and repeated online.bancamiga.com labels", "8650 textual occurrences of online.bancamiga.com were detected in the artifact", "the artifact establishes public hosting of Bancamiga-labelled material but not authentic bank provenance, unauthorized access, extraction, integrity, unique-record count, affected-person count or working credentials"]$j$::jsonb,
$j$[{"inspection":"PDF metadata, page count and extracted text structure inspected; potentially sensitive values intentionally not reproduced"},{"file":"PDF 1.6, 156 pages, 351204 bytes, SHA-256 5cb3e901a7e4d79aa806949c0bbdcac86c86f93736a00c856dfa3a66f1de2f7f"},{"metadata":"creation 2024-08-04T23:16:29Z; not encrypted; extracted text 629412 bytes"},{"structure":"156 page breaks and 8650 online.bancamiga.com occurrences; these are not verified unique account/person counts"}]$j$::jsonb,
'No chain of custody, bank authentication, integrity validation, authorized credential test, source-system telemetry or official response accompanies the artifact.',
'Direct evidence that target-labelled material was publicly hosted; low-confidence evidence of an actual Bancamiga data incident.',
NULL,'es',transaction_timestamp(),transaction_timestamp());

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2024-08-04', attacker_claimed_at=DATE '2024-08-04',
	ransom_deadline=NULL, official_statement_date=NULL, primary_timeline_date=DATE '2024-08-04',
	best_estimated_incident_date_confidence='medium', updated_at=transaction_timestamp()
WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04';

INSERT INTO incident_chronology_events
(id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at)
VALUES
('audit-row169-claim-20240804','teamhdp-bancamiga-account-data-claim-2024-08-04',1,DATE '2024-08-04',
'Data Confirmada metadata 2024-08-04T23:34:12Z; PDF metadata 2024-08-04T23:16:29Z',
'claim',
'TeamHDP/HdpYes fue citado afirmando que publicó datos atribuidos a cuentas de Bancamiga. El PDF objetivo-etiquetado y la publicación prueban la existencia del reclamo/artefacto, no una intrusión, exfiltración, autenticidad o alcance confirmado.',
transaction_timestamp(),transaction_timestamp());

UPDATE incident_attackers
SET aliases=$j$["HdpYes"]$j$::jsonb, incident_role='claimed_actor',
	observed_summary='TeamHDP/HdpYes fue identificado públicamente como autor del reclamo de publicación. La identidad operativa, acceso, procedencia del PDF, exfiltración y alcance no se confirmaron de forma independiente.',
	observed_malware_type=NULL, observed_malware_family=NULL, observed_variant=NULL,
	attribution_confidence='low', attribution_basis='actor_claim',
	claim_source_id='audit-src-teamhdp-bancamiga-account-data-claim-2024-08-04-1', updated_at=transaction_timestamp()
WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04' AND attacker_id='vkTBRBHSOzCVdcOhyH66K';

UPDATE incident_classifications
SET category='information_content_security', subcategory='unverified_public_data_artifact', is_primary=true,
	confidence_level='low',
	rationale='Existe un PDF público con registros rotulados online.bancamiga.com y publicaciones que atribuyen el artefacto a TeamHDP, pero no se verificaron autenticidad, titularidad bancaria, cadena de custodia, acceso, extracción, integridad, credenciales funcionales ni alcance.',
	source_id='audit-row169-bancamiga-pdf-20240804', updated_at=transaction_timestamp()
WHERE id='d9012a89-df83-4a98-94e5-f2035d940cf1';

UPDATE incident_vectors
SET vector='unknown',
	vector_detail='Las fuentes alegan exposición de datos, pero no divulgan ni demuestran el vector de acceso inicial.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='d68ddd18-98a5-4503-97dd-5c6057bea0a3';

UPDATE incident_impacts
SET exfiltration_claimed=true, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["artefacto público atribuido a un almacén de datos bancarios"]$j$::jsonb,
	exposed_data_types=$j$["presuntos registros de cuentas bancarias", "presuntos datos de acceso a banca en línea"]$j$::jsonb,
	exposed_file_types=$j$["PDF"]$j$::jsonb,
	exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='TeamHDP y los medios alegaron al menos 8.000 cuentas, pero la cifra no fue validada y no se almacena como conteo confirmado. Un PDF público contiene material rotulado online.bancamiga.com; no se verificaron procedencia bancaria, autenticidad, registros únicos, credenciales funcionales, acceso, extracción ni personas afectadas. No se reportó ni confirmó interrupción del servicio.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04';

UPDATE incident_severity_assessments
SET severity_level='medium', functional_impact='unknown', information_impact='suspected', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='La publicación de un artefacto bancario-etiquetado justifica atención, pero autenticidad, acceso, datos reales, credenciales, conteo, personas y efectos no están confirmados. La gravedad refleja sólo el riesgo potencial del reclamo público.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04';

UPDATE incident_verifications
SET has_official_statement=false,
	strongest_source_url='https://www.dataconfirmada.com/wp-content/uploads/2024/08/Linea-encontrada-online.bancamiga.c.pdf',
	missing_evidence_items=$j$["confirmación oficial de Bancamiga", "cadena de custodia y autenticación independiente del PDF", "validación legalmente autorizada contra el sistema de origen", "prueba forense o telemetría de acceso y extracción", "validación autorizada de cualquier supuesto dato de acceso", "conteo verificable de registros y personas", "copia archivada o recuperable del estado histórico exacto de @HdpYes"]$j$::jsonb,
	conflicting_evidence_items=$j$["Las publicaciones alegan al menos 8.000 cuentas, pero el PDF no aporta un conteo autenticado de registros únicos o personas", "Ciudad Gótica depende de Data Confirmada, mezcla el distinto objetivo TSJ y reconoce que no toda la información estaba verificada", "El estado exacto HdpYes 1820226112070537420 devolvió visiblemente Post Not Found; no se recuperaron texto, fecha o adjuntos del post"]$j$::jsonb,
	analyst_notes=$j$["El propietario individual exacto gpt-5.6-luna/xhigh/Fast revisó exclusivamente este incidente, sus dos fuentes y el artefacto; Root reabrió y reconcilió cada elemento.", "Data Confirmada: conservar como publicación primaria del reclamo y host del PDF; Firecrawl autenticado 200, cache miss, un crédito, 9330 caracteres; no prueba la infracción.", "Ciudad Gótica: conservar como corroboración dependiente de baja confianza; Firecrawl autenticado 200, cache miss, un crédito, 11505 caracteres; el contenido TSJ pertenece a otro incidente.", "PDF: 156 páginas, 351204 bytes, SHA-256 5cb3e901a7e4d79aa806949c0bbdcac86c86f93736a00c856dfa3a66f1de2f7f; inspección estructural sin reproducir valores potencialmente sensibles. Las 8650 menciones del dominio no son cuentas/personas únicas verificadas.", "X browser: https://x.com/HdpYes/status/1820226112070537420 se abrió en T3 y mostró Post Not Found; HTTP no fue prueba y no se infirió contenido ausente.", "El escaneo de las 360 filas halló una sola víctima Bancamiga. teamhdp-tsj-access-claim-2024-08-04 es un objetivo hermano distinto de la misma campaña, no un duplicado.", "Eliminación-candidatura: no. Existen dos publicaciones accesibles y un artefacto objetivo-etiquetado; se retiene con lenguaje no confirmado. No se elimina incidente ni fuente sin autorización explícita."]$j$::jsonb,
	review_recommendation='retain_with_material_corrections_as_unverified_public_data_artifact; do not call a confirmed bank breach or store 8000 as confirmed impact',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of the sole Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>3
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')<>1
	THEN RAISE EXCEPTION 'Staged row 169 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='teamhdp-bancamiga-account-data-claim-2024-08-04'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04')
		OR (record_id LIKE 'teamhdp-bancamiga-account-data-claim-2024-08-04:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 169 expected zero changed incident-local translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_classifications c LEFT JOIN incident_evidence_sources e
		ON e.id=c.source_id AND e.incident_id=c.incident_id
		WHERE c.incident_id='teamhdp-bancamiga-account-data-claim-2024-08-04' AND c.source_id IS NOT NULL AND e.id IS NULL)
	THEN RAISE EXCEPTION 'Staged row 169 dangling classification source'; END IF;
END $$;

COMMIT;
