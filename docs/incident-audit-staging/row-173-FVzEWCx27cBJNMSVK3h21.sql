-- STAGED ONLY: Root-reconciled row 173 correction; not executed against production.
-- Verdict: retain an unrecoverable target-specific claim and its contemporary secondary report.
-- Both stored sources were individually inspected; the exact official X embed visibly says Not found.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='FVzEWCx27cBJNMSVK3h21')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>1
	THEN RAISE EXCEPTION 'Staged row 173 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='FVzEWCx27cBJNMSVK3h21'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
		OR (record_id LIKE 'FVzEWCx27cBJNMSVK3h21:%' AND record_type<>'incident_victim'))<>18
	THEN RAISE EXCEPTION 'Staged row 173 expected 18 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='FVzEWCx27cBJNMSVK3h21'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
	OR (record_id LIKE 'FVzEWCx27cBJNMSVK3h21:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='@AnonGTReloaded reclamó un supuesto ataque contra el sitio de la Contraloría General de Venezuela',
	description='El 5 de agosto de 2024, el registro conservó un enlace de @AnonGTReloaded asociado a un supuesto ataque contra cgr.gob.ve. El estado exacto ya no es recuperable: su tarjeta oficial muestra «Not found» y no se encontró una copia archivada con texto o medios. Mundo Libre Diario informó el 6 de agosto que Anonymous incluyó la Contraloría entre 45 sitios oficiales que afirmó haber derribado, pero no aportó medición específica, captura del objetivo, telemetría, duración ni confirmación oficial. Se conserva como reclamo de baja confianza, no como DDoS o interrupción confirmados.',
	updated_at=transaction_timestamp()
WHERE id='FVzEWCx27cBJNMSVK3h21';

UPDATE incident_evidence_sources SET
	title='Enlace de @AnonGTReloaded asociado al reclamo contra la Contraloría — estado no encontrado',
	publisher_name='@AnonGTReloaded / X', published_at=DATE '2024-08-05',
	published_at_raw='Fecha derivada del identificador del estado y de metadatos históricos del registro; no visible actualmente',
	accessed_at=transaction_timestamp(), accessed_at_raw='El estado exacto y su embed oficial se abrieron en el navegador T3; la tarjeta mostró Not found y no expuso cuenta, texto, fecha ni medios',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='low', news_scope='Venezuela',
	supported_claims='[]'::jsonb,
	traceability=$j$[{"inspection":"exact official X embed 1820544546054295685 visibly rendered Not found"},{"archive":"Wayback, syndication, oEmbed and public mirrors did not recover substantive post content"},{"identity":"handle is preserved by the permalink and registry metadata, not by currently visible post content"},{"browser":"real rendered browser used; HTTP status was not accepted as proof"}]$j$::jsonb,
	uncertainty_explanation='No se recuperaron el texto, la fecha visible, los medios ni una copia archivada. El enlace no prueba por sí mismo el objetivo, el método, una caída o la identidad del operador.',
	relevance_explanation='Conservar únicamente como puntero de procedencia del reclamo histórico; no contar como prueba sustantiva o corroboración.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='5gdmr-VimxcgerC2rfP5_';

UPDATE incident_evidence_sources SET
	title='Mundo Libre informó que Anonymous incluyó la Contraloría en una lista de 45 sitios supuestamente derribados',
	publisher_name='Redacción Mundo Libre / Mundo Libre Diario', published_at=DATE '2024-08-06',
	published_at_raw='Metadata visible y extracción: 2024-08-06T16:31:38Z',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página exacta abierta en navegador; texto completo y metadatos inspeccionados mediante extracción Firecrawl autenticada ya conservada; captura Wayback también intentada',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["el artículo dice que Anonymous afirmó derribar 45 sitios oficiales en 48 horas", "el artículo nombra la página de la Contraloría entre esos objetivos", "no aporta medición, captura del objetivo, método técnico, duración, daño ni confirmación oficial específicos de la Contraloría"]$j$::jsonb,
	traceability=$j$[{"inspection":"full 25220-character article extraction and target passage inspected"},{"identity":"Redacción Mundo Libre / Mundo Libre Diario; 2024-08-06T16:31:38Z"},{"quality":"contemporaneous secondary repetition of campaign claims, not independent technical validation"},{"media":"generic AFP/Getty Guy Fawkes campaign image is not target evidence"}]$j$::jsonb,
	uncertainty_explanation='El artículo documenta la circulación del reclamo, pero depende de las afirmaciones de la campaña y no demuestra una interrupción de cgr.gob.ve.',
	relevance_explanation='Retener como contexto secundario específico del objetivo; no tratar como corroboración independiente de DDoS, caída o impacto.',
	archived_url='http://web.archive.org/web/20241004072302/https://mldiario.com/hackers-libran-intensa-guerra-cibernetica-contra-el-regimen-de-maduro-hasta-que-caiga/', language='es', updated_at=transaction_timestamp()
WHERE id='tjZy2fg39YvgeeCBetwps';

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-06', attacker_claimed_at=DATE '2024-08-05',
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-05',
	best_estimated_incident_date_confidence='low', updated_at=transaction_timestamp()
WHERE incident_id='FVzEWCx27cBJNMSVK3h21';

UPDATE incident_chronology_events SET
	sequence=1, occurred_at=DATE '2024-08-05', event_date_raw='Fecha del permalink/metadatos históricos; contenido exacto actualmente no recuperable',
	event_type='claim',
	description='El registro conservó un enlace de @AnonGTReloaded asociado a un reclamo contra cgr.gob.ve. Mundo Libre Diario lo incluyó al día siguiente dentro de una lista de sitios supuestamente derribados; ninguna fuente demuestra DDoS o caída específicos.',
	updated_at=transaction_timestamp()
WHERE id='IK2Coicq21hqdbzhdkwFy';

UPDATE incident_attackers SET
	aliases=$j$["@AnonGTReloaded","Anonymous Guatemala"]$j$::jsonb,
	incident_role='claimed_actor',
	observed_summary='El permalink conservado se atribuye a @AnonGTReloaded y Mundo Libre repitió una afirmación de Anonymous. El contenido exacto no está disponible y no se autenticaron la identidad del operador, su representación de Anonymous, el método ni la ejecución.',
	attribution_confidence='low', attribution_basis='actor_claim', claim_source_id='5gdmr-VimxcgerC2rfP5_',
	updated_at=transaction_timestamp()
WHERE incident_id='FVzEWCx27cBJNMSVK3h21' AND attacker_id='Y6U2rKAq9xx95wyOVClM8';

UPDATE incident_classifications SET
	category='undetermined', subcategory='unconfirmed_actor_claim', is_primary=true, confidence_level='low',
	rationale='Sólo existe un permalink irrecuperable y una reproducción secundaria de una lista de objetivos; no hay evidencia específica que confirme disponibilidad, DDoS, intrusión o acceso a datos.',
	source_id='tjZy2fg39YvgeeCBetwps', updated_at=transaction_timestamp()
WHERE id='67c444b8-584c-4856-92db-05590f9692c6';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='Ninguna fuente recuperable aporta volumen, protocolo, botnet, registros, método de acceso o mitigación; DDoS permanece como alegación no verificable.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='d94c4748-e195-4cb9-8326-59cebbe7a6c9';

UPDATE incident_impacts SET
	exfiltration_claimed=false, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["sitio web público cgr.gob.ve"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='No se confirmó interrupción, duración, acceso interno, datos, personas, costo ni daño operativo. El valor requerido service_disrupted=false representa ausencia de confirmación, no disponibilidad probada.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=NULL, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=NULL, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='FVzEWCx27cBJNMSVK3h21';

UPDATE incident_severity_assessments SET
	severity_level='unknown', functional_impact='unknown', information_impact='unknown', recoverability='unknown',
	affected_scope='unknown', critical_service_impact='unknown', public_confidence_impact='unknown',
	rationale='La existencia de un reclamo se documentó de forma secundaria, pero ningún impacto específico del objetivo fue confirmado.',
	confidence_level='low', updated_at=transaction_timestamp()
WHERE incident_id='FVzEWCx27cBJNMSVK3h21';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://mldiario.com/hackers-libran-intensa-guerra-cibernetica-contra-el-regimen-de-maduro-hasta-que-caiga',
	missing_evidence_items=$j$["contenido y medios preservados del estado X exacto", "medición contemporánea de cgr.gob.ve", "telemetría del supuesto DDoS y su duración", "declaración oficial específica de la Contraloría", "evidencia de intrusión, datos o impacto", "identidad autenticada del reclamante"]$j$::jsonb,
	conflicting_evidence_items=$j$["La fuente X más directa muestra Not found y no expone contenido", "Mundo Libre repite una afirmación de campaña sin validación técnica específica del objetivo"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió independientemente las dos fuentes.", "X browser: el embed oficial exacto 1820544546054295685 mostró Not found; no se aceptó el estado HTTP como prueba.", "Mundo Libre: Root inspeccionó la página y la extracción Firecrawl autenticada existente de 25220 caracteres, que nombra la Contraloría pero no valida una caída.", "No existe otra fila CGR/cgr.gob.ve; el artículo compartido con Billetera Móvil es reutilización de una fuente de campaña, no duplicado.", "No se propone eliminar el incidente; se preserva como reclamo nominal de baja confianza."]$j$::jsonb,
	review_recommendation='retain_low_confidence_named_target_claim; DDoS, outage and impact unconfirmed; no deletion',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='FVzEWCx27cBJNMSVK3h21';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>2
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='FVzEWCx27cBJNMSVK3h21')<>1
	THEN RAISE EXCEPTION 'Staged row 173 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='FVzEWCx27cBJNMSVK3h21'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='FVzEWCx27cBJNMSVK3h21')
		OR (record_id LIKE 'FVzEWCx27cBJNMSVK3h21:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 173 expected zero changed translations'; END IF;
END $$;

COMMIT;
