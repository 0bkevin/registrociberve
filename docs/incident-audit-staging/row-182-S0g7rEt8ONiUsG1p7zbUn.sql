-- STAGED ONLY: Root-reconciled row 182 correction; not executed against production.
-- Verdict: strong deletion candidate as a non-cyber platform statement; retain pending explicit approval.
-- Both stored sources, the exact X post and all three attached media items were individually inspected.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='S0g7rEt8ONiUsG1p7zbUn')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>1
	THEN RAISE EXCEPTION 'Staged row 182 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='S0g7rEt8ONiUsG1p7zbUn'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')
		OR (record_id LIKE 'S0g7rEt8ONiUsG1p7zbUn:%' AND record_type<>'incident_victim'))<>29
	THEN RAISE EXCEPTION 'Staged row 182 expected 29 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='S0g7rEt8ONiUsG1p7zbUn'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')
	OR (record_id LIKE 'S0g7rEt8ONiUsG1p7zbUn:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='@AnonymousVene10 afirmó que TVES perdió su «concesión digital» (9 de agosto de 2024)',
	description='La cuenta @AnonymousVene10 publicó el 9 de agosto de 2024 un mensaje que menciona #TVES y afirma que terminó su «concesión digital». No reivindica DDoS, hackeo ni caída de tves.gob.ve. Sus adjuntos muestran una captura del canal de YouTube @tvesaldia disponible con contenido, otra con el mensaje «Este canal no está disponible» y un video genérico de cinco segundos con el emblema de Anonymous. Ningún adjunto prueba causa, control de la cuenta, afectación del portal o impacto. El Estímulo no nombra TVES. El registro queda como candidato fuerte de eliminación por no describir un incidente cibernético.',
	updated_at=transaction_timestamp()
WHERE id='S0g7rEt8ONiUsG1p7zbUn';

UPDATE incident_evidence_sources SET
	title='@AnonymousVene10 publicó una declaración sobre la «concesión digital» de TVES, no un reclamo DDoS',
	publisher_name='ANONYMOUS VENEZUELA / @AnonymousVene10', published_at=DATE '2024-08-09',
	published_at_raw='Visible 10:35 PM 9 Aug 2024 VET; datetime 2024-08-10T02:35:29Z',
	accessed_at=transaction_timestamp(), accessed_at_raw='Post oficial exacto renderizado en T3; cuenta, texto, hora y los tres adjuntos inspeccionados individualmente',
	source_category='social_media', evidence_purpose='primary', confidence_level='high', news_scope='Venezuela',
	supported_claims=$j$["la cuenta publicó que a TVES se le terminó la concesión digital", "una captura muestra el canal de YouTube @tvesaldia disponible y otra muestra Este canal no está disponible", "el video de cinco segundos es un emblema genérico de Anonymous", "el post no menciona tves.gob.ve, DDoS, hackeo, intrusión ni datos"]$j$::jsonb,
	traceability=$j$[{"inspection":"official embed 1822099421229989995 visibly rendered in T3"},{"identity":"ANONYMOUS VENEZUELA / @AnonymousVene10; visible 10:35 PM 9 Aug 2024 VET"},{"media_1":"JPEG 1242x1564, SHA-256 5052a248d7687cfd1412254a7d8ce9ad8e42d8a254cc8c6a219e0f294e7ce107; YouTube @tvesaldia available with recent content"},{"media_2":"JPEG 1184x2048, SHA-256 a97878532f1ac87a5953327658e2e31b4809b76629605e9c0eafb91e0d139c31; Este canal no está disponible"},{"media_3":"MP4 220x220, duration 5 seconds, inspected in rendered T3 video; generic Anonymous emblem; thumbnail SHA-256 7fec164f2c222e9d9ce067f22165becfb636fd7e3eb60337e7c2a12411fe114c"},{"browser":"actual rendered post and media used; HTTP status alone was not accepted"}]$j$::jsonb,
	uncertainty_explanation='Las capturas son aportadas por la cuenta y no contienen fecha, cadena de custodia ni evidencia de causalidad. Una indisponibilidad de canal de YouTube no equivale a un ataque contra TVES o su portal.',
	relevance_explanation='Demuestra la existencia y contenido de una declaración pública sobre TVES; contradice la clasificación DDoS del registro.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='44AwM-r1eJvZpsLzPQNIS';

UPDATE incident_evidence_sources SET
	title='El Estímulo documentó la campaña general sin mencionar TVES', publisher_name='El Estímulo',
	published_at=DATE '2024-08-02', published_at_raw='Metadata 2024-08-02T05:29:18-04:00; modified 05:37:45-04:00',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página completa y extracción Firecrawl autenticada existente de 8698 caracteres inspeccionadas; cero menciones TVES/tves.gob.ve',
	source_category='media_report', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["el artículo documenta reclamos generales de Anonymous y Cyber Hunters contra 325 sitios", "no nombra TVES, Televisora Venezolana Social ni tves.gob.ve"]$j$::jsonb,
	traceability=$j$[{"inspection":"full exact article and complete prior authenticated extraction inspected"},{"identity":"El Estímulo; 2024-08-02T05:29:18-04:00"},{"target_limit":"no TVES or tves.gob.ve occurrence"},{"embedded_x":"five exact campaign cards were separately inspected by the owner; none names TVES"}]$j$::jsonb,
	uncertainty_explanation='El artículo es anterior al post y no corrobora un hecho específico de TVES.',
	relevance_explanation='Conservar sólo como contexto general; no contar como evidencia del supuesto incidente.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='XQ32hjWm2ZqAfSqPJtMbj';

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-09', attacker_claimed_at=NULL,
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-09',
	best_estimated_incident_date_confidence='high', updated_at=transaction_timestamp()
WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn';

UPDATE incident_chronology_events SET
	sequence=1, occurred_at=DATE '2024-08-09', event_date_raw='Visible 10:35 PM 9 Aug 2024 VET; 2024-08-10T02:35:29Z',
	event_type='publication',
	description='@AnonymousVene10 publicó una declaración sobre el fin de la «concesión digital» de TVES y adjuntó material relativo al canal de YouTube @tvesaldia. No reivindicó DDoS, hackeo o caída de tves.gob.ve.',
	updated_at=transaction_timestamp()
WHERE id='NUMuiBB9qwlizm8idHTq3';

DELETE FROM incident_attackers
WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='undetermined', subcategory='non_cyber_platform_statement', is_primary=true, confidence_level='high',
	rationale='El contenido verificable es una declaración política y una referencia a la disponibilidad de un canal de YouTube. No existe reclamo ni evidencia de un ciberataque contra TVES.',
	source_id='44AwM-r1eJvZpsLzPQNIS', updated_at=transaction_timestamp()
WHERE id='c67565f3-a12a-4373-8c8b-55b2a77b6a9c';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='No hay ciberincidente ni método técnico demostrado. El post no menciona DDoS, vulnerabilidad, acceso, tráfico, credenciales o mitigación.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='bb4db202-55a9-4f45-b99f-e2a00b2c108e';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["canal de YouTube @tvesaldia mostrado en capturas del publicante"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='Una captura aportada por la cuenta muestra un canal de YouTube no disponible y otra lo muestra disponible, sin fechas ni causalidad. No se confirmó afectación de tves.gob.ve, transmisión, sistemas internos, datos, personas o dinero.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn';

UPDATE incident_severity_assessments SET
	severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='No se identificó un ciberincidente ni impacto operacional verificable.',
	confidence_level='high', updated_at=transaction_timestamp()
WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://x.com/AnonymousVene10/status/1822099421229989995',
	missing_evidence_items=$j$["reclamo explícito de ciberataque", "evidencia de afectación de tves.gob.ve", "declaración oficial de TVES o YouTube", "fecha y procedencia verificable de las capturas", "método, causalidad, duración y recuperación", "evidencia de acceso, alteración o datos"]$j$::jsonb,
	conflicting_evidence_items=$j$["El texto habla de una concesión digital y no de un ataque", "los adjuntos muestran el canal de YouTube tanto disponible como no disponible", "El Estímulo no menciona TVES"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió independientemente ambas fuentes y los tres adjuntos.", "El embed oficial exacto renderizó cuenta, texto y hora; se descargaron e inspeccionaron las dos imágenes y se reprodujo el video de cinco segundos en T3.", "La primera captura muestra @tvesaldia disponible con contenido; la segunda dice Este canal no está disponible; el video sólo muestra el emblema de Anonymous.", "La extracción completa existente de El Estímulo y sus tarjetas de campaña no nombran TVES.", "Una captura Wayback del portal TVES del 15 de agosto prueba disponibilidad posterior solamente; el caso Televen del 9 de agosto es otra emisora y no es duplicado.", "Candidato fuerte de eliminación: sí, porque el registro transformó una declaración no cibernética en DDoS. No se elimina sin autorización explícita."]$j$::jsonb,
	review_recommendation='strong_deletion_candidate_non_cyber_platform_statement; retain pending explicit approval with no confirmed cyber incident',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn')<>0
	THEN RAISE EXCEPTION 'Staged row 182 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='S0g7rEt8ONiUsG1p7zbUn' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='S0g7rEt8ONiUsG1p7zbUn') OR (record_id LIKE 'S0g7rEt8ONiUsG1p7zbUn:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 182 expected zero changed translations'; END IF;
END $$;

COMMIT;
