-- STAGED ONLY: Root-reconciled row 186 correction; not executed against production.
-- Verdict: retain a target-specific Cyber Hunters availability claim; the visible 403 does not prove DDoS, compromise or impact.
-- The sole stored source, exact X card, quoted card and original image were individually inspected.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='WZYm6RNXHoKdCgg3r-V9r')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')<>1
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')<>1
	THEN RAISE EXCEPTION 'Staged row 186 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='WZYm6RNXHoKdCgg3r-V9r'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')
		OR (record_id LIKE 'WZYm6RNXHoKdCgg3r-V9r:%' AND record_type<>'incident_victim'))<>23
	THEN RAISE EXCEPTION 'Staged row 186 expected 23 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='WZYm6RNXHoKdCgg3r-V9r'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r')
	OR (record_id LIKE 'WZYm6RNXHoKdCgg3r-V9r:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='Cyber Hunters afirmó haber desactivado austria.gob.ve, sitio de la Embajada de Venezuela en Austria',
	description='El 10 de agosto de 2024 a las 20:39 VET (11 de agosto, 00:39 UTC), @White_Hunters/Cyber Hunters afirmó que había desactivado austria.gob.ve y comprometido su estructura. La imagen original muestra el dominio de la Embajada de Venezuela en Austria sirviendo una página «Server Error 403 Forbidden / You do not have permission»; el panel de red visible registra una solicitud GET con estado 301. La publicación conserva una reivindicación específica y una observación controlada por el reclamante, pero no confirma DDoS, intrusión, indisponibilidad general, duración, acceso interno, exposición de datos ni causalidad. No se halló confirmación oficial o telemetría independiente específica.',
	updated_at=transaction_timestamp()
WHERE id='WZYm6RNXHoKdCgg3r-V9r';

UPDATE incident_evidence_sources SET
	title='@White_Hunters afirmó haber desactivado austria.gob.ve; captura muestra un 403 Forbidden',
	publisher_name='Cyber Hunters / @White_Hunters', published_at=DATE '2024-08-10',
	published_at_raw='Exact datetime 2024-08-11T00:39:21Z; visible 8:39 PM 10 Aug 2024 VET',
	accessed_at=transaction_timestamp(), accessed_at_raw='Tarjeta oficial exacta renderizada en T3; cuenta, texto, fecha, imagen y post citado inspeccionados',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["@White_Hunters publicó que austria.gob.ve había sido desactivado por sus fuerzas", "la imagen original muestra https://www.austria.gob.ve y una página Server Error 403 Forbidden", "el panel de red visible muestra GET y estado 301", "la fuente no demuestra DDoS, intrusión, estructura comprometida, indisponibilidad general, duración o causalidad"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact official X embed 1822432580689670299 visibly rendered in T3; HTTP status alone was not accepted"},{"identity":"verified @White_Hunters / ASTRA / Cyber Hunters; 2024-08-11T00:39:21Z"},{"media":"1828x612 PNG SHA-256 210678eb4a0ab728fad3a155f361cf94283fc5955a22608c30b1accc6ed26cbe"},{"media_content":"browser URL https://www.austria.gob.ve; visible 403 Forbidden page; developer-tools network row shows GET status 301"},{"quoted_post":"@eduardomenoni broad Anonymous campaign statement; no embassy target evidence"}]$j$::jsonb,
	uncertainty_explanation='Un 403 puede deberse a control de acceso, WAF o configuración y la captura fue producida por el reclamante. No establece una caída, DDoS, compromiso ni causalidad.',
	relevance_explanation='Única fuente específica: sólida para probar la existencia/texto del reclamo y débil para demostrar el supuesto incidente.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='kPTeZtNp0RuJi8KU20CLN';

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-10', attacker_claimed_at=DATE '2024-08-10',
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-10',
	best_estimated_incident_date_confidence='high', updated_at=transaction_timestamp()
WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r';

UPDATE incident_chronology_events SET
	sequence=1, occurred_at=DATE '2024-08-10', event_date_raw='Exact X datetime 2024-08-11T00:39:21Z / 2024-08-10T20:39:21 VET', event_type='claim',
	description='@White_Hunters/Cyber Hunters afirmó haber desactivado austria.gob.ve y adjuntó una captura del dominio sirviendo un error 403. La publicación no prueba DDoS, intrusión, causalidad ni duración.',
	updated_at=transaction_timestamp()
WHERE id='ehVe3ou2qOvMebyI5dfVM';

UPDATE incident_attackers SET
	attacker_id='pcUsH_IKGdLyiovuK9clD', name='Cyber Hunters', aliases=$j$["@White_Hunters","ASTRA","#CyberHuntersOp","#Anonymous (campaign association)"]$j$::jsonb,
	incident_role='claimed_actor', observed_summary='La cuenta verificada @White_Hunters publicó en primera persona que sus fuerzas desactivaron austria.gob.ve. Esto autentica la atribución pública, no la identidad operativa o causalidad técnica.',
	observed_malware_type=NULL, observed_malware_family=NULL, observed_variant=NULL, attribution_confidence='low', attribution_basis='actor_claim', claim_source_id='kPTeZtNp0RuJi8KU20CLN', updated_at=transaction_timestamp()
WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='undetermined', subcategory='unverified_target_specific_availability_claim', is_primary=true, confidence_level='low',
	rationale='El post afirma haber desactivado el portal y muestra una página 403 actor-controlada, pero no existe medición independiente que confirme una caída, DDoS, intrusión o causa.',
	source_id='kPTeZtNp0RuJi8KU20CLN', updated_at=transaction_timestamp()
WHERE id='72553108-1a45-4f51-8893-a73cc0372d81';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='No se identificó volumen, protocolo, herramienta, vulnerabilidad, acceso o infraestructura. Una página 403 no demuestra attrition ni DDoS.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='33e66ae5-0609-4212-a4f5-9c0f4c744b8f';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["portal público austria.gob.ve mencionado en el reclamo"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='La captura actor-controlada muestra una página 403, pero no confirma indisponibilidad general, duración, recuperación, funciones consulares afectadas, acceso, datos, personas o costo.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL, service_availability_impacted=NULL,
	updated_at=transaction_timestamp()
WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r';

UPDATE incident_severity_assessments SET
	severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown', affected_scope='unknown',
	critical_service_impact='unknown', public_confidence_impact='limited',
	rationale='Sólo se verificó una reivindicación específica y una captura actor-controlada de un 403; no se documentó impacto real.', confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://x.com/White_Hunters/status/1822432580689670299',
	missing_evidence_items=$j$["declaración de la embajada o del MPPRE", "medición independiente contemporánea y línea base de austria.gob.ve", "método, duración y recuperación", "evidencia de DDoS, acceso o modificación", "impacto en funciones consulares o sistemas internos", "atribución técnica independiente"]$j$::jsonb,
	conflicting_evidence_items=$j$["la imagen muestra una página 403, que no equivale a una caída general", "el panel de red visible registra una solicitud GET con estado 301", "el post citado de @eduardomenoni es contexto político general y no nombra la embajada"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó este incidente; Root reconcilió independientemente el grafo, la fuente, el post exacto, su post citado y la imagen.", "La tarjeta oficial exacta renderizó cuenta, texto y fecha; HTTP/curl no se aceptó como prueba.", "La imagen original 1828x612 tiene SHA-256 210678eb4a0ab728fad3a155f361cf94283fc5955a22608c30b1accc6ed26cbe.", "El sitio oficial actual carga con el título Embajada de la República Bolivariana de Venezuela en Austria; esto confirma la relación dominio-entidad, no el evento histórico.", "El Estímulo, Check Point y Efecto Cocuyo sólo aportan contexto general y no nombran este objetivo.", "No existe otra fila para el mismo dominio, víctima o estado exacto entre 360 registros.", "No se propone eliminación automática; bajo una política de incidentes confirmados sería candidato, pero permanece como reclamo específico pendiente de aprobación explícita."]$j$::jsonb,
	review_recommendation='retain_target_specific_cyber_hunters_claim; deletion_candidate_if_verified_incidents_only; DDoS, compromise and impact unconfirmed',
	verified_at=transaction_timestamp(), verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal', updated_at=transaction_timestamp()
WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_attackers WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r' AND attacker_id='pcUsH_IKGdLyiovuK9clD')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r' AND attacker_id='Y6U2rKAq9xx95wyOVClM8')<>0
	THEN RAISE EXCEPTION 'Staged row 186 attacker postcondition'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='WZYm6RNXHoKdCgg3r-V9r' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='WZYm6RNXHoKdCgg3r-V9r') OR (record_id LIKE 'WZYm6RNXHoKdCgg3r-V9r:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 186 expected zero changed translations'; END IF;
	IF EXISTS (SELECT 1 FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id AND e.incident_id=c.incident_id WHERE c.incident_id='WZYm6RNXHoKdCgg3r-V9r' AND c.source_id IS NOT NULL AND e.id IS NULL)
	THEN RAISE EXCEPTION 'Staged row 186 dangling classification source'; END IF;
END $$;

COMMIT;
