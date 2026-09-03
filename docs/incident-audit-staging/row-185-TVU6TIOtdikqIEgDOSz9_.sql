-- STAGED ONLY: Root-reconciled row 185 correction; not executed against production.
-- Verdict: retain a target-specific Cyber Hunters availability claim; DDoS, compromise and impact remain unverified.
-- Both stored sources, the exact X card and its original image were individually inspected.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='TVU6TIOtdikqIEgDOSz9_')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')<>1
	THEN RAISE EXCEPTION 'Staged row 185 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='TVU6TIOtdikqIEgDOSz9_'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')
		OR (record_id LIKE 'TVU6TIOtdikqIEgDOSz9_:%' AND record_type<>'incident_victim'))<>27
	THEN RAISE EXCEPTION 'Staged row 185 expected 27 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='TVU6TIOtdikqIEgDOSz9_'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='TVU6TIOtdikqIEgDOSz9_')
	OR (record_id LIKE 'TVU6TIOtdikqIEgDOSz9_:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='Cyber Hunters afirmó haber desactivado mppef.gob.ve (10 de agosto de 2024)',
	description='El 10 de agosto de 2024 a las 23:55 VET (11 de agosto, 03:55 UTC), la tarjeta oficial del estado enlazado bajo @YourAnonHunters mostró actualmente a la cuenta verificada @White_Hunters/Cyber Hunters afirmando que había desactivado mppef.gob.ve y comprometido su estructura. Su captura Check-Host muestra que casi todos los nodos recibían HTTP 404 desde la misma IP y uno agotó el tiempo: el servidor respondía, pero no se observó una página útil. Esto conserva una reivindicación específica y una observación controlada por el reclamante; no confirma DDoS, intrusión, duración, causalidad, acceso interno, datos expuestos ni daño material. El Estímulo documentó la campaña general, pero no nombró este ministerio.',
	updated_at=transaction_timestamp()
WHERE id='TVU6TIOtdikqIEgDOSz9_';

UPDATE incident_evidence_sources SET
	title='@White_Hunters afirmó haber desactivado mppef.gob.ve; captura muestra respuestas HTTP 404',
	publisher_name='Cyber Hunters / @White_Hunters', published_at=DATE '2024-08-10',
	published_at_raw='Exact datetime 2024-08-11T03:55:14Z; visible 11:55 PM 10 Aug 2024 VET',
	accessed_at=transaction_timestamp(), accessed_at_raw='Tarjeta oficial exacta renderizada en T3; cuenta, texto, fecha, imagen y post citado inspeccionados',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["la tarjeta exacta muestra a @White_Hunters afirmando haber desactivado mppef.gob.ve", "la imagen Check-Host nombra http://mppef.gob.ve:80 y muestra respuestas 404 desde 200.109.66.220 en casi todos los nodos y un timeout", "el servidor respondió HTTP 404; la imagen no demuestra DDoS, intrusión, estructura comprometida, duración o causalidad"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact official X embed 1822481878877663580 visibly rendered in T3; HTTP status alone was not accepted"},{"identity":"URL path says YourAnonHunters; rendered verified account is current @White_Hunters / Cyber Hunters"},{"media":"1149x788 PNG SHA-256 42ef122ad380eba925608734488bcdef43859f4d6eb4b28004903079258b3ad1"},{"media_content":"Check-Host for http://mppef.gob.ve:80; nearly all nodes HTTP 404 from 200.109.66.220; one connection timeout"},{"quoted_post":"broad @White_Hunters/Publimetro campaign card; no MPPEF evidence"}]$j$::jsonb,
	uncertainty_explanation='Fuente y captura controladas por el reclamante. Un 404 prueba que un servidor respondió sin el recurso solicitado, no DDoS, control del sistema ni causalidad.',
	relevance_explanation='Fuente primaria de la reivindicación específica y su captura; confianza baja para la realidad técnica del supuesto ataque.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='0VOn8wgy84kDTVOpip1kw';

UPDATE incident_evidence_sources SET
	title='El Estímulo documentó la campaña general sin mencionar mppef.gob.ve ni el ministerio', publisher_name='El Estímulo',
	published_at=DATE '2024-08-02', published_at_raw='Metadata 2024-08-02T05:29:18-04:00; modified 05:37:45-04:00',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página exacta y extracción Firecrawl autenticada existente de 8514 caracteres inspeccionadas; cero menciones de mppef, Economía/Finanzas o Comercio Exterior',
	source_category='media_report', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["el artículo reporta reclamos generales de Anonymous y Cyber Hunters contra 325 páginas", "nombra Conatel, Presidencia, Ministerio Público, Seniat, Asamblea Nacional, TSJ y CICPC", "no nombra mppef.gob.ve ni el Ministerio de Economía y Finanzas"]$j$::jsonb,
	traceability=$j$[{"inspection":"complete exact article and complete authenticated Firecrawl extraction inspected"},{"identity":"El Estímulo; 2024-08-02T05:29:18-04:00"},{"firecrawl":"reused authenticated HTTP 200 extraction; 8514 Markdown characters"},{"target_limit":"no MPPEF, ministry or domain occurrence"}]$j$::jsonb,
	uncertainty_explanation='La cobertura es ocho días anterior al reclamo y no corrobora este objetivo, fecha, método ni impacto.',
	relevance_explanation='Conservar sólo como contexto de la campaña; no contar como confirmación del supuesto evento.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='VVD70j4OJoB-hlMgjfHY0';

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-10', attacker_claimed_at=DATE '2024-08-10',
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-10',
	best_estimated_incident_date_confidence='high', updated_at=transaction_timestamp()
WHERE incident_id='TVU6TIOtdikqIEgDOSz9_';

UPDATE incident_chronology_events SET
	sequence=1, occurred_at=DATE '2024-08-10', event_date_raw='Exact X datetime 2024-08-11T03:55:14Z / 2024-08-10T23:55:14 VET', event_type='claim',
	description='@White_Hunters/Cyber Hunters afirmó haber desactivado mppef.gob.ve y adjuntó una captura Check-Host de respuestas 404 y un timeout. La publicación no prueba DDoS, intrusión, causalidad ni duración.',
	updated_at=transaction_timestamp()
WHERE id='kSD4lD2PCxO80bpOox48s';

UPDATE incident_attackers SET
	attacker_id='pcUsH_IKGdLyiovuK9clD', name='Cyber Hunters', aliases=$j$["@White_Hunters","historical URL path @YourAnonHunters","#CyberHuntersOp","#Anonymous (campaign association)"]$j$::jsonb,
	incident_role='claimed_actor', observed_summary='La tarjeta exacta muestra a @White_Hunters afirmando en primera persona que sus fuerzas desactivaron mppef.gob.ve. Esto autentica la atribución pública, no la identidad operativa ni la causalidad técnica.',
	observed_malware_type=NULL, observed_malware_family=NULL, observed_variant=NULL, attribution_confidence='low', attribution_basis='actor_claim', claim_source_id='0VOn8wgy84kDTVOpip1kw', updated_at=transaction_timestamp()
WHERE incident_id='TVU6TIOtdikqIEgDOSz9_' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='undetermined', subcategory='unverified_target_specific_availability_claim', is_primary=true, confidence_level='low',
	rationale='El post afirma haber desactivado el portal y la captura muestra respuestas 404, pero no existe medición independiente que confirme un ataque, una caída general o su causa.',
	source_id='0VOn8wgy84kDTVOpip1kw', updated_at=transaction_timestamp()
WHERE id='7786bd24-efa5-4999-8566-62a9ff3e4094';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='No se identificó volumen, protocolo, herramienta, vulnerabilidad, acceso o infraestructura. Respuestas HTTP 404 no demuestran attrition ni DDoS.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='de586d86-0357-4d25-870f-b5bd05c02bef';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["portal público mppef.gob.ve mencionado en el reclamo"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='La captura actor-controlada muestra respuestas HTTP 404 y un timeout, pero no confirma interrupción general, duración, recuperación, funciones ministeriales afectadas, acceso, datos, personas o costo.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL, service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='TVU6TIOtdikqIEgDOSz9_';

UPDATE incident_severity_assessments SET
	severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown', affected_scope='unknown',
	critical_service_impact='unknown', public_confidence_impact='limited',
	rationale='Sólo se verificó una reivindicación específica y una captura actor-controlada de respuestas 404; no se documentó impacto real.', confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='TVU6TIOtdikqIEgDOSz9_';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://x.com/YourAnonHunters/status/1822481878877663580',
	missing_evidence_items=$j$["declaración del MPPEF", "medición independiente contemporánea y línea base de mppef.gob.ve", "reporte permanente y datos crudos de Check-Host", "método, duración y recuperación", "evidencia de DDoS, acceso o modificación", "impacto en funciones, sistemas o datos", "atribución técnica independiente"]$j$::jsonb,
	conflicting_evidence_items=$j$["la URL conserva el handle YourAnonHunters, pero la tarjeta exacta se presenta actualmente como la cuenta verificada @White_Hunters", "la captura muestra principalmente HTTP 404, es decir, respuestas del servidor, no una caída de red", "El Estímulo no nombra MPPEF y es anterior al reclamo"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó este incidente; Root reconcilió independientemente el grafo, ambas fuentes, el post exacto y su imagen.", "Root superó la limitación del owner mediante la tarjeta oficial exacta de X y no aceptó curl o un código HTTP como prueba del post.", "La imagen original 1149x788 tiene SHA-256 42ef122ad380eba925608734488bcdef43859f4d6eb4b28004903079258b3ad1.", "La extracción existente de El Estímulo fue revisada completa: HTTP 200, 8514 caracteres; no contiene el objetivo.", "El portal oficial actual carga como MPPEF / Ministerio del Poder Popular de Economía y Finanzas; esto confirma la relación dominio-entidad, no el evento histórico.", "No existe otra fila para el mismo dominio, víctima o estado exacto entre 360 registros.", "No se propone eliminación automática; bajo una política de incidentes confirmados sería candidato, pero permanece como reclamo específico pendiente de aprobación explícita."]$j$::jsonb,
	review_recommendation='retain_target_specific_cyber_hunters_claim; deletion_candidate_if_verified_incidents_only; DDoS, compromise and impact unconfirmed',
	verified_at=transaction_timestamp(), verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal', updated_at=transaction_timestamp()
WHERE incident_id='TVU6TIOtdikqIEgDOSz9_';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_attackers WHERE incident_id='TVU6TIOtdikqIEgDOSz9_' AND attacker_id='pcUsH_IKGdLyiovuK9clD')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='TVU6TIOtdikqIEgDOSz9_' AND attacker_id='Y6U2rKAq9xx95wyOVClM8')<>0
	THEN RAISE EXCEPTION 'Staged row 185 attacker postcondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='TVU6TIOtdikqIEgDOSz9_' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='TVU6TIOtdikqIEgDOSz9_') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='TVU6TIOtdikqIEgDOSz9_') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='TVU6TIOtdikqIEgDOSz9_') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='TVU6TIOtdikqIEgDOSz9_') OR (record_id LIKE 'TVU6TIOtdikqIEgDOSz9_:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 185 expected zero changed translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.incident_id='TVU6TIOtdikqIEgDOSz9_' AND c.source_id IS NOT NULL AND e.id IS NULL)
	THEN RAISE EXCEPTION 'Staged row 185 dangling classification source'; END IF;
END $$;

COMMIT;
