-- STAGED ONLY: Root-reconciled row 170 correction; not executed against production.
-- One incident only: teamhdp-tsj-access-claim-2024-08-04 / ledger row 170.
-- Verdict: retain an archived TeamHDP claim and article screenshots; access/credentials unverified.
-- Exact X was visibly Not found; Wayback preserved the original API JSON, but its video is unavailable.
-- The authenticated Firecrawl page extraction from row 169 was reused without another credit.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='teamhdp-tsj-access-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>0
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>1
	THEN RAISE EXCEPTION 'Staged row 170 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='teamhdp-tsj-access-claim-2024-08-04'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
		OR (record_id LIKE 'teamhdp-tsj-access-claim-2024-08-04:%' AND record_type<>'incident_victim'))<>22
	THEN RAISE EXCEPTION 'Staged row 170 expected 22 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='teamhdp-tsj-access-claim-2024-08-04'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
	OR (record_id LIKE 'teamhdp-tsj-access-claim-2024-08-04:%' AND record_type<>'incident_victim');

UPDATE incidents
SET title='TeamHDP afirmó haber accedido al TSJ y publicó un video con aparentes datos de acceso',
	description='El 4 de agosto de 2024, @HdpYes publicó un reclamo que dijo que TeamHDP había ingresado al TSJ y adjuntó un video de 38,09 segundos. El estado ya no está disponible, pero su respuesta JSON original está preservada por Wayback; Ciudad Gótica publicó el 7 de agosto dos capturas con aparentes direcciones y datos de acceso asociados a subdominios del TSJ. El video no pudo recuperarse y el material está controlado por el reclamante: no confirma intrusión, validez de credenciales, extracción, filtración, alcance ni impacto. No se encontró confirmación oficial o forense.',
	updated_at=transaction_timestamp()
WHERE id='teamhdp-tsj-access-claim-2024-08-04';

UPDATE incident_evidence_sources
SET display_order=2,
	title='Hackers del Team HDP filtran a las redes datos de Bancamiga y el Tribunal Supremo de Justicia de Venezuela',
	publisher_name='CIUDAD GÓTICA NEWS / admin',
	published_at=DATE '2024-08-07',
	published_at_raw='Visible local date 7 August 2024; JSON-LD 2024-08-07T20:12:16-04:00, modified 20:19:49-04:00',
	accessed_at=transaction_timestamp(),
	accessed_at_raw='Complete live article, metadata and two TSJ-related original screenshots inspected; authenticated Firecrawl cache-miss extraction from the immediately preceding Bancamiga sibling was reused without another request',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["the article reports that TeamHDP published an X video with apparent access data that seemed to correspond to TSJ systems", "two article images preserve screenshots of the claimant's post/video, including apparent TSJ-labelled endpoints and access-like strings", "the publisher states that not all information had been verified", "the same article's Bancamiga material concerns a separate incident and does not independently corroborate the TSJ claim"]$j$::jsonb,
	traceability=$j$[{"inspection":"complete live page, metadata and both TSJ-related images inspected independently"},{"identity":"CIUDAD GÓTICA NEWS / admin; local date 2024-08-07"},{"media":"hdp1000.jpg 1200x1308, SHA-256 5c53bd2c1236109e09b9fc610b340b993bcc5fc7de27897250dc58add146702b; hdp2000.jpg 1200x1419, SHA-256 9e82f95a3f1c6d35d6fc1256f21f5e6765b0ce19b264594c5283b06563c29644; possible sensitive values intentionally not reproduced"},{"dependency":"secondary publication of actor-controlled material, not independent technical corroboration"},{"firecrawl":"authenticated 11505-character extraction already obtained for the same exact URL in row 169 and reused without another credit"}]$j$::jsonb,
	uncertainty_explanation='The article and screenshots preserve the claim but do not authenticate the material, test apparent credentials, establish chain of custody, show the complete video or prove unauthorized access, extraction, data integrity or operational impact.',
	relevance_explanation='Retain as the only accessible secondary page preserving TSJ-specific screenshots; change from primary to corroborating because the archived X record is the primary claim provenance.',
	archived_url='https://web.archive.org/web/20240814134839id_/https://www.ciudadgoticanews.com/index.php/2024/08/07/hackers-del-team-hdp-filtran-a-las-redes/',
	language='es', updated_at=transaction_timestamp()
WHERE id='audit-src-teamhdp-tsj-access-claim-2024-08-04-1';

INSERT INTO incident_evidence_sources
(id,incident_id,display_order,url,title,publisher_name,published_at,published_at_raw,accessed_at,accessed_at_raw,source_category,evidence_purpose,confidence_level,news_scope,supported_claims,traceability,uncertainty_explanation,relevance_explanation,archived_url,language,created_at,updated_at)
VALUES
('audit-row170-hdpyes-1820226112070537420','teamhdp-tsj-access-claim-2024-08-04',1,
'https://x.com/HdpYes/status/1820226112070537420',
'@HdpYes afirmó que TeamHDP había ingresado al TSJ','Check / @HdpYes',DATE '2024-08-04',
'Wayback-preserved original API JSON created_at 2024-08-04T22:31:37Z; capture timestamp 20240804223137',
transaction_timestamp(),
'Exact official X embed visibly returned Not found in the T3 browser; exact Wayback id_ response downloaded as original application/json and inspected; current original video variants returned unavailable and were not inferred',
'threat_actor_claim','primary','low','Venezuela',
$j$["the preserved original X API response identifies status 1820226112070537420, @HdpYes and a 4 August TeamHDP claim naming the TSJ", "the response records one 38.09-second video attachment", "the archived response proves the historical claim artifact and metadata, not the truth of access, credential validity, extraction or impact", "the video itself is currently unavailable and was not inspected"]$j$::jsonb,
$j$[{"browser":"exact official X embed visibly displayed Not found; no content was accepted from HTTP status"},{"archive":"Wayback redirected to exact capture 20240804223137 of the original Twitter API JSON; application/json body 3049 bytes was independently inspected"},{"account":"username HdpYes, display name Check, verified false, self-description references TeamHDP in preserved JSON"},{"media":"preserved metadata records media key 7_1820226078360604672, 596x1280 and duration 38090 ms; every current MP4 variant attempted was unavailable, so video content is unverified"}]$j$::jsonb,
'The live post and video are unavailable. The archived actor-controlled response does not authenticate the claimant, prove access, validate any credential, establish extraction, or show impact.',
'Strongest primary provenance for the exact target, wording and claim date; low confidence for the underlying incident.',
'https://web.archive.org/web/20240804223137id_/https://twitter.com/HdpYes/status/1820226112070537420','es',transaction_timestamp(),transaction_timestamp());

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2024-08-07', attacker_claimed_at=DATE '2024-08-04',
	ransom_deadline=NULL, official_statement_date=NULL, primary_timeline_date=DATE '2024-08-04',
	best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04';

INSERT INTO incident_chronology_events
(id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at)
VALUES
('audit-row170-claim-20240804','teamhdp-tsj-access-claim-2024-08-04',1,DATE '2024-08-04',
'Wayback-preserved original X API JSON created_at 2024-08-04T22:31:37Z','claim',
'@HdpYes afirmó que TeamHDP había ingresado al TSJ y adjuntó un video. La respuesta original preservada demuestra el reclamo y metadatos del adjunto; no confirma acceso, credenciales, extracción o impacto.',transaction_timestamp(),transaction_timestamp()),
('audit-row170-publication-20240807','teamhdp-tsj-access-claim-2024-08-04',2,DATE '2024-08-07',
'Ciudad Gótica local publication date 7 August 2024; JSON-LD 2024-08-07T20:12:16-04:00','publication',
'Ciudad Gótica difundió el reclamo y dos capturas con aparentes datos asociados al TSJ, advirtiendo que no toda la información había sido verificada.',transaction_timestamp(),transaction_timestamp());

UPDATE incident_attackers
SET aliases=$j$["HdpYes"]$j$::jsonb, incident_role='claimed_actor',
	observed_summary='La respuesta X original preservada identifica a @HdpYes y un reclamo #TeamHDP dirigido al TSJ. Conserva atribución de reclamo, no identidad autenticada ni atribución técnica de acceso, credenciales o extracción.',
	observed_malware_type=NULL, observed_malware_family=NULL, observed_variant=NULL,
	attribution_confidence='low', attribution_basis='actor_claim', claim_source_id='audit-row170-hdpyes-1820226112070537420',
	updated_at=transaction_timestamp()
WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04' AND attacker_id='vkTBRBHSOzCVdcOhyH66K';

UPDATE incident_classifications
SET category='undetermined', subcategory='unverified_access_claim', is_primary=true, confidence_level='low',
	rationale='Un X archivado y dos capturas documentan un reclamo de acceso con aparentes datos asociados a TSJ, pero no se verificaron intrusión, credenciales, autenticidad, acceso no autorizado, extracción o impacto.',
	source_id='audit-row170-hdpyes-1820226112070537420', updated_at=transaction_timestamp()
WHERE id='375a15c0-f1f7-4c4c-90d8-2593f96c4e78';

UPDATE incident_vectors
SET vector='unknown', vector_detail='El reclamante no divulgó ni demostró la vía de acceso inicial.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='2675c58f-c173-4e86-a752-2e2038290268';

UPDATE incident_impacts
SET exfiltration_claimed=false, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["subdominios y sistemas web atribuidos al TSJ en material del reclamante"]$j$::jsonb,
	exposed_data_types=$j$["aparentes datos de acceso no validados"]$j$::jsonb,
	exposed_file_types=$j$["video no recuperable", "capturas publicadas por un medio"]$j$::jsonb,
	exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='El reclamo dice acceso y las capturas muestran aparentes cadenas relacionadas con TSJ, pero no se verificaron autenticidad, credenciales válidas, acceso no autorizado, extracción, filtración, alteración, sistemas o personas afectadas. No se documentó una interrupción. service_disrupted=false permanece por la restricción no nula del esquema.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04';

UPDATE incident_severity_assessments
SET severity_level='low', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='El objetivo judicial es sensible, pero sólo existe un reclamo archivado y capturas controladas por el reclamante. No se confirmaron acceso, credenciales, datos, alcance, interrupción o daño.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04';

UPDATE incident_verifications
SET has_official_statement=false,
	strongest_source_url='https://web.archive.org/web/20240804223137id_/https://twitter.com/HdpYes/status/1820226112070537420',
	missing_evidence_items=$j$["declaración oficial del TSJ", "video original completo y verificable", "cadena de custodia/autenticación de las capturas", "validación legalmente autorizada de los aparentes datos de acceso", "telemetría o evidencia forense de intrusión", "prueba de extracción, alteración, alcance o impacto"]$j$::jsonb,
	conflicting_evidence_items=$j$["El X exacto actual muestra Not found, aunque Wayback conserva la respuesta JSON original", "El archivo registra un video de 38,09 segundos pero sus variantes actuales y una captura archivada del video no están disponibles", "Ciudad Gótica mezcla el objetivo TSJ con el distinto incidente Bancamiga y reconoce verificación incompleta"]$j$::jsonb,
	analyst_notes=$j$["El mismo propietario individual exacto gpt-5.6-luna/xhigh/Fast revisó únicamente esta fila; un intento accidental de reanudación Sol/none fue detenido antes de producir trabajo y no se contó. Root reconcilió cada fuente y medio.", "X browser: el embed oficial exacto mostró Not found. HTTP no fue prueba. Wayback conserva 3049 bytes de JSON original con ID, cuenta, texto, fecha y metadatos de un video de 38090 ms.", "El video ya no fue recuperable y no se atribuyó contenido no visible. Dos imágenes del artículo fueron inspeccionadas y hasheadas; valores potencialmente sensibles no se reproducen.", "Ciudad Gótica: conservar como reporte dependiente; la extracción Firecrawl autenticada ya obtenida para el mismo URL en la fila Bancamiga se reutilizó sin gastar otro crédito.", "El inventario completo contiene cinco filas TSJ: 2017, 2021, 1 Aug 2024, esta del 4 Aug 2024 y 2025. Difieren en fecha, actor/superficie o evidencia y no son duplicados exactos.", "Eliminación-candidatura: no. La respuesta original archivada y las capturas dan trazabilidad suficiente para retener como reclamo, no como incidente confirmado. No se elimina incidente ni fuente sin aprobación explícita."]$j$::jsonb,
	review_recommendation='retain_as_archived_unverified_access_claim; do not call a confirmed TSJ intrusion, credential compromise or data leak',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of the sole Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>2
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')<>1
	THEN RAISE EXCEPTION 'Staged row 170 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='teamhdp-tsj-access-claim-2024-08-04'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='teamhdp-tsj-access-claim-2024-08-04')
		OR (record_id LIKE 'teamhdp-tsj-access-claim-2024-08-04:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 170 expected zero changed incident-local translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_attackers a LEFT JOIN incident_evidence_sources e
		ON e.id=a.claim_source_id AND e.incident_id=a.incident_id
		WHERE a.incident_id='teamhdp-tsj-access-claim-2024-08-04' AND a.claim_source_id IS NOT NULL AND e.id IS NULL)
	THEN RAISE EXCEPTION 'Staged row 170 dangling attacker source'; END IF;
END $$;

COMMIT;
