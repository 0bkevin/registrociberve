-- STAGED ONLY: Root-reconciled row 172 correction; not executed against production.
-- One incident only: F1hvIk3Wg50zmMramqEme / ledger row 172.
-- Verdict: retain a 1-Aug point observation and separate 28-Aug actor claim; DDoS/causality unknown.
-- All six stored URLs were individually assessed; the exact X rendered visibly with no attachment.
-- Firecrawl: reused one-credit El Vigilante extraction; DefCon-Lab request spent one credit but returned 521.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='F1hvIk3Wg50zmMramqEme')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>6
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>1
	THEN RAISE EXCEPTION 'Staged row 172 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='F1hvIk3Wg50zmMramqEme'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='F1hvIk3Wg50zmMramqEme')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='F1hvIk3Wg50zmMramqEme')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='F1hvIk3Wg50zmMramqEme')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='F1hvIk3Wg50zmMramqEme')
		OR (record_id LIKE 'F1hvIk3Wg50zmMramqEme:%' AND record_type<>'incident_victim'))<>41
	THEN RAISE EXCEPTION 'Staged row 172 expected 41 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='F1hvIk3Wg50zmMramqEme'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='F1hvIk3Wg50zmMramqEme')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='F1hvIk3Wg50zmMramqEme')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='F1hvIk3Wg50zmMramqEme')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='F1hvIk3Wg50zmMramqEme')
	OR (record_id LIKE 'F1hvIk3Wg50zmMramqEme:%' AND record_type<>'incident_victim');

UPDATE incidents
SET title='El Vigilante reportó caído el sitio de ABAE; @Astaroth_WH publicó un reclamo posterior',
	description='El 1 de agosto de 2024, El Vigilante informó que `abae.gob.ve` estaba entre once sitios que observó caídos alrededor de las 10:00, dentro de una campaña atribuida públicamente a Anonymous; su Instagram reprodujo la misma observación. El 28 de agosto, @Astaroth_WH, con nombre visible Astaroth Cyber Hunters, publicó #WebSatelite/#TangoDown y una referencia malformada a `abae.gob.ve`. Las fuentes no establecen que ese reclamante causara la observación anterior, que el mecanismo fuera DDoS, la duración, acceso interno, datos afectados o impacto en operaciones espaciales. Mincyt sólo documentó contexto nacional y no nombró ABAE.',
	updated_at=transaction_timestamp()
WHERE id='F1hvIk3Wg50zmMramqEme';

UPDATE incident_evidence_sources SET display_order=display_order+10 WHERE incident_id='F1hvIk3Wg50zmMramqEme';

UPDATE incident_evidence_sources
SET display_order=1, title='Estos son los 24 sitios web que Anonymous juró tumbarle al gobierno de Nicolás Maduro',
	publisher_name='Pahola Villasmil Ferrer / El Vigilante', published_at=DATE '2024-08-01',
	published_at_raw='Metadata 2024-08-01T14:50:15Z; article states inspection around 10:00 local time',
	accessed_at=transaction_timestamp(), accessed_at_raw='Complete live article, metadata, target list and substantive image inspected; authenticated Firecrawl cache-hit extraction from row 151 reused without another request',
	source_category='media_report', evidence_purpose='primary', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["El Vigilante says it inspected the listed sites around 10:00 on 1 August and placed abae.gob.ve among eleven pages it found down", "the page reports a broader campaign publicly attributed to Anonymous", "it does not publish raw probes, duration, mechanism, causality, internal access, data or mission impact"]$j$::jsonb,
	traceability=$j$[{"inspection":"complete live page, target passage, metadata and substantive image inspected independently"},{"identity":"Pahola Villasmil Ferrer / El Vigilante; 2024-08-01T14:50:15Z"},{"media":"campaign list image SHA-256 a37a822d708448a5ce72c00e5f20cd7c27f78f3b49a1fdba6fb3673cdc7f0e08"},{"embedded_x":"two exact broad-campaign posts were separately rendered in earlier Root review; neither names ABAE"},{"firecrawl":"authenticated 16768-character cache-hit extraction already obtained for row 151 and reused without another credit"}]$j$::jsonb,
	uncertainty_explanation='A point-in-time editorial observation supports public-site unavailability, but no raw monitoring, continuous duration, target response or technical evidence establishes attack type or cause.',
	relevance_explanation='Strongest target-specific source for the 1-Aug availability observation; retain as primary media evidence, not technical attribution.', archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='glHZ1rz_BxqGJ65ZXQIRx';

UPDATE incident_evidence_sources
SET display_order=2, title='El Vigilante reprodujo en Instagram su lista de páginas caídas, incluida abae.gob.ve',
	publisher_name='El Vigilante / @elvigilantemcbo', published_at=DATE '2024-08-01',
	published_at_raw='Visible Instagram date 1 August 2024',
	accessed_at=transaction_timestamp(), accessed_at_raw='Exact Instagram post visibly rendered in the shared T3 Chromium browser; account, complete caption, date and two carousel originals exposed by the page were inspected',
	source_category='social_media', evidence_purpose='corroborating', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["the exact @elvigilantemcbo caption repeats the 1-Aug inspection and lists abae.gob.ve among pages down", "the post is a same-publisher reproduction of the El Vigilante article and is not independent corroboration", "it supplies no raw measurement, DDoS evidence, cause, duration or operational impact"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact Instagram post, full caption, account, visible date and carousel media rendered in T3"},{"identity":"El Vigilante / @elvigilantemcbo; visible 1 August 2024"},{"lineage":"same text and publisher as the El Vigilante article; social reproduction only"},{"browser":"actual rendered page used; no search snippet or HTTP status was accepted as proof"}]$j$::jsonb,
	uncertainty_explanation='The caption supports the same point observation but adds no independent measurement or causal evidence.',
	relevance_explanation='Retain as an exact social reproduction of the target list; do not double-count it as independent corroboration.', archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='oMdl4L9-IxpWVbrrlylCT';

UPDATE incident_evidence_sources
SET display_order=3, title='@Astaroth_WH publicó #WebSatelite/#TangoDown y una referencia a abae.gob.ve',
	publisher_name='Astaroth Cyber Hunters / @Astaroth_WH', published_at=DATE '2024-08-28',
	published_at_raw='Exact X snowflake 2024-08-29T02:55:31.419Z; visible post time 10:55 PM on 28 Aug 2024 (VET)',
	accessed_at=transaction_timestamp(), accessed_at_raw='Exact official X/Twitter embed visibly rendered in the shared T3 Chromium browser; account, complete text, malformed target URL and time inspected; the post has no attachment; HTTP status was not proof',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["the visible @Astaroth_WH post contains #WebSatelite, #TangoDown and a malformed reference to abae.gob.ve", "the exact post establishes only a target-directed claim on 28 August", "it does not state DDoS, provide an outage measurement, connect itself to the 1-Aug observation, or show access, data, duration or mission impact"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact status 1828989702675767503 rendered via official embed; display name, handle, full text and date visible"},{"account":"Astaroth Cyber Hunters / @Astaroth_WH; self-presented claimant"},{"media":"no attached image or video was present in Root's rendered exact embed"},{"archive":"stored Wayback pointer assessed separately and currently unavailable"},{"firecrawl":"not used for X; real-browser rendering succeeded"}]$j$::jsonb,
	uncertainty_explanation='Hashtags and a target reference prove a public claim, not method, availability, causality, duration, access or impact. The claimant identity and relationship to broader groups are self-presented.',
	relevance_explanation='Retain as primary provenance for a separate later ABAE-directed claim, not as proof of the earlier observation.', archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='h2lsHKIv8X5vioReZLmPq';

UPDATE incident_evidence_sources
SET display_order=4, title='Puntero Wayback del X de @Astaroth_WH — contenido temporalmente no disponible',
	publisher_name='Internet Archive / X', published_at=DATE '2024-08-28',
	published_at_raw='Original exact X post visibly dated 28 August 2024; Wayback path timestamp 20241109161735',
	accessed_at=transaction_timestamp(), accessed_at_raw='Exact Wayback replay opened and returned Temporarily Offline; no archived post payload was independently inspectable',
	source_category='archive', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims='[]'::jsonb,
	traceability=$j$[{"inspection":"exact stored replay independently attempted; archive returned Temporarily Offline"},{"relationship":"intended duplicate representation of exact X status 1828989702675767503, not an independent source"},{"verdict":"retain as provenance pointer with zero supported claims; no automatic source deletion"}]$j$::jsonb,
	uncertainty_explanation='No archived account, text, time or media was accessible from this replay. All usable X content comes from separate direct browser inspection of the live embed.',
	relevance_explanation='Preserve the historical archive pointer for provenance, but do not count it as corroboration.', archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='vfGUjUf3ISehxYd4PTh60';

UPDATE incident_evidence_sources
SET display_order=5, title='Mincyt entrevistó a la ministra sobre el ciberataque nacional posterior a las elecciones',
	publisher_name='Mincyt Venezuela', published_at=DATE '2024-08-16',
	published_at_raw='Visible Facebook date 16 August 2024',
	accessed_at=transaction_timestamp(), accessed_at_raw='Exact Facebook post visibly rendered in the shared T3 Chromium browser; official page identity, complete caption, date and linked YouTube title inspected',
	source_category='official_statement', evidence_purpose='context', confidence_level='high', news_scope='Venezuela',
	supported_claims=$j$["the official Mincyt account says Minister Gabriela Jiménez discussed a cyberattack facing Venezuela after the 28 July elections", "the visible Facebook caption and linked-video metadata do not name ABAE or describe a target-specific event"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact Facebook page visibly rendered; full caption, official account name, date and YouTube card inspected"},{"identity":"Mincyt Venezuela; 16 August 2024"},{"target_limit":"neither visible caption nor linked title/metadata names ABAE"},{"quality":"official primary source for national context only"}]$j$::jsonb,
	uncertainty_explanation='An official general statement about national cyberattacks cannot confirm ABAE as a target, its condition, method, attribution or impact.',
	relevance_explanation='Retain only as bounded national context and correct the stored ABAE-specific supported claim.', archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='76ykRbVv8qBKv2kITWrY2';

UPDATE incident_evidence_sources
SET display_order=6, title='DefCon-Lab OpVenezuela continuación 5 — página y archivo irrecuperables',
	publisher_name='DefCon-Lab.org', published_at=NULL,
	published_at_raw='No publication date independently recoverable',
	accessed_at=transaction_timestamp(), accessed_at_raw='Live exact page returned Cloudflare 521; authenticated Firecrawl also returned the 521 page after spending one credit; exact stored Wayback replay returned 503/Temporarily Offline',
	source_category='media_report', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims='[]'::jsonb,
	traceability=$j$[{"inspection":"live URL and exact stored archive independently attempted; neither exposed article content"},{"firecrawl":"authenticated request succeeded only in retrieving the 898-character Cloudflare 521 page; cache miss, one credit; no article claim accepted"},{"archive":"20250212115152 replay returned 503/Temporarily Offline"},{"verdict":"retain as an unrecoverable historical lead with zero independently verified claims"}]$j$::jsonb,
	uncertainty_explanation='The stored target/DDoS wording could not be checked against article content, publisher/date metadata or archive. It cannot support ABAE or DDoS in the current audit.',
	relevance_explanation='Preserve only as provenance pending possible recovery; source-level deletion candidate, but no source deletion is authorized.',
	archived_url='https://web.archive.org/web/20250212115152id_/https://www.defcon-lab.org/hacktivismo-opvenezuela-continuacao-5/', language='pt', updated_at=transaction_timestamp()
WHERE id='NSZsVwmRUd0TWFOG1-hG-';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2024-08-01', attacker_claimed_at=DATE '2024-08-28',
	ransom_deadline=NULL, official_statement_date=NULL, primary_timeline_date=DATE '2024-08-01',
	best_estimated_incident_date_confidence='medium', updated_at=transaction_timestamp()
WHERE incident_id='F1hvIk3Wg50zmMramqEme';

UPDATE incident_chronology_events
SET sequence=2, occurred_at=DATE '2024-08-28',
	event_date_raw='Exact X snowflake 2024-08-29T02:55:31.419Z; visible time 10:55 PM 28 August 2024 VET',
	event_type='claim',
	description='@Astaroth_WH, con nombre visible Astaroth Cyber Hunters, publicó #WebSatelite/#TangoDown y una referencia malformada a abae.gob.ve. El estado demuestra el reclamo posterior, no DDoS, caída, causalidad o relación con la observación del 1 de agosto.',
	updated_at=transaction_timestamp()
WHERE id='46LlstGPtzuZIk66m8ZOd';

INSERT INTO incident_chronology_events
(id,incident_id,sequence,occurred_at,event_date_raw,event_type,description,created_at,updated_at)
VALUES
('audit-row172-observation-20240801','F1hvIk3Wg50zmMramqEme',1,DATE '2024-08-01',
'El Vigilante metadata 2024-08-01T14:50:15Z; article says inspection around 10:00 local time','publication',
'El Vigilante informó que encontró abae.gob.ve entre once páginas caídas durante una comprobación puntual. No publicó sondas, duración, método o causalidad.',transaction_timestamp(),transaction_timestamp());

UPDATE incident_attackers
SET aliases=$j$["#Anonymous"]$j$::jsonb, incident_role='suspected_actor',
	observed_summary='El Vigilante situó la observación del 1 de agosto en una campaña atribuida públicamente a Anonymous, pero no aportó una reivindicación ABAE exacta ni prueba causal. Se conserva como atribución mediática sospechada, no técnica.',
	observed_malware_type=NULL, observed_malware_family=NULL, observed_variant=NULL,
	attribution_confidence='low', attribution_basis='media_report', claim_source_id='glHZ1rz_BxqGJ65ZXQIRx', updated_at=transaction_timestamp()
WHERE incident_id='F1hvIk3Wg50zmMramqEme' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

INSERT INTO incident_attackers
(incident_id,attacker_id,name,aliases,incident_role,observed_summary,observed_malware_type,observed_malware_family,observed_variant,created_at,updated_at,attribution_confidence,attribution_basis,claim_source_id)
VALUES
('F1hvIk3Wg50zmMramqEme','pcUsH_IKGdLyiovuK9clD','Cyber Hunters',$j$["@Astaroth_WH","Astaroth Cyber Hunters"]$j$::jsonb,
'claimed_actor','El estado exacto de @Astaroth_WH se presenta como Astaroth Cyber Hunters y dirige #WebSatelite/#TangoDown a ABAE el 28 de agosto. Esto documenta una autoatribución posterior, no identidad autenticada, método, ejecución ni causalidad.',
NULL,NULL,NULL,transaction_timestamp(),transaction_timestamp(),'low','actor_claim','h2lsHKIv8X5vioReZLmPq');

UPDATE incident_classifications
SET category='availability', subcategory='website_outage_report', is_primary=true, confidence_level='medium',
	rationale='Un medio informó haber observado abae.gob.ve caído en una comprobación puntual el 1 de agosto. El mecanismo, continuidad, duración y causa no se establecieron; el reclamo exacto disponible es posterior.',
	source_id='glHZ1rz_BxqGJ65ZXQIRx', updated_at=transaction_timestamp()
WHERE id='cbc8bba9-3373-4de8-b267-13d8fb98ba70';

UPDATE incident_vectors
SET vector='unknown', vector_detail='Ninguna fuente recuperable aporta volumen, protocolo, botnet, logs o mitigación. Una observación de caída y hashtags #TangoDown no identifican DDoS ni otro mecanismo.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='eb1b52e8-2ac6-4495-acaf-32e3b44826c2';

UPDATE incident_impacts
SET exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["sitio web público abae.gob.ve"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='El Vigilante reportó una observación puntual de indisponibilidad del portal público. No se documentaron continuidad, duración, funciones de ABAE, operaciones espaciales, usuarios, sistemas internos, datos o costo afectados. La relación causal con @Astaroth_WH o Anonymous y el método permanecen sin verificar.',
	service_disrupted=true, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=true,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=true, money_impacted=NULL,
	service_availability_impacted=true, updated_at=transaction_timestamp()
WHERE incident_id='F1hvIk3Wg50zmMramqEme';

UPDATE incident_severity_assessments
SET severity_level='low', functional_impact='degraded_non_critical', information_impact='unknown', recoverability='unknown',
	affected_scope='organization', critical_service_impact='unknown', public_confidence_impact='limited',
	rationale='La evidencia apoya sólo una indisponibilidad puntual del sitio público. No se conocen duración, continuidad, interrupción de misión, acceso, datos, personas, costo o daño persistente.',
	confidence_level='medium', updated_at=transaction_timestamp()
WHERE incident_id='F1hvIk3Wg50zmMramqEme';

UPDATE incident_verifications
SET has_official_statement=false, strongest_source_url='https://elvigilanteweb.com/sitios-web-anonymous-tumbar-gobierno-nicolas-maduro',
	missing_evidence_items=$j$["medición o telemetría contemporánea de abae.gob.ve", "duración, continuidad y hora de recuperación", "evidencia técnica del mecanismo y causalidad", "declaración oficial específica de ABAE", "atribución técnica o reclamo contemporáneo exacto del 1 de agosto", "impacto en funciones, operaciones espaciales, usuarios o sistemas internos"]$j$::jsonb,
	conflicting_evidence_items=$j$["La observación de El Vigilante es del 1 de agosto, mientras el X exacto de @Astaroth_WH es del 28 de agosto y no demuestra relación causal", "El X usa #TangoDown pero no dice DDoS ni aporta medición", "La publicación oficial de Mincyt trata el contexto nacional y no nombra ABAE", "DefCon-Lab y su archivo están irrecuperables, por lo que el DDoS almacenado no pudo verificarse", "Instagram reproduce al mismo editor y no es corroboración independiente"]$j$::jsonb,
	analyst_notes=$j$["El mismo propietario individual exacto gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; un intento accidental Sol/none fue detenido antes de trabajo y no se contó. Root reconcilió las seis fuentes.", "X browser: el embed oficial 1828989702675767503 mostró @Astaroth_WH, texto, referencia ABAE y hora; Root no encontró adjunto, corrigiendo la propuesta del owner. HTTP no fue prueba.", "El Vigilante: página completa, lista, imagen y extracción Firecrawl autenticada previa fueron reutilizadas; confirma observación puntual, no DDoS.", "Instagram: post exacto, cuenta, caption completo, fecha y carousel visibles en T3; reproduce el mismo reporte.", "Facebook Mincyt: post exacto visible con cuenta oficial, fecha y texto; no menciona ABAE.", "DefCon-Lab: live 521, Firecrawl autenticado cache miss/un crédito recuperó sólo 898 caracteres del 521, Wayback 503. Se conserva con cero claims verificados como candidato de eliminación de fuente, sin borrarlo.", "No existe otra fila ABAE en el inventario. La reutilización de El Vigilante/Instagram por otros objetivos refleja una campaña multivíctima, no un duplicado.", "Eliminación-candidatura de incidente: no. Hay una observación específica y un reclamo exacto posterior. Ningún incidente o fuente se elimina sin aprobación explícita."]$j$::jsonb,
	review_recommendation='retain_reported_1_aug_public_site_outage_and_separate_28_aug_claim; DDoS and causality unconfirmed; no deletion',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of the sole Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='F1hvIk3Wg50zmMramqEme';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>6
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>2
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='F1hvIk3Wg50zmMramqEme')<>2
	THEN RAISE EXCEPTION 'Staged row 172 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='F1hvIk3Wg50zmMramqEme'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='F1hvIk3Wg50zmMramqEme')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='F1hvIk3Wg50zmMramqEme')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='F1hvIk3Wg50zmMramqEme')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='F1hvIk3Wg50zmMramqEme')
		OR (record_id LIKE 'F1hvIk3Wg50zmMramqEme:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 172 expected zero changed incident-local translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_attackers a LEFT JOIN incident_evidence_sources e
		ON e.id=a.claim_source_id AND e.incident_id=a.incident_id
		WHERE a.incident_id='F1hvIk3Wg50zmMramqEme' AND a.claim_source_id IS NOT NULL AND e.id IS NULL)
	THEN RAISE EXCEPTION 'Staged row 172 dangling attacker source'; END IF;
END $$;

COMMIT;
