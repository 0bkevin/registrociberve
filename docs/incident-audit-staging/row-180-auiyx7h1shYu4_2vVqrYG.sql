-- STAGED ONLY: Root-reconciled row 180 correction; not executed against production.
-- Verdict: deletion candidate under a verified-incident policy; retain only as a VenariX target claim pending approval.
-- Both stored sources and the exact X post/attachment were individually inspected.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='auiyx7h1shYu4_2vVqrYG')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>1
	THEN RAISE EXCEPTION 'Staged row 180 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='auiyx7h1shYu4_2vVqrYG'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='auiyx7h1shYu4_2vVqrYG')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='auiyx7h1shYu4_2vVqrYG')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='auiyx7h1shYu4_2vVqrYG')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='auiyx7h1shYu4_2vVqrYG')
		OR (record_id LIKE 'auiyx7h1shYu4_2vVqrYG:%' AND record_type<>'incident_victim'))<>27
	THEN RAISE EXCEPTION 'Staged row 180 expected 27 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='auiyx7h1shYu4_2vVqrYG'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='auiyx7h1shYu4_2vVqrYG')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='auiyx7h1shYu4_2vVqrYG')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='auiyx7h1shYu4_2vVqrYG')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='auiyx7h1shYu4_2vVqrYG')
	OR (record_id LIKE 'auiyx7h1shYu4_2vVqrYG:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='VenariX reportó un reclamo atribuido a Anonymous contra el INPC/BCV (9 de agosto de 2024)',
	description='El 9 de agosto de 2024, VenariX afirmó en X que Anonymous había «hackeado» el Índice Nacional de Precios al Consumidor calculado por el Banco Central de Venezuela. El post no enlaza una reivindicación primaria de Anonymous ni aporta dominio afectado, captura del supuesto evento, telemetría, interrupción, acceso o datos. Su único adjunto es una tarjeta de VenariX sobre el reclamo separado de GlorySec contra el BCV del 21 de abril. El Estímulo documentó la campaña general de agosto, pero no nombró INPC ni BCV. Se conserva como reclamo de tercero no verificado y candidato de eliminación, no como DDoS confirmado.',
	updated_at=transaction_timestamp()
WHERE id='auiyx7h1shYu4_2vVqrYG';

UPDATE incident_evidence_sources SET
	title='VenariX atribuyó a Anonymous un supuesto hackeo del INPC; adjunto corresponde al caso BCV de abril',
	publisher_name='VenariX en Español / @_venarixES_', published_at=DATE '2024-08-09',
	published_at_raw='Visible 8:31 AM on 9 Aug 2024; snowflake 2024-08-09T12:31:24.238Z',
	accessed_at=transaction_timestamp(), accessed_at_raw='Tarjeta oficial exacta renderizada en T3; texto completo, cuenta suspendida, fecha y único adjunto 486x686 inspeccionados',
	source_category='security_research', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["VenariX publicó que Anonymous había hackeado el INPC de Venezuela", "el texto relaciona el INPC con el Banco Central de Venezuela", "el post no identifica dominio, método, impacto ni fuente primaria", "el adjunto muestra sólo una tarjeta del reclamo GlorySec/BCV del 21 de abril de 2024"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact official X embed 1821886998983921678 visibly rendered; Show more opened the full post"},{"identity":"VenariX en Español / @_venarixES_; account shown as suspended after opening full post"},{"time":"2024-08-09T12:31:24.238Z; visible 8:31 AM 9 Aug"},{"media":"sole PNG 486x686 inspected; SHA-256 3c40a08366280b4c1212cb1e3d3f6618c13ddda3c878e722846d669c269b3415; unrelated April GlorySec card"},{"browser":"actual rendered post used; HTTP status alone was not accepted"}]$j$::jsonb,
	uncertainty_explanation='VenariX es un tercero que no enlaza el supuesto reclamo de Anonymous. El adjunto no muestra el INPC ni un evento de agosto y no existe corroboración técnica u oficial.',
	relevance_explanation='Fuente directa de la existencia y fecha del reporte VenariX, pero no prueba de que el incidente descrito ocurriera.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='_Fp86BTVftQbxT77faVnh';

UPDATE incident_evidence_sources SET
	title='El Estímulo documentó la campaña general sin mencionar INPC ni BCV', publisher_name='El Estímulo',
	published_at=DATE '2024-08-02', published_at_raw='Metadata 2024-08-02T05:29:18-04:00; modified 05:37:45-04:00',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página exacta y extracción Firecrawl autenticada existente de 8698 caracteres inspeccionadas; cero menciones INPC/BCV/Banco Central',
	source_category='media_report', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["el artículo documenta reclamos generales de Anonymous y Cyber Hunters contra 325 sitios", "enumera varios portales comprobados por el medio", "no nombra INPC, BCV ni Banco Central de Venezuela"]$j$::jsonb,
	traceability=$j$[{"inspection":"full article and complete prior authenticated extraction inspected"},{"identity":"El Estímulo; 2024-08-02T05:29:18-04:00"},{"target_limit":"no INPC, BCV or Banco Central occurrence"},{"quality":"secondary campaign reporting with checks limited to named sites"}]$j$::jsonb,
	uncertainty_explanation='La cobertura de una campaña amplia no corrobora objetivos que el artículo no nombra.',
	relevance_explanation='Conservar únicamente como contexto de campaña; no contar como corroboración del supuesto evento INPC/BCV.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='m8u2usc58Vu-vCa96x-H1';

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-09', attacker_claimed_at=NULL,
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-09',
	best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='auiyx7h1shYu4_2vVqrYG';

UPDATE incident_chronology_events SET
	sequence=1, occurred_at=DATE '2024-08-09', event_date_raw='Visible X time 8:31 AM 9 Aug 2024; snowflake 2024-08-09T12:31:24.238Z',
	event_type='publication',
	description='VenariX publicó un reporte que atribuyó a Anonymous un supuesto hackeo del INPC. No enlazó el reclamo primario ni aportó evidencia del objetivo; el adjunto corresponde al caso GlorySec/BCV de abril.',
	updated_at=transaction_timestamp()
WHERE id='JdDjHWvNZF53LINiLCLvj';

UPDATE incident_attackers SET
	aliases=$j$["Anonymous"]$j$::jsonb, incident_role='suspected_actor',
	observed_summary='VenariX atribuyó a Anonymous el supuesto hackeo, pero no enlazó una cuenta o publicación primaria ni prueba de ejecución. La atribución queda como reporte de tercero de confianza baja.',
	attribution_confidence='low', attribution_basis='media_report', claim_source_id='_Fp86BTVftQbxT77faVnh', updated_at=transaction_timestamp()
WHERE incident_id='auiyx7h1shYu4_2vVqrYG' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='undetermined', subcategory='unverified_target_claim', is_primary=true, confidence_level='low',
	rationale='Sólo se verificó que VenariX publicó el reclamo. No existe evidencia específica de disponibilidad, acceso, alteración o datos del INPC/BCV en agosto.',
	source_id='_Fp86BTVftQbxT77faVnh', updated_at=transaction_timestamp()
WHERE id='bbf657c7-ec11-4d36-bd99-e8214e3b13ad';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='El post usa el verbo «hackea», pero no identifica DDoS, tráfico, vulnerabilidad, acceso, herramienta, registro o mitigación.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='8bf18bc5-037d-4fe6-ba80-e8dbea089af5';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["INPC/BCV mencionado como objetivo"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='No se confirmó interrupción, acceso, alteración, exposición de datos, sistemas, personas, costo, duración o recuperación. El adjunto pertenece a un reclamo distinto de abril.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='auiyx7h1shYu4_2vVqrYG';

UPDATE incident_severity_assessments SET
	severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='No existe evidencia de que el supuesto evento ocurriera ni de impacto específico.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='auiyx7h1shYu4_2vVqrYG';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://x.com/_venarixES_/status/1821886998983921678',
	missing_evidence_items=$j$["reivindicación primaria de Anonymous", "dominio o activo INPC afectado", "declaración oficial del BCV", "telemetría, captura contemporánea o medición independiente", "método, duración y recuperación", "evidencia de acceso, alteración o datos"]$j$::jsonb,
	conflicting_evidence_items=$j$["El reclamo visible es del 9 de agosto, no del 8", "el único adjunto corresponde al caso GlorySec/BCV del 21 de abril", "El Estímulo no menciona INPC ni BCV"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió independientemente ambas fuentes.", "Root corrigió la limitación del owner: el embed oficial exacto sí renderizó cuenta, texto, fecha y adjunto; Show more abrió el texto completo y señaló que la cuenta está suspendida.", "El adjunto de 486x686 fue inspeccionado y sólo muestra la tarjeta VenariX del reclamo GlorySec/BCV de abril.", "La extracción completa existente de El Estímulo se reutilizó; no contiene INPC, BCV o Banco Central.", "Los casos BCV de abril, 13 de agosto y 17 de agosto son reclamos separados; no son duplicados de este reporte INPC del 9 de agosto.", "Candidato de eliminación: sí, porque no hay evidencia de un incidente más allá del reporte de tercero. Se conserva pendiente de aprobación explícita."]$j$::jsonb,
	review_recommendation='deletion_candidate_third_party_target_claim_only; retain pending explicit approval with no confirmed cyber incident',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='auiyx7h1shYu4_2vVqrYG';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='auiyx7h1shYu4_2vVqrYG')<>1
	THEN RAISE EXCEPTION 'Staged row 180 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='auiyx7h1shYu4_2vVqrYG' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='auiyx7h1shYu4_2vVqrYG') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='auiyx7h1shYu4_2vVqrYG') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='auiyx7h1shYu4_2vVqrYG') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='auiyx7h1shYu4_2vVqrYG') OR (record_id LIKE 'auiyx7h1shYu4_2vVqrYG:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 180 expected zero changed translations'; END IF;
END $$;

COMMIT;
