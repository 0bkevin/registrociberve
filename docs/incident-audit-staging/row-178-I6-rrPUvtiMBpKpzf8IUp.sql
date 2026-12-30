-- STAGED ONLY: Root-reconciled row 178 correction; not executed against production.
-- Verdict: deletion candidate under a verified-incident policy; retain only as a SAIME target-list claim pending approval.
-- Both stored sources and the exact embedded X post were individually inspected.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='I6-rrPUvtiMBpKpzf8IUp')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>1
	THEN RAISE EXCEPTION 'Staged row 178 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='I6-rrPUvtiMBpKpzf8IUp'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')
		OR (record_id LIKE 'I6-rrPUvtiMBpKpzf8IUp:%' AND record_type<>'incident_victim'))<>19
	THEN RAISE EXCEPTION 'Staged row 178 expected 19 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='I6-rrPUvtiMBpKpzf8IUp'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')
	OR (record_id LIKE 'I6-rrPUvtiMBpKpzf8IUp:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='SAIME apareció en una lista de objetivos de #OpVenezuela; impacto no confirmado',
	description='Efecto Cocuyo reportó el 7 de agosto de 2024 que SAIME figuraba entre objetivos mencionados por cuentas que se presentaban como Anonymous durante #OpVenezuela. En la comprobación citada, el portal de SAIME estaba funcional y el medio dijo desconocer si su operatividad había sido afectada antes. El estado X general incrustado no nombra SAIME, y el artículo de Check Point describe la campaña sin aportar prueba específica del objetivo. No se encontró acceso, caída, desfiguración, datos expuestos, vector técnico ni atribución verificable. Se conserva como reclamo de lista de objetivos y candidato de eliminación, nunca como incidente confirmado.',
	updated_at=transaction_timestamp()
WHERE id='I6-rrPUvtiMBpKpzf8IUp';

UPDATE incident_evidence_sources SET
	title='Efecto Cocuyo dijo que SAIME fue listado como objetivo, pero estaba funcional al comprobarlo',
	publisher_name='La Hora de Venezuela / Efecto Cocuyo', published_at=DATE '2024-08-07',
	published_at_raw='Visible local date 7 Aug 2024 20:31 VET; metadata 2024-08-08T00:31:07Z',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página completa y extracción Firecrawl existente de 11553 caracteres inspeccionadas; pasaje SAIME y estado X exacto incrustado renderizados en T3',
	source_category='media_report', evidence_purpose='contradiction', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["el artículo dice que SAIME apareció en una lista de objetivos de los hackers", "el medio encontró el portal SAIME funcional y dijo desconocer si había sido afectado anteriormente", "no documenta acceso, caída, desfiguración, datos, vector o reclamo SAIME exacto"]$j$::jsonb,
	traceability=$j$[{"inspection":"full exact article and SAIME paragraph inspected; prior authenticated 11553-character extraction reused"},{"identity":"La Hora de Venezuela / Efecto Cocuyo; 2024-08-08T00:31:07Z"},{"embedded_x":"official embed 1818821197213147366 visibly rendered a broad Anonymous TV campaign post and quoted Presidency claim; neither names SAIME"},{"quality":"independent editorial point check and secondary campaign reporting"}]$j$::jsonb,
	uncertainty_explanation='Un portal funcional en la comprobación posterior no excluye toda interrupción transitoria, pero no existe observación específica que confirme una.',
	relevance_explanation='Fuente principal para la inclusión de SAIME en la lista y, a la vez, contradicción directa de una caída confirmada.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='ScIF4JjjP3U2AbeFU8zwq';

UPDATE incident_evidence_sources SET
	title='Check Point describió #OpVenezuela sin identificar una prueba específica de SAIME',
	publisher_name='Tomer Spungin / Check Point Research', published_at=DATE '2024-08-13',
	published_at_raw='Article metadata 2024-08-13T14:34:18Z',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página exacta intentada; extracción Firecrawl autenticada completa de 8507 caracteres y sus pasajes/figuras revisados en esta auditoría; SAIME no aparece en el texto verificable',
	source_category='security_research', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["el artículo documenta la campaña general #OpVenezuela y reclamos sobre decenas de sitios gubernamentales", "el texto recuperable no nombra SAIME ni aporta evidencia técnica o impacto específico de SAIME"]$j$::jsonb,
	traceability=$j$[{"inspection":"full 8507-character article extraction and campaign figures reviewed"},{"identity":"Tomer Spungin / Check Point Research; 2024-08-13T14:34:18Z"},{"target_limit":"no SAIME target-specific passage or artifact found"},{"lineage":"campaign-level threat research reporting hacktivist claims"}]$j$::jsonb,
	uncertainty_explanation='La ausencia de SAIME en el texto comprobable impide usar esta fuente para validar el registro objetivo.',
	relevance_explanation='Conservar sólo como contexto general de campaña; no es corroboración del supuesto incidente SAIME.',
	archived_url=NULL, language='en', updated_at=transaction_timestamp()
WHERE id='PBd4XJmiv1pvUHaK3YY0r';

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-07', attacker_claimed_at=NULL,
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-07',
	best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp';

UPDATE incident_chronology_events SET
	sequence=1, occurred_at=DATE '2024-08-07', event_date_raw='Efecto Cocuyo visible local publication date; metadata 2024-08-08T00:31:07Z',
	event_type='publication',
	description='Efecto Cocuyo informó que SAIME figuraba en una lista de objetivos, pero encontró el portal funcional y no pudo determinar si había sido afectado antes. No publicó un reclamo SAIME exacto ni evidencia técnica.',
	updated_at=transaction_timestamp()
WHERE id='pG5-CnLB1Y4Z7ttUMou9L';

UPDATE incident_attackers SET
	aliases=$j$["cuentas que se presentaban como Anonymous","@YourAnonTV","@White_Hunters"]$j$::jsonb,
	incident_role='suspected_actor',
	observed_summary='Efecto Cocuyo atribuyó la lista de objetivos a cuentas que se presentaban como Anonymous. El estado general incrustado no nombra SAIME y no se autenticó pertenencia, reclamo específico o ejecución.',
	attribution_confidence='low', attribution_basis='media_report', claim_source_id='ScIF4JjjP3U2AbeFU8zwq', updated_at=transaction_timestamp()
WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='undetermined', subcategory='reported_campaign_target', is_primary=true, confidence_level='low',
	rationale='SAIME está documentado sólo como nombre en una lista de objetivos; el medio lo encontró funcional y no hay observación de acceso, alteración, disponibilidad o datos.',
	source_id='ScIF4JjjP3U2AbeFU8zwq', updated_at=transaction_timestamp()
WHERE id='883bb854-e90c-4b7a-a76d-3f0b3f67c4a4';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='No existe evidencia específica de SAIME que identifique método, tráfico, vulnerabilidad, acceso o mitigación.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='12bc3373-354f-46a8-a746-81e7558f5861';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["portal público SAIME mencionado como objetivo"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='No se confirmó disponibilidad, acceso, modificación, sistemas, datos, personas, costo o duración. El medio encontró el portal funcional; service_disrupted=false es el valor requerido para ausencia de confirmación, no prueba histórica de disponibilidad continua.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp';

UPDATE incident_severity_assessments SET
	severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='Sólo se verificó la inclusión en una lista de objetivos; ningún impacto específico de SAIME fue demostrado.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://efectococuyo.com/la-humanidad/que-sabemos-sobre-los-hackeos-a-sitios-web-del-gobierno-venezolano-por-anonymous',
	missing_evidence_items=$j$["reclamo exacto que nombre SAIME", "declaración oficial de SAIME o autoridad competente", "medición contemporánea del portal", "registros técnicos, vector, duración y recuperación", "evidencia de acceso, alteración o datos", "atribución autenticada"]$j$::jsonb,
	conflicting_evidence_items=$j$["Efecto Cocuyo encontró SAIME funcional y desconocía si había sido afectado antes", "El X general incrustado no nombra SAIME", "Check Point no contiene una prueba SAIME específica"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió independientemente las dos fuentes.", "Root corrigió la limitación del owner: el embed oficial exacto 1818821197213147366 sí renderizó cuenta, texto, fecha y cita en T3; no nombra SAIME.", "Efecto Cocuyo: página/pasaje completo y extracción autenticada existente inspeccionados; aporta lista y contradicción funcional.", "Check Point: extracción completa existente reutilizada; no aporta SAIME específico.", "Las filas SAIME de 2017 y 2026 son eventos distintos; no hay duplicado exacto.", "Candidato de eliminación: sí, porque no hay evidencia de un incidente SAIME más allá de una lista y la única comprobación lo encontró funcional. Se conserva sin borrar pendiente de aprobación explícita."]$j$::jsonb,
	review_recommendation='deletion_candidate_unverified_target_list_only; retain pending explicit approval with no confirmed incident or impact',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp')<>1
	THEN RAISE EXCEPTION 'Staged row 178 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id='I6-rrPUvtiMBpKpzf8IUp' OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp') OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp') OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp') OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='I6-rrPUvtiMBpKpzf8IUp') OR (record_id LIKE 'I6-rrPUvtiMBpKpzf8IUp:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 178 expected zero changed translations'; END IF;
END $$;

COMMIT;
