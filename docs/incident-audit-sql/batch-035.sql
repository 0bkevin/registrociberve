\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
	IF (SELECT count(*) FROM incidents WHERE id='tbguardians-asamblea-nacional-2017-08-07') <> 1 THEN RAISE EXCEPTION 'batch-035 incident precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-asamblea-nacional-2017-08-07') <> 6 THEN RAISE EXCEPTION 'batch-035 evidence precondition failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-asamblea-nacional-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-035 chronology precondition failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-asamblea-nacional-2017-08-07', '5811311b-d525-47fa-b2de-23ca3d7c84d8', '238ead7a-dab7-40b9-b48c-9dc13cbfbfc3',
		'tbguardians-asamblea-nacional-2017-08-07-event-1', 'tbguardians-asamblea-nacional-2017-08-07-event-2', 'tbguardians-asamblea-nacional-2017-08-07-event-3',
		'tbguardians-asamblea-nacional-2017-08-07-source-1', 'tbguardians-asamblea-nacional-2017-08-07-source-2', 'tbguardians-asamblea-nacional-2017-08-07-source-3',
		'tbguardians-asamblea-nacional-2017-08-07-source-4', 'tbguardians-asamblea-nacional-2017-08-07-source-5', 'tbguardians-asamblea-nacional-2017-08-07-source-6'
	)) <> 81 THEN RAISE EXCEPTION 'batch-035 translation precondition failed'; END IF;
END $$;

UPDATE incident_evidence_sources
SET title='Hackean al menos 25 páginas webs y llaman a protestar', publisher_name='Redacción El Pitazo / EFE',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 7 de agosto de 2017',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna inspeccionó la página y raíz la abrió independientemente y renderizó sus tres estados incrustados',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='high', language='es',
	supported_claims='["incluye a la Asamblea Nacional en una lista de al menos 25 páginas consideradas víctimas", "reproduce la declaración oficial de @AsambleaVE de que su página había sido hackeada", "atribuye la campaña a The Binary Guardians", "no precisa por sí sola la modalidad o duración del impacto target-specific"]'::jsonb,
	traceability='["Reporte venezolano contemporáneo con información de EFE", "El estado exacto 894585636493066240 fue verificado por separado", "Los dos estados de @TBGuardians incrustados son de campaña y no nombran a la Asamblea"]'::jsonb,
	uncertainty_explanation='Sustenta el reporte target-specific y la declaración oficial, pero no conserva captura del portal, evidencia técnica o duración de una caída.',
	relevance_explanation='Corrobora la inclusión en campaña y enlaza la declaración oficial exacta de la víctima.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-asamblea-nacional-2017-08-07-source-1';

UPDATE incident_evidence_sources
SET title='Venezuela: hacktivistas en desobediencia civil electrónica realizan ataque masivo a portales web', publisher_name='IT Projects C.A.',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 07/08/2017',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: raíz abrió el artículo completo en navegador renderizado y verificó el dominio de la Asamblea en la lista; el propietario documentó la limitación de acceso de su runtime',
	source_category='security_research', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["describe la campaña general como defacement", "incluye http://www.asambleanacional.gob.ve en su lista parcial", "afirma recuperación de la mayoría de páginas por la tarde sin individualizar la Asamblea"]'::jsonb,
	traceability='["Fuente técnica/editorial secundaria contemporánea", "Lista target-specific sin captura del portal de la Asamblea", "La afirmación de que todos los objetivos eran .com.ve contradice la propia lista"]'::jsonb,
	uncertainty_explanation='La lista apoya la vinculación con la campaña, pero no prueba método, contenido exacto, duración o recuperación de este objetivo.',
	relevance_explanation='Corroboración de dominio y contexto de defacement general; no se usa como fuente oficial o forense.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-asamblea-nacional-2017-08-07-source-2';

UPDATE incident_evidence_sources
SET title='“Hackean” webs de poderes públicos en Venezuela y llaman a protestar', publisher_name='EFE / El Economista',
	published_at=DATE '2017-08-07', published_at_raw='Fecha y hora visibles: 7 de agosto de 2017, 13:56 HS; zona horaria no especificada',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el contenido completo',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='high', language='es',
	supported_claims='["dice que el mensaje político se veía al abrir los sitios del CNE, TSJ y Asamblea Nacional, entre otros", "señala que la Asamblea informó la vulneración de su sitio", "atribuye la campaña a The Binary Guardians", "la constatación colectiva de páginas hackeadas o no disponibles no ofrece duración individual"]'::jsonb,
	traceability='["Cable contemporáneo de EFE republicado por El Economista", "La declaración oficial exacta fue verificada por separado", "La observación de modalidad es target-specific para el mensaje, pero no aporta captura"]'::jsonb,
	uncertainty_explanation='Sostiene alteración visible reportada y declaración de la víctima, pero no revela método, duración o recuperación.',
	relevance_explanation='Fuente periodística fuerte para el impacto de contenido y la inclusión de Asamblea en el evento.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-asamblea-nacional-2017-08-07-source-3';

UPDATE incident_evidence_sources
SET title='Grupo de hackers tumban varias páginas web venezolanas públicas y privadas en protesta', publisher_name='Redacción Runrun.es / EFE',
	published_at=DATE '2017-08-07', published_at_raw='Fecha visible: 07/08/2017',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron el artículo; raíz renderizó los tres estados exactos incrustados',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='medium', language='es',
	supported_claims='["dice que el mensaje inicial aparecía en el sitio de la Asamblea Nacional, entre otros", "incrusta el estado de Fran Monroy que enumera Asamblea entre páginas caídas", "incrusta dos mensajes de campaña de The Binary Guardians", "no establece duración o causa técnica de la caída"]'::jsonb,
	traceability='["Reporte contemporáneo que declara información de EFE", "El estado exacto de Fran Monroy 894596214196404225 fue verificado por separado", "Los estados de actor 894602070535307264 y 894569499667685376 son de campaña"]'::jsonb,
	uncertainty_explanation='Aporta una observación target-specific de indisponibilidad a través de un periodista, pero no medición, duración ni diagnóstico causal.',
	relevance_explanation='Corrobora contenido alterado reportado y la indisponibilidad puntual de la Asamblea.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-asamblea-nacional-2017-08-07-source-4';

UPDATE incident_evidence_sources
SET title='“Our struggle is digital” – Hackers open up about attacks on Venezuelan government websites', publisher_name='Jason Murdock / IBTimes UK',
	published_at=DATE '2017-08-08', published_at_raw='Publicado 8 de agosto de 2017, 1:09 p. m. BST',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron el artículo y raíz renderizó el estado exacto incrustado',
	source_category='media_report', evidence_purpose='attribution', confidence_level='high', language='en',
	supported_claims='["incluye la legislatura entre aproximadamente 40 objetivos", "describe la modalidad general como defacements tradicionales", "presenta una entrevista con un supuesto representante de The Binary Guardians", "aclara que el grupo negó contacto directo con los grupos militares"]'::jsonb,
	traceability='["Reporte contemporáneo con entrevista de atribución no identificada", "El estado incrustado 894576248780935168 solo nombra gobiernoenlinea.gob.ve y no la Asamblea", "La modalidad se expresa a nivel de campaña"]'::jsonb,
	uncertainty_explanation='Corrobora inclusión y atribución pública de campaña, pero no aporta artefacto target-specific ni autentica independientemente al entrevistado.',
	relevance_explanation='Fuente principal de contexto de actor y campaña; no se usa sola para probar la modalidad de Asamblea.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-asamblea-nacional-2017-08-07-source-5';

UPDATE incident_evidence_sources
SET title='Hackeada página web de la Asamblea Nacional', publisher_name='Redacción Versión Final',
	published_at=DATE '2017-08-07', published_at_raw='Publicado 07/08/2017 a la 1:15 p. m.; zona horaria no especificada',
	accessed_at=transaction_timestamp(), accessed_at_raw='2026-08-31 UTC: propietario Luna y raíz abrieron e inspeccionaron la nota completa; raíz verificó el estado oficial exacto que reproduce',
	source_category='media_report', evidence_purpose='corroborating', confidence_level='high', language='es',
	supported_claims='["reporta específicamente que la página de la Asamblea Nacional fue hackeada", "reproduce el texto exacto de la declaración de @AsambleaVE", "no aporta captura del portal, método o duración"]'::jsonb,
	traceability='["Nota local contemporánea target-specific", "Es una reproducción secundaria del aviso oficial", "El estado oficial 894585636493066240 se conserva como evidencia primaria separada"]'::jsonb,
	uncertainty_explanation='Confirma la difusión contemporánea del aviso, pero depende de la declaración de la víctima y carece de artefacto técnico.',
	relevance_explanation='Corroboración target-specific de la declaración oficial; no es por sí misma una fuente primaria.', archived_url=NULL, updated_at=transaction_timestamp()
WHERE id='tbguardians-asamblea-nacional-2017-08-07-source-6';

INSERT INTO incident_evidence_sources (
	id, incident_id, display_order, url, title, publisher_name, published_at, published_at_raw,
	accessed_at, accessed_at_raw, source_category, evidence_purpose, confidence_level,
	supported_claims, traceability, uncertainty_explanation, relevance_explanation,
	archived_url, language, created_at, updated_at
)
VALUES
(
	'audit-src-asamblea-2017-x-894585636493066240', 'tbguardians-asamblea-nacional-2017-08-07', 7,
	'https://x.com/AsambleaVE/status/894585636493066240',
	'@AsambleaVE: informamos que la página web de la Asamblea Nacional fue hackeada', 'Asamblea Nacional (@AsambleaVE)', DATE '2017-08-07',
	'Publicado 2017-08-07 15:46:50 UTC', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna identificó el estado desde las fuentes y raíz inspeccionó la publicación exacta en navegador renderizado',
	'social_media', 'primary', 'high',
	'["la cuenta oficial de la víctima informó que su página web había sido hackeada", "la declaración se publicó el 7 de agosto de 2017"]'::jsonb,
	'["Estado exacto visible de @AsambleaVE", "Confirma la declaración oficial target-specific, no método, contenido, duración o responsable"]'::jsonb,
	'La declaración oficial no aporta captura del portal, indicadores técnicos, duración o atribución.',
	'Fuente primaria para la confirmación de que la víctima reportó el incidente.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
),
(
	'audit-src-asamblea-2017-x-894596214196404225', 'tbguardians-asamblea-nacional-2017-08-07', 8,
	'https://x.com/fmonroy/status/894596214196404225',
	'@fmonroy incluye Asamblea entre páginas caídas durante #Festihackers', 'Fran Monroy Moret (@fmonroy)', DATE '2017-08-07',
	'Publicado 2017-08-07 16:28:52 UTC', transaction_timestamp(),
	'2026-08-31 UTC: propietario Luna identificó el estado incrustado y raíz inspeccionó la publicación exacta en navegador renderizado',
	'social_media', 'corroborating', 'medium',
	'["un periodista especializado enumeró Asamblea entre varios sitios caídos durante la campaña", "la publicación es contemporánea y target-specific"]'::jsonb,
	'["Estado exacto visible de @fmonroy", "Observación pública, no telemetría ni diagnóstico técnico", "No establece duración o causa"]'::jsonb,
	'La palabra caídas apoya indisponibilidad puntual reportada, pero no mide duración ni demuestra que el atacante causó la caída.',
	'Corroboración contemporánea de disponibilidad afectada para este objetivo.', NULL, 'es', transaction_timestamp(), transaction_timestamp()
);

UPDATE incidents
SET title='La Asamblea Nacional reportó el hackeo de su portal durante la campaña atribuida a The Binary Guardians del 7 de agosto de 2017',
	description='El 7 de agosto de 2017, la cuenta oficial @AsambleaVE informó que la página web de la Asamblea Nacional había sido hackeada. EFE/El Economista y Runrun.es reportaron que el mensaje político de la campaña se veía en el portal de la Asamblea, e IT Projects incluyó asambleanacional.gob.ve en una lista de objetivos de una campaña de defacement. Un estado contemporáneo de Fran Monroy enumeró Asamblea entre páginas caídas. Las fuentes atribuyen públicamente la campaña a The Binary Guardians, pero los estados exactos inspeccionados del grupo no nombran a la Asamblea. No se conserva captura directa del portal, método técnico, duración de la interrupción, acceso a sistemas internos, exfiltración o exposición de datos.',
	updated_at=transaction_timestamp()
WHERE id='tbguardians-asamblea-nacional-2017-08-07';

UPDATE incident_date_summaries
SET probable_start_date=NULL, publicly_reported_at=DATE '2017-08-07', attacker_claimed_at=DATE '2017-08-07', ransom_deadline=NULL,
	official_statement_date=DATE '2017-08-07', primary_timeline_date=DATE '2017-08-07', best_estimated_incident_date_confidence='high', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-asamblea-nacional-2017-08-07';

UPDATE incident_classifications
SET category='information_content_security', subcategory='website_defacement', confidence_level='high',
	rationale='La víctima declaró oficialmente que su página fue hackeada y reportes contemporáneos indican que el mensaje político se veía en el portal. Esto sostiene una alteración pública de contenido; no hay evidencia target-specific de DNS/redirección o acceso interno.',
	source_id='audit-src-asamblea-2017-x-894585636493066240', updated_at=transaction_timestamp()
WHERE id='5811311b-d525-47fa-b2de-23ca3d7c84d8';

UPDATE incident_vectors
SET vector='web', vector_detail='La superficie afectada fue el portal público asambleanacional.gob.ve; las fuentes no revelan vulnerabilidad, credenciales, método de acceso inicial, DNS o infraestructura comprometida.',
	confidence_level='medium', source_id='tbguardians-asamblea-nacional-2017-08-07-source-3', updated_at=transaction_timestamp()
WHERE id='238ead7a-dab7-40b9-b48c-9dc13cbfbfc3';

UPDATE incident_impacts
SET exfiltration_claimed=false, exfiltration_confirmed=NULL, data_leak_confirmed=NULL,
	contains_payment_data=NULL, contains_personal_data=NULL, contains_credentials=NULL,
	affected_system_types='["portal web público asambleanacional.gob.ve"]'::jsonb, exposed_data_types='[]'::jsonb, exposed_file_types='[]'::jsonb,
	exposed_record_count=NULL, affected_person_count=NULL,
	impact_description='La declaración oficial y reportes contemporáneos sostienen alteración del contenido del portal; Fran Monroy incluyó Asamblea entre páginas caídas. No se documentan duración, recuperación exacta, acceso interno, exposición o extracción de datos, personas o pérdida financiera.',
	service_disrupted=true, estimated_downtime_hours=NULL, financial_impact=NULL, financial_impact_currency=NULL, cve_ids='[]'::jsonb,
	confidentiality_impacted=NULL, integrity_impacted=true, availability_impacted=true, data_impacted=true,
	people_impacted=NULL, systems_impacted=true, money_impacted=NULL, service_availability_impacted=true, updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-asamblea-nacional-2017-08-07';

UPDATE incident_severity_assessments
SET severity_level='low', functional_impact='degraded_non_critical', information_impact='integrity_loss', recoverability='unknown',
	affected_scope='single_system', critical_service_impact='none', public_confidence_impact='limited',
	rationale='Alteración e indisponibilidad puntual reportadas para un portal legislativo público; no se probaron sistemas internos, datos, duración prolongada o interrupción de funciones legislativas.',
	confidence_level='high', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-asamblea-nacional-2017-08-07';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='Hora exacta del cambio de contenido desconocida; reportado el 7 de agosto', event_type='compromise',
	description='EFE y Runrun.es informaron que el mensaje político de la campaña se veía en el portal de la Asamblea Nacional; no se conserva captura directa ni método técnico.', updated_at=transaction_timestamp()
WHERE id='tbguardians-asamblea-nacional-2017-08-07-event-1';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='Mensajes de campaña de @TBGuardians entre 14:42:43 y 17:04:43 UTC', event_type='claim',
	description='The Binary Guardians difundió mensajes y reclamos de campaña. Los estados exactos inspeccionados no nombran a la Asamblea, por lo que la atribución se conserva como pública y no forense.', updated_at=transaction_timestamp()
WHERE id='tbguardians-asamblea-nacional-2017-08-07-event-2';

UPDATE incident_chronology_events
SET occurred_at=DATE '2017-08-07', event_date_raw='@AsambleaVE 15:46:50 UTC; @fmonroy 16:28:52 UTC', event_type='disclosure',
	description='La cuenta oficial de la Asamblea informó que su página había sido hackeada; después, Fran Monroy enumeró Asamblea entre páginas caídas.', updated_at=transaction_timestamp()
WHERE id='tbguardians-asamblea-nacional-2017-08-07-event-3';

UPDATE incident_attackers
SET attribution_confidence='medium', attribution_basis='actor_claim', claim_source_id='tbguardians-asamblea-nacional-2017-08-07-source-5',
	observed_summary='The Binary Guardians se atribuyó la campaña general y fuentes contemporáneas vincularon la Asamblea con ella. Los estados exactos inspeccionados del actor no nombran a la Asamblea; Operation David es contexto político, no coactor técnico.', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-asamblea-nacional-2017-08-07' AND attacker_id='NHQeqoeN1h8ZQbNbr1rew';

UPDATE incident_verifications
SET has_official_statement=true, strongest_source_url='https://x.com/AsambleaVE/status/894585636493066240',
	missing_evidence_items='["captura o archivo contemporáneo directo del portal alterado", "indicadores o método de acceso inicial", "duración y recuperación exactas de la indisponibilidad", "evidencia de acceso interno o exposición de datos"]'::jsonb,
	conflicting_evidence_items='["Los recuentos públicos varían entre al menos 25, más de 30 y aproximadamente 40 objetivos", "Las fuentes de campaña mezclan páginas alteradas, páginas caídas y páginas recuperadas; para Asamblea hay declaración oficial, mensaje reportado e indisponibilidad puntual, pero no duración"]'::jsonb,
	analyst_notes='["El propietario Luna abrió y evaluó por separado las seis fuentes almacenadas; la raíz abrió independientemente las tres fuentes compartidas ya renderizadas en Batch 34 y las tres restantes de Runrun.es, IBTimes UK y Versión Final.", "La raíz abrió en navegador renderizado los estados exactos 894585636493066240, 894602070535307264, 894605236001787905, 894569499667685376, 894576248780935168 y 894596214196404225. El primero es declaración oficial target-specific y el último reporta Asamblea caída; los cuatro de actor son de campaña u otros objetivos.", "Se añadieron como evidencia solo los dos estados target-specific después de la inspección individual del propietario y la raíz; los otros cuatro se documentan como contexto o no soporte.", "No es duplicado de los eventos de Asamblea de 2018 o 2024; son superficies, fechas y hechos distintos."]'::jsonb,
	review_recommendation='retain_with_corrections', verified_at=transaction_timestamp(),
	verified_by='audit:gpt-5.6-sol/root;owner:gpt-5.6-luna/xhigh/cli-041', updated_at=transaction_timestamp()
WHERE incident_id='tbguardians-asamblea-nacional-2017-08-07';

DELETE FROM record_translations WHERE record_id IN (
	'tbguardians-asamblea-nacional-2017-08-07', '5811311b-d525-47fa-b2de-23ca3d7c84d8', '238ead7a-dab7-40b9-b48c-9dc13cbfbfc3',
	'tbguardians-asamblea-nacional-2017-08-07-event-1', 'tbguardians-asamblea-nacional-2017-08-07-event-2', 'tbguardians-asamblea-nacional-2017-08-07-event-3',
	'tbguardians-asamblea-nacional-2017-08-07-source-1', 'tbguardians-asamblea-nacional-2017-08-07-source-2', 'tbguardians-asamblea-nacional-2017-08-07-source-3',
	'tbguardians-asamblea-nacional-2017-08-07-source-4', 'tbguardians-asamblea-nacional-2017-08-07-source-5', 'tbguardians-asamblea-nacional-2017-08-07-source-6'
);

DO $$
DECLARE dangling_count integer;
BEGIN
	SELECT count(*) INTO dangling_count FROM (
		SELECT c.source_id FROM incident_classifications c LEFT JOIN incident_evidence_sources e ON e.id=c.source_id WHERE c.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT v.source_id FROM incident_vectors v LEFT JOIN incident_evidence_sources e ON e.id=v.source_id WHERE v.source_id IS NOT NULL AND e.id IS NULL
		UNION ALL SELECT a.claim_source_id FROM incident_attackers a LEFT JOIN incident_evidence_sources e ON e.id=a.claim_source_id WHERE a.claim_source_id IS NOT NULL AND e.id IS NULL
	) refs;
	IF dangling_count <> 0 THEN RAISE EXCEPTION 'batch-035 dangling source references: %', dangling_count; END IF;
	IF (SELECT count(*) FROM incident_evidence_sources WHERE incident_id='tbguardians-asamblea-nacional-2017-08-07') <> 8 THEN RAISE EXCEPTION 'batch-035 final evidence count failed'; END IF;
	IF (SELECT count(*) FROM incident_chronology_events WHERE incident_id='tbguardians-asamblea-nacional-2017-08-07') <> 3 THEN RAISE EXCEPTION 'batch-035 final chronology count failed'; END IF;
	IF (SELECT count(*) FROM record_translations WHERE record_id IN (
		'tbguardians-asamblea-nacional-2017-08-07', '5811311b-d525-47fa-b2de-23ca3d7c84d8', '238ead7a-dab7-40b9-b48c-9dc13cbfbfc3',
		'tbguardians-asamblea-nacional-2017-08-07-event-1', 'tbguardians-asamblea-nacional-2017-08-07-event-2', 'tbguardians-asamblea-nacional-2017-08-07-event-3',
		'tbguardians-asamblea-nacional-2017-08-07-source-1', 'tbguardians-asamblea-nacional-2017-08-07-source-2', 'tbguardians-asamblea-nacional-2017-08-07-source-3',
		'tbguardians-asamblea-nacional-2017-08-07-source-4', 'tbguardians-asamblea-nacional-2017-08-07-source-5', 'tbguardians-asamblea-nacional-2017-08-07-source-6'
	)) <> 0 THEN RAISE EXCEPTION 'batch-035 stale translations remain'; END IF;
END $$;

COMMIT;
