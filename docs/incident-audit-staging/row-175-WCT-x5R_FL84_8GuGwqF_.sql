-- STAGED ONLY: Root-reconciled row 175 correction; not executed against production.
-- Verdict: retain the GlorySec claim and directly visible channel alteration; prior PCV ownership and unauthorized access remain unverified.
-- All five stored sources and both direct video metadata records were individually inspected; no X/Twitter source is attached.

BEGIN;

DO $$ BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='WCT-x5R_FL84_8GuGwqF_')<>1
		OR (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>5
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>1
		OR (SELECT count(*) FROM incident_attackers WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>1
		OR (SELECT count(*) FROM incident_victims WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>1
		OR (SELECT count(*) FROM incident_classifications WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>1
		OR (SELECT count(*) FROM incident_vectors WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>1
		OR (SELECT count(*) FROM incident_impacts WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>1
		OR (SELECT count(*) FROM incident_severity_assessments WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>1
		OR (SELECT count(*) FROM incident_verifications WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>1
	THEN RAISE EXCEPTION 'Staged row 175 graph precondition'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='WCT-x5R_FL84_8GuGwqF_'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
		OR (record_id LIKE 'WCT-x5R_FL84_8GuGwqF_:%' AND record_type<>'incident_victim'))<>33
	THEN RAISE EXCEPTION 'Staged row 175 expected 33 changed incident-local translations'; END IF;
END $$;

DELETE FROM record_translations
WHERE record_id='WCT-x5R_FL84_8GuGwqF_'
	OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
	OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
	OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
	OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
	OR (record_id LIKE 'WCT-x5R_FL84_8GuGwqF_:%' AND record_type<>'incident_victim');

UPDATE incidents SET
	title='GlorySec afirmó haber tomado el canal de Dailymotion Tribuna_Popular asociado al PCV',
	description='El 5 de agosto de 2024, GlorySec afirmó haber tomado el canal de Dailymotion @Tribuna_Popular y amenazó con filtrar datos de miembros del Partido Comunista de Venezuela. El canal sigue visible como «Tomado por GlorySec», con una descripción anticomunista y material del grupo; la API oficial fecha dos videos enlazados ese mismo día. Check Point documentó el reclamo. El estado público es compatible con una alteración, pero no prueba por sí solo que el PCV controlara antes la cuenta, que el acceso fuera no autorizado, el método usado, la identidad del operador ni acceso o extracción de datos. No se encontró confirmación pública del PCV.',
	updated_at=transaction_timestamp()
WHERE id='WCT-x5R_FL84_8GuGwqF_';

UPDATE incident_evidence_sources SET
	title='Canal @Tribuna_Popular visible con el nombre «Tomado por GlorySec»', publisher_name='Dailymotion / @Tribuna_Popular',
	published_at=NULL, published_at_raw='Canal mutable sin fecha de publicación; videos visibles fechados por API el 2024-08-05',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página de usuario exacta renderizada en T3; nombre, handle, descripción, enlace Telegram y tres videos visibles inspeccionados',
	source_category='threat_actor_claim', evidence_purpose='primary', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["el canal actual @Tribuna_Popular se muestra como Tomado por GlorySec", "la descripción visible contiene un mensaje anticomunista y enlaza t.me/GlorySec", "la página actual no demuestra propiedad previa del PCV, acceso no autorizado, método ni datos"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact Dailymotion user page visibly rendered in T3"},{"visible_state":"Tomado por GlorySec / @Tribuna_Popular; anti-communist bio; GlorySec Telegram link; three videos"},{"quality":"mutable primary platform artifact for current state"},{"archive":"no usable pre-takeover account snapshot recovered"}]$j$::jsonb,
	uncertainty_explanation='El nombre Tribuna_Popular coincide con la publicación del PCV, pero no se recuperó una prueba de propiedad histórica ni registros de acceso.',
	relevance_explanation='Fuente principal para el estado público actual; respalda alteración aparente y procedencia del reclamo, no una intrusión confirmada.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='6zQ8Op4NYc8eiyp4Oik00';

UPDATE incident_evidence_sources SET
	title='Video GlorySec x93kak4 publicado en el canal @Tribuna_Popular', publisher_name='Dailymotion / Tomado por GlorySec',
	published_at=DATE '2024-08-05', published_at_raw='Dailymotion API created_time 1722888944 = 2024-08-05T20:15:44Z; modified 20:15:56Z',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página/player exactos y metadatos de la API oficial inspeccionados; video de 150 segundos con contenido sobre Rusia/medios, sin referencia visible al PCV',
	source_category='threat_actor_claim', evidence_purpose='context', confidence_level='low', news_scope='international',
	supported_claims=$j$["la API oficial identifica el video x93kak4 como GlorySec, propietario Tomado por GlorySec/@Tribuna_Popular, creado el 5 de agosto", "el video no demuestra propiedad previa del PCV, acceso no autorizado ni datos"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact player/page and official Dailymotion API metadata independently inspected"},{"metadata":"created 2024-08-05T20:15:44Z; duration 150 seconds; owner x1zi8y / Tribuna_Popular"},{"content":"Russia/media-related material; no visible PCV claim"},{"verdict":"actor-media context, not target-specific technical evidence"}]$j$::jsonb,
	uncertainty_explanation='La publicación en el canal alterado no prueba quién lo controlaba antes ni cómo cambió el control.',
	relevance_explanation='Conservar sólo como contexto de actividad de GlorySec en el canal; no como evidencia directa de una toma del PCV.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='ROEetn2KvR7E-4FX2tWnJ';

UPDATE incident_evidence_sources SET
	title='Video GlorySec x93kc1g publicado en el canal @Tribuna_Popular', publisher_name='Dailymotion / Tomado por GlorySec',
	published_at=DATE '2024-08-05', published_at_raw='Dailymotion API created_time 1722890808 = 2024-08-05T20:46:48Z; modified 20:47:16Z',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página/player exactos y metadatos de la API oficial inspeccionados; video de 241 segundos con imágenes venezolanas y marca GlorySec, sin prueba de propiedad o acceso',
	source_category='threat_actor_claim', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["la API oficial identifica el video x93kc1g como GlorySec, propietario Tomado por GlorySec/@Tribuna_Popular, creado el 5 de agosto", "el video contiene contexto venezolano/GlorySec pero no demuestra propiedad previa del PCV o acceso no autorizado"]$j$::jsonb,
	traceability=$j$[{"inspection":"exact player/page and official Dailymotion API metadata independently inspected"},{"metadata":"created 2024-08-05T20:46:48Z; duration 241 seconds; owner x1zi8y / Tribuna_Popular"},{"content":"Venezuelan political footage with GlorySec branding; no account-access proof"},{"verdict":"actor-media context, not target-specific technical validation"}]$j$::jsonb,
	uncertainty_explanation='El contenido y los metadatos prueban publicación bajo la marca actual, no el control histórico, la autorización o el vector.',
	relevance_explanation='Conservar como contexto contemporáneo de la actividad del reclamante; no como prueba independiente de toma del PCV.',
	archived_url=NULL, language='es', updated_at=transaction_timestamp()
WHERE id='3oaqNviMpWFf1LPATlWid';

UPDATE incident_evidence_sources SET
	title='Check Point documentó el reclamo de GlorySec sobre cuentas relacionadas con el PCV', publisher_name='Tomer Spungin / Check Point Research',
	published_at=DATE '2024-08-13', published_at_raw='Article metadata 2024-08-13T14:34:18Z',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página exacta abierta; extracción Firecrawl autenticada, cache hit, 8507 caracteres y pasaje PCV/Figura 5 inspeccionados; un crédito registrado',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', news_scope='Venezuela',
	supported_claims=$j$["Check Point dice que GlorySec alegó hackear cuentas relacionadas con el Partido Comunista Venezolano", "el artículo documenta una amenaza de filtrar datos de miembros", "la Figura 5 se describe como un reclamo de GlorySec y no aporta validación forense o respuesta del PCV"]$j$::jsonb,
	traceability=$j$[{"inspection":"full article and target passage inspected through authenticated Firecrawl"},{"identity":"Tomer Spungin / Check Point Research; 2024-08-13T14:34:18Z"},{"firecrawl":"cache hit; 8507 markdown characters; creditsUsed 1 under the API response"},{"quality":"strong secondary security publisher reporting actor-authored material, not independent technical proof"}]$j$::jsonb,
	uncertainty_explanation='Check Point valida que el reclamo fue publicado, no la propiedad previa de la cuenta, el acceso, el actor técnico o una fuga.',
	relevance_explanation='Mejor fuente secundaria para el reclamo específico y la amenaza de filtración; no elevar a confirmación de intrusión.',
	archived_url=NULL, language='en', updated_at=transaction_timestamp()
WHERE id='Umkryi_ntEVe4fKMMPEj3';

UPDATE incident_evidence_sources SET
	title='Security Leaders reprodujo el reclamo sobre GlorySec y el PCV', publisher_name='Redação / Security Leaders',
	published_at=DATE '2024-08-15', published_at_raw='Article metadata 2024-08-15T15:00:08Z',
	accessed_at=transaction_timestamp(), accessed_at_raw='Página intentada en navegador; extracción Firecrawl autenticada completa de 12506 caracteres inspeccionada, cache miss, un crédito',
	source_category='media_report', evidence_purpose='context', confidence_level='low', news_scope='Venezuela',
	supported_claims=$j$["el artículo portugués reproduce que GlorySec alegó hackear cuentas relacionadas con el PCV y amenazó con filtrar datos", "es una reproducción derivada de la narrativa de Check Point y no añade evidencia técnica independiente"]$j$::jsonb,
	traceability=$j$[{"inspection":"full 12506-character Portuguese article extraction inspected"},{"identity":"Redação / Security Leaders; 2024-08-15T15:00:08Z"},{"firecrawl":"authenticated cache miss; creditsUsed 1"},{"lineage":"near-derivative of Check Point; generic article media"}]$j$::jsonb,
	uncertainty_explanation='La publicación no aporta evidencia propia, confirmación del PCV, historial de cuenta, registros ni datos verificables.',
	relevance_explanation='Retener como reproducción contextual y no contar como corroboración independiente.',
	archived_url=NULL, language='pt', updated_at=transaction_timestamp()
WHERE id='tlJ1nyWdlsj6V-f8jwoTm';

UPDATE incident_date_summaries SET
	probable_start_date=NULL, publicly_reported_at=DATE '2024-08-05', attacker_claimed_at=DATE '2024-08-05',
	official_statement_date=NULL, primary_timeline_date=DATE '2024-08-05',
	best_estimated_incident_date_confidence='medium', updated_at=transaction_timestamp()
WHERE incident_id='WCT-x5R_FL84_8GuGwqF_';

UPDATE incident_chronology_events SET
	sequence=1, occurred_at=DATE '2024-08-05',
	event_date_raw='Two linked Dailymotion API creation timestamps: 2024-08-05T20:15:44Z and 20:46:48Z; actor-claim date reported by Check Point',
	event_type='claim',
	description='GlorySec afirmó haber tomado el canal @Tribuna_Popular asociado al PCV y publicó material bajo su marca. Los metadatos confirman las publicaciones y el canal alterado sigue visible; no confirman propiedad previa, acceso no autorizado o datos.',
	updated_at=transaction_timestamp()
WHERE id='RgabRKI0lPSmDsrDUut3x';

UPDATE incident_attackers SET
	aliases='[]'::jsonb, incident_role='claimed_actor',
	observed_summary='GlorySec publicó el reclamo y su marca aparece actualmente en @Tribuna_Popular. Esto respalda la procedencia de la afirmación y el estado público, pero no autentica al operador, el control previo del PCV, la autorización, el método ni acceso a datos.',
	attribution_confidence='medium', attribution_basis='actor_claim', claim_source_id='6zQ8Op4NYc8eiyp4Oik00', updated_at=transaction_timestamp()
WHERE incident_id='WCT-x5R_FL84_8GuGwqF_' AND attacker_id='Z1i8aqpXvu2pFhslmjy6h';

UPDATE incident_classifications SET
	category='information_content_security', subcategory='alleged_unauthorised_modification_of_information', is_primary=true, confidence_level='medium',
	rationale='La página actual demuestra cambio de nombre, descripción y contenido bajo la marca GlorySec; la propiedad previa del PCV y el carácter no autorizado sólo están alegados.',
	source_id='6zQ8Op4NYc8eiyp4Oik00', updated_at=transaction_timestamp()
WHERE id='3a74756c-fe3d-4a1b-b188-f40b43db4fd4';

UPDATE incident_vectors SET
	vector='unknown', vector_detail='Dailymotion identifica la superficie afectada, no el método de acceso inicial. No hay registros, credenciales, vulnerabilidad, ingeniería social o técnica de sesión documentados.',
	is_primary=true, confidence_level='unknown', source_id=NULL, updated_at=transaction_timestamp()
WHERE id='6e2e404d-12ae-4378-8e62-5cbc563c6364';

UPDATE incident_impacts SET
	exfiltration_claimed=true, exfiltration_confirmed=false, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types=$j$["canal de Dailymotion @Tribuna_Popular"]$j$::jsonb,
	exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb, exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='La alteración pública actual del canal es visible y GlorySec amenazó con filtrar datos, pero no se confirmó propiedad previa del PCV, acceso no autorizado, acceso interno, extracción, datos publicados, personas afectadas, duración o recuperación.',
	service_disrupted=false, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL,
	cve_ids='[]'::jsonb, confidentiality_impacted=NULL, integrity_impacted=true, availability_impacted=NULL,
	data_impacted=NULL, people_impacted=NULL, systems_impacted=true, money_impacted=NULL,
	service_availability_impacted=NULL, updated_at=transaction_timestamp()
WHERE incident_id='WCT-x5R_FL84_8GuGwqF_';

UPDATE incident_severity_assessments SET
	severity_level='low', functional_impact='minimal', information_impact='integrity_loss', recoverability='unknown',
	affected_scope='single_system', critical_service_impact='none', public_confidence_impact='limited',
	rationale='El cambio público de un canal de terceros es visible, pero su propiedad histórica, autorización y recuperación no están demostradas; no hay fuga, sistema interno, servicio crítico o pérdida financiera confirmados.',
	confidence_level='medium', updated_at=transaction_timestamp()
WHERE incident_id='WCT-x5R_FL84_8GuGwqF_';

UPDATE incident_verifications SET
	has_official_statement=false, strongest_source_url='https://dailymotion.com/Tribuna_Popular',
	missing_evidence_items=$j$["confirmación pública del PCV", "captura o registro que demuestre propiedad previa del canal", "historial o registros de acceso de Dailymotion", "método de acceso y autorización", "copia verificable de datos o prueba de extracción", "duración, recuperación e identidad autenticada del operador"]$j$::jsonb,
	conflicting_evidence_items=$j$["El canal actual y los videos prueban el estado/marca GlorySec, pero no la titularidad previa del PCV", "La etiqueta relativa «2 years ago» concuerda con los timestamps exactos de la API de agosto de 2024 y no es un conflicto", "Security Leaders deriva de Check Point y no constituye corroboración independiente"]$j$::jsonb,
	analyst_notes=$j$["Un único owner gpt-5.6-luna/xhigh/Fast revisó sólo esta fila; Root reconcilió independientemente las cinco fuentes.", "Root renderizó el canal exacto en T3 y verificó nombre, handle, descripción, Telegram y tres videos visibles.", "Root consultó la API oficial: x93kak4 creado 2024-08-05T20:15:44Z, 150 s; x93kc1g creado 20:46:48Z, 241 s; ambos pertenecen a x1zi8y/Tribuna_Popular.", "Check Point se extrajo con la nueva clave Firecrawl: cache hit, 8507 caracteres, un crédito; el pasaje PCV y Figura 5 documentan un reclamo, no validación forense.", "Security Leaders se extrajo con la nueva clave Firecrawl: cache miss, 12506 caracteres, un crédito; es una reproducción derivada.", "No hay fuentes X/Twitter adjuntas a esta fila.", "No existe otra fila PCV ni los mismos enlaces Dailymotion; las filas GlorySec/PSUV y de campaña agregada son distintas.", "No se propone eliminar el incidente ni fuentes; las piezas derivadas o tangenciales se conservan con propósito/contexto y confianza reducidos."]$j$::jsonb,
	review_recommendation='retain_visible_channel_alteration_and_actor_claim; prior PCV ownership, unauthorized access and data exposure unconfirmed; no deletion',
	verified_at=transaction_timestamp(),
	verified_by='GPT-5.6-Sol Root orchestrator after independent reconciliation of one Luna/xhigh/Fast incident-owner proposal',
	updated_at=transaction_timestamp()
WHERE incident_id='WCT-x5R_FL84_8GuGwqF_';

DO $$ BEGIN
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>5
		OR (SELECT count(*) FROM incident_chronology_events WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')<>1
	THEN RAISE EXCEPTION 'Staged row 175 postcondition counts'; END IF;
	IF (SELECT count(*) FROM record_translations
		WHERE record_id='WCT-x5R_FL84_8GuGwqF_'
		OR record_id IN (SELECT id FROM incident_evidence_sources WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
		OR record_id IN (SELECT id FROM incident_chronology_events WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
		OR record_id IN (SELECT id FROM incident_classifications WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
		OR record_id IN (SELECT id FROM incident_vectors WHERE incident_id='WCT-x5R_FL84_8GuGwqF_')
		OR (record_id LIKE 'WCT-x5R_FL84_8GuGwqF_:%' AND record_type<>'incident_victim'))<>0
	THEN RAISE EXCEPTION 'Staged row 175 expected zero changed translations'; END IF;
END $$;

COMMIT;
